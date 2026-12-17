-- REX HUB: public read access to approved catalogue entries only.
-- Keep all writes behind authenticated admin/contributor RLS policies.

grant select on public.study_resources to anon, authenticated;
drop policy if exists "Public can read approved study resources" on public.study_resources;
create policy "Public can read approved study resources"
  on public.study_resources for select
  to anon
  using (moderation_status = 'approved');

grant select on public.community_content to anon, authenticated;
drop policy if exists "Public can read approved community content" on public.community_content;
create policy "Public can read approved community content"
  on public.community_content for select
  to anon
  using (moderation_status = 'approved');

-- The storage bucket remains private. Signed download URLs can only be
-- requested for objects belonging to approved published resources.
grant select on storage.objects to anon, authenticated;
drop policy if exists "Public can request approved Rex Hub files" on storage.objects;
create policy "Public can request approved Rex Hub files"
  on storage.objects for select
  to anon
  using (
    bucket_id = 'rex-hub-resources'
    and exists (
      select 1
      from public.study_resources sr
      where sr.storage_path = storage.objects.name
        and sr.moderation_status = 'approved'
    )
  );
