# 開発ツール自動アップデート本体
# winget で 6 つ (Antigravity CLI を含む) を更新し、結果を 最新の結果.txt と ログ\ に残す。
# タスク スケジューラから「最上位の特権」で実行される想定。手で実行してもよい。

$ErrorActionPreference = 'Continue'
$root    = $PSScriptRoot
$logDir  = Join-Path $root 'ログ'
$summary = Join-Path $root '最新の結果.txt'
New-Item -ItemType Directory -Force -Path $logDir | Out-Null

$stamp   = Get-Date -Format 'yyyy-MM-dd_HHmmss'
$logFile = Join-Path $logDir "$stamp.log"

function Write-Log([string]$msg) {
    $line = "[{0}] {1}" -f (Get-Date -Format 'HH:mm:ss'), $msg
    Add-Content -Path $logFile -Value $line -Encoding UTF8
    Write-Output $line
}

function Update-Path {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
                [Environment]::GetEnvironmentVariable('Path', 'User')
}

# winget の終了コード
$WINGET_NO_UPDATE   = -1978335189  # 0x8A15002B 更新なし
$WINGET_NOT_FOUND   = -1978335212  # 0x8A150014 パッケージが入っていない

$packages = @(
    @{ Id = 'Git.Git';              Name = 'Git' },
    @{ Id = 'GitHub.cli';           Name = 'GitHub CLI' },
    @{ Id = 'OpenJS.NodeJS.LTS';    Name = 'Node.js LTS' },
    @{ Id = 'Python.Python.3.13';   Name = 'Python 3.13' },
    @{ Id = 'ZedIndustries.Zed';    Name = 'Zed' },
    @{ Id = 'Google.AntigravityCLI'; Name = 'Antigravity CLI' }
)

$results = New-Object System.Collections.Generic.List[string]
Update-Path
Write-Log "開始 (ユーザー: $env:USERNAME)"

foreach ($p in $packages) {
    $status = ''
    for ($try = 1; $try -le 3; $try++) {
        Write-Log "winget upgrade $($p.Id) (試行 $try)"
        $out = winget upgrade --id $p.Id -e --silent --accept-package-agreements --accept-source-agreements --disable-interactivity 2>&1
        $code = $LASTEXITCODE
        $out | Where-Object { $_ -match '\S' -and $_ -notmatch '^\s*[-\\|/]\s*$' -and $_ -notmatch '█|▒' } |
            ForEach-Object { Add-Content -Path $logFile -Value "    $_" -Encoding UTF8 }
        if ($code -eq 0)                  { $status = '更新しました'; break }
        if ($code -eq $WINGET_NO_UPDATE)  { $status = '最新です';     break }
        if ($code -eq $WINGET_NOT_FOUND)  { $status = '未インストール'; break }
        $status = "失敗 (終了コード $code)"
        if ($try -lt 3) { Write-Log '1分待ってやり直します'; Start-Sleep -Seconds 60 }
    }
    Write-Log "$($p.Name): $status"
    $results.Add(("{0,-14} {1}" -f $p.Name, $status))
}

# バージョン一覧
Update-Path
function Get-Ver([scriptblock]$cmd) {
    try { ((& $cmd) 2>$null | Select-Object -First 1) -as [string] } catch { '(取得できず)' }
}
$zedVer = Get-Ver { zed --version }
if ($zedVer -match '^(Zed\s+\S+)') { $zedVer = $Matches[1] }
$versions = @(
    ("git     " + (Get-Ver { git --version })),
    ("gh      " + (Get-Ver { gh --version })),
    ("node    " + (Get-Ver { node --version })),
    ("npm     " + (Get-Ver { npm --version })),
    ("python  " + (Get-Ver { py -3.13 --version })),
    ("zed     " + $zedVer),
    ("agy     " + (Get-Ver { agy --version }))
)

$failed = @($results | Where-Object { $_ -match '失敗' }).Count
$head = if ($failed -eq 0) { '結果: すべて成功' } else { "結果: $failed 件失敗 (ログを確認してください)" }

$text = @(
    "開発ツール自動アップデート"
    "実行日時: $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
    $head
    ''
    '[更新]'
    $results
    ''
    '[バージョン]'
    $versions
    ''
    "詳しいログ: $logFile"
)
Set-Content -Path $summary -Value $text -Encoding UTF8
Write-Log $head

# ログは新しい 12 回分だけ残す
Get-ChildItem -Path $logDir -Filter '*.log' | Sort-Object Name -Descending |
    Select-Object -Skip 12 | Remove-Item -Force

if ($failed -gt 0) { exit 1 } else { exit 0 }
