# bivio disegnato: la strada (512 punti, SCREEN 5) ritoccata un pezzetto alla volta. Banchi 245-246 -> bivio.bin, bivio.asm
import sys,numpy as np
G_='./msx2p/b2/'
N=82;hw=np.array([float(round(4+1.65*i)) for i in range(N)]);Z=np.array([4400/(i*111/81+4.3) for i in range(N)])
A=1/128;PASSO=20;Z0=1000;Z1=160;R=32
PP=list(map(int,open('./msx2p/perm.txt').read().split()))
import re
bk=dict(re.findall(r'(\w+) equ (\d+)',open(G_+'t01/banchi.asm').read()));x=open(G_+'strada_bassa.bin','rb').read()
base=np.zeros((2,N,256),np.uint8)
for f,n in enumerate(('BSTA','BSTB')):
    o=f*32768;q=np.frombuffer(x[o:o+2*N*128],np.uint8).reshape(2,N,128);base[f]=np.concatenate([q[0],q[1]],1)
B5=np.stack([base>>4,base&15],-1).reshape(2,N,512)
def gap(zs): return (np.floor(np.maximum(0,hw*A*(Z-zs))/2+.5)*2).astype(int)
def st(g):
    out=B5.copy()
    for f in range(2):
        for i in range(N):
            G=int(g[i])
            if G==0: continue
            r=np.zeros(512,np.uint8);b=B5[f,i];r[256+G:]=b[256:512-G];r[:256-G]=b[G:256]
            gr=PP[1 if f==0 else 2];kb=PP[6 if f==0 else 5];k=int(min(G,max(2,round(hw[i]*.065)*2)));r[256-G:256+G]=gr
            if i>=4: r[256-G:256-G+k]=kb;r[256+G-k:256+G]=kb
            if i<1: r[:]=gr
            out[f,i]=r
    return out[:,:,0::2]<<4|out[:,:,1::2]
def runs(a,b,righe):
    L=[]
    for f in range(2):
        for i in righe:
            for m in range(2):
                p=np.flatnonzero(a[f,i,128*m:128*m+128]!=b[f,i,128*m:128*m+128])
                if not len(p): continue
                s=e=p[0];T=[]
                for q in p[1:]:
                    if q-e>3: T.append((s,e));s=q
                    e=q
                T.append((s,e))
                for s,e in T:
                    ad=(130+i)*128+int(s)+32768*m;L.append((ad>>14|4*f,ad&16383,bytes(b[f,i,128*m+s:128*m+e+1])))
    return sorted(L,key=lambda t:t[0])
def pacchi(L,primo):
    """pacchetti da circa 1800 cicli"""
    o=b'';n=0;co=0;cur=None;tot=0
    for r,ad,d in L:
        c=66+23*len(d)
        if cur!=r or co+c>1800:
            if n: o+=b'\0'
            o+=bytes([r|(primo if n==0 else 0)]);n+=1;co=150;cur=r;tot+=150
        o+=bytes([len(d)+2,ad&255,ad>>8|64])+d;co+=c;tot+=c
    if n: o+=b'\0'
    elif primo: o=bytes([0x80,0]);n=1
    return o,n,tot
K=[gap(z) for z in range(Z0,Z1-1,-PASSO)];NK=len(K)
assert all((k[R:]==0).all() for k in K)
prev=base;s1=b''
for g in K:
    c=st(g);o,n,t=pacchi(runs(prev,c,range(N)),0x80);s1+=o;prev=c
    if t>8000: print('chiave',n,t)
s1+=b'\xff';fin=prev;gf=K[-1]
# chiusura: le righe tornano alla strada normale, centrata sul ramo scelto
co=[]
for i in range(R): co.append(pacchi(runs(fin,base,[i]),0)[2])
RS=[0];ac=0
for i in range(R):
    if ac+co[i]>7000: RS.append(i);ac=0
    ac+=co[i]
RS.append(R);NS=len(RS)-1;NL=NS+6
s2=[pacchi(runs(fin,base,range(RS[s],RS[s+1])),0) for s in range(NS)];print('chiusura',RS,[(n,t) for _,n,t in s2])
w=[1-.5*(1-np.cos(np.pi*s/NL)) for s in range(NL+1)]
of=b''
OF=lambda seg,s,r,i:int(round(-128*seg*gf[i]*(w[s]-(0 if i<r else 1))))
for seg in (1,-1):                       # ramo 0 = sinistra: centro a -g, quindi t += g
    for s in range(NL+1):
        r=RS[min(s,NS)];of+=b''.join(((OF(seg,s,r,i)-(OF(seg,s,r,i-1) if i else 0))&65535).to_bytes(2,'little') for i in range(R));assert all(OF(seg,s,r,i)==0 for i in range(23,R))
gt=bytes(R)+b''.join(bytes(int(v) for v in k[:R]) for k in K)
o=bytearray(gt);TOF=0x8000+len(o);o+=of;TRS=0x8000+len(o);o+=bytes(RS[min(s,NS)] for s in range(NL+1));PT=0x8000+len(o);o+=bytes(2*NS)
for s,(q,n,t) in enumerate(s2): o[PT-0x8000+2*s:PT-0x8000+2*s+2]=(0x8000+len(o)).to_bytes(2,'little');o+=q+b'\xff'
S1=0x8000+len(o);o+=s1;assert len(o)<=16384,len(o)
open(G_+'bivio.bin','wb').write(o)
open(G_+'bivio.asm','w').write('BBIV equ 245\nBVNK equ %d\nBVNS equ %d\nBVNL equ %d\nBVOF equ %d\nBVRS equ %d\nBVPT equ %d\nBVS1 equ %d\nBVZ0 equ %d\nBVZ1 equ %d\n'%(NK,NS,NL,TOF,TRS,PT,S1,Z0-Z1,Z1))
print('bivio',len(o),'chiavi',NK)
