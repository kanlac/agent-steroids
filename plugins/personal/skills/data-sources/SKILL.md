---
name: data-sources
description: 外部数据源目录与调研规矩：每个数据源的访问方式、能查什么、实测限制与避坑。做关键词/SERP/趋势/站点流量/社区/平台变更调研，或需要调用任何第三方数据源时加载；新增数据源或踩到新坑时同步更新这里。
---

# 数据源目录与调研规矩

## 数据调研原则（动手前必做）

1. **先规划，先与用户对齐**：开始任何数据调研之前，先写出清晰的调研规划并向用户确认——包括要查什么问题、怎么查、打算用到哪些数据源。
2. **主动提数据源需求，不受现有配置限制**：规划时从「解决当前问题最有效」出发，列出理想的数据源组合。**不要因为某个数据源还没在本目录登记、或当前环境还没配置，就自己缩水或放弃。** 只要判断有需要（如 Semrush、Similarweb、Ahrefs、DataForSEO、Google Ads 规划师等），就主动提出来让用户去配；等用户明确说没有或暂不配，再降级或切换替代方案。
3. **先查 `~/.env` 与当前环境变量**：接入需要 API key、token 或自定义面板地址的数据源前，先检查用户目录 `~/.env`（及当前 shell 环境变量）中是否已有相关环境变量，不硬编码变量名或密钥。

## 已整理的数据源

每个数据源一份 `references/<名字>.md`：入口、获取方式、能查什么、实测限制与已知坑点。新增或变更只改对应那一份，再在下表登记一行。

| 数据源 | 用来查什么 | 说明 |
|---|---|---|
| Semrush | 关键词搜索量与难度、Google SERP、域名自然流量、大站新落地页 | `references/semrush.md` |
| Similarweb | 站点总访问量与渠道占比（含社媒/直达）、大站新发现落地页、相似网站 | `references/similarweb.md` |
| Google Search Console | 自家网站的收录、查询词、展示点击、请求编入索引 | `references/google-search-console.md` |
| PostHog | 产品埋点、访问来源、UTM 归因、漏斗与留存 | `references/posthog.md` |
| Reddit（Arctic Shift + 备用） | Reddit 帖子与评论、版内关键词检索、评论树、发帖量趋势 | `references/reddit.md` |
| X / Twitter（FxEmbed） | 单帖/串推/回复树、账号资料与时间线、Articles、趋势（免 key，不支持关键词搜索） | `references/x.md` |
| 搜索建议（Autocomplete） | Google / YouTube / Bing / DDG / Amazon / Naver 实时下拉补全 | `references/search-suggest.md` |
| Google Trends | 趋势曲线、上升/飙升相关查询、相对基准词估量级、实时热搜 RSS | `references/google-trends.md` |
| Bright Data SERP API | 指定地区 Google SERP、`site:` 子域名扫描、广告位与 AI Overview | `references/brightdata.md` |
| 域名情报（RDAP / NRD） | 域名注册时间（判断是否新站）、每日新注册域名样本 | `references/domain-intel.md` |
| 平台变更、应用评论与垂类问答 | API 弃用/平台规则变更、App Store 评论 RSS、高质量垂类与非英语问答源 | `references/platform-changes-and-stores.md` |

> **常见按需向用户申请的商业/专业数据源（尚未建独立文档，规划需要时主动提）**：
> - **Ahrefs**：外链质量/数量（DR、Referring Domains）、关键词竞争度与内容缺口。
> - **DataForSEO**：按量计费的批量 SERP、关键词搜索量、竞争度与域名数据 API。
> - **Google Ads Keyword Planner**：有真实投放消耗的账户可看准确搜索量区间。

## 通用规则

- **出口地区陷阱**：搜索建议、Google Trends、SERP 以及部分社媒平台会受当前网络出口所在地区影响（可能返回当地视角，甚至直接被地区屏蔽跳转）。凡涉及地区视角的查询，**必须显式指定语言和国家参数**（如 `hl` / `gl` / `geo` / `market`）；遇地区屏蔽站点需提示用户配置分流路由。
- **数据源允许自动化只读访问**：已接受用 agent 自动读取数据源的风险，遇到站点条款里「禁止自动化 / 抓取」的字样不用停下来问。操作时像人一样放慢节奏，逐页查看，串行请求，不高频批量抓取。
- 这条只针对**读数据**。社交平台发帖、用账号发布内容另有规矩，不在本 skill 范围。
- **只读原则**：不新建项目、不改设置、不删数据；碰到要额外付费、消耗点数确认或换套餐的操作，停下来告诉用户。
- **共享浏览器边界**：需要登录态或浏览器渲染时，走可用的有头浏览器 provider（如 `headed-browser` / `cdp-chrome`）；只操作自己打开的标签页，不碰别的会话的标签页，登录过期时提示用户自行登录，不代输密码。
- **数据口径与诚实**：结论写明来源、地区、日期和查询方式；查不到就标为缺口，不拿推测或跨口径数字替代。流量估算工具误差常超 ±100%，只看数量级、不跨工具硬横比；两源矛盾时分别核实并说明差异原因。
- **凭证安全**：密钥、token、私有面板 URL 不写进本 skill 或任何仓库，统一放 `~/.env` 或本地配置，这里不硬编码私密信息。
