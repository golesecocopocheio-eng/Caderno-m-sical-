"""Bichos dos cenários (desenhados com sombreado, vistos de lado, olhando para a direita).
Saída: assets/img/bichos/<nome>.png (aves voando têm <nome>_2.png com a asa para baixo).
Uso: python3 tools/make_bichos.py"""
import math, os
import cairocffi as cairo

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "img", "bichos")
os.makedirs(OUT, exist_ok=True)


def rgb(h, a=1.0):
    h = h.lstrip("#")
    return (int(h[0:2], 16) / 255, int(h[2:4], 16) / 255, int(h[4:6], 16) / 255, a)


def tela(w, h):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h)
    c = cairo.Context(s)
    c.set_line_join(cairo.LINE_JOIN_ROUND); c.set_line_cap(cairo.LINE_CAP_ROUND)
    return s, c


def pinta(c, cor, borda=rgb("1a1410"), lw=3, luz=None, y0=0, y1=100):
    """Preenche com degradê de cima (luz) para baixo (sombra) e contorna."""
    if luz:
        g = cairo.LinearGradient(0, y0, 0, y1)
        g.add_color_stop_rgba(0, *luz); g.add_color_stop_rgba(1, *cor)
        c.set_source(g)
    else:
        c.set_source_rgba(*cor)
    c.fill_preserve()
    c.set_source_rgba(*borda); c.set_line_width(lw); c.stroke()


def oval(c, x, y, rx, ry, rot=0.0):
    c.save(); c.translate(x, y); c.rotate(rot); c.scale(rx, ry); c.arc(0, 0, 1, 0, 2 * math.pi); c.restore()


def olho(c, x, y, r):
    c.arc(x, y, r, 0, 2 * math.pi); c.set_source_rgba(*rgb("ffffff")); c.fill()
    c.arc(x + r * 0.2, y, r * 0.6, 0, 2 * math.pi); c.set_source_rgba(*rgb("101010")); c.fill()
    c.arc(x + r * 0.35, y - r * 0.3, r * 0.2, 0, 2 * math.pi); c.set_source_rgba(*rgb("ffffff")); c.fill()


def salva(s, nome):
    s.write_to_png(os.path.join(OUT, nome + ".png"))


def gaivota(asa_baixa=False):
    s, c = tela(256, 160)
    oval(c, 128, 90, 60, 22); pinta(c, rgb("e8e8e8"), luz=rgb("ffffff"), y0=68, y1=112)
    oval(c, 186, 78, 20, 17); pinta(c, rgb("f0f0f0"), luz=rgb("ffffff"), y0=60, y1=95)
    c.move_to(202, 80); c.line_to(232, 84); c.line_to(202, 88); c.close_path(); pinta(c, rgb("f0a020"), lw=2)
    olho(c, 192, 74, 4)
    c.move_to(70, 88); c.line_to(40, 80); c.line_to(48, 98); c.close_path(); pinta(c, rgb("d8d8d8"), lw=2)
    if asa_baixa:
        c.move_to(110, 92); c.curve_to(120, 130, 150, 150, 170, 150); c.curve_to(160, 125, 150, 105, 140, 92); c.close_path()
    else:
        c.move_to(105, 85); c.curve_to(110, 40, 140, 10, 175, 6); c.curve_to(165, 40, 155, 70, 145, 85); c.close_path()
    pinta(c, rgb("8a9098"), luz=rgb("c8ccd0"), y0=0, y1=150)
    salva(s, "gaivota_2" if asa_baixa else "gaivota")


def arara(asa_baixa=False):
    s, c = tela(256, 180)
    oval(c, 120, 95, 52, 24, -0.15); pinta(c, rgb("c81e1e"), luz=rgb("f04a3a"), y0=70, y1=120)
    oval(c, 172, 78, 20, 18); pinta(c, rgb("d82a2a"), luz=rgb("f05a4a"), y0=60, y1=96)
    c.arc(180, 76, 8, 0, 2 * math.pi); c.set_source_rgba(*rgb("f8f8f0")); c.fill()
    olho(c, 181, 76, 3.5)
    c.move_to(188, 70); c.curve_to(210, 70, 214, 90, 196, 94); c.line_to(190, 84); c.close_path(); pinta(c, rgb("2a2a2a"), lw=2)
    c.move_to(72, 100); c.line_to(10, 130); c.line_to(18, 140); c.line_to(76, 108); c.close_path()
    pinta(c, rgb("1a4ac8"), luz=rgb("e8c020"), y0=100, y1=140)
    if asa_baixa:
        c.move_to(100, 100); c.curve_to(110, 140, 140, 170, 165, 172); c.curve_to(155, 140, 145, 115, 135, 100); c.close_path()
    else:
        c.move_to(95, 92); c.curve_to(100, 50, 130, 15, 170, 8); c.curve_to(160, 45, 150, 75, 140, 90); c.close_path()
    g = cairo.LinearGradient(0, 0, 0, 170)
    g.add_color_stop_rgba(0, *rgb("1a5ad8")); g.add_color_stop_rgba(0.5, *rgb("f0c020")); g.add_color_stop_rgba(1, *rgb("c81e1e"))
    c.set_source(g); c.fill_preserve(); c.set_source_rgba(*rgb("1a1410")); c.set_line_width(3); c.stroke()
    salva(s, "arara_2" if asa_baixa else "arara")


def golfinho():
    s, c = tela(320, 160)
    c.move_to(30, 100); c.curve_to(60, 40, 190, 30, 250, 70); c.curve_to(270, 78, 300, 80, 304, 88)
    c.curve_to(290, 94, 270, 92, 250, 92); c.curve_to(200, 120, 110, 130, 60, 110); c.close_path()
    pinta(c, rgb("4a6a8a"), luz=rgb("9ab8d0"), y0=30, y1=130)
    c.move_to(140, 48); c.curve_to(150, 20, 170, 12, 175, 10); c.curve_to(178, 30, 178, 45, 175, 52); c.close_path(); pinta(c, rgb("3a5a7a"))
    c.move_to(36, 100); c.line_to(6, 76); c.line_to(14, 100); c.line_to(6, 124); c.close_path(); pinta(c, rgb("3a5a7a"))
    c.move_to(170, 100); c.curve_to(180, 130, 160, 140, 150, 138); c.curve_to(150, 125, 150, 110, 160, 102); c.close_path(); pinta(c, rgb("3a5a7a"))
    olho(c, 250, 76, 5)
    c.move_to(120, 110); c.curve_to(170, 118, 220, 105, 255, 92); c.set_source_rgba(*rgb("e8f0f8", 0.8)); c.set_line_width(8); c.stroke()
    salva(s, "golfinho")


def caranguejo():
    s, c = tela(200, 140)
    for k in range(3):
        for sgn in (-1, 1):
            x = 100 + sgn * (30 + k * 12)
            c.move_to(x, 90); c.line_to(x + sgn * 28, 105); c.line_to(x + sgn * 34, 130)
            c.set_source_rgba(*rgb("a8281a")); c.set_line_width(7); c.stroke()
    oval(c, 100, 85, 55, 32); pinta(c, rgb("c8301e"), luz=rgb("f06a40"), y0=55, y1=115)
    for sgn in (-1, 1):
        c.move_to(100 + sgn * 40, 70); c.line_to(100 + sgn * 62, 45); c.set_source_rgba(*rgb("a8281a")); c.set_line_width(8); c.stroke()
        oval(c, 100 + sgn * 70, 36, 20, 14, sgn * 0.4); pinta(c, rgb("c8301e"), luz=rgb("f06a40"), y0=20, y1=50)
        c.move_to(100 + sgn * 15, 60); c.line_to(100 + sgn * 18, 40); c.set_source_rgba(*rgb("1a1410")); c.set_line_width(4); c.stroke()
        olho(c, 100 + sgn * 18, 36, 6)
    salva(s, "caranguejo")


def tartaruga():
    s, c = tela(260, 150)
    for x in (80, 170):
        oval(c, x, 118, 18, 22); pinta(c, rgb("6a8a4a"), luz=rgb("9ab868"), y0=96, y1=140)
    oval(c, 222, 98, 28, 20); pinta(c, rgb("7a9a5a"), luz=rgb("a8c878"), y0=78, y1=118)
    olho(c, 232, 92, 5)
    c.move_to(30, 110); c.curve_to(40, 30, 200, 20, 215, 110); c.close_path()
    pinta(c, rgb("5a3a1a"), luz=rgb("a8783a"), y0=30, y1=110)
    for x, y in ((90, 70), (130, 55), (170, 72), (125, 92)):
        c.move_to(x - 18, y); c.line_to(x, y - 14); c.line_to(x + 18, y); c.line_to(x, y + 14); c.close_path()
        c.set_source_rgba(*rgb("3a2410", 0.6)); c.set_line_width(3); c.stroke()
    salva(s, "tartaruga")


def quadrupede(nome, corpo, luz, w, h, pescoco, cabeca, extra=None, pernas=4, perna_h=0.4):
    """Bicho de quatro patas genérico (camelo, lhama, elefante) com sombreado."""
    s, c = tela(w, h)
    B = h - 8
    bh = h * perna_h
    for k in range(pernas):
        x = w * (0.25 + 0.16 * k) if pernas == 4 else w * 0.3
        c.rectangle(x, B - bh - 10, w * 0.07, bh + 10)
        pinta(c, mix(corpo, rgb("000000"), 0.15 if k % 2 else 0), luz=luz, y0=B - bh, y1=B)
    oval(c, w * 0.46, B - bh - h * 0.1, w * 0.3, h * 0.17); pinta(c, corpo, luz=luz, y0=B - bh - h * 0.3, y1=B - bh)
    pescoco(c, w, h, B - bh, corpo, luz)
    cabeca(c, w, h, B - bh, corpo, luz)
    if extra:
        extra(c, w, h, B - bh, corpo, luz)
    salva(s, nome)


def mix(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(4))


def camelo():
    def pesc(c, w, h, y, cor, luz):
        c.move_to(w * 0.68, y - h * 0.15); c.curve_to(w * 0.8, y - h * 0.2, w * 0.78, y - h * 0.5, w * 0.84, y - h * 0.62)
        c.line_to(w * 0.9, y - h * 0.58); c.curve_to(w * 0.86, y - h * 0.45, w * 0.86, y - h * 0.2, w * 0.76, y - h * 0.05); c.close_path()
        pinta(c, cor, luz=luz, y0=y - h * 0.6, y1=y)
    def cab(c, w, h, y, cor, luz):
        oval(c, w * 0.9, y - h * 0.64, w * 0.07, h * 0.06); pinta(c, cor, luz=luz, y0=y - h * 0.7, y1=y - h * 0.58)
        olho(c, w * 0.9, y - h * 0.67, 4)
    def corc(c, w, h, y, cor, luz):
        oval(c, w * 0.42, y - h * 0.3, w * 0.13, h * 0.13); pinta(c, cor, luz=luz, y0=y - h * 0.45, y1=y - h * 0.2)
    quadrupede("camelo", rgb("b88a50"), rgb("e0b878"), 320, 300, pesc, cab, corc, perna_h=0.27)


def lhama():
    def pesc(c, w, h, y, cor, luz):
        c.rectangle(w * 0.7, y - h * 0.55, w * 0.12, h * 0.5); pinta(c, cor, luz=luz, y0=y - h * 0.6, y1=y)
    def cab(c, w, h, y, cor, luz):
        oval(c, w * 0.8, y - h * 0.6, w * 0.1, h * 0.07); pinta(c, cor, luz=luz, y0=y - h * 0.68, y1=y - h * 0.52)
        for dx in (0.72, 0.78):
            c.move_to(w * dx, y - h * 0.64); c.line_to(w * (dx - 0.02), y - h * 0.76); c.line_to(w * (dx + 0.03), y - h * 0.65)
            pinta(c, cor, lw=2)
        olho(c, w * 0.8, y - h * 0.62, 4)
    def manta(c, w, h, y, cor, luz):
        c.rectangle(w * 0.3, y - h * 0.24, w * 0.3, h * 0.14)
        g = cairo.LinearGradient(w * 0.3, 0, w * 0.6, 0)
        for i, col in enumerate(("e83a3a", "f0c020", "2a8ad0", "3ab04a", "e83a8a")):
            g.add_color_stop_rgba(i / 4, *rgb(col))
        c.set_source(g); c.fill()
    quadrupede("lhama", rgb("e8dcc8"), rgb("ffffff"), 260, 300, pesc, cab, manta, perna_h=0.24)


def elefante():
    def pesc(c, w, h, y, cor, luz):
        pass
    def cab(c, w, h, y, cor, luz):
        oval(c, w * 0.74, y - h * 0.3, w * 0.14, h * 0.17); pinta(c, cor, luz=luz, y0=y - h * 0.48, y1=y - h * 0.12)
        c.move_to(w * 0.84, y - h * 0.25); c.curve_to(w * 0.95, y - h * 0.1, w * 0.92, y + h * 0.05, w * 0.88, y + h * 0.08)
        c.line_to(w * 0.84, y + h * 0.06); c.curve_to(w * 0.86, y, w * 0.86, y - h * 0.12, w * 0.78, y - h * 0.2); c.close_path()
        pinta(c, cor, luz=luz, y0=y - h * 0.3, y1=y + h * 0.1)
        oval(c, w * 0.66, y - h * 0.28, w * 0.08, h * 0.14); pinta(c, mix(cor, rgb("000000"), 0.12), luz=luz, y0=y - h * 0.42, y1=y - h * 0.14)
        olho(c, w * 0.79, y - h * 0.34, 4)
        c.move_to(w * 0.83, y - h * 0.18); c.line_to(w * 0.9, y - h * 0.12); c.set_source_rgba(*rgb("f8f4e8")); c.set_line_width(5); c.stroke()
    quadrupede("elefante", rgb("7a7a80"), rgb("b0b0b8"), 340, 300, pesc, cab, perna_h=0.32)


def canguru():
    s, c = tela(220, 300)
    c.move_to(40, 270); c.curve_to(20, 280, 10, 290, 4, 296); c.line_to(30, 292); c.curve_to(60, 270, 70, 250, 80, 240)
    pinta(c, rgb("a8703a"), luz=rgb("d8a060"), y0=230, y1=300)   # rabo
    oval(c, 110, 200, 48, 72, 0.25); pinta(c, rgb("b8783a"), luz=rgb("e0a868"), y0=130, y1=270)
    oval(c, 120, 268, 50, 16); pinta(c, rgb("8a5a2a"), luz=rgb("b8783a"), y0=255, y1=285)   # pata
    oval(c, 150, 105, 28, 22, 0.3); pinta(c, rgb("b8783a"), luz=rgb("e0a868"), y0=80, y1=125)
    for dx in (138, 150):
        c.move_to(dx, 88); c.line_to(dx - 6, 55); c.line_to(dx + 8, 84); pinta(c, rgb("b8783a"), lw=2)
    olho(c, 162, 98, 4)
    c.move_to(140, 150); c.line_to(170, 175); c.set_source_rgba(*rgb("8a5a2a")); c.set_line_width(9); c.stroke()
    salva(s, "canguru")


def macaco():
    s, c = tela(200, 240)
    c.move_to(60, 190); c.curve_to(10, 180, 10, 110, 40, 100); c.set_source_rgba(*rgb("5a3a20")); c.set_line_width(9); c.stroke()
    oval(c, 100, 160, 42, 50); pinta(c, rgb("6a4a2a"), luz=rgb("9a7048"), y0=110, y1=210)
    oval(c, 104, 170, 24, 30); pinta(c, rgb("c8a078"), luz=rgb("e8c8a0"), y0=140, y1=200, lw=0.1)
    for sgn in (-1, 1):
        c.move_to(100 + sgn * 34, 140); c.line_to(100 + sgn * 46, 196); c.set_source_rgba(*rgb("5a3a20")); c.set_line_width(12); c.stroke()
        oval(c, 100 + sgn * 20, 214, 18, 10); pinta(c, rgb("5a3a20"))
    oval(c, 108, 90, 34, 32); pinta(c, rgb("6a4a2a"), luz=rgb("9a7048"), y0=58, y1=122)
    oval(c, 114, 96, 22, 18); pinta(c, rgb("d8b088"), lw=2)
    for sgn in (-1, 1):
        oval(c, 108 + sgn * 34, 86, 10, 12); pinta(c, rgb("c8a078"))
        olho(c, 114 + sgn * 9, 88, 5)
    salva(s, "macaco")


def flamingo():
    s, c = tela(180, 320)
    c.move_to(90, 200); c.line_to(92, 312); c.set_source_rgba(*rgb("e06a80")); c.set_line_width(5); c.stroke()
    c.move_to(96, 200); c.line_to(110, 250); c.line_to(92, 262); c.set_source_rgba(*rgb("e06a80")); c.set_line_width(5); c.stroke()
    oval(c, 92, 180, 46, 28, -0.2); pinta(c, rgb("f07a98"), luz=rgb("ffb0c8"), y0=150, y1=210)
    c.move_to(122, 170); c.curve_to(150, 140, 110, 110, 118, 70); c.curve_to(122, 50, 140, 46, 146, 56)
    c.set_source_rgba(*rgb("f07a98")); c.set_line_width(12); c.stroke()
    oval(c, 140, 54, 14, 11); pinta(c, rgb("f08aa8"), luz=rgb("ffb8d0"), y0=42, y1=66)
    c.move_to(150, 52); c.curve_to(168, 54, 170, 68, 160, 74); c.line_to(152, 62); c.close_path(); pinta(c, rgb("2a2a2a"), lw=2)
    olho(c, 142, 52, 3)
    salva(s, "flamingo")


def pinguim():
    s, c = tela(140, 220)
    oval(c, 70, 125, 44, 70); pinta(c, rgb("1a1a22"), luz=rgb("3a3a48"), y0=55, y1=195)
    oval(c, 80, 135, 30, 56); pinta(c, rgb("f2f2f0"), luz=rgb("ffffff"), y0=80, y1=190, lw=0.1)
    oval(c, 74, 52, 28, 26); pinta(c, rgb("1a1a22"), luz=rgb("3a3a48"), y0=26, y1=78)
    c.move_to(98, 52); c.line_to(122, 58); c.line_to(98, 64); c.close_path(); pinta(c, rgb("f0a020"), lw=2)
    olho(c, 86, 48, 4)
    for x in (55, 88):
        oval(c, x, 200, 16, 7); pinta(c, rgb("f0a020"), lw=2)
    salva(s, "pinguim")


def gato():
    s, c = tela(200, 200)
    c.move_to(40, 170); c.curve_to(10, 160, 14, 110, 34, 100); c.set_source_rgba(*rgb("e0a060")); c.set_line_width(10); c.stroke()
    oval(c, 90, 145, 50, 40); pinta(c, rgb("e0a060"), luz=rgb("f8c890"), y0=105, y1=185)
    oval(c, 130, 90, 32, 30); pinta(c, rgb("e0a060"), luz=rgb("f8c890"), y0=60, y1=120)
    for dx in (112, 146):
        c.move_to(dx - 12, 70); c.line_to(dx, 42); c.line_to(dx + 12, 70); c.close_path(); pinta(c, rgb("e0a060"), lw=2)
    for dx in (120, 142):
        olho(c, dx, 88, 5)
    for k in range(3):
        c.move_to(70 + k * 20, 112); c.line_to(76 + k * 20, 135); c.set_source_rgba(*rgb("b87a3a")); c.set_line_width(5); c.stroke()
    salva(s, "gato")


if __name__ == "__main__":
    gaivota(); gaivota(True); arara(); arara(True); golfinho(); caranguejo(); tartaruga(); camelo(); lhama()
    elefante(); canguru(); macaco(); flamingo(); pinguim(); gato()
    print("ok")
