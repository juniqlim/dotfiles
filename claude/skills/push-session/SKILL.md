---
name: push-session
description: Claude Code 세션 기록을 GitHub 비공개 저장소(claude-sessions)에 즉시 커밋·푸시한다. "세션 푸시", "세션 올려줘", "세션 백업" 요청 시 사용. 코드 저장소의 커밋·푸시에는 사용하지 않는다.
---

# 세션 푸시

아래를 한 번에 실행한다. 현재 세션을 포함한 `~/.claude/projects` 전체가 대상이다.

```bash
bash ~/.claude/sync-sessions.sh
git -C ~/.claude/projects fetch origin
git -C ~/.claude/projects status -sb | head -1
git -C ~/.claude/projects log -1 --format='%h %s (%cr)' origin/main
```

스크립트는 push가 실패해도 성공 문구를 출력하므로 `status` 첫 줄로 판단한다.

- `## main...origin/main` → 성공. 커밋 해시와 함께 한 줄로 알린다.
- `ahead`만 있음 → `git -C ~/.claude/projects push`를 한 번 재시도하고, 또 실패하면 오류를 그대로 보여준다.
- `behind`, `diverged`, rebase 진행 중 → 멈추고 상태를 알린다. force push, reset, 세션 파일 삭제는 하지 않는다.

현재 세션은 실행 시점까지의 내용만 올라간다. 이후 대화는 다음 실행이나 자정 자동 동기화 때 올라간다.
