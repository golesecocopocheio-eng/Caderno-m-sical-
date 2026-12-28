"""Peças dos poderes de Lucas Curumim, Barolo e Alexandre (27/12/2026). Rodar da pasta fudjango-fight: python3 tools/make_fx_grupo1.py"""
import math, os, sys
import numpy as np, cairocffi as cairo
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_fx_sanka import OUT, INK, SR, surf, lin, rad, rr, pinta, elip, save, tt, poe
from make_fx_milly import ruido
rng = np.random.default_rng(21)
def P(c, pts, fill, lw=10):
    c.new_path(); [c.line_to(*p) for p in pts]; c.close_path(); pinta(c, fill, lw)
def risco(c, pts, w, cor):
    c.new_path(); [c.line_to(*p) for p in pts]; c.set_line_width(w); c.set_source_rgba(*cor); c.stroke()
MAD = [(0, .86, .58, .30), (.5, .72, .43, .19), (1, .46, .24, .10)]; FERRO = [(0, .88, .90, .95), (.45, .62, .65, .73), (1, .33, .35, .43)]

# ---------------- Lucas Curumim
def tarrafa():
    W = 520; s, c = surf(W, W); m = 260
    elip(c, m, m, 226, 226); c.set_source_rgba(.75, .92, 1, .18); c.fill()
    for w, cor in ((9, INK + (.9,)), (4.5, (.93, .97, 1, 1))):
        for k in range(14):
            a = k * 6.2832 / 14
            for sg in (1, -1): risco(c, [(m + r * math.cos(a + sg * r / 420), m + r * math.sin(a + sg * r / 420)) for r in range(0, 232, 8)], w, cor)
        elip(c, m, m, 228, 228); c.set_source_rgba(*cor); c.set_line_width(w * 1.9); c.stroke()
    for k in range(18): a = k * 6.2832 / 18; elip(c, m + 232 * math.cos(a), m + 232 * math.sin(a), 16, 16); pinta(c, (.55, .58, .68, 1), 7)
    s.write_to_png(OUT + "lu_tarrafa.png")
def remo():
    W, H = 200, 820; s, c = surf(W, H)
    rr(c, 84, 30, 32, 560, 14); pinta(c, lin(84, 0, 116, 0, MAD), 11); rr(c, 58, 14, 84, 34, 15); pinta(c, lin(0, 14, 0, 48, MAD), 11)
    c.new_path(); c.move_to(100, 540); c.curve_to(30, 580, 26, 640, 34, 740); c.curve_to(44, 812, 156, 812, 166, 740); c.curve_to(174, 640, 170, 580, 100, 540); c.close_path(); pinta(c, lin(30, 0, 170, 0, [(0, .20, .62, .95), (1, .06, .30, .66)]), 12)
    for y in (680, 720): c.move_to(40, y); c.line_to(160, y); c.set_source_rgba(1, .87, .3, 1); c.set_line_width(13); c.stroke()
    s.write_to_png(OUT + "lu_remo.png")
def prancha():
    W, H = 760, 170; s, c = surf(W, H)
    c.new_path(); c.move_to(16, 62); c.curve_to(110, 128, 560, 132, 744, 26); c.curve_to(690, 150, 120, 168, 16, 62); c.close_path(); pinta(c, lin(0, 20, 0, 150, [(0, 1, .86, .35), (.55, 1, .55, .2), (1, .82, .25, .15)]), 12)
    for x in (230, 300, 370): c.move_to(x, 114); c.line_to(x + 34, 134); c.set_source_rgba(.1, .45, .65, 1); c.set_line_width(13); c.stroke()
    s.write_to_png(OUT + "lu_prancha.png")
def peixe():
    W, H = 420, 720; s, c = surf(W, H)          # pulando para cima
    c.new_path(); c.move_to(210, 20); c.curve_to(330, 120, 350, 330, 240, 520); c.line_to(180, 520); c.curve_to(70, 330, 90, 120, 210, 20); c.close_path(); pinta(c, lin(80, 0, 340, 0, [(0, .15, .55, .85), (.5, .45, .88, .95), (1, .95, .98, 1)]), 13)
    P(c, [(186, 505), (234, 505), (330, 690), (212, 620), (90, 690)], lin(0, 505, 0, 690, [(0, .2, .6, .9), (1, .08, .3, .6)]), 12)
    for sg in (-1, 1): P(c, [(210 + sg * 90, 240), (210 + sg * 205, 330), (210 + sg * 185, 395), (210 + sg * 92, 350)], (.25, .72, .95, 1), 11)
    for y in range(230, 470, 48):
        for x in (160, 210, 260): c.new_path(); c.arc(x, y, 22, .25, 2.9); c.set_source_rgba(.05, .3, .55, .55); c.set_line_width(5); c.stroke()
    for x in (165, 255): elip(c, x, 142, 25, 25); pinta(c, (1, 1, 1, 1), 8); elip(c, x + 3, 136, 10, 11); pinta(c, INK + (1,), 1)
    c.new_path(); c.arc(210, 72, 30, .3, 2.84); c.set_source_rgba(*INK); c.set_line_width(9); c.stroke()
    s.write_to_png(OUT + "lu_peixe.png")
def anzol():
    W, H = 260, 300; s, c = surf(W, H)
    for w, cor in ((40, INK + (1,)), (22, (.86, .88, .94, 1)), (7, (1, 1, 1, .9))):
        c.new_path(); c.move_to(20, 60); c.line_to(150, 60); c.curve_to(245, 70, 245, 250, 140, 250); c.curve_to(80, 250, 66, 200, 78, 160); c.set_source_rgba(*cor); c.set_line_width(w); c.stroke()
    P(c, [(56, 172), (84, 120), (112, 176)], (.86, .88, .94, 1), 9); elip(c, 28, 60, 22, 22); pinta(c, (1, .35, .25, 1), 9)
    s.write_to_png(OUT + "lu_anzol.png")
def fogueira():
    W, H = 460, 540; s, c = surf(W, H); by = 430
    from make_fx_kelvin2 import lingua
    c.set_source(rad(230, 330, 230, [(0, 1, .65, .2, .7), (1, 1, .4, .1, 0)])); c.arc(230, 300, 228, 0, 6.29); c.fill()
    for e, st in ((1, [(0, .9, .2, .05), (1, 1, .4, .05)]), (.72, [(0, 1, .5, .08), (1, 1, .72, .15)]), (.42, [(0, 1, .9, .4), (1, 1, 1, .8)])):
        for x, w, h, t in ((150, 110, 260, -20), (230, 150, 390, 14), (312, 110, 240, 24)): lingua(c, x, by, w * (.5 + .5 * e), h * e, t, lin(0, by - h * e, 0, by, st))
    for a, x in ((.35, 230), (-.35, 230)):
        c.save(); c.translate(x, 452); c.rotate(a); rr(c, -180, -26, 360, 52, 24); pinta(c, lin(0, -26, 0, 26, MAD), 11); elip(c, 168, 0, 15, 22); pinta(c, (.95, .75, .48, 1), 6); c.restore()
    s.write_to_png(OUT + "lu_fogueira.png")
def barco():
    W, H = 900, 860; s, c = surf(W, H)
    rr(c, 430, 30, 26, 600, 10); pinta(c, lin(430, 0, 456, 0, MAD), 11)
    c.new_path(); c.move_to(470, 50); c.curve_to(700, 200, 790, 400, 800, 560); c.line_to(470, 560); c.close_path(); pinta(c, lin(470, 0, 800, 0, [(0, 1, .97, .88), (1, .86, .80, .68)]), 13)
    for k, cor in enumerate(((.12, .62, .28), (1, .82, .15), (.86, .14, .14))): c.new_path(); y = 380 + 44 * k; c.move_to(474, y); c.line_to(752 + 12 * k, y); c.set_source_rgba(*cor, .95); c.set_line_width(34); c.stroke()
    c.new_path(); c.move_to(415, 120); c.curve_to(300, 300, 200, 430, 150, 560); c.line_to(415, 560); c.close_path(); pinta(c, lin(150, 0, 415, 0, [(0, .86, .80, .68), (1, 1, .97, .88)]), 13)
    c.new_path(); c.move_to(24, 610); c.curve_to(250, 660, 650, 660, 880, 580); c.curve_to(830, 760, 740, 830, 640, 834); c.line_to(230, 834); c.curve_to(120, 820, 50, 730, 24, 610); c.close_path(); pinta(c, lin(0, 610, 0, 834, [(0, .20, .62, .92), (.5, .10, .42, .76), (1, .05, .22, .48)]), 15)
    c.new_path(); c.move_to(38, 650); c.curve_to(260, 704, 650, 704, 862, 628); c.set_source_rgba(1, .87, .3, 1); c.set_line_width(18); c.stroke()
    c.select_font_face("DejaVu Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(66); c.move_to(265, 778); c.set_source_rgba(1, 1, 1, 1); c.show_text("CURUMIM")
    s.write_to_png(OUT + "lu_barco.png")

# ---------------- Barolo
def pizza():
    W = 460; s, c = surf(W, W); m = 230
    elip(c, m, m, 214, 214); pinta(c, rad(m, m, 214, [(0, .95, .72, .36), (.86, .90, .60, .26), (1, .62, .33, .12)]), 13)
    elip(c, m, m, 172, 172); pinta(c, rad(m, m, 172, [(0, .92, .25, .13), (1, .74, .12, .08)]), 5)
    for k in range(9): a = k * 2.4; r = 34 + 13.5 * k; elip(c, m + r * math.cos(a), m + r * math.sin(a), 32, 26); pinta(c, (1, .97, .86, 1), 5)
    for k in range(6):
        a = k * 1.05 + .4; r = 92 if k % 2 else 130; c.save(); c.translate(m + r * math.cos(a), m + r * math.sin(a)); c.rotate(a); c.new_path(); c.move_to(-34, 0); c.curve_to(-10, -26, 18, -20, 36, 0); c.curve_to(18, 20, -10, 26, -34, 0); c.close_path(); pinta(c, (.18, .60, .22, 1), 6); c.restore()
    s.write_to_png(OUT + "ba_pizza.png")
def rolo():
    """rolo de massa gigante visto em perspectiva, rolando de frente"""
    W, H = 640, 520; s, c = surf(W, H)
    rr(c, 505, 60, 120, 58, 24); pinta(c, lin(0, 60, 0, 118, MAD), 12)
    c.new_path(); c.move_to(170, 500); c.curve_to(20, 480, 10, 190, 170, 170); c.line_to(480, 20); c.curve_to(600, 30, 600, 290, 480, 330); c.close_path(); pinta(c, lin(250, 90, 400, 420, [(0, .98, .80, .50), (.4, .88, .60, .30), (1, .55, .30, .13)]), 15)
    for k in (.25, .5, .75): c.new_path(); c.move_to(170 + 290 * k, 180 - 150 * k); c.curve_to(262 + 290 * k, 230 - 150 * k, 262 + 290 * k, 430 - 150 * k, 180 + 290 * k, 492 - 158 * k); c.set_source_rgba(.50, .27, .11, .5); c.set_line_width(7); c.stroke()
    elip(c, 170, 335, 118, 165); pinta(c, rad(170, 335, 165, [(0, .96, .76, .48), (.85, .84, .56, .28), (1, .60, .34, .15)], 140, 290), 14)
    elip(c, 170, 335, 52, 72); pinta(c, (.50, .27, .11, 1), 10); rr(c, 60, 306, 116, 62, 26); pinta(c, lin(0, 306, 0, 368, MAD), 12)
    for k in range(24): u = rng.random(); x, y = 200 + 300 * u, 330 - 150 * u + 130 * (rng.random() - .5); elip(c, x, y, 5 + 11 * rng.random(), 5 + 7 * rng.random()); c.set_source_rgba(1, 1, .97, .85); c.fill()
    s.write_to_png(OUT + "ba_rolo.png")
def molho():
    W, H = 820, 230; s, c = surf(W, H)
    c.new_path(); c.move_to(20, 180)
    for x, y in ((70, 120), (120, 160), (180, 70), (250, 140), (330, 40), (400, 130), (490, 60), (560, 140), (650, 90), (710, 160), (800, 180)): c.curve_to(x - 30, y + 20, x - 20, y, x, y)
    c.curve_to(760, 220, 90, 224, 20, 180); c.close_path(); pinta(c, lin(0, 40, 0, 220, [(0, 1, .36, .18), (1, .72, .08, .05)]), 12)
    for x, y, r in ((300, 24, 16), (560, 34, 20), (150, 40, 13), (690, 46, 14)): elip(c, x, y, r, r); pinta(c, (.95, .24, .12, 1), 7)
    c.new_path(); c.move_to(120, 178); c.curve_to(300, 150, 500, 156, 660, 176); c.set_source_rgba(1, .75, .62, .7); c.set_line_width(12); c.stroke()
    s.write_to_png(OUT + "ba_molho.png")
def queijo():
    W, H = 330, 300; s, c = surf(W, H)
    P(c, [(20, 130), (300, 40), (312, 120), (30, 210)], lin(0, 40, 0, 210, [(0, 1, .93, .62), (1, .96, .78, .36)]), 12); P(c, [(30, 210), (312, 120), (312, 216), (36, 282)], lin(0, 120, 0, 282, [(0, .98, .82, .42), (1, .84, .58, .20)]), 12)
    for x, y, r in ((110, 226, 17), (200, 196, 21), (270, 172, 13), (160, 246, 10)): elip(c, x, y, r, r * .85); pinta(c, (.76, .50, .16, 1), 5)
    s.write_to_png(OUT + "ba_queijo.png")
def fio():
    W, H = 640, 90; s, c = surf(W, H)
    for k in range(5):
        pt = [(x, 45 + 13 * math.sin(x * .045 + k * 1.3) + (k - 2) * 9) for x in range(0, 645, 8)]; risco(c, pt, 17, INK + (1,)); risco(c, pt, 10, (1, .84, .42, 1)); risco(c, [(x, y - 2) for x, y in pt], 3, (1, .96, .75, .9))
    s.write_to_png(OUT + "ba_fio.png")
def forno():
    W, H = 860, 820; s, c = surf(W, H)
    rr(c, 560, 10, 110, 190, 10); pinta(c, lin(560, 0, 670, 0, [(0, .78, .36, .24), (1, .48, .18, .12)]), 13)
    c.new_path(); c.move_to(30, 800); c.line_to(30, 460); c.curve_to(40, 60, 820, 60, 830, 460); c.line_to(830, 800); c.close_path(); pinta(c, lin(0, 100, 0, 800, [(0, .90, .48, .32), (1, .60, .24, .16)]), 17)
    c.save(); c.new_path(); c.move_to(30, 800); c.line_to(30, 460); c.curve_to(40, 60, 820, 60, 830, 460); c.line_to(830, 800); c.close_path(); c.clip()
    for j, y in enumerate(range(140, 800, 56)):
        c.move_to(0, y); c.line_to(W, y); c.set_source_rgba(.35, .12, .08, .7); c.set_line_width(6); c.stroke()
        for x in range(-40 + 55 * (j % 2), W, 110): c.move_to(x, y); c.line_to(x, y + 56); c.stroke()
    c.restore()
    def boca(e): c.new_path(); c.move_to(430 - 260 * e, 700); c.line_to(430 - 260 * e, 520); c.curve_to(430 - 250 * e, 520 - 300 * e, 430 + 250 * e, 520 - 300 * e, 430 + 260 * e, 520); c.line_to(430 + 260 * e, 700); c.close_path()
    boca(1.16); pinta(c, (.88, .80, .68, 1), 13); boca(1); pinta(c, rad(430, 660, 330, [(0, 1, .85, .35), (.4, 1, .45, .08), (.8, .5, .08, .03), (1, .16, .03, .03)]), 11)
    from make_fx_kelvin2 import lingua
    for x, h in ((260, 150), (350, 220), (440, 190), (530, 230), (610, 140)): lingua(c, x, 694, 90, h, 12, lin(0, 694 - h, 0, 694, [(0, 1, .55, .1), (1, 1, .92, .5)]))
    rr(c, 120, 690, 620, 44, 10); pinta(c, (.80, .72, .62, 1), 12)
    s.write_to_png(OUT + "ba_forno.png")
def panela():
    W, H = 760, 600; s, c = surf(W, H)
    for sg, x in ((-1, 60), (1, 700)): rr(c, x - 56, 190, 112, 66, 22); pinta(c, (.14, .12, .17, 1), 13)
    c.new_path(); c.move_to(84, 70); c.line_to(676, 70); c.line_to(660, 520); c.curve_to(650, 584, 110, 584, 100, 520); c.close_path(); pinta(c, lin(84, 0, 676, 0, [(0, .52, .55, .64), (.22, .96, .97, 1), (.6, .68, .71, .80), (1, .36, .38, .47)]), 16)
    rr(c, 60, 40, 640, 62, 20); pinta(c, lin(60, 0, 700, 0, FERRO), 13); s.write_to_png(OUT + "ba_panela.png")
    W, H = 760, 330; s, c = surf(W, H)
    c.new_path(); c.move_to(50, 270); c.curve_to(120, 90, 640, 90, 710, 270); c.close_path(); pinta(c, lin(50, 0, 710, 0, [(0, .52, .55, .64), (.25, .96, .97, 1), (.6, .68, .71, .80), (1, .36, .38, .47)]), 15)
    rr(c, 36, 252, 688, 56, 20); pinta(c, lin(36, 0, 724, 0, FERRO), 13); rr(c, 300, 96, 160, 46, 18); pinta(c, (.14, .12, .17, 1), 12); rr(c, 540, 66, 44, 92, 12); pinta(c, (.92, .22, .16, 1), 11); elip(c, 562, 52, 34, 30); pinta(c, (.88, .90, .95, 1), 10)
    s.write_to_png(OUT + "ba_tampa.png")

# ---------------- Alexandre
def tampinha():
    W = 260; s, c = surf(W, W); m = 130; pt = []
    for k in range(42): a = k * 6.2832 / 42; r = 118 if k % 2 else 102; pt.append((m + r * math.cos(a), m + r * math.sin(a)))
    P(c, pt, rad(m, m, 118, [(0, 1, .90, .45), (1, .82, .52, .10)], 96, 90), 10); elip(c, m, m, 78, 78); pinta(c, (.78, .12, .12, 1), 8)
    pt = [(m + (54 if k % 2 == 0 else 23) * math.cos(-1.5708 + k * .6283), m + (54 if k % 2 == 0 else 23) * math.sin(-1.5708 + k * .6283)) for k in range(10)]; P(c, pt, (1, .95, .75, 1), 5)
    s.write_to_png(OUT + "al_tampinha.png")
def cerveja():
    W, H = 200, 640; s, c = surf(W, H)
    c.new_path(); c.move_to(76, 40); c.line_to(124, 40); c.line_to(128, 190); c.curve_to(178, 250, 180, 270, 180, 310); c.line_to(180, 590); c.curve_to(178, 622, 22, 622, 20, 590); c.line_to(20, 310); c.curve_to(20, 270, 22, 250, 72, 190); c.close_path(); pinta(c, lin(20, 0, 180, 0, [(0, .36, .16, .05), (.3, .72, .38, .12), (1, .26, .10, .03)]), 12)
    rr(c, 24, 340, 152, 170, 8); pinta(c, lin(0, 340, 0, 510, [(0, 1, .84, .35), (1, .93, .62, .14)]), 8); elip(c, 100, 425, 44, 44); pinta(c, (.78, .12, .12, 1), 6); rr(c, 68, 20, 64, 34, 8); pinta(c, (.95, .80, .32, 1), 9)
    c.move_to(46, 300); c.line_to(44, 330); c.set_source_rgba(1, 1, 1, .6); c.set_line_width(11); c.stroke()
    s.write_to_png(OUT + "al_cerveja.png")
def caneca():
    W, H = 620, 700; s, c = surf(W, H)
    for w, cor in ((74, INK + (1,)), (48, (.82, .92, 1, 1))): c.new_path(); c.arc(470, 400, 108, -1.5, 1.5); c.set_line_width(w); c.set_source_rgba(*cor); c.stroke()
    rr(c, 60, 140, 410, 530, 36); pinta(c, lin(60, 0, 470, 0, [(0, .92, .60, .10), (.35, 1, .82, .28), (1, .84, .48, .06)]), 16)
    for x in (120, 210, 300, 390): rr(c, x, 230, 34, 390, 16); c.set_source_rgba(1, .95, .7, .45); c.fill()
    c.new_path(); c.move_to(40, 190)
    for x, y in ((60, 90), (150, 50), (240, 30), (340, 46), (440, 70), (492, 130), (480, 220)): c.curve_to(x - 30, y - 30, x + 20, y - 20, x, y)
    c.line_to(420, 250); c.curve_to(380, 300, 330, 230, 290, 250); c.curve_to(240, 330, 190, 250, 150, 250); c.curve_to(100, 280, 50, 250, 40, 190); c.close_path(); pinta(c, lin(0, 30, 0, 300, [(0, 1, 1, 1), (1, .95, .90, .78)]), 13)
    s.write_to_png(OUT + "al_caneca.png")
def balao(nome, linhas, cor, lado):
    W, H = 760, 300; s, c = surf(W, H)
    rr(c, 16, 16, 728, 214, 52); pinta(c, cor + (1,), 13); x = 600 if lado > 0 else 160
    P(c, [(x - 46, 226), (x + 46, 226), (x + lado * 70, 288)], cor + (1,), 13); c.rectangle(x - 42, 206, 84, 26); c.set_source_rgba(*cor, 1); c.fill()
    c.select_font_face("DejaVu Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(66 if len(linhas) > 1 else 84)
    for i, l in enumerate(linhas): e = c.text_extents(l); c.move_to(380 - e[2] / 2 - e[0], (108 + i * 78) if len(linhas) > 1 else 152); c.set_source_rgba(1, 1, 1, 1) if lado > 0 else c.set_source_rgba(.1, .1, .16, 1); c.show_text(l)
    s.write_to_png(OUT + nome)
def mesa():
    W, H = 860, 480; s, c = surf(W, H)
    for x in (150, 700): P(c, [(x - 22, 90), (x + 22, 90), (x + 40, 466), (x - 4, 466)] if x > 400 else [(x - 22, 90), (x + 22, 90), (x + 4, 466), (x - 40, 466)], lin(0, 90, 0, 466, FERRO), 12)
    rr(c, 20, 40, 820, 74, 22); pinta(c, lin(0, 40, 0, 114, [(0, 1, .84, .25), (1, .90, .56, .08)]), 14); c.move_to(60, 60); c.line_to(560, 60); c.set_source_rgba(1, 1, .85, .8); c.set_line_width(9); c.stroke()
    s.write_to_png(OUT + "al_mesa.png")

def sons():
    d = 1.2; t = tt(d); f = 2100 + 500 * np.minimum(t * 3, 1) + 40 * np.sin(6.283 * 28 * t); save("cm_apito", (np.sin(6.283 * np.cumsum(f) / SR) + .5 * ruido(d, 2500, 9000)) * np.minimum(1, t * 9) * np.minimum(1, (d - t) * 8))
    d = .8; t = tt(d); save("cm_splash", ruido(d, 300, 6000) * np.minimum(1, t * 40) * np.exp(-t * 5) + .6 * ruido(d, 60, 400) * np.exp(-t * 8))
    d = .45; t = tt(d); save("cm_splat", ruido(d, 200, 2500) * np.exp(-t * 16) + .8 * np.sin(6.283 * np.cumsum(260 * np.exp(-t * 9) + 60) / SR) * np.exp(-t * 11))
    d = .5; t = tt(d); save("cm_boing", np.sin(6.283 * np.cumsum(150 + 130 * t + 45 * np.sin(6.283 * 17 * t)) / SR) * np.exp(-t * 6) + .6 * ruido(d, 60, 500) * np.exp(-t * 22))
    d = .4; t = tt(d); x = np.zeros(len(t)); [poe(x, np.sin(6.283 * f * tt(.3)) * np.exp(-tt(.3) * 11), b, .7) for f, b in ((880, 0), (1319, .08))]; save("cm_plim", x)
    d = 1.4; t = tt(d); x = np.zeros(len(t)); [poe(x, np.sin(6.283 * f * tt(.4)) * np.exp(-tt(.4) * 14) + .4 * np.sin(6.283 * f * 2.7 * tt(.4)) * np.exp(-tt(.4) * 20), b, .6) for f, b in zip(rng.uniform(1800, 4200, 22), rng.exponential(.18, 22))]; save("cm_vidro", x + 1.1 * ruido(d, 2500, 12000) * np.exp(-t * 7))

if __name__ == "__main__":
    for g in (tarrafa, remo, prancha, peixe, anzol, fogueira, barco, pizza, rolo, molho, queijo, fio, forno, panela, tampinha, cerveja, caneca, mesa, sons): g()
    balao("al_balao1.png", ["ELE VAI", "SOCAR?"], (.95, .95, 1), -1); balao("al_balao2.png", ["VAI. ABAIXE", "E RESPONDA"], (.16, .60, .46), 1)
    balao("al_balao3.png", ["E AGORA?"], (.95, .95, 1), -1); balao("al_balao4.png", ["AGORA", "TOMA!"], (.16, .60, .46), 1)
    print("ok")
