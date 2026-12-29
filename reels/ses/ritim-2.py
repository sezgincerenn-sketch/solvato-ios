# "Ritimle oku #2" (Ankara, Karaman, Gelibolu) sesi: 100 BPM metronom (vuruş 18 kare), her hecede kısa piyano notası
# (Van Do5, Tatvan Mi5, Ankara Sol4, Karaman La4, Gelibolu Re5). Zamanlar src/Ritim2.jsx ile aynı: açılış yok, tahmin 90
# (soru ve 3-2-1 tıkları), Ankara ve Karaman 6'şar vuruş, cevap 120 (iki ritim bir kez daha), Gelibolu 6, karışık 10, kapanış 90.
# Kullanım: python3 ritim-2.py <çıktı.wav>
import sys
from calgi import Karisim, piyano, ding, pop

FPS, V = 30, 18
GIRIS, TAHMIN, CEVAP, KAPANIS = 0, 90, 120, 90
KALIP = {"d": [0], "s": [0, 0.5], "a": [0, 0.5, 0.75], "k": [0, 0.25, 0.5], "g": [0, 0.25, 0.5, 0.75]}
NOTA = {"d": "C5", "s": "E5", "a": "G4", "k": "A4", "g": "D5"}
SAHNELER = [  # ölçüler, tekrar; None = cevap kartı
    ([["a", "a"]], 2),
    ([["k", "k"]], 2),
    None,
    ([["g", "g"]], 2),
    ([["a", "k", "g", "d"], ["s", "a", "k", "d"]], 1),
]

def heceler(olculer, tekrar):
    out, b0 = [], 0
    for o in olculer * tekrar:
        for b, t in enumerate(o):
            out += [(b0 + b + x, NOTA[t]) for x in KALIP[t]]
        b0 += len(o)
    return out, b0

toplam_kare = GIRIS + TAHMIN + KAPANIS + sum(CEVAP if s is None else (2 + heceler(*s)[1]) * V for s in SAHNELER)
K = Karisim(toplam_kare / FPS)
K.ekle(0, piyano(["C4", "E4", "G4", "C5"], 1.6, 0.8), 0.5)
K.ekle(4 / 30, ding("G5", 0.3))
for i in range(3):
    K.ekle((GIRIS + i * 30) / FPS, pop("G5" if i < 2 else "C6", 0.25))
bas = GIRIS + TAHMIN
for s in SAHNELER:
    if s is None:
        K.ekle(bas / FPS, ding("E6", 0.35))
        for an, t in ((18, "a"), (48, "k")):
            for x in KALIP[t]:
                K.ekle((bas + an + x * V) / FPS, piyano([NOTA[t]], 0.28, 0.9), 0.8)
        bas += CEVAP
        continue
    hs, n = heceler(*s)
    for b in range(2 + n):
        K.ekle((bas + b * V) / FPS, pop("C6" if b < 2 or (b - 2) % 4 == 0 else "G5", 0.22 if b < 2 else 0.16))
    for b, nota in hs:
        K.ekle((bas + (2 + b) * V) / FPS, piyano([nota], 0.24, 0.9), 0.8)
    bas += (2 + n) * V
t0 = bas / FPS
K.ekle(t0, piyano(["C3", "G3", "C4", "E4", "G4", "C5"], 2.5, 0.9))
K.ekle(t0 + 10 / 30, ding("E6", 0.35))
K.ekle(t0 + 44 / 30, ding("G6", 0.3))
K.yaz(sys.argv[1])
