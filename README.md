# Everything Claude Code

一键安装全套 Claude Code 配置：Plugins、Skills、Rules、Hooks、MCP Servers。

## 快速开始

```bash
git clone https://github.com/[your-username]/everything-claude-code.git
cd everything-claude-code
./install.sh
```

按提示一步步选择即可。想跳过所有交互直接装：

```bash
./install.sh --all
```

## 包含什么

### Plugins（4 个）

| 插件 | 说明 |
|------|------|
| `superpowers@claude-plugins-official` | 18 个专业技能（brainstorming、systematic-debugging、TDD 等） |
| `skill-creator@claude-plugins-official` | 创建和优化自定义 skill |
| `frontend-design@claude-plugins-official` | 高质量前端 UI 生成 |
| `claude-hud@claude-hud` | 终端状态栏增强 |

### Rules（6 个编程规范）

| 文件 | 内容 |
|------|------|
| `code-quality.md` | 通用代码质量规范（函数长度、嵌套深度、文件组织等） |
| `typescript.md` | TS/JS 编码规范（类型标注、错误处理、Zod 校验） |
| `python.md` | Python 编码规范（PEP 8、Pydantic、不可变优先） |
| `security.md` | 安全底线（禁止硬编码密钥、SQL 拼接、XSS） |
| `git-workflow.md` | Git 提交规范和 PR 流程 |
| `output-format.md` | AI 输出格式选择（HTML vs Markdown） |

### Hooks（3 个自动检查）

| 脚本 | 触发时机 | 作用 |
|------|---------|------|
| `post-edit-check.sh` | 每次编辑代码文件后 | 检查 console.log 残留和硬编码密钥 |
| `pre-commit-check.sh` | git commit/push 前 | 检查暂存区是否有不该提交的文件 |
| `stop-summary.sh` | 会话结束时 | 提醒未提交的改动 |

### MCP Servers（28 个可选）

涵盖：GitHub、Jira、Playwright、Cloudflare、Vercel、Supabase、Context7、记忆系统、浏览器自动化、AI 推理、测试评估等。

安装时可选「推荐安装」（10 个精选）或手动勾选。

### 自定义 Skills（1 个）

- `summary` — `/Summary` 命令，抓取网页文章、AI 总结、导出 Word/PDF

## 安装后待办

1. 编辑 `~/.claude/CLAUDE.md`，把 `[你的名字]` 替换成你的信息
2. 编辑 `~/.claude/settings.local.json`，填入真实的 API key（搜索 `YOUR_`）
3. 重启 Claude Code

## 手动安装

如果不想用安装脚本，也可以手动复制：

```bash
# Rules
cp rules/*.md ~/.claude/rules/

# Hooks
cp hooks/*.sh ~/.claude/hooks/
chmod +x ~/.claude/hooks/*.sh

# Custom skills
cp -r skills/summary ~/.claude/skills/

# CLAUDE.md
cp templates/CLAUDE.md ~/.claude/CLAUDE.md
```

plugins 和 MCP 的配置比较复杂，建议用 install.sh 处理。

## 只安装某一部分

install.sh 的每个步骤都会询问确认，你可以只装想要的：

- 只想装 rules → 跑到 Step 2 确认后退出
- 只想装 hooks → 跑到 Step 3 确认后退出
- 只想配 MCP → 跑到 Step 5 确认后退出

## 需要的前置条件

- [Claude Code CLI](https://docs.anthropic.com/en/docs/claude-code/overview) 已安装
- macOS 或 Linux（Windows 用 WSL）
- `python3`（MCP 配置合并用）
- `npx` / `uvx`（对应 MCP server 的运行时）

## 文件结构

```
everything-claude-code/
├── install.sh                     # 安装脚本
├── templates/
│   ├── CLAUDE.md                  # CLAUDE.md 模板
│   ├── settings.extend.json       # settings 模板（hooks + 权限 + plugins）
│   └── mcp-servers.json           # 28 个 MCP server 定义
├── rules/                         # 6 个编程规范
├── hooks/                         # 3 个检查脚本
├── skills/                        # 自定义 skills
│   └── summary/                   # 网页文章总结 skill
└── README.md
```

## 常见问题

**Q: 会和现有配置冲突吗？**
A: install.sh 会先备份旧文件到 `~/.claude/backups/`，然后合并写入。已有的文件会提示你选择备份/跳过。

**Q: 怎么卸载某个部分？**
A: 直接删除对应的文件就行。比如 `rm ~/.claude/rules/python.md`。MCP 和 hooks 需要编辑 `~/.claude/settings.local.json`。

**Q: 28 个 MCP 全装会不会影响性能？**
A: 会。MCP server 数量影响启动速度和 context 消耗。建议选推荐安装（10 个）或按需选择。

## License

MIT
