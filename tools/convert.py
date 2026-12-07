"""把 Symphony of War 的簡中翻譯 CSV 轉成台灣正體。

來源永遠是 backup/ZH-original（原版簡中），輸出到 output/ZH，可重複執行。
做法：整份文字用 OpenCC s2twp 轉換（英文欄與 ASCII 控制碼不受影響，CSV 結構逐位元組保留），
再套用 tools/glossary.tsv 修正誤轉。
"""
import sys
from pathlib import Path

from opencc import OpenCC

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "backup" / "ZH-original"
DST = ROOT / "output" / "ZH"
GLOSSARY = ROOT / "tools" / "glossary.tsv"


PUA_BASE = 0xE000  # 用 Unicode 私用區字元當保護用的佔位符，OpenCC 不會動它


class Converter:
    def __init__(self) -> None:
        self.tw = OpenCC("s2twp")
        s2t = OpenCC("s2t")
        keeps: list[str] = []
        fixes: list[tuple[str, str]] = []
        for no, line in enumerate(GLOSSARY.read_text(encoding="utf-8").splitlines(), 1):
            if not line.strip() or line.startswith("#"):
                continue
            cols = line.split("\t")
            if cols[0] == "keep" and len(cols) >= 2:
                keeps.append(cols[1])
            elif cols[0] == "fix" and len(cols) >= 3:
                fixes.append((cols[1], cols[2]))
            else:
                raise SystemExit(f"glossary.tsv 第 {no} 行格式錯誤：{line!r}")
        # 長的先處理，避免短詞先吃掉長詞的一部分
        keeps.sort(key=len, reverse=True)
        self.keeps = [(w, chr(PUA_BASE + i), s2t.convert(w)) for i, w in enumerate(keeps)]
        self.fixes = sorted(fixes, key=lambda p: len(p[0]), reverse=True)

    def convert(self, text: str) -> str:
        for word, mark, _ in self.keeps:
            text = text.replace(word, mark)
        out = self.tw.convert(text)
        for _, mark, trad in self.keeps:
            out = out.replace(mark, trad)
        for wrong, right in self.fixes:
            out = out.replace(wrong, right)
        return out


def main() -> None:
    sys.stdout.reconfigure(encoding="utf-8")
    conv = Converter()
    files = sorted(SRC.rglob("*.csv"))
    if not files:
        raise SystemExit(f"找不到來源檔案：{SRC}")
    for src in files:
        dst = DST / src.relative_to(SRC)
        dst.parent.mkdir(parents=True, exist_ok=True)
        raw = src.read_bytes()
        has_bom = raw.startswith(b"\xef\xbb\xbf")
        text = raw.decode("utf-8-sig")
        if any(PUA_BASE <= ord(ch) < PUA_BASE + len(conv.keeps) for ch in text):
            raise SystemExit(f"{src} 含有私用區字元，無法安全使用保護佔位符")
        out = conv.convert(text)
        dst.write_bytes((b"\xef\xbb\xbf" if has_bom else b"") + out.encode("utf-8"))
    print(f"已轉換 {len(files)} 個檔案 → {DST}")


if __name__ == "__main__":
    main()
