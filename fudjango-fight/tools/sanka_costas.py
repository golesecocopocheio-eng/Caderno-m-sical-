"""SANKA BRUNELLI, arte normal (dez/2026): cabeça do desenho "boas vibrações" (assets do Sanka) sobre uma cópia do
corpo do Kelvin (o Kelvin não muda) com camisa verde, calça jeans inteira, botas, alça e o violão pendurado nas costas.
Roda na pasta de trabalho com d_fg.png (recorte do desenho, tools/sanka_desenho.py) e kelvin.png."""
import cv2, numpy as np
from PIL import Image
# ---------- cabeça (do desenho "boas vibrações") ----------
src=cv2.imread('/mnt/user-data/uploads/f1c363c1-image.jpg'); fgd=cv2.imread('d_fg.png',0)
S4=4
big=cv2.resize(src,None,fx=S4,fy=S4,interpolation=cv2.INTER_CUBIC); bl=cv2.GaussianBlur(big,(0,0),2); big=cv2.addWeighted(big,1.6,bl,-0.6,0)
fgb=cv2.resize(fgd,(big.shape[1],big.shape[0]))
hm=np.zeros_like(fgb); 
hp=np.array([(122,60),(128,25),(195,22),(222,60),(226,110),(222,140),(214,152),(188,158),(160,152),(140,138),(128,115)],np.float32)*S4
cv2.fillPoly(hm,[hp.astype(np.int32)],255); hm=np.minimum(hm,fgb)
bb_=big.astype(np.int32); orange_h=(bb_[...,2]>140)&(bb_[...,1]>80)&(bb_[...,1]<185)&(bb_[...,0]<135)&(bb_[...,2]-bb_[...,0]>70); hm[(bb_.min(2)>165)&((bb_.max(2)-bb_.min(2))<30)]=0
orange_h=orange_h|((bb_[...,2]>170)&(bb_[...,1]>110)&(bb_[...,2]-bb_[...,0]>50)); orange_h[:138*S4]=False; hm[orange_h]=0
wh_=(bb_.min(2)>140); wh_[:140*S4]=False; hm[wh_]=0
hm=cv2.morphologyEx(hm,cv2.MORPH_OPEN,np.ones((5,5),np.uint8))
ys,xs=np.where(hm>0); y0,y1,x0,x1=ys.min(),ys.max(),xs.min(),xs.max()
sub=big[y0:y1+1,x0:x1+1]; m=hm[y0:y1+1,x0:x1+1]
S=float(__import__('os').environ.get('HS','0.29'))
sub=cv2.resize(sub,None,fx=S,fy=S,interpolation=cv2.INTER_AREA); m=cv2.resize(m,(sub.shape[1],sub.shape[0]),interpolation=cv2.INTER_AREA)
head=np.dstack([sub,m])
skin_s=src[165:180,45:75].reshape(-1,3)
tone=np.array([78.,145.,150.],np.float32)  # pele marrom escura do desenho (L, a, b do OpenCV)
print('head',head.shape,'tone',tone)
# ---------- violão (do desenho), vai pendurado nas costas ----------
sb=big.astype(np.int32)
orange=(sb[...,2]>140)&(sb[...,1]>80)&(sb[...,1]<185)&(sb[...,0]<135)&(sb[...,2]-sb[...,0]>70)
G=np.zeros((170*S4,400*S4,4),np.uint8)   # violão deitado, braço para a direita, coords do desenho (x 0..400, y 120..240)
gm=np.zeros(G.shape[:2],np.uint8); cv2.ellipse(gm,(int(125*S4),int(92*S4)),(int(70*S4),int(58*S4)),0,0,360,255,-1); cv2.ellipse(gm,(int(200*S4),int(86*S4)),(int(48*S4),int(44*S4)),0,0,360,255,-1)
gm=cv2.morphologyEx(gm,cv2.MORPH_CLOSE,np.ones((15*S4,15*S4),np.uint8))
gy=np.arange(G.shape[0],dtype=np.float32)[:,None]; gx=np.arange(G.shape[1],dtype=np.float32)[None,:]
r=np.clip(1-cv2.distanceTransform(gm,cv2.DIST_L2,5)/(40*S4),0,1); k=np.clip(1-r,0,1)[...,None]**0.5
body=(np.array([30,60,110],np.float32)*(1-k)+np.array([50,95,160],np.float32)*k).astype(np.uint8)   # costas do violão (madeira mais escura)
G[...,:3]=body; G[...,3]=gm
cc,_=cv2.findContours(gm,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE); cv2.drawContours(G,cc,-1,(30,45,90,255),int(1.5*S4))
cv2.line(G,(int(60*S4),int(92*S4)),(int(245*S4),int(86*S4)),(25,50,95,255),int(1.2*S4))   # emenda do fundo
# braço do violão: faixa escura do corpo até a cabeça (a cabeça/tarraxas vêm do desenho)
pts=np.array([(238,78),(330,30),(334,44),(242,94)],np.float32)*S4
cv2.fillPoly(G,[pts.astype(np.int32)],(35,45,60,255))
for t in np.linspace(0.1,0.95,9):
    p=(np.array([240,86])+t*np.array([92,-49]))*S4; cv2.line(G,(int(p[0]),int(p[1]-7*S4)),(int(p[0]),int(p[1]+7*S4)),(170,170,170,255),max(1,S4//2))
hx0,hy0,hx1,hy1=325,138,399,170
hs=big[hy0*S4:hy1*S4,hx0*S4:hx1*S4]; hsm=fgb[hy0*S4:hy1*S4,hx0*S4:hx1*S4]
reg=G[(hy0-120)*S4:(hy1-120)*S4,hx0*S4:hx1*S4]
a_=(hsm/255.0)[...,None]; reg[...,:3]=(hs*a_+reg[...,:3]*(1-a_)).astype(np.uint8); reg[...,3]=np.maximum(reg[...,3],hsm)
ys,xs=np.where(G[...,3]>0); GOX,GOY=xs.min(),ys.min(); G=G[ys.min():ys.max()+1,xs.min():xs.max()+1]; cv2.imwrite('/tmp/G.png',G)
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
al[(yf<0.128)]=0; al[(yf<0.15)&(np.abs(xx-W*0.5)<W*0.09)]=0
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
# calça jeans inteira: cada perna vai da bermuda até o tornozelo sem barra no meio
def outer(y,side):
    row=np.where(al[y]>0)[0]
    if len(row)==0: return None
    mid=W//2
    if side<0: r=row[row<mid]; return (r.min(), r.max()) if len(r) else None
    r=row[row>=mid]; return (r.min(), r.max()) if len(r) else None
ytop=int(0.497*H); ybot=int(0.875*H)
L1=outer(ybot-4,-1); R1=outer(ybot-4,1); LH=(int(0.275*W),0); RH=(0,int(0.755*W))
crotch=int(0.635*H)
poly=[(LH[0]+2,ytop),(RH[1]-2,ytop),(RH[1]-4,int(0.60*H)),(R1[1]+6,ybot),(R1[0]-4,ybot),(W//2+3,crotch),(W//2-3,crotch),(L1[1]+4,ybot),(L1[0]-6,ybot),(LH[0]+4,int(0.60*H))]
pm=np.zeros((H,W),np.uint8); cv2.fillPoly(pm,[np.array(poly,np.int32)],255)
pmb=(pm>0)&~(skin&(yf<0.64))
hand=cv2.dilate((skin&(yf<0.64)).astype(np.uint8),np.ones((3,3),np.uint8))>0
al[(yf>=0.497)&(yf<0.88)&~(pm>0)&~hand]=0
rim=hand&~(skin&(yf<0.64))&(yf>=0.497)&~(pm>0); rgb[rim]=(20,15,15)
n_,l_,st_,_=cv2.connectedComponentsWithStats(((al>0)&(yf>=0.497)).astype(np.uint8))
for i_ in range(1,n_):
    if st_[i_,4]<60: al[l_==i_]=0
gxw=np.arange(W,dtype=np.float32)[None,:].repeat(H,0); gyw=np.arange(H,dtype=np.float32)[:,None].repeat(W,1)
# sombra: cada perna tem o meio claro e as bordas escuras; acima do gancho o quadril inteiro
lx0=np.interp(gyw,[ytop,ybot],[LH[0],L1[0]-6]); lx1=np.interp(gyw,[ytop,crotch,ybot],[W/2,W/2,L1[1]+4])
rx0=np.interp(gyw,[ytop,crotch,ybot],[W/2,W/2,R1[0]-4]); rx1=np.interp(gyw,[ytop,ybot],[RH[1],R1[1]+6])
tl=(gxw-lx0)/np.maximum(1,lx1-lx0); tr=(gxw-rx0)/np.maximum(1,rx1-rx0)
t=np.where(gxw<W/2,tl,tr); lum=0.62+0.42*np.sin(np.clip(t,0,1)*np.pi)
noise=cv2.GaussianBlur(np.random.RandomState(3).rand(H,W).astype(np.float32),(0,0),3)*0.18
lum=lum+noise-0.09
col=np.array([165,110,62],np.float32)[None,None,:]*lum[...,None]
rgb[pmb]=np.clip(col[pmb],0,255).astype(np.uint8); al[pmb]=255
# dobras e costuras
for yy_ in np.linspace(0.70,0.85,4):
    for cx_ in ((lx0[int(yy_*H),0]+lx1[int(yy_*H),0])/2, (rx0[int(yy_*H),0]+rx1[int(yy_*H),0])/2):
        pass
for side_x0,side_x1 in ((lx0,lx1),(rx0,rx1)):
    for yy_ in (0.72,0.80,0.855):
        y_=int(yy_*H); a_=side_x0[y_,0]; b_=side_x1[y_,0]; c_=(a_+b_)/2
        cv2.ellipse(rgb,(int(c_),y_),(int((b_-a_)*0.35),4),0,200,340,(110,70,38),1)
cv2.line(rgb,(int(LH[0]+3),ytop+2),(int(RH[1]-3),ytop+2),(40,40,55),3)   # cinto
cv2.line(rgb,(W//2,ytop+4),(W//2,crotch-4),(110,70,38),1)
cc,_=cv2.findContours(pm,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE); cv2.drawContours(rgb,cc,-1,(35,22,15),2)
legs=pmb
# vinco do meio da calça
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
neck_y=int(0.15*H)            # a base da cabeça do desenho cobre o alto do pescoço
top=max(0,hh-neck_y)
CW=max(W2,hw)+260; CH=H+top
can=np.zeros((CH,CW,4),np.uint8)
def over(dst,src,x,y):
    h,w=src.shape[:2]; a=src[...,3:4].astype(np.float32)/255
    d=dst[y:y+h,x:x+w]; d[...,:3]=(src[...,:3]*a+d[...,:3]*(1-a)).astype(np.uint8); d[...,3]=np.maximum(d[...,3],src[...,3])
bx=(CW-W2)//2
hx=int(CW/2-hw*0.53)
gsz=float(__import__('os').environ.get('GS','0.377'))
g2=cv2.resize(G,None,fx=gsz,fy=gsz,interpolation=cv2.INTER_AREA)
ang=float(__import__('os').environ.get('GA','43'))
hh2,ww2=g2.shape[:2]; R=cv2.getRotationMatrix2D((ww2/2,hh2/2),ang,1.0)
cos,sin=abs(R[0,0]),abs(R[0,1]); nw,nh=int(hh2*sin+ww2*cos),int(hh2*cos+ww2*sin)
R[0,2]+=nw/2-ww2/2; R[1,2]+=nh/2-hh2/2
g3=cv2.warpAffine(g2,R,(nw,nh),flags=cv2.INTER_LINEAR,borderValue=(0,0,0,0))
cv2.imwrite('/tmp/g3.png',g3)
c0=np.array([(125*S4-GOX)*gsz,(92*S4-GOY)*gsz,1.0]); cx_,cy_=R@c0
tx,ty=bx+0.08*W2, top+0.60*H
over(can,g3,int(tx-cx_),int(ty-cy_))
GPOS=(int(tx-cx_),int(ty-cy_))
over(can,head,hx,top+neck_y-hh)
over(can,body,bx,top)
# alça do violão atravessando o peito
sp=np.array([(0.66,0.19),(0.72,0.20),(0.33,0.50),(0.27,0.49)])
spx=(bx+sp[:,0]*W2).astype(np.int32); spy=(top+sp[:,1]*H).astype(np.int32)
strap=np.zeros(can.shape[:2],np.uint8); cv2.fillPoly(strap,[np.stack([spx,spy],1)],255)
strap&=(can[...,3]>0).astype(np.uint8)*255
can[strap>0,:3]=(40,70,110); 
cnts,_=cv2.findContours(strap,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE); cv2.drawContours(can,cnts,-1,(20,30,50,255),1)
gonly=np.zeros(can.shape[:2],np.uint8); gx_,gy_=GPOS; gonly[gy_:gy_+g3.shape[0],gx_:gx_+g3.shape[1]]=g3[...,3]
oth=np.zeros((CH,CW,4),np.uint8); over(oth,head,hx,top+neck_y-hh); over(oth,body,bx,top)
vis=((gonly>128)&(oth[...,3]<128)).astype(np.uint8)*255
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

vis=vis[ys0:,xs0:xs0+can.shape[1]]
vis=cv2.resize(vis,(Wf,Hf),interpolation=cv2.INTER_NEAREST)
vis=cv2.dilate(vis,np.ones((5,5),np.uint8))
cs,_=cv2.findContours(vis,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_SIMPLE)
polys=[]
for c in cs:
    if cv2.contourArea(c)<150: continue
    ap=cv2.approxPolyDP(c,2.0,True)[:,0,:]
    polys.append([(round(x*100/Wf,1),round(y*100/Hf,1)) for x,y in ap])
json.dump(polys,open('gpolys.json','w')); print('polys',len(polys),[len(p) for p in polys])
