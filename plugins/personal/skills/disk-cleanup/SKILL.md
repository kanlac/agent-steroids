---
name: disk-cleanup
description: Diagnose low disk space on macOS and reclaim storage within the current request. Use for 磁盘告急、清缓存、大目录最近更新、APFS 占用异常、清理旧工作区或 Codex 与 Claude Code 历史记录。
---

# macOS 磁盘清理

先用 `hostname` 确认机器，记录本地时间和 `df -k /System/Volumes/Data` 的 Available。共享 Mac mini 同时遵循 `mac-mini` 的授权、阈值和并发约定。

- 只问占用时只读。执行清理只使用当前授权和适用的主机规则。以前的删除范围、保留天数和例外不自动延续。用户明确排除的对象及其上层目录都要保护。
- 用 [只读盘点脚本](scripts/scan.py) 逐层定位。按最近更新筛选时，比较整棵目录内最新文件修改时间和同一个本地截止时间。单独说明正在使用、扫描不全和无法判定的项目。
- 处理缓存、工作区、会话和共享数据前查 [判断依据](references/cleanup.md)。先确认实际内容、进程和依赖。删除前复查路径、时间和例外。不要将扫描结果直接管道给删除命令。
- 清理后核对目标消失、保留项完好和服务可用。用同卷 Available 的变化报告净增空间，列出跳过项、原因和恢复线索。低于主机告警线时明确说明。

## 典型请求

- “磁盘告急，先清缓存，再列大户” → 清授权范围内可重建的缓存，列出其他大目录的用途、大小、更新时间。
- “清掉一周没更新的工作区，保留视频” → 按 7×24 小时筛选，先排除视频，再按实际 Git 工作区复核。
- “浏览器副本真占这么多吗” → 在副本共同父目录核对 APFS 克隆和独占块，不删除。
