# REX HUB — Cambridge Study Space

A responsive, dark-mode study dashboard for Cambridge learners.

## Features in this version
- Overview dashboard with resource, keyword, flashcard and planner stats
- Notes library with search, subject filtering, resource details and attached files
- Local attachment storage using IndexedDB; PDF, Word, image and text files up to 20 MB
- Download and remove controls for resources created by the current browser user
- Keyword vault with editable, student-created terms, definitions and examples
- Interactive sample quiz with answer feedback and score
- Flashcard studio with custom question/answer cards and flip navigation
- Study planner with saved tasks and completion tracking
- Display-name settings and community sharing guidelines
- Responsive purple, blue and navy design

## Run locally
Open `index.html` in a modern browser. No build step or package installation is required.

## Publish with GitHub Pages
1. Open the repository's **Settings → Pages**.
2. Under **Build and deployment**, set the source to **GitHub Actions** and save.
3. The workflow in `.github/workflows/deploy.yml` will publish the site after pushes to `main`.
4. After the workflow succeeds, the Pages URL appears in **Settings → Pages**.

## Current limitations
This is a front-end prototype. Notes, glossary entries, flashcards and planner tasks are stored in the current browser only. Attached files use IndexedDB in the current browser. These resources are **not shared between students or devices**. Student sign-in, a shared cloud database, cloud file storage, moderation, and production privacy controls still need to be implemented before student-wide use.

Do not enter sensitive personal information. Share only material you created or are permitted to distribute.

REX HUB is an independent student learning project. Cambridge is a registered trademark of Cambridge University Press & Assessment; this project is not affiliated with or endorsed by Cambridge.
