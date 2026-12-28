"""Peças dos poderes da Raposa, do Jacaré e do Macaco (28/12/2026). Rodar da pasta fudjango-fight: python3 tools/make_fx_grupo6.py"""
import math, os, sys
import numpy as np, cairocffi as cairo
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_fx_sanka import OUT, INK, SR, surf, lin, rad, rr, pinta, elip, save, tt, poe
from make_fx_milly import ruido
from make_fx_grupo1 import P, risco, MAD, FERRO
from make_fx_grupo2 import curva, fim
from make_fx_grupo3 import OURO, PRETO
from make_fx_grupo5 import grosso, folha, VERDE, VERM
NEON = [(0, .72, 1, .42), (.5, .30, .88, .26), (1, .08, .46, .14)]; JAC = [(0, .66, .84, .32), (.55, .38, .58, .18), (1, .18, .32, .10)]; LAMA = [(0, .74, .54, .34), (.6, .50, .33, .18), (1, .28, .17, .09)]; BAN = [(0, 1, .96, .48), (.5, 1, .84, .20), (1, .84, .58, .08)]
def camuflado(c, cam, W, H, seed):
    r = np.random.default_rng(seed); c.save(); cam(); c.clip()
    for cor in ((.24, .36, .14), (.56, .58, .30), (.16, .20, .10)):
        for _ in range(8): x, y, q = r.random() * W, r.random() * H, 30 + 46 * r.random(); curva(c, [(x + q * (1 + .5 * r.random()) * math.cos(a), y + q * .7 * (1 + .5 * r.random()) * math.sin(a)) for a in np.arange(0, 6.2, .9)]); c.set_source_rgba(*cor, .9); c.fill()
    c.restore(); cam(); c.set_source_rgba(*INK); c.set_line_width(17); c.stroke()
# ---------------- Raposa
def carta():
    W, H = 260, 360; s, c = surf(W, H); rr(c, 14, 14, 232, 332, 28); pinta(c, (1, 1, .98, 1), 13); rr(c, 36, 36, 188, 288, 16); pinta(c, lin(36, 36, 224, 324, NEON), 8)
    P(c, [(130, 92), (190, 180), (130, 268), (70, 180)], (1, 1, 1, 1), 9); P(c, [(98, 150), (112, 170), (148, 170), (162, 150), (158, 196), (130, 222), (102, 196)], (.98, .55, .16, 1), 7); fim(s, "ra_carta")
def placa():
    W, H = 420, 840; s, c = surf(W, H); rr(c, 190, 14, 40, 560, 14); pinta(c, lin(190, 0, 230, 0, FERRO), 12); c.save(); c.translate(210, 640); c.rotate(math.pi / 4); rr(c, -138, -138, 276, 276, 28); c.restore(); pinta(c, (1, .84, .14, 1), 17); c.save(); c.translate(210, 640); c.rotate(math.pi / 4); rr(c, -114, -114, 228, 228, 18); c.restore(); c.set_source_rgba(*INK); c.set_line_width(9); c.stroke(); P(c, [(188, 740), (232, 740), (222, 620), (198, 620)], INK + (1,), 2); elip(c, 210, 574, 22, 22); pinta(c, INK + (1,), 2); fim(s, "ra_placa")
def patinete():
    W, H = 760, 620; s, c = surf(W, H)
    for x in (140, 620): elip(c, x, 520, 78, 78); pinta(c, (.13, .14, .17, 1), 14); elip(c, x, 520, 40, 40); pinta(c, (.45, 1, .4, 1), 9); elip(c, x, 520, 11, 11); pinta(c, INK + (1,), 1)
    grosso(c, [(620, 520), (560, 120), (548, 60)], 28, lin(540, 0, 640, 0, FERRO), 11); grosso(c, [(470, 70), (620, 50)], 26, lin(0, 40, 0, 80, PRETO), 10); grosso(c, [(130, 440), (480, 440), (596, 390)], 42, lin(0, 410, 0, 470, NEON), 13); elip(c, 590, 170, 26, 30); pinta(c, (1, 1, .7, 1), 10); fim(s, "ra_patinete")
def surpresa():
    W, H = 460, 860; s, c = surf(W, H); q = [(230 + 62 * math.sin(y * .075), y) for y in range(300, 590, 4)]; grosso(c, q, 20, lin(160, 0, 300, 0, FERRO), 9)
    elip(c, 230, 190, 128, 124); pinta(c, rad(230, 190, 128, [(0, 1, .78, .42), (1, .92, .46, .12)], 190, 150), 15)
    for sg in (-1, 1): P(c, [(230 + sg * 50, 90), (230 + sg * 130, 10), (230 + sg * 124, 140)], (.96, .54, .16, 1), 13); elip(c, 230 + sg * 46, 170, 22, 28); pinta(c, (1, 1, 1, 1), 8); elip(c, 230 + sg * 42, 176, 9, 13); pinta(c, INK + (1,), 1)
    c.new_path(); c.arc(230, 220, 62, .2, 2.94); c.close_path(); pinta(c, (.75, .1, .14, 1), 10); elip(c, 230, 212, 16, 12); pinta(c, INK + (1,), 1)
    rr(c, 60, 580, 340, 270, 16); pinta(c, lin(60, 0, 400, 0, NEON), 17); P(c, [(60, 580), (20, 500), (100, 500), (130, 580)], (.2, .66, .2, 1), 12)
    for x, y in ((150, 660), (310, 660), (230, 770)): P(c, [(x + (34 if k % 2 == 0 else 15) * math.cos(k * .628 - 1.57), y + (34 if k % 2 == 0 else 15) * math.sin(k * .628 - 1.57)) for k in range(10)], (1, .9, .3, 1), 8)
    fim(s, "ra_surpresa")
def alvo():
    W, H = 460, 640; s, c = surf(W, H)
    for a, b in (((140, 380), (70, 620)), ((320, 380), (390, 620))): grosso(c, [a, b], 24, lin(0, 380, 0, 620, MAD), 10)
    for r, k in ((212, (1, 1, 1)), (168, (.94, .22, .22)), (122, (1, 1, 1)), (78, (.94, .22, .22)), (34, (1, .9, .3))): elip(c, 230, 230, r, r); pinta(c, k + (1,), 13 if r == 212 else 8)
    fim(s, "ra_alvo")
def copo():
    W, H = 560, 700; s, c = surf(W, H); P(c, [(140, 60), (420, 60), (520, 650), (40, 650)], lin(40, 0, 520, 0, VERM), 19); elip(c, 280, 60, 141, 26); pinta(c, (.62, .06, .12, 1), 13); rr(c, 24, 610, 512, 70, 22); pinta(c, lin(24, 0, 536, 0, OURO), 15); P(c, [(118, 190), (442, 190), (456, 270), (104, 270)], lin(100, 0, 460, 0, OURO), 12)
    c.move_to(170, 100); c.line_to(120, 570); c.set_source_rgba(1, .8, .8, .7); c.set_line_width(24); c.set_line_cap(1); c.stroke(); fim(s, "ra_copo")
def domino():
    for n, pts in (("ra_domino", ((-1, -1), (1, 1), (0, 0))), ("ra_domino2", ((-1, -1), (1, 1), (-1, 1), (1, -1)))):
        W, H = 420, 800; s, c = surf(W, H); rr(c, 16, 16, 388, 768, 44); pinta(c, lin(16, 0, 404, 0, [(0, .30, .32, .38), (.4, .16, .17, .22), (1, .05, .05, .08)]), 17); c.move_to(50, 400); c.line_to(370, 400); c.set_source_rgba(.55, 1, .42, 1); c.set_line_width(15); c.stroke()
        for cy in (208, 592):
            for dx, dy in pts: elip(c, 210 + 96 * dx, cy + 96 * dy, 38, 38); pinta(c, (.62, 1, .45, 1), 9)
        fim(s, n)
# ---------------- Jacaré
def lama():
    W = 440; s, c = surf(W, W); r = np.random.default_rng(3); curva(c, [(220 + (200 if k % 2 == 0 else 138) * r.uniform(.88, 1.05) * math.cos(k * .3307), 220 + (200 if k % 2 == 0 else 138) * r.uniform(.88, 1.05) * math.sin(k * .3307)) for k in range(19)]); pinta(c, rad(220, 220, 210, LAMA, 170, 160), 16); elip(c, 160, 140, 40, 22); c.set_source_rgba(1, .92, .8, .75); c.fill()
    for x, y in ((280, 250), (190, 300), (290, 160)): elip(c, x, y, 20, 16); c.set_source_rgba(.24, .14, .07, .6); c.fill()
    fim(s, "jc_lama")
def tora():
    W, H = 260, 840; s, c = surf(W, H); rr(c, 60, 14, 80, 210, 26); pinta(c, lin(60, 0, 140, 0, LAMA), 14); rr(c, 24, 200, 200, 620, 60); pinta(c, lin(24, 0, 224, 0, MAD), 17)
    for x, a, b in ((70, 260, 540), (110, 330, 760), (156, 250, 600), (190, 420, 740)): c.move_to(x, a); c.curve_to(x + 12, (a + b) / 2, x - 12, (a + b) / 2, x, b); c.set_source_rgba(.32, .16, .06, .8); c.set_line_width(9); c.stroke()
    curva(c, [(24, 640), (90, 610), (150, 660), (224, 620), (224, 800), (124, 826), (24, 790)]); pinta(c, (.36, .58, .22, 1), 12); fim(s, "jc_tora")
def barco():
    W, H = 960, 620; s, c = surf(W, H); elip(c, 190, 200, 172, 172); c.set_source_rgba(.75, .9, .7, .25); c.fill()
    for a in (.4, 2.5, 4.6): c.save(); c.translate(190, 200); c.rotate(a); curva(c, [(0, -20), (150, -34), (160, 10), (0, 22)]); pinta(c, (.85, .88, .92, 1), 10); c.restore()
    for w, k in ((34, INK + (1,)), (18, (.74, .78, .86, 1))): elip(c, 190, 200, 172, 172); c.set_line_width(w); c.set_source_rgba(*k); c.stroke()
    elip(c, 190, 200, 30, 30); pinta(c, (.95, .3, .2, 1), 11); grosso(c, [(190, 370), (190, 450)], 34, lin(170, 0, 210, 0, FERRO), 11)
    pts = [(30, 420), (860, 420), (940, 360), (900, 520), (800, 590), (110, 590), (50, 520)]
    def cam(): c.new_path(); [c.line_to(*p) for p in pts]; c.close_path()
    cam(); c.set_source_rgba(.42, .50, .22, 1); c.fill(); camuflado(c, cam, W, 1100, 5); rr(c, 380, 330, 200, 96, 24); pinta(c, (.18, .19, .16, 1), 14)
    P(c, [(700, 480), (890, 440), (872, 520), (780, 552)], (1, 1, .94, 1), 10); [(c.move_to(720 + 38 * k, 478 - 8 * k), c.line_to(738 + 38 * k, 520 - 4 * k), c.line_to(756 + 38 * k, 470 - 8 * k), c.set_source_rgba(*INK), c.set_line_width(8), c.stroke()) for k in range(4)]; fim(s, "jc_barco")
def coturno():
    W, H = 520, 560; s, c = surf(W, H); P(c, [(90, 24), (290, 24), (300, 250), (440, 330), (490, 400), (486, 470), (70, 470), (80, 260)], lin(60, 0, 490, 0, [(0, .42, .40, .40), (.5, .22, .21, .23), (1, .10, .09, .11)]), 18); rr(c, 54, 462, 446, 78, 18); pinta(c, (.14, .13, .14, 1), 15)
    for x in range(80, 490, 56): rr(c, x, 516, 30, 30, 5); pinta(c, (.3, .29, .3, 1), 7)
    for k in range(6): c.move_to(188, 70 + 36 * k); c.line_to(300, 54 + 36 * k); c.set_source_rgba(.92, .84, .6, 1); c.set_line_width(12); c.stroke()
    fim(s, "jc_coturno")
def escudo():
    W, H = 500, 640; s, c = surf(W, H); f = lambda: (c.new_path(), c.move_to(250, 16), c.curve_to(330, 70, 420, 80, 480, 70), c.curve_to(490, 330, 420, 530, 250, 624), c.curve_to(80, 530, 10, 330, 20, 70), c.curve_to(80, 80, 170, 70, 250, 16), c.close_path()); f(); pinta(c, lin(20, 0, 480, 0, JAC), 18); c.save(); f(); c.clip()
    for j in range(9):
        for i in range(-1, 7): x, y = 40 + 84 * i + 42 * (j % 2), 90 + 62 * j; elip(c, x, y, 36, 28); pinta(c, (.46, .68, .24, .9), 7)
    c.restore(); f(); c.set_source_rgba(*INK); c.set_line_width(18); c.stroke(); elip(c, 250, 290, 92, 92); pinta(c, lin(160, 0, 340, 0, OURO), 14); P(c, [(196, 270), (304, 270), (290, 336), (210, 336)], (1, 1, .95, 1), 9); [(c.move_to(210 + 22 * k, 272), c.line_to(221 + 22 * k, 300), c.line_to(232 + 22 * k, 272), c.set_source_rgba(*INK), c.set_line_width(7), c.stroke()) for k in range(4)]; fim(s, "jc_escudo")
def tanque():
    W, H = 1200, 640; s, c = surf(W, H); grosso(c, [(640, 190), (1130, 150)], 50, lin(0, 140, 0, 200, JAC), 14); rr(c, 1090, 106, 92, 92, 16); pinta(c, (.2, .28, .12, 1), 14)
    p1 = [(330, 260), (380, 110), (640, 100), (740, 200), (760, 270)]; p2 = [(60, 270), (980, 270), (1080, 360), (1000, 440), (80, 440), (30, 350)]
    for pts, sd in ((p1, 8), (p2, 9)):
        def cam(): c.new_path(); [c.line_to(*p) for p in pts]; c.close_path()
        cam(); c.set_source_rgba(.42, .50, .22, 1); c.fill(); camuflado(c, cam, W, H, sd)
    rr(c, 440, 60, 130, 50, 14); pinta(c, (.24, .32, .14, 1), 13); rr(c, 40, 410, 1010, 210, 100); pinta(c, (.13, .13, .14, 1), 18)
    for k in range(6): x = 148 + 160 * k; elip(c, x, 515, 72, 72); pinta(c, (.50, .56, .34, 1), 13); elip(c, x, 515, 24, 24); pinta(c, (.85, .86, .7, 1), 8)
    P(c, [(780, 330), (1040, 356), (980, 420), (800, 410)], (1, 1, .94, 1), 10); [(c.move_to(800 + 44 * k, 338 + 4 * k), c.line_to(822 + 44 * k, 382), c.line_to(844 + 44 * k, 342 + 4 * k), c.set_source_rgba(*INK), c.set_line_width(8), c.stroke()) for k in range(5)]; elip(c, 560, 180, 26, 22); pinta(c, (1, .9, .2, 1), 10); elip(c, 566, 182, 7, 15); pinta(c, INK + (1,), 1); fim(s, "jc_tanque")
def jacare():
    W, H = 1100, 480; s, c = surf(W, H); curva(c, [(20, 330), (180, 250), (340, 180), (520, 160), (640, 190), (660, 330), (520, 380), (340, 370), (180, 340)]); pinta(c, lin(0, 160, 0, 380, JAC), 17)
    for k in range(9): x = 150 + 56 * k; y = 262 - 100 * math.sin(k / 8 * 2.1); P(c, [(x - 28, y + 24), (x + 28, y + 14), (x, y - 34)], (.30, .48, .14, 1), 10)
    for x in (380, 560): grosso(c, [(x, 340), (x - 40, 420), (x + 30, 446)], 40, lin(0, 330, 0, 450, JAC), 12)
    P(c, [(600, 180), (680, 110), (760, 130), (1060, 40), (1084, 100), (760, 250), (640, 270)], lin(0, 40, 0, 270, JAC), 17); P(c, [(630, 280), (760, 290), (1060, 330), (1070, 386), (720, 380), (620, 350)], lin(0, 270, 0, 390, JAC), 16); P(c, [(660, 262), (770, 246), (800, 292), (700, 300)], (.80, .2, .26, 1), 8)
    for k in range(6): x = 810 + 46 * k; P(c, [(x - 16, 226 - 22 * k), (x + 18, 212 - 22 * k), (x + 6, 268 - 22 * k)], (1, 1, .95, 1), 7); P(c, [(x - 16, 300 + 5 * k), (x + 16, 304 + 5 * k), (x + 4, 254 + 5 * k)], (1, 1, .95, 1), 7)
    elip(c, 716, 116, 34, 34); pinta(c, (1, .92, .3, 1), 11); elip(c, 724, 116, 8, 22); pinta(c, INK + (1,), 1); elip(c, 1052, 58, 13, 9); pinta(c, INK + (1,), 1); fim(s, "jc_jacare")
# ---------------- Macaco
def uma_banana(c, x, y, a, k, borda=13):
    c.save(); c.translate(x, y); c.rotate(a); c.scale(k, k); c.new_path(); c.move_to(-170, -70); c.curve_to(-120, 90, 80, 130, 190, -30); c.line_to(170, -64); c.curve_to(80, 20, -60, 10, -136, -90); c.close_path(); pinta(c, lin(0, -80, 0, 90, BAN), borda / k); P(c, [(-176, -66), (-136, -88), (-150, -132), (-182, -124)], (.46, .32, .1, 1), 9 / k); P(c, [(166, -62), (190, -30), (206, -52)], (.3, .2, .08, 1), 7 / k); c.move_to(-120, -10); c.curve_to(-60, 60, 60, 70, 140, -10); c.set_source_rgba(1, 1, .8, .7); c.set_line_width(10); c.stroke(); c.restore()
def banana():
    W, H = 460, 300; s, c = surf(W, H); uma_banana(c, 226, 160, 0, 1.1); fim(s, "mm_banana")
    W, H = 560, 820; s, c = surf(W, H); rr(c, 256, 14, 46, 330, 16); pinta(c, lin(256, 0, 302, 0, MAD), 12)
    for y, k in ((340, .82), (450, .98), (570, 1.04), (690, .86)): uma_banana(c, 190, y, 1.0, k * .92); uma_banana(c, 372, y, .25, k * .92); uma_banana(c, 280, y + 26, .65, k)
    fim(s, "mm_cacho")
    W, H = 520, 260; s, c = surf(W, H)
    for a in (-1, 1): curva(c, [(260, 60), (260 + a * 90, 70), (260 + a * 200, 160), (260 + a * 236, 226), (260 + a * 150, 214), (260 + a * 70, 160), (260, 150)]); pinta(c, lin(0, 50, 0, 226, BAN), 14)
    curva(c, [(210, 60), (310, 60), (316, 170), (270, 240), (214, 180)]); pinta(c, lin(0, 50, 0, 240, BAN), 14); rr(c, 236, 16, 48, 60, 12); pinta(c, (.46, .32, .1, 1), 11); fim(s, "mm_casca")
def skate():
    W, H = 820, 220; s, c = surf(W, H); c.new_path(); c.move_to(14, 30); c.curve_to(70, 80, 130, 84, 200, 84); c.line_to(620, 84); c.curve_to(690, 84, 750, 80, 806, 30); c.line_to(796, 74); c.curve_to(740, 126, 700, 130, 620, 130); c.line_to(200, 130); c.curve_to(120, 130, 80, 126, 24, 74); c.close_path(); pinta(c, lin(0, 0, 820, 0, OURO), 14)
    for x in (210, 610): rr(c, x - 50, 126, 100, 26, 8); pinta(c, (.7, .74, .82, 1), 9); [(elip(c, x + d, 172, 34, 34), pinta(c, (.16, .15, .2, 1), 12), elip(c, x + d, 172, 11, 11), pinta(c, (1, .85, .3, 1), 5)) for d in (-38, 38)]
    fim(s, "mm_skate")
def coco():
    W = 360; s, c = surf(W, W); elip(c, 180, 180, 162, 160); pinta(c, rad(180, 180, 162, [(0, .70, .46, .24), (.6, .46, .28, .13), (1, .26, .14, .06)], 130, 120), 15); r = np.random.default_rng(4)
    for _ in range(26): a, q = r.random() * 6.28, 60 + 90 * r.random(); x, y = 180 + q * math.cos(a), 180 + q * math.sin(a); c.move_to(x, y); c.line_to(x + 14, y + 20); c.set_source_rgba(.88, .66, .40, .8); c.set_line_width(6); c.stroke()
    for x, y in ((150, 130), (214, 130), (182, 182)): elip(c, x, y, 17, 19); pinta(c, INK + (1,), 1)
    fim(s, "mm_coco")
def mao():
    W, H = 420, 380; s, c = surf(W, H); g = lin(0, 40, 0, 340, [(0, .86, .60, .38), (1, .52, .30, .16)]); rr(c, 14, 126, 110, 132, 30); pinta(c, (.36, .22, .12, 1), 14)
    for y0, y1 in ((96, 60), (150, 134), (206, 214), (258, 292)): grosso(c, [(200, y0 + 20), (320, y1), (392, y1 + (24 if y1 < 180 else -24))], 42, g, 12)
    curva(c, [(96, 130), (180, 80), (266, 100), (290, 190), (264, 286), (176, 300), (96, 250)]); pinta(c, g, 14); grosso(c, [(170, 280), (220, 350)], 42, g, 12); elip(c, 190, 190, 50, 56); c.set_source_rgba(1, .82, .62, .7); c.fill(); fim(s, "mm_mao")
def bananeira():
    W, H = 900, 1100; s, c = surf(W, H); P(c, [(390, 1090), (530, 1090), (500, 420), (420, 420)], lin(390, 0, 530, 0, [(0, .74, .84, .42), (.6, .48, .60, .24), (1, .28, .38, .14)]), 18)
    for y in range(480, 1080, 90): c.new_path(); c.move_to(404, y); c.curve_to(440, y + 34, 490, y + 34, 516, y); c.set_source_rgba(.22, .30, .1, .8); c.set_line_width(10); c.stroke()
    for a, k in ((-2.95, 3.4), (-.2, 3.4), (-2.5, 3.9), (-.65, 3.9), (-2.0, 3.6), (-1.15, 3.6), (-1.57, 3.7)): folha(c, 460, 430, a, k, (.26, .72, .24))
    for x, y, a in ((560, 520, .9), (610, 560, .5), (560, 600, .8), (380, 540, 1.1), (340, 590, .8)): uma_banana(c, x, y, a, .5)
    fim(s, "mm_bananeira")
def canhao():
    W, H = 900, 480; s, c = surf(W, H); P(c, [(90, 110), (760, 60), (760, 420), (90, 370)], lin(0, 60, 0, 420, VERM), 19); elip(c, 90, 240, 66, 132); pinta(c, lin(0, 110, 0, 370, VERM), 17); rr(c, 750, 36, 106, 408, 26); pinta(c, lin(0, 36, 0, 444, OURO), 17); elip(c, 852, 240, 34, 160); pinta(c, (.10, .08, .12, 1), 13)
    for x in (250, 430, 610): P(c, [(x, 240 - (62 if 1 else 0)), (x + 18, 220), (x + 60, 218), (x + 26, 244), (x + 40, 288), (x, 262), (x - 40, 288), (x - 26, 244), (x - 60, 218), (x - 18, 220)], (1, .9, .35, 1), 9)
    risco(c, [(50, 150), (24, 80), (70, 30)], 22, INK + (1,)); risco(c, [(50, 150), (24, 80), (70, 30)], 10, (.95, .88, .7, 1)); fim(s, "mm_canhao")
    W = 420; s, c = surf(W, W); elip(c, 210, 210, 192, 192); pinta(c, lin(20, 20, 400, 400, OURO), 17); elip(c, 210, 210, 150, 150); pinta(c, (.45, .16, .10, 1), 12); [(c.move_to(210 - 146 * math.cos(a), 210 - 146 * math.sin(a)), c.line_to(210 + 146 * math.cos(a), 210 + 146 * math.sin(a)), c.set_source_rgba(1, .84, .32, 1), c.set_line_width(26), c.stroke()) for a in (0, .785, 1.571, 2.356)]; elip(c, 210, 210, 42, 42); pinta(c, lin(170, 0, 250, 0, OURO), 13); fim(s, "mm_roda")
def sons():
    d = .9; t = tt(d); x = np.zeros(len(t))
    for k, b in enumerate((0, .16, .32, .5)): u = tt(.15); poe(x, np.sin(6.283 * np.cumsum(620 + 520 * np.sin(math.pi * u / .15) + 60 * k) / SR) * np.sin(math.pi * u / .15), b, .8)
    save("g6_macaco", x); d = .35; t = tt(d); save("g6_carta", ruido(d, 1800, 9000) * np.exp(-t * 26) + .5 * ruido(d, 500, 2500) * np.exp(-((t - .05) / .02) ** 2)); d = .45; t = tt(d); save("g6_domino", 1.1 * np.sin(6.283 * 420 * t) * np.exp(-t * 34) + .9 * ruido(d, 700, 6000) * np.exp(-t * 60) + .7 * np.sin(6.283 * 120 * t) * np.exp(-t * 20))
if __name__ == "__main__":
    for g in (carta, placa, patinete, surpresa, alvo, copo, domino, lama, tora, barco, coturno, escudo, tanque, jacare, banana, skate, coco, mao, bananeira, canhao, sons): g()
    print("ok")
