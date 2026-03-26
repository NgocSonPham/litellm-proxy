import os
import sqlite3
import logging
import asyncio
from typing import List, Dict, Any, Optional
from datetime import datetime
import uuid
import secrets

DB_PATH = os.path.join(os.path.dirname(os.path.dirname(__file__)), "proxy.db")
logger = logging.getLogger("proxy.db")

def init_db():
    """Initializes the SQLite database with necessary tables if they sum don't exist."""
    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()
    
    cursor.execute('''
    CREATE TABLE IF NOT EXISTS api_keys (
        token TEXT PRIMARY KEY,
        project_name TEXT NOT NULL,
        is_active INTEGER DEFAULT 1,
        budget_limit REAL DEFAULT 0,
        current_spend REAL DEFAULT 0,
        created_at TEXT NOT NULL
    )
    ''')
    
    cursor.execute('''
    CREATE TABLE IF NOT EXISTS usage_logs (
        id TEXT PRIMARY KEY,
        token TEXT NOT NULL,
        project_name TEXT NOT NULL,
        model TEXT NOT NULL,
        prompt_tokens INTEGER,
        completion_tokens INTEGER,
        cost REAL,
        timestamp TEXT NOT NULL,
        FOREIGN KEY (token) REFERENCES api_keys (token)
    )
    ''')
    
    conn.commit()
    conn.close()
    logger.info(f"Database initialized at {DB_PATH}")

def create_api_key(project_name: str, budget_limit: float = 0) -> str:
    """Generate and store a new API key for a given project."""
    token = f"sk-antigravity-{secrets.token_urlsafe(24)}"
    created_at = datetime.utcnow().isoformat()
    
    conn = sqlite3.connect(DB_PATH)
    cursor = conn.cursor()
    cursor.execute(
        "INSERT INTO api_keys (token, project_name, budget_limit, current_spend, is_active, created_at) VALUES (?, ?, ?, 0, 1, ?)",
        (token, project_name, budget_limit, created_at)
    )
    conn.commit()
    conn.close()
    return token

def get_allowed_keys_from_db() -> Dict[str, Dict[str, Any]]:
    """Return dictionary of all active tokens."""
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    cursor = conn.cursor()
    cursor.execute("SELECT * FROM api_keys WHERE is_active = 1")
    rows = cursor.fetchall()
    conn.close()
    
    result = {}
    for row in rows:
        result[row["token"]] = dict(row)
    return result

def get_all_keys() -> List[Dict[str, Any]]:
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    cursor = conn.cursor()
    cursor.execute("SELECT * FROM api_keys ORDER BY created_at DESC")
    rows = cursor.fetchall()
    conn.close()
    return [dict(row) for row in rows]

def log_usage_sync(token: str, project_name: str, model: str, prompt_tokens: int, completion_tokens: int, cost: float):
    """Log LLM usage and update the project's current spend."""
    log_id = str(uuid.uuid4())
    timestamp = datetime.utcnow().isoformat()
    
    conn = sqlite3.connect(DB_PATH, timeout=10)
    cursor = conn.cursor()
    
    cursor.execute(
        "INSERT INTO usage_logs (id, token, project_name, model, prompt_tokens, completion_tokens, cost, timestamp) VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
        (log_id, token, project_name, model, prompt_tokens, completion_tokens, cost, timestamp)
    )
    
    # Update current spend
    cursor.execute(
        "UPDATE api_keys SET current_spend = current_spend + ? WHERE token = ?",
        (cost, token)
    )
    
    conn.commit()
    conn.close()

async def log_usage(token: str, project_name: str, model: str, prompt_tokens: int, completion_tokens: int, cost: float):
    """Asynchronous wrapper for usage logging to prevent blocking FastAPI thread."""
    await asyncio.to_thread(log_usage_sync, token, project_name, model, prompt_tokens, completion_tokens, cost)

def get_analytics() -> List[Dict[str, Any]]:
    """Aggregate token usage and spend by project."""
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    cursor = conn.cursor()
    
    cursor.execute('''
    SELECT 
        project_name, 
        COUNT(id) as total_requests,
        SUM(prompt_tokens) as total_prompt_tokens,
        SUM(completion_tokens) as total_completion_tokens,
        SUM(cost) as total_spend
    FROM usage_logs
    GROUP BY project_name
    ORDER BY total_spend DESC
    ''')
    
    rows = cursor.fetchall()
    conn.close()
    return [dict(row) for row in rows]

# Run schema init on import
try:
    init_db()
except Exception as e:
    logger.error(f"Failed to initialize database: {e}")
