"""Render V2 with python3 Scripts/WelcomeFilm/v2/render.py on macOS.
Requires Pillow, numpy, opencv-python and ffmpeg. The PNGs in stickers/ are
the named attachments from StickerSharingTests, exported by Gush itself.
"""
from functools import cache
from math import cos, exp, pi, sin
from pathlib import Path
import subprocess
import tempfile

import cv2 as cv
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

from score import BEATS, write_score

HERE = Path(__file__).resolve().parent
MOVIE = HERE / 'Welcome.mp4'
W, H = 720, 1560
FPS = 24
INK, ORANGE, GREEN = '#171812', '#f5500c', '#008845'
WHITE, MINT, LEMON, CREAM = '#ffffff', '#bfffd0', '#ffdf53', '#fff8e4'
COLORS = (ORANGE, '#ff92ba', '#ffbd08', GREEN, '#18b9f3')
sheet = cv.cvtColor(cv.imread(str(HERE / 'daylight.png')), cv.COLOR_BGR2RGB)
morning, friends, heart = [panel[:, 3:-3] for panel in np.hsplit(sheet, 3)]


def pop(t):
    if t <= 0:
        return 0
    return 1 - exp(-5*t) * cos(8*t)


@cache
def words(text, weight):
    font = ImageFont.truetype('/System/Library/Fonts/SFNSRounded.ttf', 155)
    font.set_variation_by_name(weight)
    mask = Image.new('L', (int(font.getlength(text))+100, 330))
    ImageDraw.Draw(mask).text((42, 25), text, 255, font)
    return mask.crop(mask.getbbox())


def label(f, text, y, width, color=INK, *, scale=1, tilt=0, weight='Black', height=None):
    if scale < .01:
        return
    src = words(text, weight)
    w = max(1, round(width*scale))
    h = max(1, round((height or src.height*width/src.width)*scale))
    mask = src.resize((w,h), Image.Resampling.BILINEAR)
    if tilt:
        mask = mask.rotate(tilt, Image.Resampling.BILINEAR, expand=True)
    x, y = (W-mask.width)//2, round(y-mask.height/2)
    f.paste(color, (x,y,x+mask.width,y+mask.height), mask)


def portrait(art, zoom):
    scale = H * zoom / len(art)
    matrix = np.float32([[scale,0,(W-art.shape[1]*scale)/2], [0,scale,(H-H*zoom)/2]])
    return Image.fromarray(cv.warpAffine(art, matrix, (W,H), borderMode=cv.BORDER_REPLICATE))


@cache
def artwork(name):
    png = Image.open(HERE.parent / 'stickers' / (name+'.png')).convert('RGBA')
    return png.crop(png.getbbox())


def stick(f, name, x, y, size, tilt=0):
    if size < 2:
        return
    src = artwork(name)
    tile = src.resize((int(size), max(1, round(size*src.height/src.width))),
                      Image.Resampling.BICUBIC).rotate(tilt, Image.Resampling.BICUBIC, expand=True)
    left, top = round(x-tile.width/2), round(y-tile.height/2)
    alpha = tile.getchannel('A')
    shadow = Image.new('L', (tile.width+80, tile.height+80))
    shadow.paste(alpha, (40,40))
    shadow = shadow.filter(ImageFilter.GaussianBlur(13)).point(lambda v: v*.19)
    f.paste('#492902', (left-40,top-26,left+tile.width+40,top+tile.height+54), shadow)
    f.paste(tile, (left,top), alpha)


def burst(f, t):
    draw = ImageDraw.Draw(f)
    for i in range(56):
        angle = 2*pi*i/56
        r = (310+85*sin(17*i)) * min(1, t*1.9)
        x = W/2 + r*cos(angle)
        y = 770 + r*sin(angle) - (160+70*sin(i))*t + 63*t*t
        a = angle + t*(2+i%5)
        dx, dy = 11*cos(a), 11*sin(a)
        draw.line((x-dx,y-dy,x+dx,y+dy), COLORS[i%5], width=10)


def wave(f, b, y, amplitude, color):
    draw = ImageDraw.Draw(f)
    for i in range(-19,20):
        x = 360+15*i
        h = 6 + amplitude*exp(-(i/14)**2)*abs(.65*sin(4*b-.33*i)+.35*cos(3*i+b*6))
        draw.rounded_rectangle((x-5, y-h, x+5, y+h), radius=5, fill=color)


def edit(n):
    b = n / (FPS/2)
    f = Image.new('RGB', (W,H), WHITE)
    if b < 1.5:
        return portrait(morning, 1+.38*(1-b/1.5)**3)
    if b < 5:
        label(f, 'what did you do', 708, 500, scale=pop(b-1.5))
        label(f, 'last tuesday?', 831, 576, ORANGE, scale=pop(b-2.55), tilt=3)
    elif b < 8:
        f.paste(LEMON, (0,0,W,H))
        count = 1 if b < 6 else 3 if b < 7 else 7
        for i in range(count):
            label(f, 'TUESDAY', H*(i+.5)/count, 661, GREEN if i%2 == 0 else WHITE,
                  height=min(620,H/count*.82))
    elif b < 11:
        label(f, 'who made you', 664, 477)
        label(f, 'laugh?', 860, 570, ORANGE, scale=pop(b-9), tilt=5*sin(b*4))
    elif b < 13:
        return portrait(friends, 1+.09*(1-(b-11)/2)**2)
    elif b < 16:
        f.paste(MINT, (0,0,W,H))
        label(f, 'how did it', 674, 364)
        label(f, 'feel?', 870, 516, GREEN, scale=pop(b-14), tilt=-5)
    elif b < 18:
        return portrait(heart, 1+.06*(b-16))
    elif b < 21:
        label(f, 'we forget', 710, 363)
        label(f, 'the little things', 832, 574, ORANGE, scale=pop(b-19))
    elif b < 24.5:
        f.paste(CREAM, (0,0,W,H))
        for i, (name,x,y,size) in enumerate([
            ('day',171,271,275), ('hugs',536,284,216), ('pasta',200,1270,315),
            ('laugh',549,1350,263)
        ]):
            fall = max(0,b-22.25-.14*i)
            stick(f, name, x, y+fall**2*780, size, (-1)**i*(11+fall*35))
        label(f, 'EVERY', 642, 616, ORANGE, height=215)
        label(f, 'DAY', 940, 579, ORANGE, height=295, scale=pop(b-22))
    elif b < 28.5:
        label(f, 'what if you could', 691, 484)
        label(f, 'keep them?', 838, 567, GREEN, scale=pop(b-26))
    elif b < 32:
        label(f, 'say it', 510, 248)
        wave(f, b, 780, 162*pop(b-28.5), GREEN)
        label(f, 'out loud.', 1040, 426, GREEN, scale=pop(b-30))
    elif b < 36:
        f.paste(MINT, (0,0,W,H))
        wave(f, b, 1160, 78*min(1,36-b), GREEN)
        for i, (line,w) in enumerate([('“we had',365), ('ice cream',546), ('for breakfast.”',586)]):
            label(f, line, 535+i*144, w, GREEN if i==1 else INK, scale=pop(b-32-i*.8))
    elif b < 42:
        t = b-36
        f.paste(CREAM, (0,0,W,H))
        burst(f, t)
        label(f, 'gush gives you', 302, 445)
        label(f, 'a sticker', 429, 478, ORANGE, scale=pop(t-.65))
        stick(f, 'icecream', 360, 827, 505*pop(t), 26+8*exp(-t)*sin(t*9))
        label(f, 'for every memory.', 1254, 566, scale=pop(t-2))
    elif b < 46:
        label(f, 'tap your sticker.', 389, 531)
        t = b-42
        stick(f, 'icecream', 360, 753, 450-52*exp(-60*(t-.8)**2), 26)
        wave(f, b, 1047, 54*pop(t-.8), GREEN)
        label(f, 'play the day back.', 1223, 584, GREEN, scale=pop(t-1.05))
    elif b < 52:
        f.paste(MINT, (0,0,W,H))
        label(f, 'share the', 306, 373)
        label(f, 'sticker.', 448, 458, GREEN, scale=pop(b-46))
        # The same artwork lands next to a friend's reply.
        move = pop(b-47)
        if b > 48:
            reply = ImageDraw.Draw(f)
            top = int(816 + 65*(1-pop(b-48)))
            reply.rounded_rectangle((69,top,398,top+113), 55, fill=WHITE)
            reply.polygon([(77,top+76),(57,top+114),(149,top+105)], fill=WHITE)
            stick(f, 'laugh', 234, top+58, 208*pop(b-48), 19)
        stick(f, 'icecream', 360+112*move, 790-71*move, 396-60*move, 26+5*sin(b*2))
        label(f, 'on WhatsApp,', 1120, 437, scale=pop(b-47))
        label(f, 'iMessage,', 1210, 314, scale=pop(b-48))
        label(f, 'or your socials.', 1300, 470, scale=pop(b-49))
    elif b < 55.5:
        label(f, 'your voice', 703, 445)
        label(f, 'stays yours.', 850, 562, GREEN, scale=pop(b-53))
    else:
        for i, (name,x,y,w,angle) in enumerate([
            ('laugh',172,330,292,13), ('pasta',536,320,286,-9),
            ('day',203,1235,347,-8), ('hugs',545,1203,240,10)
        ]):
            stick(f, name, x, y, w*pop(b-55.5-i*.28), angle)
        label(f, 'keep the', 666, 425)
        label(f, 'feeling.', 852, 567, ORANGE, scale=pop(b-56.5), tilt=4)
    return f


if __name__ == '__main__':
    with tempfile.TemporaryDirectory() as tmp:
        audio = Path(tmp) / 'score.wav'
        write_score(audio)
        with subprocess.Popen([
            'ffmpeg', '-y', '-loglevel', 'error', '-f', 'rawvideo', '-pixel_format', 'rgb24',
            '-video_size', f'{W}x{H}', '-framerate', str(FPS), '-i', '-', '-i', str(audio),
            '-c:v', 'libx264', '-pix_fmt', 'yuv420p', '-crf', '18', '-maxrate', '1100k',
            '-bufsize', '2100k', '-c:a', 'aac', '-b:a', '144k', '-movflags', '+faststart',
            str(Path(tmp) / 'Welcome.mp4')
        ], stdin=subprocess.PIPE) as encoder:
            for n in range(BEATS*FPS//2):
                encoder.stdin.write(edit(n).tobytes())
        if encoder.returncode:
            raise SystemExit(encoder.returncode)
        (Path(tmp) / 'Welcome.mp4').replace(MOVIE)
