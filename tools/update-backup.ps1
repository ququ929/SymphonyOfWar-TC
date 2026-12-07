# 遊戲更新後使用：把遊戲目前的 Data\Translations\ZH（須為官方簡中）重新存成 backup\ZH-original。
# 若遊戲裡目前是繁中（已安裝過），請先在 Steam「驗證遊戲檔案完整性」還原成官方檔案再執行。
param(
    [string]$GameDir = 'D:\SteamLibrary\steamapps\common\SoW1 Project'
)
$ErrorActionPreference = 'Stop'
$root   = Split-Path $PSScriptRoot -Parent
$backup = Join-Path $root 'backup\ZH-original'
$gameZh = Join-Path $GameDir 'Data\Translations\ZH'

# 粗略確認是簡中：選單檔裡應該有「新游戏」
$menus = Get-ChildItem $gameZh -Recurse -Filter menus.csv | Select-Object -First 1
if ($menus -and -not (Select-String -Path $menus.FullName -Pattern '新游戏' -Encoding UTF8 -Quiet)) {
    throw '遊戲內的 ZH 看起來不是官方簡中（可能已安裝繁中）。請先用 Steam 驗證檔案完整性還原。'
}

if (Test-Path $backup) {
    $old = "$backup-" + (Get-Date -Format 'yyyyMMdd-HHmmss')
    Move-Item $backup $old
    Write-Host "舊備份已改名為：$old"
}
Copy-Item $gameZh $backup -Recurse
Write-Host "已更新原版備份：$backup" -ForegroundColor Green
