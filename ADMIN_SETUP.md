# REX HUB admin and contribution permissions

## Live project

- Website: https://rishilkammari123-luffy.github.io/Rex-Hub/
- Supabase project: `rex-hub` (Mumbai region, `ap-south-1`)
- Supabase project reference: `ymutnoqsrsrnytuxtsqs`

The frontend already uses the Supabase JavaScript client with the project's **publishable** key. A publishable key is intended for browser use; never add a Supabase `service_role` or secret key to this repository.

## Roles and publishing rules

- **Admin:** Can approve, reject, publish, edit and remove shared material, and grant or revoke contributor permissions.
- **Student:** Can read approved shared material and cannot submit to the shared library.
- **Permitted contributor:** May submit notes, keywords, flashcards and quiz questions as pending drafts. Drafts do not appear in the approved library until an admin approves them.

These rules are enforced by database permissions and Row Level Security, not just by hiding website controls. New accounts receive the `student` role by default.

## First-time owner setup

1. In Supabase Dashboard, open **Authentication → URL Configuration**.
2. Set **Site URL** to `https://rishilkammari123-luffy.github.io/Rex-Hub/`.
3. Add that same URL to **Redirect URLs** (or use the matching GitHub Pages path wildcard if you later add routes).
4. Open the live website and create your own account. Use an email address you can access; complete the confirmation step if Supabase asks for it.
5. Sign in, open **Settings**, and use the **Activate owner admin** field with the one-time setup code supplied privately to the project owner.
6. Once activated, the Admin panel becomes available for this account.

The bootstrap claim is single-use, expires after seven days, and only works while there is no existing admin. Do not share the code. If it expires or is lost, rotate it from the Supabase SQL Editor rather than committing it to GitHub.

## Admin panel

After owner activation, the Admin panel can review pending resource and community submissions, approve or reject drafts, and manage contributor permissions. Do not grant contributor access unless you trust the account to submit material for review.

## Important safeguards

- A new registration never becomes admin automatically.
- Students cannot change their own role or grant themselves contributor access.
- Contributors can only submit pending content; only an admin can publish it.
- Uploaded files use a private storage bucket and are governed by storage policies.
- Never put a Supabase `service_role` key, database password, or other secret in browser code, GitHub, screenshots, or public messages.
