#!/usr/bin/env bash
# One-step YouTube captions → clean text.
#
#   bash .claude/skills/youtube-transcript/scripts/get_captions.sh <youtube-url>
#
# Writes into tmp/youtube/<id>/ (run from the project root):
#   meta.txt        title | channel | upload date | duration
#   <id>.*.vtt      raw caption file(s)
#   <id>.clean.txt  cleaned transcript (input for post-creator)
#
# Exit codes: 2 = yt-dlp missing/too old, 3 = no English captions, 4 = download failed.
set -uo pipefail

URL="${1:?usage: get_captions.sh <youtube-url>}"
HERE="$(cd "$(dirname "$0")" && pwd)"

ID="$(printf '%s' "$URL" | sed -nE 's#.*(youtu\.be/|[?&]v=|/shorts/|/embed/|/live/)([A-Za-z0-9_-]{11}).*#\2#p')"
[ -n "$ID" ] || { echo "Could not find a video id in: $URL" >&2; exit 1; }

setup_help() {
  cat >&2 <<'EOF'

yt-dlp is not available (or too old). One-time setup — pick one:
  • Python 3.10+ installed (python.org):  python3 -m pip install -U yt-dlp
  • Homebrew installed:                    brew install yt-dlp
Then re-run this command.

No setup? Open the video → "…more" → "Show transcript", copy the panel,
paste it into chat. The same cleaner handles pasted text.
EOF
}

# Find yt-dlp: PATH, then common user install locations.
YTDLP="$(command -v yt-dlp || true)"
for c in /Library/Frameworks/Python.framework/Versions/*/bin/yt-dlp "$HOME/.local/bin/yt-dlp" "$HOME/Library/Python/"*/bin/yt-dlp /opt/homebrew/bin/yt-dlp /usr/local/bin/yt-dlp; do
  [ -z "$YTDLP" ] && [ -x "$c" ] && YTDLP="$c"
done
[ -n "$YTDLP" ] || { setup_help; exit 2; }

# yt-dlp versions are dates (YYYY.MM.DD); older than ~4 months usually breaks on YouTube.
VER="$("$YTDLP" --version 2>/dev/null | head -1)"
AGE_DAYS=$(( ( $(date +%s) - $(date -j -f %Y.%m.%d "${VER%%-*}" +%s 2>/dev/null || date -d "${VER//./-}" +%s 2>/dev/null || date +%s) ) / 86400 ))
if [ "$AGE_DAYS" -gt 180 ]; then
  # Very old builds (e.g. the last one for Python 3.9) are rejected by YouTube.
  echo "Found $YTDLP version $VER — $AGE_DAYS days old, too old for YouTube." >&2
  setup_help; exit 2
elif [ "$AGE_DAYS" -gt 60 ]; then
  echo "yt-dlp $VER is $AGE_DAYS days old; if this fails, update it: python3 -m pip install -U yt-dlp" >&2
fi

OUT="tmp/youtube/$ID"
mkdir -p "$OUT"
COOKIES=()
[ "${YT_COOKIES:-}" = "chrome" ] && COOKIES=(--cookies-from-browser chrome)

if ! "$YTDLP" ${COOKIES[@]+"${COOKIES[@]}"} --skip-download \
  --print "%(title)s|%(uploader)s|%(upload_date)s|%(duration_string)s" "$URL" >"$OUT/meta.txt" 2>"$OUT/error.log"; then
  echo "Metadata download failed:" >&2; tail -3 "$OUT/error.log" >&2
  echo "Try: update yt-dlp, or re-run with YT_COOKIES=chrome to use your Chrome sign-in." >&2
  setup_help; exit 4
fi
echo "meta: $(cat "$OUT/meta.txt")"

"$YTDLP" ${COOKIES[@]+"${COOKIES[@]}"} --skip-download --write-subs --write-auto-subs \
  --sub-langs "en.*,en" --sub-format vtt -o "$OUT/%(id)s.%(ext)s" "$URL" >>"$OUT/error.log" 2>&1

# Prefer a manual English track (<id>.en.vtt / en-US / en-GB) over auto "en-orig".
VTT=""
for pat in "$OUT/$ID.en.vtt" "$OUT/$ID.en-"[A-Z]*.vtt "$OUT/$ID.en"*.vtt; do
  for f in $pat; do [ -z "$VTT" ] && [ -s "$f" ] && VTT="$f"; done
done
[ -n "$VTT" ] || { echo "No English captions found for $ID." >&2; tail -3 "$OUT/error.log" >&2; exit 3; }

python3 -I "$HERE/clean_vtt.py" "$VTT" "$OUT/$ID.clean.txt"
echo "captions: $VTT"
echo "transcript: $OUT/$ID.clean.txt"
