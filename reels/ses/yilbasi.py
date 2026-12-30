# "Bu hangi yılbaşı şarkısı?" Reels'inin sesi: sessiz okumada yalnız tik, sonra Jingle Bells nakaratının ilk dört ölçüsü
# (piyano, altta sade eşlik), cevapta çan, "yalnız ritmini dinle" sahnesinde ilk iki ölçü perdesiz vuruşla, kapanış akoru.
# Zamanlar src/Yilbasi.jsx ile aynı (30 kare/sn, vuruş 15 kare). Kullanım: python3 yilbasi.py <çıktı.wav>
import sys
import numpy as np
from piyano import SR
from calgi import Karisim, hat, piyano, ding, zarf, gurultu

FPS = 30
B = 15 / FPS
OKU, CAL, CEVAP, NEDEN, KAPANIS = 105, 240, 90, 150, 90
MELODI = [("E", 0, 1), ("E", 1, 1), ("E", 2, 2), ("E", 4, 1), ("E", 5, 1), ("E", 6, 2), ("E", 8, 1), ("G", 9, 1), ("C", 10, 1.5), ("D", 11.5, 0.5), ("E", 12, 4)]
K = Karisim((OKU + CAL + CEVAP + NEDEN + KAPANIS) / FPS)
ekle = K.ekle


def vurus(sure):
    # Perdesiz tahta sesi: kısa ve uzun nota ayrılsın diye uzun olan hışırtıyla nota boyunca sürer
    n = int(SR * sure)
    t = np.arange(n) / SR
    tok = np.sin(2 * np.pi * 820 * t) * np.exp(-t * 45) + 0.5 * np.sin(2 * np.pi * 1240 * t) * np.exp(-t * 60)
    return tok + 0.16 * gurultu(n) * zarf(n, 0.004, sure * 0.8) * np.minimum(1, (sure - t) / 0.05)


for s in range(3):
    ekle(s, hat(), 0.7)

t0 = OKU / FPS
for ad, v, d in MELODI:
    ekle(t0 + v * B, piyano([ad + "5"], d * B * 1.6 + 0.2), 0.8)
    ekle(t0 + v * B, piyano([ad + "4"], d * B * 1.6 + 0.2), 0.35)
for v in range(0, 16, 2):
    ekle(t0 + v * B, piyano(["C3", "G3"], 0.9), 0.3)

t0 += CAL / FPS
for k, n in enumerate(["C6", "E6", "G6"]):
    ekle(t0 + k * 0.1, ding(n, 0.3))

t0 += CEVAP / FPS
for ad, v, d in MELODI[:6]:
    ekle(t0 + (v + 2) * B, vurus(d * B * 0.92), 0.7)

t0 += NEDEN / FPS
ekle(t0, piyano(["C3", "G3", "C4", "E4", "G4", "C5"], 2.8, 0.9))
ekle(t0 + 0.33, ding("E6", 0.35))
ekle(t0 + 0.8, ding("G6", 0.3))
K.yaz(sys.argv[1])
