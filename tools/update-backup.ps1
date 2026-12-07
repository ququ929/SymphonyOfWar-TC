# 把遊戲目前的 Data\Translations\ZH（須為官方簡中）存成 backup\ZH-original。
# 已有舊備份時會改名保留（ZH-original-日期時間）。
# 若遊戲裡目前是繁中（已安裝過），請先在 Steam「驗證遊戲檔案完整性」還原成官方檔案再執行。
# 遊戲位置會自動偵測；偵測不到時可用 -GameDir 指定。
param(
    [string]$GameDir = ''
)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\GamePath.ps1"
$GameDir = Find-SoWGame $GameDir
$root   = Split-Path $PSScriptRoot -Parent
$backup = Join-Path $root 'backup\ZH-original'
$gameZh = Join-Path $GameDir 'Data\Translations\ZH'

if ((Get-SoWZhState $GameDir) -ne 'Simplified') {
    throw '遊戲內的 ZH 看起來不是官方簡中（可能已安裝繁中）。請先在 Steam 對遊戲執行「驗證遊戲檔案完整性」還原官方檔案。'
}

if (Test-Path $backup) {
    $old = "$backup-" + (Get-Date -Format 'yyyyMMdd-HHmmss')
    Move-Item $backup $old
    Write-Host "舊備份已改名為：$old"
}
New-Item -ItemType Directory -Force (Split-Path $backup -Parent) | Out-Null
Copy-Item $gameZh $backup -Recurse
Write-Host "已更新原版備份：$backup" -ForegroundColor Green
