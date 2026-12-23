# Google Search Console

- **入口**：`https://search.google.com/search-console`，在有头浏览器中复用已登录的 Google 账号。
- **多账号提示**：若浏览器里同时登录了多个 Google 账号且默认账号无目标站点权限，可切换 URL 中的 `?authuser=<index>` 找到有权限的账号。
- **能查**：逐页收录状态、「测试实际网址」查看 Googlebot 手机版渲染、真实查询词与展示/点击数据（比第三方工具早 1–2 个月看到新兴长尾词）、请求编入索引（每日有提交配额限制）。
- **程序化只读**：如目标站点配置了 Google Search Console API 服务账号凭证，先检查 `~/.env` 或项目文档中的只读接法，优先走 API 批量拉取查询词与收录数据。
