-- Create profile rows for users who existed before the profile trigger was installed.
-- Idempotent: running again does not overwrite existing customer profile data.
insert into public.profiles (user_id, display_name)
select
  u.id,
  nullif(trim(coalesce(u.raw_user_meta_data ->> 'full_name', '')), '')
from auth.users u
on conflict (user_id) do nothing;
