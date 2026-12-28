"""Artes dos poderes novos de 21 lutadores (27/12/2026; lista em tools/poderes_todos.py).
Rodar da pasta fudjango-fight: python3 tools/make_fx_todos.py (precisa de cairocffi e numpy).
Projéteis desenhados virados para a direita. Só usa sons que o jogo já tem."""
import math, sys, os
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_fx_sanka import OUT, INK, surf, lin, rad, rr, pinta, elip
rng = np.random.default_rng(27)
PI = math.pi


def poli(c, pts):
    c.new_path(); c.move_to(*pts[0])
    for p in pts[1:]: c.line_to(*p)
    c.close_path()


def brilho(c, x, y, r, a=.8):
    c.set_source(rad(x, y, r, [(0, 1, 1, 1, a), (1, 1, 1, 1, 0)])); c.new_path(); c.arc(x, y, r, 0, 2 * PI); c.fill()


def rastro(c, W, H, cor):
    c.set_source(lin(0, 0, W * .6, 0, [(0,) + cor + (0,), (1,) + cor + (.55,)])); c.new_path()
    c.move_to(0, H * .38); c.line_to(W * .62, H * .5); c.line_to(0, H * .62); c.close_path(); c.fill()


def salva(s, nome):
    s.write_to_png(OUT + nome + ".png")


# ------------------------------------------------------------------ projéteis
def ze_p():
    W, H = 520, 180; s, c = surf(W, H); rastro(c, W, H, (1, .7, .3))
    rr(c, 150, 62, 300, 56, 10); pinta(c, lin(0, 62, 0, 118, [(0, .92, .93, .97), (.5, .62, .64, .72), (1, .35, .36, .42)]), 9)
    poli(c, [(440, 64), (510, 90), (440, 116)]); pinta(c, lin(0, 64, 0, 116, [(0, .9, .9, .95), (1, .4, .4, .48)]), 9)
    rr(c, 118, 26, 46, 128, 12); pinta(c, lin(118, 0, 164, 0, [(0, .55, .56, .62), (.5, .95, .95, 1), (1, .45, .46, .52)]), 9)
    salva(s, "pd_ze_p")


def barolo_p():
    W, H = 360, 300; s, c = surf(W, H)
    elip(c, 180, 150, 120, 112); pinta(c, rad(150, 120, 150, [(0, .72, .38, .22), (.7, .5, .22, .12), (1, .32, .12, .06)]), 11)
    for k in range(14):
        a, r = rng.uniform(0, 2 * PI), rng.uniform(10, 90); x, y = 180 + r * math.cos(a), 150 + r * .9 * math.sin(a)
        elip(c, x, y, 9, 6); c.set_source_rgba(.28, .1, .05, .55); c.fill()
    c.set_source_rgba(.85, .12, .06, .92); c.new_path(); c.move_to(80, 95)
    c.curve_to(120, 40, 250, 40, 285, 92); c.curve_to(260, 125, 230, 100, 205, 128); c.curve_to(170, 105, 140, 135, 110, 112); c.close_path(); c.fill()
    for x, y in ((140, 70), (215, 64), (250, 84)): elip(c, x, y, 7, 5); c.set_source_rgba(.25, .6, .2, 1); c.fill()
    brilho(c, 140, 105, 30, .5); salva(s, "pd_barolo_p")


def jaguar_p():
    W, H = 460, 240; s, c = surf(W, H); rastro(c, W, H, (1, .9, .4))
    c.new_path(); c.move_to(40, 120); c.curve_to(150, 10, 330, 20, 440, 120); c.curve_to(330, 220, 150, 230, 40, 120); c.close_path()
    pinta(c, lin(0, 40, 0, 200, [(0, 1, .9, .45), (.5, .9, .7, .15), (1, .55, .38, .05)]), 10)
    c.set_source_rgba(*INK); c.set_line_width(7); c.new_path(); c.move_to(60, 120); c.line_to(420, 120); c.stroke()
    for k in range(5):
        x = 120 + k * 60
        for sg in (-1, 1): c.new_path(); c.move_to(x, 120); c.line_to(x + 40, 120 + sg * 50); c.set_line_width(4); c.stroke()
    c.new_path(); c.move_to(440, 120); c.line_to(452, 112); c.line_to(446, 128); c.close_path(); c.set_source_rgba(1, 1, .9, 1); c.fill()
    salva(s, "pd_jaguar_p")


def pantera_p():
    W, H = 320, 320; s, c = surf(W, H)
    for w, cor in ((54, INK + (1,)), (38, None), (10, (1, 1, .85, .9))):
        c.new_path(); c.arc(160, 160, 112, 0, 2 * PI); c.set_line_width(w)
        if cor: c.set_source_rgba(*cor)
        else: c.set_source(lin(40, 40, 280, 280, [(0, 1, .92, .5), (.5, .85, .6, .12), (1, 1, .85, .35)]))
        c.stroke()
    brilho(c, 95, 85, 34); salva(s, "pd_pantera_p")


def fabio_p():
    W, H = 460, 240; s, c = surf(W, H); rastro(c, W, H, (.6, .95, 1))
    c.new_path(); c.move_to(440, 120); c.curve_to(380, 60, 250, 40, 200, 120); c.curve_to(250, 200, 380, 180, 440, 120); c.close_path()
    c.new_path(); c.move_to(450, 120); c.curve_to(340, 45, 200, 40, 160, 120); c.curve_to(200, 200, 340, 195, 450, 120); c.close_path()
    pinta(c, rad(250, 100, 180, [(0, .85, 1, 1), (.6, .25, .7, 1), (1, .05, .35, .8)]), 10)
    brilho(c, 230, 95, 34, .9); salva(s, "pd_fabio_p")


def nikoloco_p():
    W, H = 300, 300; s, c = surf(W, H); n = 21
    pts = [(150 + (118 if k % 2 == 0 else 100) * math.cos(2 * PI * k / (2 * n)), 150 + (118 if k % 2 == 0 else 100) * math.sin(2 * PI * k / (2 * n))) for k in range(2 * n)]
    poli(c, pts); pinta(c, lin(0, 30, 0, 270, [(0, .55, .95, .45), (.5, .2, .65, .2), (1, .08, .35, .1)]), 10)
    elip(c, 150, 150, 78, 78); pinta(c, rad(140, 135, 90, [(0, .95, .95, .9), (1, .6, .6, .55)]), 6)
    c.set_source_rgba(.15, .45, .15, 1); c.set_line_width(14); c.new_path(); c.arc(150, 150, 46, PI * .15, PI * 1.85); c.stroke()
    salva(s, "pd_nikoloco_p")


def evilasio_p():
    W, H = 300, 380; s, c = surf(W, H)
    poli(c, [(50, 60), (250, 60), (215, 350), (85, 350)]); pinta(c, lin(50, 0, 250, 0, [(0, .55, .85, 1, .55), (.5, .9, 1, 1, .35), (1, .4, .7, .95, .55)]), 10)
    c.save(); poli(c, [(60, 140), (240, 140), (215, 345), (85, 345)]); c.clip()
    c.set_source(lin(0, 140, 0, 350, [(0, 1, .82, .2, .95), (1, .85, .45, .05, .95)])); c.paint()
    for k in range(9): elip(c, 90 + rng.uniform(0, 120), 170 + rng.uniform(0, 160), 7, 7); c.set_source_rgba(1, 1, .9, .7); c.fill()
    c.restore(); poli(c, [(60, 140), (240, 140), (215, 345), (85, 345)]); c.set_source_rgba(*INK); c.set_line_width(8); c.stroke()
    elip(c, 150, 118, 106, 34); pinta(c, (1, .98, .93, 1), 8)
    salva(s, "pd_evilasio_p")


# ------------------------------------------------------------------ objetos que vão e voltam
def ze_v():
    W, H = 620, 260; s, c = surf(W, H)
    c.new_path(); c.move_to(170, 70); c.line_to(600, 120); c.line_to(600, 160)
    dentes = 22
    for k in range(dentes + 1):
        x = 600 - k * (430 / dentes); c.line_to(x, 170 + (16 if k % 2 == 0 else 0) - k * .4)
    c.line_to(170, 190); c.close_path(); pinta(c, lin(0, 70, 0, 190, [(0, .95, .96, 1), (.5, .7, .72, .8), (1, .45, .47, .55)]), 9)
    rr(c, 20, 50, 170, 160, 40); pinta(c, lin(20, 0, 190, 0, [(0, .9, .45, .15), (1, .6, .25, .08)]), 10)
    rr(c, 62, 96, 86, 68, 26); c.set_source_rgba(0, 0, 0, 0); c.set_operator(0); c.fill(); c.set_operator(2)
    rr(c, 62, 96, 86, 68, 26); c.set_source_rgba(*INK); c.set_line_width(9); c.stroke()
    salva(s, "pd_ze_v")


def gaston_v():
    W, H = 480, 230; s, c = surf(W, H)
    c.new_path(); c.move_to(40, 130); c.curve_to(40, 60, 160, 50, 260, 70); c.curve_to(380, 85, 450, 100, 450, 140)
    c.curve_to(450, 185, 330, 190, 240, 180); c.curve_to(130, 175, 40, 190, 40, 130); c.close_path()
    pinta(c, lin(0, 50, 0, 190, [(0, .3, .75, 1), (1, .1, .4, .75)]), 10)
    c.new_path(); c.move_to(60, 128); c.curve_to(70, 85, 170, 82, 255, 96); c.curve_to(360, 108, 420, 115, 425, 140); c.curve_to(410, 165, 300, 166, 240, 160)
    c.curve_to(140, 155, 66, 165, 60, 128); c.close_path(); c.set_source_rgba(.96, .92, .8, 1); c.fill()
    for w, cor in ((26, INK + (1,)), (14, (.95, .85, .2, 1))):
        c.new_path(); c.move_to(300, 102); c.curve_to(260, 140, 230, 150, 175, 104); c.set_line_width(w); c.set_source_rgba(*cor); c.stroke()
    salva(s, "gaston_v_tmp"); os.replace(OUT + "gaston_v_tmp.png", OUT + "pd_gaston_v.png")


def leo_v():
    W, H = 420, 420; s, c = surf(W, H)
    for k in range(9):
        a = 2 * PI * k / 9; x, y = 210 + 150 * math.cos(a), 210 + 150 * math.sin(a)
        c.save(); c.translate(x, y); c.rotate(a + PI / 2 + (PI / 2 if k % 2 else 0)); elip(c, 0, 0, 54, 30)
        c.set_source_rgba(*INK); c.set_line_width(26); c.stroke_preserve(); c.set_source(lin(-54, 0, 54, 0, [(0, .55, .58, .68), (.5, .96, .97, 1), (1, .45, .48, .58)])); c.set_line_width(13); c.stroke(); c.restore()
    salva(s, "pd_leo_v")


def barolo_v():
    W, H = 640, 200; s, c = surf(W, H)
    for x in (20, 520): rr(c, x, 74, 100, 52, 22); pinta(c, lin(0, 74, 0, 126, [(0, .75, .45, .22), (1, .45, .25, .1)]), 9)
    rr(c, 110, 40, 420, 120, 58); pinta(c, lin(0, 40, 0, 160, [(0, .98, .85, .6), (.5, .85, .66, .4), (1, .6, .42, .22)]), 10)
    for x in (200, 300, 400): c.new_path(); c.move_to(x, 52); c.curve_to(x + 12, 90, x - 12, 110, x, 148); c.set_source_rgba(.5, .33, .15, .45); c.set_line_width(5); c.stroke()
    c.set_source_rgba(1, .97, .9, .9)
    for k in range(10): elip(c, 150 + rng.uniform(0, 340), 60 + rng.uniform(0, 80), 5, 3); c.fill()
    salva(s, "pd_barolo_v")


def jaguar_v():
    W, H = 420, 420; s, c = surf(W, H)
    for k in range(3):
        for w, cor in ((40, INK + (1,)), (24, (1, .82, .25, 1)), (8, (1, 1, .85, 1))):
            c.new_path(); c.move_to(70 + k * 90, 380); c.curve_to(100 + k * 90, 250, 180 + k * 90, 120, 260 + k * 60, 40)
            c.set_line_width(w); c.set_source_rgba(*cor); c.stroke()
    salva(s, "pd_jaguar_v")


def pantera_v():
    W, H = 620, 300; s, c = surf(W, H)
    for w, cor in ((54, INK + (1,)), (38, (.92, .12, .2, 1)), (10, (1, .55, .6, .9))):
        c.new_path(); c.move_to(30, 150)
        for i in range(1, 61): x = 30 + i * 9.4; c.line_to(x, 150 + 85 * math.sin(i * .21) * (i / 60))
        c.set_line_width(w); c.set_source_rgba(*cor); c.stroke()
    for x, y in ((40, 150),): elip(c, x, y, 30, 30); pinta(c, (1, .82, .3, 1), 8)
    salva(s, "pd_pantera_v")


def fabio_v():
    W, H = 300, 900; s, c = surf(W, H)
    c.new_path(); c.move_to(150, 20); c.curve_to(290, 180, 290, 720, 150, 880); c.curve_to(10, 720, 10, 180, 150, 20); c.close_path()
    pinta(c, lin(0, 0, W, 0, [(0, .05, .5, .9), (.45, .4, .85, 1), (1, .05, .4, .75)]), 12)
    c.save(); c.new_path(); c.move_to(150, 20); c.curve_to(290, 180, 290, 720, 150, 880); c.curve_to(10, 720, 10, 180, 150, 20); c.clip()
    for y, cor in ((380, (1, .85, .2, 1)), (430, (1, 1, 1, 1)), (480, (1, .4, .2, 1))): c.rectangle(0, y, W, 28); c.set_source_rgba(*cor); c.fill()
    c.restore(); c.new_path(); c.move_to(150, 40); c.line_to(150, 860); c.set_source_rgba(1, 1, 1, .6); c.set_line_width(5); c.stroke()
    salva(s, "pd_fabio_v")


def mamacadela_v():
    W, H = 440, 300; s, c = surf(W, H)
    c.new_path(); c.move_to(60, 200); c.curve_to(60, 50, 330, 40, 330, 200); c.close_path(); pinta(c, lin(0, 40, 0, 200, [(0, .95, .45, 1), (1, .55, .12, .65)]), 11)
    c.new_path(); c.move_to(300, 190); c.curve_to(360, 180, 420, 200, 425, 225); c.curve_to(380, 240, 320, 232, 290, 222); c.close_path(); pinta(c, (.45, .1, .55, 1), 10)
    rr(c, 50, 190, 290, 36, 14); pinta(c, (.45, .1, .55, 1), 9)
    for dx, dy, r in ((0, 0, 26), (-30, -36, 12), (-8, -46, 12), (16, -44, 12), (34, -30, 11)): elip(c, 190 + dx, 140 + dy, r, r * 1.1); pinta(c, (1, .85, .35, 1), 5)
    salva(s, "pd_mamacadela_v")


def evilasio_v():
    W, H = 260, 820; s, c = surf(W, H)
    rr(c, 108, 200, 44, 600, 20); pinta(c, lin(108, 0, 152, 0, [(0, .65, .45, .1), (.5, 1, .9, .45), (1, .6, .4, .08)]), 9)
    elip(c, 130, 130, 95, 95); pinta(c, rad(110, 105, 110, [(0, .95, .7, 1), (.7, .55, .15, .8), (1, .3, .05, .5)]), 11)
    poli(c, [(60, 70), (85, 15), (110, 55), (130, 5), (150, 55), (175, 15), (200, 70)]); pinta(c, (1, .82, .25, 1), 8)
    brilho(c, 100, 100, 36); salva(s, "pd_evilasio_v")


def jacare_v():
    W, H = 460, 360; s, c = surf(W, H)
    for sg in (-1, 1):
        c.new_path(); c.move_to(40, 180); c.curve_to(120, 180 + sg * 150, 360, 180 + sg * 150, 440, 180 + sg * 40); c.line_to(420, 180 + sg * 10); c.curve_to(300, 180 + sg * 20, 150, 180 + sg * 10, 40, 180); c.close_path()
        pinta(c, lin(0, 180 + sg * 150, 0, 180, [(0, .25, .5, .15), (1, .55, .8, .3)]), 10)
        for k in range(8):
            x = 90 + k * 42; poli(c, [(x - 12, 180 + sg * 14), (x + 12, 180 + sg * 14), (x, 180 + sg * -14)]); pinta(c, (1, 1, .92, 1), 5)
    elip(c, 360, 100, 22, 18); pinta(c, (1, .9, .2, 1), 7); elip(c, 364, 100, 6, 12); c.set_source_rgba(*INK); c.fill()
    salva(s, "pd_jacare_v")


def macaco_v():
    W, H = 320, 320; s, c = surf(W, H)
    elip(c, 160, 160, 130, 124); pinta(c, rad(130, 120, 170, [(0, .7, .48, .26), (.7, .45, .28, .12), (1, .28, .16, .06)]), 11)
    for k in range(40):
        a = rng.uniform(0, 2 * PI); r = rng.uniform(40, 120); c.new_path(); c.move_to(160 + r * math.cos(a), 160 + r * math.sin(a)); c.rel_line_to(rng.uniform(-14, 14), rng.uniform(-14, 14))
        c.set_source_rgba(.2, .12, .05, .6); c.set_line_width(3); c.stroke()
    for x, y in ((130, 120), (190, 120), (160, 170)): elip(c, x, y, 13, 16); c.set_source_rgba(.15, .08, .03, 1); c.fill()
    salva(s, "pd_macaco_v")


def puma_v():
    W, H = 420, 420; s, c = surf(W, H)
    for sg in (1, -1):
        for k in range(3):
            for w, cor in ((34, INK + (1,)), (20, (1, .62, .2, 1)), (7, (1, 1, .85, 1))):
                o = (k - 1) * 46; c.new_path()
                if sg > 0: c.move_to(60 + o, 60 - o * .2); c.line_to(360 + o, 360 - o * .2)
                else: c.move_to(360 + o, 60 + o * .2); c.line_to(60 + o, 360 + o * .2)
                c.set_line_width(w); c.set_source_rgba(*cor); c.stroke()
    salva(s, "pd_puma_v")


def raposa_v():
    W, H = 640, 300; s, c = surf(W, H)
    c.new_path(); c.move_to(20, 170); c.curve_to(150, 40, 420, 30, 620, 120); c.curve_to(500, 200, 560, 260, 440, 270); c.curve_to(300, 280, 150, 240, 20, 170); c.close_path()
    pinta(c, lin(20, 0, 620, 0, [(0, .8, .3, .05), (.6, 1, .55, .15), (1, 1, .6, .2)]), 11)
    c.new_path(); c.move_to(460, 90); c.curve_to(540, 100, 600, 115, 620, 120); c.curve_to(560, 160, 560, 230, 450, 262); c.curve_to(500, 200, 480, 130, 460, 90); c.close_path()
    pinta(c, (1, .98, .94, 1), 8); salva(s, "pd_raposa_v")


def carneiro_v():
    W, H = 360, 360; s, c = surf(W, H)
    for w, cor in ((70, INK + (1,)), (54, (.9, .8, .6, 1))):
        c.new_path()
        for i in range(160): a = i * .07; r = 150 - i * .78; c.line_to(180 + r * math.cos(a), 180 + r * math.sin(a))
        c.set_line_width(w); c.set_source_rgba(*cor); c.stroke()
    for i in range(0, 160, 9):
        a = i * .07; r = 150 - i * .78; c.new_path(); c.arc(180 + r * math.cos(a), 180 + r * math.sin(a), 20, a, a + 1.2); c.set_source_rgba(.6, .5, .35, .8); c.set_line_width(4); c.stroke()
    salva(s, "pd_carneiro_v")


def touro_v():
    W, H = 640, 260; s, c = surf(W, H)
    for sg in (-1, 1):
        x0 = 320 + sg * 60; c.new_path(); c.move_to(x0, 200); c.curve_to(x0 + sg * 140, 210, x0 + sg * 240, 120, x0 + sg * 250, 20)
        c.curve_to(x0 + sg * 200, 100, x0 + sg * 120, 140, x0, 140); c.close_path(); pinta(c, lin(x0, 0, x0 + sg * 250, 0, [(0, .9, .85, .7), (1, .45, .35, .25)]), 10)
    rr(c, 230, 130, 180, 90, 40); pinta(c, lin(0, 130, 0, 220, [(0, .55, .3, .15), (1, .3, .15, .06)]), 10)
    salva(s, "pd_touro_v")


def jurema_v():
    W, H = 600, 380; s, c = surf(W, H); n = 11
    for k in range(n):
        a0 = PI + PI * k / n; a1 = PI + PI * (k + 1) / n
        c.new_path(); c.move_to(300, 350); c.arc(300, 350, 320, a0, a1); c.close_path()
        cor = (.92, .18, .18, 1) if k % 2 == 0 else (1, .82, .3, 1); pinta(c, cor, 6)
    c.new_path(); c.arc(300, 350, 320, PI, 2 * PI); c.set_source_rgba(*INK); c.set_line_width(12); c.stroke()
    elip(c, 300, 350, 22, 22); pinta(c, (1, .9, .4, 1), 6); salva(s, "pd_jurema_v")


def mathias_v():
    W, H = 760, 200; s, c = surf(W, H)
    rr(c, 20, 82, 470, 36, 18); pinta(c, lin(0, 82, 0, 118, [(0, .55, .32, .15), (1, .32, .18, .07)]), 9)
    rr(c, 470, 70, 80, 60, 10); pinta(c, lin(0, 70, 0, 130, [(0, .9, .9, .95), (1, .5, .5, .55)]), 9)
    c.new_path(); c.move_to(545, 66); c.curve_to(640, 50, 700, 80, 745, 100); c.curve_to(700, 120, 640, 150, 545, 134); c.close_path(); pinta(c, (.2, .15, .1, 1), 8)
    c.new_path(); c.move_to(660, 72); c.curve_to(700, 85, 720, 92, 745, 100); c.curve_to(720, 108, 700, 116, 660, 128); c.close_path(); c.set_source_rgba(.95, .2, .3, 1); c.fill()
    salva(s, "pd_mathias_v")


def alexandre_v():
    W, H = 420, 420; s, c = surf(W, H)
    for k in range(26):
        a = 2 * PI * k / 26; x, y = 210 + 160 * math.cos(a), 200 + 150 * math.sin(a)
        elip(c, x, y, 16, 16); pinta(c, rad(x - 5, y - 5, 18, [(0, 1, .97, .7), (1, .85, .6, .1)]), 5)
    c.new_path(); c.move_to(210, 350); c.line_to(250, 395); c.line_to(210, 418); c.line_to(170, 395); c.close_path(); pinta(c, (1, .82, .25, 1), 7)
    salva(s, "pd_alexandre_v")


# ------------------------------------------------------------------ objetos gigantes
def ze_g():
    W, H = 900, 300; s, c = surf(W, H)
    poli(c, [(20, 20), (880, 20), (880, 80), (500, 80), (500, 220), (880, 220), (880, 280), (20, 280), (20, 220), (400, 220), (400, 80), (20, 80)])
    pinta(c, lin(0, 20, 0, 280, [(0, .9, .45, .15), (.5, .7, .3, .08), (1, .45, .18, .05)]), 12)
    for x in range(70, 880, 110):
        for y in (50, 250): elip(c, x, y, 11, 11); pinta(c, (.85, .85, .9, 1), 5)
    salva(s, "pd_ze_g")


def gaston_g():
    W, H = 700, 520; s, c = surf(W, H)
    poli(c, [(30, 470), (670, 470), (670, 260), (30, 120)]); pinta(c, lin(0, 120, 0, 470, [(0, 1, .9, .45), (1, .95, .7, .15)]), 12)
    poli(c, [(30, 120), (670, 260), (560, 180), (40, 60)]); pinta(c, (1, .95, .6, 1), 10)
    for x, y, r in ((150, 300, 50), (330, 390, 36), (480, 330, 58), (580, 420, 26), (250, 220, 24)): elip(c, x, y, r, r * .85); pinta(c, (.95, .72, .2, 1), 6)
    salva(s, "pd_gaston_g")


def leo_g():
    W, H = 700, 700; s, c = surf(W, H)
    c.set_source(rad(350, 350, 350, [(0, .85, .92, 1, .5), (1, .6, .75, 1, 0)])); c.paint()
    elip(c, 350, 350, 290, 290); pinta(c, rad(300, 290, 330, [(0, 1, 1, .96), (.7, .85, .88, .95), (1, .6, .65, .8)]), 12)
    for x, y, r in ((260, 270, 60), (430, 400, 80), (300, 470, 40), (450, 230, 34), (200, 380, 30)): elip(c, x, y, r, r); pinta(c, (.72, .76, .86, 1), 4)
    salva(s, "pd_leo_g")


def barolo_g():
    W, H = 760, 640; s, c = surf(W, H)
    for k in range(18):
        x = 140 + k * 27; c.new_path(); c.move_to(x, 230); c.curve_to(x + 40, 120, x - 40, 70, x + rng.uniform(-30, 30), 20)
        c.set_source_rgba(1, .85, .4, 1); c.set_line_width(12); c.stroke()
    rr(c, 70, 200, 620, 420, 70); pinta(c, lin(70, 0, 690, 0, [(0, .35, .36, .42), (.45, .9, .9, .95), (1, .3, .31, .37)]), 13)
    for x in (10, 690): rr(c, x, 300, 60, 50, 18); pinta(c, (.25, .25, .3, 1), 10)
    elip(c, 380, 205, 320, 40); pinta(c, (.85, .15, .1, 1), 11)
    salva(s, "pd_barolo_g")


def jaguar_g(nome="pd_jaguar_g", musgo=False):
    W, H = 1000, 330; s, c = surf(W, H)
    rr(c, 70, 30, 880, 270, 130); pinta(c, lin(0, 30, 0, 300, [(0, .6, .4, .2), (.5, .42, .27, .12), (1, .25, .15, .06)]), 12)
    for y in (90, 150, 220): c.new_path(); c.move_to(170, y); c.curve_to(400, y - 20, 650, y + 20, 870, y); c.set_source_rgba(.2, .12, .05, .6); c.set_line_width(6); c.stroke()
    elip(c, 900, 165, 100, 130); pinta(c, rad(900, 165, 110, [(0, .9, .72, .45), (.5, .75, .55, .3), (1, .55, .38, .2)]), 11)
    for r in (80, 55, 30): elip(c, 900, 165, r * .76, r); c.set_source_rgba(.5, .33, .16, .8); c.set_line_width(5); c.stroke()
    if musgo:
        for k in range(16): elip(c, 160 + k * 46, 50 + rng.uniform(-6, 8), 30, 16); c.set_source_rgba(.3, .6, .2, .85); c.fill()
    else:
        for x in (300, 620): c.new_path(); c.move_to(x, 40); c.curve_to(x + 30, -10, x + 80, 0, x + 70, 30); c.set_source_rgba(.3, .7, .2, 1); c.set_line_width(14); c.stroke()
    salva(s, nome)


def pantera_g():
    W, H = 640, 600; s, c = surf(W, H)
    c.new_path(); c.move_to(320, 560); c.curve_to(-60, 300, 60, -20, 320, 160); c.curve_to(580, -20, 700, 300, 320, 560); c.close_path()
    pinta(c, rad(240, 200, 420, [(0, 1, .55, .6), (.6, .9, .1, .22), (1, .55, .02, .1)]), 13); brilho(c, 200, 180, 70)
    salva(s, "pd_pantera_g")


def nikoloco_g():
    W, H = 600, 800; s, c = surf(W, H)
    for w, cor in ((60, INK + (1,)), (42, (.45, .47, .55, 1))):
        c.set_line_width(w); c.set_source_rgba(*cor)
        c.new_path(); c.arc(300, 110, 70, 0, 2 * PI); c.stroke()
        c.new_path(); c.move_to(300, 180); c.line_to(300, 730); c.stroke()
        c.new_path(); c.move_to(170, 280); c.line_to(430, 280); c.stroke()
        c.new_path(); c.arc(300, 520, 230, PI * .15, PI * .85); c.stroke()
    for sg in (-1, 1): poli(c, [(300 + sg * 222, 590), (300 + sg * 260, 520), (300 + sg * 170, 545)]); pinta(c, (.45, .47, .55, 1), 9)
    salva(s, "pd_nikoloco_g")


def mamacadela_g():
    W, H = 720, 520; s, c = surf(W, H)
    poli(c, [(60, 460), (660, 460), (690, 120), (520, 280), (360, 60), (200, 280), (30, 120)])
    pinta(c, lin(0, 60, 0, 460, [(0, 1, .95, .55), (.5, 1, .75, .2), (1, .75, .45, .05)]), 13)
    rr(c, 60, 400, 600, 70, 20); pinta(c, (.85, .55, .1, 1), 10)
    for x, cor in ((170, (.9, .2, .9)), (360, (.3, .8, 1)), (550, (.9, .2, .9))): elip(c, x, 435, 26, 22); pinta(c, cor + (1,), 6)
    for x, y in ((30, 120), (360, 60), (690, 120)): elip(c, x, y, 26, 26); pinta(c, (1, .9, .4, 1), 7)
    salva(s, "pd_mamacadela_g")


def macaco_g():
    W, H = 640, 760; s, c = surf(W, H)
    rr(c, 290, 10, 60, 170, 24); pinta(c, (.45, .35, .15, 1), 9)
    for row in range(5):
        for k in range(5 - (row % 2)):
            x = 120 + k * 100 + (50 if row % 2 else 0); y = 200 + row * 105
            c.save(); c.translate(x, y); c.rotate(-.5 + .25 * k)
            c.new_path(); c.move_to(-30, -60); c.curve_to(30, -40, 40, 40, 0, 70); c.curve_to(-10, 20, -30, -10, -30, -60); c.close_path()
            pinta(c, lin(-30, 0, 40, 0, [(0, 1, .92, .35), (1, .85, .65, .05)]), 8); c.restore()
    salva(s, "pd_macaco_g")


def puma_g():
    W, H = 760, 600; s, c = surf(W, H)
    poli(c, [(60, 560), (20, 380), (120, 150), (300, 40), (520, 70), (700, 220), (740, 430), (660, 560)])
    pinta(c, lin(0, 40, 0, 560, [(0, .7, .68, .65), (.6, .48, .45, .42), (1, .3, .28, .26)]), 13)
    for a, b in (((150, 220), (300, 300)), ((420, 150), (560, 260)), ((250, 420), (480, 470)), ((560, 360), (680, 420))):
        c.new_path(); c.move_to(*a); c.line_to(*b); c.set_source_rgba(.2, .18, .16, .7); c.set_line_width(7); c.stroke()
    salva(s, "pd_puma_g")


def raposa_g():
    W, H = 820, 520; s, c = surf(W, H)
    poli(c, [(40, 60), (560, 60), (560, 130), (780, 150), (560, 200), (520, 280), (460, 280), (460, 380), (620, 380), (620, 480), (200, 480), (200, 380), (360, 380), (360, 280), (180, 280), (120, 140)])
    pinta(c, lin(0, 60, 0, 480, [(0, .55, .58, .65), (.4, .3, .32, .38), (1, .14, .15, .19)]), 13)
    c.new_path(); c.move_to(60, 80); c.line_to(540, 80); c.set_source_rgba(.85, .88, .95, .7); c.set_line_width(10); c.stroke()
    c.select_font_face("Sans", 0, 1); c.set_font_size(110); c.move_to(250, 245); c.set_source_rgba(1, 1, 1, .85); c.show_text("1T")
    salva(s, "pd_raposa_g")


def carneiro_g():
    W, H = 640, 640; s, c = surf(W, H)
    elip(c, 320, 320, 290, 290); pinta(c, rad(260, 250, 360, [(0, .5, .95, .5), (.6, .2, .7, .3), (1, .1, .45, .15)]), 13)
    c.save(); elip(c, 320, 320, 286, 286); c.clip()
    for k, cor in enumerate(((.2, .75, .3), (1, .85, .2), (.95, .2, .15))):
        for j in range(6):
            a = rng.uniform(0, PI); c.new_path(); c.arc(320 + rng.uniform(-120, 120), 320 + rng.uniform(-120, 120), rng.uniform(80, 260), a, a + 1.6)
            c.set_source_rgba(*cor, .8); c.set_line_width(18); c.stroke()
    c.restore(); c.new_path(); c.move_to(560, 420); c.curve_to(660, 500, 600, 600, 630, 630); c.set_source_rgba(1, .85, .2, 1); c.set_line_width(16); c.stroke()
    salva(s, "pd_carneiro_g")


def touro_g():
    W, H = 660, 700; s, c = surf(W, H)
    for w, cor in ((130, INK + (1,)), (104, None)):
        c.new_path(); c.arc(330, 320, 230, PI * .85, PI * 2.15); c.set_line_width(w)
        if cor: c.set_source_rgba(*cor)
        else: c.set_source(lin(100, 0, 560, 0, [(0, .5, .5, .55), (.5, .9, .9, .95), (1, .45, .45, .5)]))
        c.stroke()
    for k in range(7):
        a = PI * .9 + k * (PI * 1.2 / 6); elip(c, 330 + 230 * math.cos(a), 320 + 230 * math.sin(a), 13, 13); c.set_source_rgba(.2, .2, .22, 1); c.fill()
    salva(s, "pd_touro_g")


def jurema_g():
    W, H = 900, 560; s, c = surf(W, H)
    for x0, cor in ((20, (.9, .18, .18)), (640, (.9, .18, .18))):
        rr(c, x0, 60, 240, 440, 26); pinta(c, lin(0, 60, 0, 500, [(0,) + tuple(min(1, v + .15) for v in cor), (1,) + tuple(v * .6 for v in cor)]), 12)
    for k in range(9):
        x = 260 + k * 42.5; c.rectangle(x, 90 + (k % 2) * 30, 42.5, 380 - (k % 2) * 60); c.set_source_rgba(*((.98, .9, .75) if k % 2 == 0 else (.2, .15, .15)), 1); c.fill_preserve(); c.set_source_rgba(*INK); c.set_line_width(6); c.stroke()
    for row in range(4):
        for col in range(3): elip(c, 80 + col * 60, 140 + row * 90, 18, 18); pinta(c, (1, .95, .85, 1), 5)
    for row in range(6): elip(c, 760, 110 + row * 66, 14, 14); pinta(c, (1, .82, .3, 1), 5)
    salva(s, "pd_jurema_g")


def roqueiro_g():
    W, H = 640, 820; s, c = surf(W, H)
    rr(c, 20, 20, 600, 780, 30); pinta(c, lin(0, 0, W, 0, [(0, .12, .12, .14), (.5, .25, .25, .28), (1, .1, .1, .12)]), 13)
    rr(c, 50, 50, 540, 110, 16); pinta(c, (.85, .75, .5, 1), 8)
    for x in (95, 155, 485, 545): elip(c, x, 105, 20, 20); pinta(c, (.9, .9, .9, 1), 5)
    rr(c, 50, 190, 540, 580, 20); c.set_source_rgba(.05, .05, .06, 1); c.fill()
    for y in range(200, 770, 18): c.new_path(); c.move_to(55, y); c.line_to(585, y); c.set_source_rgba(.25, .25, .28, 1); c.set_line_width(3); c.stroke()
    for x, y in ((180, 330), (460, 330), (180, 610), (460, 610)): elip(c, x, y, 118, 118); pinta(c, rad(x, y, 118, [(0, .4, .4, .42), (.7, .15, .15, .17), (1, .05, .05, .06)]), 6); elip(c, x, y, 40, 40); pinta(c, (.3, .3, .33, 1), 5)
    c.select_font_face("Sans", 0, 1); c.set_font_size(54); c.move_to(250, 125); c.set_source_rgba(.9, .15, .1, 1); c.show_text("ROCK")
    salva(s, "pd_roqueiro_g")


def mathias_g():
    W, H = 760, 620; s, c = surf(W, H)
    rr(c, 20, 20, 720, 580, 20); pinta(c, lin(0, 20, 0, 600, [(0, 1, .85, .4), (.5, .8, .55, .1), (1, .55, .35, .05)]), 13)
    rr(c, 100, 100, 560, 420, 6); c.set_source_rgba(.97, .95, .9, 1); c.fill_preserve(); c.set_source_rgba(*INK); c.set_line_width(9); c.stroke()
    for k, cor in enumerate(((1, .3, .3), (1, .85, .2), (.3, .85, .4), (.2, .55, 1), (.7, .35, 1))):
        c.new_path(); c.move_to(130, 460 - k * 30); c.curve_to(300, 200 - k * 20, 460, 520 - k * 40, 630, 160 + k * 30); c.set_source_rgba(*cor, .9); c.set_line_width(22); c.stroke()
    for x, y in ((20, 20), (740, 20), (20, 600), (740, 600)): elip(c, x, y, 40, 40); pinta(c, (1, .82, .3, 1), 9)
    salva(s, "pd_mathias_g")


def alexandre_g():
    W, H = 600, 820; s, c = surf(W, H)
    c.new_path(); c.move_to(110, 60); c.line_to(490, 60); c.curve_to(490, 330, 400, 420, 300, 430); c.curve_to(200, 420, 110, 330, 110, 60); c.close_path()
    pinta(c, lin(110, 0, 490, 0, [(0, .8, .55, .1), (.45, 1, .92, .5), (1, .75, .5, .08)]), 13)
    for sg in (-1, 1): c.new_path(); c.arc(300 + sg * 210, 170, 80, PI * (-.5 if sg > 0 else .5), PI * (.5 if sg > 0 else 1.5)); c.set_source_rgba(*INK); c.set_line_width(40); c.stroke_preserve(); c.set_source_rgba(.95, .78, .2, 1); c.set_line_width(24); c.stroke()
    rr(c, 260, 420, 80, 160, 10); pinta(c, (.85, .62, .12, 1), 10)
    rr(c, 140, 580, 320, 80, 14); pinta(c, (.85, .62, .12, 1), 10)
    rr(c, 100, 660, 400, 130, 18); pinta(c, lin(0, 660, 0, 790, [(0, .25, .18, .12), (1, .1, .07, .05)]), 11)
    c.select_font_face("Sans", 0, 1); c.set_font_size(70); c.move_to(245, 260); c.set_source_rgba(1, 1, .9, .85); c.show_text("Nº1")
    brilho(c, 210, 150, 60); salva(s, "pd_alexandre_g")


def lucas_g():
    W, H = 1000, 320; s, c = surf(W, H)
    c.new_path(); c.move_to(20, 100); c.curve_to(120, 300, 880, 300, 980, 100); c.line_to(900, 140); c.line_to(100, 140); c.close_path()
    pinta(c, lin(0, 100, 0, 290, [(0, .75, .45, .2), (1, .4, .22, .08)]), 13)
    c.new_path(); c.move_to(40, 160); c.curve_to(200, 250, 800, 250, 960, 160); c.set_source_rgba(.95, .8, .2, 1); c.set_line_width(16); c.stroke()
    c.new_path(); c.move_to(80, 195); c.curve_to(250, 265, 750, 265, 920, 195); c.set_source_rgba(.15, .55, .95, 1); c.set_line_width(12); c.stroke()
    for x in (300, 500, 700): rr(c, x - 12, 100, 24, 60, 6); pinta(c, (.5, .3, .12, 1), 6)
    salva(s, "pd_lucas_g")


TUDO = [ze_p, barolo_p, jaguar_p, pantera_p, fabio_p, nikoloco_p, evilasio_p,
        ze_v, gaston_v, leo_v, barolo_v, jaguar_v, pantera_v, fabio_v, mamacadela_v, evilasio_v, jacare_v, macaco_v, puma_v, raposa_v, carneiro_v, touro_v, jurema_v, mathias_v, alexandre_v,
        ze_g, gaston_g, leo_g, barolo_g, jaguar_g, lambda: jaguar_g("pd_jacare_g", True), pantera_g, nikoloco_g, mamacadela_g, macaco_g, puma_g, raposa_g, carneiro_g, touro_g, jurema_g, roqueiro_g, mathias_g, alexandre_g, lucas_g]

if __name__ == "__main__":
    for g in TUDO: g()
    print("ok: %d artes" % len(TUDO))
