---
name: obsidian-vault
description: 用户 Obsidian 库的约定：在哪、哪些能写、文档与博客文章怎么命名和放置。读或写 Obsidian 库里的文件、找私密文档（基础设施 SOP、账号信息）、新建或编辑博客文章（posts）时加载。
---

# Obsidian 库

库在 iCloud 同步目录 `~/Library/Mobile Documents/iCloud~md~obsidian/Documents/obsidian/`，跨设备同步。

- **默认只读**：库是用户自己的手写空间。没有用户明确说「存到 Obsidian / 保存到库里」，不在库里产出任何文件；临时产物放会话的 scratchpad。
- **私密文档在这里**：基础设施 SOP、账号信息等放库里，不放 memory 或公开仓库。
- **一般文档**：放 `docs/`，文件名用 `yyMMdd-` 前缀，文件名即标题，正文不写一级标题。
- **博客文章**：放 `posts/`，文件名即标题、不加日期前缀；由根目录 `posts.base` 追踪（frontmatter `posts == true`）。创建或编辑前先读 `posts/SCHEMA.md`，字段和标签词表以它为准。
- witness 系统读 daily note 但从不写库，见 `~/witness` 的 witness skill。
