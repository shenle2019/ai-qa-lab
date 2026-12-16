---
title: shenle-test-flow-builder
---

# shenle-test-flow-builder

> 分组：**编排与计划**　来源：`.claude/skills/test-flow-builder`

## 它是什么

把录制产物整理成可执行的流程（步骤 + 数据 + 断言）。

技能自带的触发描述：

> "把若干接口或页面步骤编排成一条可重复执行的测试流程时时使用。支持 flow, step, yaml, 编排, 断言, 变量传递 相关操作；Use when the task involves flow / step / yaml / 编排 / 断言 / 变量传递.。触发词：cli / record / runner 

## 核心功能

- 统一步骤结构，屏蔽 web / app / api 的差异
- 支持从快照推导候选步骤
- 输出带校验的流程描述，供执行器直接吃

## 怎么用

```bash
按 SKILL.md 提示，把快照目录交给它生成 flow
校验：`.venv/Scripts/python.exe -m pytest labs/ch46-toolchain -q`
```

## 产物与判读

`flows/*.json`（步骤、数据引用、断言）

## 常见失败模式

录制产物缺字段时，生成的步骤会缺断言

## 相关

- 单跑记录：[shenle-test-flow-builder 单跑记录](/labs/skills/test-flow-builder)
- 返回：[Skills 手册](/kb/skills/)
