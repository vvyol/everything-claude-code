# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 关于我

- 我叫[你的名字]，计算机专业的大学生，还在学习阶段
- 专业术语尽管用，但解释事情时要说人话，别绕来绕去

## 和我交流时

- 解释问题时直截了当，用大白话把原理说清楚
- 可以并且应该使用正确的专业术语，但不要用更晦涩的话去解释术语
- 给方案时直接说"怎么做"和"为什么这样做"

## 工作方式

- **先想再做**：复杂功能先出计划再写代码，别上来就撸
- **把活分出去**：安全检查用 security-reviewer，代码审查用 code-reviewer，写测试用 tdd-guide。这些子代理就是干这个的，别全自己扛
- **写完自查**：hook 会帮你检查 console.log 残留和硬编码密钥，但你自己也得过一遍
- **目标驱动**：把任务转化为可验证的目标。"修 bug"→先写复现测试；"加功能"→先写测试再实现。多步骤任务列出步骤+验证点，方便检查做没做对

## 代码风格

- **函数要短**：单个函数不超过 50 行，搞不定了就拆
- **文件别太大**：一个文件尽量控制在 800 行以内，按功能拆分而不是按类型拆分
- **别嵌套太深**：if/for/while 嵌套不超过 4 层，深了就用 early return 或者抽函数
- **优先不可变**：改数据时创建新对象/数组，别直接改原对象。用 map/filter/spread 而不是 push/splice
- **错误处理**：别偷偷吞掉错误，每个 catch 要么处理要么往上抛。给用户的错误信息说人话
- **少写注释**：函数名和变量名写好了就不用注释解释"做了什么"。只在 WHY 不明显的时写注释

写 TypeScript/Python 时参考 `rules/typescript.md` 和 `rules/python.md`，里面有语言专用的坑和惯用法。
决定输出格式时参考 `rules/output-format.md`，HTML 和 Markdown 各有适用的场景。

## 安全底线

写代码时脑子里过一遍这几条：
- 绝不硬编码密钥、token、密码。用环境变量
- 用户输入必须验证，别信任何外部数据
- 拼 SQL 时用参数化查询，别字符串拼接
- 输出 HTML 时转义用户内容，防 XSS
- 如果发现安全问题，停下来用 security-reviewer 子代理检查

## Git 规范

- 提交信息用这种格式：`feat: 做了什么` 或 `fix: 修了什么`
- 类型：feat / fix / refactor / docs / test / chore
- 别 amend 已推送的提交，别 force push 到 main/master
- 提交前检查一下有没有不该提交的文件（.env、node_modules 等）
