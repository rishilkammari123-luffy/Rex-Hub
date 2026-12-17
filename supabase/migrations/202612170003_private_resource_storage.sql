-- REX HUB: private resource file storage
-- Apply after migrations 202612170001 and 202612170002.
-- Uploads require admin or explicit contributor permission. Only approved resources
-- are readable to other signed-in students. All files remain in a private bucket.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'rex-hub-resources',
  'rex-hub-resources',
  false,
  20971520,
  array[
    'application/pdf',
    'application/msword',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'image/png',
    'image/jpeg',
    'text/plain'
  ]
)
on conflict (id) do update
set public = false,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Read approved Rex Hub files or own files or admin" on storage.objects;
create policy "Read approved Rex Hub files or own files or admin"
  on storage.objects for select
  to authenticated
  using (
    bucket_id = 'rex-hub-resources'
    and (
      public.is_admin()
      or exists (
        select 1
        from public.study_resources sr
        where sr.storage_path = storage.objects.name
          and (sr.moderation_status = 'approved' or sr.owner_id = auth.uid())
      )
    )
  );

drop policy if exists "Only admins or permitted contributors upload Rex Hub files" on storage.objects;
create policy "Only admins or permitted contributors upload Rex Hub files"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'rex-hub-resources'
    and split_part(name, '/', 1) = auth.uid()::text
    and public.can_contribute()
  );

drop policy if exists "Only admins replace Rex Hub files" on storage.objects;
create policy "Only admins replace Rex Hub files"
  on storage.objects for update
  to authenticated
  using (
    bucket_id = 'rex-hub-resources'
    and public.is_admin()
  )
  with check (
    bucket_id = 'rex-hub-resources'
    and public.is_admin()
  );

drop policy if exists "Admins or owners of unapproved Rex Hub files can delete" on storage.objects;
create policy "Admins or owners of unapproved Rex Hub files can delete"
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'rex-hub-resources'
    and (
      public.is_admin()
      or (
        split_part(name, '/', 1) = auth.uid()::text
        and exists (
          select 1
          from public.study_resources sr
          where sr.storage_path = storage.objects.name
            and sr.owner_id = auth.uid()
            and sr.moderation_status in ('pending', 'rejected')
        )
      )
    )
  );
