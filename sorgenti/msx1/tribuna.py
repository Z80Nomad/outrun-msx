# pubblico per SCREEN 2: ogni persona e' larga 16 punti e in ogni striscia di 8 usa un solo colore piu' il fondo: niente pasticci
import numpy as np
FO=4                                   # fondo della tribuna: blu scuro
# h capelli, s pelle, m maglia, t seconda riga della maglia, . fondo
TE=["....hhhhhhhh....","...hhhhhhhhhh...","...hhhhhhhhhh...","...ssssssssss...","...ssssssssss...","...ss.ssss.ss...","...ssssssssss...","...ssssssssss...","....ss....ss....",".....ssssss.....",".......ss......."]
LU=["....hhhhhhhh....","...hhhhhhhhhh...","..hhhhhhhhhhhh..","..hhhhhhhhhhhh..","...ssssssssss...","...ss.ssss.ss...","...ssssssssss...","...sss....sss...","....ssssssss....",".....ssssss.....",".......ss......."]
CA=["................","....hhhhhhhh....","...hhhhhhhhhh...",".hhhhhhhhhhhhhh.","...ssssssssss...","...ss.ssss.ss...","...ssssssssss...","...ssssssssss...","....ss....ss....",".....ssssss.....",".......ss......."]
def corpo(g): return ["...mmmmmmmmmm...","..mmmmmmmmmmmm..",".mmmmmmmmmmmmmm.",".mmmmmmmmmmmmmm."]+["."+("t" if g and k%6<2 else "m")*14+"." for k in range(14)]
def braccia(d,su):
    """braccia alzate: solo sulle righe della pelle; giu' = maniche"""
    d=[list(r) for r in d]
    if su:
        for y in range(4 if d[3].count('h') else 3,11):
            for x in ((0,1) if y>4 else (0,1)): d[y][x]='s';d[y][15-x]='s'
        for x in (0,1,14,15): d[11][x]='m';d[12][x]='m'
    return [''.join(r) for r in d]
PE=[9,9,11,6];MA=[(15,8),(8,15),(3,15),(11,8),(13,15),(7,15),(15,4),(10,1),(2,11)]
CP=[1,1,6,10,8,15,14]
def persona(r,su,vie=()):
    """-> disegno 28x16 (0 = trasparente per striscia)"""
    s=PE[r.integers(4)];k=r.integers(3);h=[c for c in ((1,1,6,10) if k<2 else (8,15,3,10)) if c!=s][r.integers(4)%3];m=MA[r.integers(len(MA))]
    while m[0] in vie or m[0]==s: m=MA[r.integers(len(MA))]
    d=braccia([TE,LU,CA][k]+corpo(r.integers(3)==0),su)
    c={'.':FO,'h':h,'s':s,'m':m[0],'t':m[1]};a=np.array([[c[q] for q in x] for x in d],np.uint8)
    pieno=np.array([[q!='.' for q in x] for x in d]);v=np.repeat(np.stack([pieno[:,:8].any(1),pieno[:,8:].any(1)],1),8,1);a[~v]=0
    return a,m[0]
def sciarpa(a,c):
    b=np.zeros((a.shape[0]+5,16),np.uint8);b[5:]=a;b[0:4]=c;b[1,::4]=15 if c!=15 else 8;b[1,1::4]=15 if c!=15 else 8;b[4]=FO;return b
def folla(I,T,posa,metti):
    I[60:106]=FO
    for x in range(0,256,16): I[55:61,x:x+8]=8;I[55:61,x+8:x+16]=15     # tenda della tribuna
    I[54]=15;I[61]=1
    prima=()
    for fila,(y,dx) in enumerate(((67,-8),(81,0))):
        vie=()
        for n,x in enumerate(range(dx,256,16)):
            r=np.random.default_rng(T*1000+n*7+fila*131);su=(r.integers(3)>0);sc=0;f=(posa+n)&1 if fila else 1   # quelli dietro stanno fermi: meno memoria
            a,m=persona(r,su and (f or sc),vie);vie=(m,)
            yy=y-(2 if su and n%5==2 else 0)
            if sc and su: a=sciarpa(a,[8,11,15][r.integers(3)]);yy-=5
            metti(I,a[:106-yy],x,yy)
