# Android tanıtım videosunun müziği (src/AndroidTanitim.jsx): 75 BPM, bir ölçü 3,2 sn (96 kare); sakin, sıcak piyano ve
# hafif davul. Sahne süreleri, ekran olaylarının notaları (SESLER) ve ritim dokunuşları jsx'ten okunur. Ritmi Tut
# sahnesinde müzik susar: yalnız klik ve dokunuşlar duyulur. Kullanım: python3 android.py <çıktı.wav>
import re
import sys
import json
from calgi import Karisim, kick, clap, hat, bas, piyano, ding, pop

jsx = open("src/AndroidTanitim.jsx").read()
SAHNE = [(a, float(n)) for a, n in re.findall(r'^  \["(\w+)", ([\d.]+),', jsx, re.M)]
RITIM = json.loads(re.search(r"RITIM_VURUS = (\[[^\]]*\])", jsx)[1])
SESLER = json.loads(re.search(r"SESLER = (\[\[.*\]\])", jsx)[1])
B = 0.8
TOPLAM = sum(n for _, n in SAHNE) * 4 * B
K = Karisim(TOPLAM)
e = K.ekle
ARPEJ = {"C": ["C4", "G4", "E4", "G4"], "Am": ["A3", "E4", "C4", "E4"], "F": ["F3", "C4", "A3", "C4"], "G": ["G3", "D4", "B3", "D4"]}
KOK = {"C": "C2", "Am": "A1", "F": "F1", "G": "G1"}
BASI = {}
t0, o = 0.0, 0
for ad, n in SAHNE:
    BASI[ad] = t0
    for v in range(int(round(n * 4))):
        t = t0 + v * B
        a = ["C", "Am", "F", "G"][(o // 4) % 4]
        o += 1
        if ad == "ritim":
            if v < 7:
                e(t, pop("C6" if v in (2,) else "G5", 0.4))
            continue
        for k, x in enumerate(ARPEJ[a]):
            e(t + k * B / 4, piyano([x], 0.5), 0.42 if k else 0.55)
        e(t, bas(KOK[a], 0.5), 0.42)
        e(t, kick() if v % 2 == 0 else clap(), 0.5 if v % 2 == 0 else 0.22)
        e(t + B / 2, hat(), 0.55)
    if t0 > 0 and ad != "ritim":
        e(t0, ding("G5", 0.14))
    t0 += n * 4 * B
for ad, f, x in SESLER:
    e(BASI[ad] + f / 30, ding(x, 0.42))
for k, x in enumerate(["C5", "E5", "G5"]):
    e(0.05 + k * 0.12, ding(x, 0.25))
    e(BASI["kapanis"] + k * 0.12, ding(x, 0.25))
for k, x in enumerate(["E4", "G4", "B4", "D5", "F5"]):
    e(BASI["ezber"] + (k + 1) * B, ding(x, 0.5))
for f in RITIM:
    e(BASI["ritim"] + f / 30, clap(), 0.9)
    e(BASI["ritim"] + f / 30, kick(), 0.7)
e(BASI["ritim"] + 156 / 30, ding("C6", 0.35))
e(BASI["ritim"] + 156 / 30 + 0.12, ding("E6", 0.3))
K.yaz(sys.argv[1], sonus=1.6)
