# 「開発ツール自動アップデート」をタスク スケジューラに登録する (最初に 1 回だけ)
# 管理者として実行すること。毎週月曜 12:00、最上位の特権で update-tools.ps1 を動かす。
# 時刻に PC が切れていた場合は、次に起動したときに実行される。

param(
    [string]$UserId = "$env:USERDOMAIN\$env:USERNAME"
)

$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Error '管理者として実行してください。'
    exit 1
}

$taskName = '開発ツール自動アップデート'
$script   = Join-Path $PSScriptRoot 'update-tools.ps1'

$action = New-ScheduledTaskAction -Execute 'powershell.exe' `
    -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$script`"" `
    -WorkingDirectory $PSScriptRoot
$trigger  = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Monday -At '12:00'
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Hours 2) -MultipleInstances IgnoreNew
$taskPrincipal = New-ScheduledTaskPrincipal -UserId $UserId -LogonType Interactive -RunLevel Highest

Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Settings $settings `
    -Principal $taskPrincipal -Description 'winget で開発ツールを最新版に更新する' -Force | Out-Null

$info = Get-ScheduledTaskInfo -TaskName $taskName
Write-Output "登録しました: $taskName (次回: $($info.NextRunTime))"
