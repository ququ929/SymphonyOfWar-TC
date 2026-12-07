# Symphony of War 繁體中文化

把《Symphony of War: The Nephilim Saga》（Steam AppID 1488200）的官方簡體中文翻譯，轉換成繁體中文（台灣用語）。

遊戲是 RPG Maker VX Ace（mkxp），翻譯放在外部 CSV：`Data\Translations\ZH\YAML\*.csv`。
本工具只轉換這些 CSV，不修改遊戲程式和字型；內建的 `NotoSansSC` 已涵蓋繁體字。

## 使用方式

第一次使用先建立 Python 環境：

```powershell
python -m venv .venv
```

```powershell
.venv\Scripts\python.exe -m pip install -r requirements.txt
```

轉換、驗證、安裝：

```powershell
.venv\Scripts\python.exe tools\convert.py
```

```powershell
.venv\Scripts\python.exe tools\verify.py
```

```powershell
powershell -ExecutionPolicy Bypass -File tools\install.ps1
```

進入遊戲後，把語言選成中文，就會顯示繁體。

還原成官方簡中：

```powershell
powershell -ExecutionPolicy Bypass -File tools\restore.ps1
```

## 遊戲更新之後

Steam 更新可能會蓋回簡中，或新增翻譯內容。依序執行：

1. 如果遊戲裡目前是繁中，先在 Steam 對遊戲執行「驗證遊戲檔案完整性」，還原成官方檔案。
2. `tools\update-backup.ps1`：把新的官方簡中存成 `backup\ZH-original`。
3. 重跑 `convert.py`、`verify.py`、`install.ps1`。

`install.ps1` 會先檢查遊戲裡的翻譯檔是否與備份一致；如果不一致，就會停下來，不會用舊翻譯覆蓋新內容。

## 修正錯字

在遊戲裡看到轉錯的字，就把它補進 `tools\glossary.tsv`，然後重跑轉換：

- `keep<TAB>簡體詞`：這個詞只換字形，不套用台灣用語。例如「的士」不會被轉成「計程車」。
- `fix<TAB>錯字<TAB>正確字`：轉換後直接替換字串。

## 已知限制

- 語言選單上的「简体中文」等字樣，以及畫在圖片上的文字，不在 CSV 裡，不會被轉換。
- 字形是大陸寫法（NotoSansSC），只有少數字的筆畫細節與台灣標準字形不同。

## 檔案說明

| 路徑 | 說明 |
| --- | --- |
| `tools/convert.py` | 轉換腳本：原版備份 → `output/ZH` |
| `tools/verify.py` | 驗證列數、英文鍵、控制碼、字型缺字，並提醒疑似殘留的簡體字 |
| `tools/glossary.tsv` | 修正詞彙表 |
| `tools/install.ps1` / `restore.ps1` / `update-backup.ps1` | 安裝／還原／更新備份 |
| `backup/`、`output/` | 遊戲翻譯檔（不納入版控） |
