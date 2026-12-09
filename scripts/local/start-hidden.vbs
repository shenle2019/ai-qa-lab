' 以隐藏窗口启动本地常驻服务（run-loop.cmd），避免黑框挡住桌面。
' 开机自启的定时任务指向本文件。

Option Explicit
Dim fso, sh, root, cmd
Set fso = CreateObject("Scripting.FileSystemObject")
Set sh = CreateObject("WScript.Shell")

' 本文件位于 <repo>\scripts\local\，仓库根在上两级
root = fso.GetParentFolderName(fso.GetParentFolderName(fso.GetParentFolderName(WScript.ScriptFullName)))
sh.CurrentDirectory = root

cmd = "cmd /c """ & root & "\scripts\local\run-loop.cmd"""
sh.Run cmd, 0, False
