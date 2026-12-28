"""Peças dos poderes de Mathias, Gaston e Nikoloco (27/12/2026). Rodar da pasta fudjango-fight: python3 tools/make_fx_grupo2.py"""
import math, os, sys
import numpy as np, cairocffi as cairo
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_fx_sanka import OUT, INK, SR, surf, lin, rad, rr, pinta, elip, save, tt, poe
from make_fx_milly import ruido
from make_fx_grupo1 import P, risco, MAD, FERRO
rng = np.random.default_rng(22)
AZ, VM, AM, VD, RX = (.12, .42, 1), (.95, .18, .16), (1, .80, .10), (.16, .74, .30), (.72, .26, .92)
OURO = [(0, 1, .90, .50), (.45, .93, .66, .18), (1, .58, .34, .06)]
def curva(c, pts):
    """linha fechada e macia pelos pontos"""
    n = len(pts); c.new_path(); m = lambda a, b: ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2); c.move_to(*m(pts[-1], pts[0]))
    for i in range(n):
        p, q = pts[i], m(pts[i], pts[(i + 1) % n]); u = c.get_current_point(); c.curve_to(u[0] + (p[0] - u[0]) * .67, u[1] + (p[1] - u[1]) * .67, q[0] + (p[0] - q[0]) * .67, q[1] + (p[1] - q[1]) * .67, *q)
    c.close_path()
def fim(s, n): s.write_to_png(OUT + n + ".png")
def mancha(c, x, y, r, cor, n=11, lw=11):
    pts = []
    for k in range(n * 2): a = k * math.pi / n; q = r * (rng.uniform(.86, 1.05) if k % 2 == 0 else rng.uniform(.55, .68)); pts.append((x + q * math.cos(a), y + q * math.sin(a)))
    curva(c, pts); pinta(c, cor + (1,), lw)

# ---------------- Mathias
def balde():
    W = 460; s, c = surf(W, W); mancha(c, 230, 230, 215, AZ, 10, 13)
    for x, y, r, k in ((170, 190, 74, VM), (290, 170, 60, AM), (280, 290, 72, VD), (170, 300, 46, RX)): mancha(c, x, y, r, k, 7, 1)
    elip(c, 150, 140, 30, 18); c.set_source_rgba(1, 1, 1, .8); c.fill(); fim(s, "ma_mancha")
def pincel():
    W, H = 200, 820; s, c = surf(W, H)
    c.new_path(); c.move_to(84, 20); c.curve_to(76, 200, 66, 360, 74, 470); c.line_to(126, 470); c.curve_to(134, 360, 124, 200, 116, 20); c.close_path(); pinta(c, lin(70, 0, 130, 0, MAD), 12)
    rr(c, 52, 460, 96, 110, 10); pinta(c, lin(52, 0, 148, 0, FERRO), 12); c.move_to(54, 500); c.line_to(146, 500); c.move_to(54, 530); c.line_to(146, 530); c.set_source_rgba(.25, .27, .35, .8); c.set_line_width(6); c.stroke()
    curva(c, [(48, 566), (152, 566), (176, 650), (166, 740), (140, 700), (128, 810), (104, 720), (84, 780), (62, 706), (36, 750), (22, 650)]); pinta(c, lin(0, 566, 0, 800, [(0, .55, .75, 1), (.4, .16, .45, 1), (1, .05, .2, .75)]), 13); fim(s, "ma_pincel")
def aquarela():
    W, H = 860, 230; s, c = surf(W, H)
    for k, cor in enumerate((RX, AZ, VD, AM, VM)):
        y = 30 + 32 * k; pts = [(10 + 20 * k, y + 50)] + [(x, y + 14 * math.sin(x * .021 + k * 1.7) - 6) for x in range(80, 820, 90)] + [(850 - 12 * k, y + 44)] + [(x, y + 58 + 9 * math.sin(x * .03 + k)) for x in range(790, 40, -110)]; curva(c, pts); pinta(c, cor + (1,), 10)
    for x, y, r, cor in ((90, 24, 15, AM), (400, 14, 12, VM), (700, 22, 17, AZ)): elip(c, x, y, r, r); pinta(c, cor + (1,), 6)
    fim(s, "ma_aquarela")
def moldura_path(c, W, H, b):
    c.new_path(); c.rectangle(14, 14, W - 28, H - 28); c.move_to(14 + b, 14 + b); c.line_to(14 + b, H - 14 - b); c.line_to(W - 14 - b, H - 14 - b); c.line_to(W - 14 - b, 14 + b); c.close_path()
def moldura(c, W, H, b):
    moldura_path(c, W, H, b); pinta(c, lin(0, 0, W, H, OURO), 14)
    rr(c, 14 + b * .45, 14 + b * .45, W - 28 - b * .9, H - 28 - b * .9, 6); c.set_source_rgba(.45, .24, .04, .8); c.set_line_width(7); c.stroke()
    for x in (14 + b / 2, W - 14 - b / 2):
        for y in (14 + b / 2, H - 14 - b / 2): elip(c, x, y, b * .62, b * .62); pinta(c, rad(x, y, b * .6, [(0, 1, .95, .65), (1, .80, .50, .10)]), 10); elip(c, x, y, b * .25, b * .25); pinta(c, VM + (1,), 6)
def quadros():
    # quadro pequeno, já pintado (Moldura Surpresa)
    W, H = 480, 560; s, c = surf(W, H); c.rectangle(60, 60, 360, 440); c.set_source(lin(0, 60, 0, 500, [(0, .25, .55, 1), (.55, 1, .75, .55), (.56, .10, .45, .62), (1, .05, .25, .45)])); c.fill()
    elip(c, 240, 262, 62, 62); pinta(c, AM + (1,), 7); P(c, [(60, 304), (150, 180), (232, 304)], (.30, .22, .45, 1), 7); P(c, [(260, 304), (350, 200), (420, 304)], (.42, .28, .55, 1), 7)
    for y in (350, 390, 430): c.move_to(180, y); c.line_to(300, y); c.set_source_rgba(1, .85, .5, .9); c.set_line_width(10); c.stroke()
    moldura(c, W, H, 52); fim(s, "ma_quadrinho")
    # tela em branco no cavalete (Autorretrato)
    W, H = 420, 620; s, c = surf(W, H)
    for a, b in (((130, 380), (50, 605)), ((290, 380), (370, 605)), ((210, 20), (210, 600))): c.move_to(*a); c.line_to(*b); c.set_line_width(38); c.set_source_rgba(*INK); c.stroke(); c.move_to(*a); c.line_to(*b); c.set_line_width(20); c.set_source_rgba(.72, .45, .2, 1); c.stroke()
    rr(c, 40, 60, 340, 360, 10); pinta(c, (1, .98, .92, 1), 14); rr(c, 24, 412, 372, 34, 10); pinta(c, lin(0, 412, 0, 446, MAD), 12)
    elip(c, 210, 220, 84, 100); pinta(c, (.90, .66, .48, 1), 9); c.new_path(); c.arc(210, 190, 92, math.pi, 0); c.close_path(); pinta(c, (.12, .13, .2, 1), 9)
    for x in (178, 242): elip(c, x, 216, 9, 12); pinta(c, INK + (1,), 1)
    c.new_path(); c.move_to(172, 268); c.curve_to(190, 250, 230, 250, 248, 268); c.set_source_rgba(*INK); c.set_line_width(13); c.stroke(); P(c, [(140, 318), (280, 318), (210, 376)], VM + (1,), 8); mancha(c, 90, 110, 34, AZ, 6, 5); mancha(c, 330, 130, 28, AM, 6, 5); fim(s, "ma_tela")
    # quadro grande do supremo: moldura com o meio aberto e o fundo pintado à parte
    W, H = 820, 1000; s, c = surf(W, H); c.rectangle(80, 80, 660, 840); c.set_source(lin(0, 80, 0, 920, [(0, .10, .10, .42), (.5, .55, .22, .62), (.72, 1, .55, .30), (1, .16, .30, .55)])); c.fill()
    c.rectangle(80, 80, 660, 840); c.clip()
    for k in range(9):
        c.new_path(); c.arc(300 + 50 * (k % 3), 330, 60 + 44 * k, .3 * k, .3 * k + 3.6); c.set_source_rgba(*((1, .85, .3), (.4, .8, 1), (1, .5, .7))[k % 3], .55); c.set_line_width(15); c.set_line_cap(1); c.stroke()
    fim(s, "ma_fundo"); s, c = surf(W, H); moldura(c, W, H, 78); fim(s, "ma_quadro")
    a = np.array(Image.open(OUT + "ma_fundo.png").convert("RGBA")); f = Image.fromarray(a); f.alpha_composite(Image.open(OUT + "ma_quadro.png").convert("RGBA")); a = np.array(f); Y, X = np.mgrid[0:H, 0:W]
    corte = 410 + (Y - 500) * .28 + 34 * (2 * np.abs((Y / 90) % 1 - .5) - .5)
    for n, m, d in (("ma_meia1", X < corte, X - corte), ("ma_meia2", X >= corte, corte - X)): b = a.copy(); b[~m] = 0; b[m & (np.abs(d) < 13) & (a[..., 3] > 0)] = (255, 255, 255, 255); Image.fromarray(b).save(OUT + n + ".png")
def tubo():
    W, H = 460, 940; s, c = surf(W, H)      # bico para baixo
    rr(c, 30, 14, 400, 74, 12); pinta(c, lin(30, 0, 430, 0, FERRO), 14)
    c.new_path(); c.move_to(44, 86); c.line_to(416, 86); c.curve_to(424, 300, 420, 560, 370, 700); c.line_to(290, 760); c.line_to(170, 760); c.line_to(90, 700); c.curve_to(40, 560, 36, 300, 44, 86); c.close_path(); pinta(c, lin(40, 0, 420, 0, [(0, .70, .72, .80), (.25, 1, 1, 1), (.7, .84, .86, .93), (1, .48, .50, .60)]), 16)
    for k, cor in enumerate((VM, AM, VD, AZ, RX)): c.rectangle(52 + 1.2 * k, 230 + 66 * k, 356 - 2 * k, 66); c.set_source_rgba(*cor, 1); c.fill()
    c.move_to(110, 120); c.line_to(120, 680); c.set_source_rgba(1, 1, 1, .55); c.set_line_width(26); c.stroke()
    c.select_font_face("DejaVu Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(74); e = c.text_extents("TINTA"); c.move_to(230 - e[2] / 2 - e[0], 204); c.set_source_rgba(.12, .12, .25, 1); c.show_text("TINTA")
    rr(c, 176, 756, 108, 90, 10); pinta(c, lin(176, 0, 284, 0, FERRO), 13); rr(c, 196, 842, 68, 40, 8); pinta(c, VM + (1,), 11); fim(s, "ma_tubo")
def jato():
    W, H = 240, 700; s, c = surf(W, H)
    for k, cor in enumerate((VM, AM, VD, AZ, RX)): risco(c, [(56 + 32 * k + 14 * math.sin(y * .022 + k), y) for y in range(10, 690, 10)], 44, INK + (1,))
    for k, cor in enumerate((VM, AM, VD, AZ, RX)): risco(c, [(56 + 32 * k + 14 * math.sin(y * .022 + k), y) for y in range(10, 690, 10)], 33, cor + (1,))
    fim(s, "ma_jato")

# ---------------- Gaston
def queijo():
    W = 440; s, c = surf(W, W); m = 220
    c.new_path(); c.move_to(20, 350); c.curve_to(60, 180, 130, 60, 220, 50); c.curve_to(310, 60, 380, 180, 420, 350); c.curve_to(400, 410, 330, 400, 312, 350); c.curve_to(290, 270, 260, 220, 220, 214); c.curve_to(180, 220, 150, 270, 128, 350); c.curve_to(110, 400, 40, 410, 20, 350); c.close_path(); pinta(c, lin(0, 50, 0, 390, [(0, 1, .94, .56), (.6, 1, .80, .26), (1, .88, .58, .12)]), 15)
    for x, y, q in ((220, 120, 30), (140, 160, 21), (300, 168, 25), (88, 262, 25), (356, 270, 20), (74, 346, 18), (360, 346, 24), (180, 186, 12)): elip(c, x, y, q, q * .9); pinta(c, (.86, .58, .12, 1), 7)
    fim(s, "ga_queijo")
def cauda():
    W, H = 220, 820; s, c = surf(W, H); q = [(110 + 52 * math.sin(y * .0095) * (y / 800), y) for y in range(20, 806, 6)]
    for ex, cor in ((13, INK + (1,)), (0, (.93, .60, .62, 1)), (-12, (1, .80, .80, 1))):
        for (x, y), (x2, y2) in zip(q, q[3:]): w = max(4, 58 * (1 - y / 860) + 7 + ex * 1.8); c.move_to(x, y); c.line_to(x2, y2); c.set_line_width(w); c.set_line_cap(1); c.set_source_rgba(*cor); c.stroke()
    for x, y in q[4:-6:7]: w = 26 * (1 - y / 860) + 2; c.move_to(x - w, y); c.line_to(x + w, y + 4); c.set_source_rgba(.65, .30, .34, .75); c.set_line_width(5); c.stroke()
    fim(s, "ga_cauda")
def fio():
    W, H = 640, 80; s, c = surf(W, H)
    for w, cor in ((40, INK + (1,)), (25, (.93, .60, .62, 1)), (8, (1, .82, .82, 1))): risco(c, [(x, 40 + 9 * math.sin(x * .03)) for x in range(0, 645, 8)], w, cor)
    for x in range(12, 640, 24): y = 40 + 9 * math.sin(x * .03); c.move_to(x, y - 11); c.line_to(x, y + 11); c.set_source_rgba(.65, .30, .34, .75); c.set_line_width(4); c.stroke()
    fim(s, "ga_fio")
def patins():
    W, H = 700, 250; s, c = surf(W, H); P(c, [(20, 90), (640, 40), (680, 130), (30, 180)], lin(0, 40, 0, 180, [(0, 1, .93, .55), (1, .98, .74, .22)]), 14)
    for x, y, r in ((140, 130, 22), (280, 112, 28), (430, 104, 20), (560, 94, 25)): elip(c, x, y, r, r * .8); pinta(c, (.84, .56, .12, 1), 7)
    for x in (140, 560): elip(c, x, 198, 44, 44); pinta(c, (.82, .16, .16, 1), 13); elip(c, x, 198, 15, 15); pinta(c, (1, .95, .8, 1), 7)
    fim(s, "ga_patins")
def bueiro():
    W, H = 520, 220; s, c = surf(W, H)
    elip(c, 260, 124, 246, 84); pinta(c, (.24, .25, .31, 1), 14); elip(c, 260, 96, 246, 84); pinta(c, lin(20, 0, 500, 0, FERRO), 14); elip(c, 260, 96, 196, 62); c.set_source_rgba(.22, .24, .30, 1); c.set_line_width(8); c.stroke()
    for x in (-110, -55, 0, 55, 110):
        for y in (-26, 0, 26): rr(c, 260 + x - 17, 96 + y - 7, 34, 13, 5); c.set_source_rgba(.2, .21, .27, 1); c.fill()
    fim(s, "ga_bueiro")
def ratoeira():
    W, H = 400, 260; s, c = surf(W, H); P(c, [(14, 170), (350, 150), (390, 200), (40, 236)], lin(0, 150, 0, 236, MAD), 13)
    for w, cor in ((28, INK + (1,)), (14, (.88, .90, .95, 1))): risco(c, [(180, 176), (150, 40), (290, 26), (316, 164)], w, cor)
    P(c, [(196, 150), (270, 112), (282, 152), (206, 180)], (1, .85, .3, 1), 9); elip(c, 240, 148, 8, 8); pinta(c, (.84, .56, .12, 1), 3); fim(s, "ga_ratoeira")
def rato():
    W, H = 760, 460; s, c = surf(W, H); PE = (.96, .66, .66, 1)      # correndo para a direita
    for w, cor in ((30, INK + (1,)), (16, PE)): c.new_path(); c.move_to(170, 270); c.curve_to(60, 270, 90, 110, 16, 90); c.set_line_width(w); c.set_line_cap(1); c.set_source_rgba(*cor); c.stroke()
    for a, b in (((230, 330), (130, 420)), ((290, 350), (330, 440)), ((470, 340), (420, 436)), ((520, 330), (620, 420))): 
        for w, cor in ((48, INK + (1,)), (28, (.42, .44, .52, 1))): c.move_to(*a); c.line_to(*b); c.set_line_width(w); c.set_source_rgba(*cor); c.stroke()
        elip(c, b[0] + 10, b[1] + 2, 26, 13); pinta(c, PE, 8)
    curva(c, [(150, 250), (230, 140), (400, 130), (540, 150), (640, 190), (738, 262), (700, 310), (560, 340), (380, 370), (210, 350)]); pinta(c, lin(0, 130, 0, 370, [(0, .66, .68, .76), (.6, .46, .48, .56), (1, .30, .31, .38)]), 15)
    for x, y, r in ((480, 116, 56), (560, 130, 50)): elip(c, x, y, r, r); pinta(c, (.50, .52, .60, 1), 13); elip(c, x + 3, y + 5, r * .6, r * .6); pinta(c, PE, 4)
    elip(c, 624, 212, 21, 25); pinta(c, (1, 1, .9, 1), 8); elip(c, 632, 214, 9, 13); pinta(c, INK + (1,), 1); c.move_to(590, 178); c.line_to(652, 196); c.set_source_rgba(*INK); c.set_line_width(13); c.stroke(); elip(c, 730, 262, 19, 16); pinta(c, PE, 9); P(c, [(664, 304), (692, 300), (688, 338), (668, 336)], (1, 1, .95, 1), 7)
    for y in (270, 292): c.move_to(690, y); c.line_to(610, y + (y - 280) * 2); c.set_source_rgba(*INK); c.set_line_width(4); c.stroke()
    P(c, [(430, 160), (520, 330), (400, 356), (360, 160)], VM + (1,), 11); fim(s, "ga_rato")
def moto():
    W, H = 900, 640; s, c = surf(W, H)
    for x in (190, 700): elip(c, x, 520, 104, 104); pinta(c, (.15, .15, .19, 1), 14); elip(c, x, 520, 54, 54); pinta(c, (.80, .83, .90, 1), 11); elip(c, x, 520, 15, 15); pinta(c, VM + (1,), 7)
    curva(c, [(110, 400), (200, 330), (380, 330), (440, 450), (560, 460), (610, 250), (690, 230), (740, 420), (640, 540), (400, 560), (290, 470), (120, 470)]); pinta(c, lin(0, 230, 0, 560, [(0, 1, .36, .24), (1, .74, .08, .08)]), 16)
    rr(c, 200, 290, 240, 56, 26); pinta(c, (.16, .15, .20, 1), 13); 
    for w, cor in ((34, INK + (1,)), (18, (.8, .83, .9, 1))): risco(c, [(650, 260), (620, 150), (540, 130)], w, cor)
    elip(c, 690, 230, 42, 46); pinta(c, (1, .95, .6, 1), 12)
    rr(c, 30, 60, 330, 240, 16); pinta(c, lin(0, 60, 0, 300, [(0, 1, .96, .86), (1, .92, .80, .60)]), 15); P(c, [(110, 100), (290, 120), (170, 266)], (.98, .72, .26, 1), 10); [(elip(c, x, y, 16, 16), pinta(c, (.85, .15, .1, 1), 5)) for x, y in ((165, 138), (222, 146), (180, 194))]
    fim(s, "ga_moto")
def caixa():
    W, H = 760, 330; s, c = surf(W, H); P(c, [(20, 130), (120, 30), (640, 30), (740, 130)], lin(0, 30, 0, 130, [(0, 1, .95, .82), (1, .95, .82, .60)]), 15); rr(c, 20, 126, 720, 180, 10); pinta(c, lin(0, 126, 0, 306, [(0, .93, .78, .55), (1, .74, .54, .32)]), 15)
    c.rectangle(28, 180, 704, 34); c.set_source_rgba(*VM, 1); c.fill(); c.select_font_face("DejaVu Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(74); e = c.text_extents("PIZZA"); c.move_to(380 - e[2] / 2 - e[0], 286); c.set_source_rgba(.35, .12, .08, 1); c.show_text("PIZZA"); fim(s, "ga_caixa")

# ---------------- Nikoloco
def bala():
    W = 300; s, c = surf(W, W); elip(c, 150, 150, 134, 134); pinta(c, rad(150, 150, 134, [(0, .55, .58, .68), (.5, .24, .25, .32), (1, .08, .08, .12)], 105, 98), 13); elip(c, 104, 92, 26, 17); c.set_source_rgba(1, 1, 1, .75); c.fill(); fim(s, "ni_bala")
def chinelo():
    W, H = 260, 640; s, c = surf(W, H); curva(c, [(130, 8), (214, 60), (226, 180), (190, 320), (214, 480), (190, 610), (130, 634), (70, 610), (46, 480), (66, 320), (34, 180), (46, 60)]); pinta(c, lin(30, 0, 230, 0, [(0, .28, .85, .40), (1, .08, .50, .22)]), 14)
    curva(c, [(130, 46), (186, 90), (194, 180), (160, 320), (180, 480), (130, 596), (80, 480), (100, 320), (66, 180), (74, 90)]); c.set_source_rgba(.10, .11, .15, 1); c.fill()
    for w, cor in ((46, INK + (1,)), (28, VM + (1,))): risco(c, [(56, 330), (128, 170), (204, 330)], w, cor)
    elip(c, 130, 168, 17, 17); pinta(c, (1, 1, 1, 1), 6); fim(s, "ni_chinelo")
def barril():
    W = 460; s, c = surf(W, W); m = 230; elip(c, m, m, 214, 214); pinta(c, lin(20, 20, 440, 440, FERRO), 14); elip(c, m, m, 184, 184); pinta(c, rad(m, m, 184, [(0, .86, .58, .30), (1, .58, .33, .14)]), 10)
    c.save(); elip(c, m, m, 180, 180); c.clip()
    for x in range(70, 440, 62): c.move_to(x, 0); c.line_to(x, W); c.set_source_rgba(.32, .16, .06, .85); c.set_line_width(8); c.stroke()
    c.restore(); elip(c, m, m - 18, 62, 54); pinta(c, (1, .98, .90, 1), 9); rr(c, m - 34, m + 16, 68, 42, 10); pinta(c, (1, .98, .90, 1), 8)
    for x in (-25, 25): elip(c, m + x, m - 18, 16, 19); pinta(c, INK + (1,), 1)
    for a in (.7, -.7): c.save(); c.translate(m, m + 90); c.rotate(a); rr(c, -86, -10, 172, 20, 10); pinta(c, (1, .98, .90, 1), 6); c.restore()
    fim(s, "ni_barril")
def gancho():
    W, H = 320, 340; s, c = surf(W, H)
    for w, cor in ((54, INK + (1,)), (32, (.80, .83, .90, 1)), (9, (1, 1, 1, .95))): c.new_path(); c.move_to(90, 90); c.line_to(170, 90); c.curve_to(310, 96, 300, 300, 170, 296); c.curve_to(110, 290, 96, 240, 112, 204); c.set_line_width(w); c.set_line_cap(1); c.set_source_rgba(*cor); c.stroke()
    P(c, [(86, 214), (118, 150), (146, 210)], (.80, .83, .90, 1), 9); rr(c, 14, 46, 90, 92, 18); pinta(c, (.16, .15, .20, 1), 13); fim(s, "ni_gancho")
def corda():
    W, H = 640, 70; s, c = surf(W, H); c.rectangle(0, 14, W, 42); pinta(c, lin(0, 14, 0, 56, [(0, .95, .80, .52), (1, .66, .45, .22)]), 11)
    for x in range(-20, W, 34): c.move_to(x, 54); c.line_to(x + 30, 16); c.set_source_rgba(.40, .24, .08, .9); c.set_line_width(7); c.stroke()
    fim(s, "ni_corda")
ROXO = [(0, .80, .42, .86), (.5, .58, .22, .68), (1, .32, .08, .44)]
def polvo():
    W, H = 840, 800; s, c = surf(W, H); curva(c, [(420, 10), (650, 60), (780, 260), (740, 460), (690, 560), (720, 790), (120, 790), (150, 560), (100, 460), (60, 260), (190, 60)]); pinta(c, rad(420, 330, 460, [(0, .84, .48, .90), (.6, .60, .24, .70), (1, .34, .10, .46)], 330, 200), 17)
    for x, y, r in ((200, 180, 36), (260, 110, 24), (610, 130, 30), (680, 240, 40), (150, 300, 22)): elip(c, x, y, r, r * .8); c.set_source_rgba(.95, .70, .98, .7); c.fill()
    for sg in (-1, 1): x = 420 + sg * 140; elip(c, x, 420, 88, 96); pinta(c, (1, .96, .60, 1), 14); rr(c, x - 52, 404, 104, 38, 18); pinta(c, INK + (1,), 1); P(c, [(x - sg * 100, 370), (x + sg * 110, 300), (x + sg * 104, 256), (x - sg * 110, 318)], (.32, .08, .42, 1), 10)
    c.new_path(); c.arc(420, 690, 90, math.pi + .3, -.3); c.set_source_rgba(*INK); c.set_line_width(20); c.stroke()
    P(c, [(170, 86), (420, -20), (670, 86), (620, 130), (220, 130)], (.12, .11, .16, 1), 13); fim(s, "ni_polvo")
def tentaculo():
    W, H = 340, 900; s, c = surf(W, H); q = [(150 + 60 * math.sin((900 - y) * .006) + 60 * max(0, (260 - y) / 260) ** 2, y) for y in range(894, 40, -6)]
    lar = lambda y: 22 + 100 * (y / 900) ** .9
    for ex, cor in ((28, INK + (1,)), (0, (.62, .26, .72, 1)), (-34, (.80, .44, .88, 1))):
        for (x, y), (x2, y2) in zip(q, q[2:]): c.move_to(x - (12 if ex < -9 else 0), y); c.line_to(x2 - (12 if ex < -9 else 0), y2); c.set_line_width(max(6, lar(y) + ex * (1 if ex > 0 else y / 900))); c.set_line_cap(1); c.set_source_rgba(*cor); c.stroke()
    for x, y in q[4:-6:9]: r = 7 + 17 * y / 900; elip(c, x + lar(y) * .30, y, r * .8, r); pinta(c, (1, .80, .92, 1), 6)
    fim(s, "ni_tentaculo")
def tabua():
    W, H = 900, 110; s, c = surf(W, H); P(c, [(14, 20), (880, 26), (886, 86), (14, 96)], lin(0, 20, 0, 96, MAD), 14)
    for y in (46, 68): c.move_to(30, y); c.line_to(868, y + 1); c.set_source_rgba(.32, .16, .06, .6); c.set_line_width(5); c.stroke()
    for x in (60, 330, 600, 840): elip(c, x, 56, 10, 10); pinta(c, (.75, .78, .85, 1), 5)
    fim(s, "ni_tabua")
def tubarao():
    W, H = 560, 960; s, c = surf(W, H); CZ = lin(80, 0, 480, 0, [(0, .36, .48, .62), (.5, .52, .66, .80), (1, .80, .88, .95)])   # saltando para cima, boca aberta
    P(c, [(240, 800), (300, 800), (470, 940), (280, 890), (80, 950)], (.36, .48, .62, 1), 14); P(c, [(110, 500), (4, 620), (30, 690), (150, 640)], (.40, .52, .66, 1), 14); P(c, [(420, 520), (550, 640), (520, 700), (390, 640)], (.60, .72, .84, 1), 14)
    curva(c, [(130, 40), (190, 200), (300, 250), (390, 200), (440, 60), (490, 260), (440, 560), (320, 820), (230, 820), (110, 560), (70, 260)]); pinta(c, CZ, 17)
    curva(c, [(170, 170), (280, 240), (400, 180), (420, 290), (290, 400), (140, 290)]); pinta(c, (.62, .10, .14, 1), 11)
    for k in range(6): x = 160 + 46 * k; P(c, [(x, 214 + 30 * math.sin((k + .5) * .52)), (x + 38, 214 + 30 * math.sin((k + .9) * .52)), (x + 20, 282)], (1, 1, 1, 1), 6); P(c, [(x + 6, 352 + 20 * math.sin(k * .6)), (x + 38, 352 + 20 * math.sin(k * .6)), (x + 22, 300)], (1, 1, 1, 1), 6)
    for x in (112, 456): elip(c, x, 340, 19, 23); pinta(c, INK + (1,), 1); elip(c, x + 5, 332, 6, 6); pinta(c, (1, 1, 1, 1), 1)
    for y in (480, 520, 560): c.move_to(150, y); c.curve_to(170, y + 20, 190, y + 20, 206, y); c.set_source_rgba(.2, .28, .4, .9); c.set_line_width(8); c.stroke()
    fim(s, "ni_tubarao")
    W, H = 300, 260; s, c = surf(W, H); c.new_path(); c.move_to(20, 250); c.curve_to(80, 120, 150, 40, 226, 14); c.curve_to(200, 110, 220, 190, 280, 250); c.close_path(); pinta(c, lin(0, 14, 0, 250, [(0, .56, .70, .84), (1, .34, .46, .60)]), 14); fim(s, "ni_barbatana")

def sons():
    d = 1.6; t = tt(d); f = 62 + 70 * np.minimum(t * 1.3, 1); x = np.sign(np.sin(6.283 * np.cumsum(f) / SR)) * .5 + np.sin(6.283 * np.cumsum(f * 2) / SR) * .4 + .25 * ruido(d, 200, 1800); save("gr_moto", x * np.minimum(1, t * 6) * np.minimum(1, (d - t) * 4))
    d = .5; t = tt(d); x = np.zeros(len(t)); [poe(x, np.sin(6.283 * np.cumsum(h * (1 + .35 * np.sin(math.pi * np.minimum(tt(.12) / .12, 1)))) / SR) * np.exp(-tt(.12) * 14), b, .8) for h, b in ((2300, 0), (2700, .13), (2450, .27))]; save("gr_guincho", x)
    d = 1.2; t = tt(d); save("gr_canhao", 1.2 * np.sin(6.283 * np.cumsum(130 * np.exp(-t * 7) + 34) / SR) * np.exp(-t * 5) + .9 * ruido(d, 60, 2600) * np.exp(-t * 11))
    d = .6; t = tt(d); save("gr_rasga", ruido(d, 1200, 7000) * (.5 + .5 * np.sign(np.sin(6.283 * (34 + 50 * t) * t))) * np.minimum(1, t * 30) * np.minimum(1, (d - t) * 6))

if __name__ == "__main__":
    for g in (balde, pincel, aquarela, quadros, tubo, jato, queijo, cauda, fio, patins, bueiro, ratoeira, rato, moto, caixa, bala, chinelo, barril, gancho, corda, polvo, tentaculo, tabua, tubarao, sons): g()
    print("ok")
