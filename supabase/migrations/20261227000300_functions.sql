-- Business logic RPCs. Every state change is validated here, audited by
-- triggers, and exposed with the narrowest possible privilege.

-- ---------------------------------------------------------------------------
-- Reference numbers: ET-TP-YYYY-XXXXXX
-- ---------------------------------------------------------------------------
create or replace function public.next_penalty_reference()
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  v_seq bigint;
begin
  v_seq := nextval('public.penalty_reference_seq');
  return 'ET-TP-' || to_char(current_date, 'YYYY') || '-' || lpad(v_seq::text, 6, '0');
end;
$$;

revoke all on function public.next_penalty_reference() from public;

create or replace function public.generate_penalty_reference()
returns text
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_active_user()
     or public.current_user_role() not in ('officer', 'office_staff', 'admin') then
    raise exception 'NOT_AUTHORIZED' using errcode = '42501';
  end if;
  return public.next_penalty_reference();
end;
$$;

revoke all on function public.generate_penalty_reference() from public;
grant execute on function public.generate_penalty_reference() to authenticated;

-- ---------------------------------------------------------------------------
-- Annex B evaluation
-- ---------------------------------------------------------------------------
create or replace function public.evaluate_annex_b(
  p_driver_id uuid,
  p_driver_type public.annex_b_driver_type
)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_total integer;
  v_grave integer;
  v_actions jsonb;
begin
  select count(*)::integer into v_total
  from public.penalties p
  where p.driver_id = p_driver_id and p.status <> 'CANCELLED';

  select count(*)::integer into v_grave
  from public.penalties p
  join public.penalty_offences o on o.id = p.offence_id
  join public.penalty_categories c on c.id = p.category_id
  where p.driver_id = p_driver_id
    and p.status <> 'CANCELLED'
    and (o.is_annex_b or c.is_grave);

  select coalesce(jsonb_agg(jsonb_build_object(
      'rule_id', r.id,
      'scope', r.offence_scope,
      'threshold', r.offence_count_threshold,
      'action', r.action,
      'duration_months', r.duration_months,
      'description_en', r.description_en,
      'description_am', r.description_am
    ) order by r.offence_scope, r.offence_count_threshold), '[]'::jsonb)
  into v_actions
  from public.annex_b_rules r
  where r.is_active = true
    and r.driver_type = p_driver_type
    and (
      (r.offence_scope = 'grave' and r.offence_count_threshold = v_grave)
      or (r.offence_scope = 'any' and r.offence_count_threshold = v_total)
    );

  return v_actions;
end;
$$;

revoke all on function public.evaluate_annex_b(uuid, public.annex_b_driver_type) from public;

-- ---------------------------------------------------------------------------
-- Issue a penalty (online, or when the police app flushes its offline queue).
-- The client generates the penalty UUID once. Repeating the same call returns
-- the original penalty, so offline retries can never create duplicates.
-- ---------------------------------------------------------------------------
create or replace function public.issue_penalty(
  p_id uuid,
  p_licence_number text,
  p_full_name text,
  p_phone text,
  p_licence_level text,
  p_vehicle_type text,
  p_category_id uuid,
  p_offence_id uuid,
  p_amount numeric,
  p_penalty_date date,
  p_language text,
  p_notes text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_profile public.profiles%rowtype;
  v_driver public.drivers%rowtype;
  v_category public.penalty_categories%rowtype;
  v_offence public.penalty_offences%rowtype;
  v_existing public.penalties%rowtype;
  v_penalty public.penalties%rowtype;
  v_actions jsonb;
  v_ref text;
  v_lang public.preferred_language;
  v_type public.annex_b_driver_type;
  v_licence text;
  v_phone text;
  v_name text;
begin
  if p_id is null then
    raise exception 'PENALTY_ID_REQUIRED' using errcode = '22023';
  end if;

  select * into v_profile from public.profiles where id = v_uid and is_active = true;
  if not found or v_profile.role not in ('officer', 'admin') then
    raise exception 'NOT_AUTHORIZED' using errcode = '42501';
  end if;

  -- Idempotency check (also protects against UUID reuse by another officer).
  select * into v_existing from public.penalties where id = p_id;
  if found then
    if v_existing.officer_id <> v_uid and v_profile.role <> 'admin' then
      raise exception 'PENALTY_ID_CONFLICT' using errcode = '23505';
    end if;
    select * into v_driver from public.drivers where id = v_existing.driver_id;
    return jsonb_build_object(
      'penalty', to_jsonb(v_existing),
      'driver', to_jsonb(v_driver),
      'already_existed', true
    );
  end if;

  v_licence := upper(trim(coalesce(p_licence_number, '')));
  v_name := trim(coalesce(p_full_name, ''));
  v_phone := public.normalize_phone(p_phone);
  v_lang := case when p_language = 'am' then 'am'::public.preferred_language else 'en'::public.preferred_language end;
  v_type := case when lower(coalesce(p_vehicle_type, 'private')) = 'other'
                 then 'other'::public.annex_b_driver_type
                 else 'private'::public.annex_b_driver_type end;

  if v_licence = '' then
    raise exception 'LICENCE_REQUIRED' using errcode = '22023';
  end if;
  if v_name = '' then
    raise exception 'NAME_REQUIRED' using errcode = '22023';
  end if;
  if v_phone is null then
    raise exception 'INVALID_PHONE' using errcode = '22023';
  end if;

  select * into v_category from public.penalty_categories
  where id = p_category_id and is_active = true;
  if not found then
    raise exception 'INVALID_CATEGORY' using errcode = '22023';
  end if;

  select * into v_offence from public.penalty_offences
  where id = p_offence_id and category_id = p_category_id and is_active = true;
  if not found then
    raise exception 'INVALID_OFFENCE' using errcode = '22023';
  end if;

  if p_amount is null or p_amount < v_category.min_amount or p_amount > v_category.max_amount then
    raise exception 'AMOUNT_OUT_OF_RANGE' using errcode = '22023';
  end if;

  -- Find or create the driver. The licence number is the natural key.
  insert into public.drivers (licence_number, full_name, phone, licence_level, vehicle_type, preferred_language, created_by)
  values (v_licence, v_name, v_phone, nullif(trim(coalesce(p_licence_level, '')), ''), v_type, v_lang, v_uid)
  on conflict (licence_number) do update
    set full_name = excluded.full_name,
        phone = excluded.phone,
        licence_level = coalesce(excluded.licence_level, public.drivers.licence_level),
        vehicle_type = excluded.vehicle_type,
        preferred_language = excluded.preferred_language
  returning * into v_driver;

  v_ref := public.next_penalty_reference();

  insert into public.penalties (
    id, reference_number, driver_id, officer_id, category_id, offence_id,
    amount, penalty_date, language, notes
  ) values (
    p_id, v_ref, v_driver.id, v_uid, p_category_id, p_offence_id,
    round(p_amount, 2), coalesce(p_penalty_date, current_date), v_lang,
    nullif(trim(coalesce(p_notes, '')), '')
  )
  returning * into v_penalty;

  v_actions := public.evaluate_annex_b(v_driver.id, v_type);
  if jsonb_array_length(v_actions) > 0 then
    update public.penalties set annex_b_actions = v_actions where id = v_penalty.id
    returning * into v_penalty;
  end if;

  return jsonb_build_object(
    'penalty', to_jsonb(v_penalty),
    'driver', to_jsonb(v_driver),
    'already_existed', false
  );
end;
$$;

revoke all on function public.issue_penalty(uuid, text, text, text, text, text, uuid, uuid, numeric, date, text, text) from public;
grant execute on function public.issue_penalty(uuid, text, text, text, text, text, uuid, uuid, numeric, date, text, text) to authenticated;

-- ---------------------------------------------------------------------------
-- Public reference lookup (works without login, exact reference only).
-- ---------------------------------------------------------------------------
create or replace function public.lookup_penalty(p_reference text)
returns table (
  id uuid,
  reference_number text,
  full_name text,
  licence_number text,
  category_name_en text,
  category_name_am text,
  offence_name_en text,
  offence_name_am text,
  amount numeric,
  penalty_date date,
  status public.penalty_status,
  payment_method public.payment_method,
  payment_ref text,
  paid_at timestamptz,
  language public.preferred_language,
  notes text,
  annex_b_actions jsonb,
  created_at timestamptz
)
language sql
stable
security definer
set search_path = public
as $$
  select
    p.id,
    p.reference_number,
    d.full_name,
    d.licence_number,
    c.name_en,
    c.name_am,
    o.name_en,
    o.name_am,
    p.amount,
    p.penalty_date,
    p.status,
    p.payment_method,
    p.payment_ref,
    (select pay.paid_at from public.payments pay
      where pay.penalty_id = p.id and pay.status = 'SUCCESS'
      order by pay.paid_at desc limit 1),
    p.language,
    p.notes,
    coalesce(p.annex_b_actions, '[]'::jsonb),
    p.created_at
  from public.penalties p
  join public.drivers d on d.id = p.driver_id
  join public.penalty_categories c on c.id = p.category_id
  join public.penalty_offences o on o.id = p.offence_id
  where p.reference_number = upper(trim(coalesce(p_reference, '')))
  limit 1;
$$;

revoke all on function public.lookup_penalty(text) from public;
grant execute on function public.lookup_penalty(text) to anon, authenticated;

-- ---------------------------------------------------------------------------
-- Officer driver search (fuzzy name, licence, phone).
-- ---------------------------------------------------------------------------
create or replace function public.search_drivers(p_query text)
returns setof public.drivers
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_query text := trim(coalesce(p_query, ''));
begin
  if not public.is_active_user() or not public.has_officer_access() then
    raise exception 'NOT_AUTHORIZED' using errcode = '42501';
  end if;

  if length(v_query) < 2 then
    return;
  end if;

  return query
  select d.*
  from public.drivers d
  where d.full_name ilike '%' || v_query || '%'
     or d.licence_number ilike '%' || v_query || '%'
     or d.phone ilike '%' || regexp_replace(v_query, '[^0-9+]', '', 'g') || '%'
  order by greatest(
      similarity(d.full_name, v_query),
      similarity(d.licence_number, v_query)
    ) desc,
    d.full_name asc
  limit 25;
end;
$$;

revoke all on function public.search_drivers(text) from public;
grant execute on function public.search_drivers(text) to authenticated;

-- ---------------------------------------------------------------------------
-- In-person cash reconciliation (office staff / admin).
-- ---------------------------------------------------------------------------
create or replace function public.record_cash_payment(p_reference text, p_receipt text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_penalty public.penalties%rowtype;
  v_receipt text := trim(coalesce(p_receipt, ''));
begin
  if not public.is_active_user() or not public.has_staff_access() then
    raise exception 'NOT_AUTHORIZED' using errcode = '42501';
  end if;
  if v_receipt = '' then
    raise exception 'RECEIPT_REQUIRED' using errcode = '22023';
  end if;

  select * into v_penalty from public.penalties
  where reference_number = upper(trim(coalesce(p_reference, '')))
  for update;
  if not found then
    raise exception 'PENALTY_NOT_FOUND' using errcode = 'P0002';
  end if;
  if v_penalty.status <> 'ISSUED' then
    raise exception 'PENALTY_NOT_PAYABLE' using errcode = '22023';
  end if;

  insert into public.payments (penalty_id, amount, method, transaction_ref, status, paid_at)
  values (v_penalty.id, v_penalty.amount, 'CASH', v_receipt, 'SUCCESS', now());

  update public.penalties
  set status = 'PAID_PHYSICAL', payment_method = 'CASH', payment_ref = v_receipt
  where id = v_penalty.id
  returning * into v_penalty;

  return to_jsonb(v_penalty);
exception
  when unique_violation then
    raise exception 'DUPLICATE_RECEIPT' using errcode = '23505';
end;
$$;

revoke all on function public.record_cash_payment(text, text) from public;
grant execute on function public.record_cash_payment(text, text) to authenticated;

-- ---------------------------------------------------------------------------
-- Cancel / void an unpaid penalty (admin only, reason required).
-- ---------------------------------------------------------------------------
create or replace function public.cancel_penalty(p_penalty_id uuid, p_reason text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_penalty public.penalties%rowtype;
  v_reason text := trim(coalesce(p_reason, ''));
begin
  if not public.is_active_user() or not public.is_admin_user() then
    raise exception 'NOT_AUTHORIZED' using errcode = '42501';
  end if;
  if length(v_reason) < 3 then
    raise exception 'REASON_REQUIRED' using errcode = '22023';
  end if;

  select * into v_penalty from public.penalties where id = p_penalty_id for update;
  if not found then
    raise exception 'PENALTY_NOT_FOUND' using errcode = 'P0002';
  end if;
  if v_penalty.status = 'CANCELLED' then
    return to_jsonb(v_penalty);
  end if;
  if v_penalty.status in ('PAID', 'PAID_PHYSICAL') then
    raise exception 'CANNOT_CANCEL_PAID' using errcode = '22023';
  end if;

  update public.penalties
  set status = 'CANCELLED',
      cancelled_reason = v_reason,
      cancelled_by = auth.uid(),
      cancelled_at = now()
  where id = v_penalty.id
  returning * into v_penalty;

  return to_jsonb(v_penalty);
end;
$$;

revoke all on function public.cancel_penalty(uuid, text) from public;
grant execute on function public.cancel_penalty(uuid, text) to authenticated;

-- ---------------------------------------------------------------------------
-- Settle a verified Chapa payment. Callable only by the service role from the
-- verify-chapa-payment Edge Function, after Chapa confirms the transaction.
-- ---------------------------------------------------------------------------
create or replace function public.record_chapa_payment(
  p_tx_ref text,
  p_provider_response jsonb default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_payment public.payments%rowtype;
  v_penalty public.penalties%rowtype;
begin
  select * into v_payment from public.payments where transaction_ref = p_tx_ref for update;
  if not found then
    raise exception 'PAYMENT_NOT_FOUND' using errcode = 'P0002';
  end if;

  select * into v_penalty from public.penalties where id = v_payment.penalty_id for update;
  if not found then
    raise exception 'PENALTY_NOT_FOUND' using errcode = 'P0002';
  end if;

  if v_payment.status = 'SUCCESS' and v_penalty.status = 'PAID' then
    return jsonb_build_object('payment', to_jsonb(v_payment), 'penalty', to_jsonb(v_penalty), 'already_paid', true);
  end if;

  if v_penalty.status <> 'ISSUED' then
    update public.payments
    set status = 'FAILED', provider_response = p_provider_response
    where id = v_payment.id;
    raise exception 'PENALTY_NOT_PAYABLE' using errcode = '22023';
  end if;

  if v_payment.amount <> v_penalty.amount then
    raise exception 'PAYMENT_AMOUNT_MISMATCH' using errcode = '22023';
  end if;

  update public.payments
  set status = 'SUCCESS', paid_at = now(), provider_response = p_provider_response
  where id = v_payment.id
  returning * into v_payment;

  update public.penalties
  set status = 'PAID', payment_method = 'CHAPA', payment_ref = p_tx_ref
  where id = v_penalty.id
  returning * into v_penalty;

  return jsonb_build_object('payment', to_jsonb(v_payment), 'penalty', to_jsonb(v_penalty), 'already_paid', false);
end;
$$;

revoke all on function public.record_chapa_payment(text, jsonb) from public, anon, authenticated;
grant execute on function public.record_chapa_payment(text, jsonb) to service_role;

-- ---------------------------------------------------------------------------
-- Dashboard aggregates (office staff / admin).
-- ---------------------------------------------------------------------------
create or replace function public.admin_dashboard_stats()
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_total bigint;
  v_collected numeric;
  v_outstanding numeric;
  v_issued bigint;
  v_paid bigint;
  v_physical bigint;
  v_cancelled bigint;
  v_annex bigint;
  v_today bigint;
begin
  if not public.is_active_user() or not public.has_staff_access() then
    raise exception 'NOT_AUTHORIZED' using errcode = '42501';
  end if;

  select
    count(*),
    coalesce(sum(amount) filter (where status in ('PAID', 'PAID_PHYSICAL')), 0),
    coalesce(sum(amount) filter (where status = 'ISSUED'), 0),
    count(*) filter (where status = 'ISSUED'),
    count(*) filter (where status = 'PAID'),
    count(*) filter (where status = 'PAID_PHYSICAL'),
    count(*) filter (where status = 'CANCELLED'),
    count(*) filter (where jsonb_array_length(annex_b_actions) > 0),
    count(*) filter (where penalty_date = current_date)
  into v_total, v_collected, v_outstanding, v_issued, v_paid, v_physical, v_cancelled, v_annex, v_today
  from public.penalties;

  return jsonb_build_object(
    'total_penalties', v_total,
    'collected', v_collected,
    'outstanding', v_outstanding,
    'issued_count', v_issued,
    'paid_count', v_paid,
    'paid_physical_count', v_physical,
    'cancelled_count', v_cancelled,
    'annex_b_triggered', v_annex,
    'today_count', v_today,
    'by_status', jsonb_build_array(
      jsonb_build_object('status', 'ISSUED', 'count', v_issued),
      jsonb_build_object('status', 'PAID', 'count', v_paid),
      jsonb_build_object('status', 'PAID_PHYSICAL', 'count', v_physical),
      jsonb_build_object('status', 'CANCELLED', 'count', v_cancelled)
    ),
    'by_category', (
      select coalesce(jsonb_agg(jsonb_build_object(
          'category_number', c.category_number,
          'name_en', c.name_en,
          'name_am', c.name_am,
          'count', coalesce(x.cnt, 0),
          'collected', coalesce(x.collected, 0),
          'outstanding', coalesce(x.outstanding, 0)
        ) order by c.category_number), '[]'::jsonb)
      from public.penalty_categories c
      left join (
        select p.category_id,
               count(*) as cnt,
               sum(p.amount) filter (where p.status in ('PAID', 'PAID_PHYSICAL')) as collected,
               sum(p.amount) filter (where p.status = 'ISSUED') as outstanding
        from public.penalties p
        group by p.category_id
      ) x on x.category_id = c.id
    ),
    'by_officer', (
      select coalesce(jsonb_agg(row_to_json(t)::jsonb order by t.total desc, t.full_name), '[]'::jsonb)
      from (
        select pr.id as officer_id, pr.full_name,
               count(p.id) as total,
               coalesce(sum(p.amount) filter (where p.status in ('PAID', 'PAID_PHYSICAL')), 0) as collected
        from public.profiles pr
        join public.penalties p on p.officer_id = pr.id
        group by pr.id, pr.full_name
        order by total desc
        limit 10
      ) t
    ),
    'daily', (
      select coalesce(jsonb_agg(jsonb_build_object(
          'day', to_char(d.day, 'YYYY-MM-DD'),
          'label', to_char(d.day, 'Mon DD'),
          'count', coalesce(x.cnt, 0),
          'collected', coalesce(x.collected, 0)
        ) order by d.day), '[]'::jsonb)
      from generate_series(current_date - 29, current_date, interval '1 day') as d(day)
      left join (
        select penalty_date,
               count(*) as cnt,
               sum(amount) filter (where status in ('PAID', 'PAID_PHYSICAL')) as collected
        from public.penalties
        where penalty_date >= current_date - 29
        group by penalty_date
      ) x on x.penalty_date = d.day::date
    ),
    'monthly', (
      select coalesce(jsonb_agg(jsonb_build_object(
          'month', to_char(m.month, 'YYYY-MM'),
          'label', to_char(m.month, 'Mon YYYY'),
          'count', coalesce(x.cnt, 0),
          'collected', coalesce(x.collected, 0)
        ) order by m.month), '[]'::jsonb)
      from generate_series(date_trunc('month', current_date) - interval '11 months', date_trunc('month', current_date), interval '1 month') as m(month)
      left join (
        select date_trunc('month', penalty_date) as month,
               count(*) as cnt,
               sum(amount) filter (where status in ('PAID', 'PAID_PHYSICAL')) as collected
        from public.penalties
        where penalty_date >= date_trunc('month', current_date) - interval '11 months'
        group by 1
      ) x on x.month = m.month
    )
  );
end;
$$;

revoke all on function public.admin_dashboard_stats() from public;
grant execute on function public.admin_dashboard_stats() to authenticated;
