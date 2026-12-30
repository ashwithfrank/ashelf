# Ashelf

A study library for BCA notes and question papers.

- `app/`  Flutter Android app
- `site/` website (deployed to GitHub Pages by `.github/workflows/pages.yml`)

Files live in the separate `ashelf-library` repo; both the site and the app
read its `manifest.json`.

## Website file viewer

- Desktop: PDFs open in the browser's built-in PDF viewer.
- Phones and tablets: files open through Google's document viewer.
- The open-in-new-tab button in the viewer is the fallback if a file does not load.

Both need GitHub Pages enabled on `ashelf-library`.
