"""Original 120 BPM score for the welcome film. One beat = 12 frames."""
import wave
import numpy as np

RATE = 48000
TAU = np.pi * 2


def write_score(path):
    rng = np.random.default_rng(211)
    mix = np.zeros((20 * RATE, 2))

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
    for b in range(40):
        if 24 <= b < 28:
            continue
        if b >= 8 and (b < 24 or b >= 32):
            place(b, kick * .86)
            if b % 2:
                for tap in (0, .022, .041):
                    place(b + tap, clap * .095)
            place(b + .5, .12 * hat, .3 if b % 2 else -.3)
            if b >= 16:
                place(b + .75, .046 * hat)
            # Short distorted bass hits on the offbeats.
            freq = [41.2, 49, 36.71, 32.7][(b // 4) % 4]
            phase = TAU * freq * t
            bass = np.tanh(2*np.sin(phase) + .8*np.sin(2*phase + 2*np.exp(-12*t)))
            for offset in ([.25, .75] if b % 4 == 3 else [.5]):
                place(b + offset, .37*bass*np.minimum(1, t*250)*np.exp(-10*t))
        if b % 2 == 0 or b in (19, 23, 35, 37, 39):
            # Pitch scoops and formants give the hook a chopped vocal quality.
            freq = [164.81, 164.81, 164.81, 196][(b // 2) % 4]
            phase = TAU * freq * (t + .0028 * (1 - np.exp(-92*t)) + .00025*np.sin(32*t))
            formant = 440 + 680*np.exp(-21*t)
            tone = sum(np.sin(phase*k)*(
                .19*np.exp(-((freq*k-formant)/210)**2)
                + .085*np.exp(-((freq*k-1850)/350)**2)
                + .035*np.exp(-((freq*k-3100)/210)**2))
                for k in range(1, 23))
            note = .49*np.tanh(2*tone)*np.minimum(1, t*280)*np.exp(-9*t)
            for echo in range(5):
                place(b + .75*echo, note * .45**echo, (-1)**echo * .23)
        if 8 <= b < 24 or b >= 32:
            # A gated, detuned saw stab answers the vocal. Double time on the last cut.
            for off in ([.25,.75] if b>=36 else [.5]):
                root = [82.41, 98, 73.42, 65.41][(b // 4) % 4]
                for detune in [-1, 1]:
                    cycles = (root*2 + detune)*t + .08*np.exp(-70*t)
                    saw = cycles % 1 - .5
                    gate = np.minimum(1,t*400)*np.exp(-16*t)
                    place(b+off, .18*saw*gate, .55*detune)
        if b >= 32:
            for i, f in enumerate([659.25, 987.77, 783.99, 587.33]):
                pluck = np.sin(TAU*f*t)*np.exp(-12*t)*np.minimum(1,t*220)
                place(b+i/4, .095*pluck, .65*(-1)**i)
    # Rising filtered static, then a tape stop and a beat of silence.
    for b in (6, 22, 30, 38):
        place(b, .085*hiss*t**3)
    place(24, .34*noise*np.exp(-15*t) + .6*np.sin(44*TAU*(1-np.exp(-4*t)))*np.exp(-6*t))
    for b in (26, 27):
        place(b, .15*np.sin(TAU*740*t)*np.exp(-25*t))
    for b, chord in [(28, [164.81, 196, 246.94]), (32, [130.81, 196, 246.94]),
                     (36, [146.83, 220, 293.66])]:
        u = np.arange(2*RATE) / RATE
        for f in chord:
            for detune in (-.6, .6):
                place(b, .085*np.sin(TAU*(f+detune)*u)*np.sin(np.pi*u/2)**.5, detune)
    mix[-4800:] *= np.linspace(1, 0, 4800)[:, None]
    with wave.open(str(path), 'wb') as out:
        out.setparams((2, 2, RATE, 0, 'NONE', ''))
        out.writeframes((np.tanh(mix*1.45)*21100).astype('<i2').tobytes())
