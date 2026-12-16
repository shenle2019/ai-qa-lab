---
title: shenle-locust-report
---

# shenle-locust-report

> 分组：**性能压测**　来源：`.claude/skills/locust-report`

## 它是什么

解析 Locust stats CSV 生成 summary.json（totals/per_endpoint/gate）与内联 HTML 报告，按 thresholds 判定通过。

技能自带的触发描述：

> 解析 Locust stats CSV 生成 summary.json（totals/per_endpoint/gate）与内联 HTML 报告，按 thresholds 给通过/不通过，只引用真实数字。Use when 用户说「汇总压测结果」「把 locust 结果生成本报告」「看 p95 和错误率」「生成 summ

## 核心功能

- 解析 stats CSV（跳过 Aggregated 行）
- totals / per_endpoint / thresholds / gate
- render_html + to_summary_json

## 怎么用

```bash
python .claude/skills/shenle-locust-report/scripts/summarize.py <locust_stats.csv> --out summary.json
```

## 产物与判读

`summary.json` 与 `report.html`

## 常见失败模式

stats csv 不存在或没有请求样本直接失败；不从失败样本里推断通过

## 相关

- 单跑记录：[shenle-locust-report 单跑记录](/labs/skills/locust-report)
- 返回：[Skills 手册](/kb/skills/)
