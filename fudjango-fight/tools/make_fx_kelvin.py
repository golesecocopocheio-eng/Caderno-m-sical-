"""Peças do supremo do Kelvin (Coqueteleira Gigante): garrafa cheia e vazia, coqueteleira, taça (frente e fundo),
guarda-sol e azeitona. Saída: assets/img/fx/kv_*.png  (rodar da pasta fudjango-fight)."""
import math, cairocffi as cairo

OUT = "assets/img/fx/"


def surf(w, h):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h); c = cairo.Context(s)
    c.set_line_join(cairo.LINE_JOIN_ROUND); c.set_line_cap(cairo.LINE_CAP_ROUND)
    return s, c


def lin(x0, y0, x1, y1, st):
    g = cairo.LinearGradient(x0, y0, x1, y1)
    for p, *k in st: g.add_color_stop_rgba(p, *(k if len(k) == 4 else k + [1]))
    return g


ACO = [(0, .10, .11, .14), (.05, .38, .40, .45), (.14, .93, .95, .98), (.21, .70, .73, .78), (.30, .30, .32, .37), (.40, .52, .55, .60),
       (.55, .86, .88, .92), (.63, .98, .99, 1), (.70, .74, .77, .82), (.82, .28, .30, .35), (.92, .55, .52, .50), (.97, .75, .62, .45), (1, .15, .14, .16)]


def coqueteleira():
    W, H = 520, 900; s, c = surf(W, H); cx = W / 2
    def perfil(ps):
        c.new_path(); c.move_to(cx - ps[0][0], ps[0][1])
        for w, y in ps[1:]: c.line_to(cx - w, y)
        for w, y in reversed(ps): c.line_to(cx + w, y)
        c.close_path()
    def parte(ps, wmax):
        perfil(ps); c.set_source(lin(cx - wmax, 0, cx + wmax, 0, ACO)); c.fill_preserve()
        c.set_source(lin(0, ps[0][1], 0, ps[-1][1], [(0, 1, 1, 1, .22), (.35, 1, 1, 1, 0), (1, 0, 0, .05, .42)])); c.fill_preserve()
        c.set_source_rgb(.05, .05, .07); c.set_line_width(9); c.stroke()
    # corpo que abre de baixo para cima, ombro curvo e tampa
    parte([(222, 372), (212, 480), (196, 640), (176, 800), (168, 856), (150, 880)], 222)
    omb = [(228 - 118 * math.sin(k / 12 * math.pi / 2) ** 1.6 if k else 228, 356 - 172 * (k / 12)) for k in range(13)]
    parte(list(reversed(omb)), 228)
    parte([(78, 34), (92, 48), (98, 120), (106, 186)], 106)
    # anéis e vincos
    for y, w, e in ((364, 232, 20), (188, 112, 12), (840, 172, 8)):
        c.rectangle(cx - w, y - e / 2, 2 * w, e); c.set_source(lin(cx - w, 0, cx + w, 0, ACO)); c.fill_preserve()
        c.set_source_rgb(.05, .05, .07); c.set_line_width(5); c.stroke()
    # gravação do bar no metal
    c.select_font_face("DejaVu Serif", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD); c.set_font_size(42)
    t = "CLANDESTINO"; e = c.text_extents(t); x = cx - e[2] / 2 - e[0]
    for d, k in ((2, (1, 1, 1, .7)), (0, (.10, .10, .13, .9))):
        c.move_to(x + d, 590 + d); c.set_source_rgba(*k); c.show_text(t)
    c.set_line_width(3); c.set_source_rgba(.1, .1, .13, .8)
    for y in (540, 612): c.move_to(cx - 130, y); c.line_to(cx + 130, y); c.stroke()
    # gotas geladas
    import random; r = random.Random(4)
    for _ in range(46):
        y = r.uniform(400, 830); w = 190 - (y - 380) * .09; x = cx + r.uniform(-w, w); q = r.uniform(3, 8)
        c.save(); c.translate(x, y); c.scale(1, 1.35); c.arc(0, 0, q, 0, 7); c.restore()
        c.set_source_rgba(.85, .93, 1, .55); c.fill(); c.arc(x - q * .3, y - q * .5, q * .3, 0, 7); c.set_source_rgba(1, 1, 1, .95); c.fill()
    s.write_to_png(OUT + "kv_coqueteleira.png")


def garrafa(nivel, nome):
    W, H = 240, 720; s, c = surf(W, H); cx = W / 2
    def cam(f=0):
        c.new_path(); nw = 30 - f; bw = 96 - f
        c.move_to(cx - nw, 46 + f); c.line_to(cx + nw, 46 + f); c.line_to(cx + nw, 200)
        c.curve_to(cx + nw, 262, cx + bw, 262, cx + bw, 344); c.line_to(cx + bw, 676 - f)
        c.curve_to(cx + bw, 700 - f, cx + bw - 10, 706 - f, cx + bw - 26, 706 - f); c.line_to(cx - bw + 26, 706 - f)
        c.curve_to(cx - bw + 10, 706 - f, cx - bw, 700 - f, cx - bw, 676 - f); c.line_to(cx - bw, 344)
        c.curve_to(cx - bw, 262, cx - nw, 262, cx - nw, 200); c.close_path()
    cam(); c.set_source(lin(cx - 96, 0, cx + 96, 0, [(0, .20, .30, .22, .85), (.2, .75, .9, .8, .35), (.7, .55, .72, .62, .3), (1, .1, .2, .14, .85)])); c.fill()
    if nivel > 0:
        c.save(); cam(9); c.clip(); c.rectangle(0, 700 - 560 * nivel, W, 720)
        c.set_source(lin(cx - 90, 0, cx + 90, 0, [(0, .30, .11, .02), (.22, .95, .55, .12), (.45, .80, .38, .06), (.75, .62, .25, .03), (1, .24, .08, .02)])); c.fill()
        c.rectangle(0, 700 - 560 * nivel, W, 9); c.set_source_rgba(1, .85, .5, .8); c.fill(); c.restore()
    # rótulo
    c.rectangle(cx - 92, 408, 184, 190); c.set_source(lin(cx - 92, 0, cx + 92, 0, [(0, .55, .46, .30), (.25, .97, .92, .78), (.7, .90, .82, .62), (1, .45, .36, .22)])); c.fill()
    for y in (418, 584): c.rectangle(cx - 92, y, 184, 6); c.set_source_rgb(.62, .10, .08); c.fill()
    c.set_source_rgb(.12, .08, .06); c.select_font_face("DejaVu Serif", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD)
    for t, z, y in (("CLANDESTINO", 21, 456), ("RESERVA", 27, 500), ("DA CASA", 27, 534), ("MORRO DE SÃO PAULO", 12, 566)):
        c.set_font_size(z); e = c.text_extents(t); c.move_to(cx - e[2] / 2 - e[0], y); c.show_text(t)
    # brilho, contorno e boca
    c.move_to(cx - 70, 350); c.line_to(cx - 70, 670); c.set_line_width(12); c.set_source_rgba(1, 1, 1, .55); c.stroke()
    c.move_to(cx - 14, 70); c.line_to(cx - 14, 210); c.set_line_width(7); c.stroke()
    cam(); c.set_source_rgb(.04, .07, .05); c.set_line_width(8); c.stroke()
    c.rectangle(cx - 36, 34, 72, 26); c.set_source(lin(cx - 36, 0, cx + 36, 0, [(0, .3, .4, .33), (.3, .9, 1, .94), (1, .2, .3, .24)])); c.fill_preserve(); c.set_source_rgb(.04, .07, .05); c.set_line_width(6); c.stroke()
    s.write_to_png(OUT + nome + ".png")


TW, TH, TX = 900, 1100, 450   # taça: boca na altura 90, fundo do cone em 560, base em 1050


def taca():
    # fundo: parte de trás do vidro e a bebida; frente: borda, reflexos, haste e base
    s, c = surf(TW, TH)
    c.move_to(40, 90); c.line_to(860, 90); c.line_to(TX, 565); c.close_path(); c.set_source(lin(40, 0, 860, 0, [(0, .8, .93, 1, .42), (.5, .9, .97, 1, .14), (1, .7, .86, .95, .42)])); c.fill()
    c.save(); c.translate(TX, 90); c.scale(1, .11); c.arc(0, 0, 410, 0, 7); c.restore(); c.set_source_rgba(.85, .95, 1, .30); c.fill_preserve(); c.set_source_rgba(1, 1, 1, .75); c.set_line_width(7); c.stroke()
    s.write_to_png(OUT + "kv_taca_fundo.png")
    s, c = surf(TW, TH); y0 = 270; m = (565 - y0) / 475 * 410
    c.move_to(TX - m, y0); c.curve_to(TX - m * .5, y0 + 34, TX + m * .5, y0 + 34, TX + m, y0); c.line_to(TX, 560); c.close_path()
    c.set_source(lin(0, y0, 0, 560, [(0, .35, .88, .92, .62), (.5, .12, .66, .82, .72), (1, .05, .40, .62, .85)])); c.fill()
    c.save(); c.translate(TX, y0); c.scale(1, .11); c.arc(0, 0, m, 0, math.pi); c.restore(); c.set_source_rgba(1, 1, 1, .75); c.set_line_width(6); c.stroke()
    # haste e base
    c.move_to(TX - 13, 556); c.curve_to(TX - 7, 700, TX - 9, 900, TX - 26, 1020); c.line_to(TX + 26, 1020); c.curve_to(TX + 9, 900, TX + 7, 700, TX + 13, 556); c.close_path()
    c.set_source(lin(TX - 22, 0, TX + 22, 0, [(0, .55, .70, .80, .9), (.35, 1, 1, 1, .95), (.7, .7, .84, .92, .7), (1, .4, .55, .66, .9)])); c.fill()
    c.save(); c.translate(TX, 1040); c.scale(1, .15); c.arc(0, 0, 235, 0, 7); c.restore()
    c.set_source(lin(TX - 235, 0, TX + 235, 0, [(0, .5, .66, .76, .8), (.3, .97, 1, 1, .85), (.7, .75, .88, .95, .6), (1, .42, .56, .66, .85)])); c.fill_preserve(); c.set_source_rgba(.95, 1, 1, .95); c.set_line_width(6); c.stroke()
    # vidro da frente: contorno, borda e reflexos
    c.move_to(40, 90); c.line_to(TX, 565); c.line_to(860, 90); c.set_source_rgba(.93, .99, 1, .95); c.set_line_width(9); c.stroke()
    c.save(); c.translate(TX, 90); c.scale(1, .11); c.arc(0, 0, 410, 0, math.pi); c.restore(); c.set_line_width(10); c.stroke()
    c.move_to(120, 158); c.line_to(310, 380); c.line_to(286, 384); c.line_to(100, 160); c.close_path(); c.set_source_rgba(1, 1, 1, .5); c.fill()
    c.move_to(770, 165); c.line_to(690, 262); c.set_line_width(12); c.set_source_rgba(1, 1, 1, .45); c.stroke()
    s.write_to_png(OUT + "kv_taca_frente.png")


def guarda_sol():
    W, H = 520, 620; s, c = surf(W, H); cx = 260
    c.rectangle(cx - 6, 60, 12, 545); c.set_source(lin(cx - 6, 0, cx + 6, 0, [(0, .45, .28, .12), (.4, .92, .72, .45), (1, .4, .24, .1)])); c.fill()
    n = 8; xs = [cx - 240 * math.cos(math.pi * k / n) for k in range(n + 1)]
    for k in range(n):
        c.move_to(cx, 34); c.curve_to(cx + (xs[k] - cx) * .55, 50, xs[k], 130, xs[k], 232)
        c.curve_to(xs[k] + (xs[k + 1] - xs[k]) * .3, 212, xs[k + 1] - (xs[k + 1] - xs[k]) * .3, 212, xs[k + 1], 232)
        c.curve_to(xs[k + 1], 130, cx + (xs[k + 1] - cx) * .55, 50, cx, 34); c.close_path()
        a = [(.96, .30, .24), (1, .93, .74)][k % 2]; q = .72 + .28 * math.sin(math.pi * (k + .3) / n)
        c.set_source_rgb(*[v * q for v in a]); c.fill_preserve(); c.set_source_rgba(.25, .06, .04, .9); c.set_line_width(4); c.stroke()
    c.arc(cx, 32, 11, 0, 7); c.set_source_rgb(1, .85, .3); c.fill()
    s.write_to_png(OUT + "kv_guarda_sol.png")


def azeitona():
    s, c = surf(200, 160)
    c.save(); c.translate(100, 80); c.scale(1.28, 1); c.arc(0, 0, 62, 0, 7); c.restore()
    g = cairo.RadialGradient(78, 52, 6, 100, 80, 90); g.add_color_stop_rgb(0, .86, .93, .45); g.add_color_stop_rgb(.45, .48, .62, .14); g.add_color_stop_rgb(1, .18, .28, .05)
    c.set_source(g); c.fill_preserve(); c.set_source_rgb(.08, .13, .02); c.set_line_width(6); c.stroke()
    c.arc(158, 82, 17, 0, 7); c.set_source_rgb(.86, .16, .10); c.fill(); c.arc(74, 48, 9, 0, 7); c.set_source_rgba(1, 1, 1, .75); c.fill()
    s.write_to_png(OUT + "kv_azeitona.png")


coqueteleira(); garrafa(1.0, "kv_garrafa"); garrafa(0.0, "kv_garrafa_vazia"); taca(); guarda_sol(); azeitona()
