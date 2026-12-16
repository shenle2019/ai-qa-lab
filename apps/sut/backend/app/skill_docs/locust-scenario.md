---
title: shenle-locust-scenario
---

# shenle-locust-scenario

> 分组：**性能压测**　来源：`.claude/skills/locust-scenario`

## 它是什么

校验并解释 performance 场景 scenario.yaml：九项必填字段、三种形状、人数与 spawn_rate、阈值。

技能自带的触发描述：

> 校验并解释性能压测场景（scenario.yaml），把 users/spawn_rate/duration_s/shape/think_time/accounts/thresholds/endpoints 九项对齐再交给生成器。Use when 用户说「校验压测场景」「scenario.yaml 有没有填错」「这个压

## 核心功能

- 九项契约校验
- constant / step / spike 三种形状解释
- 返回 stages 与 errors，供下游生成器直接用

## 怎么用

```bash
python .claude/skills/shenle-locust-scenario/scripts/check_scenario.py labs/perf-02-scenario/scenarios/step.yaml
```

## 产物与判读

`{"ok": true, "errors": [], "stages": [...]}`

## 常见失败模式

字段缺失不自动补默认值；duration_s < 10 或 spawn_rate > users 直接报错

## 相关

- 单跑记录：[shenle-locust-scenario 单跑记录](/labs/skills/locust-scenario)
- 返回：[Skills 手册](/kb/skills/)
