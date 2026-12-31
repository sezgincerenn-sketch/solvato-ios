# "Bu hangi yılbaşı şarkısı?" Reels'inin sesi (v2): geri sayımda çan vuruşu, sonra Jingle Bells nakaratının ilk dört ölçüsü
# ve cevapla birlikte son dört ölçüsü
# (piyano + çan) her vuruşta kızak çanıyla, üçüncü ölçüden sonra davul ve basla; cevapta parıltı, ritim sahnesinde ilk iki
# ölçü yalnız perdesiz vuruşla, kapanışta akor ve havai fişek. Zamanlar src/Yilbasi.jsx ile aynı (30 kare/sn, vuruş 12
# kare). Kullanım: python3 yilbasi.py <çıktı.wav>
import sys
import numpy as np
from piyano import SR
from calgi import Karisim, kick, clap, bas, piyano, ding, zarf, gurultu, yuksek

FPS = 30
B = 12 / FPS
OKU, CAL, CEVAP, NEDEN, KAPANIS = 90, 192, 192, 135, 90
MELODI = [("E", 0, 1), ("E", 1, 1), ("E", 2, 2), ("E", 4, 1), ("E", 5, 1), ("E", 6, 2), ("E", 8, 1), ("G", 9, 1), ("C", 10, 1.5), ("D", 11.5, 0.5), ("E", 12, 4),
          ("F", 16, 1), ("F", 17, 1), ("F", 18, 1.5), ("F", 19.5, 0.5), ("F", 20, 1), ("E", 21, 1), ("E", 22, 1), ("E", 23, 0.5), ("E", 23.5, 0.5),
          ("G", 24, 1), ("G", 25, 1), ("F", 26, 1), ("D", 27, 1), ("C", 28, 4)]
K = Karisim((OKU + CAL + CEVAP + NEDEN + KAPANIS) / FPS)
ekle = K.ekle


def kizak():
    # Kızak çanı: birbirine uyumsuz çok sayıda tiz ton, art arda iki sallanış
    n = int(SR * 0.22)
    t = np.arange(n) / SR
    s = sum(np.sin(2 * np.pi * f * t + i) for i, f in enumerate([4210, 4830, 5370, 6120, 6890, 7640])) / 6
    z = np.exp(-t * 26) + 0.6 * (t > 0.06) * np.exp(-np.maximum(0, t - 0.06) * 26)
    return s * z + 0.15 * yuksek(gurultu(n)) * z * 0.3


def vurus(sure):
    # Perdesiz: tahta tıkırtısı; uzun nota kızak çanı titremesiyle nota boyunca sürer
    n = int(SR * sure)
    t = np.arange(n) / SR
    tok = np.sin(2 * np.pi * 820 * t) * np.exp(-t * 45) + 0.5 * np.sin(2 * np.pi * 1240 * t) * np.exp(-t * 60)
    tit = sum(np.sin(2 * np.pi * f * t + i) for i, f in enumerate([4210, 5370, 6890])) / 3
    return tok + 0.28 * tit * (0.6 + 0.4 * np.sin(2 * np.pi * 15 * t)) * np.minimum(1, (sure - t) / 0.06)


def fisek():
    # Havai fişek: boğuk patlama ve ardından çıtırtı
    n = int(SR * 1.1)
    t = np.arange(n) / SR
    g = np.convolve(gurultu(n), np.ones(60) / 60, "same") * 5
    cit = yuksek(gurultu(n)) * (np.random.default_rng(3).random(n) > 0.997) * 0.8
    return g * np.exp(-t * 9) + cit * zarf(n, 0.15, 0.35)


for s in range(3):
    ekle(s, ding("C6", 0.3))
    ekle(s, kizak(), 0.35)

t0 = OKU / FPS
for ad, v, d in MELODI:
    ekle(t0 + v * B, piyano([ad + "5"], d * B * 1.6 + 0.2), 0.8)
    ekle(t0 + v * B, piyano([ad + "4"], d * B * 1.6 + 0.2), 0.35)
    ekle(t0 + v * B, ding(ad + "6", 0.13))
# Eşlik: Do, (soru) Do; devamında Fa, Do, Sol, Do akorları
AKOR = [("C2", "G2", ["C3", "G3"])] * 4 + [("F2", "C2", ["F3", "A3"]), ("C2", "G2", ["C3", "G3"]), ("G2", "D2", ["G3", "B3"]), ("C2", "G2", ["C3", "E3", "G3"])]
for v in range(32):
    t = t0 + v * B
    ekle(t, kizak(), 0.32 if v % 2 else 0.22)
    if v % 2 == 0:
        ekle(t, bas(AKOR[v // 4][0 if v % 4 == 0 else 1], 0.35), 0.22)
        ekle(t, piyano(AKOR[v // 4][2], 0.7), 0.2)
    if 8 <= v <= 28:
        ekle(t, clap() if v % 2 else kick(), 0.25 if v % 2 else 0.5)

t0 += CAL / FPS
for k, n in enumerate(["C6", "E6", "G6", "C7"]):
    ekle(t0 + (28 - 16) * B + k * 0.07, ding(n, 0.3))  # son nota Do ile parıltı

t0 += CEVAP / FPS
for ad, v, d in MELODI[:6]:
    ekle(t0 + (v + 2) * B, vurus(d * B * 0.88), 0.75)

t0 += NEDEN / FPS
ekle(t0, piyano(["C3", "G3", "C4", "E4", "G4", "C5"], 2.8, 0.9))
ekle(t0 + 0.4, ding("E6", 0.35))
ekle(t0 + 0.8, ding("G6", 0.3))
for an, vol in [(0, 0.45), (12, 0.25), (24, 0.3), (36, 0.25), (52, 0.4)]:
    ekle(t0 + an / FPS, fisek(), vol)
for v in range(7):
    ekle(t0 + v * B, kizak(), 0.2)
K.yaz(sys.argv[1])
