---
name: claude-limit-resume
description: 在 Claude Code Remote Control 会话触发五小时限额后，定时向原会话发送 continue。
---

在已登录 Claude 的终端，用 Remote Control 的 `session_…` ID 或原会话 URL。等实际重置后，仅向仍卡在该限额的会话发一次：

```bash
claude -p "continue" --cloud "$CLAUDE_SESSION_ID" --output-format json
```

用原会话的新回复核验续跑。需要留记录时，只写系统临时目录。

[Anthropic 官方文档：从 CLI 向已有会话投递](https://code.claude.com/docs/en/claude-code-on-the-web#send-follow-ups-from-the-cli)
