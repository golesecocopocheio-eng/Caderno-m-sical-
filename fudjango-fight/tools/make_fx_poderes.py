"""Desenha as imagens dos poderes novos (garrafas, coqueteleira, gelo) e recorta pizza e vinil das artes
dos personagens. Saída: assets/img/fx/<nome>.png  (rodar da pasta fudjango-fight)."""
import math, os, sys
import cairocffi as cairo
from PIL import Image

OUT = "assets/img/fx"
os.makedirs(OUT, exist_ok=True)


def surf(w, h):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h)
    return s, cairo.Context(s)


def save(s, name):
    s.write_to_png(f"{OUT}/{name}.png")


def bottle_path(c, w, h, neck=0.22, sh=0.42):
    # garrafa de pé: gargalo em cima, corpo arredondado
    cx = w / 2
    bw = w * 0.42; nw = w * neck * 0.5
    top = h * 0.04; ny = h * 0.28; by = h * 0.96
    c.new_path()
    c.move_to(cx - nw, top)
    c.line_to(cx + nw, top)
    c.line_to(cx + nw, ny - h * 0.06)
    c.curve_to(cx + nw, ny + h * 0.02, cx + bw, ny + h * 0.03, cx + bw, ny + h * 0.12)
    c.line_to(cx + bw, by - h * 0.04)
    c.curve_to(cx + bw, by, cx + bw - w * 0.06, by, cx + bw - w * 0.08, by)
    c.line_to(cx - bw + w * 0.08, by)
    c.curve_to(cx - bw + w * 0.06, by, cx - bw, by, cx - bw, by - h * 0.04)
    c.line_to(cx - bw, ny + h * 0.12)
    c.curve_to(cx - bw, ny + h * 0.03, cx - nw, ny + h * 0.02, cx - nw, ny - h * 0.06)
    c.close_path()


def glass_bottle(name, w, h, tint, frost=False):
    s, c = surf(w, h)
    bottle_path(c, w, h)
    g = cairo.LinearGradient(0, 0, w, 0)
    g.add_color_stop_rgba(0.0, *tint, 0.55)
    g.add_color_stop_rgba(0.35, *tint, 0.18)
    g.add_color_stop_rgba(0.7, *tint, 0.12)
    g.add_color_stop_rgba(1.0, *tint, 0.5)
    c.set_source(g); c.fill_preserve()
    c.set_source_rgba(1, 1, 1, 0.95); c.set_line_width(w * 0.018); c.stroke()
    # brilhos
    c.set_source_rgba(1, 1, 1, 0.65); c.set_line_width(w * 0.04); c.set_line_cap(cairo.LINE_CAP_ROUND)
    c.move_to(w * 0.3, h * 0.45); c.line_to(w * 0.3, h * 0.85); c.stroke()
    c.set_source_rgba(1, 1, 1, 0.35); c.set_line_width(w * 0.02)
    c.move_to(w * 0.38, h * 0.5); c.line_to(w * 0.38, h * 0.7); c.stroke()
    # rolha
    c.set_source_rgba(0.55, 0.35, 0.18, 1); c.rectangle(w * 0.4, 0, w * 0.2, h * 0.07); c.fill()
    if frost:
        import random
        random.seed(3)
        for _ in range(60):
            x = w * (0.12 + 0.76 * random.random()); y = h * (0.3 + 0.65 * random.random())
            r = w * (0.01 + 0.03 * random.random())
            c.set_source_rgba(0.9, 0.97, 1, 0.55); c.arc(x, y, r, 0, math.tau); c.fill()
        for k in range(7):
            x0 = w * (0.15 + 0.1 * k); c.set_source_rgba(1, 1, 1, 0.8); c.set_line_width(w * 0.012)
            c.move_to(x0, h * 0.95); c.line_to(x0 + w * 0.06, h * 0.8); c.line_to(x0 - w * 0.02, h * 0.68); c.stroke()
    save(s, name)


def fernet(name, w, h):
    s, c = surf(w, h)
    bottle_path(c, w, h, neck=0.2)
    g = cairo.LinearGradient(0, 0, w, 0)
    g.add_color_stop_rgb(0, 0.12, 0.05, 0.02); g.add_color_stop_rgb(0.4, 0.35, 0.16, 0.06); g.add_color_stop_rgb(1, 0.1, 0.04, 0.02)
    c.set_source(g); c.fill_preserve()
    c.set_source_rgb(1, 1, 1); c.set_line_width(w * 0.03); c.stroke()
    c.set_source_rgb(0.85, 0.62, 0.15); c.rectangle(w * 0.39, 0, w * 0.22, h * 0.08); c.fill()
    c.set_source_rgb(1, 1, 1)
    c.select_font_face("DejaVu Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD)
    c.set_font_size(w * 0.2)
    for i, t in enumerate(["FERNET", "COLA"]):
        e = c.text_extents(t); c.move_to(w / 2 - e[2] / 2 - e[0], h * (0.55 + i * 0.16)); c.show_text(t)
    c.set_source_rgba(1, 1, 1, 0.4); c.set_line_width(w * 0.04)
    c.move_to(w * 0.28, h * 0.4); c.line_to(w * 0.28, h * 0.88); c.stroke()
    save(s, name)


def green_bottle(name, w, h):
    s, c = surf(w, h)
    bottle_path(c, w, h, neck=0.2)
    g = cairo.LinearGradient(0, 0, w, 0)
    g.add_color_stop_rgb(0, 0.05, 0.25, 0.08); g.add_color_stop_rgb(0.4, 0.25, 0.65, 0.25); g.add_color_stop_rgb(1, 0.04, 0.2, 0.06)
    c.set_source(g); c.fill_preserve()
    c.set_source_rgb(1, 1, 1); c.set_line_width(w * 0.03); c.stroke()
    c.set_source_rgb(0.95, 0.85, 0.3); c.rectangle(w * 0.2, h * 0.55, w * 0.6, h * 0.2); c.fill()
    c.set_source_rgb(0.8, 0.1, 0.1); c.rectangle(w * 0.2, h * 0.61, w * 0.6, h * 0.06); c.fill()
    c.set_source_rgb(0.85, 0.75, 0.6); c.rectangle(w * 0.39, 0, w * 0.22, h * 0.08); c.fill()
    c.set_source_rgba(1, 1, 1, 0.45); c.set_line_width(w * 0.04)
    c.move_to(w * 0.28, h * 0.4); c.line_to(w * 0.28, h * 0.88); c.stroke()
    save(s, name)


def campari(name, w, h):
    """Garrafa de bitter vermelho (a bebida da vitória do Barolo)."""
    s, c = surf(w, h)
    bottle_path(c, w, h, neck=0.18)
    g = cairo.LinearGradient(0, 0, w, 0)
    g.add_color_stop_rgb(0, 0.45, 0.02, 0.04); g.add_color_stop_rgb(0.4, 0.95, 0.12, 0.15); g.add_color_stop_rgb(1, 0.4, 0.02, 0.04)
    c.set_source(g); c.fill_preserve()
    c.set_source_rgb(1, 1, 1); c.set_line_width(w * 0.03); c.stroke()
    c.set_source_rgb(0.95, 0.92, 0.85); c.rectangle(w * 0.16, h * 0.52, w * 0.68, h * 0.22); c.fill()
    c.set_source_rgb(0.75, 0.05, 0.08)
    c.select_font_face("DejaVu Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD)
    c.set_font_size(w * 0.17)
    t = "BITTER"; e = c.text_extents(t); c.move_to(w / 2 - e[2] / 2 - e[0], h * 0.67); c.show_text(t)
    c.set_source_rgb(0.85, 0.7, 0.3); c.rectangle(w * 0.4, 0, w * 0.2, h * 0.08); c.fill()
    c.set_source_rgba(1, 1, 1, 0.45); c.set_line_width(w * 0.04)
    c.move_to(w * 0.27, h * 0.35); c.line_to(w * 0.27, h * 0.5); c.stroke()
    save(s, name)


def martini(name, w, h):
    """Taça de martini com azeitona (serve o adversário depois da coqueteleira)."""
    s, c = surf(w, h)
    cx = w / 2
    c.new_path(); c.move_to(w * 0.04, h * 0.06); c.line_to(w * 0.96, h * 0.06); c.line_to(cx + w * 0.03, h * 0.5); c.line_to(cx - w * 0.03, h * 0.5); c.close_path()
    c.set_source_rgba(0.85, 0.95, 1.0, 0.35); c.fill_preserve()
    c.set_source_rgb(1, 1, 1); c.set_line_width(w * 0.025); c.stroke()
    c.new_path(); c.move_to(w * 0.16, h * 0.14); c.line_to(w * 0.84, h * 0.14); c.line_to(cx, h * 0.46); c.close_path()
    c.set_source_rgba(0.95, 0.85, 0.45, 0.75); c.fill()
    c.set_source_rgb(1, 1, 1); c.rectangle(cx - w * 0.02, h * 0.5, w * 0.04, h * 0.4); c.fill()
    c.save(); c.translate(cx, h * 0.93); c.scale(1, 0.22); c.arc(0, 0, w * 0.26, 0, math.tau); c.restore(); c.fill()
    c.set_source_rgb(0.35, 0.55, 0.15); c.arc(w * 0.6, h * 0.22, w * 0.07, 0, math.tau); c.fill()
    c.set_source_rgb(0.85, 0.15, 0.1); c.arc(w * 0.61, h * 0.22, w * 0.03, 0, math.tau); c.fill()
    c.set_source_rgb(0.6, 0.4, 0.2); c.set_line_width(w * 0.015); c.move_to(w * 0.42, h * 0.02); c.line_to(w * 0.68, h * 0.32); c.stroke()
    save(s, name)


def capa(name, w, h):
    """Capa vermelha de herói (vista de frente, por trás do corpo): estreita nos ombros, larga embaixo."""
    s, c = surf(w, h)
    def forma():
        c.new_path()
        c.move_to(w * 0.28, h * 0.02); c.line_to(w * 0.72, h * 0.02)
        c.curve_to(w * 0.85, h * 0.3, w * 0.95, h * 0.65, w * 0.99, h * 0.9)
        for k in range(6, -1, -1):   # barra ondulada
            x = w * (0.01 + 0.98 * k / 6)
            c.line_to(x, h * (0.97 if k % 2 == 0 else 0.92))
        c.curve_to(w * 0.05, h * 0.65, w * 0.15, h * 0.3, w * 0.28, h * 0.02)
        c.close_path()
    forma()
    g = cairo.LinearGradient(0, 0, w, 0)
    for t, (r, gg, b) in [(0, (0.45, 0.02, 0.04)), (0.2, (0.85, 0.08, 0.1)), (0.35, (0.6, 0.03, 0.06)), (0.5, (0.9, 0.1, 0.12)),
                          (0.65, (0.6, 0.03, 0.06)), (0.8, (0.85, 0.08, 0.1)), (1, (0.45, 0.02, 0.04))]:
        g.add_color_stop_rgb(t, r, gg, b)
    c.set_source(g); c.fill_preserve()
    c.set_source_rgb(0.08, 0.0, 0.0); c.set_line_width(w * 0.02); c.stroke()
    # dobras
    c.set_source_rgba(0.2, 0.0, 0.02, 0.55); c.set_line_width(w * 0.012)
    for x0, x1 in ((0.4, 0.3), (0.5, 0.5), (0.6, 0.72)):
        c.move_to(w * x0, h * 0.1); c.curve_to(w * x0, h * 0.4, w * x1, h * 0.6, w * x1, h * 0.92); c.stroke()
    save(s, name)


def shaker(name, w, h, open_=False):
    s, c = surf(w, h)
    def steel(x0, x1):
        g = cairo.LinearGradient(x0, 0, x1, 0)
        for t, v in [(0, 0.45), (0.18, 0.95), (0.32, 0.7), (0.55, 0.88), (0.8, 0.5), (1, 0.75)]:
            g.add_color_stop_rgb(t, v, v, v * 1.03)
        return g
    cx = w / 2
    # copo de baixo (mais largo embaixo)
    yb0 = h * 0.38; yb1 = h * 0.98
    c.new_path(); c.move_to(cx - w * 0.36, yb0); c.line_to(cx + w * 0.36, yb0); c.line_to(cx + w * 0.42, yb1); c.line_to(cx - w * 0.42, yb1); c.close_path()
    c.set_source(steel(cx - w * 0.42, cx + w * 0.42)); c.fill_preserve(); c.set_source_rgb(0.15, 0.15, 0.17); c.set_line_width(w * 0.02); c.stroke()
    if not open_:
        # tampa (bico) e tampinha
        c.new_path(); c.move_to(cx - w * 0.36, yb0); c.line_to(cx + w * 0.36, yb0); c.line_to(cx + w * 0.2, h * 0.17); c.line_to(cx - w * 0.2, h * 0.17); c.close_path()
        c.set_source(steel(cx - w * 0.36, cx + w * 0.36)); c.fill_preserve(); c.set_source_rgb(0.15, 0.15, 0.17); c.stroke()
        c.rectangle(cx - w * 0.13, h * 0.03, w * 0.26, h * 0.14); c.set_source(steel(cx - w * 0.13, cx + w * 0.13)); c.fill_preserve(); c.set_source_rgb(0.15, 0.15, 0.17); c.stroke()
    # anéis
    c.set_source_rgba(0.25, 0.25, 0.28, 0.9); c.set_line_width(w * 0.025)
    for y in (yb0 + h * 0.03,):
        c.move_to(cx - w * 0.37, y); c.line_to(cx + w * 0.37, y); c.stroke()
    save(s, name)


def ice_block(name, w, h):
    s, c = surf(w, h)
    c.new_path(); r = w * 0.08
    c.move_to(r, 0); c.line_to(w - r, 0); c.line_to(w, r); c.line_to(w, h - r); c.line_to(w - r, h); c.line_to(r, h); c.line_to(0, h - r); c.line_to(0, r); c.close_path()
    g = cairo.LinearGradient(0, 0, w, h)
    g.add_color_stop_rgba(0, 0.75, 0.93, 1, 0.62); g.add_color_stop_rgba(0.5, 0.55, 0.85, 1, 0.38); g.add_color_stop_rgba(1, 0.8, 0.95, 1, 0.6)
    c.set_source(g); c.fill_preserve()
    c.set_source_rgba(1, 1, 1, 0.95); c.set_line_width(w * 0.02); c.stroke()
    import random
    random.seed(7)
    c.set_line_width(w * 0.008)
    for _ in range(9):
        x = w * random.random(); y = h * random.random()
        c.set_source_rgba(1, 1, 1, 0.7); c.move_to(x, y)
        for _ in range(3):
            x += w * (random.random() - 0.5) * 0.3; y += h * (random.random() - 0.5) * 0.2; c.line_to(x, y)
        c.stroke()
    c.set_source_rgba(1, 1, 1, 0.5); c.set_line_width(w * 0.04)
    c.move_to(w * 0.15, h * 0.1); c.line_to(w * 0.15, h * 0.5); c.stroke()
    save(s, name)


def vinil(name, size):
    """Disco de vinil inteiro (preto com sulcos e selo rosa, como na arte da Milly)."""
    s, c = surf(size, size)
    cx = cy = size / 2; R = size * 0.48
    c.arc(cx, cy, R, 0, math.tau)
    g = cairo.RadialGradient(cx - R * 0.3, cy - R * 0.3, R * 0.1, cx, cy, R)
    g.add_color_stop_rgb(0, 0.22, 0.2, 0.26); g.add_color_stop_rgb(1, 0.03, 0.03, 0.05)
    c.set_source(g); c.fill()
    c.set_line_width(size * 0.003)
    for k in range(26):
        r = R * (0.38 + 0.6 * k / 26)
        c.set_source_rgba(0.45, 0.42, 0.5, 0.35 if k % 3 else 0.6)
        c.arc(cx, cy, r, 0, math.tau); c.stroke()
    # reflexos de luz no disco
    for a0, a1 in ((0.6, 1.2), (3.7, 4.3)):
        c.set_source_rgba(1, 1, 1, 0.22); c.set_line_width(R * 0.5)
        c.arc(cx, cy, R * 0.68, a0, a1); c.stroke()
    c.set_source_rgb(0.95, 0.25, 0.75); c.arc(cx, cy, R * 0.33, 0, math.tau); c.fill()
    c.set_source_rgba(1, 0.75, 0.95, 0.9); c.set_line_width(size * 0.01); c.arc(cx, cy, R * 0.24, 0, math.tau); c.stroke()
    c.set_source_rgb(1, 1, 1)
    c.select_font_face("DejaVu Sans", cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD)
    c.set_font_size(size * 0.045)
    t = "MILLY DJ"; e = c.text_extents(t); c.move_to(cx - e[2] / 2 - e[0], cy - R * 0.12); c.show_text(t)
    c.set_source_rgb(0.08, 0.06, 0.1); c.arc(cx, cy, R * 0.05, 0, math.tau); c.fill()
    c.set_source_rgba(1, 1, 1, 0.9); c.set_line_width(size * 0.006); c.arc(cx, cy, R, 0, math.tau); c.stroke()
    save(s, name)


def limpar_pizza(name):
    """Tira o rastro roxo/esverdeado do fundo: fica só a pizza (cores quentes) e o queijo."""
    import numpy as np, cv2
    a = np.array(Image.open(f"{OUT}/{name}.png").convert("RGBA"))
    hsv = cv2.cvtColor(a[..., :3], cv2.COLOR_RGB2HSV).astype(int)
    quente = ((hsv[..., 0] <= 35) | (hsv[..., 0] >= 170)) & (hsv[..., 1] > 70) & (hsv[..., 2] > 60)
    escuro = hsv[..., 2] < 70   # contornos e azeitonas
    m = (quente | escuro) & (a[..., 3] > 60)
    # a pizza é uma elipse inclinada: fora dela é rastro do fundo
    h, w = m.shape
    el = np.zeros((h, w), np.uint8)
    cv2.ellipse(el, (int(w * 0.52), int(h * 0.5)), (int(w * 0.5), int(h * 0.36)), -14, 0, 360, 1, -1)
    m = m & (el > 0)
    m = cv2.morphologyEx(m.astype(np.uint8), cv2.MORPH_CLOSE, np.ones((9, 9), np.uint8))
    k, lab, st, _ = cv2.connectedComponentsWithStats(m, 8)
    big = 1 + int(np.argmax(st[1:, cv2.CC_STAT_AREA]))
    m = (lab == big).astype(np.uint8)
    cs, _ = cv2.findContours(m, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    m = np.zeros_like(m); cv2.drawContours(m, cs, -1, 1, -1)
    m = cv2.erode(m, np.ones((3, 3), np.uint8))
    al = cv2.GaussianBlur(m.astype(np.float32) * 255, (5, 5), 1.2)
    a[..., 3] = np.minimum(a[..., 3], al).astype(np.uint8)
    o = Image.fromarray(a); o = o.crop(o.getbbox()); o.save(f"{OUT}/{name}.png")


def recorte(src, box, name, size):
    from rembg import remove, new_session
    im = Image.open(src).convert("RGB").crop(box)
    o = remove(im, session=new_session("isnet-general-use"))
    o = o.crop(o.getbbox())
    o.thumbnail((size, size), Image.LANCZOS)
    o.save(f"{OUT}/{name}.png")


if __name__ == "__main__":
    glass_bottle("garrafa_prisao", 256, 512, (0.75, 0.9, 1.0))
    glass_bottle("garrafa_gelo", 96, 192, (0.55, 0.85, 1.0), frost=True)
    fernet("garrafa_fernet", 96, 192)
    green_bottle("garrafa_verde", 96, 192)
    shaker("coqueteleira", 256, 400)
    shaker("coqueteleira_aberta", 256, 400, open_=True)
    ice_block("gelo", 256, 400)
    vinil("vinil", 512)
    campari("campari", 96, 192)
    capa("capa_vermelha", 256, 384)
    martini("martini", 192, 256)
    if len(sys.argv) > 1:   # recortes das artes originais (precisa das imagens de referência)
        ref = sys.argv[1]
        recorte(f"{ref}/gaston.png", (505, 795, 965, 1015), "pizza", 384)
        limpar_pizza("pizza")
