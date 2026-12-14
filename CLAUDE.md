# Reading Hub

Personal English "read while you learn" site. Astro static site, deployed to
GitHub Pages from `main` by `.github/workflows/deploy.yml`.

## Pipeline

```
YouTube / URL / text / draft
  → post-creator skill        → src/content/posts/<slug>.md
  → english-chunks-miner skill → chunks: in frontmatter
  → npm run build             → GitHub Pages (on push to main)
```

Skills live in `.claude/skills/`. When the user gives a link or text to add,
follow `post-creator`. Don't hand-write chunks outside that process.

## Commands

- `npm run dev` — http://localhost:4321
- `npm run build` — validates every post's frontmatter (zod schema in `src/content.config.ts`)

## Rules

- Post `date` = the day it was added (today), not the source's publish date.
- `tags` is a YAML list. Body headings are `##`.
- `chunks[].text` must appear verbatim in the body (case-insensitive, whole words).
  Unmatched chunks show up as a console warning on the post page.
- Every chunk has an `example`: a new everyday sentence using the phrase. The post page
  shows chunks as notes next to the paragraph they appear in (right column on wide
  screens, cards under the paragraph on phones).
- Intermediate downloads go in `tmp/` (git-ignored).
- Don't commit or push unless asked.
- Internal links go through `url()` in `src/lib/posts.ts` so the GitHub Pages base path works.
