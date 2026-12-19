"""Músicas originais do jogo (sintetizadas aqui, sem amostras de terceiros).
Cada cenário do mundo tem o seu tema com instrumentos do país; mais abertura, menu e luta.
Saída: assets/audio/<nome>.ogg (loop). Uso: python3 tools/make_music.py [nomes...]"""
import os, subprocess, sys, tempfile
import numpy as np

SR = 32000
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "audio")
NOTE = {"C": 0, "C#": 1, "Db": 1, "D": 2, "D#": 3, "Eb": 3, "E": 4, "F": 5, "F#": 6, "Gb": 6, "G": 7, "G#": 8, "Ab": 8, "A": 9, "A#": 10, "Bb": 10, "B": 11}


def hz(midi):
    return 440.0 * 2 ** ((midi - 69) / 12)


def m(name, octv):
    return 12 * (octv + 1) + NOTE[name]


def tt(d):
    return np.arange(int(d * SR)) / SR


def adsr(n, a=0.005, d=0.05, s=0.7, r=0.08):
    x = np.ones(n) * s
    na, nd, nr = int(a * SR), int(d * SR), int(r * SR)
    na = min(na, n); x[:na] = np.linspace(0, 1, na) if na else x[:na]
    e = min(n, na + nd); x[na:e] = np.linspace(1, s, e - na)
    if nr and n > nr:
        x[-nr:] *= np.linspace(1, 0, nr)
    return x


def lp(x, cut):
    """passa-baixa simples de 1 polo (vetorizado por convolução exponencial)"""
    a = np.exp(-2 * np.pi * cut / SR)
    from scipy.signal import lfilter
    return lfilter([1 - a], [1, -a], x)


def hp(x, cut):
    return x - lp(x, cut)


rng = np.random.default_rng(7)


def noise(n):
    return rng.uniform(-1, 1, n)


# ------------------------------------------------------------------ instrumentos
def pluck(f, d, bright=1.0, decay=3.0):
    """corda dedilhada (harmônicos que somem mais rápido nos agudos)"""
    t = tt(d)
    out = np.zeros_like(t)
    for k in range(1, 9):
        if f * k > SR / 2.2:
            break
        out += np.sin(2 * np.pi * f * k * t + k) / k ** (1.3 / bright) * np.exp(-t * decay * (1 + 0.45 * k))
    out[: int(0.002 * SR)] *= np.linspace(0, 1, int(0.002 * SR))
    return out * 0.8


def saw(ph):
    return 2 * ((ph / (2 * np.pi)) % 1) - 1


def square(ph, duty=0.5):
    return np.where((ph / (2 * np.pi)) % 1 < duty, 1.0, -1.0)


def lead(f, d, kind="saw", vib=0.006, rate=5.5, cut=3000, a=0.02, slide=0.0):
    t = tt(d)
    fr = f * (1 + vib * np.sin(2 * np.pi * rate * t) * np.minimum(1, t / 0.25))
    if slide:
        fr = fr * (1 + slide * np.exp(-t * 18))
    ph = 2 * np.pi * np.cumsum(fr) / SR
    if kind == "saw":
        v = saw(ph) * 0.6 + saw(ph * 1.005) * 0.4
    elif kind == "square":
        v = square(ph, 0.4) * 0.7
    elif kind == "flute":
        v = np.sin(ph) + 0.15 * np.sin(2 * ph) + lp(noise(len(t)), 2500) * 0.25
    elif kind == "brass":
        v = saw(ph) * np.minimum(1, t / 0.06) ** 0.5
    elif kind == "reed":   # acordeão / gaita
        v = square(ph, 0.3) * 0.5 + saw(ph * 1.004) * 0.4
    else:
        v = np.sin(ph)
    return lp(v, cut) * adsr(len(t), a, 0.08, 0.8, min(0.08, d * 0.3))


def kick(d=0.32, f0=110, f1=42):
    t = tt(d)
    f = f1 + (f0 - f1) * np.exp(-t * 28)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 9) * 1.2


def snare(d=0.22):
    t = tt(d)
    return (hp(noise(len(t)), 900) * 0.7 * np.exp(-t * 18) + np.sin(2 * np.pi * 190 * t) * 0.5 * np.exp(-t * 25))


def hat(d=0.05, open_=False):
    t = tt(0.2 if open_ else d)
    return hp(noise(len(t)), 6000) * np.exp(-t * (14 if open_ else 70)) * 0.5


def tom(f=120, d=0.4):
    t = tt(d)
    return np.sin(2 * np.pi * np.cumsum(f * (1 + 0.6 * np.exp(-t * 20))) / SR) * np.exp(-t * 7)


def gong(d=2.5):
    t = tt(d)
    v = sum(np.sin(2 * np.pi * f * t + i) * a for i, (f, a) in enumerate([(110, 1), (163, .6), (247, .5), (318, .4), (411, .3)]))
    return v * np.exp(-t * 1.6) * np.minimum(1, t / 0.01) * 0.5


def shaker(d=0.08):
    t = tt(d)
    return hp(noise(len(t)), 4000) * np.sin(np.pi * np.linspace(0, 1, len(t))) * 0.35


def bell(f, d=1.0):
    t = tt(d)
    return (np.sin(2 * np.pi * f * t) + 0.4 * np.sin(2 * np.pi * f * 2.76 * t) + 0.2 * np.sin(2 * np.pi * f * 5.4 * t)) * np.exp(-t * 4)


# ------------------------------------------------------------------ montagem
class Song:
    def __init__(self, bpm, bars):
        self.beat = 60 / bpm
        self.bars = bars
        self.N = int(bars * 4 * self.beat * SR)
        self.L = np.zeros(self.N); self.R = np.zeros(self.N)

    def add(self, sig, beat_pos, vol=1.0, pan=0.0):
        s = int(beat_pos * self.beat * SR)
        sig = sig * vol
        for buf, g in ((self.L, 1 - max(pan, 0)), (self.R, 1 + min(pan, 0))):
            idx = (np.arange(len(sig)) + s) % self.N   # o que passa do fim volta ao começo: loop sem emenda
            np.add.at(buf, idx, sig * g)

    def render(self, name, gain=0.9):
        st = np.stack([self.L, self.R], 1)
        # leve eco (ambiente)
        dl = int(self.beat * 0.75 * SR)
        st[dl:] += st[:-dl] * 0.18
        st = np.tanh(st / (np.abs(st).max() + 1e-9) * 1.6) * gain
        os.makedirs(OUT, exist_ok=True)
        with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as f:
            tmp = f.name
        import wave
        w = wave.open(tmp, "wb"); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((st * 32767).astype("<i2").tobytes()); w.close()
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", tmp, "-c:a", "libvorbis", "-q:a", "3", os.path.join(OUT, name + ".ogg")], check=True)
        os.remove(tmp)


def chord_notes(root, kind):
    iv = {"M": (0, 4, 7), "m": (0, 3, 7), "5": (0, 7, 12), "7": (0, 4, 7, 10), "m7": (0, 3, 7, 10), "sus": (0, 5, 7)}[kind]
    return [root + i for i in iv]


def melody_from(scale, prog, bars, rng_, motif_len=2, density=0.7, low=0, high=9):
    """Melodia com frases que se repetem (AABA): notas da escala, puxadas para as notas do acorde no tempo forte."""
    def phrase(seed):
        r = np.random.default_rng(seed)
        notes = []
        pos = 0.0
        idx = r.integers(low + 2, high - 2)
        while pos < motif_len * 4:
            dur = r.choice([0.5, 0.5, 1, 1, 1.5, 2] if density < 0.8 else [0.25, 0.5, 0.5, 0.5, 1])
            if r.random() < 0.12 and pos > 0:
                notes.append((None, pos, dur)); pos += dur; continue
            idx = int(np.clip(idx + r.choice([-2, -1, -1, 1, 1, 2, 3, -3]), low, high))
            notes.append((idx, pos, dur)); pos += dur
        return notes
    A = phrase(rng_ * 10 + 1); B = phrase(rng_ * 10 + 2)
    form = [A, A, B, A]
    out = []
    for i in range(bars // motif_len):
        for (idx, p, d) in form[i % 4]:
            if idx is None:
                continue
            bar = i * motif_len + int(p // 4)
            root, kind = prog[bar % len(prog)]
            deg = scale[idx % len(scale)] + 12 * (idx // len(scale))
            # no tempo forte, encaixa na nota do acorde mais próxima
            if p % 2 == 0:
                cn = [c % 12 for c in chord_notes(root, kind)]
                best = min(range(-2, 3), key=lambda k: (0 if (deg + k) % 12 in cn else 1, abs(k)))
                deg += best
            out.append((deg, i * motif_len * 4 + p, d))
    return out


# ================================================================== músicas
def title():
    s = Song(138, 32); key = m("A", 3)
    prog = [(key, "m"), (key - 4, "M"), (key - 2, "M"), (key - 5, "M")] * 2
    for b in range(32):
        r, k = prog[b % 8]
        for i in range(4):
            s.add(kick(), b * 4 + i, 0.9)
            if i % 2: s.add(snare(), b * 4 + i, 0.75)
            s.add(hat(), b * 4 + i + 0.5, 0.5, 0.3)
        if b % 4 == 3: s.add(tom(140), b * 4 + 3.5, 0.6, -0.3); s.add(tom(100), b * 4 + 3.75, 0.6, 0.3)
        # guitarra base (power chord distorcida, colcheias)
        for e in range(8):
            sig = sum(np.tanh(saw(2 * np.pi * np.cumsum(np.full(int(s.beat * 0.45 * SR), hz(n))) / SR) * 4) for n in (r, r + 7, r + 12))
            s.add(lp(sig, 2200) * adsr(len(sig), 0.003, 0.05, 0.6, 0.03), b * 4 + e * 0.5, 0.11, -0.25 if e % 2 else 0.25)
        s.add(lead(hz(r - 12), s.beat * 3.8, "saw", vib=0, cut=600), b * 4, 0.35)
    mel = melody_from([0, 2, 3, 5, 7, 8, 10], prog, 32, 11, density=0.6)
    for deg, p, d in mel:
        if p >= 32: s.add(lead(hz(key + 12 + deg), d * s.beat, "brass", cut=3500), p, 0.22, 0.1)
    s.render("music_title")


def menu():
    s = Song(118, 16); key = m("E", 3)
    prog = [(key, "m7"), (key + 5, "7"), (key + 3, "M"), (key + 5, "7")]
    for b in range(16):
        r, k = prog[b % 4]
        for i in range(4):
            s.add(kick(0.25), b * 4 + i, 0.75)
            if i % 2: s.add(snare(0.15), b * 4 + i, 0.5)
        for e in range(8): s.add(hat(), b * 4 + e * 0.5, 0.35 if e % 2 else 0.2, 0.3)
        for e, p in enumerate([0, 0.75, 1.5, 2, 2.75, 3.5]):
            s.add(lead(hz(r - 12 + (7 if e == 3 else 0)), s.beat * 0.4, "square", vib=0, cut=900), b * 4 + p, 0.3)
        for p in (0.5, 1.5, 2.5, 3.5):
            for n in chord_notes(r + 12, k):
                s.add(pluck(hz(n), s.beat * 0.4, 1.4, 9), b * 4 + p, 0.08, -0.3)
    for deg, p, d in melody_from([0, 2, 3, 5, 7, 9, 10], prog, 16, 3, density=0.85):
        s.add(lead(hz(key + 12 + deg), d * s.beat, "square", cut=2800), p, 0.16, 0.2)
    s.render("music_menu")


def china():
    s = Song(108, 32); key = m("D", 3)
    pent = [0, 2, 4, 7, 9]
    prog = [(key, "5"), (key + 7, "5"), (key + 9, "5"), (key + 7, "5")]
    for b in range(32):
        r, _ = prog[b % 4]
        if b % 8 == 0: s.add(gong(), b * 4, 0.5)
        for i in range(4):
            s.add(tom(95, 0.35), b * 4 + i, 0.55 if i in (0, 2) else 0.25)
        s.add(tom(180, 0.15), b * 4 + 1.5, 0.3, 0.4); s.add(tom(180, 0.15), b * 4 + 3.5, 0.3, -0.4)
        for e in range(8):   # guzheng (arpejo pentatônico)
            n = key + 12 + pent[(e * 2 + b) % 5] + (12 if e > 5 else 0)
            s.add(pluck(hz(n), s.beat * 1.2, 1.6, 3.5), b * 4 + e * 0.5, 0.12, -0.35)
        s.add(lead(hz(r - 12), s.beat * 3.9, "sine", vib=0, cut=500), b * 4, 0.4)
    for deg, p, d in melody_from(pent, prog, 32, 5, density=0.5, high=10):
        s.add(lead(hz(key + 12 + deg), d * s.beat, "saw", vib=0.012, rate=6, cut=2400, a=0.05, slide=-0.04), p, 0.2, 0.25)   # erhu
    s.render("music_china")


def japao():
    s = Song(116, 32); key = m("E", 3)
    insen = [0, 1, 5, 7, 10]   # escala japonesa
    prog = [(key, "5"), (key + 5, "5"), (key + 1, "5"), (key, "5")]
    for b in range(32):
        r, _ = prog[b % 4]
        for p, v in ((0, 1.0), (1.5, 0.6), (2, 0.8), (3, 0.5), (3.5, 0.7)):   # taikô
            s.add(tom(70, 0.6), b * 4 + p, v * 0.75)
        s.add(tom(240, 0.08), b * 4 + 1, 0.25, 0.4); s.add(tom(240, 0.08), b * 4 + 3, 0.25, -0.4)
        for e in range(4):   # koto
            n = key + 12 + insen[(e + b * 2) % 5]
            s.add(pluck(hz(n), s.beat * 1.5, 1.2, 2.5), b * 4 + e + 0.5 * (e % 2), 0.14, -0.4)
    for deg, p, d in melody_from(insen, prog, 32, 9, density=0.45, high=10):
        s.add(lead(hz(key + 12 + deg), d * s.beat, "flute", vib=0.01, rate=5, cut=3000, a=0.06), p, 0.25, 0.2)   # shakuhachi
    s.render("music_japao")


def brasil():
    s = Song(102, 32); key = m("G", 3)
    prog = [(key, "M"), (key + 9, "m"), (key + 2, "7"), (key - 5, "7")]
    for b in range(32):
        r, k = prog[b % 4]
        for i in range(4):   # surdo
            s.add(kick(0.4, 80, 40), b * 4 + i, 0.75 if i in (1, 3) else 0.45)
        for e in range(16):   # ganzá e tamborim
            s.add(shaker(), b * 4 + e * 0.25, 0.5 if e % 4 == 2 else 0.25, 0.3)
            if e in (0, 3, 6, 10, 12): s.add(tom(420, 0.07), b * 4 + e * 0.25, 0.3, -0.3)
        for p in (0, 0.75, 1.5, 2, 2.5, 3.25):   # cavaquinho
            for n in chord_notes(r + 12, k):
                s.add(pluck(hz(n), s.beat * 0.35, 1.6, 10), b * 4 + p, 0.07, -0.2)
        s.add(lead(hz(r - 12), s.beat * 0.9, "sine", vib=0, cut=400), b * 4, 0.35); s.add(lead(hz(r - 5), s.beat * 0.9, "sine", vib=0, cut=400), b * 4 + 2, 0.3)
    for deg, p, d in melody_from([0, 2, 4, 5, 7, 9, 11], prog, 32, 4, density=0.8):
        s.add(lead(hz(key + 12 + deg), d * s.beat, "brass", cut=3000), p, 0.16, 0.25)   # metais
    s.render("music_brasil")


def eua():
    s = Song(132, 32); key = m("A", 2)
    prog = [(key, "M"), (key, "M"), (key + 5, "M"), (key + 7, "7")]
    for b in range(32):
        r, k = prog[b % 4]
        for i in range(4):   # bum-tchá
            s.add(lead(hz(r if i % 2 == 0 else r + 7), s.beat * 0.45, "sine", vib=0, cut=500), b * 4 + i, 0.4)
            if i % 2: s.add(snare(0.12), b * 4 + i, 0.3)
        for e in range(8):   # banjo
            n = chord_notes(r + 24, k)[e % 3] + (12 if e == 5 else 0)
            s.add(pluck(hz(n), s.beat * 0.4, 2.0, 8), b * 4 + e * 0.5, 0.1, -0.35)
    for deg, p, d in melody_from([0, 2, 4, 5, 7, 9, 10], prog, 32, 6, density=0.75):
        s.add(lead(hz(key + 24 + deg), d * s.beat, "reed", vib=0.015, rate=6, cut=2600), p, 0.16, 0.25)   # gaita
    s.render("music_eua")


def canada():
    s = Song(126, 32); key = m("D", 3)
    prog = [(key, "M"), (key + 5, "M"), (key, "M"), (key + 7, "M")]
    for b in range(32):
        r, k = prog[b % 4]
        for i in range(4):   # batida de pé e violão
            s.add(kick(0.2, 90, 50), b * 4 + i, 0.55)
            for n in chord_notes(r + 12, k):
                s.add(pluck(hz(n), s.beat * 0.45, 1.2, 6), b * 4 + i + 0.5, 0.06, -0.3)
        s.add(lead(hz(r - 12), s.beat * 1.9, "sine", vib=0, cut=400), b * 4, 0.35); s.add(lead(hz(r - 5), s.beat * 1.9, "sine", vib=0, cut=400), b * 4 + 2, 0.3)
    for deg, p, d in melody_from([0, 2, 4, 5, 7, 9, 11], prog, 32, 8, density=0.9):
        s.add(lead(hz(key + 12 + deg), d * s.beat, "saw", vib=0.01, rate=6.5, cut=3200, a=0.03), p, 0.15, 0.25)   # rabeca (fiddle)
    s.render("music_canada")


def alemanha():
    s = Song(136, 32); key = m("G", 2)
    prog = [(key, "M"), (key + 7, "7"), (key + 7, "7"), (key, "M"), (key + 5, "M"), (key, "M"), (key + 7, "7"), (key, "M")]
    for b in range(32):
        r, k = prog[b % 8]
        for i in range(4):   # oom-pá: tuba e acordeão
            s.add(lead(hz(r if i % 2 == 0 else r + 7), s.beat * 0.5, "brass", vib=0, cut=700), b * 4 + i, 0.33)
            for n in chord_notes(r + 12, k):
                s.add(lead(hz(n), s.beat * 0.3, "reed", vib=0, cut=2200), b * 4 + i + 0.5, 0.05)
            s.add(snare(0.1), b * 4 + i + 0.5, 0.15)
        if b % 2 == 0: s.add(bell(hz(r + 36)), b * 4, 0.15, 0.4)
    for deg, p, d in melody_from([0, 2, 4, 5, 7, 9, 11], prog, 32, 2, density=0.75):
        s.add(lead(hz(key + 24 + deg), d * s.beat, "reed", vib=0.008, cut=3000), p, 0.15, -0.2)
    s.render("music_alemanha")


def fight():
    s = Song(150, 32); key = m("D", 3)
    prog = [(key, "m"), (key, "m"), (key - 2, "M"), (key - 4, "M")]
    for b in range(32):
        r, k = prog[b % 4]
        for i in range(4):
            s.add(kick(), b * 4 + i, 0.9); s.add(kick(), b * 4 + i + 0.5, 0.35 if i == 3 else 0)
            if i % 2: s.add(snare(), b * 4 + i, 0.75)
        for e in range(8): s.add(hat(open_=e == 7), b * 4 + e * 0.5, 0.35, 0.3)
        for e in range(8):
            sig = sum(np.tanh(saw(2 * np.pi * np.cumsum(np.full(int(s.beat * 0.4 * SR), hz(n))) / SR) * 4) for n in (r, r + 7))
            s.add(lp(sig, 2000) * adsr(len(sig), 0.003, 0.05, 0.6, 0.03), b * 4 + e * 0.5, 0.1, -0.25)
        s.add(lead(hz(r - 12), s.beat * 3.9, "saw", vib=0, cut=500), b * 4, 0.35)
    for deg, p, d in melody_from([0, 2, 3, 5, 7, 8, 10], prog, 32, 13, density=0.85):
        if p >= 16: s.add(lead(hz(key + 12 + deg), d * s.beat, "square", cut=3200), p, 0.15, 0.2)
    s.render("music_fight")


ALL = {"music_title": title, "music_menu": menu, "music_fight": fight, "music_china": china, "music_japao": japao,
       "music_brasil": brasil, "music_eua": eua, "music_canada": canada, "music_alemanha": alemanha}

if __name__ == "__main__":
    for n in (sys.argv[1:] or ALL.keys()):
        ALL[n](); print(n)
