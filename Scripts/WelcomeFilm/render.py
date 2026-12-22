"""V3. Run python3 Scripts/WelcomeFilm/render.py on macOS with FFmpeg,
Pillow, NumPy and opencv-python. The sticker PNGs are Gush test exports.
"""
from functools import cache
from math import exp
from pathlib import Path
import subprocess
import tempfile

import cv2 as cv
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

from score import BEATS, write_score

HERE = Path(__file__).resolve().parent
APP = HERE.parents[1] / 'Gush'
MOVIE = APP / 'Onboarding/Welcome.mp4'
W, H, FPS = 720, 1560, 24
INK, WHITE, BLUE, SKY, MINT = '#0a0a0c', '#ffffff', '#183bee', '#92caff', '#bfffc6'
FACES = {
    'block': (str(APP / 'Fonts/Anton-Regular.ttf'), 0),
}


def portraits(name):
    sheet = cv.cvtColor(cv.imread(str(HERE/name)), cv.COLOR_BGR2RGB)
    return [panel[3:-3, 4:-4] for panel in np.hsplit(sheet, 3)]


eye, friends, poppy = portraits('tuesday.png')
angry, happy, sad = portraits('emotions.png')
fork, dinner, hands = portraits('midnight.png')


@cache
def mask(text, face):
    path, index = FACES[face]
    font = ImageFont.truetype(path, 180, index=index)
    result = Image.new('L', (int(font.getlength(text))+150, 370))
    ImageDraw.Draw(result).text((65, 25), text, 255, font)
    return result.crop(result.getbbox())


def title(f, text, y, color, face, height):
    width = W - 54
    h = round(height)
    glyphs = mask(text, face).resize((width, h), Image.Resampling.BILINEAR)
    x, top = (W-width)//2, round(y-h/2)
    f.paste(color, (x, top, x+width, top+h), glyphs)


def poster(background, *lines, colors, weights=None):
    # Reserve room for the island, skip button and home indicator.
    f = solid(background)
    top, bottom, gap = 208, H-87, 21
    available = bottom - top - gap*(len(lines)-1)
    for i, line in enumerate(lines):
        height = available*(weights[i] if weights else 1/len(lines))
        title(f, line, top+height/2, colors[i % len(colors)], 'block', height)
        top += height + gap
    return f


def photo(art, zoom=1, anchor=(.5,.5)):
    scale = max(W/art.shape[1], H/len(art)) * max(1,zoom)
    matrix = np.float32([[scale,0,(W-art.shape[1]*scale)*anchor[0]],
                         [0,scale,(H-len(art)*scale)*anchor[1]]])
    return Image.fromarray(cv.warpAffine(art, matrix, (W,H), borderMode=cv.BORDER_REPLICATE))


def solid(color):
    return Image.new('RGB', (W,H), color)


@cache
def sticker(name):
    src = Image.open(HERE / 'stickers' / (name+'.png')).convert('RGBA')
    return src.crop(src.getbbox())


def paste(f, name, x, y, width, angle):
    src = sticker(name)
    size = (width, round(width*src.height/src.width))
    tile = src.resize(size, Image.Resampling.BICUBIC).rotate(angle, Image.Resampling.BICUBIC, expand=True)
    left, top = round(x-tile.width/2), round(y-tile.height/2)
    alpha = tile.getchannel('A')
    shadow = Image.new('L', (tile.width+80, tile.height+80))
    shadow.paste(alpha, (40,40))
    shadow = shadow.filter(ImageFilter.GaussianBlur(12)).point(lambda v: v*.24)
    f.paste(INK, (left-40,top-28,left+tile.width+40,top+tile.height+52), shadow)
    f.paste(tile, (left,top), alpha)


def shot(b):
    if b < 1:
        return photo(eye, 1+3*(1-b)**3, (.63,.56))
    if b < 3.5:
        return poster(WHITE, 'WHAT', 'DID YOU', 'DO', colors=(INK, INK, BLUE), weights=(.34,.26,.40))
    if b < 5:
        return poster(INK, 'LAST', colors=(WHITE,))
    if b < 8:
        # Repeat the full word on each kick so it stays legible on a tall screen.
        count = 2 if b < 6 else 3 if b < 7 else 5
        return poster(BLUE, *(['TUESDAY?']*count), colors=(WHITE, MINT))
    if b < 10:
        return poster(INK, 'HOW', 'DID YOU', 'FEEL?', colors=(WHITE, WHITE, MINT))
    if b < 12:
        f = photo(angry, 1+.12*(1-(b-10)/2)**3, (.42,.4))
        title(f, 'ANGRY?', 1240, WHITE, 'block', 450)
    elif b < 14:
        f = photo(happy, 1+.035*(b-12), (.62,.38))
        title(f, 'HAPPY?', 1240, MINT, 'block', 450)
    elif b < 16:
        f = photo(sad, 1+.045*(b-14), (.65,.4))
        title(f, 'SAD?', 1240, SKY, 'block', 450)
    elif b < 18:
        f = poster(INK, 'WE', 'FORGET', colors=(WHITE, MINT), weights=(.58,.42))
    elif b < 20:
        f = poster(WHITE, 'THE', 'LITTLE', 'THINGS', colors=(INK, BLUE, INK))
    elif b < 22:
        f = solid(BLUE)
        # Pass a single white row down the stack over two beats.
        focus = min(5, int((b-20)*3))
        for i in range(6):
            title(f, 'EVERY', 130+i*260, WHITE if i == focus else SKY, 'block', 244)
    elif b < 24:
        f = photo(eye, 1+.15*(b-22), (.9,.5))
        title(f, 'DAY', 1230, WHITE, 'block', 478)
    elif b < 26:
        f = solid(INK)
        if b < 24.6:
            radius = round(880*max(0,1-(b-24)*1.7)**4)
            ImageDraw.Draw(f).ellipse((360-radius,780-radius,360+radius,780+radius), fill=MINT)
    elif b < 28:
        f = poster(INK, 'WHAT IF', 'YOU', 'COULD', colors=(WHITE, MINT, WHITE))
    elif b < 30:
        f = poster(MINT, 'KEEP', 'THEM?', colors=(INK,))
    elif b < 31:
        # Exchange height between the words without shrinking the composition.
        split = .68 - .32*min(1, (b-30)*1.6)**2
        f = poster(INK, 'SAY', 'IT', colors=(WHITE, MINT), weights=(split,1-split))
    elif b < 32:
        f = poster(BLUE, 'OUT', 'LOUD.', colors=(WHITE,))
    elif b < 33.5:
        f = poster(WHITE, 'WE MADE', 'PASTA', colors=(INK, BLUE), weights=(.39,.61))
    elif b < 35:
        f = poster(INK, 'AT', 'MIDNIGHT.', colors=(WHITE, MINT), weights=(.56,.44))
    elif b < 36:
        f = photo(fork,1+.15*(b-35))
    elif b < 38:
        f = photo(dinner,1+.08*(b-36))
        if b >= 36.5:
            progress = min(1, (b-36.5)*2)
            paste(f, 'pasta', 360, 780, 515+round(152*(1-progress)**3), 15*progress)
    elif b < 40:
        f = poster(WHITE, 'GUSH', 'GIVES YOU', 'A STICKER', colors=(INK, INK, BLUE))
    elif b < 42:
        f = poster(BLUE, 'FOR', 'EVERY', 'MEMORY.', colors=(WHITE, MINT, WHITE))
    elif b < 43.5:
        f = solid(INK)
        title(f, 'TAP THE', 355, WHITE, 'block', 310)
        paste(f, 'pasta', 360, 816, round(565-72*exp(-50*(b-42.7)**2)), 15)
        title(f, 'STICKER.', 1310, MINT, 'block', 307)
    elif b < 45.5:
        f = poster(MINT, 'PLAY THE', 'DAY', 'BACK.', colors=(INK, BLUE, INK))
    elif b < 47.5:
        f = solid(WHITE)
        title(f, 'SHARE THE', 340, INK, 'block', 280)
        # Move the artwork into a conversation.
        slide = min(1, (b-45.5)/.7)
        slide = slide*slide*(3-2*slide)
        paste(f, 'pasta', 360+90*slide, 810-111*slide, 530-round(167*slide), 15)
        if b >= 46.25:
            paste(f, 'day', 238, 992, 388, -6)
        title(f, 'STICKER.', 1325, BLUE, 'block', 290)
    elif b < 50.5:
        f = poster(INK, 'ON WHATSAPP,', 'iMESSAGE,', 'OR YOUR', 'SOCIALS.',
                   colors=(MINT, SKY, WHITE, WHITE), weights=(.21,.24,.25,.30))
    elif b < 52.5:
        f = poster(WHITE, 'YOUR', 'VOICE', 'STAYS', 'YOURS.', colors=(INK, BLUE, INK, BLUE))
    elif b < 54:
        f = photo(friends,1+.12*(b-52.5))
        title(f, 'KEEP', 1155, WHITE, 'block', 542)
    elif b < 54.5:
        f = photo(poppy)
        title(f, 'THE', 780, WHITE, 'block', 670)
    else:
        f = photo(hands,1+.06*(b-54.5))
        title(f, 'FEELING', 1145, WHITE, 'block', 540)
    return f


def edit(n):
    frame = np.array(shot(n/(FPS/2)))
    rng = np.random.default_rng(n)
    if n in (2, 60, 120, 144, 264, 287, 372, 420, 432, 630, 648, 654):
        for _ in range(9):
            y = rng.integers(0,H-30)
            frame[y:y+30] = np.roll(frame[y:y+30], rng.integers(-48,48), axis=1)
        frame[:,:,0] = np.roll(frame[:,:,0], 9, axis=1)
    grain = rng.normal(0, 4.2, (H//2,W//2)).astype(np.int16)
    return cv.add(frame, cv.merge([cv.resize(grain, (W,H))]*3), dtype=cv.CV_8U)


if __name__ == '__main__':
    with tempfile.TemporaryDirectory() as tmp:
        audio = Path(tmp) / 'score.wav'
        write_score(audio)
        with subprocess.Popen([
            'ffmpeg', '-y', '-loglevel', 'error', '-f', 'rawvideo', '-pixel_format', 'rgb24',
            '-video_size', f'{W}x{H}', '-framerate', str(FPS), '-i', '-', '-i', str(audio),
            '-c:v', 'libx264', '-pix_fmt', 'yuv420p', '-crf', '20', '-maxrate', '1250k',
            '-bufsize', '2200k', '-c:a', 'aac', '-b:a', '144k', '-movflags', '+faststart',
            str(Path(tmp) / 'Welcome.mp4')
        ], stdin=subprocess.PIPE) as encoder:
            for n in range(BEATS*FPS//2):
                encoder.stdin.write(edit(n).tobytes())
        if encoder.returncode:
            raise SystemExit(encoder.returncode)
        (Path(tmp) / 'Welcome.mp4').replace(MOVIE)
