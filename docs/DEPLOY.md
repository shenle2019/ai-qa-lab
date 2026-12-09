# 部署与「在哪儿看」总览

三条路，各自适用场景不同。**本地常驻是当前主用**，Railway / Render 是备用与对外展示。

| 方式 | 地址 | 成本 | 数据 | 用途 |
| --- | --- | --- | --- | --- |
| 本机常驻（在用） | http://127.0.0.1:8000/ui/ | 0 | `sut.db` 在本机，持久 | 自己随时看、改代码即生效 |
| Railway | https://ai-qa-lab-production.up.railway.app/ui/ | 试用已到期，需选计划（约 $5/月起） | Volume `ai-qa-lab-volume` 挂在 `/app/data`，**数据还在** | 付费后对外展示 |
| Render 免费层 | 部署后给的新域名 | 0 | 免费层**没有持久盘**，每次部署重置成种子数据 | 临时给别人看 |

---

## 一、本机常驻（主要方式）

### 现在就能用

- 控制台：<http://127.0.0.1:8000/ui/>
- 模块验收看板：<http://127.0.0.1:8000/ui/#/portfolio>
- 健康检查：<http://127.0.0.1:8000/health>
- API 文档（开发模式才有）：<http://127.0.0.1:8000/docs>

只监听 `127.0.0.1`，同局域网的其他设备访问不到；这是有意的（本机数据不带出去）。

### 它怎么做到「一直是新的」

`scripts/local/serve.ps1` 每次启动（以及每次崩溃重启）都会：

1. 如果当前在 `main` 分支且工作区干净 → `git pull --ff-only origin main`（有未提交改动就跳过，不动你的东西）
2. 如果 `apps/sut/frontend/src` 比 `dist/index.html` 新 → `npm run build` 重建前端
3. 起 `uvicorn app.main:app --app-dir apps/sut/backend --host 127.0.0.1 --port 8000`

所以**拉完最新代码不用手动重启**：崩了 5 秒自愈，重启时自动同步 + 重建。想让它立刻吃到新代码，重启任务即可（见下）。

### 开机自启 / 手动控制

计划任务名 `AiQaLab`：登录时自动启动，隐藏窗口，崩溃后 1 分钟内重试 3 次。

```powershell
# 看状态（是否注册、上次运行结果、下次运行）
powershell -ExecutionPolicy Bypass -File scripts\local\install-task.ps1 -Status

# 立刻重启（改了代码想立刻生效时用）
Stop-ScheduledTask  -TaskName AiQaLab
Start-ScheduledTask -TaskName AiQaLab

# 卸载（不想开机自启了）
powershell -ExecutionPolicy Bypass -File scripts\local\install-task.ps1 -Uninstall

# 前台跑一份看实时日志（调试用，注意先停掉计划任务，否则抢 8000 端口）
powershell -ExecutionPolicy Bypass -File scripts\local\serve.ps1
```

### 日志

| 文件 | 内容 |
| --- | --- |
| `logs/local.log` | 每次启动：git 同步结果、是否需要重建前端、npm 输出、uvicorn 输出 |
| `logs/local-loop.log` | 外层守护循环：每次退出码与重启时间 |

### 本地和生产的差别

| 项 | 本地 | 生产 |
| --- | --- | --- |
| `APP_ENV` | `development` | `production` |
| 写接口鉴权 | 不需要 | 需要 `X-API-Key` / `Bearer` |
| `/docs` | 开 | 关 |
| UI 自动化 | 能跑（Playwright + Chromium） | 不能（无浏览器，页面有提示） |

`.env` 里已有 `APP_API_KEY`，本地用不到；生产要用同一个值时填进平台变量。

---

## 二、Railway（付费后对外展示）

代码不需要改，`Dockerfile` 一直是最新的（多阶段：node 构建前端 → python 跑后端）。

```powershell
# 一条命令：打印 HEAD → 部署 → 探活
powershell -ExecutionPolicy Bypass -File scripts\deploy-railway.ps1

# 等价的手工命令
E:\ailearning\tools\railway\node_modules\@railway\cli\bin\railway.exe up --ci
```

**当前状态（2026-12-09 实测）**：服务 `Offline`，最近部署 `2026-12-02 15:58`，日志结尾 `Stopping Container`，`railway up --ci` 报：

```
Your trial has expired. Please select a plan to continue using Railway.
```

→ 去 <https://railway.com/dashboard> 选计划（Hobby，约 $5/月起），回来重跑上面那条命令即可。**数据没丢**：`ai-qa-lab-volume · /app/data · 114 MB / 500 MB` 还在。

排查顺序（不要瞎猜）：

1. `railway status` → 看 `status: ○ Offline` 还是 `Online`
2. `railway logs | Select-Object -Last 40` → 看是不是 `Stopping Container` / 崩溃栈
3. `railway up --ci` → 把「到期」「构建失败」「健康检查失败」区分开
4. `GET /health` → 200 才算真的活了

---

## 三、Render 免费层

仓库根有 `render.yaml`（Blueprint）。步骤：Render → New → Blueprint → 选 `shenle2019/ai-qa-lab` → 它会读这个文件建服务。

已知限制（写在 `render.yaml` 注释里）：

- 免费层**没有持久盘**，`/app/data/sut.db` 每次部署/重启重置成种子数据 → 只适合演示
- 要长期保存：加 Disk（付费）或换 PostgreSQL 改 `DATABASE_URL`
- 免费实例 15 分钟无访问会休眠，首次打开要等 20–30 秒

---

## 四、常见问题

| 现象 | 原因 | 处理 |
| --- | --- | --- |
| 线上全站 404 | 没有容器在跑（试用到期 / 服务被停） | `railway status` 看 Offline，选计划后 `railway up --ci` |
| 本地 `无法连接到远程服务器` | 服务没起 / 端口被占 | 看 `logs/local.log`；`Get-NetTCPConnection -LocalPort 8000` 找占用进程 |
| 本地页面是旧的 | 前端没重建 | 删 `apps/sut/frontend/dist` 后重启任务；或看 `local.log` 里「需要重建」的判断 |
| 改了 `.ps1` 后报语法错、中文变乱码 | Windows PowerShell 5.1 按 ANSI 读无 BOM 的脚本 | 保存成 **UTF-8 with BOM**（本仓库的 `.ps1` 都已带 BOM） |
| 想重置本地数据 | 数据库被改乱了 | 停任务 → 备份/删除 `sut.db*` → 设 `SEED_DEMO=1` 重启，自动灌种子数据 |
