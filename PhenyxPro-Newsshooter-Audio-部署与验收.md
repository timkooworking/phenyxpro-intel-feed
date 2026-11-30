# Phenyx Pro 新增 Newsshooter Audio

本次增量适用于 **V3.0.6 RSS 热修复版**及 **V3.0.7 品牌覆盖版**。它复用现有的编辑 RSS 采集方式，增加一条来源。部署后标准注册表将有 10 个可采集来源。

## 核验结果

| 检查项 | 结果 |
| --- | --- |
| 官方发布 | Newsshooter 音频栏目声明了独立的 RSS。 [音频栏目](https://www.newsshooter.com/category/audio/) · [官方 RSS](https://www.newsshooter.com/category/audio/feed/) |
| 原始订阅 | 2026 年 11 月 30 日，通过浏览器直接读取原站 RSS，确认 20 条有标题、日期和原站链接的条目。样本中 Hollyland 2 条、Maono 1 条、Sennheiser 1 条。 [Hollyland LARK M3](https://www.newsshooter.com/2026/09/22/hollyland-lark-m3/) · [Maono PD500W](https://www.newsshooter.com/2026/11/09/maono-pd500w-2-4ghz-wireless-microphone-with-usb-c-and-xlr-connectivity-built-in-recording/) · [Sennheiser 相关报道](https://www.newsshooter.com/2026/09/10/neumann-kk-105-a-supercardioid-condenser-capsule-for-select-sennheiser-handheld-wireless-transmitters/) |
| 栏目选择 | 同日读取了全站 RSS 的 20 条，其中 11 条属于 Deals，五个目标品牌均未在标题中出现。音频 RSS 样本覆盖了三家目标品牌。 [全站 RSS](https://www.newsshooter.com/feed/) |
| 使用条件 | 一般访问规则没有禁止此 RSS，出版商要求引用时署名 Newsshooter 并链接原文，同时限制训练用途的批量抓取。此接入范围为内部标题、日期和原文链接，来源名登记为 Newsshooter Audio。 [访问规则](https://www.newsshooter.com/robots.txt) · [引用指引](https://www.newsshooter.com/llms.txt) |

每次最多处理 20 条。沿用原有链接去重、同源链接校验、跳转和 403 的失败处理。已有来源、文章、品牌表、`FEED_TOKEN` 和北京时间 09:00 的任务继续使用当前配置。

## 部署

1. 查看[线上健康检查](https://phenyxpro-intel-feed.rantiontim.workers.dev/health)。目前如果是 V3.0.6，确认 `revision` 为 `rss-redirect-hotfix`。V3.0.7 也包含该修复。
2. 把 ZIP 内两个文件按相对目录放入后端仓库。迁移 `migrations/0011_newsshooter_audio.sql` 仅新增一条注册记录，使用已有表和字段。现有记录不会被覆盖。
3. 在仓库根目录运行 `npm run check` 及 `node tests/newsshooter_audio.mjs`。测试通过后沿用现有部署流程，确认 D1 迁移 `0011` 已应用。Worker 版本号不因这次数据增量而改变。

## 线上验收

用当前 PowerShell 会话里的 `$headers` 执行预检。预检会记录结果，文章在随后采集时入库。

```powershell
$base = 'https://phenyxpro-intel-feed.rantiontim.workers.dev'
Invoke-RestMethod -Uri "$base/api/admin/v3/sources/check-feed" -Method Post `
    -Headers $headers -ContentType 'application/json' `
    -Body (@{ id = 'src-newsshooter-audio' } | ConvertTo-Json -Compress)
```

预检通过的信号为 `ok = true`、`httpStatus = 200` 且 `parsedItems > 0`。原站条目数会变动。若出现 403 或跳转，保留原始错误结果。上线后通过现有来源监控确认该条目 `collectorEligible = true`，并在下一次采集后查看 `collectionStatus` 和 `articlesInDatabase`。浏览器读取和本地测试已经完成，实际 Worker 出站访问和入库仍需线上检查。

Xvive 和 FIFINE 仍是来源发现的缺口。这次新增订阅样本未检出这两个品牌。
