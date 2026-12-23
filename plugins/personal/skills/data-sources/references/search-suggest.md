# 搜索建议（Search Autocomplete）

免费、免登录、近乎零延迟的结构化意图接口，适合做词根扩散、新主题意图探测和跨语言本地表达校验。

## 常用端点

| 平台 | 端点 | 备注 |
|---|---|---|
| Google | `https://suggestqueries.google.com/complete/search?client=firefox&hl=<lang>&gl=<country>&q=<encoded>` | 免 key，返回 `[query, [suggestions...]]` |
| YouTube | 同上，追加 `&ds=yt` | 偏向教程、玩法、视频类与年轻群体表达 |
| Bing | `https://api.bing.com/osjson.aspx?query=<encoded>&market=<lang>-<COUNTRY>` | 返回 `[query, [suggestions...]]` |
| DuckDuckGo | `https://duckduckgo.com/ac/?q=<encoded>&type=list` | 无地域细粒度参数，适合做英文对照 |
| Amazon | `https://completion.amazon.com/api/2017/suggestions?mid=ATVPDKIKX0DER&alias=aps&prefix=<encoded>` | `mid` 对应站点（此例为美国），返回 JSON `suggestions` |
| Naver（韩语） | `https://ac.search.naver.com/nx/ac?q=<encoded>&st=100&r_format=json&q_enc=UTF-8&r_enc=UTF-8` | 返回 JSON `items[0]` |
| TikTok | 网页搜索页或登录态浏览器读取 | 受出口地区限制，部分地区会被重定向到 `/about` 或 `/notfound`，需要分流路由；不登录也可读部分搜索页结果 |

## 实测纪律与避坑

- **出口地区陷阱**：必须显式传 `hl` / `gl` / `market` 参数，否则默认按当前出口 IP 地区返回本地化补全，结果会严重偏移。
- **空补全本身就是信号**：`新主题 + 功能词` 返回空列表，通常说明下游工具搜索意图尚未形成（对比同系列老版本有成熟长尾时，信号最清晰）。
- **只当快照、不当量级**：补全结果几分钟内就会动态波动，且受地域与流行度影响；补全排名不能直接等价于搜索量，需配合 Trends 或 SEO 工具验证。
- **同义表达分开查**：同一需求的不同说法（如 `ocr` vs `image to text`）和不同语言（不要直译，用当地真实说法）要分别查补全。
