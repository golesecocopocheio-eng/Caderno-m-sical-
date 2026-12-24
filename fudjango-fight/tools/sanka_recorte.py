"""Recorte da arte pintada do SANKA (em pé tocando violão) para assets/sprites/sanka.png e as juntas do esqueleto."""
import cv2, numpy as np, json, sys
im=cv2.imread(sys.argv[1]); H0,W0=im.shape[:2]
bgc=np.median(np.concatenate([im[:40].reshape(-1,3),im[:, :40].reshape(-1,3),im[:, -40:].reshape(-1,3)]),0)
d=np.sqrt(((im.astype(np.float32)-bgc)**2).sum(2))
mask=np.full((H0,W0),cv2.GC_PR_BGD,np.uint8)
mask[d>45]=cv2.GC_PR_FGD; mask[d>90]=cv2.GC_FGD; mask[d<12]=cv2.GC_BGD
b1,b2=np.zeros((1,65)),np.zeros((1,65))
cv2.grabCut(im,mask,None,b1,b2,5,cv2.GC_INIT_WITH_MASK)
fg=np.where((mask==1)|(mask==3),255,0).astype(np.uint8)
# sombra no chão (cinza clarinho embaixo das botas) sai
hsv=cv2.cvtColor(im,cv2.COLOR_BGR2HSV)
shadow=(np.arange(H0)[:,None]>1030)&(hsv[...,2]>105)
fg[shadow]=0
fg=cv2.morphologyEx(fg,cv2.MORPH_OPEN,np.ones((3,3),np.uint8))
n,l,s,_=cv2.connectedComponentsWithStats(fg); fg=np.where(l==1+np.argmax(s[1:,4]),255,0).astype(np.uint8)
cs,_=cv2.findContours(fg,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE)
fill=np.zeros_like(fg); cv2.drawContours(fill,cs,-1,255,-1)
# buracos de verdade (entre braço e corpo) continuam abertos: só fecha buracos pequenos
holes=(fill>0)&(fg==0); nh,lh,sh,_=cv2.connectedComponentsWithStats(holes.astype(np.uint8))
for i in range(1,nh):
    if sh[i,4]<400: fg[lh==i]=255
a=cv2.GaussianBlur(fg,(3,3),0)
ys,xs=np.where(a>0); x0,x1,y0,y1=xs.min(),xs.max(),ys.min(),ys.max()
if len(sys.argv)>3:   # enquadramento fixo (as artes do mesmo corpo ficam alinhadas pixel a pixel)
    x0,y0,x1,y1=[int(v) for v in sys.argv[3].split(',')]
rgba=np.dstack([im,a])[y0:y1+1,x0:x1+1]
sc=720/rgba.shape[0]
out=cv2.resize(rgba,(int(rgba.shape[1]*sc),720),interpolation=cv2.INTER_AREA)
cv2.imwrite(sys.argv[2],out)
json.dump({"x0":int(x0),"y0":int(y0),"w":int(x1-x0+1),"h":int(y1-y0+1)},open('box.json','w'))
print(out.shape,(x0,y0,x1,y1))
