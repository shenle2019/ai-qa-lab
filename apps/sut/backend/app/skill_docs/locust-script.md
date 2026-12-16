---
title: shenle-locust-script
---

# shenle-locust-script

> 分组：**性能压测**　来源：`.claude/skills/locust-script`

## 它是什么

把 scenario.yaml 生成可执行的 locustfile.py 并做静态校验，可选 --llm 走大模型、失败回退确定性模板。

技能自带的触发描述：

> 把 scenario.yaml 生成可执行的 locustfile.py 并做静态校验（compile+6 条约定 marker），可选 --llm 走大模型、失败自动回退模板。Use when 用户说「生成 Locust 脚本」「把场景变成 locustfile」「AI 生成压测脚本」「gen locustfile」

## 核心功能

- 确定性模板生成
- compile + 6 条约定 marker 静态校验
- --llm 用大模型生成，校验不过回退模板并标 fallback

## 怎么用

```bash
python .claude/skills/shenle-locust-script/scripts/gen_locustfile.py --help
```

## 产物与判读

`locustfile.py` + 校验结果（ok/fallback/errors）

## 常见失败模式

LLM 不可用时回退模板；生成结果仍需过静态校验

## 相关

- 单跑记录：[shenle-locust-script 单跑记录](/labs/skills/locust-script)
- 返回：[Skills 手册](/kb/skills/)
