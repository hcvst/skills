#!/bin/sh
# screenshot.sh - take a phone-sized (390x844) screenshot of this project's app
# with the droplet's headless Chromium, for a gm "visual" run.
#
# Usage:
#   tools/screenshot.sh            inside a gm check step (uses GM_ARTIFACTS_DIR)
#   tools/screenshot.sh out.png    anywhere else, e.g. by the orchestrator
#
# Where the PNG goes:
#   A gm check step gets its own folder as GM_ARTIFACTS_DIR, named
#   <step>-r<round>-a<attempt> inside the run's artifacts directory. The PNG is
#   written there as screen.png and copied to the run's artifacts directory
#   (the parent) as screen-<that folder name>.png, e.g.
#   screen-screenshot-r1-a1.png. The reviewer of a later step gets its own
#   folder, so it finds the screenshots one directory above its own
#   GM_ARTIFACTS_DIR. gm lists these files in "gm status --json" and the web
#   page shows the ones in the run's artifacts directory.
#
# How the app is served (first match wins), always reached on 127.0.0.1:
#   1. $SCREENSHOT_SERVE, a command; the port is appended as its last argument.
#   2. ./preview.sh <port>, if the project has an executable preview.sh.
#   3. node tools/serve.mjs <port>, if the project has tools/serve.mjs.
#   4. python3 -m http.server <port> --bind 127.0.0.1, serving the repo root.
# $SCREENSHOT_PATH is the URL path to open (default "/").
#
# Exit status: 0 when a non-empty PNG was written, non-zero otherwise.
# The preview server is always stopped on exit.
set -eu

die() { echo "screenshot.sh: $*" >&2; exit 1; }

if [ "$#" -ge 1 ]; then
  out=$1
  publish=""
elif [ -n "${GM_ARTIFACTS_DIR:-}" ]; then
  out=$GM_ARTIFACTS_DIR/screen.png
  publish=$(dirname "$GM_ARTIFACTS_DIR")/screen-$(basename "$GM_ARTIFACTS_DIR").png
else
  die "give an output path or run inside a gm check step (GM_ARTIFACTS_DIR)"
fi

chrome=""
for c in "$HOME"/.cache/ms-playwright/chromium_headless_shell-*/chrome-headless-shell-linux64/chrome-headless-shell; do
  [ -x "$c" ] && chrome=$c
done
[ -n "$chrome" ] || die "chrome-headless-shell not found under $HOME/.cache/ms-playwright/"

port=$(python3 -c 'import socket; s = socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1]); s.close()')

work=$(mktemp -d)
server=""
cleanup() {
  if [ -n "$server" ]; then
    # The server runs in its own session, so kill the whole group.
    kill -TERM -- "-$server" 2>/dev/null || kill -TERM "$server" 2>/dev/null || true
    wait "$server" 2>/dev/null || true
  fi
  rm -rf "$work"
}
trap cleanup EXIT
trap 'exit 130' INT TERM

if [ -n "${SCREENSHOT_SERVE:-}" ]; then
  set -- sh -c "$SCREENSHOT_SERVE \"\$0\"" "$port"
elif [ -x ./preview.sh ]; then
  set -- ./preview.sh "$port"
elif [ -f ./tools/serve.mjs ]; then
  set -- node tools/serve.mjs "$port"
else
  set -- python3 -m http.server "$port" --bind 127.0.0.1
fi
echo "screenshot.sh: serving with: $*"
setsid "$@" >"$work/server.log" 2>&1 < /dev/null &
server=$!

url="http://127.0.0.1:$port${SCREENSHOT_PATH:-/}"
i=0
until curl -s -o /dev/null --max-time 2 "$url"; do
  i=$((i + 1))
  if [ "$i" -ge 100 ] || ! kill -0 "$server" 2>/dev/null; then
    cat "$work/server.log" >&2
    die "preview server did not answer at $url"
  fi
  sleep 0.2
done

mkdir -p "$(dirname "$out")"
rm -f "$out"
"$chrome" --no-sandbox --disable-gpu --hide-scrollbars \
  --user-data-dir="$work/profile" \
  --window-size=390,844 --virtual-time-budget=3000 \
  --screenshot="$out" "$url" >"$work/chrome.log" 2>&1 || { cat "$work/chrome.log" >&2; die "chrome-headless-shell failed"; }

[ -s "$out" ] || die "no screenshot written to $out"
python3 - "$out" <<'EOF' || die "$out is not a 390x844 PNG"
import struct, sys
d = open(sys.argv[1], "rb").read(24)
ok = d[:8] == b"\x89PNG\r\n\x1a\n" and struct.unpack(">II", d[16:24]) == (390, 844)
sys.exit(0 if ok else 1)
EOF

if [ -n "$publish" ]; then
  cp "$out" "$publish"
  echo "screenshot.sh: wrote $out and $publish"
else
  echo "screenshot.sh: wrote $out"
fi
