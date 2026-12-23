create table if not exists public.cloud_resources (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  project_id uuid references public.api_projects(id) on delete set null,
  resource_type text not null check (resource_type in ('app_hosting','container','virtual_machine','managed_database','object_storage','network')),
  name text not null check (char_length(name) between 2 and 80),
  region text not null default 'provider-selected' check (char_length(region) <= 100),
  configuration jsonb not null default '{}'::jsonb,
  status text not null default 'requested' check (status in ('requested','awaiting_provider','provisioning','active','failed','cancelled')),
  provider text,
  provider_resource_id text,
  failure_reason text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint cloud_resources_provider_pair check ((provider is null and provider_resource_id is null) or (provider is not null and provider_resource_id is not null))
);
create index if not exists cloud_resources_user_created_idx on public.cloud_resources(user_id, created_at desc);
create index if not exists cloud_resources_status_idx on public.cloud_resources(status, created_at);
alter table public.cloud_resources enable row level security;
drop policy if exists "Users can view own cloud resources" on public.cloud_resources;
create policy "Users can view own cloud resources" on public.cloud_resources for select to authenticated using (auth.uid() = user_id);
revoke all on public.cloud_resources from anon, authenticated;
grant select on public.cloud_resources to authenticated;

create table if not exists public.cloud_resource_events (
  id uuid primary key default gen_random_uuid(),
  resource_id uuid not null references public.cloud_resources(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  event_type text not null check (event_type in ('requested','cancelled','provider_attached','provisioning_started','activated','failed')),
  message text not null check (char_length(message) between 1 and 500),
  created_at timestamptz not null default now()
);
create index if not exists cloud_resource_events_resource_created_idx on public.cloud_resource_events(resource_id, created_at);
alter table public.cloud_resource_events enable row level security;
drop policy if exists "Users can view own cloud resource events" on public.cloud_resource_events;
create policy "Users can view own cloud resource events" on public.cloud_resource_events for select to authenticated using (auth.uid() = user_id);
revoke all on public.cloud_resource_events from anon, authenticated;
grant select on public.cloud_resource_events to authenticated;
comment on table public.cloud_resources is 'LXPHERE Cloud resource control-plane registry. A requested row is not a provisioned infrastructure resource.';
comment on table public.cloud_resource_events is 'Append-only lifecycle event history for LXPHERE Cloud resource requests.';
