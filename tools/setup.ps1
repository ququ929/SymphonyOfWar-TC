# 一鍵繁中化：找遊戲 → 準備 Python 環境 → 備份官方簡中 → 轉換 → 驗證 → 安裝。
# 一般由「安裝繁體中文.bat」呼叫；也可以直接執行，並用 -GameDir 指定遊戲位置。
param(
    [string]$GameDir = ''
)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$env:PYTHONIOENCODING = 'utf-8'
. "$PSScriptRoot\GamePath.ps1"
$root   = Split-Path $PSScriptRoot -Parent
$backup = Join-Path $root 'backup\ZH-original'
$venvPy = Join-Path $root '.venv\Scripts\python.exe'

function Write-Step([string]$Text) { Write-Host "`n== $Text" -ForegroundColor Cyan }

# 執行外部程式並回傳結束碼。PowerShell 5.1 在 Stop 模式下會把 stderr 當成錯誤中止，這裡暫時改成 Continue。
function Invoke-Native([string]$Exe, [string[]]$Arguments, [switch]$Quiet) {
    $ErrorActionPreference = 'Continue'
    if ($Quiet) { & $Exe @Arguments 2>&1 | Out-Null } else { & $Exe @Arguments 2>&1 | ForEach-Object { "$_" } | Out-Host }
    return $LASTEXITCODE
}

function Find-Python {
    # 優先用 py 啟動器，其次 python；排除 Microsoft Store 的假 python
    foreach ($cmd in @(@('py', '-3'), @('python'))) {
        if (-not (Get-Command $cmd[0] -ErrorAction SilentlyContinue)) { continue }
        $a = @($cmd | Select-Object -Skip 1) + @('-c', 'import sys; sys.exit(0 if sys.version_info >= (3, 9) else 1)')
        if ((Invoke-Native $cmd[0] $a -Quiet) -eq 0) { return , @($cmd) }
    }
    throw '找不到 Python 3.9 以上版本。請到 https://www.python.org/downloads/ 安裝（安裝時勾選「Add python.exe to PATH」），再重新執行。'
}

function Test-SameTree([string]$A, [string]$B) {
    $fa = @(Get-ChildItem $A -Recurse -File)
    $fb = @(Get-ChildItem $B -Recurse -File)
    if ($fa.Count -ne $fb.Count) { return $false }
    foreach ($f in $fa) {
        $other = Join-Path $B $f.FullName.Substring($A.Length + 1)
        if (-not (Test-Path $other)) { return $false }
        if ((Get-FileHash $f.FullName).Hash -ne (Get-FileHash $other).Hash) { return $false }
    }
    return $true
}

try {
    Write-Step '尋找遊戲安裝位置'
    try {
        $GameDir = Find-SoWGame $GameDir
    } catch {
        Write-Host $_.Exception.Message -ForegroundColor Yellow
        $GameDir = Find-SoWGame ((Read-Host '請貼上遊戲資料夾路徑') -replace '"', '')
    }
    Write-Host "遊戲位置：$GameDir"

    Write-Step '準備 Python 環境'
    if (-not (Test-Path $venvPy)) {
        $py = Find-Python
        $a = @($py | Select-Object -Skip 1) + @('-m', 'venv', (Join-Path $root '.venv'))
        if ((Invoke-Native $py[0] $a) -ne 0) { throw '建立 Python 虛擬環境失敗' }
    }
    if ((Invoke-Native $venvPy @('-c', 'import opencc, fontTools') -Quiet) -ne 0) {
        Write-Host '第一次使用，正在安裝 OpenCC 與 fontTools…'
        $a = @('-m', 'pip', 'install', '-q', '--disable-pip-version-check', '-r', (Join-Path $root 'requirements.txt'))
        if ((Invoke-Native $venvPy $a) -ne 0) { throw '安裝 Python 套件失敗，請確認網路連線' }
    }
    Write-Host 'Python 環境就緒'

    Write-Step '檢查官方簡中備份'
    $state = Get-SoWZhState $GameDir
    switch ($state) {
        'Simplified' {
            if (-not (Test-Path $backup)) {
                & "$PSScriptRoot\update-backup.ps1" -GameDir $GameDir
            } elseif (-not (Test-SameTree (Join-Path $GameDir 'Data\Translations\ZH') $backup)) {
                Write-Host '遊戲的簡中翻譯與舊備份不同（遊戲可能更新過），改用新版本。' -ForegroundColor Yellow
                & "$PSScriptRoot\update-backup.ps1" -GameDir $GameDir
            } else {
                Write-Host '備份與遊戲一致'
            }
        }
        'Traditional' {
            if (-not (Test-Path $backup)) {
                throw '遊戲裡已經是繁中，但找不到簡中備份。請先在 Steam 對遊戲執行「驗證遊戲檔案完整性」，再重新執行。'
            }
            Write-Host '遊戲裡已安裝繁中，將以現有備份重新轉換'
        }
        default { throw '無法辨識遊戲的中文翻譯檔。請先在 Steam 對遊戲執行「驗證遊戲檔案完整性」，再重新執行。' }
    }

    Write-Step '轉換簡中 → 繁中'
    $out = Join-Path $root 'output'
    if (Test-Path $out) { Remove-Item $out -Recurse -Force }
    if ((Invoke-Native $venvPy @((Join-Path $PSScriptRoot 'convert.py'))) -ne 0) { throw '轉換失敗' }

    Write-Step '驗證轉換結果'
    if ((Invoke-Native $venvPy @((Join-Path $PSScriptRoot 'verify.py'), $GameDir)) -ne 0) {
        throw '驗證未通過，已停止，遊戲檔案沒有被修改'
    }

    Write-Step '安裝到遊戲'
    & "$PSScriptRoot\install.ps1" -GameDir $GameDir
    if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) { throw '安裝失敗' }

    Write-Host "`n完成！進入遊戲後把語言選成中文即可。" -ForegroundColor Green
    exit 0
} catch {
    Write-Host "`n失敗：$($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
