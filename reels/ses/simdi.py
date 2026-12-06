# "Şimdi App Store'da" Reels'inin müziği: 120 BPM, neşeli pop altyapı. Zamanlar src/Simdi.jsx ile aynı: "cebinde"
# sahnesi 4 sn (başlık 6. ve 15. karede), "neler var" sahnesi 6 sn (altı özellik 20. kareden itibaren her vuruşta bir
# kabarcık), kapanış 4 sn (konfeti 16. karede). Kullanım: python3 simdi.py <çıktı.wav>
import sys
import numpy as np
from calgi import Karisim, kick, clap, hat, bas, piyano, ding, pop

B = 0.5
S1, S2, S3 = 8 * B, 12 * B, 8 * B
TOPLAM = S1 + S2 + S3
K = Karisim(TOPLAM)
ekle = K.ekle
rng = np.random.default_rng(5)

AKOR = {"C": ["C4", "E4", "G4"], "G": ["B3", "D4", "G4"], "Am": ["A3", "C4", "E4"], "F": ["A3", "C4", "F4"]}
KOK = {"C": "C2", "G": "G1", "Am": "A1", "F": "F1"}
OKTAV = {"C": "C3", "G": "G2", "Am": "A2", "F": "F2"}

for v in range(int((S1 + S2) / B)):
    t = v * B
    a = ["C", "G", "Am", "F"][(v // 4) % 4]
    tam = v >= 4
    if v % 2 == 0 or tam:
        ekle(t, kick(), 0.9 if v % 2 == 0 else 0.55)
    if tam and v % 2 == 1:
        ekle(t, clap(), 0.8)
    ekle(t, hat(), 0.6)
    ekle(t + B / 2, hat(acik=tam and v % 4 == 3), 1.0)
    ekle(t + B / 2, piyano(AKOR[a], 0.28), 0.55)
    if tam:
        ekle(t, bas(KOK[a]), 0.5)
        ekle(t + B / 2, bas(OKTAV[a], 0.18), 0.35)

# Cebinde: başlık iki parça, telefon çıkar
ekle(0, ding("G5", 0.35))
ekle(6 / 30, pop("C6", 0.3))
ekle(15 / 30, ding("C6", 0.5))
ekle(15 / 30 + 0.1, ding("E6", 0.3))
ekle(22 / 30, pop("G5", 0.3))
# Neler var: başlık çanı, altı özellik yükselen kabarcıklarla
ekle(S1, ding("E5", 0.5))
ekle(S1 + 4 / 30, pop("G5", 0.25))
for i, n in enumerate(["C6", "D6", "E6", "G6", "A6", "C7"]):
    ekle(S1 + (20 + 15 * i) / 30, pop(n, 0.3))
# Kapanış: büyük akor, konfeti kabarcıkları, çanlar
t0 = S1 + S2
ekle(t0, piyano(["C3", "G3", "C4", "E4", "G4", "C5"], 2.5, 1.1))
ekle(t0, kick(), 0.9)
ekle(t0 + 16 / 30, ding("C6", 0.5))
ekle(t0 + 16 / 30 + 0.12, ding("G6", 0.3))
notalar = ["C6", "D6", "E6", "G6", "A6", "G5", "E5", "D6", "C6", "A5"]
for k in range(18):
    ekle(t0 + 16 / 30 + k * 0.035 + rng.uniform(0, 0.015), pop(notalar[k % 10], 0.22 * (1 - k / 29)))
for v in range(8):
    ekle(t0 + v * B + B / 2, hat(), 0.8)
    if v < 6:
        ekle(t0 + v * B, bas("C2"), 0.45)
    if v in (2, 4):
        ekle(t0 + v * B, kick(), 0.7)
ekle(t0 + 4 * B, piyano(["E4", "G4", "C5", "E5"], 1.6, 0.8))

K.yaz(sys.argv[1])
