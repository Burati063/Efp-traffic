-- Explicit grants for the service role.
-- Newer Supabase projects do not give service_role DML privileges on tables
-- created in the public schema. Edge Functions and the demo bootstrap script
-- use the service role for database access, so grant the needed privileges.
-- RLS policies are still bypassed by service_role as before.

grant select, insert, update, delete on all tables in schema public to service_role;
grant usage, select on all sequences in schema public to service_role;
grant execute on all functions in schema public to service_role;
