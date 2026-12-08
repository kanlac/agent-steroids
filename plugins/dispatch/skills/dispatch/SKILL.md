---
name: dispatch
description: Send a piece of work to a subagent or another model's CLI (Codex, OpenCode, Command Code, Antigravity `agy`) and get a usable answer back, including its dispatch.py run and board commands. Use for a single delegation, second-opinion review, independent design, bulk generation, resuming one worker over several rounds, or working a backlog one task at a time. Coordinating several parallel lanes or a batch of 4+ agents belongs to orchestrator.
---

## 纲领

- **像派给同事，不像调函数**。cwd 就是仓库，给入口和关注点让它自己读；你知道而它推不出的写进任务正文：已修过什么、哪些不能动、怎样算完成、用什么命令验。只有正文会跟着转交和续做走。
- **每次显式选模型和推理强度**，续跑和评审也一样，不继承默认；没有强度旋钮就记 `none`。最贵的一档只留给真正难的任务。怎么选见 `references/model-effort.md`。
- **写明预期代价，超出就停**。派上线、全量检查这类长任务时，正文写清预期跑哪些检查、大概多久（按上次实际耗时估）；实际判定或耗时明显超出时，让它停下报告，不要写「以工具判定为准」放手跑。
- **一条车道一个干净的工作区**。并行写代码各给一个 worktree；不派进正在跑长任务（CI、构建、服务）的 worktree，也不让它在别人的工作区装依赖或切分支。
- **先便宜后昂贵**。要求它先跑受影响的快检查，全绿再进全量；上线任务不夹带会扩大检查范围的顺手清理。
- **发现要具体到文件、函数和触发输入**；并行几份就给几种侧重；循环评审 resume 同一会话。
- **派出去就要有人等**：走工具的后台机制，等进程退出，不等它写的产物文件。空白或半截输出、退出码 0 是故障，按证据诊断。
- **验产物不验转述**：报告会说反提交归属、声称改了而文件没动；数字连着产生它的命令看。
- **要同时管多条车道或派 4 个及以上 agent**，转用 orchestrator skill；每份任务书仍按本 skill 写。

## 按需读

- `references/operations.md` —— 调用 CLI 的硬限制（`< /dev/null`、权限、单步输出上限、配额、后台机制、按 PID 结束进程）与收结果、诊断故障的具体做法
- `references/board.md` —— `scripts/dispatch.py` 的派活与登记规矩、看板、会话续接
- `references/model-effort.md` —— 模型推荐表、推理强度标尺、核对选择生效
- `references/codex.md`、`references/opencode.md`、`references/commandcode.md`、`references/agy.md` —— 各 CLI 的环境发现、调用形状、权限与诊断
