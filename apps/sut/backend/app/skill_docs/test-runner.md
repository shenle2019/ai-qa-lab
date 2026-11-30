---
title: shenle-test-runner
---

# shenle-test-runner

> 分组：**编排与计划**　来源：`.claude/skills/shenle-test-runner`

## 它是什么

执行测试计划的**规约**，外加本仓库提供的一个**最小实现**。

- 规约（`SKILL.md` + `references/detail.md`）：计划/编排/用例/动态函数/环境变量五类目录怎么组织，
  `{{变量}}` 按什么顺序解析，一条任务失败算不算整体失败。
- 实现（`labs/ch46-toolchain/ch46_runner.py`）：把规约里能自动化的部分变成代码——读计划、按 `type` 分发、
  变量池传值、断言、落报告、给退出码。

它**不是**一整套 agent：`web` / `app` 两类任务本实现不跑，直接报错并指向 `shenle-web-cli` / `shenle-android-cli`。

技能自带的触发描述：

> AIQE 测试计划执行规约。告诉 agent 拿到一份 plan 后，如何按 plan → flow → task → case/function 的层级逐条执行，
> 处理 4 种任务类型（dynamic-function / api / web / app），并在失败时中止。

## 核心功能

- 读 `AI-自动化测试计划/<plan>/meta.yaml`：取 `environmentKey`、`executionStrategy`、`flows[]`
- 串行跑：flow → case_flow → task，数组顺序就是执行顺序（本实现不支持并行）
- 变量解析优先级：**变量池 > task.input_datas > case.input_datas > env_var**，找不到就报「变量未绑定：{{xxx}}」
- 抽值回写：`output_datas` 支持 `$.data.token` 这类 JSONPath，写进变量池供后续任务用
- 失败即中止：`serial` 下一条任务失败，后续任务不再执行，报告里保留已跑过的步骤
- 退出码：`0` 全通过 / `1` 有用例失败 / `2` 计划或配置本身有问题

## 怎么用

```bash
# 1) 起一个本地被测服务（演示用，两个接口）
python scripts/ch46_demo_server.py

# 2) 跑仓库自带样本计划
python labs/ch46-toolchain/ch46_runner.py \
  --project labs/ch46-toolchain/examples/project_data --plan plan-api-demo

# 3) 只渲染不发请求，先确认变量都绑上了
python labs/ch46-toolchain/ch46_runner.py \
  --project labs/ch46-toolchain/examples/project_data --plan plan-api-demo --dry-run
```

真实输出：

```text
[flow] 登录并改昵称 -> pass
  [PASS] 生成昵称 (0ms)
  [PASS] 正常登录 (31ms)
  [PASS] 更新昵称 (14ms)
结论：pass
报告：.../AI-自动化测试计划/plan-api-demo/result-20261130-170029.yaml
```

## 产物与判读

`AI-自动化测试计划/<plan_id>/result-<时间戳>.yaml`，字段：

| 字段 | 含义 |
| --- | --- |
| `status` | `pass` / `fail`（整份计划的结论） |
| `environment` | 用的是哪组 `env_var.yaml` |
| `variables` | 跑完后变量池的最终内容（排查「值没传下去」先看这里） |
| `flows[].tasks[]` | 每条任务的 `status` / `duration_ms` / `error` / `response_excerpt` |

判读顺序：先看 `status`，再看第一条 `fail` 的 `error`，最后核 `variables` 里上下游是否对得上。

## 常见失败模式

| 现象 | 原因 | 怎么修 |
| --- | --- | --- |
| `变量未绑定：{{登录Token}}` | 上一步没写 `output_datas`，或名字不一致 | 对齐名字；先跑 `--dry-run` 看渲染 |
| 用了用例默认值而不是注入值 | `task.input_datas` 的 `name` 和用例里的不字面一致 | 中文名也要完全一致 |
| `找不到 function_code == xxx` | META 头的 `function_code` 与 `source_id` 不一致 | 打开 `.py` 首行核对 |
| `type=web 不在本进程里跑` | 用了最小实现跑 web/app | 交给 `shenle-web-cli` / `shenle-android-cli` |
| 报告说 pass 但接口其实 401 | 用例 `expected` 里没写 `status: 200` | 断言要写死状态码与关键字段 |

## 相关

- 单跑记录：[shenle-test-runner 单跑记录](/labs/skills/test-runner)
- 全文与下载：[Skills 库](/skills/shenle-test-runner)
- 返回：[Skills 手册](/kb/skills/)

## 评分（skill-judge）

总分 **109 / 120**（≥108 为 A 级），按 skill-judge 八维逐项打分：

| 维度 | 得分 | 满分 |
| --- | --- | --- |
| D1 知识增量 | 17 | 20 |
| D2 心智与流程 | 15 | 15 |
| D3 反模式 | 13 | 15 |
| D4 规格 | 15 | 15 |
| D5 渐进披露 | 12 | 15 |
| D6 自由度 | 12 | 15 |
| D7 模式识别 | 10 | 10 |
| D8 实用可用性 | 15 | 15 |

判定：✅ 达标，规范条数见 `docs/skill-scores.json`。
