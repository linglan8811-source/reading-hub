#!/usr/bin/env python3
"""Turn a YouTube .vtt caption file into clean plain text.

Removes the WEBVTT header, timestamps, cue settings, inline <c>/<timestamp>
tags and HTML entities, then removes YouTube's rolling-caption repeats
(each auto-caption cue re-shows the end of the previous one).

Wording and order are preserved; nothing is summarised or corrected.

Usage:
    python3 clean_vtt.py input.en.vtt [output.txt]   # stdout if no output
"""
import html
import re
import sys
from pathlib import Path

TIMING = re.compile(r"^\d{2}:\d{2}(:\d{2})?\.\d{3}\s+-->")
TAG = re.compile(r"<[^>]+>")
MAX_OVERLAP = 40  # words


def cue_lines(vtt: str) -> list[str]:
    lines: list[str] = []
    in_header = True
    for raw in vtt.splitlines():
        line = raw.strip()
        if in_header:
            if TIMING.match(line):
                in_header = False
            continue
        if not line or TIMING.match(line) or line.isdigit() or line.startswith(("NOTE", "STYLE", "REGION")):
            continue
        text = html.unescape(TAG.sub("", line)).replace(" ", " ")
        text = re.sub(r"\s+", " ", text).strip()
        if text and (not lines or lines[-1] != text):
            lines.append(text)
    return lines


def merge_rolling(lines: list[str]) -> list[str]:
    """Append each line's words, dropping any prefix that repeats the tail so far."""
    words: list[str] = []
    for line in lines:
        new = line.split()
        norm_new = [w.lower() for w in new]
        best = 0
        for k in range(min(len(words), len(new), MAX_OVERLAP), 0, -1):
            if [w.lower() for w in words[-k:]] == norm_new[:k]:
                best = k
                break
        words.extend(new[best:])
    return words


STAMP = re.compile(r"^\d{1,2}(:\d{2}){1,2}$")
SPOKEN_STAMP = re.compile(r"^(\d+ (hours?|minutes?|seconds?),? ?)+$")


def pasted_words(text: str) -> list[str]:
    """Text copied from YouTube's 'Show transcript' panel: drop timestamp lines."""
    words: list[str] = []
    for raw in text.splitlines():
        line = raw.strip()
        if not line or STAMP.match(line) or SPOKEN_STAMP.match(line):
            continue
        line = STAMP.sub("", re.sub(r"^\d{1,2}(:\d{2}){1,2}\s+", "", line))
        words.extend(html.unescape(line).split())
    return words


def main() -> None:
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    vtt = Path(sys.argv[1]).read_text(encoding="utf-8")
    if vtt.lstrip("﻿").startswith("WEBVTT"):
        words = merge_rolling(cue_lines(vtt))
    else:
        words = pasted_words(vtt)
    if not words:
        sys.exit("No caption text found in " + sys.argv[1])
    text = " ".join(words) + "\n"
    if len(sys.argv) > 2:
        Path(sys.argv[2]).write_text(text, encoding="utf-8")
        print(f"{len(words)} words -> {sys.argv[2]}")
    else:
        sys.stdout.write(text)


if __name__ == "__main__":
    main()
