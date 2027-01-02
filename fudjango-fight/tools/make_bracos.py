#!/usr/bin/env python3
"""Braços inteiros e retos (5.10.69). Cada braço dobrado do desenho vira UMA peça só, reta, do ombro à mão:
o antebraço e a mão são os do desenho (sem redesenhar) e a parte de cima usa o tecido/pele do próprio desenho.
No jogo a peça só gira no ombro (fighter_model.gd, _braco_reto): não existe cotovelo para entortar.
Quem já foi desenhado com o braço reto (Léo, Gaston, Kelvin, Milly, Mama...) usa o próprio desenho.

Uso: python3 tools/make_bracos.py [id ...]   ->  assets/rigs/<id>_B<f|b>.png e a lista "bracos" em <id>.json
Coordenadas em pixels do desenho (assets/sprites/<id>.png). Precisa de numpy, pillow e scipy.
"""
import json, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_encaixes import SPR, RIG, tubo, camada, grava_lista, PAD
FOLGA = 60


def gira(img, E, M, alvo, esc, tam, espelha=False):
    """põe o pedaço `img` com E em `alvo` e a direção E->M virada para baixo"""
    E, M = np.array(E, float), np.array(M, float); d = (M - E) / np.hypot(*(M - E))
    yy, xx = np.mgrid[0:tam[1], 0:tam[0]].astype(float)
    b = (yy - alvo[1]) / esc; a = (xx - alvo[0]) / esc * (-1 if espelha else 1)
    n = np.array([d[1], -d[0]])   # com d para baixo, n aponta para a direita
    sx, sy = E[0] + d[0] * b + n[0] * a, E[1] + d[1] * b + n[1] * a
    return np.stack([nd.map_coordinates(img[..., k], [sy, sx], order=1, cval=0.0) for k in range(4)], -1)


def sobre(base, cima):
    al = cima[..., 3:]; out = base.copy(); tot = al + base[..., 3:] * (1 - al)
    out[..., :3] = (cima[..., :3] * al + base[..., :3] * base[..., 3:] * (1 - al)) / np.maximum(tot, 1e-5); out[..., 3] = tot[..., 0]
    return out


def recorta(img, pts, mole=0.7):
    m = Image.new("L", (img.shape[1], img.shape[0])); ImageDraw.Draw(m).polygon([tuple(p) for p in pts], fill=255)
    o = img.copy(); o[..., 3] *= np.asarray(m.filter(ImageFilter.GaussianBlur(mole)), np.float32) / 255
    return o


def peca(id_, d, nome, W, H):
    """uma peça do esqueleto no tamanho do desenho; "ffa_livre" = a mão sem o objeto"""
    if nome.endswith("_livre"):
        l = next(x for x in d["layers"] if x["name"] == nome[:-6]); d = {"layers": [dict(l, name=nome, tex=l["tex"].replace(".png", "_livre.png"))]}
    return camada(d, nome, W, H)[PAD:-PAD, PAD:-PAD].copy()


def corpo(id_, ops, d, W, H):
    """tira do corpo os restos dos braços dobrados e refaz o tecido que ficava embaixo"""
    d = {k: v for k, v in d.items() if k != "corpo"}; c = peca(id_, d, "body", W, H)
    for op in ops:
        m = Image.new("L", (W, H)); ImageDraw.Draw(m).polygon([tuple(p) for p in op["poly"]], fill=255)
        a = np.asarray(m.filter(ImageFilter.GaussianBlur(op.get("mole", 0.8))), np.float32)[..., None] / 255
        if op["op"] == "apaga": c[..., 3:] *= 1 - a
        else:
            dx, dy = op["de"]; yy, xx = np.mgrid[0:H, 0:W]; o = c[np.clip(yy + dy, 0, H - 1), np.clip(xx + dx, 0, W - 1)]
            a = a * o[..., 3:]; c[..., :3] = c[..., :3] * (1 - a) + o[..., :3] * a
    return c


def braco(id_, esp, d, W, H):
    spr = np.asarray(Image.open(os.path.join(SPR, id_ + ".png")).convert("RGBA"), np.float32) / 255
    L = esp["L"]; tam = (420, int(L + 420)); S = (210.0, 110.0); out = np.zeros((tam[1], tam[0], 4), np.float32)
    E = (S[0] + esp.get("desvio", 0), S[1] + L)
    partes = []
    for u in esp["cima"]:   # tubos da parte de cima: de..ate em px do ombro para baixo
        src = peca(id_, d, u["peca"], W, H) if "peca" in u else spr
        if "poly" in u: src = recorta(src, u["poly"], 0.5)
        t = tubo(np.zeros_like(out), (S[0], S[1] + u.get("de", 0)), (S[0] + esp.get("desvio", 0), S[1] + u.get("ate", L)), u["r0"], u["r1"], src, u["tex"][0], u["tex"][1], borda_src=u.get("meia"), fim=u.get("fim", True), escuro=u.get("escuro", 0.75), bojo=u.get("bojo", 0.07))
        if "brilho" in u:   # tira o reflexo branco estourado, pondo a cor do próprio braço
            lum = t[..., :3].mean(-1); ok = (t[..., 3] > 0.9) & (lum < u["brilho"]) & (lum > u["brilho"] * 0.45)
            w = np.clip((lum - u["brilho"]) / 0.12, 0, 1)[..., None] * 0.9; t[..., :3] = t[..., :3] * (1 - w) + t[ok][:, :3].mean(0) * 1.25 * w
        partes.append(t)
    f = esp["baixo"]; src = peca(id_, d, f["peca"], W, H) if "peca" in f else spr
    bx = gira(recorta(src, f["poly"]) if "poly" in f else src, f["E"], f["M"], E, f.get("esc", 1.0), tam, f.get("espelha", False))
    ordem = partes + [bx] if not esp.get("manga_cima") else [bx] + partes
    for p in ordem: out = sobre(out, p)
    return out, S


def salva(id_, arq, img, W, H, ox=0.0, oy=0.0):
    a = img[..., 3] > 0.02; ys, xs = np.flatnonzero(a.any(1)), np.flatnonzero(a.any(0))
    x0, x1, y0, y1 = int(max(xs[0] - 2, 0)), int(min(xs[-1] + 3, a.shape[1])), int(max(ys[0] - 2, 0)), int(min(ys[-1] + 3, a.shape[0]))
    idx = nd.distance_transform_edt(img[..., 3] < 0.5, return_distances=False, return_indices=True); img = img.copy(); img[..., :3] = img[idx[0], idx[1], :3]
    Image.fromarray((np.clip(img[y0:y1, x0:x1], 0, 1) * 255 + 0.5).astype(np.uint8)).save(os.path.join(RIG, arq), optimize=True)
    return {"tex": arq, "crop": [round((x0 + ox) / W, 6), round((y0 + oy) / H, 6), round((x1 - x0) / W, 6), round((y1 - y0) / H, 6)]}


def main():
    from bracos_dados import BRACOS
    from bracos_corpo import CORPO
    for id_ in sys.argv[1:] or sorted(set(BRACOS) | set(CORPO)):
        jp = os.path.join(RIG, id_ + ".json"); d = json.load(open(jp)); W, H = Image.open(os.path.join(SPR, id_ + ".png")).size; lista = []
        for k, esp in BRACOS.get(id_, {}).items():
            img, S = braco(id_, esp, d, W, H); P = esp["S"]
            e = {"name": k, **salva(id_, f"{id_}_B{k}.png", img, W, H, P[0] - S[0], P[1] - S[1]), "S": [round(P[0] / W, 6), round(P[1] / H, 6)]}
            for c in ("abre", "so_soco", "atras"):
                if c in esp: e[c] = esp[c]
            lista.append(e)
        grava_lista(jp, "corpo", salva(id_, f"{id_}_Bcorpo.png", corpo(id_, CORPO[id_], d, W, H), W, H) if id_ in CORPO else {})
        grava_lista(jp, "bracos", lista); print(id_, [l["name"] for l in lista])


if __name__ == "__main__": main()
