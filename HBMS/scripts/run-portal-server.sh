#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PORT="${1:-8080}"
echo "Serving HBMS Executive Portal at http://127.0.0.1:${PORT}/index.html"
exec python3 -m http.server "${PORT}" --bind 127.0.0.1 --directory "${ROOT}/portal"
