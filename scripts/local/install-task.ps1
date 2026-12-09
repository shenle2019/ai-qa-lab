# 注册 / 卸载 / 查看「本地常驻」计划任务（开机自启 + 崩溃重启）
#
#   powershell -ExecutionPolicy Bypass -File scripts\local\install-task.ps1
#   powershell -ExecutionPolicy Bypass -File scripts\local\install-task.ps1 -Uninstall
#   powershell -ExecutionPolicy Bypass -File scripts\local\install-task.ps1 -Status

param(
    [switch]$Uninstall,
    [switch]$Status,
    [string]$TaskName = "AiQaLab"
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$Vbs = Join-Path $RepoRoot "scripts\local\start-hidden.vbs"

if ($Uninstall) {
    $existing = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
    if ($existing) {
        Stop-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
        Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
        "已卸载计划任务 $TaskName"
    }
    else { "计划任务 $TaskName 不存在" }
    return
}

if ($Status) {
    $t = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
    if (-not $t) { "计划任务 $TaskName 未注册"; return }
    $i = Get-ScheduledTaskInfo -TaskName $TaskName
    [pscustomobject]@{
        TaskName   = $t.TaskName
        State      = $t.State
        LastRun    = $i.LastRunTime
        LastResult = $i.LastTaskResult
        NextRun    = $i.NextRunTime
        Action     = ($t.Actions | ForEach-Object { "$($_.Execute) $($_.Arguments)" }) -join "; "
    } | Format-List
    return
}

if (-not (Test-Path $Vbs)) { throw "找不到启动脚本：$Vbs" }

$action = New-ScheduledTaskAction -Execute "wscript.exe" -Argument "`"$Vbs`"" -WorkingDirectory $RepoRoot
$trigger = New-ScheduledTaskTrigger -AtLogOn
$settings = New-ScheduledTaskSettingsSet `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -StartWhenAvailable `
    -MultipleInstances IgnoreNew `
    -RestartCount 3 `
    -RestartInterval (New-TimeSpan -Minutes 1) `
    -ExecutionTimeLimit (New-TimeSpan -Hours 0)
$settings.Hidden = $true

Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Settings $settings -Force | Out-Null
"已注册计划任务 $TaskName（AtLogOn，隐藏窗口，崩溃后 1 分钟重试 3 次）"
"启动方式：wscript.exe `"$Vbs`""
"立刻跑一次：Start-ScheduledTask -TaskName $TaskName"
