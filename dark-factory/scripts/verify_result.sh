#!/usr/bin/env bash
# Verify the delivered result from the outside. Read-only for the repo; works in a temp clone.
# Usage: verify_result.sh <repo> <slug> "<install cmd>" "<smoke cmd>"
# Steps: fresh clone of dev -> ./test.sh -> install (into a temp venv/prefix if the cmd uses one)
#        -> smoke -> provenance audit -> snapshot check. Exit 1 if any step fails.
set -u
repo="${1:?usage}"; slug="${2:?usage}"; install="${3:-}"; smoke="${4:-}"
here="$(cd "$(dirname "$0")" && pwd)"
state="${GM_STATE_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/gitomat}"
tmp="$(mktemp -d)"; fail=0
step() { printf '\n== %s\n' "$*"; }

step "clone dev into $tmp/clone"
git clone -q --branch dev "$repo" "$tmp/clone" || { echo "clone failed"; exit 1; }
cd "$tmp/clone"

step "./test.sh"
if [ -x ./test.sh ]; then ./test.sh || fail=1; else echo "no executable test.sh"; fail=1; fi

# Isolated install target so nothing lands in the user's environment.
export VERIFY_TMP="$tmp"
if [ -n "$install" ]; then
  step "install: $install"
  python3 -m venv "$tmp/venv" >/dev/null 2>&1 && . "$tmp/venv/bin/activate"
  export GOBIN="$tmp/bin" PATH="$tmp/bin:$PATH" npm_config_prefix="$tmp/npm"
  bash -c "$install" || fail=1
fi
if [ -n "$smoke" ]; then
  step "smoke: $smoke"
  bash -c "$smoke" || fail=1
fi

step "provenance audit"
python3 "$here/audit_provenance.py" "$repo" "$slug" dev || fail=1

snap="${TMPDIR:-/tmp}/dark-factory-${slug}-snapshot.json"
if [ -f "$snap" ]; then
  step "untouched-world check"
  python3 "$here/snapshot.py" check "$state" "$snap" "$slug" || fail=1
fi

step "result"
if [ $fail -eq 0 ]; then echo "VERIFIED"; else echo "NOT VERIFIED"; fi
rm -rf "$tmp"
exit $fail
