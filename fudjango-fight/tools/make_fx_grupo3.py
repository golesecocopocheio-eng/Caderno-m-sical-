"""Peças dos poderes da Mama Condessa, do Evilásio e do Fábio Mirabelli (28/12/2026). Rodar da pasta fudjango-fight: python3 tools/make_fx_grupo3.py"""
import math, os, sys
import numpy as np, cairocffi as cairo
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_fx_sanka import OUT, INK, SR, surf, lin, rad, rr, pinta, elip, save, tt, poe
from make_fx_milly import ruido
from make_fx_grupo1 import P, risco, MAD, FERRO
from make_fx_grupo2 import curva, fim, mancha
rng = np.random.default_rng(23)
OURO = [(0, 1, .92, .52), (.45, .96, .70, .18), (1, .60, .36, .06)]; PRETO = [(0, .30, .29, .36), (1, .08, .08, .12)]; AGUA = [(0, .62, .93, 1), (.5, .20, .66, .96), (1, .06, .34, .72)]
def coroa(c, x, y, w, lw=12):
    h = w * .62; P(c, [(x - w / 2, y + h / 2), (x - w * .56, y - h * .30), (x - w * .27, y + h * .02), (x, y - h * .62), (x + w * .27, y + h * .02), (x + w * .56, y - h * .30), (x + w / 2, y + h / 2)], lin(x - w / 2, y - h / 2, x + w / 2, y + h / 2, OURO), lw)
    for dx, dy in ((-.56, -.30), (0, -.62), (.56, -.30)): elip(c, x + w * dx, y + h * dy, w * .06, w * .06); pinta(c, (1, .3, .3, 1), lw * .7)
    rr(c, x - w * .5, y + h * .30, w, h * .22, 4); pinta(c, lin(0, y, 0, y + h * .5, OURO), lw * .7)
def autofalante(c, x, y, r, cor):
    elip(c, x, y, r, r); pinta(c, (.16, .15, .21, 1), 13); elip(c, x, y, r * .84, r * .84); pinta(c, rad(x, y, r * .84, [(0, .32, .31, .40), (.75, .16, .15, .22), (1, *cor)]), 7); elip(c, x, y, r * .36, r * .36); pinta(c, rad(x, y, r * .4, [(0, .85, .86, .95), (1, .35, .35, .46)], x - r * .1, y - r * .12), 8)

# ---------------- Mama Condessa
def luva():
    W, H = 460, 380; s, c = surf(W, H)     # soco para a direita
    rr(c, 14, 110, 110, 180, 24); pinta(c, lin(0, 110, 0, 290, OURO), 14); c.move_to(48, 122); c.line_to(48, 280); c.set_source_rgba(.45, .25, .04, .8); c.set_line_width(7); c.stroke()
    curva(c, [(110, 96), (210, 30), (350, 34), (440, 110), (446, 230), (370, 320), (230, 336), (110, 300)]); pinta(c, rad(250, 170, 260, [(0, .92, .38, 1), (.6, .66, .14, .86), (1, .36, .04, .52)], 210, 90), 15)
    curva(c, [(150, 190), (230, 176), (320, 200), (330, 262), (260, 292), (160, 270)]); pinta(c, (.76, .22, .94, 1), 12); elip(c, 250, 78, 52, 18); c.set_source_rgba(1, 1, 1, .6); c.fill(); coroa(c, 372, 150, 74, 6); fim(s, "mc_luva")
def corrente():
    W, H = 220, 820; s, c = surf(W, H)
    for k in range(11):
        y = 44 + 54 * k
        if k % 2 == 0:
            for w, cor in ((34, INK + (1,)), (19, (1, .80, .26, 1)), (5, (1, .97, .75, 1))): elip(c, 110, y, 34, 40); c.set_line_width(w); c.set_source_rgba(*cor); c.stroke()
        else: rr(c, 99, y - 42, 22, 84, 11); pinta(c, lin(99, 0, 121, 0, OURO), 9)
    elip(c, 110, 712, 92, 92); pinta(c, lin(20, 620, 200, 800, OURO), 14); elip(c, 110, 712, 68, 68); pinta(c, (.12, .11, .16, 1), 7); coroa(c, 110, 720, 82, 6); fim(s, "mc_corrente")
def piso():
    W, H = 860, 190; s, c = surf(W, H); COR = ((1, .25, .75), (.35, .85, 1), (1, .85, .25), (.65, .35, 1), (.3, .95, .55), (1, .5, .2)); f = lambda u, v: (30 + 800 * u + (60 - 120 * u) * (1 - v), 24 + 112 * v)
    P(c, [(26, 136), (834, 136), (834, 176), (26, 176)], (.13, .12, .18, 1), 13)
    for j in range(2):
        for i in range(6): a, b = i / 6, (i + 1) / 6; P(c, [f(a, j / 2), f(b, j / 2), f(b, j / 2 + .5), f(a, j / 2 + .5)], COR[(i + 2 * j) % 6] + (1,), 9)
    fim(s, "mc_piso")
def caixa():
    W, H = 440, 640; s, c = surf(W, H); rr(c, 16, 16, 408, 608, 26); pinta(c, lin(16, 0, 424, 0, [(0, .28, .20, .36), (1, .10, .07, .16)]), 16); rr(c, 38, 38, 364, 564, 16); c.set_source_rgba(.95, .35, 1, .8); c.set_line_width(8); c.stroke()
    autofalante(c, 220, 180, 104, (.95, .3, 1)); autofalante(c, 220, 432, 146, (.4, .8, 1)); fim(s, "mc_caixa")
def fone():
    W, H = 420, 400; s, c = surf(W, H)
    for w, cor in ((56, INK + (1,)), (34, (.95, .95, 1, 1)), (10, (.80, .35, 1, 1))): c.new_path(); c.arc(210, 210, 150, math.pi, 0); c.set_line_width(w); c.set_source_rgba(*cor); c.stroke()
    for x in (56, 364): rr(c, x - 46, 190, 92, 176, 42); pinta(c, lin(0, 190, 0, 366, [(0, .82, .42, 1), (1, .45, .10, .72)]), 14); elip(c, x, 278, 22, 40); pinta(c, (.98, .9, 1, 1), 7)
    fim(s, "mc_fone")
def cabo():
    W, H = 640, 70; s, c = surf(W, H)
    for w, cor in ((34, INK + (1,)), (19, (.78, .32, .98, 1)), (5, (1, .8, 1, 1))): risco(c, [(x, 35 + 11 * math.sin(x * .045)) for x in range(0, 645, 8)], w, cor)
    fim(s, "mc_cabo")
def ringue():
    W, H = 1400, 620; s, c = surf(W, H)
    P(c, [(20, 500), (1380, 500), (1380, 600), (20, 600)], lin(0, 500, 0, 600, [(0, .62, .22, .82), (1, .26, .06, .40)]), 14); c.rectangle(26, 500, 1348, 20); c.set_source_rgba(1, .86, .35, 1); c.fill()
    for x, cor in ((70, (1, .3, .35)), (1330, (.3, .6, 1))): rr(c, x - 26, 30, 52, 480, 12); pinta(c, lin(x - 26, 0, x + 26, 0, FERRO), 13); rr(c, x - 38, 50, 76, 330, 18); pinta(c, cor + (1,), 13)
    for y, cor in ((90, (1, 1, 1)), (200, (1, .32, .36)), (310, (1, .85, .3))):
        for w, k in ((30, INK), (17, cor)): risco(c, [(108, y), (400, y + 16), (700, y + 21), (1000, y + 16), (1292, y)], w, k + (1,))
    fim(s, "mc_ringue")
def trio():
    W, H = 1300, 900; s, c = surf(W, H)     # caminhão de som, andando para a direita
    rr(c, 20, 330, 900, 400, 22); pinta(c, lin(0, 330, 0, 730, [(0, .62, .18, .80), (1, .26, .05, .42)]), 18)
    P(c, [(930, 420), (1130, 420), (1250, 570), (1270, 730), (930, 730)], lin(930, 0, 1270, 0, [(0, 1, .84, .32), (1, .92, .58, .10)]), 18); P(c, [(1000, 460), (1118, 460), (1204, 572), (1000, 572)], (.55, .85, 1, 1), 13); elip(c, 1246, 650, 22, 28); pinta(c, (1, 1, .8, 1), 9)
    for x, r in ((150, 92), (370, 118), (610, 118), (810, 78)): autofalante(c, x, 520, r, ((1, .35, .8), (.35, .85, 1), (1, .85, .3), (.5, 1, .6))[x % 4])
    rr(c, 20, 290, 900, 52, 12); pinta(c, lin(20, 0, 920, 0, OURO), 14)
    for x in range(60, 920, 95): c.move_to(x, 290); c.line_to(x, 200); c.set_source_rgba(*INK); c.set_line_width(20); c.stroke(); c.move_to(x, 290); c.line_to(x, 200); c.set_source_rgba(.85, .87, .95, 1); c.set_line_width(9); c.stroke()
    rr(c, 40, 176, 860, 30, 12); pinta(c, (.9, .92, 1, 1), 11)
    for x, cor in ((90, (1, .3, .4)), (250, (.3, .9, 1)), (690, (1, .85, .3)), (850, (.5, 1, .5))): P(c, [(x - 26, 60), (x + 26, 60), (x + 36, 120), (x - 36, 120)], (.16, .15, .2, 1), 11); elip(c, x, 122, 36, 13); pinta(c, cor + (1,), 8); c.move_to(x, 130); c.line_to(x, 176); c.set_line_width(12); c.set_source_rgba(*INK); c.stroke()
    coroa(c, 470, 110, 190, 13)
    for x in (260, 490, 715): coroa(c, x, 318, 46, 4)
    for x in (170, 330, 760, 1100): elip(c, x, 776, 92, 92); pinta(c, (.14, .14, .18, 1), 15); elip(c, x, 776, 46, 46); pinta(c, (.85, .87, .95, 1), 11); elip(c, x, 776, 13, 13); pinta(c, (1, .8, .25, 1), 6)
    fim(s, "mc_trio")

# ---------------- Evilásio
def rei():
    W = 440; s, c = surf(W, 340); coroa(c, 220, 190, 350, 16)
    for x, k in ((110, (.3, .7, 1)), (220, (1, .25, .3)), (330, (.3, .95, .5))): elip(c, x, 230, 20, 24); pinta(c, k + (1,), 8)
    fim(s, "ev_coroa")
def berimbau():
    W, H = 300, 860; s, c = surf(W, H)
    for w, cor in ((40, INK + (1,)), (23, (.72, .44, .18, 1)), (6, (.95, .74, .42, 1))): c.new_path(); c.move_to(70, 24); c.curve_to(290, 200, 290, 620, 70, 836); c.set_line_width(w); c.set_line_cap(1); c.set_source_rgba(*cor); c.stroke()
    c.move_to(72, 40); c.line_to(72, 822); c.set_line_width(14); c.set_source_rgba(*INK); c.stroke(); c.move_to(72, 40); c.line_to(72, 822); c.set_line_width(5); c.set_source_rgba(.95, .96, 1, 1); c.stroke()
    curva(c, [(66, 610), (170, 580), (226, 660), (180, 750), (84, 740), (40, 680)]); pinta(c, rad(140, 660, 110, [(0, .98, .72, .32), (1, .66, .32, .08)], 110, 620), 14); elip(c, 72, 664, 26, 50); pinta(c, (.35, .16, .05, 1), 9)
    for y, k in ((80, (1, .85, .2)), (112, (.2, .7, .3)), (144, (.9, .2, .2))): c.move_to(86, y); c.line_to(140, y + 26); c.set_line_width(17); c.set_source_rgba(*k, 1); c.stroke()
    fim(s, "ev_berimbau")
def tapete():
    W, H = 880, 200; s, c = surf(W, H); curva(c, [(60, 60), (300, 40), (560, 70), (820, 40), (866, 100), (820, 160), (560, 180), (300, 150), (80, 172), (30, 120)]); pinta(c, lin(0, 40, 0, 180, [(0, .98, .22, .26), (1, .60, .04, .12)]), 14)
    for y in (0, 88): c.new_path(); c.move_to(84, 74 + y); c.curve_to(300, 50 + y, 560, 86 + y, 812, 62 + y); c.set_source_rgba(1, .84, .32, 1); c.set_line_width(13); c.stroke()
    for x in (240, 440, 640): coroa(c, x, 114, 64, 5)
    elip(c, 836, 100, 38, 62); pinta(c, (.78, .10, .16, 1), 13); elip(c, 838, 100, 17, 32); pinta(c, (1, .82, .3, 1), 7); fim(s, "ev_tapete")
def churrasqueira():
    from make_fx_kelvin2 import lingua
    W, H = 1100, 620; s, c = surf(W, H)
    for x in (190, 910): P(c, [(x - 24, 380), (x + 24, 380), (x + (34 if x > 500 else -2), 604), (x + (2 if x > 500 else -34), 604)], lin(0, 380, 0, 604, FERRO), 13)
    for x in range(150, 980, 92): lingua(c, x, 236, 104, 150 + 50 * ((x // 92) % 2), 14, lin(0, 40, 0, 236, [(0, 1, .35, .08), (1, 1, .85, .35)]))
    P(c, [(50, 210), (1050, 210), (980, 420), (120, 420)], lin(0, 210, 0, 420, [(0, .38, .37, .45), (1, .12, .12, .17)]), 18); rr(c, 30, 190, 1040, 44, 14); pinta(c, lin(30, 0, 1070, 0, FERRO), 13)
    for x in range(150, 960, 74): elip(c, x, 300, 25, 20); pinta(c, (1, .45 + .2 * ((x // 74) % 2), .12, 1), 8)
    coroa(c, 550, 356, 110, 8); fim(s, "ev_churras")
def espeto():
    W, H = 1100, 150; s, c = surf(W, H); P(c, [(20, 75), (110, 58), (900, 58), (900, 92), (110, 92)], lin(0, 58, 0, 92, FERRO), 12); rr(c, 890, 40, 190, 70, 26); pinta(c, lin(0, 40, 0, 110, MAD), 13)
    for x in (930, 985, 1040): elip(c, x, 75, 9, 9); pinta(c, (1, .85, .3, 1), 5)
    fim(s, "ev_espeto")
def picanha():
    W, H = 330, 250; s, c = surf(W, H); curva(c, [(40, 60), (170, 26), (290, 70), (306, 160), (220, 226), (90, 220), (24, 150)]); pinta(c, lin(0, 30, 0, 226, [(0, 1, .93, .74), (.24, 1, .88, .66), (.26, .78, .28, .16), (1, .46, .12, .07)]), 14)
    for x in (100, 160, 220): c.move_to(x, 120); c.line_to(x - 24, 200); c.set_source_rgba(.22, .06, .03, .85); c.set_line_width(12); c.stroke()
    fim(s, "ev_picanha")
def som():
    W, H = 560, 420; s, c = surf(W, H); rr(c, 16, 56, 528, 350, 24); pinta(c, lin(16, 0, 544, 0, PRETO), 16); rr(c, 36, 76, 488, 310, 14); c.set_source_rgba(1, .80, .28, 1); c.set_line_width(9); c.stroke(); rr(c, 190, 14, 180, 40, 18); pinta(c, (.2, .19, .26, 1), 13)
    autofalante(c, 158, 236, 108, (.25, .5, 1)); autofalante(c, 402, 236, 108, (.25, .5, 1)); coroa(c, 280, 122, 72, 6); fim(s, "ev_som")

# ---------------- Fábio
def tromba():
    W, H = 460, 720; s, c = surf(W, H); n = 9
    for k in range(n):
        u = k / (n - 1); y = 650 - 590 * u; r = 60 + 150 * u ** 1.2; x = 230 + 18 * math.sin(k * 1.4); elip(c, x, y, r, 40 + 14 * u); pinta(c, lin(x - r, 0, x + r, 0, AGUA if k % 2 else [(0, .82, .97, 1), (.6, .42, .80, 1), (1, .16, .52, .86)]), 12); c.new_path(); c.save(); c.translate(x, y); c.scale(r * .7, 20); c.arc(0, 0, 1, 2.6, 5.2); c.restore(); c.set_source_rgba(1, 1, 1, .9); c.set_line_width(9); c.stroke()
    for x, y, r in ((50, 200, 17), (420, 330, 14), (70, 470, 13), (400, 560, 18)): elip(c, x, y, r, r); pinta(c, (.8, .96, 1, 1), 7)
    fim(s, "fa_tromba")
def prancha():
    W, H = 220, 820; s, c = surf(W, H); curva(c, [(110, 4), (186, 70), (200, 260), (200, 560), (186, 750), (110, 816), (34, 750), (20, 560), (20, 260), (34, 70)]); pinta(c, lin(20, 0, 200, 0, [(0, .16, .50, .96), (.5, .30, .74, 1), (1, .05, .24, .62)]), 15)
    for y, h in ((180, 60), (580, 60)): rr(c, 58, y, 104, h, 20); pinta(c, (.12, .12, .17, 1), 11)
    c.new_path(); c.move_to(48, 480); c.curve_to(80, 330, 150, 330, 172, 390); c.curve_to(130, 380, 110, 430, 160, 480); c.close_path(); pinta(c, (1, 1, 1, 1), 9); fim(s, "fa_prancha")
def jet():
    W, H = 900, 460; s, c = surf(W, H); curva(c, [(40, 270), (200, 220), (420, 250), (560, 210), (700, 230), (870, 300), (800, 390), (560, 420), (240, 416), (70, 380)]); pinta(c, lin(0, 210, 0, 420, [(0, .30, .72, 1), (.55, .10, .40, .86), (.56, 1, 1, 1), (1, .78, .86, .95)]), 17)
    P(c, [(500, 236), (600, 120), (690, 150), (720, 250)], (.12, .12, .18, 1), 14); rr(c, 210, 186, 270, 58, 26); pinta(c, (.16, .16, .22, 1), 14)
    for w, k in ((30, INK + (1,)), (15, (.88, .9, .96, 1))): risco(c, [(600, 126), (560, 70), (500, 74)], w, k)
    P(c, [(620, 140), (700, 60), (716, 166)], (.62, .9, 1, .8), 11); c.new_path(); c.move_to(120, 330); c.curve_to(330, 290, 560, 340, 780, 300); c.set_source_rgba(1, .84, .25, 1); c.set_line_width(17); c.stroke(); fim(s, "fa_jet")
def geiser():
    W, H = 360, 820; s, c = surf(W, H); curva(c, [(120, 810), (110, 560), (130, 330), (60, 230), (20, 150), (90, 130), (110, 40), (180, 84), (250, 26), (264, 130), (342, 140), (300, 236), (234, 330), (252, 560), (246, 810)]); pinta(c, lin(40, 0, 320, 0, AGUA), 16)
    for x, a in ((160, 0), (205, 40)): c.move_to(x, 780); c.curve_to(x - 14, 600, x + 16, 420, x - 6, 240 + a); c.set_source_rgba(1, 1, 1, .85); c.set_line_width(15); c.set_line_cap(1); c.stroke()
    for x, y, r in ((40, 60, 18), (320, 70, 16), (300, 330, 15), (60, 340, 14)): elip(c, x, y, r, r); pinta(c, (.8, .96, 1, 1), 7)
    fim(s, "fa_geiser")
def linha():
    W, H = 640, 60; s, c = surf(W, H)
    for y, k in ((18, (1, .32, .3)), (42, (.35, .75, 1))): c.move_to(0, y); c.line_to(W, y); c.set_line_width(17); c.set_source_rgba(*INK); c.stroke(); c.move_to(0, y); c.line_to(W, y); c.set_line_width(7); c.set_source_rgba(*k, 1); c.stroke()
    fim(s, "fa_linha")
    W, H = 200, 460; s, c = surf(W, H); rr(c, 70, 14, 60, 432, 28); pinta(c, lin(70, 0, 130, 0, PRETO), 14); rr(c, 70, 40, 60, 70, 10); pinta(c, (1, .32, .3, 1), 11); rr(c, 70, 350, 60, 70, 10); pinta(c, (.3, .65, 1, 1), 11)
    for w, k in ((32, INK + (1,)), (16, (.9, .92, 1, 1))): c.new_path(); c.arc(128, 230, 52, -1.4, 1.4); c.set_line_width(w); c.set_source_rgba(*k); c.stroke()
    fim(s, "fa_barra")
def kite():
    W, H = 1100, 560; s, c = surf(W, H); arco = lambda r0, y0: [(550 + r0 * math.cos(a), y0 - r0 * .62 * math.sin(a)) for a in np.linspace(.12, math.pi - .12, 25)]
    A, B = arco(520, 400), arco(350, 420); COR = ((.12, .42, .95), (1, 1, 1), (.12, .12, .18), (.25, .75, 1), (.12, .12, .18), (1, 1, 1), (.12, .42, .95), (.25, .75, 1))
    for k in range(8): i, j = 3 * k, 3 * k + 3; P(c, A[i:j + 1] + B[i:j + 1][::-1], COR[k] + (1,), 13)
    risco(c, A, 34, INK + (1,)); risco(c, A, 19, (1, .84, .25, 1))
    for x, y in (A[1], A[23], B[8], B[16]): c.move_to(x, y); c.line_to(550, 552); c.set_source_rgba(.1, .1, .16, .85); c.set_line_width(5); c.stroke()
    fim(s, "fa_kite")
def baleia():
    W, H = 1200, 640; s, c = surf(W, H)     # de lado, olhando para a direita
    P(c, [(60, 110), (170, 190), (290, 90), (250, 260), (150, 320), (90, 240)], (.12, .32, .62, 1), 16)
    curva(c, [(170, 250), (380, 230), (640, 90), (900, 70), (1100, 170), (1180, 320), (1120, 450), (900, 540), (600, 530), (340, 420)]); pinta(c, lin(0, 70, 0, 540, [(0, .26, .56, .90), (1, .08, .24, .52)]), 19)
    curva(c, [(1160, 360), (1100, 470), (900, 540), (640, 524), (500, 470), (760, 440), (960, 390)]); pinta(c, (.88, .95, 1, 1), 13)
    for k in range(5): c.new_path(); c.move_to(1120 - 24 * k, 400 + 22 * k); c.curve_to(980 - 20 * k, 440 + 18 * k, 800, 470 + 12 * k, 620, 480 + 8 * k); c.set_source_rgba(.40, .56, .74, .9); c.set_line_width(6); c.stroke()
    P(c, [(760, 430), (840, 470), (700, 620), (600, 610)], (.10, .28, .56, 1), 15); elip(c, 960, 320, 22, 24); pinta(c, INK + (1,), 1); elip(c, 967, 312, 8, 8); pinta(c, (1, 1, 1, 1), 1); c.new_path(); c.move_to(1158, 356); c.curve_to(1060, 400, 960, 380, 910, 360); c.set_source_rgba(*INK); c.set_line_width(13); c.stroke()
    fim(s, "fa_baleia")

def sons():
    d = 1.0; t = tt(d); x = sum(np.sin(6.283 * f * t) + .5 * np.sin(12.566 * f * t) + .3 * np.sin(18.85 * f * t) for f in (311, 392, 466)); save("g3_buzina", x * np.minimum(1, t * 30) * np.where((t > .28) & (t < .36), 0, 1) * np.minimum(1, (d - t) * 9))
    d = 1.5; t = tt(d); x = np.zeros(len(t)); [poe(x, sum(np.sin(6.283 * f * tt(.9)) * a for f, a in ((820, 1), (1640 * 1.02, .6), (2480 * 1.05, .4))) * np.exp(-tt(.9) * 5), b, .8) for b in (0, .22, .44)]; save("g3_sino", x)
    d = 1.8; t = tt(d); f = 190 + 150 * np.sin(math.pi * np.minimum(t / 1.5, 1)) + 7 * np.sin(6.283 * 6 * t); save("g3_baleia", (np.sin(6.283 * np.cumsum(f) / SR) + .4 * np.sin(12.566 * np.cumsum(f) / SR)) * np.minimum(1, t * 5) * np.minimum(1, (d - t) * 3))

if __name__ == "__main__":
    for g in (luva, corrente, piso, caixa, fone, cabo, ringue, trio, rei, berimbau, tapete, churrasqueira, espeto, picanha, som, tromba, prancha, jet, geiser, linha, kite, baleia, sons): g()
    print("ok")
