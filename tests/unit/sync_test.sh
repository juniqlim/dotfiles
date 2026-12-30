#!/bin/bash
# sync.sh 가 하위 동기화 실패를 알리고 종료 코드로 전달하는지 검증한다. git 과 osascript 는 가짜로 대체한다.

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

mkdir -p "$TMP_DIR/bin" "$TMP_DIR/d/claude" "$TMP_DIR/d/codex" "$TMP_DIR/d/gemini"
cp "$ROOT_DIR/sync.sh" "$TMP_DIR/d/sync.sh"
printf '#!/bin/bash\nexit 0\n' > "$TMP_DIR/bin/git"
printf '#!/bin/bash\necho called >> "%s/notified"\n' "$TMP_DIR" > "$TMP_DIR/bin/osascript"
for t in claude codex gemini; do
  printf '#!/bin/bash\necho %s >> "%s/ran"\n[ "${FAIL:-}" != %s ]\n' "$t" "$TMP_DIR" "$t" > "$TMP_DIR/d/$t/sync-sessions.sh"
done
chmod +x "$TMP_DIR"/bin/* "$TMP_DIR"/d/*/sync-sessions.sh
export PATH="$TMP_DIR/bin:$PATH"

bash "$TMP_DIR/d/sync.sh" >/dev/null
[ ! -e "$TMP_DIR/notified" ]

rm "$TMP_DIR/ran"
if FAIL=claude bash "$TMP_DIR/d/sync.sh" >/dev/null 2>&1; then
  echo "FAIL: 하위 실패가 전달되지 않음"; exit 1
fi
[ "$(wc -l < "$TMP_DIR/ran" | tr -d ' ')" = 3 ] # 하나가 실패해도 나머지는 실행
[ -e "$TMP_DIR/notified" ]

echo "sync ok"
