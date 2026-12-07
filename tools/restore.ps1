# 把遊戲的 Data\Translations\ZH 還原成原版簡體中文（來源：backup\ZH-original）。
param(
    [string]$GameDir = 'D:\SteamLibrary\steamapps\common\SoW1 Project'
)
$ErrorActionPreference = 'Stop'
$root   = Split-Path $PSScriptRoot -Parent
$backup = Join-Path $root 'backup\ZH-original'
$gameZh = Join-Path $GameDir 'Data\Translations\ZH'

if (-not (Test-Path $backup)) { throw "找不到原版備份：$backup" }
Copy-Item (Join-Path $backup '*') $gameZh -Recurse -Force
Write-Host "已還原原版簡體中文：$gameZh" -ForegroundColor Green
