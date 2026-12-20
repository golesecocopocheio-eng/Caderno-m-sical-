"""Conserta os desenhos do Zé e do Gastão, que vieram recortados em retângulos.

Zé: tira o pelo cinza cortado que tapava as pernas e refaz a perna de trás (canela até a
barra da calça) espelhando a perna da frente, que está inteira no desenho.
Gastão: limpa a névoa branca em volta (alfa fraco), tira o pé de outro lutador que sobrou na
borda e o pedaço de rabo cortado em retângulo.

O original fica no histórico do git. Rode uma vez: python3 tools/reparar_arte.py
"""
import os, sys
import numpy as np, cv2
from PIL import Image
from scipy import ndimage

SPR = os.path.join(os.path.dirname(__file__), "..", "assets", "sprites")


def crop_alpha(arr):
    a = arr[..., 3] > 8
    ys = np.where(a.any(1))[0]; xs = np.where(a.any(0))[0]
    pad = 2
    return arr[max(0, ys[0] - pad):ys[-1] + pad + 1, max(0, xs[0] - pad):xs[-1] + pad + 1]


def ze():
    p = os.path.join(SPR, "ze.png")
    im = np.array(Image.open(p).convert("RGBA")); H, W = im.shape[:2]
    out = im.copy()
    hsv = cv2.cvtColor(im[..., :3], cv2.COLOR_RGB2HSV)
    yy, xx = np.mgrid[0:H, 0:W]
    # pelo cortado (contorno traçado à mão no desenho original de 312x677)
    poly = np.array([(145, 503), (165, 488), (280, 478), (312, 488), (312, 677), (120, 677),
                     (102, 618), (107, 573), (120, 538)], np.float32)
    poly = (poly * [W / 312.0, H / 677.0]).astype(np.int32)
    pelo = np.zeros((H, W), np.uint8); cv2.fillPoly(pelo, [poly], 1)
    pelo = (pelo > 0) | (yy > 0.86 * H)
    out[pelo, 3] = 0
    # perna da frente (lado esquerdo do desenho) da coxa até a barra
    x0, x1, y0, y1 = int(0.16 * W), int(0.50 * W), int(0.60 * H), int(0.865 * H)
    patch = out[y0:y1, x0:x1].copy()
    pm = patch[..., 3] > 0
    patch = patch[:, ::-1].copy()                       # espelha
    # posição: embaixo da perna de trás (que aparece até ~0.70 da altura, coluna ~0.66)
    cx = int(0.62 * W); top = int(0.60 * H)
    px0 = cx - patch.shape[1] // 2
    hh, ww = patch.shape[:2]
    canvas = out.copy()
    # o pedaço novo fica atrás do que já existe (atrás da paleta e da calça de cima)
    fade = np.clip((np.arange(hh) - 0) / (0.05 * H), 0, 1)[:, None]   # funde o alto com a calça
    for y in range(hh):
        Y = top + y
        if Y >= H: break
        for_x = slice(max(0, px0), min(W, px0 + ww))
        seg = patch[y, max(0, -px0):max(0, -px0) + (for_x.stop - for_x.start)]
        a_new = seg[:, 3:4].astype(float) / 255.0 * fade[y]
        a_old = canvas[Y, for_x, 3:4].astype(float) / 255.0
        # "por baixo": o antigo cobre o novo
        rgb = canvas[Y, for_x, :3] * a_old + seg[:, :3] * a_new * (1 - a_old)
        a = a_old + a_new * (1 - a_old)
        canvas[Y, for_x, :3] = np.where(a > 0, rgb / np.maximum(a, 1e-4), 0).astype(np.uint8)
        canvas[Y, for_x, 3] = (a[:, 0] * 255).astype(np.uint8)
    # tira sobras soltas pequenas
    lab, n = ndimage.label(canvas[..., 3] > 20)
    if n > 1:
        sizes = ndimage.sum(np.ones_like(lab), lab, range(1, n + 1))
        keep = np.isin(lab, 1 + np.where(sizes >= 0.002 * H * W)[0])
        canvas[~keep, 3] = 0
    Image.fromarray(crop_alpha(canvas), "RGBA").save(p)


def gastao():
    p = os.path.join(SPR, "gastao.png")
    im = np.array(Image.open(p).convert("RGBA")); H, W = im.shape[:2]
    out = im.copy()
    yy, xx = np.mgrid[0:H, 0:W]
    a = out[..., 3].astype(float)
    # névoa: alfa fraco some, o resto fica firme
    a = np.clip((a - 70) * 255.0 / 110.0, 0, 255)
    # pé de outro lutador na borda direita, e o pedaço de rabo cortado em retângulo à esquerda
    a[(xx > 0.925 * W) & (yy > 0.66 * H)] = 0
    a[(xx < 0.19 * W) & (yy < 0.545 * H)] = 0
    out[..., 3] = a.astype(np.uint8)
    lab, n = ndimage.label(out[..., 3] > 20)
    if n > 1:
        sizes = ndimage.sum(np.ones_like(lab), lab, range(1, n + 1))
        keep = np.isin(lab, 1 + np.where(sizes >= 0.002 * H * W)[0])
        out[~keep, 3] = 0
    Image.fromarray(crop_alpha(out), "RGBA").save(p)


# pedaços de OUTROS lutadores que sobraram na borda do desenho (caixas em frações da imagem);
# "claro" = só os pixels claros e sem cor dentro da caixa (resto de fundo/chão)
SOBRAS = {
    "cobra": [(0.92, 0.0, 1.0, 0.47)],                 # punho azul de outro lutador
    "galoturbo": [(0.0, 0.86, 0.10, 1.0)],            # sapato de outro lutador
    "onca": [(0.60, 0.80, 0.93, 1.0, "claro")],
    "naja": [(0.12, 0.78, 0.38, 1.0, "claro"), (0.0, 0.50, 0.12, 0.66, "claro"), (0.0, 0.50, 0.42, 1.0, "nevoa")],   # névoa branca        # pedaço de fundo entre as pernas
}


def limpar(id_):
    p = os.path.join(SPR, id_ + ".png")
    im = np.array(Image.open(p).convert("RGBA")); H, W = im.shape[:2]
    yy, xx = np.mgrid[0:H, 0:W]
    hsv = cv2.cvtColor(im[..., :3], cv2.COLOR_RGB2HSV)
    for box in SOBRAS[id_]:
        x0, y0, x1, y1 = box[:4]
        m = (xx >= x0 * W) & (xx < x1 * W) & (yy >= y0 * H) & (yy < y1 * H)
        if len(box) > 4 and box[4] == "claro":
            m &= (hsv[..., 1] < 60) & (hsv[..., 2] > 120)
        if len(box) > 4 and box[4] == "nevoa":
            m &= (hsv[..., 1] < 45) & (hsv[..., 2] > 165)
        im[m, 3] = 0
    # mesmo tamanho de imagem (as juntas marcadas continuam valendo)
    Image.fromarray(im, "RGBA").save(p)


def colar(dst, src_rgba, ox, oy, atras=False):
    """Cola src (RGBA) em dst na posição (ox, oy). atras=True: o que já existe fica na frente."""
    H, W = dst.shape[:2]; h, w = src_rgba.shape[:2]
    x0, y0 = max(0, ox), max(0, oy); x1, y1 = min(W, ox + w), min(H, oy + h)
    if x1 <= x0 or y1 <= y0:
        return
    s_ = src_rgba[y0 - oy:y1 - oy, x0 - ox:x1 - ox].astype(float)
    d_ = dst[y0:y1, x0:x1].astype(float)
    sa, da = s_[..., 3:4] / 255.0, d_[..., 3:4] / 255.0
    if atras:
        sa, da, s_, d_ = da, sa, d_, s_
    a = sa + da * (1 - sa)
    rgb = (s_[..., :3] * sa + d_[..., :3] * da * (1 - sa)) / np.maximum(a, 1e-4)
    dst[y0:y1, x0:x1, :3] = rgb.astype(np.uint8)
    dst[y0:y1, x0:x1, 3] = (a[..., 0] * 255).astype(np.uint8)


def pedaco(im, mask):
    out = im.copy(); out[..., 3] = np.where(mask, im[..., 3], 0)
    ys = np.where(mask.any(1))[0]; xs = np.where(mask.any(0))[0]
    return out[ys[0]:ys[-1] + 1, xs[0]:xs[-1] + 1], xs[0], ys[0]


def braco_espelhado(id_, ombro_origem, ombro_destino, apagar, margem_dir=0.0):
    """O braço que sumiu na borda é refeito espelhando o outro braço (guarda simétrica).
    O braço é tirado das peças do esqueleto (antebraço e braço de trás) e colado na frente."""
    p = os.path.join(SPR, id_ + ".png")
    im = np.array(Image.open(p).convert("RGBA")); H, W = im.shape[:2]
    yy, xx = np.mgrid[0:H, 0:W]
    rig = os.path.join(os.path.dirname(__file__), "..", "assets", "rigs")
    m = np.zeros((H, W), bool)
    for n in ("bua", "bfa"):
        L = np.array(Image.open(os.path.join(rig, "%s_L%s.png" % (id_, n))).convert("RGBA"))[..., 3]
        m |= L > 0
    m &= im[..., 3] > 0
    for (x0, y0, x1, y1) in apagar:
        im[(xx >= x0 * W) & (xx < x1 * W) & (yy >= y0 * H) & (yy < y1 * H), 3] = 0
    pad = int(W * margem_dir)
    if pad:
        im = np.concatenate([im, np.zeros((H, pad, 4), np.uint8)], 1)
    pc, px, py = pedaco(np.array(Image.open(p).convert("RGBA")), m)
    pc = pc[:, ::-1].copy()
    sx, sy = ombro_origem[0] * W, ombro_origem[1] * H
    # ombro de origem dentro do pedaço espelhado
    lx = (px + pc.shape[1] - 1) - sx; ly = sy - py
    dx, dy = ombro_destino[0] * W, ombro_destino[1] * H
    colar(im, pc, int(round(dx - lx)), int(round(dy - ly)))
    Image.fromarray(im, "RGBA").save(p)


def sapato_espelhado(id_, caixa_origem, base_origem, base_destino, apagar=(), pad_esq=0.0, pad_dir=0.0):
    """Refaz um sapato/canela que falta espelhando o outro pé (base = ponto de referência,
    em frações da imagem ORIGINAL). pad_* aumenta a imagem para o pé que saía da borda."""
    p = os.path.join(SPR, id_ + ".png")
    im = np.array(Image.open(p).convert("RGBA")); H, W = im.shape[:2]
    yy, xx = np.mgrid[0:H, 0:W]
    x0, y0, x1, y1 = caixa_origem
    m = (xx >= x0 * W) & (xx < x1 * W) & (yy >= y0 * H) & (yy < y1 * H) & (im[..., 3] > 0)
    pc, px, py = pedaco(im, m)
    pc = pc[:, ::-1].copy()
    for (a0, b0, a1, b1) in apagar:
        im[(xx >= a0 * W) & (xx < a1 * W) & (yy >= b0 * H) & (yy < b1 * H), 3] = 0
    pl, pr = int(W * pad_esq), int(W * pad_dir)
    if pl or pr:
        im = np.concatenate([np.zeros((H, pl, 4), np.uint8), im, np.zeros((H, pr, 4), np.uint8)], 1)
    bx, by = base_origem[0] * W, base_origem[1] * H
    lx = (px + pc.shape[1] - 1) - bx; ly = by - py
    colar(im, pc, int(round(base_destino[0] * W + pl - lx)), int(round(base_destino[1] * H - ly)), atras=True)
    Image.fromarray(im, "RGBA").save(p)


REFAZER = {
    # perna esquerda saía pela borda: canela e sapato refeitos espelhando a perna direita
    "gastao": lambda: (gastao(), sapato_espelhado("gastao", (0.45, 0.80, 1.0, 1.0), (0.72, 0.80), (0.03, 0.80),
                                                  pad_esq=0.22)),
    # ponta do sapato direito saía pela borda
    "galoouro": lambda: sapato_espelhado("galoouro", (0.0, 0.83, 0.33, 1.0), (0.12, 0.84), (0.93, 0.84),
                                         pad_dir=0.10),
    # braço direito saía da imagem: refeito espelhando o esquerdo
    "boto": lambda: braco_espelhado("boto", (0.18, 0.23), (0.80, 0.22), [(0.92, 0.0, 1.0, 0.42)], 0.12),
    "jaguar": lambda: braco_espelhado("jaguar", (0.20, 0.25), (0.78, 0.25), [(0.93, 0.0, 1.0, 0.45)], 0.12),
    # pedaço da perna direita (entre a calça e o tênis) faltando: tênis de cano alto refeito
    "puma": lambda: sapato_espelhado("puma", (0.03, 0.82, 0.40, 1.0), (0.22, 0.98), (0.79, 0.95),
                                     apagar=[(0.55, 0.81, 1.0, 1.0)]),
}


if __name__ == "__main__":
    for f in (sys.argv[1:] or ["ze"] + list(SOBRAS) + list(REFAZER)):
        if f in SOBRAS:
            limpar(f)
        elif f in REFAZER:
            REFAZER[f]()
        else:
            {"ze": ze, "gastao": gastao}[f]()
        print("consertado:", f)
