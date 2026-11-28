#!/usr/bin/env bash
# Symlink this skill into a Claude Code skills directory.
set -euo pipefail

SKILL_NAME="pixellab-pro"
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_ROOT="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
TARGET="$TARGET_ROOT/$SKILL_NAME"

mkdir -p "$TARGET_ROOT"

if [ -L "$TARGET" ]; then
  rm "$TARGET"
elif [ -e "$TARGET" ]; then
  echo "Error: $TARGET exists and is not a symlink. Move it away first." >&2
  exit 1
fi

ln -s "$SRC_DIR" "$TARGET"
echo "Installed: $TARGET -> $SRC_DIR"
