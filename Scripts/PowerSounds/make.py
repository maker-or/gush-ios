"""Makes the two loops under Continue's hold (`PowerSound` in PowerHold.swift), and the day bar's note
(`EggSounds` in EasterEggs.swift). Run: python3 Scripts/PowerSounds/make.py

Both are in E, like the sparkle that ends the bolt's hit, and share the same root, so they cross-fade
as one sound. Each is 2 s long and every part repeats exactly in that time, so the loops have no seam.
"""
import wave
from pathlib import Path
import numpy as np

RATE, SECONDS = 44100, 2.0
N = int(RATE * SECONDS)
t = np.arange(N) / RATE
rng = np.random.default_rng(5)
OUT = Path(__file__).resolve().parents[2] / "Gush/Talk/TickFlow/Sounds"
ROOT = 165.0  # E3; every pitch here is a multiple of 0.5 Hz, so it fits the loop


def tone(hz, harmonics, soft):
    """A round, slightly buzzy tone: each harmonic quieter than the last."""
    return sum(np.sin(2 * np.pi * hz * k * t + k * k * 0.7) / k**soft for k in range(1, harmonics + 1))


def air(low, high):
    """Noise between two pitches that loops, because it's built from whole cycles."""
    f = np.fft.rfftfreq(N, 1 / RATE)
    shape = np.exp(-((np.log2(np.maximum(f, 1)) - np.log2((low * high) ** 0.5)) / (np.log2(high / low) / 2)) ** 2)
    x = np.fft.irfft(shape * np.exp(2j * np.pi * rng.random(f.size)), N)
    return x / np.abs(x).max()


def crackle(count):
    """Little electric snaps, wrapped round the loop's end."""
    x = np.zeros(N)
    for at in rng.integers(0, N, count):
        n = int(RATE * rng.uniform(0.002, 0.007))
        snap = rng.standard_normal(n) * np.exp(-np.linspace(0, 6, n)) * rng.uniform(0.3, 1)
        x[(at + np.arange(n)) % N] += snap
    return x / np.abs(x).max()


def save(name, x, rms):
    x = np.tanh(x / np.sqrt((x**2).mean()) * rms * 1.1)
    with wave.open(str(OUT / f"{name}.wav"), "wb") as w:
        w.setnchannels(1), w.setsampwidth(2), w.setframerate(RATE)
        w.writeframes((np.clip(x, -1, 1) * 32767).astype("<i2").tobytes())


# building: one tone and its slightly sharp twin, with air and a few snaps. The app winds it up an octave.
build = tone(ROOT, 9, 1.25) + 0.5 * tone(ROOT + 0.5, 6, 1.4) + 0.5 * air(500, 2400) + 0.5 * crackle(26)
save("sfx_power_build", build, 0.2)

# held: the same root opens into a chord that throbs four times a second, brighter and more alive
throb = 0.72 + 0.28 * np.sin(2 * np.pi * 4 * t - np.pi / 2)
chord = 0.7 * tone(ROOT, 7, 1.3) + 0.55 * tone(ROOT * 1.5, 5, 1.5) + 0.5 * tone(ROOT * 2, 5, 1.5) + 0.32 * tone(ROOT * 2.5, 4, 1.7)
shimmer = 0.16 * (np.sin(2 * np.pi * ROOT * 8 * t) + np.sin(2 * np.pi * (ROOT * 8 + 3) * t))
hold = (chord + shimmer) * throb + 0.35 * air(1500, 6000) * throb + 0.9 * crackle(80)
save("sfx_power_hold", hold, 0.2)

# the day bar's note: a little thumb piano on E, played at other speeds for the rest of the chord
at = np.arange(int(RATE * 1.1)) / RATE
note = sum(level * np.sin(2 * np.pi * ROOT * 2 * ratio * at) * np.exp(-at * fall)
           for ratio, level, fall in [(1, 1, 4.5), (2, 0.35, 7), (5.4, 0.22, 18), (8.9, 0.08, 30)])
save("sfx_note", note * np.minimum(1, at / 0.002) * np.minimum(1, (at[-1] - at) / 0.05), 0.13)
