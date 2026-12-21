"""Lutador mais forte (Gaston, Kelvin): ombros, peito e braços mais largos (o desenho aprovado esticado só na parte de
cima, com transição suave na cintura). Atualiza assets/sprites/gaston.png a partir do recorte original
e imprime as juntas/contornos convertidos para o tools/make_rigs.py.
Uso: python3 tools/gaston_forte.py <recorte_original.png>"""
import sys, json
import numpy as np, cv2
from PIL import Image

import os
LARG = float(os.environ.get("LARG", "1.14"))   # quanto o tronco/braços alargam
ID = os.environ.get("ID", "gaston")
Y0, Y1 = float(os.environ.get("Y0", "0.46")), float(os.environ.get("Y1", "0.56"))  # transição (abaixo de Y1 não muda: quadril e pernas iguais)


H0, H1 = float(os.environ.get("H0", "0.16")), float(os.environ.get("H1", "0.22"))   # a cabeça (acima do pescoço) não alarga: o rosto fica igual ao desenho


def fator(yf):
    k = np.clip((Y1 - yf) / (Y1 - Y0), 0, 1)
    k = k * k * (3 - 2 * k)
    hk = np.clip((yf - H0) / (H1 - H0), 0, 1)
    hk = hk * hk * (3 - 2 * hk)
    return 1.0 + (LARG - 1.0) * k * hk


def converte(x, y, W, H, W2, cx):
    s = fator(y)
    pad = (W2 - W) / 2
    return (pad + cx + (x * W - cx) * s) / W2


if __name__ == "__main__":
    src = np.array(Image.open(sys.argv[1]).convert("RGBA"))
    H, W = src.shape[:2]
    cx = W * float(os.environ.get("CX", "0.49"))
    W2 = W + 2 * (int(np.ceil(W * (LARG - 1) / 2)) + 2)   # margem inteira: a cabeça é copiada pixel por pixel
    pad = (W2 - W) / 2
    yy, xx = np.mgrid[0:H, 0:W2].astype(np.float32)
    s = fator(yy / H).astype(np.float32)
    mapx = cx + (xx - pad - cx) / s
    out = cv2.remap(src, mapx, yy, cv2.INTER_CUBIC, borderMode=cv2.BORDER_CONSTANT, borderValue=(0, 0, 0, 0))
    Image.fromarray(out).save("assets/sprites/%s.png" % ID)
    # juntas originais (antes de alargar): de um make_rigs.py antigo (RIGS_SRC) ou do atual
    import importlib.util
    spec = importlib.util.spec_from_file_location("mr", os.environ.get("RIGS_SRC", "tools/make_rigs.py"))
    mr = importlib.util.module_from_spec(spec); sys.path.insert(0, "tools"); spec.loader.exec_module(mr)
    o = mr.OVERRIDE[ID]
    j = {k: (round(converte(x, y, W, H, W2, cx), 3), y) for k, (x, y) in o["joints"].items()}
    polys = {k: [(round(converte(x / 100, y / 100, W, H, W2, cx) * 100, 1), y) for x, y in v] for k, v in o.get("arm_polys", {}).items()}
    # caixas presas a um osso (pincel, paleta...): converte os cantos (largura pela altura do meio)
    att = {}
    for b, boxes in o.get("attach", {}).items():
        att[b] = []
        for bx in boxes:
            x0, y0, x1, y1 = bx[:4]
            ym = (y0 + y1) / 2
            nb = [round(converte(x0, ym, W, H, W2, cx), 3), y0, round(converte(x1, ym, W, H, W2, cx), 3), y1] + list(bx[4:])
            att[b].append(nb)
    print(json.dumps({"joints": j, "arm_polys": polys, "attach": att}))
