"""Retratos com pedaço faltando: refeitos com a arte já completada, no mesmo enquadramento de antes (26/12/2026)."""
import os
import cv2
import numpy as np
from PIL import Image

R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def premul(a):
    a = a.astype(np.float32); return np.dstack([a[..., :3] * a[..., 3:] / 255, a[..., 3:]])


for i in ("barolo", "jurema", "jacare"):
    pp = os.path.join(R, "assets", "img", "portrait_%s.png" % i)
    ret = premul(np.array(Image.open(pp).convert("RGBA"))); spr = premul(np.array(Image.open(os.path.join(R, "assets", "sprites", i + ".png")).convert("RGBA")))
    melhor = None
    g = cv2.cvtColor(ret[..., :3].astype(np.uint8), cv2.COLOR_RGB2GRAY); gs = cv2.cvtColor(spr[..., :3].astype(np.uint8), cv2.COLOR_RGB2GRAY)
    for flip in (False, True):
        g2 = gs[:, ::-1] if flip else gs
        for e in np.geomspace(.3, 3.2, 90):   # pixels da arte por pixel do retrato
            n = int(round(150 * e))
            if n < 24 or n > min(gs.shape): continue
            t = cv2.resize(g[50:200, 50:200], (n, n), interpolation=cv2.INTER_AREA)
            m = cv2.matchTemplate(g2, t, cv2.TM_CCOEFF_NORMED); _, v, _, (x, y) = cv2.minMaxLoc(m)
            if melhor is None or v > melhor[0]: melhor = (v, e * 1.0, x, y, flip, n)
    v, _, x, y, flip, n = melhor; e = n / 150.0
    print(i, "encaixe %.3f escala %.3f" % (v, e))
    if v < .9: continue
    s = spr[:, ::-1] if flip else spr
    M = np.array([[1 / e, 0, 50 - x / e], [0, 1 / e, 50 - y / e]], np.float32)
    o = cv2.warpAffine(s.copy(), M, (256, 256), flags=cv2.INTER_AREA if e > 1 else cv2.INTER_CUBIC, borderValue=(0, 0, 0, 0))
    o = np.clip(o, 0, 255); al = o[..., 3:]
    Image.fromarray(np.dstack([np.clip(o[..., :3] * 255 / np.maximum(al, 1), 0, 255), al]).astype(np.uint8)).save(pp)
