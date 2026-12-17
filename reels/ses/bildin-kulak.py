# "Kaç tane bildin? #2 Kulak" Reels'inin sesi: açılış ve kapanışta sakin altyapı; sorularda altyapı susar ki kulak
# karışmasın. Her soruda önce Do4, sonra hedef nota (piyano); geri sayımda perdesiz tik; cevapta Do ve hedef yeniden.
# Zamanlar src/BildinKulak.jsx ile aynı (30 kare/sn). Kullanım: python3 bildin-kulak.py <çıktı.wav>
import sys
from calgi import Karisim, kick, hat, bas, piyano, ding

FPS = 30
GIRIS, SORU, KAPANIS = 75, 180, 105
DO, HEDEF, SAY, CEVAP = 6, 30, 48, 138
NOTA = {"Do": "C4", "Re": "D4", "Mi": "E4", "Fa": "F4", "Sol": "G4", "La": "A4", "Si": "B4"}
SORULAR = ["Sol", "Mi", "Do", "La", "Si"]  # BildinKulak.jsx KULAK_SORULAR sırasıyla
TOPLAM = (GIRIS + len(SORULAR) * SORU + KAPANIS) / FPS
K = Karisim(TOPLAM)
ekle = K.ekle
B = 0.5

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

for i, h in enumerate(SORULAR):
    t0 = (GIRIS + i * SORU) / FPS
    ekle(t0 + DO / FPS, piyano(["C4"], 1.3), 0.9)
    ekle(t0 + HEDEF / FPS, piyano([NOTA[h]], 1.6), 0.9)
    for s in range(3):
        ekle(t0 + (SAY + s * 30) / FPS, hat(), 0.5)
    ekle(t0 + CEVAP / FPS, piyano(["C4"], 0.6), 0.6)
    ekle(t0 + (CEVAP + 12) / FPS, piyano([NOTA[h]], 1.2), 0.9)

t0 = (GIRIS + len(SORULAR) * SORU) / FPS
altyapi(t0 + 1.0, TOPLAM)
ekle(t0, piyano(["C3", "G3", "C4", "E4", "G4", "C5"], 2.5, 0.9))
ekle(t0 + 10 / 30, ding("E6", 0.35))
ekle(t0 + 44 / 30, ding("G6", 0.3))

K.yaz(sys.argv[1])
