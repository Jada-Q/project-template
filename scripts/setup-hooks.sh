#!/bin/bash
# ============================================
# Auto-install git hooks
# Called by npm postinstall
# ============================================

HOOKS_DIR="$(git rev-parse --show-toplevel 2>/dev/null)/.githooks"

if [ -d "$HOOKS_DIR" ]; then
  git config core.hooksPath .githooks
  chmod +x "$HOOKS_DIR"/*
  echo "✓ Git hooks installed (.githooks/)"
else
  echo "⚠ .githooks directory not found, skipping"
fi
