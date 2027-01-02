#!/usr/bin/env python3
"""Encaixes (5.10.68): peças extras de braço e perna para quando o membro gira bastante.

As peças normais foram recortadas da pose do desenho: giradas, apareciam cortadas retas, com pedaço de cinto
ou de saia, ou soltas do ombro. Aqui cada uma ganha uma versão com a junta redonda e completa, pintada com o
próprio tecido/pele do desenho. O jogo só mostra essa versão quando o osso gira (fighter_model.gd, _troca_encaixes).
Parado, o desenho original não muda. Também gera <arte>_vol.png: o contorno borrado do desenho inteiro, usado
pela luz e sombra (antes a luz usava o contorno de cada peça e deixava manchas).

Uso: python3 tools/make_encaixes.py [--vol] [id ...]      (precisa de numpy, pillow e scipy)
"""
import json, os, sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPR = os.path.join(ROOT, "assets", "sprites"); RIG = os.path.join(ROOT, "assets", "rigs")
PAD = 70   # folga em volta do desenho (o cotovelo do Nikoloco fica na beirada)


def camada(d, nome, W, H):
    """peça no tamanho do desenho inteiro (float 0..1, RGBA)"""
    l = next(x for x in d["layers"] if x["name"] == nome)
    if nome == "body" and d.get("corpo"): l = d["corpo"]   # corpo limpo (make_bracos.py)
    t = Image.open(os.path.join(RIG, l["tex"])).convert("RGBA"); c = l["crop"]
    out = np.zeros((H, W, 4), np.float32); x0, y0 = round(c[0] * W), round(c[1] * H)
    a = np.asarray(t, np.float32) / 255; h, w = min(a.shape[0], H - y0), min(a.shape[1], W - x0)
    out[y0:y0 + h, x0:x0 + w] = a[:h, :w]
    return np.pad(out, ((PAD, PAD), (PAD, PAD), (0, 0)))


def vazio(W, H): return np.zeros((H + 2 * PAD, W + 2 * PAD, 4), np.float32)


def eixo(P, Q):
    P, Q = np.array(P, float), np.array(Q, float); L = np.hypot(*(Q - P)); e = (Q - P) / L
    return P, e, np.array([-e[1], e[0]]), L


def amostra(img, x, y):
    return np.stack([nd.map_coordinates(img[..., k], [y, x], order=1, mode="nearest") for k in range(4)], -1)


def bordas(src, P, e, n, ts, larg):
    """largura da peça (lado -, lado +) em cada altura ts do eixo"""
    us = np.arange(-larg, larg + 1); lo, hi = [], []
    for t in ts:
        p = P + e * t
        a = nd.map_coordinates(src[..., 3], [p[1] + n[1] * us, p[0] + n[0] * us], order=1) > 0.5
        idx = np.flatnonzero(a)
        if len(idx) == 0: lo.append(np.nan); hi.append(np.nan); continue
        c = idx[np.argmin(abs(us[idx]))]; i = c
        while i > 0 and a[i - 1]: i -= 1
        j = c
        while j < len(a) - 1 and a[j + 1]: j += 1
        lo.append(us[i]); hi.append(us[j])
    lo, hi = np.array(lo, float), np.array(hi, float); ok = ~np.isnan(lo)
    lo, hi = (np.interp(ts, np.array(ts)[ok], v[ok]) for v in (lo, hi))
    return nd.gaussian_filter1d(lo, 2), nd.gaussian_filter1d(hi, 2)


def tubo(out, P, Q, r0, r1, src, S0, S1, faixa=None, t0=None, t1=None, fim=False, borda_src=None, escuro=0.0, liso=0.0, comeco=True, bojo=0.0):
    """Desenha em `out` um tubo de ponta redonda de P a Q (raios r0 e r1), com a textura de `src` tirada do eixo
    S0->S1. t0/t1: só até essa fração do comprimento (o resto de `out` fica). fim: ponta redonda também em Q."""
    H, W = out.shape[:2]; P, e, n, L = eixo(P, Q); SP, se, sn, SL = eixo(S0, S1)
    yy, xx = np.mgrid[0:H, 0:W].astype(float); dx, dy = xx - P[0], yy - P[1]
    t = dx * e[0] + dy * e[1]; u = dx * n[0] + dy * n[1]
    tf = L * (1.0 if t1 is None else t1)
    ts = np.arange(0, int(SL) + 1)
    if borda_src is None: lo, hi = bordas(src, SP, se, sn, ts, int(max(r0, r1) * 2.2) + 6)
    else: lo, hi = np.full(len(ts), -borda_src, float), np.full(len(ts), borda_src, float)
    # alvo: metade da largura em cada altura
    k = np.clip(t / max(tf, 1), 0, 1); r = (r0 + (r1 - r0) * k) * (1 + bojo * np.sin(np.pi * np.clip(k * 1.5, 0, 1)))
    if faixa is not None:   # emenda com a peça original: as bordas chegam na largura real dela
        fl, fh = faixa; kk = k * k * (3 - 2 * k)
        a, b = -r0 + (fl + r0) * kk, r0 + (fh - r0) * kk
    else: a, b = -r, r
    cap = np.sqrt(np.clip(r0 * r0 - np.minimum(t, 0) ** 2, 0, None)) / r0
    if fim: cap = np.where(t > L, np.sqrt(np.clip(r1 * r1 - np.maximum(t - L, 0) ** 2, 0, None)) / max(r1, 1), cap)
    a, b = a * cap, b * cap
    v = np.clip((u - a) / np.maximum(b - a, 1e-3), 0, 1)
    # textura: vai e volta no trecho bom (sem emenda visível)
    fase = np.abs(np.mod((tf - t) + SL, 2 * SL) - SL) if faixa is not None else np.abs(np.mod(t + SL, 2 * SL) - SL)
    sl, sh = np.interp(fase, ts, lo), np.interp(fase, ts, hi)
    m = 1.0 / np.maximum(sh - sl, 4)
    vv = np.clip(v, 1.2 * m, 1 - 1.2 * m); us = sl + (sh - sl) * vv
    cor = amostra(src, SP[0] + se[0] * fase + sn[0] * us, SP[1] + se[1] * fase + sn[1] * us)[..., :3]
    if liso > 0: cor = cor * (1 - liso) + liso * np.stack([nd.gaussian_filter(cor[..., c], 6) for c in range(3)], -1)
    if escuro > 0:   # contorno escuro, como no traço do desenho
        d = np.minimum(u - a, b - u); cor = cor * (1 - escuro * np.clip(1.5 - d / 2.2, 0, 1))[..., None]
    alfa = np.clip(np.minimum(u - a, b - u) + 0.5, 0, 1) * ((t > -r0) & (t < (L + r1 if fim else tf) + 0.5))
    if not comeco: alfa = alfa * np.clip(t + 1, 0, 1)
    dentro = (t < tf + 0.5) if not fim else (t < L + r1)
    out2 = out.copy()
    if faixa is not None:   # troca o começo inteiro da peça pelo tubo (some o canto reto, o cinto, a saia)
        out2[dentro] = 0
    al = alfa[..., None] * dentro[..., None]
    rgb = out2[..., :3] * (1 - al) + cor * al
    out2[..., :3] = np.where(al + out2[..., 3:] > 0, rgb, out2[..., :3]); out2[..., 3] = np.maximum(out2[..., 3], al[..., 0])
    return out2


def raiz(peca, P, Q, t0, t1, r0, maxw=None, src=None, tmax=1.0, alarga=0.0, **kw):
    """refaz o começo de uma peça (do centro da junta até t0) com a textura dela mesma entre t0 e t1"""
    P_, e, n, L = eixo(P, Q); s = peca if src is None else src
    p = s.copy()
    if maxw:   # corta o que passa da largura do membro (barra da saia, fiapos)
        H, W = p.shape[:2]; yy, xx = np.mgrid[0:H, 0:W].astype(float); dx, dy = xx - P_[0], yy - P_[1]
        t = dx * e[0] + dy * e[1]; u = dx * n[0] + dy * n[1]; fora = (t < tmax * L) & (np.abs(u) > maxw * (1 + alarga * np.clip(t / L, 0, 1)))
        p[fora] = 0
    ts = np.arange(int(t0 * L), int(t0 * L) + 4); lo, hi = bordas(p, P_, e, n, ts, int(r0 * 2.4))
    base = p.copy()
    return tubo(base, P, Q, r0, r0, p, P_ + e * L * t0, P_ + e * L * t1, faixa=(lo.mean(), hi.mean()), t1=t0, **kw)


def grava_lista(jp, chave, lista):
    """põe (ou troca) uma lista no fim do json do esqueleto, sem mexer no resto do arquivo"""
    txt = open(jp).read().rstrip(); d = json.loads(txt)
    guarda = {k: d[k] for k in ("encaixes", "bracos", "corpo") if k in d and k != chave}
    fim = min([txt.index(', "%s"' % k) for k in ("encaixes", "bracos", "corpo") if ', "%s"' % k in txt] or [txt.rindex("}")])
    corpo = txt[:fim].rstrip()
    guarda[chave] = lista
    open(jp, "w").write(corpo + "".join(', "%s": %s' % (k, json.dumps(v)) for k, v in sorted(guarda.items()) if v) + "}"); json.load(open(jp))


def px(d, k, W, H): return (d[k][0] * W + PAD, d[k][1] * H + PAD)


def salva(id_, d, nome, img, lista, W, H):
    a = img[..., 3] > 0.02; ys, xs = np.flatnonzero(a.any(1)), np.flatnonzero(a.any(0))
    x0, x1, y0, y1 = int(max(xs[0] - 2, 0)), int(min(xs[-1] + 3, a.shape[1])), int(max(ys[0] - 2, 0)), int(min(ys[-1] + 3, a.shape[0]))
    im = img.copy()   # cor por baixo da transparência (sem franja escura na borda)
    falta = im[..., 3] < 0.5; idx = nd.distance_transform_edt(falta, return_distances=False, return_indices=True)
    im[..., :3] = im[idx[0], idx[1], :3]
    arq = f"{id_}_E{nome}.png"
    Image.fromarray((np.clip(im[y0:y1, x0:x1], 0, 1) * 255 + 0.5).astype(np.uint8)).save(os.path.join(RIG, arq), optimize=True)
    lista.append({"name": nome, "tex": arq, "crop": [round((x0 - PAD) / W, 6), round((y0 - PAD) / H, 6), round((x1 - x0) / W, 6), round((y1 - y0) / H, 6)]})


# perna: t0/t1 = trecho bom da coxa (0 = quadril, 1 = joelho), r = raio no quadril (fração da altura)
# 5.10.69: t0 o mais perto possível do quadril, para o tecido do desenho ficar como é (só o canto da junta é refeito)
PERNAS = {
    "fujango": {"fleg": dict(t0=0.36, t1=0.8, r=0.062), "bleg": dict(t0=0.36, t1=0.8, r=0.062)},
    "barolo": {"fleg": dict(t0=0.2, t1=0.55, r=0.056), "bleg": dict(t0=0.2, t1=0.55, r=0.056)},
    "jaguar": {"fleg": dict(t0=0.08, t1=0.8, r=0.07), "bleg": dict(t0=0.08, t1=0.8, r=0.07)},
    "roqueiro": {"fleg": dict(t0=0.25, t1=0.45, r=0.055), "bleg": dict(t0=0.25, t1=0.45, r=0.055)},
    "ze": {"fleg": dict(t0=0.36, t1=0.7, r=0.062), "bleg": dict(t0=0.22, t1=0.45, r=0.062)},
    "puma": {"fleg": dict(t0=0.5, t1=0.95, r=0.066), "bleg": dict(t0=0.18, t1=0.8, r=0.066)},
    "jurema": {"fleg": dict(t0=0.08, t1=0.5, r=0.062, maxw=0.064, tmax=0.95, lim=55)},
    "lucas": {"fleg": dict(t0=0.02, t1=0.6, r=0.058, lim=48), "bleg": dict(t0=0.1, t1=0.6, r=0.056, lim=48)},
    "gaston": {"fleg": dict(t0=0.3, t1=0.68, r=0.062), "bleg": dict(t0=0.34, t1=0.68, r=0.062)},
    "jacare": {"fleg": dict(t0=0.15, t1=0.8, r=0.06), "bleg": dict(t0=0.15, t1=0.8, r=0.06)},
    "alexandre": {"fleg": dict(t0=0.3, t1=0.7, r=0.06), "bleg": dict(t0=0.3, t1=0.7, r=0.06)},
    "pantera": {"fleg": dict(t0=0.12, t1=0.8, r=0.06), "bleg": dict(t0=0.12, t1=0.8, r=0.06)},
    "raposa": {"fleg": dict(t0=0.12, t1=0.8, r=0.062), "bleg": dict(t0=0.12, t1=0.8, r=0.062)},
    "touro": {"fleg": dict(t0=0.12, t1=0.7, r=0.066), "bleg": dict(t0=0.12, t1=0.7, r=0.066)},
    "macaco": {"fleg": dict(t0=0.1, t1=0.9, r=0.066), "bleg": dict(t0=0.1, t1=0.9, r=0.066)},
}


BACIA = {"lucas": 0.5}


def bacia(id_, d, c, W, H):
    """fundilho: pano da própria calça ligando as duas coxas por trás do cinto e da roupa (o chute abria um vão ali)"""
    p = PERNAS[id_]; q = p["fleg"]; A, B, K = px(d, "bhip", W, H), px(d, "fhip", W, H), px(d, "fknee", W, H)
    P, e, n, L = eixo(B, K); r = q["r"] * H * BACIA.get(id_, 0.9)
    return sobre(tubo(vazio(W, H), A, B, r, r, camada(d, "fleg", W, H), P + e * L * q["t0"], P + e * L * q["t1"], fim=True), c)


def sobre(base, cima):
    al = cima[..., 3:]; tot = al + base[..., 3:] * (1 - al); out = base.copy()
    out[..., :3] = (cima[..., :3] * al + base[..., :3] * base[..., 3:] * (1 - al)) / np.maximum(tot, 1e-5); out[..., 3] = tot[..., 0]
    return out


def extras(id_, d, W, H, lista):
    if id_ in PERNAS and id_ not in ("puma", "fujango", "jurema"):
        salva(id_, d, "body", bacia(id_, d, camada(d, "body", W, H), W, H), lista, W, H)
        if "lim" in PERNAS[id_]["fleg"]: lista[-1]["lim"] = PERNAS[id_]["fleg"]["lim"]
    if id_ == "kelvin":   # manga sem o risco claro da beirada do recorte (aparecia com o braço levantado)
        c = camada(d, "fua", W, H); cinza = (c[..., :3].max(-1) - c[..., :3].min(-1) < 0.2) & (c[..., :3].mean(-1) > 0.17)
        idx = nd.distance_transform_edt(nd.binary_dilation(cinza, iterations=2) | (c[..., 3] < 0.9), return_distances=False, return_indices=True)
        m = nd.gaussian_filter(nd.binary_dilation(cinza, iterations=2).astype(np.float32), 0.8)[..., None]
        c[..., :3] = c[..., :3] * (1 - m) + c[idx[0], idx[1], :3] * m; salva(id_, d, "fua", c, lista, W, H)
    if id_ == "fujango":   # rabo inteiro até o corpo (com a perna levantada aparecia o corte reto)
        c = camada(d, "tail", W, H); xx = np.mgrid[0:c.shape[0], 0:c.shape[1]][1] - PAD; c[xx > 186] = 0
        z = lambda x, y: (x + PAD, y + PAD)
        salva(id_, d, "tail", sobre(tubo(vazio(W, H), z(275, 478), z(180, 545), 19, 27, c, z(184, 544), z(138, 556), fim=True, escuro=0.3), c), lista, W, H)
    if id_ in ("puma", "fujango"):   # chutando, o pedaço da calça que ficava no corpo (embaixo do casaco ou da faixa) some
        xm, ym = {"puma": (300, 362), "fujango": (0, 482)}[id_]
        c = camada(d, "body", W, H); yy, xx = np.mgrid[0:c.shape[0], 0:c.shape[1]] - PAD
        verm = (c[..., 0] > 0.3) & (c[..., 0] > 1.9 * c[..., 1]) & (c[..., 3] > 0.4)
        lab, n = nd.label(nd.binary_closing(verm, iterations=2)); tam = nd.sum(verm, lab, range(n + 1))
        casaco = nd.binary_dilation(tam[lab] > 300, iterations=2)
        fora = (xx > xm) & (yy > ym) & ~casaco
        c[..., 3] *= 1 - nd.gaussian_filter(fora.astype(np.float32), 0.7)
        salva(id_, d, "body", bacia(id_, d, c, W, H), lista, W, H)


def volume(id_):
    a = Image.open(os.path.join(SPR, id_ + ".png")).convert("RGBA").getchannel("A"); W, H = a.size
    h = 256; w = max(8, round(W * h / H)); A = np.asarray(a.resize((w, h), Image.BOX), float) / 255
    s = 4.2; B = nd.gaussian_filter(np.pad(A, 24), s); g = np.sqrt(2 * np.pi) * s
    gx, gy = np.gradient(B, axis=1)[24:-24, 24:-24] * g, np.gradient(B, axis=0)[24:-24, 24:-24] * g
    im = np.stack([0.5 - 0.5 * gx, 0.5 + 0.5 * gy, A], -1)   # x para a direita, y para cima, apontando para fora
    Image.fromarray((np.clip(im, 0, 1) * 255 + 0.5).astype(np.uint8)).save(os.path.join(RIG, id_ + "_vol.png"), optimize=True)


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    if "--vol" in sys.argv:
        for f in sorted(os.listdir(SPR)):
            if f.endswith(".png") and os.path.exists(os.path.join(RIG, f[:-4] + ".json")): volume(f[:-4])
    for id_ in args or sorted(set(PERNAS) | {"kelvin"}):
        jp = os.path.join(RIG, id_ + ".json"); txt = open(jp).read(); d = json.loads(txt)
        W, H = Image.open(os.path.join(SPR, id_ + ".png")).size; lista = []
        for nome, c in PERNAS.get(id_, {}).items():
            c = dict(c); k = nome[0]; r = c.pop("r") * H; mw = c.pop("maxw", None); lim = c.pop("lim", None)
            P, K = px(d, k + "hip", W, H), px(d, k + "knee", W, H)
            salva(id_, d, nome, raiz(camada(d, nome, W, H), P, K, c.pop("t0"), c.pop("t1"), r, maxw=mw * H if mw else r * 1.12, alarga=0.0 if mw else 0.55, escuro=0.35, **c), lista, W, H)
            if lim: lista[-1]["lim"] = lim   # só entra com giro maior (a saia inteira é melhor no pulo)
        extras(id_, d, W, H, lista)
        d["encaixes"] = lista
        grava_lista(jp, "encaixes", lista)
        print(id_, [(l["name"], l["crop"]) for l in lista])


if __name__ == "__main__":
    main()
