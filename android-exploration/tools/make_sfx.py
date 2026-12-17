#!/usr/bin/env python3
"""
Synthesises the coin moment's sound effects into app/src/main/res/raw/.
Every sound is made from scratch here (noise, sines, envelopes), so there are
no licensed samples, and any sound can be tuned by changing its numbers and
running this again:

    python3 tools/make_sfx.py

What each sound is for, and why it's sound and not haptics: FEEDBACK.md.
"""
import os
import wave

import numpy as np

SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "app", "src", "main", "res", "raw")
rng = np.random.default_rng(7)


def t_axis(seconds):
    return np.arange(int(seconds * SR)) / SR


def noise(seconds):
    return rng.uniform(-1, 1, int(seconds * SR))


def lowpass(x, hz):
    a = np.exp(-2 * np.pi * hz / SR)
    y = np.empty_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc = (1 - a) * v + a * acc
        y[i] = acc
    return y


def highpass(x, hz):
    return x - lowpass(x, hz)


def bandpass(x, lo, hi):
    return lowpass(highpass(x, lo), hi)


def sweep(f0, f1, seconds, curve="exp"):
    """Sine whose pitch glides from f0 to f1."""
    t = t_axis(seconds)
    u = t / seconds
    f = f0 * (f1 / f0) ** u if curve == "exp" else f0 + (f1 - f0) * u
    return np.sin(2 * np.pi * np.cumsum(f) / SR)


def decay(seconds, tau, attack=0.002):
    t = t_axis(seconds)
    env = np.exp(-t / tau)
    a = int(attack * SR)
    if a > 0:
        env[:a] *= np.linspace(0, 1, a)
    return env


def place(dst, src, at, gain=1.0):
    i = int(at * SR)
    n = min(len(src), len(dst) - i)
    if n > 0:
        dst[i:i + n] += src[:n] * gain


def bloop(f0, f1, length, tau):
    """A bubble or drop: a short sine gliding in pitch, dying fast."""
    return sweep(f0, f1, length) * decay(length, tau)


def metal(freqs, amps, taus, seconds):
    """Inharmonic partials with separate decays: struck metal."""
    t = t_axis(seconds)
    out = np.zeros_like(t)
    for f, a, tau in zip(freqs, amps, taus):
        # a slightly detuned twin makes the shimmer of a real coin
        out += a * np.exp(-t / tau) * (np.sin(2 * np.pi * f * t) + 0.35 * np.sin(2 * np.pi * f * 1.004 * t))
    return out


def make_loop(x, fade=0.25):
    """Crossfade the tail into the head so it loops without a click."""
    n = int(fade * SR)
    head, body, tail = x[:n], x[n:-n], x[-n:]
    ramp = np.linspace(0, 1, n)
    return np.concatenate([tail * (1 - ramp) + head * ramp, body])


def write(name, x, peak_db=-1.0, gain=None):
    """Normalise to `peak_db`, or scale by a fixed `gain` (to keep sounds that join at the same level)."""
    x = x * gain if gain is not None else x / (np.max(np.abs(x)) + 1e-9) * 10 ** (peak_db / 20)
    os.makedirs(OUT, exist_ok=True)
    with wave.open(os.path.join(OUT, f"sfx_{name}.wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())
    print(f"sfx_{name}.wav  {len(x) / SR:.2f}s")


# ---- Pour (loop): a stream of liquid falling, airy hiss with small bubbles.
def pour_loop():
    secs = 2.25
    x = bandpass(noise(secs), 700, 3200) * 0.5
    # slow surges so it isn't a flat hiss
    x *= 0.75 + 0.25 * np.sin(2 * np.pi * 1.3 * t_axis(secs)) * np.sin(2 * np.pi * 0.7 * t_axis(secs) + 1)
    for _ in range(int(secs * 22)):
        f = rng.uniform(380, 950)
        place(x, bloop(f, f * 1.8, 0.05, 0.015), rng.uniform(0, secs - 0.06), rng.uniform(0.15, 0.35))
    return make_loop(x)


# ---- Space pour (loop + reverb tail): the twisted beam of stars falling in.
# Tried and cut: a chord with bell twinkles (cartoonish), then noise with
# crackle (sounded like pouring sand: any grainy noise does). So this is made
# only of smooth tones: a deep swell, a slowly phasing hum, and a soft "air"
# pad of many quiet tones instead of noise. Every tone fits whole cycles in the
# loop, so it repeats with no seam; the player raises its pitch and volume as
# the head speeds up. It sits in a big reverb: the loop carries the reverb's
# steady wash, and a separate tail is played when the pour stops, so the space
# keeps ringing into the impact.
def space_pour_dry():
    secs = 2.0
    t = t_axis(secs)

    def tone(f, phase=0.0):
        return np.sin(2 * np.pi * f * t + phase)

    def breathe(rate, depth=0.35):
        return 1 - depth + depth * np.sin(2 * np.pi * rate * t + rng.uniform(0, 6.28))

    swell = (tone(55) + 0.7 * tone(55.5, 1.0)) * breathe(0.5, 0.25)
    # octave pairs a hair apart: they drift in and out of phase, a slow sweep
    hum = (tone(110) + tone(110.5, 0.4) + 0.6 * tone(220) + 0.6 * tone(221, 2.0)) * breathe(1.0, 0.2)
    # air: many quiet tones spread 300-1600 Hz, each breathing on its own; dense
    # enough to read as a soft rush, smooth because there's no noise in it
    air = np.zeros_like(t)
    for _ in range(48):
        f = round(rng.uniform(300, 1600) * 2) / 2
        air += (300 / f) * tone(f, rng.uniform(0, 6.28)) * breathe(rng.choice([0.5, 1.0, 1.5, 2.0]), 0.8)
    air /= 48 ** 0.5
    return swell * 0.5 + hum * 0.35 + air * 0.55


def reverb_ir(seconds=3.0, rt60=2.6, predelay=0.035):
    """A big, dark space: a few early reflections, then a smooth decaying wash that darkens as it fades."""
    t = t_axis(seconds)
    env = np.exp(-6.9 * t / rt60)
    bright = lowpass(noise(seconds), 4000)
    dark = lowpass(noise(seconds), 900)
    mixing = np.minimum(t / 1.2, 1)  # high end dies first
    ir = (bright * (1 - mixing) + dark * mixing * 1.8) * env
    for at, g in [(0.011, 0.5), (0.019, -0.35), (0.027, 0.3), (0.041, -0.22)]:
        ir[int(at * SR)] += g * 8
    ir = np.concatenate([np.zeros(int(predelay * SR)), ir])
    return ir / np.sqrt(np.sum(ir ** 2))


def convolve(x, ir):
    n = len(x) + len(ir) - 1
    size = 1 << (n - 1).bit_length()
    return np.fft.irfft(np.fft.rfft(x, size) * np.fft.rfft(ir, size), size)[:n]


def space_pour():
    """Returns (seamless loop with reverb, the reverb tail after the pour stops)."""
    dry = space_pour_dry()
    ir = reverb_ir()
    period = len(dry)
    reps = int(np.ceil(len(ir) / period)) + 2
    wet = convolve(np.tile(dry, reps), ir)
    steady = wet[(reps - 1) * period: reps * period]  # the wash once the space is full
    tail = wet[reps * period:]  # the space ringing on after the input stops
    mix = 0.55
    loop = dry * (1 - mix * 0.5) + steady * mix
    tail = tail * mix
    tail *= np.minimum(1, np.linspace(40, 0, len(tail)))  # no click at the very end
    return loop, tail


# ---- Churn (loop): the pour hammering the puddle; lower, thicker, denser.
def churn_loop():
    secs = 2.25
    t = t_axis(secs)
    x = lowpass(noise(secs), 1400) * 0.9
    x *= 0.65 + 0.35 * np.abs(np.sin(2 * np.pi * 5.5 * t + np.sin(2 * np.pi * 1.7 * t)))
    x += lowpass(noise(secs), 120) * 1.6  # body
    for _ in range(int(secs * 70)):
        f = rng.uniform(160, 520)
        place(x, bloop(f, f * 2.2, 0.07, 0.022), rng.uniform(0, secs - 0.08), rng.uniform(0.2, 0.5))
    return make_loop(x)


# ---- Impact: a deep thump that drops in pitch, a crack on top, a splash tail.
def impact():
    secs = 1.3
    x = sweep(120, 36, secs) * decay(secs, 0.28, attack=0.001) * 1.2
    crack = highpass(noise(0.012), 2500) * decay(0.012, 0.004, attack=0)
    place(x, crack, 0, 0.9)
    splash = bandpass(noise(0.9), 500, 5000) * decay(0.9, 0.22, attack=0.008)
    place(x, splash, 0.005, 0.7)
    for _ in range(14):
        f = rng.uniform(300, 900)
        place(x, bloop(f, f * 2, 0.06, 0.02), rng.uniform(0.03, 0.5), rng.uniform(0.1, 0.25))
    return x


# ---- Patter: a spray of droplets landing, a few tiny bright plinks.
def patter():
    secs = 0.4
    x = np.zeros(int(secs * SR))
    for k in range(6):
        f = rng.uniform(1100, 2300)
        place(x, bloop(f, f * 1.6, 0.03, 0.008), rng.uniform(0.0, 0.3), 1 - k * 0.1)
    return x


# ---- Gurgle: the pour's last swallow as it cuts off.
def gurgle():
    secs = 0.7
    x = lowpass(noise(secs), 900) * decay(secs, 0.12) * 0.5
    for k, at in enumerate([0.0, 0.09, 0.16, 0.24]):
        f = 210 + k * 40
        place(x, bloop(f, f * 2.4, 0.09, 0.03), at, 1 - k * 0.18)
    return x


# ---- Tumble: the coin spinning down inside the tail; pings getting closer, a rising whoosh.
def tumble():
    secs = 0.5
    t = t_axis(secs)
    x = bandpass(noise(secs), 900, 4000) * (t / secs) ** 2 * 0.35
    ping = metal([2400, 3720, 5910], [1, 0.6, 0.35], [0.03, 0.025, 0.02], 0.08)
    at = 0.02
    k = 0
    while at < secs - 0.05:
        place(x, ping, at, 0.25 + 0.6 * at / secs)
        at += max(0.035, 0.09 - k * 0.008)
        k += 1
    return x


# ---- Plip: the coin dropping into the puddle; a water-drop bloop.
def plip():
    secs = 0.3
    x = bloop(480, 1500, secs, 0.06)
    place(x, highpass(noise(0.05), 2000) * decay(0.05, 0.012), 0.0, 0.35)
    return x


# ---- Clink: the payoff. The coin lands; struck metal ringing out.
def clink():
    secs = 1.8
    x = metal(
        [1870, 2980, 4410, 5920, 7700],
        [1.0, 0.62, 0.45, 0.3, 0.16],
        [0.85, 0.6, 0.42, 0.28, 0.18],
        secs,
    )
    place(x, highpass(noise(0.004), 3000), 0, 0.8)  # the contact click
    # the squash rebound: a second, softer touch
    place(x, metal([1870, 2980, 4410], [1, 0.6, 0.4], [0.3, 0.2, 0.15], 0.6), 0.21, 0.28)
    return x


# ---- Sparkle: the shine ticks; three quick bell notes rising, ringing out in
# a reverb so they hang in the air instead of stopping short.
def sparkle():
    secs = 1.0
    x = np.zeros(int(secs * SR))
    for k, f in enumerate([1318.5, 1661.2, 1975.5]):  # E6, G#6, B6
        bell = metal([f, f * 2.76, f * 5.4], [1, 0.35, 0.12], [0.45, 0.2, 0.08], 0.8)
        place(x, bell, 0.075 * k, 0.7 + 0.15 * k)
    wet = convolve(x, reverb_ir(seconds=2.2, rt60=1.8, predelay=0.025))
    out = np.concatenate([x, np.zeros(len(wet) - len(x))]) * 0.75 + wet * 0.6
    out *= np.minimum(1, np.linspace(30, 0, len(out)))  # no click at the very end
    return out


# ---- Lap: ripples running out; a soft low wash.
def lap():
    secs = 1.0
    t = t_axis(secs)
    env = np.minimum(t / 0.15, 1) * np.exp(-np.maximum(t - 0.15, 0) / 0.3)
    return lowpass(noise(secs), 600) * env


# ==== The seal: the chest's front closing over the screen, the lock, the clock winding up ====

# ---- Seal slam: the halves meeting like two metal plates slapped flat together. A sharp, bright
# crack of contact; the plates' dense inharmonic ring, choked fast because they're pressed together;
# a little low body; and the tiny second slap as they bounce once and settle.
def plate_slap(secs, ring):
    x = np.zeros(int(secs * SR))
    place(x, highpass(noise(0.004), 1800) * decay(0.004, 0.0012, attack=0), 0, 1.0)
    modes = rng.uniform(700, 6500, 26)
    amps = 1 / (1 + modes / 1500)
    x += metal(modes, amps, ring * (1800 / modes) ** 0.5, secs) * 0.25
    t = t_axis(secs)
    x += np.sin(2 * np.pi * 210 * t) * np.exp(-t / 0.025) * 0.5
    return x


def seal_slam():
    secs = 0.6
    x = plate_slap(secs, 0.05)
    place(x, plate_slap(0.3, 0.025), 0.018, 0.3)  # the bounce
    x *= np.minimum(1, np.linspace(40, 0, len(x)))  # no click at the end
    return x


# ---- Lock: the lock landing on the wood and catching. A bright metal clack, its body ringing
# briefly, a small low knock through the wood, and the latch seating a beat later.
def seal_lock():
    secs = 0.7
    x = np.zeros(int(secs * SR))
    place(x, highpass(noise(0.006), 2500) * decay(0.006, 0.0015, attack=0), 0, 0.9)
    place(x, metal([1240, 2690, 4130, 6020], [1, 0.7, 0.4, 0.2], [0.09, 0.06, 0.04, 0.025], 0.4), 0.0, 0.8)
    t = t_axis(0.25)
    place(x, np.sin(2 * np.pi * 150 * t) * np.exp(-t / 0.04), 0.0, 0.7)
    # the latch: a smaller, higher click
    place(x, highpass(noise(0.004), 3000) * decay(0.004, 0.001, attack=0), 0.075, 0.55)
    place(x, metal([2950, 5300], [1, 0.4], [0.03, 0.02], 0.1), 0.075, 0.35)
    return x


# ---- Settle: the view pulling back and the chest coming to rest in its place. A warm chord
# (D, A, D, F#) swells in as it moves (pitched where a phone speaker can play it: anything much
# under 300 Hz it simply drops), its pitch gliding up a touch to land true just as the chest
# stops, with a soft round thum underneath at that moment; then it rings out in a small warm room.
def seal_settle(move=1.3, ring=1.1):
    secs = move + ring
    t = t_axis(secs)
    # 3% flat at the start, in tune once it has landed
    glide = 1 - 0.03 * (1 - np.minimum(t / move, 1)) ** 2
    swell = np.where(t < move, (t / move) ** 2.2, np.exp(-(t - move) / 0.45))
    x = np.zeros_like(t)
    for f, a in [(293.66, 1.0), (440.0, 0.8), (587.33, 0.6), (739.99, 0.35), (880.0, 0.25)]:
        for detune in (1.0, 1.003):
            x += a * np.sin(2 * np.pi * np.cumsum(f * detune * glide) / SR)
    x = lowpass(x, 2400) * swell
    # the thum as it comes to rest: soft, round, no crack
    tt = t_axis(0.6)
    thum = (sweep(330, 220, 0.6) + 0.4 * np.sin(2 * np.pi * 587.33 * tt)) * decay(0.6, 0.1, attack=0.01)
    place(x, thum, move - 0.01, 1.6)
    wet = convolve(x, reverb_ir(seconds=1.6, rt60=1.1, predelay=0.02))
    out = np.concatenate([x, np.zeros(len(wet) - len(x))]) * 0.8 + wet * 0.3
    out *= np.minimum(1, np.linspace(30, 0, len(out)))
    return out


# ---- Wind: one click of the clock winding up to two hours; played many times, faster then slower.
def seal_wind():
    secs = 0.05
    x = highpass(noise(0.003), 2500) * decay(0.003, 0.0008, attack=0)
    x = np.concatenate([x, np.zeros(int(secs * SR) - len(x))])
    place(x, metal([3300, 5200], [1, 0.4], [0.012, 0.008], 0.04), 0, 0.6)
    return x


# ---- Set: the clock wound, the time set. Two soft wooden mallet notes, rising, in a small room.
def seal_set():
    secs = 1.2
    x = np.zeros(int(secs * SR))
    for k, f in enumerate([783.99, 1174.66]):  # G5, D6
        t = t_axis(0.8)
        note = (np.sin(2 * np.pi * f * t) * np.exp(-t / 0.22)
                + 0.25 * np.sin(2 * np.pi * f * 3.93 * t) * np.exp(-t / 0.05))
        place(x, note, 0.09 * k, 0.8 + 0.2 * k)
    wet = convolve(x, reverb_ir(seconds=1.4, rt60=0.9, predelay=0.015))
    out = np.concatenate([x, np.zeros(len(wet) - len(x))]) * 0.8 + wet * 0.35
    out *= np.minimum(1, np.linspace(30, 0, len(out)))
    return out


def plaza_impact():
    t = t_axis(1.1)
    grit = np.random.default_rng(51).uniform(-1, 1, len(t))
    low = sweep(182, 36, 1.1) * decay(1.1, 0.105)
    strike = metal([324, 513, 912, 2200], [.36, .22, .13, .09], [.3, .21, .15, .06], 1.1)
    return low + strike + grit * decay(1.1, 0.032)


def launch():
    # The charged harmonic snaps down into the pour, with a short rush of air.
    t = t_axis(0.43)
    air = np.random.default_rng(42).uniform(-1, 1, len(t))
    tone = sweep(353, 92, 0.43) + 0.38 * sweep(706, 184, 0.43)
    rush = bandpass(air, 380, 3500) * (1 - np.exp(-t / 0.018))
    return np.minimum(t / 0.003, 1) * (tone * np.exp(-t / 0.083) + 2.1 * rush * np.exp(-t / 0.09))


def charge_loop():
    # Integer cycles for a seamless loop. Upper partials carry the low hum on phone speakers.
    t = t_axis(1.0)
    return sum(g * np.sin(2 * np.pi * hz * t) for hz, g in
               [(91, 1), (182, .65), (273, .45), (276, .23), (455, .16), (728, .08)])


def podium_burn_loop():
    # Plasma beam hammering stone: deep roaring low-mid thrust + bright corona sizzle, distinct from charge_loop.
    secs = 1.6
    t = t_axis(secs)
    throb = 0.72 + 0.28 * np.sin(2 * np.pi * 6.25 * t + 0.6 * np.sin(2 * np.pi * 2.5 * t))
    body = lowpass(noise(secs), 520) * throb * 1.45
    rumble = (np.sin(2 * np.pi * 62.5 * t) * 0.55 + np.sin(2 * np.pi * 125.0 * t) * 0.45) * throb * 0.55
    sizzle = bandpass(noise(secs), 1600, 5200) * (0.45 + 0.55 * np.abs(np.sin(2 * np.pi * 9.375 * t))) * 0.42
    x = body + rumble + sizzle
    for _ in range(int(secs * 28)):
        f = rng.uniform(520, 1450)
        place(x, bloop(f, f * 0.62, 0.045, 0.014), rng.uniform(0, secs - 0.05), rng.uniform(0.10, 0.24))
    return make_loop(x)


if __name__ == "__main__":
    write("plaza_impact", plaza_impact(), -1)
    write("launch", launch(), -2)
    write("charge_loop", charge_loop(), -3)
    write("podium_burn_loop", podium_burn_loop(), -2)
    write("pour_loop", pour_loop(), -4)
    loop, tail = space_pour()
    g = 10 ** (-3 / 20) / max(np.max(np.abs(loop)), np.max(np.abs(tail)))
    write("pour_space_loop", loop, gain=g)
    write("pour_space_tail", tail, gain=g)
    write("churn_loop", churn_loop(), -2)
    write("impact", impact(), -0.5)
    write("patter", patter(), -6)
    write("gurgle", gurgle(), -4)
    write("tumble", tumble(), -5)
    write("plip", plip(), -3)
    write("clink", clink(), -0.5)
    write("sparkle", sparkle(), -5)
    write("lap", lap(), -9)
    write("seal_slam", seal_slam(), -0.1)
    write("seal_lock", seal_lock(), -1.5)
    write("seal_settle", seal_settle(), -4)
    write("seal_wind", seal_wind(), -9)
    write("seal_set", seal_set(), -5)
