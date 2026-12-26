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
JUNTA = 0.048     # quanto cada pé vem para dentro (fração da altura)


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


FORTE = 1.34      # pernas mais fortes (Sanka, 26/12/2026): largura no meio da coxa e na panturrilha


def pernas_fortes(im):
    """engrossa cada perna em volta da própria linha do meio; mãos, quadril e tênis não mudam"""
    H, W = im.shape[:2]; xx = np.arange(W, dtype=np.float32)
    s_ = lambda a, b, x: (lambda k: k * k * (3 - 2 * k))(np.clip((x - a) / (b - a), 0, 1))
    pre = im.astype(np.float32); pre[..., :3] *= pre[..., 3:] / 255
    out = pre.copy(); x0, x1, cx = int(.17 * W), int(.84 * W), .497 * W
    al = pre[..., 3] / 255; esq, dir_ = np.zeros(H, np.float32), np.zeros(H, np.float32); marg = np.zeros((H, 2), np.float32)
    linhas = range(int(.53 * H), int(.93 * H))
    for y in linhas:
        a = al[y] > .4; a[:x0 if y < .60 * H else 0] = False; a[x1 if y < .60 * H else W:] = False
        l, d = np.where(a[:int(cx)])[0], np.where(a[int(cx):])[0] + int(cx)
        esq[y] = (l.min() + l.max()) / 2; dir_[y] = (d.min() + d.max()) / 2
    y0, y1 = linhas[0], linhas[-1]
    esq[y0:y1] = cv2.GaussianBlur(esq[y0:y1].reshape(-1, 1), (1, 61), 0, borderType=cv2.BORDER_REPLICATE).ravel(); dir_[y0:y1] = cv2.GaussianBlur(dir_[y0:y1].reshape(-1, 1), (1, 61), 0, borderType=cv2.BORDER_REPLICATE).ravel()
    for y in range(y0, y1):
        t = y / H
        # joelho um pouco menos que a coxa e a panturrilha: perna forte, não um cano
        k = s_(.53, .60, t) * (1 - s_(.83, .90, t)) * (1 - .35 * np.exp(-((t - .685) / .028) ** 2))
        e = 1 + (FORTE - 1) * k * (1 - .35 * s_(.66, .72, t))   # coxa mais que panturrilha
        m = np.where(xx < cx, np.minimum(esq[y] + (xx - esq[y]) / e, cx - 1), np.maximum(dir_[y] + (xx - dir_[y]) / e, cx))
        if t < .60:  # as mãos ficam como estão
            f = np.clip(np.minimum(xx - x0 + 6, x1 + 6 - xx) / 6, 0, 1); m = np.where(f > 0, m, xx)
        out[y] = cv2.remap(pre[y:y + 1], m.astype(np.float32).reshape(1, -1), np.zeros((1, W), np.float32), cv2.INTER_LINEAR)[0]
    out[..., :3] /= np.maximum(out[..., 3:], 1) / 255
    return np.clip(out, 0, 255).astype(np.uint8)


def oculos_fones(im, fones=True):
    """óculos escuros e fones desenhados em cima da arte (4x maior e reduzido, para a linha sair lisa)"""
    H, W = im.shape[:2]; k = 4
    x0, y0, x1, y1 = int(.28 * W), 0, int(.72 * W), int(.17 * H)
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
    # óculos: duas lentes lisas e simétricas em volta do nariz (x=.4975), cobrindo os olhos (y=.073)
    from scipy.interpolate import splprep, splev
    C = .4975
    def lente(s, f=1.0):
        # de dentro (nariz) para fora, com a ponta de fora um pouco mais alta
        pts = [(.012, .0655), (.040, .0628), (.072, .0610), (.0945, .0618), (.0960, .0695), (.0860, .0805), (.0640, .0870), (.0360, .0862), (.0175, .0785)]
        gx, gy = .054, .0735
        a = np.array([(gx + (x - gx) * f, gy + (y - gy) * f) for x, y in pts + pts[:1]])
        tck, _ = splprep([a[:, 0] * W, a[:, 1] * H], s=0, per=True); u = splev(np.linspace(0, 1, 90), tck)
        return [(int((C * W + s * x - x0) * k), int((y - y0) * k)) for x, y in zip(*u)]
    # hastes até o cabelo e ponte no nariz, atrás das lentes
    for s in (-1, 1):
        poe([P(C + s * .088, .0635), P(C + s * .112, .0655), P(C + s * .112, .0685), P(C + s * .088, .0675)], (26, 22, 30))
    poe([P(C - .020, .0668), P(C, .0652), P(C + .020, .0668), P(C + .020, .0697), P(C, .0682), P(C - .020, .0697)], (26, 22, 30))
    for s in (-1, 1):
        poe(lente(s), (32, 28, 36)); dentro = lente(s, .87)
        m = np.zeros(q.shape[:2], np.uint8); cv2.fillPoly(m, [np.array(dentro, np.int32)], 255, cv2.LINE_AA); m = m[..., None] / 255.0
        # lente escura, um pouco mais clara embaixo, com um reflexo inclinado
        t = np.clip((np.arange(q.shape[0])[:, None, None] / k + y0 - .062 * H) / (.026 * H), 0, 1)
        cor = np.array([22, 14, 16.0]) * (1 - t) + np.array([74, 46, 62.0]) * t
        cam[..., :3] = cam[..., :3] * (1 - m) + cor * m
        r = np.zeros(q.shape[:2], np.uint8); cx = C + s * .054
        for a, b in ((-.026, -.012), (-.007, -.003)):
            cv2.fillPoly(r, [np.array([P(cx + a + .010, .060), P(cx + b + .010, .060), P(cx + b - .010, .089), P(cx + a - .010, .089)], np.int32)], 255, cv2.LINE_AA)
        r = cv2.GaussianBlur(r, (0, 0), 2)[..., None] / 255.0 * m * .5 * (1 - .6 * t)
        cam[..., :3] = cam[..., :3] * (1 - r) + np.array([225, 205, 215.0]) * r
    # fones: concha de cada lado do rosto, sobre o cabelo
    for cx in (.378, .617) if fones else ():
        poe(elip(cx, .083, .030, .0225), (225, 225, 235)); poe(elip(cx, .083, .017, .0135), (170, 60, 215))
    o = cam + q * (1 - cam[..., 3:] / 255.0)
    # arco dos fones por cima do boné
    arco = np.zeros(q.shape[:2], np.uint8); arco2 = arco.copy()
    c = P(.4975, .066); r = (int(.118 * W * k), int(.0665 * H * k))
    cv2.ellipse(arco, c, r, 0, 180, 360, 255, int(.020 * W * k), cv2.LINE_AA); cv2.ellipse(arco2, c, r, 0, 180, 360, 255, int(.011 * W * k), cv2.LINE_AA)
    for m, cor in ((arco, (16, 10, 14)), (arco2, (235, 225, 225))) if fones else ():
        m = m[..., None] / 255.0
        o = o * (1 - m) + np.concatenate([np.ones(q.shape[:2] + (3,)) * np.array(cor, float), np.full(q.shape[:2] + (1,), 255.0)], 2) * m
    o = cv2.resize(o, (x1 - x0, y1 - y0), interpolation=cv2.INTER_AREA)
    o[..., :3] /= np.maximum(o[..., 3:], 1) / 255
    r = im.copy(); r[y0:y1, x0:x1] = np.clip(o, 0, 255).astype(np.uint8)
    return r


CORPO = 1.08      # corpo mais cheio do pescoço para baixo (Sanka: "ficou mais magrinha"); rosto e boné iguais


def encorpa(im):
    H, W = im.shape[:2]; NW = int(round(W * CORPO))
    pre = im.astype(np.float32); pre[..., :3] *= pre[..., 3:] / 255
    k = np.clip((np.arange(H) / H - .135) / .075, 0, 1); k = 1 + (CORPO - 1) * k * k * (3 - 2 * k)
    c = .4975; xx = np.arange(NW, dtype=np.float32)
    mx = (c * W + (xx[None] - c * NW) / k[:, None]).astype(np.float32); my = np.tile(np.arange(H, dtype=np.float32)[:, None], (1, NW))
    o = cv2.remap(pre, mx, my, cv2.INTER_LINEAR, borderValue=(0, 0, 0, 0)); o[..., :3] /= np.maximum(o[..., 3:], 1) / 255
    return np.clip(o, 0, 255).astype(np.uint8)


def recorta(im):
    ys, xs = np.where(im[..., 3] > 20)
    return im[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def reduz(im, w, h):
    p = im.astype(np.float32); p[..., :3] *= p[..., 3:] / 255
    p = cv2.resize(p, (w, h), interpolation=cv2.INTER_AREA); p[..., :3] /= np.maximum(p[..., 3:], 1) / 255
    return np.clip(p, 0, 255).astype(np.uint8)


if __name__ == "__main__":
    im = recorta(cv2.imread(sys.argv[1], cv2.IMREAD_UNCHANGED))
    im = recorta(pernas_fortes(recorta(junta_pernas(im)))); H, W = im.shape[:2]
    alvo = (int(round(W * AL / H)), AL)
    hip = oculos_fones(im)
    im = oculos_fones(im, False)   # óculos escuros sempre (Sanka, 26/12/2026); os fones só na Hipnose
    s = int(.215 * H); cx = int(.4975 * W); retrato = im[0:s, cx - s // 2:cx - s // 2 + s]
    im, hip = encorpa(im), encorpa(hip); alvo = (int(round(im.shape[1] * AL / H)), AL)
    cv2.imwrite(os.path.join(ROOT, "assets/sprites/mamacadela.png"), reduz(im, *alvo))
    cv2.imwrite(os.path.join(ROOT, "assets/sprites/mamacadela_2.png"), reduz(hip, *alvo))
    cv2.imwrite(os.path.join(ROOT, "assets/img/portrait_mamacadela.png"), reduz(retrato, 256, 256))
    print("ok", alvo)
