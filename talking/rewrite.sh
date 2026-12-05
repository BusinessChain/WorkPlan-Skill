#!/bin/sh
draft=$(cat)
cd "${TEMP:-/tmp}" || exit 1
claude -p --model sonnet "Rewrite this short chat reply so that a reader without any context understands every word: replace figures of speech with plain words, and qualify every noun that could name several things. Keep it as short as the original, one paragraph, no lists, same meaning, plain English for a non-native reader. Return only the rewritten reply text, without any name prefix.

Reply: $draft" < /dev/null 2>/dev/null
