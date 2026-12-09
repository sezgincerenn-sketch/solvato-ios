#!/usr/bin/env python3
# Performans tablosu (0.8, docs/ozellikler/erisilebilirlik-ipad.md §4): PerformanceTests'in xcodebuild çıktısındaki
# "measured [ad, birim] average: değer … values: [...]" satırlarını okur, ölçümü sınırla karşılaştırır, `ekranlar` dalındaki
# performans.md'ye en üste bir satır ekler (eski satırlar korunur). Sınır aşıldıysa ikinci çıktı dosyasına not yazar,
# iş sonunda kırmızı olur (.github/workflows/native-ekranlar.yml).
# Ölçüm, denemelerin ortancasıdır (ortadaki değer; Ceren, 9 Aralık): bulut simülatörü beş denemeden birinde
# takılıp 30 sn'yi aşabiliyor, ortalama bu tek denemeyle sınırı geçiyordu. Değerler yoksa ortalama kullanılır.
#   python3 scripts/native-performans.py <xcodebuild günlüğü> <eski performans.md|-> <yeni performans.md> <aşım dosyası> <commit>
import datetime
import re
import sys
from pathlib import Path

# (test adı, ölçü adında geçen, tablo başlığı, birim dönüştürme, birim yazısı, sınır)
METRICS = [
    # Simülatör sınırı 8 sn (Ceren, 9 Aralık; 27 Kasım'da 4 sn): bulut Mac'in hızı günden güne değişiyor, aynı uygulama
    # 3–7 sn ölçülüyor. 8 sn yalnız büyük bir yavaşlamayı (açılışın iki katına çıkması) yakalar.
    ("testSogukAcilis", "AppLaunch", "Soğuk açılış", lambda v, u: v, "sn", 8.0),
    ("testSekmeGecisi", "sekme", "Sekme geçişi", lambda v, u: v, "sn", 0.3),
    ("testBellekTur", "Memory Peak Physical", "Bellek (tur, tepe)", lambda v, u: v / 1024 if "kB" in u else v, "MB", 150),
    # Kaydırmada takılan kare oranı simülatörde gelmiyor (27 Kasım); cihazda elle bakılır
]
LINE = re.compile(
    r"Test Case '-\[\S+ (\w+)\]' measured \[([^,\]]+), ([^\]]+)\] average: ([0-9.]+)(?:.*?values: \[([^\]]*)\])?"
)


def median(average: str, values: str) -> float:
    """Denemelerin ortancası; değer listesi okunamazsa ortalama"""
    try:
        xs = sorted(float(x) for x in values.split(","))
    except ValueError:
        xs = []
    if not xs:
        return float(average)
    mid = len(xs) // 2
    return xs[mid] if len(xs) % 2 else (xs[mid - 1] + xs[mid]) / 2


def fmt(v: float, unit: str) -> str:
    s = f"{v:.2f}".rstrip("0").rstrip(".") if unit != "MB" else f"{v:.0f}"
    s = s.replace(".", ",")
    return f"%{s}" if unit == "%" else f"{s} {unit}"


def main() -> int:
    log, old, new, flag, commit = sys.argv[1:6]
    text = Path(log).read_text(encoding="utf-8", errors="replace") if Path(log).exists() else ""
    found: dict[str, tuple[float, str]] = {}
    for test, label, unit, average, values in LINE.findall(text):
        value = median(average, values)
        for t, key, title, conv, u, limit in METRICS:
            if t == test and key.lower() in label.lower():
                found[title] = (conv(value, unit), u)
    rows_old = []
    if old != "-" and Path(old).exists():
        rows_old = [l for l in Path(old).read_text(encoding="utf-8").splitlines() if l.startswith("| 20")]
        # Sütun sayısı değiştiyse eski satırlar başlığa göre kısaltılır
        rows_old = ["|".join(l.split("|")[: len(METRICS) + 3]) + "|" for l in rows_old]
    over = []
    cells = []
    for t, key, title, conv, u, limit in METRICS:
        if title in found:
            v, _ = found[title]
            bad = v > limit
            if bad:
                over.append(f"{title}: {fmt(v, u)} > {fmt(limit, u)}")
            cells.append(("🔴 " if bad else "") + fmt(v, u))
        else:
            cells.append("—")
    head = "| Tarih | Commit | " + " | ".join(m[2] for m in METRICS) + " |"
    limits = "| Sınır | | " + " | ".join(fmt(m[5], m[4]) for m in METRICS) + " |"
    sep = "|" + " --- |" * (len(METRICS) + 2)
    rows = rows_old
    if found:
        date = datetime.datetime.now(datetime.timezone(datetime.timedelta(hours=3))).strftime("%Y-%m-%d %H:%M")
        rows = [f"| {date} | {commit[:7]} | " + " | ".join(cells) + " |"] + rows_old
    doc = [
        "# Native performans ölçümleri",
        "",
        "GitHub Actions her `ios-native` gönderiminde iPhone simülatöründe ölçer (SolvatoUITests/PerformanceTests).",
        "En yeni ölçüm en üstte; değer denemelerin ortancası (9 Aralık'tan önce ortalama). 🔴 sınırı aşan değer (iş kırmızı",
        "olur). Sınırlar: docs/ozellikler/erisilebilirlik-ipad.md.",
        "Uygulama boyutu TestFlight koşusunun özetinde; kaydırma takılması ve Ritmi Tut dokunuş gecikmesi cihazda elle ölçülür.",
        "",
        head,
        sep,
        limits,
        *rows[:200],
        "",
    ]
    Path(new).write_text("\n".join(doc), encoding="utf-8")
    print("\n".join(doc[6:12]))
    if not found:
        print("Performans ölçümü bulunamadı (testler koşmamış olabilir)")
    if over:
        Path(flag).write_text("\n".join(over) + "\n", encoding="utf-8")
        print("SINIR AŞILDI:\n" + "\n".join(over))
    return 0


if __name__ == "__main__":
    sys.exit(main())
