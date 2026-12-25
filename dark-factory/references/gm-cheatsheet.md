# gm cheatsheet for the dark-factory driver

Gitomat v0.2. Add `--json` (before or after the command) for one JSON object on
stdout: `{"ok":true,"data":{...}}` or `{"ok":false,"error":{"code":...,"message":...}}`.
Exit codes: 0 ok, 1 usage/validation error, 2 conflict or stale state.

If the environment sets `GM_STATE_DIR`, prefix every call:
`GM_STATE_DIR=/path gm ...` (shell state does not persist between tool calls).

## Commands you use

| Purpose | Command |
|---|---|
| Register the new repo | `gm init <repo> --name <slug> --branch dev` |
| Check workflows | `gm workflow list <slug>`; `gm workflow explain <slug> default` |
| New ticket | `gm ticket new <slug> --title "<t>" --workflow <default\|visual\|spec\|review> --actor dark-factory --body -` (body on stdin, e.g. a heredoc) |
| List / show tickets | `gm ticket list <slug>`; `gm ticket show <slug>/ticket-003` |
| Start a run | `gm run new <slug>/ticket-003 --actor dark-factory` → prints run id like `ticket-003-run-001` |
| Run status | `gm --json status <slug>/ticket-003-run-001` (fields below) |
| Diff / event log | `gm status <ref> --diff` / `gm status <ref> --log` |
| Merge (approve) | `gm run merge <ref> --sha <head_sha> --actor dark-factory` |
| Revise | `gm run revise <ref> --sha <head_sha> --comment - --actor dark-factory` (comment on stdin) |
| Resume after error | `gm run resume <ref> --actor dark-factory` |
| Rebase stale run | `gm run update <ref> --sha <head_sha> --actor dark-factory` |
| Stop | `gm run stop <ref> --actor dark-factory` |
| Drop a ticket | `gm ticket delete <slug>/ticket-007` (only if no active run) |
| Project overview | `gm status <slug> --all` |

Ticket refs are `<slug>/ticket-NNN`; run refs are `<slug>/ticket-NNN-run-NNN`.
Ticket list also shows the short form `<slug>/NNN`; use the long form for commands.

## Run status JSON (`data`)

`state`, `step`, `workflow`, `base_sha`, `head_sha`, `merged_sha`, `stale`,
`verdicts[]` (`step`, `evaluator`, `runner`, `outcome` pass|fail|error,
`summary`, `findings`, `stale`), `findings[]`, `actions[]` (eligible actions
right now), `trace[]`, `decisions[]`, `worktree_present`, `title`, `body`.

## Run states

| State | Meaning | Driver action |
|---|---|---|
| `waiting` | queued, daemon will pick it up within seconds | wait |
| `working` | a change step (agent) is editing | wait |
| `validating` | checks/reviews running | wait |
| `merging` | landing in progress | wait |
| `passed` | every check passed the final commit | **merge** with `--sha head_sha` |
| `unvalidated` | finished but no check passed the final commit | revise (do not merge) |
| `failed` | a check failed with no rounds left | read findings → revise with your decision (max 2), else stop + split ticket |
| `error` | runner/infra error; resumable | inspect `--log`; resume once; then stop + re-file |
| `merged` | landed on `dev` as `merged_sha` | next ticket |
| `cancelled` | stopped or superseded (revise/update create a child run) | follow the child run |

`revise` and `update` create a **new child run** (next run number) and cancel
the parent. Wait on the child: find it with `gm ticket show <slug>/ticket-NNN`.

## Error codes worth knowing (exit 2)

- `stale_branch` — `dev` moved since the run's base: `gm run update`, wait, merge the child.
- `stale_sha` — you passed an old `--sha`: re-read `head_sha`.
- `ticket_busy` — the ticket already has an active run: wait for it.
- `repo_dirty` — the repo checkout has uncommitted changes. You probably wrote
  into the repo outside `.dark-factory/`. Find it with `git status`; if it is
  yours, move it out (do not commit it).
- `worker_forbidden` — you are inside a gm worker; never drive from there.
- `workflow_changed` — the workflow file changed since the run started; start a fresh run.

## Validation gotchas

- `gm init` needs at least one commit on the branch; `--branch dev` must exist.
- Workflows must be committed on `dev` before `gm run new`; runs read them from `base_sha`.
- `.gitomat/` is always protected: runs may not change it. Change workflows only in bootstrap.
- A `check` step with `on_reject` needs `max_rounds`.
