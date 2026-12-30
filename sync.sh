#!/bin/bash

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

# dotfiles 변경사항 push
cd "$DOTFILES_DIR"
git add -A
git diff --cached --quiet || git commit -m "sync dotfiles $(date +%Y-%m-%d)"
git pull --rebase --autostash
git push

# sessions sync: 하나가 실패해도 나머지는 실행한다
FAILED=""
for tool in claude codex gemini; do
  "$DOTFILES_DIR/$tool/sync-sessions.sh" || FAILED="$FAILED $tool"
done

if [ -n "$FAILED" ]; then
  echo "session sync failed:$FAILED" >&2
  osascript -e "display notification \"실패:$FAILED\" with title \"세션 동기화\"" 2>/dev/null
  exit 1
fi

echo "synced."
