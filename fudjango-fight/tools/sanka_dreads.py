"""Dreads compridos do SANKA (artes de 27/12/2026): a peça que cai pelas costas, atrás das pernas.
Os dreads visíveis são os pixels da arte. O pedaço que a perna e o violão escondem é completado com os próprios
dreads ao lado, para não abrir buraco quando a perna sai da frente. Usado por make_rigs.py (chave "rabo")."""
import os
import cv2
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

SPR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "sprites")
RAIZ = (0.30, 0.19)      # nascem na nuca, por trás do ombro
VIOLAO = [(4, 41), (7, 46.6), (9.6, 49.4), (12.4, 51.4), (15.5, 52.7), (20, 53.4), (24, 53.3), (27, 52.8), (30, 51.6),
          (33, 50), (36, 48), (39, 46), (39, 36), (4, 36)]

PERNA = [(26.3, 50), (26.6, 60), (27, 65), (26.2, 69), (26.5, 71), (25.8, 74), (25, 78), (25, 81), (23.9, 83.5), (24.2, 85), (23.9, 87.8),
         (35.3, 87.8), (36, 85), (35, 82), (35.4, 78), (36, 74), (37.2, 70), (38, 67), (39.5, 63), (41.2, 57), (43, 53), (43, 50)]
# até onde os dreads podem ir: a beira de dentro da perna da frente
LADO = [(0, 49), (43.2, 49), (43.4, 53.6), (46.6, 58.5), (49.6, 65), (50.6, 69), (51, 80), (52.4, 88), (52.4, 100), (0, 100)]


def _poly(pts, W, H):
    im = Image.new("L", (W, H), 0)
    ImageDraw.Draw(im).polygon([(x * W / 100.0, y * H / 100.0) for x, y in pts], fill=255)
    return np.array(im) > 127


def mascara(arr):
    """onde, na arte, o que aparece é dread solto (abaixo do violão)"""
    H, W = arr.shape[:2]; a = arr[..., 3] > 60
    yy, xx = np.mgrid[0:H, 0:W]
    hsv = cv2.cvtColor(arr[..., :3], cv2.COLOR_RGB2HSV).astype(int)
    azul = a & (hsv[..., 0] > 92) & (hsv[..., 0] < 126) & (hsv[..., 1] > 60) & (hsv[..., 2] > 45) & (yy > 0.44 * H) & (yy < 0.885 * H)
    # calça = miolo da perna (contorno à mão) mais o jeans azul da beira, com o contorno preto e os fios dos rasgos
    pol = _poly(PERNA, W, H)
    beira = ndimage.binary_dilation(pol, iterations=9)
    fio = (hsv[..., 2] > 140) & (hsv[..., 1] < 70) & ndimage.binary_dilation(azul, iterations=14)
    calca = ndimage.binary_erosion(pol, iterations=6) | ndimage.binary_dilation(ndimage.binary_opening(azul, iterations=1) & beira, iterations=4) | ndimage.binary_dilation(fio & beira & a, iterations=1)
    calca |= ndimage.binary_dilation(ndimage.binary_opening(azul, iterations=1), iterations=4)   # e a perna da frente
    # bota: a silhueta dela na arte 1, onde os dreads não chegam no chão
    ref = np.array(Image.open(os.path.join(SPR, "sanka.png")).convert("RGBA"))[..., 3] > 60
    bota = ndimage.binary_dilation(ref & (yy > 0.862 * H), iterations=1)
    zona = (yy > 0.49 * H) & _poly(LADO, W, H) & ~_poly(VIOLAO, W, H)
    m = a & zona & ~calca & ~bota
    # farelo de contorno que sobrou na beira da calça não é dread
    lab, n = ndimage.label(ndimage.binary_opening(m, iterations=2))
    if n:
        t = ndimage.sum(np.ones_like(lab), lab, range(1, n + 1))
        bom = np.isin(lab, 1 + np.where(t > 150)[0])
        m &= ndimage.binary_dilation(bom, iterations=4)
    return m


def desenho(id_):
    arr = np.array(Image.open(os.path.join(SPR, id_ + ".png")).convert("RGBA"))
    H, W = arr.shape[:2]
    m = mascara(arr)
    suave = np.clip(cv2.GaussianBlur(ndimage.binary_dilation(m, iterations=1).astype(np.float32), (0, 0), 0.8), 0, 1) * arr[..., 3] / 255.0
    suave[~ndimage.binary_dilation(m, iterations=1)] = 0
    cor = arr[..., :3].astype(np.float32)
    # frestinhas do fundo claro entre um dread e outro viram sombra (piscavam brancas em cenário escuro)
    hv = cv2.cvtColor(arr[..., :3], cv2.COLOR_RGB2HSV).astype(int)
    clara = ndimage.binary_dilation((hv[..., 2] > 135) & (hv[..., 1] < 75) & (arr[..., 3] > 0), iterations=2) & ((hv[..., 1] < 95) | (hv[..., 2] < 60))
    cor[clara & m] = (22, 15, 12)
    # faixa de dreads inteiros, do lado de fora da perna de trás, usada como tecido do pedaço escondido
    x0, x1 = int(0.155 * W), int(0.255 * W); n = x1 - x0
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    v = np.where(yy < 0.545 * H, 2 * 0.545 * H - yy, yy)     # atrás do violão: o mesmo desenho, para cima
    t = np.floor((xx - x0) / n); u = x0 + (xx - x0) % n; v = v + t * 0.021 * H     # cada faixa um pouco mais para baixo: não fica repetido
    pre = np.dstack([cor * suave[..., None], suave])
    tec = cv2.remap(pre, u, v, cv2.INTER_LINEAR)
    esc = (~m) & (xx > 0.155 * W) & (xx < 0.425 * W) & (yy > 0.40 * H)
    esc = cv2.GaussianBlur(esc.astype(np.float32), (0, 0), 0.8)
    al = suave + tec[..., 3] * esc * (1 - suave)
    rgb = (cor * suave[..., None] + tec[..., :3] * (esc * (1 - suave))[..., None]) / np.maximum(al, 1e-3)[..., None]
    # só vale onde a arte tem alguma coisa na frente: parado, a silhueta continua igual à arte
    al = al * np.maximum(arr[..., 3] / 255.0, 0)
    return np.clip(rgb, 0, 255), al
