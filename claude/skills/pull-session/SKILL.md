---
name: pull-session
description: GitHub 비공개 저장소(claude-sessions)에 있는 다른 머신의 Claude Code 세션 기록을 이 머신으로 가져온다. "세션 풀", "세션 받아줘", "세션 가져와" 요청 시 사용. 코드 저장소의 pull에는 사용하지 않는다.
---

# 세션 풀

아래를 한 번에 실행한다. `~/.claude/projects` 전체가 대상이다.

```bash
git -C ~/.claude/projects fetch origin
git -C ~/.claude/projects status | head -5
git -C ~/.claude/projects rev-list --left-right --count HEAD...origin/main
[ "$(git -C ~/.claude/projects branch --show-current)" = main ] && git -C ~/.claude/projects merge --ff-only --stat origin/main
```

`rev-list` 출력은 `로컬에만 있는 커밋 수  원격에만 있는 커밋 수`이다.

- fetch 실패 → 이후 출력은 오래된 정보이므로 오류를 그대로 보여주고 멈춘다.
- `Already up to date.` → 가져올 세션이 없다고 알린다.
- fast-forward 성공 → 추가·변경된 세션 수를 한 줄로 알린다.
- 양쪽 다 0이 아님(diverged), 또는 로컬 변경을 덮어쓴다며 거부됨 → 멈추고 알린다. push-session을 실행하면 로컬 세션을 커밋하면서 합칠 수 있다고 안내한다.
- `main` 브랜치가 아님, rebase·merge 진행 중 → 멈추고 상태를 알린다.

진행 중인 세션 파일이 계속 기록되고 있으므로 stash, autostash, rebase, reset, 세션 파일 삭제는 하지 않는다.

가져온 세션은 `claude --resume`에서 고른다. 세션은 프로젝트 절대 경로별로 저장되므로, 원래 머신과 같은 경로에서 실행해야 목록에 보인다.
