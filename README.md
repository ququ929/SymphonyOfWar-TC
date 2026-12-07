# Symphony of War 繁體中文化

把《Symphony of War: The Nephilim Saga》（Steam AppID 1488200）的官方簡體中文翻譯，轉換成繁體中文（台灣用語）。

遊戲是 RPG Maker VX Ace（mkxp），翻譯放在外部 CSV：`Data\Translations\ZH\YAML\*.csv`。
本工具只轉換這些 CSV，不修改遊戲程式、圖片和字型；內建的 `NotoSansSC` 已涵蓋繁體字。
轉換用的是你自己遊戲裡的官方簡中，工具本身不含任何遊戲文字。

## 快速開始

1. 安裝 [Python](https://www.python.org/downloads/) 3.9 以上版本。安裝時記得勾選「Add python.exe to PATH」。
2. 雙擊 **`安裝繁體中文.bat`**。
3. 進入遊戲，把語言選成中文。

工具會自動完成以下步驟：

1. 從 Steam 找出遊戲的安裝位置。
2. 第一次執行時建立 Python 環境，並安裝 OpenCC。
3. 備份官方簡中到 `backup\`。
4. 轉換成繁中，輸出到 `output\`。
5. 驗證轉換結果。
6. 安裝到遊戲。

驗證沒有通過時，工具會停下來，不會修改遊戲檔案。

想恢復簡中，雙擊 **`還原簡體中文.bat`** 即可；也可以在 Steam 對遊戲執行「驗證遊戲檔案完整性」。

### 找不到遊戲時

如果遊戲不是用 Steam 安裝，或自動偵測失敗，工具會請你貼上遊戲資料夾路徑。
在 Steam 對遊戲按右鍵 →「管理」→「瀏覽本機檔案」，就能看到這個路徑。
也可以在命令列直接指定：

```powershell
powershell -ExecutionPolicy Bypass -File tools\setup.ps1 -GameDir "E:\Steam\steamapps\common\SoW1 Project"
```

## 遊戲更新之後

Steam 更新會把翻譯蓋回簡中。再雙擊一次 `安裝繁體中文.bat` 就好。

如果新版的簡中有變動，工具會把舊備份改名保留，改用新版重新轉換。

## 關於 DLC（Legends）

本工具是在**沒有 DLC** 的環境下開發和測試的。有 DLC 的玩家一樣可以使用，執行時不會出錯：

| DLC 文字的位置 | 工具會怎麼處理 | 結果 |
| --- | --- | --- |
| 已包含在本體的翻譯 CSV 裡 | 一起轉換 | ✅ 全部繁中 |
| 在 `Data\Translations\ZH` 另外新增 CSV | 會處理整個 ZH 資料夾，新檔案自動包含 | ✅ 全部繁中 |
| 放在其他地方，例如封包檔或其他資料夾 | 不處理那些檔案 | ⚠ DLC 部分維持簡中，不會出錯 |
| CSV 格式不同，例如編碼不一樣 | 轉換或驗證失敗並停下來 | ⚠ 中止安裝，遊戲檔案不會被修改 |

- DLC 和本體裝在同一個資料夾，自動偵測遊戲位置不受影響。
- 之後購買或移除 DLC，造成翻譯檔變動時，再執行一次 `安裝繁體中文.bat` 即可。工具會自動改用新版簡中重新轉換。
- 如果你有 DLC，而且 DLC 章節還看得到簡體字，歡迎開 Issue，並附上截圖和 `Data\Translations` 的檔案清單。

## 修正錯字

在遊戲裡看到轉錯的字，把它補進 `tools\glossary.tsv`，再執行一次 `安裝繁體中文.bat`：

- `keep<TAB>簡體詞`：這個詞只換字形，不套用台灣用語。例如「的士」不會被轉成「計程車」。
- `fix<TAB>錯字<TAB>正確字`：轉換後直接替換字串。

## 已知限制

- 語言選單上的「简体中文」等字樣，以及畫在圖片上的文字，不在 CSV 裡，不會被轉換。
- 字形是大陸寫法（NotoSansSC），只有少數字的筆畫細節與台灣標準字形不同。
- 分享時請只分享本工具，不要分享 `backup\`、`output\` 裡的翻譯檔。那些是遊戲官方翻譯的內容。

## 檔案說明

| 路徑 | 說明 |
| --- | --- |
| `安裝繁體中文.bat` / `還原簡體中文.bat` | 一鍵安裝／還原 |
| `tools/setup.ps1` | 一鍵流程：偵測 → 環境 → 備份 → 轉換 → 驗證 → 安裝 |
| `tools/GamePath.ps1` | 從 Steam 自動找出遊戲位置，並判斷目前是簡中或繁中 |
| `tools/convert.py` | 轉換腳本：簡中備份 → `output/ZH` |
| `tools/verify.py` | 驗證列數、英文鍵、控制碼、字型缺字，並提醒疑似殘留的簡體字 |
| `tools/glossary.tsv` | 修正詞彙表 |
| `tools/install.ps1` / `restore.ps1` / `update-backup.ps1` | 個別步驟：安裝／還原／更新備份（皆可加 `-GameDir`） |
| `backup/`、`output/`、`.venv/` | 執行時產生，不納入版控 |
