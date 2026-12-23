# 域名情报（RDAP & NRD）

用于判断一个垂类站点是不是近几个月的新站、核实某个新词的同行涌入速度。

## 1. RDAP（查单个域名是否已注册及注册日期）

- **入口**：`GET https://rdap.org/domain/<domain>`（带 `Accept: application/rdap+json`，允许跟随重定向，免登录、免 key）。
- **解读**：
  - `HTTP 404`：该域名未注册；
  - `HTTP 200`：从返回 JSON 的 `events` 数组中找 `eventAction === "registration"` 的 `eventDate` 即为注册时间。
- **用途**：
  - 拿到 SERP 里的垂类小站域名后，立刻查 RDAP 确认站龄（近半年/一年内注册的新站 = 典型新词或新切入点验证）；
  - 检查某关键词的精确匹配域名变体（`.com` / `.net` / `.io` / `.ai` / 连字符 `.com`）被抢注情况。注意这只覆盖你查的这几种精确写法，不代表全部相关域名。

## 2. 每日新注册域名样本（whoisds NRD）

- **入口**：列表页 `https://www.whoisds.com/newly-registered-domains`，免登录免费。
- **获取方式**：
  - 页面内给出最近几天的 zip 下载链接，路径倒数第二段为 base64 编码的 `YYYY-MM-DD.zip`；
  - 解压后为纯文本 `domain-names.txt`。
- **限制与口径**：
  - 免费清单每天约 7 万个域名，**只是全球每日新注册域名的一部分样本**，统计到的命中数只能当**下限**使用；
  - 简单连写子串匹配会漏掉加词/改写域名（如 `ghostfacevoicechanger` 不会被 `ghostfacechanger` 匹配到），需结合词干或正则灵活检索。

## 3. 证书透明日志（`crt.sh`）避坑

- `https://crt.sh/?q=<exact-domain>&output=json` 查**精确域名**可用；
- 模糊通配符查询（如 `%keyword%`）经常返回空或 502，**不要指望用 `crt.sh` 统计「所有含某词的域名」**。
