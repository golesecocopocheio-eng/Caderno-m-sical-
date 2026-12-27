"""Artes e sons dos poderes novos do Kelvin (27/12/2026): coqueteleira congelada, cubo de gelo, onda de fogo,
redemoinho do tornado e 5 efeitos sonoros. Rodar da pasta fudjango-fight: python3 tools/make_fx_kelvin2.py"""
import math, random, wave
import numpy as np, cairocffi as cairo
OUT = "assets/img/fx/"
random.seed(7); rng = np.random.default_rng(7)

def surf(w, h):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h); c = cairo.Context(s)
    c.set_line_join(cairo.LINE_JOIN_ROUND); c.set_line_cap(cairo.LINE_CAP_ROUND); return s, c

def lin(x0, y0, x1, y1, st):
    g = cairo.LinearGradient(x0, y0, x1, y1)
    for p, *k in st: g.add_color_stop_rgba(p, *(k if len(k) == 4 else k + [1]))
    return g

def poly(c, ps):
    c.new_path(); c.move_to(*ps[0])
    for p in ps[1:]: c.line_to(*p)
    c.close_path()

def coqueteleira_gelo():
    base = cairo.ImageSurface.create_from_png(OUT + "kv_coqueteleira.png"); W, H = base.get_width(), base.get_height()
    s, c = surf(W, H); c.set_source_surface(base); c.paint()
    c.set_operator(cairo.OPERATOR_ATOP)      # o gelo cobre só o metal
    c.set_source(lin(0, 0, W, H, [(0, .82, .95, 1, .80), (.5, .45, .78, .98, .62), (1, .80, .95, 1, .85)])); c.paint()
    for _ in range(70):                       # placas de gelo facetadas
        x, y, r = random.uniform(20, W - 20), random.uniform(20, H - 20), random.uniform(26, 74); a0 = random.random() * 6.28; n = random.randint(4, 6)
        poly(c, [(x + math.cos(a0 + k * 6.283 / n) * r * random.uniform(.6, 1), y + math.sin(a0 + k * 6.283 / n) * r * random.uniform(.6, 1)) for k in range(n)])
        b = random.random(); c.set_source_rgba(.70 + .3 * b, .90 + .1 * b, 1, random.uniform(.12, .34)); c.fill_preserve()
        c.set_source_rgba(1, 1, 1, .55); c.set_line_width(2.2); c.stroke()
    for _ in range(16):                       # rachaduras claras
        x, y = random.uniform(60, W - 60), random.uniform(40, H - 40); c.new_path(); c.move_to(x, y)
        for _ in range(4): x += random.uniform(-46, 46); y += random.uniform(8, 48); c.line_to(x, y)
        c.set_source_rgba(1, 1, 1, .8); c.set_line_width(3); c.stroke()
    c.set_operator(cairo.OPERATOR_OVER)
    for x0, y0, w, h in [(70, 372, 34, 120), (120, 380, 26, 78), (178, 384, 38, 150), (246, 386, 28, 92), (306, 384, 40, 138), (368, 380, 28, 84), (424, 372, 34, 116), (182, 182, 22, 62), (236, 186, 26, 86), (300, 184, 22, 58)]:
        poly(c, [(x0 - w / 2, y0), (x0 + w / 2, y0), (x0 + 2, y0 + h)])   # pingentes de gelo
        c.set_source(lin(x0 - w / 2, 0, x0 + w / 2, 0, [(0, .55, .82, 1, .95), (.4, 1, 1, 1, .98), (1, .50, .76, .96, .95)])); c.fill_preserve()
        c.set_source_rgba(.25, .48, .70, .8); c.set_line_width(3); c.stroke()
    s.write_to_png(OUT + "kv_coqueteleira_gelo.png")

def cubo():
    s, c = surf(200, 200); T = [(100, 18), (176, 56), (100, 96), (24, 56)]; L = [(24, 56), (100, 96), (100, 184), (30, 140)]; R = [(176, 56), (100, 96), (100, 184), (170, 140)]
    for p, g in [(T, lin(24, 18, 176, 96, [(0, 1, 1, 1, .96), (1, .72, .92, 1, .92)])), (L, lin(24, 56, 100, 184, [(0, .62, .87, 1, .92), (1, .32, .64, .92, .92)])), (R, lin(176, 56, 100, 184, [(0, .80, .95, 1, .92), (1, .46, .76, .97, .92)]))]:
        poly(c, p); c.set_source(g); c.fill_preserve(); c.set_source_rgba(.12, .33, .56, .95); c.set_line_width(6); c.stroke()
    c.set_source_rgba(1, 1, 1, .9); c.set_line_width(6); c.move_to(44, 78); c.line_to(46, 122); c.stroke(); c.move_to(118, 112); c.line_to(156, 92); c.stroke()
    s.write_to_png(OUT + "kv_cubo.png")

def lingua(c, x, y, w, h, tomba, cor):
    c.new_path(); c.move_to(x - w / 2, y); c.curve_to(x - w * .72, y - h * .42, x - w * .1 + tomba * .3, y - h * .55, x + tomba, y - h)
    c.curve_to(x + w * .3 + tomba * .6, y - h * .55, x + w * .78, y - h * .38, x + w / 2, y); c.close_path(); c.set_source(cor); c.fill()

def onda_fogo():
    W, H = 760, 560; s, c = surf(W, H); by = H - 24
    LX = [(70, 90, 150), (150, 130, 230), (250, 160, 330), (365, 180, 430), (480, 190, 500), (590, 170, 420), (680, 110, 260)]
    for esc, st, borda in [(1.0, [(0, .55, .04, .02, .0), (.25, .85, .12, .03, .95), (1, 1, .32, .04, 1)], 1), (.76, [(0, 1, .35, .05, .5), (1, 1, .66, .10, 1)], 0), (.48, [(0, 1, .85, .25, .7), (1, 1, .97, .70, 1)], 0)]:
        for x, w, h in LX: lingua(c, x, by, w * (.5 + .5 * esc), h * esc, 58 * esc, lin(0, by - h * esc, 0, by, st))
    for _ in range(26):
        x, y, r = random.uniform(60, W - 20), random.uniform(20, H * .6), random.uniform(3, 9); c.arc(x, y, r, 0, 6.29); c.set_source_rgba(1, random.uniform(.5, .9), .15, .9); c.fill()
    s.write_to_png(OUT + "kv_onda_fogo.png")

def redemoinho():
    W, H = 900, 760; s, c = surf(W, H); cx = W / 2
    for k in range(15):
        u = k / 14; y = H - 60 - u * (H - 140); rx = 170 + 250 * u; a0 = k * 1.9
        for w, cor in [(26, (.55, .62, .72, .30)), (13, (.90, .95, 1, .55)), (5, (1, .84, .35, .85) if k % 3 == 0 else (1, 1, 1, .9))]:
            c.save(); c.translate(cx, y); c.scale(rx, rx * .2); c.new_path(); c.arc(0, 0, 1, a0, a0 + 3.5); c.restore()
            c.set_source_rgba(*cor); c.set_line_width(w * (.6 + .5 * u)); c.stroke()
    s.write_to_png(OUT + "kv_redemoinho.png")

SR = 44100
def save(n, x):
    x = np.clip(x / (np.abs(x).max() + 1e-9) * .85, -1, 1); m = int(.01 * SR); x[-m:] *= np.linspace(1, 0, m)
    with wave.open(f"assets/audio/{n}.wav", "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype(np.int16).tobytes())
def ruido(d, lo, hi):
    n = int(d * SR); F = np.fft.rfft(rng.standard_normal(n)); f = np.fft.rfftfreq(n, 1 / SR); F[(f < lo) | (f > hi)] = 0; x = np.fft.irfft(F, n); return x / np.abs(x).max()
def tt(d): return np.arange(int(d * SR)) / SR
def poe(x, y, t, g=1.0):
    i = int(t * SR); m = min(len(y), len(x) - i); x[i:i + m] += y[:m] * g
def tinir(f, d, k): t = tt(d); return (np.sin(6.283 * f * t) + .5 * np.sin(6.283 * f * 2.76 * t) + .3 * np.sin(6.283 * f * 5.4 * t)) * np.exp(-t * k)

def sons():
    x = np.zeros(int(.36 * SR))                       # sacudida: gelo batendo no metal, vai e volta
    for b in (0.0, .17):
        poe(x, ruido(.12, 2500, 9000) * np.exp(-tt(.12) * 28), b, .8)
        for k in range(5): poe(x, tinir(rng.uniform(1900, 4200), .09, 48), b + rng.uniform(0, .05), .35)
    save("kv_shake", x)
    d = .95; t = tt(d); x = ruido(d, 60, 900) * np.minimum(1, t * 14) * np.exp(-t * 2.6) + .5 * ruido(d, 900, 5000) * np.minimum(1, t * 25) * np.exp(-t * 4.5)
    for k in range(26): poe(x, ruido(.02, 1500, 9000) * np.exp(-tt(.02) * 160), rng.uniform(.05, .85), .5)
    save("kv_fogo", x)
    d = .5; t = tt(d); save("kv_desliza", ruido(d, 500, 3800) * np.sin(np.pi * np.minimum(t / d, 1)) ** .7 * (1 - .4 * t / d) + .35 * np.sin(6.283 * np.cumsum(520 - 520 * t) / SR) * np.exp(-t * 5))
    x = np.zeros(int(.3 * SR))
    for k, f in enumerate((3100, 4300, 5200)): poe(x, tinir(f, .22, 26), .02 * k, .6)
    poe(x, ruido(.05, 3000, 12000) * np.exp(-tt(.05) * 70), 0, .8); save("kv_cubo", x)
    d = 1.6; t = tt(d); x = np.sin(6.283 * np.cumsum(38 + 95 * np.exp(-t * 9)) / SR) * np.exp(-t * 3.2) * 1.3 + ruido(d, 40, 1400) * np.exp(-t * 4.2) * 1.1 + ruido(d, 2500, 12000) * np.exp(-t * 6) * .5
    for k in range(34): poe(x, tinir(rng.uniform(2300, 7200), .25, 24), .06 + rng.exponential(.28) if k else .02, .16 * rng.uniform(.5, 1)) if True else None
    save("kv_explode", x)

if __name__ == "__main__":
    coqueteleira_gelo(); cubo(); onda_fogo(); redemoinho(); sons(); print("ok")
