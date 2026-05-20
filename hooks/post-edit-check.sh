#!/bin/bash
# PostToolUse hook: 编辑文件后自动检查
file="$CLAUDE_TOOL_INPUT_FILE_PATH"

# 检查是否是代码文件
case "$file" in
  *.ts|*.tsx|*.js|*.jsx|*.py|*.go|*.rs|*.java|*.kt|*.cpp|*.c|*.swift)
    ;;
  *)
    exit 0
    ;;
esac

warnings=0

# 1. 检查调试输出残留
if grep -n -E 'console\.(log|debug|warn|error)\b|debugger|print\(.*%|NSLog|fmt\.Println|System\.out\.println|println!' "$file" 2>/dev/null; then
  echo "⚠️  上面这些调试输出别忘了删掉再提交"
  warnings=$((warnings + 1))
fi

# 2. 检查可能的硬编码密钥
if grep -qnE "(api_key|apikey|secret|password|token|AUTH_TOKEN)\s*[:=]\s*['\"][a-zA-Z0-9_\-]{16,}" "$file" 2>/dev/null; then
  echo "🔴 警告：文件里可能有硬编码的密钥或 token！"
  warnings=$((warnings + 1))
fi

[ "$warnings" -gt 0 ] && echo ""
exit 0  # 只警告，不阻止
