"""Run python3 Scripts/WelcomeFilm/v1/render.py on macOS with ffmpeg, Pillow, numpy
and opencv-python installed. The app ships only the finished, offline movie.
"""
from functools import cache
from pathlib import Path
import subprocess
import tempfile

import cv2 as cv
import numpy as np
from PIL import Image, ImageDraw, ImageFont

from score import write_score

HERE = Path(__file__).resolve().parent
APP = HERE.parents[2] / "Gush"
W, H = 720, 1560
BLACK, WHITE, PINK, RED = (6, 4, 8), (242, 242, 225), (255, 123, 198), (255, 55, 13)
FONTS = [APP / "Fonts/Anton-Regular.ttf", "/System/Library/Fonts/Helvetica.ttc",
         "/System/Library/Fonts/Supplemental/Brush Script.ttf", "/System/Library/Fonts/Times.ttc"]


def portraits(filename):
    sheet = cv.cvtColor(cv.imread(str(HERE / filename)), cv.COLOR_BGR2RGB)
    # Trim the joins between the three full-height compositions.
    return [panel[:, 3:-3] for panel in np.hsplit(sheet, 3)]


eye, mouth, rose = portraits("forget.png")
friends, flight, hands = portraits("keep.png")
rng = np.random.default_rng(7)


@cache
def letters(words, face):
    font = ImageFont.truetype(str(FONTS[face]), 180, index=int(face == 1))
    mask = Image.new('L', (int(font.getlength(words))+100, 350))
    ImageDraw.Draw(mask).text((50, 25), words, 255, font)
    return np.array(mask.crop(mask.getbbox()))


def title(frame, words, y=780, width=None, height=40, ink=PINK, face=1, glow=False, x=360):
    glyphs = letters(words, face)
    if width is None:
        width = min(650, int(glyphs.shape[1]*height/glyphs.shape[0]))
    mask = cv.resize(glyphs, (int(width), int(height)), interpolation=cv.INTER_LINEAR)
    w, h = mask.shape[1], mask.shape[0]
    l, top = int(x-w/2), int(y-h/2)
    alpha = np.zeros((H, W), np.uint8)
    alpha[max(0,top):min(H,top+h), max(0,l):min(W,l+w)] = mask[
        max(0,-top):min(h,H-top), max(0,-l):min(w,W-l)]
    if glow:
        halo = cv.blur(cv.blur(alpha, (23,23)), (19,19))
        light = cv.cvtColor(halo, cv.COLOR_GRAY2RGB)
        cv.add(frame, cv.multiply(light, (.62,.05,.37,0)), dst=frame)
    paint = cv.multiply(cv.cvtColor(alpha, cv.COLOR_GRAY2RGB), tuple(v/255 for v in ink)+(0,))
    cv.add(cv.subtract(frame, cv.cvtColor(alpha, cv.COLOR_GRAY2RGB)), paint, dst=frame)


def photo(frame, art, zoom=1, anchor=(.5, .5)):
    # Cover the entire frame. Pan only within the excess width and height.
    height, width = art.shape[:2]
    scale = max(W / width, H / height) * max(1, zoom)
    dx, dy = (W - width*scale) * anchor[0], (H - height*scale) * anchor[1]
    matrix = np.float32([[scale, 0, dx], [0, scale, dy]])
    cv.warpAffine(art, matrix, (W, H), dst=frame, borderMode=cv.BORDER_REPLICATE)


def edit(n):
    b = n / 12  # beats
    f = np.full((H,W,3), BLACK, np.uint8)
    if b < 1:
        # Pull back from the glint in the iris.
        photo(f, eye, 1 + 2.8*(1-b)**3, (.68, .46))
    elif b < 5:
        f[:] = WHITE
        title(f, 'what did you do', 745 if b>=2 else 780, 364, 43, BLACK)
        if b >= 2:
            title(f, 'last tuesday?', 813, 305, 43, RED if b>=4 else BLACK)
    elif b < 8:
        f[:] = RED
        rows = 1 if b < 6 else 3 if b < 7 else 7
        for i in range(rows):
            title(f, 'TUESDAY', (i+.5)*H/rows, 670, H/rows*.88,
                  BLACK if b<6 or i%2 else PINK, 0)
    elif b < 10:
        title(f, 'who made you', 742, 327, 44, glow=True)
        if b>=8.75:
            title(f, 'laugh?', 845, 298, 106, PINK, 2, True)
    elif b < 12:
        photo(f, mouth, 1 + .13*(1-(b-10)/2)**2)
    elif b < 14:
        title(f, 'how did it', 720, 233, 42, glow=True)
        if b>=12.5:
            title(f, 'feel?', 850, 355, 144, PINK, 2 if b<13.5 else 3, True)
    elif b < 16:
        photo(f, rose, 1 + .065*(b-14), (.5, .12))
        if b < 15:
            title(f, 'FEEL?', 1140, 580, 300, PINK, 0)
    elif b < 18:
        title(f, 'we forget', 780, 227, 45, glow=True)
    elif b < 20:
        title(f, 'the little things', 780, 356, 44, glow=True)
    elif b < 22:
        f[:] = RED
        for i in range(6):
            title(f, 'EVERY', i*288+93-int((b-20)*55), 682, 272, BLACK if i%2 else PINK, 0)
    elif b < 24:
        photo(f, eye, 1 + .16*(b-22), (.9, .5))
        title(f, 'DAY', 1230, 656, 395, RED, 0)
    elif b < 25:
        # Horizontal signal collapse.
        strip = int(775*(1-(b-24))**6)+1
        f[780-strip:780+strip] = PINK
    elif b < 28:
        if b>=26:
            cv.circle(f,(360,780),int(7+12*np.exp(-6*(b%1))),PINK,-1,cv.LINE_AA)
    elif b < 32:
        title(f, 'what if you could', 745, 404, 43, glow=True)
        if b>=29.5:
            title(f, 'keep them?', 817, 272, 47, glow=True)
    elif b < 34:
        # A voiceprint expands from the dot beneath the words.
        for i in range(-28,29):
            amp = np.exp(-(i/15)**2)*(90+105*abs(np.sin(3*i+b*6)))
            length = int(3+amp*abs(np.cos(i*7+b*4)))
            cv.line(f,(360+i*12,780-length),(360+i*12,780+length),PINK,6,cv.LINE_AA)
        title(f, 'say it', 500, 180, 67, WHITE, 1, True)
        if b>=33:
            title(f, 'out loud.', 1060, 328, 67, WHITE, 1, True)
    elif b < 36:
        photo(f, friends, 1.12 - .06*(b-34), (.35, .55))
        title(f, 'KEEP', 330, 600, 397, PINK, 0)
    elif b < 37:
        photo(f, flight, 1 + .08*(b-36))
        title(f, 'THE', 1120, 565, 422, WHITE, 0)
    elif b < 39.5:
        photo(f, hands, 1 + .04*(b-37))
        title(f, 'FEELING', 1200, 643, 387, PINK, 0)
    else:
        f[:] = PINK
    if n in (2, 3, 60, 83, 144, 169, 241, 264, 265, 287, 288, 408, 432, 444):
        for _ in range(15):
            y = rng.integers(0,H-40)
            f[y:y+40] = np.roll(f[y:y+40], rng.integers(-75,75), axis=1)
        f[:,:,0] = np.roll(f[:,:,0], 12, axis=1)
    if b < 39.5:
        f[::4] = cv.convertScaleAbs(f[::4], alpha=.91)
        grain = rng.normal(0, 6, (H//2,W//2)).astype(np.int16)
        cv.add(f, cv.merge([cv.resize(grain, (W, H))]*3),
               dst=f, dtype=cv.CV_8U)
    return f


if __name__ == '__main__':
    with tempfile.TemporaryDirectory() as tmp:
        audio = Path(tmp) / 'score.wav'
        write_score(audio)
        with subprocess.Popen([
            'ffmpeg', '-y', '-loglevel', 'error', '-f', 'rawvideo', '-pixel_format', 'rgb24',
            '-video_size', f'{W}x{H}', '-framerate', '24', '-i', '-', '-i', str(audio),
            '-c:v', 'libx264', '-pix_fmt', 'yuv420p', '-crf', '21', '-maxrate', '1650k',
            '-bufsize', '3200k', '-c:a', 'aac', '-b:a', '160k', '-movflags', '+faststart',
            str(HERE / 'Welcome.mp4')
        ], stdin=subprocess.PIPE) as encoder:
            for n in range(480):
                encoder.stdin.write(edit(n).tobytes())
        if encoder.returncode:
            raise SystemExit(encoder.returncode)
