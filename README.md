# 🚀 Enterprise AI Gateway

A production-grade, multi-tenant AI routing gateway built on LiteLLM. Routes requests to **OpenAI**, **Anthropic (Claude)**, and **Google Gemini (OAuth)** with native billing, analytics, and prompt caching — zero heavy infrastructure required.

---

## ✨ Feature Overview

| Feature | Description |
|---|---|
| 🔑 **Dynamic Key Management** | Provision per-project API keys with budget limits via Admin API |
| 📊 **Built-in Billing Analytics** | Every LLM call is logged with token counts & USD costs into SQLite |
| ⚡ **Prompt Caching** | Identical prompts are cached to disk for 0ms latency and $0 cost |
| 🔄 **OAuth Multiplexing** | Rotates Google Service Accounts automatically to bypass rate limits |
| 🛡️ **Admin REST API** | Protected admin endpoints to manage keys and view analytics |
| 📊 **Live Admin Dashboard** | Visual monitoring UI served at `/v1/admin/dashboard` |
| 📖 **Swagger UI** | Interactive self-documenting API at `/` |

---

## 🚀 Quick Start

### 1. Clone and Configure
```bash
cp .env.example .env
```
Open `.env` and set:
```env
# Master admin key (keep this secret)
ADMIN_SECRET_KEY=your-super-secret-admin-key

# Legacy fallback key (for apps that use a static key)
ALLOWED_API_KEYS=sk-my-project-key
```

### 2. Load OAuth Credentials (Google AI)
```bash
sh manage_keys.sh
```
An interactive TUI will load — paste your Google Cloud Service Account `.json` files here. Once imported, the gateway rotates them automatically.

### 3. Start the Server
```bash
sh start.sh
```

The server boots at **`http://localhost:8000`**.

---

## 🌐 Explore the Interface

| Route | Description |
|---|---|
| `http://localhost:8000/` | Interactive Swagger UI (API docs + testing) |
| `http://localhost:8000/v1/admin/dashboard` | Live Analytics Dashboard (login with `ADMIN_SECRET_KEY`) |

---

## 🔌 API Reference

### AI Gateway (requires project API key)

| Method | Endpoint | Description |
|---|---|---|
| `POST` | `/v1/chat/completions` | OpenAI-compatible chat endpoint |
| `POST` | `/v1/messages` | Anthropic Claude-compatible endpoint |
| `GET` | `/v1/models` | List all available models |

**Using with any OpenAI SDK:**
```python
from openai import OpenAI

client = OpenAI(
    base_url="http://localhost:8000/v1",
    api_key="your-project-api-key"  # Generated via Admin API
)

response = client.chat.completions.create(
    model="antigravity/gemini-3-flash",  # or "gpt-4o", "claude-3-5-sonnet"
    messages=[{"role": "user", "content": "Hello!"}]
)
```

### Admin API (requires `ADMIN_SECRET_KEY`)

| Method | Endpoint | Description |
|---|---|---|
| `POST` | `/v1/admin/keys` | Generate a new project API key |
| `GET` | `/v1/admin/keys` | List all active keys |
| `GET` | `/v1/admin/analytics` | View billing & usage analytics |
| `GET` | `/v1/admin/dashboard` | Open the visual admin dashboard |

**Generate a project key:**
```bash
curl -X POST http://localhost:8000/v1/admin/keys \
  -H "Authorization: Bearer YOUR_ADMIN_SECRET_KEY" \
  -H "Content-Type: application/json" \
  -d '{"project_name": "My App", "budget_limit": 50}'
```

---

## 🔧 Environment Variables

| Variable | Required | Description |
|---|---|---|
| `ADMIN_SECRET_KEY` | ✅ Yes | Master key for all `/v1/admin/*` endpoints |
| `ALLOWED_API_KEYS` | ⚠️ Legacy | Static fallback key (prefer dynamic keys via Admin API) |
| `GEMINI_API_KEY` | Optional | Direct Gemini API key (if not using OAuth) |
| `OPENAI_API_KEY` | Optional | OpenAI API key |
| `ANTHROPIC_API_KEY` | Optional | Anthropic API key |
| `GLOBAL_TIMEOUT` | Optional | Request timeout in seconds (default: 120) |

---

## 🛡️ Security Model

```
                    ┌─────────────────────────────────────────┐
                    │          Client Application              │
                    │   Authorization: Bearer sk-project-...   │
                    └───────────────────┬─────────────────────┘
                                        │
                    ┌───────────────────▼─────────────────────┐
                    │          Enterprise AI Gateway           │
                    │  • Validates key against SQLite DB       │
                    │  • Checks budget limits                   │
                    │  • Logs token usage & cost               │
                    │  • Routes to correct provider            │
                    └──┬──────────────┬──────────────┬────────┘
                       │              │               │
              ┌────────▼───┐  ┌───────▼───┐  ┌──────▼────────┐
              │   OpenAI   │  │ Anthropic │  │  Google Gemini │
              │   (API Key)│  │ (API Key) │  │  (OAuth Rotator│
              └────────────┘  └───────────┘  └──────────────-─┘
```

---

## 🧹 Maintenance

### Reset for Git / New Deployment
```bash
sh reset.sh
```
Safely wipes all personal credentials, the database, and caches. Prompts for confirmation before doing anything.

### Credential Manager
```bash
sh manage_keys.sh
```
Add, view, or remove OAuth credentials and API keys at any time. The running server picks up changes automatically (no restart needed).

---

## 📁 Project Structure

```
ai-proxy-server/
├── src/
│   ├── proxy_app/
│   │   ├── main.py          # FastAPI core: routing, auth, admin APIs
│   │   ├── database.py      # SQLite key management & analytics
│   │   └── dashboard.html   # Admin visual dashboard
│   └── rotator_library/     # OAuth rotation engine & provider clients
├── oauth_creds/             # Google Service Account JSON files (gitignored)
├── .env                     # Secrets configuration (gitignored)
├── .env.example             # Template for new deployments
├── requirements.txt         # Python dependencies
├── start.sh                 # Server launcher
├── manage_keys.sh           # Credential management TUI
└── reset.sh                 # Clean slate reset script
```
