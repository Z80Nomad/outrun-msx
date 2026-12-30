# i cinque finali e la partenza: disegni nostri (persone di goal_hd/pixel.py) portati ai 16 colori, 2 ogni 8 punti
import sys,os,numpy as np
QUI='./msx1/g15/';sys.path[:0]=[QUI,'./v9_hd/goal_hd']
import schermi as S,arte15 as A,pixel as P
from PIL import Image
B=S.B;RT=B.RT
# colore pieno per tinta: chiaro, medio, scuro, contorno
C={'pelle':(11,9,9,1),'pelle2':(9,9,6,1),'bianco':(15,15,14,1),'jeans':(5,4,4,1),'rosso':(8,8,6,1),'blu':(5,4,4,1),'verde':(3,2,12,1),'giallo':(11,10,10,1),'acqua':(7,7,5,1),'nero':(1,1,1,1),'capneri':(1,1,1,1),'castani':(6,6,1,1),'biondi':(11,10,10,1),'rosa':(9,13,13,1),'arancio':(9,9,8,1),'scarpe':(15,15,14,1),'crema':(15,15,11,1),'sabbia':(11,10,10,1),'cuoio':(6,6,6,1),'viola':(13,13,4,1),'notte':(4,4,1,1),'prugna':(13,13,6,1),'ruggine':(9,8,6,1),'oliva':(12,12,12,1),'lilla':(13,13,13,1),'cielo':(7,7,5,1),'carr':(8,8,6,1),'gomma':(1,1,1,1),'vetro':(14,14,14,1),'fan':(9,8,6,1),'ambra':(11,10,10,1)}
P.auto()
TAB={}
for n,v in P.R.items():
    for k,c in enumerate(v): TAB.setdefault(tuple(c),C[n][k])
def ix(a):
    """RGBA -> indici, 0 = vuoto"""
    o=np.zeros(a.shape[:2],np.uint8)
    for y in range(o.shape[0]):
        for x in range(o.shape[1]):
            if a[y,x,3]>0:
                c=tuple(int(v) for v in a[y,x,:3]);o[y,x]=TAB[c] if c in TAB else 1+int(((RT[1:]-np.array(c))**2).sum(1).argmin())
    return o
def metti(I,a,x,y):
    h,w=a.shape;x0,y0=max(0,x),max(0,y);x1,y1=min(256,x+w),min(192,y+h)
    if x1<=x0 or y1<=y0: return
    q=a[y0-y:y1-y,x0-x:x1-x];z=I[y0:y1,x0:x1];z[q>0]=q[q>0]
import numpy as np
BUIO=T_=None
def folla(I,T,posa,x0=0,x1=256):
    """pubblico dietro la transenna, uno ogni 16 punti"""
    import tribuna;tribuna.folla(I,T,posa,metti)
    I[106:112]=15;I[106]=1;I[111]=1
    for x in range(0,256,16): I[107:111,x:x+8]=8
def telo(I,t,dy=0):
    for x in (8,244):
        I[6:112,x:x+4]=14;I[6:112,x]=15;I[6:112,x+3]=1
    I[10:44,12:244]=8;I[12:14,12:244]=15;I[40:42,12:244]=15
    for x in range(12,244,8):
        I[14+2:14+4,x:x+4]=15 if 0 else 8
    m=S.masc(t,S.FO,26,xy=(129,11),anchor='ma');s=np.roll(np.roll(m,1,0),1,1);I[s]=1;I[m]=15
def fondo(T,t='GOAL',scritta=''):
    I=np.zeros((192,256),np.uint8);tt=T or 1;I[0:64]=A.cielo(tt);a,b,sc=A.SK[tt];I[56:88]=A.oriz(tt)[:,64:320]
    if T==14: 
        r=np.random.default_rng(9);I[:88][(I[:88]==13)]=4;I[:88][(I[:88]==9)]=4
        for k in range(26): I[r.integers(0,60),r.integers(12,244)]=15
    I[88:112]=A.SCH[sc][0]
    I[112:176]=14
    if T is None or 1:                                             # linea a scacchi
        for k in range(32): I[112:116,k*8:k*8+4]=15;I[112:116,k*8+4:k*8+8]=1;I[116:120,k*8:k*8+4]=1;I[116:120,k*8+4:k*8+8]=15
    I[176:]=1
    if scritta: S.L.metti(I,scritta,128,179,11)
    telo(I,t);return I
def om(f,*a,**k): return ix(getattr(P,f)(*a,**k))
def su(I,a,cx,y=174): metti(I,a,cx-21,y-61)
def ombr(I,cx,w,y=172): I[y:y+3,cx-w:cx+w]=1
def quadri(T):
    """-> (disegni, sequenza [(disegno, tick)], da dove si ricomincia)"""
    V=P.LUI[T];L=P.LEI[T];a1,a2,a3,a4=P.amici(T);A2=[om('uomo','bottiglia',extra=P.spumante,dy=p,**a4) for p in (0,1)];A3=[om('uomo','su',dy=2*p,k=2*p,**a3) for p in (0,1)]
    testo={11:'LA COPPA È TUA!',12:'VIVA IL CAMPIONE!',13:'IL MOTORE NON CE LA FA PIÙ...',14:'STASERA SI BALLA!',15:'LEI TI STAVA ASPETTANDO'}[T]
    F=fondo(T,'GOAL',testo);car=ix(P.auto())
    def q(p,*att,vuoto=None):
        I=F.copy();folla(I,T,p,*(vuoto or ()));ombr(I,64,40);metti(I,car,24,130)
        for a,cx,*y in att: su(I,a,cx,*y)
        return B.celle(I)
    co=ix(P.coppa().fatto())
    if T==11:
        s=om('uomo','su',**V);r=om('uomo','prende',**V);z=om('uomo','alza',**V);w=[om('donna',br='porta',piedi=p,coppa_=(5,23),**L) for p in ((16.6,25.4),(20,22.4))];g=om('donna',br='porge',coppa_=(-1,17),**L);ap=om('donna',br='applaude',**L);a_=om('donna',k=0,dy=1,**L)
        def alz(p):
            I=q(p,(z,128),([ap,a_][p],176),(A2[p],224));metti(I,co,118,98-p*2);I[90:180]=B.celle(I)[90:180];return I
        Q=[q(0,(s,128),(w[0],204),(A2[0],240)),q(1,(s,128),(w[1],188),(A2[1],240)),q(0,(r,128),(g,164),(A2[0],240))]
        def alz(p):
            I=F.copy();folla(I,T,p);ombr(I,64,40);metti(I,car,24,130);su(I,z,128);metti(I,co,118,104-p*2);su(I,[ap,a_][p],176);su(I,A2[p],232);return B.celle(I)
        Q+=[alz(0),alz(1)];return Q,[(0,45),(1,45),(2,60),(3,24),(4,24)],3
    if T==12:
        v=np.rot90(P.uomo('croce',passo=2,**V)[2:64,1:41],1);v=ix(v);br=[om('uomo','su',dy=0,**a) for a in (a1,a3)];d=[om('donna',dy=2*p,**L) for p in (0,1)];b2=[om('uomo','su',dy=3,**a) for a in (a1,a3)]
        def lan(h,p):
            I=F.copy();folla(I,T,p);ombr(I,64,40);metti(I,car,24,130)
            for a,x in zip((br if h else b2),(144,192)): su(I,a,x)
            metti(I,v,136,110-h);su(I,d[p],232);return B.celle(I)
        Q=[lan(0,0),lan(24,0),lan(44,1),lan(24,1)];return Q,[(0,16),(1,9),(2,16),(3,9)],0
    if T==13:
        f=om('uomo','fianco',**V);al=om('uomo','posa',**V);d=[om('donna',br='applaude',dy=2*p,**L) for p in (0,1)]
        return [q(0,(f,132),(d[0],176),(A3[0],224)),q(1,(al,132),(d[1],176),(A3[1],224))],[(0,40),(1,40)],0
    if T==14:
        def bal(p): 
            u=om('uomo',['su','croce','su'][p],passo=[0,3,-1][p],dy=[0,0,2][p],k=[0,0,3][p],**V);d=om('donna',dy=[2,0,1][p],k=[2,0,0][p],piedi=[(18.8,23.2),(15.8,26.2),(17,25)][p],**L);return q(p&1,(u,136-4*p),(d,176+4*p),(A3[p&1],228))
        return [bal(0),bal(1),bal(2)],[(0,20),(1,20),(2,20),(1,20)],0
    f=om('uomo','su',**V);w=[om('donna',br='applaude',dy=0,**L),om('donna',piedi=(16,26),**L),om('donna',br='abbraccia',prof=1,piedi=(16.6,25.4),**L)];pr=om('uomo','abbraccia',prof=1,**V);b=ix(P.abbraccio(V,L))
    return [q(0,(f,128),(w[0],216)),q(1,(f,132),(w[1],192)),q(0,(pr,136),(w[2],172)),q(0,(b,152)),q(1,(b,152))],[(0,50),(1,40),(2,40),(3,30),(4,30)],3
def partenza():
    """la griglia di partenza: pubblico ai lati, l'auto da dietro, START"""
    o=[]
    for p in (0,1):
        F=fondo(0,'START','PRONTI...');folla(F,0,p);ombr(F,128,40);metti(F,ix(P.auto()),88,130);a1,a2,a3,a4=P.amici(13);a2=dict(vest='blu',cap='biondi',pelle='pelle',tipo='vestito')
        for n,(a,x) in enumerate((('uomo',28),('donna',212))): su(F,om(a,'su',dy=2*p,**a1) if a=='uomo' else om(a,dy=2-2*p,**a2),x)
        o.append(B.celle(F))
    return o,[(0,18),(1,18)],0
def classifica():
    I=np.full((192,256),1,np.uint8)
    for y0,a,b in ((0,5,5),(8,5,13),(16,13,13)):
        for y in range(y0,y0+8): I[y]=a;I[y,(y&1)::2]=b
    m=S.masc('CLASSIFICA',S.FO,20,xy=(128,1),anchor='ma');s=np.roll(np.roll(m,2,0),2,1);I[s]=1;I[m]=11
    for t,x in (('NOME',64),('PUNTI',156),('TAPPA',212)): S.L.metti(I,t,x+4,24,7)
    # in fondo: tramonto, palme e la nostra auto che se ne va
    I[152:160]=13;I[160:168]=9;I[168:176]=11;yy,xx=np.mgrid[0:192,0:256];c=((xx-127.5)**2+(yy-186)**2<34**2)&(yy<176);I[c]=15;I[176:]=1
    for y in range(176,192): x=np.abs(xx[y]-127.5);h=34+(y-176)*3;I[y][x<h+4]=15 if y//4%2 else 8;I[y][x<h]=14
    pal=Image.open(QUI+'palma.png')
    for x,h in ((6,38),(40,28),(190,30),(216,38)):
        p=np.array(pal.resize((round(h*pal.width/pal.height),h),Image.LANCZOS))[...,3]>110;z=I[182-h:182,x:x+p.shape[1]];z[p]=1
    f=S.ferr(52);S.incolla(I,f,102,191-f.height,(1,8,6,15,14,11))
    I[180:187,122:135]=15
    for k,g_ in enumerate((('#.#','###','#.#','#.#','#.#'),('###','#..','###','..#','###'),('#.#','#.#','.#.','#.#','#.#'))):
        for v,r in enumerate(g_):
            for u,q in enumerate(r):
                if q=='#': I[181+v,123+4*k+u]=1
    return B.celle(I)
def celle_(I): return S.cod(I)
def delta(a,b):
    """solo le celle cambiate: dw indirizzo, db lunghezza, dati; 0 = fine"""
    (p0,c0),(p1,c1)=celle_(a),celle_(b);o=b''
    for base,u,v in ((0,p0,p1),(0x2000,c0,c1)):
        i=0
        while i<6144:
            if u[i:i+8]==v[i:i+8]: i+=8;continue
            j=i
            while j<6144 and j-i<248 and u[j:j+8]!=v[j:j+8]: j+=8
            o+=(base+i).to_bytes(2,'little')+bytes([j-i])+v[i:j];i=j
    return o+b'\xff\xff'
def film(Q,sq,giro):
    """banchi: disegni, colori, poi i cambi. Il primo banco dei cambi comincia con l'elenco: db durata, banco, dw indirizzo; durata 0 = torna a (dw)"""
    p,c=celle_(Q[sq[0][0]]);n=len(sq);co=[(sq[i][0],sq[i+1][0] if i+1<n else sq[giro][0]) for i in range(n)];dt=[bytearray(4*n+4)];pos={}
    for x in co:
        if x in pos: continue
        d=delta(Q[x[0]],Q[x[1]]);assert len(d)<8192,len(d)
        if len(dt[-1])+len(d)>8192: dt.append(bytearray())
        pos[x]=(len(dt)-1,0xA000+len(dt[-1]));dt[-1]+=d
    for i,x in enumerate(co): b,a=pos[x];dt[0][i*4:i*4+4]=bytes([sq[i][1],b])+a.to_bytes(2,'little')
    dt[0][4*n:4*n+4]=bytes([0,0])+(0xA000+giro*4).to_bytes(2,'little')
    return [p,c]+[bytes(d) for d in dt]
def font():
    import classi
    G=' 0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ.-';o=b''
    for ch in G:
        q=np.zeros((16,8),np.uint8)
        if ch=='.': q[11:13,2:4]=1
        elif ch=='-': q[7:9,1:6]=1
        elif ch!=' ': q[2:14]=S.L.alta(ch)
        o+=np.packbits(q,1).tobytes()
    return o
def sprite():
    """16x16: 0-3 fumo, 4-7 cuore, 8-11 fuochi, 12-15 coriandoli"""
    yy,xx=np.mgrid[0:16,0:16];o=[];r=np.random.default_rng(4)
    for k in range(4):
        m=np.zeros((16,16),bool)
        for _ in range(4+k): cx,cy=8+r.uniform(-1,1)*(1+k),8+r.uniform(-1,1)*(1+k);m|=(xx-cx+.5)**2+(yy-cy+.5)**2<(2.2+.7*k)**2
        if k==3: m&=(xx+yy)%2==0
        o.append(m)
    H=["..##.##..",".#######.","#########","#########",".#######.","..#####..","...###...","....#...."]
    for k in range(4): m=np.zeros((16,16),bool);h=np.array([[c=='#' for c in l] for l in H]);m[4:12,3+(0,1,2,1)[k]:12+(0,1,2,1)[k]]=h;o.append(m)
    for k,R in enumerate((1,3.5,6,7.5)):
        m=np.zeros((16,16),bool)
        for a in range(12):
            for d in ((0,) if k<2 else (0,-1.6)): x,y=8+(R+d)*np.cos(a*np.pi/6),8+(R+d)*np.sin(a*np.pi/6);m[min(15,int(y)),min(15,int(x))]=(k<3 or a%2==0)
        o.append(m)
    for k in range(4): m=np.zeros((16,16),bool);[m.__setitem__((slice(y,y+(3,2,1,2)[k]),slice(x,x+(2,3,3,1)[k])),True) for x,y in ((1,2),(9,0),(5,7),(12,9),(2,12))];o.append(m)
    f=lambda m:np.packbits(m[:,:8],1).tobytes()+np.packbits(m[:,8:],1).tobytes();return b''.join(f(m) for m in o)
def tutto():
    F=[film(*partenza())]+[film(*quadri(t)) for t in range(11,16)];return F
ATT=[(255,[]),(3,'k'),(3,'k'),(0,'f'),(2,'b'),(1,'c')]
def particelle():
    """per film: tipo (255 niente, 0 fumo 1 cuori 2 fuochi 3 coriandoli), 8 x (x, y, fase, colore)"""
    o=b'';co=[8,11,2,13,15,4,9,3]
    for t,k in ATT:
        L=[(0,0,0,0)]*8
        if k=='k': L=[(24+i*28,46,(i*41)%128,co[i]) for i in range(8)]
        if k=='f': L=[((50,62,38)[i%3]+(i//3)*3,124,i*16,(15,14)[i&1]) for i in range(8)]
        if k=='b': L=[(20+(i*83)%216,48+(i*7)%22,i*16,(11,8,7,15,3,9,13,10)[i]) for i in range(8)]
        if k=='c': L=[(132+(i*13)%36,96,i*16,(8,8,9,6)[i&3]) for i in range(8)]
        o+=bytes([t])+b''.join(bytes(q) for q in L)
    return o
def banchi(b0):
    """tutti i banchi da b0 e le costanti per l'assemblatore"""
    o=[];tab=[]
    for f in tutto(): tab.append(b0+len(o));o+=f
    c=celle_(classifica());cl=b0+len(o);o+=[c[0],c[1]];mis=b0+len(o);G=' 0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ.-'
    cod=lambda t:bytes(G.index(q) for q in t)
    D=b''.join(cod(n.ljust(8))+bytes(int(q) for q in '%07d'%p)+bytes([t]) for n,p,t in DEF)
    p=[font(),sprite(),particelle(),bytes(tab),D,cod('         PUNTI        '.ljust(32))];m=b'';eq='BCLA equ %d\nBMIS equ %d\n'%(cl,mis)
    for n,q in zip(('GLI','SPRF','PART','FTAB','CLAD','RIGP'),p): eq+='%s equ %d\n'%(n,0x8000+len(m));m+=q
    o.append(m);assert all(len(q)<=8192 for q in o);print('finali, banchi',len(o));return o,eq
DEF=[('ROSSA',1500000,5),('TORNADO',1200000,5),('TURBO',1000000,5),('BREEZE',800000,5),('SPLASH',600000,4),('PALMA',350000,3),('CURVA',150000,2)]
if __name__=='__main__':
    q=[]
    for t in range(11,16): Q,s,_=quadri(t);q.append(np.concatenate([Q[i] for i in (0,min(2,len(Q)-1),len(Q)-1)],1));print(t,[len(x) for x in film(Q,s,_)])
    Q,s,_=partenza();q.append(np.concatenate([Q[0],Q[1],classifica()],1));print('p',[len(x) for x in film(Q,s,_)])
    Image.fromarray(RT[np.concatenate(q)].astype(np.uint8)).resize((1536,2304),0).save('./tmp/m1/f.png')
