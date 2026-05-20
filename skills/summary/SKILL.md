---
name: summary
description: Use when the user sends /Summary or asks to summarize a web article — fetches URL content, summarizes and verifies accuracy, then offers to save as Word or PDF
---

# /Summary — 网页文章总结 & 保存

当用户发送 `/Summary` 时，遵循以下流程：

## 工作流程

### 1. 获取 URL

先问用户要总结的网址是什么。用户可以直接发 `/Summary <URL>`，也可以先发 `/Summary` 再补 URL。

### 2. 获取内容

优先用 `WebFetch` 工具获取网页内容。如果 WebFetch 失败（比如 GitHub 域名被拦截），回退到 `curl`：

```bash
curl -sL "<URL>"
```

### 3. 总结 + 核对

- 用大白话总结文章要点，每个要点写清楚是什么
- **必须对照原文逐条检查**，确保总结没有歪曲原意、没有遗漏关键信息
- 总结末尾写一句"**对你最有用的几个**"，结合你的需求筛选
- 如果原文是英文，用中文总结

### 4. 展示总结给用户看

总结写完后展示给用户，等待用户反馈。如果有不对的地方让用户指出。

### 5. 询问保存格式

总结确认无误后，问用户：

> 要保存为 Word 还是 PDF？还是两种都要？

提供三个选项。不要假设用户一定存哪个格式。

### 6. 生成文件

**保存目录**：默认放在 `~/Desktop/` 下，用户可以指定其他位置。文件名从网页标题提取，如果提取不到就用 `文章总结-YYYY-MM-DD`。

**生成 Word**（`python-docx`）：
- 使用以下 Python 脚本模板，注意调整 `title`、`source`、`content` 变量
- 正文用微软雅黑 10.5pt，标题用系统默认
- 加入来源 URL 和日期

```python
from docx import Document
from docx.shared import Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml.ns import qn
import datetime

doc = Document()

# 默认字体
style = doc.styles['Normal']
font = style.font
font.name = '微软雅黑'
font.size = Pt(10.5)
style.element.rPr.rFonts.set(qn('w:eastAsia'), '微软雅黑')
style.paragraph_format.space_after = Pt(6)
style.paragraph_format.line_spacing = 1.5

# 标题
title = doc.add_heading('总结标题', level=0)
title.alignment = WD_ALIGN_PARAGRAPH.CENTER

# 来源信息
p = doc.add_paragraph()
p.alignment = WD_ALIGN_PARAGRAPH.CENTER
run = p.add_run(f'来源：{url}\n')
run.font.size = Pt(9)
run.font.color.rgb = RGBColor(128, 128, 128)
run = p.add_run(f'原文日期：YYYY-MM-DD | 整理日期：{datetime.date.today()}')
run.font.size = Pt(9)
run.font.color.rgb = RGBColor(128, 128, 128)

doc.add_paragraph()

# 正文（根据实际情况用 add_heading, add_paragraph, List Bullet 等）
# ...

doc.save(save_path)
```

**生成 PDF**（用 `pandoc`）：
- 先把总结写成 markdown 临时文件
- 用 pandoc 转换：`pandoc input.md -o output.pdf --pdf-engine=xelatex -V mainfont="PingFang SC" -V CJKmainfont="PingFang SC"`
- 如果 pandoc 报错字体/引擎问题，回退用 `fpdf` 生成纯文本版 PDF

### 7. 完成后报告

生成完告诉用户文件保存的具体路径。

## 对话示例

```
用户: /Summary https://example.com/article
Claude: [获取内容 → 总结 → 核对 → 展示] 
        要保存为 Word 还是 PDF？还是两种都要？
用户: Word
Claude: [生成 Word] 已保存到 ~/Desktop/文章标题.docx
```
