import cv2, numpy as np
im=cv2.imread('/mnt/user-data/uploads/1bb1f617-image.jpg')
m0=cv2.imread('head_mask.png',0); X0,Y0=150,650
full=np.zeros(im.shape[:2],np.uint8); full[Y0:Y0+m0.shape[0],X0:X0+m0.shape[1]]=m0
full[:, :425]=0
x0,y0,S=230,720,1060
crop=im[y0:y0+S,x0:x0+S].copy(); m=full[y0:y0+S,x0:x0+S].copy()
# abaixo da gola: camiseta da foto entra no retrato
cy=1780-y0; shirt=np.zeros_like(m); shirt[cy:, 120:960]=255
m=np.maximum(m,shirt); m=cv2.GaussianBlur(m,(9,9),0)
lab=cv2.cvtColor(crop,cv2.COLOR_BGR2LAB); L,a,b=cv2.split(lab)
L=cv2.createCLAHE(2.0,(8,8)).apply(L); L=np.clip((L.astype(np.float32)-75)*1.5,0,255).astype(np.uint8)
crop=cv2.cvtColor(cv2.merge([L,a,b]),cv2.COLOR_LAB2BGR)
hsv=cv2.cvtColor(crop,cv2.COLOR_BGR2HSV).astype(np.float32); hsv[...,1]=np.clip(hsv[...,1]*1.6,0,255)
crop=cv2.cvtColor(hsv.astype(np.uint8),cv2.COLOR_HSV2BGR)
# fundo: faixas verde, amarelo e vermelho em diagonal (boas vibrações)
yy,xx=np.mgrid[0:S,0:S]; t=((xx+yy)/(2*S)*3).astype(int)
bg=np.zeros_like(crop); cols=[(40,150,40),(30,200,235),(40,40,200)]
for i,c in enumerate(cols): bg[t==i]=c
bg[t>=3]=cols[2]
bg=(bg*0.75+255*0.25).astype(np.uint8)
a_=(m.astype(np.float32)/255)[...,None]
out=(crop*a_+bg*(1-a_)).astype(np.uint8)
ed=cv2.Canny(m,50,150); ed=cv2.dilate(ed,np.ones((5,5),np.uint8)); out[ed>0]=(15,12,12)
out=cv2.resize(out,(256,256),interpolation=cv2.INTER_AREA)
out=cv2.cvtColor(out,cv2.COLOR_BGR2BGRA)
cv2.imwrite('/home/user/repo/fudjango-fight/assets/img/portrait_sanka.png',out)
cv2.imwrite('/tmp/ps.jpg',cv2.resize(out[...,:3],(256,256)))
