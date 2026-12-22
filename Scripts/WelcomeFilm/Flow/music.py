import wave
from math import pi, sin

import numpy as np

D = 13


def score(path):
    R = 44100
    mix = np.zeros((D * R, 2))
    t = np.arange(3 * R) / R
    u = 2 * pi * t

    def play(b, a, g, p=0):
        i = int(b * R)
        out = mix[i : i + len(a)]
        out += a[: len(out), None] * g * np.array([1 - p, 1 + p])

    def key(b, m, g, p=0, l=3):
        w = u * 440 * 2 ** ((m - 69) / 12)
        s = (
            (
                np.sin(w + 0.58 * np.sin(2 * w) * np.exp(-6 * t))
                + 0.17 * np.sin(2.002 * w) * np.exp(-1.9 * t)
            )
            * np.minimum(1, t * 160)
            * np.exp(-l * t)
        )
        play(b, s, g, p)
        play(b + 0.375, s, g * 0.123, -p)

    rng = np.random.default_rng(55)
    noise = rng.normal(size=len(t))
    for n, ch in enumerate(
        [
            [41, 57, 60, 64, 67],
            [45, 55, 60, 64, 71],
            [38, 53, 57, 60, 64],
            [43, 55, 59, 62, 69],
            [41, 57, 60, 64, 67],
            [40, 55, 59, 62, 67],
            [38, 53, 57, 60, 64],
            [43, 55, 59, 62, 69],
            [36, 52, 55, 59, 62],
        ]
    ):
        ts = n * 1.3333333
        for j, m in enumerate(ch):
            key(
                ts + j * 0.026,
                m,
                (0.29 if j == 0 else 0.092) * (1 if n < 6 else 0.74),
                0.12 * (j - 2),
                1.72 if n < 8 else 1.36,
            )
        if n < 6:
            play(
                ts,
                np.sin(2 * pi * (52 * t + 2.2 * (1 - np.exp(-71 * t))))
                * np.exp(-15 * t),
                0.39,
            )
            play(ts + 0.666, (noise + 0.6 * np.sin(u * 226)) * np.exp(-32 * t), 0.087)
            play(ts + 0.355, np.diff(noise, prepend=0) * np.exp(-70 * t), 0.03, 0.4)
    for j, (ts, m) in enumerate(
        [
            (0, 72),
            (0.21, 76),
            (0.39, 79),
            (0.63, 81),
            (1.34, 79),
            (1.66, 76),
            (2.27, 69),
            (2.48, 72),
            (2.66, 76),
            (2.81, 79),
            (3, 81),
            (3.34, 84),
            (4, 83),
            (4.67, 79),
            (5.34, 76),
            (5.67, 72),
            (6, 69),
            (6.34, 67),
            (6.67, 71),
            (7.33, 74),
            (8, 81),
            (8.34, 84),
            (8.67, 79),
            (9.33, 76),
            (9.67, 74),
            (10, 71),
            (10.67, 67),
            (11.34, 64),
            (11.73, 60),
        ]
    ):
        key(
            ts,
            m,
            0.15 if ts < 8 else 0.12 - (ts - 8) * 0.013,
            0.29 * sin(j * 3),
            3.9 if ts < 8 else 2.5,
        )
    for ts in (2.64, 5.33, 7.98):
        air = np.convolve(noise, np.ones(31) / 31, mode="same") * np.exp(
            -(((t - 0.49) / 0.234) ** 2)
        )
        play(ts - 0.5, air, 0.25)
    mix[-39000:] *= np.linspace(1, 0, 39000)[:, None]
    with wave.open(path, "wb") as out:
        out.setparams((2, 2, R, 0, "NONE", ""))
        out.writeframes((np.tanh(mix * 1.55) * 26700).astype("<i2").tobytes())
