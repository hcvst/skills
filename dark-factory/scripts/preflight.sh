#!/usr/bin/env bash
# Preflight for a dark-factory session. Read-only except for writing the snapshot file.
# Usage: preflight.sh <repo-path> <slug>
# Exit 0 = ready; exit 1 = blocker (printed). Never starts, stops or restarts any daemon.
set -u
repo="${1:?usage: preflight.sh <repo-path> <slug>}"
slug="${2:?usage: preflight.sh <repo-path> <slug>}"
here="$(cd "$(dirname "$0")" && pwd)"
fail=0
ok()   { printf 'ok    %s\n' "$*"; }
warn() { printf 'warn  %s\n' "$*"; }
bad()  { printf 'BLOCK %s\n' "$*"; fail=1; }

state="${GM_STATE_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/gitomat}"

if [ -n "${GM_WORKER_RUN:-}" ]; then bad "running inside a gm worker (GM_WORKER_RUN set); drive from outside"; fi

if command -v gm >/dev/null 2>&1; then ok "gm: $(command -v gm) ($(gm version 2>/dev/null | head -1))"
else bad "gm not on PATH"; fi

for r in claude codex git; do
  if command -v "$r" >/dev/null 2>&1; then ok "$r found"; else
    if [ "$r" = git ]; then bad "git missing"; else warn "$r runner missing: workflows that use it will error"; fi
  fi
done

# Daemon liveness. Real use: the shared systemd service. Isolated use: a gm up whose env has our GM_STATE_DIR.
if [ -n "${GM_STATE_DIR:-}" ]; then
  found=""
  for p in $(pgrep -x gm 2>/dev/null); do
    if tr '\0' '\n' < "/proc/$p/environ" 2>/dev/null | grep -qx "GM_STATE_DIR=$GM_STATE_DIR" \
       && tr '\0' ' ' < "/proc/$p/cmdline" 2>/dev/null | grep -q ' up'; then found="$p"; fi
  done
  if [ -n "$found" ]; then ok "isolated gm up running for GM_STATE_DIR=$GM_STATE_DIR (pid $found)"
  else bad "GM_STATE_DIR=$GM_STATE_DIR is set but no gm up serves it; the environment must provide one"; fi
else
  if systemctl --user is-active --quiet gitomat.service 2>/dev/null; then ok "gitomat.service is active (shared; never restart it)"
  else bad "gitomat.service is not active; do not start or restart it yourself — log and report"; fi
fi

# Slug and path must be new.
if [ -f "$state/config.yaml" ] && grep -Eq "^  ${slug}:\s*$" "$state/config.yaml"; then
  bad "project name '$slug' already registered in gm; pick another slug"
else ok "slug '$slug' is free"; fi
if [ -e "$repo" ]; then bad "path $repo already exists; pick another path"; else ok "path $repo is free"; fi

# Snapshot of everything we promise not to touch.
snap="${TMPDIR:-/tmp}/dark-factory-${slug}-snapshot.json"
if python3 "$here/snapshot.py" take "$state" "$snap"; then ok "snapshot written: $snap"
else warn "snapshot failed"; fi

exit $fail
