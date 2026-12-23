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

-- API usage tracking, per-key rate limits, and lookup indexes
create index if not exists api_projects_user_created_idx on public.api_projects(user_id, created_at desc);
create index if not exists api_keys_user_created_idx on public.api_keys(user_id, created_at desc);
create index if not exists api_keys_project_idx on public.api_keys(project_id);
alter table public.api_keys add column if not exists rate_limit_per_minute integer not null default 120 check (rate_limit_per_minute between 1 and 10000);

create table if not exists public.api_usage_events (
 id uuid primary key default gen_random_uuid(),
 api_key_id uuid references public.api_keys(id) on delete set null,
 project_id uuid references public.api_projects(id) on delete set null,
 user_id uuid references auth.users(id) on delete set null,
 action text not null,
 status_code integer not null,
 created_at timestamptz not null default now()
);
create index if not exists api_usage_events_user_created_idx on public.api_usage_events(user_id, created_at desc);
create index if not exists api_usage_events_project_created_idx on public.api_usage_events(project_id, created_at desc);
create index if not exists api_usage_events_key_created_idx on public.api_usage_events(api_key_id, created_at desc);
alter table public.api_usage_events enable row level security;
drop policy if exists "Users can view own API usage" on public.api_usage_events;
create policy "Users can view own API usage" on public.api_usage_events
 for select to authenticated using ((select auth.uid()) = user_id);
revoke all on public.api_usage_events from anon, authenticated;
grant select on public.api_usage_events to authenticated;

-- Customer support requests with per-account isolation
create table if not exists public.support_tickets (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 email text not null,
 category text not null check (char_length(category) between 2 and 60),
 subject text not null check (char_length(subject) between 3 and 120),
 message text not null check (char_length(message) between 10 and 4000),
 status text not null default 'open' check (status in ('open','in_progress','resolved','closed')),
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create index if not exists support_tickets_user_created_idx on public.support_tickets(user_id,created_at desc);
alter table public.support_tickets enable row level security;
drop policy if exists "Customers can view their own support tickets" on public.support_tickets;
create policy "Customers can view their own support tickets" on public.support_tickets for select to authenticated using ((select auth.uid())=user_id);
drop policy if exists "Customers can create their own support tickets" on public.support_tickets;
create policy "Customers can create their own support tickets" on public.support_tickets for insert to authenticated with check ((select auth.uid())=user_id);
grant select,insert on public.support_tickets to authenticated;
