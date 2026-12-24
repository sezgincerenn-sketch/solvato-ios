# "Kaç tane bildin? #3 Akor" Reels'inin sesi: açılış ve kapanışta sakin altyapı; sorularda altyapı susar. Her soruda
# tuşlar yanınca akor birlikte, sonra nota nota (arpej); geri sayımda perdesiz tik; cevapta akor yeniden.
# Zamanlar src/BildinAkor.jsx ile aynı (30 kare/sn). Kullanım: python3 bildin-akor.py <çıktı.wav>
import sys
import numpy as np
from calgi import Karisim, kick, hat, bas, piyano, ding, zarf
from piyano import tone, freq

FPS = 30
GIRIS, SORU, KAPANIS = 75, 180, 105
AKOR, ARPEJ, SAY, CEVAP = 8, 30, 48, 138
# BildinAkor.jsx AKOR_SORULAR sırasıyla; "Eb4" bemol: Mi4'ten yarım ses aşağı
SORULAR = [["C4", "E4", "G4"], ["F4", "A4", "C5"], ["D4", "F4", "A4"], ["E4", "G4", "B4"], ["C4", "Eb4", "G4"]]
TOPLAM = (GIRIS + len(SORULAR) * SORU + KAPANIS) / FPS
K = Karisim(TOPLAM)
ekle = K.ekle
B = 0.5


def hz(n):
    return freq(n.replace("b", "")) * 2 ** (-1 / 12) if "b" in n else freq(n)


def calgi(notalar, sure, vol=1.0):
    s = sum(tone(hz(n), sure, 1 / len(notalar) ** 0.5) for n in notalar)
    return s * zarf(len(s), 0.002, sure / 2.5) * vol


def altyapi(t0, t1):
    akor = [["C4", "E4", "G4"], ["A3", "C4", "E4"], ["F3", "A3", "C4"], ["G3", "B3", "D4"]]
    kok = ["C2", "A1", "F1", "G1"]
    v = 0
    while t0 + v * B < t1 - 0.05:
        t = t0 + v * B
        a = (v // 4) % 4
        if v % 4 == 0:
            ekle(t, kick(), 0.45)
        ekle(t + B / 2, hat(), 0.4)
        if v % 2 == 0:
            ekle(t, piyano(akor[a], 0.9), 0.2)
            ekle(t, bas(kok[a], 0.4), 0.22)
        v += 1


altyapi(0, GIRIS / FPS - 0.3)
for k, n in enumerate(["C5", "E5", "G5"]):
    ekle(k * 0.5 + 2 / 30, ding(n, 0.3))

for i, a in enumerate(SORULAR):
    t0 = (GIRIS + i * SORU) / FPS
    ekle(t0 + AKOR / FPS, calgi(a, 1.6), 0.9)
    for k, n in enumerate(a):
        ekle(t0 + ARPEJ / FPS + k * 0.18, calgi([n], 1.0), 0.75)
    for s in range(3):
        ekle(t0 + (SAY + s * 30) / FPS, hat(), 0.5)
    ekle(t0 + CEVAP / FPS, calgi(a, 1.4), 0.9)

t0 = (GIRIS + len(SORULAR) * SORU) / FPS
altyapi(t0 + 1.0, TOPLAM)
ekle(t0, piyano(["C3", "G3", "C4", "E4", "G4", "C5"], 2.5, 0.9))
ekle(t0 + 10 / 30, ding("E6", 0.35))
ekle(t0 + 44 / 30, ding("G6", 0.3))

K.yaz(sys.argv[1])
