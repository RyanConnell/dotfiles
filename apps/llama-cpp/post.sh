#!/bin/bash
set -e

# ----- Start and Verify llama-server Service -----

SERVICE_FILE="$HOME/.config/systemd/user/llama-server.service"
PORT="11434"
if [ -f "$SERVICE_FILE" ]; then
    parsed_port=$(sed -nE 's/.*--port[[:space:]]+([0-9]+).*/\1/p' "$SERVICE_FILE" | head -n 1)
    if [ -n "$parsed_port" ]; then
        PORT="$parsed_port"
    fi
fi

if command -v systemctl >/dev/null 2>&1 && systemctl --user show-environment >/dev/null 2>&1; then
    systemctl --user daemon-reload
    systemctl --user enable llama-server.service

    unit_hash=$(sha256sum "$SERVICE_FILE" | cut -d' ' -f1)
    state_file="${XDG_STATE_HOME:-$HOME/.local/state}/llama-cpp-unit.sha256"
    mkdir -p "$(dirname "$state_file")"
    prev_hash=$(cat "$state_file" 2>/dev/null || true)

    if ! systemctl --user is-active --quiet llama-server.service || [ "$unit_hash" != "$prev_hash" ]; then
        echo "Unit changed or service not active; restarting llama-server..."
        systemctl --user restart llama-server.service
        echo "$unit_hash" > "$state_file"
    else
        echo "llama-server unit unchanged and already active; skipping restart."
    fi
else
    echo "WARNING: systemd user session not available; skipping service start." >&2
    exit 0
fi

# Wait for llama-server router to become responsive
echo "Waiting for llama-server on port ${PORT}..."
attempts=0
max_attempts=30
until curl -sf "http://127.0.0.1:${PORT}/health" >/dev/null; do
    attempts=$((attempts + 1))
    if [ "$attempts" -ge "$max_attempts" ]; then
        echo "Error: llama-server did not become healthy within 30 seconds." >&2
        systemctl --user status llama-server.service --no-pager || true
        exit 1
    fi
    sleep 1
done

echo "llama-server is running and healthy on http://127.0.0.1:${PORT}"
