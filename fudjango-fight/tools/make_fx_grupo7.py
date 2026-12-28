"""Peças dos poderes do Touro, do Carneiro e do Porco Aranha (28/12/2026). Rodar da pasta fudjango-fight: python3 tools/make_fx_grupo7.py"""
import math, os, sys
import numpy as np, cairocffi as cairo
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_fx_sanka import OUT, INK, SR, surf, lin, rad, rr, pinta, elip, save, tt, poe
from make_fx_milly import ruido
from make_fx_grupo1 import P, risco, MAD, FERRO
from make_fx_grupo2 import curva, fim
from make_fx_grupo3 import OURO, PRETO, autofalante
from make_fx_grupo5 import grosso, VERM, VERDE, NEVE
RG = ((.90, .16, .16), (1, .82, .14), (.16, .62, .26)); FENO = [(0, 1, .90, .50), (.6, .94, .74, .28), (1, .66, .44, .12)]
def paz(c, x, y, r, cor, w):
    elip(c, x, y, r, r); c.set_source_rgba(*cor); c.set_line_width(w); c.stroke(); c.move_to(x, y - r); c.line_to(x, y + r); c.move_to(x, y); c.line_to(x - r * .7, y + r * .7); c.move_to(x, y); c.line_to(x + r * .7, y + r * .7); c.stroke()
# ---------------- Touro
def ferradura():
    W = 440; s, c = surf(W, W)
    def f(w, k): c.new_path(); c.move_to(96, 392); c.curve_to(10, 250, 50, 60, 220, 60); c.curve_to(390, 60, 430, 250, 344, 392); c.set_line_width(w); c.set_line_cap(1); c.set_source_rgba(*k); c.stroke()
    f(96, INK + (1,)); f(68, (.70, .74, .84, 1)); f(18, (.95, .97, 1, .9))
    for x, y in ((70, 300), (72, 190), (130, 96), (310, 96), (368, 190), (370, 300)): elip(c, x, y, 13, 13); pinta(c, INK + (1,), 1)
    fim(s, "to_ferradura")
def porteira():
    W, H = 460, 860; s, c = surf(W, H); rr(c, 196, 14, 60, 300, 20); pinta(c, lin(196, 0, 256, 0, MAD), 13)
    for x in (40, 200, 360): rr(c, x, 300, 60, 540, 10); pinta(c, lin(x, 0, x + 60, 0, MAD), 13)
    for y in (350, 520, 690): rr(c, 18, y, 424, 62, 10); pinta(c, lin(0, y, 0, y + 62, MAD), 13)
    grosso(c, [(56, 800), (400, 340)], 40, lin(0, 340, 0, 800, MAD), 12); [(elip(c, x, y, 9, 9), pinta(c, (.8, .84, .92, 1), 5)) for x in (70, 230, 390) for y in (381, 551, 721)]; fim(s, "to_porteira")
def roda(c, x, y, r):
    elip(c, x, y, r, r); pinta(c, lin(x - r, y - r, x + r, y + r, MAD), 17); elip(c, x, y, r * .74, r * .74); pinta(c, (.28, .16, .08, 1), 10)
    for a in np.arange(0, 3.1, .628): c.move_to(x - r * .76 * math.cos(a), y - r * .76 * math.sin(a)); c.line_to(x + r * .76 * math.cos(a), y + r * .76 * math.sin(a)); c.set_source_rgba(.86, .58, .28, 1); c.set_line_width(r * .13); c.stroke()
    elip(c, x, y, r * .2, r * .2); pinta(c, lin(x - r * .2, 0, x + r * .2, 0, OURO), 9)
def carro():
    W, H = 960, 560; s, c = surf(W, H); grosso(c, [(560, 330), (930, 300)], 34, lin(0, 290, 0, 340, MAD), 12); rr(c, 60, 300, 640, 74, 14); pinta(c, lin(0, 300, 0, 374, MAD), 16)
    for x in range(90, 690, 98): rr(c, x, 150, 34, 160, 10); pinta(c, lin(x, 0, x + 34, 0, MAD), 11)
    for y in (160, 226): rr(c, 66, y, 628, 36, 10); pinta(c, lin(0, y, 0, y + 36, MAD), 12)
    curva(c, [(90, 160), (180, 70), (330, 40), (480, 60), (620, 100), (680, 170), (400, 190)]); pinta(c, lin(0, 40, 0, 190, FENO), 15); r = np.random.default_rng(6)
    for _ in range(26): x, y = 130 + 500 * r.random(), 80 + 90 * r.random(); c.move_to(x, y); c.line_to(x + 34, y - 14); c.set_source_rgba(.62, .42, .1, .8); c.set_line_width(6); c.stroke()
    roda(c, 330, 400, 146); fim(s, "to_carro")
def bigorna():
    W, H = 700, 480; s, c = surf(W, H); P(c, [(20, 90), (180, 60), (660, 60), (660, 190), (470, 230), (430, 320), (540, 380), (560, 460), (170, 460), (190, 380), (300, 320), (260, 230), (120, 200)], lin(0, 60, 0, 460, [(0, .66, .70, .80), (.4, .40, .43, .52), (1, .16, .17, .23)]), 19); c.move_to(200, 88); c.line_to(630, 88); c.set_source_rgba(1, 1, 1, .75); c.set_line_width(15); c.stroke(); fim(s, "to_bigorna")
def laco():
    W, H = 420, 340; s, c = surf(W, H)
    for w, k in ((52, INK + (1,)), (30, (.88, .66, .36, 1))): elip(c, 220, 170, 166, 116); c.set_line_width(w); c.set_source_rgba(*k); c.stroke()
    for a in np.arange(0, 6.28, .3): x, y = 220 + 166 * math.cos(a), 170 + 116 * math.sin(a); c.move_to(x - 9, y - 12); c.line_to(x + 9, y + 12); c.set_source_rgba(.46, .28, .1, .9); c.set_line_width(6); c.stroke()
    rr(c, 14, 140, 74, 60, 16); pinta(c, (.62, .38, .16, 1), 13); fim(s, "to_laco")
def mecanico():
    W, H = 900, 640; s, c = surf(W, H); P(c, [(300, 640), (600, 640), (560, 470), (340, 470)], lin(300, 0, 600, 0, FERRO), 17); rr(c, 410, 340, 80, 160, 12); pinta(c, lin(410, 0, 490, 0, FERRO), 14)
    curva(c, [(120, 220), (230, 150), (420, 200), (590, 150), (700, 180), (730, 300), (640, 390), (400, 400), (190, 390), (110, 310)]); pinta(c, lin(0, 150, 0, 400, [(0, .74, .46, .26), (1, .32, .16, .08)]), 19); curva(c, [(320, 180), (420, 200), (540, 170), (560, 290), (440, 330), (310, 290)]); pinta(c, lin(0, 170, 0, 330, VERM), 14)
    curva(c, [(680, 130), (800, 130), (880, 230), (850, 330), (750, 320), (680, 250)]); pinta(c, lin(0, 130, 0, 330, [(0, .74, .46, .26), (1, .36, .18, .09)]), 17); curva(c, [(810, 230), (886, 240), (880, 320), (810, 320)]); pinta(c, (.92, .72, .56, 1), 12); [(elip(c, x, 280, 8, 11), pinta(c, INK + (1,), 1)) for x in (836, 862)]; P(c, [(746, 206), (796, 218), (752, 236)], (1, .9, .3, 1), 8)
    for sg in (0, 1): curva(c, [(690 + 70 * sg, 140), (690 + 70 * sg, 60), (650 + 160 * sg, 14), (730 + 70 * sg, 60), (740 + 40 * sg, 134)]); pinta(c, (1, .96, .84, 1), 12)
    risco(c, [(120, 260), (50, 330), (60, 430)], 30, INK + (1,)); risco(c, [(120, 260), (50, 330), (60, 420)], 14, (.56, .32, .16, 1)); fim(s, "to_mecanico")
def trator():
    W, H = 1100, 780; s, c = surf(W, H); rr(c, 760, 90, 40, 230, 10); pinta(c, (.2, .2, .26, 1), 13); P(c, [(330, 60), (620, 60), (650, 340), (300, 340)], (.62, .88, 1, .55), 17); rr(c, 290, 30, 370, 46, 14); pinta(c, lin(0, 30, 0, 76, VERM), 15)
    P(c, [(240, 320), (640, 320), (660, 290), (960, 300), (1000, 380), (990, 540), (260, 560)], lin(0, 290, 0, 560, VERM), 19)
    for y in (360, 404, 448): c.move_to(790, y); c.line_to(930, y); c.set_source_rgba(.3, .02, .04, .9); c.set_line_width(15); c.stroke()
    elip(c, 975, 350, 28, 32); pinta(c, (1, 1, .7, 1), 11)
    for x, y, r in ((300, 540, 210), (880, 620, 130)):
        for a in np.arange(0, 6.28, .42): c.save(); c.translate(x + r * math.cos(a), y + r * math.sin(a)); c.rotate(a); rr(c, -22, -22, 44, 44, 8); pinta(c, (.14, .14, .18, 1), 10); c.restore()
        elip(c, x, y, r, r); pinta(c, (.16, .16, .20, 1), 17); elip(c, x, y, r * .56, r * .56); pinta(c, (1, .84, .24, 1), 14); elip(c, x, y, r * .18, r * .18); pinta(c, INK + (1,), 2)
    fim(s, "to_trator")
    W = 420; s, c = surf(W, W); elip(c, 210, 210, 192, 192); pinta(c, rad(210, 210, 192, FENO, 150, 140), 17)
    for r in (150, 108, 66, 28): c.new_path(); c.arc(210, 210, r, r * .03, r * .03 + 5.2); c.set_source_rgba(.60, .40, .10, .9); c.set_line_width(12); c.set_line_cap(1); c.stroke()
    fim(s, "to_feno")
# ---------------- Carneiro
def novelo():
    W = 440; s, c = surf(W, W); elip(c, 220, 220, 196, 196); pinta(c, rad(220, 220, 196, [(0, 1, .92, .40), (1, .96, .70, .10)], 160, 150), 17); c.save(); elip(c, 220, 220, 188, 188); c.clip()
    for k, (a, cor) in enumerate(((.5, RG[0]), (2.1, RG[2]), (1.3, RG[1]), (2.7, RG[0]))):
        c.save(); c.translate(220, 220); c.rotate(a)
        for d in range(-2, 3): c.new_path(); c.save(); c.translate(0, d * 26 + 40 * (k - 1.5)); c.scale(1, .34); c.arc(0, 0, 200, 0, 3.14); c.restore(); c.set_source_rgba(*cor, 1); c.set_line_width(13); c.stroke()
        c.restore()
    c.restore(); elip(c, 220, 220, 196, 196); c.set_source_rgba(*INK); c.set_line_width(17); c.stroke(); fim(s, "cr_novelo")
def cajado():
    W, H = 320, 860; s, c = surf(W, H)
    def f(w, k): c.new_path(); c.move_to(120, 30); c.line_to(120, 620); c.curve_to(120, 860, 300, 850, 288, 700); c.curve_to(280, 640, 226, 650, 224, 690); c.set_line_width(w); c.set_line_cap(1); c.set_source_rgba(*k); c.stroke()
    f(66, INK + (1,)); f(42, (.72, .46, .22, 1)); f(10, (.95, .74, .44, .9))
    for k in range(6): c.move_to(100, 240 + 44 * k); c.line_to(140, 262 + 44 * k); c.set_source_rgba(*RG[k % 3], 1); c.set_line_width(26); c.stroke()
    fim(s, "cr_cajado")
def nuvem(nome="cr_nuvem"):
    W, H = 760, 340; s, c = surf(W, H); B = ((130, 210, 100), (270, 140, 120), (430, 130, 116), (580, 180, 110), (660, 230, 80), (380, 220, 120), (240, 240, 90), (520, 246, 86))
    for x, y, r in B: elip(c, x, y, r * .9 + 14, r * .78 + 14); c.set_source_rgba(*INK); c.fill()
    for x, y, r in B: elip(c, x, y, r * .9, r * .78); c.set_source(rad(x, y, r, NEVE, x - r * .3, y - r * .4)); c.fill()
    for x, y, r in B[:6]: c.new_path(); c.arc(x, y, r * .5, 3.5, 5.2); c.set_source_rgba(.60, .72, .92, .8); c.set_line_width(11); c.set_line_cap(1); c.stroke()
    fim(s, nome)
def cogumelo():
    W, H = 560, 700; s, c = surf(W, H); curva(c, [(200, 320), (360, 320), (380, 520), (420, 690), (140, 690), (180, 520)]); pinta(c, lin(150, 0, 410, 0, [(0, 1, .98, .90), (1, .82, .72, .56)]), 16)
    c.new_path(); c.move_to(20, 350); c.curve_to(30, 60, 530, 60, 540, 350); c.curve_to(420, 420, 140, 420, 20, 350); c.close_path(); pinta(c, lin(20, 0, 540, 0, [(0, .24, .74, .34), (.5, 1, .84, .2), (1, .92, .22, .2)]), 18)
    for x, y, r in ((130, 260, 34), (270, 170, 42), (420, 240, 36), (330, 320, 26), (210, 330, 20)): elip(c, x, y, r, r * .8); pinta(c, (1, 1, .95, 1), 9)
    for x in (236, 324): elip(c, x, 480, 14, 20); pinta(c, INK + (1,), 1)
    c.new_path(); c.arc(280, 520, 34, .2, 2.94); c.set_source_rgba(*INK); c.set_line_width(11); c.stroke(); fim(s, "cr_cogumelo")
def simbolo():
    W = 520; s, c = surf(W, W); paz(c, 260, 260, 210, INK + (1,), 92); c.save(); paz(c, 260, 260, 210, (1, .84, .2, 1), 62); c.restore()
    for k, a0 in enumerate((-2.6, -.5, 1.57)): c.new_path(); c.arc(260, 260, 210, a0, a0 + 1.1); c.set_source_rgba(*RG[(0, 2, 0)[k]], 1); c.set_line_width(62); c.stroke()
    fim(s, "cr_paz")
def ovelha():
    W, H = 640, 480; s, c = surf(W, H)
    for x in (190, 260, 400, 460): grosso(c, [(x, 340), (x - 10, 450)], 34, lin(0, 340, 0, 450, PRETO), 10)
    B = ((180, 220, 100), (300, 160, 110), (420, 190, 100), (240, 290, 96), (380, 290, 100), (300, 240, 110))
    for x, y, r in B: elip(c, x, y, r + 14, r * .86 + 14); c.set_source_rgba(*INK); c.fill()
    for x, y, r in B: elip(c, x, y, r, r * .86); c.set_source(rad(x, y, r, NEVE, x - 30, y - 34)); c.fill()
    curva(c, [(460, 120), (560, 110), (620, 190), (600, 270), (510, 290), (450, 220)]); pinta(c, (.22, .20, .26, 1), 13); curva(c, [(440, 90), (470, 30), (540, 30), (580, 90), (560, 124), (460, 124)]); pinta(c, RG[2] + (1,), 12); c.move_to(450, 100); c.line_to(574, 100); c.set_source_rgba(*RG[1], 1); c.set_line_width(20); c.stroke()
    elip(c, 550, 182, 20, 24); pinta(c, (1, 1, 1, 1), 7); elip(c, 556, 186, 8, 11); pinta(c, INK + (1,), 1); curva(c, [(440, 160), (400, 190), (420, 230), (460, 200)]); pinta(c, (.22, .2, .26, 1), 10); fim(s, "cr_ovelha")
def van():
    W, H = 1100, 660; s, c = surf(W, H); c.new_path(); c.move_to(40, 540); c.line_to(40, 170); c.curve_to(46, 70, 90, 50, 170, 50); c.line_to(800, 50); c.curve_to(930, 60, 1020, 200, 1050, 340); c.line_to(1056, 540); c.close_path(); pinta(c, lin(0, 50, 0, 540, [(0, 1, .96, .84), (.45, 1, .92, .74), (.46, .22, .68, .34), (.62, .22, .68, .34), (.63, 1, .82, .18), (.78, 1, .82, .18), (.79, .90, .20, .18), (1, .72, .1, .1)]), 20)
    for x in (110, 300, 490): rr(c, x, 110, 160, 130, 20); pinta(c, (.56, .86, 1, 1), 14)
    P(c, [(700, 110), (810, 110), (930, 240), (700, 240)], (.56, .86, 1, 1), 14); c.move_to(676, 60); c.line_to(676, 530); c.set_source_rgba(*INK); c.set_line_width(9); c.stroke(); paz(c, 390, 400, 84, INK + (1,), 34); paz(c, 390, 400, 84, (1, 1, .95, 1), 17); elip(c, 1010, 400, 34, 38); pinta(c, (1, 1, .75, 1), 12); rr(c, 180, 14, 400, 40, 12); pinta(c, lin(0, 14, 0, 54, MAD), 12)
    for x, y, k in ((210, 420, RG[0]), (580, 380, RG[1]), (850, 420, RG[1])):
        for a in np.arange(0, 6.2, 1.047): elip(c, x + 30 * math.cos(a), y + 30 * math.sin(a), 19, 19); pinta(c, (1, .7, .85, 1), 7)
        elip(c, x, y, 17, 17); pinta(c, k + (1,), 6)
    for x in (240, 850): elip(c, x, 550, 96, 96); pinta(c, (.14, .14, .18, 1), 16); elip(c, x, 550, 48, 48); pinta(c, (.88, .9, .96, 1), 11); elip(c, x, 550, 14, 14); pinta(c, INK + (1,), 1)
    fim(s, "cr_van")
# ---------------- Porco Aranha
def palheta():
    W, H = 340, 380; s, c = surf(W, H); c.new_path(); c.move_to(30, 90); c.curve_to(60, 0, 280, 0, 310, 90); c.curve_to(330, 180, 240, 300, 170, 362); c.curve_to(100, 300, 10, 180, 30, 90); c.close_path(); pinta(c, lin(30, 20, 310, 360, VERM), 17); P(c, [(170, 70), (130, 170), (176, 166), (150, 270), (226, 140), (178, 146), (206, 74)], (1, .9, .3, 1), 10); fim(s, "pq_palheta")
def guitarra():
    W, H = 460, 960; s, c = surf(W, H); P(c, [(190, 14), (290, 14), (276, 140), (204, 140)], lin(190, 0, 290, 0, PRETO), 13); [(elip(c, x, y, 13, 13), pinta(c, (.88, .9, .97, 1), 6)) for x in (180, 300) for y in (38, 76, 114)]; rr(c, 212, 130, 56, 500, 8); pinta(c, lin(212, 0, 268, 0, MAD), 12)
    for y in range(170, 600, 46): c.move_to(214, y); c.line_to(266, y); c.set_source_rgba(.9, .92, .98, 1); c.set_line_width(7); c.stroke()
    P(c, [(200, 600), (60, 480), (90, 680), (20, 860), (150, 820), (240, 940), (330, 820), (440, 870), (380, 690), (420, 500), (280, 600)], lin(20, 0, 440, 0, VERM), 19); P(c, [(170, 700), (310, 700), (330, 800), (150, 800)], (.14, .13, .18, 1), 12)
    for y in (726, 772): rr(c, 184, y - 12, 112, 26, 8); pinta(c, (.92, .94, 1, 1), 8)
    for x in (228, 240, 252): c.move_to(x, 140); c.line_to(x, 800); c.set_source_rgba(.95, .96, 1, .9); c.set_line_width(3); c.stroke()
    fim(s, "pq_guitarra")
def amp():
    from make_fx_kelvin2 import lingua
    W, H = 860, 520; s, c = surf(W, H)
    for y, h in ((210, 170), (300, 200), (260, 120)): c.save(); c.translate(190, y); c.rotate(-math.pi / 2); lingua(c, 0, 0, 110, h, 10, lin(0, -h, 0, 0, [(0, .95, .3, .06), (.5, 1, .66, .14), (1, 1, 1, .7)])); c.restore()
    rr(c, 190, 60, 560, 380, 28); pinta(c, lin(190, 0, 750, 0, PRETO), 19); rr(c, 214, 84, 512, 70, 12); pinta(c, lin(0, 84, 0, 154, OURO), 11); [(elip(c, x, 118, 19, 19), pinta(c, (.16, .15, .2, 1), 7)) for x in range(260, 700, 62)]; autofalante(c, 350, 292, 118, (1, .3, .25)); autofalante(c, 600, 292, 118, (1, .3, .25))
    for x in (290, 650): elip(c, x, 462, 44, 44); pinta(c, (.16, .15, .2, 1), 12); elip(c, x, 462, 15, 15); pinta(c, (.85, .88, .95, 1), 7)
    fim(s, "pq_amp")
def prato():
    W, H = 640, 800; s, c = surf(W, H); grosso(c, [(320, 130), (320, 780)], 28, lin(300, 0, 340, 0, FERRO), 12); [grosso(c, [(320, 660), (x, 784)], 22, lin(0, 660, 0, 784, FERRO), 10) for x in (190, 450)]
    for y in (180, 120): elip(c, 320, y, 296, 58); pinta(c, lin(20, 0, 620, 0, OURO), 16); elip(c, 320, y - 10, 190, 34); c.set_source_rgba(1, 1, .8, .7); c.set_line_width(7); c.stroke()
    elip(c, 320, 92, 64, 34); pinta(c, lin(256, 0, 384, 0, OURO), 12); elip(c, 320, 60, 15, 15); pinta(c, (.2, .19, .25, 1), 8); fim(s, "pq_prato")
def teia(nome, W, n, voltas, lw):
    s, c = surf(W, W); m = W / 2; R = m - 16
    for w, k in ((lw * 2.3, INK + (1,)), (lw, (.97, .98, 1, 1))):
        for i in range(n): a = i * 6.2832 / n; c.move_to(m, m); c.line_to(m + R * math.cos(a), m + R * math.sin(a))
        for v in range(1, voltas + 1):
            r = R * v / voltas * .97
            for i in range(n): a, b = i * 6.2832 / n, (i + 1) * 6.2832 / n; h = (a + b) / 2; c.move_to(m + r * math.cos(a), m + r * math.sin(a)); q = r * .80; c.curve_to(m + q * math.cos(h - .1), m + q * math.sin(h - .1), m + q * math.cos(h + .1), m + q * math.sin(h + .1), m + r * math.cos(b), m + r * math.sin(b))
        c.set_line_cap(1); c.set_source_rgba(*k); c.set_line_width(w); c.stroke()
    fim(s, nome)
def fio():
    W, H = 640, 60; s, c = surf(W, H)
    for w, k in ((26, INK + (1,)), (13, (.97, .98, 1, 1))): risco(c, [(x, 30 + 5 * math.sin(x * .07)) for x in range(0, 645, 8)], w, k)
    fim(s, "pq_fio")
def aranha():
    W, H = 1000, 760; s, c = surf(W, H)
    for sg in (-1, 1):
        for (a, b), (d, e), (f, g) in (((90, -40), (250, -230), (430, -90)), ((100, 0), (300, -120), (480, 70)), ((100, 40), (290, 0), (450, 230)), ((80, 80), (220, 110), (340, 330))): grosso(c, [(500 + sg * a, 400 + b), (500 + sg * d, 400 + e), (500 + sg * f, 400 + g)], 34, lin(0, 150, 0, 740, [(0, .52, .36, .66), (1, .22, .12, .32)]), 12)
    elip(c, 500, 250, 190, 180); pinta(c, rad(500, 250, 190, [(0, .60, .42, .74), (1, .24, .13, .34)], 440, 180), 19); P(c, [(500, 130), (440, 250), (505, 244), (470, 350), (570, 220), (510, 226), (550, 136)], (1, .32, .3, 1), 12)
    elip(c, 500, 450, 140, 126); pinta(c, rad(500, 450, 140, [(0, .66, .48, .80), (1, .28, .16, .40)], 460, 400), 17); P(c, [(366, 380), (634, 380), (640, 430), (360, 430)], lin(0, 380, 0, 430, VERM), 13); P(c, [(636, 396), (730, 370), (700, 420), (740, 460), (640, 424)], (.92, .16, .2, 1), 11)
    for x, r in ((436, 30), (564, 30), (394, 16), (606, 16)): elip(c, x, 470, r, r * 1.1); pinta(c, (1, .95, .5, 1), 10); elip(c, x, 476, r * .4, r * .55); pinta(c, INK + (1,), 1)
    for x in (464, 536): P(c, [(x - 17, 540), (x + 17, 540), (x, 610)], (1, 1, .95, 1), 10)
    fim(s, "pq_aranha")
def bateria():
    W, H = 1300, 900; s, c = surf(W, H)
    for x, y in ((190, 220), (1110, 220)): grosso(c, [(x, y), (x + (60 if x < 600 else -60), 860)], 20, lin(x - 20, 0, x + 60, 0, FERRO), 10); elip(c, x, y, 176, 36); pinta(c, lin(x - 176, 0, x + 176, 0, OURO), 14)
    for x, y, w in ((450, 300, 240), (850, 300, 240), (190, 560, 300), (1110, 560, 300)): rr(c, x - w / 2, y, w, 190 if w < 260 else 280, 18); pinta(c, lin(x - w / 2, 0, x + w / 2, 0, VERM), 16); elip(c, x, y, w / 2, 40); pinta(c, (1, 1, .96, 1), 13)
    elip(c, 650, 620, 266, 266); pinta(c, lin(384, 0, 916, 0, OURO), 19); elip(c, 650, 620, 228, 228); pinta(c, rad(650, 620, 228, [(0, 1, 1, .97), (1, .84, .82, .80)]), 12)
    # focinho de porco no bumbo
    elip(c, 650, 640, 118, 88); pinta(c, (1, .64, .66, 1), 14); [(elip(c, x, 640, 20, 32), pinta(c, (.5, .14, .2, 1), 8)) for x in (612, 688)]; [(elip(c, x, 520, 18, 23), pinta(c, INK + (1,), 1)) for x in (580, 720)]; fim(s, "pq_bateria")
    W, H = 160, 860; s, c = surf(W, H); rr(c, 62, 90, 36, 756, 16); pinta(c, lin(62, 0, 98, 0, MAD), 12); elip(c, 80, 74, 42, 58); pinta(c, lin(38, 0, 122, 0, MAD), 13); fim(s, "pq_baqueta")
def sons():
    d = 1.1; t = tt(d); x = np.tanh(3.2 * sum(np.sin(6.283 * f * t) for f in (110, 165, 220, 277))) * np.exp(-t * 2.6) + .2 * ruido(d, 800, 4000) * np.exp(-t * 14); save("g7_guitarra", x)
    d = .9; t = tt(d); f = 260 + 60 * np.sin(6.283 * 11 * t); save("g7_ovelha", (np.sin(6.283 * np.cumsum(f) / SR) + .6 * np.sin(12.566 * np.cumsum(f) / SR) + .4 * np.sin(18.85 * np.cumsum(f) / SR)) * np.minimum(1, t * 14) * np.minimum(1, (d - t) * 5))
    d = 1.3; t = tt(d); f = 118 + 40 * np.sin(math.pi * t / d); save("g7_mugido", (np.sin(6.283 * np.cumsum(f) / SR) + .7 * np.sin(12.566 * np.cumsum(f) / SR) + .5 * np.sin(18.85 * np.cumsum(f) / SR) + .2 * ruido(d, 100, 900)) * np.minimum(1, t * 8) * np.minimum(1, (d - t) * 3))
    d = 1.4; t = tt(d); save("g7_prato", ruido(d, 3500, 14000) * np.exp(-t * 3.4) + .3 * np.sin(6.283 * 3170 * t) * np.exp(-t * 5))
if __name__ == "__main__":
    for g in (ferradura, porteira, carro, bigorna, laco, mecanico, trator, novelo, cajado, nuvem, cogumelo, simbolo, ovelha, van, palheta, guitarra, amp, prato, fio, aranha, bateria, sons): g()
    teia("pq_teia", 460, 9, 4, 11); teia("pq_teiona", 1000, 12, 6, 12); print("ok")
