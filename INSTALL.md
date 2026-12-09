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
claude plugin install personal@agent-steroids    # 作者自用：本机规矩、数据源目录、笔记库约定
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
codex plugin add personal@agent-steroids         # 作者自用：本机规矩、数据源目录、笔记库约定
```

验证：

```bash
codex plugin list
```

## Antigravity（agy）

agy 不能添加自定义 marketplace，按 GitHub 子目录地址逐个安装，Claude Code 格式会自动转换；装的是副本，仓库更新后用同一地址重装：

```bash
agy plugin install https://github.com/kanlac/agent-steroids/tree/main/plugins/personal
```

## 安装后检查

安装 agent 应确认：

1. 目标 runtime 的插件列表里能看到刚安装的插件。
2. 只安装了该 runtime 支持的插件；尤其是 Codex 中不应出现 `telegram`。
3. 如安装 `chrome`，Claude Code / Codex 会随插件加载 `cdp-chrome` MCP launcher；继续根据 `plugins/chrome/skills/cdp-chrome/SKILL.md` 在 steroids 配置文件（macOS/Linux: `~/.config/steroids.json`；Windows: `%APPDATA%\steroids.json`）设置当前 OS 用户专属的 `cdp-chrome.port/profile_dir`，运行 `plugins/chrome/skills/cdp-chrome/scripts/doctor.sh` 验证，再用 `start.sh` 启动。
4. 如安装 Claude Code 的 `telegram`，继续根据 `plugins/telegram/skills/telegram-agents/SKILL.md` 完成 Telegram agent 配置。
