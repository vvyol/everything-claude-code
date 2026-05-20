# Git 工作流规范

## 提交信息格式

```
<type>: <描述>
```

类型：`feat` / `fix` / `refactor` / `docs` / `test` / `chore` / `perf` / `ci`

例子：
- `feat: 添加用户登录功能`
- `fix: 修复登录后 token 不刷新`
- `refactor: 把认证逻辑抽成独立模块`

## 提交前检查

- 别提交 .env、node_modules、.DS_Store
- 别提交有 console.log 的代码
- 确保代码能跑通（至少没语法错误）

## PR 规范

- 开始前先拉最新代码
- 总结改了啥、为什么这样改
- 附上测试计划

## 禁止操作

- 别 force push 到 main/master
- 别 amend 已经推送到远程的提交
- 别跳过 hooks（--no-verify）
