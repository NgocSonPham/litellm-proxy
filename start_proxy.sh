#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
VENV_DIR="$SCRIPT_DIR/.venv"

cd "$SCRIPT_DIR"

if [ ! -d "$VENV_DIR" ]; then
  echo "Creating Python venv..."
  python3 -m venv "$VENV_DIR"
  "$VENV_DIR/bin/python3" -m pip install -q -r requirements.txt
fi

export PYTHONPATH="$SCRIPT_DIR/src:$PYTHONPATH"

echo "==================================="
echo "Starting Antigravity LLM Proxy"
echo "==================================="
echo "Server: http://0.0.0.0:5000"
echo ""

exec "$VENV_DIR/bin/python" -m proxy_app.main --host 0.0.0.0 --port 5000
