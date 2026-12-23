"""SANKA tocando (forma de poder): o personagem do desenho "boas vibrações" em pé, com o violão na frente e a cabeça da arte
normal (rosto da selfie do Sanka com o gorro rasta, head_full.png feito por tools/sanka_costas.py). Fundo do violão completado,
pernas de jeans desgastado (tools/sanka_jeans.py) e as botas do desenho. Saída: sanka_desenho.png (vira assets/sprites/sanka_toca.png)."""
import cv2, numpy as np
from sanka_jeans import desgasta
src=cv2.imread('/mnt/user-data/uploads/f1c363c1-image.jpg')
H0,W0=src.shape[:2]
# 1) recorte da figura (fundo claro) com grabCut, sem as letras
mask=np.full((H0,W0),cv2.GC_BGD,np.uint8)
poly=np.array([(20,180),(45,140),(100,120),(100,60),(130,25),(190,25),(215,70),(225,120),(240,140),(330,145),(395,145),(395,185),(250,195),(255,215),(350,200),(375,250),(375,315),(130,310),(110,265),(55,250),(50,205)],np.int32)
cv2.fillPoly(mask,[poly],cv2.GC_PR_FGD)
for core in [[(120,40),(195,40),(200,130),(130,130)],[(70,160),(240,160),(240,200),(70,200)],[(140,210),(330,210),(330,290),(140,290)]]:
    cv2.fillPoly(mask,[np.array(core,np.int32)],cv2.GC_FGD)
b1,b2=np.zeros((1,65)),np.zeros((1,65))
cv2.grabCut(src,mask,None,b1,b2,8,cv2.GC_INIT_WITH_MASK)
fg=np.where((mask==1)|(mask==3),255,0).astype(np.uint8)
fg=cv2.morphologyEx(fg,cv2.MORPH_OPEN,np.ones((3,3),np.uint8))
n,l,s,_=cv2.connectedComponentsWithStats(fg); fg=np.where(l==1+np.argmax(s[1:,4]),255,0).astype(np.uint8)
fg[:112,215:]=0
sg=src.astype(np.int32); fg[(sg.max(2)<70)&(np.arange(H0)[:,None]<130)&(np.arange(W0)[None,:]>215)]=0
fg=cv2.erode(fg,np.ones((2,2),np.uint8))
cv2.imwrite('d_fg.png',fg)
S=4  # trabalha em 4x
big=cv2.resize(src,(W0*S,H0*S),interpolation=cv2.INTER_CUBIC)
bl=cv2.GaussianBlur(big,(0,0),2.0); big=cv2.addWeighted(big,1.6,bl,-0.6,0)
fgb=cv2.resize(fg,(W0*S,H0*S),interpolation=cv2.INTER_LINEAR)
# parte de cima: tudo acima de y=205, mais o violão à esquerda das pernas
yy,xx=np.mgrid[0:H0*S,0:W0*S]/S
sb=big.astype(np.int32)
orange=(sb[...,2]>140)&(sb[...,1]>80)&(sb[...,1]<185)&(sb[...,0]<135)&(sb[...,2]-sb[...,0]>70)
up=(yy<206)|((xx<132)&(yy<268))|(orange&(yy<268)&(xx<250))
upa=np.where(up,fgb,0).astype(np.uint8)
bg_=big.astype(np.int32)
blue=(bg_[...,0]-bg_[...,2]>30)&(yy>185)
whit=(bg_.min(2)>185)&(np.abs(bg_.max(2)-bg_.min(2))<25)&(yy<60)
upa[blue|whit]=0
upa=cv2.GaussianBlur(upa,(9,9),0)
# bota (direita do desenho), sem a barra da calça
bx0,by0,bx1,by1=270,250,380,318
boot=big[by0*S:by1*S,bx0*S:bx1*S].copy()
bb=boot.astype(np.int32); lum=bb.sum(2)/3
ba=((lum<180)&~(bb[...,0]-bb[...,2]>35)).astype(np.uint8)*255
ba=cv2.morphologyEx(ba,cv2.MORPH_OPEN,np.ones((7,7),np.uint8))
n,l,st,_=cv2.connectedComponentsWithStats(ba); ba=np.where(l==1+np.argmax(st[1:,4]),255,0).astype(np.uint8)
cnts,_=cv2.findContours(ba,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE); ba=np.zeros_like(ba); cv2.drawContours(ba,cnts,-1,255,-1)
boot=cv2.rotate(boot,cv2.ROTATE_90_CLOCKWISE); ba=cv2.rotate(ba,cv2.ROTATE_90_CLOCKWISE)
ys_,xs_=np.where(ba>0); boot=boot[ys_.min():ys_.max()+1,xs_.min():xs_.max()+1]; ba=ba[ys_.min():ys_.max()+1,xs_.min():xs_.max()+1]
k=0.72; boot=cv2.resize(boot,None,fx=k,fy=k,interpolation=cv2.INTER_AREA); ba=cv2.resize(ba,(boot.shape[1],boot.shape[0]))
ba=cv2.GaussianBlur(ba,(5,5),0)
# ---------- tela nova (em pé) ----------
CH,CW=520*S,430*S
can=np.zeros((CH,CW,4),np.uint8)
def over(dst,img,a,x,y):
    h,w=img.shape[:2]; x0,y0=max(x,0),max(y,0); x1,y1=min(x+w,dst.shape[1]),min(y+h,dst.shape[0])
    if x1<=x0 or y1<=y0: return
    im=img[y0-y:y1-y,x0-x:x1-x].astype(np.float32); al=(a[y0-y:y1-y,x0-x:x1-x].astype(np.float32)/255)[...,None]
    d=dst[y0:y1,x0:x1]; d[...,:3]=(im*al+d[...,:3]*(1-al)).astype(np.uint8); d[...,3]=np.maximum(d[...,3],(al[...,0]*255).astype(np.uint8))
# pernas em pé (calça jeans larga do desenho)
JEANS=np.array([185,135,80],np.float32)  # BGR azul claro do desenho
def leg(pts,shade):
    m=np.zeros((CH,CW),np.uint8); cv2.fillPoly(m,[(np.array(pts)*S).astype(np.int32)],255)
    ys,xs=np.where(m>0); 
    x0,x1=xs.min(),xs.max()
    gx=np.arange(CW)[None,:].repeat(CH,0).astype(np.float32)
    t=(gx - x0)/max(1,(x1-x0))   # 0..1 na largura
    lum=0.78+0.32*np.sin(np.clip(t,0,1)*np.pi)-0.10*shade
    img=np.clip(JEANS[None,None,:]*lum[...,None],0,255).astype(np.uint8)
    # dobras
    for k,(fx,fy) in enumerate([(0.4,0.15),(0.6,0.35),(0.45,0.55),(0.55,0.72),(0.5,0.88)]):
        y=int(ys.min()+(ys.max()-ys.min())*fy); x=int(x0+(x1-x0)*fx)
        cv2.ellipse(img,(x,y),(int((x1-x0)*0.32),int(6*S)),0,200,340,(150,105,60),int(1.2*S))
    can_rgb=can[...,:3]
    over(can,img,m,0,0)
    cnt,_=cv2.findContours(m,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE)
    cv2.drawContours(can,cnt,-1,(70,40,25,255),int(1.6*S))
CX=172
leg([(CX-60,222),(CX+2,222),(CX-2,330),(CX-4,440),(CX-58,440),(CX-60,330)],0.6)   # perna de trás
leg([(CX-2,222),(CX+62,222),(CX+62,330),(CX+60,440),(CX+4,440),(CX+2,330)],0.0)   # perna da frente
# botas
bw,bh=boot.shape[1],boot.shape[0]
bw=boot.shape[1]/S
over(can,boot,ba,int((CX-30-bw/2)*S),int(425*S))
over(can,boot,ba,int((CX+30-bw/2)*S),int(428*S))
# corpo do violão inteiro (a parte de baixo ficava escondida pelas pernas cruzadas)
gm=np.zeros((CH,CW),np.uint8)
cv2.ellipse(gm,(int(150*S),int(212*S)),(int(92*S),int(54*S)),-8,0,360,255,-1)
gx=np.arange(CW)[None,:].repeat(CH,0).astype(np.float32); gy=np.arange(CH)[:,None].repeat(CW,1).astype(np.float32)
r=np.sqrt(((gx-150*S)/(92*S))**2+((gy-212*S)/(54*S))**2)
sh=np.clip(1-r,0,1)**0.6
Hb,Wb=big.shape[:2]
gmb=gm[:Hb,:Wb]
hole=((gmb>0)&(upa<200)).astype(np.uint8)*255
gyb=np.arange(Hb,dtype=np.float32)[:,None]; gxb=np.arange(Wb,dtype=np.float32)[None,:]
r=np.sqrt(((gxb-150*S)/(92*S))**2+((gyb-212*S)/(54*S))**2)
k=np.clip(1-r,0,1)[...,None]**0.5
inp=(np.array([66,114,184],np.float32)*(1-k)+np.array([92,152,218],np.float32)*k)
# veio da madeira (listras suaves)
inp=inp*(1+0.03*np.sin(gyb[...,None]/(3*S)+gxb[...,None]/(40*S)))
inp=np.clip(inp*0.93,0,255).astype(np.uint8)
# sombra na borda do violão
dist=cv2.distanceTransform((gmb>0).astype(np.uint8),cv2.DIST_L2,5)
shade=np.clip(dist/(10*S),0,1)*0.2+0.8
inp=np.clip(inp*shade[...,None],0,255).astype(np.uint8)
gimg=np.zeros((CH,CW,3),np.uint8); gimg[:Hb,:Wb]=inp
over(can,gimg,gm,0,0)
cnt,_=cv2.findContours(gm,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE); cv2.drawContours(can,cnt,-1,(30,45,90,255),int(1.5*S))
# parte de cima por cima das pernas
over(can,big,upa,0,0)
OYMIN_KEEP=np.where(can[...,3]>10)[0].min()   # o topo continua o mesmo do desenho (o esqueleto não muda)
# rosto da selfie do Sanka com o gorro rasta por cima da cabeça do desenho (mesma cabeça da arte normal)
oldh=np.zeros(can.shape[:2],np.uint8)
cv2.fillPoly(oldh,[(np.array([(92,74),(96,10),(198,8),(226,56),(232,108),(214,128),(160,126),(132,118),(104,100)],np.float32)*S).astype(np.int32)],255)
can[oldh>0]=0
hf=cv2.imread('head_full.png',cv2.IMREAD_UNCHANGED)
kk=(112*S)/hf.shape[1]; hf=cv2.resize(hf,None,fx=kk,fy=kk,interpolation=cv2.INTER_AREA)
over(can,np.ascontiguousarray(hf[...,:3]),np.ascontiguousarray(hf[...,3]),int(178*S-hf.shape[1]/2),int(OYMIN_KEEP))
# contorno
a=can[...,3]; ys,xs=np.where(a>10)
OX,OY=xs.min(),ys.min(); can=can[ys.min():ys.max()+1, xs.min():xs.max()+1]
out=cv2.resize(can,(int(can.shape[1]*720/can.shape[0]),720),interpolation=cv2.INTER_AREA)
out[...,3]=np.where(out[...,3]>40,out[...,3],0)
# jeans de verdade, todo desgastado (nas pernas desenhadas em pé)
sc_=720/can.shape[0]
def P_(x,y): return ((x*S-OX)*sc_, (y*S-OY)*sc_)
legsdef=[[(CX-60,222),(CX+2,222),(CX-4,440),(CX-58,440)],[(CX-2,222),(CX+62,222),(CX+60,440),(CX+4,440)]]
lm=np.zeros(out.shape[:2],np.uint8); pernas=[]
for L in legsdef:
    pts=np.array([P_(*p) for p in L],np.float32); cv2.fillPoly(lm,[pts.astype(np.int32)],255)
    pernas.append(([pts[0][0],pts[3][0]],[pts[1][0],pts[2][0]],pts[0][1],pts[2][1],pts[0][1]+(pts[2][1]-pts[0][1])*0.5))
rgb_=np.ascontiguousarray(out[...,:3]); vis_=(lm>0)&(out[...,3]>0)
# só onde a calça aparece (o violão e as mãos ficam por cima)
cov=gm.copy(); cov[:upa.shape[0],:upa.shape[1]]=np.maximum(cov[:upa.shape[0],:upa.shape[1]],upa)
cov=cov[OY:OY+can.shape[0],OX:OX+can.shape[1]]; cov=cv2.resize(cov,(out.shape[1],out.shape[0]),interpolation=cv2.INTER_AREA)
vis_&=cov<60

desgasta(rgb_,vis_,pernas); out[...,:3]=rgb_

cv2.imwrite('sanka_desenho.png',out); print(out.shape)
v=np.full(out.shape[:2]+(3,),(220,205,190),np.uint8); al=out[...,3:4]/255; v=(out[...,:3]*al+v*(1-al)).astype(np.uint8); cv2.imwrite('/tmp/sd.jpg',v)

import json
sc=720/can.shape[0]
json.dump({"OX":int(OX),"OY":int(OY),"S":S,"sc":sc,"W":out.shape[1],"H":720},open('dxf.json','w'))
