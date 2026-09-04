#!/bin/bash
set -e

# --- Tree-sitter CLI Installation ---
if command -v tree-sitter >/dev/null 2>&1; then
    echo "tree-sitter is already installed; skipping"
elif command -v brew >/dev/null 2>&1; then
    brew install tree-sitter-cli
elif command -v cargo >/dev/null 2>&1; then
    cargo install tree-sitter-cli
else
    echo "Please install tree-sitter-cli manually." >&2
    exit 1
fi
