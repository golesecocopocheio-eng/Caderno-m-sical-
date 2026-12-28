"""Peças dos poderes do Zé Carpinteiro, da Jurema e do Léo Lobo (28/12/2026). Rodar da pasta fudjango-fight: python3 tools/make_fx_grupo4.py"""
import math, os, sys
import numpy as np, cairocffi as cairo
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_fx_sanka import OUT, INK, SR, surf, lin, rad, rr, pinta, elip, save, tt, poe
from make_fx_milly import ruido
from make_fx_grupo1 import P, risco, MAD, FERRO
from make_fx_grupo2 import curva, fim
from make_fx_grupo3 import OURO, PRETO
rng = np.random.default_rng(24)
def tabuas(c, x, y, w, h, n, deit=True):
    for k in range(n):
        if deit: rr(c, x, y + h * k / n, w, h / n, 6)
        else: rr(c, x + w * k / n, y, w / n, h, 6)
        t = rng.uniform(-.05, .05); a = (x, y + h * k / n, x, y + h * (k + 1) / n) if deit else (x + w * k / n, y, x + w * (k + 1) / n, y); pinta(c, lin(*a, [(0, .90 + t, .64 + t, .34), (1, .66 + t, .40 + t, .18)]), 10)
        for u in (.08, .92): px, py = (x + w * u, y + h * (k + .5) / n) if deit else (x + w * (k + .5) / n, y + h * u); elip(c, px, py, 6, 6); pinta(c, (.75, .78, .86, 1), 3)
# ---------------- Zé
def prego():
    W, H = 460, 140; s, c = surf(W, H); rr(c, 14, 20, 40, 100, 12); pinta(c, lin(0, 20, 0, 120, FERRO), 12); P(c, [(54, 48), (350, 48), (446, 70), (350, 92), (54, 92)], lin(0, 48, 0, 92, FERRO), 12); fim(s, "ze_prego")
def marreta():
    W, H = 420, 840; s, c = surf(W, H); rr(c, 182, 14, 56, 640, 22); pinta(c, lin(182, 0, 238, 0, MAD), 13)
    for y in (40, 80, 120): c.move_to(186, y); c.line_to(234, y + 20); c.set_source_rgba(.85, .15, .12, 1); c.set_line_width(15); c.stroke()
    rr(c, 24, 600, 372, 210, 30); pinta(c, lin(0, 600, 0, 810, FERRO), 17); rr(c, 24, 600, 66, 210, 20); pinta(c, lin(0, 600, 0, 810, OURO), 12); rr(c, 330, 600, 66, 210, 20); pinta(c, lin(0, 600, 0, 810, OURO), 12); c.move_to(120, 636); c.line_to(300, 636); c.set_source_rgba(1, 1, 1, .8); c.set_line_width(14); c.stroke(); fim(s, "ze_marreta")
def carrinho():
    W, H = 880, 480; s, c = surf(W, H)
    for w, k in ((40, INK + (1,)), (23, (.80, .50, .24, 1))): risco(c, [(20, 180), (300, 300), (700, 380)], w, k)
    risco(c, [(300, 300), (250, 460)], 40, INK + (1,)); risco(c, [(300, 300), (250, 456)], 22, (.8, .5, .24, 1))
    P(c, [(200, 90), (800, 60), (690, 320), (300, 320)], lin(0, 60, 0, 320, [(0, 1, .42, .22), (1, .72, .12, .08)]), 18); c.move_to(216, 104); c.line_to(784, 76); c.set_source_rgba(1, .85, .75, .9); c.set_line_width(12); c.stroke()
    elip(c, 740, 370, 96, 96); pinta(c, (.15, .15, .19, 1), 15); elip(c, 740, 370, 48, 48); pinta(c, (1, .82, .3, 1), 11); elip(c, 740, 370, 13, 13); pinta(c, INK + (1,), 1); fim(s, "ze_carrinho")
def tabua():
    W, H = 260, 760; s, c = surf(W, H); tabuas(c, 24, 16, 212, 728, 1, False)
    for y in (180, 400, 610): c.new_path(); c.save(); c.translate(130, y); c.scale(1, 1.7); c.arc(0, 0, 32, 0, 6.29); c.restore(); c.set_source_rgba(.45, .24, .08, .75); c.set_line_width(8); c.stroke(); elip(c, 130, y, 9, 15); c.set_source_rgba(.4, .2, .07, .9); c.fill()
    fim(s, "ze_tabua")
def trena():
    W, H = 640, 80; s, c = surf(W, H); c.rectangle(0, 12, W, 56); pinta(c, (1, .86, .18, 1), 11)
    for k, x in enumerate(range(8, W, 20)): c.move_to(x, 18); c.line_to(x, 50 if k % 5 == 0 else 34); c.set_source_rgba(*INK); c.set_line_width(5); c.stroke()
    fim(s, "ze_fita"); W, H = 180, 220; s, c = surf(W, H); P(c, [(14, 30), (120, 30), (120, 190), (166, 190), (166, 208), (90, 208), (90, 84), (14, 84)], lin(0, 30, 0, 208, FERRO), 13); fim(s, "ze_ponta")
def casa():
    W, H = 900, 760; s, c = surf(W, H); tabuas(c, 30, 30, 840, 700, 8); fim(s, "ze_parede")
    s, c = surf(W, H); tabuas(c, 30, 30, 840, 700, 8); rr(c, 330, 170, 240, 230, 8); pinta(c, (.10, .09, .16, 1), 15)
    for x in (400, 455, 510): rr(c, x - 10, 170, 20, 230, 4); pinta(c, lin(x - 10, 0, x + 10, 0, FERRO), 8)
    for a, b in (((60, 690), (300, 440)), ((840, 690), (600, 440))): risco(c, [a, b], 62, INK + (1,)); risco(c, [a, b], 42, (.82, .54, .26, 1))
    fim(s, "ze_frente")
    W, H = 1060, 420; s, c = surf(W, H); P(c, [(530, 16), (1044, 330), (1000, 404), (60, 404), (16, 330)], lin(0, 16, 0, 404, [(0, 1, .42, .26), (1, .66, .14, .10)]), 18)
    for j, y in enumerate((130, 210, 290, 370)):
        L = (y - 16) * 1.62
        for x in np.arange(530 - L + 40, 530 + L - 20, 78): c.new_path(); c.arc(x, y - 16, 38, .1, 3.04); c.set_source_rgba(.42, .06, .05, .85); c.set_line_width(9); c.stroke()
    fim(s, "ze_telhado")
def bola():
    W, H = 420, 1700; s, c = surf(W, H)     # corrente presa no centro da imagem de cima
    for k in range(17):
        y = 40 + 76 * k
        for w, cor in ((30, INK + (1,)), (15, (.78, .81, .90, 1))): elip(c, 210, y, 22 if k % 2 == 0 else 8, 46); c.set_line_width(w); c.set_source_rgba(*cor); c.stroke()
    elip(c, 210, 1490, 194, 194); pinta(c, rad(210, 1490, 194, [(0, .62, .65, .76), (.55, .30, .32, .40), (1, .10, .10, .15)], 145, 1410), 18); elip(c, 140, 1400, 36, 24); c.set_source_rgba(1, 1, 1, .75); c.fill()
    for x in (90, 170, 250, 330): P(c, [(x - 18, 1540), (x + 22, 1540), (x - 8, 1590), (x - 48, 1590)], (1, .82, .2, 1), 6)
    fim(s, "ze_bola")
# ---------------- Jurema
COR = ((.95, .22, .24), (1, .82, .18), (.18, .62, .95), (.22, .78, .38))
def sombrinha():
    W = 460; s, c = surf(W, W); m = 230
    for k in range(8): a, b = k * math.pi / 4, (k + 1) * math.pi / 4; h = (a + b) / 2; c.new_path(); c.move_to(m, m); c.line_to(m + 212 * math.cos(a), m + 212 * math.sin(a)); c.curve_to(m + 186 * math.cos(h - .12), m + 186 * math.sin(h - .12), m + 186 * math.cos(h + .12), m + 186 * math.sin(h + .12), m + 212 * math.cos(b), m + 212 * math.sin(b)); c.close_path(); pinta(c, COR[k % 4] + (1,), 11)
    elip(c, m, m, 26, 26); pinta(c, (1, .95, .7, 1), 9); fim(s, "ju_sombrinha")
def triangulo():
    W, H = 420, 820; s, c = surf(W, H); c.move_to(210, 14); c.line_to(210, 330); c.set_line_width(26); c.set_source_rgba(*INK); c.stroke(); c.move_to(210, 14); c.line_to(210, 330); c.set_line_width(12); c.set_source_rgba(.95, .22, .24, 1); c.stroke()
    pts = [(260, 380), (210, 330), (40, 770), (380, 770), (290, 470)]
    for w, k in ((60, INK + (1,)), (38, (.80, .83, .92, 1)), (10, (1, 1, 1, .95))): c.set_line_join(1); c.set_line_cap(1); risco(c, pts, w, k)
    fim(s, "ju_triangulo")
def poeira():
    W, H = 620, 300; s, c = surf(W, H)
    for k, (y, r, h) in enumerate(((250, 120, 34), (205, 170, 36), (155, 220, 40), (100, 270, 44))): elip(c, 310, y, r, h); pinta(c, lin(310 - r, 0, 310 + r, 0, [(0, 1, .90, .66), (.6, .92, .70, .42), (1, .70, .46, .24)]), 12); c.save(); c.translate(310, y); c.scale(r * .7, h * .5); c.new_path(); c.arc(0, 0, 1, 2.7, 5); c.restore(); c.set_source_rgba(1, 1, .92, .9); c.set_line_width(9); c.stroke()
    for x, y, r in ((40, 60, 15), (580, 180, 17), (90, 220, 12)): elip(c, x, y, r, r); pinta(c, (.95, .78, .5, 1), 6)
    fim(s, "ju_poeira")
def cacto():
    W, H = 520, 820; s, c = surf(W, H); V = [(0, .52, .86, .36), (.5, .26, .66, .26), (1, .10, .40, .18)]
    for pts, w in ((((130, 500), (130, 330)), 96), (((130, 500), (260, 520)), 90), (((400, 400), (400, 220)), 92), (((400, 400), (260, 430)), 86), (((260, 800), (260, 110)), 150)): c.set_line_cap(1); risco(c, pts, w + 24, INK + (1,))
    for pts, w in ((((130, 500), (130, 330)), 96), (((130, 500), (260, 520)), 90), (((400, 400), (400, 220)), 92), (((400, 400), (260, 430)), 86), (((260, 800), (260, 110)), 150)): c.set_line_cap(1); c.new_path(); c.move_to(*pts[0]); c.line_to(*pts[1]); c.set_line_width(w); c.set_source(lin(80, 0, 460, 0, V)); c.stroke()
    for x in (225, 295): c.move_to(x, 110); c.line_to(x, 790); c.set_source_rgba(.06, .30, .12, .6); c.set_line_width(7); c.stroke()
    for y in range(120, 790, 62):
        for x in (190, 260, 330): c.move_to(x - 13, y - 9); c.line_to(x + 13, y + 9); c.move_to(x + 13, y - 9); c.line_to(x - 13, y + 9); c.set_source_rgba(1, 1, .8, .95); c.set_line_width(5); c.stroke()
    for x, y in ((260, 40), (130, 282), (400, 172)): [(elip(c, x + 22 * math.cos(a), y + 18 * math.sin(a), 17, 17), pinta(c, (1, .36, .62, 1), 6)) for a in np.arange(0, 6.2, 1.05)]; elip(c, x, y, 12, 12); pinta(c, (1, .85, .3, 1), 5)
    fim(s, "ju_cacto")
def lenco():
    W, H = 460, 560; s, c = surf(W, H); curva(c, [(30, 40), (230, 22), (430, 44), (440, 200), (400, 330), (440, 480), (350, 530), (260, 470), (170, 540), (60, 490), (70, 330), (24, 190)]); pinta(c, lin(20, 0, 440, 0, [(0, 1, .30, .28), (.5, .86, .10, .14), (1, 1, .34, .30)]), 16)
    for x in (140, 240, 340): c.new_path(); c.move_to(x, 60); c.curve_to(x - 24, 220, x + 24, 340, x - 8, 470); c.set_source_rgba(.45, .02, .06, .6); c.set_line_width(11); c.stroke()
    for x, y in ((90, 120), (190, 130), (300, 120), (390, 130), (110, 420), (330, 430)): elip(c, x, y, 15, 15); pinta(c, (1, .85, .3, 1), 5)
    fim(s, "ju_lenco")
def saojoao():
    W, H = 1400, 260; s, c = surf(W, H); risco(c, [(x, 30 + 60 * math.sin(math.pi * x / 1400)) for x in range(0, 1401, 20)], 11, INK + (1,))
    for k in range(13): x = 60 + 106 * k; y = 32 + 60 * math.sin(math.pi * x / 1400); P(c, [(x - 40, y), (x + 40, y), (x + 40, y + 120), (x, y + 84), (x - 40, y + 120)], COR[k % 4] + (1,), 9)
    fim(s, "ju_bandeiras")
    W, H = 340, 460; s, c = surf(W, H); P(c, [(170, 12), (322, 150), (260, 330), (80, 330), (18, 150)], (.95, .22, .24, 1), 14); P(c, [(170, 12), (220, 150), (205, 330), (135, 330), (120, 150)], (1, .82, .18, 1), 9); rr(c, 118, 330, 104, 34, 8); pinta(c, (.4, .2, .08, 1), 11); from make_fx_kelvin2 import lingua; lingua(c, 170, 448, 56, 74, 6, lin(0, 370, 0, 448, [(0, 1, .4, .05), (1, 1, .95, .5)])); fim(s, "ju_balao")
    W, H = 260, 900; s, c = surf(W, H); P(c, [(130, 12), (226, 170), (34, 170)], (.95, .22, .24, 1), 15); c.rectangle(52, 170, 156, 480); pinta(c, lin(52, 0, 208, 0, [(0, 1, .95, .75), (.5, 1, .84, .30), (1, .85, .52, .10)]), 15)
    for k, y in enumerate((220, 330, 440, 550)): P(c, [(56, y), (204, y - 36), (204, y + 14), (56, y + 50)], COR[(k + 2) % 4] + (1,), 7)
    P(c, [(52, 560), (8, 700), (52, 660)], (.18, .62, .95, 1), 12); P(c, [(208, 560), (252, 700), (208, 660)], (.18, .62, .95, 1), 12); lingua(c, 130, 890, 130, 230, 0, lin(0, 650, 0, 890, [(0, 1, .95, .5), (1, 1, .35, .05)])); fim(s, "ju_foguete")
def sanfona():
    W, H = 330, 760; s, c = surf(W, H); rr(c, 20, 20, 250, 720, 34); pinta(c, lin(20, 0, 270, 0, [(0, .96, .26, .26), (1, .60, .05, .10)]), 18); rr(c, 44, 60, 90, 640, 12); pinta(c, (1, .98, .92, 1), 11)
    for k in range(1, 10): c.move_to(48, 60 + 64 * k); c.line_to(130, 60 + 64 * k); c.set_source_rgba(*INK); c.set_line_width(7); c.stroke()
    for k in (0, 1, 3, 4, 5, 7, 8): rr(c, 44, 104 + 64 * k, 52, 38, 6); pinta(c, INK + (1,), 1)
    for k in range(5): elip(c, 200, 130 + 125 * k, 30, 30); pinta(c, lin(170, 0, 230, 0, OURO), 9)
    fim(s, "ju_sanfona")
    W, H = 640, 700; s, c = surf(W, H)
    for k in range(10): x = 64 * k; P(c, [(x, 20), (x + 32, 50), (x + 64, 20), (x + 64, 680), (x + 32, 650), (x, 680)], lin(x, 0, x + 64, 0, [(0, .22, .20, .28), (.5, .98, .84, .40), (1, .22, .20, .28)]), 9)
    fim(s, "ju_fole")
# ---------------- Léo
LOBO = [(0, .82, .95, 1), (.5, .46, .70, 1), (1, .20, .34, .78)]
def lua():
    W = 440; s, c = surf(W, W); c.new_path(); c.arc(220, 220, 196, .75, 5.53); c.curve_to(230, 120, 230, 320, 220 + 196 * math.cos(.75), 220 + 196 * math.sin(.75)); c.close_path(); pinta(c, rad(160, 200, 260, [(0, 1, 1, .92), (.7, .80, .88, 1), (1, .50, .62, .96)]), 15)
    for x, y, r in ((90, 180, 20), (130, 290, 26), (150, 110, 14)): elip(c, x, y, r, r); c.set_source_rgba(.55, .64, .90, .7); c.fill()
    fim(s, "le_lua"); W = 900; s, c = surf(W, W); c.set_source(rad(450, 450, 448, [(0, .7, .85, 1, .8), (.85, .5, .7, 1, .35), (1, .4, .6, 1, 0)])); c.arc(450, 450, 446, 0, 6.29); c.fill(); elip(c, 450, 450, 380, 380); pinta(c, rad(450, 450, 380, [(0, 1, 1, .95), (.7, .88, .92, 1), (1, .60, .70, .94)], 340, 320), 18)
    for x, y, r in ((300, 330, 70), (560, 260, 46), (620, 520, 84), (380, 620, 58), (260, 520, 34), (480, 440, 30)): elip(c, x, y, r, r * .92); pinta(c, (.70, .78, .95, 1), 8); c.new_path(); c.arc(x, y, r * .7, 3.4, 5.2); c.set_source_rgba(1, 1, 1, .8); c.set_line_width(8); c.stroke()
    fim(s, "le_luacheia")
def garra():
    W, H = 420, 820; s, c = surf(W, H); rr(c, 130, 14, 160, 300, 50); pinta(c, lin(130, 0, 290, 0, LOBO), 16); curva(c, [(90, 280), (210, 240), (330, 280), (370, 420), (300, 520), (210, 540), (120, 520), (50, 420)]); pinta(c, lin(50, 0, 370, 0, LOBO), 16)
    for x, a in ((90, -26), (170, -8), (250, 8), (330, 26)): elip(c, x, 520, 46, 58); pinta(c, (.62, .82, 1, 1), 12); P(c, [(x - 28, 560), (x + 28, 560), (x + a * 1.6, 800)], (1, 1, .92, 1), 12)
    fim(s, "le_garra")
def lobo():
    W, H = 1000, 560; s, c = surf(W, H)     # correndo para a direita
    for a, b, d in (((260, 330), (150, 400), (60, 520)), ((330, 350), (300, 440), (200, 530)), ((640, 340), (760, 420), (880, 470)), ((590, 350), (680, 460), (760, 536))):
        for w, k in ((66, INK + (1,)), (42, (.36, .56, .95, 1))): c.set_line_join(1); c.set_line_cap(1); risco(c, [a, b, d], w, k)
    curva(c, [(240, 210), (130, 150), (20, 170), (50, 220), (20, 270), (140, 290), (250, 300)]); pinta(c, lin(0, 150, 0, 300, LOBO), 15)
    curva(c, [(220, 220), (330, 170), (480, 190), (620, 130), (720, 120), (700, 260), (700, 350), (560, 380), (420, 350), (280, 370)]); pinta(c, lin(0, 120, 0, 380, LOBO), 17)
    P(c, [(690, 110), (680, 20), (750, 80), (800, 14), (826, 96), (980, 170), (972, 214), (860, 224), (960, 250), (900, 286), (790, 276), (700, 240)], lin(0, 14, 0, 286, LOBO), 16)
    P(c, [(872, 218), (890, 218), (881, 246)], (1, 1, 1, 1), 5); P(c, [(912, 214), (930, 212), (922, 242)], (1, 1, 1, 1), 5); P(c, [(800, 130), (856, 150), (806, 162)], (1, .9, .3, 1), 7); elip(c, 972, 178, 15, 13); pinta(c, INK + (1,), 1); fim(s, "le_lobo")
def boca():
    W, H = 620, 460; s, c = surf(W, H); curva(c, [(40, 40), (110, 230), (310, 290), (510, 230), (580, 40), (610, 240), (540, 400), (310, 450), (80, 400), (10, 240)]); pinta(c, lin(0, 40, 0, 450, LOBO), 17); c.new_path(); c.move_to(84, 190); c.curve_to(200, 300, 420, 300, 536, 190); c.curve_to(480, 350, 140, 350, 84, 190); c.close_path(); pinta(c, (.75, .16, .24, 1), 9)
    for k in range(7): x = 120 + 63 * k; y = 238 + 38 * math.sin((k + .5) / 7 * math.pi); P(c, [(x - 24, y), (x + 24, y), (x, y - 120 + 26 * abs(k - 3) * (1 if k % 2 else .4))], (1, 1, .95, 1), 9)
    fim(s, "le_boca")
def coleira():
    W, H = 640, 80; s, c = surf(W, H)
    for k in range(14):
        x = 24 + 46 * k
        for w, cor in ((22, INK + (1,)), (11, (.82, .86, .96, 1))): elip(c, x, 40, 28, 18 if k % 2 == 0 else 6); c.set_line_width(w); c.set_source_rgba(*cor); c.stroke()
    fim(s, "le_corrente"); W, H = 340, 260; s, c = surf(W, H)
    for w, k in ((66, INK + (1,)), (42, (.62, .30, .14, 1))): elip(c, 170, 130, 124, 84); c.set_line_width(w); c.set_source_rgba(*k); c.stroke()
    for a in np.arange(0, 6.2, .7): x, y = 170 + 124 * math.cos(a), 130 + 84 * math.sin(a); P(c, [(x - 13, y + 11), (x + 13, y + 11), (x, y - 25)], (.9, .92, 1, 1), 7)
    fim(s, "le_coleira")
def cabeca():
    # cabeça de lobo de perfil, olhando para a direita; mandíbula separada para abrir e fechar
    W, H = 900, 640; s, c = surf(W, H); P(c, [(40, 620), (10, 420), (80, 440), (50, 270), (130, 310), (150, 150), (220, 210), (260, 20), (370, 150), (470, 60), (500, 190), (640, 260), (870, 350), (884, 430), (820, 470), (520, 480), (380, 540), (330, 630)], lin(0, 20, 0, 630, LOBO), 20)
    P(c, [(290, 90), (350, 170), (276, 190)], (.16, .22, .5, 1), 10); P(c, [(500, 280), (640, 330), (520, 352)], (1, .88, .25, 1), 13); elip(c, 566, 326, 13, 18); pinta(c, INK + (1,), 1); c.move_to(470, 250); c.line_to(660, 318); c.set_source_rgba(*INK); c.set_line_width(20); c.stroke(); elip(c, 858, 372, 32, 27); pinta(c, INK + (1,), 1)
    for x, h in ((800, 110), (720, 62), (650, 70), (580, 54)): P(c, [(x - 26, 464), (x + 26, 460), (x, 464 + h)], (1, 1, .95, 1), 9)
    fim(s, "le_cabeca"); W, H = 620, 260; s, c = surf(W, H); P(c, [(20, 60), (120, 100), (560, 110), (604, 150), (540, 214), (260, 236), (60, 200)], lin(0, 60, 0, 236, LOBO), 18); P(c, [(110, 104), (540, 112), (520, 146), (140, 150)], (.78, .16, .26, 1), 9)
    for x, h in ((540, 96), (450, 58), (370, 66), (290, 50)): P(c, [(x - 23, 116), (x + 23, 116), (x, 116 - h)], (1, 1, .95, 1), 9)
    fim(s, "le_queixo")
def sons():
    d = 1.7; t = tt(d); f = 260 + 330 * np.minimum(t * 2.6, 1) - 130 * np.maximum(t - .9, 0) + 8 * np.sin(6.283 * 5.5 * t); save("g4_uivo", (np.sin(6.283 * np.cumsum(f) / SR) + .45 * np.sin(12.566 * np.cumsum(f) / SR) + .06 * ruido(d, 400, 2500)) * np.minimum(1, t * 6) * np.minimum(1, (d - t) * 2.6))
    d = .35; t = tt(d); save("g4_martelo", np.sin(6.283 * 190 * t) * np.exp(-t * 26) + .7 * np.sin(6.283 * 1450 * t) * np.exp(-t * 34) + .8 * ruido(d, 300, 5000) * np.exp(-t * 46))
    d = 1.2; t = tt(d); x = np.zeros(len(t))
    for f, b in ((392, 0), (494, .0), (587, .0), (440, .4), (554, .4), (659, .4)): u = tt(.75); poe(x, (np.sign(np.sin(6.283 * f * u)) * .35 + np.sin(6.283 * f * u) + .5 * np.sin(12.566 * (f + 3) * u)) * np.minimum(1, u * 16) * np.minimum(1, (.75 - u) * 5), b, .35)
    save("g4_sanfona", x)
    d = 1.5; t = tt(d); f = 500 + 1900 * t; x = np.sin(6.283 * np.cumsum(f) / SR) * .4 * np.minimum(1, (1.0 - np.minimum(t, 1)) * 6) + .5 * ruido(d, 1500, 8000) * np.exp(-t * 2.5); poe(x, 1.4 * ruido(.5, 80, 3500) * np.exp(-tt(.5) * 9), 1.0, 1); save("g4_foguete", x)
if __name__ == "__main__":
    for g in (prego, marreta, carrinho, tabua, trena, casa, bola, sombrinha, triangulo, poeira, cacto, lenco, saojoao, sanfona, lua, garra, lobo, boca, coleira, cabeca, sons): g()
    print("ok")
