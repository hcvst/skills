---
name: "launch-dark-factory"
description: "Grok Bot only: Use when launching an unattended Claude Code dark-factory build via Gitomat (gm) on the droplet so Claude drives specs, tickets, builds, and reviews without spending Grok Bot credits."
---
> **Grok Bot only.** Use this skill whenever the user wants to kick off an unattended Claude Code `dark-factory` build on the Gitomat droplet so Claude drives `gm` end-to-end without spending Grok Bot credits.

# Steps

## 1. Confirm the brief with the user
- Never invent the project brief on the user's behalf.
- Confirm:
  - Target local repo path and `gm` project slug (default `/home/hcvst/<slug>` — must not already exist; `dark-factory` never reuses an existing directory).
  - Clear, concise project brief (goal, reference files/commits if any, stack/constraints, required tests in `./test.sh`).
- Remind the user of `dark-factory`'s built-in boundaries:
  - **Local-only during the run**: no `git remote add`, `git push`, `gh`, or publishing until the user reviews `DARK_FACTORY_LOG.md` afterward.
  - **Lights-out**: Claude makes every small decision itself and logs it in `<repo>/.dark-factory/log.md`.
  - **Claude + Codex**: the built-in `default` workflow runs `codex` preflight -> `claude` implement -> `./test.sh` -> `codex` review; `visual` uses `./tools/screenshot.sh` at `390x844` with `claude` visual review.

## 2. Verify prerequisites on the droplet
Run a quick read-only check on `ssh -o BatchMode=yes gitomat`:
- `which claude` and `which codex` are present.
- `/home/hcvst/.claude/skills/dark-factory/SKILL.md` and `/home/hcvst/.local/bin/gm-notify-dark-factory` exist.
- `/home/hcvst/<slug>` does not already exist.
- **Never** start, stop, or restart `gitomat.service`, and never touch `tmux` session `claude-rc`.

## 3. Launch Claude Code detached with a known session ID
Generate a UUID session ID up front, export `CLAUDE_CODE_SESSION_ID="$SID"`, pass `--session-id "$SID"`, and instruct Claude to write `$CLAUDE_CODE_SESSION_ID` into `/home/hcvst/<slug>/.dark-factory/session` right at the start so `/home/hcvst/.local/bin/gm-notify-dark-factory` resumes that exact session after every `gm` run:

```bash
ssh -o BatchMode=yes gitomat 'bash -s' <<'EOF'
set -euo pipefail
SLUG="<slug>"
SID=$(python3 -c 'import uuid; print(uuid.uuid4())')
LOG="/tmp/dark-factory-${SLUG}.log"
PROMPT_FILE="/tmp/dark-factory-${SLUG}.prompt.txt"

cat > "$PROMPT_FILE" <<'PROMPT'
Use the `dark-factory` skill (`/home/hcvst/.claude/skills/dark-factory/SKILL.md`) to build the following project completely unattended via Gitomat (`gm`).

Important session detail: your session ID is already set in `$CLAUDE_CODE_SESSION_ID` — save it to `/home/hcvst/<slug>/.dark-factory/session` right at the start so `/home/hcvst/.local/bin/gm-notify-dark-factory` resumes you after each `gm` run.

Project brief:
<approved brief here>
PROMPT

cd /home/hcvst
CLAUDE_CODE_SESSION_ID="$SID" setsid nohup claude -p \
  --session-id "$SID" \
  --permission-mode acceptEdits \
  --output-format text \
  "$(cat "$PROMPT_FILE")" \
  > "$LOG" 2>&1 < /dev/null &
PID=$!
sleep 3
echo "SID=$SID PID=$PID"
ps -p "$PID" -o pid,etime,cmd
EOF
```

## 4. Hand back monitoring links
Reply to the user with:
- The droplet PID, session ID, and launch log path (`/tmp/dark-factory-<slug>.log`).
- Clickable Gitomat Web UI link: `https://gitomat.anaconda-richter.ts.net/projects/<slug>`.
- How to check progress later: `~/.local/bin/gm status <slug>`, `<repo>/.dark-factory/notify.log`, and `<repo>/.dark-factory/resume.log`.
- Remind them that once Phase 5 finishes (`DARK_FACTORY_LOG.md` + local `v0.1.0`), you can review the output together and then connect/push to GitHub.
