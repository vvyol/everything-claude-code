# Python 编码规范

> 本文件是 code-quality.md 在 Python 场景下的补充

## 风格

- 遵循 **PEP 8**
- 函数签名要写 **type annotations**
- 用 **black** 格式化，**isort** 排 imports，**ruff** 做 lint

## 不可变

优先用不可变数据结构：

```python
from dataclasses import dataclass
from typing import NamedTuple

# 数据类
@dataclass(frozen=True)
class User:
    name: str
    email: str

# 或者 NamedTuple
class Point(NamedTuple):
    x: float
    y: float
```

操作集合时创建新对象，别原地修改：

```python
# ❌ 原地修改
items.append(new_item)

# ✅ 创建新列表
updated = [*items, new_item]
```

## 错误处理

- 捕获**具体异常**，别用裸 `except:` 或 `except Exception:`
- 每个 except 块要么处理要么往上抛，别悄悄吞掉
- 给用户的错误信息说人话

```python
try:
    result = api.fetch_data(user_id)
except ValueError as e:
    raise ValueError(f"用户 {user_id} 数据格式错误：{e}") from e
except ConnectionError:
    raise RuntimeError("网络连接失败，请稍后重试")
```

## 输入验证

用 **Pydantic** 做数据校验：

```python
from pydantic import BaseModel, EmailStr, Field

class UserInput(BaseModel):
    email: EmailStr
    age: int = Field(ge=0, le=150)
```

## 不该做的

- **别用 `print()` 调试**：写完了就删掉，用 `logging` 模块
- **别用可变默认参数**：`def f(items=[])` 是经典坑
- **别用裸 `except:`**：至少指定 `except Exception:`
- **别在循环里拼字符串**：用 `''.join()` 或 f-string
- **别写 `if x == True`**：直接 `if x`

## 测试

- 用 **pytest**，别用 unittest
- 测试函数名描述行为：`test_raises_error_for_invalid_email`
- 用 fixture 管理测试数据，别在每个测试里重复构造
