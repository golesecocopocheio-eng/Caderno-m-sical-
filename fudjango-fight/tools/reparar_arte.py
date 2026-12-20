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
    "onca": [(0.60, 0.80, 0.93, 1.0, "claro")],        # pedaço de fundo entre as pernas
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
        im[m, 3] = 0
    # mesmo tamanho de imagem (as juntas marcadas continuam valendo)
    Image.fromarray(im, "RGBA").save(p)


if __name__ == "__main__":
    for f in (sys.argv[1:] or ["ze", "gastao"] + list(SOBRAS)):
        if f in SOBRAS:
            limpar(f)
        else:
            {"ze": ze, "gastao": gastao}[f]()
        print("consertado:", f)
