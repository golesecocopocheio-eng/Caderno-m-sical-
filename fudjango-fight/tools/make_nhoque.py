"""Desenha o nhoque do poder do Barolo (assets/img/fx/nhoque.png). Rodar da pasta fudjango-fight: python3 tools/make_nhoque.py"""
import cv2
import numpy as np

W, H, S = 192, 144, 4
y, x = np.mgrid[0:H * S, 0:W * S].astype(np.float32)
u = (x / S - W / 2) / 86.0
v = (y / S - H / 2) / 60.0
a = np.deg2rad(-12)
u, v = u * np.cos(a) - v * np.sin(a) * .7, u * np.sin(a) * 1.43 + v * np.cos(a)
r = (np.abs(u) ** 2.35 + np.abs(v) ** 2.2) ** (1 / 2.3)          # almofadinha
z = np.sqrt(np.clip(1 - r ** 2, 0, 1))
sulco = np.cos((u + .16 * v * v) * 21.0)                            # riscos do garfo
nx = u * .9 + .30 * np.sin((u + .16 * v * v) * 21.0) * z
luz = np.clip(-.45 * nx - .62 * v + .72 * z, 0, 1.2)
cor = np.array([250, 214, 128], np.float32) * (.50 + .58 * luz)[..., None]
cor *= (1 - .10 * (sulco < -.35) * z)[..., None]
tost = np.clip((r - .62) / .38, 0, 1) ** 2 * .38                    # beirada dourada
cor = cor * (1 - tost[..., None]) + np.array([188, 104, 34], np.float32) * tost[..., None]
# molho de tomate escorrendo por cima
borda = -.12 + .17 * np.sin(u * 5.2 + .6) + .10 * np.sin(u * 11 + 2)
m = np.clip((borda - v) * 16, 0, 1) * np.clip((.80 - np.abs(u + .04)) * 12, 0, 1)
molho = np.array([206, 38, 16], np.float32) * (.62 + .55 * luz)[..., None]
cor = cor * (1 - m[..., None]) + molho * m[..., None]
# folha de manjericão
fu, fv = (u - .10) * .85 + (v + .42) * .5, (v + .42) - (u - .10) * .35
f = np.clip((1 - ((fu / .27) ** 2 + (fv / .15) ** 2)) * 10, 0, 1)
verde = np.array([52, 142, 44], np.float32) * (.75 + .45 * luz - .35 * (np.abs(fv) < .018))[..., None]
cor = cor * (1 - f[..., None]) + verde * f[..., None]
b = np.clip(1 - (((u + .44) / .17) ** 2 + ((v + .50) / .09) ** 2), 0, 1)[..., None] * .75
cor = cor * (1 - b) + 255 * b                                       # brilho
c = np.clip((r - .93) * 40, 0, 1)[..., None]
cor = cor * (1 - c) + np.array([74, 34, 12], np.float32) * c        # contorno
alfa = np.clip((1.0 - r) * 60, 0, 1) * 255
o = np.dstack([np.clip(cor[..., ::-1], 0, 255), alfa]).astype(np.uint8)
cv2.imwrite("assets/img/fx/nhoque.png", cv2.resize(o, (W, H), interpolation=cv2.INTER_AREA))
