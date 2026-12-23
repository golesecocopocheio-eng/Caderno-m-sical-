"""Turbante do SANKA: recortado da foto dele (vinho com listras verdes), com cara de pintura, posto na arte 1."""
import cv2, numpy as np, sys
a1=cv2.imread(sys.argv[1]); ph=cv2.imread(sys.argv[2]); out_path=sys.argv[3]
W_T=float(sys.argv[4]); CX=float(sys.argv[5]); BY=float(sys.argv[6]); ANG=float(sys.argv[7]) if len(sys.argv)>7 else 0
pts=np.array([(128,22),(200,30),(245,80),(258,140),(252,182),(232,192),(190,184),(130,180),(84,186),(60,210),(52,248),(30,242),(20,170),(28,100),(68,44)],np.float32)+np.array([330,270])
x0,y0=pts.min(0).astype(int)-4; x1,y1=pts.max(0).astype(int)+4
c=ph[y0:y1,x0:x1].copy()
m=np.zeros(c.shape[:2],np.uint8); cv2.fillPoly(m,[(pts-[x0,y0]).astype(np.int32)],255)
hs=cv2.cvtColor(c,cv2.COLOR_BGR2HSV).astype(np.int32)
pele=(hs[...,0]>=6)&(hs[...,0]<=22)&(hs[...,1]>70)&(hs[...,2]>90)
yy_=np.arange(c.shape[0])[:,None]; pele&=(yy_>c.shape[0]*0.6)      # só a testa, embaixo
m[pele]=0; m=cv2.morphologyEx(m,cv2.MORPH_OPEN,np.ones((5,5),np.uint8))
n_,l_,st_,_=cv2.connectedComponentsWithStats(m); m=np.where(l_==1+np.argmax(st_[1:,4]),255,0).astype(np.uint8)
# cara de pintura: suaviza mantendo bordas, mais cor e contraste
c=cv2.resize(c,None,fx=2,fy=2,interpolation=cv2.INTER_CUBIC); m=cv2.resize(m,(c.shape[1],c.shape[0]))
for _ in range(2): c=cv2.bilateralFilter(c,9,40,7)
hsv=cv2.cvtColor(c,cv2.COLOR_BGR2HSV).astype(np.float32); hsv[...,1]=np.clip(hsv[...,1]*1.25,0,255); hsv[...,2]=np.clip(hsv[...,2]*1.12+8,0,255)
c=cv2.cvtColor(hsv.astype(np.uint8),cv2.COLOR_HSV2BGR)
# sombra nas bordas (volume) e contorno escuro como na arte
d=cv2.distanceTransform((m>128).astype(np.uint8),cv2.DIST_L2,5); sh=np.clip(d/18.0,0,1)*0.3+0.7
c=np.clip(c*sh[...,None],0,255).astype(np.uint8)
cs,_=cv2.findContours((m>128).astype(np.uint8),cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE); cv2.drawContours(c,cs,-1,(22,18,28),4)
m=cv2.GaussianBlur(m,(3,3),0)
g=np.dstack([c,m])
if ANG:
    hh,ww=g.shape[:2]; R=cv2.getRotationMatrix2D((ww/2,hh/2),ANG,1.0)
    cc,ss=abs(R[0,0]),abs(R[0,1]); nw,nh=int(hh*ss+ww*cc),int(hh*cc+ww*ss); R[0,2]+=nw/2-ww/2; R[1,2]+=nh/2-hh/2
    g=cv2.warpAffine(g,R,(nw,nh),flags=cv2.INTER_CUBIC,borderValue=(0,0,0,0))
ys,xs=np.where(g[...,3]>20); g=g[ys.min():ys.max()+1,xs.min():xs.max()+1]
k=W_T/g.shape[1]; g=cv2.resize(g,None,fx=k,fy=k,interpolation=cv2.INTER_AREA)
X=int(CX-g.shape[1]/2); Y=int(BY-g.shape[0])
al=g[...,3:4]/255.0; reg=a1[Y:Y+g.shape[0],X:X+g.shape[1]]
a1[Y:Y+g.shape[0],X:X+g.shape[1]]=(g[...,:3]*al+reg*(1-al)).astype(np.uint8)
cv2.imwrite(out_path,a1); print(g.shape,(X,Y))
