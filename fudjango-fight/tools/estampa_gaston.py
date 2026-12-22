#!/usr/bin/env python3
"""Troca a estampa da camisa do Gaston (marca registrada) por um rato desenhado para o jogo.
Mexe só nos pixels da estampa, em assets/sprites/gaston.png e assets/rigs/gaston_Lbody.png."""
import math, os
import cairocffi as cairo, cv2, numpy as np
from PIL import Image
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))


def rato(w):
    """Cabeça de rato de frente, orelhas grandes, cara de bravo e dentões (desenho próprio). RGBA w x w."""
    k = 8; S = w * k
    sf = cairo.ImageSurface(cairo.FORMAT_ARGB32, S, S); c = cairo.Context(sf); c.scale(S / 100, S / 100)
    c.set_line_join(cairo.LINE_JOIN_ROUND); c.set_line_cap(cairo.LINE_CAP_ROUND)
    P = (.03, .03, .04)
    def pinta(cor, esp=3.4):
        c.set_source_rgb(*cor); c.fill_preserve(); c.set_source_rgb(*P); c.set_line_width(esp); c.stroke()
    def espelha(f):
        for s in (1, -1):
            c.save(); c.translate(50, 0); c.scale(s, 1); f(); c.restore()
    def orelha():
        c.move_to(12, 36); c.curve_to(8, 8, 28, -2, 42, 8); c.curve_to(52, 22, 42, 44, 26, 48); c.close_path(); pinta((.56, .57, .62))
        c.move_to(18, 34); c.curve_to(16, 16, 28, 8, 37, 14); c.curve_to(43, 24, 36, 36, 26, 41); c.close_path(); pinta((.96, .47, .47), 1.6)
    espelha(orelha)
    # dentes
    c.rectangle(42.5, 80, 7.5, 14); pinta((1, 1, .95), 2.2); c.rectangle(50, 80, 7.5, 14); pinta((1, 1, .95), 2.2)
    # cabeça que afina até o focinho
    c.move_to(50, 24); c.curve_to(70, 22, 82, 38, 78, 54); c.curve_to(76, 66, 64, 74, 60, 82)
    c.curve_to(56, 87, 44, 87, 40, 82); c.curve_to(36, 74, 24, 66, 22, 54); c.curve_to(18, 38, 30, 22, 50, 24); c.close_path(); pinta((.56, .57, .62))
    # focinho claro
    c.move_to(50, 54); c.curve_to(58, 60, 62, 70, 58, 79); c.curve_to(54, 83, 46, 83, 42, 79); c.curve_to(38, 70, 42, 60, 50, 54); c.close_path()
    c.set_source_rgb(.80, .81, .85); c.fill()
    def olho():
        c.move_to(7, 53); c.line_to(25, 42); c.curve_to(26, 52, 18, 58, 7, 53); c.close_path(); pinta((1, .84, .1), 2.4)
        c.arc(16.5, 50.5, 2.6, 0, 7); c.set_source_rgb(*P); c.fill()
        c.move_to(4, 49); c.line_to(27, 36); c.set_line_width(5); c.stroke()
        for y0, y1 in ((70, 64), (75, 75)):
            c.move_to(12, y0); c.line_to(40, y1); c.set_source_rgb(1, 1, 1); c.set_line_width(2); c.stroke()
    espelha(olho)
    c.save(); c.translate(50, 71); c.scale(1, .8); c.arc(0, 0, 7.5, 0, 2 * math.pi); c.restore(); pinta((.95, .16, .16), 2.4)
    c.arc(47.5, 69, 1.7, 0, 7); c.set_source_rgb(1, .8, .8); c.fill()
    a = np.frombuffer(bytes(sf.get_data()), np.uint8).reshape(S, S, 4).astype(np.float32)
    al = a[..., 3:] / 255; rgb = np.where(al > 0, a[..., 2::-1] / np.maximum(al, 1e-4), 0)
    im = Image.fromarray(np.dstack([rgb, a[..., 3]]).clip(0, 255).astype(np.uint8), 'RGBA')
    return im.resize((w, w), Image.LANCZOS)


def troca(f, area):
    im = Image.open(f).convert('RGBA'); a = np.array(im); x0, y0, x1, y1 = area
    rgb = a[..., :3].astype(int); cor = (rgb.max(2) - rgb.min(2) > 38) | (rgb.max(2) > 90)
    m = np.zeros(a.shape[:2], np.uint8); m[y0:y1, x0:x1] = cor[y0:y1, x0:x1] * 255
    assert m.any(), f + ': estampa já trocada'
    ys, xs = np.nonzero(m); print(f, 'estampa em', xs.min(), ys.min(), xs.max(), ys.max())
    cx, cy = (xs.min() + xs.max()) / 2, (ys.min() + ys.max()) / 2
    m = cv2.dilate(m, np.ones((5, 5), np.uint8))
    novo = cv2.inpaint(a[..., :3].copy(), m, 4, cv2.INPAINT_TELEA)
    gr = np.random.default_rng(3).normal(0, 1.6, m.shape)[..., None]          # leve textura do tecido
    a[..., :3] = np.where(m[..., None] > 0, np.clip(novo + gr, 0, 255), a[..., :3]).astype(np.uint8)
    out = Image.fromarray(a, 'RGBA'); L = 74; e = rato(L)
    # o desenho entra só onde já havia tecido (o contorno do boneco não muda)
    camada = Image.new('RGBA', im.size); camada.paste(e, (round(cx - L / 2), round(cy - L / 2)))
    b = np.array(Image.alpha_composite(out, camada)); b[..., 3] = a[..., 3]
    Image.fromarray(b, 'RGBA').save(f)


if __name__ == '__main__':
    troca('assets/sprites/gaston.png', (172, 160, 252, 246))
    troca('assets/rigs/gaston_Lbody.png', (83, 160, 163, 246))
