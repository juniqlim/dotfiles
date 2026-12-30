#!/bin/bash

SESSIONS_DIR="$HOME/.claude/projects"
SCRIPT_DIR="$(cd "$(dirname "$(readlink "$0" || echo "$0")")" && pwd)"
REMOTE="https://github.com/juniqlim/claude-sessions.git"

cd "$SESSIONS_DIR"

# init repo if not exists, preserving existing files
if [ ! -d ".git" ]; then
  git init
  git remote add origin "$REMOTE"
  git fetch origin
  git checkout -b main
  git add -A
  git commit -m "init local sessions" 2>/dev/null
  git merge origin/main --allow-unrelated-histories --no-edit 2>/dev/null
  git push -u origin main
fi

fail() {
  echo "세션 동기화 실패: $1" >&2
  exit 1
}

# 멈춘 rebase/merge 위에 커밋을 쌓지 않는다
[ ! -d .git/rebase-merge ] && [ ! -d .git/rebase-apply ] && [ ! -e .git/MERGE_HEAD ] || fail "rebase 또는 merge가 진행 중"
[ "$(git branch --show-current)" = main ] || fail "main 브랜치가 아님"

# commit local sessions
git add -A || fail "git add 오류"
git diff --cached --quiet || git commit -q -m "sync sessions $(date +%Y-%m-%d)" || fail "커밋 오류"

# merge remote sessions
git fetch -q origin || fail "fetch 오류"
if ! git -c core.attributesFile="$SCRIPT_DIR/session.gitattributes" \
  -c merge.session.driver="python3 '$SCRIPT_DIR/merge-session.py' %O %A %B" \
  merge -q --no-edit origin/main; then
  [ -e .git/MERGE_HEAD ] || fail "merge를 시작할 수 없음 (로컬 커밋은 보존됨)"
  # 한쪽에서 지웠지만 다른 쪽에서 이어서 쓴 세션은 남긴다
  git diff --name-only -z --diff-filter=U | while IFS= read -r -d '' file; do
    [ "$(git ls-files -u -- "$file" | awk '$3 > 1' | wc -l)" -eq 1 ] && git add -- "$file"
  done
  if [ -n "$(git ls-files -u)" ] || ! git commit -q --no-edit; then
    git merge --abort
    fail "원격 세션과 합칠 수 없음 (로컬 커밋은 보존됨)"
  fi
fi

# push local sessions
if [ "$(git rev-list --count origin/main..HEAD)" -gt 0 ]; then
  git push -q origin main || fail "push 오류"
  echo "Sessions synced and pushed."
else
  echo "No new sessions to sync."
fi
