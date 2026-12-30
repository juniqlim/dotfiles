#!/bin/bash
# claude/sync-sessions.sh 를 임시 HOME 과 로컬 bare 저장소로 검증한다. 네트워크는 쓰지 않는다.

set -uo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
SCRIPT="$ROOT_DIR/claude/sync-sessions.sh"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com
export GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com
FAILED=0

check() { # 설명, 명령...
  local name="$1"; shift
  if "$@"; then echo "  ok: $name"; else echo "  FAIL: $name"; FAILED=1; fi
}

setup() {
  echo "$1"
  W="$TMP_DIR/$1"; P="$W/home/.claude/projects"; OTHER="$W/other"
  mkdir -p "$W/home/.claude"
  git init -q --bare "$W/origin.git"
  git -C "$W/origin.git" symbolic-ref HEAD refs/heads/main
  git init -q "$OTHER"
  git -C "$OTHER" checkout -q -b main
  git -C "$OTHER" remote add origin "$W/origin.git"
  echo base > "$OTHER/a.jsonl"
  git -C "$OTHER" add -A; git -C "$OTHER" commit -q -m base
  git -C "$OTHER" push -q -u origin main
  git clone -q "$W/origin.git" "$P"
}
remote_commit() { # 파일, 내용
  echo "$2" >> "$OTHER/$1"
  git -C "$OTHER" add -A; git -C "$OTHER" commit -q -m remote; git -C "$OTHER" push -q
}
run() { HOME="$W/home" bash "$SCRIPT" > "$W/out" 2>&1; CODE=$?; }
in_sync() { [ "$(git -C "$P" rev-parse HEAD)" = "$(git -C "$W/origin.git" rev-parse main)" ]; }
no_success_message() { ! grep -q "synced and pushed" "$W/out"; }
no_markers() { ! grep -rq --include='*.jsonl' '^<<<<<<<' "$P"; }
not_merging() { [ ! -e "$P/.git/MERGE_HEAD" ] && [ ! -d "$P/.git/rebase-merge" ]; }

setup merges_both_sides
remote_commit b.jsonl remote; echo local > "$P/c.jsonl"; run
check "성공 종료" [ "$CODE" -eq 0 ]
check "원격 세션을 받음" [ -f "$P/b.jsonl" ]
check "로컬과 원격이 같음" in_sync

setup nothing_to_do
run
check "성공 종료" [ "$CODE" -eq 0 ]
check "새 커밋 없음" in_sync

setup pushes_leftover_commit
echo local > "$P/c.jsonl"; git -C "$P" add -A; git -C "$P" commit -q -m leftover; run
check "성공 종료" [ "$CODE" -eq 0 ]
check "밀린 커밋도 push" in_sync

setup conflict_stops
remote_commit a.jsonl remote; echo local >> "$P/a.jsonl"
BEFORE="$(git -C "$W/origin.git" rev-parse main)"; run
check "실패 종료" [ "$CODE" -ne 0 ]
check "성공 문구 없음" no_success_message
check "충돌 표시가 파일에 없음" no_markers
check "로컬 내용 보존" grep -qx local "$P/a.jsonl"
check "merge 상태가 남지 않음" not_merging
check "원격은 그대로" [ "$(git -C "$W/origin.git" rev-parse main)" = "$BEFORE" ]

setup same_session_continued_on_other_machine
T1='{"type":"user","uuid":"r","timestamp":"2026-01-01T02"}'
T2='{"type":"cost-state"}'
echo '{"type":"user","uuid":"0","timestamp":"2026-01-01T01"}' > "$OTHER/s.jsonl"
git -C "$OTHER" add -A; git -C "$OTHER" commit -q -m s; git -C "$OTHER" push -q; run
remote_commit s.jsonl "$T1"; echo "$T2" >> "$P/s.jsonl"
ln -s "$SCRIPT" "$W/home/.claude/sync-sessions.sh"
HOME="$W/home" bash "$W/home/.claude/sync-sessions.sh" > "$W/out" 2>&1; CODE=$?
check "성공 종료 (심볼릭 링크로 실행)" [ "$CODE" -eq 0 ]
check "대화가 있는 쪽이 마지막" [ "$(tail -2 "$P/s.jsonl")" = "$T2
$T1" ]
check "로컬과 원격이 같음" in_sync

setup deleted_here_but_continued_there
remote_commit a.jsonl remote; rm "$P/a.jsonl"; run
check "성공 종료" [ "$CODE" -eq 0 ]
check "이어서 쓴 세션을 유지" grep -qx remote "$P/a.jsonl"
check "로컬과 원격이 같음" in_sync

setup detached_head_stops
git -C "$P" checkout -q --detach; echo local > "$P/c.jsonl"
BEFORE="$(git -C "$P" rev-parse HEAD)"; run
check "실패 종료" [ "$CODE" -ne 0 ]
check "커밋하지 않음" [ "$(git -C "$P" rev-parse HEAD)" = "$BEFORE" ]

setup push_failure_is_reported
printf '#!/bin/sh\nexit 1\n' > "$W/origin.git/hooks/pre-receive"; chmod +x "$W/origin.git/hooks/pre-receive"
echo local > "$P/c.jsonl"; run
check "실패 종료" [ "$CODE" -ne 0 ]
check "성공 문구 없음" no_success_message

setup fetch_failure_is_reported
mv "$W/origin.git" "$W/gone.git"; run
check "실패 종료" [ "$CODE" -ne 0 ]

[ "$FAILED" -eq 0 ] || exit 1
echo "sync-sessions integration ok"
