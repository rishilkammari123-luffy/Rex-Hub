-- REX HUB requires authenticated student accounts.
-- Approved resources are visible to signed-in users under the policies in
-- 202612170001 and 202612170002. Uploaded files remain in a private bucket.
-- Deliberately do not grant anonymous access to catalogue rows or storage.
revoke all on public.study_resources from anon;
revoke all on public.community_content from anon;
drop policy if exists "Public can read approved study resources" on public.study_resources;
drop policy if exists "Public can read approved community content" on public.community_content;
drop policy if exists "Public can request approved Rex Hub files" on storage.objects;
