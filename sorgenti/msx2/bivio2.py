# aperture del bivio per la strada a caratteri: solo le differenze da un'apertura all'altra
import sys,numpy as np
import strada15 as Q
from strada15 import *
K0,Z1,PASSO=1000,168,32
def etichette(g):
    """(r,m,s,y,8) etichette"""
    o=np.zeros((NR,M1-M0,4,8,8),np.uint8)
    for r in range(NR):
        for m in range(M0,M1):
            for s in range(4):
                for y in range(8):
                    i=max(0,8*r+y-4);o[r,m-M0,s,y]=rigab(i,np.arange(8)+8*m-2*s+.5,int(g[i]))
    return o
def co(a): return [PP[S.COLO[a][s]] for s in (0,1)]
def stato(E,prima=None):
    """-> dizionario (r,m,s,y) -> (disegno, colore striscia 0, colore striscia 1)"""
    o={}
    for k in np.ndindex(E.shape[:4]):
        l=E[k];p=None
        if prima is not None:
            u=set(l.tolist());pr=prima[k];a=(pr[1]>>4,pr[2]>>4);b=(pr[1]&15,pr[2]&15);cs={v:tuple(co(v)) for v in u}
            if all(c in(a,b) for c in cs.values()):
                bit=[1 if cs[v]==a and not (a==b) else 0 for v in l.tolist()];p=(int(''.join(map(str,bit)),2),pr[1],pr[2])
        o[k]=p or cella(l)
    return o
def ind(k): r,m,s,y=k;t=FB[r,m+M0];return t*8+y
def scritture(a,b,rr=range(NR)):
    L=[];mem={}
    for k in b:
        s=k[2];i=ind(k);q=b[k];mem[s*0x4000+0x2000+i]=q[0];mem[s*0x4000+i]=q[1];mem[(s+4)*0x4000+i]=q[2]
    for k in a:
        if k[0] not in rr: continue
        s=k[2];p,q=a[k],b[k];i=ind(k)
        if p[0]!=q[0]: L.append((s*0x4000+0x2000+i,q[0]))
        for z in (0,1):
            if p[1+z]!=q[1+z]: L.append(((s+4*z)*0x4000+i,q[1+z]))
    L.sort();T=[]
    for ad,v in L:
        e=ad-(T[-1][0]+len(T[-1][1])) if T else 9
        if e<=2 and T[-1][0]>>14==ad>>14 and all((T[-1][0]+len(T[-1][1])+z) in mem for z in range(e)):
            for z in range(e): T[-1][1].append(mem[T[-1][0]+len(T[-1][1])])
            T[-1][1].append(v)
        else: T.append((ad,[v]))
    return T
def costo(T): return 200*len({a>>14 for a,_ in T})+sum(66+23*len(v) for a,v in T)
def pacchi(T,primo):
    o=b'';n=0;c=0;cur=None;tot=0
    for ad,d in T:
        for q in range(0,len(d),60):
            z=d[q:q+60];a=ad+q;k=66+23*len(z);r=a>>14
            if cur!=r or c+k>1800:
                if n: o+=b'\0'
                o+=bytes([r|(primo if n==0 else 0)]);n+=1;c=150;cur=r;tot+=150
            o+=bytes([len(z)+2,a&255,a>>8&63|64])+bytes(z);c+=k;tot+=k
    if n: o+=b'\0'
    elif primo: o=bytes([0x80,0])
    return o,n,tot
def costruisci():
    K=[gap(z) for z in range(K0,Z1-1,-PASSO)];NK=len(K);assert (K0-Z1)%PASSO==0 and all((k[R:]==0).all() for k in K)
    E0=etichette(gap(5000)*0);EK=[etichette(g) for g in K];base=stato(E0)
    for giro in range(8):                     # la strada chiusa di partenza deve essere quella che si ritrova dopo: colori scelti con memoria
        p=base
        for e in EK: p=stato(e,p)
        q=stato(E0,p);print('diversi',sum(q[k]!=base[k] for k in q));fermo=q==base;base=q
        if fermo: break
    assert fermo
    prev=base;s1=b'';mx=0;so=0
    for g in EK:
        n=stato(g,prev);o,_,t=pacchi(scritture(prev,n),0x80);s1+=o;prev=n;mx=max(mx,t);so+=t
    s1+=b'\xff';gf=K[-1]
    # chiusura: prima la strada normale, una riga alla volta
    def parz(r0,r1): return {k:(base[k] if r0<=max(0,8*k[0]+k[3]-4)<r1 else prev[k]) for k in prev}
    co=[pacchi(scritture(prev,parz(i,i+1)),0)[2] for i in range(R)];RS=[0];ac=0
    for i in range(0,R,2):
        c2=co[i]+co[i+1]
        if ac and ac+c2>9000: RS.append(i);ac=0
        ac+=c2
    RS.append(R);NS=len(RS)-1;NL=NS+5
    s2=[pacchi(scritture(prev,parz(RS[s],RS[s+1])),0) for s in range(NS)]
    print('aperture',NK,'cicli',so,'max',mx,'chiusura',RS,[t for *_,t in s2])
    w=[1-.5*(1-np.cos(np.pi*s/NL)) for s in range(NL+1)];of=b''
    for seg in (1,-1):
        for s in range(NL+1):
            r=RS[min(s,NS)];q=[int(round(-128*seg*gf[i]*(w[s]-(0 if i<r else 1)))) for i in range(R)];assert not any(q[23:]);of+=b''.join(((q[i]-(q[i-1] if i else 0))&65535).to_bytes(2,'little') for i in range(R))
    o=bytearray(bytes(R)+b''.join(bytes(int(v) for v in k[:R]) for k in K));TOF=0x8000+len(o);o+=of;TRS=0x8000+len(o);o+=bytes(RS[min(s,NS)] for s in range(NL+1));PT=0x8000+len(o);o+=bytes(2*NS)
    o3=bytearray()                            # chiusura nel terzo banco, a A000h
    for s,(q,n,t) in enumerate(s2): o[PT-0x8000+2*s:PT-0x8000+2*s+2]=(0xA000+len(o3)).to_bytes(2,'little');o3+=q+b'\xff'
    S1=0x8000+len(o);o+=s1;print('bivio',len(o),len(o3));assert len(o)<=16384 and len(o3)<=8192
    o=o.ljust(16384,b'\xff')+o3
    open('bivio.bin','wb').write(o);open('bivio.asm','w').write('BBIV equ 13\nBVNK equ %d\nBVNS equ %d\nBVNL equ %d\nBVOF equ %d\nBVRS equ %d\nBVPT equ %d\nBVS1 equ %d\nBVZ0 equ %d\nBVZ1 equ %d\n'%(NK,NS,NL,TOF,TRS,PT,S1,K0-Z1,Z1))
    return base
if __name__=='__main__': costruisci()
