"""Recorte das 7 artes pintadas que o Sanka mandou em 24/12/2026 (Evilásio, Barolo, Alexandre, Gaston,
Milly, Kelvin e Léo) para assets/sprites/<id>.png. A arte é a fonte da verdade: nada é repintado,
só o fundo sai (fundo liso, respingos de tinta atrás do corpo, sombra e reflexo no chão).
Uso: python3 tools/artes_novas_recorte.py <pasta_das_artes> [ids...]
     (arquivos na pasta: arte_1 ... arte_7, .jpg ou .png, na ordem em que ele mandou)"""
import glob, os, sys
import cv2
import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPR = os.path.join(ROOT, "assets", "sprites")
# contorno largo (em % da arte) das artes de fundo preto: fora dele é fundo com certeza; dentro, a roupa
# preta (colete, regata, botas) não se perde no fundo
CONTORNO = {
    "barolo": [(95, 0), (100, 3), (99, 10), (92, 32), (88, 38), (90, 45), (86, 52), (80, 54), (78, 50), (74, 53),
               (76, 60), (80, 72), (80, 80), (76, 84), (80, 90), (90, 94), (90, 100), (65, 100), (66, 92), (68, 86),
               (66, 82), (60, 76), (52, 70), (48, 74), (46, 80), (42, 84), (42, 90), (44, 95), (42, 100), (25, 100),
               (26, 92), (30, 86), (34, 80), (36, 72), (40, 64), (36, 58), (30, 53), (28, 62), (25, 72), (22, 78),
               (15, 78), (8, 72), (2, 62), (0, 50), (0, 32), (6, 26), (14, 26), (22, 30), (30, 26), (34, 24), (42, 20),
               (50, 10), (60, 8), (68, 14), (70, 22), (74, 28), (76, 36), (78, 30), (84, 8), (90, 0)],
    "leo": [(38, 8), (42, 3), (50, 2), (58, 3), (64, 8), (64, 15), (62, 20), (65, 23), (68, 27), (70, 35), (72, 45),
            (74, 52), (75.5, 58), (72, 62), (67, 60), (66, 66), (67, 78), (66, 83), (64, 85), (70, 89), (75, 93),
            (75, 96.4), (56, 96.4), (56, 85), (54, 80), (46, 80), (44, 85), (40, 87), (39, 96.4), (25, 96.4),
            (25, 93), (29, 88), (30, 84), (30, 80), (32, 70), (33, 62), (28, 62), (25, 58), (26, 48), (28, 40),
            (30, 30), (32, 26), (36, 23), (40, 20), (38, 15)],
}
ARTE = {"evilasio": 1, "barolo": 2, "alexandre": 3, "gaston": 4, "milly": 5, "kelvin": 6, "leo": 7}
ALTURA = 720


def achar(pasta, k):
    fs = sorted(glob.glob(os.path.join(pasta, "*arte_%d.*" % k)))
    if not fs:
        raise SystemExit("falta a arte %d em %s" % (k, pasta))
    return fs[0]


def maior_pedaco(fg, fundo, buraco_max=400, limite=0.8):
    """Fica o corpo (pedaços grandes) e fecha os buracos que não são fundo de verdade: roupa branca
    no fundo branco ou roupa preta no fundo preto vira buraco no grabCut, mas o vão entre o braço e o
    corpo é fundo liso (quase todo pixel igual ao fundo) e continua aberto."""
    fg = cv2.morphologyEx(fg, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
    n, l, s, _ = cv2.connectedComponentsWithStats(fg)
    big = s[1:, 4].max()
    keep = [i for i in range(1, n) if s[i, 4] > 0.01 * big]
    fg = np.where(np.isin(l, keep), 255, 0).astype(np.uint8)
    cs, _ = cv2.findContours(fg, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
    fill = np.zeros_like(fg); cv2.drawContours(fill, cs, -1, 255, -1)
    holes = (fill > 0) & (fg == 0)
    nh, lh, sh, _ = cv2.connectedComponentsWithStats(holes.astype(np.uint8))
    for i in range(1, nh):
        r = lh == i
        topo = sh[i, 1] + sh[i, 3] < 0.2 * fg.shape[0]   # buraco no meio do cabelo: fecha
        if sh[i, 4] < buraco_max or topo or fundo[r].mean() < limite:
            fg[r] = 255
    return fg


def grabcut(im, d, lo=12, mid=45, hi=90, rect_bgd=None):
    mask = np.full(im.shape[:2], cv2.GC_PR_BGD, np.uint8)
    mask[d > mid] = cv2.GC_PR_FGD; mask[d > hi] = cv2.GC_FGD; mask[d < lo] = cv2.GC_BGD
    if rect_bgd is not None:
        mask[rect_bgd] = cv2.GC_BGD
    b1, b2 = np.zeros((1, 65)), np.zeros((1, 65))
    cv2.grabCut(im, mask, None, b1, b2, 5, cv2.GC_INIT_WITH_MASK)
    return np.where((mask == 1) | (mask == 3), 255, 0).astype(np.uint8)


def poly(pts, W, H):
    m = np.zeros((H, W), np.uint8)
    cv2.fillPoly(m, [np.int32([(x * W / 100.0, y * H / 100.0) for x, y in pts])], 255)
    return m > 0


def recorta(id_, path):
    raw = cv2.imread(path, cv2.IMREAD_UNCHANGED)
    im = raw[..., :3].copy(); H, W = im.shape[:2]
    hsv = cv2.cvtColor(im, cv2.COLOR_BGR2HSV)
    yy = np.arange(H)[:, None] * np.ones((1, W))
    if raw.shape[2] == 4 and id_ == "alexandre":
        # já veio com o fundo transparente; só tira o brilho alaranjado meio transparente em volta
        fg = np.where(raw[..., 3] > 200, 255, 0).astype(np.uint8)
    else:
        borda = np.concatenate([im[:30].reshape(-1, 3), im[:, :30].reshape(-1, 3), im[:, -30:].reshape(-1, 3)])
        bgc = np.median(borda, 0)
        d = np.sqrt(((im.astype(np.float32) - bgc) ** 2).sum(2))
        depois = np.zeros((H, W), bool)   # sai mesmo depois de fechar os buracos
        if id_ in ("barolo", "leo"):   # fundo preto
            d = im.astype(np.float32).max(2)
            fora = ~poly(CONTORNO[id_], W, H)
            fg = grabcut(im, d, lo=6, mid=6, hi=45, rect_bgd=fora)
            fundo = d < 9
            if id_ == "leo":
                # vão escuro entre o antebraço e a cintura, dos dois lados
                vao = (d < 22) & (poly([(32, 38), (37, 38), (37, 62), (34, 62), (34, 46), (32, 46)], W, H) |
                                  poly([(63.5, 43), (66.5, 43), (66.5, 62), (63.5, 62)], W, H))
                depois |= vao
        else:
            fg = grabcut(im, d)
            fundo = d < 10
        if id_ in ("evilasio", "gaston", "milly", "kelvin"):
            # sombra cinza clarinha no chão, em volta dos pés
            pe = int(H * 0.86)
            sombra = (yy > pe) & (hsv[..., 1] < 60) & (hsv[..., 2] > 120)
            fg[sombra] = 0; fundo |= sombra
        if id_ == "milly":
            # respingo lilás/azul-claro atrás do ombro (o top é azul escuro e fica)
            resp = ((hsv[..., 0] >= 105) & (hsv[..., 0] <= 165) & (hsv[..., 2] > 150) & (hsv[..., 1] < 235))
            resp &= poly([(55, 15), (80, 15), (80, 38), (68, 40), (64, 30), (60, 22)], W, H) | \
                    poly([(30, 28), (40, 28), (40, 45), (30, 45)], W, H)
            fg[resp] = 0; fundo |= resp
        if id_ == "kelvin":
            # respingo amarelo/lilás e o raio amarelo atrás da coqueteleira
            cor = (((hsv[..., 0] >= 125) & (hsv[..., 0] <= 170) & (hsv[..., 1] > 40)) |
                   ((hsv[..., 0] >= 19) & (hsv[..., 0] <= 40) & (hsv[..., 1] > 70) & (hsv[..., 2] > 170)))
            area = poly([(18, 17), (40, 17), (40, 52), (18, 52)], W, H) | \
                   poly([(57, 13), (78, 13), (78, 35), (68, 32), (62, 22), (57, 20)], W, H)
            fg[cor & area] = 0; fundo |= cor & area
            # pontinha do raio ao lado do ombro (a manga é preta e fica)
            ponta = poly([(67, 17), (76, 17), (76, 23.5), (70.5, 23.5), (67, 21)], W, H) & (hsv[..., 2] > 70)
            fg[ponta] = 0; fundo |= ponta
        fg = maior_pedaco(fg, fundo, limite=0.6 if id_ in CONTORNO else 0.8)
        fg[depois] = 0
    a = cv2.GaussianBlur(fg, (3, 3), 0)
    ys, xs = np.where(a > 0)
    x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()
    rgba = np.dstack([im, a])[y0:y1 + 1, x0:x1 + 1]
    sc = ALTURA / rgba.shape[0]
    out = cv2.resize(rgba, (int(round(rgba.shape[1] * sc)), ALTURA), interpolation=cv2.INTER_AREA)
    out[out[..., 3] == 0, :3] = 0
    cv2.imwrite(os.path.join(SPR, id_ + ".png"), out)
    print(id_, out.shape, (x0, y0, x1, y1))


if __name__ == "__main__":
    pasta = sys.argv[1]
    ids = sys.argv[2:] or list(ARTE)
    for i in ids:
        recorta(i, achar(pasta, ARTE[i]))
