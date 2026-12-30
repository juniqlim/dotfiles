---
name: push-session
description: Claude Code 세션 기록을 GitHub 비공개 저장소(claude-sessions)에 즉시 커밋·푸시한다. "세션 푸시", "세션 올려줘", "세션 백업" 요청 시 사용. 코드 저장소의 커밋·푸시에는 사용하지 않는다.
---

# 세션 푸시

현재 세션을 포함한 `~/.claude/projects` 전체를 원격과 합치고 푸시한다.

```bash
bash ~/.claude/sync-sessions.sh; echo "exit=$?"
git -C ~/.claude/projects log -1 --format='%h %s (%cr)' origin/main
```

- `exit=0` → 성공. 커밋 해시와 함께 한 줄로 알린다.
- 그 외 → 오류를 그대로 보여주고 멈춘다. force push, reset, 세션 파일 삭제는 하지 않는다.

현재 세션은 실행 시점까지의 내용만 올라간다. 다른 머신에서는 pull-session을 실행한 뒤 `claude --resume`으로 이어간다고 안내한다.
