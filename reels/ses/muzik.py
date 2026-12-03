# "Pazartesiden pazartesiye" müziği: 120 BPM, neşeli pop altyapı (davul, bas, piyano vuruşları) ve sahne olaylarına
# küçük sesler. Her sahne 2 ölçü (4 sn); sahnenin ilk vuruşunda o günün gam notası (Do → Do) parlak çalar.
# Kullanım: python3 muzik.py <çıktı.wav>. Zamanlar src/Hafta.jsx ile aynı (giriş 2 ölçü, 8 gün, kapanış 2 ölçü).
import sys
from calgi import Karisim, kick, clap, hat, bas, piyano, ding, pop

BPM = 120
B = 60 / BPM  # vuruş (sn)
OLCU = 4 * B
TOPLAM = 20 * OLCU
K = Karisim(TOPLAM)
ekle = K.ekle

# Akorlar: sahne başına 2 ölçü, I–V / vi–IV dönüşümlü
AKOR = {"C": ["C4", "E4", "G4"], "G": ["B3", "D4", "G4"], "Am": ["A3", "C4", "E4"], "F": ["A3", "C4", "F4"]}
KOK = {"C": "C2", "G": "G1", "Am": "A1", "F": "F1"}
OKTAV = {"C": "C3", "G": "G2", "Am": "A2", "F": "F2"}
ilerleme = []
for olcu in range(20):
    ilerleme.append(["C", "G", "Am", "F"][olcu % 4])

for olcu in range(19):
    a = ilerleme[olcu]
    t0 = olcu * OLCU
    davul = olcu >= 1
    for v in range(4):
        t = t0 + v * B
        if davul and v in (0, 2) or olcu >= 2 and v in (1, 3):
            ekle(t, kick(), 0.9 if v in (0, 2) else 0.55)
        if olcu >= 2 and v in (1, 3):
            ekle(t, clap(), 0.8)
        ekle(t, hat(), 0.6)
        ekle(t + B / 2, hat(acik=olcu >= 2 and v == 3), 1.0)
        # Piyano: ara vuruşlarda (ve'lerde) kısa akor, neşeli "zıp"
        ekle(t + B / 2, piyano(AKOR[a], 0.28), 0.55)
        # Bas: kök–oktav sekizlikler
        if olcu >= 2:
            ekle(t, bas(KOK[a]), 0.5)
            ekle(t + B / 2, bas(OKTAV[a], 0.18), 0.35)
    if olcu < 2:
        ekle(t0, piyano(AKOR[a], 1.2), 0.6)

# Gün notaları: her sahnenin ilk vuruşunda gamın bir notası (Do → üst Do)
GAM = ["C5", "D5", "E5", "F5", "G5", "A5", "B5", "C6"]
for k, n in enumerate(GAM):
    ekle(4 + 4 * k, ding(n, 0.45))

# Sahne olayları (kare / 30 = sn, sahne başı 4 + 4k)
s = lambda k, kare: 4 + 4 * k + kare / 30
for i, kare in enumerate([4, 19, 34]):  # Pazartesi: haplar
    ekle(s(0, kare), pop(["G5", "A5", "C6"][i]))
for i in range(7):  # kod yazılırken
    ekle(s(0, 68 + 3 * i), pop("E6", 0.18))
ekle(s(1, 4), pop("G5", 0.3))  # Salı: nota düşer
for i in range(3):
    ekle(s(1, 20 + 15 * i), pop(["E5", "G5", "A5"][i], 0.25))
ekle(s(1, 66), ding("G5", 0.55))  # doğru: Sol
ekle(s(1, 66) + 0.12, ding("D6", 0.4))
for i in range(4):  # Çarşamba: dokunuş halkası (vuruş 4–7)
    ekle(s(2, 60 + 15 * i), pop("C6", 0.25))
ekle(s(3, 4), ding("C5", 0.55))  # Perşembe: Do, sonra soru notası Mi, sonra cevap
ekle(s(3, 34), ding("E5", 0.55))
ekle(s(3, 75), ding("E5", 0.4))
ekle(s(3, 75) + 0.1, ding("B5", 0.35))
ekle(s(4, 60), pop("A5", 0.35))  # Cuma: kod
for i in range(6):  # Cumartesi: seri sayar
    ekle(s(5, 15 * i), pop(["C5", "D5", "E5", "F5", "G5", "A5"][i], 0.3))
ekle(s(5, 82), ding("C6", 0.45))  # +20 XP
ekle(s(5, 92), piyano(["C5", "E5", "G5", "C6"], 0.8, 0.9))  # ünvan
ekle(s(6, 78), pop("C6", 0.4))  # Pazar: ok fırlar
# Kapanış: son akor ve çan
ekle(18 * OLCU, piyano(["C3", "G3", "C4", "E4", "G4", "C5"], 2.5, 1.1))
ekle(18 * OLCU, kick(), 0.9)
ekle(18 * OLCU + B, ding("C6", 0.4))
for v in range(4):
    ekle(18 * OLCU + v * B + B / 2, hat(), 0.8)
    ekle(18 * OLCU + v * B, bas("C2"), 0.45)

K.yaz(sys.argv[1])
