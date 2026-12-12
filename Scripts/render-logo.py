#!/usr/bin/env python3
"""Gush's logo: the jelly ring from the loader (`jellyRing` in Gush/Talk/JumpSurface.metal), fatter and
brighter so it holds up at home screen sizes. Writes AppIcon.icon and the launch screen's ring.
Needs numpy and Pillow. Run Scripts/generate-app-icons.js afterwards to refresh the picker's preview."""
import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

GUSH = Path(__file__).resolve().parent.parent / "Gush"
BLUE, VIOLET, PINK = np.array([.50, .68, 1]), np.array([.53, .37, .95]), np.array([.98, .52, .86])
SPIN, FLOW = 2.45, 0.4           # where the fat end sits, and the slosh along it
RADIUS, FAT, VARY = 48, 15.5, 5.5  # of the tube, as in the shader's 200-unit square
SHADOW = np.array([.36, .25, .72])


def ramp(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def mix(a, b, t):
    return a * (1 - t[..., None]) + b * t[..., None]


def unit(*v):
    return np.array(v) / np.linalg.norm(v)


def ring(size, width):
    """RGBA, `size` square, the ring `width` of it across, with its shadow. Drawn at twice the size."""
    n = size * 2
    y, x = np.mgrid[0:n, 0:n] + .5 - n / 2
    # the fat end pulls it down and left, so it's moved back to look centred
    x, y = x - n * .035 * width, y + n * .016 * width
    scale = n * width / (2 * (RADIUS + FAT))
    r = np.maximum(np.hypot(x, y), 1e-3)
    a = np.arctan2(y, x) - SPIN
    thick = FAT + VARY * np.cos(a) + 1.04 * np.sin(3 * a + FLOW)
    middle = RADIUS + 1.92 * np.sin(2 * a - FLOW * .8)
    q = (r / scale - middle) / thick
    body = np.clip(.5 - (np.abs(r / scale - middle) - thick) * scale, 0, 1)

    turn = .5 + .5 * np.cos(a - .5)
    base = mix(np.broadcast_to(BLUE, (n, n, 3)), VIOLET, ramp(0, .7, turn))
    base = mix(base, PINK, (.5 + .5 * np.sin(2 * a + .8)) * (1 - turn) * .85)

    normal = np.stack([x / r * q, y / r * q, np.sqrt(np.clip(1 - q * q, 0, 1)) + .12], -1)
    normal /= np.linalg.norm(normal, axis=-1, keepdims=True)
    light = unit(-.48, -.72, .62)
    through = np.clip(normal @ unit(.45, .75, .25), 0, 1)
    rgb = base * (.74 + .34 * np.clip(normal @ light, 0, 1))[..., None]
    rgb += (.30 * through ** 2)[..., None] * (base * .4 + np.array([1, .86, 1]) * .6)
    shine = normal @ unit(*(light + np.array([0, 0, 1])))
    gloss = np.clip(shine, 0, 1) ** 70 * .95 + ramp(.80, .94, shine) * .26
    rgb = mix(np.clip(rgb, 0, 1), np.ones(3), np.clip(gloss, 0, 1))

    soft = Image.fromarray((np.roll(body, int(n * .045), 0) * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(n * .035))
    shadow = np.asarray(soft, float) / 255 * .30 * (1 - body)
    alpha = body + shadow
    rgb = (rgb * body[..., None] + SHADOW * shadow[..., None]) / np.maximum(alpha, 1e-4)[..., None]
    out = np.dstack([np.clip(rgb, 0, 1), alpha])
    return Image.fromarray((out * 255).round().astype("uint8"), "RGBA").resize((size, size), Image.LANCZOS)


def write_json(path, value):
    path.write_text(json.dumps(value, indent=2) + "\n")


def gradient(top, bottom):
    return {"linear-gradient": [f"srgb:{c},1.00000" for c in (top, bottom)],
            "orientation": {"start": {"x": 0.5, "y": 0}, "stop": {"x": 0.5, "y": 1}}}


icon = GUSH / "AppIcon.icon"
(icon / "Assets").mkdir(parents=True, exist_ok=True)
logo = ring(1024, .70)
logo.save(icon / "Assets" / "ring.png")
# iOS recolours tinted and clear icons by brightness, where the violet would go nearly black
pixels = np.asarray(logo, float) / 255
bright = .42 + .58 * ramp(.30, .95, pixels[..., :3] @ np.array([.30, .59, .11]))
light = np.dstack([bright, bright, bright, pixels[..., 3] * ramp(.35, .9, pixels[..., 3])])
Image.fromarray((light * 255).round().astype("uint8"), "RGBA").save(icon / "Assets" / "ring-tinted.png")
write_json(icon / "icon.json", {
    "fill-specializations": [
        {"value": gradient("0.88000,0.91000,1.00000", "0.97000,0.89000,0.99000")},
        {"appearance": "dark", "value": gradient("0.20000,0.14000,0.40000", "0.09000,0.06000,0.20000")},
    ],
    "groups": [{
        "layers": [{"glass": False, "name": "ring", "image-name-specializations": [
            {"value": "ring.png"}, {"appearance": "tinted", "value": "ring-tinted.png"},
        ]}],
        "shadow": {"kind": "none", "opacity": 0},
        "translucency": {"enabled": False, "value": 0.5},
    }],
    "supported-platforms": {"circles": ["watchOS"], "squares": "shared"},
})

splash = GUSH / "Assets.xcassets" / "SplashRing.imageset"
splash.mkdir(exist_ok=True)
images = []
for scale in (1, 2, 3):
    name = "SplashRing.png" if scale == 1 else f"SplashRing@{scale}x.png"
    ring(200 * scale, .70).save(splash / name)
    images.append({"filename": name, "idiom": "universal", "scale": f"{scale}x"})
write_json(splash / "Contents.json", {"images": images, "info": {"author": "xcode", "version": 1}})
