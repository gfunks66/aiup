#!/bin/bash
# aiup — AI CLI Updater
# Checks for updates to Claude Code and OpenClaw, updates only if needed
# Works on macOS and Linux/WSL

set -e

BOLD='\033[1m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[0;33m'
RED='\033[0;31m'
RESET='\033[0m'

echo ""
echo -e "${BOLD}── AI CLI Updater ──${RESET}"
echo ""

UPDATED_ANYTHING=false

# ─────────────────────────────────────────
# Claude Code
# ─────────────────────────────────────────
echo -e "${CYAN}▶ Claude Code${RESET}"
CLAUDE_INSTALLED=$(claude --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1 || echo "")
CLAUDE_LATEST=$(npm view @anthropic-ai/claude-code version 2>/dev/null || echo "")

if [ -z "$CLAUDE_LATEST" ]; then
  echo -e "${RED}✗ Could not fetch latest version${RESET}"
elif [ "$CLAUDE_INSTALLED" = "$CLAUDE_LATEST" ]; then
  echo -e "${YELLOW}  Already up to date ($CLAUDE_INSTALLED)${RESET}"
  echo -e "${GREEN}✓ Claude Code${RESET}"
else
  echo "  Installed: ${CLAUDE_INSTALLED:-not found} → Latest: $CLAUDE_LATEST"
  echo "  Updating..."
  if npm install -g @anthropic-ai/claude-code 2>&1 | tail -3; then
    echo -e "${GREEN}✓ Claude Code updated to $CLAUDE_LATEST${RESET}"
    UPDATED_ANYTHING=true
  else
    echo -e "${RED}✗ Claude Code update failed${RESET}"
  fi
fi

echo ""

# ─────────────────────────────────────────
# OpenClaw
# ─────────────────────────────────────────
echo -e "${CYAN}▶ OpenClaw${RESET}"
OC_INSTALLED=$(openclaw --version 2>/dev/null | grep -oE '[0-9]{4}\.[0-9]+\.[0-9]+' | head -1 || echo "")
OC_LATEST=$(npm view openclaw version 2>/dev/null || echo "")

if [ -z "$OC_LATEST" ]; then
  echo -e "${RED}✗ Could not fetch latest version${RESET}"
elif [ "$OC_INSTALLED" = "$OC_LATEST" ]; then
  echo -e "${YELLOW}  Already up to date ($OC_INSTALLED)${RESET}"
  echo -e "${GREEN}✓ OpenClaw${RESET}"
else
  echo "  Installed: ${OC_INSTALLED:-not found} → Latest: $OC_LATEST"
  echo "  Updating..."
  if npm install -g openclaw 2>&1 | tail -3; then
    echo -e "${GREEN}✓ OpenClaw updated to $OC_LATEST${RESET}"
    UPDATED_ANYTHING=true

    echo ""
    echo "  Reinstalling Discord plugin..."
    openclaw plugins install @openclaw/discord --force 2>&1 | grep -v "^$" || true

    echo "  Restarting gateway..."
    openclaw gateway restart 2>/dev/null || true
  else
    echo -e "${RED}✗ OpenClaw update failed${RESET}"
  fi
fi

echo ""
if [ "$UPDATED_ANYTHING" = true ]; then
  echo -e "${BOLD}── Done — updates applied ──${RESET}"
else
  echo -e "${BOLD}── Done — everything was already current ──${RESET}"
fi
echo ""
