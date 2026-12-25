#!/usr/bin/env bash
# Append one numbered question/answer entry to <repo>/.dark-factory/log.md.
# Usage: qlog.sh <repo> <phase> <question> <options> <chosen+why> <reversible yes|no> <affects>
set -eu
repo="$1"; phase="$2"; q="$3"; opts="$4"; chosen="$5"; rev="${6:-yes}"; aff="${7:--}"
log="$repo/.dark-factory/log.md"
mkdir -p "$(dirname "$log")"
if [ ! -f "$log" ]; then
  printf '# Dark factory log\n\nEvery question the driver would have asked the owner, and the answer it chose.\n\n' > "$log"
fi
n=$(( $(grep -c '^## Q[0-9]' "$log" || true) + 1 ))
ts="$(date -u +%Y-%m-%dT%H:%MZ)"
printf '## Q%d · %s · %s\nQuestion: %s\nOptions: %s\nChosen: %s\nReversible: %s · Affects: %s\n\n' \
  "$n" "$phase" "$ts" "$q" "$opts" "$chosen" "$rev" "$aff" >> "$log"
echo "logged Q$n"
