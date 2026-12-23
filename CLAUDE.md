**IMPORTANT**: After any plugin change, update the changed plugin's runtime manifest version(s):
- Claude Code: `plugins/<plugin>/.claude-plugin/plugin.json` when present
- Codex: `plugins/<plugin>/.codex-plugin/plugin.json` when present
- Antigravity: `plugins/<plugin>/.antigravity-plugin/plugin.json` when present

Do not treat README/INSTALL as mandatory for every plugin version bump. Update README/INSTALL only when the user-facing feature list, setup flow, command list, skill list, hook list, MCP server list, or compatibility story changes.

If a plugin's MCP config is shared through `mcpServers: "./.mcp.json"`, keep the server definition in that shared `.mcp.json` and bump every runtime manifest that packages it. Do not duplicate divergent MCP server definitions across Claude Code and Codex manifests.

`AGENTS.md` is a symlink to this file. Keep these instructions compatible with Claude Code and Codex unless a section explicitly names one runtime.

Do not commit unless user asked to.

## README 维护

添加、删除或修改 skill、command、agent、hook、MCP server 时，同步更新 `README.md` 中对应的表格，保持项目介绍与实际内容一致。

安装、升级、启用流程统一维护在 `INSTALL.md`；`README.md` 和本文件只引用安装手册，不重复安装命令。让 agent 安装本仓库时，要求它先读取 `INSTALL.md`。

Claude Code、Codex、Antigravity 三种 agent runtime 都支持本仓库，但 runtime 覆盖不同：Claude Code 暴露 `steroids`、`dispatch`、`telegram`、`chrome`、`personal`；Codex 与 Antigravity 暴露 `steroids`、`dispatch`、`chrome`、`personal`（均提供对应 `.codex-plugin/plugin.json` 和 `.antigravity-plugin/plugin.json`）。`telegram` 是 Claude Code 专用插件，不提供 Codex 或 Antigravity manifest。

正式 runtime skills 只放在对应插件的 `plugins/<plugin>/skills/`，不要在根目录维护第二份或用 symlink。Codex marketplace 只声明跨运行时稳定可用的 skill 插件；Claude Code 专用的 commands、agents、hooks、MCP server 可放在对应 Claude 插件根目录下，但除非确认 Codex 支持对应运行时语义，不要把 Claude Code 专用配置直接挂到 Codex manifest。

插件拆分保持简单。插件之间尽量用能力依赖（capability）描述，而不是强制安装某个 provider。例如需要可人工接管浏览器时写 `headed-browser`，并说明 `chrome/cdp-chrome`、Codex Chrome plugin、原生 browser-use 都可以满足；只有实现确实绑定某个 provider 时才写硬依赖。

新增 skill 先问：换个用户，这个 skill 是否还能原样使用，并且值得作为公共能力维护？两项都成立，且属于通用工具或工作流，就放 `steroids`；绑定个人环境或个人约定的放 `personal`。已有专用插件的领域优先沿用其归属。

## 用户配置文件规范

所有 skill 的用户配置统一存放在一个 JSON 文件中，按 skill 名分 key：
- macOS/Linux: `~/.config/steroids.json`
- Windows: `%APPDATA%\steroids.json`
- Shell 中解析路径: `${APPDATA:-$HOME/.config}/steroids.json`

文档中引用配置路径时**必须同时注明两个平台**，或使用"steroids 配置文件"泛指。

## 公开仓库注意事项

此项目是公开的 Claude Code / Codex / Antigravity 多 runtime 兼容插件仓库。**不要在任何文件中包含**：
- 个人账号、用户名、chat_id、API key
- 私人业务相关的 skill/agent 名称和工作流
- 特定于个人环境的路径（使用 `~` 或 `$HOME` 代替绝对路径）

例外是 `personal` 插件：放 Kan 自己跨 agent 用的 skill（本机规矩、数据源目录、笔记库约定），可以写自己的工作流和主机名，但凭证、付费账号的接入地址、私人项目与合作方名称、私密文档内容仍不进仓库，放 `~/.env` 或本地文件，skill 里只写变量名。第三方分发的 skill 不收进来。

## 文档组织（docs/）

- [`docs/research/`](./docs/research/)：调研、对比分析、信息源
- [`docs/tech/`](./docs/tech/)：技术方案、架构设计、验证计划

独立文档的命名沿用全局约定。
