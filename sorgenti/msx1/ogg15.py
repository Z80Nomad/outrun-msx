# oggetti a sprite delle 15 tappe: dai disegni grandi a 5 misure, uno o due colori fissi
import sys,os,numpy as np
from PIL import Image
QUI='./msx1/g15/'
sys.path.insert(0,QUI);import sprite as K
def carica():
    d=os.getcwd();os.chdir('./v9_hd');sys.path.insert(0,'./v9_hd');import oggetti as G;os.chdir(d);return G.SC
RT=np.array([(0,0,0),(0,0,0),(33,200,66),(94,220,120),(84,85,237),(125,118,252),(212,82,77),(66,235,245),(252,85,84),(255,121,120),(212,193,84),(230,206,128),(33,176,59),(201,91,186),(204,204,204),(255,255,255)],float)
# modo: ('p',chioma,tronco) albero; ('b',colore) pieno coi buchi scuri; ('c',muro,tetto) casa
TERRA=[2]
def pezzi(m,x0,y0,col):
    """come K.spezza ma con le file contate dal piede in su: corpo, luci, tronco e ombra stanno sulle stesse 16 righe"""
    m=np.asarray(m,bool);H,W=m.shape;n=-H%16;m=np.vstack([np.zeros((n,W),bool),m]);y0-=n;out=[]
    for y in range(0,H+n,16):
        q=m[y:y+16];xs=np.flatnonzero(q.any(0))
        if not len(xs): continue
        x=xs[0]
        if 16<xs[-1]-x+1<=32: x=min(x,max(0,W-32))
        while x<=xs[-1]:
            t=np.zeros((16,16),bool);p=q[:,x:x+16];t[:,:p.shape[1]]=p
            if t.sum()>(5 if y==0 and len(m)>16 else 0): out.append((x0+x,y0+y,K.pat(t),col))      # niente briciole in cima
            x+=16
    return out
def buchi(al,L,col,fr=.22,cima=0):
    """macchie pulite dove si vede il terreno: luci se l'oggetto e' piu' scuro del terreno, ombre se e' piu' chiaro"""
    lu=RT@[.3,.59,.11];Z=L if lu[col]<=lu[TERRA[0]] else -L
    v=np.pad(al,1);den=al&v[:-2,1:-1]&v[2:,1:-1]&v[1:-1,:-2]&v[1:-1,2:]
    if al.shape[0]>=18: v=np.pad(al,2);den&=v[:-4,2:-2]&v[2:-2,:-4]&v[2:-2,4:]
    ys=np.flatnonzero(al.any(1))
    if len(ys): den[:ys[0]+int(cima*len(ys))]=0       # la cima sta davanti al cielo: piena
    if den.sum()<12: return np.zeros_like(al)
    P=np.pad(Z,1,mode='edge');Z=(P[1:-1,1:-1]*2+P[1:-1,:-2]+P[1:-1,2:]+.5*P[:-2,1:-1]+.5*P[2:,1:-1])/5      # un po' piu' morbido in orizzontale
    n=den&(Z>=np.percentile(Z[den],100-100*fr))
    for _ in range(2):                              # via i punti isolati, chiusi i forellini
        q=np.pad(n,1).astype(int);c=q[:-2,1:-1]+q[2:,1:-1]+q[1:-1,:-2]+q[1:-1,2:];n=(n&(c>=1))|(den&(c>=3))
    return n
LUCE={12:3,2:3,3:15,6:9,8:9,9:11,10:11,14:15,15:14,1:4,4:5,13:9}
def chiaro(c):
    """colore della luce: mai uguale al terreno, se no sembra un buco"""
    g=__import__('arte15').SCH[SC_T[0]];l=LUCE[c]
    return l if l not in g else next(v for v in {12:(10,11),2:(10,11),9:(15,8),6:(8,9),14:(15,7),15:(14,7),10:(15,11),11:(15,10),1:(4,5)}.get(c,(15,14)) if v not in g)
def ombra_col(): a,b=__import__('arte15').SCH[SC_T[0]];return 1
SC_T=[0]
def luce(al,L,sig,colonna=None):
    """per ogni fascia di 16 righe (dal basso, come i pezzi) al massimo un quadro di luci largo 16: una sola in piu' per riga"""
    H,W=al.shape;o=np.zeros_like(al)
    v=np.pad(al,1);den=al&v[:-2,1:-1]&v[2:,1:-1]&v[1:-1,:-2]&v[1:-1,2:]
    P=np.pad(L,1,mode='edge');Z=(P[1:-1,1:-1]*2+P[1:-1,:-2]+P[1:-1,2:]+P[:-2,1:-1]+P[2:,1:-1])/6
    if den.sum()<10: return o
    # chi e' piu' in alto e a sinistra prende piu' sole
    yy,xx=np.mgrid[0:H,0:W];ys=np.flatnonzero(al.any(1));Z=Z-Z[den].std()*(1.3*(yy-ys[0])/max(1,ys[-1]-ys[0])+.5*xx/W)
    n=den&(Z>=np.percentile(Z[den],100-100*sig))
    for _ in range(2):
        q=np.pad(n,1).astype(int);c=q[:-2,1:-1]+q[2:,1:-1]+q[1:-1,:-2]+q[1:-1,2:];n=(n&(c>=2))|(den&(c>=3))
    y=H%16-16 if H%16 else 0
    while y<H:                                      # stesse fasce di pezzi()
        b=n[max(0,y):y+16]
        if b.sum()>=5:
            best=max(range(0,max(1,W-15)),key=lambda x:b[:,x:x+16].sum());o[max(0,y):y+16,best:best+16]=b[:,best:best+16]
        y+=16
    return o
def tronc(al,c,tw,y0):
    m=np.zeros_like(al);m[max(0,y0-1):,max(0,int(round(c-tw/2))):int(round(c-tw/2))+tw]=1;return m
def misura(im,h,modo):
    w=max(4,round(h*im.width/im.height));
    if w>32: h=round(h*32/w);w=32
    a=np.array(im.convert('RGBA').resize((w,h),Image.LANCZOS)).astype(float);al=a[...,3]>110;R,Gg,B=a[...,0],a[...,1],a[...,2];L=.3*R+.59*Gg+.11*B
    if not al.any(): al[h//2,w//2]=1
    for r in al:                                    # niente forellini: chiusi i vuoti fino a 3 punti
        x=np.flatnonzero(r)
        for p,q in zip(x,x[1:]):
            if 1<q-p<=4: r[p:q]=1
    if modo[0]=='b':
        return [(luce(al,L,.34),modo[2] if len(modo)>2 else chiaro(modo[1]),1),(al,modo[1],0)],w,h
    if modo[0]=='p':
        big=np.array(im.convert('RGBA')).astype(float);T=np.zeros_like(al);ys=range(int(h*modo[3] if len(modo)>3 else h*.45),h);tw=max(1,round(h*.075))
        Y=int(im.height*.93);xs=np.flatnonzero(big[Y,:,3]>128);c=np.median(xs)*w/im.width if len(xs) else w/2
        ch=al.copy();ch[int(h*.88):]=0
        for y in range(h):
            if ch[y].sum()<=max(3,w*.24) and y>h*.4: ch[y]=0
        y0=np.flatnonzero(ch.any(1))[-1];return [(luce(ch,L,.30),chiaro(modo[1]),1),(ch,modo[1],0),(('T',tw,int(round(c-tw/2)),h-y0-1) if h>=20 else tronc(al,c,tw,y0),modo[2],0)],w,h
    te=al&(R>Gg*1.6);mu=al&~te&(L>90);sc=al&~te&~mu;return [(sc,1,1),(mu|sc,modo[1],0),(te,modo[2],0)],w,h
def ombra(w,dx=0):
    """ovale sotto il piede, largo al massimo 32"""
    w=min(32,w);h=2 if w<14 else 3 if w<26 else 4;y,x=np.mgrid[0:h,0:w]+.5;return ((x-w/2)/(w/2))**2+((y-h/2)/(h/2))**2<=1.05
OG={1:('PALMA',0,('c',15,8)),2:(('p',12,6),('b',12),('b',14)),3:(('b',14),('b',14),('b',6)),4:(('b',6),('b',2),('b',12)),5:(('p',12,6),('b',12),('c',15,8)),
 6:(('p',12,6),('b',12),('p',12,6)),7:(('b',2),('b',12),('b',6)),8:(('p',12,1),('b',14),('b',12)),9:(('p',6,1),('b',9),('b',9)),10:(('c',15,8),('b',14),'PALMA'),
 11:(('b',12),('p',12,6,.8),('p',12,6)),12:(('b',6),('b',2),('b',6)),13:(('b',6),('b',6),('b',2)),14:(('p',12,6),('b',12),('p',12,6)),15:(('p',6,1),('p',12,6),('b',2))}
FR=(.16,.27,.42,.64,1.0);SOG=(.0,.12,.24,.40,.62)   # misure e da quale riga (frazione di 45) si usano
def freccia(w,dx):
    """cartello bianco con la freccia rossa su due pali"""
    S=8;from PIL import ImageDraw as D;h=round(w*1.15);im=Image.new('L',(w*S,h*S),0);d=D.Draw(im);W=w*S;H=int(W*.72)
    d.rectangle((0,0,W-1,H),fill=1);d.rectangle((W*.18,H,W*.26,h*S),fill=1);d.rectangle((W*.74,H,W*.82,h*S),fill=1)
    p=[(.12,.42),(.5,.42),(.5,.18),(.9,.5),(.5,.82),(.5,.58),(.12,.58)];p=[((x if dx else 1-x)*W,y*H) for x,y in p];d.polygon(p,fill=2)
    a=np.array(im).reshape(h,S,w,S);n=np.stack([(a==k).mean((1,3)) for k in range(3)]);o=n.argmax(0);return [(o==1,15),(o==2,8)],w,h
def tappa(t,SC,big):
    """-> disegni 16x16, liste per misura: tipi 1-3 oggetti, 4-5 frecce, 6-10 auto"""
    import arte15 as A;TERRA[0]=A.SCH[A.SK[t][2]][0]
    K.PAT.clear();E={};PRO=set();SC_T[0]=A.SK[t][2]
    for k,w in enumerate(K.MISA):
        c,n=K.auto(w);h=c.shape[0];E['auto',k]=(pezzi(n,-(w//2),-h,1) if w>12 else [])+pezzi(c,-(w//2),-h,0)
    PRO|={e[2]//4 for L in E.values() for e in L}
    X=SC[t][0];hm=max(q[2] for q in X)
    for i,m in enumerate(OG[t]):
        im,w0,h0=X[i][0],X[i][1],X[i][2]
        if m==0: m='PALMA'
        pw=0
        if t==1 and i==1:
            for k in range(5): E[2,k]=E[1,max(0,k-1)]
            continue
        for k,f in enumerate(FR):
            if m=='PALMA':
                h=[11,19,31,49,71][k] if i==0 or t==10 else [9,15,25,40,60][k];v,tr,b=K.palma(big,h);rgb=np.array(big.resize((v.shape[1],h),Image.LANCZOS)).astype(float);L_=rgb[...,:3]@[.3,.59,.11];P=[(luce(v,L_,.34),chiaro(12),1),(v,12,0),(tr,6,0)];w=v.shape[1];cx=b
            else:
                P,w,h=misura(im,max(5,round(h0*.68*f)),m);cx=w//2
                if k==4 and (w==pw or (m[0]=='b' and w-pw<=4)): E[i+1,4]=E[i+1,3];continue
                pw=w
            if m[0]=='b' and k==0:
                n_=8 if w>6 else 5;y_,x_=np.mgrid[0:n_//2,0:n_]+.5;b_=((x_-n_/2)/(n_/2))**2+((y_-n_/2)/(n_/2))**2<=1.05;P=[(b_,m[1],0)];w,h=n_,n_//2;cx=w//2
            q=[]
            for a,c,lu_ in P:
                if lu_ and (k<2 or (k==2 and i>0)): continue
                if isinstance(a,tuple):
                    _,tw,x_,su=a;m_=np.zeros((16,16),bool);m_[:,:tw]=1;PRO.add(K.pat(m_)//4);z=[(x_-cx,-16*(n_+1),K.pat(m_),c) for n_ in range((su+15)//16)]
                else: z=pezzi(a,-cx,-h,c|(64 if lu_ else 0))      # bit 6: luce o ombra, si puo' togliere
                q+=z
            if k==0 and len(q)>1 and (m=='PALMA' or m[0]=='p'):      # lontanissimo: un pezzo solo, tutto del colore della chioma
                a_=P[1][0].copy();t_=P[2][0];a_|=t_;q=pezzi(a_,-cx,-h,P[1][1])
            if k>=3 and (m=='PALMA' or m[0]=='p'):       # ombra leggera, un solo pezzo: sotto i cespugli non serve
                m_=np.zeros((2,16),bool);m_[0,1:15]=1;m_[1,4:12]=1;m_=np.vstack([m_,np.zeros((16-len(m_),m_.shape[1]),bool)]);z=pezzi(m_,-(m_.shape[1]//2),0,ombra_col()|64);q+=z;PRO|={e[2]//4 for e in z}
            E[i+1,k]=q
    for d in (0,1):
        for k,w in enumerate((7,11,16,24,32)):
            if k in (1,3): continue
            P,w,h=freccia(w,d);E[4+d,k]=sum((pezzi(a,-(w//2),-h,c) for a,c in reversed(P)),[])
        E[4+d,1]=E[4+d,0];E[4+d,3]=E[4+d,2]
    for k,(w,h) in enumerate(((22,13),(34,19))):      # arco lontano, a sprite
        w=min(w,32);m=np.zeros((h,w),bool);m[:max(3,h//4)]=1;p=max(3,w//7);m[:,:p]=1;m[:,-p:]=1
        E[6,k]=pezzi(m,-(w//2),-h,14 if t==2 else 6 if t==13 else 8)
    def via(n,k): E[n,k]=[q for q in E[n,k] if not (q[3]&64) or q[2]//4 in PRO]
    # troppi disegni: si rinuncia un po' alla volta, dal meno visibile
    for a in ((3,2,'l'),(2,2,'l'),(2,3,'l'),(3,3,'l'),(5,2,0),(4,2,0),(3,1,0),(2,1,0),(1,1,0),(3,3,2),(2,3,2),(1,2,'l'),(3,4,'l'),(5,4,2),(4,4,2),(2,4,'l'),(1,3,'l')):
        if len({q[2] for L in E.values() for q in L})<=66: break
        n,k,v=a
        if v=='l': via(n,k)
        else:
            E[n,k]=E[n,v]
            if n in (4,5): E[n,3]=E[n,2]
    us=sorted({q[2]//4 for L in E.values() for q in L});PRO={us.index(v) for v in PRO if v in us};K.PAT[:]=[K.PAT[v] for v in us];E={k:[(x,y,us.index(p//4)*4,c) for x,y,p,c in L] for k,L in E.items()}
    U=[np.unpackbits(np.frombuffer(p,np.uint8)).astype(int) for p in K.PAT];R_=[(u.reshape(2,16,8).sum((0,2))>0) for u in U];viv=list(range(len(U)));mp=list(range(len(U)));tot=0
    usi=np.zeros(len(U),int)
    for L in E.values():
        for q in L: usi[q[2]//4]+=1
    while len(viv)>62:
        d,a,b=min((((abs(U[a]-U[b]).sum()+4*(R_[a]!=R_[b]).sum())*(1+U[a].sum()/60)*(1+60/max(4,min(U[a].sum(),U[b].sum()))),a,b) for a in viv if a not in PRO for b in viv if a!=b));tot+=d;viv.remove(a);mp=[b if v==a else v for v in mp]
    E={k:[(x,y,viv.index(mp[p//4])*4,c) for x,y,p,c in L] for k,L in E.items()};print('uniti',len(U)-len(viv),round(tot),end=' ')
    P=[K.PAT[v] for v in viv]+[bytes(32)]*(62-len(viv));import finali
    return P+[finali.sprite()[32*k:32*k+32] for k in (1,2)],E
if __name__=='__main__':
    SC=carica();big=Image.open(QUI+'palma.png');T=RT.astype(np.uint8);import arte15 as A
    O=np.zeros((5*100,3*520,3),np.uint8)
    for t in range(1,16):
        PAT,E=tappa(t,SC,big);print(t,len(PAT),end=' | ');I=np.zeros((96,516,3),np.uint8);a,b,s=A.SK[t];I[:]=T[A.SCH[s][0]];I[:50]=T[b];x=8
        for (n,k),L in E.items():
            if n in(4,5) and k in (1,3): continue
            xs=[d[0] for d in L];x-=min(xs)
            for dx,dy,p,c in reversed(L):
                q=np.unpackbits(np.frombuffer(PAT[p//4],np.uint8)).reshape(32,8);m=np.concatenate([q[:16],q[16:]],1)
                for v,u in zip(*np.nonzero(m)):
                    if 0<=88+dy+v<96 and 0<=x+dx+u<516: I[88+dy+v,x+dx+u]=T[c&15 or 4]
            x+=max(xs)+17
        r,k=divmod(t-1,3);O[r*100:r*100+96,k*520:k*520+516]=I
    Image.fromarray(O).save('./tmp/m1/ogg.png')
