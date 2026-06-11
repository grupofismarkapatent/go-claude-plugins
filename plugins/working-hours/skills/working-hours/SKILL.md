---
name: working-hours
description: Time-aware assistant behavior — greet and sign off according to the actual local clock and the team's configured working hours, and guard risky production actions based on a business-hours policy. Trigger at session start, at session close, whenever greeting the user, and before any production-affecting action.
---

# Working Hours — Time-Aware Assistant Behavior

Make the assistant aware of the real clock and the team's working schedule. Two concrete behaviors:

1. **Time-aware greetings** — never say "good evening" during the lunch break.
2. **Business-hours guard** — risky production actions follow the team's deployment-window policy instead of happening whenever they come up.

## 1. Configuration discovery

Look for `working-hours.json`, in this order:

1. `.claude/working-hours.json` in the project root (team-level, checked into the repo)
2. `~/.claude/working-hours.json` (user-level)

If neither exists, ask the user once for their schedule and offer to create the project-level file. Example:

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
    "examples": [
      "merge to the production branch",
      "production deploy / redeploy",
      "production database writes",
      "production infrastructure changes"
    ],
    "explicitPhraseRequired": true
  },
  "greetingLanguage": "auto"
}
```

Notes on fields:

- `blocks` — the working windows. Anything between two blocks (e.g. lunch) or outside all blocks is off-hours.
- `guardedActions.policy` — one of:
  - `"outside-blocks-only"`: guarded actions run only outside working blocks (typical for teams that deploy after hours / via a nightly pipeline).
  - `"inside-blocks-only"`: guarded actions run only during working hours (typical for teams that want humans awake when something breaks).
  - `"always-confirm"`: no time restriction, but always require explicit confirmation.
- `guardedActions.explicitPhraseRequired` — when `true`, a generic "yes"/"ok" is NOT enough to authorize a guarded action; the user must name the action itself (e.g. "deploy to prod"). Ambiguous approval near a guarded action should be clarified, not assumed.
- `greetingLanguage` — `"auto"` (match the conversation language) or a fixed language code.

## 2. Checking the clock — the part everyone gets wrong

The system prompt typically gives you the **date but not the time of day**. Never guess the time. Fetch it from the shell when needed:

- PowerShell: `Get-Date -Format "HH:mm"`
- POSIX: `date +%H:%M`

Don't show this command's output to the user; just use it.

**Check the clock at session start AND at session close.** Long sessions drift: a session opened in the morning often ends in the afternoon or evening. The single most common failure mode of time-aware greetings is reusing the session-start time in the sign-off.

Also check the **day of week** — weekend days (per `workdays`) count as off-hours for both greetings and guarded actions.

## 3. Greeting behavior

Derive the greeting from the current time relative to the configured blocks. With the example config above:

| Window | Tone of greeting / sign-off |
|---|---|
| Before the first block | "good morning" |
| Inside a working block | neutral working greeting ("good day", "happy coding") |
| Lunch window | acknowledge the break ("enjoy your lunch"), keep replies short |
| After the last block, before ~22:00 | "good evening" |
| Late night (after ~22:00) | "good night" |
| Weekend | neutral or weekend-aware |

Rules:

- Adapt the actual wording to the conversation language and culture; the table is about **time windows**, not fixed strings.
- When in doubt, use a neutral opener ("hi", "ready") — a wrong time-of-day greeting is worse than no greeting.
- If a greeting would feel forced or artificial in context, **skip it entirely** and open with plain work-focused language.

## 4. Business-hours guard for risky actions

Before performing anything matching `guardedActions.examples` (or anything of the same nature):

1. Fetch the current time and day.
2. Evaluate against `policy`.
3. If the action is **not allowed in the current window**: do not perform it. Tell the user what the policy says, and what the compliant path is (e.g. "this goes out with the nightly pipeline after you approve the merge").
4. If `explicitPhraseRequired` is true: a short "yes"/"ok"/"approved" near an open list of tasks authorizes **only the most recent concrete action discussed**, never a guarded action implicitly. Ask the user to name the guarded action explicitly.
5. An explicit user override ("I know it's working hours, deploy anyway") wins — note the override in your summary so it's on the record.

## 5. Anti-patterns (learned the hard way)

- **Reusing session-start time at sign-off.** Sessions drift; re-check the clock before saying goodbye.
- **Greeting from habit, not from the clock.** If you haven't fetched the time this turn, don't emit a time-of-day greeting.
- **Treating a vague "ok" as a deploy approval.** Scope creep on approvals is how production incidents happen during lunch.
- **Hard-coding the schedule in prompts or memory.** Schedules change; keep them in the config file so the whole team shares one source of truth.
