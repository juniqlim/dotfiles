#!/usr/bin/env python3
"""양쪽에서 이어진 세션 파일(jsonl)을 합치는 git merge driver.

사용법: merge-session.py <base> <ours> <theirs>   (결과는 ours에 쓴다)

Claude Code는 파일 끝의 대화를 이어가므로, 더 최근에 대화한 쪽을 뒤에 둔다.
덧붙이기만 한 파일이 아니면 실패로 끝내 git이 충돌로 처리하게 한다.
"""
import json
import sys
from collections import Counter


def extra(lines, other):
    """other에 없는 줄의 위치."""
    left = Counter(other)
    result = []
    for i, line in enumerate(lines):
        if left[line] > 0:
            left[line] -= 1
        else:
            result.append(i)
    return result


def last_talk(lines):
    times = [""]
    for line in lines:
        if not line.endswith("\n"):
            raise ValueError("쓰다 만 줄")
        entry = json.loads(line)
        if entry.get("type") in ("user", "assistant"):
            times.append(entry.get("timestamp", ""))
    return max(times)


def merge(base, ours, theirs):
    if Counter(base) - Counter(ours) or Counter(base) - Counter(theirs):
        raise ValueError("기존 기록이 바뀜")
    a, b = extra(ours, theirs), extra(theirs, ours)
    ours_is_newer = last_talk([ours[i] for i in a]) > last_talk([theirs[i] for i in b])
    if ours_is_newer:
        newer, newer_at, older_tail = ours, a, [theirs[i] for i in b]
    else:
        newer, newer_at, older_tail = theirs, b, [ours[i] for i in a]
    if not newer_at:
        return ours
    at = newer_at[0]
    return newer[:at] + older_tail + newer[at:]


def read(path):
    with open(path, encoding="utf-8", newline="\n") as f:
        return f.readlines()


if __name__ == "__main__":
    try:
        merged = merge(*map(read, sys.argv[1:4]))
    except ValueError as e:
        sys.exit(f"세션 병합 불가: {e}")
    with open(sys.argv[2], "w", encoding="utf-8", newline="\n") as f:
        f.writelines(merged)
