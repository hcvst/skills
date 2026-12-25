# Ticket templates

Adapt these; keep bodies short, concrete, and self-contained. The agent that
reads a ticket has only the repo and the ticket — not your conversation, not
the log. Everything it needs to know must be in the body or in files already
on `dev`.

## 1. Vision and AGENTS (`--workflow spec`)

Title: `Vision and AGENTS for <slug>`

```markdown
# Write VISION.md and AGENTS.md for <slug>

<slug> is a new <one sentence: what it is and for whom>. Write exactly two
files at the repo root: `VISION.md` and `AGENTS.md`. Do not write code, specs,
or other files.

## Decided by the driver
(The owner is unavailable; these choices were made by the driver and are
recorded in the project log.)
- Stack: <language/runtime>, standard library only unless noted. (log Q3)
- Licence: MIT. (log Q4)
- Interface: <CLI/library/web…>, <shape>. (log Q5)
- <other decisions>

## VISION.md
Short, plain English: north star, core principles (small, boring, offline,
tested), permanent non-goals, deferred ideas (if any).

## AGENTS.md
Engineering rules: what the repo is; minimal and boring; dependency and licence
rules; readable code, comments only for non-obvious why; tests for all logic
(`./test.sh` must pass offline); all work through gm tickets, one focused
change per ticket; the working branch is `dev`; never push, publish, add
remotes, or change infrastructure; protected paths `VISION.md`, `AGENTS.md`,
`LICENSE`, `.gitomat/`.

Keep both documents minimal. Do not invent features.
```

## 2. Spec 0001 (`--workflow spec`)

Title: `Spec 0001: <slug> first version`

```markdown
# Write specs/0001-<slug>/intent.md, spec.md and plan.md

Follow VISION.md and AGENTS.md. Do not write code.

## intent.md
Why this exists and what "done" means for v1, in a few paragraphs.

## spec.md
- Exact v1 scope and the user-facing interface (commands, flags, input/output,
  exit codes, error messages).
- Edge cases and how each behaves: <list the ones you decided, with log refs>.
- Project layout.
- Exact commands: test (`./test.sh`), install (<e.g. `pip install .`>), and a
  smoke command that proves the install works.
- No network access needed to build or test.

## plan.md
An ordered list of 3–8 small tickets. Each: title, goal, files, tests. The
first ticket sets up the package skeleton and makes `./test.sh` run real tests.
The last one writes the README (what, install, usage, test).
```

## 3. Feature ticket (`--workflow default`)

Title: short imperative, e.g. `Parse Roman numerals to integers`

```markdown
Implements step <n> of specs/0001-<slug>/plan.md.

## Goal
<one or two sentences>

## Behaviour
- <bullet per rule, including edge cases and exact error text if relevant>

## Files
<likely files>; do not change VISION.md, AGENTS.md, LICENSE, .gitomat/.

## Tests
- <what the tests must cover>
- `./test.sh` passes offline.

## Out of scope
<what not to do in this ticket>
```

## 4. Fix ticket (`--workflow default`)

```markdown
## Problem
<what verify_result.sh or a review showed, with the exact failing command and output>

## Wanted
<the behaviour after the fix>

## Checks
- A regression test that fails before the fix.
- `./test.sh` passes.
```

## 5. Revise comment (for `gm run revise --comment -`)

```markdown
Driver decision (log Q12): <answer to the reviewer's question or the fix you want>.
Address these findings: <short list>. Do not change anything else.
```
