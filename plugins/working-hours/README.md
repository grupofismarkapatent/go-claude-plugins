# working-hours

Time-aware assistant behavior for Claude Code: greetings that match the actual clock and your team's working schedule, plus a business-hours guard for risky production actions.

## What it does

- **Clock injection hook (v0.2)** — a `UserPromptSubmit` hook injects the current local time and day into Claude's context on every message. Claude doesn't have to *remember* to check the clock; it always sees it. Costs ~15 tokens per message, makes no API calls.
- **Time-aware greetings** — greetings and sign-offs match the actual local time and your team's schedule. No more "good evening" during lunch, no more morning greetings reused in an evening sign-off.
- **Business-hours guard** — production-affecting actions (prod merges, deploys, prod DB writes — you define the list) follow a configurable policy: only outside working hours, only inside, or always-confirm. Ambiguous approvals ("ok", "yes") never authorize a guarded action implicitly.

> **Windows note:** the hook script runs via `bash`, which is available on Windows through Git Bash (ships with Git for Windows). If you don't have Git Bash, add an equivalent PowerShell hook to your settings instead:
> ```json
> { "type": "command", "shell": "powershell", "command": "$t = Get-Date -Format 'dddd HH:mm (dd.MM.yyyy)'; @{hookSpecificOutput=@{hookEventName='UserPromptSubmit'; additionalContext=\"Current local time: $t\"}} | ConvertTo-Json -Compress" }
> ```

## Install

```
/plugin marketplace add grupofismarkapatent/go-claude-plugins
/plugin install working-hours@go-claude-plugins
```

## Configure

Create `.claude/working-hours.json` in your project (team-level) or `~/.claude/working-hours.json` (user-level). If neither exists, the skill will ask once and offer to create it. See [`skills/working-hours/SKILL.md`](skills/working-hours/SKILL.md) for the full schema.

```json
{
  "workdays": ["Mon", "Tue", "Wed", "Thu", "Fri"],
  "blocks": [
    { "name": "morning",   "start": "09:00", "end": "12:30" },
    { "name": "afternoon", "start": "13:30", "end": "17:30" }
  ],
  "lunch": { "start": "12:30", "end": "13:30" },
  "guardedActions": {
    "policy": "outside-blocks-only",
    "examples": ["merge to the production branch", "production deploy"],
    "explicitPhraseRequired": true
  }
}
```

## Why this exists

This skill is distilled from months of daily Claude Code use at a software company. The failure modes it prevents are real ones we hit: wrong-time-of-day greetings after long sessions, and scope creep on approvals near production actions. The lessons are baked into the skill's anti-patterns section.

## License

MIT
