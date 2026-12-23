-- LXPHERE Cloud profile extension and API credential management
alter table public.profiles
  add column if not exists bio text,
  add column if not exists company_name text,
  add column if not exists website text;

create table if not exists public.api_projects (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null check (char_length(name) between 2 and 80),
  description text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.api_projects enable row level security;
drop policy if exists "Users can view own API projects" on public.api_projects;
create policy "Users can view own API projects" on public.api_projects for select to authenticated using ((select auth.uid()) = user_id);
drop policy if exists "Users can create own API projects" on public.api_projects;
create policy "Users can create own API projects" on public.api_projects for insert to authenticated with check ((select auth.uid()) = user_id);
drop policy if exists "Users can update own API projects" on public.api_projects;
create policy "Users can update own API projects" on public.api_projects for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
drop policy if exists "Users can delete own API projects" on public.api_projects;
create policy "Users can delete own API projects" on public.api_projects for delete to authenticated using ((select auth.uid()) = user_id);

create table if not exists public.api_keys (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  project_id uuid not null references public.api_projects(id) on delete cascade,
  name text not null check (char_length(name) between 2 and 80),
  key_prefix text not null,
  key_hash text not null unique,
  last_used_at timestamptz,
  revoked_at timestamptz,
  created_at timestamptz not null default now()
);
alter table public.api_keys enable row level security;
drop policy if exists "Users can view own API keys" on public.api_keys;
create policy "Users can view own API keys" on public.api_keys for select to authenticated using ((select auth.uid()) = user_id);
drop policy if exists "Users can create own API keys" on public.api_keys;
create policy "Users can create own API keys" on public.api_keys for insert to authenticated with check ((select auth.uid()) = user_id and exists (select 1 from public.api_projects p where p.id = project_id and p.user_id = (select auth.uid())));
drop policy if exists "Users can revoke own API keys" on public.api_keys;
create policy "Users can revoke own API keys" on public.api_keys for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

grant select, insert, update, delete on public.api_projects to authenticated;
grant select, insert, update on public.api_keys to authenticated;
