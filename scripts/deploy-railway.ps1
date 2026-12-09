# 部署一条命令的包装脚本：Railway
#
#   powershell -ExecutionPolicy Bypass -File scripts\deploy-railway.ps1
#
# 做的事：
#   1. 打印当前 git HEAD，确认部署的就是最新提交
#   2. railway up --ci 部署
#   3. 部署后探一次 /health
#
# 常见失败：Railway 试用期到期时会报 “Your trial has expired”，
# 这不是代码问题，去 https://railway.com/dashboard 选一个计划再回来跑一次。

param(
    [string]$HealthUrl = "https://ai-qa-lab-production.up.railway.app/health"
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
Set-Location $RepoRoot

$Railway = "E:\ailearning\tools\railway\node_modules\@railway\cli\bin\railway.exe"
if (-not (Test-Path $Railway)) { $Railway = "railway" }

Write-Host "== 准备部署 ==" -ForegroundColor Cyan
$head = (& git rev-parse --short HEAD).Trim()
$dirty = (& git status --porcelain)
Write-Host "git HEAD: $head"
if ($dirty) { Write-Host "工作区有未提交改动，Railway 部署的是当前目录而不是远端提交" -ForegroundColor Yellow }

Write-Host "`n== railway up --ci ==" -ForegroundColor Cyan
& $Railway up --ci 2>&1 | ForEach-Object { Write-Host "  $_" }
if ($LASTEXITCODE -ne 0) {
    Write-Host "`n部署失败。若上面出现 “Your trial has expired”，去 Railway 选计划后重跑。" -ForegroundColor Red
    exit $LASTEXITCODE
}

Write-Host "`n== 探活 ==" -ForegroundColor Cyan
try {
    $r = Invoke-WebRequest -Uri $HealthUrl -TimeoutSec 25
    Write-Host ("{0} {1} {2}" -f $HealthUrl, $r.StatusCode, $r.Content)
}
catch {
    Write-Host "探活失败（部署后可能需要 20–40 秒才起得来）：$($_.Exception.Message)" -ForegroundColor Yellow
}
