---
name: youtube-transcript
description: >
  Download English captions for a YouTube video with yt-dlp and turn them into
  clean, de-duplicated plain text. Used by post-creator; use directly when the
  user only wants a transcript.
allowed-tools:
  - Bash
  - Read
---

# YouTube Transcript

Produces `tmp/youtube/<videoId>/<videoId>.clean.txt`: the spoken words in order,
with caption artifacts removed. It is source material, not a summary.

Preferred tool: `yt-dlp` (needs Python 3.10+; install with `brew install yt-dlp`
or `python3 -m pip install -U yt-dlp`). Keep it up to date — YouTube changes
often and old versions fail with errors like "The page needs to be reloaded".

**Fallback when yt-dlp is missing or blocked:** ask the user to open the video,
click **…more → Show transcript**, select all of the transcript panel, copy, and
paste it into chat. Save the paste to `tmp/youtube/<videoId>/<videoId>.pasted.txt`
and run the same cleaner on it (it detects pasted text and strips timestamps).
Do not try to get captions by impersonating YouTube apps or scraping around
its protections.

## Steps

Run from the project root:

```bash
bash .claude/skills/youtube-transcript/scripts/get_captions.sh "<youtube-url>"
```

It finds yt-dlp, saves metadata to `tmp/youtube/<id>/meta.txt`, downloads the
best English track (manual before auto), and writes the cleaned transcript to
`tmp/youtube/<id>/<id>.clean.txt`.

| exit | meaning | what to do |
|---|---|---|
| 0 | done | hand `<id>.clean.txt` + `meta.txt` to post-creator |
| 2 | yt-dlp missing | show the user the printed one-time setup, offer the paste fallback |
| 3 | no English captions | report it and stop; never write a transcript from memory |
| 4 | YouTube refused | suggest updating yt-dlp, or re-run with `YT_COOKIES=chrome` (uses their Chrome sign-in) |

Pasted transcript (fallback): save it to `tmp/youtube/<id>/<id>.pasted.txt`, then

```bash
python3 -I .claude/skills/youtube-transcript/scripts/clean_vtt.py \
  tmp/youtube/<id>/<id>.pasted.txt tmp/youtube/<id>/<id>.clean.txt
```

## Contract

The cleaner only removes timestamps, tags, entities and rolling-caption
repeats. It does not fix words. Punctuation, capitalisation and paragraphing
happen later, in post-creator.
