# "Pazartesiden pazartesiye" müziği: 120 BPM, neşeli pop altyapı (davul, bas, piyano vuruşları) ve sahne olaylarına
# küçük sesler. Her sahne 2 ölçü (4 sn); sahnenin ilk vuruşunda o günün gam notası (Do → Do) parlak çalar.
# Kullanım: python3 muzik.py <çıktı.wav>. Zamanlar src/Hafta.jsx ile aynı (giriş 2 ölçü, 8 gün, kapanış 2 ölçü).
import sys, wave
import numpy as np
from piyano import SR, tone, freq

BPM = 120
B = 60 / BPM  # vuruş (sn)
OLCU = 4 * B
TOPLAM = 20 * OLCU
rng = np.random.default_rng(7)
mix = np.zeros(int(SR * (TOPLAM + 1)))


def ekle(t, sig, vol=1.0):
    i = int(t * SR)
    n = min(len(sig), len(mix) - i)
    if n > 0:
        mix[i : i + n] += sig[:n] * vol


def zarf(n, atak, sonum):
    t = np.arange(n) / SR
    return np.minimum(1, t / atak) * np.exp(-t / sonum)


def kick():
    t = np.arange(int(SR * 0.35)) / SR
    f = 50 + 110 * np.exp(-t * 28)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 9)


def gurultu(n):
    return rng.normal(0, 1, n)


def yuksek(x):
    return np.diff(np.diff(x, prepend=0), prepend=0)


def clap():
    n = int(SR * 0.25)
    s = np.zeros(n)
    for k, d in enumerate([0, 0.011, 0.022]):
        i = int(d * SR)
        m = n - i
        s[i:] += yuksek(gurultu(m)) * zarf(m, 0.001, 0.012 if k < 2 else 0.07)
    return s * 0.5


def hat(acik=False):
    n = int(SR * (0.18 if acik else 0.05))
    return yuksek(yuksek(gurultu(n))) * zarf(n, 0.0005, 0.05 if acik else 0.012) * 0.12


def bas(nota, sure=0.22):
    t = np.arange(int(SR * sure)) / SR
    f = freq(nota)
    s = np.sin(2 * np.pi * f * t) + 0.45 * np.sin(2 * np.pi * 2 * f * t) + 0.2 * np.sin(2 * np.pi * 3 * f * t)
    return s * zarf(len(t), 0.004, 0.12)


def piyano(notalar, sure=0.3, vol=1.0):
    s = None
    for n in notalar:
        x = tone(freq(n), sure, 1 / len(notalar) ** 0.5)
        s = x if s is None else s + x
    return s * zarf(len(s), 0.002, sure / 2.5) * vol


def ding(nota, vol=0.6):
    # Parlak çan: temel + oktav, uzun sönüm
    t = np.arange(int(SR * 0.9)) / SR
    f = freq(nota)
    s = np.sin(2 * np.pi * f * t) + 0.5 * np.sin(2 * np.pi * 2 * f * t) + 0.2 * np.sin(2 * np.pi * 3.01 * f * t)
    return s * zarf(len(t), 0.002, 0.25) * vol


def pop(nota, vol=0.35):
    # Kabarcık: kısa, yukarı kayan ton (haplar belirirken)
    t = np.arange(int(SR * 0.12)) / SR
    f = freq(nota) * (1 + 0.6 * t / 0.12)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * zarf(len(t), 0.001, 0.04) * vol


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

out = mix[: int(SR * TOPLAM)]
f = int(SR * 1.2)
out[-f:] *= np.linspace(1, 0, f)
out = np.tanh(out / np.max(np.abs(out)) * 1.4) / np.tanh(1.4) * 0.9
with wave.open(sys.argv[1], "wb") as w:
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(SR)
    w.writeframes((out * 32767).astype(np.int16).tobytes())
print("yazıldı:", sys.argv[1], f"{TOPLAM:.1f} sn")
