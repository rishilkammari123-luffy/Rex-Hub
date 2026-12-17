# REX HUB — Cambridge Study Space

A responsive, dark-mode study dashboard for Cambridge learners. The current version is a static website, so it can be opened directly in a browser without installing packages.

## Features in this version
- Overview dashboard with learning stats
- Notes library with keyword search, subject filters and add-resource form
- Keyword vault with definitions and examples
- Interactive quiz with answer feedback and score
- Flashcards with flip and navigation controls
- Study planner with saved tasks and completion tracking
- Community guidelines and display-name settings
- Responsive purple, blue and navy design

## Run locally
Open `index.html` in a modern browser. No build step or package installation is required.

## Publish with GitHub Pages
1. Open the repository's **Settings → Pages**.
2. Under **Build and deployment**, set the source to **GitHub Actions** and save.
3. The workflow in `.github/workflows/deploy.yml` will publish the site after pushes to `main`.
4. After the workflow succeeds, the Pages URL appears in **Settings → Pages**.

## Current limitations
This is the first front-end version. Notes and planner tasks are stored in the current browser using local storage; they are not shared between students or devices. The add-resource form currently saves resource details only—it does not upload the selected file. Student sign-in, cloud database, real file storage, moderation, and production privacy controls still need to be implemented before student-wide use.

Do not enter sensitive personal information. Share only material you created or are permitted to distribute.

REX HUB is an independent student learning project. Cambridge is a registered trademark of Cambridge University Press & Assessment; this project is not affiliated with or endorsed by Cambridge.
