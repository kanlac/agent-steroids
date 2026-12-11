# agy（Google Antigravity CLI）

用法迭代很快，以当下 `agy help`、`agy models` 为准；本文只记思路（2026-11-18，v1.5.10；权限一节 2026-12-08，v1.5.26；额度与账号一节 2026-12-11，v1.5.29）。

- **什么时候用**：要跨厂商（非 Claude、非 GPT）的写码或评审，或 Codex 额度用完时顶上。额度与 Codex、Claude 各自独立。
- **额度**：派大活前先 `agy usage`（`--json` 可解析）。模型分组计额度（Gemini 一组，Claude 与 GPT 一组），每组各有周限额和 5 小时限额，按 token 成本消耗；一组用尽可换另一组的模型。
- **账号与会话**：登录凭证存在系统钥匙串（macOS 服务名 `gemini`、账户 `antigravity`），钥匙串按 `$HOME` 定位，所以 `--gemini_dir` 之类改数据目录的办法分不开账号；`~/.gemini/antigravity-cli/antigravity-oauth-token` 是钥匙串读不到时的后备文件，留着别的账号的旧凭证会让 agy 悄悄换身份。会话是本地文件，与账号无关：`agy conversations list` 列出、`-r <ID>` 续接，换了账号也能接着同一会话；同一会话不能被两个进程同时打开。用户若配了别的账号入口，额度用尽时换入口加 `-r` 续跑，不必重写任务书。
- **选模型**：先 `agy models` 看当前套餐给了什么。按用户偏好，最强的 Carbon 系优先，其次 Argon；名字带档位（如 `-high`），档位就是推理强度（Neon 系有 low / medium / high / xhigh，用户点名时按用户的），所以经 `dispatch.py --agent agy` 时 `--effort` 记 `none`，强度写在模型名里。
- **非交互跑**：`-p` 打印模式，正式任务写成「读某个任务书文件并完成」；需要自动放行工具时显式给权限参数（看 help 里的 mode / skip-permissions），并加 `< /dev/null`。一句话任务先探活。
- **权限：默认已是 auto，但无头模式一碰到 auto 不放行的东西就整轮作废。** `-p` 默认也是 auto（`--mode auto` 在个人账号上会提示 not available 并继续默认模式，不用加）：工作区内改文件、读普通文件、沙盒内命令都自动放行；敏感路径（`.claude`、`.git`、`.env`、`~/.gemini`）、不可逆命令、命中 Ask 规则的仍要确认。无头没人确认，那一步被拒，整轮直接以「no output produced — a tool required the `read_file` permission」收场，不把拒绝交还模型。
  - **同一配置会一次过、一次被拒**，取决于模型这一轮去不去碰受限路径，所以探活通过不能证明正式任务安全。2026-12-08 的实例：工作目录在 tutti 仓库里，agy 自动带上了仓库的 AGENTS.md，顺着指引去读 `.claude/skills/…/article-guide.md`，被拒；同一任务重跑一次就通过了。
  - **找被拒的目标**：加 `--log-file`，或看 `~/.gemini/antigravity-cli/brain/<会话>/.system_generated/logs/transcript.jsonl` 的最后一步，写着 `permission check failed for read_file "<路径>"`。
  - **办法按稳妥程度**：纯写作类任务把素材直接放进提示词、写明不用工具（一次完成，最确定；26 万字节的提示词作命令行参数可行）；要用工具就把工作目录放在仓库之外，并在任务书里写一句边界（只读本目录，不要去读仓库规则和配置目录）；确实要放行某个目录，用 `--settings '{"permissions":{"allow":[…]}}'` 仅本次生效，动作名只认 `command(<程序 子命令>)`、`read_file(<目录>)`、`write_file(<目录>)`，路径写目录本身，不支持 `**`；`--dangerously-skip-permissions` 是全放开，只在隔离目录、由用户明确同意时用，Claude Code 的自动模式分类器会拒绝代为加这个参数。
- **接手别家中断的车道**：它无法续用别的 CLI 的会话。任务书写清现状（HEAD、未提交改动是谁做的、已通过什么、还剩什么），让它先读 diff 再动手。
- **升级**：`agy update`；车道正在跑时先等它结束。
