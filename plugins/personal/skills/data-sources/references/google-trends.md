# Google Trends

用于看相对热度曲线、同组对比估量级、识别上升/飙升相关查询（rising / breakout）以及观察持续性。

## 免费公开内部接口（替代已失效的 `pytrends`）

直接用 HTTP 客户端（如 `fetch` / `curl`）按两步走，必须带常见浏览器 `User-Agent`：

1. **取 Cookie**：先 `GET https://trends.google.com/trends/explore?geo=US&q=test`，从 `Set-Cookie` 提取 `NID=...` 等 cookie（**即使这一步返回 429，cookie 通常照样下发，可继续下一步**）。
2. **拿 Token 并查数据**：
   - 带上该 cookie 和 `Referer: https://trends.google.com/trends/explore`，请求 `/trends/api/explore?hl=en-US&tz=0&req=<urlEncodedJSON>`，拿到各 widget 的 `request` 和 `token`（如 `TIMESERIES`、`RELATED_QUERIES`、`GEO_MAP`）。
   - 将原样 `req` 与 `token` 传给 `/trends/api/widgetdata/multiline`、`/widgetdata/relatedsearches`、`/widgetdata/comparedgeo`。
   - **解析前必须去掉响应开头的防劫持前缀 `)]}'`**（正则 `/^\)\]\}',?\n?/`）。

### 实时热搜 RSS

- `https://trends.google.com/trending/rss?geo=<COUNTRY>`（如 `US`）
- 免登录、免费，但绝大多数为新闻与娱乐热词，需要强过滤才能提炼工具需求。

## 实测纪律与避坑

- **指数跨请求不可比**：Trends 返回的是 0–100 相对指数。任何横向对比或估量级，**必须把目标词和基准词放在同一次请求（最多 5 个词）里**，按组内倍数换算。
- **按 `gprop` 分渠道各抓一遍**：`property` 支持 `""`（web）、`"youtube"`、`"news"`。曾多次出现 web 曲线平淡、但 YouTube 和 News 同一天从 0 飙到 90 的情况，只看 web 会误判。
- **短词歧义严重**：短词或泛词的 `related queries` 往往噪声极大，不能直接当需求信号，需放回搜索结果核对语义。
- **不要用 5 年曲线机械算多词短语的「词龄」**：低量多词短语在 5 年粒度下容易被零星历史噪声拉早，导致词龄虚高；仅对明确爆发的新词采信，或结合域名注册时间与社媒最早讨论交叉验证。
- **警惕飙升百分比假象**：原本基数接近 0 的词多几十次搜索也会显示 `Breakout` 或超高涨幅，务必结合基准词对比看绝对盘子。
- **限流处理**：`explore` 和 `relatedsearches` 接口较易返回 `429`，串行请求并做指数退避等待；不要高并发轰炸。
- **定位认知**：Trends 通常滞后于最早发布源和社媒 2–3 天，更适合做**验证、估量与看持续性**，而不是唯一的第一发现源。
