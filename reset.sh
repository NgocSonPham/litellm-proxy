#!/bin/bash
# ===========================================================
#   AI Proxy Server - Clean Slate Reset Script
#   Use before committing to git or deploying to a new server
# ===========================================================

RED='\033[0;31m'
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

echo ""
echo -e "${BOLD}${CYAN}╔══════════════════════════════════════════╗${NC}"
echo -e "${BOLD}${CYAN}║       AI Gateway — Clean Slate Reset     ║${NC}"
echo -e "${BOLD}${CYAN}╚══════════════════════════════════════════╝${NC}"
echo ""
echo -e "${YELLOW}⚠️  This will permanently delete:${NC}"
echo -e "   ${RED}•${NC} .env              (All secrets & API keys in config)"
echo -e "   ${RED}•${NC} proxy.db          (SQLite database: project keys & billing)"
echo -e "   ${RED}•${NC} oauth_creds/      (All OAuth credentials / Google Service Accounts)"
echo -e "   ${RED}•${NC} .litellm_cache/   (LiteLLM disk prompt cache)"
echo -e "   ${RED}•${NC} cache/            (Internal routing cache)"
echo -e "   ${RED}•${NC} logs/             (Request log files)"
echo -e "   ${RED}•${NC} key_usage.json    (Legacy key usage tracking)"
echo ""
echo -e "${YELLOW}The project will be restored to a clean, shareable state.${NC}"
echo ""

# --- Confirmation Gate ---
read -p "$(echo -e "${BOLD}Are you absolutely sure? Type 'yes' to continue: ${NC}")" confirm
if [ "$confirm" != "yes" ]; then
    echo ""
    echo -e "${GREEN}✅ Aborted. Nothing was changed.${NC}"
    exit 0
fi

echo ""
echo -e "${CYAN}🧹 Cleaning up sensitive data...${NC}"

# 1. Reset .env from template
if [ -f ".env.example" ]; then
    cp .env.example .env
    echo -e "   ${GREEN}✓${NC} .env                reset from .env.example"
else
    rm -f .env
    echo -e "   ${GREEN}✓${NC} .env                removed (no template found)"
fi

# 2. Remove SQLite database
if [ -f "proxy.db" ]; then
    rm -f proxy.db
    echo -e "   ${GREEN}✓${NC} proxy.db            deleted"
fi

# 3. Remove all OAuth credentials (keep directory structure)
if [ -d "oauth_creds" ]; then
    rm -f oauth_creds/*.json 2>/dev/null
    echo -e "   ${GREEN}✓${NC} oauth_creds/        cleared (directory kept)"
fi

# 4. Remove LiteLLM prompt cache
if [ -d ".litellm_cache" ]; then
    rm -rf .litellm_cache
    echo -e "   ${GREEN}✓${NC} .litellm_cache/     deleted"
fi

# 5. Remove internal cache
if [ -d "cache" ]; then
    rm -rf cache
    echo -e "   ${GREEN}✓${NC} cache/              deleted"
fi

# 6. Remove logs
if [ -d "logs" ]; then
    rm -rf logs
    echo -e "   ${GREEN}✓${NC} logs/               deleted"
fi

# 7. Remove legacy key_usage.json
if [ -f "key_usage.json" ]; then
    rm -f key_usage.json
    echo -e "   ${GREEN}✓${NC} key_usage.json      deleted"
fi

# 8. Remove Python cache artifacts
find . -type d -name "__pycache__" -not -path "./.venv/*" -exec rm -rf {} + 2>/dev/null
find . -name "*.pyc" -not -path "./.venv/*" -delete 2>/dev/null
echo -e "   ${GREEN}✓${NC} __pycache__/        cleared"

echo ""
echo -e "${BOLD}${GREEN}✅ Project reset complete! Safe to commit or share.${NC}"
echo ""
echo -e "${CYAN}📋 Next steps:${NC}"
echo -e "   1. Open ${BOLD}.env${NC} and configure your keys."
echo -e "   2. Run ${BOLD}sh manage_keys.sh${NC} to add OAuth credentials."
echo -e "   3. Run ${BOLD}sh start.sh${NC} to boot the gateway."
echo ""
