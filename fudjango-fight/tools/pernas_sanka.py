"""SANKA BRUNELLI com as pernas um pouco mais compridas (pedido dele, 26/12/2026).
Estica só a calça, da barra do violão até o cano da bota, nas quatro artes dele (sanka, sanka_2, sanka_3 e
sanka_4) e no esqueleto já gerado (peças, pesos e juntas). Rosto, cabelo, camisa, violão e botas ficam com os
mesmos pixels. A altura dele na ficha sobe na mesma medida, então o tronco continua do mesmo tamanho na tela.
Roda uma vez só (não faz nada em arte já esticada). Se refizer o esqueleto: devolver a arte antiga
(git show b893164:fudjango-fight/assets/sprites/sanka.png), rodar make_rigs.py e depois este arquivo.
Uso: python3 tools/pernas_sanka.py"""
import json, os
import cv2
import numpy as np

RAIZ = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets")
H0 = 720
MAIS = 42                     # pixels a mais na altura da arte (720 -> 762)
FAIXA = {"sanka_4": (0.606, 0.862), "sanka_2": (0.606, 0.862), "sanka_3": (0.606, 0.862), "sanka": (0.63, 0.875)}
H1 = H0 + MAIS


def ida(y, fx):
    """altura na arte antiga (pixels) -> altura na arte nova"""
    a, b = fx[0] * H0, fx[1] * H0
    return np.interp(y, [-1000, a, b, H0 + 1000], [-1000, a, b + MAIS, H1 + 1000])


def volta(y, fx):
    a, b = fx[0] * H0, fx[1] * H0
    return np.interp(y, [-1000, a, b + MAIS, H1 + 1000], [-1000, a, b, H0 + 1000])


def refaz(im, topo0, alt0, topo1, n1, alt1, fx):
    """im cobre [topo0, topo0+alt0] da arte antiga; devolve n1 linhas cobrindo [topo1, topo1+alt1] da nova"""
    yn = topo1 + (np.arange(n1) + 0.5) / n1 * alt1
    ys = (volta(yn, fx) - topo0) / alt0 * im.shape[0] - 0.5
    ys = np.where(np.abs(ys - np.round(ys)) < 1e-3, np.round(ys), ys)
    w = im.shape[1]
    mx = np.repeat(np.arange(w, dtype=np.float32)[None], n1, 0); my = np.repeat(ys.astype(np.float32)[:, None], w, 1)
    f = im.astype(np.float32)
    if im.ndim == 3 and im.shape[2] == 4:
        a = f[..., 3:] / 255.0
        o = cv2.remap(np.dstack([f[..., :3] * a, f[..., 3]]), mx, my, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
        rgb0 = cv2.remap(f[..., :3], mx, my, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
        al = o[..., 3:]
        o = np.dstack([np.where(al > 0.5, o[..., :3] * 255.0 / np.maximum(al, 0.5), rgb0), al])
    else:
        o = cv2.remap(f, mx, my, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
    return np.clip(np.round(o), 0, 255).astype(np.uint8)


def main():
    for id_, fx in FAIXA.items():
        p = os.path.join(RAIZ, "sprites", id_ + ".png")
        im = cv2.imread(p, cv2.IMREAD_UNCHANGED)
        if im.shape[0] != H0:
            print(id_, "já está com as pernas novas"); continue
        cv2.imwrite(p, refaz(im, 0, H0, 0, H1, H1, fx))
        pj = os.path.join(RAIZ, "rigs", id_ + ".json")
        j = json.load(open(pj))
        n = lambda y: float(ida(y * H0, fx)) / H1
        for k, v in j.items():
            if k == "hull":
                for q in v: q[1] = round(n(q[1]), 4)
            elif k == "layers":
                for l in v:
                    q = os.path.join(RAIZ, "rigs", l["tex"]); t = cv2.imread(q, cv2.IMREAD_UNCHANGED)
                    x, y, cw, ch = l["crop"]
                    y1, y2 = n(y), n(y + ch); n1 = int(round((y2 - y1) * H1))
                    cv2.imwrite(q, refaz(t, y * H0, ch * H0, y1 * H1, n1, (y2 - y1) * H1, fx))
                    l["crop"] = [x, round(y1, 6), cw, round(y2 - y1, 6)]
            elif isinstance(v, list) and len(v) == 2:
                v[1] = n(v[1])
        j["body_h"] = 1.0 - (n(1.0) - n(j["bottom"])) - n(j["bottom"] - j["body_h"]) if j["body_h"] < 1 else j["body_h"]
        j["bottom"] = n(j["bottom"])
        json.dump(j, open(pj, "w"))
        for q in sorted(os.listdir(os.path.join(RAIZ, "rigs"))):
            r = q[len(id_) + 1:-4] if q.startswith(id_ + "_") and q.endswith(".png") else ""
            if (r[:1] == "w" and r[1:].isdigit()) or (r[:1] == "L" and r.endswith("_w")):
                q = os.path.join(RAIZ, "rigs", q); t = cv2.imread(q, cv2.IMREAD_UNCHANGED)
                cv2.imwrite(q, refaz(t, 0, H0, 0, t.shape[0], H1, fx))
        print(id_, "ok")


if __name__ == "__main__":
    main()
