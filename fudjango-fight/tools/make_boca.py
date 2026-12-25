"""FUDJANGO: boca que acompanha a voz (Porco Aranha).

    python3 tools/make_boca.py

Usa só a arte aprovada: recorta a mandíbula da peça do corpo (assets/rigs/roqueiro_Lbody.png)
e a sobe em 7 posições (0 = fechada, 6 = a arte original, sem mudar nada). O desenho original e a
peça do corpo não são alterados. Gera:
  assets/rigs/roqueiro_boca.png   as 7 posições, uma embaixo da outra
  assets/rigs/roqueiro_boca.json  onde fica a boca no desenho e a abertura de cada fala, 30 por segundo
Rode de novo se a arte, o recorte ou alguma voz dele mudar (precisa do ffmpeg).
"""
import glob, json, os, subprocess
import cv2
import numpy as np

R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets")
ID = "roqueiro"
W0, H0 = cv2.imread(f"{R}/sprites/{ID}.png", -1).shape[1::-1]
_l = [x for x in json.load(open(f"{R}/rigs/{ID}.json"))["layers"] if x["name"] == "body"][0]
_t = cv2.imread(f"{R}/rigs/{_l['tex']}", -1)
corpo = np.zeros((H0, W0, 4), np.uint8)          # a peça do corpo no lugar dela, no tamanho da arte
_x, _y = round(_l["crop"][0] * W0), round(_l["crop"][1] * H0)
corpo[_y:_y + _t.shape[0], _x:_x + _t.shape[1]] = _t
X0, Y0, X1, Y1 = 225, 15, 485, 290               # parte ampliada para trabalhar
K = 6
CX = (296, 126, 408, 266)                         # retângulo que troca (x0, y0, x1, y1)
MARGEM = 8                                        # borda repetida para as posições não se misturarem
ANG = [23, 19.5, 16, 12, 8, 4, 0]                 # quanto a mandíbula sobe em cada posição


def pm(im): f=im.astype(np.float32); f[...,:3]*=f[...,3:]/255; return f
crop=cv2.resize(pm(corpo[Y0:Y1,X0:X1]),None,fx=K,fy=K,interpolation=cv2.INTER_CUBIC).clip(0,255)
crop[...,:3]=np.minimum(crop[...,:3],crop[...,3:])
H,W=crop.shape[:2]
P=lambda pts:np.array([((x-X0)*K,(y-Y0)*K) for x,y in pts],np.float32)
def smooth(pts,n=8,closed=True):
    p=P(pts); m=len(p); o=[]
    for i in range(m if closed else m-1):
        g=(lambda j:p[j%m]) if closed else (lambda j:p[min(max(j,0),m-1)])
        a,b,c,d=g(i-1),g(i),g(i+1),g(i+2)
        for t in np.linspace(0,1,n,endpoint=False): o.append(.5*((2*b)+(-a+c)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t**3))
    if not closed:o.append(p[-1])
    return np.array(o,np.float32)
def mask(poly,s=2.0):
    m=np.zeros((H,W),np.uint8); cv2.fillPoly(m,[np.round(poly*16).astype(np.int32)],255,cv2.LINE_AA,4)
    return cv2.GaussianBlur(m,(0,0),s).astype(np.float32)/255
def over(dst,layer): return layer+dst*(1-layer[...,3:]/255)
def solid(m,c): l=np.zeros((H,W,4),np.float32); l[...,:3]=np.array(c[::-1])*m[...,None]; l[...,3]=255*m; return l
def stroke(dst,pts,w,c=(8,6,6),closed=False):
    m=np.zeros((H,W),np.uint8); cv2.polylines(m,[np.round(smooth(pts,closed=closed)*16).astype(np.int32)],closed,255,int(w*K),cv2.LINE_AA,4)
    return over(dst,solid(m.astype(np.float32)/255,c))
JAW=[(300,181),(306,175),(323,173),(328,181),(332,174),(341,167),(352,165),(366,163),(377,165),(386,172),(387,184),(385,196),(381,206),(384,214),(383,224),(377,233),(364,241),(345,244),(330,240),(318,236),(303,233),(296,220),(303,214),(298,204),(299,195),(307,190)]
jawm=mask(smooth(JAW)); jaw=crop*jawm[...,None]
# tudo o que é da cabeça de cima (focinho, dentes de cima) e a bochecha
UP=P([(225,15),(485,15),(485,290),(392,290),(389,250),(385,226),(384,214),(381,206),(385,197),(387,184),(388,166),(385,150),(379,146.5),(364,152),(361,155),(343,158.5),(312,158.5),(300,157),(285,150),(275,140),(225,120)])
upm=mask(UP,1.2)
MIC=mask(P([(225,120),(268,146),(288,150),(293,165),(293,195),(288,220),(225,290)]),1)
BOT=mask(P([(225,290),(225,240),(296,240),(312,235),(330,243),(350,247),(372,243),(384,232),(395,240),(395,290)]),9)
keep=np.maximum(np.maximum(upm,MIC),BOT); fixo=crop*keep[...,None]
HX,HY=(393-X0)*K,(168-Y0)*K
def rosto(ang):
    if ang<=0: out=crop.copy()
    else:
        out=np.zeros((H,W,4),np.float32); q=ang/25.
        M=cv2.getRotationMatrix2D((HX,HY),-ang*.62,1.0); M[1,2]-=ang*.95*K; M[0,2]+=ang*.1*K
        # pescoço por trás do queixo
        nk=[(335,150),(395,150),(400,262),(330,262),(319,243),(322-2*q,228),(327,205)]
        T=np.float32([[1,0,-44*K],[0,1,-4*K]]); tex=cv2.warpAffine(crop,T,(W,H))
        base=solid(np.ones((H,W),np.float32),(222,128,52)); T2=np.float32([[1,0,-22*K],[0,1,0]]); tex2=cv2.warpAffine(crop,T2,(W,H))
        g=mask(P([(325,196),(392,196),(396,246),(325,246)]),10)*mask(P([(352,200),(400,200),(400,250),(352,250)]),14)
        tx=base*(1-g[...,None])+over(base,tex2)*g[...,None]
        # sombra do queixo, que acompanha a mandíbula
        sh=cv2.warpAffine(np.maximum(jaw[...,3],0),np.float32([[1,0,2*K],[0,1,11*K]])@np.vstack([M,[0,0,1]]),(W,H)); sh=cv2.GaussianBlur(sh,(0,0),3.2*K)/255.
        tx[...,:3]*=(1-.62*np.clip(sh*1.25,0,1))[...,None]
        out=over(out,tx*mask(P(nk),1)[...,None]); out=stroke(out,[(329,200),(323,222),(319,243)],3.6)
        jr=cv2.warpAffine(jaw,M,(W,H),flags=cv2.INTER_LINEAR)
        r=lambda x,y:tuple((M@np.array([(x-X0)*K,(y-Y0)*K,1]))/K+np.array([X0,Y0]))
        inn=[(300,154),(340,154),(384,146),(389,170),r(386,190),r(345,190),r(306,182)]
        out=over(out,solid(mask(P(inn),1.5),(8,4,4)))
        out=over(out,jr); out=over(out,fixo)
    return out


def reto(p):
    """de cor já multiplicada pelo alfa para cor normal"""
    a = p[..., 3:]; o = p.copy(); o[..., :3] = np.where(a > 0.5, p[..., :3] * 255 / np.maximum(a, 0.5), 0)
    return o.clip(0, 255).round().astype(np.uint8)


def quadros():
    x0, y0, x1, y1 = CX; orig = corpo[y0:y1, x0:x1]; cel = []
    h, w = orig.shape[:2]
    # na beirada do retângulo volta a ser a peça original, para não aparecer emenda
    yy, xx = np.mgrid[0:h, 0:w]; d = np.minimum(np.minimum(xx, w - 1 - xx), np.minimum(yy, h - 1 - yy))
    f = np.clip((d - 1) / 5.0, 0, 1)[..., None]
    for ang in ANG:
        if ang == 0: q = orig.copy()
        else:
            g = cv2.resize(rosto(ang), (X1 - X0, Y1 - Y0), interpolation=cv2.INTER_AREA)[y0 - Y0:y1 - Y0, x0 - X0:x1 - X0]
            q = reto(g * f + pm(orig) * (1 - f))
        cel.append(cv2.copyMakeBorder(q, MARGEM, MARGEM, MARGEM, MARGEM, cv2.BORDER_REPLICATE))
    cv2.imwrite(f"{R}/rigs/{ID}_boca.png", np.vstack(cel))


def falas():
    o = {}
    for p in sorted(glob.glob(f"{R}/audio/voz/{ID}_*.ogg")):
        sr = 44100
        a = np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", p, "-f", "f32le", "-ac", "1", "-ar", str(sr), "-"], capture_output=True, check=True).stdout, np.float32)
        n = int(np.ceil(len(a) / sr * 30))
        r = np.array([np.sqrt((a[max(0, int((i / 30 - .012) * sr)):int((i / 30 + .035) * sr)] ** 2).mean()) for i in range(n)])
        r = np.clip(r / np.percentile(r[r > r.max() * .03], 88), 0, 1) ** .8
        ab = 0.0; s = ""
        for v in r:
            ab += (v - ab) * (.85 if v > ab else .5); s += str(int(round(ab * 6)))
        o[os.path.basename(p)[len(ID) + 1:-4]] = s
    return o


if __name__ == "__main__":
    quadros()
    x0, y0, x1, y1 = CX; ch = (y1 - y0) + 2 * MARGEM; cw = (x1 - x0) + 2 * MARGEM
    json.dump({"caixa": [round(x0 / W0, 6), round(y0 / H0, 6), round((x1 - x0) / W0, 6), round((y1 - y0) / H0, 6)],
               "n": len(ANG), "margem": [round(MARGEM / cw, 6), round(MARGEM / ch, 6)], "fps": 30, "falas": falas()},
              open(f"{R}/rigs/{ID}_boca.json", "w"), indent=1)
    print("ok", len(ANG), "posições")
