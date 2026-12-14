---
name: post-creator
description: >
  Turn a YouTube video, web article URL, pasted text or a user draft into a
  Reading Hub post at src/content/posts/<slug>.md, then mine English chunks
  for it. Use when the user says "add a post", "turn this into a post",
  "make this a reading", "转成文章", "加一篇", or gives a link to read.
allowed-tools:
  - Read
  - Write
  - Edit
  - Bash
  - Glob
  - WebFetch
  - AskUserQuestion
---

# Post Creator

One source in, one post out: `src/content/posts/<slug>.md`, faithful to the
source's words, ready to read aloud.

## Workflow

1. **Identify the source**: YouTube / web article / pasted text / user draft.
   Ask only if the title or source is genuinely missing.
2. **Get the raw text** (branch rules below). Put intermediates in `tmp/`.
3. **Write the body** as clean, read-aloud markdown.
4. **Write frontmatter** (schema below). Date = today: `date +%Y-%m-%d`.
5. **Save** to `src/content/posts/<slug>.md`. If the file exists, ask before overwriting.
6. **Mine chunks**: for English or Bilingual posts, follow
   `.claude/skills/english-chunks-miner/SKILL.md` now. Chinese-only posts get no chunks.
7. **Validate**: `npm run build`. Fix errors caused by this post and rebuild.
8. **Report** the file path, word count, chunk count, and suggest `npm run dev`.
   Do not commit or push unless the user asks.

## Branch rules

### YouTube
- Run the `youtube-transcript` skill to get `tmp/youtube/<id>/<id>.clean.txt` and metadata.
- That cleaned transcript is the only authority for the body.
- Allowed edits: punctuation, capitalisation, paragraph breaks, `##` headings
  every 3–6 paragraphs, fixing obvious mis-transcriptions (e.g. a misheard
  proper noun). Keep `[applause]`, `[laughter]`.
- Not allowed: summarising, shortening, paraphrasing, adding linking sentences,
  guessing unclear words. Keep filler only where it carries the speaker's voice.
- Talk + Q&A: put `---` before the Q&A, then `**Host:**` / `**Speaker name:**` turns.
- Frontmatter: `source: https://www.youtube.com/watch?v=<id>`, `speaker` from
  metadata, `language: English`, tags include `youtube`. The cover is derived
  automatically from `source`, so `cover` is optional.

### Web article
- Fetch the page. Ask WebFetch for "the complete article text as markdown,
  verbatim, with headings, quotes, code blocks and image URLs; no summary".
  If the result is shortened or paywalled, ask the user to paste the text.
- Keep the article; drop nav, ads, share buttons, related posts, footers.
- Keep substantive images as `![alt](original-url)` in place.
- Long articles stay whole.
- Frontmatter: `source: <url>`, `speaker` only if there is a byline,
  `format: article` (or more specific).

### Pasted text / user draft
- Keep the user's structure and voice. Add paragraph breaks and `##` headings
  only where the content already has sections.
- Mixed Chinese/English → `language: Bilingual`. Don't add translations unless asked.

## Frontmatter

Fields allowed by `src/content.config.ts`: title, date, description, tags,
source, cover, speaker, format, language (English | Chinese | Bilingual),
purpose, chunks.

```yaml
---
title: "Title — Subtitle"
date: 2026-12-13
description: "One sentence on what this is."
source: https://...
speaker: "Name, role"
format: talk
language: English
purpose: Read-aloud article
tags:
  - youtube
  - career
---
```

- Quote any value containing `:`, `—`, `#` or quotes.
- `tags` is a YAML list, lowercase, hyphenated. Reuse existing tags
  (`grep -h "^  - " src/content/posts/*.md | sort | uniq -c`) before inventing new ones.
- Slug: lowercase ASCII, words joined by `-`, 3–8 words. English/pinyin for Chinese titles.
- Never invent speakers, dates, sources or quotes. Omit unknown fields.

## Quality gate (check before reporting)

- [ ] Frontmatter parses; `title` present; `tags` is a list; date is today.
- [ ] No timestamps, cue numbers, `<c>` tags, `&amp;`, or page chrome in the body.
- [ ] Body uses `##` (never `#`); blank line between paragraphs.
- [ ] YouTube body is the full transcript, not a summary.
- [ ] English/Bilingual post has `chunks:`; `npm run build` passes.
