# PostHog

- **入口**：PostHog 的 MCP 连接器（各 agent 自己配置，配了就在工具列表里）；网页端在 PostHog 官网登录，也可在共享 Chrome 里打开。
- **能查**：产品事件、访问来源与 UTM 归因、漏斗与留存、会话录像。
- **约定**：Tutti 的事件清单、开关和 UTM 命名见 Tutti 的 Notion「获客归因与 PostHog 运维」；生成推广链接用 Tutti 仓库的 skill `utm-link`。
- **限制**：只读查询；不改项目设置、不删数据。
