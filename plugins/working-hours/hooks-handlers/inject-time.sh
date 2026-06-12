#!/usr/bin/env bash
# Injects the current local time into the model's context on every user prompt.
# Output cost is one short line (~15 tokens); no API calls are made.
t=$(date '+%A %H:%M (%d.%m.%Y)')
printf '{"hookSpecificOutput":{"hookEventName":"UserPromptSubmit","additionalContext":"Current local time: %s"}}\n' "$t"
