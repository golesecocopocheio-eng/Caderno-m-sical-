"""Mama Cadela: prepara a arte oficial de frente (Sanka, 26/12/2026) para o jogo.
O desenho não muda; as pernas só ficam mais juntas (na arte ela está de pernas bem abertas): cada perna desliza
para dentro aos poucos, sem mexer no quadril nem no tênis. Também faz o retrato e a figura da Hipnose, com os
óculos e os fones por cima (provisórios, até chegar a arte deles).
Uso: python3 tools/mamacadela_arte.py arte_frente.png   (fundo transparente)"""
import os, sys
import cv2
import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
AL = 720          # altura do recorte no jogo
JUNTA = 0.066     # quanto cada pé vem para dentro (fração da altura)


def junta_pernas(im):
    H, W = im.shape[:2]
    a = im[..., 3] > 60
    y0, y1, corte = int(H * .53), int(H * .90), int(H * .54)
    pre = im.astype(np.float32); pre[..., :3] *= pre[..., 3:] / 255.0
    # linha do meio entre as pernas
    meio = np.zeros(H)
    for y in range(corte, H):
        xs = np.where(~a[y, int(W * .25):int(W * .75)])[0]
        meio[y] = xs.mean() + int(W * .25) if len(xs) else W * .475
    meio[corte:] = cv2.GaussianBlur(meio[corte:].astype(np.float32).reshape(-1, 1), (1, 61), 0).ravel()
    out = pre.copy(); out[corte:] = 0
    xx = np.arange(W, dtype=np.float32)
    for lado in (-1, 1):
        parte = pre.copy()
        for y in range(corte, H):
            m = int(round(meio[y]))
            if lado < 0: parte[y, m:] = 0
            else: parte[y, :m] = 0
        for y in range(corte, H):
            u = np.clip((y - y0) / (y1 - y0), 0, 1); u = u * u * (3 - 2 * u)
            d = -lado * JUNTA * H * u
            lin = cv2.remap(parte[y:y + 1], (xx - d).astype(np.float32).reshape(1, -1), np.zeros((1, W), np.float32), cv2.INTER_LINEAR, borderValue=(0, 0, 0, 0))
            al = lin[0, :, 3:] / 255.0
            out[y] = lin[0] + out[y] * (1 - al)
    al = np.maximum(out[..., 3:], 1) / 255.0
    out[..., :3] = np.where(out[..., 3:] > 0, out[..., :3] / al, 0)
    return np.clip(out, 0, 255).astype(np.uint8)


def oculos_fones(im):
    """óculos escuros e fones desenhados em cima da arte (4x maior e reduzido, para a linha sair lisa)"""
    H, W = im.shape[:2]; k = 4
    x0, y0, x1, y1 = int(.24 * W), 0, int(.72 * W), int(.17 * H)
    pre = im[y0:y1, x0:x1].astype(np.float32); pre[..., :3] *= pre[..., 3:] / 255
    q = cv2.resize(pre, None, fx=k, fy=k, interpolation=cv2.INTER_CUBIC)
    P = lambda x, y: (int((x * W - x0) * k), int((y * H - y0) * k))
    cam = np.zeros(q.shape, np.float32)

    def poe(pts, cor, contorno=(14, 10, 16)):
        nonlocal cam
        for c, e in ((contorno, 5), (cor, 0)):
            m = np.zeros(q.shape[:2], np.uint8); cv2.fillPoly(m, [np.array(pts, np.int32)], 255, cv2.LINE_AA)
            if e: m = cv2.dilate(m, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * e + 1,) * 2))
            m = m[..., None] / 255.0
            cam = cam * (1 - m) + np.concatenate([np.ones(q.shape[:2] + (3,)) * np.array(c[::-1], float), np.full(q.shape[:2] + (1,), 255.0)], 2) * m
    elip = lambda cx, cy, rx, ry, a=0: cv2.ellipse2Poly(P(cx, cy), (int(rx * W * k), int(ry * H * k)), a, 0, 360, 6)
    # lentes: retas em cima, arredondadas embaixo; olhos em y=.073
    for cx, s in ((.418, -1), (.512, 1)):
        poe([P(cx - s * .040, .0665), P(cx + s * .049, .0635), P(cx + s * .047, .076), P(cx + s * .030, .0855), P(cx - s * .018, .0855), P(cx - s * .036, .078)], (30, 24, 40))
        m = np.zeros(q.shape[:2], np.uint8)
        cv2.fillPoly(m, [np.array([P(cx - .024, .0675), P(cx - .006, .0675), P(cx - .022, .080), P(cx - .030, .077)], np.int32)], 90, cv2.LINE_AA)
        m = m[..., None] / 255.0; cam[..., :3] = cam[..., :3] * (1 - m) + np.array([235, 150, 200.0]) * m
    poe([P(.452, .0675), P(.478, .0675), P(.476, .0715), P(.454, .0715)], (30, 24, 40))
    # fones: concha de cada lado do rosto, sobre o cabelo
    for cx in (.350, .580):
        poe(elip(cx, .083, .030, .0225), (225, 225, 235)); poe(elip(cx, .083, .017, .0135), (170, 60, 215))
    o = cam + q * (1 - cam[..., 3:] / 255.0)
    # arco dos fones por cima do boné
    arco = np.zeros(q.shape[:2], np.uint8); arco2 = arco.copy()
    c = P(.465, .066); r = (int(.118 * W * k), int(.0665 * H * k))
    cv2.ellipse(arco, c, r, 0, 180, 360, 255, int(.020 * W * k), cv2.LINE_AA); cv2.ellipse(arco2, c, r, 0, 180, 360, 255, int(.011 * W * k), cv2.LINE_AA)
    for m, cor in ((arco, (16, 10, 14)), (arco2, (235, 225, 225))):
        m = m[..., None] / 255.0
        o = o * (1 - m) + np.concatenate([np.ones(q.shape[:2] + (3,)) * np.array(cor, float), np.full(q.shape[:2] + (1,), 255.0)], 2) * m
    o = cv2.resize(o, (x1 - x0, y1 - y0), interpolation=cv2.INTER_AREA)
    o[..., :3] /= np.maximum(o[..., 3:], 1) / 255
    r = im.copy(); r[y0:y1, x0:x1] = np.clip(o, 0, 255).astype(np.uint8)
    return r


def recorta(im):
    ys, xs = np.where(im[..., 3] > 20)
    return im[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def reduz(im, w, h):
    p = im.astype(np.float32); p[..., :3] *= p[..., 3:] / 255
    p = cv2.resize(p, (w, h), interpolation=cv2.INTER_AREA); p[..., :3] /= np.maximum(p[..., 3:], 1) / 255
    return np.clip(p, 0, 255).astype(np.uint8)


if __name__ == "__main__":
    im = recorta(cv2.imread(sys.argv[1], cv2.IMREAD_UNCHANGED))
    im = recorta(junta_pernas(im)); H, W = im.shape[:2]
    alvo = (int(round(W * AL / H)), AL)
    hip = oculos_fones(im)
    cv2.imwrite(os.path.join(ROOT, "assets/sprites/mamacadela.png"), reduz(im, *alvo))
    cv2.imwrite(os.path.join(ROOT, "assets/sprites/mamacadela_2.png"), reduz(hip, *alvo))
    s = int(.215 * H); cx = int(.468 * W)
    cv2.imwrite(os.path.join(ROOT, "assets/img/portrait_mamacadela.png"), reduz(im[0:s, cx - s // 2:cx - s // 2 + s], 256, 256))
    print("ok", alvo)
