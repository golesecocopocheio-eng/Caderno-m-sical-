"""Recorte limpo das artes pintadas com contorno preto (Kelvin e Milly, artes reenviadas pelo Sanka em 26/12/2026).
O fundo é tudo que se alcança da beira da imagem sem atravessar o contorno preto; os respingos de tinta, o
brilho branco e a sombra do chão saem juntos. Nada é repintado: rosto, cabelo e roupa são os pixels da arte.
O resultado fica no mesmo tamanho e enquadramento do assets/sprites/<id>.png atual (as juntas continuam valendo).
Uso: python3 tools/recorte_contorno.py <id> <arte.jpg>"""
import os, sys
import cv2
import numpy as np

SPR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "sprites")
# vãos fechados pelo contorno que também são fundo (pontos na arte original, em pixels)
VAOS = {"kelvin": [], "milly": [(319, 447), (284, 533), (249, 643), (563, 483), (628, 658)]}
# cabeça e pescoço: ficam os pixels do desenho que já está no jogo, sem mudar nada (x0, x1, y, em % do desenho)
CABECA = {"kelvin": (34, 64, 18.5), "milly": (28, 72, 19)}
CONTORNO = 78     # canal mais claro abaixo disto = contorno


def recorta(id_, arte):
    im = cv2.imread(arte, cv2.IMREAD_COLOR)
    v = im.max(2)
    parede = v < CONTORNO
    # fecha falhas de 1 a 2 pixels do contorno
    parede = cv2.morphologyEx(parede.astype(np.uint8), cv2.MORPH_CLOSE, np.ones((3, 3), np.uint8)) > 0
    n, lab = cv2.connectedComponents((~parede).astype(np.uint8), connectivity=4)
    fundo = np.zeros(v.shape, bool)
    borda = set(np.unique(np.r_[lab[0], lab[-1], lab[:, 0], lab[:, -1]])) - {0}
    for x, y in VAOS[id_]:
        if lab[y, x]:
            borda.add(lab[y, x])
    for k in borda:
        fundo |= lab == k
    corpo = (~fundo).astype(np.uint8)
    corpo = cv2.morphologyEx(corpo, cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (5, 5)))
    # sombra do chão: risco fino do lado do calçado
    ys = np.where(corpo.any(1))[0]; y0 = int(ys[-1] - 0.075 * (ys[-1] - ys[0]))
    pe = cv2.morphologyEx(corpo, cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (17, 17)))
    corpo[y0:] = pe[y0:]
    n, l, s, _ = cv2.connectedComponentsWithStats(corpo)
    corpo = (l == 1 + np.argmax(s[1:, 4])).astype(np.uint8)
    # borda suave de um pixel, por dentro do contorno preto (sem halo claro)
    al = cv2.GaussianBlur(corpo.astype(np.float32), (0, 0), 0.8)
    al = np.clip((al - 0.35) / 0.5, 0, 1)
    dentro = cv2.erode(corpo, np.ones((3, 3), np.uint8)) > 0
    cor = im.astype(np.float32)
    # na beira a cor é a do contorno logo ali dentro (o fundo claro não vaza)
    k = dentro.astype(np.float32)
    viz = cv2.GaussianBlur(cor * k[..., None], (0, 0), 1.5) / np.maximum(cv2.GaussianBlur(k, (0, 0), 1.5), 1e-3)[..., None]
    cor = np.where(dentro[..., None], cor, viz)
    return cor, al


def alinha(id_, cor, al):
    velho = cv2.imread(os.path.join(SPR, id_ + ".png"), cv2.IMREAD_UNCHANGED)
    H, W = velho.shape[:2]
    g0 = cv2.cvtColor(velho[..., :3], cv2.COLOR_BGR2GRAY).astype(np.float32) * (velho[..., 3] / 255.0)
    g1 = cv2.cvtColor(np.clip(cor, 0, 255).astype(np.uint8), cv2.COLOR_BGR2GRAY).astype(np.float32) * al
    ys, xs = np.where(al > 0.5); esc = (ys.max() - ys.min() + 1) / float(H)
    M = np.array([[esc, 0, xs.min()], [0, esc, ys.min()]], np.float32)
    cc, M = cv2.findTransformECC((g0 / 255).astype(np.float32), (g1 / 255).astype(np.float32), M, cv2.MOTION_AFFINE, (cv2.TERM_CRITERIA_EPS | cv2.TERM_CRITERIA_COUNT, 300, 1e-7), None, 5)
    # a mesma medida nos dois eixos (não estica o desenho)
    print("%s: semelhanca %.4f, escala %.4f x %.4f" % (id_, cc, M[0, 0], M[1, 1]))
    pre = np.dstack([cor * al[..., None], al * 255.0]).astype(np.float32)
    pre = cv2.GaussianBlur(pre, (0, 0), 0.35 * M[0, 0])
    out = cv2.warpAffine(pre, M, (W, H), flags=cv2.INTER_CUBIC | cv2.WARP_INVERSE_MAP)
    a = np.clip(out[..., 3:], 0, 255)
    rgb = np.where(a > 1, out[..., :3] * 255.0 / np.maximum(a, 1), 0)
    novo = np.clip(np.dstack([rgb, a]), 0, 255).astype(np.uint8)
    x0, x1, yc = CABECA[id_]
    q = np.zeros((H, W), bool); q[:int(yc * H / 100), int(x0 * W / 100):int(x1 * W / 100)] = True
    novo[q] = velho[q]                       # rosto, cabelo e pescoço idênticos aos do jogo
    # pescoço e gola: onde o contorno não fecha, fica o desenho que já está no jogo
    q[:] = False; q[:int(26 * H / 100), int((x0 + 4) * W / 100):int((x1 - 4) * W / 100)] = True
    q &= novo[..., 3] < velho[..., 3]
    novo[q] = velho[q]
    acima = np.zeros((H, W), bool); acima[:int(0.14 * H)] = True
    novo[acima] = velho[acima]
    return velho, novo


if __name__ == "__main__":
    id_, arte = sys.argv[1:3]
    velho, novo = alinha(id_, *recorta(id_, arte))
    cv2.imwrite(sys.argv[3] if len(sys.argv) > 3 else os.path.join(SPR, id_ + ".png"), novo)
    y = int(velho.shape[0] * 0.14)
    print("rosto igual ao do jogo:", bool((velho[:y] == novo[:y]).all()))
