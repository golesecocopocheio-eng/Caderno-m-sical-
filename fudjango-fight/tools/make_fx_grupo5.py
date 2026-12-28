"""Peças dos poderes do Jaguar, da Pantera e da Puma (28/12/2026). Rodar da pasta fudjango-fight: python3 tools/make_fx_grupo5.py"""
import math, os, sys
import numpy as np, cairocffi as cairo
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_fx_sanka import OUT, INK, SR, surf, lin, rad, rr, pinta, elip, save, tt, poe
from make_fx_milly import ruido
from make_fx_grupo1 import P, risco, MAD, FERRO
from make_fx_grupo2 import curva, fim
from make_fx_grupo3 import OURO, PRETO, AGUA
rng = np.random.default_rng(25)
VERDE = [(0, .56, .90, .36), (.5, .24, .68, .24), (1, .08, .38, .14)]; VERM = [(0, 1, .42, .42), (.5, .92, .14, .20), (1, .55, .03, .10)]; NEVE = [(0, 1, 1, 1), (.6, .86, .94, 1), (1, .62, .78, .96)]; ROSA = [(0, 1, .68, .82), (1, .95, .26, .52)]
def folha(c, x, y, a, k, cor=(.22, .68, .26)):
    c.save(); c.translate(x, y); c.rotate(a); c.scale(k, k); c.new_path(); c.move_to(0, 0); c.curve_to(20, -34, 70, -34, 100, 0); c.curve_to(70, 34, 20, 34, 0, 0); c.close_path(); pinta(c, cor + (1,), 9 / k); c.move_to(8, 0); c.line_to(82, 0); c.set_source_rgba(.05, .3, .1, .8); c.set_line_width(5); c.stroke(); c.restore()
def pata(c, x, y, k, cor):
    elip(c, x, y + 10 * k, 26 * k, 21 * k); c.set_source_rgba(*cor); c.fill()
    for dx, dy in ((-28, -14), (-10, -30), (10, -30), (28, -14)): elip(c, x + dx * k, y + dy * k, 9 * k, 12 * k); c.set_source_rgba(*cor); c.fill()
def coracao(c, x, y, r): c.new_path(); c.move_to(x, y + r); c.curve_to(x - 1.7 * r, y - .1 * r, x - .9 * r, y - 1.25 * r, x, y - .4 * r); c.curve_to(x + .9 * r, y - 1.25 * r, x + 1.7 * r, y - .1 * r, x, y + r); c.close_path()
def grosso(c, pts, w, grad, borda=13):
    c.set_line_join(1); c.set_line_cap(1); risco(c, pts, w + 2 * borda, INK + (1,)); c.set_line_cap(1); c.new_path(); [c.line_to(*p) for p in pts]; c.set_line_width(w); c.set_source(grad); c.stroke()
# ---------------- Jaguar
def abacaxi():
    W, H = 340, 480; s, c = surf(W, H)
    for a in (-2.6, -2.2, -1.85, -1.57, -1.3, -.95, -.55): folha(c, 170, 180, a, 1.35 if abs(a + 1.57) < .5 else 1.1)
    elip(c, 170, 320, 118, 146); pinta(c, rad(170, 320, 150, [(0, 1, .92, .42), (.7, 1, .70, .14), (1, .78, .40, .06)], 130, 260), 15); c.save(); elip(c, 170, 320, 112, 140); c.clip()
    for k in range(-6, 8): c.move_to(k * 52 - 60, 160); c.line_to(k * 52 + 240, 480); c.move_to(k * 52 + 240, 160); c.line_to(k * 52 - 60, 480)
    c.set_source_rgba(.55, .26, .04, .75); c.set_line_width(7); c.stroke(); c.restore()
    for x in (130, 212): elip(c, x, 300, 19, 22); pinta(c, (1, 1, 1, 1), 7); elip(c, x + 3, 304, 8, 11); pinta(c, INK + (1,), 1)
    for a, b in (((104, 262), (150, 282)), ((236, 262), (192, 282))): c.move_to(*a); c.line_to(*b); c.set_source_rgba(*INK); c.set_line_width(11); c.stroke()
    fim(s, "ja_abacaxi")
def cipo():
    W, H = 260, 820; s, c = surf(W, H); q = [(130 + 34 * math.sin(y * .013) * (y / 800), y) for y in range(24, 790, 8)]; grosso(c, q, 36, lin(90, 0, 170, 0, VERDE), 11)
    for k, y in enumerate(range(90, 770, 105)): x = 130 + 34 * math.sin(y * .013) * (y / 800); folha(c, x, y, .5 if k % 2 else 2.6, .95)
    fim(s, "ja_cipo"); W, H = 640, 110; s, c = surf(W, H); grosso(c, [(x, 55 + 9 * math.sin(x * .04)) for x in range(0, 645, 8)], 22, lin(0, 40, 0, 70, VERDE), 9)
    for k, x in enumerate(range(50, 620, 95)): folha(c, x, 55, -1 if k % 2 else 1, .42)
    fim(s, "ja_corda")
def tronco():
    W = 460; s, c = surf(W, W); m = 230; elip(c, m, m, 212, 212); pinta(c, (.42, .24, .10, 1), 16); elip(c, m, m, 176, 176); pinta(c, rad(m, m, 176, [(0, 1, .86, .56), (1, .86, .60, .32)]), 9)
    for r in (140, 104, 68, 32): elip(c, m + 5, m - 3, r, r * .95); c.set_source_rgba(.58, .32, .12, .85); c.set_line_width(9); c.stroke()
    for a in (.4, 2.5, 4.4): folha(c, m + 196 * math.cos(a), m + 196 * math.sin(a), a + .8, .7)
    fim(s, "ja_tronco")
def raiz():
    W, H = 460, 760; s, c = surf(W, H); g = lin(60, 0, 400, 0, MAD)
    for pts, w in (([(230, 750), (225, 520), (250, 300), (205, 60)], 92), ([(230, 740), (120, 560), (110, 380), (40, 250)], 62), ([(230, 740), (345, 540), (340, 380), (424, 210)], 62)):
        P(c, [(x - w * .5 * (1 - .82 * k / 3), y) for k, (x, y) in enumerate(pts)] + [(x + w * .5 * (1 - .82 * k / 3), y) for k, (x, y) in reversed(list(enumerate(pts)))], g, 15)
    for x, y, a in ((250, 320, -.6), (116, 400, -2.5), (340, 420, -.4), (222, 180, -2.7)): folha(c, x, y, a, .9)
    fim(s, "ja_raiz")
def planta():
    W, H = 480, 460; s, c = surf(W, H)      # boca aberta para a direita
    for a in (2.2, 3.1, 4.0): folha(c, 130, 230, a, 1.25)
    for sg in (-1, 1): c.new_path(); c.move_to(90, 230); c.curve_to(110, 230 + sg * 200, 330, 230 + sg * 230, 450, 230 + sg * 130); c.curve_to(350, 230 + sg * 90, 230, 230 + sg * 50, 170, 230); c.close_path(); pinta(c, lin(0, 20, 0, 440, [(0, .80, .50, .98), (.5, .56, .22, .80), (1, .30, .08, .50)]), 16)
    for sg in (-1, 1):
        for k in range(5): x = 225 + 48 * k; y = 230 + sg * (50 + 15 * k); P(c, [(x - 18, y + sg * 6), (x + 18, y + sg * 12), (x, y - sg * 48)], (1, 1, .92, 1), 8)
    for x, y, a in ((200, 96, -.5), (290, 66, -.2), (240, 372, .5), (330, 398, .2)): c.move_to(x - 22, y); c.line_to(x + 22, y + 34 * a); c.set_source_rgba(.95, .75, 1, .9); c.set_line_width(9); c.stroke()
    fim(s, "ja_planta")
def templo():
    W, H = 1200, 900; s, c = surf(W, H); G = lin(0, 0, 1200, 0, [(0, .98, .84, .48), (.5, .90, .68, .30), (1, .56, .36, .14)])
    for k in range(6): w = 1140 - 158 * k; y = 760 - 104 * k; rr(c, 600 - w / 2, y, w, 122, 6); pinta(c, G, 15); [(rr(c, 600 - w / 2 + 34 + j * 92, y + 38, 54, 44, 5), pinta(c, (.62, .40, .16, 1), 7)) for j in range(int((w - 60) // 92))]
    P(c, [(500, 882), (700, 882), (660, 250), (540, 250)], lin(500, 0, 700, 0, [(0, 1, .92, .62), (1, .74, .52, .22)]), 13)
    for k in range(14): y = 276 + 44 * k; c.move_to(536 - 2.8 * k, y); c.line_to(664 + 2.8 * k, y); c.set_source_rgba(.45, .28, .08, .85); c.set_line_width(8); c.stroke()
    for x, y, a in ((60, 780, -.9), (1130, 800, -2.2), (250, 560, -1.2), (930, 460, -2)): folha(c, x, y, a, 1.1)
    # cabeça de onça de pedra no alto
    P(c, [(470, 60), (510, 10), (550, 50), (650, 50), (690, 10), (730, 60), (736, 170), (680, 244), (520, 244), (464, 170)], lin(460, 0, 740, 0, OURO), 15)
    for x in (540, 660): P(c, [(x - 34, 100), (x + 30, 92), (x + 20, 130), (x - 24, 132)], (.3, 1, .6, 1), 9)
    P(c, [(576, 146), (624, 146), (600, 176)], INK + (1,), 3); P(c, [(530, 186), (670, 186), (650, 232), (550, 232)], (.35, .08, .08, 1), 10)
    for x in (550, 650): P(c, [(x - 14, 186), (x + 14, 186), (x, 224)], (1, 1, .95, 1), 6)
    fim(s, "ja_templo"); W, H = 900, 130; s, c = surf(W, H)
    for w, k in ((104, (.2, 1, .5, .28)), (64, (.35, 1, .6, .75)), (28, (.95, 1, .95, 1))): c.move_to(20, 65); c.line_to(880, 65); c.set_line_width(w); c.set_line_cap(1); c.set_source_rgba(*k); c.stroke()
    fim(s, "ja_raio")
def cachoeira():
    W, H = 620, 1000; s, c = surf(W, H); curva(c, [(60, 0), (560, 0), (570, 300), (550, 620), (580, 900), (480, 980), (300, 940), (130, 984), (40, 900), (70, 600), (46, 300)]); pinta(c, lin(40, 0, 580, 0, AGUA), 17)
    for x in (120, 200, 290, 370, 450, 520): y0 = 20 + 90 * rng.random(); c.move_to(x, y0); c.curve_to(x - 16, 300, x + 18, 600, x - 6, 850); c.set_source_rgba(1, 1, 1, .85); c.set_line_width(12 + 8 * rng.random()); c.set_line_cap(1); c.stroke()
    fim(s, "ja_cachoeira"); W, H = 1100, 330; s, c = surf(W, H); curva(c, [(30, 60), (300, 20), (560, 46), (820, 16), (1070, 70), (1080, 200), (960, 300), (760, 250), (640, 300), (420, 250), (240, 306), (60, 220)]); pinta(c, lin(0, 20, 0, 300, [(0, .52, .80, .34), (.22, .30, .58, .22), (.24, .62, .44, .28), (1, .34, .20, .10)]), 17)
    for x in range(90, 1040, 130): folha(c, x, 70, 1.2 if (x // 130) % 2 else 1.9, .9)
    fim(s, "ja_penhasco")
# ---------------- Pantera
def bambole():
    W = 460; s, c = surf(W, W)
    for w, k in ((62, INK + (1,)), (38, (1, .28, .42, 1))): elip(c, 230, 230, 186, 186); c.set_line_width(w); c.set_source_rgba(*k); c.stroke()
    for k in range(10): c.new_path(); c.arc(230, 230, 186, k * .6283, k * .6283 + .3); c.set_line_width(38); c.set_source_rgba(1, .86, .3, 1); c.stroke()
    fim(s, "pa_bambole")
def fita():
    W, H = 300, 840; s, c = surf(W, H); rr(c, 136, 14, 28, 190, 12); pinta(c, (1, .95, .85, 1), 12); q = [(150 + 88 * math.sin(y * .022) * min(1, (y - 190) / 200), y) for y in range(196, 806, 6)]; grosso(c, q, 38, lin(0, 200, 0, 800, [(0, 1, .25, .35), (.5, 1, .55, .70), (1, .85, .10, .25)]), 11); fim(s, "pa_fita")
def moto():
    W, H = 960, 560; s, c = surf(W, H)
    for x in (190, 770): elip(c, x, 420, 124, 124); pinta(c, (.13, .13, .17, 1), 16); elip(c, x, 420, 72, 72); pinta(c, (.82, .85, .93, 1), 12); [(c.move_to(x, 420), c.line_to(x + 68 * math.cos(a), 420 + 68 * math.sin(a)), c.set_source_rgba(.2, .2, .28, 1), c.set_line_width(8), c.stroke()) for a in np.arange(0, 6.2, 1.047)]; elip(c, x, 420, 17, 17); pinta(c, (.95, .2, .25, 1), 7)
    grosso(c, [(190, 420), (420, 380), (600, 400)], 30, lin(0, 380, 0, 430, FERRO), 11); grosso(c, [(770, 420), (690, 220), (650, 120)], 30, lin(640, 0, 780, 0, FERRO), 11)
    curva(c, [(110, 230), (300, 210), (400, 250), (520, 160), (690, 170), (740, 250), (640, 330), (560, 430), (400, 430), (330, 310), (150, 280)]); pinta(c, lin(0, 160, 0, 430, VERM), 17); rr(c, 190, 188, 220, 50, 24); pinta(c, (.15, .14, .19, 1), 13)
    risco(c, [(650, 124), (590, 96)], 36, INK + (1,)); risco(c, [(650, 124), (590, 96)], 18, (.3, .3, .38, 1)); elip(c, 748, 200, 34, 40); pinta(c, (1, .95, .65, 1), 12); pata(c, 540, 270, 1.25, (1, .88, .35, 1)); grosso(c, [(330, 470), (120, 490)], 26, lin(0, 460, 0, 500, FERRO), 10); fim(s, "pa_moto")
def rosa():
    W, H = 460, 840; s, c = surf(W, H); grosso(c, [(230, 830), (222, 560), (236, 330)], 44, lin(200, 0, 260, 0, VERDE), 13)
    for x, y, d in ((200, 700, -1), (258, 610, 1), (200, 500, -1), (258, 430, 1)): P(c, [(x, y - 20), (x, y + 20), (x + 46 * d, y - 16)], (.14, .46, .18, 1), 9)
    folha(c, 230, 640, -2.5, 1.5); folha(c, 236, 540, -.5, 1.5)
    for k, (r, n) in enumerate(((190, 7), (150, 6), (108, 5), (66, 4))):
        for j in range(n): a = j * 6.2832 / n + .5 * k; elip(c, 230 + r * .52 * math.cos(a), 200 + r * .52 * math.sin(a), r * .52, r * .52); pinta(c, (.98 - .09 * k, .22 - .04 * k, .30 - .05 * k, 1), 11)
    c.new_path(); c.arc(230, 200, 24, 0, 4.6); c.set_source_rgba(.4, .02, .08, 1); c.set_line_width(12); c.stroke(); fim(s, "pa_rosa")
def espelho():
    W, H = 400, 700; s, c = surf(W, H); rr(c, 168, 440, 64, 240, 26); pinta(c, lin(168, 0, 232, 0, OURO), 14); elip(c, 200, 240, 182, 222); pinta(c, lin(20, 20, 380, 460, OURO), 16); elip(c, 200, 240, 144, 182); pinta(c, lin(60, 60, 340, 420, [(0, .92, .98, 1), (.5, .62, .84, 1), (1, .84, .95, 1)]), 11)
    for x, w in ((130, 26), (190, 12)): c.move_to(x, 330); c.line_to(x + 90, 130); c.set_source_rgba(1, 1, 1, .85); c.set_line_width(w); c.stroke()
    coracao(c, 200, 34, 28); pinta(c, (1, .3, .45, 1), 9); fim(s, "pa_espelho")
def camera():
    W, H = 420, 330; s, c = surf(W, H); rr(c, 70, 20, 130, 70, 14); pinta(c, (.92, .95, 1, 1), 13); rr(c, 20, 80, 380, 230, 30); pinta(c, lin(0, 80, 0, 310, PRETO), 16); elip(c, 220, 196, 92, 92); pinta(c, lin(130, 0, 310, 0, FERRO), 14); elip(c, 220, 196, 60, 60); pinta(c, rad(220, 196, 60, [(0, .5, .8, 1), (1, .08, .14, .4)], 200, 176), 9); elip(c, 198, 172, 14, 14); c.set_source_rgba(1, 1, 1, .95); c.fill(); elip(c, 352, 118, 15, 15); pinta(c, (1, .25, .25, 1), 7); fim(s, "pa_camera")
    W = 520; s, c = surf(W, W); c.set_source(rad(260, 260, 250, [(0, 1, 1, 1, 1), (.35, 1, 1, .85, .75), (1, 1, 1, .7, 0)])); c.arc(260, 260, 250, 0, 6.29); c.fill(); P(c, [(260 + (250 if k % 2 == 0 else 58) * math.cos(k * math.pi / 8), 260 + (250 if k % 2 == 0 else 58) * math.sin(k * math.pi / 8)) for k in range(16)], (1, 1, 1, .95), 1); fim(s, "pa_flash")
def tenis():
    W, H = 900, 700; s, c = surf(W, H); P(c, [(120, 30), (400, 30), (420, 250), (560, 330), (800, 400), (866, 490), (860, 580), (90, 580), (90, 300)], lin(0, 30, 0, 580, VERM), 19); P(c, [(120, 30), (400, 30), (408, 116), (116, 116)], (.13, .12, .17, 1), 14); P(c, [(620, 420), (800, 404), (866, 490), (860, 580), (640, 580)], (.13, .12, .17, 1), 15); P(c, [(90, 330), (240, 350), (230, 580), (90, 580)], (.13, .12, .17, 1), 15)
    for k in range(5): x, y = 410 + 48 * k, 180 + 50 * k; c.move_to(x - 86, y + 8); c.line_to(x + 20, y - 8); c.set_source_rgba(*INK); c.set_line_width(28); c.stroke(); c.move_to(x - 86, y + 8); c.line_to(x + 20, y - 8); c.set_source_rgba(1, 1, 1, 1); c.set_line_width(13); c.stroke()
    pata(c, 400, 480, 1.9, (1, .88, .35, 1)); rr(c, 66, 570, 814, 96, 34); pinta(c, lin(0, 570, 0, 666, [(0, 1, 1, 1), (1, .80, .82, .90)]), 17); c.move_to(90, 628); c.line_to(860, 628); c.set_source_rgba(.92, .14, .2, 1); c.set_line_width(15); c.stroke(); fim(s, "pa_tenis")
def presente():
    W, H = 700, 640; s, c = surf(W, H); rr(c, 30, 20, 640, 600, 20); pinta(c, lin(30, 0, 670, 0, ROSA), 19)
    for x, y in ((130, 140), (560, 160), (140, 470), (570, 480), (130, 310), (570, 320)): coracao(c, x, y, 34); c.set_source_rgba(1, .92, .95, .9); c.fill()
    c.rectangle(292, 28, 116, 584); pinta(c, lin(292, 0, 408, 0, OURO), 11); fim(s, "pa_caixa")
    W, H = 780, 400; s, c = surf(W, H)
    for sg in (-1, 1): curva(c, [(390, 210), (390 + sg * 90, 60), (390 + sg * 230, 30), (390 + sg * 260, 130), (390 + sg * 150, 210)]); pinta(c, lin(0, 30, 0, 220, OURO), 15); curva(c, [(390 + sg * 60, 180), (390 + sg * 120, 100), (390 + sg * 200, 90), (390 + sg * 190, 150)]); pinta(c, (.72, .42, .08, 1), 9)
    rr(c, 20, 220, 740, 160, 18); pinta(c, lin(20, 0, 760, 0, ROSA), 18); c.rectangle(332, 226, 116, 148); pinta(c, lin(332, 0, 448, 0, OURO), 10); rr(c, 344, 150, 92, 92, 26); pinta(c, lin(344, 0, 436, 0, OURO), 13); fim(s, "pa_tampa")
# ---------------- Puma
def flecha():
    W, H = 760, 150; s, c = surf(W, H); c.rectangle(60, 62, 560, 26); pinta(c, lin(0, 62, 0, 88, MAD), 10); P(c, [(590, 24), (746, 75), (590, 126), (624, 75)], lin(0, 24, 0, 126, FERRO), 12)
    for x in (20, 66, 112): P(c, [(x, 20), (x + 52, 20), (x + 84, 75), (x + 52, 130), (x, 130), (x + 32, 75)], (.95, .2, .22, 1), 9)
    fim(s, "pu_flecha")
def bastao():
    W, H = 200, 860; s, c = surf(W, H); rr(c, 78, 14, 44, 832, 20); pinta(c, lin(78, 0, 122, 0, MAD), 13)
    for y in (30, 760): rr(c, 66, y, 68, 72, 12); pinta(c, lin(66, 0, 134, 0, OURO), 12)
    for y in (330, 380, 430, 480): c.move_to(80, y); c.line_to(120, y + 22); c.set_source_rgba(.92, .16, .2, 1); c.set_line_width(20); c.stroke()
    P(c, [(122, 520), (176, 600), (150, 610), (168, 680), (118, 590)], (.95, .2, .22, 1), 10); fim(s, "pu_bastao")
def neve():
    W, H = 860, 190; s, c = surf(W, H); c.new_path(); c.move_to(14, 40); c.curve_to(80, 100, 180, 96, 430, 96); c.curve_to(680, 96, 780, 100, 846, 36); c.curve_to(836, 130, 760, 146, 430, 146); c.curve_to(100, 146, 24, 130, 14, 40); c.close_path(); pinta(c, lin(0, 0, 860, 0, [(0, .95, .2, .24), (.5, .16, .14, .2), (1, .95, .2, .24)]), 14)
    for x in (260, 540): rr(c, x, 62, 90, 40, 12); pinta(c, (.85, .88, .96, 1), 11)
    for x, y, r in ((60, 158, 20), (130, 168, 16), (740, 164, 20), (800, 150, 14), (430, 170, 14)): elip(c, x, y, r, r); pinta(c, (1, 1, 1, 1), 7)
    fim(s, "pu_prancha")
def gelo():
    W, H = 560, 760; s, c = surf(W, H)
    for pts in ([(30, 750), (150, 750), (60, 380)], [(410, 750), (530, 750), (510, 330)], [(110, 750), (270, 750), (150, 170)], [(300, 750), (460, 750), (420, 150)], [(180, 750), (390, 750), (280, 14)]): P(c, pts, lin(pts[0][0], 0, pts[1][0], 0, [(0, .94, 1, 1), (.5, .60, .86, 1), (1, .24, .54, .92)]), 15); x, y = pts[2]; c.move_to(x - 2, y + 80); c.line_to((pts[0][0] * 2 + x) / 3 + 24, 690); c.set_source_rgba(1, 1, 1, .85); c.set_line_width(11); c.stroke()
    fim(s, "pu_gelo")
def bolas():
    W, H = 340, 340; s, c = surf(W, H)
    for a, b in (((170, 60), (70, 250)), ((170, 60), (270, 250))): risco(c, [a, b], 30, INK + (1,)); risco(c, [a, b], 14, (.80, .58, .32, 1))
    for x, y in ((170, 60), (70, 254), (270, 254)): elip(c, x, y, 54, 54); pinta(c, rad(x, y, 54, [(0, .85, .82, .80), (1, .38, .34, .36)], x - 16, y - 18), 13)
    fim(s, "pu_bolas")
def montanha():
    W = 900; s, c = surf(W, W); curva(c, [(450 + (420 + 22 * math.sin(k * 2.4)) * math.cos(k * .3927), 450 + (420 + 22 * math.sin(k * 2.4)) * math.sin(k * .3927)) for k in range(16)]); pinta(c, rad(450, 450, 430, NEVE, 330, 310), 20)
    for a, r in ((.5, 260), (2.2, 300), (3.7, 230), (5.2, 290), (1.3, 120)): x, y = 450 + r * math.cos(a), 450 + r * math.sin(a); c.new_path(); c.arc(x, y, 62, a, a + 2.4); c.set_source_rgba(.50, .68, .92, .9); c.set_line_width(16); c.set_line_cap(1); c.stroke()
    for x, y, a in ((250, 620, .6), (640, 260, 2.4)): risco(c, [(x, y), (x + 100 * math.cos(a), y + 100 * math.sin(a))], 30, INK + (1,)); risco(c, [(x, y), (x + 100 * math.cos(a), y + 100 * math.sin(a))], 14, (.6, .36, .16, 1))
    fim(s, "pu_bolaneve"); W, H = 1400, 900; s, c = surf(W, H)
    for pts, cume in (([(30, 890), (360, 230), (720, 890)], .34), ([(700, 890), (1060, 170), (1380, 890)], .32), ([(300, 890), (710, 20), (1130, 890)], .36)):
        P(c, pts, lin(pts[0][0], 0, pts[2][0], 0, [(0, .58, .62, .78), (.5, .40, .44, .62), (1, .22, .24, .40)]), 17); (a, b), (x, y), (d, e) = pts; L = (x + (a - x) * cume, y + (b - y) * cume); R = (x + (d - x) * cume, y + (e - y) * cume); w = R[0] - L[0]; P(c, [(x, y), R, (R[0] - w * .2, R[1] - 50), (R[0] - w * .4, R[1] + 30), (R[0] - w * .6, R[1] - 46), (R[0] - w * .8, R[1] + 24), L], (1, 1, 1, 1), 12)
    fim(s, "pu_montanha")
def arvore():
    W, H = 900, 1200; s, c = surf(W, H); P(c, [(100, 1190), (260, 1190), (226, 900), (232, 420), (250, 300), (860, 230), (862, 170), (240, 200), (140, 330), (150, 900)], lin(100, 0, 270, 0, MAD), 19)
    for x, y, r in ((130, 260, 130), (290, 130, 140), (460, 100, 120), (60, 140, 100), (210, 60, 90), (620, 120, 90)): elip(c, x + 40, y + 20, r, r * .84); pinta(c, rad(x + 40, y + 20, r, [(0, .52, .84, .36), (1, .14, .46, .20)], x, y - 20), 15)
    fim(s, "pu_arvore"); W, H = 560, 760; s, c = surf(W, H); q = [(280, 20), (120, 220), (40, 420), (90, 640), (280, 740), (470, 640), (520, 420), (440, 220)]; c.save(); curva(c, q); c.set_source_rgba(1, .95, .8, .12); c.fill(); curva(c, q); c.clip()
    for w, k in ((20, INK + (1,)), (10, (.94, .76, .46, 1))):
        for j in range(-9, 18): c.move_to(j * 66 - 100, 0); c.line_to(j * 66 + 300, 760); c.move_to(j * 66 + 300, 0); c.line_to(j * 66 - 100, 760)
        c.set_source_rgba(*k); c.set_line_width(w); c.stroke()
    c.restore(); curva(c, q); c.set_source_rgba(*INK); c.set_line_width(32); c.stroke(); curva(c, q); c.set_source_rgba(.94, .76, .46, 1); c.set_line_width(16); c.stroke(); fim(s, "pu_rede")
def sons():
    d = 1.3; t = tt(d); f = 88 + 26 * np.sin(6.283 * 3 * t) - 26 * t; x = (np.sin(6.283 * np.cumsum(f) / SR) + .7 * np.sin(12.566 * np.cumsum(f) / SR)) * (.6 + .4 * np.sign(np.sin(6.283 * 27 * t))) + .7 * ruido(d, 150, 1600); save("g5_rugido", x * np.minimum(1, t * 9) * np.minimum(1, (d - t) * 2.6))
    d = .3; t = tt(d); save("g5_flash", .8 * ruido(d, 2500, 10000) * np.exp(-t * 45) + .4 * np.sin(6.283 * (2600 + 2600 * t) * t) * np.exp(-t * 9))
    d = 1.6; t = tt(d); save("g5_avalanche", (ruido(d, 40, 420) * 1.2 + .5 * ruido(d, 400, 2600)) * np.minimum(1, t * 4) * np.minimum(1, (d - t) * 2) * (.75 + .25 * np.sin(6.283 * 11 * t)))
if __name__ == "__main__":
    for g in (abacaxi, cipo, tronco, raiz, planta, templo, cachoeira, bambole, fita, moto, rosa, espelho, camera, tenis, presente, flecha, bastao, neve, gelo, bolas, montanha, arvore, sons): g()
    print("ok")
