#!/bin/bash
# Stop hook: 会话结束时提醒未提交改动
if ! git rev-parse --git-dir >/dev/null 2>&1; then
  exit 0
fi

dirty=$(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')
if [ "$dirty" -gt 0 ] && [ "$dirty" -lt 50 ]; then
  echo "📝 有 $dirty 个文件改动还没提交"
fi

exit 0
