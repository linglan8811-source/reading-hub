# Reading Hub

My English "read while you learn" site. Any source — a YouTube talk, a web
article, pasted text, my own draft — becomes a read-aloud post. Reusable English
phrases ("chunks") are highlighted in the text; hover or tap one to see its
Chinese meaning, type and a usage note. Every post ends with a chunk list and a
"Hide meanings" self-test.

Workflow modelled on [washi4/reading-hub](https://github.com/washi4/reading-hub), rebuilt for Claude Code.

## Adding a post

In Claude Code, from this folder:

> Turn this into a post: https://www.youtube.com/watch?v=...

Claude follows `.claude/skills/post-creator`:

1. Gets the source text (YouTube captions via `yt-dlp`, article via web fetch, or your paste)
2. Cleans it into read-aloud markdown → `src/content/posts/<slug>.md`
3. Mines chunks with `.claude/skills/english-chunks-miner`
4. Runs `npm run build` to validate

Other prompts: "mine chunks for `<slug>`", "add this text as a post: …".

## Setup

```bash
python3 -m pip install -U yt-dlp   # YouTube posts (needs Python 3.10+); or paste the transcript
npm install
npm run dev              # http://localhost:4321
```

## Publish on GitHub Pages

1. Create a GitHub repo and push this folder to `main`.
2. Repo **Settings → Pages → Source: GitHub Actions**.
3. Every push to `main` rebuilds the site at `https://<user>.github.io/<repo>/`
   (base path is set automatically by the workflow).

## Layout

```
src/content/posts/        posts (markdown + frontmatter)
src/content.config.ts     frontmatter schema
src/pages/                home, posts/[slug], tags, rss.xml
src/lib/posts.ts          sorting, reading time, cover, url helpers
.claude/skills/           post-creator, english-chunks-miner, youtube-transcript
```
