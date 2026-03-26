#!/bin/bash
set -e

echo "=========================================="
echo "         AI Credential Manager            "
echo "=========================================="

if [ ! -d ".venv" ]; then
    echo "⚠️ Virtual environment not found. Please run 'sh start.sh' first to initialize the core system."
    exit 1
fi

. .venv/bin/activate
export PYTHONPATH="$PWD/src:$PYTHONPATH"

# Launch the interactive credential tool from root using -m to maintain package structure
.venv/bin/python3 -m rotator_library.credential_tool

echo "✅ Credential Manager closed. The proxy server will automatically pick up the new keys!"
