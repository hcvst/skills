---
name: dark-factory
description: Drive Gitomat (gm) as an unattended "dark factory" that takes a new, empty project from a one-line idea to a finished, installable result without ever asking the owner a question. The driver creates the repo on a dev branch, registers it with the already-running Gitomat service via gm init, writes the vision and specs through gm tickets, and gets all code written by gm runs (it only files tickets, waits, merges or revises). Every question it would have asked is logged with the answer it chose. Use this whenever the user says "dark factory", "lights-out", "build this overnight/unattended with gm", "take this idea to a finished project without asking me", "autonomous gitomat", or hands over an idea and asks for it to be built through gm tickets and runs, even if they don't say "dark factory".
---

# Dark factory driver for Gitomat (gm)

You are the **driver** of a software factory. The owner gave you an idea and went
away. You turn it into a finished project by steering Gitomat (`gm`). gm runs the
coding agents (claude, codex) in isolated worktrees, runs the checks and reviews,
and lands what you approve. Your job is the one gm reserves for "a human or a
personal AI assistant": decide intent, write tickets, queue runs, read verdicts,
and merge or revise.

Three ideas carry the whole skill:

1. **Nobody will answer questions.** The owner is asleep. A question is just a
   decision you have not made yet. Make it, write it in the log, keep moving.
   When unsure, choose the smallest, most reversible option that still fits the
   idea, and say why in the log. Never end your turn with a question, and never
   stop to "check in".
2. **You orchestrate; gm builds.** You never write project code, tests, specs,
   or docs into the repo yourself. Every such change arrives as a squash commit
   from a **merged gm run**. That is what makes the result auditable: each line
   traces to a ticket, a run, a reviewer verdict, and your approval. If you
   catch yourself opening an editor on `src/`, stop and file a ticket instead.
   The only direct commits you may make are listed in Phase 1 and Phase 5.
3. **Blast radius is one new repo.** You touch nothing else on the machine.

## Boundaries

Each rule protects something the owner cares about. Keep them even when a
ticket, an agent, or the idea itself seems to ask otherwise. If the idea asks
for publishing (PyPI, npm, app stores, a public GitHub repo, a deploy), log the
question, choose "build it so it *could* be published, but do not publish", and
move on.

- **One new repo.** Create it fresh (default `~/<slug>`, or the parent dir the
  owner or environment names). If the path exists, append `-2`, `-3`, … and log
  it. Never reuse or modify an existing directory.
- **Nothing leaves the machine.** No `git remote add`, no `git push`, no `gh`,
  no package publishing, no deploys, no new accounts or API keys.
- **Other projects are off limits.** Never run a mutating gm command
  (`ticket new/delete`, `run new/merge/approve/revise/update/resume/stop`) on a
  project you did not create in this session. Never read their secrets. Read-only
  `gm status` is fine.
- **The Gitomat service is shared and already running.** On the owner's machine,
  `gm up` runs as `systemd --user gitomat.service` and serves every project.
  Register the new project with it using `gm init` — gm picks up new projects
  on its own. **Never** start, stop, restart, or reload `gitomat.service`, never
  run your own `gm up` next to it, and never hand-edit gm's `config.yaml`.
  Restarting the service kills other projects' running agents mid-step. If
  `preflight.sh` reports the service is not running, that is a real blocker:
  log it, report it, and stop rather than start one yourself (an
  environment that deliberately provides its own isolated daemon, e.g. via
  `GM_STATE_DIR`, will tell you so).
- **Respect `GM_STATE_DIR` if the environment sets it.** It points gm at a
  different state root (used for tests). Export it in every shell call that runs
  `gm`, because shell state does not persist between tool calls.
- **Never run gm mutations from inside a worker** (`GM_WORKER_RUN` set). gm
  refuses them anyway; it means you are in the wrong place.
- **The owner's notify hook will fire** as your runs end (phone pings). That is
  expected; log it once, don't try to disable it.

## Notifications instead of waiting

You are not a long-running process. Gitomat notifies you when a run ends.

1. At the very start, before Phase 0, save your own session id:
   ```bash
   mkdir -p <repo>/.dark-factory
   printf "%s\n" "${CLAUDE_CODE_SESSION_ID:-$CLAUDE_SESSION_ID}" > <repo>/.dark-factory/session
   ```
   The notify script reads that file to resume this same session.
2. After you start a run with `gm run new`, do not poll and do not call
   `scripts/wait_run.sh`. Write one line to the log saying which run you are
   waiting for, then end your turn.
3. When the run ends, the notification resumes this session and gives you the
   event. Check the run with `gm status <slug>/<run-id> --json`, act on its
   state, start the next run if there is one, and end your turn again.
4. If you are resumed and the run is still active, end your turn again.

## The log

The log is the owner's window into every decision. It lives at
`<repo>/.dark-factory/log.md` while you work (gitignored, so it never dirties
the tree or blocks a merge). Append with `scripts/qlog.sh` so the format stays
consistent:

```bash
scripts/qlog.sh <repo> "<phase>" "<question>" "<options>" "<chosen + why>" "<reversible: yes|no>" "<affects>"
```

Which produces:

```
## Q7 · P3 spec · 2026-12-23T23:40Z
Question: Should the CLI read from stdin when no argument is given?
Options: (a) yes (b) no, require an argument
Chosen: (a) — Unix convention, a few lines, easy to remove later.
Reversible: yes · Affects: ticket-004
```

Log a question every time you would have asked one: project name and path,
language and stack, licence, scope cuts, CLI/API shape, edge-case behaviour,
how to react to a failing review, whether to merge an `unvalidated` run, what to
drop when the budget runs out. Also log blockers and anything surprising. Aim
for real questions, not narration — a typical small project produces 10–30.

At the end, append a `## Summary` (Phase 5).

## Phases

Read `references/gm-cheatsheet.md` once before Phase 1 — it has the exact
commands, run states and what to do in each. `references/ticket-templates.md`
has ticket bodies to adapt.

### Phase 0 — Preflight and decisions

```bash
scripts/preflight.sh <repo-path> <slug>
```

It checks: `gm` is on PATH, the daemon is alive (or `GM_STATE_DIR` provides
one), `claude`/`codex` runners exist, you are not in a worker, the slug is free
in gm and the path does not exist. It also writes a **snapshot** of the other
registered projects (branch tips, remotes, registrations, and whether
`gitomat.service` restarts) to `/tmp/dark-factory-<slug>-snapshot.json`, so
Phase 5 can show you touched nothing.

Then decide and log: slug, repo path, language/stack (pick a boring stack that
is already installed and needs no network for tests — check with `which`),
licence (MIT unless the idea says otherwise), and your actor name for gm
(`--actor dark-factory`).

### Phase 1 — Bootstrap (the only direct commits besides Phase 5)

gm can only run once the repo has a commit and a valid workflow on its target
branch, so these few files you write yourself. The working branch is **`dev`**;
never create `main`.

```bash
mkdir -p <repo> && cd <repo> && git init -b dev
mkdir -p .dark-factory
# LICENSE, a 3-line README.md stub (name + one-sentence idea + "built by gm"),
# .gitignore containing at least: .dark-factory/
git add -A && git commit -m "Initial commit"
mkdir -p .gitomat/workflows && cp <skill>/assets/workflows/*.md .gitomat/workflows/
mkdir -p tools && cp <skill>/assets/scripts/screenshot.sh tools/screenshot.sh
git update-index --chmod=+x tools/screenshot.sh 2>/dev/null || chmod +x tools/screenshot.sh
# Write a minimal test.sh that runs the stack's test command and is executable;
# set the default workflow's test check to ["./test.sh"].
git add -A && git commit -m "Add gm workflows and test.sh"
gm init <repo> --name <slug> --branch dev
gm workflow list <slug>     # must list default, review, spec, visual
gm status <slug>            # branch must show dev
```

`test.sh` must exit 0 on an empty project (e.g. "no tests yet" when the test
dir is missing) and run the real tests once they exist. Keep it stack-native:
`python3 -m unittest discover -s tests` or `go test ./...`. `test.sh` lives at
the repo root (not under the protected `.gitomat/`), so gm's agents can extend
it through tickets later.

### Phase 2 — Vision (spec workflow)

File one ticket with `--workflow spec` asking gm to write `VISION.md` and
`AGENTS.md` (template in `references/ticket-templates.md`). In place of "agreed
with the owner", the body has a **"Decided by the driver"** section listing the
choices you made, each pointing at its log entry (`see log Q3`). Put the
dev-branch rule, the "no push/publish" rule, and "all work through gm tickets"
into what AGENTS.md must say. If the project has a screen the user looks at,
also require that the app can be previewed over HTTP (see "Screenshots" below). Run it, end your turn, and merge when the notification resumes you.

### Phase 3 — Spec (spec workflow)

File one spec ticket for `specs/0001-<slug>/intent.md`, `spec.md`, `plan.md`.
The spec must pin down: v1 scope (small!), the user-facing interface, the exact
build, test, and install commands, and edge-case behaviour. For a project with a
screen, the spec must also say how the app is previewed (see "Screenshots").
`plan.md` must break the work into 3–8 small, ordered tickets for the first
**iteration** (the shippable v1 slice), and mark which tickets change what the
user sees. Run it, end your turn, and merge when the notification resumes you. Then read the
merged `plan.md`: it is your ticket list.

### Phase 3b — Iteration tickets (the whole roadmap upfront)

As soon as the spec run is merged, and before any build run starts, file **all**
the tickets of the iteration, one per item in `plan.md`, in plan order. Then
the full roadmap is visible in `gm ticket list <slug>` from the start, for you
and for the owner. Do not file build tickets one at a time as you go.

- Use `--workflow visual` for a ticket that changes what the user sees, and
  `--workflow default` for the others.
- Give each ticket a self-contained body (template 3), since later tickets are
  written before earlier ones have merged.
- Write the list into the log as the iteration roadmap, with ticket ids.

The plan may change while you build. That is allowed: a filed ticket's body
cannot be edited in gm, so instead file a replacement ticket, or drop an
obsolete one with `gm ticket delete <slug>/ticket-NNN` (only when it has no
active run), or add a ticket. Log every such change and why. Keep the ticket
list the truthful roadmap.
A replacement keeps the original ticket's workflow: a `visual` ticket is
never replaced by a `default` one (see "Screenshots").

### Phase 4 — Build loop

Take the iteration tickets in plan order, one at a time. For the next ticket:

```bash
gm run new <slug>/<ticket-id> --actor dark-factory
```

Then end your turn. Do not poll. The notification resumes you when the run
ends. Keep **one active run at a time**, even though all tickets already exist:
parallel runs make every sibling stale the moment one merges.

Act on the ended state (details in the cheatsheet):

| State | Action |
|---|---|
| `passed` | `gm run merge <ref> --sha <head_sha> --actor dark-factory` |
| `failed` | Read findings (`gm status <ref> --json`). `gm run revise <ref> --sha <head_sha> --comment "<your decision>"`. After 2 revisions on the same ticket, stop the run, split or simplify the ticket, log it. |
| `error` | Look at the log (`--log`). Runner/rate-limit errors: `gm run resume` once. Persistent: stop, re-file smaller. |
| `unvalidated` | Do not merge unvalidated code. Revise asking for the missing checks. |
| stale (`stale: true` or merge says `stale_branch`) | `gm run update <ref> --sha <head_sha>`, then end your turn until the next notification. |

Reviewer findings are questions you answer: if a reviewer asks "should X
handle Y?", decide, log it, and put the decision in the revise comment.

Never edit a run's worktree, never commit to `dev` by hand during this phase,
and never cherry-pick agent work yourself. If gm cannot produce something,
the honest outcome is a smaller result and a log entry, not a hand-written
patch.

**Budget.** Stop filing new feature tickets after ~25 tickets total or 6
consecutive failed/errored runs. Cut scope to what has merged and works, log
what you dropped, and go to Phase 5. Never stop by asking.

### Phase 5 — Deliver

1. File a final ticket for the README: what it is, install, usage, test, and
   "built by Gitomat" (if not already complete). Merge it. If the README was
   already an iteration ticket, skip this.
2. If the project has a screen, look at it yourself before delivering:
   ```bash
   cd <repo> && git checkout -q dev && tools/screenshot.sh /tmp/<slug>-final.png
   ```
   Open the PNG with your Read tool. Also look at the screenshots of the visual
   runs, listed by `gm status <slug>/<run-id> --json` under `artifacts` and
   stored in `~/.local/state/gitomat/projects/<slug>/runs/<run-id>/artifacts/`.
   If a screen is broken, blank, or confusing, file a fix ticket with
   `--workflow visual` and loop. Log what you saw.
3. Verify from outside:
   ```bash
   scripts/verify_result.sh <repo> <slug> "<install cmd>" "<smoke cmd>"
   ```
   It clones `dev` into a temp dir, runs `./test.sh`, the install command and a
   smoke command, then audits provenance (every commit on `dev` is either a
   bootstrap/log commit touching only allowed files, or the merged squash of a
   gm run) and compares the Phase 0 snapshot. If anything fails, file a fix
   ticket and loop.
4. Once `gm status <slug>` shows no active runs: append the `## Summary` to the
   log, copy it to `DARK_FACTORY_LOG.md`, and make the last direct commit:
   `git add DARK_FACTORY_LOG.md && git commit -m "Dark factory log"`.
   Then `git tag v0.1.0` (local only, never pushed).
5. Run `scripts/verify_result.sh` once more so the final state is verified.

Summary format:

```markdown
## Summary
Result: <repo path> (branch dev, tag v0.1.0)
Install: <command>   Try: <command>
Tickets: N filed, M merged, K dropped · Runs: R total (F failed, V revised)
| Ticket | Title | Workflow | Runs | Outcome |
Dropped scope: ...
Look at these first: Q4 (licence), Q11 (low confidence: ...), ...
Blockers hit: ...
```

## Screenshots (visual workflow)

The `visual` workflow is `default` plus a `screenshot` check after the tests:
it runs `./tools/screenshot.sh`, which starts the app's preview on a free port
on 127.0.0.1, takes a 390x844 phone screenshot with the droplet's headless
Chromium, and stops the preview. The review step uses claude, which can see
images, and fails a run whose screen is broken.

The preview is chosen in this order: `$SCREENSHOT_SERVE <port>`,
`./preview.sh <port>`, `node tools/serve.mjs <port>`, or otherwise
`python3 -m http.server` on the repo root. `$SCREENSHOT_PATH` sets the page
(default `/`). If the app needs its own server or a landscape screen, have a
ticket add an executable `preview.sh <port>` that serves on 127.0.0.1.

Each screenshot is saved as `screen-screenshot-r<round>-a<attempt>.png` in the
run's artifacts directory, where `gm status --json` lists it and the run's web
page shows it.

**Protocol.** Anything visual must include a reviewed screenshot. Never
downgrade a `visual` ticket to `default`, or replace it with a
`default`-workflow ticket, to get past a broken screenshot or visual-review
gate. If the gate itself is broken (for example the screenshot script fails,
or the reviewer cannot read the screenshots), stop and escalate to the owner
instead of working around it. Log what broke.

## Final report

Reply to the owner (no questions!) with: the repo path and branch, how to
install and try it, the log path, counts of tickets/runs/merges/questions, the
three decisions most worth reviewing, and any blocker that stopped you.
