#!/bin/bash
set -e

# Install llama.cpp if not present (set LLAMA_CPP_UPDATE=1 to force upgrade)
if ! command -v llama >/dev/null 2>&1 || [ "${LLAMA_CPP_UPDATE:-0}" = "1" ]; then
    echo "Installing llama.cpp..."
    curl -LsSf https://llama.app/install.sh | sh
else
    echo "llama.cpp is already installed."
fi
