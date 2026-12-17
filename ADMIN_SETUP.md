# REX HUB admin and contribution permissions

## Current GitHub access
The connected GitHub account `rishilkammari123-luffy` already has administrator permissions on the `Rex-Hub` repository. This lets the repository owner manage source code and deployments.

GitHub repository-admin access is separate from the admin role inside the REX HUB website.

## How contribution access will work
- **Admin:** Can publish, edit, approve, reject and remove shared content. Can grant and revoke contributor access.
- **Student:** Can view approved shared content. Cannot add to the shared library.
- **Permitted contributor:** Only students whom an admin has explicitly granted permission can submit notes, keywords, flashcards or quiz content. Submissions stay pending and are not visible in the approved library until an admin approves them.

No student can grant themselves permission or approve their own content. These checks are enforced by Supabase Row Level Security, not just by hiding website buttons.

## Setup required before website roles work
The live website is currently a static browser prototype. It does not yet have Supabase authentication or a connected database, so website-admin login and shared contribution controls are not active yet. Browser-only items in the current prototype remain private to that browser; they are not additions to a shared library.

1. Create a Supabase project.
2. Run `supabase/migrations/202612170001_profiles_roles_resources.sql` in the Supabase SQL Editor.
3. Run `supabase/migrations/202612170002_permission_gated_content.sql` in the SQL Editor.
4. Connect Supabase Auth and the public project URL/key to the REX HUB frontend.
5. Sign in once with the owner's account and copy that user's UUID from Supabase Authentication → Users.
6. Promote the owner account using the SQL below, replacing the placeholder with the real UUID:

```sql
update public.profiles
set role = 'admin'
where id = 'PASTE_OWNER_AUTH_USER_UUID_HERE'::uuid;
```

Only the trusted Supabase project owner should run this promotion. Never put the Supabase `service_role` key in browser code or commit it to GitHub.

## Grant contribution permission

Once the owner has been promoted to admin, run this statement in the Supabase SQL Editor to grant one student permission to submit shared content:

```sql
insert into public.content_permissions (user_id, granted_by, can_contribute, note)
values (
  'PASTE_STUDENT_AUTH_USER_UUID_HERE'::uuid,
  'PASTE_ADMIN_AUTH_USER_UUID_HERE'::uuid,
  true,
  'Approved contributor'
)
on conflict (user_id) do update
set granted_by = excluded.granted_by,
    can_contribute = true,
    granted_at = now(),
    note = excluded.note;
```

To revoke that student's permission:

```sql
update public.content_permissions
set can_contribute = false
where user_id = 'PASTE_STUDENT_AUTH_USER_UUID_HERE'::uuid;
```

## Important safeguards
- New accounts are students by default.
- A student's role cannot be changed through the public website.
- Students without contributor access cannot insert shared notes, keywords, flashcards or quizzes.
- Contributors can only submit pending drafts.
- Only admins can approve, publish, edit or change moderation status.
- Storage bucket policies must also be configured before accepting cloud uploads.
- Never expose service-role credentials in client-side code.
