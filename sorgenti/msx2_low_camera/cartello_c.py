# uso: cartello.py cartella YS CSPE VERDE [perm] -> arco.bin (2 banchi). Banco A: 0000 disegni CHECK/START, colori, tabella delle distanze; 1000h 32 quadri lontani da 128 byte. Banco B: 32 quadri vicini da 256
# quadro: quanti sopra, quanti del semaforo (dopo), quanti sotto, ingranditi?, riga della strada; voci: y, x (16 bit), disegno, colore (16 bit)
import sys,numpy as np
sys.path.insert(0,'./arco2')
from disegni import *
def quadro(z,sem=False):
    """-> sopra, sotto, mag, riga della strada; voci (y,x,disegno,colore) col centro a 128, x puo' uscire"""
    s=110/z;o=40*s-4.3;yg=128+round(max(0,o)*82/111);px=64*s
    if px>74: px=max(74+(s-1.3)*110,74) if s<2.2 else px
    px=round(min(px,64*s));T=[];B=[]
    mag=s>=.75;k=32 if mag else 16;yb=round(123.7-51*s-(max(0,s-1.3)*240));vic=s>=.999
    if s<.36:
        W=max(16,2*px+4);n=-(-W//16);T+=[(yb,128-W//2+round(i*(W-16)/max(1,n-1)),'pieno','zoc') for i in range(n)];hb=5
    else:
        hb=k;W=max(3*k+(8 if mag else 6),min(5*k,2*px+(16 if mag else 8)));W+=W&1
        if yb>-32:
            T+=[(yb,128-k*3//2+k*i,'L%d'%i,'nero') for i in range(3)]+[(yb,128-k*3//2+k*i,'pieno','tav') for i in range(3)]
            T+=[(yb,x,'pieno','cap') for x in (128-W//2,128+W//2-k)]
    y=yb+hb;d=4 if mag else 2
    if len([v for v in range(y,128,k) if v+k>0])*4+len(T)+(4 if sem else 0)>20: vic=False      # al massimo 20 sprite di sopra (turbo R: 22)
    while y<128:
        if y+k>0:
            T+=[(y,128+q*px-k//2-d//2,'mp' if mag else 'ps','pal') for q in (-1,1)]
            if vic: T+=[(y,128+q*px-k//2+d//2,'mp' if mag else 'ps','omb') for q in (-1,1)]
        y+=k
    if sem and mag and yb>-32: T+=[(yb+32,128-16+10*(i-1),'lam',('ro','gi','ve')[i]) for i in range(3)]+[(yb+32,128-16,'box','nero')]
    if s>=.5: B+=[(yg-5,128+q*px-8,'pl','zoc') for q in (-1,1)]
    y=yg-(21 if s>=.5 else 16);u=2 if s>=.75 else 1;gr=len(range(y,112,-16))>3
    while y>=113:
        B+=[(y,128+q*px-8-(0 if gr else u),'pl' if gr else 'ps','pal') for q in (-1,1)]
        if vic and not gr: B+=[(y,128+q*px-8+u,'ps','omb') for q in (-1,1)]
        y-=16
    return T,B,mag,round(o)
D,YS,CS,VE=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),int(sys.argv[4]);GRAM=0xE800
P={'L0':38,'L1':39,'L2':40,'pieno':41,'':42,'ps':43,'mp':44,'box':62,'lam':63};G={'ps':26,'pl':27}
C5={'s':CS,'v':VE,13:VE,'g':14 if CS==8 else 4,'d':9 if CS==8 else 15}   # MSX2: nel cielo restano fissi solo 5 6 7 9 14
NC=list(COL);AC={k:GRAM+16*i for i,k in enumerate(NC)}
def voce(y,x,p,c,giu): x&=65535;a=AC[c];return bytes([(y+(0 if giu else YS))&255,x&255,x>>8,(G if giu else P)[p]*4,a&255,a>>8])
RIGA=int(sys.argv[5]) if len(sys.argv)>5 else 100      # riga senza sprite sul video vero: i pali si ripetono nello sfondo
def riga(B,mag):
    y=RIGA-1;V=[(x,p,COL[c][y-v]) for v,x,p,c in B if 0<=y-v<16 and COL[c][y-v]]
    if len(V)<2: return bytes(5)
    w={'ps':4,'pl':10};z=[v for v in V if v[1]=='pl'] or V;x0,p,c=z[0];x1=z[1][0]
    n=w[p]+(4 if p=='ps' and mag else 0)                # bianco e ombra insieme
    return bytes([n<<4|C5.get(c,c)])+b''.join(((x+{'ps':6,'pl':3}[p])&65535).to_bytes(2,'little') for x in (x0,x1))
def bloc(z,sem,n):
    T,B,mag,o=quadro(z,sem);S=[t for t in T if t[2] in('lam','box')];M=[t for t in T if t not in S]
    f=lambda L,m:[t for t in L if t[1]<256+60 and t[1]>-32-60]
    M=f(M,1);B=f(B,0);b=bytes([len(M),len(S),len(B),int(mag),min(111,o)])+riga(B,mag)+b''.join(voce(*t,0) for t in M+S)+b''.join(voce(*t,1) for t in B)
    assert len(b)<=n and len(M)+len(S)<=20 and len(B)<=14,(z,len(b));return b.ljust(n,b'\0'),len(M)+len(S),len(B)
def sp(m): v=[int(''.join(map(str,r)),2) for r in m];return bytes(x>>8 for x in v)+bytes(x&255 for x in v)
def dis(t):
    L=dict(DIS);L['']=DIS['pieno']*0;L.update({'L%d'%i:m for i,m in enumerate(scritta(t))})
    return b''.join(sp(L[k]) for k in P)          # 7 disegni da 38 e 2 da 62
SX=dis('START');CX=dis('CHECK');giu=sp(DIS['ps'])+sp(DIS['pl'])
col=b''.join(bytes(C5.get(v,v) for v in COL[k]) for k in NC);assert len(col)==160
col+=bytes(v|128 for v in col)
Z=[round(122*(620/122)**(i/31)) for i in range(32)]
tz=bytes(min(range(32),key=lambda i:abs(Z[i]-(110+2*k))) for k in range(256))
o=(SX+CX+giu).ljust(0x300,b'\0')+col;o=o.ljust(0x500,b'\0')+tz;print('sem',len(SX),'da 240 CHECK, 480 giu, 768 colori, 1280 distanze')
far=[bloc(z,0,128) for z in Z];near=[bloc(110-2*n,1,256) for n in range(32)]
print('vicini',[f[1:] for f in near]);print('lontani',[f[1:] for f in far])
open(D+'arco.bin','wb').write(o.ljust(4096,b'\xff')+b''.join(f[0] for f in far)+b''.join(f[0] for f in near))
