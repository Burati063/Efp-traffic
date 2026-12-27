-- Row Level Security policies.
-- Principle: clients read only what their role needs; all state changes go
-- through audited SECURITY DEFINER RPCs or the service role in Edge Functions.

alter table public.profiles enable row level security;
alter table public.drivers enable row level security;
alter table public.penalty_categories enable row level security;
alter table public.penalty_offences enable row level security;
alter table public.annex_b_rules enable row level security;
alter table public.penalties enable row level security;
alter table public.payments enable row level security;
alter table public.audit_logs enable row level security;
alter table public.sms_logs enable row level security;

create or replace function public.current_user_role()
returns public.user_role
language sql
stable
security definer
set search_path = public
as $$
  select role from public.profiles where id = auth.uid() and is_active = true;
$$;

create or replace function public.is_active_user()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from public.profiles where id = auth.uid() and is_active = true);
$$;

create or replace function public.is_admin_user()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(public.current_user_role() = 'admin', false);
$$;

create or replace function public.has_staff_access()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(public.current_user_role() in ('office_staff', 'admin'), false);
$$;

create or replace function public.has_officer_access()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(public.current_user_role() in ('officer', 'admin'), false);
$$;

create or replace function public.current_user_phone()
returns text
language sql
stable
security definer
set search_path = public
as $$
  select phone from public.profiles where id = auth.uid() and is_active = true;
$$;

revoke all on function public.current_user_role() from public;
revoke all on function public.is_active_user() from public;
revoke all on function public.is_admin_user() from public;
revoke all on function public.has_staff_access() from public;
revoke all on function public.has_officer_access() from public;
revoke all on function public.current_user_phone() from public;
grant execute on function public.current_user_role() to authenticated;
grant execute on function public.is_active_user() to authenticated;
grant execute on function public.is_admin_user() to authenticated;
grant execute on function public.has_staff_access() to authenticated;
grant execute on function public.has_officer_access() to authenticated;
grant execute on function public.current_user_phone() to authenticated;

-- ---------------------------------------------------------------------------
-- Profiles: users can read their own row; office staff/admin can read all.
-- All writes happen through the admin-users Edge Function (service role).
-- ---------------------------------------------------------------------------
create policy "profiles_select_own_or_staff"
on public.profiles for select to authenticated
using (id = auth.uid() or public.has_staff_access());

-- ---------------------------------------------------------------------------
-- Drivers: all staff can read. Only admins edit drivers from the web admin.
-- Officers create/update drivers inside issue_penalty().
-- ---------------------------------------------------------------------------
create policy "drivers_select_staff"
on public.drivers for select to authenticated
using (public.current_user_role() in ('officer', 'office_staff', 'admin'));

create policy "drivers_admin_insert"
on public.drivers for insert to authenticated
with check (public.is_admin_user());

create policy "drivers_admin_update"
on public.drivers for update to authenticated
using (public.is_admin_user())
with check (public.is_admin_user());

create policy "drivers_admin_delete"
on public.drivers for delete to authenticated
using (public.is_admin_user());

-- ---------------------------------------------------------------------------
-- Catalogue: every signed-in user can read; only admins can change it.
-- ---------------------------------------------------------------------------
create policy "penalty_categories_select"
on public.penalty_categories for select to authenticated
using (true);

create policy "penalty_categories_admin_write"
on public.penalty_categories for all to authenticated
using (public.is_admin_user())
with check (public.is_admin_user());

create policy "penalty_offences_select"
on public.penalty_offences for select to authenticated
using (true);

create policy "penalty_offences_admin_write"
on public.penalty_offences for all to authenticated
using (public.is_admin_user())
with check (public.is_admin_user());

create policy "annex_b_rules_select"
on public.annex_b_rules for select to authenticated
using (true);

create policy "annex_b_rules_admin_write"
on public.annex_b_rules for all to authenticated
using (public.is_admin_user())
with check (public.is_admin_user());

-- ---------------------------------------------------------------------------
-- Penalties: officers see only their own; office staff/admin see all;
-- citizens see penalties for their own verified phone number.
-- No client INSERT/UPDATE/DELETE policies: use RPCs.
-- ---------------------------------------------------------------------------
create policy "penalties_select_by_role"
on public.penalties for select to authenticated
using (
  (public.current_user_role() = 'officer' and officer_id = auth.uid())
  or public.has_staff_access()
  or (
    public.current_user_role() = 'citizen'
    and exists (
      select 1
      from public.drivers d
      where d.id = penalties.driver_id
        and d.phone = public.current_user_phone()
    )
  )
);

-- ---------------------------------------------------------------------------
-- Payments: staff can read all; citizens can read payments for their own
-- penalties. Writes happen only in Edge Functions / RPCs using service role.
-- ---------------------------------------------------------------------------
create policy "payments_select"
on public.payments for select to authenticated
using (
  public.has_staff_access()
  or exists (
    select 1 from public.penalties p
    where p.id = payments.penalty_id
      and (
        (public.current_user_role() = 'officer' and p.officer_id = auth.uid())
        or (
          public.current_user_role() = 'citizen'
          and exists (
            select 1 from public.drivers d
            where d.id = p.driver_id and d.phone = public.current_user_phone()
          )
        )
      )
  )
);

-- ---------------------------------------------------------------------------
-- Audit log: admins only.
-- ---------------------------------------------------------------------------
create policy "audit_logs_admin_select"
on public.audit_logs for select to authenticated
using (public.is_admin_user());

-- ---------------------------------------------------------------------------
-- SMS log: office staff/admin read all; an officer reads SMS for penalties
-- they issued; a citizen reads messages sent to their own phone.
-- ---------------------------------------------------------------------------
create policy "sms_logs_select"
on public.sms_logs for select to authenticated
using (
  public.has_staff_access()
  or (
    public.current_user_role() = 'officer'
    and exists (
      select 1 from public.penalties p
      where p.id = sms_logs.penalty_id and p.officer_id = auth.uid()
    )
  )
  or (
    public.current_user_role() = 'citizen'
    and phone = public.current_user_phone()
  )
);

-- Table privileges: authenticated clients may read protected tables through
-- RLS. Anonymous clients only call lookup_penalty via RPC.
revoke all on public.profiles, public.drivers, public.penalty_categories,
  public.penalty_offences, public.annex_b_rules, public.penalties,
  public.payments, public.audit_logs, public.sms_logs from anon;

grant select on public.profiles, public.drivers, public.penalty_categories,
  public.penalty_offences, public.annex_b_rules, public.penalties,
  public.payments, public.audit_logs, public.sms_logs to authenticated;

grant insert, update, delete on public.drivers, public.penalty_categories,
  public.penalty_offences, public.annex_b_rules to authenticated;

revoke insert, update, delete on public.penalties, public.payments,
  public.audit_logs, public.sms_logs from authenticated;
