# X / Twitter（经 FxEmbed API v2）

- **入口**：公开 JSON API，免登录免 key，`curl` 直调。Base `https://api.fxtwitter.com`；OpenAPI `/2/openapi.json`；文档 `https://docs.fxembed.com/api/introduction/`。（Bluesky 对齐入口：`https://api.fxbsky.app`，推文路径改 `{handle}/{rkey}`。）
- **通用**：限流 1000 req/min/IP，串行慢调；默认 UA 可通。响应自带 `code` 镜像 HTTP 状态码，**判错看 `code`**；翻页传 `?cursor=<cursor.bottom>`。`{handle}` 支持用户名（不带 `@`）或 `id:<rest_id>`。
- **可用端点（`/2/`）**：
  - 帖子：`/status/{id}`、`/thread/{id}`、`/conversation/{id}`（`ranking_mode=likes|recency`）、`/status/{id}/reposts`
  - 账号：`/profile/{handle}`、`/profile/{handle}/about`、`/statuses`（`with_replies`、`groupthreads`、`since`）、`/articles`、`/media`、`/followers`、`/following`
  - 趋势：`/trends`（`count` 默认 20，上限 50；无地区参数，返回美国趋势）
  - 按需参数：`lang`（翻译）、`captions`（视频字幕，触发额外上游请求）
- **不可用（2026-12-23，实测 `503`）**：`/2/search`、`/2/search/users`、`/2/typeahead`、`/2/status/{id}/quotes`。不能搜 X 关键词，只能从已知 ID、handle 或趋势切入。
- **实测坑（2026-12-23）**：
  - `/statuses` 传小 `count`（2、5）偶发 `500` 空列表，去掉 `count` 或用 `20` 恢复；遇 `500` 先重试。
  - `count` 不严格截断（如 `followers?count=2` 返 70 条），需自行切片。
- **引用口径**：注明「FxTwitter API v2，查询日期，端点与 handle/id」；互动数为抓取时快照。
