# testacoda: 7 viste della Ferrari, 12 sprite l'una (al massimo 8 per riga) -> spin.bin (768 byte a vista)
import sys,os,numpy as np
os.environ['T']='1'
_d=os.getcwd();sys.path.insert(0,'./msx2p/g15');sys.argv=['x']
import dati_t as D
from PIL import Image
os.chdir('./v9_solo');sys.path.insert(0,'./v9_solo');import giro3d,profilo,ferrari
Qv=[profilo.obliqua(47),profilo.vista(1),giro3d.vista(135),giro3d.vista(180),giro3d.vista(225),profilo.vista(-1),np.asarray(profilo.obliqua(45))[:,::-1]];os.chdir(_d)
P=np.zeros((16,4));
for i,c in ferrari.RGB.items(): P[i]=(*c,255)
G=[5,6,7,8,9,10,15,14,3];RAMO=0xE800;SL=52;PP=D.PP;E=D.D;INV=D.INV
def uno(q):
    """un solo strato: un colore per riga, il piu' vicino a tutti"""
    p=np.zeros((16,16),bool);co=np.zeros(16,np.uint8);v=np.zeros((16,16),np.uint8);e=0
    for y in range(16):
        s=q[y];z=s[s>0]
        if len(z):
            t=[E[z,INV[i]].sum() if INV[i] in G else 1e9 for i in range(1,16)];i=1+int(np.argmin(t));e+=min(t);co[y]=i;p[y]=s>0;v[y][s>0]=INV[i]
    return [(np.packbits(np.concatenate([p[:,:8],p[:,8:]]),axis=1).tobytes(),co)],v,e
out=b'';vis=[]
for k,a in enumerate(Qv):
    a=np.asarray(a);ys=np.flatnonzero(a.any(1));xs=np.flatnonzero(a.any(0));a=a[ys[0]:ys[-1]+1,xs[0]:xs[-1]+1];im=Image.fromarray(P[a].astype(np.uint8)*(a[...,None]>0),'RGBA')
    f=.74 if a.shape[1]<80 else 63/a.shape[1];w,h=round(a.shape[1]*f),round(a.shape[0]*f*(1.06 if f<.7 else 1));r=np.asarray(D.sm(im,w,h,G,.45,.35));C=D.celle(r,w//2,h)
    v=[]
    for dx,dy,q in C:
        d,vd=D.due(q);ed=sum(E[q[y,x],vd[y,x]] for y in range(16) for x in range(16) if q[y,x]);u,vu,eu=uno(q);v.append([dx,dy,d,vd,u,vu,eu-ed])
    # secondo strato dove serve di piu', finche' ce ne stanno 12
    n=len(v);sc=set()
    for j in sorted(range(n),key=lambda j:-v[j][6]):
        riga=sum((2 if i in sc else 1) for i in range(n) if v[i][1]==v[j][1])
        if n+len(sc)<12 and riga<8 and len(v[j][2])==2: sc.add(j)
    L=[];V=np.zeros((h+16,80),np.uint8)
    for j,(dx,dy,d,vd,u,vu,_) in enumerate(v):
        for p,c in (d if j in sc else u): L.append((dx,dy,p,bytes(c)))
        z=vd if j in sc else vu;Y=dy+h+0;X=dx+40
        for y in range(16):
            for x in range(16):
                if z[y,x] and 0<=Y+y<h+16 and 0<=X+x<80: V[Y+y,X+x]=z[y,x]
    print(k,(w,h),'celle',n,'sprite',len(L));assert len(L)<=12 and w<=64
    while len(L)<12: L.append((0,None,bytes(32),bytes(16)))
    # posti 56-57: niente byte 84-99 (il video li legge un attimo come posti di sprite)
    ok=[i for i in range(12) if not any(84<=L[i][2][z]<=99 for z in range(0,32,2))];print('  puliti',len(ok));assert len(ok)>=2
    posto=[i for i in range(12) if i not in ok[:2]];posto=posto[:4]+ok[:2]+posto[4:]     # posto[j] = voce nel disegno 52+j
    num={i:(SL+j)*4 for j,i in enumerate(posto)}
    col=b''.join(l[3] for l in L);b=col
    for s in (0,1):
        base=RAMO+s*320;t=bytes([12])
        for i,(dx,dy,p,c) in enumerate(L): t+=bytes([(dy+208)&255 if dy is not None else 217,(dx+128)&255,num[i],0])+(base+16*i).to_bytes(2,'little')
        b+=t.ljust(96,b'\0')
    b+=b''.join(L[i][2] for i in posto);assert len(b)==768;out+=b;vis.append(V)
open('./msx2p/g15/spin.bin','wb').write(out)
o=np.concatenate([np.pad(v,((48-v.shape[0],0),(0,0))) for v in vis],1);Image.fromarray(np.where(o[...,None]>0,D.RGB[o],150).astype(np.uint8)).resize((o.shape[1]*3,144),0).save('./tmp/m2p/z.png')
