# TypeScript/JavaScript 编码规范

> 本文件是 code-quality.md 在 TS/JS 场景下的补充

## 类型

- **公共 API 必须标注类型**：导出的函数、共享工具函数、组件 props 都要显式写明参数和返回值类型
- **避免 `any`**：对外部输入用 `unknown` 然后做类型收窄；别图省事甩个 `any`
- **接口 vs 类型别名**：对象形状用 `interface`，联合类型/交叉类型/映射类型用 `type`
- **不用 `React.FC`**：直接声明 props 类型就行，没必要用它

```typescript
// ❌ 公共函数没类型
export function formatUser(user) { ... }

// ✅ 显式类型
interface User { id: string; email: string }
export function formatUser(user: User): string { ... }
```

## 不可变

创建新对象/数组，别改原数据：

```typescript
// ❌ 直接改原对象
items.push(newItem)

// ✅ 创建新数组
const updated = [...items, newItem]
```

## 错误处理

- 用 `try/catch` + `async/await`，别用 `.then().catch()` 链
- catch 到的 error 是 `unknown`，要先做类型收窄再读属性
- 别悄悄吞掉错误

```typescript
try {
  await doSomething()
} catch (error: unknown) {
  const message = error instanceof Error ? error.message : '未知错误'
  throw new Error(`操作失败：${message}`)
}
```

## 输入验证

用 Zod 做 schema 校验，类型可以直接从 schema 推断：

```typescript
import { z } from 'zod'

const userSchema = z.object({
  email: z.string().email(),
  age: z.number().int().min(0).max(150),
})

type UserInput = z.infer<typeof userSchema>
```

## 不该做的

- **别用 `console.log`**：写完了就删掉，用正经的 logger
- **别用 `enum`**：用字符串字面量联合类型代替（除非有互操作需求）
- **别在 `.js` 里裸奔**：至少写 JSDoc 标注类型
- **别给 prettier/eslint 加 disable 注释**：有问题就修代码，不是关掉检查

## 测试

- 纯函数用 `vitest`，组件用 `@testing-library/react`
- 关注行为而非实现细节，别测 "调没调某个内部方法"
