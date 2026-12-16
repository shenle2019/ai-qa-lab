---
title: shenle-web-record
---

# shenle-web-record

> 分组：**录制采集**　来源：`.claude/skills/web-record`

## 它是什么

打开网页，人工点 SNAP 抓当前视口与元素结构，按批次落盘。

技能自带的触发描述：

> "需要在真实浏览器里录制操作步骤并导出可回放的脚本时时使用。支持 record, 录制, SNAP, 回放, 步骤 相关操作；Use when the task involves record / 录制 / SNAP / 回放 / 步骤."

## 核心功能

- 按批次组织快照：一批一个目录，便于回放和比对
- 同时保存截图与元素结构（可点区域、文本、层级）
- 支持交互式多步操作，每步都能单独快照

## 怎么用

```bash
shenle-web-record record https://example.com
浏览器打开后逐屏点 SNAP，完成后关闭窗口
```

## 产物与判读

`snapshots/<batch>/` 下每步一份截图 + 一份结构文件

## 常见失败模式

元素定位重复、视口过小导致目标被裁掉

## 相关

- 单跑记录：[shenle-web-record 单跑记录](/labs/skills/web-record)
- 返回：[Skills 手册](/kb/skills/)
