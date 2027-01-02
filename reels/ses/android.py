# Android tanıtım videosunun müziği (src/AndroidTanitim.jsx): 96 BPM, 18 ölçü = 45 sn; bir ölçü 2,5 sn. Açılış 1 ölçü,
# 7 özellik × 2 ölçü, kapanış 3 ölçü. Ekranla eşleşen sesler: soru sahnesinde porteki Si, cevapta yine Si, "Tek cümleyle
# ezberle"de Mi Sol Si Re Fa. Kullanım: python3 android.py <çıktı.wav>
import sys
import numpy as np
from calgi import Karisim, kick, clap, hat, bas, piyano, ding, pop

B = 60 / 96
OLCU = 4 * B
K = Karisim(18 * OLCU)
e = K.ekle
AKOR = {"C": ["C4", "E4", "G4"], "G": ["B3", "D4", "G4"], "Am": ["A3", "C4", "E4"], "F": ["A3", "C4", "F4"]}
KOK = {"C": "C2", "G": "G1", "Am": "A1", "F": "F1"}
SIRA = ["C"] + ["C", "G", "Am", "F"] * 3 + ["C", "G"]  # 15 ölçü; kapanış C'ye çözülür

for o, a in enumerate(SIRA):
    t0 = o * OLCU
    tam = o >= 1
    soru = o in (1, 2)  # soru sahnesi sade: izleyen düşünsün
    for v in range(4):
        t = t0 + v * B
        if v % 2 == 0:
            e(t, kick(), 0.8 if not soru else 0.45)
        elif tam and not soru:
            e(t, clap(), 0.55)
        e(t, hat(), 0.5)
        e(t + B / 2, hat(acik=tam and v == 3), 0.8)
        e(t + B / 2, piyano(AKOR[a], 0.32), 0.5)
        if tam:
            e(t, bas(KOK[a]), 0.45)
# açılış
e(0, piyano(["C4", "E4", "G4", "C5"], 1.4, 0.9))
for k, n in enumerate(["C6", "E6", "G6"]):
    e(0.1 + k * 0.1, ding(n, 0.3))
# sahne başları: yükselen çan
for i, n in enumerate([None, None, "E5", None, "G5", "A5", "C6"]):
    t = OLCU + i * 2 * OLCU
    if n:
        e(t, ding(n, 0.4))
    e(t + 4 / 30, pop("G5", 0.2))
# soru: Si; cevap: yine Si
e(OLCU + 0.5, ding("B5", 0.7))
e(3 * OLCU + 0.35, ding("B5", 0.7))
# Misafir Sola Silgiyi Reçele Fırlattı
for k, n in enumerate(["E4", "G4", "B4", "D5", "F5"]):
    e(7 * OLCU + k * B, ding(n, 0.55))
# kapanış: iki ölçü hafif devam, son ölçü çözülme
t0 = 15 * OLCU
e(t0, piyano(["C3", "G3", "C4", "E4", "G4", "C5"], 2.4, 1.0))
e(t0, kick(), 0.8)
for k, n in enumerate(["C6", "E6", "G6"]):
    e(t0 + 0.4 + k * 0.12, ding(n, 0.35))
for o, a in ((0, "C"), (1, "F")):
    for v in range(4):
        t = t0 + o * OLCU + v * B
        e(t, bas(KOK[a]), 0.4)
        e(t + B / 2, piyano(AKOR[a], 0.3), 0.45)
        e(t + B / 2, hat(), 0.6)
e(t0 + 2 * OLCU, piyano(["C3", "G3", "E4", "G4", "C5"], 2.4, 1.0))
e(t0 + 2 * OLCU, ding("C6", 0.4))
K.yaz(sys.argv[1])
