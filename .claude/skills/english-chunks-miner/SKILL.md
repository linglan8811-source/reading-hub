---
name: english-chunks-miner
description: >
  Find reusable English phrases in a Reading Hub post and add them to its
  frontmatter `chunks:` list so the site highlights them with Chinese
  meanings. Use after a post is written, or when the user says "mine chunks",
  "挖语块", "add chunks", "生成语块".
allowed-tools:
  - Read
  - Edit
  - Glob
  - Grep
  - Bash
---

# English Chunks Miner

Fluency comes from a store of ready-made phrases, not from grammar plus single
words. This skill picks the phrases in one post that are worth stealing.

Edit only the `chunks:` block of one post. Change nothing else.

## Types

| type | what it is | examples |
|---|---|---|
| `chunk` | fixed multi-word phrase | `at the end of the day`, `get stuck`, `start over` |
| `collocation` | words that naturally go together | `make a decision`, `pay attention to`, `heavy traffic` |
| `formulaic` | expression tied to a situation | `long story short`, `I'll get back to you`, `fair enough` |
| `sentence-frame` | reusable opener with a slot | `The thing is`, `What I'm trying to say is`, `It's worth` |

## Steps

1. **Pick the post.** Use the one named; otherwise ask which.
2. **Skip Chinese-only posts** (`language: Chinese` or mostly Chinese body). Report and stop.
3. **Collect candidates** (each gets a type, Chinese meaning, and a new example sentence): B1+ expressions a learner could reuse in a different
   conversation, email or argument. No target count — a 2,000-word talk
   usually yields 15–40; quality over quantity.
4. **Literal check.** The highlighter does a case-insensitive, whole-word,
   exact substring match, and only on plain text (not inside links, bold
   spans across words, or code). Use the exact form in the text:
   if it says "kept putting it off", use that (or "putting it off"), not "put off".
   Verify every entry: `grep -ic "<text>" <file>` must be ≥ 1.
5. **Filter.** Drop: single words, proper nouns, numbers, beginner phrases
   (`a lot of`, `I think`), duplicates/near-duplicates, and quotes that only make
   sense inside this story.
6. **Write** the block at the end of the frontmatter, just before the closing
   `---`, in the order the phrases appear in the text. Replace any existing
   `chunks:` block.
7. **Run `npm run build`**, then report the count and list every entry
   (text → meaning) so the user can review without opening the file.

## Format

```yaml
chunks:
  - text: "put it off"
    type: chunk
    meaning: "拖延，推迟"
    example: "I've been meaning to call the dentist, but I keep putting it off."
    note: "put sth off / put off doing sth"
  - text: "The thing is"
    type: sentence-frame
    meaning: "问题在于……（引出关键点）"
    example: "I'd love to come. The thing is, I've already promised to help my sister."
```

- Double-quote `text`, `meaning`, `note`.
- `meaning`: short, natural Chinese — a translation, not an explanation of the story.
- `example`: required. One new, everyday sentence (not copied from the post)
  that a learner could say at work or in daily life. Use the phrase in the
  same form as `text` so the site can bold it. Keep it under ~20 words.
- `note`: optional. Usage pattern, register, or a common mistake. Omit if nothing useful.
