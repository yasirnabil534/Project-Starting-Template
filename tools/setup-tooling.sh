#!/usr/bin/env bash
# Bootstraps the tooling this template needs: Python -> uv -> Graphify, plus a
# best-effort Obsidian desktop install. Idempotent -- safe to re-run; every step
# is skipped if already satisfied.
#
# Used by the setup-tooling skill (.cursor/skills, .claude/skills). Run this
# script directly, or ask the agent to "set up tooling" / "bootstrap graphify".

set -uo pipefail

step() { printf '==> %s\n' "$1"; }
ok()   { printf '    OK: %s\n' "$1"; }
warn() { printf '    warn: %s\n' "$1"; }

OS="$(uname -s)"

# 1. Python --------------------------------------------------------------------
step "Checking Python"
if command -v python3 >/dev/null 2>&1; then
  ok "$(python3 --version 2>&1)"
elif command -v python >/dev/null 2>&1; then
  ok "$(python --version 2>&1)"
else
  step "Python not found -- installing"
  if [ "$OS" = "Darwin" ] && command -v brew >/dev/null 2>&1; then
    brew install python
  elif command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update && sudo apt-get install -y python3 python3-venv
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y python3
  else
    warn "No supported package manager found. Install Python manually: https://python.org/downloads/"
    exit 1
  fi
fi

# 2. uv (isolated tool installer/runner) ---------------------------------------
step "Checking uv"
if command -v uv >/dev/null 2>&1; then
  ok "$(uv --version 2>&1)"
else
  step "uv not found -- installing via the official installer"
  if curl -LsSf https://astral.sh/uv/install.sh | sh; then
    export PATH="$HOME/.local/bin:$PATH"
    ok "uv installed. New shells will pick it up automatically; this session's PATH was patched."
  else
    warn "Automatic uv install failed. Install manually: https://docs.astral.sh/uv/getting-started/installation/"
    exit 1
  fi
fi

# 3. Graphify -------------------------------------------------------------------
step "Checking graphify"
if command -v graphify >/dev/null 2>&1; then
  ok "$(graphify --version 2>&1)"
else
  step "graphify not found -- installing via 'uv tool install graphifyy'"
  if uv tool install graphifyy; then
    ok "graphify installed."
  else
    warn "uv tool install graphifyy failed. See https://github.com/safishamsi/graphify"
  fi
fi

# 4. Graphify's own agent skill (query/update/explain/path workflow) -----------
step "Installing Graphify's bundled skill for Cursor and Claude Code"
if command -v graphify >/dev/null 2>&1; then
  graphify install --platform cursor
  graphify install --platform claude
  ok "Graphify skill installed for both platforms (safe to re-run; it self-repairs/updates)."
else
  warn "Skipped -- graphify CLI isn't available yet."
fi

# 5. Obsidian (best-effort -- GUI app, optional) --------------------------------
step "Checking Obsidian (optional, used for the human-facing Vault)"
if [ "$OS" = "Darwin" ] && [ -d "/Applications/Obsidian.app" ]; then
  ok "Obsidian already installed."
elif [ "$OS" = "Darwin" ] && command -v brew >/dev/null 2>&1; then
  step "Installing Obsidian via brew (best-effort; skip if it fails)"
  brew install --cask obsidian || warn "Obsidian install skipped/failed -- download manually from https://obsidian.md if you want it."
else
  warn "No automatic installer path for Obsidian on this OS -- download manually from https://obsidian.md if you want it."
fi

step "Done. Summary:"
command -v python3 >/dev/null 2>&1 && echo "  python:   present" || echo "  python:   MISSING"
command -v uv       >/dev/null 2>&1 && echo "  uv:       present" || echo "  uv:       MISSING"
command -v graphify >/dev/null 2>&1 && echo "  graphify: present" || echo "  graphify: MISSING"
