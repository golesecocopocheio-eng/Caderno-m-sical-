"""Caixa de som do Evilásio (arte pintada de 24/12/2026): recortada da própria arte (sprites/evilasio.png)
para ficar no chão ao lado dele durante a luta (ficha "no_chao"). O pedaço escondido atrás da canela e do
tênis é completado com a própria caixa (inpaint). Saída: assets/img/fx/evilasio_caixa.png
Uso: python3 tools/evilasio_caixa.py"""
import os
import cv2
import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CAIXA = [(0, 79), (17, 78.6), (18, 73), (28, 73), (29, 77.5), (44, 78.5), (44, 89), (40, 97), (30, 99), (5, 98.5), (0, 95)]
TOPO = 78.6   # acima disto só a alça
PERNA = [[(30, 69), (41, 69), (39.5, 76), (36.5, 82), (35.5, 87), (27, 87), (28, 80), (29, 74)],
         [(27.5, 86), (32.7, 86.9), (34, 89.1), (34.6, 91.3), (34.6, 93.6), (33.3, 95.2), (30.7, 96.3), (26.1, 98),
          (21.6, 99.1), (20.3, 98), (21.6, 96.3), (24.8, 95.2), (27.5, 94.1), (28.8, 92.4), (28.1, 90.2), (27.5, 88)]]


def poly(pts, W, H):
    m = np.zeros((H, W), np.uint8)
    cv2.fillPoly(m, [np.int32([(x * W / 100.0, y * H / 100.0) for x, y in pts])], 255)
    return m > 0


im = cv2.imread(os.path.join(ROOT, "assets", "sprites", "evilasio.png"), cv2.IMREAD_UNCHANGED)
H, W = im.shape[:2]
a = im[..., 3] > 60
cx = poly(CAIXA, W, H)
hsv = cv2.cvtColor(im[..., :3], cv2.COLOR_BGR2HSV)
pele = (hsv[..., 0] >= 3) & (hsv[..., 0] <= 28) & (hsv[..., 1] > 50) & (hsv[..., 2] > 35)
perna = (poly(PERNA[0], W, H) & pele) | poly(PERNA[1], W, H)
perna = cv2.dilate(perna.astype(np.uint8), np.ones((5, 5), np.uint8)) > 0
dono = cx & a & ~perna
# a caixa é um bloco: o corpo dela (abaixo da alça) é o contorno convexo do que aparece;
# o que a perna escondia ali dentro é completado
yy = np.arange(H)[:, None] * np.ones((1, W))
corpo = dono & (yy >= TOPO * H / 100.0)
n, lab, st, _ = cv2.connectedComponentsWithStats(corpo.astype(np.uint8))
pts = np.concatenate([np.column_stack(np.where(lab == i)[::-1]) for i in range(1, n) if st[i, 4] > 200])
hull = np.zeros((H, W), np.uint8); cv2.fillPoly(hull, [cv2.convexHull(pts.astype(np.int32))], 255)
cheio = ((hull > 0) & (yy <= 96.5 * H / 100.0)) | (dono & (yy < TOPO * H / 100.0))
# restinho de pele/tênis colado na beira da perna também é completado com a caixa
resto = cv2.dilate(perna.astype(np.uint8), np.ones((13, 13), np.uint8)) > 0
buraco = cheio & (~dono | resto)
fonte = np.where((dono & ~resto)[..., None], im[..., :3], np.uint8(18))   # só a própria caixa serve de fonte
rgb = cv2.inpaint(fonte, (buraco | ~(dono & ~resto)).astype(np.uint8) * 255 & (cv2.dilate(cheio.astype(np.uint8), np.ones((9, 9), np.uint8)) * 255), 6, cv2.INPAINT_TELEA)
out = np.dstack([np.where(buraco[..., None], rgb, im[..., :3]), np.where(cheio, np.maximum(im[..., 3], buraco * 255), 0)]).astype(np.uint8)
ys, xs = np.where(out[..., 3] > 0)
out = out[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
cv2.imwrite(os.path.join(ROOT, "assets", "img", "fx", "evilasio_caixa.png"), out)
print(out.shape, "altura %.3f, centro x %.3f, base %.3f" % ((ys.max() - ys.min() + 1) / H, (xs.min() + xs.max()) / 2 / W, ys.max() / H))
