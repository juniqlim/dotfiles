---
name: pull-session
description: GitHub 비공개 저장소(claude-sessions)에 있는 다른 머신의 Claude Code 세션 기록을 이 머신으로 가져와 이어서 작업할 수 있게 한다. "세션 풀", "세션 받아줘", "세션 가져와" 요청 시 사용. 코드 저장소의 pull에는 사용하지 않는다.
---

# 세션 풀

`~/.claude/projects` 전체를 원격과 합친다. 로컬 세션도 함께 푸시된다.

```bash
before=$(git -C ~/.claude/projects rev-parse origin/main)
bash ~/.claude/sync-sessions.sh; echo "exit=$?"
git -C ~/.claude/projects log --no-merges --format='%h %s (%cr)' "$before"..origin/main
```

- `exit=0` → 성공. 한 줄로 알리고, 이어서 할 세션을 `/resume`에서 고르라고 안내한다.
- 그 외 → 오류를 그대로 보여주고 멈춘다. force push, reset, 세션 파일 삭제는 하지 않는다.

같은 세션이 양쪽에서 늘어났으면 자동으로 합쳐지고, 더 최근에 대화한 쪽에서 이어진다.

- 이어서 할 세션을 이 머신에 이미 열어 두었다면 닫고 다시 `/resume`해야 가져온 내용이 보인다.
- 세션은 프로젝트 절대 경로별로 저장되므로, 원래 머신과 같은 경로에서 실행해야 목록에 보인다.
