# D&D Spell Database (CPSC 321)

Static site: your SQL (`project-tables.sql`) runs in the browser through sql.js (SQLite compiled to WebAssembly).

## Deploy on GitHub Pages
1. Put these files at the root of a repo (or in `/docs`).
2. Settings > Pages > Deploy from a branch > pick the branch and folder.
3. Open `https://<user>.github.io/<repo>/`.

## Run locally
`python -m http.server` in this folder, then open http://localhost:8000

## Notes
- Edit `project-tables.sql` and redeploy; the app detects the change and rebuilds the database.
- Level-ups are saved in each visitor's browser (localStorage). "Reset data" restores the original rows.
