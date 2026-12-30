# cartellone C : pannello bianco con scacchi, testate rosse, pali bianchi con l'ombra, zoccolo
import numpy as np
F={'S':['.#######','########','###.....','#######.','.#######','.....###','########','#######.'],
'T':['########','########','..###...','..###...','..###...','..###...','..###...','..###...'],
'A':['..####..','.######.','###..###','###..###','########','########','###..###','###..###'],
'R':['#######.','########','###..###','###..###','#######.','######..','###.###.','###..###'],
'C':['.#######','########','###.....','###.....','###.....','###.....','########','.#######'],
'H':['###..###','###..###','###..###','########','########','###..###','###..###','###..###'],
'E':['########','########','###.....','######..','######..','###.....','########','########'],
'K':['###..###','###.###.','######..','#####...','#####...','######..','###.###.','###..###']}
def scritta(t):
    m=np.zeros((16,48),int)
    for i,c in enumerate(t):
        for r in range(8):
            for q in range(8): m[3+r,9*i+q+(7-r)//2]|=F[c][r][q]=='#'
    r,q=np.mgrid[0:16,0:48];m[12:]=((r//2+q//2)&1)[12:]
    return [m[:,16*k:16*k+16] for k in range(3)]
def palo(a,b): m=np.zeros((16,16),int);m[:,a:b]=1;return m
box=np.zeros((16,16),int);box[:6]=1
lam=np.zeros((16,16),int);lam[1:5,6:10]=1
# colori logici: 5 bianco 7 rosso 14 nero 6 giallo s = luce spenta 13 verde g = ombra dei pali d = rosso scuro (l'ordine delle ultime quattro serve a SEML)
COL=dict(nero=[14]*16,tav=[7,'d']+[5]*14,cap=[7,'d']+[7]*11+['d']*3,zoc=[5,5,5,14,14]+[0]*11,pal=[5]*16,omb=['g']*16,sp=['s']*16,ro=[7]*16,gi=[6]*16,ve=['v']*16)
def quadro(z,sem=False):
    """-> sopra, sotto, mag, riga della strada; voci (y,x,disegno,colore) col centro a 128, x puo' uscire"""
    s=110/z;o=40*s-4.3;yg=99+round(o);px=52*s
    if px>74: px=max(74+(s-1.65)*100,74) if s<2.2 else px
    px=round(min(px,52*s));T=[];B=[]
    mag=s>=.75;k=32 if mag else 16;yb=round(94.7-40*s-(max(0,s-1.65)*240));vic=s>=.999
    if s<.36:
        W=max(16,2*px+4);n=-(-W//16);T+=[(yb,128-W//2+round(i*(W-16)/max(1,n-1)),'pieno','zoc') for i in range(n)];hb=5
    else:
        hb=k;W=max(3*k+(8 if mag else 6),min(5*k,2*px+(16 if mag else 8)));W+=W&1
        if yb>-32:
            T+=[(yb,128-k*3//2+k*i,'L%d'%i,'nero') for i in range(3)]+[(yb,128-k*3//2+k*i,'pieno','tav') for i in range(3)]
            T+=[(yb,x,'pieno','cap') for x in (128-W//2,128+W//2-k)]
    y=yb+hb;d=4 if mag else 2
    if len([v for v in range(y,99,k) if v+k>0])*4+len(T)+(4 if sem else 0)>20: vic=False      # al massimo 20 sprite di sopra (turbo R: 22)
    while y<99:
        if y+k>0:
            T+=[(y,128+q*px-k//2-d//2,'mp' if mag else 'ps','pal') for q in (-1,1)]
            if vic: T+=[(y,128+q*px-k//2+d//2,'mp' if mag else 'ps','omb') for q in (-1,1)]
        y+=k
    if sem and mag and yb>-32: T+=[(yb+32,128-16+10*(i-1),'lam',('ro','gi','ve')[i]) for i in range(3)]+[(yb+32,128-16,'box','nero')]
    if s>=.5: B+=[(yg-5,128+q*px-8,'pl','zoc') for q in (-1,1)]
    y=yg-(21 if s>=.5 else 16);u=2 if s>=.75 else 1;gr=len(range(y,83,-16))>3
    while y>=84:
        B+=[(y,128+q*px-8-(0 if gr else u),'pl' if gr else 'ps','pal') for q in (-1,1)]
        if s>=.999 and not gr: B+=[(y,128+q*px-8+u,'ps','omb') for q in (-1,1)]
        y-=16
    return T,B,mag,round(o)
DIS=dict(pieno=np.ones((16,16),int),box=box,lam=lam,ps=palo(6,10),pl=np.where(np.arange(16)<8,palo(3,13),palo(3,13)*(np.indices((16,16)).sum(0)&1)),mp=palo(7,9))
