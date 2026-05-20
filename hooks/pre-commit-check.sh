#!/bin/bash
# PreToolUse hook: git commit 前自动检查
if ! echo "$CLAUDE_TOOL_INPUT" | grep -qE 'git (commit|push)'; then
  exit 0
fi

echo "📋 提交前检查清单："
echo "  1. 没有 console.log / debugger 残留"
echo "  2. 没有 .env / node_modules / .DS_Store 进暂存区"
echo "  3. commit message 用了 feat/fix/refactor 等格式"

# 检查暂存区是否有不该提交的文件
bad_files=$(git diff --cached --name-only 2>/dev/null | grep -E '\.(env|local)$|node_modules/|\.DS_Store' || true)
if [ -n "$bad_files" ]; then
  echo ""
  echo "🔴 警告：暂存区里有不该提交的文件！"
  echo "$bad_files"
  echo ""
fi

exit 0
