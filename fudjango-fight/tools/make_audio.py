#!/usr/bin/env python3
"""Generates all FUJANGO FIGHT 3D sounds and music (original, procedural) as WAV files."""
import numpy as np, wave, os, sys

SR = 22050
OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(7)

def save(name, x, sr=SR):
    x = np.asarray(x, dtype=np.float64)
    peak = np.max(np.abs(x)) or 1.0
    x = x / peak * 0.89
    d = (x * 32767).astype('<i2').tobytes()
    with wave.open(os.path.join(OUT, name + '.wav'), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr); w.writeframes(d)

def t(dur): return np.arange(int(dur * SR)) / SR
def env(n, a=0.005, r=0.1, curve=4.0):
    tt = np.arange(n) / SR
    e = np.minimum(1.0, tt / max(a, 1e-4)) * np.exp(-tt / max(r, 1e-4) * (curve / 4))
    return e
def noise(n): return rng.uniform(-1, 1, n)
def lowpass(x, k):
    a = np.exp(-2 * np.pi * k / SR); y = np.zeros_like(x); s = 0.0
    for i in range(len(x)):
        s = (1 - a) * x[i] + a * s; y[i] = s
    return y
def sweep(f0, f1, dur, wave_fn=np.sin):
    tt = t(dur); f = np.linspace(f0, f1, len(tt)); ph = 2 * np.pi * np.cumsum(f) / SR
    return wave_fn(ph)
def sq(ph): return np.sign(np.sin(ph))

# ---------------- SFX ----------------
n = int(0.22 * SR)
save('punch', lowpass(noise(n), 1800) * env(n, 0.001, 0.04) * 1.3 + sweep(160, 50, 0.22) * env(n, 0.001, 0.06))
n = int(0.3 * SR)
save('kick', lowpass(noise(n), 1200) * env(n, 0.001, 0.05) + sweep(120, 35, 0.3) * env(n, 0.001, 0.1) * 1.4)
n = int(0.25 * SR)
tt = t(0.25)
save('block', (np.sin(2*np.pi*1450*tt) * 0.6 + np.sin(2*np.pi*2210*tt) * 0.4) * env(n, 0.001, 0.05) + lowpass(noise(n), 4000) * env(n, 0.001, 0.015))
n = int(0.35 * SR)
w = noise(n); w = lowpass(w, 2500) - lowpass(w, 500)
save('whoosh', w * np.sin(np.linspace(0, np.pi, n)) ** 2)
n = int(0.9 * SR)
save('special', sweep(220, 880, 0.9, sq) * 0.35 * env(n, 0.02, 0.5) + sweep(330, 1320, 0.9) * 0.5 * env(n, 0.02, 0.5) + lowpass(noise(n), 3000) * 0.2 * env(n, 0.001, 0.3))
n = int(1.4 * SR)
save('ko', sweep(90, 28, 1.4) * env(n, 0.002, 0.7) * 1.5 + lowpass(noise(n), 600) * env(n, 0.002, 0.4))
# round bell
n = int(1.6 * SR); tt = t(1.6)
bell = sum(np.sin(2*np.pi*f*tt) * a for f, a in [(523, 1), (1046, .5), (1568, .3), (2637, .15)])
save('bell', bell * env(n, 0.001, 0.6))
n = int(0.08 * SR); tt = t(0.08)
save('click', np.sin(2*np.pi*900*tt) * env(n, 0.001, 0.02))
# lightning crackle
n = int(0.6 * SR)
cr = noise(n) * (rng.uniform(0, 1, n) > 0.85)
save('thunder', lowpass(cr, 5000) * env(n, 0.001, 0.25) + sweep(70, 30, 0.6) * env(n, 0.001, 0.3))
# crowd cheer
n = int(2.5 * SR)
c = lowpass(noise(n), 1400) - lowpass(noise(n), 250)
mod = 1 + 0.3 * np.sin(2*np.pi*3*t(2.5)) * noise(1)[0]
save('crowd', c * mod * np.sin(np.linspace(0, np.pi, n)) ** 0.6)
# meow (Fujango's battle cry)
n = int(0.6 * SR); tt = t(0.6)
f = 500 + 350 * np.sin(np.pi * np.linspace(0, 1, n)) ** 0.7
ph = 2 * np.pi * np.cumsum(f) / SR
m = np.sin(ph) + 0.5 * np.sin(2 * ph) + 0.25 * np.sin(3 * ph)
save('meow', m * np.sin(np.linspace(0, np.pi, n)) ** 0.5)
# hawk screech (Carcará)
n = int(0.7 * SR)
f = 2200 - 900 * np.linspace(0, 1, n) ** 2
ph = 2 * np.pi * np.cumsum(f + 60 * np.sin(2*np.pi*30*t(0.7))) / SR
save('screech', (np.sin(ph) + 0.3 * np.sin(2.01*ph)) * env(n, 0.03, 0.35) + 0.15 * lowpass(noise(n), 6000) * env(n, 0.01, 0.2))

# ---------------- MUSIC (baião / forró style, original) ----------------
def make_track(bpm, bars, melody, chords, name, intensity=1.0):
    beat = 60 / bpm; total = bars * 4 * beat
    N = int(total * SR); out = np.zeros(N)
    def add(sig, start):
        s = int(start * SR); e = min(N, s + len(sig))
        if s < N: out[s:e] += sig[:e - s]
    # zabumba: low drum on beat 1 and the 'and' of 2 ; bacalhau (rim) on offbeats
    for b in range(bars):
        t0 = b * 4 * beat
        for pos, amp in [(0, 1.0), (1.5, 0.8), (2, 0.5), (3.5, 0.7)]:
            k = sweep(95, 45, 0.25) * env(int(0.25*SR), 0.002, 0.08); add(k * amp * 0.9, t0 + pos * beat)
        for pos in [1, 3]:
            r = lowpass(noise(int(0.06*SR)), 5000) * env(int(0.06*SR), 0.001, 0.015); add(r * 0.35, t0 + pos * beat)
        # triangle 8ths with accent pattern
        for i in range(8):
            open_ = i % 2 == 1
            dur = 0.18 if open_ else 0.05
            tt = t(dur)
            tri = (np.sin(2*np.pi*4200*tt) + np.sin(2*np.pi*6100*tt) * 0.6) * env(len(tt), 0.001, 0.08 if open_ else 0.015)
            add(tri * (0.12 if open_ else 0.07) * intensity, t0 + i * beat / 2)
    # bass + accordion chords
    notes = {'C':0,'D':2,'E':4,'F':5,'G':7,'A':9,'Bb':10,'B':11}
    def hz(nm, octv): return 440 * 2 ** ((notes[nm] - 9) / 12 + (octv - 4))
    for b in range(bars):
        root, kind = chords[b % len(chords)]
        t0 = b * 4 * beat
        for pos in [0, 1.5, 2, 3.5]:
            tt = t(beat * 0.45); f = hz(root, 2)
            bs = (np.sin(2*np.pi*f*tt) + 0.3*np.sin(4*np.pi*f*tt)) * env(len(tt), 0.005, 0.2)
            add(bs * 0.45, t0 + pos * beat)
        third = 4 if kind == 'M' else 3
        fs = [hz(root, 4) * 2 ** (s / 12) for s in (0, third, 7)]
        for pos in [0.5, 1.5, 2.5, 3.5]:
            tt = t(beat * 0.35)
            ch = sum(np.sign(np.sin(2*np.pi*f*tt)) * 0.5 + np.sin(2*np.pi*f*1.003*tt) for f in fs)
            add(lowpass(ch, 2500) * env(len(tt), 0.01, 0.15) * 0.10, t0 + pos * beat)
    # accordion melody (square + detuned saw, vibrato)
    tcur = 0.0
    for nm, octv, dur in melody:
        d = dur * beat
        if nm != 'R':
            tt = t(d * 0.95); f = hz(nm, octv) * (1 + 0.006 * np.sin(2*np.pi*5.5*tt))
            ph = 2*np.pi*np.cumsum(f)/SR
            v = np.sign(np.sin(ph)) * 0.35 + (2 * ((ph / (2*np.pi) * 1.004) % 1) - 1) * 0.35 + np.sin(ph) * 0.4
            a = np.minimum(1, tt / 0.02) * np.minimum(1, (d * 0.95 - tt) / 0.04)
            add(lowpass(v, 3200) * a * 0.32, tcur)
        tcur += d
    save(name, out)

# Melody in G mixolydian (baião flavor). Each tuple: note, octave, beats
A = [('G',4,1),('B',4,.5),('D',5,.5),('F',5,1),('E',5,.5),('D',5,.5),
     ('C',5,1),('E',5,.5),('D',5,.5),('B',4,1.5),('R',4,.5),
     ('G',4,.5),('A',4,.5),('B',4,.5),('C',5,.5),('D',5,1),('F',5,1),
     ('E',5,.5),('D',5,.5),('C',5,.5),('B',4,.5),('G',4,2)]
B = [('D',5,.5),('D',5,.5),('F',5,1),('D',5,.5),('C',5,.5),('B',4,1),
     ('C',5,.5),('C',5,.5),('E',5,1),('C',5,.5),('B',4,.5),('A',4,1),
     ('B',4,.5),('D',5,.5),('G',5,1),('F',5,.5),('E',5,.5),('D',5,1),
     ('C',5,.5),('B',4,.5),('A',4,.5),('F',4,.5),('G',4,2)]
mel = A + B + A + B
chords = [('G','M'),('F','M'),('C','M'),('G','M')]
make_track(128, 16, mel, chords, 'music_menu', 0.8)
mel2 = (A + B) * 3
make_track(150, 24, mel2, [('G','M'),('G','M'),('F','M'),('D','m')], 'music_fight', 1.2)
# victory jingle
make_track(140, 2, [('G',4,.5),('B',4,.5),('D',5,.5),('G',5,1.5),('F',5,.5),('G',5,4.5)], [('G','M')], 'jingle_win')
make_track(90, 2, [('D',5,1),('C',5,1),('Bb',4,1),('A',4,1),('G',4,4)], [('G','m')], 'jingle_lose')
print('ok', sorted(os.listdir(OUT)))
