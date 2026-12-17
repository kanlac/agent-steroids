---
name: mac-mini
description: Shared-resource rules for the kans-mac-mini host, used by every agent working on it. Use before running heavy jobs (full test suites, batch conversions, corpus scans, builds), before any command that needs GUI permissions (osascript controlling an app, screencapture, clicking in Dorico/Finale or any other app), when the screen shows a clock/screensaver, when disk space is low or you are about to produce large outputs, and when files for Kan cannot be sent as attachments.
---

# Mac mini 共用资源

这台 Mac mini 只有 8 核、一块盘、一个桌面，同时有好几个 agent（Claude、Codex、Command Code）在跑。下面几条是为了不互相拖垮、不互相踩数据。只在 `kans-mac-mini` 上适用（`hostname` 确认）。

## 重活排队：`scripts/heavy.sh`

- **什么算重活**：全量 pytest、全量 fixtures、整库转换或普查、批量评分、大构建——会把多个核吃满几分钟以上的命令。迭代时只跑几个测试不算。
- **怎么用**：`heavy.sh <命令及参数>`（已链到 PATH；不在 PATH 时用 `<本技能目录>/scripts/heavy.sh`）。全机最多 2 件普通重活同时跑，其余按先来后到排队；每件拿到 `HEAVY_WORKERS` 个进程（现为 3，并已设 `PYTEST_XDIST_AUTO_NUM_WORKERS`），不要再传更大的 `-n` / `--jobs`。可用磁盘低于 15 GiB（`HEAVY_WARN_FREE_GB`）时只打印一行告警、照常跑；低于 3 GiB（`HEAVY_MIN_FREE_GB`）时排到的任务先等磁盘回升，等满 10 分钟（`HEAVY_DISK_WAIT_MIN`）仍不够就以退出码 75 放弃，输出 `NOT RUN`。遇到它先按下文「磁盘」一节清可重建的缓存，再重跑，不要当作检查失败，也不要静等。
- **排队就在本会话里等**：用工具的后台机制跑、等它退出，不要留下后台任务提前收工，也不要用任何办法插队。同一个 worktree 一次只排一件，按顺序跑。
- **部署有专用通道**：部署命令前加 `HEAVY_RESERVED=deploy`，走单独的槽，不占普通的两个。
- **优先级**：编排者可在状态目录的 `priority` 文件里按 worktree 名写 `<名字> <0-9>`，数小的先跑；不写默认 5。
- 进程死掉留下的槽和排队项会自动清掉，不要手动删别人的槽。

## 图形界面：`scripts/run-gui.sh`

- **为什么要它**：要「辅助功能 / 屏幕录制 / 控制其他 App」权限的命令（osascript 控制任何软件、screencapture、模拟按键）从 agent 的进程里直接跑会被拦或弹授权窗口。`run-gui.sh '<命令字符串>'` 把命令放进一个由「终端」启动的后台 tmux（`tmux -L gui`）执行，权限算在「终端」名下，不开终端窗口，返回命令的输出和退出码。与具体软件无关。
- **一次一个**：同一时间只有一个任务操作界面。开始前 `mkdir ~/.local/state/mac-mini/gui.lock`（失败就等），结束 `rmdir`。
- **屏保不是锁屏**：屏幕显示时钟壁纸、`CGSSessionScreenIsLocked=true` 只是屏保。经 `run-gui.sh` 执行 `osascript -e 'tell application "System Events" to key code 56'`（按一下 Shift）即回桌面，截屏确认后再操作。只有截屏里出现密码输入框才停下报告。
- 不要再用 `open -a Terminal` 开新窗口跑命令。

## 磁盘

磁盘盘点、判断可回收空间和清理历史数据时配合 `disk-cleanup`，本机授权和阈值仍按下文执行。

- 两条线：可用空间低于 15 GiB 是**告警**，活照常干，在汇报里告诉 Kan 剩多少、谁占得多；低于 3 GiB 才**停下**，不再装东西、不再产出大文件，报告后等处理。任何时候都不为腾空间删别人的东西。
- **资源限制不许悄悄改变做法**：磁盘、装依赖、下载模型或数据、算力、时间这类限制，如果会让你放弃最有希望的做法（例如「要装 torch 所以没试」），先停下来把取舍报告给 Kan 或派活的人——要占多少、换来什么、不做会差在哪——等回话再定。不要自己选次一等的做法把活干完，再把它写进报告末尾的「局限」。派活的说明里写了预算也一样：预算是提醒，不是让人绕开正解的理由；写说明的人也不要把预算写成硬约束。
- 大批可重新生成的产物（整库转换的原始输出等），报告写完就删自己那份；报告、摘要、核对截图留着。

## 把文件交给 Kan

- 会话的附件工具发不出去时（大文件、会话没有放附件的地方），把文件放进一个命名清楚的文件夹，用 Taildrop 传到 Kan 的 MacBook：`tailscale file cp <文件…> <MacBook 的 Tailscale 主机名>:`，主机名用 `tailscale status` 查当前在线的那台 MacBook。文件落在他的「下载」目录；Taildrop 只传文件不传文件夹，按文件逐个传。
- 传不过去（MacBook 离线、命令失败）时，直接把文件或文件夹的绝对路径发给他，他自己来取。不要另起下载服务器。

## 删除与系统设置

- 只删自己的工作目录、自己的派活目录里能重新生成的东西。不删 `/private/tmp` 下别的会话或 agent 的临时目录与缓存，不删别人的 worktree。
- 磁盘低于 15 GiB 时，可以不问 Kan 直接清这些会自动重建的东西：`~/Library/Caches` 下各应用的缓存（例如 Codex、Google），以及 `~/.codex/sessions` 里两周前的会话记录（在跑或可能续做的车道的会话不删）。其他不是自己的东西仍然先问。
- 删除前先看一眼目标；路径写成字面的绝对路径，不用会展开成空的变量。
- 不改 macOS 系统设置、Docker / Colima 配置、代理配置。

## 状态放在哪

都在 `~/.local/state/mac-mini/`：`heavy/`（排队与槽）、`gui/`（GUI 作业与启动标记）、`gui.lock`。可用 `HEAVY_DIR`、`GUI_STATE_DIR` 改，但所有 agent 必须用同一个值，否则排队失效。
