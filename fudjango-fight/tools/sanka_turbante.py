"""Coloca no Sanka (arte 1, em pé) o gorro pintado da arte 2, com as cores do turbante da foto dele (vinho com listras verdes)."""
import cv2, numpy as np, sys
a1=cv2.imread(sys.argv[1]); a2=cv2.imread(sys.argv[2])
x0,y0,x1,y1=270,55,580,320
c=a2[y0:y1,x0:x1].copy(); hsv=cv2.cvtColor(c,cv2.COLOR_BGR2HSV).astype(np.int32); h,s,v=hsv[...,0],hsv[...,1],hsv[...,2]
red=((h<8)|(h>168))&(s>110)&(v>70)
yel=(h>=17)&(h<=38)&(s>120)&(v>140)
grn=(h>38)&(h<=90)&(s>70)&(v>40)
dark=(v<70)&(s>40)
poly=np.array([(410,63),(475,78),(540,135),(562,180),(562,210),(470,240),(400,268),(345,290),(320,270),(298,235),(285,175),(305,118),(350,80)],np.int32)-np.array([x0,y0])
m=np.zeros(c.shape[:2],np.uint8); cv2.fillPoly(m,[poly],255)
bg=(v>200)&(s<40); m[bg]=0
m=cv2.morphologyEx(m,cv2.MORPH_OPEN,np.ones((5,5),np.uint8)); m=cv2.GaussianBlur(m,(3,3),0)
# novas cores: vermelho e verde viram vinho; amarelo vira verde (como o turbante da foto)
lum=(v/255.0)
out=c.astype(np.float32)
wine=np.array([45,30,140],np.float32); green=np.array([80,140,60],np.float32)
k=np.clip(lum*1.25,0.3,1.25)[...,None]
rest=~yel
out=np.where(rest[...,None]&(s[...,None]>50),wine*k,out)
out=np.where(yel[...,None],green*np.clip(lum*1.05,0.3,1.2)[...,None],out)
out=np.clip(out,0,255).astype(np.uint8)
# contorno escuro
cs,_=cv2.findContours(m,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE); cv2.drawContours(out,cs,-1,(25,20,35),2)
g=np.dstack([out,m])
ys,xs=np.where(m>0); g=g[ys.min():ys.max()+1,xs.min():xs.max()+1]
ang=float(sys.argv[4]) if len(sys.argv)>4 else -15
hh,ww=g.shape[:2]; R=cv2.getRotationMatrix2D((ww/2,hh/2),ang,1.0)
cc,ss=abs(R[0,0]),abs(R[0,1]); nw,nh=int(hh*ss+ww*cc),int(hh*cc+ww*ss); R[0,2]+=nw/2-ww/2; R[1,2]+=nh/2-hh/2
g=cv2.warpAffine(g,R,(nw,nh),flags=cv2.INTER_CUBIC,borderValue=(0,0,0,0))
ys,xs=np.where(g[...,3]>20); g=g[ys.min():ys.max()+1,xs.min():xs.max()+1]
# forma de turbante (gorro grande e macio) em cima da cabeça da arte 1; a textura do gorro estica para preencher
cx=float(sys.argv[6]) if len(sys.argv)>6 else 418; by=float(sys.argv[7]) if len(sys.argv)>7 else 216
TW=int(sys.argv[5]) if len(sys.argv)>5 else 205; TH=int(TW*0.78)
TH=int(TW*0.82)
dome=np.zeros((TH,TW),np.uint8)
cv2.ellipse(dome,(int(TW*0.47),int(TH*0.46)),(int(TW*0.49),int(TH*0.45)),-8,0,360,255,-1)    # parte fofa (cheia) do turbante
cv2.ellipse(dome,(int(TW*0.52),int(TH*0.80)),(int(TW*0.38),int(TH*0.19)),0,0,360,255,-1)     # faixa que abraça a cabeça
cv2.rectangle(dome,(int(TW*0.14),int(TH*0.62)),(int(TW*0.90),int(TH*0.92)),255,-1)
dome=cv2.GaussianBlur(dome,(9,9),0); dome=np.where(dome>128,255,0).astype(np.uint8); dome=cv2.GaussianBlur(dome,(3,3),0)
yy,xx=np.mgrid[0:TH,0:TW].astype(np.float32)
# listras verticais (vinho com listras verdes, como o turbante da foto), curvadas com a forma do gorro
u=np.clip((xx-TW*0.48)/(TW*0.5),-0.999,0.999)
curva=np.arcsin(u)/(np.pi/2)          # listras dão a volta na bola do turbante
fase=curva*TW*0.5/13.0
listra=np.mod(fase,2.0)
verde=(listra>1.35)&(listra<1.95)
fino=(listra>0.55)&(listra<0.7)
rs=np.random.RandomState(5)
tric=cv2.GaussianBlur(rs.rand(TH,TW).astype(np.float32),(0,0),0.8)
malha=0.88+0.12*np.sin(yy*2*np.pi/4.0+np.sin(xx*0.9))+0.15*(tric-0.5)
wine=np.array([48,30,135],np.float32); green=np.array([85,150,70],np.float32); gray=np.array([150,165,150],np.float32)
col=np.where(verde[...,None],green,wine); col=np.where(fino[...,None],gray*0.85,col)
shade=1.0-0.55*(((xx-TW*0.36)/(TW*0.6))**2+((yy-TH*0.28)/(TH*0.75))**2)
rgb=np.clip(col*(np.clip(shade,0.45,1.1)*malha)[...,None],0,255).astype(np.uint8)
# barra dobrada embaixo (mais escura)
barra=yy>TH*0.80; rgb[barra]=(rgb[barra]*0.75).astype(np.uint8)
cs,_=cv2.findContours((dome>128).astype(np.uint8),cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE); cv2.drawContours(rgb,cs,-1,(25,20,35),2)
g=np.dstack([rgb,dome])
X=int(cx-TW/2); Y=int(by-TH)
H1,W1=a1.shape[:2]
pad=max(0,-Y)
can=np.full((H1+pad,W1,3),a1[5,5],np.uint8); can[pad:]=a1
Y+=pad
al=(g[...,3:4]/255.0)
reg=can[Y:Y+g.shape[0],X:X+g.shape[1]]
can[Y:Y+g.shape[0],X:X+g.shape[1]]=(g[...,:3]*al+reg*(1-al)).astype(np.uint8)
cv2.imwrite(sys.argv[3],can); print('pad',pad,g.shape)
