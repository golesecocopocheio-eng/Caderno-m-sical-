"""SANKA BRUNELLI: artes novas que ele mandou em 27/12/2026 (1000369606, 607, 610 e 611).
Só recorta o fundo, alinha e reduz: rosto, cabelo, roupa e violão são os pixels da arte dele, nada é repintado.
  sanka   = turbante vermelho e verde (606)  boneco normal (pedido dele em 27/12/2026: cabelo solto só no superpoder)
  sanka_2 = dreads mais compridos (610)      Modo Boas Vibrações
  sanka_3 = dreads até o chão (611)          super
  sanka_4 = dreads (1000369607)              guardada, sem uso no jogo
As três primeiras saem no MESMO enquadramento, com o violão e as botas no mesmo lugar (o jogo troca só a textura).
Uso: python3 tools/sanka_artes_novas.py <607.png> <610.png> <611.png> <606.png>; depois make_rigs.py sanka sanka_2 sanka_3 sanka_4"""
import os, sys
import cv2
cv2.setRNGSeed(1)
import numpy as np
from scipy import ndimage

SPR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "sprites")
ALTO = 960
# onde pode haver vão entre os dreads, o braço e o corpo (x0, y0, x1, y1 em fração da arte)
VAOS = [(0.20, 0.545, 0.33, 1.0), (0.33, 0.69, 0.395, 1.0), (0.474, 0.545, 0.53, 0.75), (0.45, 0.80, 0.60, 1.0), (0.395, 0.86, 0.42, 0.88), (0.70, 0.87, 0.72, 0.89), (0.66, 0.30, 0.76, 0.36), (0.30, 0.10, 0.42, 0.20), (0.54, 0.09, 0.62, 0.20), (0.355, 0.325, 0.375, 0.342)]


def recorta(arq):
    im = cv2.imread(arq, cv2.IMREAD_COLOR)
    f = im.astype(np.float32); H, W = im.shape[:2]
    bg = np.median(np.r_[f[:60, :60].reshape(-1, 3), f[:60, -60:].reshape(-1, 3), f[300:900, :60].reshape(-1, 3)], 0)
    d = np.sqrt(((f - bg) ** 2).sum(2))
    claro = d < 34
    # a sombra do chão é uma mancha marrom clara, sem contorno, só embaixo das botas (as botas são cinza sem cor)
    b_, g_, r_ = [cv2.GaussianBlur(f[..., i], (0, 0), 1.0) for i in range(3)]
    chao = np.arange(H)[:, None] > 0.925 * H
    sombra = chao & (r_ - b_ > 9) & (r_ > 100)
    claro |= ndimage.binary_opening(sombra, iterations=1)
    claro = ndimage.binary_opening(claro, iterations=1)
    lab, n = ndimage.label(claro)
    borda = np.unique(np.r_[lab[0], lab[-1], lab[:, 0], lab[:, -1]])
    fundo = np.isin(lab, borda[borda > 0])
    # vãos fechados (entre os dreads, entre o braço e o corpo): mesma cor lisa do fundo.
    # Fora da área do violão, do rosto e dos rasgos da calça, onde o branco é do desenho.
    for i, sl in enumerate(ndimage.find_objects(lab), 1):
        if i in borda or sl is None: continue
        m = lab[sl] == i; t = int(m.sum())
        if t < 14: continue
        c = f[sl][m]; cy = (sl[0].start + sl[0].stop) / 2 / H; cx_ = (sl[1].start + sl[1].stop) / 2 / W
        # vão de verdade: creme do fundo (não o branco azulado dos adesivos) e longe do violão, rosto e rasgos
        q = np.median(c, 0)
        if os.environ.get("VER"): print("   ?", "x %.3f y %.3f" % (cx_, cy), t, q, c.std(0).max().round(1))
        if np.abs(q - bg).max() < 16 and (cy < 0.3 or cy > 0.4 or q[2] - q[0] > 6) and any(x0 < cx_ < x1 and y0 < cy < y1 for x0, y0, x1, y1 in VAOS):
            fundo[sl] |= m
            print("  vao", os.path.basename(arq), "x", sl[1].start, sl[1].stop, "y", sl[0].start, sl[0].stop, t)
    corpo = ~fundo
    l2, n2 = ndimage.label(corpo)
    corpo = l2 == 1 + int(np.argmax(ndimage.sum(corpo, l2, range(1, n2 + 1))))
    # beira: quanto do pixel é contorno e quanto é fundo; a cor vem do contorno logo ali dentro (sem halo claro)
    dentro = ndimage.binary_erosion(corpo, iterations=2)
    k = dentro.astype(np.float32)
    viz = cv2.GaussianBlur(f * k[..., None], (0, 0), 1.6) / np.maximum(cv2.GaussianBlur(k, (0, 0), 1.6), 1e-3)[..., None]
    dv = np.maximum(np.sqrt(((viz - bg) ** 2).sum(2)), 60)
    al = np.where(dentro, 1.0, np.where(ndimage.binary_dilation(corpo, iterations=1), np.clip(d / dv * 1.05 - 0.08, 0, 1), 0)).astype(np.float32)
    cor = np.where(dentro[..., None], f, viz)
    return cor, al


def alinha(ref, mov):
    """desloca/escala de leve a arte mov para o violão, a camisa e as botas caírem em cima da arte ref"""
    g = [cv2.GaussianBlur(cv2.cvtColor(np.clip(c * a[..., None], 0, 255).astype(np.uint8), cv2.COLOR_BGR2GRAY), (0, 0), 1.2) for c, a in (ref, mov)]
    s = cv2.SIFT_create(6000); (k0, d0), (k1, d1) = (s.detectAndCompute(x, None) for x in g)
    ms = [m for m, q in cv2.BFMatcher().knnMatch(d0, d1, k=2) if m.distance < 0.7 * q.distance]
    p0 = np.float32([k0[m.queryIdx].pt for m in ms]); p1 = np.float32([k1[m.trainIdx].pt for m in ms])
    M, inl = cv2.estimateAffinePartial2D(p1, p0, ransacReprojThreshold=4)
    r = np.linalg.norm(p1 @ M[:, :2].T + M[:, 2] - p0, axis=1)[inl[:, 0] > 0]
    print("  alinhamento: %d pontos de %d, erro medio %.2f px, escala %.4f, desloca %s" % (inl.sum(), len(ms), r.mean(), np.hypot(*M[:, 0]), M[:, 2].round(1)))
    H, W = ref[1].shape
    pre = np.dstack([mov[0] * mov[1][..., None], mov[1]])
    pre = cv2.warpAffine(pre, M, (W, H), flags=cv2.INTER_CUBIC)
    a = np.clip(pre[..., 3], 0, 1)
    return np.clip(pre[..., :3] / np.maximum(a, 1e-3)[..., None], 0, 255) * (a > 0.004)[..., None], a


def salva(id_, art, cx):
    cor, al = art; x0, y0, x1, y1 = cx
    pre = np.dstack([cor * al[..., None], al * 255])[y0:y1, x0:x1]
    w = int(round((x1 - x0) * ALTO / (y1 - y0)))
    o = cv2.resize(pre, (w, ALTO), interpolation=cv2.INTER_AREA)
    a = o[..., 3:]
    rgb = np.where(a > 1, o[..., :3] * 255 / np.maximum(a, 1), 0)
    cv2.imwrite(os.path.join(SPR, id_ + ".png"), np.clip(np.dstack([rgb, a]) + 0.5, 0, 255).astype(np.uint8), [cv2.IMWRITE_PNG_COMPRESSION, 9])
    print(id_, w, ALTO, cx)


def caixa(als):
    m = np.max(als, 0) > 0.3
    ys, xs = np.where(m); g = 4
    H, W = m.shape
    return max(xs.min() - g, 0), max(ys.min() - g, 0), min(xs.max() + g + 1, W), min(ys.max() + g + 1, H)


if __name__ == "__main__":
    a1, a2, a3, a4 = [recorta(p) for p in sys.argv[1:5]]
    a2 = alinha(a1, a2); a3 = alinha(a1, a3)
    cx = caixa([a1[1], a2[1], a3[1]])
    for i, a in (("sanka_4", a1), ("sanka_2", a2), ("sanka_3", a3)): salva(i, a, cx)
    salva("sanka", a4, caixa([a4[1]]))
    # retrato da tela de escolha: o rosto da arte 1, com o fundo dela
    im = cv2.imread(sys.argv[1]); im = cv2.copyMakeBorder(im, 24, 0, 0, 0, cv2.BORDER_REPLICATE)
    im[:30, 480:600] = np.where(im[:30, 480:600].min(2, keepdims=True) < 200, im[2, 20], im[:30, 480:600]) if im[24, 480:600].min() < 200 else im[:30, 480:600]
    cv2.imwrite(os.path.join(os.path.dirname(SPR), "img", "portrait_sanka.png"), cv2.resize(im[4:354, 375:725], (256, 256), interpolation=cv2.INTER_AREA))
