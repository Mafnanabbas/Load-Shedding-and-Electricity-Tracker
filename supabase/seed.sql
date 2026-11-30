-- ===========================================================================
-- Seed data for the Load Shedding & Electricity Tracker
-- Loaded automatically by `supabase db reset` / `supabase start`
-- (see [db.seed] sql_paths in supabase/config.toml)
--
-- * Runs as the `postgres` role, which bypasses RLS - no policy conflicts.
-- * Foreign keys are resolved by natural keys (name / email), so the seed
--   does not assume ids 1, 2, ...
-- * password_hash values are placeholders: replace them with real
--   bcrypt / argon2 hashes before using these accounts to log in.
-- ===========================================================================

-- 1 substation ---------------------------------------------------------------
insert into public.substations (name, location, capacity_mw)
values ('North Grid Substation', 'Industrial Estate, Sector 7', 120.0);

-- 2 areas (both fed by the substation above) ---------------------------------
insert into public.areas (substation_id, area_name, city, zip_code, latitude, longitude, description)
select s.substation_id, v.area_name, v.city, v.zip_code, v.latitude, v.longitude, v.description
from (values
  ('Zone A - Residential', 'Karachi', '75500', 24.8607, 67.0011,
   'Residential block on feeder 1 - stage 1 load shedding'),
  ('Zone B - Commercial',  'Karachi', '74000', 24.9056, 67.0822,
   'Commercial district on feeder 2 - stage 2 load shedding')
) as v (area_name, city, zip_code, latitude, longitude, description)
cross join public.substations s
where s.name = 'North Grid Substation';

-- 1 admin user + 1 consumer user ---------------------------------------------
insert into public.users (area_id, name, email, phone_number, password_hash, role, is_active)
select a.area_id, v.name, v.email, v.phone_number, v.password_hash, v.role, true
from (values
  ('Zone A - Residential', 'Ayesha Admin',
   'admin@tracker.local', '+92-300-0000001',
   '$2b$12$REPLACE_ME_ADMIN_PLAINTEXT_PASSWORD_HASH___________', 'admin'),
  ('Zone B - Commercial',  'Bilal Consumer',
   'consumer@tracker.local', '+92-300-0000002',
   '$2b$12$REPLACE_ME_CONSUMER_PLAINTEXT_PASSWORD_HASH________', 'consumer')
) as v (area_name, name, email, phone_number, password_hash, role)
join public.areas a on a.area_name = v.area_name;

-- 1 schedule created by the admin --------------------------------------------
insert into public.schedules
  (area_id, created_by_admin_id, schedule_date, start_time, end_time,
   duration_minutes, status, recurrence)
select a.area_id,
       u.user_id,
       current_date + 1,
       time '09:00',
       time '11:00',
       120,
       'scheduled',
       'none'
from public.areas a
join public.users u on u.email = 'admin@tracker.local'
where a.area_name = 'Zone A - Residential';
