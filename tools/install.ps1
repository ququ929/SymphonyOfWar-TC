# 把 output\ZH 的繁中翻譯安裝到遊戲的 Data\Translations\ZH。
# 安裝前會檢查遊戲裡的每個檔案是否為「原版備份」或「已安裝的繁中」，
# 若都不是（例如遊戲更新了翻譯），會中止並提示先更新備份，避免用舊翻譯蓋掉新內容。
# 遊戲位置會自動偵測；偵測不到時可用 -GameDir 指定。
param(
    [string]$GameDir = ''
)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\GamePath.ps1"
$GameDir = Find-SoWGame $GameDir
$root    = Split-Path $PSScriptRoot -Parent
$backup  = Join-Path $root 'backup\ZH-original'
$output  = Join-Path $root 'output\ZH'
$gameZh  = Join-Path $GameDir 'Data\Translations\ZH'

foreach ($p in $backup, $output) {
    if (-not (Test-Path $p)) { throw "找不到資料夾：$p（請改用「安裝繁體中文.bat」一次完成所有步驟）" }
}

$changed = @()
foreach ($f in Get-ChildItem $gameZh -Recurse -File) {
    $rel = $f.FullName.Substring($gameZh.Length + 1)
    $h = (Get-FileHash $f.FullName).Hash
    $b = Join-Path $backup $rel
    $o = Join-Path $output $rel
    $matchBackup = (Test-Path $b) -and ((Get-FileHash $b).Hash -eq $h)
    $matchOutput = (Test-Path $o) -and ((Get-FileHash $o).Hash -eq $h)
    if (-not ($matchBackup -or $matchOutput)) { $changed += $rel }
}
if ($changed.Count -gt 0) {
    Write-Host "遊戲內有 $($changed.Count) 個翻譯檔與備份不同（可能是遊戲更新了）：" -ForegroundColor Yellow
    $changed | Select-Object -First 10 | ForEach-Object { Write-Host "  $_" }
    Write-Host '請先執行 tools\update-backup.ps1，再重跑 convert.py、verify.py 與本腳本；或直接執行「安裝繁體中文.bat」。' -ForegroundColor Yellow
    exit 1
}

Copy-Item (Join-Path $output '*') $gameZh -Recurse -Force
Write-Host "已安裝繁體中文翻譯到：$gameZh" -ForegroundColor Green
