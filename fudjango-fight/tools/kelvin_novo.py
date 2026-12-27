"""Recorte da arte nova do Kelvin (três vistas, enviada pelo Sanka em 27/12/2026): a vista de frente, com os braços
soltos e tênis, vira assets/sprites/kelvin.png. Só tira o fundo: rosto, corpo e roupa são os pixels da arte.
Uso: python3 tools/kelvin_novo.py <arte.png>"""
import os, sys
import cv2
import numpy as np
from scipy import ndimage as nd

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# contorno dos dois tênis (a sombra do chão encosta neles), ampliado 5x a partir de (20, 870) e (330, 870)
PE_E = [(415, 60), (415, 80), (370, 90), (355, 130), (355, 195), (325, 210), (325, 245), (245, 375), (165, 440), (140, 490), (120, 515), (112, 560), (122, 598), (200, 605), (300, 605), (430, 615), (500, 595), (523, 550), (600, 547), (670, 535), (690, 500), (675, 440), (665, 400), (645, 385), (650, 230), (630, 170), (612, 155), (612, 60)]
PE_D = [(1090, 60), (1095, 155), (1065, 175), (1050, 230), (1050, 390), (1030, 405), (1012, 500), (1030, 535), (1100, 550), (1180, 552), (1190, 590), (1250, 612), (1330, 610), (1560, 605), (1585, 590), (1592, 550), (1580, 515), (1560, 490), (1530, 440), (1462, 380), (1385, 250), (1385, 210), (1350, 195), (1350, 110), (1320, 85), (1280, 80), (1280, 60)]


def recorta(arte):
    im = cv2.imread(arte)[:, 100:600]
    H, W = im.shape[:2]; f = im.astype(np.float32)
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32); x = xx / W - .5; y = yy / H - .5
    # o fundo é um degradê liso: ajusta uma superfície nele e o que difere dela é o boneco
    A = np.stack([np.ones_like(x), x, y, x * x, y * y, x * y, y ** 3, x * x * y, x * y * y, y ** 4, x ** 4, x ** 3], -1).reshape(-1, 12)
    s = np.zeros((H, W), bool)
    s[:, :40] = s[:, -32:] = s[:8] = True; s[:250, :85] = s[:130, :190] = s[:130, 310:] = s[:250, 425:] = s[700:860, 215:300] = True; s[930:] = False
    sel = s.reshape(-1); bg = np.zeros_like(f)
    for c in range(3):
        bg[..., c] = (A @ np.linalg.lstsq(A[sel], f[..., c].reshape(-1)[sel], rcond=None)[0]).reshape(H, W)
    d = np.abs(cv2.GaussianBlur(f, (0, 0), .7) - bg).max(-1)
    m = d > 9; m[900:] = False
    m = cv2.morphologyEx(m.astype(np.uint8), cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (5, 5)))
    m = nd.binary_fill_holes(m)
    l, n = nd.label(nd.binary_opening(m, iterations=2)); m = l == 1 + np.argmax(nd.sum(m, l, range(1, n + 1)))
    pe = np.zeros((H * 4, W * 4), np.uint8)
    for p, ox, dx in ((PE_E, 20, 0), (PE_D, 330, 900)):
        cv2.fillPoly(pe, [np.array([(((a - dx) / 5 + ox) * 4, (b / 5 + 870) * 4) for a, b in p]).round().astype(np.int32)], 255)
    pe = cv2.resize(pe, (W, H), interpolation=cv2.INTER_AREA) / 255.0
    corpo = m.astype(np.float32); corpo[897:] = 0
    corpo = np.maximum(corpo, (pe > .5).astype(np.float32))
    # tira farpas e alisa a beira
    k = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (5, 5))
    corpo = cv2.morphologyEx(cv2.morphologyEx(corpo, cv2.MORPH_OPEN, k), cv2.MORPH_CLOSE, k)
    al = np.clip((cv2.GaussianBlur(corpo, (0, 0), 1.1) - .42) / .42, 0, 1)
    dentro = cv2.erode(corpo, np.ones((5, 5))) > 0; kd = dentro.astype(np.float32)
    viz = cv2.GaussianBlur(f * kd[..., None], (0, 0), 1.6) / np.maximum(cv2.GaussianBlur(kd, (0, 0), 1.6), 1e-3)[..., None]
    cor = np.where((al > .98)[..., None], f, viz * (al < .98)[..., None] + f * (al >= .98)[..., None])
    ys, xs = np.where(al > .5); y0, y1, x0, x1 = ys.min() - 1, ys.max() + 2, xs.min() - 1, xs.max() + 2
    print("caixa", x0, y0, x1, y1)
    pre = np.dstack([cor * al[..., None], al * 255])[y0:y1, x0:x1].astype(np.float32)
    h = 720; w = int(round((x1 - x0) * h / (y1 - y0)))
    o = cv2.resize(pre, (w, h), interpolation=cv2.INTER_AREA); a = np.clip(o[..., 3:], 0, 255)
    return np.clip(np.dstack([np.where(a > 1, o[..., :3] * 255 / np.maximum(a, 1), 0), a]), 0, 255).astype(np.uint8)


if __name__ == "__main__":
    cv2.imwrite(os.path.join(ROOT, "assets", "sprites", "kelvin.png"), recorta(sys.argv[1]))
