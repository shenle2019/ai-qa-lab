---
title: shenle-test-plan-generator
---

# shenle-test-plan-generator

> 分组：**编排与计划**　来源：`.claude/skills/test-plan-generator`

## 它是什么

按流程与用例生成测试计划，含环境选择与编排扫描。

技能自带的触发描述：

> "需要从需求或接口清单生成测试计划、拆出用例范围与排期时时使用。支持 plan, 用例范围, 优先级, 排期, 风险 相关操作；Use when the task involves plan / 用例范围 / 优先级 / 排期 / 风险.。触发词：cli / record / runner / adapter / sk

## 核心功能

- 扫描现有编排，避免重复计划
- 按环境挑变量（`env-key-selection`）
- 输出计划元信息模板（`plan-meta-template`）

## 怎么用

```bash
按 SKILL.md 给定用例集与环境，生成计划
计划落盘后用 test-runner 执行
```

## 产物与判读

`plans/<name>/plan.json` + 元信息

## 常见失败模式

环境变量缺失时计划能生成但执行前会失败

## 相关

- 单跑记录：[shenle-test-plan-generator 单跑记录](/labs/skills/test-plan-generator)
- 返回：[Skills 手册](/kb/skills/)
