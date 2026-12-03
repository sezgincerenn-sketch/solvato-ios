# Reels için basit piyano sesi üretir (toplamalı sentez: harmonikler + sönümlenme + tuş vuruşu). Uygulama sesi değil;
# yalnız Reels kurgusunda kesmelere eşlik eder. Kullanım: python3 piyano.py <çıktı.wav> <süre sn> "<sn>:<nota,nota>" ...
# Nota adları: C4 D4 E4 F4 G4 A4 B4 C5 (Do4 = C4). Sona "@0.4" eklenirse o vuruş daha yumuşak çalar ("4.2:E5@0.4").
import sys, wave
import numpy as np

SR = 48000
NAMES = {"C": -9, "D": -7, "E": -5, "F": -4, "G": -2, "A": 0, "B": 2}

def freq(n):
    return 440.0 * 2 ** ((NAMES[n[0]] + 12 * (int(n[1:]) - 4)) / 12)

def tone(f, dur, vel=1.0):
    t = np.arange(int(SR * dur)) / SR
    out = np.zeros_like(t)
    for h in range(1, 9):
        fh = f * h * (1 + 0.0004 * h * h)  # tel sertliği: hafif uyumsuzluk
        out += (1 / h**1.4) * np.exp(-t * (1.2 + 0.7 * h)) * np.sin(2 * np.pi * fh * t)
    att = np.minimum(1, t / 0.004)
    hammer = np.random.default_rng(1).normal(0, 1, len(t)) * np.exp(-t * 90) * 0.08
    return (out * att + hammer) * vel

def main():
    path, total = sys.argv[1], float(sys.argv[2])
    mix = np.zeros(int(SR * total))
    for ev in sys.argv[3:]:
        at, notes = ev.split(":")
        notes, _, vel = notes.partition("@")
        start = int(float(at) * SR)
        ns = notes.split(",")
        for n in ns:
            s = tone(freq(n), total - float(at), float(vel or 1) / len(ns) ** 0.5)
            mix[start : start + len(s)] += s[: len(mix) - start]
    fade = int(SR * 0.4)
    mix[-fade:] *= np.linspace(1, 0, fade)
    mix *= 0.89 / np.max(np.abs(mix))
    pcm = (mix * 32767).astype(np.int16)
    with wave.open(path, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes())

if __name__ == "__main__":
    main()
