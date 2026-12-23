"""Figurantes do fundo dos cenários pintados (gente do lugar assistindo e passando) e enfeites animados.
Desenho próprio, plano, no mesmo estilo dos cenários e dos bichos (tools/make_bichos.py). Não são lutadores.
Saída:
  assets/img/figurantes/<tema>.png  folha com 6 pessoas (linhas) x 5 poses (colunas, quadro 128x256):
      0 parado, 1 acenando, 2 vibrando (braços para cima), 3 andando A, 4 andando B (de lado, olhando para a direita)
  assets/img/figurantes/<enfeite>.png  pipa, lanterna, petala, carro_a, carro_b, balao
Uso: python3 tools/make_figurantes.py"""
import math, os, random
import cairocffi as cairo

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "img", "figurantes")
os.makedirs(OUT, exist_ok=True)
CW, CH = 128, 256       # quadro de cada pose
FEET = 248              # linha do chão no quadro
BORDA = (0.12, 0.09, 0.08, 1.0)


def rgb(h, a=1.0):
    h = h.lstrip("#")
    return (int(h[0:2], 16) / 255, int(h[2:4], 16) / 255, int(h[4:6], 16) / 255, a)


def claro(c, k=0.25):
    return tuple(min(1.0, v + (1 - v) * k) for v in c[:3]) + (c[3],)


def escuro(c, k=0.25):
    return tuple(v * (1 - k) for v in c[:3]) + (c[3],)


def pinta(c, cor, y0, y1, lw=2.4):
    g = cairo.LinearGradient(0, y0, 0, y1)
    g.add_color_stop_rgba(0, *claro(cor, 0.18)); g.add_color_stop_rgba(1, *escuro(cor, 0.12))
    c.set_source(g); c.fill_preserve()
    c.set_source_rgba(*BORDA); c.set_line_width(lw); c.stroke()


def oval(c, x, y, rx, ry):
    c.save(); c.translate(x, y); c.scale(rx, ry); c.arc(0, 0, 1, 0, 2 * math.pi); c.restore()


def membro(c, x0, y0, x1, y1, cor, w):
    """Braço ou perna: traço grosso com contorno."""
    c.set_line_cap(cairo.LINE_CAP_ROUND)
    c.move_to(x0, y0); c.line_to(x1, y1)
    c.set_source_rgba(*BORDA); c.set_line_width(w + 4.5); c.stroke()
    c.move_to(x0, y0); c.line_to(x1, y1)
    c.set_source_rgba(*cor); c.set_line_width(w); c.stroke()


def mao(c, x, y, pele):
    c.arc(x, y, 5.2, 0, 2 * math.pi); pinta(c, pele, y - 5, y + 5, 2.0)


# ------------------------------------------------------------------ pessoa
# p: pele, roupa ("camisa", "vestido", "tunica", "quimono"), cor, cor2 (calça/saia/faixa),
#    cabelo (cor), estilo ("curto", "longo", "coque", "careca"), chapeu (None, "palha", "bone", "panama", "turbante", "lenco"),
#    objeto (None, "bandeira", "sombrinha", "maracas", "leque", "cesto")

def pessoa(c, p, pose, ox, oy):
    c.save(); c.translate(ox, oy)
    if pose >= 3:
        _de_lado(c, p, pose == 3)
    else:
        _de_frente(c, p, pose)
    c.restore()


def _cabeca(c, p, cx, cy, lado=False):
    pele = p["pele"]; cab = p["cabelo"]; est = p["estilo"]
    # cabelo de trás (longo)
    if est == "longo":
        c.move_to(cx - 18, cy - 4); c.curve_to(cx - 22, cy + 22, cx - 16, cy + 36, cx - 10, cy + 40)
        c.line_to(cx + 10, cy + 40); c.curve_to(cx + 16, cy + 36, cx + 22, cy + 22, cx + 18, cy - 4); c.close_path()
        if lado:
            c.new_path()
            c.move_to(cx - 4, cy - 10); c.curve_to(cx - 26, cy, cx - 20, cy + 34, cx - 12, cy + 40); c.line_to(cx + 2, cy + 30); c.close_path()
        pinta(c, cab, cy - 10, cy + 40)
    oval(c, cx, cy, 16, 18); pinta(c, pele, cy - 18, cy + 18)
    if lado:   # nariz
        c.move_to(cx + 14, cy - 2); c.line_to(cx + 20, cy + 4); c.line_to(cx + 14, cy + 6); c.close_path(); pinta(c, pele, cy, cy + 6, 1.6)
    # cabelo de cima
    if est in ("curto", "longo", "coque"):
        c.move_to(cx - 17, cy - 2)
        c.curve_to(cx - 18, cy - 24, cx + 18, cy - 24, cx + 17, cy - 2)
        c.curve_to(cx + 8, cy - 10, cx - 8, cy - 10, cx - 17, cy - 2); c.close_path()
        pinta(c, cab, cy - 20, cy)
    if est == "coque":
        oval(c, cx + (-6 if lado else 0), cy - 22, 9, 8); pinta(c, cab, cy - 30, cy - 14)
        c.move_to(cx - 10, cy - 26); c.line_to(cx + 12, cy - 32); c.set_source_rgba(*rgb("c8a040")); c.set_line_width(2); c.stroke()
    # rosto
    c.set_source_rgba(*rgb("1a1410"))
    if lado:
        c.arc(cx + 8, cy - 2, 2.0, 0, 2 * math.pi); c.fill()
        c.move_to(cx + 6, cy + 9); c.line_to(cx + 12, cy + 9); c.set_line_width(1.6); c.stroke()
    else:
        c.arc(cx - 6, cy - 2, 2.0, 0, 2 * math.pi); c.fill()
        c.arc(cx + 6, cy - 2, 2.0, 0, 2 * math.pi); c.fill()
        c.arc(cx, cy + 6, 5, 0.25 * math.pi, 0.75 * math.pi); c.set_line_width(1.6); c.stroke()
    _chapeu(c, p.get("chapeu"), cx, cy, lado)


def _chapeu(c, ch, cx, cy, lado):
    if ch == "palha":
        oval(c, cx, cy - 12, 27, 6); pinta(c, rgb("e8c870"), cy - 18, cy - 6)
        c.move_to(cx - 13, cy - 13); c.curve_to(cx - 12, cy - 34, cx + 12, cy - 34, cx + 13, cy - 13); c.close_path()
        pinta(c, rgb("e8c870"), cy - 32, cy - 12)
        c.rectangle(cx - 13, cy - 17, 26, 4); c.set_source_rgba(*rgb("a03020")); c.fill()
    elif ch == "panama":
        oval(c, cx, cy - 12, 24, 5); pinta(c, rgb("f2ead8"), cy - 17, cy - 7)
        c.move_to(cx - 12, cy - 13); c.line_to(cx - 11, cy - 30); c.curve_to(cx - 4, cy - 26, cx + 4, cy - 26, cx + 11, cy - 30)
        c.line_to(cx + 12, cy - 13); c.close_path(); pinta(c, rgb("f2ead8"), cy - 30, cy - 12)
        c.rectangle(cx - 12, cy - 18, 24, 4); c.set_source_rgba(*rgb("202020")); c.fill()
    elif ch == "bone":
        c.move_to(cx - 16, cy - 6); c.curve_to(cx - 16, cy - 28, cx + 16, cy - 28, cx + 16, cy - 6); c.close_path()
        pinta(c, rgb("2a5ac0"), cy - 26, cy - 6)
        if lado:
            c.move_to(cx + 10, cy - 8); c.line_to(cx + 30, cy - 6); c.line_to(cx + 12, cy - 3); c.close_path()
        else:
            oval(c, cx, cy - 6, 16, 4)
        pinta(c, rgb("1e4aa0"), cy - 10, cy - 2)
    elif ch == "turbante":
        oval(c, cx, cy - 14, 19, 13); pinta(c, rgb("f4f0e4"), cy - 27, cy - 2)
        c.move_to(cx - 16, cy - 16); c.curve_to(cx - 4, cy - 8, cx + 6, cy - 22, cx + 17, cy - 12)
        c.set_source_rgba(*rgb("c8c0b0")); c.set_line_width(2); c.stroke()
    elif ch == "lenco":
        c.move_to(cx - 19, cy + 18); c.curve_to(cx - 24, cy - 30, cx + 24, cy - 30, cx + 19, cy + 18)
        c.curve_to(cx + 12, cy + 4, cx + 15, cy - 12, cx, cy - 13)
        c.curve_to(cx - 15, cy - 12, cx - 12, cy + 4, cx - 19, cy + 18); c.close_path()
        pinta(c, rgb("3a6aa8"), cy - 28, cy + 18)


def _de_frente(c, p, pose):
    pele = p["pele"]; cor = p["cor"]; cor2 = p["cor2"]; roupa = p["roupa"]
    cx = 64
    # pernas
    for s in (-1, 1):
        x = cx + s * 8
        perna = pele if roupa in ("vestido",) else cor2
        if roupa in ("tunica", "quimono"):
            perna = pele
        membro(c, x, 150, x + s * 2, 234, perna, 12)
        oval(c, x + s * 4, 240, 10, 6); pinta(c, rgb("3a2a20") if roupa != "quimono" else rgb("f4f0e8"), 234, 246, 2)
    # corpo
    if roupa in ("tunica", "quimono"):
        hem = 232 if roupa == "tunica" else 236
        c.move_to(cx - 22, 70); c.line_to(cx + 22, 70); c.line_to(cx + 28, hem); c.line_to(cx - 28, hem); c.close_path()
        pinta(c, cor, 70, hem)
        if roupa == "quimono":
            c.move_to(cx - 12, 70); c.line_to(cx + 6, 120); c.set_source_rgba(*claro(cor, 0.5)); c.set_line_width(3); c.stroke()
            c.rectangle(cx - 23, 118, 46, 14); pinta(c, cor2, 118, 132, 2)
        else:
            c.move_to(cx, 72); c.line_to(cx, 120); c.set_source_rgba(*escuro(cor, 0.3)); c.set_line_width(2); c.stroke()
    elif roupa == "vestido":
        c.move_to(cx - 18, 70); c.line_to(cx + 18, 70); c.line_to(cx + 34, 196); c.curve_to(cx + 10, 202, cx - 10, 202, cx - 34, 196); c.close_path()
        pinta(c, cor, 70, 200)
        for k in range(5):   # bolinhas
            c.arc(cx - 20 + k * 10, 150 + (k % 2) * 22, 3, 0, 2 * math.pi); c.set_source_rgba(*claro(cor, 0.6)); c.fill()
    else:   # camisa e calça/bermuda
        c.move_to(cx - 20, 72); c.line_to(cx + 20, 72); c.line_to(cx + 19, 152); c.line_to(cx - 19, 152); c.close_path()
        pinta(c, cor, 72, 152)
        c.move_to(cx - 19, 150); c.line_to(cx + 19, 150); c.line_to(cx + 20, 160); c.line_to(cx - 20, 160); c.close_path()
        pinta(c, cor2, 150, 160, 2)
        c.move_to(cx, 76); c.line_to(cx, 148); c.set_source_rgba(*escuro(cor, 0.25)); c.set_line_width(1.6); c.stroke()
    # braços: 0 parado (ao lado), 1 acenando (direito para cima), 2 vibrando (os dois para cima)
    manga = cor
    braco = [(cx - 21, 78, cx - 30, 144), (cx + 21, 78, cx + 30, 144)]
    if pose == 1:
        braco[1] = (cx + 21, 78, cx + 40, 30)
    elif pose == 2:
        braco = [(cx - 21, 78, cx - 40, 26), (cx + 21, 78, cx + 40, 26)]
    obj = p.get("objeto")
    if obj == "sombrinha" and pose == 0:
        braco[1] = (cx + 21, 78, cx + 28, 118)
    for (x0, y0, x1, y1) in braco:
        membro(c, x0, y0, x1, y1, manga, 11)
        mao(c, x1, y1, pele)
    _objeto_frente(c, obj, pose, braco, p)
    # pescoço e cabeça
    c.rectangle(cx - 6, 60, 12, 12); c.set_source_rgba(*pele); c.fill()
    _cabeca(c, p, cx, 44)


def _objeto_frente(c, obj, pose, braco, p):
    if obj == "bandeira":
        x, y = braco[1][2], braco[1][3]
        top = max(y - 40, 3)
        membro(c, x, y + 4, x, top, rgb("8a6038"), 3)
        c.move_to(x, top); c.line_to(x + 34, top + 8); c.line_to(x, top + 22); c.close_path()   # flâmula verde e amarela
        pinta(c, rgb("1e9a3e"), top, top + 22, 2)
        c.move_to(x + 4, top + 7); c.line_to(x + 18, top + 10); c.line_to(x + 4, top + 15); c.close_path()
        c.set_source_rgba(*rgb("f4d020")); c.fill()
    elif obj == "maracas":
        for (x0, y0, x1, y1) in braco:
            oval(c, x1, y1 - 10, 6, 8); pinta(c, rgb("e04a20") if x1 < 64 else rgb("f0b020"), y1 - 18, y1 - 2, 2)
    elif obj == "sombrinha":
        x, y = braco[1][2], braco[1][3]
        topo = y - 86 if pose == 0 else y - 50
        membro(c, x, y, x - 8, topo, rgb("6a4020"), 3)
        c.move_to(x - 8 - 44, topo + 14); c.curve_to(x - 8 - 30, topo - 16, x - 8 + 30, topo - 16, x - 8 + 44, topo + 14); c.close_path()
        pinta(c, p.get("cor_obj", rgb("d83040")), topo - 10, topo + 14)
        for k in range(-3, 4):
            c.move_to(x - 8, topo - 6); c.line_to(x - 8 + k * 13, topo + 13); c.set_source_rgba(*escuro(p.get("cor_obj", rgb("d83040")), 0.35)); c.set_line_width(1.2); c.stroke()
    elif obj == "leque":
        x, y = braco[0][2], braco[0][3]
        c.move_to(x, y); c.arc(x, y, 18, -2.4, -0.7); c.close_path(); pinta(c, rgb("f0e0f0"), y - 18, y, 2)
    elif obj == "cesto":
        c.move_to(64 - 22, 28); c.line_to(64 + 22, 28); c.line_to(64 + 16, 13); c.line_to(64 - 16, 13); c.close_path()
        pinta(c, rgb("b8863a"), 13, 28)


def _de_lado(c, p, passo_a):
    """Andando para a direita: dois quadros (pernas abertas / pernas cruzando)."""
    pele = p["pele"]; cor = p["cor"]; cor2 = p["cor2"]; roupa = p["roupa"]
    cx = 64
    abre = 22 if passo_a else 6
    perna = cor2 if roupa == "camisa" else pele
    sapato = rgb("3a2a20") if roupa != "quimono" else rgb("f4f0e8")
    # perna de trás, braço de trás
    membro(c, cx, 150, cx - abre, 234, escuro(perna, 0.15), 12); oval(c, cx - abre + 5, 240, 10, 5); pinta(c, sapato, 235, 245, 2)
    membro(c, cx, 80, cx + abre * 0.9, 140, escuro(cor, 0.15), 10); mao(c, cx + abre * 0.9, 140, escuro(pele, 0.1))
    saia = roupa != "camisa"
    if saia:   # perna da frente por baixo da saia ou túnica
        membro(c, cx, 150, cx + abre, 234, perna, 12); oval(c, cx + abre + 5, 240, 10, 5); pinta(c, sapato, 235, 245, 2)
    # corpo
    if roupa in ("tunica", "quimono"):
        hem = 230
        c.move_to(cx - 14, 70); c.line_to(cx + 14, 70); c.line_to(cx + 20 + abre * 0.3, hem); c.line_to(cx - 20 - abre * 0.3, hem); c.close_path()
        pinta(c, cor, 70, hem)
        if roupa == "quimono":
            c.rectangle(cx - 15, 118, 30, 13); pinta(c, cor2, 118, 131, 2)
    elif roupa == "vestido":
        c.move_to(cx - 13, 70); c.line_to(cx + 13, 70); c.line_to(cx + 26, 196); c.line_to(cx - 26, 196); c.close_path()
        pinta(c, cor, 70, 196)
    else:
        c.move_to(cx - 14, 72); c.line_to(cx + 14, 72); c.line_to(cx + 14, 154); c.line_to(cx - 14, 154); c.close_path()
        pinta(c, cor, 72, 154)
    # perna da frente, braço da frente
    if not saia:
        membro(c, cx, 150, cx + abre, 234, perna, 12); oval(c, cx + abre + 5, 240, 10, 5); pinta(c, sapato, 235, 245, 2)
    obj = p.get("objeto")
    if obj == "sombrinha":
        membro(c, cx, 80, cx + 16, 110, cor, 10); mao(c, cx + 16, 110, pele)
        membro(c, cx + 16, 110, cx + 6, 8, rgb("6a4020"), 3)
        oval(c, cx + 6, 14, 46, 14); pinta(c, p.get("cor_obj", rgb("d83040")), 0, 28)
    else:
        membro(c, cx, 80, cx - abre * 0.9, 140, cor, 10); mao(c, cx - abre * 0.9, 140, pele)
    if obj == "cesto":
        c.move_to(cx - 20, 28); c.line_to(cx + 20, 28); c.line_to(cx + 14, 13); c.line_to(cx - 14, 13); c.close_path()
        pinta(c, rgb("b8863a"), 13, 28)
    c.rectangle(cx - 6, 60, 12, 12); c.set_source_rgba(*pele); c.fill()
    _cabeca(c, p, cx, 44, lado=True)


# ------------------------------------------------------------------ gente de cada lugar
PELES = [rgb("f2c8a8"), rgb("d8a07a"), rgb("b07850"), rgb("8a5a3a"), rgb("5e3a26")]
CAB = {"preto": rgb("1e1a18"), "castanho": rgb("5a3a22"), "loiro": rgb("d8b060"), "grisalho": rgb("b8b4b0")}

GENTE = {
    "brasil": [
        dict(pele=PELES[2], roupa="camisa", cor=rgb("f4d020"), cor2=rgb("2a4aa0"), cabelo=CAB["preto"], estilo="curto", chapeu="palha", objeto="bandeira"),
        dict(pele=PELES[4], roupa="vestido", cor=rgb("e83a6a"), cor2=rgb("e83a6a"), cabelo=CAB["preto"], estilo="longo"),
        dict(pele=PELES[1], roupa="camisa", cor=rgb("2aa04a"), cor2=rgb("f0f0f0"), cabelo=CAB["castanho"], estilo="curto", chapeu="bone"),
        dict(pele=PELES[3], roupa="camisa", cor=rgb("f0f0f0"), cor2=rgb("3a3a50"), cabelo=CAB["grisalho"], estilo="curto", chapeu="palha"),
        dict(pele=PELES[0], roupa="vestido", cor=rgb("f08a20"), cor2=rgb("f08a20"), cabelo=CAB["loiro"], estilo="longo"),
        dict(pele=PELES[2], roupa="camisa", cor=rgb("e03a2a"), cor2=rgb("2a2a30"), cabelo=CAB["preto"], estilo="curto", objeto="cesto"),
    ],
    "japao": [
        dict(pele=PELES[0], roupa="quimono", cor=rgb("2a3a80"), cor2=rgb("c8a040"), cabelo=CAB["preto"], estilo="coque", objeto="sombrinha", cor_obj=rgb("d83040")),
        dict(pele=PELES[1], roupa="quimono", cor=rgb("f0a0c0"), cor2=rgb("8a2a5a"), cabelo=CAB["preto"], estilo="coque", objeto="leque"),
        dict(pele=PELES[0], roupa="quimono", cor=rgb("5a5a60"), cor2=rgb("1e1e24"), cabelo=CAB["preto"], estilo="curto"),
        dict(pele=PELES[1], roupa="quimono", cor=rgb("c8302a"), cor2=rgb("f0d060"), cabelo=CAB["preto"], estilo="coque", objeto="sombrinha", cor_obj=rgb("f0e8d0")),
        dict(pele=PELES[0], roupa="quimono", cor=rgb("3a7a5a"), cor2=rgb("f0e8d0"), cabelo=CAB["grisalho"], estilo="careca"),
        dict(pele=PELES[1], roupa="quimono", cor=rgb("8a5ac0"), cor2=rgb("f0c0d8"), cabelo=CAB["preto"], estilo="longo"),
    ],
    "cuba": [
        dict(pele=PELES[3], roupa="camisa", cor=rgb("f4f0e4"), cor2=rgb("d8c8a0"), cabelo=CAB["preto"], estilo="curto", chapeu="panama", objeto="maracas"),
        dict(pele=PELES[2], roupa="vestido", cor=rgb("e0302a"), cor2=rgb("e0302a"), cabelo=CAB["preto"], estilo="longo"),
        dict(pele=PELES[4], roupa="camisa", cor=rgb("40a8d8"), cor2=rgb("f0f0f0"), cabelo=CAB["preto"], estilo="curto", chapeu="panama"),
        dict(pele=PELES[1], roupa="vestido", cor=rgb("f4d020"), cor2=rgb("f4d020"), cabelo=CAB["castanho"], estilo="coque"),
        dict(pele=PELES[2], roupa="camisa", cor=rgb("f08a8a"), cor2=rgb("3a3a50"), cabelo=CAB["grisalho"], estilo="curto", chapeu="panama"),
        dict(pele=PELES[3], roupa="camisa", cor=rgb("3aa06a"), cor2=rgb("2a2a30"), cabelo=CAB["preto"], estilo="curto", objeto="maracas"),
    ],
    "egito": [
        dict(pele=PELES[2], roupa="tunica", cor=rgb("f4f0e4"), cor2=rgb("f4f0e4"), cabelo=CAB["preto"], estilo="curto", chapeu="turbante"),
        dict(pele=PELES[3], roupa="tunica", cor=rgb("3a6aa8"), cor2=rgb("3a6aa8"), cabelo=CAB["preto"], estilo="curto", chapeu="lenco", objeto="cesto"),
        dict(pele=PELES[2], roupa="tunica", cor=rgb("8a6a4a"), cor2=rgb("8a6a4a"), cabelo=CAB["preto"], estilo="curto", chapeu="turbante"),
        dict(pele=PELES[1], roupa="tunica", cor=rgb("c8402a"), cor2=rgb("c8402a"), cabelo=CAB["preto"], estilo="longo", chapeu="lenco"),
        dict(pele=PELES[3], roupa="tunica", cor=rgb("6aa0c8"), cor2=rgb("6aa0c8"), cabelo=CAB["grisalho"], estilo="curto"),
        dict(pele=PELES[2], roupa="camisa", cor=rgb("f0e0b0"), cor2=rgb("5a4a3a"), cabelo=CAB["preto"], estilo="curto", chapeu="bone"),
    ],
}


def folha(tema):
    gente = GENTE[tema]
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, CW * 5, CH * len(gente))
    c = cairo.Context(s)
    c.set_line_join(cairo.LINE_JOIN_ROUND); c.set_line_cap(cairo.LINE_CAP_ROUND)
    for row, p in enumerate(gente):
        for pose in range(5):
            c.save(); c.rectangle(pose * CW, row * CH, CW, CH); c.clip()
            pessoa(c, p, pose, pose * CW, row * CH)
            c.restore()
    s.write_to_png(os.path.join(OUT, tema + ".png"))


# ------------------------------------------------------------------ enfeites
def tela(w, h):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, h)
    c = cairo.Context(s)
    c.set_line_join(cairo.LINE_JOIN_ROUND); c.set_line_cap(cairo.LINE_CAP_ROUND)
    return s, c


def pipa():
    s, c = tela(128, 256)
    c.move_to(64, 6); c.line_to(118, 60); c.line_to(64, 130); c.line_to(10, 60); c.close_path()
    pinta(c, rgb("f03a2a"), 6, 130)
    c.move_to(64, 6); c.line_to(64, 130); c.move_to(10, 60); c.line_to(118, 60)
    c.set_source_rgba(*rgb("f4d020")); c.set_line_width(4); c.stroke()
    c.move_to(64, 130)
    for k in range(6):   # rabiola
        c.curve_to(64 + (12 if k % 2 else -12), 146 + k * 18, 64, 150 + k * 18, 64, 154 + k * 18)
    c.set_source_rgba(*BORDA); c.set_line_width(2); c.stroke()
    for k in range(5):
        y = 150 + k * 20
        c.move_to(64, y); c.line_to(54, y - 6); c.line_to(54, y + 6); c.close_path()
        c.move_to(64, y); c.line_to(74, y - 6); c.line_to(74, y + 6); c.close_path()
        c.set_source_rgba(*[rgb("f4d020"), rgb("2a9a4a"), rgb("2a5ad8")][k % 3]); c.fill()
    s.write_to_png(os.path.join(OUT, "pipa.png"))


def lanterna():
    s, c = tela(96, 160)
    c.move_to(48, 0); c.line_to(48, 20); c.set_source_rgba(*BORDA); c.set_line_width(3); c.stroke()
    c.rectangle(30, 18, 36, 10); pinta(c, rgb("2a2a2a"), 18, 28, 2)
    c.save(); c.translate(48, 82); c.scale(40, 56); c.arc(0, 0, 1, 0, 2 * math.pi); c.restore()
    g = cairo.RadialGradient(48, 82, 4, 48, 82, 56)
    g.add_color_stop_rgba(0, *rgb("fff0a0")); g.add_color_stop_rgba(0.45, *rgb("f86a30")); g.add_color_stop_rgba(1, *rgb("c8201a"))
    c.set_source(g); c.fill_preserve(); c.set_source_rgba(*BORDA); c.set_line_width(2.4); c.stroke()
    for k in range(-2, 3):
        c.move_to(48 + k * 14, 30); c.curve_to(48 + k * 20, 82, 48 + k * 20, 82, 48 + k * 14, 134)
        c.set_source_rgba(0.5, 0.08, 0.05, 0.6); c.set_line_width(1.4); c.stroke()
    c.rectangle(30, 134, 36, 10); pinta(c, rgb("2a2a2a"), 134, 144, 2)
    c.move_to(48, 144); c.line_to(48, 158); c.set_source_rgba(*rgb("f4d020")); c.set_line_width(4); c.stroke()
    s.write_to_png(os.path.join(OUT, "lanterna.png"))


def petala():
    s, c = tela(32, 32)
    c.move_to(16, 2); c.curve_to(30, 8, 26, 28, 16, 30); c.curve_to(6, 28, 2, 8, 16, 2); c.close_path()
    g = cairo.LinearGradient(0, 2, 0, 30)
    g.add_color_stop_rgba(0, *rgb("fff0f6")); g.add_color_stop_rgba(1, *rgb("f090b8"))
    c.set_source(g); c.fill()
    s.write_to_png(os.path.join(OUT, "petala.png"))


def carro(nome, cor):
    """Carro antigo de Havana, de lado, olhando para a direita."""
    s, c = tela(512, 192)
    # carroceria com para-lamas arredondados
    c.move_to(20, 130); c.curve_to(18, 100, 40, 92, 90, 90); c.line_to(150, 88)
    c.curve_to(170, 46, 200, 40, 250, 40); c.line_to(320, 40); c.curve_to(350, 42, 370, 60, 384, 88)
    c.line_to(450, 92); c.curve_to(486, 96, 496, 110, 494, 132); c.line_to(494, 146); c.line_to(20, 146); c.close_path()
    pinta(c, cor, 40, 146, 3)
    c.move_to(26, 112); c.line_to(488, 114); c.set_source_rgba(*claro(cor, 0.55)); c.set_line_width(5); c.stroke()
    # vidros
    for (x0, x1) in ((176, 262), (276, 362)):
        c.move_to(x0, 86); c.curve_to(x0 + 10, 56, x0 + 20, 52, x0 + 30, 52); c.line_to(x1 - 24, 52)
        c.curve_to(x1 - 10, 54, x1, 70, x1 + 6, 86); c.close_path()
        pinta(c, rgb("a8d8f0"), 52, 86, 2)
    # para-choques cromados e farol
    c.rectangle(8, 132, 40, 12); pinta(c, rgb("e8e8f0"), 132, 144, 2)
    c.rectangle(466, 132, 40, 12); pinta(c, rgb("e8e8f0"), 132, 144, 2)
    oval(c, 486, 108, 8, 10); pinta(c, rgb("fff4c0"), 98, 118, 2)
    # rodas
    for x in (112, 410):
        c.arc(x, 148, 34, 0, 2 * math.pi); pinta(c, rgb("202020"), 114, 182, 3)
        c.arc(x, 148, 16, 0, 2 * math.pi); pinta(c, rgb("e8e8f0"), 132, 164, 2)
    s.write_to_png(os.path.join(OUT, nome + ".png"))


def balao():
    s, c = tela(192, 256)
    c.move_to(96, 8); c.curve_to(196, 8, 184, 130, 120, 176); c.line_to(72, 176); c.curve_to(8, 130, -4, 8, 96, 8); c.close_path()
    pinta(c, rgb("f0a020"), 8, 176, 3)
    for k, cor in enumerate(["e0302a", "2a6ad8", "e0302a"]):
        x = 52 + k * 44
        c.move_to(96, 10); c.curve_to(x - 10, 40, x - 14, 120, 96 - (96 - x) * 0.4, 174)
        c.curve_to(x + 10, 120, x + 10, 40, 96, 10); c.close_path()
        c.set_source_rgba(*rgb(cor, 0.85)); c.fill()
    for x0, x1 in ((74, 80), (118, 112)):
        c.move_to(x0, 176); c.line_to(x1, 210); c.set_source_rgba(*BORDA); c.set_line_width(2); c.stroke()
    c.rectangle(76, 208, 40, 30); pinta(c, rgb("a8783a"), 208, 238, 2.4)
    s.write_to_png(os.path.join(OUT, "balao.png"))


if __name__ == "__main__":
    for tema in GENTE:
        folha(tema)
    pipa(); lanterna(); petala(); balao()
    carro("carro_a", rgb("e8402a")); carro("carro_b", rgb("40a8c8"))
    print("figurantes:", sorted(os.listdir(OUT)))
