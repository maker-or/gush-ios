"""One set of sixteen pen paths, resampled by arc length and animated on the same clock."""

import os
import subprocess
import sys
from math import cos, pi, sin
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.interpolate import PchipInterpolator

os.chdir(Path(__file__).parent)
out = Path("../../../build/Bloom/Flow")
out.mkdir(exist_ok=True, parents=True)
W, H = 852, 1846
N = 57
u = np.linspace(0, 1, N)


def ease(t):
    t = np.clip(t, 0, 1)
    return t * t * (3 - 2 * t)


def mix(a, b, t):
    return a + (b - a) * t


def color(s):
    return np.array(list(bytes.fromhex(s))) / 255


def palette(s):
    return np.array([color(x) for x in s.split()])


# A single continuous pen line for each character. Crossbars are retraced.
pens = {
    "H": [(0, 1), (0, 0), (0, 0.51), (1, 0.46), (1, 0), (1, 1)],
    "W": [(0, 0), (0.17, 1), (0.51, 0.45), (0.77, 1), (1, 0)],
    "I": [(0.5, 0), (0.5, 1)],
    "Y": [(0, 0), (0.49, 0.51), (1, 0), (0.49, 0.51), (0.47, 1)],
    "F": [(0.07, 1), (0, 0), (1, 0), (0, 0), (0.03, 0.49), (0.84, 0.45)],
    "E": [(1, 0.01), (0, 0), (0, 0.49), (0.86, 0.48), (0, 0.49), (0, 1), (1, 0.98)],
    "L": [(0, 0), (0.02, 1), (1, 0.98)],
    "A": [
        (0, 1),
        (0.42, 0.02),
        (0.50, 0),
        (0.58, 0.02),
        (1, 1),
        (0.89, 0.73),
        (0.11, 0.73),
    ],
    "T": [(0, 0), (1, 0), (0.49, 0), (0.5, 1)],
    "M": [(0, 1), (0.065, 0), (0.52, 0.57), (0.96, 0), (1, 1)],
    "N": [(0, 1), (0, 0), (1, 1), (1, 0)],
    "/": [(0, 0.15), (1, 0.85)],
}


def bez(a, b, c, d):
    v = np.linspace(0, 1, 40)[:, None]
    return (
        (1 - v) ** 3 * a + 3 * (1 - v) ** 2 * v * b + 3 * (1 - v) * v**2 * c + v**3 * d
    )


def curves(*points):
    return np.vstack([bez(*points[i : i + 4]) for i in range(0, len(points) - 1, 3)])


pens["D"] = np.vstack(([[0, 1]], curves([0, 0], [1.34, -0.03], [1.31, 0.91], [0, 1])))
pens["O"] = np.c_[0.5 - 0.5 * np.cos(u * 2 * pi), 0.5 + 0.5 * np.sin(u * 2 * pi)]
pens["S"] = curves(
    [0.98, 0.105],
    [0.73, -0.09],
    [0, -0.01],
    [0, 0.25],
    [0, 0.56],
    [1, 0.36],
    [1, 0.73],
    [1, 1.03],
    [0.32, 1.08],
    [0, 0.892],
)
pens["U"] = curves(
    [0, 0], [0, 0.6], [-0.07, 1], [0.47, 1], [1.02, 1], [1, 0.69], [1, 0]
)
pens["R"] = np.vstack(
    ([[0, 1]], curves([0, 0], [1.34, -0.09], [1.29, 0.56], [0, 0.53]), [[1, 1]])
)
pens["B"] = np.vstack(
    (
        [[0, 1]],
        curves(
            [0, 0],
            [1.24, -0.08],
            [1.19, 0.5],
            [0, 0.47],
            [1.35, 0.42],
            [1.36, 1.05],
            [0, 1],
        ),
    )
)
pens["?"] = curves(
    [0, 0.25],
    [0.07, -0.13],
    [1, -0.07],
    [1, 0.28],
    [1, 0.64],
    [0.42, 0.49],
    [0.42, 0.94],
)


def sample(p):
    d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]
    return np.stack([np.interp(u * d[-1], d, q) for q in p.T], axis=1)


def glyph(ch, x, y, w, h, r, angle, seed):
    p = sample((np.array(pens[ch]) - 0.5) * [w - 2 * r, h - 2 * r])
    p[:, 0] += np.sin(p[:, 1] / h * 5 + seed) * w * 0.019
    a = angle * pi / 180
    p = p @ np.array([[cos(a), sin(a)], [-sin(a), cos(a)]])
    radius = r * (
        1
        + 0.052 * np.sin(p[:, 1] / h * 5 + seed * 2)
        + 0.044 * np.cos(p[:, 0] / w * 5 + seed)
    )
    return np.c_[p + [x, y], radius]


def layout(rows):
    result = []
    for word, y, h, widths, angles, offsets, radii, gap in rows:
        x = (W - sum(widths) - gap * (len(word) - 1)) / 2
        for k, ch in enumerate(word):
            w = widths[k]
            result.append(
                glyph(
                    ch,
                    x + w / 2,
                    y + offsets[k],
                    w,
                    h,
                    radii[k],
                    angles[k],
                    len(result),
                )
            )
            x += w + gap
    return result


A = layout(
    [
        ("HOW", 310, 390, [226, 236, 297], [-6, 5, 4], [0, 10, -7], [49, 51, 40], 13),
        ("DID", 713, 410, [298, 139, 302], [8, -7, 5], [1, -8, 6], [62, 61, 62], 14),
        ("YOU", 1110, 399, [256, 272, 260], [-7, 8, 5], [-8, 4, 0], [51, 53, 50], 3),
        (
            "FEEL",
            1547,
            416,
            [145, 152, 152, 136],
            [-5, 3, -3, -5],
            [0, 5, 0, 6],
            [32, 35, 35, 34],
            8,
        ),
    ]
)
for g in A[9:]:
    g[:, 0] -= 88
A += [
    glyph("?", 739, 1476, 171, 282, 37, 8, 4),
    glyph("/", 735, 78, 63, 62, 17, -80, 1),
    glyph("/", 790, 107, 58, 46, 15, -53, 3),
]
B = layout(
    [
        (
            "LAST",
            367,
            517,
            [166, 226, 194, 203],
            [-3, 3, -4, 4],
            [0, -6, 1, 7],
            [51, 37, 51, 49],
            -1,
        ),
        (
            "TUES",
            919,
            548,
            [180, 214, 177, 194],
            [-4, 5, -6, 5],
            [0, 0, -4, 6],
            [47, 51, 42, 49],
            3,
        ),
        ("DAY", 1473, 531, [253, 280, 246], [4, -4, 5], [0, 1, 4], [60, 44, 62], -2),
    ]
)
for x, y, r in [
    (99, 82, 14),
    (703, 1783, 15),
    (766, 1774, 10),
    (765, 1283, 12),
    (352, 1260, 11),
]:
    B.append(glyph("/", x, y, 2 * r + 19, 2 * r + 14, r, 17, r))
C = layout(
    [
        ("WE", 322, 393, [436, 325], [9, -6], [-4, 13], [57, 51], -7),
        ("MAY", 718, 391, [294, 263, 244], [6, -7, 5], [0, 9, -10], [42, 36, 52], -3),
        ("NOT", 1105, 372, [257, 262, 255], [-6, 10, -5], [3, 7, -6], [48, 55, 52], 0),
        (
            "REMEMBER",
            1508,
            345,
            [99, 80, 117, 82, 117, 98, 82, 99],
            [1, -1, 1, -1, 1, -1, 1, 1],
            [0, 12, -6, 3, -6, 6, 1, -6],
            [18, 18, 16, 18, 16, 18, 18, 18],
            4,
        ),
    ]
)
# Preserve left-to-right order as much as possible during changes of line count.
orderA = [0, 1, 2, 14, 3, 4, 5, 15, 6, 7, 8, 9, 10, 11, 12, 13]
orderB = [0, 2, 1, 3, 6, 4, 5, 7, 8, 11, 9, 15, 10, 14, 12, 13]
A = np.array(A)[orderA]
B = np.array(B)[orderB]
C = np.array(C)
colA = palette(
    "f8fbff f8fbff f8fbff f8fbff f8fbff f8fbff 10d6ef 9750ff ffd429 14edaa 16cef8 ffda21 18eab6 15ceff feda20 feda20"
)[orderA]
colB = palette(
    "2358ff ffcb26 fa559b 904aff ff4479 165cff ffd627 fc457a 1856ff ffcb28 fd4278 24a1ff fec732 ff54a3 6c4aff fe6798"
)[orderB]
colC = palette(
    "30acff ffd814 ff97b2 62c93d 30acff ffda0c ff99ac 5cc436 30acff 5cc436 ff96ad ffd816 30acff 5fc642 ff90af ffda11"
)
colD = palette(
    "fffef9 ffc4d4 ffb61f a1ecfe ffffff ff4143 ffffff ffed32 fff9fa ffb02d fec2dd ffffff 9eeafa fff9fb ffe522 fffbfc"
)
centers = np.array(
    [
        (104, 253),
        (262, 313),
        (420, 222),
        (583, 286),
        (749, 221),
        (74, 875),
        (193, 955),
        (306, 838),
        (550, 931),
        (665, 846),
        (785, 933),
        (94, 1517),
        (256, 1594),
        (421, 1483),
        (584, 1559),
        (751, 1512),
    ],
    float,
)
timeKeys = [0, 0.66, 1.7, 2.51, 3.36, 4.55, 5.4, 6.25, 7.39, 8.5, 10.84, 13]
# The daisy is the punctuation of the question and then one of the flower notes.
flight = PchipInterpolator(
    timeKeys,
    [
        [710, 1698, 46],
        [709, 1705, 52],
        [723, 1698, 53],
        [383, 882, 98],
        [261, 641, 41],
        [265, 643, 43],
        [669, 566, 64],
        [435, 1110, 42],
        [429, 1114, 44],
        [426, 901, 60],
        [427, 898, 55],
        [425, 899, 53],
    ],
)


def frame(t):
    ab = ease((t - 1.64) / 1.79)
    liquid = float(ease((sin(pi * ab) - 0.15) / 0.65))
    bc = ease((t - 4.63) / 1.42)
    cd = ease((t - 7.20) / 1.53)
    flower = flight(t)
    geom = []
    for i in range(16):
        a = A[i].copy()
        start = orderA[i]
        enter = ease(
            (t + 0.485 - (min(start, 12) // 3) * 0.098 - 0.021 * (start % 3)) / 0.424
        )
        mid = (a.min(0) + a.max(0)) / 2
        a = (a - mid) * [0.64 + 0.36 * enter, enter, 1] + mid
        a[:, 1] += 104 * (1 - enter)
        a[:, 2] *= enter
        b = B[i].copy()
        c = C[i].copy()
        b[:, 0] += 12 * np.sin(b[:, 1] / 90 + t * 2.65 + i * 0.4)
        b[:, 2] *= 1 + 0.10 * np.cos(b[:, 1] / 82 + t * 2.23 + i)
        c[:, 2] *= 1 + (0.065 + 0.062 * sin(i)) * np.sin(
            u * pi * int(11 + i % 8) + t * 2
        )
        motion = ease((t - 1.59 - 0.17 * (1 - mid[1] / H)) / 1.7)
        phase = sin(pi * motion) ** 2
        p = mix(a, b, motion)
        xx = u * 1310 - 227
        yy = (
            42
            + 117 * i
            - 0.41 * (xx - 426)
            + 118 * np.sin(xx * 0.008 + 4 * t + i * 0.53)
            + 45 * np.sin(xx * 0.019 + i * 0.6 - 3 * t)
        )
        paint = np.c_[
            xx + 81 * np.sin(yy * 0.012 + t * 4),
            yy,
            113 + 31 * np.sin(14 * u + i * 0.82 + t * 6),
        ]
        if A[i, 0, 0] > A[i, -1, 0]:
            paint = paint[::-1]
        p = mix(p, paint, phase)
        tint = mix(colA[i], colB[i], motion)
        btime = ease(
            (t - 4.55 - 0.39 * (B[i, :, 1].mean() / H) - 0.06 * sin(i * 4)) / 0.99
        )
        curve = sin(pi * btime)
        p = mix(p, c, btime)
        p[:, 0] += curve * (88 * cos(i * 4) + 48 * np.sin(6 * u + 2 * i))
        p[:, 1] += curve * (86 * sin(i * 2) + 34 * np.cos(5 * u + i))
        p[:, 2] += curve * 12
        tint = mix(tint, colC[i], btime)
        dtime = ease(
            (t - 7.16 - 0.34 * (1 - C[i, :, 1].mean() / H) - 0.07 * sin(i * 3)) / 1.1
        )
        turn = sin(pi * dtime)
        target = centers[i]
        petal = 2 * pi * u + 0.43 * i + 0.29 * sin(t * 2 + i)
        rad = (35 if 5 <= i < 11 else 42) * (1 + 0.15 * np.sin(9 * petal + i))
        d = np.c_[
            target[0] + rad * np.cos(petal), target[1] + rad * np.sin(petal), rad * 0.62
        ]
        p = mix(p, d, dtime)
        p[:, 0] += turn * (86 * sin(i * 2) + 52 * np.sin(6.28 * u + t * 3))
        p[:, 1] += turn * (51 * cos(i * 4) + 41 * np.cos(6.28 * u + t * 3))
        tint = mix(tint, colD[i], dtime)
        # Ease and bend continuously even between beats.
        p[:, 0] += sin(t * 3 + i * 1.8) * 5 + 6 * np.sin(p[:, 1] / 205 + t * 2 + i) * (
            0.8 - 0.8 * dtime
        )
        p[:, 1] += sin(t * 2.67 + i * 1.24) * (9 - 6 * dtime)
        loss = ease((t - 9.02 - (i * 9 % 17) * 0.109) / 1.23)
        bound = p[:, 2].max() + 12
        geom.extend(
            [
                [*(p[:, :2].min(0) - bound), *(p[:, :2].max(0) + bound)],
                [*tint, loss],
                [*target, dtime, btime],
            ]
        )
        geom.extend(np.c_[p, np.zeros(N)])
    return np.array(
        [[t, ab, bc, cd], [*flower, liquid], *geom], dtype="float32"
    ).tobytes()


def caption():
    atlas = Image.new("L", (W, H))
    font = ImageFont.truetype("/System/Library/Fonts/Supplemental/Baskerville.ttc", 166)
    for txt, y in [("Our memory", 575), ("starts to fade.", 1220)]:
        x0, y0, x1, y1 = font.getbbox(txt)
        block = Image.new("L", (x1 - x0 + 12, y1 - y0 + 12))
        ImageDraw.Draw(block).text(
            (6 - x0, 6 - y0), txt, font=font, fill=255, stroke_width=1
        )
        block = block.resize(
            (785, round(785 * block.height / block.width)), Image.Resampling.LANCZOS
        )
        atlas.paste(block, ((W - 785) // 2, y - block.height // 2))
    (out / "caption.raw").write_bytes(atlas.tobytes())


def render(test):
    subprocess.run(
        ["swiftc", "-O", "Render.swift", "-o", str(out / "metal-render")], check=True
    )
    if not test:
        from music import score

        score(str(out / "score.wav"))
    caption()
    w, h = (216, 468) if test else (W, H)
    marks = [
        0,
        0.92,
        1.82,
        2.22,
        2.54,
        2.82,
        3.36,
        4.31,
        5.14,
        5.45,
        5.99,
        7.1,
        7.76,
        8.35,
        9.3,
        10.78,
        11.56,
        12.75,
    ]
    proc = subprocess.Popen(
        [
            str(out / "metal-render"),
            str(w),
            str(h),
            str(len(frame(0))),
            str(out / "caption.raw"),
        ],
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
    )
    if test:
        strip = Image.new("RGB", (w * 6, h * 3))
    else:
        enc = subprocess.Popen(
            [
                "ffmpeg",
                "-y",
                "-v",
                "error",
                "-f",
                "rawvideo",
                "-pix_fmt",
                "rgba",
                "-s",
                f"{w}x{h}",
                "-r",
                "60",
                "-i",
                "-",
                "-i",
                str(out / "score.wav"),
                "-c:v",
                "libx264",
                "-pix_fmt",
                "yuv420p",
                "-preset",
                "fast",
                "-crf",
                "16",
                "-c:a",
                "aac",
                "-b:a",
                "192k",
                "-movflags",
                "+faststart",
                str(out / "Gush-Flow.mp4"),
            ],
            stdin=subprocess.PIPE,
        )
    for i, t in enumerate(marks if test else np.arange(780) / 60):
        proc.stdin.write(frame(t))
        proc.stdin.flush()
        data = proc.stdout.read(w * h * 4)
        if len(data) != w * h * 4:
            raise RuntimeError("Metal did not render the frame")
        if test:
            strip.paste(Image.frombytes("RGBA", (w, h), data), (i % 6 * w, i // 6 * h))
        else:
            enc.stdin.write(data)
    proc.stdin.close()
    if proc.wait():
        raise RuntimeError("Metal renderer failed")
    if test:
        strip.save(out / "study.png")
    else:
        enc.stdin.close()
        if enc.wait():
            raise RuntimeError("Movie encoding failed")


if __name__ == "__main__":
    render("test" in sys.argv)
