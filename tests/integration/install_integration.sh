#!/bin/bash

# 임시 HOME에 install.sh를 두 번 실행해 링크를 검증한다. 외부에 영향을 주는 하위 스크립트는 빈 스크립트로 대체한다.

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
TMP_DIR="$(cd "$(mktemp -d)" && pwd -P)"
trap 'rm -rf "$TMP_DIR"' EXIT

export HOME="$TMP_DIR/home"
DOTFILES="$TMP_DIR/dotfiles"
mkdir -p "$HOME/develop/code/juniqlim" "$DOTFILES/iterm2"
cp "$ROOT_DIR/install.sh" "$DOTFILES/"
for script in iterm2/setup.sh setup-launchd.sh sync.sh; do
  printf '#!/bin/bash\n' > "$DOTFILES/$script"
  chmod +x "$DOTFILES/$script"
done

"$DOTFILES/install.sh" >/dev/null
"$DOTFILES/install.sh" >/dev/null

fail() { echo "FAIL: $1" >&2; exit 1; }

[ "$(readlink "$HOME/.claude/statusline-command.sh")" = "$DOTFILES/claude/statusline-command.sh" ] \
  || fail "statusline이 링크되지 않음"
[ "$(readlink "$HOME/j")" = "$HOME/develop/code/juniqlim" ] || fail "~/j가 링크되지 않음"
[ ! -L "$HOME/develop/code/juniqlim/juniqlim" ] || fail "재실행 시 ~/j 안에 링크가 생김"

echo "install integration ok"
