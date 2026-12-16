---
title: shenle-locust-perf
---

# shenle-locust-perf

> 分组：**性能压测**　来源：`.claude/skills/locust-perf`

## 它是什么

性能压测编排：校验 scenario.yaml → 生成 locustfile.py → 10 秒 smoke → 按形状放大执行 → summary.json 与 gate。

技能自带的触发描述：

> 性能压测编排：先校验 scenario.yaml，再生成 locustfile.py，10 秒 smoke 后按形状放大执行，最后汇总 summary.json 与 gate。Use when 用户说「跑一次性能压测」「从场景到报告一条龙」「按 step 形状压测」「run_demo.py」「shenle-locust

## 核心功能

- 一条命令串起四个步骤
- 先 1 用户/10 秒 smoke，失败即停
- smoke 通过后按场景 shape/users/duration 正式压测

## 怎么用

```bash
python .claude/skills/shenle-locust-perf/scripts/run_all.py --scenario labs/perf-02-scenario/scenarios/step.yaml
```

## 产物与判读

`perf-lab/out/summary.json`、`report.html`、退出码 0/1/2

## 常见失败模式

smoke 失败不进入正式压测；场景非法直接报错退出

## 相关

- 单跑记录：[shenle-locust-perf 单跑记录](/labs/skills/locust-perf)
- 返回：[Skills 手册](/kb/skills/)
