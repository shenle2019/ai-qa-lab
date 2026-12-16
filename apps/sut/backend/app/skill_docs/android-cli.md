---
title: shenle-android-cli
---

# shenle-android-cli

> 分组：**执行与定位**　来源：`.claude/skills/android-cli`

## 它是什么

连安卓设备，截图后视觉定位并执行点击、输入、滑动、按键。

技能自带的触发描述：

> "需要在安卓真机或模拟器上完成点击、输入、截图与界面断言时时使用。支持 android, adb, uiautomator, 真机, 设备 相关操作；Use when the task involves android / adb / uiautomator / 真机 / 设备.。触发词：cli / record / 

## 核心功能

- `-s SERIAL` 指定设备，`--debug` 打印定位过程
- `--input-method` 可选 clipboard / adbkeyboard 解决中文输入
- 支持滑动、按键、区域内容读取

## 怎么用

```bash
shenle-android-cli devices
shenle-android-cli -s <serial> screenshot
shenle-android-cli -s <serial> click "登录按钮"
```

## 产物与判读

每步截图 + 动作结果，失败时保留现场（按用户要求本轮不做真机验证）

## 常见失败模式

需要视觉模型 key；输入法联想会让读回文本与输入不一致

## 相关

- 单跑记录：[shenle-android-cli 单跑记录](/labs/skills/android-cli)
- 返回：[Skills 手册](/kb/skills/)
