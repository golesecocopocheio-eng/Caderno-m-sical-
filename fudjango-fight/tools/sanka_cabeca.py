import cv2, numpy as np
im=cv2.imread('/mnt/user-data/uploads/1bb1f617-image.jpg')
poly=np.array([(700,740),(880,770),(1000,850),(1050,1000),(1060,1250),(1020,1420),(990,1520),(900,1590),(880,1640),(905,1780),
 (540,1780),(545,1640),(515,1560),(470,1450),(440,1380),(300,1370),(240,1310),(320,1130),(410,1150),(395,1000),(430,870),(540,770)],np.int32)
mask=np.full(im.shape[:2],cv2.GC_BGD,np.uint8)
cv2.fillPoly(mask,[poly],cv2.GC_PR_FGD)
core=np.array([(700,820),(950,920),(1000,1250),(880,1560),(600,1720),(850,1720),(540,1500),(470,1200),(520,920)],np.int32)
cv2.fillPoly(mask,[cv2.convexHull(core)],cv2.GC_FGD)
bg=np.zeros((1,65)),np.zeros((1,65))
x0,y0,x1,y1=150,650,1150,1850
sub=im[y0:y1,x0:x1].copy(); m=mask[y0:y1,x0:x1].copy()
cv2.grabCut(sub,m,None,bg[0],bg[1],6,cv2.GC_INIT_WITH_MASK)
fg=np.where((m==1)|(m==3),255,0).astype(np.uint8)
# keep largest component
n,l,s,_=cv2.connectedComponentsWithStats(fg); k=1+np.argmax(s[1:,4]); fg=np.where(l==k,255,0).astype(np.uint8)
fg=cv2.morphologyEx(fg,cv2.MORPH_CLOSE,np.ones((15,15),np.uint8))
# flat bottom at collar
fg=cv2.GaussianBlur(fg,(31,31),0); fg=np.where(fg>127,255,0).astype(np.uint8); fg[1780-y0:,:]=0
cv2.imwrite('head_mask.png',fg); cv2.imwrite('head_rgb.png',sub)
v=sub.copy(); v[fg==0]=(255,0,255); cv2.imwrite('/tmp/headv.jpg',cv2.resize(v,(500,600)))
