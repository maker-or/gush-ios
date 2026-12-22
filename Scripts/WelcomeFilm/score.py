"""120 BPM. A quieter reprise of the original theme with a half-time break. One beat = 12 frames."""
import wave
import numpy as np

BEATS = 56
RATE = 48000
TAU = np.pi * 2


def write_score(path):
    rng = np.random.default_rng(211)
    mix = np.zeros((BEATS * RATE // 2, 2))

    def place(beat, signal, pan=0):
        start = round(beat * RATE / 2)
        frames = mix[start:start + len(signal)]
        frames += signal[:len(frames), None] * np.array([1 - pan, 1 + pan])

    t = np.arange(RATE) / RATE
    noise = rng.normal(size=len(t))
    hiss = np.diff(noise, prepend=0)
    kick = np.sin(TAU * (49*t + 3.9*(1 - np.exp(-t*47)))) * np.exp(-10*t)
    clap = (noise + .4*np.sin(TAU*193*t)) * np.exp(-20*t)
    hat = hiss * np.exp(-52*t)
    for b in range(BEATS):
        if 24 <= b < 28:
            continue
        if b >= 8 and (b < 24 or b >= 32):
            place(b, kick * (.65 if b % 2 == 0 or b >= 36 else .28))
            if b % 2:
                for tap in (0, .022, .041):
                    place(b + tap, clap * .068)
            place(b + .5, .08 * hat, .3 if b % 2 else -.3)
            if b >= 16:
                place(b + .75, .046 * hat)
            # Short distorted bass hits on the offbeats.
            freq = [41.2, 49, 36.71, 32.7][(b // 4) % 4]
            phase = TAU * freq * t
            bass = np.tanh(2*np.sin(phase) + .8*np.sin(2*phase + 2*np.exp(-12*t)))
            for offset in ([.25, .75] if b % 4 == 3 else [.5]):
                place(b + offset, .37*bass*np.minimum(1, t*250)*np.exp(-10*t))
        if b % 4 == 0 or b in (2, 6, 10, 18, 22, 23, 38, 46, 54):
            # Pitch scoops and formants give the hook a chopped vocal quality.
            freq = [164.81, 164.81, 164.81, 196][(b // 2) % 4]
            phase = TAU * freq * (t + .0028 * (1 - np.exp(-92*t)) + .00025*np.sin(32*t))
            formant = 440 + 680*np.exp(-21*t)
            tone = sum(np.sin(phase*k)*(
                .19*np.exp(-((freq*k-formant)/210)**2)
                + .085*np.exp(-((freq*k-1850)/350)**2)
                + .035*np.exp(-((freq*k-3100)/210)**2))
                for k in range(1, 23))
            note = .27*np.tanh(2*tone)*np.minimum(1, t*280)*np.exp(-9*t)
            for echo in range(5):
                place(b + .75*echo, note * .45**echo, (-1)**echo * .23)
        if 8 <= b < 24 or b >= 36:
            # A gated, detuned saw stab answers the vocal. Double time on the last cut.
            for off in ([.25,.75] if b>=52 else [.5]):
                root = [82.41, 98, 73.42, 65.41][(b // 4) % 4]
                for detune in [-1, 1]:
                    cycles = (root*2 + detune)*t + .08*np.exp(-70*t)
                    saw = cycles % 1 - .5
                    gate = np.minimum(1,t*400)*np.exp(-16*t)
                    place(b+off, .18*saw*gate, .55*detune)
        if b >= 36:
            for i, f in enumerate([659.25, 987.77, 783.99, 587.33]):
                pluck = np.sin(TAU*f*t)*np.exp(-12*t)*np.minimum(1,t*220)
                place(b+i/4, .06*pluck, .65*(-1)**i)
    # Rising filtered static, then a tape stop and a beat of silence.
    for b in (6, 22, 34, 50):
        place(b, .046*hiss*t**3)
    place(24, .34*noise*np.exp(-15*t) + .6*np.sin(44*TAU*(1-np.exp(-4*t)))*np.exp(-6*t))
    for b in (26, 27, 36):
        place(b, .15*np.sin(TAU*740*t)*np.exp(-25*t))
    # Warm, slightly detuned electric keys widen after the break.
    chords = [(164.81,196,246.94,369.99), (130.81,196,246.94,293.66),
              (146.83,220,293.66,369.99), (123.47,185,246.94,293.66)]
    u = np.arange(2*RATE) / RATE
    for b in (*range(0,24,4), *range(28,BEATS,4)):
        for f in chords[(b//4) % len(chords)]:
            for detune in (-.45, .45):
                phase = TAU*(f+detune)*u
                key = np.sin(phase+.52*np.sin(phase*2)*np.exp(-3*u))
                envelope = (1-np.exp(-48*u))*np.exp(-1.4*u)*np.minimum(1, (2-u)*4)
                place(b, (.053 if b<24 else .086)*key*envelope, detune)
    mix[-4800:] *= np.linspace(1, 0, 4800)[:, None]
    with wave.open(str(path), 'wb') as out:
        out.setparams((2, 2, RATE, 0, 'NONE', ''))
        out.writeframes((np.tanh(mix*1.45)*21100).astype('<i2').tobytes())
