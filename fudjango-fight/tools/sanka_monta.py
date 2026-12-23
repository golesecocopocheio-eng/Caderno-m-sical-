"""Arte do SANKA BRUNELLI (dez/2026): cabeça da foto dele (recortada por tools/sanka_cabeca.py) em cima de uma cópia
do corpo do Kelvin (o Kelvin não muda), com camisa verde, calça jeans e botas do desenho "boas vibrações".
Roda na pasta de trabalho com head_rgb.png, head_mask.png e kelvin.png; a foto não fica no repositório."""
import cv2, numpy as np
from PIL import Image
# ---------- cabeça (selfie) ----------
sub=cv2.imread('head_rgb.png'); m=cv2.imread('head_mask.png',0)
X0,Y0=150,650
m[:, :425-X0]=0   # tira a pena (fundo colorido junto)
# realça (a foto está esbranquiçada pelo sol)
lab=cv2.cvtColor(sub,cv2.COLOR_BGR2LAB); L,a,b=cv2.split(lab)
L=cv2.createCLAHE(2.0,(8,8)).apply(L)
L=np.clip((L.astype(np.float32)-75)*1.5,0,255).astype(np.uint8)
sub=cv2.cvtColor(cv2.merge([L,a,b]),cv2.COLOR_LAB2BGR)
hsv=cv2.cvtColor(sub,cv2.COLOR_BGR2HSV).astype(np.float32); hsv[...,1]=np.clip(hsv[...,1]*1.6,0,255)
sub=cv2.cvtColor(hsv.astype(np.uint8),cv2.COLOR_HSV2BGR)
ys,xs=np.where(m>0); bx0,bx1,by0,by1=xs.min(),xs.max(),ys.min(),ys.max()
sub=sub[by0:by1+1,bx0:bx1+1]; m=m[by0:by1+1,bx0:bx1+1]
S=float(__import__('os').environ.get('HS','0.17'))
sub=cv2.resize(sub,None,fx=S,fy=S,interpolation=cv2.INTER_AREA); m=cv2.resize(m,(sub.shape[1],sub.shape[0]),interpolation=cv2.INTER_AREA)
sub=cv2.bilateralFilter(sub,5,40,5)
head=np.dstack([sub,m])
# tom de pele do rosto (bochecha/queixo, abaixo dos óculos)
hh,hw=m.shape
skin_s=sub[int(hh*0.80):int(hh*0.88),int(hw*0.40):int(hw*0.60)].reshape(-1,3)
tone=cv2.cvtColor(np.median(skin_s,0).astype(np.uint8)[None,None],cv2.COLOR_BGR2LAB)[0,0].astype(np.float32)
print('head',head.shape,'tone',tone)
# ---------- corpo (cópia do Kelvin, o Kelvin não muda) ----------
k=cv2.imread('kelvin.png',cv2.IMREAD_UNCHANGED); H,W=k.shape[:2]
rgb=k[...,:3].copy(); al=k[...,3].copy()
hsv=cv2.cvtColor(rgb,cv2.COLOR_BGR2HSV); hh_,ss,vv=[c.astype(np.float32) for c in cv2.split(hsv)]
yy,xx=np.mgrid[0:H,0:W]; yf=yy/H
skin=(al>0)&(ss>45)&(vv>60)&(hh_<28)
dark=(al>0)&~skin
edge=cv2.erode((al>128).astype(np.uint8),np.ones((5,5),np.uint8))==0
COLLAR=0.172
# tira cabeça e pescoço do Kelvin
al[yf<0.125]=0
al[(yf<COLLAR+0.01)&skin]=0
al[(yf<COLLAR-0.004)&(np.abs(xx-W*0.5)<W*0.2)]=0
def paint(sel,base_bgr,v0,v1,src):
    v=src[sel]; v=np.clip(v0+(v1-v0)*v/255.0,0,1.6)
    rgb[sel]=np.clip(np.array(base_bgr,np.float32)[None,:]*v[:,None],0,255).astype(np.uint8)
LEGY=0.684
shirt=dark&(yf>=COLLAR-0.005)&(yf<0.505)
shorts=dark&(yf>=0.505)&(yf<LEGY+0.01)
legs=(al>0)&~edge&(yf>=LEGY-0.012)&(yf<0.87)
feet=(al>0)&(yf>=0.87)
paint(shirt,(50,150,95),0.5,3.2,vv)          # camisa verde
paint(shorts,(140,95,60),0.55,3.0,vv)          # jeans
vl=vv.copy(); vl[skin]=vl[skin]*0.55; vl[~skin]=np.clip(vl[~skin]*2.2+40,0,200); paint(legs,(140,95,60),0.35,0.75,vl)
# alarga a calça (jeans folgado em vez da canela musculosa)
lm=((legs|shorts&(yf>LEGY-0.02))).astype(np.uint8)
for y in range(int(LEGY*H),int(0.87*H)):
    row=np.where(lm[y]>0)[0]
    if len(row)==0: continue
    # dois grupos (perna de trás / da frente)
    gaps=np.where(np.diff(row)>6)[0]
    segs=np.split(row,gaps+1)
    for s in segs:
        t=(y/H-LEGY)/(0.87-LEGY); p=int(9-5*t); a_,b_=s[0]-p,s[-1]+p
        fill=np.zeros(W,bool); fill[max(a_,0):min(b_,W-1)+1]=True
        new=fill&~(lm[y]>0)
        rgb[y,new]=(100,66,40); al[y,new]=255
        rgb[y,[max(a_,0),min(b_,W-1)]]=(20,15,15)
# botas
fe=feet.astype(np.uint8); fe=cv2.dilate(fe,np.ones((5,5),np.uint8))>0
rgb[fe]=(30,30,34); al[fe]=255
g=fe&(yf<0.885); rgb[g]=(55,58,66)
hl=fe&(yf>0.92)&(yf<0.95); rgb[hl]=(48,50,56)
sole=fe&(yf>0.985); rgb[sole]=(25,25,25)
# pele (braços, mãos) no tom do Sanka
sk=skin&(al>0)&(yf<LEGY)&~legs
labb=cv2.cvtColor(rgb,cv2.COLOR_BGR2LAB).astype(np.float32)
Lr=labb[...,0][sk]; labb[...,0][sk]=np.clip(tone[0]+(Lr-Lr.mean())*0.9,0,255)
labb[...,1][sk]=tone[1]; labb[...,2][sk]=tone[2]
rgb=cv2.cvtColor(labb.astype(np.uint8),cv2.COLOR_LAB2BGR)
body=np.dstack([rgb,al])
# corpo mais magro (o Sanka é mais fino que o Kelvin)
SL=0.88
body=cv2.resize(body,(int(W*SL),H),interpolation=cv2.INTER_AREA); W2=body.shape[1]
# ---------- monta ----------
hh,hw=head.shape[:2]
neck_y=int(COLLAR*H)+16           # onde o pescoço da foto encontra a gola
top=max(0,hh-neck_y)
CW=max(W2,hw)+20; CH=H+top
can=np.zeros((CH,CW,4),np.uint8)
def over(dst,src,x,y):
    h,w=src.shape[:2]; a=src[...,3:4].astype(np.float32)/255
    d=dst[y:y+h,x:x+w]; d[...,:3]=(src[...,:3]*a+d[...,:3]*(1-a)).astype(np.uint8); d[...,3]=np.maximum(d[...,3],src[...,3])
bx=(CW-W2)//2
hx=int(CW/2-hw*0.53)
over(can,head,hx,top+neck_y-hh)
over(can,body,bx,top)          # corpo por cima: a gola da camiseta cobre a base do pescoço
# contorno escuro em volta (igual às outras artes)
a=can[...,3]; ed=(cv2.dilate(a,np.ones((3,3),np.uint8))>0)&(a<200)
can[ed,:3]=(15,12,12); can[ed,3]=255
ys,xs=np.where(can[...,3]>0); can=can[ys.min():,xs.min():xs.max()+1]
out=cv2.resize(can,(int(can.shape[1]*720/can.shape[0]),720),interpolation=cv2.INTER_AREA)
cv2.imwrite('sanka.png',out)
print(out.shape)
import json
ys0=ys.min(); xs0=xs.min(); sc=720/can.shape[0]
Wf,Hf=out.shape[1],out.shape[0]
def T(xf,yf_):  # fração no Kelvin -> fração no Sanka
    x=bx+xf*W*SL - xs0; y=top+yf_*H - ys0
    return round(x*sc/Wf,3), round(y*sc/Hf,3)
chin_y=(top+neck_y-hh+0.86*hh-ys0)*sc/Hf
json.dump({"bx":bx,"top":top,"xs0":int(xs0),"ys0":int(ys0),"sc":sc,"W":W,"H":H,"SL":SL,"Wf":Wf,"Hf":Hf,"chin":chin_y},open('xf.json','w'))
