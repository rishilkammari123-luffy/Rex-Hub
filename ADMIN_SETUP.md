# REX HUB public access and admin setup

## Public website

- Website: https://rishilkammari123-luffy.github.io/Rex-Hub/
- Supabase project: `rex-hub` (Mumbai region, `ap-south-1`)
- Supabase project reference: `ymutnoqsrsrnytuxtsqs`

**Visitors do not need accounts.** Anyone can open the site and browse approved notes, subjects, keywords, flashcards and quizzes. The Study Planner saves privately in that visitor's browser.

The **Admin sign in** option is separate. It is only for the site owner to manage the shared learning library. Visitors should not need to register or sign in to study.

## Roles and publishing rules

- **Owner admin:** Can approve, reject, publish, edit and remove shared material, and grant or revoke contributor permissions.
- **Visitor:** Can read approved shared material without an account. Cannot add, edit or delete shared content.
- **Permitted contributor:** A specifically authorised account may submit notes, keywords, flashcards and quiz questions as pending drafts. Drafts do not appear in the approved library until the owner admin approves them.

These rules are enforced by database permissions and Row Level Security, not just by hiding website controls. New accounts receive the `student` role by default.

## Live access controls

- Anonymous read is enabled for approved rows in `study_resources` and `community_content`.
- Anonymous insert, update and delete access is not granted.
- Resource files remain in a private Storage bucket. Visitors can request a short-lived signed download URL only for a file linked to an approved resource.
- Uploads and content changes require an authenticated, authorised account.
- The frontend uses the project's **publishable** key. Never add a Supabase `service_role` or secret key to the repository.

## First-time owner setup

1. In Supabase Dashboard, open **Authentication → URL Configuration**.
2. Set **Site URL** to `https://rishilkammari123-luffy.github.io/Rex-Hub/`.
3. Add that same URL to **Redirect URLs**.
4. Open the live website and choose **Admin sign in** → **Create account** to create the owner's account. Use an email address you can access; complete the confirmation step if Supabase asks for it.
5. Sign in. Open **Settings** and use **Activate owner admin** with the one-time setup code supplied privately to the project owner.
6. Once activated, the Admin Panel becomes available. Normal visitors continue to browse without signing in.

The bootstrap claim is single-use, expires after seven days, and only works while there is no existing admin. Do not share the code. Rotate it from the Supabase SQL Editor if it expires or is lost.

## Admin panel

After owner activation, the Admin Panel can review pending resource and community submissions, approve or reject drafts, and manage contributor permissions. Do not grant contributor access unless you trust the account to submit material for review.

## Important safeguards

- Public visitors never need to register.
- A new registration never becomes admin automatically.
- Students cannot change their own role or grant themselves contributor access.
- Contributors can only submit pending content; only the owner admin can publish it.
- Uploaded files use a private Storage bucket and are governed by Storage policies.
- Never put a Supabase `service_role` key, database password, setup code, or other secret in browser code, GitHub, screenshots, or public messages.
