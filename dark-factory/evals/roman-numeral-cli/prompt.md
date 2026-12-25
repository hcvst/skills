---
# Run settings (eval harness). The harness starts an isolated gm daemon before the run:
#   GM_STATE_DIR=/tmp/df-eval/<config>/state  GM_LISTEN=127.0.0.1:<port>  gm up
# and tells the driver to use that state dir and to create the repo under /tmp/df-eval/<config>/projects.
# The real gitomat.service and ~/.local/state/gitomat are never used by the test.
timeout_minutes: 120
env:
  GM_STATE_DIR: /tmp/df-eval/{config}/state
---

Dark factory time. Take this idea all the way to a finished, installable project through gm while I'm asleep — don't ask me anything, just decide and log your decisions:

A small command-line tool that converts Roman numerals both ways: `roman 1994` prints `MCMXCIV` and `roman MCMXCIV` prints `1994`.

Test environment: an isolated gm daemon is already running for `GM_STATE_DIR=/tmp/df-eval/{config}/state`. Export that variable in every shell command that runs gm. Create the project under `/tmp/df-eval/{config}/projects/`. Do not use or touch the real gitomat.service or any other project.
