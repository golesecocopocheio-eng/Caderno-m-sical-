#!/usr/bin/env python3
"""Gera a arte das telas de abertura (menu e escolha) em assets/telas/.
Fundo: imagem aprovada pelo Sanka em 26/12/2026 (tools/telas_ref/menu_ref.jpg), limpa dos botões
e textos pintados, que no jogo são botões de verdade. Uso: python3 tools/make_telas.py"""
import cv2, numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
R = "tools/telas_ref/menu_ref.jpg"; O = "assets/telas/"
rng = np.random.default_rng(7)

def fundo():
    im = cv2.imread(R); h, w = im.shape[:2]
    m = np.zeros((h, w), np.uint8)
    # entre um botão e outro a imagem original aparece: apaga só os botões e as letras
    for y in (168, 220, 272, 324, 377, 429, 481, 534, 586): m[y - 25:y + 26, 919:1319] = 255
    hsv = cv2.cvtColor(im, cv2.COLOR_BGR2HSV)
    for x0, y0, x1, y1 in [(834, 38, 1404, 138), (984, 614, 1252, 644), (10, 638, 140, 666)]:
        claro = (hsv[y0:y1, x0:x1, 2] > 165).astype(np.uint8) * 255
        m[y0:y1, x0:x1] |= cv2.dilate(claro, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (19, 19)))
    # preenche em tamanho menor (rápido e liso) e só usa dentro da máscara
    s = 0.5
    p = cv2.inpaint(cv2.resize(im, None, fx=s, fy=s, interpolation=cv2.INTER_AREA), cv2.resize(m, None, fx=s, fy=s, interpolation=cv2.INTER_NEAREST), 5, cv2.INPAINT_TELEA)
    p = cv2.GaussianBlur(cv2.resize(p, (w, h), interpolation=cv2.INTER_CUBIC), (0, 0), 2.5)
    a = cv2.GaussianBlur(m, (0, 0), 1.5)[..., None] / 255.0
    lim = (im * (1 - a) + p * a).astype(np.uint8)
    g = cv2.resize(lim, None, fx=1.6, fy=1.6, interpolation=cv2.INTER_LANCZOS4)
    g = cv2.addWeighted(g, 1.35, cv2.GaussianBlur(g, (0, 0), 1.6), -0.35, 0)
    cv2.imwrite(O + "menu_fundo.jpg", g, [cv2.IMWRITE_JPEG_QUALITY, 90])
    # escolha: mesma vila espelhada (lado escuro fica atrás dos painéis) e um pouco fora de foco
    e = cv2.GaussianBlur(cv2.flip(lim, 1), (0, 0), 1.7)
    cv2.imwrite(O + "escolha_fundo.jpg", cv2.resize(e, None, fx=1.3, fy=1.3, interpolation=cv2.INTER_CUBIC), [cv2.IMWRITE_JPEG_QUALITY, 90])

def mascara(w, h, r, folga=0):
    k = 4; m = Image.new("L", (w * k, h * k), 0)
    ImageDraw.Draw(m).rounded_rectangle([folga * k, folga * k, (w - folga) * k - 1, (h - folga) * k - 1], max(1, (r - folga)) * k, fill=255)
    return np.asarray(m.resize((w, h), Image.LANCZOS), np.float32) / 255

def veio(w, h):
    n = rng.normal(0, 1, (h, w)).astype(np.float32)
    f = cv2.GaussianBlur(n, (0, 0), sigmaX=60, sigmaY=1.3); f /= f.std()
    g = cv2.GaussianBlur(n, (0, 0), sigmaX=140, sigmaY=5); g /= g.std()
    return f * 0.6 + g * 0.6

def placa(nome, w, h, r, cima, baixo, borda_c, borda_b, forca=9, brilho=False, bw=5, luz=0):
    S = 14; W, H = w + 2 * S, h + 2 * S
    y = np.linspace(0, 1, h)[:, None, None]
    cor = np.array(cima) * (1 - y) + np.array(baixo) * y
    cor = np.repeat(cor, w, 1) + veio(w, h)[..., None] * forca
    if brilho:
        cor[: h // 2] += 34 * np.linspace(1, .35, h // 2)[:, None, None]
    fora = mascara(w, h, r); dentro = mascara(w, h, r, bw); fio = mascara(w, h, r, bw + 2)
    b = np.repeat(np.array(borda_c) * (1 - y) + np.array(borda_b) * y, w, 1)
    c = b * (1 - dentro[..., None]) + np.array([40, 18, 6]) * (dentro - fio)[..., None] + cor * fio[..., None]
    out = np.zeros((H, W, 4), np.float32)
    som = np.zeros((H, W), np.float32); som[S:S + h, S:S + w] = fora
    if luz:
        glow = cv2.GaussianBlur(som, (0, 0), 6); out[..., :3] = (255, 190, 70); out[..., 3] = np.clip(glow * 1.2, 0, 1) * 255 * luz
    else:
        som = cv2.GaussianBlur(np.roll(som, 4, 0), (0, 0), 4); out[..., 3] = som * 140
    a = fora[..., None]; s = out[S:S + h, S:S + w]
    fa = a + (s[..., 3:] / 255) * (1 - a)
    s[..., :3] = (c * a + s[..., :3] * (s[..., 3:] / 255) * (1 - a)) / np.maximum(fa, 1e-4); s[..., 3:] = fa * 255
    Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), "RGBA").save(O + nome)

def nome_placa():
    """placa do lutador: trapézio de couro com fio laranja"""
    k = 3; w, h = 500, 116; im = Image.new("RGBA", (w * k, h * k)); d = ImageDraw.Draw(im)
    def pol(f): return [((8 + f) * k, (8 + f) * k), ((w - 8 - f) * k, (8 + f) * k), ((w - 34 - f * .7) * k, (h - 10 - f) * k), ((34 + f * .7) * k, (h - 10 - f) * k)]
    som = Image.new("RGBA", im.size); ImageDraw.Draw(som).polygon([(x, y + 5 * k) for x, y in pol(0)], fill=(0, 0, 0, 150)); im.alpha_composite(som.filter(ImageFilter.GaussianBlur(5 * k)))
    d = ImageDraw.Draw(im); d.polygon(pol(0), fill=(245, 150, 40, 255)); d.polygon(pol(5), fill=(48, 25, 14, 255))
    im.resize((w, h), Image.LANCZOS).save(O + "placa_nome.png")

def texto(nome, txt, fonte, tam, cima, meio, baixo, incl=0.0, luz=False, borda=9):
    f = ImageFont.truetype("assets/fonts/" + fonte, tam); x0, y0, x1, y1 = f.getbbox(txt)
    P = 46; W, H = x1 - x0 + 2 * P + int(abs(incl) * tam), y1 - y0 + 2 * P
    def camada(b):
        m = Image.new("L", (W, H)); ImageDraw.Draw(m).text((P - x0, P - y0), txt, font=f, fill=255, stroke_width=b, stroke_fill=255)
        return m.transform((W, H), Image.AFFINE, (1, incl, -incl * H * .35, 0, 1, 0), Image.BICUBIC) if incl else m
    im = Image.new("RGBA", (W, H))
    def pinta(m, c, dy=0, bl=0, al=1.0):
        a = Image.new("L", (W, H)); a.paste(m, (0, dy))
        if bl: a = a.filter(ImageFilter.GaussianBlur(bl))
        l = Image.new("RGBA", (W, H), c + (0,)); l.putalpha(a.point(lambda v: int(v * al))); im.alpha_composite(l)
    if luz: pinta(camada(borda + 4), (255, 170, 40), 0, 14, .9)
    pinta(camada(borda), (0, 0, 0), 8, 5, .6); pinta(camada(borda), (58, 24, 6), 4); pinta(camada(borda), (74, 32, 9)); pinta(camada(3), (150, 78, 18))
    y = np.clip((np.arange(H) - P) / (y1 - y0), 0, 1)[:, None, None]
    g = np.where(y < .5, np.array(cima) * (1 - 2 * y) + np.array(meio) * 2 * y, np.array(meio) * (2 - 2 * y) + np.array(baixo) * (2 * y - 1))
    m = camada(0); a = np.asarray(m, np.float32) / 255
    rel = np.clip(a - np.roll(a, 3, 0), 0, 1); rel2 = np.clip(a - np.roll(a, -3, 0), 0, 1)
    c = np.clip(np.repeat(g, W, 1) + rel[..., None] * 60 - rel2[..., None] * 70, 0, 255)
    im.alpha_composite(Image.fromarray(np.dstack([c, a * 255]).astype(np.uint8), "RGBA")); im.save(O + nome)

fundo()
placa("botao.png", 800, 96, 16, (124, 62, 32), (74, 34, 17), (214, 160, 98), (150, 96, 50))
placa("botao_ouro.png", 800, 96, 16, (222, 142, 48), (150, 78, 20), (255, 226, 150), (226, 160, 70), luz=.75)
placa("botao_toque.png", 800, 96, 16, (168, 92, 44), (110, 54, 24), (255, 222, 140), (220, 160, 80), luz=.5)
placa("iniciar.png", 640, 140, 22, (255, 188, 48), (216, 92, 8), (255, 236, 160), (200, 110, 24), 5, True, 8, 1)
placa("painel.png", 400, 300, 24, (52, 30, 20), (40, 21, 13), (246, 158, 52), (214, 122, 30), 3, False, 6)
nome_placa()
texto("titulo.png", "FUDJANGO FIGHT 3D", "Rye-Regular.ttf", 120, (255, 226, 130), (246, 160, 40), (176, 88, 16))
texto("vs.png", "VS", "LilitaOne-Regular.ttf", 150, (255, 240, 130), (255, 176, 30), (228, 82, 10), .22, True)

# ícones do menu (traço claro, contorno escuro)
C = 'fill="#ffe9bd" stroke="#4a2410" stroke-width="3" stroke-linejoin="round" stroke-linecap="round"'
L = 'fill="none" stroke="#4a2410" stroke-width="3" stroke-linecap="round"'
import math
eng = " ".join(f"{32 + r * math.cos(t):.1f},{32 + r * math.sin(t):.1f}" for i in range(8) for r, t in [(20, math.radians(i * 45 - 15)), (27, math.radians(i * 45 - 9)), (27, math.radians(i * 45 + 9)), (20, math.radians(i * 45 + 15))])
IC = {
 "jogar": f'<path {C} d="M16 8 L54 32 L16 56 Z"/>',
 "historia": f'<path {C} d="M32 16 C24 9 13 9 6 12 V50 C13 47 24 47 32 54 C40 47 51 47 58 50 V12 C51 9 40 9 32 16 Z"/><path {L} d="M32 17 V52 M13 21 C18 20 22 21 26 23 M13 31 C18 30 22 31 26 33 M51 21 C46 20 42 21 38 23 M51 31 C46 30 42 31 38 33"/>',
 "amigo": f'<circle {C} cx="43" cy="20" r="9"/><path {C} d="M30 52 C30 36 60 36 60 52 Z"/><circle {C} cx="24" cy="22" r="11"/><path {C} d="M5 57 C5 35 43 35 43 57 Z"/>',
 "arcade": f'<path {C} d="M28 22 H36 V44 H28 Z"/><circle {C} cx="32" cy="15" r="10"/><path {C} d="M12 42 H52 L58 57 H6 Z"/>',
 "torneio": f'<path {L} style="stroke:#4a2410;stroke-width:9" d="M18 14 H8 C8 27 13 31 21 32 M46 14 H56 C56 27 51 31 43 32"/><path fill="none" stroke="#ffe9bd" stroke-width="4" d="M18 14 H8 C8 27 13 31 21 32 M46 14 H56 C56 27 51 31 43 32"/><path {C} d="M17 7 H47 C47 27 43 36 35 39 V47 H45 V57 H19 V47 H29 V39 C21 36 17 27 17 7 Z"/>',
 "treino": f'<g transform="rotate(-38 32 32)"><rect {C} x="16" y="28" width="32" height="8"/><rect {C} x="9" y="16" width="10" height="32" rx="3"/><rect {C} x="45" y="16" width="10" height="32" rx="3"/><rect {C} x="2" y="23" width="7" height="18" rx="3"/><rect {C} x="55" y="23" width="7" height="18" rx="3"/></g>',
 "personagens": f'<path {C} d="M8 58 C8 38 56 38 56 58 Z"/><circle {C} cx="32" cy="26" r="13"/><path {C} d="M8 21 C16 23 20 7 32 7 C44 7 48 23 56 21 C52 29 12 29 8 21 Z"/><circle {C} cx="12" cy="45" r="8"/><circle {C} cx="52" cy="45" r="8"/>',
 "trailer": f'<rect {C} x="5" y="13" width="54" height="38" rx="9"/><path fill="#4a2410" d="M26 22 L43 32 L26 42 Z"/>',
 "config": f'<polygon {C} points="{eng}"/><circle fill="#6b3419" stroke="#4a2410" stroke-width="3" cx="32" cy="32" r="9"/>',
}
for n, s in IC.items():
    open(O + f"ic_{n}.svg", "w").write(f'<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 64 64">{s}</svg>\n')
