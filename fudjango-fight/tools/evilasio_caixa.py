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


def completa(cx):
    """5.10.25: a caixa agora fica sozinha no cenário, então o pedaço que a perna tapava é refeito com as peças
    da própria caixa (alto-falante, painel, alça e coroa), no lugar do borrão do inpaint."""
    e = 3
    g = cv2.resize(cx, None, fx=e, fy=e, interpolation=cv2.INTER_CUBIC).astype(np.float32)
    h, w = g.shape[:2]; orig = g.copy()
    P = lambda *p: np.float32(p)
    def mascara(pts, blur=1.2):
        m = np.zeros((h, w), np.uint8); cv2.fillPoly(m, [np.int32(pts)], 255, cv2.LINE_AA)
        return cv2.GaussianBlur(m.astype(np.float32) / 255, (0, 0), blur)[..., None]
    def poe(src, m):
        g[:] = g * (1 - m) + np.dstack([src[..., :3], np.full((h, w), 255.0)]) * m
    def cola(de, para):
        t = cv2.warpPerspective(orig, cv2.getPerspectiveTransform(P(*de), P(*para)), (w, h), flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
        poe(t, mascara(para, 0.8))
    # chão cinza da arte embaixo da caixa: sai
    chao = np.zeros((h, w), np.uint8); cv2.fillPoly(chao, [np.int32([(215, 512), (640, 446), (684, 446), (700, 446), (812, 426), (812, 512)])], 255)
    # frente lisa, com o degradê do painel
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    base = np.dstack([46 - 0.03 * (yy - 130), 38 - 0.03 * (yy - 130), 40 - 0.03 * (yy - 130)])
    poe(base, mascara([(478, 134), (808, 119), (808, 366), (470, 428)]))
    # embaixo da frente: base preta
    poe(np.dstack([np.full((h, w), 16.0)] * 3), mascara([(428, 436), (808, 364), (808, 402), (684, 424), (640, 447), (300, 498), (260, 498)]))
    cola([(212, 155), (418, 140), (418, 440), (218, 468)], [(634, 131), (800, 121), (800, 360), (634, 394)])
    # painel do meio: os botões continuam e a coroa volta para o centro
    cola([(436, 160), (494, 157), (494, 196), (436, 200)], [(494, 157), (626, 151), (626, 184), (494, 196)])
    k = cv2.warpAffine(orig, cv2.getAffineTransform(P((50, 280), (135, 280), (50, 372)), P((512, 232), (616, 222), (512, 338))), (w, h), flags=cv2.INTER_LINEAR)
    ouro = np.clip((k[..., 2] - k[..., 0] - 25) / 30, 0, 1)[..., None] * mascara([(508, 226), (620, 214), (620, 336), (508, 346)])
    poe(k, ouro)
    for x0, y0, x1, y1 in ((628, 131, 628, 394), (205, 141, 805, 119), (420, 437, 805, 362)):
        l = np.zeros((h, w), np.uint8); cv2.line(l, (x0, y0), (x1, y1), 255, 3, cv2.LINE_AA)
        poe(np.dstack([np.full((h, w), 78.0), np.full((h, w), 70.0), np.full((h, w), 72.0)]), (l.astype(np.float32) / 255 * 0.8)[..., None])
    # tampa de cima e alça inteira (a metade que faltava é a outra, espelhada)
    g[:122, 484:] = 0
    m_ = orig[:122, 328:485][:, ::-1]; g[:122, 485:485 + m_.shape[1]] = m_
    g[:21] = 0   # resto da capa por cima da alça
    amar = (g[:60, :380, 2] - g[:60, :380, 0]) > 40; g[:60, :380][cv2.dilate(amar.astype(np.uint8), np.ones((9, 9))) > 0] = 0
    g[..., 3][chao > 0] = 0
    g[:, :][g[..., 3] < 2] = 0
    return np.clip(cv2.resize(g, (cx.shape[1], cx.shape[0]), interpolation=cv2.INTER_AREA), 0, 255).astype(np.uint8)


out = completa(out)
cv2.imwrite(os.path.join(ROOT, "assets", "img", "fx", "evilasio_caixa.png"), out)
print(out.shape, "altura %.3f, centro x %.3f, base %.3f" % ((ys.max() - ys.min() + 1) / H, (xs.min() + xs.max()) / 2 / W, ys.max() / H))
