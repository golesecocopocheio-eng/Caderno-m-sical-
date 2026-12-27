"""Artes e sons dos poderes de DJ da Milly (27/12/2026). Rodar da pasta fudjango-fight: python3 tools/make_fx_milly.py"""
import math, sys, os
import numpy as np, cairocffi as cairo
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_fx_sanka import OUT, INK, SR, surf, lin, rad, rr, pinta, elip, save, tt, poe
rng = np.random.default_rng(5)

def agulha():
    """braço do toca-discos com a agulha na ponta, voando para a direita"""
    W, H = 640, 230; s, c = surf(W, H)
    c.set_source(lin(0, 0, W, 0, [(0, .85, .3, 1, 0), (.75, .85, .3, 1, .45), (1, 1, .9, .4, .75)])); c.new_path(); c.move_to(0, 60); c.line_to(620, 118); c.line_to(0, 178); c.close_path(); c.fill()
    for w, cor in ((36, INK + (1,)), (20, (.85, .87, .93, 1)), (6, (1, 1, 1, .9))):
        c.new_path(); c.move_to(70, 86 if w > 6 else 82); c.curve_to(190, 86, 230, 118, 380, 118); c.set_source_rgba(*cor); c.set_line_width(w); c.stroke()
    elip(c, 62, 88, 44, 44); pinta(c, rad(62, 88, 44, [(0, 1, 1, 1), (1, .45, .47, .56)], 50, 74), 9)
    c.new_path(); c.move_to(370, 88); c.line_to(490, 92); c.line_to(530, 118); c.line_to(490, 146); c.line_to(370, 148); c.close_path(); pinta(c, lin(0, 88, 0, 148, [(0, .95, .35, 1), (1, .50, .10, .70)]), 10)
    c.new_path(); c.move_to(522, 104); c.line_to(632, 119); c.line_to(522, 132); c.close_path(); pinta(c, (1, .92, .45, 1), 8)
    s.write_to_png(OUT + "ml_agulha.png")

def caixa():
    """caixa de som de baile"""
    W, H = 460, 660; s, c = surf(W, H)
    rr(c, 12, 12, 436, 636, 30); pinta(c, lin(0, 0, W, 0, [(0, .20, .15, .28), (.5, .33, .25, .45), (1, .13, .09, .19)]), 16)
    rr(c, 36, 36, 388, 588, 18); c.set_source_rgba(.95, .40, 1, .9); c.set_line_width(6); c.stroke()
    for x, y, r in ((230, 175, 96), (230, 435, 152)):
        elip(c, x, y, r, r); pinta(c, rad(x, y, r, [(0, .75, .77, .85), (.86, .9, .92, .97), (1, .45, .47, .56)]), 11)
        elip(c, x, y, r * .84, r * .84); pinta(c, rad(x, y, r * .84, [(0, .10, .08, .14), (.6, .24, .19, .32), (1, .10, .07, .13)]), 6)
        for k in (.7, .55): elip(c, x, y, r * k, r * k); c.set_source_rgba(.55, .40, .70, .8); c.set_line_width(4); c.stroke()
        elip(c, x, y, r * .32, r * .32); pinta(c, rad(x, y, r * .32, [(0, 1, .65, 1), (1, .65, .15, .85)], x - r * .1, y - r * .1), 7)
    for x in (66, 394):
        for y in (66, 594): elip(c, x, y, 11, 11); pinta(c, (.85, .87, .93, 1), 5)
    s.write_to_png(OUT + "ml_caixa.png")

def globo():
    W, H = 440, 560; s, c = surf(W, H); m, y0, R = 220, 350, 190
    c.move_to(m, 0); c.line_to(m, 160); c.set_source_rgba(*INK); c.set_line_width(14); c.stroke_preserve(); c.set_source_rgba(.85, .87, .93, 1); c.set_line_width(6); c.stroke()
    elip(c, m, y0, R, R); pinta(c, (.4, .35, .55, 1), 16); c.save(); elip(c, m, y0, R - 4, R - 4); c.clip()
    cores = [(1, .55, .95), (.5, .9, 1), (1, .92, .55), (.75, .6, 1), (1, 1, 1), (.62, .66, .82), (.45, .42, .66)]
    n = 11
    for i in range(n):
        a0, a1 = -math.pi / 2 + math.pi * i / n, -math.pi / 2 + math.pi * (i + 1) / n
        for j in range(n):
            b0, b1 = -math.pi / 2 + math.pi * j / n, -math.pi / 2 + math.pi * (j + 1) / n
            P = [(m + R * math.cos(a) * math.sin(b), y0 + R * math.sin(a)) for a, b in ((a0, b0), (a0, b1), (a1, b1), (a1, b0))]
            c.new_path(); [c.line_to(*p) for p in P]; c.close_path(); k = cores[rng.integers(len(cores))]; l = .72 + .28 * math.cos((a0 + .8)) * math.cos(b0 + .7)
            c.set_source_rgba(*[v * l for v in k], 1); c.fill_preserve(); c.set_source_rgba(.16, .12, .25, 1); c.set_line_width(3.5); c.stroke()
    c.restore(); c.set_source(rad(150, 270, 80, [(0, 1, 1, 1, .95), (1, 1, 1, 1, 0)])); c.arc(150, 270, 80, 0, 6.29); c.fill()
    rr(c, m - 30, 142, 60, 34, 8); pinta(c, (.85, .87, .93, 1), 8)
    s.write_to_png(OUT + "ml_globo.png")

def mesa():
    """mesa de DJ: dois toca-discos e o mixer"""
    W, H = 760, 400; s, c = surf(W, H)
    rr(c, 14, 150, 732, 236, 22); pinta(c, lin(0, 150, 0, 386, [(0, .36, .16, .52), (1, .14, .06, .24)]), 14)
    for k in range(9):
        h = 30 + 90 * abs(math.sin(k * 1.9)); c.rectangle(100 + k * 64, 350 - h, 40, h); c.set_source_rgba(*[(1, .4, .9), (.4, .9, 1), (1, .85, .35)][k % 3], .9); c.fill()
    rr(c, 14, 92, 732, 84, 16); pinta(c, lin(0, 92, 0, 176, [(0, .80, .82, .90), (1, .45, .46, .58)]), 13)
    for x in (165, 595):
        elip(c, x, 108, 132, 44); pinta(c, (.09, .07, .12, 1), 9)
        for k in (.8, .62): elip(c, x, 106, 132 * k, 44 * k); c.set_source_rgba(.5, .45, .6, .8); c.set_line_width(3); c.stroke()
        elip(c, x, 105, 44, 15); pinta(c, (.95, .35, .95, 1), 5)
    for k in range(3): rr(c, 336 + k * 32, 104, 22, 52, 6); pinta(c, (.12, .10, .18, 1), 4); c.rectangle(334 + k * 32, 112 + 14 * ((k * 2) % 3), 26, 13); pinta(c, [(1, .4, .9, 1), (.4, .9, 1, 1), (1, .85, .35, 1)][k], 4)
    s.write_to_png(OUT + "ml_mesa.png")

def ruido(d, lo, hi):
    n = int(d * SR); F = np.fft.rfft(rng.standard_normal(n)); f = np.fft.rfftfreq(n, 1 / SR); F[(f < lo) | (f > hi)] = 0; x = np.fft.irfft(F, n); return x / np.abs(x).max()

def sons():
    d = .9; t = tt(d); save("ml_grave", np.tanh(2.2 * np.sin(6.283 * np.cumsum(42 + 60 * np.exp(-t * 14)) / SR)) * np.exp(-t * 3.4) + .25 * ruido(d, 60, 500) * np.exp(-t * 7))
    d = 2.6; t = tt(d); u = t / d; f = 180 * 2 ** (3.3 * u)                                     # subida antes do drop
    x = (.5 * np.sign(np.sin(6.283 * np.cumsum(f) / SR)) + .5 * np.sin(6.283 * np.cumsum(f * 1.503) / SR)) * (.25 + .75 * u) * (.55 + .45 * np.sign(np.sin(6.283 * np.cumsum(4 + 14 * u) / SR)))
    save("ml_sobe", x + .8 * ruido(d, 1500, 11000) * u ** 2)
    d = 1.5; t = tt(d); w = np.sin(6.283 * np.cumsum(46 + 90 * np.exp(-t * 11)) / SR)
    save("ml_drop", np.tanh(3 * w) * np.exp(-t * 2.2) + .7 * ruido(d, 80, 3000) * np.exp(-t * 8) + .35 * np.sign(np.sin(6.283 * 92 * t)) * (.5 + .5 * np.sin(6.283 * 6 * t)) * np.exp(-t * 2))
    d = .42; t = tt(d); f = 700 + 900 * np.sin(6.283 * 3.6 * t) ; save("ml_scratch", (np.sin(6.283 * np.cumsum(np.abs(f)) / SR) * .5 + ruido(d, 900, 7000)) * np.abs(np.sin(6.283 * 3.6 * t)) ** .6)
    d = .5; t = tt(d); save("ml_agulha", ruido(d, 3000, 12000) * np.exp(-t * 9) * .6 + np.sin(6.283 * np.cumsum(2600 - 2600 * t) / SR) * np.exp(-t * 6))

if __name__ == "__main__":
    for g in (agulha, caixa, globo, mesa, sons): g()
    print("ok")
