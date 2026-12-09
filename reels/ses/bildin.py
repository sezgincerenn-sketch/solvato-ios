# "Kaç tane bildin?" Reels'inin müziği: 120 BPM sakin altyapı; her soruda nota düşerken kabarcık, geri sayımda üç tik,
# cevapta notanın kendi sesi (piyano) ve çan. Zamanlar src/Bildin.jsx ile aynı (açılış 2 sn, soru 4,5 sn: 0,3 sn düşüş +
# 3 sn sayım, kapanış 3,5 sn). Kullanım: python3 bildin.py <çıktı.wav>
import sys
import numpy as np
from calgi import Karisim, kick, hat, bas, piyano, ding, pop

B = 0.5
GIRIS, SORU, KAPANIS = 2.0, 4.5, 3.5
CEVAP = ["G4", "A4", "C4", "F3", "A5"]  # Bildin.jsx SORULAR sırasıyla
TOPLAM = GIRIS + len(CEVAP) * SORU + KAPANIS
K = Karisim(TOPLAM)
ekle = K.ekle

AKOR = [["C4", "E4", "G4"], ["A3", "C4", "E4"], ["F3", "A3", "C4"], ["G3", "B3", "D4"]]
KOK = ["C2", "A1", "F1", "G1"]
for v in range(int(TOPLAM / B)):
    t = v * B
    a = (v // 4) % 4
    if v % 4 == 0:
        ekle(t, kick(), 0.45)
    ekle(t + B / 2, hat(), 0.45)
    if v % 2 == 0:
        ekle(t, piyano(AKOR[a], 0.9), 0.22)
        ekle(t, bas(KOK[a], 0.4), 0.25)

# Açılış: üç satır üç çan
for k, n in enumerate(["C5", "E5", "G5"]):
    ekle(k * 0.5 + 2 / 30, ding(n, 0.35))

for i, n in enumerate(CEVAP):
    t0 = GIRIS + i * SORU
    ekle(t0, pop("C6", 0.35))
    for s in range(3):
        ekle(t0 + 0.3 + s, pop("G5" if s < 2 else "C6", 0.28))
    ekle(t0 + 3.3, piyano([n], 1.4, 1.3))
    ekle(t0 + 3.3, ding("C6", 0.3))

t0 = GIRIS + len(CEVAP) * SORU
ekle(t0, piyano(["C3", "G3", "C4", "E4", "G4", "C5"], 2.5, 0.9))
ekle(t0 + 10 / 30, ding("E6", 0.35))
ekle(t0 + 44 / 30, ding("G6", 0.3))

K.yaz(sys.argv[1])
