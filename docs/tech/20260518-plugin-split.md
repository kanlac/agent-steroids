# Agent Steroids Plugin Split

## Goal

把原先的单体 `steroids` 拆成少量可独立启用的插件，避免在所有环境里加载不需要的能力。当前插件：

1. `steroids` — 主体 Skills 和通用 workflow。
2. `dispatch` — 跨 agent 派发、模型 / effort 选择和结果验收。
3. `telegram` — Telegram agent 运维、通知 MCP、Telegram hook，并包含 `guard-payload-size`。
4. `chrome` — 可选的共享有头 Chrome provider。
5. `personal` — 个人环境和工作约定。新增 skill 的归类见 [AGENTS.md](../../AGENTS.md)。

## Design Rules

1. **不要过度拆分**：paper、web clipping 等 workflow 都留在 `steroids`。
2. **浏览器依赖写 capability，不写死 provider**：需要人工接管/登录态/CAPTCHA 时写 `headed-browser`。`chrome/cdp-chrome` 是一个 provider；Codex Chrome plugin 或原生 browser-use 也可以满足。
3. **Telegram 相关能力集中**：Telegram commands、MCP server、time hook、payload guard hook 都在 `telegram`，避免再单独维护 guard 插件。
4. **Codex marketplace 只暴露跨运行时 skill 插件**：当前为 `steroids`、`dispatch`、`chrome` 和 `personal`。`telegram` 保持 Claude Code 专用 marketplace。
5. **Hermes 用根目录 shim 暴露已验证的跨运行时插件**：当前为 `agent-steroids/steroids`、`agent-steroids/dispatch`、`agent-steroids/chrome`；Claude Code 专用插件和未验证的 runtime surface 不提供 shim。

## Plugin Matrix

| Plugin | Runtime | Contents | Hard Dependencies | Soft / Capability Dependencies |
|---|---|---|---|---|
| `steroids` | Claude + Codex + Hermes | `extract-to-md`, `read-book`, `html-to-pdf`, `clipping`, `paper-download`, `cjk-zip`, `claude-limit-resume`, `/song` | None | `paper-download` / `clipping` may need `headed-browser` |
| `dispatch` | Claude + Codex + Hermes | `dispatch`: task-aware model recommendations, unified effort scale, handoff and verification, `dispatch.py` lane board; `orchestrator`: multi-lane orchestrator conduct and batch scheduling | None | Maps to available subagents or agent CLIs |
| `telegram` | Claude Code only | `telegram-agents`, `/tg-*`, `/check-release`, `telegram-notify` MCP, Telegram time hook, `guard-payload-size` hook | Claude Code + official Telegram plugin for channel sessions; Telethon/tmux/launchd for heartbeat workflows | None |
| `chrome` | Claude + Codex + Hermes | `cdp-chrome` per-OS-user headed Chrome provider; bundled MCP wrapper for Claude Code/Codex reads current-user config; Hermes uses config-driven MCP registration | Chrome, `npx`; `mcp_servers` registration for Hermes | Provides `headed-browser`; optional replacement for Codex Chrome plugin/native browser-use |
| `personal` | Claude + Codex + Antigravity | `mac-mini`, `data-sources`, `obsidian-vault` | None | None |

## Capability Map

```text
headed-browser
├── provided by: chrome / cdp-chrome
├── alternatively: Codex Chrome plugin
└── alternatively: native browser-use / other persistent headed browser tools

telegram-channel
└── provided externally by: telegram@claude-plugins-official

payload-guard
└── provided by: telegram / guard-payload-size

computer-use
└── provided externally by: the user's computer-use MCP setup
```

## Dependency Decisions

### `paper-download` does not hard-depend on `cdp-chrome`

The workflow has three execution tiers:

1. HTTP/API direct download — no browser plugin needed.
2. Headless browser parsing — can be handled by local tooling/subagents.
3. Headed browser with login/CAPTCHA — needs `headed-browser`, but the provider can be `chrome`, Codex Chrome plugin, or another native browser-use integration.

Therefore `paper-download` should check for an already available headed browser provider before suggesting `chrome` installation.

### `clipping` uses the same browser capability pattern

JS-rendered article pages need a headed browser, but `clipping` should not force `cdp-chrome` when the runtime already has an equivalent browser plugin.

### `guard-payload-size` lives in `telegram`

> 2026-10-17 更新：该 hook 已移除。Claude Code 2.1.212 起客户端自行处理多图请求超限、2.1.257 起对图片按单请求体积上限截断，API 上限也已升到 32MB，不再需要这个临时告警。

The guard hook is especially useful for long-running Claude Code / Telegram / computer-use sessions, and the user requested not to keep it as a separate plugin. It is configured through `plugins/telegram/hooks/hooks.json` together with Telegram time awareness.

## Installation Manual

All concrete install commands live in the root [`INSTALL.md`](../../INSTALL.md). Keep this design note focused on plugin boundaries and dependency decisions; do not duplicate install commands here.

## Maintenance Checklist

- Keep the Claude marketplace aligned with the canonical plugin directories: `steroids`, `dispatch`, `telegram`, `chrome`, `personal`.
- Keep the Codex marketplace limited to cross-runtime plugins: `steroids`, `dispatch`, `chrome`, `personal`; keep Hermes shims limited to `steroids`, `dispatch`, `chrome` until another runtime surface is verified.
- Update every changed plugin manifest version, including Hermes `plugin.yaml` shim manifests when their exposed skill set changes.
- Keep README tables grouped by the canonical plugin directories, while marking runtime coverage accurately.
- Avoid hard dependencies on provider plugins when a capability can be satisfied by another environment.
