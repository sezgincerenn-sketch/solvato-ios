# Reels müziklerinin ortak çalgıları (davul, bas, piyano, çan, kabarcık) ve karıştırıcı. muzik.py (Hafta) ve
# lansman.py (App Store lansmanı) kullanır. Sesler tek kanallı, SR örnekleme hızında numpy dizileri.
import wave
import numpy as np
from piyano import SR, tone, freq

rng = np.random.default_rng(7)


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


class Karisim:
    """Toplam süre boyunca boş iz; ekle(t sn, ses, ses düzeyi) ile üst üste koyar, yaz() ile sıkıştırıp WAV yazar."""

    def __init__(self, sure):
        self.sure = sure
        self.mix = np.zeros(int(SR * (sure + 3)))

    def ekle(self, t, sig, vol=1.0):
        i = int(t * SR)
        n = min(len(sig), len(self.mix) - i)
        if n > 0:
            self.mix[i : i + n] += sig[:n] * vol

    def yaz(self, yol, sonus=1.2):
        out = self.mix[: int(SR * self.sure)].copy()
        f = int(SR * sonus)
        out[-f:] *= np.linspace(1, 0, f)
        out = np.tanh(out / np.max(np.abs(out)) * 1.4) / np.tanh(1.4) * 0.9
        with wave.open(yol, "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes((out * 32767).astype(np.int16).tobytes())
        print("yazıldı:", yol, f"{self.sure:.1f} sn")
