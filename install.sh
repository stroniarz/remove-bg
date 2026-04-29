#!/usr/bin/env bash
# remove-bg installer — compiles the Swift binary and links it into ~/bin.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
BIN_DIR="${BIN_DIR:-$HOME/bin}"
SKILL_DIR="${SKILL_DIR:-$HOME/.claude/skills}"

mkdir -p "$BIN_DIR"

echo "compiling remove-bg..."
xcrun swiftc -O "$ROOT/remove_bg.swift" -o "$ROOT/remove-bg"

ln -sf "$ROOT/remove-bg" "$BIN_DIR/remove-bg"
echo "installed: $BIN_DIR/remove-bg -> $ROOT/remove-bg"

if [[ -d "$SKILL_DIR" ]]; then
    mkdir -p "$SKILL_DIR/remove-bg"
    ln -sf "$ROOT/SKILL.md" "$SKILL_DIR/remove-bg/SKILL.md"
    echo "installed: $SKILL_DIR/remove-bg/SKILL.md -> $ROOT/SKILL.md"
else
    echo "skip: Claude Code skill (no $SKILL_DIR — install Claude Code first)"
fi

case ":$PATH:" in
    *":$BIN_DIR:"*) ;;
    *) echo "note: add $BIN_DIR to PATH (e.g. in ~/.zshrc)" ;;
esac
