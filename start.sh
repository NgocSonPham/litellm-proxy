#!/bin/bash

# Trap CTRL+C to safely kill the process
trap "echo '🛑 Stopping proxy server...'; exit" SIGINT SIGTERM

echo "=========================================="
echo "   Vibe AI Proxy Server - Bare Metal      "
echo "=========================================="

if [ ! -f .env ]; then
    echo "⚠️ .env file not found. Auto-generating from .env.example..."
    cp .env.example .env
    echo "❌ [ERROR] Initialization paused: Security Key (ALLOWED_API_KEYS) is not set."
    echo "👉 ACTION REQUIRED: Please open .env, replace ALLOWED_API_KEYS with a secure key, and run this script again."
    exit 1
fi

source .env
if [ -z "$ALLOWED_API_KEYS" ] || [[ "$ALLOWED_API_KEYS" == *"sk-project-"* ]]; then
    echo "❌ [ERROR] Authentication Error: ALLOWED_API_KEYS is missing or still using the default template values."
    exit 1
fi

# Ensure OAuth Credentials Exist
OAUTH_CREDS_COUNT=$(ls -1 oauth_creds/*.json 2>/dev/null | wc -l || echo 0)
if [ "$OAUTH_CREDS_COUNT" -eq 0 ]; then
    echo "⚠️ [WARNING] You have not added any Google Service Accounts (OAuth) to the system."
    echo "💡 Hint: The proxy router will start, but incoming AI requests may fail. Please run 'sh manage_keys.sh' to inject your Google Cloud Platform credentials."
fi

# Initialize Core Virtual Environment
if [ ! -d ".venv" ]; then
    echo "📦 Initializing Python Environment..."
    python3 -m venv .venv
    . .venv/bin/activate
    echo "📥 Installing dependencies..."
    .venv/bin/pip install -q -r requirements.txt
else
    . .venv/bin/activate
fi

# Start the Core Engine Directly on Port 8000
echo "🚀 Starting AI Proxy Server (Port 8000)..."
export PYTHONPATH="$PWD/src:$PYTHONPATH"

# Run in foreground so it holds the terminal natively
.venv/bin/python3 -m proxy_app.main --host 127.0.0.1 --port 8000
