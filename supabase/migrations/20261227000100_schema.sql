-- Ethiopian Federal Police Traffic Penalty Management System
-- Core schema. All client-facing tables are protected by RLS in the next migration.

create extension if not exists pgcrypto;
create extension if not exists pg_trgm;

-- ---------------------------------------------------------------------------
-- Enums and sequences
-- ---------------------------------------------------------------------------
create type public.user_role as enum ('officer', 'office_staff', 'admin', 'citizen');
create type public.preferred_language as enum ('en', 'am');
create type public.penalty_status as enum ('ISSUED', 'PAID', 'PAID_PHYSICAL', 'CANCELLED');
create type public.payment_method as enum ('CHAPA', 'CASH');
create type public.payment_status as enum ('PENDING', 'SUCCESS', 'FAILED');
create type public.annex_b_driver_type as enum ('private', 'other');
create type public.annex_b_scope as enum ('grave', 'any');
create type public.annex_b_action as enum (
  'suspend', 'revoke', 'reexamine_rules', 'reexamine_practical', 'reexamine_obstacles', 'cancel'
);

create sequence public.penalty_reference_seq
  as bigint start with 1 increment by 1 minvalue 1 maxvalue 999999 cycle;

-- ---------------------------------------------------------------------------
-- Utility functions
-- ---------------------------------------------------------------------------
create or replace function public.normalize_phone(p_phone text)
returns text
language plpgsql
immutable
as $$
declare
  v text;
begin
  if p_phone is null then
    return null;
  end if;
  v := regexp_replace(p_phone, '[^0-9]', '', 'g');
  if left(v, 3) = '251' then
    v := substr(v, 4);
  elsif left(v, 1) = '0' then
    v := substr(v, 2);
  end if;
  if length(v) = 9 and left(v, 1) in ('7', '9') then
    return '+251' || v;
  end if;
  return null;
end;
$$;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- Profiles (one row per auth user)
-- ---------------------------------------------------------------------------
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  role public.user_role not null default 'citizen',
  full_name text not null,
  phone text,
  police_id text,
  preferred_language public.preferred_language not null default 'en',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index profiles_police_id_key on public.profiles (police_id) where police_id is not null;
create index profiles_role_idx on public.profiles (role);
create index profiles_phone_idx on public.profiles (phone);

create or replace function public.normalize_profile_fields()
returns trigger
language plpgsql
as $$
begin
  if new.phone is not null then
    new.phone := public.normalize_phone(new.phone);
  end if;
  if new.police_id is not null then
    new.police_id := upper(trim(new.police_id));
  end if;
  return new;
end;
$$;

create trigger profiles_normalize
before insert or update on public.profiles
for each row execute function public.normalize_profile_fields();

create trigger profiles_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

-- New auth users always start as citizens. Privileged roles are assigned only
-- by the admin-users Edge Function (service role) after it verifies the caller.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, role, full_name, phone, preferred_language)
  values (
    new.id,
    'citizen',
    coalesce(nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''), split_part(new.email, '@', 1)),
    public.normalize_phone(new.raw_user_meta_data ->> 'phone'),
    case when new.raw_user_meta_data ->> 'preferred_language' = 'am' then 'am'::public.preferred_language
         else 'en'::public.preferred_language end
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

-- ---------------------------------------------------------------------------
-- Drivers
-- ---------------------------------------------------------------------------
create table public.drivers (
  id uuid primary key default gen_random_uuid(),
  licence_number text not null unique,
  full_name text not null,
  phone text not null,
  licence_level text,
  vehicle_type public.annex_b_driver_type not null default 'private',
  preferred_language public.preferred_language not null default 'en',
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint drivers_phone_format check (phone ~ '^\+251[79][0-9]{8}$')
);

create index drivers_full_name_trgm_idx on public.drivers using gin (full_name gin_trgm_ops);
create index drivers_licence_trgm_idx on public.drivers using gin (licence_number gin_trgm_ops);
create index drivers_phone_idx on public.drivers (phone);

create or replace function public.normalize_driver_fields()
returns trigger
language plpgsql
as $$
begin
  new.licence_number := upper(trim(new.licence_number));
  new.full_name := trim(new.full_name);
  new.phone := public.normalize_phone(new.phone);
  if new.phone is null then
    raise exception 'INVALID_PHONE' using errcode = '22023';
  end if;
  if new.licence_number is null or new.licence_number = '' then
    raise exception 'LICENCE_REQUIRED' using errcode = '22023';
  end if;
  if new.full_name is null or new.full_name = '' then
    raise exception 'NAME_REQUIRED' using errcode = '22023';
  end if;
  return new;
end;
$$;

create trigger drivers_normalize
before insert or update on public.drivers
for each row execute function public.normalize_driver_fields();

create trigger drivers_updated_at
before update on public.drivers
for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- Penalty catalogue
-- ---------------------------------------------------------------------------
create table public.penalty_categories (
  id uuid primary key default gen_random_uuid(),
  category_number integer not null unique check (category_number between 1 and 6),
  name_en text not null,
  name_am text not null,
  default_amount numeric(12, 2) not null check (default_amount >= 0),
  min_amount numeric(12, 2) not null default 0 check (min_amount >= 0),
  max_amount numeric(12, 2) not null check (max_amount >= 0),
  demerit_points integer not null default 0 check (demerit_points >= 0),
  is_grave boolean not null default false,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint category_amount_range check (min_amount <= default_amount and default_amount <= max_amount)
);

create trigger penalty_categories_updated_at
before update on public.penalty_categories
for each row execute function public.set_updated_at();

create table public.penalty_offences (
  id uuid primary key default gen_random_uuid(),
  category_id uuid not null references public.penalty_categories(id) on delete restrict,
  offence_code text not null unique,
  name_en text not null,
  name_am text not null,
  default_amount numeric(12, 2) not null check (default_amount >= 0),
  is_annex_b boolean not null default false,
  is_active boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index penalty_offences_category_idx on public.penalty_offences (category_id, sort_order);

create trigger penalty_offences_updated_at
before update on public.penalty_offences
for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- Annex B repeat-offence rules
-- ---------------------------------------------------------------------------
create table public.annex_b_rules (
  id uuid primary key default gen_random_uuid(),
  driver_type public.annex_b_driver_type not null,
  offence_scope public.annex_b_scope not null,
  offence_count_threshold integer not null check (offence_count_threshold > 0),
  action public.annex_b_action not null,
  duration_months integer not null default 0 check (duration_months >= 0),
  description_en text not null,
  description_am text not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (driver_type, offence_scope, offence_count_threshold)
);

create trigger annex_b_rules_updated_at
before update on public.annex_b_rules
for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- Penalties and payments
-- ---------------------------------------------------------------------------
create table public.penalties (
  id uuid primary key default gen_random_uuid(),
  reference_number text not null unique,
  driver_id uuid not null references public.drivers(id) on delete restrict,
  officer_id uuid not null references public.profiles(id) on delete restrict,
  category_id uuid not null references public.penalty_categories(id) on delete restrict,
  offence_id uuid not null references public.penalty_offences(id) on delete restrict,
  amount numeric(12, 2) not null check (amount > 0),
  penalty_date date not null default current_date,
  status public.penalty_status not null default 'ISSUED',
  payment_method public.payment_method,
  payment_ref text,
  language public.preferred_language not null default 'en',
  notes text,
  annex_b_actions jsonb not null default '[]'::jsonb,
  cancelled_reason text,
  cancelled_by uuid references public.profiles(id) on delete set null,
  cancelled_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index penalties_driver_idx on public.penalties (driver_id, penalty_date desc);
create index penalties_officer_idx on public.penalties (officer_id, created_at desc);
create index penalties_status_idx on public.penalties (status);
create index penalties_date_idx on public.penalties (penalty_date desc);
create index penalties_category_idx on public.penalties (category_id);

create trigger penalties_updated_at
before update on public.penalties
for each row execute function public.set_updated_at();

create table public.payments (
  id uuid primary key default gen_random_uuid(),
  penalty_id uuid not null references public.penalties(id) on delete restrict,
  amount numeric(12, 2) not null check (amount > 0),
  method public.payment_method not null,
  transaction_ref text not null unique,
  status public.payment_status not null default 'PENDING',
  paid_at timestamptz,
  provider_response jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index payments_penalty_idx on public.payments (penalty_id);
create index payments_status_idx on public.payments (status) where status = 'PENDING';

create trigger payments_updated_at
before update on public.payments
for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- Audit and SMS logs
-- ---------------------------------------------------------------------------
create table public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references public.profiles(id) on delete set null,
  action text not null,
  entity text not null,
  entity_id text,
  old_value jsonb,
  new_value jsonb,
  ip_address text,
  created_at timestamptz not null default now()
);

create index audit_logs_created_idx on public.audit_logs (created_at desc);
create index audit_logs_entity_idx on public.audit_logs (entity, entity_id);

create table public.sms_logs (
  id uuid primary key default gen_random_uuid(),
  penalty_id uuid references public.penalties(id) on delete set null,
  phone text not null,
  message text not null,
  provider text not null default 'simulation',
  status text not null default 'simulated',
  error text,
  sent_at timestamptz,
  created_at timestamptz not null default now()
);

create index sms_logs_penalty_idx on public.sms_logs (penalty_id);
create index sms_logs_phone_idx on public.sms_logs (phone, created_at desc);
create index sms_logs_created_idx on public.sms_logs (created_at desc);

-- Generic row-level audit trigger for every sensitive table.
create or replace function public.audit_row_change()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_old jsonb;
  v_new jsonb;
  v_action text;
  v_user uuid;
  v_ip text;
begin
  if tg_op = 'INSERT' then
    v_action := 'CREATE';
    v_new := to_jsonb(new);
  elsif tg_op = 'UPDATE' then
    v_action := 'UPDATE';
    v_old := to_jsonb(old);
    v_new := to_jsonb(new);
  elsif tg_op = 'DELETE' then
    v_action := 'DELETE';
    v_old := to_jsonb(old);
  end if;

  begin
    v_user := auth.uid();
  exception when others then
    v_user := null;
  end;

  begin
    v_ip := nullif(current_setting('request.headers', true), '')::jsonb ->> 'x-forwarded-for';
  exception when others then
    v_ip := null;
  end;

  insert into public.audit_logs (user_id, action, entity, entity_id, old_value, new_value, ip_address)
  values (
    v_user,
    v_action,
    tg_table_name,
    coalesce(v_new ->> 'id', v_old ->> 'id'),
    v_old,
    v_new,
    v_ip
  );

  if tg_op = 'DELETE' then
    return old;
  end if;
  return new;
end;
$$;

create trigger audit_profiles after insert or update or delete on public.profiles
for each row execute function public.audit_row_change();
create trigger audit_drivers after insert or update or delete on public.drivers
for each row execute function public.audit_row_change();
create trigger audit_penalty_categories after insert or update or delete on public.penalty_categories
for each row execute function public.audit_row_change();
create trigger audit_penalty_offences after insert or update or delete on public.penalty_offences
for each row execute function public.audit_row_change();
create trigger audit_annex_b_rules after insert or update or delete on public.annex_b_rules
for each row execute function public.audit_row_change();
create trigger audit_penalties after insert or update or delete on public.penalties
for each row execute function public.audit_row_change();
create trigger audit_payments after insert or update or delete on public.payments
for each row execute function public.audit_row_change();

