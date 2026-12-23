# 平台变更、应用评论与垂类问答源

适合挖掘三类高意图信息：平台弃用/新规造成的刚性迁移需求、付费应用评论里的痛点吐槽、以及英语之外的本地工作流需求。

## 1. 平台规则与 API 变更源（公开免登录）

| 数据源 | 入口 | 格式与实测要点 |
|---|---|---|
| **OpenAI API Deprecations** | `https://developers.openai.com/api/docs/deprecations.md` | Markdown 表格比 HTML 更完整，直接含停用对象、公告日、停用日与替代路径 |
| **Chrome Platform Status** | `https://chromestatus.com/api/v0/features?num=100`；详情 `https://chromestatus.com/feature/<id>` | 公开 JSON（解析前需去防劫持前缀）；**别只筛 `breaking_change=true`**，真实移除条目此字段也可能为 `false` |
| **GOV.UK Content API** | `https://www.gov.uk/api/content/<path>`（如税务数字化政策页） | 公开 JSON，包含正文与完整变更历史 |
| **GitHub Changelog** | `https://github.blog/changelog/feed/` | 全量 RSS（分类子 feed 常 404，需在全量里按 `retired`/`deprecated`/`brownout` 过滤） |
| **Google Workspace Updates** | `https://workspaceupdates.googleblog.com/feeds/posts/default?alt=json&max-results=25` | Blogger JSON feed，新功能营销噪声高，聚焦限额/撤除/格式强制改动 |
| **Apple Upcoming Requirements** | `https://developer.apple.com/news/upcoming-requirements/` | 公开 HTML；用正文抽取工具容易丢失 `article-date`，需保留原始 HTML 日期 |

## 2. 应用商店评论（痛点与付费信号）

- **App Store 公开评论 JSON RSS**：
  `https://itunes.apple.com/<country>/rss/customerreviews/id=<app_id>/sortBy=mostRecent/json`（如 `<country>` 为 `us`）
- 免登录、免 key；适合直接抓竞品/垂类付费 App 的低星评论，提炼「核心路径太长、识别不准、限制太死、导出不便」等现成痛点。

## 3. 已验证的垂类与非英语公开问答源

| 来源 | 语言/领域 | 访问方式与避坑 |
|---|---|---|
| **Xero Product Ideas** | en / 财税账单 | 公开 HTML 列表与原帖，直接暴露重复填报与导入退化痛点 |
| **Odoo Help** | en / ERP 导入与报表 | 公开 HTML 自带 `QAPage` JSON-LD，版本/国家标签齐全 |
| **Yahoo!知恵袋** | ja / 办公、打印、IME | `https://chiebukuro.yahoo.co.jp/` 公开 HTML 直读；限电脑/办公/手机分类降噪 |
| **Fórum Contábeis** | pt-BR / 巴西票据与 XML | `https://www.contabeis.com.br/forum/14/tecnologia-contabil/` 公开 HTML 直读；注意规范化站内相对链接，剔除商家自荐 |
| **Comment Ça Marche** | fr / 办公与 PDF | 公开 HTML 免登录直读 |
| **Naver 知识iN / 博客 OpenAPI** | ko / 韩语本地文档（HWP 等） | `https://openapi.naver.com/v1/search/kin.json` 与 `blog.json`；需开发者 Client ID/Secret（先查 `~/.env`）；知识iN API 不返逐帖日期，需回原帖核对 |

> 避坑记录：EUR-Lex 公报直连常返回 HTTP 202 空正文；Printables / FlowGPT / PromptBase / gutefrage 等直连 `fetch` 常返回 403，自动化读取成本高，需要时再走浏览器。
