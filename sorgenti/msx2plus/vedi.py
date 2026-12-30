# foglio di controllo: cielo + strada + oggetti di ogni tappa come li vede il V9958
import subprocess,sys,os
os.chdir('./msx2p/g15')
import numpy as np
from PIL import Image
def sky(b):
    o=np.frombuffer(b[:51200],np.uint8).reshape(2,100,256);o=np.concatenate([o[0],o[1]],1).astype(int);Y=o>>3;s=lambda v:np.where(v>31,v-64,v);k=s((o[:,0::4]&7)|(o[:,1::4]&7)<<3);j=s((o[:,2::4]&7)|(o[:,3::4]&7)<<3);k=np.repeat(k,4,1);j=np.repeat(j,4,1);R=np.clip(Y+j,0,31);G=np.clip(Y+k,0,31);B=np.clip((5*Y-2*j-k)//4,0,31);return (np.stack([R,G,B],-1)*255//31).astype(np.uint8)
P=[]
for t in range(1,16):
    b=open('t%02d/banchi.bin'%t,'rb').read();d=open('t%02d/tappa.bin'%t,'rb').read();p=d[0x1a1b:0x1a1b+32];pal=np.array([((p[2*i]>>4)*36,p[2*i+1]*36,(p[2*i]&15)*36) for i in range(16)],np.uint8)
    im=np.zeros((212,512,3),np.uint8);im[:100]=sky(b)
    r=np.frombuffer(b[(11-4)*8192:][:2*112*128],np.uint8).reshape(2,112,128);r=np.stack([r>>4,r&15],-1).reshape(2,112,256);im[100:]=pal[np.concatenate([r[0],r[1]],1)]
    r2=np.frombuffer(b[(15-4)*8192:][:2*112*128],np.uint8).reshape(2,112,128);r2=np.stack([r2>>4,r2&15],-1).reshape(2,112,256);z=pal[np.concatenate([r2[0],r2[1]],1)]
    for y in range(112):
        if int(4400/(y+4.3)/32)&1: im[100+y]=z[y]
    ps=b[17*8192:17*8192+2048];w=lambda o:d[o]|d[o+1]<<8
    def met(lst,x,y,ps):
        a=w(lst)-0xC000;n=d[a];a+=1;L=[]
        for _ in range(n): L.append((d[a],d[a+1],d[a+2],w(a+4)-0xC000));a+=6
        for q in range(0,len(L)):
            dy,dx,pt,co=L[q];dy=dy-256 if dy>127 else dy;dx=dx-256 if dx>127 else dx;m=np.unpackbits(np.frombuffer(ps[pt*8:pt*8+32],np.uint8)).reshape(2,16,8);m=np.concatenate([m[0],m[1]],1)
            for v in range(16):
                for u in range(16):
                    if m[v,u] and 0<=y+dy+v<212 and 0<=x+dx+u<512: buf[y+dy+v,x+dx+u]|=d[co+v]&15
    buf=np.zeros((212,512),np.uint8)
    for k,(x,y) in enumerate(((236,104),(222,107),(210,111),(195,116),(178,123),(155,131),(120,140),(70,158))): met(0x3a0+2*k,x,y,ps)
    for k,(x,y) in enumerate(((276,104),(290,107),(302,111),(317,116),(334,123),(357,131),(392,140),(450,158))): met(0x3a0+16+2*k,x,y,ps)
    im[buf>0]=pal[buf[buf>0]];P.append(im)
O=np.zeros((5*216,3*516,3),np.uint8)
for i,a in enumerate(P): r,c=divmod(i,3);O[r*216:r*216+212,c*516:c*516+512]=a
Image.fromarray(O).save('./tmp/m2p/foglio.png')
