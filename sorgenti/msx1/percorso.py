# schermata del percorso a fine gara (come nelle altre versioni): spenta e accesa. Caselle 4x3 caratteri, colonne ogni 7
import sys,numpy as np
import schermi as S,arte15 as A
from PIL import Image,ImageDraw,ImageFont
RT=S.RT
def posto(c,r): return 7*c,12-2*c+4*r      # in caratteri
def base(c): return 1+c*(c+1)//2
def mappa(acceso):
    I=np.full((192,256),1,np.uint8);f=ImageFont.truetype('./arco2/ps2p.ttf',16);im=Image.new('1',(256,192));d=ImageDraw.Draw(im);w=int(d.textlength('PERCORSO',font=f));d.text((128-w//2,6),'PERCORSO',font=f,fill=1);m=np.asarray(im);I[m]=11
    f=ImageFont.truetype('./arco2/ps2p.ttf',8)
    for c in range(5):
        for r in range(c+1):
            t=base(c)+r;x,y=posto(c,r);x*=8;y*=8
            if c<4:
                for q in (0,2): I[y+8*q+2:y+8*q+6,x+32:x+56]=11 if acceso else 4
            z=np.zeros((24,32),np.uint8)
            if acceso:
                a,b,sc=A.SK[t];ga,gb=A.SCH[sc];yy,xx=np.mgrid[0:24,0:32];z[:8]=a;z[8:14]=np.where((yy[8:14]+xx[8:14])%2==0,a,b);z[14:16]=b;z[16:]=np.where((yy[16:]//2)%2,ga,gb)
                for k in range(8): z[16+k,int(15-k*1.4):int(17+k*1.4)]=14
                tin=15 if a not in (11,14,15) else 1
            else: z[:]=4;z[0]=z[23]=5;z[:,0]=z[:,31]=5;tin=7
            im=Image.new('1',(32,24));d=ImageDraw.Draw(im);w=int(d.textlength(str(t),font=f));d.text((16-w//2,0 if acceso else 8),str(t),font=f,fill=1);z[np.asarray(im)]=tin
            I[y:y+24,x:x+32]=z
    return S.B.celle(I)
def banchi(): 
    o=[]
    for k in (0,1): p,c=S.cod(mappa(k));o+=[p.ljust(8192,b'\0'),c.ljust(8192,b'\0')]
    return o
if __name__=='__main__': Image.fromarray(np.hstack([RT[mappa(0)],RT[mappa(1)]]).astype(np.uint8)).resize((1024,384),0).save('./tmp/m1/perc.png')
