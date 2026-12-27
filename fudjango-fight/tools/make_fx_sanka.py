"""Artes e sons dos poderes musicais do Sanka Brunelli (27/12/2026). Rodar da pasta fudjango-fight:
python3 tools/make_fx_sanka.py (precisa de numpy e cairocffi)"""
import math, random, wave
import numpy as np, cairocffi as cairo
OUT = "assets/img/fx/"; INK = (.07, .05, .10)
random.seed(11); rng = np.random.default_rng(11)

def surf(w, h):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h); c = cairo.Context(s)
    c.set_line_join(cairo.LINE_JOIN_ROUND); c.set_line_cap(cairo.LINE_CAP_ROUND); return s, c
def lin(x0, y0, x1, y1, st):
    g = cairo.LinearGradient(x0, y0, x1, y1)
    for p, *k in st: g.add_color_stop_rgba(p, *(k if len(k) == 4 else k + [1]))
    return g
def rad(x, y, r, st, fx=None, fy=None):
    g = cairo.RadialGradient(fx if fx is not None else x, fy if fy is not None else y, 0, x, y, r)
    for p, *k in st: g.add_color_stop_rgba(p, *(k if len(k) == 4 else k + [1]))
    return g
def rr(c, x, y, w, h, r):
    c.new_path(); c.arc(x + w - r, y + r, r, -math.pi / 2, 0); c.arc(x + w - r, y + h - r, r, 0, math.pi / 2)
    c.arc(x + r, y + h - r, r, math.pi / 2, math.pi); c.arc(x + r, y + r, r, math.pi, 1.5 * math.pi); c.close_path()
def pinta(c, fill, lw=9, ink=INK):
    c.set_source(fill) if not isinstance(fill, tuple) else c.set_source_rgba(*fill)
    c.fill_preserve(); c.set_source_rgba(*ink); c.set_line_width(lw); c.stroke()
def elip(c, x, y, rx, ry):
    c.save(); c.translate(x, y); c.scale(rx, ry); c.new_path(); c.arc(0, 0, 1, 0, 6.2832); c.restore()
def nota(c, x, y, s, cor, dupla=False):
    c.save(); c.translate(x, y); c.scale(s, s); c.new_path()
    def cab(dx):
        c.save(); c.translate(dx, 0); c.rotate(-.35); c.scale(1.35, 1); c.new_sub_path(); c.arc(0, 0, 13, 0, 6.29); c.restore()
    for w, k in ((13, INK), (0, cor)):
        c.set_source_rgba(*k)
        xs = (0, 48) if dupla else (0,)
        for dx in xs:
            cab(dx); c.fill_preserve(); c.set_line_width(max(w, .1)); c.stroke()
            c.set_line_width(6 + w); c.move_to(dx + 14, -3); c.line_to(dx + 14, -74 - (8 if dx else 0)); c.stroke()
        c.set_line_width(13 + w)
        if dupla: c.move_to(14, -70); c.line_to(62, -80)
        else: c.move_to(14, -72); c.curve_to(20, -52, 40, -52, 36, -28)
        c.stroke()
    c.restore()

def corda():
    """lâmina de som: três cordas do violão vibrando, curvadas como uma meia-lua"""
    W, H = 420, 420; s, c = surf(W, H)
    def arco(r, dx, w, cor):
        c.new_path()
        for i in range(61):
            a = -.95 + 1.9 * i / 60; v = 5 * math.sin(i * 1.25) * math.sin(math.pi * i / 60)
            x = 130 + dx + (r + v) * math.cos(a); y = H / 2 + (r + v) * 1.12 * math.sin(a); c.line_to(x, y)
        c.set_line_width(w); c.set_source_rgba(*cor); c.stroke()
    for k, (r, cor) in enumerate(((208, (1, .80, .25, 1)), (180, (.45, .95, .45, 1)), (152, (1, .42, .32, 1)))):
        arco(r, 0, 22, INK + (.9,)); arco(r, 0, 13, cor); arco(r, 0, 4, (1, 1, .9, 1))
    s.write_to_png(OUT + "sk_corda.png")

def onda():
    """pauta torta: as cinco linhas da música amassadas, com notas fora do lugar"""
    W, H = 760, 460; s, c = surf(W, H)
    def ln(k, w, cor):
        c.new_path()
        for i in range(121):
            u = i / 120; y = 120 + 52 * k + 46 * math.sin(u * 11 + k * .5) * (.35 + u) + 14 * math.sin(u * 31 + k)
            c.line_to(40 + u * 680, y)
        c.set_line_width(w); c.set_source_rgba(*cor); c.stroke()
    c.save(); c.translate(380, 230); c.scale(1, .6); c.set_source(rad(0, 0, 375, [(0, .75, .3, 1, .5), (.6, .5, .2, .95, .25), (1, .4, .1, .9, 0)])); c.arc(0, 0, 375, 0, 6.29); c.fill(); c.restore()
    for k in range(5): ln(k, 19, INK + (.95,))
    for k in range(5): ln(k, 9, [(1, .45, .9, 1), (.8, .5, 1, 1), (.5, .65, 1, 1), (.35, .95, 1, 1), (.6, 1, .6, 1)][k])
    for x, y, z, r, d in ((150, 190, 1.35, -.4, 0), (330, 330, 1.5, .5, 1), (520, 170, 1.3, .9, 0), (640, 350, 1.4, -.7, 0)):
        c.save(); c.translate(x, y); c.rotate(r); nota(c, 0, 0, z, (1, .92, .45, 1), bool(d)); c.restore()
    s.write_to_png(OUT + "sk_onda.png")

def pedal():
    """pedal de loop: caixa de metal, dois botões, visor com a onda gravada"""
    W, H = 520, 330; s, c = surf(W, H)
    c.new_path(); c.move_to(60, 110); c.line_to(460, 110); c.line_to(505, 285); c.line_to(15, 285); c.close_path()
    pinta(c, lin(0, 110, 0, 285, [(0, .95, .33, .20), (1, .62, .10, .12)]), 12)
    rr(c, 14, 278, 492, 38, 12); pinta(c, lin(0, 278, 0, 316, [(0, .45, .08, .10), (1, .25, .03, .06)]), 12)
    rr(c, 160, 128, 200, 62, 10); pinta(c, (.05, .13, .10, 1), 8)
    c.new_path()
    for i in range(91): c.line_to(172 + i * 1.95, 159 + 21 * math.sin(i * .7) * math.sin(i * .11) * math.cos(i * .23))
    c.set_source_rgba(.4, 1, .55, 1); c.set_line_width(5); c.stroke()
    for x in (110, 410):
        elip(c, x, 242, 48, 25); pinta(c, (.16, .15, .20, 1), 8); elip(c, x, 228, 40, 20); pinta(c, lin(x - 40, 0, x + 40, 0, [(0, .65, .68, .75), (.4, 1, 1, 1), (1, .50, .52, .62)]), 7)
    for k, cor in enumerate(((.25, .9, .35), (1, .85, .2), (1, .25, .2))):
        elip(c, 215 + 45 * k, 232, 13, 11); pinta(c, cor + (1,), 5)
    s.write_to_png(OUT + "sk_pedal.png")

def rolo():
    """rolo de fita visto de frente (gira no jogo)"""
    W = 420; s, c = surf(W, W); m = W / 2
    elip(c, m, m, 196, 196); pinta(c, rad(m, m, 200, [(0, .75, .78, .85), (.7, .92, .94, .98), (1, .55, .58, .68)], 150, 130), 12)
    elip(c, m, m, 150, 150); pinta(c, rad(m, m, 150, [(0, .45, .25, .16), (.9, .24, .12, .09), (1, .16, .08, .07)]), 7)
    for r in range(64, 148, 9):
        elip(c, m, m, r, r); c.set_source_rgba(.62, .38, .24, .45); c.set_line_width(2); c.stroke()
    for k in range(3):
        a = k * 2.0944 - 1.57; c.new_path(); c.arc(m, m, 178, a - .28, a + .28); c.arc_negative(m, m, 48, a + .5, a - .5); c.close_path()
        pinta(c, lin(0, 0, W, W, [(0, 1, 1, 1), (1, .62, .66, .76)]), 7)
    elip(c, m, m, 52, 52); pinta(c, (1, .78, .22, 1), 8); elip(c, m, m, 17, 17); pinta(c, INK + (1,), 2)
    s.write_to_png(OUT + "sk_rolo.png")

def fita():
    """tira de fita magnética, para esticar entre os dois"""
    W, H = 640, 70; s, c = surf(W, H)
    c.new_path()
    for i in range(81): c.line_to(i * 8, 20 + 8 * math.sin(i * .5))
    for i in range(80, -1, -1): c.line_to(i * 8, 50 + 8 * math.sin(i * .5 + .4))
    c.close_path(); pinta(c, lin(0, 10, 0, 60, [(0, .72, .42, .26), (.35, .38, .20, .13), (1, .22, .11, .09)]), 7)
    c.new_path()
    for i in range(81): c.line_to(i * 8, 27 + 8 * math.sin(i * .5 + .1))
    c.set_source_rgba(1, .85, .65, .6); c.set_line_width(4); c.stroke()
    s.write_to_png(OUT + "sk_fita.png")

def rec():
    W, H = 420, 170; s, c = surf(W, H)
    rr(c, 10, 10, 400, 150, 34); pinta(c, (.10, .07, .10, .92), 12, (1, .22, .2))
    c.set_source(rad(88, 85, 62, [(0, 1, .3, .25, .9), (1, 1, .1, .1, 0)])); c.arc(88, 85, 62, 0, 6.29); c.fill()
    elip(c, 88, 85, 34, 34); pinta(c, rad(88, 85, 36, [(0, 1, .55, .5), (1, .9, .08, .08)], 78, 74), 6)
    c.select_font_face("DejaVu Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(96)
    c.move_to(148, 120); c.set_source_rgba(1, 1, 1, 1); c.show_text("REC")
    s.write_to_png(OUT + "sk_rec.png")

def atabaque():
    W, H = 330, 620; s, c = surf(W, H)
    c.new_path(); c.move_to(45, 80); c.curve_to(10, 250, 95, 430, 90, 575); c.line_to(240, 575); c.curve_to(235, 430, 320, 250, 285, 80); c.close_path()
    pinta(c, lin(20, 0, 310, 0, [(0, .38, .17, .07), (.35, .80, .45, .18), (.6, .66, .33, .12), (1, .30, .12, .05)]), 12)
    c.save(); c.new_path(); c.move_to(45, 80); c.curve_to(10, 250, 95, 430, 90, 575); c.line_to(240, 575); c.curve_to(235, 430, 320, 250, 285, 80); c.close_path(); c.clip()
    for k in range(1, 6):
        x = 45 + k * 40; c.move_to(x, 80); c.curve_to(x - 14 + k * 5, 260, 95 + k * 22, 430, 90 + k * 25, 580); c.set_source_rgba(.2, .08, .03, .55); c.set_line_width(4); c.stroke()
    for y, cor in ((330, (.12, .62, .28)), (356, (1, .82, .15)), (382, (.86, .14, .14))):
        c.rectangle(0, y, W, 26); c.set_source_rgba(*cor, .95); c.fill()
    c.restore()
    for k in range(8):
        x = 41 + k * 31; c.move_to(x, 92); c.line_to(x + 16, 205); c.line_to(x + 31, 92); c.set_source_rgba(*INK); c.set_line_width(9); c.stroke_preserve(); c.set_source_rgba(.96, .90, .75, 1); c.set_line_width(5); c.stroke()
    elip(c, 165, 70, 142, 44); pinta(c, (.72, .74, .80, 1), 11); elip(c, 165, 62, 126, 35); pinta(c, rad(165, 62, 126, [(0, 1, .96, .85), (1, .88, .76, .56)]), 7)
    rr(c, 74, 556, 182, 46, 12); pinta(c, (.72, .74, .80, 1), 11)
    s.write_to_png(OUT + "sk_atabaque.png")

def microfone():
    W, H = 250, 700; s, c = surf(W, H)
    c.set_source_rgba(*INK); c.set_line_width(26); c.move_to(125, 190); c.line_to(125, 660); c.stroke(); c.set_source_rgba(.78, .80, .87, 1); c.set_line_width(12); c.move_to(125, 190); c.line_to(125, 660); c.stroke()
    elip(c, 125, 662, 104, 26); pinta(c, lin(20, 0, 230, 0, [(0, .3, .3, .36), (.4, .8, .82, .9), (1, .25, .25, .3)]), 11)
    rr(c, 62, 20, 126, 190, 58); pinta(c, lin(62, 0, 188, 0, [(0, .55, .58, .66), (.35, 1, 1, 1), (.7, .72, .75, .83), (1, .42, .44, .52)]), 12)
    for y in range(48, 180, 17):
        c.move_to(78, y); c.line_to(172, y); c.set_source_rgba(.20, .20, .27, .9); c.set_line_width(7); c.stroke()
    c.rectangle(62, 106, 126, 20); c.set_source_rgba(1, .75, .2, 1); c.fill_preserve(); c.set_source_rgba(*INK); c.set_line_width(6); c.stroke()
    s.write_to_png(OUT + "sk_microfone.png")

def violao_som():
    """violão feito de luz, para a camada gravada"""
    W, H = 330, 760; s, c = surf(W, H)
    def forma():
        c.new_path(); c.move_to(165, 380); c.curve_to(75, 372, 62, 440, 88, 498); c.curve_to(98, 525, 28, 560, 34, 640); c.curve_to(42, 745, 288, 745, 296, 640); c.curve_to(302, 560, 232, 525, 242, 498); c.curve_to(268, 440, 255, 372, 165, 380); c.close_path()
    forma(); pinta(c, lin(30, 380, 300, 740, [(0, .55, 1, .6, .95), (.5, .95, .95, .35, .95), (1, 1, .45, .25, .95)]), 12)
    rr(c, 143, 70, 44, 330, 6); pinta(c, (.36, .18, .10, 1), 9); rr(c, 130, 14, 70, 76, 12); pinta(c, (.24, .11, .07, 1), 9)
    elip(c, 165, 520, 42, 42); pinta(c, (.15, .08, .07, 1), 8); rr(c, 112, 628, 106, 20, 6); pinta(c, (.24, .11, .07, 1), 6)
    for k in range(6): c.move_to(149 + k * 6.4, 40); c.line_to(149 + k * 6.4, 636); c.set_source_rgba(1, 1, .9, .95); c.set_line_width(2); c.stroke()
    for y in range(110, 390, 34): c.move_to(145, y); c.line_to(185, y); c.set_source_rgba(.9, .85, .7, .9); c.set_line_width(3); c.stroke()
    s.write_to_png(OUT + "sk_violao.png")

def loop():
    """selo de loop no chão: duas setas em círculo"""
    W = 460; s, c = surf(W, W); m = W / 2
    c.set_source(rad(m, m, 226, [(0, .3, 1, .5, .55), (.75, .1, .7, .35, .3), (1, .1, .6, .3, 0)])); c.arc(m, m, 226, 0, 6.29); c.fill()
    for w, cor in ((50, INK + (1,)), (30, (1, .84, .25, 1))):
        for a in (0.15, math.pi + .15):
            c.new_path(); c.arc(m, m, 150, a, a + 2.35); c.set_source_rgba(*cor); c.set_line_width(w); c.stroke()
            b = a + 2.45; x, y = m + 150 * math.cos(b), m + 150 * math.sin(b); g = 34 + (w - 30) * .7
            c.save(); c.translate(x, y); c.rotate(b + math.pi / 2); c.new_path(); c.move_to(g * 1.35, 0); c.line_to(-g * .4, -g * 1.15); c.line_to(-g * .4, g * 1.15); c.close_path(); c.fill(); c.restore()
    nota(c, m - 28, m + 48, 1.5, (1, 1, 1, 1), True)
    s.write_to_png(OUT + "sk_loop.png")

SR = 44100
def save(n, x):
    x = np.clip(x / (np.abs(x).max() + 1e-9) * .85, -1, 1); m = int(.01 * SR); x[-m:] *= np.linspace(1, 0, m)
    with wave.open(f"assets/audio/{n}.wav", "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype(np.int16).tobytes())
def tt(d): return np.arange(int(d * SR)) / SR
def corda_som(f, d, dec=.996):
    """corda dedilhada (Karplus-Strong)"""
    n = int(SR / f); b = rng.uniform(-1, 1, n); b = np.convolve(b, np.ones(3) / 3, "same"); out = np.zeros(int(d * SR))
    for i in range(len(out)):
        out[i] = b[i % n]; b[i % n] = dec * .5 * (b[i % n] + b[(i + 1) % n])
    return out
def poe(x, y, t, g=1.0):
    i = int(t * SR); m = min(len(y), len(x) - i); x[i:i + m] += y[:m] * g

def sons():
    x = np.zeros(int(.75 * SR)); [poe(x, corda_som(f, .7), .012 * k, .8) for k, f in enumerate((330, 494, 659))]; t = tt(.75)
    save("sk_corda", x + .35 * np.sin(6.283 * np.cumsum(2400 * np.exp(-t * 7) + 300) / SR) * np.exp(-t * 9))
    x = np.zeros(int(1.5 * SR)); [poe(x, corda_som(f, 1.4, .998), .016 * k, .9) for k, f in enumerate((110, 164.8, 220, 277.2, 329.6, 440))]; save("sk_acorde", x)
    d = .5; t = tt(d); r = rng.standard_normal(len(t)); r = np.convolve(r, np.ones(9) / 9, "same")
    save("sk_tambor", np.sin(6.283 * np.cumsum(95 + 130 * np.exp(-t * 26)) / SR) * np.exp(-t * 9) + .9 * r * np.exp(-t * 60) + .3 * np.sin(6.283 * 310 * t) * np.exp(-t * 22))
    d = .9; t = tt(d); f = 260 + 1900 * (t / d) ** 1.6; vib = 1 + .06 * np.sin(6.283 * 17 * t)     # fita rebobinando
    save("sk_rebobina", (np.sin(6.283 * np.cumsum(f * vib) / SR) + .5 * np.sign(np.sin(6.283 * np.cumsum(f * 1.5 * vib) / SR)) * .5 + .4 * rng.standard_normal(len(t)) * (.4 + .6 * np.sin(6.283 * 23 * t) ** 2)) * np.minimum(1, t * 18) * (1 - (t / d) ** 6))
    d = .32; t = tt(d); save("sk_rec", np.sin(6.283 * 1180 * t) * ((t < .09) | ((t > .15) & (t < .30))) * .8)
    d = .8; t = tt(d); f = 330 + 120 * np.sin(6.283 * 5.5 * t) - 180 * t                                 # som desafinado
    save("sk_torto", (np.sin(6.283 * np.cumsum(f) / SR) + .7 * np.sin(6.283 * np.cumsum(f * 1.07) / SR) + .5 * np.sin(6.283 * np.cumsum(f * 1.41) / SR)) * np.minimum(1, t * 30) * np.exp(-t * 3))

if __name__ == "__main__":
    for g in (corda, onda, pedal, rolo, fita, rec, atabaque, microfone, violao_som, loop, sons): g()
    print("ok")
