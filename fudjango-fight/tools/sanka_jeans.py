"""Jeans de verdade, todo desgastado (Sanka, dez/2026): sarja, desbotado nas coxas e joelhos, rasgos com fios e barra desfiada."""
import numpy as np, cv2
def desgasta(rgb, mask, pernas, seed=7):
    """rgb BGR uint8 (in place), mask bool da calça, pernas: lista de (x0(y),x1(y),y0,y1,joelho_y) por perna."""
    H,W=mask.shape; rs=np.random.RandomState(seed)
    yy,xx=np.mgrid[0:H,0:W].astype(np.float32)
    base=rgb.astype(np.float32)
    lum=base.mean(2)/150.0
    # sarja (diagonal do jeans) e fios soltos
    twill=0.07*np.sin((xx+yy)*2*np.pi/3.2)+0.04*np.sin((xx-yy*0.3)*2*np.pi/7)
    speck=cv2.GaussianBlur(rs.rand(H,W).astype(np.float32),(0,0),0.7)-0.5
    fade=np.zeros((H,W),np.float32)
    for (fx0,fx1,y0,y1,ky) in pernas:
        x0=np.interp(yy,[y0,y1],fx0); x1=np.interp(yy,[y0,y1],fx1)
        t=np.clip((xx-x0)/np.maximum(1,x1-x0),0,1)
        mid=np.exp(-((t-0.5)/0.22)**2)
        coxa=np.exp(-((yy-(y0+(ky-y0)*0.45))/((ky-y0)*0.35+1))**2)
        joelho=np.exp(-((yy-ky)/((y1-y0)*0.07+1))**2)
        fade+=mid*(0.8*coxa+1.0*joelho)+0.12*np.exp(-((t-0.5)/0.4)**2)
        # bigodes (vincos claros) na virilha e atrás do joelho
        for k in range(4):
            wy=y0+(ky-y0)*0.12+k*5; cv2.line_aa=None
    fade=np.clip(fade,0,1)
    lighten=fade*0.7+0.30*speck+twill
    col=np.array([150,98,52],np.float32)            # índigo (BGR)
    worn=np.array([215,190,160],np.float32)          # azul desbotado
    k=np.clip(lighten,0,1)[...,None]
    out=(col*(1-k)+worn*k)*np.clip(lum,0.55,1.25)[...,None]
    out=out*(1+0.10*speck[...,None])
    rgb[mask]=np.clip(out[mask],0,255).astype(np.uint8)
    # rasgos no joelho e na coxa: fios brancos na horizontal, borda escura
    for i,(fx0,fx1,y0,y1,ky) in enumerate(pernas):
        for (fy,ww,hh) in ((ky,0.55,0.035),(y0+(ky-y0)*0.55,0.35,0.02)):
            x0=np.interp(fy,[y0,y1],fx0); x1=np.interp(fy,[y0,y1],fx1); cx=(x0+x1)/2+rs.uniform(-3,3)
            rw=int((x1-x0)*ww/2); rh=max(3,int((y1-y0)*hh))
            hole=np.zeros((H,W),np.uint8); cv2.ellipse(hole,(int(cx),int(fy)),(rw,rh),rs.uniform(-8,8),0,360,255,-1)
            hb=(hole>0)&mask
            rgb[hb]=(35,50,75)  # pele/fundo escuro por dentro do rasgo
            for yl in range(int(fy-rh),int(fy+rh)+1,2):
                cv2.line(rgb,(int(cx-rw*0.95),yl),(int(cx+rw*0.95),yl+rs.randint(-1,2)),(225,232,236),1)
            cnts,_=cv2.findContours(hole,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE); cv2.drawContours(rgb,cnts,-1,(95,70,45),1)
        # barra desfiada
        xs0=int(np.interp(y1,[y0,y1],fx0)); xs1=int(np.interp(y1,[y0,y1],fx1))
        for x in range(xs0,xs1,2):
            l=rs.randint(2,6); cv2.line(rgb,(x,int(y1-3)),(x+rs.randint(-1,2),int(y1-3+l)),(200,185,160),1)
