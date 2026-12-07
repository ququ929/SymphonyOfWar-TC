# 把遊戲的 Data\Translations\ZH 還原成原版簡體中文（來源：backup\ZH-original）。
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

if (-not (Test-Path $backup)) {
    throw "找不到原版備份：$backup。也可以在 Steam 對遊戲執行「驗證遊戲檔案完整性」還原官方檔案。"
}
Copy-Item (Join-Path $backup '*') $gameZh -Recurse -Force
Write-Host "已還原原版簡體中文：$gameZh" -ForegroundColor Green
