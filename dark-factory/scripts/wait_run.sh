#!/usr/bin/env bash
# Wait for a gm run to reach an ended state, without outliving one tool call.
# Usage: wait_run.sh <project>/<run-id> [max_seconds=540] [poll_seconds=20]
# Prints one compact JSON line: state, head_sha, stale, failing verdicts/findings, eligible actions.
# Adds "still_running": true if max_seconds passed first; call again in that case.
set -u
ref="${1:?usage: wait_run.sh <project>/<run-id> [max_seconds] [poll_seconds]}"
max="${2:-540}"; poll="${3:-20}"
start=$(date +%s)
while :; do
  out="$(gm --json status "$ref" 2>&1)"
  state="$(printf '%s' "$out" | python3 -c 'import json,sys
try: print(json.load(sys.stdin)["data"]["state"])
except Exception: print("?")')"
  case "$state" in
    passed|unvalidated|failed|error|merged|cancelled) running=false; break ;;
    "?") printf '%s\n' "$out"; exit 1 ;;
  esac
  if [ $(( $(date +%s) - start )) -ge "$max" ]; then running=true; break; fi
  sleep "$poll"
done
printf '%s' "$out" | RUNNING="$running" python3 -c '
import json, os, sys
d = json.load(sys.stdin)["data"]
bad = [
    {k: v.get(k) for k in ("step", "evaluator", "outcome", "summary", "findings")}
    for v in d.get("verdicts") or [] if v.get("outcome") != "pass" and not v.get("stale")
]
print(json.dumps({
    "run": d.get("run_id"), "ticket": d.get("ticket_id"), "state": d.get("state"),
    "step": d.get("step"), "head_sha": d.get("head_sha"), "merged_sha": d.get("merged_sha"),
    "stale": d.get("stale"), "actions": d.get("actions"), "not_passing": bad,
    "findings": d.get("findings"), "still_running": os.environ["RUNNING"] == "true",
}))'
