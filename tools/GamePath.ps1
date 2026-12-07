# 共用函式：找出 Symphony of War 的安裝位置。用法：. "$PSScriptRoot\GamePath.ps1"
# 順序：指定的路徑 → Steam 登錄檔 → 各 Steam 遊戲庫的 appmanifest_1488200.acf。

$SoWAppId = '1488200'

function Test-SoWGameDir([string]$Dir) {
    return $Dir -and (Test-Path (Join-Path $Dir 'SymphonyOfWar.exe')) -and
        (Test-Path (Join-Path $Dir 'Data\Translations\ZH'))
}

function Get-SteamLibraries {
    $roots = @()
    foreach ($key in 'HKCU:\Software\Valve\Steam', 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam', 'HKLM:\SOFTWARE\Valve\Steam') {
        $p = Get-ItemProperty $key -ErrorAction SilentlyContinue
        foreach ($v in $p.SteamPath, $p.InstallPath) { if ($v) { $roots += ($v -replace '/', '\') } }
    }
    $libs = @()
    foreach ($root in ($roots | Select-Object -Unique)) {
        $libs += $root
        $vdf = Join-Path $root 'steamapps\libraryfolders.vdf'
        if (Test-Path $vdf) {
            foreach ($m in Select-String -Path $vdf -Pattern '"path"\s+"([^"]+)"') {
                $libs += ($m.Matches[0].Groups[1].Value -replace '\\\\', '\')
            }
        }
    }
    return $libs | Where-Object { Test-Path $_ } | Sort-Object -Unique
}

function Find-SoWGame([string]$GameDir) {
    if ($GameDir) {
        if (Test-SoWGameDir $GameDir) { return (Resolve-Path $GameDir).Path }
        throw "指定的資料夾不是 Symphony of War 的安裝位置：$GameDir"
    }
    foreach ($lib in Get-SteamLibraries) {
        $acf = Join-Path $lib "steamapps\appmanifest_$SoWAppId.acf"
        if (-not (Test-Path $acf)) { continue }
        $m = Select-String -Path $acf -Pattern '"installdir"\s+"([^"]+)"' | Select-Object -First 1
        if (-not $m) { continue }
        $dir = Join-Path $lib ('steamapps\common\' + $m.Matches[0].Groups[1].Value)
        if (Test-SoWGameDir $dir) { return $dir }
    }
    throw '找不到 Symphony of War 的安裝位置。請在 Steam 對遊戲按右鍵 →「管理」→「瀏覽本機檔案」，複製資料夾路徑，執行時加上 -GameDir "路徑"。'
}

# 判斷遊戲內 ZH 翻譯目前的狀態：Simplified（官方簡中）、Traditional（已裝繁中）或 Unknown
function Get-SoWZhState([string]$GameDir) {
    $menus = Get-ChildItem (Join-Path $GameDir 'Data\Translations\ZH') -Recurse -Filter menus.csv -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $menus) { return 'Unknown' }
    $text = [IO.File]::ReadAllText($menus.FullName, [Text.Encoding]::UTF8)
    if ($text.Contains('新游戏')) { return 'Simplified' }
    if ($text.Contains('新遊戲')) { return 'Traditional' }
    return 'Unknown'
}
