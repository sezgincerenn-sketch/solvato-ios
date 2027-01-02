# Android tanıtım videosunun müziği (src/AndroidTanitim.jsx): 150 BPM, bir ölçü 1,6 sn (48 kare); hızlı, zıplayan pop.
# Ölçüler src/AndroidTanitim.jsx'teki SAHNELER'den okunur (ad, ölçü sayısı), iki dosya hep aynı kalır. Ritmi Tut
# sahnesinde davul susar: yalnız klik ve ekrandaki dokunuşların alkışı duyulur. Kullanım: python3 android.py <çıktı.wav>
import re
import sys
import json
import numpy as np
from calgi import Karisim, kick, clap, hat, bas, piyano, ding, pop, gurultu, yuksek, SR

jsx = open("src/AndroidTanitim.jsx").read()
SAHNE = [(a, float(n)) for a, n in re.findall(r'^  \["(\w+)", ([\d.]+),', jsx, re.M)]
RITIM = json.loads(re.search(r"RITIM_VURUS = (\[[^\]]*\])", jsx)[1])  # sahne içi kare: dokunuşlar
TUR = json.loads(re.search(r"TUR_DOGRU = (\[[^\]]*\])", jsx)[1])  # sahne içi kare: doğru cevaplar
B = 0.4
OLCU = 4 * B
TOPLAM = sum(n for _, n in SAHNE) * OLCU
K = Karisim(TOPLAM)
e = K.ekle
AKOR = {"C": ["E4", "G4", "C5"], "G": ["D4", "G4", "B4"], "Am": ["E4", "A4", "C5"], "F": ["F4", "A4", "C5"]}
KOK = {"C": "C2", "G": "G1", "Am": "A1", "F": "F1"}
OKTAV = {"C": "C3", "G": "G2", "Am": "A2", "F": "F2"}
EZGI = {"C": "G5 - E5 G5 - C6 - G5", "G": "D5 - G5 B5 - A5 - G5", "Am": "E5 - A5 C6 - B5 - A5", "F": "F5 - A5 C6 - A5 G5 F5"}


def gecis(t, sure=0.35):
    # Sahne geçişinde kısa rüzgâr
    n = int(SR * sure)
    e(t - sure * 0.7, yuksek(gurultu(n)) * np.sin(np.linspace(0, np.pi, n)) ** 2, 0.10)


t0 = 0.0
o = 0
for ad, n in SAHNE:
    if t0 > 0:
        gecis(t0)
        e(t0, hat(True), 1.6)
    for v in range(int(round(n * 4))):
        t = t0 + v * B
        a = ["C", "G", "Am", "F"][(o // 4) % 4]
        o += 1
        if ad == "ritim":
            continue
        sade = ad == "acilis" and v < 4
        e(t, kick(), 0.85 if v % 2 == 0 else 0.5)
        if v % 2 == 1:
            e(t, clap(), 0.7)
        e(t + B / 2, hat(acik=v % 4 == 3), 1.0)
        e(t + B / 4, hat(), 0.35)
        e(t + 3 * B / 4, hat(), 0.35)
        if not sade:
            e(t, bas(KOK[a], 0.16), 0.5)
            e(t + B / 2, bas(OKTAV[a], 0.14), 0.42)
            e(t + B / 2, piyano(AKOR[a], 0.2), 0.5)
            s = EZGI[a].split()[(v % 4) * 2 : (v % 4) * 2 + 2]
            for k, x in enumerate(s):
                if x != "-" and ad not in ("ezber", "tur"):
                    e(t + k * B / 2, ding(x, 0.16))
    if ad == "acilis":
        for k, x in enumerate(["C5", "E5", "G5"]):
            e(k * B, piyano([x], 0.5), 0.9)
        e(3 * B, piyano(["C4", "E4", "G4", "C5", "E5"], 1.4), 1.1)
        for k, x in enumerate(["C6", "E6", "G6", "C7"]):
            e(3 * B + k * 0.06, ding(x, 0.3))
        for k in range(12):
            e(3 * B + 0.05 + k * 0.04, pop(["C6", "D6", "E6", "G6", "A6"][k % 5], 0.16))
    if ad == "tur":
        for k, f in enumerate(TUR):
            for j, x in enumerate([["C6", "E6"], ["D6", "G6"], ["E6", "C7"]][k % 3]):
                e(t0 + f / 30 + j * 0.07, ding(x, 0.5))
    if ad == "ezber":
        for k, x in enumerate(["E5", "G5", "B5", "D6", "F6"]):
            e(t0 + k * B, ding(x, 0.5))
            e(t0 + k * B, pop("G5", 0.2))
    if ad == "ritim":
        for v in range(int(round(n * 2))):
            e(t0 + v * 2 * B, pop("C6" if v % 4 == 0 else "G5", 0.45))
        for f in RITIM:
            e(t0 + f / 30, clap(), 1.5)
            e(t0 + f / 30, kick(), 0.9)
    if ad == "kapanis":
        for k, x in enumerate(["C6", "E6", "G6"]):
            e(t0 + k * 0.08, ding(x, 0.35))
    t0 += n * OLCU
e(TOPLAM - OLCU, piyano(["C3", "G3", "E4", "G4", "C5"], 1.5), 1.0)
K.yaz(sys.argv[1], sonus=0.6)
