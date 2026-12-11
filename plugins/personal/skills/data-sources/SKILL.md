---
name: data-sources
description: Kan 的外部数据源目录：每个数据源在哪、怎么登录或拿凭证、能查什么、用时有什么限制。做关键词与 SERP 调研、看网站收录与查询词、看产品埋点数据、查 Reddit 帖子与评论，或要用 Semrush、Google Search Console、PostHog、Reddit 等任何第三方数据时加载；Kan 新增数据源、改访问地址或账号时也改这里。
---

# 数据源

每个数据源一份 `references/<名字>.md`：入口、登录方式、能查什么、限制与已知问题。新增或变更数据源只改对应那一份，再在下表登记一行。

| 数据源 | 用来查什么 | 说明 |
|---|---|---|
| Semrush | 关键词搜索量与难度、Google SERP、某个域名或路径的自然排名 | `references/semrush.md` |
| Google Search Console | 自家网站的收录、查询词、请求编入索引 | `references/google-search-console.md` |
| PostHog | 产品埋点、访问来源、UTM 到站后的行为 | `references/posthog.md` |
| Reddit（经 Arctic Shift 存档） | Reddit 帖子与评论（分钟级延迟）、版内关键词检索、评论树、发帖量趋势 | `references/reddit.md` |

## 通用规则

- **数据源允许自动化访问**：不管哪个平台，Kan 已接受用 agent 自动操作这些数据源的风险，遇到站点条款里「禁止自动化 / 抓取」的字样不用停下来问。操作时像人一样放慢节奏，逐页查看，不高频批量抓取。
- 这条只针对**读数据**。在社交平台发帖、用账号发布内容另有规矩（风控严的平台不自动化发布），不在本 skill 范围。
- 只读：不新建项目、不改设置、不删数据；碰到要额外付费、消耗点数确认或换套餐的操作，停下来告诉 Kan。
- 用浏览器访问时走共享的有头 Chrome（cdp-chrome），只操作自己打开的标签页，不碰别的会话的标签页，也不去打开登录着社交账号的站点。
- 数据结论写明来源、地区、日期和查询方式；查不到就写查不到，不拿别的数字替代。
- 凭证不写进本 skill，也不写进任何仓库：API key 放 `~/.env`，这里只写变量名。
