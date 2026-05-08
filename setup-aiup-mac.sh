#!/bin/bash
# setup-aiup-mac.sh
# One-shot setup: installs aiup.sh and schedules it on any macOS machine

set -e

BOLD='\033[1m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
RED='\033[0;31m'
RESET='\033[0m'

SCRIPT_DEST="$HOME/aiup.sh"
CRON_ENTRY="3 3 * * 0 bash $SCRIPT_DEST >> /tmp/aiup.log 2>&1"

echo ""
echo -e "${BOLD}── aiup Setup ──${RESET}"
echo ""

# ── Node / npm ──────────────────────────────────────────────
echo -e "${CYAN}▶ Checking Node/npm${RESET}"
if ! command -v npm &>/dev/null; then
  if command -v brew &>/dev/null; then
    echo "  npm not found — installing via Homebrew..."
    brew install node
  else
    echo -e "${RED}✗ npm not found and Homebrew not installed.${RESET}"
    echo "  Install Homebrew first: https://brew.sh"
    exit 1
  fi
else
  echo "  npm $(npm --version) found"
fi
echo -e "${GREEN}✓ Node/npm${RESET}"
echo ""

# ── Download aiup.sh ─────────────────────────────────────────
echo -e "${CYAN}▶ Installing aiup.sh${RESET}"
curl -fsSL "https://raw.githubusercontent.com/gfunks66/aiup/main/aiup.sh" -o "$SCRIPT_DEST" 2>/dev/null || \
  scp minimaxx:/Users/theclawww/.openclaw/workspace/aiup.sh "$SCRIPT_DEST" 2>/dev/null || \
  { echo -e "${RED}✗ Could not fetch aiup.sh — copy it manually to $SCRIPT_DEST${RESET}"; exit 1; }
chmod +x "$SCRIPT_DEST"
echo -e "${GREEN}✓ aiup.sh installed at $SCRIPT_DEST${RESET}"
echo ""

# ── Crontab ──────────────────────────────────────────────────
echo -e "${CYAN}▶ Scheduling weekly cron (Sunday 3:03 AM)${RESET}"
if crontab -l 2>/dev/null | grep -qF "$SCRIPT_DEST"; then
  echo "  Already scheduled — skipping"
else
  (crontab -l 2>/dev/null; echo "$CRON_ENTRY") | crontab -
  echo "  Added to crontab"
fi
echo -e "${GREEN}✓ Cron scheduled${RESET}"
echo ""

echo -e "${BOLD}── Done — run 'bash ~/aiup.sh' to test ──${RESET}"
echo ""
