#!/bin/bash

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

# zshrc
ln -sf "$DOTFILES_DIR/.zshrc" "$HOME/.zshrc"

# ghostty
mkdir -p "$HOME/Library/Application Support/com.mitchellh.ghostty"
ln -sf "$DOTFILES_DIR/ghostty/config" "$HOME/Library/Application Support/com.mitchellh.ghostty/config"

# claude code
mkdir -p "$HOME/.claude"
ln -sf "$DOTFILES_DIR/claude/settings.json" "$HOME/.claude/settings.json"
ln -sf "$DOTFILES_DIR/claude/sync-sessions.sh" "$HOME/.claude/sync-sessions.sh"
ln -sf "$DOTFILES_DIR/claude/statusline-command.sh" "$HOME/.claude/statusline-command.sh"
mkdir -p "$HOME/.claude/skills"
ln -sfn "$DOTFILES_DIR/claude/skills/push-session" "$HOME/.claude/skills/push-session"
ln -sfn "$DOTFILES_DIR/claude/skills/pull-session" "$HOME/.claude/skills/pull-session"
ln -sfn "$DOTFILES_DIR/claude/skills/df" "$HOME/.claude/skills/df"

# codex
mkdir -p "$HOME/.codex"
ln -sf "$DOTFILES_DIR/codex/config.toml" "$HOME/.codex/config.toml"
ln -sf "$DOTFILES_DIR/codex/sync-sessions.sh" "$HOME/.codex/sync-sessions.sh"

# gemini
mkdir -p "$HOME/.gemini"
ln -sf "$DOTFILES_DIR/gemini/sync-sessions.sh" "$HOME/.gemini/sync-sessions.sh"

# growterm
mkdir -p "$HOME/.config/growterm"
ln -sf "$DOTFILES_DIR/growterm/config.toml" "$HOME/.config/growterm/config.toml"

# iterm2
"$DOTFILES_DIR/iterm2/setup.sh"

# secrets (iCloud 동기화)
ln -sf "$HOME/Library/Mobile Documents/com~apple~CloudDocs/.secrets" "$HOME/.secrets"

# shortcut
ln -sfn "$HOME/develop/code/juniqlim" "$HOME/j"

echo "dotfiles linked."

"$DOTFILES_DIR/setup-launchd.sh"
"$DOTFILES_DIR/sync.sh"
