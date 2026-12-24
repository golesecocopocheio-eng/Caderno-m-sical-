"""Retratos (assets/img/portrait_<id>.png, 256x256) tirados das artes pintadas novas de 24/12/2026, para
os lutadores cujo retrato antigo mostrava a pose antiga (Evilásio, Barolo, Alexandre e Léo). Gaston, Milly
e Kelvin já têm retrato pintado igual à arte nova e não mudam.
Uso: python3 tools/artes_novas_retrato.py"""
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# (centro x, topo y, lado) em frações da altura do recorte (sprites/<id>.png)
QUADRO = {"evilasio": (0.53, 0.0, 0.36), "barolo": (0.60, 0.065, 0.36), "alexandre": (0.50, 0.0, 0.40), "leo": (0.50, 0.0, 0.30)}

for id_, (cx, y0, lado) in QUADRO.items():
    im = Image.open(os.path.join(ROOT, "assets", "sprites", id_ + ".png")).convert("RGBA")
    W, H = im.size
    s = int(lado * H); x0 = int(cx * W - s / 2); y = int(y0 * H)
    q = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    q.paste(im.crop((max(x0, 0), y, min(x0 + s, W), y + s)), (max(-x0, 0), 0))
    q.resize((256, 256), Image.LANCZOS).save(os.path.join(ROOT, "assets", "img", "portrait_%s.png" % id_))
    print(id_, (x0, y, s))
