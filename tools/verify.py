"""逐檔比對原版簡中（backup/ZH-original）與轉換結果（output/ZH）。

檢查項目（任一失敗即回傳非 0）：
  1. 檔案清單一致
  2. CSV 列數相同、第一欄（英文鍵）完全相同、標頭不變
  3. 第二欄的控制碼（\\C[n]、\\!、\\N[n]…）順序與數量一致
  4. 輸出文字的每個字元都在遊戲字型 NotoSansSC 中有字形
另外列出疑似殘留的簡體字（僅提醒，不判定失敗）。
"""
import csv
import io
import re
import sys
from collections import Counter
from pathlib import Path

from fontTools.ttLib import TTFont
from opencc import OpenCC

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "backup" / "ZH-original"
DST = ROOT / "output" / "ZH"
FONT_REL = Path("fonts") / "NotoSansSC-Regular.otf"

CTRL = re.compile(r"\\[A-Za-z]+(?:\[[^\]]*\])?|\\[^A-Za-z]")


def rows(path: Path) -> list[list[str]]:
    return list(csv.reader(io.StringIO(path.read_text(encoding="utf-8-sig"), newline="")))


def main() -> int:
    sys.stdout.reconfigure(encoding="utf-8")
    if len(sys.argv) != 2:
        print("用法：python tools/verify.py \"遊戲安裝資料夾\"（一般請直接用「安裝繁體中文.bat」）")
        return 2
    font = Path(sys.argv[1]) / FONT_REL
    if not font.exists():
        print(f"找不到遊戲字型：{font}")
        return 2
    errors: list[str] = []
    src_files = sorted(p.relative_to(SRC) for p in SRC.rglob("*.csv"))
    dst_files = sorted(p.relative_to(DST) for p in DST.rglob("*.csv"))
    if src_files != dst_files:
        errors.append(f"檔案清單不一致：缺少 {set(src_files) - set(dst_files)}，多出 {set(dst_files) - set(src_files)}")

    cmap = set(TTFont(font, fontNumber=0)["cmap"].getBestCmap())
    s2tw = OpenCC("s2tw")  # 以台灣標準字形判斷殘留簡體字
    missing_glyph: Counter[str] = Counter()
    leftover: Counter[str] = Counter()
    total_rows = 0

    for rel in src_files:
        if rel not in dst_files:
            continue
        a, b = rows(SRC / rel), rows(DST / rel)
        total_rows += len(a)
        if len(a) != len(b):
            errors.append(f"{rel}：列數不同 {len(a)} → {len(b)}")
            continue
        if a and a[0][:1] == ["ENGLISH"] and a[0] != b[0]:
            errors.append(f"{rel}：標頭被改動 {a[0]} → {b[0]}")
        for i, (ra, rb) in enumerate(zip(a, b), 1):
            if len(ra) != len(rb):
                errors.append(f"{rel} 第 {i} 列：欄數不同")
                continue
            if ra and ra[0] != rb[0]:
                errors.append(f"{rel} 第 {i} 列：英文鍵被改動 {ra[0]!r}")
            for ca, cb in zip(ra[1:], rb[1:]):
                if CTRL.findall(ca) != CTRL.findall(cb):
                    errors.append(f"{rel} 第 {i} 列：控制碼不一致 {CTRL.findall(ca)} → {CTRL.findall(cb)}")
                for ch in cb:
                    # \u53ea\u8ffd\u7a76\u8f49\u63db\u5f8c\u624d\u51fa\u73fe\u7684\u7f3a\u5b57\uff1b\u539f\u6a94\u672c\u4f86\u5c31\u6709\u7684\u5b57\u5143\uff08\u5982\u96f6\u5bec\u7a7a\u767d\uff09\u4e0d\u7b97
                    if ord(ch) > 0x7F and ord(ch) not in cmap and ch not in ca:
                        missing_glyph[ch] += 1
                    if "\u4e00" <= ch <= "\u9fff" and s2tw.convert(ch) != ch:
                        leftover[ch] += 1

    if missing_glyph:
        errors.append("字型缺字：" + "".join(f"{c}({n}) " for c, n in missing_glyph.most_common()))

    print(f"檢查 {len(src_files)} 個檔案、{total_rows} 列")
    if leftover:
        print("提醒：疑似殘留簡體字（可能只是異體字，請人工判斷）：")
        print("  " + " ".join(f"{c}→{s2tw.convert(c)}×{n}" for c, n in leftover.most_common(50)))
    if errors:
        print(f"失敗 {len(errors)} 項：")
        for e in errors[:100]:
            print("  - " + e)
        return 1
    print("全部通過")
    return 0


if __name__ == "__main__":
    sys.exit(main())
