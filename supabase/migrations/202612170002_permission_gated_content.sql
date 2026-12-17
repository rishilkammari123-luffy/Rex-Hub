-- REX HUB: permission-gated contributions
-- Apply after 202612170001_profiles_roles_resources.sql.
-- No student can add shared content unless an admin has granted contributor access.
-- Contributors can submit drafts; only admins can approve/publish or edit shared content.

create table if not exists public.content_permissions (
  user_id uuid primary key references auth.users(id) on delete cascade,
  granted_by uuid not null references auth.users(id),
  can_contribute boolean not null default true,
  granted_at timestamptz not null default now(),
  note text check (note is null or char_length(note) <= 300)
);

alter table public.content_permissions enable row level security;
revoke all on public.content_permissions from anon, authenticated;
grant select, insert, update, delete on public.content_permissions to authenticated;

drop policy if exists "Read own contribution permission or admin" on public.content_permissions;
create policy "Read own contribution permission or admin"
  on public.content_permissions for select
  to authenticated
  using (user_id = auth.uid() or public.is_admin());

drop policy if exists "Admins grant contribution permission" on public.content_permissions;
create policy "Admins grant contribution permission"
  on public.content_permissions for insert
  to authenticated
  with check (public.is_admin());

drop policy if exists "Admins change contribution permission" on public.content_permissions;
create policy "Admins change contribution permission"
  on public.content_permissions for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "Admins revoke contribution permission" on public.content_permissions;
create policy "Admins revoke contribution permission"
  on public.content_permissions for delete
  to authenticated
  using (public.is_admin());

create or replace function public.can_contribute()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select
    public.is_admin()
    or exists (
      select 1
      from public.content_permissions cp
      where cp.user_id = auth.uid()
        and cp.can_contribute = true
    );
$$;

revoke all on function public.can_contribute() from public;
grant execute on function public.can_contribute() to authenticated;

-- Replace the earlier policy that allowed every signed-in student to submit a
-- pending resource. A student now needs a permission record granted by an admin.
drop policy if exists "Students submit own resources for review" on public.study_resources;
drop policy if exists "Permitted contributors submit resources for review" on public.study_resources;
create policy "Permitted contributors submit resources for review"
  on public.study_resources for insert
  to authenticated
  with check (
    public.is_admin()
    or (
      owner_id = auth.uid()
      and moderation_status = 'pending'
      and public.can_contribute()
    )
  );

-- Shared keyword, flashcard and quiz content is stored here. Personal study
-- notes/cards may stay in browser storage; this table is the shared catalogue.
create table if not exists public.community_content (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  content_type text not null
    check (content_type in ('keyword', 'flashcard', 'quiz')),
  title text not null check (char_length(trim(title)) between 1 and 160),
  content jsonb not null default '{}'::jsonb,
  moderation_status text not null default 'pending'
    check (moderation_status in ('pending', 'approved', 'rejected')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists community_content_status_type_idx
  on public.community_content(moderation_status, content_type, created_at desc);
create index if not exists community_content_owner_idx
  on public.community_content(owner_id, created_at desc);

alter table public.community_content enable row level security;
revoke all on public.community_content from anon, authenticated;
grant select, insert, update, delete on public.community_content to authenticated;

drop policy if exists "Read approved community content or own or admin" on public.community_content;
create policy "Read approved community content or own or admin"
  on public.community_content for select
  to authenticated
  using (
    moderation_status = 'approved'
    or owner_id = auth.uid()
    or public.is_admin()
  );

drop policy if exists "Permitted contributors submit drafts" on public.community_content;
create policy "Permitted contributors submit drafts"
  on public.community_content for insert
  to authenticated
  with check (
    public.is_admin()
    or (
      owner_id = auth.uid()
      and moderation_status = 'pending'
      and public.can_contribute()
    )
  );

drop policy if exists "Only admins approve or edit community content" on public.community_content;
create policy "Only admins approve or edit community content"
  on public.community_content for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "Admins or owners remove unapproved community content" on public.community_content;
create policy "Admins or owners remove unapproved community content"
  on public.community_content for delete
  to authenticated
  using (
    public.is_admin()
    or (owner_id = auth.uid() and moderation_status in ('pending', 'rejected'))
  );

-- Admin-only resource approval/editing remains in force. Contributors cannot
-- change their own submission from pending to approved.
