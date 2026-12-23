# Agent Steroids 安装手册

这份文件是唯一的安装入口。让任意 coding agent 安装本仓库时，先让它读取本文件，再按目标 runtime 执行对应部分。

默认仓库源：`kanlac/agent-steroids`。

## 安装原则

1. 优先使用各 runtime 的插件/marketplace 机制，不要手工复制一份 `skills/` 目录。
2. 默认只安装 `steroids` 主插件；只有需要持久登录态、人工 CAPTCHA、live site inspection 等 `headed-browser` 能力时才安装 `chrome`。
3. `telegram` 是 **Claude Code 专用** 插件；不要在 Codex 中安装/启用 Telegram 插件。
4. 如果 marketplace 或插件已经存在，不要当作失败；继续执行安装、更新或验证步骤。

## Runtime 选择表

| Runtime | 默认安装 | 可选安装 | 不安装 |
|---|---|---|---|
| Claude Code | `steroids` | `dispatch`, `chrome`, `telegram`, `personal` | 无 |
| Codex | `steroids` | `dispatch`, `chrome`, `personal` | `telegram` |
| Antigravity (`agy`) | `steroids` | `dispatch`, `chrome`, `personal` | `telegram` |

## Claude Code

适用场景：Claude Code 使用本仓库的 skills、commands、hooks、MCP server。

```bash
claude plugin marketplace add kanlac/agent-steroids
claude plugin install steroids@agent-steroids
```

按需安装：

```bash
claude plugin install chrome@agent-steroids      # 可选：共享有头 Chrome/CDP provider
claude plugin install dispatch@agent-steroids    # 可选：跨 agent 派发与模型/effort 选择
claude plugin install telegram@agent-steroids    # Claude Code 专用：Telegram agent 运维
claude plugin install personal@agent-steroids    # 作者自用：本机规矩、磁盘清理、数据源目录、笔记库约定
```

验证：

```bash
claude plugin list
```

## Codex

适用场景：Codex 使用跨运行时稳定的 skill 插件。Codex marketplace 暴露 `steroids`、`dispatch`、`chrome` 和 `personal`。

```bash
codex plugin marketplace add kanlac/agent-steroids
codex plugin add steroids@agent-steroids
```

按需安装：

```bash
codex plugin add chrome@agent-steroids           # 可选：共享有头 Chrome/CDP provider
codex plugin add dispatch@agent-steroids         # 可选：跨 agent 派发与模型/effort 选择
codex plugin add personal@agent-steroids         # 作者自用：本机规矩、磁盘清理、数据源目录、笔记库约定
```

验证：

```bash
codex plugin list
```

## Antigravity（agy）

`steroids`、`dispatch`、`chrome`、`personal` 均已自带原生 `.antigravity-plugin/plugin.json`。采用本地仓库直连（免拷贝，拉取或修改本地仓库后实时生效）：

clone 本仓库到本地后，在 `~/.gemini/config/skills.json` 中登记需要的插件 `skills` 目录（或用 `~/.gemini/config/plugins.json` 指向本仓库 `plugins/` 目录并 `exclude: ["telegram"]`）：

```json
{
  "entries": [
    { "path": "~/Documents/agent-steroids/plugins/steroids/skills" },
    { "path": "~/Documents/agent-steroids/plugins/personal/skills" },
    { "path": "~/Documents/agent-steroids/plugins/chrome/skills" },
    { "path": "~/Documents/agent-steroids/plugins/dispatch/skills" }
  ]
}
```

> **T3 Code 注意事项**：T3 Code 会为每个 Antigravity provider 实例创建隔离配置目录（`~/.t3/userdata/providers/antigravity/<hash>/config/`），默认只软链了 `mcp_config.json`，没有软链 `skills.json` 或 `plugins/`。如在 T3 Code 里使用 Antigravity，需把对应配置也软链过去（然后新开会话生效）：
> ```bash
> for d in ~/.t3/userdata/providers/antigravity/*/config; do
>   ln -sf ~/.gemini/config/skills.json "$d/skills.json"
> done
> ```

验证：

```bash
agy plugin list
```

## 安装后检查

安装 agent 应确认：

1. 目标 runtime 的插件列表里能看到刚安装的插件。
2. 只安装了该 runtime 支持的插件；尤其是 Codex 中不应出现 `telegram`。
3. 如安装 `chrome`，按 [`cdp-chrome` skill](plugins/chrome/skills/cdp-chrome/SKILL.md) 设置当前 OS 用户专属的端口和 profile，并运行 `doctor.sh` 验证。只有遇到需要共享浏览器的任务时才运行 `start.sh`，之后用 `page.mjs` 操作页面。
4. 如安装 Claude Code 的 `telegram`，继续根据 `plugins/telegram/skills/telegram-agents/SKILL.md` 完成 Telegram agent 配置。
