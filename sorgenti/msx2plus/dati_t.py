# tutti i dati della prova MSX2+ -> banchi e tabelle
from arte_t import *
import cielo12 as K,classi
from PIL import ImageFilter
out={}
# ---------- cielo 512x100: 16 righe lisce per il punteggio + 84
im=(K.disegna().resize((512,200),Image.BOX).crop((0,58,512,187)) if T==1 else Image.fromarray(cieli.uno(T)).crop((0,60,512,181))).resize((512,100),Image.LANCZOS)
a=np.asarray(im).astype(float);l=np.asarray(im.filter(ImageFilter.GaussianBlur(.8))).astype(float);a=np.clip(a+(a-l)*.5,0,255)
liscio=np.stack([np.linspace(6,24,16),np.linspace(34,70,16),np.linspace(120,176,16)],-1)
if T!=1:                                               # fascia del punteggio: il blu della notte di questo cielo
    c0=a[16:24].mean((0,1));l0=max(1,c0@[.3,.59,.11]);c1=c0*min(1.,62/l0);liscio=np.linspace(c1*.45,c1,16)
f=np.clip((np.arange(100)-12)/14,0,1)[:,None,None];base=np.concatenate([liscio,np.repeat(liscio[-1:],84,0)])[:,None];a=a*f+base*(1-f)
o,v=K.codifica(a)
# righe del punteggio: colore per riga costante, Y a 4 bit (bit 3 = colore da tavolozza)
low=np.zeros((16,4),np.uint8)
for y in range(16):
    c=liscio[y]*31/255;Y=c[2]/2+c[0]/4+c[1]/8;j=int(round(c[0]-Y))&63;k=int(round(c[1]-Y))&63;low[y]=[k&7,k>>3,j&7,j>>3]
    q=(int(round(Y/2))*16);o[y]=np.tile(low[y]|q,128)
# lettere: 1 = dentro, 2 = ombra; bianco=5 ombra=8 giallo=10
def scrivi(tx,x,y,col):
    for ch in tx:
        if ch!=' ':
            g=classi.glifo(ch)
            for r in range(12):
                for q in range(8):
                    if g[r,q]: o[y+r,x+q]=(PP[col if g[r,q]==1 else 8]<<4)|8|low[y+r,(x+q)&3]
        x+=8
# ---------- righe di sprite per scegliere l'ordine dei colori
def celle(img,ax,ay):
    """taglia in quadri 16x16; (ax,ay) = punto d'appoggio nell'immagine; -> lista (dx,dy,quadro 16x16)"""
    h,w=img.shape;L=[];y1=h
    while y1>0:
        y0=y1-16;r=np.zeros((16,w),np.uint8);r[max(0,-y0):]=img[max(0,y0):y1]
        xs=np.flatnonzero(r.any(0))
        if len(xs):
            x0=xs[0]
            while x0<=xs[-1]:
                q=np.zeros((16,16),np.uint8);z=r[:,x0:x0+16];q[:,:z.shape[1]]=z
                if q.any(): L.append((x0-ax,y0-ay,q))
                n=np.flatnonzero(r[:,x0+16:].any(0)) if x0+16<w else [];
                if len(n)==0: break
                x0+=16+n[0]
        y1=y0
    return L
OGG=[celle(p,int(round(p.shape[1]*.5)),p.shape[0]) for p in PAL];OGGB=[celle(p,int(round(p.shape[1]*.5)),p.shape[0]) for p in PALB]
for s_ in ((5,6,7) if IA is None else ()):   # pezzi di tronco tutti alla stessa colonna, cosi' al bordo spariscono insieme
    L=OGG[s_];p=PAL[s_];h_,w_=p.shape;ax_=int(round(w_*.5));T_=[k for k,(dx,dy,q) in enumerate(L) if not (set(np.unique(q))&{11,12,13}) and dy<-16]
    if T_:
        b=min(L[k][0]+np.flatnonzero(L[k][2].any(0))[0] for k in T_);e=max(L[k][0]+np.flatnonzero(L[k][2].any(0))[-1] for k in T_);print('tronco',s_,b,e)
        if e-b<16:
            for k in T_:
                dx,dy,q=L[k];z=np.zeros((16,16),np.uint8);c=np.flatnonzero(q.any(0));z[:,c+dx-b]=q[:,c];L[k]=(b,dy,z)
AUT=[[celle(CAR[k][w],24,32) for w in (0,1)] for k in range(5)]
tut=[q for L in OGG for _,_,q in L]+[q for A in AUT for L in A for _,_,q in L]
R=np.concatenate(tut);R=R[R.any(1)];peso=np.concatenate([np.concatenate([q for _,_,q in A[0]]) for A in AUT for _ in range(1)]);R=np.concatenate([R,peso[peso.any(1)]])
L_=arte.lab(RGB);D=(((L_[:,None]-L_[None])**2)*np.array([1,1.6,1.6])).sum(-1).astype(np.float32);D[0,1:]=0
import os
if not os.path.exists(Q+'perm.txt') or 'RIFAI' in os.environ:
    open('./tmp/m2p/r%d.bin'%T+'','wb').write(D.tobytes()+R.astype(np.uint8).tobytes());s=subprocess.run([Q+'opt','./tmp/m2p/r%d.bin'%T+'','6000'],capture_output=True,text=True);print(s.stderr);open(Q+'perm.txt','w').write(s.stdout)
PP=list(map(int,open(Q+'perm.txt').read().split()));INV=[PP.index(i) for i in range(16)]
def due(q,Dm=None):
    """quadro -> 2 disegni (32 byte) e 2 file di colori"""
    E_=D if Dm is None else Dm
    pa=np.zeros((2,16,16),bool);co=np.zeros((2,16),np.uint8);vis=np.zeros((16,16),np.uint8)
    for y in range(16):
        s=q[y]
        if not s.any(): continue
        u,n=np.unique(s[s>0],return_counts=True);b=(9e9,)
        for i in range(1,16):
            for j in range(i,16):
                t=sum(m*min(E_[z,INV[i]],E_[z,INV[j]],E_[z,INV[i|j]]) for z,m in zip(u,n))+(1e-6 if j>i else 0)
                if t<b[0]-1e-12: b=(t,i,j)
        _,i,j=b;co[0,y]=i;co[1,y]=j
        for x in range(16):
            if s[x]:
                k=min((i,j,i|j),key=lambda w:E_[s[x],INV[w]]);pa[0,y,x]=k==i or k==(i|j);pa[1,y,x]=(k==j or k==(i|j)) and j!=i
                vis[y,x]=INV[k]
    def pk(b): return np.packbits(np.concatenate([b[:,:8],b[:,8:]]),axis=1).tobytes()
    return [(pk(pa[0]),co[0]),(pk(pa[1]),co[1]|0x40)] if pa[1].any() else [(pk(pa[0]),co[0])],vis
def compila(liste,nome):
    """-> disegni unici, elenco di voci (dx,dy,disegno*4,colori) per ogni oggetto"""
    pat=[bytes(32)];ris=[]
    for L in liste:
        r=[]
        for dx,dy,q in L:
            for p,c in due(q)[0]:
                if p not in pat: pat.append(p)
                r.append((dx,dy,pat.index(p)*4,bytes(c)))
        ris.append(r)
    print(nome,'disegni',len(pat),'sprite per oggetto',[len(r) for r in ris]);return pat,ris

def B(n,b): return '%s:\n'%n+''.join('        db '+','.join(map(str,b[k:k+24]))+'\n' for k in range(0,len(b),24))
def W(n,b): return '%s:\n'%n+''.join('        dw '+','.join(str(int(q)&65535) for q in b[k:k+16])+'\n' for k in range(0,len(b),16))
if __name__=='__main__':
    N=112;G_C='./msxtr/comune_tr.pkl'
    # palme piccole e pezzi di solo tronco a uno strato
    VERDI={11,12,13}
    def strato(q):
        pa=np.zeros((16,16),bool);co=np.zeros(16,np.uint8)
        for y in range(16):
            z=q[y][q[y]>0]
            if len(z): v,n=np.unique(z,return_counts=True);co[y]=v[n.argmax()];pa[y]=q[y]>0
        lu=RGB@[.3,.59,.11];c0=co.copy()                 # via le righe isolate: ognuna somiglia alle vicine
        for y in range(1,15):
            if c0[y-1] and c0[y] and c0[y+1]: co[y]=sorted((c0[y-1],c0[y],c0[y+1]),key=lambda c:lu[c])[1]
        co=np.array([PP[c] if c else 0 for c in co],np.uint8)
        return pk1(pa),co
    LU=RGB@[.3,.59,.11]
    MOD={}                    # colori per riga dell'oggetto piu' grande: le altre misure li seguono, cosi' non cambia tinta avvicinandosi
    MANO={(4,1):(14,None),(7,1):(14,None),(12,0):(11,False),(12,1):(11,None),(13,0):(13,False),(13,1):(13,True),(15,1):(11,False)}   # (tappa,oggetto): colore scelto a mano, buchi al contrario (False = buchi nelle ombre)
    def traforo(L,o_=0,rif=None):
        """oggetto di un solo strato: un colore per riga uguale per tutti i quadri, e buchi dove il disegno somiglia al fondo (luci sul prato chiaro, ombre su quello scuro)"""
        if not L: return []
        y0=min(dy for _,dy,_ in L);x0=min(dx for dx,_,_ in L);h=max(dy for _,dy,_ in L)+16-y0;w=max(dx for dx,_,_ in L)+16-x0;g=np.zeros((h,w),np.uint8)
        for dx,dy,q in L: z=g[dy-y0:dy-y0+16,dx-x0:dx-x0+16];z[q>0]=q[q>0]
        pie=g>0;l=LU[g];fo=(LU[1]+LU[2])/2;me=np.median(l[pie]);chiaro=fo>me
        if (T,o_) in MANO and MANO[T,o_][1] is not None: chiaro=MANO[T,o_][1]
        sasso=np.isin(g[pie],[c for c in range(1,16) if RGB[c].max()-RGB[c].min()<75 and RGB[c][0]>=RGB[c][1]-8]).mean()>.6;FR_=.26 if sasso else .40
        # soglia: al massimo il 38% di buchi, solo dentro
        v=np.pad(pie,1);den=pie&v[:-2,1:-1]&v[2:,1:-1]&v[1:-1,:-2]&v[1:-1,2:]
        buco=np.zeros_like(pie)
        if den.sum()>20:
            z=l[den] if chiaro else -l[den];v_=np.unique(z)[::-1];zz=l if chiaro else -l
            for t in v_:                                # livello per livello finche' non sono troppi
                n=den&(zz>=t)
                if n.sum()>FR_*den.sum():
                    if buco.sum()<.4*FR_*den.sum(): 
                        if not sasso: Y,X=np.mgrid[0:h,0:w];buco|=n&((X+Y)%2==0)
                        else:                       # pietra: le macchie si assottigliano finche' bastano
                            k_=0
                            while n.sum()>FR_*den.sum() and k_<6: n=n&(np.roll(n,1,1) if k_%2 else np.roll(n,-1,1));k_+=1
                            buco|=n
                    break
                buco=n
        ten=pie&~buco;co=np.zeros(h,np.uint8);usa=[c for c in range(3,16) if (g==c).sum()>(.02 if c in (14,6) else .03)*pie.sum()]
        dv={c:min(D[1,c],D[2,c]) for c in usa};SEP=float(os.environ.get('SEP','.6'));CAM=float(os.environ.get('CAM','1200'))
        # colore di ogni riga: vicino all'originale, staccato dal terreno, e con pochi cambi (strada migliore dall'alto in basso)
        co_=np.zeros((h,len(usa)))
        for y in range(h):
            gg=g[y][ten[y]]
            for k,c in enumerate(usa): co_[y,k]=(D[gg,c]).sum()+SEP*len(gg)*max(0,420-dv[c])+(1e4*len(gg) if c==8 or (c in (3,4,15) and not sasso and h-y>4) else 0)
        T_=co_.copy();da=np.zeros((h,len(usa)),int)
        for y in range(1,h):
            b=T_[y-1].argmin();m=T_[y-1][b]+CAM
            for k in range(len(usa)): da[y,k]=k if T_[y-1,k]<=m else b;T_[y,k]+=min(T_[y-1,k],m)
        k=T_[-1].argmin()
        for y in range(h-1,-1,-1): co[y]=usa[k];k=da[y,k]
        if T==10 and o_==1:                             # case: tetto rosso, muri bianchi
            for y in range(h): co[y]=6 if (g[y]==6).sum()>.4*max(1,pie[y].sum()) else 5
        elif (T,o_) in MANO: co[:]=MANO[T,o_][0]
        elif rif is None: MOD[o_]=co.copy()
        elif o_ in MOD:
            rr=np.where(pie.any(1))[0];a_,b_=rr[0],rr[-1];co=np.array([MOD[o_][min(len(MOD[o_])-1,max(0,round((y-a_)/max(1,b_-a_)*(len(MOD[o_])-1))))] for y in range(h)],np.uint8)
        if 'FOGLIO' in os.environ and rif is None: print('T',T,'ogg',o_,'usa',{c:(RGB[c].astype(int).tolist(),int((g==c).sum()),int(min(D[1,c],D[2,c]))) for c in range(3,16) if (g==c).any()},'scelti',np.unique(co))
        r=[]
        for dx,dy,q in L:
            Y,X=dy-y0,dx-x0;m=np.zeros((16,16),bool);m[:]=ten[Y:Y+16,X:X+16]&(q>0);r.append((dx,dy,[(pk1(m),np.array([PP[co[Y+y]] if co[Y+y] and m[y].any() else 0 for y in range(16)],np.uint8))]))
        return r
    def pk1(b): return np.packbits(np.concatenate([b[:,:8],b[:,8:]]),axis=1).tobytes()
    def fissa(p2,q,am=None):
        """colori migliori per disegni gia' fatti (altra tinta)"""
        un=[np.unpackbits(np.frombuffer(p,np.uint8)).reshape(2,16,8) for p in p2];m=[np.concatenate([u[0],u[1]],1)>0 for u in un];co=np.zeros((len(p2),16),np.uint8)
        for y in range(16):
            if not (q[y]>0).any(): continue
            cl=m[0][y]*1+(m[1][y]*2 if len(m)>1 else 0);best=9e9
            for i in range(1,16):
                for j in (range(1,16) if len(m)>1 else [i]):
                    if am and not {i,j,i|j}<=am: continue
                    t=0
                    for x in range(16):
                        if cl[x]: t+=D[q[y,x],INV[(0,i,j,i|j)[cl[x]]]]
                        if t>=best: break
                    if t<best: best=t;co[y%16 if 0 else slice(None),y]=0;co[0,y]=i;co[-1,y]=j if len(m)>1 else i
        if len(m)>1: co[1]|=0x40
        return co
    Dp=D.copy();Dp[1:,[5,6,7,10,15,4,3]]+=3000*(IA is None)   # niente rossi, gialli o bianchi nelle palme
    def oggs(modo):
        VP=[]
        for o_,GG in enumerate((OGG,OGGB)):
            if (IA if o_==0 else IB) is not None: traforo(GG[-1],o_)
            for s,L in enumerate(GG):
                r=[]
                if (IA is not None and o_==0) or (IB is not None and o_==1 and T!=1):
                    VP.append(traforo(L,o_,1));continue
                for dx,dy,q in L:
                    solo=s<3 or o_==1 or (s in(3,4) and modo>0) or (s==6 and modo>3) or (s==7 and modo>5) or (IA is None and o_==0 and s>=5 and not (set(np.unique(q))&VERDI) and dy>-HS[s] and dy<-16)
                    r.append((dx,dy,[strato(q)] if solo else due(q,Dp if o_==0 else None)[0]))
                VP.append(r)
        sost=[]
        if modo>1: VP[5]=VP[6];sost.append(5)
        if modo>2: VP[8+5]=VP[8+6];sost.append(13)
        if modo>4: VP[8+3]=VP[8+4];VP[3]=VP[4];sost+=[11,3]
        return VP,sost
    # auto, Ferrari, fumo e frecce: disegni e colori uguali in tutte le tappe (si fanno con la 1), solo coi colori che non cambiano mai
    import pickle
    FISSI=[5,6,7,8,9,10,14,15];VFIS={PP[c] for c in FISSI};Df=D.copy();Df[:,[c for c in range(1,16) if c not in FISSI]]+=1e5
    def fascia(q):
        """uno strato, colore migliore di ogni riga tra quelli fissi"""
        pa=q>0;co=np.zeros(16,np.uint8)
        for y in range(16):
            z=q[y][q[y]>0]
            if len(z): co[y]=PP[min(FISSI,key=lambda c:D[z,c].sum())]
        return pk1(pa),co
    def registra(pat,L): 
        for dx,dy,v in L:
            for p,c in v:
                if p not in pat: pat.append(p)
    def voc(pat,L): return [(dx,dy,pat.index(p)*4,bytes(c)) for dx,dy,v in L for p,c in v]
    VA,SB,FRE,FF=pickle.load(open(G_C,'rb'));FRE=[(p,np.where(c==PP[5],PP[7],c).astype(np.uint8)) for p,c in FRE]      # auto, fumo, frecce, Ferrari: le stesse del turbo R (si rifanno con AUTO=1 T=1 dati_tr.py)
    exec(open('./msx2p/g15/alberi.py').read(),globals())
    def lista(*LL):
        p=[]
        for L in LL: registra(p,L)
        return p
    P45=lista(VA[0][4],VA[0][5]);P03=[p for p in lista(*VA[0][:4]) if p not in P45];P68=[p for p in lista(*VA[0][6:]) if p not in P45];PSB=lista([(0,0,v) for v in SB]);nF=52
    I0=1+len(P45);LIM=nF-len(PSB)-len(P68)-I0;print('fissi: 4-5',len(P45),'0-3',len(P03),'6-8',len(P68),'fumo',len(PSB),'posto per la tappa',LIM);assert LIM>=16
    def meno(VP):
        """oggetti vicini (7 e 15): se i disegni sono troppi, un solo strato dove si perde meno"""
        while 1:
            if len(lista(VP[7],VP[15]))<=LIM: return VP
            c=[]
            for o_ in (7,15):
                G=(OGG if o_==7 else OGGB)[7]
                for k,(dx,dy,v) in enumerate(VP[o_]):
                    if len(v)==2 and k<len(G) and (G[k][0],G[k][1])==(dx,dy):
                        q=G[k][2];n=np.unpackbits(np.frombuffer(v[1][0],np.uint8)).sum();c.append((n,o_,k,q))
            n,o_,k,q=min(c,key=lambda t:t[:3]);print('uno strato',o_,k,n);dx,dy,v=VP[o_][k];VP[o_]=VP[o_][:k]+[(dx,dy,[strato(q)])]+VP[o_][k+1:]
    import re as _r;VEC=eval(_r.search(r'palme (\[.*?\])',open('./msx2p/g15_v3_prima_sfuma/t_%d.log'%T).read()).group(1))
    vu=bytes(32)
    for modo in range(len(MODI)):
        VP,sost=modi(modo);PV=[p for p in lista(VP[7],VP[15]) if p not in P45]
        com=[vu]+P45+PV
        if T==1: com=com[:26]+[bytes([1,k]+[0]*30) for k in (26,27)]+com[26:]      # posti dei pali dell'arco (sema.asm)
        alto=list(com)
        for L in VP[:7]+VP[8:15]: registra(alto,L)
        ok1=len(alto)<=64-len(P03);alto=alto+[vu]*(64-len(P03)-len(alto))+P03
        ps=[vu]
        for L in VP: registra(ps,L)
        if T==1: ps=ps[:38]+[bytes([1,k]+[0]*30) for k in range(38,45)]+ps[38:]      # lettere dell'arco
        ok2=len(ps)<=60;ps=ps+[vu]*(60-len(ps))+lista([(0,0,FRE)])
        nv=sum(len(v) for L in VP for *_,v in L);nc=len({bytes(c) for v in FRE for c in [v[1]]}|{bytes(w[1]) for t in (0,1) for L in VA[t] for *_,v_ in L for w in v_}|{bytes(w[1]) for v_ in SB for w in v_}|{bytes(w[1]) for L in FF for *_,v_ in L for w in v_}|{bytes(w[1]) for L in VP for *_,v in L for w in v})
        nv=sum(len(v) for L in {id(L):L for L in VP}.values() for *_,v in L);ok3=nv<=62 and 0xC3C4+16*nc+16+6*nv<=0xD000
        ok4=len(com)+len(PSB)+len(P68)<=nF and (T==1 or len(com)<=33);print('prova',modo,sost,len({p for L in VP for *_,v in L for p,_ in v}),(ok1,len(alto)),(ok2,len(ps)),(ok3,nv,nc),(ok4,len(PV)))
        if ok1 and ok2 and ok3 and ok4: break
    if 'FOGLIO' in os.environ:
        def dis(L):
            im=np.zeros((130,130,3),np.uint8);im[:]=np.array(C[1])*255//7;im[65:]=np.array(C[2])*255//7;ix=np.zeros((130,130),int)
            for dx,dy,v in L:
                for k,(p_,c_) in enumerate(v):
                    u=np.unpackbits(np.frombuffer(p_,np.uint8)).reshape(2,16,8);m=np.concatenate([u[0],u[1]],1)>0
                    for y in range(16):
                        for x in range(16):
                            if m[y,x]: ix[120+dy+y,65+dx+x]|=int(c_[y])&15
            for y,x in zip(*np.nonzero(ix)): im[y,x]=np.array(C.get(INV[ix[y,x]],(7,0,7)))*255//7
            return im
        def ori(p):
            im=np.zeros((130,130,3),np.uint8);im[:]=np.array(C[1])*255//7;h,w=p.shape;y0,x0=120-h,65-w//2
            for y in range(h):
                for x in range(w):
                    if p[y,x] and 0<=y0+y<130 and 0<=x0+x<130: im[y0+y,x0+x]=np.array(C[p[y,x]])*255//7
            return im
        Image.fromarray(np.concatenate([np.concatenate([ori(PAL[k]) for k in (4,6,7)]+[ori(PALB[k]) for k in (4,6,7)],1),np.concatenate([dis(VP[k]) for k in (4,6,7,12,14,15)],1)])).resize((1560,520),0).save('./tmp/m2p/foglio_%d%s.png'%(T,os.environ['FOGLIO']))
        sys.exit()
    print('modo',modo,'alto',len(alto),'sopra',len(ps),'tappa',len(PV));assert ok1 and ok2 and ok3 and ok4,(ok1,ok2,ok3,nv,nc)
    lon=com+[vu]*(nF-len(PSB)-len(P68)-len(com))+P68+PSB;assert len(lon)==nF
    print('comuni',len(com),'alto',len(alto),'basso',len(lon),'palme',[sum(len(v) for *_,v in L) for L in VP],'auto',[sum(len(v) for *_,v in L) for L in VA[0]])
    assert len(alto)<=64
    assert len(ps)<=64 and len(alto)<=64;rs=[voc(ps,L) for L in VP]
    r0=[voc(alto,L) for L in VP];ra=[[voc(alto if s<6 else lon,L) for s,L in enumerate(VA[t])] for t in (0,1)]
    tav=[]
    for k in range(5):
        F=FF[k];pb=list(lon);registra(pb,F);assert len(pb)<=64,len(pb)
        # alla riga 99 il video legge per un attimo i disegni 56-57 come se fossero posti di sprite: li' niente byte 84-99
        ok=[p for p in pb[len(lon):] if not any(84<=p[z]<=99 for z in range(0,32,2))];re_=[p for p in pb[len(lon):] if p not in ok[:2]];n_=56-len(lon);print('puliti',len(ok));pb=pb[:len(lon)]+re_[:n_]+ok[:2]+re_[n_:]
        tav.append((pb,voc(pb,F)))
    # strada: riga i, mezza larghezza
    hw=np.array([4+.98*i for i in range(N)]);Z=np.array([4400/(i+4.3) for i in range(N)])
    import geom
    str_=np.zeros((2,N,512),np.uint8);x=np.arange(512)-255.5
    rn=np.random.default_rng(2)
    for f in range(2):
        for i in range(N):
            h,he,hp,ht=geom.forma(i,1);r=np.full(512,1 if f==0 else 2);ax=np.abs(x)
            r[ax<he]=6 if f==0 else 5;r[ax<h]=3 if f==0 else 4
            hb=h-max(1,int(round(h*.05)))
            if f==0: r[(ax>=hp)&(ax<hp+ht)]=5
            if i<5 : r[ax<he]=3
            if i<1: r[:]=1 if f==0 else 2
            str_[f,i]=[PP[c] for c in r]
    pag=[]
    for f in range(2):
        for m in range(2): q=str_[f,:,256*m:256*m+256];pag.append((q[:,0::2]<<4|q[:,1::2]).astype(np.uint8).tobytes())
    # cielo con le scritte
    scrivi('TIME',8,2,10);scrivi('67',48,2,5);scrivi('SPEED',152,2,10);scrivi('  0',200,2,5);scrivi('KM',228,2,10)
    import cruscotto;cif=b''
    for g in cruscotto.segni(classi.glifo):
        for r in range(12): cif+=bytes([(PP[g[r,q]]<<4|8|low[2+r,q&3]) if g[r,q] else (int(o[2+r,q&3])) for q in range(8)])
    cie=o[:,:256].tobytes()+o[:,256:].tobytes()
    # curve: 65 forme, spostamento in punti (+ base tabella)
    TB=0xD000   # tabella dei registri in RAM: 1024+1024
    u=(N-1-np.arange(N))/(N-1)
    cu=geom.curve(range(N),.25);cu=(lambda v:(np.diff(v,axis=1,prepend=0)&65535).astype('<u2').tobytes())(np.frombuffer(cu,'<u2').astype(int).reshape(65,N));   # differenze da una riga all'altra
    cu=cu[:33*224].ljust(8192,b'\0')+cu[32*224:]   # -32..0 | 0..32
    def reg(a,b): s_=263-(2*a+b-128);return (s_>>3)&63,7-(s_&7)
    r26=(bytes(reg(a,0)[0] for a in range(256))+bytes(reg(a,0)[1] for a in range(256))).ljust(1024,b'\0');r27=(bytes(reg(a,0)[1] for a in range(256))+bytes(reg(a,1)[1] for a in range(256))).ljust(1024,b'\0')
    big_=b''.join(p for p in (cie,pag[0],pag[1],pag[2],pag[3]))
    bn=lambda b:b+b'\0'*(-len(b)%8192)
    blob=[bn(cie),bn(pag[0]+pag[1]),bn(pag[2]+pag[3]),bn(cu)]
    PT=lambda p:b''.join(p).ljust(2048,b'\0')
    blob.append(bn(PT(ps)+b''.join(PT(t[0]) for t in tav)+r26+r27+PT(alto)))
    k=4;S='';Bk=''
    for n,b in zip(('BCIE','BSTA','BSTB','BCUR','BPAT'),blob): Bk+='%s equ %d\n'%(n,k);k+=len(b)//8192
    open(OUT+'banchi.bin','wb').write(b''.join(blob))
    # misure e posizioni delle palme
    alt=np.array([8+1.28*i for i in range(N)]);mis=[int(np.argmin([abs(a-h)*(1 if h<=a*1.15 else 2) for h in HS])) for a in alt]
    lar=.43*hw;misa=[int(np.argmin([abs(a-w) for w in WA])) for a in lar];misa=[m if m<7 else 8 if k_+101>=186 else 7 for k_,m in enumerate(misa)];corsia=np.round(hw*.62).astype(int)
    fuori=np.round(hw*1.2+8).astype(int)
    zi=[0]*256
    for q in range(256):
        z=q*4+2;zi[q]=int(min(N-1,max(0,round(4400/z-4.3)))) if z>38 else 255
    # riga 99 (vedi cuci_99.asm): per ogni riga del piede il tratto pieno piu' lungo dell'oggetto e il suo colore
    t9=[]
    for o_ in (0,1):
        for c_ in range(60):
            q=np.zeros(160,int);ri=-c_-1
            for dx,dy,v in VP[o_*8+mis[c_]]:
                if dy<=ri<dy+16:
                    if dy==-14: continue
                    for p,co in v:
                        u=np.unpackbits(np.frombuffer(p,np.uint8)).reshape(2,16,8);m_=np.concatenate([u[0],u[1]],1)[ri-dy]>0;q[80+dx:96+dx]|=np.where(m_,int(co[ri-dy])&15,0)
            be=(0,0);x_=0
            while x_<160:
                if q[x_]:
                    y_=x_
                    while y_<159 and q[y_+1:y_+3].any(): y_+=1
                    while not q[y_]: y_-=1
                    if y_+1-x_>be[0]: be=(y_+1-x_,x_)
                    x_=y_+1
                else: x_+=1
            n_,x_=be
            if n_<3: t9+=[0,0];continue
            v,k=np.unique(q[x_:x_+n_][q[x_:x_+n_]>0],return_counts=True);l4=max(1,min(15,int(round(n_/4))));t9+=[(x_-80+(n_-4*l4)//2)&255,l4<<4|int(v[k.argmax()])]
    open(OUT+'cuci.asm','w').write(B('T99',t9)+'T99P: db %d\n'%(PP[1]*17))
    S+=B('ZIR',zi)+B('ZST',[int(z)&255 for z in Z])+B('MIS',mis)+W('FUO',fuori)+B('MISA',misa)+B('CORS',corsia)
    def voci(L):
        b=b''
        for dx,dy,p,c in L: b+=bytes([dx&255,dy&255,p])+CO(c)
        return bytes([len(L)])+b
    cols=[]
    for v in FRE+[w for t in (0,1) for L in VA[t] for *_,v_ in L for w in v_]+[w for v_ in SB for w in v_]+[w for L in FF for *_,v_ in L for w in v_]:
        if bytes(v[1]) not in cols: cols.append(bytes(v[1]))
    NFIS=len(cols)
    def CO(c):
        if c not in cols: cols.append(c)
        return b'@@'
    def unici(f,RR):
        """liste uguali: una volta sola, con piu' nomi"""
        d={};o=''
        for k,L in enumerate(RR): d.setdefault(repr([(a,b,c_,bytes(e)) for a,b,c_,e in L]),[]).append(k)
        for v in d.values(): o+=''.join('%s:\n'%(f%k) for k in v[:-1])+el(f%v[-1],RR[v[-1]])
        return o
    def el(n,L):
        t='%s: db %d\n'%(n,len(L))
        for dx,dy,p,c in L: CO(c);t+='        db %d,%d,%d,0\n        dw COL+%d\n'%(dy&255,dx&255,p,16*cols.index(c))
        return t
    T1h='OGT: dw '+','.join('lg%d'%k for k in range(16))+'\nFRECCE: db %d,%d\n        dw COL+%d\n'%(ps.index(FRE[0][0])*4,ps.index(FRE[1][0])*4,16*(CO(bytes(FRE[0][1])) and cols.index(bytes(FRE[0][1]))));T1=unici('lg%d',rs)
    t0='OGB: dw '+','.join('lb%d'%k for k in range(16))+'\n'+'OGA: dw '+','.join('lc%d_%d'%(t,k) for t in (0,1) for k in range(9))+'\n'+'AUTO: dw '+','.join('la%d'%k for k in range(5))+'\nFUMI:\n'
    def vf(y,x,k): p,c=SB[k][0];return (x,y,lon.index(p)*4,bytes(c))
    for y1,x1,k1,y2,x2,k2 in ((192,93,0,191,148,1),(191,91,1,192,150,0),(190,92,0,190,149,0),(191,89,1,190,151,1)):
        for z in (vf(y1,x1,k1),vf(y2,x2,k2)): t0+=el('XX',[z]).split('\n',1)[1]
    import re as _re
    m_=dict(l.split(None,2)[::2] for l in open('./msx1/g15/dat.asm') if ' equ ' in l and l.split()[0]=='BTAP');bt=int(m_['BTAP'])
    b_=open('./msx1/g15/OUTRUN1.ROM','rb').read()[(bt+T-1)*8192:][:8192];w_=lambda o:b_[o]|b_[o+1]<<8
    p_=w_(6)-0x8000;LEN,ZF=w_(12),w_(14);cv=[];q_=0
    while len(cv)<136:
        while w_(p_)<=q_: p_+=4
        c_=b_[p_+2];c_=0 if c_==127 else c_-256 if c_>127 else c_;cv.append(c_ if q_<(ZF or LEN) else 0);q_+=256
    ob=[];o_=w_(8)-0x8000
    for i in range(272):
        v=b_[o_+i];k=(v&7)-1;l=v>>4
        if k not in (0,1,2): ob.append(0);continue
        if T==1: k=1 if k==2 else 0
        elif k==(2 if SCELTA[T][0]=='P' else SCELTA[T][0]): k=0
        elif k==SCELTA[T][1]: k=1
        else: k=(i//3)&1
        ob.append((1+k)|l<<4)
    t0+=B('CURVE',[c&255 for c in cv])+B('OBT',ob)+'LUN: dw %d\nZFO: dw %d\nTPIU: db %d\n'%(LEN,ZF,b_[17])
    pa=b''
    for i in range(16):
        c=C.get(INV[i],(0,0,0)) if i else (0,0,0);pa+=bytes([c[0]<<4|c[2],c[1]])
    t0+=B('PALT',pa)
    T2=t0+''.join(el('lc%d_%d'%(t,k),ra[t][k]) for t in (0,1) for k in range(9))+''.join(el('la%d'%k,[(a+128,b+208,p,c) for a,b,p,c in tav[k][1]]) for k in range(5))+unici('lb%d',r0)
    print('colori fissi',NFIS);S+=T1h+B('COL',b''.join(cols))+T1;open(OUT+'dati.asm','w').write(S);open(OUT+'dat2.asm','w').write(T2);S=B('CIF',cif)
    pa=b''
    for i in range(16):
        c=C.get(INV[i],(0,0,0)) if i else (0,0,0);pa+=bytes([c[0]<<4|c[2],c[1]])
    S+=B('PALE',pa)+'NERO equ %d\n'%PP[8]
    open(OUT+'banchi.asm','w').write(Bk);open(OUT+'datr.asm','w').write(S);print('colori',len(cols),'banchi',k,'dati',len(S))
