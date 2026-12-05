#!/bin/sh
log="$(dirname "$0")/RewriteLog.md"
text=$(cat)
if [ "$1" = "final" ]; then
  printf 'Final: %s\n\n' "$text" >> "$log"
  exit 0
fi
cd "${TEMP:-/tmp}" || exit 1
rewrite=$(claude -p --model sonnet "Rewrite this short chat reply so that a reader without any context understands every word: replace figures of speech with plain words, and qualify every noun that could name several things. Keep it as short as the original, one paragraph, no lists, same meaning, plain English for a non-native reader. Return only the rewritten reply text, without any name prefix.

Reply: $text" < /dev/null 2>/dev/null)
printf 'Draft: %s\nRewrite: %s\n' "$text" "$rewrite" >> "$log"
printf '%s\n' "$rewrite"
