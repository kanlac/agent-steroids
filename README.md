# agent-steroids

Claude Code / Codex / Antigravity 通用增强插件集合。这个仓库同时兼容三种 agent runtime，但各插件的 runtime 覆盖不同。插件按用途分类，方便在不同环境中按需启用：

- `steroids`：主体 Skills 和通用 workflow。
- `dispatch`：跨 agent 派发，统一模型 / effort 选择、任务交接、结果验收与实时车道看板（`dispatch` skill）；多车道长期编排的编排者准则与批次调度（`orchestrator` skill）。
- `telegram`：Claude Code 专用的 Telegram agent 运维、通知 MCP、Telegram hook。
- `chrome`：可选的共享有头 Chrome provider。每个 OS 用户按需启动一份 Chrome，Claude Code / Codex 通过 `cdp-chrome` skill 操作。
- `personal`：作者自己跨 agent 用的 skill（共享主机规矩、数据源目录、Obsidian 库约定），对他人多半没用。

`steroids`、`dispatch`、`chrome` 和 `personal` 的 canonical skills 位于 `plugins/<plugin>/skills/` 并可跨 runtime 复用（均提供 `.claude-plugin`、`.codex-plugin`、`.antigravity-plugin` 三份 manifest）；`telegram` 保持 Claude Code 专用。

## 安装

安装、升级、启用流程统一见 [`INSTALL.md`](INSTALL.md)。如果让 agent 帮你安装，直接让它先读取这份安装手册即可。

## 插件拆分与依赖

详细设计见 [`docs/tech/20260518-plugin-split.md`](docs/tech/20260518-plugin-split.md)。核心原则：插件之间优先依赖能力（capability），不要把 provider 写死成硬依赖。例如 `paper-download` 需要 `headed-browser` 能力，但不一定需要安装 `chrome/cdp-chrome`；如果用户环境已有 Codex Chrome plugin 或原生 browser-use，就可以直接使用现有 provider。

| Plugin | Runtime | 包含内容 | 硬依赖 | 可选 / capability 依赖 |
|---|---|---|---|---|
| [`steroids`](plugins/steroids/) | Claude + Codex + Antigravity | 主体 Skills：文档处理、书籍阅读、PDF 导出、网页剪藏、论文下载、Agent 记忆管理（诊断/整理/吸收）、中文 ZIP 解压和 Claude Code 限额续跑，以及 `/song`（Claude Code only） | 无 | `paper-download` / `clipping` 的登录态或 CAPTCHA 场景需要 `headed-browser` |
| [`dispatch`](plugins/dispatch/) | Claude + Codex + Antigravity | `dispatch` skill：按任务特长、复杂度和成本选择模型，统一 effort 标尺，sub-agent / 外部模型 CLI 交接与结果验收，以及按编排者隔离、共用服务的零依赖只读车道看板；`orchestrator` skill：多车道编排者准则与批次调度 | Python 3（仅标准库） | 映射到当前 runtime 或本机可用的 agent CLI |
| [`telegram`](plugins/telegram/) | Claude Code only | `telegram-agents`、`/tg-*`、`/check-release`、`telegram-notify` MCP、Telegram time hook | Claude Code + official Telegram plugin；心跳 workflow 需 Telethon/tmux/launchd | 无 |
| [`personal`](plugins/personal/) | Claude + Codex + Antigravity | `mac-mini`、`disk-cleanup`、`data-sources`、`obsidian-vault` | 无 | 无 |
| [`chrome`](plugins/chrome/) | Claude + Codex + Antigravity | `cdp-chrome` 读取当前用户的 steroids 配置，按需启动并复用有头 Chrome，通过 `page.mjs` 操作页面 | Chrome、Node ≥ 22（`page.mjs` 用内置 WebSocket） | 提供 `headed-browser`，可被 Codex Chrome plugin / 原生 browser-use 替代 |

## Skills

| Skill | Plugin | 说明 |
|-------|--------|------|
| [`mac-mini`](plugins/personal/skills/mac-mini/SKILL.md) | `personal` | 共用主机规矩与磁盘告警。 |
| [`disk-cleanup`](plugins/personal/skills/disk-cleanup/SKILL.md) | `personal` | macOS 磁盘诊断、APFS 共享空间核对和按授权清理。 |
| [`data-sources`](plugins/personal/skills/data-sources/SKILL.md) | `personal` | 外部数据源目录与调研规矩（先规划对齐、主动提数据源需求），覆盖 Semrush、Similarweb、GSC、PostHog、Reddit、X/Twitter、搜索建议、Google Trends、Bright Data、域名情报与平台变更等访问手法与避坑。 |
| [`obsidian-vault`](plugins/personal/skills/obsidian-vault/SKILL.md) | `personal` | Obsidian 笔记库约定。 |
| [`cjk-zip`](plugins/steroids/skills/cjk-zip/SKILL.md) | `steroids` | 处理中文 ZIP 文件名乱码和截断压缩包。 |
| [`claude-limit-resume`](plugins/steroids/skills/claude-limit-resume/SKILL.md) | `steroids` | 五小时限额重置后，从终端向原 Remote Control 会话发送继续消息。 |
| [`extract-to-md`](plugins/steroids/skills/extract-to-md/SKILL.md) | `steroids` | 将网页导出内容或 PDF 报告重构为可编辑 Markdown。处理断行修复、段落结构恢复、图片插入等。 |
| [`read-book`](plugins/steroids/skills/read-book/SKILL.md) | `steroids` | EPUB 书籍中英双语翻译，以及阅读和讨论书籍内容。 |
| [`youtube-bilingual-transcript`](plugins/steroids/skills/youtube-bilingual-transcript/SKILL.md) | `steroids` | 把 YouTube 链接转成中英对照单页 HTML 阅读稿。yt-dlp 抓字幕+章节，agent 翻译并策展，脚本渲染带时间戳跳转、带序号章节目录、重点高亮、专有名词内联点击注释。 |
| [`html-to-pdf`](plugins/steroids/skills/html-to-pdf/SKILL.md) | `steroids` | 将样式化 HTML 转为高质量单页 PDF。自动处理动态元素（scroll-snap、CSS 动画、IntersectionObserver），含可复用生成脚本。 |
| [`dispatch`](plugins/dispatch/skills/dispatch/SKILL.md) | `dispatch` | 把一件活派给 subagent 或其他模型 CLI：每次显式指定并核验模型 / effort，配合模型推荐表、调用契约、静默失败排查、显式 session 串行续问，以及怎么审收回来的报告；`dispatch.py` 派活与续跑自动登记、手动车道必填真实存活 PID（无独立 PID 的宿主子代理不登记）、阶段更新、issue 链接关联与跳转、会话 ID 与续接命令复制，以及按编排者 ID 隔离的 Tailscale / MagicDNS 只读编排看板（运行中与最近结束 20 条的共享时间线，累计完成 / 失败 / 中止计数，标出推理强度与已运行时长）。 |
| [`orchestrator`](plugins/dispatch/skills/orchestrator/SKILL.md) | `dispatch` | 同时管很多条 agent 车道的编排者用：只派活、拍板、汇报，核实与交叉评审（另一家模型评）派给别人，授权范围内能自己定的不问用户、对外发布按用户授权走（未授权先给草稿）、钱和产品方向等才问；等用户拍板时只卡那一条线，其余高优先级工作照常派、车道排满；车道收尾只清可再生成的中间产物（报告、事件流、会话号和续跑材料保留）、看板与实际一致；4 个以上 agent 的编排表与多线长期并行的故障点。看板与派活命令复用 `dispatch` skill 的 `dispatch.py`。 |
| [`clipping`](plugins/steroids/skills/clipping/SKILL.md) | `steroids` | 将网页文章保存为本地 Markdown 笔记。支持微信公众号等 JS 渲染页面；对信息图/表格截图可使用 PaddleOCR 提取文本并重构为 Markdown 表格。 |
| [`paper-download`](plugins/steroids/skills/paper-download/SKILL.md) | `steroids` | 学术论文检索与下载。三级策略：HTTP/OA 直链、headless 解析、headed browser 登录/CAPTCHA。`cdp-chrome` 只是可选 provider。 |
| [`clash-verge-config`](plugins/steroids/skills/clash-verge-config/SKILL.md) | `steroids` | Clash Verge Rev / mihomo / Stash 客户端配置即代码：保留字段与 enhance 管线、不中断 provider 热刷新、隔离内核验收、Stash Override、运行态 controller、规则/provider/真实连接闭环、DNS 与浏览器泄漏、TUN 回环。 |
| [`skill-console`](plugins/steroids/skills/skill-console/SKILL.md) | `steroids` | 生成本地 Skill 清单控制台，审计 token 用量、description token、重复项路径、Skill 内容预览，并导出选中 Skill 的 `{name, path}` JSON。 |
| [`hippocampus`](plugins/steroids/skills/hippocampus/SKILL.md) | `steroids` | 管理 Agent 记忆与上下文：①诊断与治疗——扫描全局/项目指令、auto-memory、当前工具定义、skills 与文档，按体量/可用性/新鲜度/矛盾四维打分，生成「记忆精神科确诊书」和逐项确认的 ReviewTable；②吸收新知识——把教训路由到唯一归属并重构，而非追加笔记。内置最短充分表达、渐进披露、工具描述去噪和 auto-memory 中性原则。 |
| [`telegram-agents`](plugins/telegram/skills/telegram-agents/SKILL.md) | `telegram` | Telegram agent 配置与管理。包括 tmux 会话、Telethon 调度器、launchd 心跳定时任务。 |
| [`cdp-chrome`](plugins/chrome/skills/cdp-chrome/SKILL.md) | `chrome` | 可选的共享有头 Chrome provider。适合需要持久登录态、网站验证控件的无障碍协助、反 bot 页面或 live site inspection 的环境；自带 `page.mjs` 按编号操作页面（编号元素表 + 真实输入事件 + 批量动作 + 执行日志），可选用 TypeSafe Jev 做多步子任务的快速决策；可选的远程 MCP 入口（`remote-mcp.mjs`）供 Claude / ChatGPT 网页端连接器经 Cloudflare Access + Tunnel 使用；明确独立 CDP profile 与日常 Chrome 的验证边界。 |

## Commands（Claude Code）

| 命令 | Plugin | 说明 |
|------|--------|------|
| [`/song <query>`](plugins/steroids/commands/song.md) | `steroids` | 搜索歌词、翻译为中文，收集趣闻和流行文化梗。 |
| [`/check-release`](plugins/telegram/commands/check-release.md) | `telegram` | 检查 Claude Code 版本更新，通过 Telegram 发送发布报告或 Anthropic 新闻简报。 |
| [`/tg-status`](plugins/telegram/commands/tg-status.md) | `telegram` | 查看所有 Telegram agent 的运行状态。 |
| [`/tg-restart <agent>`](plugins/telegram/commands/tg-restart.md) | `telegram` | 重启指定 Telegram agent 的 channel 会话。 |
| [`/tg-logs [lines]`](plugins/telegram/commands/tg-logs.md) | `telegram` | 查看心跳调度器日志。 |

## Hooks（Claude Code）

| Hook | Plugin | 说明 |
|------|--------|------|
| Telegram time awareness | `telegram` | 在 Telegram reply tool call 前注入当前本地时间，避免主动推送/回复缺少时间上下文。 |

## MCP Servers

| Server | Plugin | Runtime | 说明 |
|--------|--------|---------|------|
| [`cdp-chrome` 远程入口](plugins/chrome/skills/cdp-chrome/references/setup-mcp-connector.md) | `chrome` | 可选的 Claude / ChatGPT 网页连接器 | 显式部署的远程 MCP，经鉴权代理调用共享 Chrome。 |
| [`telegram-notify`](plugins/telegram/mcp-servers/telegram-notify/) | `telegram` | Claude Code only | 轻量级 Telegram 通知服务，供 agent 发送消息。 |

## Scripts

| 脚本 | 说明 |
|------|------|
| [`chrome-instances`](scripts/chrome-instances) | 管理 macOS 上的多 Chrome 实例。列出所有实例及其 Profile/窗口，按 PID 或名称聚焦窗口。通过 AppleScript 解析窗口标题，无需调试端口。`chrome-instances install` 一键 symlink 到 `~/.local/bin`。 |

## 项目结构

```
agent-steroids/
  INSTALL.md            # 唯一安装手册：给 human/agent 安装时读取
  .agents/plugins/      # Codex marketplace 配置（只列跨运行时 skill 插件）
  .claude-plugin/       # Claude marketplace 配置（列全部插件）
  scripts/              # 独立 CLI 工具
  plugins/
    steroids/            # 主体 skills 和通用 commands
    dispatch/           # 跨 agent 派发与多车道编排 skills（Claude + Codex）
    telegram/           # Telegram skill/commands/MCP/hooks
    chrome/             # cdp-chrome provider 和可选的远程 MCP
    personal/           # 个人环境与工作约定
  docs/
    tech/               # 技术方案和架构设计
    research/           # 调研、对比分析
```

## License

MIT
