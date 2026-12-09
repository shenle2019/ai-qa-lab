# 本地常驻服务：同步仓库 → 需要时重建前端 → 起 uvicorn
#
# 用法：
#   powershell -File scripts\local\serve.ps1                 # 默认 127.0.0.1:8000
#   powershell -File scripts\local\serve.ps1 -Port 8080      # 换端口
#   powershell -File scripts\local\serve.ps1 -SkipSync       # 不拉代码（离线/改代码时）
#   powershell -File scripts\local\serve.ps1 -SkipBuild      # 不重建前端
#
# 行为：
#   1. 只有当前分支是 main 且工作区干净时才 git pull --ff-only，避免冲掉本地改动
#   2. apps/sut/frontend/src 比 dist/index.html 新时才 npm run build
#   3. 前台跑 uvicorn（外层 run-loop.cmd 负责崩溃后重启）

param(
    [int]$Port = 8000,
    [switch]$SkipSync,
    [switch]$SkipBuild
)

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
Set-Location $RepoRoot

$LogDir = Join-Path $RepoRoot "logs"
if (-not (Test-Path $LogDir)) { New-Item -ItemType Directory -Path $LogDir | Out-Null }
$LogFile = Join-Path $LogDir "local.log"

function Write-Log([string]$Message) {
    $line = "{0}  {1}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Message
    $line | Tee-Object -FilePath $LogFile -Append | Out-Host
}

Write-Log "=== 启动本地服务（端口 $Port）repo=$RepoRoot ==="

# ---------- 1. 同步代码 ----------
if (-not $SkipSync) {
    try {
        $branch = (& git rev-parse --abbrev-ref HEAD 2>$null).Trim()
        $dirty = (& git status --porcelain 2>$null)
        if ($branch -eq "main" -and -not $dirty) {
            Write-Log "git pull --ff-only origin main"
            & git pull --ff-only origin main 2>&1 | ForEach-Object { Write-Log "  git: $_" }
        }
        elseif ($dirty) {
            Write-Log "工作区有未提交改动，跳过 git pull（branch=$branch）"
        }
        else {
            Write-Log "当前分支 $branch 不是 main，跳过 git pull"
        }
    }
    catch {
        Write-Log "git 同步失败，继续用现有代码：$($_.Exception.Message)"
    }
}

# ---------- 2. 前端构建 ----------
$FrontendDir = Join-Path $RepoRoot "apps\sut\frontend"
$DistIndex = Join-Path $FrontendDir "dist\index.html"
if (-not $SkipBuild) {
    $needBuild = $true
    if (Test-Path $DistIndex) {
        $distTime = (Get-Item $DistIndex).LastWriteTimeUtc
        $srcDir = Join-Path $FrontendDir "src"
        $newest = Get-ChildItem $srcDir -Recurse -File |
            Sort-Object LastWriteTimeUtc -Descending |
            Select-Object -First 1
        $pkg = Get-Item (Join-Path $FrontendDir "package.json")
        $newestTime = @($newest.LastWriteTimeUtc, $pkg.LastWriteTimeUtc) | Measure-Object -Maximum | Select-Object -ExpandProperty Maximum
        if ($newestTime -le $distTime) { $needBuild = $false }
        Write-Log ("前端最新改动 {0:yyyy-MM-dd HH:mm} / dist {1:yyyy-MM-dd HH:mm} → {2}" -f `
                $newestTime, $distTime, $(if ($needBuild) { "需要重建" } else { "无需重建" }))
    }
    else {
        Write-Log "dist 不存在，需要构建前端"
    }

    if ($needBuild) {
        Write-Log "npm run build（cwd=apps\sut\frontend）"
        Push-Location $FrontendDir
        try {
            & npm run build 2>&1 | ForEach-Object { Write-Log "  npm: $_" }
            if ($LASTEXITCODE -ne 0) { throw "npm run build 退出码 $LASTEXITCODE" }
        }
        finally { Pop-Location }
        Write-Log "前端构建完成"
    }
}

# ---------- 3. 起服务 ----------
$Python = Join-Path $RepoRoot ".venv\Scripts\python.exe"
if (-not (Test-Path $Python)) { throw "找不到虚拟环境：$Python" }

Write-Log "uvicorn app.main:app --app-dir apps/sut/backend --host 127.0.0.1 --port $Port"
& $Python -m uvicorn app.main:app --app-dir apps/sut/backend --host 127.0.0.1 --port $Port
Write-Log "uvicorn 退出，退出码 $LASTEXITCODE"
exit $LASTEXITCODE
