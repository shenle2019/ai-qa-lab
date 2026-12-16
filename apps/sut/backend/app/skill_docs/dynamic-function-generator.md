---
title: shenle-dynamic-function-generator
---

# shenle-dynamic-function-generator

> 分组：**报告与扩展**　来源：`.claude/skills/dynamic-function-generator`

## 它是什么

工具不够用时，按需求临时生成一个小函数补位。

技能自带的触发描述：

> "需要为测试平台动态生成可复用函数（数据处理、断言、适配器）时时使用。支持 generator, 动态函数, 代码生成, 适配器, 校验 相关操作；Use when the task involves generator / 动态函数 / 代码生成 / 适配器 / 校验.。触发词：cli / record / runn

## 核心功能

- 输入是「要做什么 + 输入输出约束」
- 生成后立刻在受控环境里试跑
- 产物要能被人读懂、能进版本库

## 怎么用

```bash
按 SKILL.md 描述需求，生成后自行校验并落盘
生成的函数放进项目 `labs/` 下，随测试一起跑
```

## 产物与判读

一个 Python 函数文件 + 使用示例

## 常见失败模式

约束写得含糊时会生成无法测试的函数

## 相关

- 单跑记录：[shenle-dynamic-function-generator 单跑记录](/labs/skills/dynamic-function-generator)
- 返回：[Skills 手册](/kb/skills/)
