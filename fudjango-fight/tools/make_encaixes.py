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
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPR = os.path.join(ROOT, "assets", "sprites"); RIG = os.path.join(ROOT, "assets", "rigs")
PAD = 70   # folga em volta do desenho (o cotovelo do Nikoloco fica na beirada)


def camada(d, nome, W, H):
    """peça no tamanho do desenho inteiro (float 0..1, RGBA)"""
    l = next(x for x in d["layers"] if x["name"] == nome)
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


def tubo(out, P, Q, r0, r1, src, S0, S1, faixa=None, t0=None, t1=None, fim=False, borda_src=None, escuro=0.0, liso=0.0, comeco=True):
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
    k = np.clip(t / max(tf, 1), 0, 1); r = r0 + (r1 - r0) * k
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
        d = np.minimum(u - a, b - u); cor = cor * (1 - escuro * np.clip(1 - d / 3.0, 0, 1) * (t > -0.3 * r0))[..., None]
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


def raiz(peca, P, Q, t0, t1, r0, maxw=None, src=None, tmax=1.0, **kw):
    """refaz o começo de uma peça (do centro da junta até t0) com a textura dela mesma entre t0 e t1"""
    P_, e, n, L = eixo(P, Q); s = peca if src is None else src
    p = s.copy()
    if maxw:   # corta o que passa da largura do membro (barra da saia, fiapos)
        H, W = p.shape[:2]; yy, xx = np.mgrid[0:H, 0:W].astype(float); dx, dy = xx - P_[0], yy - P_[1]
        t = dx * e[0] + dy * e[1]; u = dx * n[0] + dy * n[1]; fora = (t < tmax * L) & (np.abs(u) > maxw)
        p[fora] = 0
    ts = np.arange(int(t0 * L), int(t0 * L) + 4); lo, hi = bordas(p, P_, e, n, ts, int(r0 * 2.4))
    base = p.copy()
    return tubo(base, P, Q, r0, r0, p, P_ + e * L * t0, P_ + e * L * t1, faixa=(lo.mean(), hi.mean()), t1=t0, **kw)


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


GARRAFA = [(290, 150), (312, 150), (315, 163), (309, 181), (320, 195), (330, 212), (330, 285), (306, 292), (300, 300), (246, 300), (243, 286), (244, 222), (256, 220),
           (261, 195), (266, 183), (286, 178), (289, 165)]
MAO_EVILASIO = [(140, 262), (185, 262), (192, 278), (203, 300), (213, 312), (235, 318), (256, 342), (252, 372), (244, 378), (222, 380), (214, 362), (200, 345), (184, 322), (165, 297), (140, 296)]

# perna: t0/t1 = trecho bom da coxa (0 = quadril, 1 = joelho), r = raio no quadril (fração da altura)
PERNAS = {
    "fujango": {"fleg": dict(t0=0.5, t1=0.85, r=0.062), "bleg": dict(t0=0.5, t1=0.85, r=0.062)},
    "barolo": {"fleg": dict(t0=0.38, t1=0.62, r=0.056), "bleg": dict(t0=0.35, t1=0.6, r=0.056)},
    "jaguar": {"fleg": dict(t0=0.45, t1=0.9, r=0.07), "bleg": dict(t0=0.45, t1=0.9, r=0.07)},
    "roqueiro": {"fleg": dict(t0=0.34, t1=0.48, r=0.055), "bleg": dict(t0=0.34, t1=0.48, r=0.055)},
    "ze": {"fleg": dict(t0=0.5, t1=0.75, r=0.062), "bleg": dict(t0=0.3, t1=0.5, r=0.062)},
    "puma": {"fleg": dict(t0=0.55, t1=0.95, r=0.066), "bleg": dict(t0=0.5, t1=0.9, r=0.066)},
    "jurema": {"fleg": dict(t0=0.3, t1=0.55, r=0.062, maxw=0.066, tmax=0.95, lim=55)},
    "lucas": {"fleg": dict(t0=0.35, t1=0.75, r=0.05), "bleg": dict(t0=0.35, t1=0.6, r=0.05)},
    "gaston": {"fleg": dict(t0=0.42, t1=0.7, r=0.062), "bleg": dict(t0=0.42, t1=0.7, r=0.062)},
    "macaco": {"fleg": dict(t0=0.5, t1=0.95, r=0.062), "bleg": dict(t0=0.45, t1=0.9, r=0.062)},
}


def recorta(peca, pontos):
    """só a parte da peça dentro dos pontos (coordenadas do desenho original)"""
    masc = Image.new("L", (peca.shape[1], peca.shape[0])); ImageDraw.Draw(masc).polygon([(x + PAD, y + PAD) for x, y in pontos], fill=255)
    out = peca.copy(); out[..., 3] *= np.asarray(masc.filter(ImageFilter.GaussianBlur(0.8)), np.float32) / 255
    return out


def bracos(id_, d, W, H, lista):
    o = lambda x, y: (x + PAD, y + PAD)   # ponto do desenho original
    if id_ == "fabio":
        S, E, M = px(d, "fsh", W, H), px(d, "fel", W, H), px(d, "fhand", W, H); ff = camada(d, "ffa", W, H)
        q = lambda a: (E[0] + (M[0] - E[0]) * a, E[1] + (M[1] - E[1]) * a)
        fu = tubo(vazio(W, H), S, E, 16, 18, ff, q(0.2), q(0.5), fim=True, escuro=0.5)
        salva(id_, d, "fua", fu, lista, W, H)
        lista[-1]["lim"] = 56   # só com o braço bem aberto (na defesa o ombro do desenho encaixa melhor)
        salva(id_, d, "ffa", raiz(ff, E, M, 0.3, 0.55, 20, escuro=0.5), lista, W, H)
    if id_ == "ze":
        S, E, M = px(d, "fsh", W, H), px(d, "fel", W, H), px(d, "fhand", W, H)
        bu = camada(d, "bua", W, H); ff = camada(d, "ffa", W, H)
        salva(id_, d, "fua", tubo(vazio(W, H), S, E, 36, 31, bu, o(248, 140), o(236, 215), borda_src=32, fim=True, escuro=0.6), lista, W, H)
        salva(id_, d, "ffa", raiz(ff, E, M, 0.14, 0.36, 30, maxw=44, tmax=0.5, escuro=0.5), lista, W, H)
    if id_ == "nikoloco":
        S, E, M = px(d, "fsh", W, H), px(d, "fel", W, H), px(d, "fhand", W, H)
        bf = camada(d, "bfa", W, H); co = camada(d, "body", W, H); ff = camada(d, "ffa", W, H)
        q = lambda a: (S[0] + (E[0] - S[0]) * a, S[1] + (E[1] - S[1]) * a)
        pele = (o(56, 205), o(78, 150))
        fu = tubo(vazio(W, H), q(0.3), E, 21, 19, bf, *pele, fim=True, escuro=0.6)
        fu = tubo(fu, S, q(0.62), 25, 26, co, o(150, 250), o(150, 300), borda_src=28, escuro=0.6)
        salva(id_, d, "fua", fu, lista, W, H)
        lista[-1]["lim"] = 32
        # só a garrafa e a mão: o pedaço de camiseta atrás da garrafa fica fora
        obj = recorta(ff, GARRAFA)
        base = tubo(vazio(W, H), E, M, 19, 17, bf, *pele, fim=False, escuro=0.5)
        al = obj[..., 3:]; base[..., :3] = base[..., :3] * (1 - al) + obj[..., :3] * al; base[..., 3] = np.maximum(base[..., 3], obj[..., 3])
        salva(id_, d, "ffa", base, lista, W, H)


def extras(id_, d, W, H, lista):
    if id_ == "evilasio":   # braço de trás no soco: passa por cima do peito, inteiro do ombro à mão
        S, E, M = px(d, "bsh", W, H), px(d, "bel", W, H), px(d, "bhand", W, H)
        salva(id_, d, "bua", raiz(camada(d, "bua", W, H), S, E, 0.35, 0.6, 30, escuro=0.5), lista, W, H)
        lista[-1]["cima_de"] = "bfa"
        salva(id_, d, "bfa", raiz(recorta(camada(d, "bfa", W, H), MAO_EVILASIO), E, M, 0.1, 0.22, 20, escuro=0.5), lista, W, H)
    if id_ in ("puma", "fujango"):   # chutando, o pedaço da calça que ficava no corpo (embaixo do casaco ou da faixa) some
        xm, ym = {"puma": (300, 362), "fujango": (0, 482)}[id_]
        c = camada(d, "body", W, H); yy, xx = np.mgrid[0:c.shape[0], 0:c.shape[1]] - PAD
        verm = (c[..., 0] > 0.3) & (c[..., 0] > 1.9 * c[..., 1]) & (c[..., 3] > 0.4)
        lab, n = nd.label(nd.binary_closing(verm, iterations=2)); tam = nd.sum(verm, lab, range(n + 1))
        casaco = nd.binary_dilation(tam[lab] > 300, iterations=2)
        fora = (xx > xm) & (yy > ym) & ~casaco
        c[..., 3] *= 1 - nd.gaussian_filter(fora.astype(np.float32), 0.7)
        salva(id_, d, "body", c, lista, W, H)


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
    for id_ in args or sorted(set(PERNAS) | {"fabio", "nikoloco", "ze", "evilasio"}):
        jp = os.path.join(RIG, id_ + ".json"); txt = open(jp).read(); d = json.loads(txt)
        W, H = Image.open(os.path.join(SPR, id_ + ".png")).size; lista = []
        for nome, c in PERNAS.get(id_, {}).items():
            c = dict(c); k = nome[0]; r = c.pop("r") * H; mw = c.pop("maxw", None); lim = c.pop("lim", None)
            P, K = px(d, k + "hip", W, H), px(d, k + "knee", W, H)
            salva(id_, d, nome, raiz(camada(d, nome, W, H), P, K, c.pop("t0"), c.pop("t1"), r, maxw=mw * H if mw else None, escuro=0.35, **c), lista, W, H)
            if lim: lista[-1]["lim"] = lim   # só entra com giro maior (a saia inteira é melhor no pulo)
        bracos(id_, d, W, H, lista); extras(id_, d, W, H, lista)
        d["encaixes"] = lista
        corpo = txt.rstrip(); corpo = corpo[:corpo.index(', "encaixes"')] if ', "encaixes"' in corpo else corpo[:corpo.rstrip("}").__len__()].rstrip()
        open(jp, "w").write(corpo + ', "encaixes": ' + json.dumps(lista) + "}"); json.load(open(jp))
        print(id_, [(l["name"], l["crop"]) for l in lista])


if __name__ == "__main__":
    main()
