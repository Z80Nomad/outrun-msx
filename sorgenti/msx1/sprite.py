# sprite 16x16 di un colore: palme (chioma e tronco) in 8 misure, auto (carrozzeria e nero) in 5
import sys,os,numpy as np
from PIL import Image,ImageDraw
PAT=[];ELE={}
def pat(m):
    m=np.asarray(m,bool);b=np.packbits(np.concatenate([m[:,:8],m[:,8:]]),axis=1).tobytes()
    if b not in PAT: PAT.append(b)
    return PAT.index(b)*4
def spezza(m,x0,y0,col):
    """maschera -> pezzi 16x16 (dx,dy rispetto al piede)"""
    out=[];H,W=m.shape;ys=np.flatnonzero(m.any(1))
    if len(ys)==0: return out
    y=ys[0]
    while y<=ys[-1]:
        q=m[y:y+16];xs=np.flatnonzero(q.any(0));
        if len(xs)==0: y+=16;continue
        x=xs[0];
        while x<=xs[-1]:
            t=np.zeros((16,16),bool);p=q[:,x:x+16];t[:p.shape[0],:p.shape[1]]=p
            if t.any(): out.append((x0+x,y0+y,pat(t),col))
            x+=16
        y+=16
    return out
def palma(big,h):
    w=max(5,round(h*big.width/big.height));w=min(w,32 if h<72 else 40)
    a=np.array(big.resize((w,h),Image.LANCZOS)).astype(int);al=a[...,3]>(96 if h<30 else 118)
    ver=al&(a[...,1]>a[...,0]*1.02);tro=al&~ver
    # il tronco: una striscia pulita sotto la chioma
    big_a=np.array(big).astype(int);tb=(big_a[...,3]>128)&(big_a[...,1]<=big_a[...,0]);T=np.zeros((h,w),bool)
    ybot=np.flatnonzero(tb.any(1))[-1];ys=[]
    base=0
    for y in range(h):
        Y=int((y+.5)*big.height/h);xs=np.flatnonzero(tb[min(Y,ybot)])
        if len(xs)==0: continue
        c=np.median(xs)*w/big.width;ys.append((y,c))
    cima=int(h*.1);tw=1 if h<22 else 2 if h<50 else 3
    for y,c in ys:
        if y<cima: continue
        x=int(round(c-tw/2));T[y,max(0,x):x+tw]=1
        if h>=44 and y%5==4: T[y,x+tw-1]=0
        base=c
    if h>=30: T&=~ver
    ver[min(32,int(h*.52)):]=0
    return ver,T,int(round(base))
def auto(w):
    """coupe' da dietro disegnata a mano su 32x22, poi ridotta"""
    S=8;W=32*S;im=Image.new('L',(W,22*S),0);d=ImageDraw.Draw(im)
    P=lambda L:[(x*S,y*S) for x,y in L]
    d.polygon(P([(8,1),(24,1),(27,8),(31,10),(31.5,18),(.5,18),(1,10),(5,8)]),fill=1)
    d.polygon(P([(9.5,2.6),(22.5,2.6),(24.6,7.6),(7.4,7.6)]),fill=2)
    d.rectangle(P([(3,11.2),(10,13.6)]),fill=2);d.rectangle(P([(22,11.2),(29,13.6)]),fill=2)
    d.rectangle(P([(12.5,14.4),(19.5,16.6)]),fill=2)
    d.rectangle(P([(2,18),(30,19.4)]),fill=2);d.rectangle(P([(2,18),(8,21.8)]),fill=2);d.rectangle(P([(24,18),(30,21.8)]),fill=2)
    h=max(5,round(22*w/32));a=np.array(im);o=np.zeros((h,w),int)
    for y in range(h):
        for x in range(w):
            q=a[int(y*22*S/h):int((y+1)*22*S/h),int(x*W/w):int((x+1)*W/w)];n=np.bincount(q.ravel(),minlength=3)/q.size
            o[y,x]=0 if n[0]>.5 else 2 if n[2]>=n[1]*.9 else 1
    if w<=12: o[(o==2)&(np.arange(h)[:,None]>h*.42)]=1      # piccole: un solo colore, resta vuoto solo il lunotto
    return o==1,o==2
MISP=[10,14,19,26,35,47,62,78];MISA=[8,12,16,24,32]
def fai(big):
    for k,h in enumerate(MISP):
        v,t,b=palma(big,h);ELE['pl%d'%k]=spezza(v,-b,-h,12)+spezza(t,-b,-h,6)
    for k,w in enumerate(MISA):
        c,n=auto(w);h=c.shape[0];ELE['au%d'%k]=(spezza(n,-(w//2),-h,1) if w>12 else [])+spezza(c,-(w//2),-h,0)
if __name__=='__main__':
    sys.path.insert(0,'./msx2p');import arte2p as P
    P.big.save('./tmp/m1/big.png');fai(P.big);print(len(PAT),{k:len(v) for k,v in ELE.items()})
    T=[(0,0,0),(0,0,0),(33,200,66),(94,220,120),(84,85,237),(125,118,252),(212,82,77),(66,235,245),(252,85,84),(255,121,120),(212,193,84),(230,206,128),(33,176,59),(201,91,186),(204,204,204),(255,255,255)]
    I=np.zeros((96,480,3),np.uint8);I[:]=T[10];I[:50]=T[7];x=14
    for n,L in ELE.items():
        for dx,dy,p,c in reversed(L):
            b=np.unpackbits(np.frombuffer(PAT[p//4],np.uint8)).reshape(32,8);m=np.concatenate([b[:16],b[16:]],1)
            for v,u in zip(*np.nonzero(m)):
                if 0<=90+dy+v<96 and 0<=x+dx+u<480: I[90+dy+v,x+dx+u]=T[c or 4]
        x+=int(n[2])*7+22
    Image.fromarray(I).resize((1440,288),0).save('./tmp/m1/spr.png')
