# Reddit（数据来自 Arctic Shift 存档）

- **入口**：公开 HTTP API，无需登录、无需 key。Base URL `https://arctic-shift.photon-reddit.com`；网页检索 `/search`；服务状态 `https://status.arctic-shift.photon-reddit.com`；文档 `https://github.com/ArthurHeitmann/arctic_shift/blob/master/api/README.md`。直接 `curl` 即可，不需要浏览器。
- **能查**：Reddit 的帖子、评论、subreddit 信息与规则、用户活动统计、评论树，以及按小时到年的时间序列（发帖量、订阅数等）。更早的历史有月度 dump（Academic Torrents），做大规模离线分析才用。
- **新鲜度**：实测 2026-12-11，帖子和评论的 `retrieved_on - created_utc` 多在几秒到约 10 分钟，全站按小时平均 17 秒到 90 秒；热门版（ClaudeAI、AskReddit、wallstreetbets）最新一条比当前时间晚不到 2 分钟。所谓「晚 2 到 3 小时」是保守说法，别当成实际延迟。
- **别信新帖的数字**：抓取发生在发帖瞬间，`score`、`num_comments` 约 36 小时后才回填，此前恒为 1 或 0。要看热度，只用发布超过 2 天的内容，或回 Reddit 本身核对。
- **常用查询**（都加 `fields=` 只取要的字段，更快更小）：
  - 某版最新帖：`/api/posts/search?subreddit=X&sort=desc&limit=25&fields=id,created_utc,title,score,num_comments,selftext`
  - 版内关键词：`/api/posts/search?subreddit=X&query=词&after=30d`；`after` 支持 `7d`、`1year`、日期或时间戳
  - 整串评论：`/api/comments/tree?link_id=t3_<帖子id>&limit=9999`
  - 发帖量趋势：`/api/time_series?key=r/<sub>/posts/count&precision=day&after=30d`
  - 按 id 取：`/api/posts/ids?ids=a,b,c`（上限 500）
- **限制**：
  - 关键词（`query`、`title`、`body`）必须同时给 `subreddit` 或 `author`，不能全站搜词；全站找话题要先选定几个 subreddit 逐个查。
  - 没有 SLA。大版或复杂参数可能返回 `Timeout. Maybe slow down a bit` 或 `Query timed out`，等几秒重试，或缩小 `limit` 与时间范围；关键词查询一次可能 10 秒以上。
  - 限流按服务器负载动态算，429 时读响应头 `X-RateLimit-Reset`（秒）等待；串行请求，不并发，不高频轮询。
  - 单人维护的免费服务，项目 2023 年起、2026-11 仍在更新；用户可提交删除请求，被删内容不保证存在。已被版主移除的帖子可能仍在，正文是 `[removed]`。
  - 子版和用户的汇总数据（订阅数、用户列表）更新慢，只有 `_meta` 字段较新。
- **结论写法**：引用时写明「Arctic Shift，查询日期，subreddit，参数」；评论数、分数这类会变的字段注明是抓取时的快照。
- **实时热度核对备用**：`www.reddit.com/search.json` 常返回 403；若需要核对刚发布 36 小时内新帖的实时 `score` / `num_comments`，或做全站跨版搜索，可用有头浏览器直接读 `old.reddit.com/search` 页面（注意 `old.reddit` 的引号搜索并非严格精确短语匹配，全站搜索噪声大，尽量限定 subreddit）。
