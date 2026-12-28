-- Fix citizen visibility of their own penalties and payments.
-- The previous policies ran an EXISTS subquery on public.drivers, which is
-- subject to the drivers RLS policy (staff only), so a citizen never matched.
-- Security-definer helpers run with the owner's rights and close that gap.

create or replace function public.current_user_owns_driver(p_driver_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(
    public.current_user_role() = 'citizen'
    and exists (
      select 1
      from public.drivers d
      where d.id = p_driver_id
        and d.phone = public.current_user_phone()
    ),
    false
  );
$$;

create or replace function public.current_user_owns_penalty(p_penalty_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(
    public.current_user_role() = 'citizen'
    and exists (
      select 1
      from public.penalties p
      join public.drivers d on d.id = p.driver_id
      where p.id = p_penalty_id
        and d.phone = public.current_user_phone()
    ),
    false
  );
$$;

revoke all on function public.current_user_owns_driver(uuid) from public;
revoke all on function public.current_user_owns_penalty(uuid) from public;
grant execute on function public.current_user_owns_driver(uuid) to authenticated;
grant execute on function public.current_user_owns_penalty(uuid) to authenticated;

drop policy if exists "penalties_select_by_role" on public.penalties;
create policy "penalties_select_by_role"
on public.penalties for select to authenticated
using (
  (public.current_user_role() = 'officer' and officer_id = auth.uid())
  or public.has_staff_access()
  or public.current_user_owns_driver(driver_id)
);

drop policy if exists "payments_select" on public.payments;
create policy "payments_select"
on public.payments for select to authenticated
using (
  public.has_staff_access()
  or (
    public.current_user_role() = 'officer'
    and exists (
      select 1 from public.penalties p
      where p.id = payments.penalty_id and p.officer_id = auth.uid()
    )
  )
  or public.current_user_owns_penalty(penalty_id)
);
