#!/bin/sh
set -eu

url="https://ai-dashboard.infra.corp.arista.io/"

if [ -n "${BROWSER:-}" ]; then
    "$BROWSER" "$url" >/dev/null 2>&1 &
elif command -v open >/dev/null 2>&1; then
    open "$url" >/dev/null 2>&1 &
elif command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$url" >/dev/null 2>&1 &
else
    printf '%s\n' "$url"
fi
