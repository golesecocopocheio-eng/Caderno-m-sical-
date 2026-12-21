"""Gaston mais forte: ombros, peito e braços mais largos (o desenho aprovado esticado só na parte de
cima, com transição suave na cintura). Atualiza assets/sprites/gaston.png a partir do recorte original
e imprime as juntas/contornos convertidos para o tools/make_rigs.py.
Uso: python3 tools/gaston_forte.py <recorte_original.png>"""
import sys, json
import numpy as np, cv2
from PIL import Image

LARG = 1.14          # quanto o tronco/braços alargam
Y0, Y1 = 0.46, 0.56  # transição (abaixo de Y1 não muda: quadril e pernas iguais)


def fator(yf):
    k = np.clip((Y1 - yf) / (Y1 - Y0), 0, 1)
    k = k * k * (3 - 2 * k)
    return 1.0 + (LARG - 1.0) * k


def converte(x, y, W, H, W2, cx):
    s = fator(y)
    pad = (W2 - W) / 2
    return (pad + cx + (x * W - cx) * s) / W2


if __name__ == "__main__":
    src = np.array(Image.open(sys.argv[1]).convert("RGBA"))
    H, W = src.shape[:2]
    cx = W * 0.49
    W2 = int(np.ceil(W * LARG)) + 4
    pad = (W2 - W) / 2
    yy, xx = np.mgrid[0:H, 0:W2].astype(np.float32)
    s = fator(yy / H).astype(np.float32)
    mapx = cx + (xx - pad - cx) / s
    out = cv2.remap(src, mapx, yy, cv2.INTER_CUBIC, borderMode=cv2.BORDER_CONSTANT, borderValue=(0, 0, 0, 0))
    Image.fromarray(out).save("assets/sprites/gaston.png")
    sys.path.insert(0, "tools")
    import make_rigs
    o = make_rigs.OVERRIDE["gaston"]
    j = {k: (round(converte(x, y, W, H, W2, cx), 3), y) for k, (x, y) in o["joints"].items()}
    polys = {k: [(round(converte(x / 100, y / 100, W, H, W2, cx) * 100, 1), y) for x, y in v] for k, v in o["arm_polys"].items()}
    print(json.dumps({"joints": j, "arm_polys": polys}))
