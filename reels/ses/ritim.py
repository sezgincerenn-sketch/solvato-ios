# "Ritimle oku" Reels #1 (Van, Tatvan) sesi: 100 BPM metronom (vuruş 0,6 sn = 18 kare), her hecede kısa piyano notası
# (Van = Do5, Tat-van = Mi5). Sahne zamanları src/Ritim.jsx ile aynı: açılış 75 kare; Van ve Tatvan 6'şar vuruş (2 hazırlık
# + 4), ölçü 10 vuruş (2 hazırlık + 2 × 4), kapanış 120 kare. Kullanım: python3 ritim.py <çıktı.wav>
import sys
from calgi import Karisim, piyano, ding, pop

FPS, V = 30, 18
GIRIS, KAPANIS = 75, 120
SAHNELER = [  # (vuruş sayısı, heceler: (vuruş, nota)) — çalma hazırlıktan 2 vuruş sonra başlar
    (6, [(b, "C5") for b in range(4)]),
    (6, [(b + h, "E5") for b in range(4) for h in (0, 0.5)]),
    (10, [(t + 4 * k, n) for k in range(2) for t, n in [(0, "C5"), (1, "E5"), (1.5, "E5"), (2, "C5"), (3, "E5"), (3.5, "E5")]]),
]
TOPLAM = (GIRIS + sum(v for v, _ in SAHNELER) * V + KAPANIS) / FPS
K = Karisim(TOPLAM)

K.ekle(0, piyano(["C4", "E4", "G4", "C5"], 1.6, 0.8), 0.5)
K.ekle(4 / 30, ding("G5", 0.3))
bas = GIRIS
for vurus, heceler in SAHNELER:
    for b in range(vurus):
        t = (bas + b * V) / FPS
        K.ekle(t, pop("C6" if (b - 2) % 4 == 0 or b < 2 else "G5", 0.22 if b < 2 else 0.16))
    for b, n in heceler:
        K.ekle((bas + (2 + b) * V) / FPS, piyano([n], 0.28, 0.9), 0.8)
    bas += vurus * V
t0 = bas / FPS
K.ekle(t0, piyano(["C3", "G3", "C4", "E4", "G4", "C5"], 2.5, 0.9))
K.ekle(t0 + 10 / 30, ding("E6", 0.35))
K.ekle(t0 + 44 / 30, ding("G6", 0.3))
K.yaz(sys.argv[1])
