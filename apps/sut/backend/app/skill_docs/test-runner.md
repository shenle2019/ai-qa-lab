---
title: shenle-test-runner
---

# shenle-test-runner

> 分组：**编排与计划**　来源：`.claude/skills/test-runner`

## 它是什么

按计划执行，串行/并行调度流程，产出执行结果。

技能自带的触发描述：

> "按计划批量执行用例、汇总结果并产出报告时时使用。支持 runner, 执行, 结果汇总, 报告, 退出码 相关操作；Use when the task involves runner / 执行 / 结果汇总 / 报告 / 退出码."

## 核心功能

- 读计划 → 逐条执行 → 记录每步结果
- 失败可重试，重试次数在计划里配置
- 结果结构化，供报告渲染

## 怎么用

```bash
按 SKILL.md 指定计划路径执行
执行完把结果目录交给报告技能
```

## 产物与判读

`result/<run-id>/*.json`

## 常见失败模式

设备/浏览器被占用时并发执行会互相踩

## 相关

- 单跑记录：[shenle-test-runner 单跑记录](/labs/skills/test-runner)
- 返回：[Skills 手册](/kb/skills/)
