-- Automatically create a private profile row whenever an Auth user is created.
create or replace function public.handle_new_user_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  begin
    insert into public.profiles (user_id, username, display_name)
    values (
      new.id,
      nullif(trim(coalesce(new.raw_user_meta_data ->> 'username', '')), ''),
      nullif(trim(coalesce(new.raw_user_meta_data ->> 'full_name', '')), '')
    );
  exception when unique_violation then
    -- A username may already be taken; still create the customer's profile.
    insert into public.profiles (user_id, display_name)
    values (
      new.id,
      nullif(trim(coalesce(new.raw_user_meta_data ->> 'full_name', '')), '')
    )
    on conflict (user_id) do nothing;
  end;
  return new;
end;
$$;

revoke all on function public.handle_new_user_profile() from public;
revoke all on function public.handle_new_user_profile() from anon;
revoke all on function public.handle_new_user_profile() from authenticated;

drop trigger if exists on_auth_user_created_profile on auth.users;
create trigger on_auth_user_created_profile
after insert on auth.users
for each row execute function public.handle_new_user_profile();

create or replace function public.set_profile_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

revoke all on function public.set_profile_updated_at() from public;
revoke all on function public.set_profile_updated_at() from anon;
revoke all on function public.set_profile_updated_at() from authenticated;

drop trigger if exists set_profiles_updated_at on public.profiles;
create trigger set_profiles_updated_at
before update on public.profiles
for each row execute function public.set_profile_updated_at();
