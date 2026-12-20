# "Birlikte deneyelim #1" Reels'inin müziği: sakin altyapı (100 BPM), açılışta simgeye dokunma sesi, kapanışta akor.
# Uygulamanın kendi sesleri (tuş, doğru, yanlış, kutlama) ayrı izde: public/ekran/tur-1-ses.wav, kayıttan hızı
# değiştirilmeden alınıp hızlandırılmış görüntüdeki yerlerine kondu. Zamanlar src/Ekran.jsx ile aynı (30 kare/sn).
# Kullanım: python3 ekran.py <çıktı.wav>
import sys
from calgi import Karisim, kick, hat, bas, piyano, ding, pop

FPS = 30
ACILIS, TUR, KAPANIS, DOKUN = 50, 874, 110, 22
TOPLAM = (ACILIS + TUR + KAPANIS) / FPS
K = Karisim(TOPLAM)
ekle = K.ekle
B = 0.6
AKOR = [["C4", "E4", "G4"], ["A3", "C4", "E4"], ["F3", "A3", "C4"], ["G3", "B3", "D4"]]
KOK = ["C2", "A1", "F1", "G1"]
v = 0
while v * B < TOPLAM - 1.5:
    t = v * B
    a = (v // 4) % 4
    if v % 4 == 0:
        ekle(t, kick(), 0.35)
    ekle(t + B / 2, hat(), 0.28)
    if v % 2 == 0:
        ekle(t, piyano(AKOR[a], 1.1), 0.16)
        ekle(t, bas(KOK[a], 0.5), 0.2)
    v += 1

ekle(DOKUN / FPS, pop("C6", 0.4))
ekle((DOKUN + 8) / FPS, ding("G5", 0.2))
t0 = (ACILIS + TUR) / FPS
ekle(t0, piyano(["C3", "G3", "C4", "E4", "G4", "C5"], 2.5, 0.8))
ekle(t0 + 24 / 30, ding("E6", 0.3))

K.yaz(sys.argv[1])
