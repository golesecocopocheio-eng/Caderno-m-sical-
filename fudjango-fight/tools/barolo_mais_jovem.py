"""Rosto do Barolo cerca de 15 anos mais jovem (5 + 6 + 4) (pedido do Sanka, 25/12/2026): rugas, bolsas dos olhos e manchas mais
suaves e barba grisalha em vez de branca. Traços, olhar, expressão, roupa e recorte (alfa) não mudam.
Parte SEMPRE das artes originais. Uso, da pasta fudjango-fight: python3 tools/barolo_mais_jovem.py PASTA_DAS_ORIGINAIS
(PASTA com barolo.png, portrait_barolo.png e barolo_Lbody.png de antes: branch backup-fudjango-5.10.10)."""
import os
import sys

import cv2
import numpy as np

# regiões em pixels de assets/sprites/barolo.png: (polígono, quanto da ruga fica, clareada)
PELE = [
    ([(362, 64), (395, 56), (442, 98), (446, 118), (438, 127), (424, 129), (410, 126), (398, 118), (384, 112), (366, 112), (356, 100), (352, 84)], .04, 1),  # testa
    ([(430, 100), (444, 104), (449, 116), (446, 131), (434, 131), (428, 118)], .15, 0),             # canto direito da testa
    ([(398, 116), (424, 126), (421, 142), (404, 142), (396, 130)], .30, 4),                       # entre as sobrancelhas
    ([(362, 138), (372, 141), (384, 145), (396, 144), (399, 152), (386, 159), (372, 157), (362, 151)], .03, 19),  # bolsa do olho
    ([(417, 152), (424, 158), (432, 156), (436, 151), (437, 160), (428, 165), (417, 162)], .05, 16),  # bolsa do outro olho
    ([(352, 128), (364, 130), (372, 142), (364, 152), (354, 150)], .05, 8),                       # pés de galinha
    ([(358, 152), (386, 158), (392, 157), (386, 170), (368, 176), (360, 168)], .18, 14),            # bochecha e vinco do nariz
    ([(418, 162), (434, 162), (434, 172), (424, 182), (418, 172)], .24, 11),                       # outra bochecha
]
BARBA = [(346, 142), (358, 146), (366, 172), (384, 166), (418, 170), (428, 182), (437, 162), (441, 152),
         (442, 186), (438, 216), (424, 240), (404, 254), (384, 254), (362, 244), (352, 226), (334, 208), (330, 160)]
BOCA = [(372, 186), (386, 181), (402, 184), (414, 192), (415, 204), (404, 200), (394, 194), (382, 201), (374, 196)]
CABELO = [(338, 92), (346, 74), (360, 62), (392, 54), (384, 62), (366, 74), (362, 96), (376, 108), (362, 118), (356, 146), (338, 146), (346, 118)]
SOBRANCELHAS = [[(364, 122), (376, 117), (390, 123), (404, 138), (396, 141), (380, 131), (366, 131)], [(418, 143), (428, 137), (443, 134), (443, 141), (430, 142)]]
OLHOS = [[(372, 130), (386, 129), (396, 138), (396, 143), (386, 143), (376, 140)], [(415, 143), (436, 143), (434, 151), (424, 154), (416, 150)]]


def mascara(shape, pts, M, borda):
    m = np.zeros(shape[:2], np.uint8)
    q = np.array(pts, np.float32) * M[0] + np.array(M[1:], np.float32)
    cv2.fillPoly(m, [np.round(q * 16).astype(np.int32)], 255, cv2.LINE_AA, 4)
    return cv2.GaussianBlur(m, (0, 0), borda).astype(np.float32) / 255


def jovem(img, M):
    c, a = img[..., :3].astype(np.float32), img[..., 3:]
    hsv = cv2.cvtColor(img[..., :3], cv2.COLOR_BGR2HSV).astype(np.float32)
    sat, val = hsv[..., 1], hsv[..., 2]
    op = (a[..., 0] > 200).astype(np.float32)
    pele = cv2.GaussianBlur(np.clip((sat - 85) / 40, 0, 1) * np.clip((val - 70) / 50, 0, 1) * op, (0, 0), .7)
    olhos = np.maximum.reduce([mascara(img.shape, o, M, 1.0) for o in OLHOS])
    lab = cv2.cvtColor(img[..., :3].astype(np.float32) / 255, cv2.COLOR_BGR2LAB)
    peso = pele + 1e-3
    base = cv2.GaussianBlur(lab * peso[..., None], (0, 0), 5.0) / cv2.GaussianBlur(peso, (0, 0), 5.0)[..., None]
    out = lab.copy()
    for pts, fica, claro in PELE:
        m = mascara(img.shape, pts, M, 2.0) * pele * (1 - olhos)
        det = lab - base
        det[..., 0] = np.where(det[..., 0] < 0, det[..., 0] * fica, det[..., 0] * (fica + .25))   # o escuro da ruga some mais
        det[..., 1:] *= fica + .1
        novo = base + det
        novo[..., 0] += claro * .39
        out += (novo - out) * m[..., None]
    # barba e bigode: grisalho, com os fios claros aparecendo
    pelo = np.clip((105 - sat) / 40, 0, 1) * np.clip((val - 60) / 50, 0, 1) * mascara(img.shape, BARBA, M, 3.0) * (1 - olhos)
    L = out[..., 0]
    n = np.clip(L, 0, 100) / 100
    alvo = 62 * n ** 3.6 + 7 * n                      # escurece os vãos e o meio-tom; os fios claros ficam
    out[..., 0] = L + (alvo - L) * pelo
    out[..., 1:] *= (1 - .10 * pelo)[..., None]
    # vãos da barba (pele e sombra entre os fios) escurecem junto, sem pegar a boca
    vao = mascara(img.shape, BARBA, M, 2.5) * (1 - mascara(img.shape, BOCA, M, 1.5)) * (1 - pelo) * op
    out[..., 0] *= 1 - .42 * vao
    out[..., 1:] *= (1 - .45 * vao)[..., None]
    # cabelo raspado do lado e sobrancelhas acompanham, mais de leve e com borda suave
    leve = np.clip((125 - sat) / 80, 0, 1) * op
    lado = cv2.GaussianBlur(leve, (0, 0), 1.0) * mascara(img.shape, CABELO, M, 3.0) * (1 - pelo) * .85
    sobr = np.maximum.reduce([mascara(img.shape, s, M, 1.2) for s in SOBRANCELHAS]) * np.clip((150 - sat) / 60, 0, 1) * op * .8
    escuro = np.maximum(lado, sobr)
    out[..., 0] += (100 * (np.clip(out[..., 0], 0, 100) / 100) ** 2.5 - out[..., 0]) * escuro
    bgr = np.clip(cv2.cvtColor(out.astype(np.float32), cv2.COLOR_LAB2BGR) * 255, 0, 255)
    mudou = np.abs(out - lab).max(-1, keepdims=True) > .05
    return np.dstack([np.where(mudou, np.round(bgr), c), a]).astype(np.uint8)


if __name__ == "__main__":
    de = sys.argv[1]
    for nome, para, M in (("barolo.png", "assets/sprites", (1, 0, 0)), ("barolo_Lbody.png", "assets/rigs", (1, -211, 0)),
                          ("portrait_barolo.png", "assets/img", (.99, 73 - 330 * .99, 14 - 60 * .99))):
        cv2.imwrite(os.path.join(para, nome), jovem(cv2.imread(os.path.join(de, nome), -1), M))
