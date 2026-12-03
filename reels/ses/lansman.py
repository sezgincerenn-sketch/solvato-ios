# "App Store'dayız!" lansman Reels'inin müziği: 120 BPM, coşkulu pop altyapı; konfeti patlamalarında kabarcık yağmuru
# ve çanlar. Zamanlar src/Lansman.jsx ile aynı: açılış 2 sn (konfeti 0,5 sn'de), 6 özellik × 3 sn (her birinin başında
# yükselen bir çan notası), kapanış 4 sn (konfeti 16. karede). Kullanım: python3 lansman.py <çıktı.wav>
import sys
import numpy as np
from calgi import Karisim, kick, clap, hat, bas, piyano, ding, pop

BPM = 120
B = 60 / BPM
OLCU = 4 * B
ACILIS, OZELLIK, KAPANIS = 4 * B, 6 * B, 8 * B
TOPLAM = ACILIS + 6 * OZELLIK + KAPANIS  # 24 sn
KAPANIS_BASI = ACILIS + 6 * OZELLIK
K = Karisim(TOPLAM)
ekle = K.ekle
rng = np.random.default_rng(11)


def konfeti(t, n=14, vol=0.22):
    # Konfeti: yarım saniyeye yayılmış, pentatonik kabarcıklar (yukarıdan aşağı)
    notalar = ["C6", "D6", "E6", "G6", "A6", "G5", "E5", "D6", "C6", "A5"]
    for k in range(n):
        ekle(t + k * 0.035 + rng.uniform(0, 0.015), pop(notalar[k % len(notalar)], vol * (1 - k / (n * 1.6))))


AKOR = {"C": ["C4", "E4", "G4"], "G": ["B3", "D4", "G4"], "Am": ["A3", "C4", "E4"], "F": ["A3", "C4", "F4"]}
KOK = {"C": "C2", "G": "G1", "Am": "A1", "F": "F1"}
OKTAV = {"C": "C3", "G": "G2", "Am": "A2", "F": "F2"}

# Altyapı: açılış ölçüsünde davul yalnız kick ve hat; özelliklerde tam davul, bas, ara vuruşta piyano
vurus_sayisi = int(KAPANIS_BASI / B)
for v in range(vurus_sayisi):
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

# Açılış: logo (0), "App Store'" (kare 6), konfeti ve "dayız!" (kare 15), telefonlar çıkar (kare 24, 30)
ekle(0, ding("G5", 0.4))
ekle(6 / 30, pop("C6", 0.3))
ekle(15 / 30, piyano(["C4", "E4", "G4", "C5"], 1.2, 1.0))
ekle(15 / 30, ding("C6", 0.5))
ekle(15 / 30 + 0.1, ding("E6", 0.35))
konfeti(15 / 30)
ekle(24 / 30, pop("G5", 0.3))
ekle(30 / 30, pop("C6", 0.3))

# Özellikler: sahne başında yükselen çan (Do Re Mi Sol La Do), telefon çıkarken kabarcık
for i, n in enumerate(["C5", "D5", "E5", "G5", "A5", "C6"]):
    t0 = ACILIS + i * OZELLIK
    ekle(t0, ding(n, 0.5))
    ekle(t0 + 4 / 30, pop("G5", 0.22))

# Kapanış: büyük akor, Solfie zıplar, konfeti (kare 16), son çanlar
t0 = KAPANIS_BASI
ekle(t0, piyano(["C3", "G3", "C4", "E4", "G4", "C5"], 2.5, 1.1))
ekle(t0, kick(), 0.9)
ekle(t0 + 16 / 30, ding("C6", 0.5))
ekle(t0 + 16 / 30 + 0.12, ding("G6", 0.3))
konfeti(t0 + 16 / 30, 18)
for v in range(8):
    ekle(t0 + v * B + B / 2, hat(), 0.8)
    if v < 6:
        ekle(t0 + v * B, bas("C2"), 0.45)
    if v in (2, 4):
        ekle(t0 + v * B, kick(), 0.7)
ekle(t0 + 4 * B, piyano(["E4", "G4", "C5", "E5"], 1.6, 0.8))

K.yaz(sys.argv[1])
