#!/bin/bash
set -euo pipefail

# ============================================================
# Everything Claude Code - 一键安装脚本
# https://github.com/[your-username]/everything-claude-code
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="${HOME}/.claude"
BACKUP_DIR="${CLAUDE_DIR}/backups/$(date +%Y-%m-%d_%H-%M-%S)"
AUTO_MODE=false

# ---- 颜色 ----
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

# ---- 工具函数 ----
section()  { echo -e "\n${BOLD}${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"; echo -e "${BOLD}${CYAN}  $*${NC}"; echo -e "${BOLD}${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"; }
success() { echo -e "  ${GREEN}✅ $*${NC}"; }
warn()    { echo -e "  ${YELLOW}⚠️  $*${NC}"; }
fail()    { echo -e "  ${RED}❌ $*${NC}"; }
info()    { echo -e "  ${BLUE}ℹ️  $*${NC}"; }

confirm() {
  if $AUTO_MODE; then return 0; fi
  local prompt="${1:-继续？}"
  read -r -p "$(echo -e "  ${YELLOW}❓ ${prompt} [Y/n] ${NC}")" answer
  [[ "${answer:-y}" =~ ^[Yy]$ ]]
}

# ---- 参数解析 ----
while [[ $# -gt 0 ]]; do
  case "$1" in
    --all) AUTO_MODE=true; shift ;;
    --help|-h)
      echo "用法: ./install.sh [--all]"
      echo ""
      echo "  --all   非交互模式，全部默认安装"
      exit 0
      ;;
    *) echo "未知参数: $1"; exit 1 ;;
  esac
done

# ============================================================
# 前置检查
# ============================================================
section "🔍 前置检查"

# 检查 claude CLI
if command -v claude &>/dev/null; then
  success "claude CLI 已安装 ($(claude --version 2>/dev/null || echo 'ok'))"
else
  warn "claude CLI 未检测到，请先安装: npm install -g @anthropic-ai/claude-code"
  echo "  继续安装配置文件也可以，但需要 claude CLI 才能使用。"
  confirm "继续？" || exit 0
fi

# 确保 ~/.claude 存在
mkdir -p "${CLAUDE_DIR}/rules" "${CLAUDE_DIR}/hooks" "${CLAUDE_DIR}/skills" "${CLAUDE_DIR}/mcp-configs"
mkdir -p "${BACKUP_DIR}"

bash_perm_ok=false
if [ -f "${CLAUDE_DIR}/settings.local.json" ]; then
  if grep -q '"Bash(\*)"' "${CLAUDE_DIR}/settings.local.json" 2>/dev/null; then
    bash_perm_ok=true
  fi
fi

info "备份目录: ${BACKUP_DIR}"

# ============================================================
# Step 1: 安装 Plugins
# ============================================================
section "📦 Step 1/6: 安装 Claude Code Plugins"

PLUGINS=(
  "superpowers@claude-plugins-official"
  "skill-creator@claude-plugins-official"
  "frontend-design@claude-plugins-official"
)

if confirm "安装 ${#PLUGINS[@]} 个官方插件？"; then
  for plugin in "${PLUGINS[@]}"; do
    echo ""
    info "正在安装 ${plugin}..."
    if claude plugins install "${plugin}" 2>&1; then
      success "${plugin} 安装完成"
    else
      warn "${plugin} 安装失败，跳过"
    fi
  done

  # claude-hud 来自自定义 marketplace
  echo ""
  if confirm "安装 claude-hud（状态栏增强插件）？"; then
    # 注册 marketplace
    CLAUDE_JSON="${CLAUDE_DIR}/settings.json"
    if [ -f "${CLAUDE_JSON}" ]; then
      tmp=$(mktemp)
      python3 -c "
import json, sys
with open('${CLAUDE_JSON}') as f:
    data = json.load(f)
data.setdefault('extraKnownMarketplaces', {})['claude-hud'] = {
    'source': {'source': 'git', 'url': 'https://github.com/jarrodwatts/claude-hud.git'}
}
json.dump(data, open('${tmp}','w'), indent=2)
" 2>/dev/null && mv "${tmp}" "${CLAUDE_JSON}" || rm -f "${tmp}"
    fi
    info "正在安装 claude-hud@claude-hud..."
    if claude plugins install "claude-hud@claude-hud" 2>&1; then
      success "claude-hud 安装完成"
    else
      warn "claude-hud 安装失败，跳过"
    fi
  fi
else
  info "跳过插件安装"
fi

# ============================================================
# Step 2: 安装 Rules
# ============================================================
section "📋 Step 2/6: 安装 Rules（编程规范）"

RULES_SRC="${SCRIPT_DIR}/rules"
shopt -s nullglob
rule_files=("${RULES_SRC}"/*.md)
shopt -u nullglob

if [ ${#rule_files[@]} -eq 0 ]; then
  fail "未找到 rule 文件，请确认 rules/ 目录存在"
else
  echo "  将安装以下 rule 文件："
  for f in "${rule_files[@]}"; do
    echo "    - $(basename "$f")"
  done
  echo ""

  if confirm "复制 rules 到 ~/.claude/rules/？"; then
    for src in "${rule_files[@]}"; do
      name=$(basename "$src")
      dst="${CLAUDE_DIR}/rules/${name}"
      if [ -f "${dst}" ]; then
        cp "${dst}" "${BACKUP_DIR}/${name}"
        info "已备份旧文件: ${BACKUP_DIR}/${name}"
      fi
      cp "${src}" "${dst}"
    done
    success "Rules 安装完成"
  else
    info "跳过 rules 安装"
  fi
fi

# ============================================================
# Step 3: 安装 Hooks
# ============================================================
section "🪝 Step 3/6: 安装 Hooks（自动检查脚本）"

HOOKS_SRC="${SCRIPT_DIR}/hooks"
shopt -s nullglob
hook_files=("${HOOKS_SRC}"/*.sh)
shopt -u nullglob

if [ ${#hook_files[@]} -eq 0 ]; then
  fail "未找到 hook 文件，请确认 hooks/ 目录存在"
else
  echo "  将安装以下 hook 脚本："
  for f in "${hook_files[@]}"; do
    echo "    - $(basename "$f")"
  done
  echo ""

  if confirm "安装 hooks？"; then
    # 复制脚本
    for src in "${hook_files[@]}"; do
      name=$(basename "$src")
      cp "${src}" "${CLAUDE_DIR}/hooks/${name}"
      chmod +x "${CLAUDE_DIR}/hooks/${name}"
    done
    success "Hook 脚本复制完成"

    # 注入 hook 配置到 settings.local.json
    info "正在配置 hooks..."
    SETTINGS_FILE="${CLAUDE_DIR}/settings.local.json"
    HOOKS_CONFIG='
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Write|Edit|MultiEdit",
        "hooks": [
          {
            "type": "command",
            "command": "case \"${CLAUDE_TOOL_INPUT_FILE_PATH}\" in *.eslint*|*.prettier*|tsconfig*.json|.eslintrc*|.prettierrc*|.stylelint*|.markdownlint*|.hadolint*|biome.json|.biome.json|.editorconfig|commitlint.config.*) echo '"'"'⛔ 不要改 linter/formatter 配置文件。修代码，不是关检查。'"'"' && exit 1 ;; esac; exit 0"
          }
        ]
      }
    ],
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "case \"${CLAUDE_TOOL_INPUT_FILE_PATH}\" in *.ts|*.tsx|*.js|*.jsx) echo '"'"'💡 编辑了 JS/TS 文件，记得跑 typecheck 和格式化'"'"' ;; esac"
          },
          {
            "type": "command",
            "command": "bash ~/.claude/hooks/post-edit-check.sh"
          }
        ]
      },
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "bash ~/.claude/hooks/pre-commit-check.sh"
          }
        ]
      }
    ],
    "Stop": [
      {
        "matcher": "",
        "hooks": [
          {
            "type": "command",
            "command": "bash ~/.claude/hooks/stop-summary.sh"
          }
        ]
      }
    ]
  }
}'

    # 使用 python3 合并 JSON（更可靠）
    python3 -c "
import json, os, sys

settings_path = '${SETTINGS_FILE}'
hooks_json = '''${HOOKS_CONFIG}'''
hooks_data = json.loads(hooks_json)

# 读取现有配置
if os.path.exists(settings_path):
    with open(settings_path) as f:
        try:
            data = json.load(f)
        except json.JSONDecodeError:
            data = {}
else:
    data = {}

# 合并 hooks
data['hooks'] = hooks_data['hooks']

with open(settings_path, 'w') as f:
    json.dump(data, f, indent=2, ensure_ascii=False)
print('Hooks 配置写入完成')
" 2>&1 && success "Hooks 配置写入 ${SETTINGS_FILE}" || fail "Hooks 配置写入失败，请手动设置"
  else
    info "跳过 hooks 安装"
  fi
fi

# ============================================================
# Step 4: 安装 CLAUDE.md
# ============================================================
section "📝 Step 4/6: 安装 CLAUDE.md"

CLAUDE_MD_SRC="${SCRIPT_DIR}/templates/CLAUDE.md"
CLAUDE_MD_DST="${CLAUDE_DIR}/CLAUDE.md"

if [ ! -f "${CLAUDE_MD_SRC}" ]; then
  fail "未找到 templates/CLAUDE.md"
else
  if [ -f "${CLAUDE_MD_DST}" ]; then
    warn "~/.claude/CLAUDE.md 已存在"
    echo ""
    echo "  选项："
    echo "    [b] 备份旧文件，用新的替换"
    echo "    [s] 跳过，保留现有"
    if ! $AUTO_MODE; then
      read -r -p "$(echo -e "  ${YELLOW}❓ 选择 [b/s] ${NC}")" choice
    else
      choice="b"
    fi
    case "${choice}" in
      b|B)
        cp "${CLAUDE_MD_DST}" "${BACKUP_DIR}/CLAUDE.md"
        info "旧文件已备份到 ${BACKUP_DIR}/CLAUDE.md"
        cp "${CLAUDE_MD_SRC}" "${CLAUDE_MD_DST}"
        success "CLAUDE.md 已更新"
        warn "请编辑 ~/.claude/CLAUDE.md，把 [你的名字] 替换成你的真实信息"
        ;;
      *)
        info "保留现有 CLAUDE.md"
        ;;
    esac
  else
    cp "${CLAUDE_MD_SRC}" "${CLAUDE_MD_DST}"
    success "CLAUDE.md 已安装"
    warn "请编辑 ~/.claude/CLAUDE.md，把 [你的名字] 替换成你的真实信息"
  fi
fi

# ============================================================
# Step 5: 配置 MCP Servers
# ============================================================
section "🔌 Step 5/6: 配置 MCP Servers"

MCP_SRC="${SCRIPT_DIR}/templates/mcp-servers.json"

if [ ! -f "${MCP_SRC}" ]; then
  fail "未找到 templates/mcp-servers.json"
else
  echo "   可用 MCP Server 列表（共 28 个）："
  echo ""

  # 解析并列出所有 MCP server
  python3 -c "
import json
with open('${MCP_SRC}') as f:
    servers = json.load(f).get('mcpServers', {})

categories = {
    '🔧 开发工具': ['github', 'gitlab'],
    '📄 文档 & 搜索': ['context7', 'exa-web-search', 'cloudflare-docs'],
    '🧠 记忆 & 知识': ['memory', 'omega-memory', 'longhand'],
    '🌐 浏览器 & 自动化': ['playwright', 'browserbase', 'browser-use'],
    '🎨 前端 & UI': ['magic', 'frontend-design'],
    '☁️ 部署 & 平台': ['vercel', 'railway', 'cloudflare-workers-builds', 'cloudflare-workers-bindings'],
    '📊 数据 & 分析': ['clickhouse', 'cloudflare-observability', 'supabase'],
    '🤖 AI & 推理': ['sequential-thinking', 'fal-ai', 'token-optimizer'],
    '📋 项目管理': ['jira', 'confluence'],
    '🔬 测试 & 质量': ['evalview'],
    '📁 文件系统': ['filesystem'],
    '🌍 数据采集': ['firecrawl'],
    '🔗 其他': ['devfleet', 'laraplugins', 'railway'],
}

printed = set()
for cat, names in categories.items():
    matched = [n for n in names if n in servers]
    if matched:
        print(f'  {cat}:')
        for n in matched:
            desc = servers[n].get('description', '')
            # truncate description
            if len(desc) > 70:
                desc = desc[:67] + '...'
            print(f'    {n:30s} {desc}')
            printed.add(n)
    print()

# print any remaining
remaining = [n for n in servers if n not in printed]
if remaining:
    print('  🔗 其他:')
    for n in remaining:
        desc = servers[n].get('description', '')
        if len(desc) > 70:
            desc = desc[:67] + '...'
        print(f'    {n:30s} {desc}')
" 2>&1

  echo ""
  if confirm "配置 MCP servers？"; then
    echo ""
    echo "  选择安装方式："
    echo "    [a] 全部安装（28 个，注意 context 消耗）"
    echo "    [r] 推荐安装（10 个精选，适合大多数场景）"
    echo "    [m] 手动选择"
    echo "    [s] 跳过"
    if ! $AUTO_MODE; then
      read -r -p "$(echo -e "  ${YELLOW}❓ 选择 [a/r/m/s] ${NC}")" mode
    else
      mode="r"
    fi

    case "${mode}" in
      a)
        SELECTED="ALL"
        ;;
      r)
        SELECTED="github,context7,playwright,sequential-thinking,memory,devfleet,token-optimizer,evalview,filesystem,exa-web-search"
        ;;
      m)
        echo ""
        echo "  输入要安装的 server 名字，逗号分隔（如: github,context7,playwright）"
        echo "  输入 all 全部安装"
        read -r -p "$(echo -e "  ${YELLOW}❓ 选择: ${NC}")" SELECTED
        ;;
      *)
        SELECTED=""
        ;;
    esac

    if [ -n "${SELECTED}" ] && [ "${SELECTED}" != "s" ]; then
      python3 -c "
import json, os

with open('${MCP_SRC}') as f:
    mcp_data = json.load(f)

if '${SELECTED}' == 'ALL':
    selected_servers = mcp_data['mcpServers']
else:
    names = [n.strip() for n in '${SELECTED}'.split(',')]
    selected_servers = {}
    for name in names:
        if name in mcp_data['mcpServers']:
            selected_servers[name] = mcp_data['mcpServers'][name]
        else:
            print(f'⚠️  未知 server: {name}')

# 写入 settings.local.json
settings_path = '${CLAUDE_DIR}/settings.local.json'
if os.path.exists(settings_path):
    with open(settings_path) as f:
        try:
            data = json.load(f)
        except json.JSONDecodeError:
            data = {}
else:
    data = {}

data['mcpServers'] = selected_servers

with open(settings_path, 'w') as f:
    json.dump(data, f, indent=2, ensure_ascii=False)

print(f'✅ 已配置 {len(selected_servers)} 个 MCP server')
" 2>&1

      echo ""
      warn "注意：MCP server 中带有 YOUR_*_HERE 占位符的，需要手动编辑"
      echo "  文件: ${CLAUDE_DIR}/settings.local.json"
      echo "  把 YOUR_*_HERE 替换成真实的 API key/token/URL"
    fi
  else
    info "跳过 MCP 配置"
  fi
fi

# ============================================================
# Step 6: 配置权限
# ============================================================
section "🔑 Step 6/6: 配置权限"

if confirm "添加常用权限到 settings.local.json？"; then
  python3 -c "
import json, os

settings_path = '${CLAUDE_DIR}/settings.local.json'
if os.path.exists(settings_path):
    with open(settings_path) as f:
        try:
            data = json.load(f)
        except json.JSONDecodeError:
            data = {}
else:
    data = {}

permissions = data.setdefault('permissions', {})
allow_list = permissions.setdefault('allow', [])

new_perms = [
    'Bash(claude plugin *)',
    'Bash(npm *)', 'Bash(npx *)', 'Bash(git *)', 'Bash(gh *)',
    'Bash(brew *)', 'Bash(curl *)', 'Bash(ls *)', 'Bash(cp *)',
    'Bash(mkdir *)', 'Bash(rm *)', 'Bash(find *)', 'Bash(cat *)',
    'Bash(grep *)', 'Bash(python3 *)', 'Bash(pip3 *)', 'Bash(bun *)',
    'Bash(docker *)', 'Bash(chmod *)', 'Bash(kill *)', 'Bash(pkill *)',
    'Bash(open *)', 'Skill(*)', 'WebSearch', 'WebFetch(*)', 'Read(*)',
]

added = 0
for p in new_perms:
    if p not in allow_list:
        allow_list.append(p)
        added += 1

permissions.setdefault('defaultMode', 'acceptEdits')
data['permissions'] = permissions

with open(settings_path, 'w') as f:
    json.dump(data, f, indent=2, ensure_ascii=False)

print(f'✅ 新增 {added} 条权限（共 {len(allow_list)} 条）')
" 2>&1
  success "权限配置完成"
else
  info "跳过权限配置"
fi

# ============================================================
# 安装自定义 Skills
# ============================================================
section "🎯 额外: 安装自定义 Skills"

SKILLS_SRC="${SCRIPT_DIR}/skills"
if [ -d "${SKILLS_SRC}" ]; then
  echo "  自定义 skills:"
  for d in "${SKILLS_SRC}"/*/; do
    [ -d "$d" ] || continue
    echo "    - $(basename "$d")"
  done
  echo ""

  if confirm "安装自定义 skills？"; then
    for src_dir in "${SKILLS_SRC}"/*/; do
      [ -d "$src_dir" ] || continue
      name=$(basename "$src_dir")
      dst_dir="${CLAUDE_DIR}/skills/${name}"
      mkdir -p "${dst_dir}"
      cp -r "${src_dir}"* "${dst_dir}/"
    done
    success "自定义 skills 安装完成"
  fi
else
  info "未找到自定义 skills"
fi

# ============================================================
# 完成
# ============================================================
section "✅ 安装完成！"

echo "  已安装内容总结："
echo ""
echo "  📦 Plugins:   superpowers, skill-creator, frontend-design, claude-hud"
echo "  📋 Rules:     $(ls "${CLAUDE_DIR}/rules/"*.md 2>/dev/null | wc -l | tr -d ' ') 个编程规范"
echo "  🪝 Hooks:     $(ls "${CLAUDE_DIR}/hooks/"*.sh 2>/dev/null | wc -l | tr -d ' ') 个自动检查脚本"
echo "  🔌 MCP:       已配置到 settings.local.json"
echo "  📝 CLAUDE.md: 用户指令文件"
echo ""

warn "待办事项（重要！）："
echo "  1. 编辑 ~/.claude/CLAUDE.md，把 [你的名字] 替换成你的个人信息"
echo "  2. 编辑 ~/.claude/settings.local.json，填入真实的 API key"
echo "  3. 重启 Claude Code 使配置生效"
echo ""

echo -e "  ${GREEN}${BOLD}🎉 享受编程吧！${NC}"
echo ""
