-- Never allow a resource owner to substitute another user's storage path.
-- Pending files are readable by their actual storage owner; published files
-- are readable by signed-in users through an approved catalogue record.
drop policy if exists "Read approved Rex Hub files or own files or admin" on storage.objects;
create policy "Read approved Rex Hub files or own files or admin"
  on storage.objects for select to authenticated
  using (
    bucket_id = 'rex-hub-resources'
    and (
      (select app_private.is_admin())
      or owner_id = (select auth.uid())::text
      or exists (
        select 1 from public.study_resources sr
        where sr.storage_path = storage.objects.name
          and sr.moderation_status = 'approved'
      )
    )
  );
