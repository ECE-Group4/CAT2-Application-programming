#!/usr/bin/env sh
set -eu
ROOT="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"
node --check "$ROOT/portal/js/dashboard.js"
node --check "$ROOT/portal/data/uptime.js"
python3 -m json.tool "$ROOT/portal/data/uptime.json" >/dev/null
python3 -m json.tool "$ROOT/portal/live-snapshot.json" >/dev/null
printf 'Portal JavaScript syntax, uptime.js, uptime.json, and live-snapshot.json are valid.\n'
