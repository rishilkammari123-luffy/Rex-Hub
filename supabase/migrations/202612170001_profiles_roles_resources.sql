-- REX HUB base schema with non-exposed authorization helpers.
create schema if not exists app_private;
revoke all on schema app_private from public, anon, authenticated;
grant usage on schema app_private to authenticated;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'Student' check (char_length(display_name) <= 60),
  role text not null default 'student' check (role in ('student', 'admin')),
  created_at timestamptz not null default now()
);
create index if not exists profiles_role_idx on public.profiles(role);
alter table public.profiles enable row level security;

create or replace function app_private.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles p
    where p.id = (select auth.uid()) and p.role = 'admin'
  );
$$;
revoke all on function app_private.is_admin() from public, anon;
grant execute on function app_private.is_admin() to authenticated;

create or replace function app_private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name, role)
  values (
    new.id,
    coalesce(nullif(new.raw_user_meta_data ->> 'display_name', ''), 'Student'),
    'student'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;
revoke all on function app_private.handle_new_user() from public, anon, authenticated;
drop trigger if exists on_auth_user_created_rex_hub on auth.users;
create trigger on_auth_user_created_rex_hub
  after insert on auth.users
  for each row execute function app_private.handle_new_user();

drop policy if exists "Read own profile or admin" on public.profiles;
create policy "Read own profile or admin"
  on public.profiles for select to authenticated
  using (id = (select auth.uid()) or (select app_private.is_admin()));

drop policy if exists "Update own display name" on public.profiles;
create policy "Update own display name"
  on public.profiles for update to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

revoke all on public.profiles from anon, authenticated;
grant select on public.profiles to authenticated;
grant update (display_name) on public.profiles to authenticated;

create table if not exists public.study_resources (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  title text not null check (char_length(trim(title)) between 1 and 140),
  subject text not null check (char_length(trim(subject)) between 1 and 60),
  stage text not null check (char_length(trim(stage)) between 1 and 40),
  chapter text not null check (char_length(trim(chapter)) between 1 and 100),
  description text not null default '' check (char_length(description) <= 1000),
  storage_path text,
  moderation_status text not null default 'pending'
    check (moderation_status in ('pending', 'approved', 'rejected')),
  created_at timestamptz not null default now()
);
create index if not exists study_resources_status_created_idx
  on public.study_resources(moderation_status, created_at desc);
create index if not exists study_resources_owner_idx
  on public.study_resources(owner_id, created_at desc);
alter table public.study_resources enable row level security;
revoke all on public.study_resources from anon, authenticated;
grant select, insert, update, delete on public.study_resources to authenticated;

drop policy if exists "Read approved resources or own resources or admin" on public.study_resources;
create policy "Read approved resources or own resources or admin"
  on public.study_resources for select to authenticated
  using (
    moderation_status = 'approved'
    or owner_id = (select auth.uid())
    or (select app_private.is_admin())
  );

drop policy if exists "Admins create resources" on public.study_resources;
create policy "Admins create resources"
  on public.study_resources for insert to authenticated
  with check ((select app_private.is_admin()) and owner_id = (select auth.uid()));

drop policy if exists "Admins manage resource moderation" on public.study_resources;
create policy "Admins manage resource moderation"
  on public.study_resources for update to authenticated
  using ((select app_private.is_admin()))
  with check ((select app_private.is_admin()));

drop policy if exists "Owner removes own pending or rejected resources; admin removes any" on public.study_resources;
create policy "Owner removes own pending or rejected resources; admin removes any"
  on public.study_resources for delete to authenticated
  using (
    (select app_private.is_admin())
    or (owner_id = (select auth.uid()) and moderation_status in ('pending', 'rejected'))
  );
