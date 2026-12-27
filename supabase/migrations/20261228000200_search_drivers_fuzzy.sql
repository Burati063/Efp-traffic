-- Fuzzy driver search for the police app (Automatic Mode).
-- Only real matches are returned (name, licence number, phone or close typo),
-- and Ethiopian phone numbers work in local (0911...) or +251... format.

create or replace function public.search_drivers(p_query text)
returns setof public.drivers
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_query text := trim(coalesce(p_query, ''));
  v_like text;
  v_digits text;
  v_phone text := '';
begin
  if not public.is_active_user() or not public.has_officer_access() then
    raise exception 'NOT_AUTHORIZED' using errcode = '42501';
  end if;

  if length(v_query) < 2 then
    return;
  end if;

  -- Escape LIKE wildcards so a query like "AA_10" is matched literally.
  v_like := '%' || replace(replace(replace(v_query, '\', '\\'), '%', '\%'), '_', '\_') || '%';

  -- Normalize a phone query to the +251... format stored in drivers.phone.
  v_digits := regexp_replace(v_query, '[^0-9]', '', 'g');
  if length(v_digits) >= 4 then
    if left(v_digits, 3) = '251' then
      v_phone := '+' || v_digits;
    elsif left(v_digits, 1) = '0' then
      v_phone := '+251' || substr(v_digits, 2);
    elsif length(v_digits) >= 9 then
      v_phone := '+251' || v_digits;
    end if;
  end if;

  return query
  select d.*
  from public.drivers d
  where d.full_name ilike v_like
     or d.licence_number ilike v_like
     or (v_phone <> '' and d.phone like v_phone || '%')
     or similarity(d.full_name, v_query) >= 0.25
     or word_similarity(v_query, d.full_name) >= 0.55
     or similarity(d.licence_number, v_query) >= 0.4
  order by greatest(
      case when d.licence_number ilike v_like then 1.0 else 0.0 end,
      case when v_phone <> '' and d.phone like v_phone || '%' then 1.0 else 0.0 end,
      case when d.full_name ilike v_like then 1.0 else 0.0 end,
      similarity(d.full_name, v_query),
      word_similarity(v_query, d.full_name),
      similarity(d.licence_number, v_query)
    ) desc,
    d.full_name asc
  limit 25;
end;
$$;

revoke all on function public.search_drivers(text) from public;
grant execute on function public.search_drivers(text) to authenticated;
