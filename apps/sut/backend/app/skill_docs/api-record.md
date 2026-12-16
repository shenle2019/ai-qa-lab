---
title: shenle-api-record
---

# shenle-api-record

> 分组：**录制采集**　来源：`.claude/skills/api-record`

## 它是什么

本地代理抓接口请求，装 CA 后可解 HTTPS，产出接口清单。

技能自带的触发描述：

> "需要抓取接口请求并沉淀成可执行的接口资产或用例时时使用。支持 api-record, 抓包, 代理, 证书, 请求模板 相关操作；Use when the task involves api-record / 抓包 / 代理 / 证书 / 请求模板."

## 核心功能

- `record` 起代理并记录经过的请求
- `install-ca` 安装证书以解密 HTTPS
- `check` / `stop` 查看状态与收尾

## 怎么用

```bash
shenle-api-record record --port 8899
shenle-api-record install-ca
shenle-api-record check
```

## 产物与判读

请求清单（方法、路径、头、体）与回放所需上下文

## 常见失败模式

没装 CA 时只能看到 CONNECT 隧道，拿不到明文

## 相关

- 单跑记录：[shenle-api-record 单跑记录](/labs/skills/api-record)
- 返回：[Skills 手册](/kb/skills/)
