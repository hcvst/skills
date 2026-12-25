---
schema_version: 2
name: visual
max_rounds: 3
steps:
  - name: preflight
    check:
      - runner: claude
        timeout: 5m
  - name: implement
    change: {runner: claude, timeout: 30m}
  - name: test
    check:
      - id: test
        run: ["./test.sh"]
        timeout: 10m
    on_reject: implement
  - name: screenshot
    check:
      - id: screenshot
        run: ["./tools/screenshot.sh"]
        timeout: 5m
    on_reject: implement
  - name: review
    check:
      - runner: claude
        timeout: 15m
    on_reject: implement
---

## preflight
Before any implementation, decide whether this ticket may be built yet.
Read the ticket, AGENTS.md, VISION.md, and the specs under specs/.
Pass if the ticket is a bug fix, a small tweak, a refactor, a test, a docs change, or work already covered by an existing spec under specs/.
Fail if the ticket introduces a new feature, CLI command, state layout, or contract change that is not covered by a spec under specs/. In the summary, tell the author to write or update the spec first.
Do not fail on style nits or minor ticket wording.

## implement
Implement the ticket cleanly, follow VISION.md, AGENTS.md and the spec under specs/, and add or update tests. Build only what the ticket asks for.
The app must stay previewable: `tools/screenshot.sh` serves it on 127.0.0.1 and takes a 390x844 phone screenshot. If the ticket changes what the user sees, say in your final message which screen the screenshot should show.

## review
Review the diff against the ticket, the spec and AGENTS.md.
The `test` step has already run and passed; do not re-run the test suite.

Also look at the screenshots. The `screenshot` step saved a 390x844 phone screenshot of the running app. Your own GM_ARTIFACTS_DIR (see Run Context) is a folder inside the run's artifacts directory, so the screenshots are one directory above it, named `screen-screenshot-r<round>-a<attempt>.png`. Find them with the Glob tool, for example pattern `screen-screenshot-*.png` in that parent directory, or pattern `screenshot-*/screen.png` if the parent shows nothing. Open every match with the Read tool, which shows you the image. Judge the newest round.
Fail if there is no screenshot, or if a screenshot shows a broken screen: a blank or empty page, an error message, overlapping or cut-off elements, unreadable text, or a layout that plainly does not fit a phone screen. Judge what the ticket asks for; do not fail on taste.
Fail only on genuine blockers: spec or contract violations, broken behavior, security issues, missing tests for new logic, or a broken screen as described above. Do not fail on style nits or optional refactors.
