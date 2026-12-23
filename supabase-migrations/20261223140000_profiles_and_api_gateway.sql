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

-- Atomic API-key rate limiting; called only by the Edge Function service role.
create or replace function public.consume_api_request(p_api_key_id uuid)
returns table(allowed boolean, used integer, rate_limit integer)
language plpgsql security definer set search_path = public
as $$
declare v_limit integer; v_project uuid; v_user uuid; v_used integer;
begin
 select k.rate_limit_per_minute,k.project_id,k.user_id into v_limit,v_project,v_user
 from public.api_keys k where k.id=p_api_key_id and k.revoked_at is null for update;
 if not found then return query select false,0,0; return; end if;
 select count(*)::integer into v_used from public.api_usage_events e
 where e.api_key_id=p_api_key_id and e.created_at>=now()-interval '1 minute';
 if v_used>=v_limit then
  insert into public.api_usage_events(api_key_id,project_id,user_id,action,status_code)
  values(p_api_key_id,v_project,v_user,'validate_key',429);
  return query select false,v_used,v_limit; return;
 end if;
 insert into public.api_usage_events(api_key_id,project_id,user_id,action,status_code)
 values(p_api_key_id,v_project,v_user,'validate_key',200);
 update public.api_keys set last_used_at=now() where id=p_api_key_id;
 return query select true,v_used+1,v_limit;
end; $$;
revoke all on function public.consume_api_request(uuid) from public,anon,authenticated;
grant execute on function public.consume_api_request(uuid) to service_role;

-- Restrict API credential writes to trusted Edge Functions.
create or replace function public.revoke_api_key(p_key_id uuid)
returns boolean language plpgsql security definer set search_path=public
as $$
begin
 update public.api_keys set revoked_at=now()
 where id=p_key_id and user_id=auth.uid() and revoked_at is null;
 return found;
end; $$;
revoke all on function public.revoke_api_key(uuid) from public,anon;
grant execute on function public.revoke_api_key(uuid) to authenticated;
drop policy if exists "Users can revoke own API keys" on public.api_keys;
revoke insert,update on public.api_keys from anon,authenticated;
grant select on public.api_keys to authenticated;

-- Final API key privilege model: customers may only select keys and set revoked_at.
drop function if exists public.revoke_api_key(uuid);
drop policy if exists "Users can revoke own API keys" on public.api_keys;
create policy "Users can revoke own API keys" on public.api_keys
 for update to authenticated using ((select auth.uid())=user_id)
 with check ((select auth.uid())=user_id);
revoke all on public.api_keys from anon,authenticated;
grant select on public.api_keys to authenticated;
grant update(revoked_at) on public.api_keys to authenticated;
revoke all on public.api_projects from anon;
grant select,insert,update,delete on public.api_projects to authenticated;
revoke all on public.api_usage_events from anon,authenticated;
grant select on public.api_usage_events to authenticated;
revoke all on public.support_tickets from anon,authenticated;
grant select,insert on public.support_tickets to authenticated;

-- Secure expiring file-sharing links
create table if not exists public.shared_links (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null references auth.users(id) on delete cascade,
 file_path text not null,
 recipient_email text,
 permission text not null default 'download' check (permission in ('view','download')),
 token_hash text not null unique,
 expires_at timestamptz not null default (now()+interval '7 days'),
 revoked_at timestamptz,
 created_at timestamptz not null default now()
);
create index if not exists shared_links_owner_created_idx on public.shared_links(owner_id,created_at desc);
create index if not exists shared_links_token_hash_idx on public.shared_links(token_hash);
alter table public.shared_links enable row level security;
drop policy if exists "Users can view own shared links" on public.shared_links;
create policy "Users can view own shared links" on public.shared_links for select to authenticated using ((select auth.uid())=owner_id);
drop policy if exists "Users can revoke own shared links" on public.shared_links;
create policy "Users can revoke own shared links" on public.shared_links for update to authenticated using ((select auth.uid())=owner_id) with check ((select auth.uid())=owner_id);
revoke all on public.shared_links from anon,authenticated;
grant select on public.shared_links to authenticated;
grant update(revoked_at) on public.shared_links to authenticated;

-- Account notifications and support-ticket event notifications
create table if not exists public.user_notifications (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references auth.users(id) on delete cascade,
 title text not null,
 body text not null,
 category text not null default 'account' check (category in ('account','security','developer','support','system')),
 read_at timestamptz,
 created_at timestamptz not null default now()
);
create index if not exists user_notifications_user_created_idx on public.user_notifications(user_id,created_at desc);
alter table public.user_notifications enable row level security;
drop policy if exists "Users can read own notifications" on public.user_notifications;
create policy "Users can read own notifications" on public.user_notifications for select to authenticated using ((select auth.uid())=user_id);
drop policy if exists "Users can mark own notifications read" on public.user_notifications;
create policy "Users can mark own notifications read" on public.user_notifications for update to authenticated using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
revoke all on public.user_notifications from anon,authenticated;
grant select on public.user_notifications to authenticated;
grant update(read_at) on public.user_notifications to authenticated;

create or replace function public.notify_new_support_ticket()
returns trigger language plpgsql security definer set search_path=public
as $$
begin
 insert into public.user_notifications(user_id,title,body,category)
 values(new.user_id,'Support request received','Your support request "'||new.subject||'" was submitted successfully.','support');
 return new;
end; $$;
revoke all on function public.notify_new_support_ticket() from public,anon,authenticated;
drop trigger if exists support_ticket_notification on public.support_tickets;
create trigger support_ticket_notification after insert on public.support_tickets
for each row execute function public.notify_new_support_ticket();

-- Ensure the support trigger function is not callable through the public RPC API.
revoke all on function public.notify_new_support_ticket() from public,anon,authenticated;
drop policy if exists "Users can create own API keys" on public.api_keys;


-- Profile and API function hardening (applied to the connected project)
alter table public.profiles add column if not exists company_logo_url text;
create unique index if not exists profiles_username_lower_unique on public.profiles (lower(username)) where username is not null and length(trim(username)) > 0;
update storage.buckets set file_size_limit=52428800 where id='lxphere-user-files';
revoke all on function public.consume_api_request(uuid) from public,anon,authenticated;
grant execute on function public.consume_api_request(uuid) to service_role;
revoke all on function public.handle_new_user_profile() from public,anon,authenticated;
revoke all on function public.notify_new_support_ticket() from public,anon,authenticated;
revoke all on function public.set_profile_updated_at() from public,anon,authenticated;
