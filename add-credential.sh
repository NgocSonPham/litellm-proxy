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
echo "  Add Antigravity OAuth Credential"
echo "==================================="
echo ""
echo "A browser window will open for Google OAuth consent."
echo "Sign in with a Google account to add a new credential."
echo ""
echo "Current credentials:"
ls -1 "$SCRIPT_DIR/oauth_creds/" 2>/dev/null || echo "  (none)"
echo ""

"$VENV_DIR/bin/python" -m proxy_app.main --add-credential
