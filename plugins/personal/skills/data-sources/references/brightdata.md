# Bright Data SERP API

用于按指定国家/语言拉取结构化 Google SERP（前 10/20 排名、页面路径、广告位、AI Overview）以及执行 `site:` 子域名扫描。

## 凭证与接入方式

1. **先查环境凭证**：不要硬编码 key 或 zone 名；先检查用户目录 `~/.env` 和当前 shell 环境变量中是否有 Bright Data 相关 API key（以及可能配置的 zone 名称）。
2. **确认可用 Zone**：如未指定 zone，可调用 `GET https://api.brightdata.com/zone/get_active_zones`（Header：`Authorization: Bearer <key>`）查看当前账号下已激活的 SERP zone。
3. **发起 SERP 请求**：
   - `POST https://api.brightdata.com/request`
   - Body JSON：`{ "zone": "<serp_zone>", "url": "https://www.google.com/search?q=<encoded>&gl=<country>&hl=<lang>&brd_json=1", "format": "raw" }`
   - 必须显式在 Google URL 中带 `gl` 和 `hl`；可按需附加 `&tbs=qdr:d` / `qdr:w` / `qdr:m` 做时间过滤。

## 实测避坑（重要）

- **`general.results_cnt` 与 `allintitle:` 计数不可信**：实测普通查询的 `results_cnt` 会剧烈跳变，`allintitle:` 计数常落在几十条的假区间，`tbs=qdr:d/w` 的结果总数也忽大忽小。**只采信返回列表里的实际 `organic` 条目、域名、路径、`ai_overview` 与 `top_ads`/`bottom_ads`，不要把 `results_cnt` 当网页供应量判断依据。**
- **偶发空响应与 502**：接口偶发返回空字符串或 502，调用时需做重试（建议最多 3 次），并校验返回体中的 `general.query` 是否与请求词一致。
- **域名提取兜底**：`organic[].link` 有时是跳转链接，`display_link` 有时含社交账号粉丝数等非 URL 文本；提取真实域名时应依次解析 `link` 和 `display_link`，过滤掉 `google.com` 自身跳转域。
- **API 权限限制**：部分受限 key 无法查询账户余额，批量跑前先和小规模确认配额与成本。
