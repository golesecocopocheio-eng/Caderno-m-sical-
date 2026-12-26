"""Mão do Lucas sem o microfone (26/12/2026, pedido do Sanka): o microfone só aparece quando ele canta.
Lê assets/rigs/lucas_Lffa.png (com microfone) e grava assets/rigs/lucas_Lffa_livre.png. Rodar depois de make_rigs.py lucas."""
import os
import cv2
import numpy as np
from PIL import Image

R = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "rigs")
a = np.array(Image.open(os.path.join(R, "lucas_Lffa.png")).convert("RGBA"))
H, W = a.shape[:2]


def m(p, f=4):
    k = np.zeros((H * f, W * f), np.uint8)
    cv2.fillPoly(k, [np.round(np.array(p, float) * f).astype(np.int32)], 255)
    return cv2.resize(k, (W, H), interpolation=cv2.INTER_AREA).astype(np.float32) / 255


cabeca = m([(3, 15), (9, 6), (22, 6), (28, 13.5), (26, 17), (25.4, 21), (28.6, 24.6), (28.6, 29.4), (24, 28.4), (21.6, 31), (21, 35), (9, 34)])
corpo = m([(45.6, 39), (49, 35), (53, 33.6), (59, 34), (68, 40), (82, 47), (93, 57), (88, 69), (76, 65), (62, 58.6), (52, 53), (45, 48.6)])
mao = m([(40, 30), (60, 26), (66, 34), (69.6, 42), (71, 52), (70.6, 60), (72, 70), (46, 66), (40, 48)])
falta = (corpo > 0.05) & (mao > 0)
pele = cv2.inpaint(a[..., :3], (np.maximum(corpo, 1 - (a[..., 3] > 200)) > 0.05).astype(np.uint8), 7, cv2.INPAINT_TELEA).astype(np.float32)
pele = np.where(falta[..., None], cv2.GaussianBlur(pele, (0, 0), 1.6), pele)
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
# dobra da palma: sombra embaixo dos dedos
d = np.abs((yy - 37) - (xx - 46) * 0.62) / 5.0
pele *= (1 - 0.38 * np.exp(-d ** 2) * (xx > 44) * (xx < 66))[..., None]
o = a.astype(np.float32)
o[..., :3] = np.where(falta[..., None], pele, o[..., :3])
al = o[..., 3] * (1 - cabeca) * (1 - corpo * (1 - mao))
o[..., 3] = np.where(falta, np.maximum(al, mao * 255), al)
o[o[..., 3] < 1] = 0
Image.fromarray(np.clip(o, 0, 255).astype(np.uint8)).save(os.path.join(R, "lucas_Lffa_livre.png"))
