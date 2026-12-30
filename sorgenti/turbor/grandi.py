# eseguito dentro dati_t (spazio dei nomi globale): misure piccole fisse e oggetti grandi
SC=1.27;NP=112
hwN=np.array([4+.98*i for i in range(NP)]);altN=np.array([SC*(8+1.28*i) for i in range(NP)])
HB=[31,36,41,47,54,61,69,78,88]
CB=next(i for i in range(NP) if altN[i]>=31)          # da qui in poi sono grandi
HP=[int(x) for x in os.environ.get('HP','9 15 25').split()]
MISN=[int(np.argmin([abs(a-h)*(1 if h<=a*1.15 else 2) for h in HP])) for a in altN]
FUON=np.round(hwN*1.5+8+np.maximum(0,np.arange(NP)-40)*1.1).astype(int)
CMAX=72
if IA is None:
    G4=arte.palma(620,600,3,R=195,cy=.33,pend=.10,n=13);G4=G4.crop(G4.getbbox())
def tronco_scuro(im,modo):
    """il tronco della palma: gli anelli chiari sembravano buchi . 1 = macchie scure, 2 = mezzi anelli scuri dal lato in ombra"""
    a=np.asarray(im.convert('RGBA')).copy();v=a.astype(int);h,w=v.shape[:2];Y=np.arange(h)[:,None]
    t=(v[...,3]>128)&(v[...,0]>v[...,1]+8)&(v[...,0]>v[...,2]+15);lu=v[...,:3]@np.array([.3,.59,.11]);sc=tuple(int(x) for x in RGB[8]);br=(150,78,40)
    tr=t&(Y>h*.235);ch=tr&(lu>150);fascia=ch.any(1)            # righe degli anelli chiari
    a[tr,:3]=br
    if modo==1:
        s=tr&(lu>118)&fascia[:,None]
    else:
        xs=np.arange(w)[None];n=np.maximum(1,tr.sum(1));cx=(tr*xs).sum(1)/n;s=tr&fascia[:,None]&(xs>(cx-n*.12)[:,None])
    a[s,:3]=sc
    k=t&(Y<=h*.235);a[k,:3]=(118,60,34);return Image.fromarray(a,'RGBA')
TRONCO=int(os.environ.get('TRONCO','2'))
BRUNE=((3,0),(3,1),(4,1),(7,1))
def bruno(im):
    """rocce del colore di quelle all'orizzonte"""
    a=np.asarray(im.convert('RGBA')).astype(float).copy();l=a[...,:3]@np.array([.3,.59,.11]);k=a[...,3]>200;lo,hi=np.percentile(l[k],[3,97]);t=np.clip((l-lo)/max(1,hi-lo),0,1)
    P=np.array([[52,34,34],[146,73,36],[178,104,66],[250,150,112]],float);x=t*3;i=np.minimum(2,x.astype(int));f=(x-i)[...,None];a[...,:3]=P[i]*(1-f)+P[i+1]*f
    return Image.fromarray(a.clip(0,255).astype(np.uint8),'RGBA')
def senza_ombra(im):
    a=np.asarray(im.convert('RGBA')).astype(int).copy();h=a.shape[0];y=int(h*.93);b=a[y:];g=(abs(b[...,0]-b[...,1])<14)&(abs(b[...,1]-b[...,2])<14)&(b[...,0]>95)&(b[...,0]<200);b[g,3]=0
    z=Image.fromarray(a.astype(np.uint8),'RGBA');return z.crop(z.getbbox())
if IA is None:                                          # palma: niente ombra ai piedi, resta il tronco
    a_=np.asarray(G4).copy();h_=a_.shape[0];y_=int(h_*.955);r_=np.flatnonzero(a_[int(h_*.90),:,3]>128);a_[y_:]=0;G4=Image.fromarray(a_,'RGBA');G4=G4.crop(G4.getbbox())
    if TRONCO: G4=tronco_scuro(G4,TRONCO)
else: IA=(senza_ombra(IA[0]),IA[1],IA[2])
if not T==1: IB=(senza_ombra(IB[0]),IB[1],IB[2])
if (T,0) in BRUNE: IA=(bruno(IA[0]),IA[1],IA[2])
if (T,1) in BRUNE: IB=(bruno(IB[0]),IB[1],IB[2])
exec(open('./msxtr/colora.py').read(),globals())
def quadro(m16): return pk1(m16)
def fai_misura(q,hs,cw,ch,K,Kb,omb,solo=False):
    """-> (forma, voci davanti, voci di base): (dx,dy,disegno,colori) ancorate a terra al centro"""
    im,h0=(G4,112) if q is None else (q[0],q[2])
    global LIMB;LIMB=0.                                  # niente buchi: si vede il prato e l'oggetto sembra bucato 
    h=hs*min(1.,h0/112*(1. if h0>60 else 1.25));w=h*im.width/im.height;f=min(1,cw/w,ch/h);w,h=max(3,int(round(w*f))),max(4,int(round(h*f)))
    if omb: usa=[5,6,8,14,15];ub=[5,6,8]
    elif q is None: usa=[8,11,12,13,14] if TRONCO else [8,10,11,12,13,14];ub=[11,12,13,14];LIMB=0. if TRONCO else LIMB
    else:
        a=np.asarray(im.convert('RGBA')).astype(float);z=a[a[...,3]>200][:,:3];gr=((z.max(1)-z.min(1))<40).mean()>.35
        k_=(T,0 if q is IA else 1)
        usa=[5,6,7,8,9,10,11,12,13,14]+([3,4,15] if k_ in ((13,0),(13,1),(10,1)) else [])
        if k_ in BRUNE: usa=[9,13,14]+([12] if T==3 else [10] if T==4 else [])          # rocce: niente grigi azzurri, sullo schermo vero sono blu
        iz=arte.lab(z[::7]);vq=(((iz[:,None]-arte.lab(RGB[usa])[None])**2)*np.array([1.,1.6,1.6])).sum(-1).argmin(1);qu=[(vq==k).mean() for k in range(len(usa))]
        ub=[c for k,c in enumerate(usa) if qu[k]>.1 or (c==14 and k_[1]==0)] or [usa[int(np.argmax(qu))]]        # la base solo coi colori principali, davanti anche gli altri
        usa=[c for k,c in enumerate(usa) if qu[k]>(.03 if c>=11 or k_[0] in (1,10,13) else .08)]
        usa=sorted(set(usa)|set(ub))
        if k_==(10,1): ub=[5,6]
        if T==13: ub=[c for c in ub if c not in (3,4,15)]
        if T==12: usa=[c for c in usa if c!=14];ub=[c for c in ub if c!=14]
        if k_ in ((5,1),(14,1)): usa=ub=[c for c in usa if c in (12,13)]+[c for c in (9,10) if T==5 and K]
        if k_==(5,0): usa=[c for c in usa if c!=8]
    CASA=q is not None and (T,0 if q is IA else 1)==(10,1);m,base,ex=pezzi(im,w,h,K,CAM=.0045 if q is not None else .0012,usa=usa,ubase=ub,Kb=Kb,fissa=[6 if y<.36*h else 5 for y in range(h)] if CASA else None);ax=int(round(w*.5));B_=[]
    for y1 in range(h,0,-16):
        y0=y1-16;z=np.zeros((16,w),bool);z[max(0,-y0):]=m[max(0,y0):y1];xs=np.flatnonzero(z.any(0))
        if not len(xs): continue
        cc=np.zeros(16,np.uint8)
        for y in range(16):
            if y0+y>=0: cc[y]=PP[base[y0+y]]
        x0=xs[0]
        while x0<=xs[-1]:
            t=np.zeros((16,16),bool);v=z[:,x0:x0+16];t[:,:v.shape[1]]=v
            if t.any(): B_.append((x0-ax,y0-h,pk1(t),bytes(cc)))
            x0+=16
    X_=[]
    for f_,y0,x,mm,c in ex:
        t=np.zeros((16,16),bool);cc=np.zeros(16,np.uint8);o_y=16-mm.shape[0];t[o_y:,:mm.shape[1]]=mm
        for y in range(mm.shape[0]): cc[o_y+y]=PP[c[y]] if mm[y].any() else 0
        X_.append((x-ax,h-16*f_-16-h,pk1(t),bytes(cc)))
    if not solo and not omb:
        q_=np.flatnonzero(m[-3:].any(0));B_+=ombra(w,len(q_) and q_[-1]-q_[0]+1)
    return (h,w),X_,B_
def colore_ombra():
    """dalla tavolozza: il piu' vicino al terreno scurito"""
    t=(RGB[1]+RGB[2])/2;b=arte.lab(t*.58);L=arte.lab(RGB);d=((L-b)**2*np.array([1.,2.,2.])).sum(-1);v=arte.lab(RGB[2])
    for k in range(16):
        if k in (0,1,2) or L[k][0]>v[0]-.05: d[k]=9
    return int(d.argmin())
OMB=colore_ombra();print('COLORI',C);print('ombra',OMB,C[OMB],'terreno',C[1],C[2])
def ombra(w,m_base):
    """macchia piatta ai piedi, dietro a tutto"""
    if m_base>.45*w: return []
    W=22 if w<30 else 32 if w<46 else 46;al=4 if w<30 else 5 if w<46 else 6;n=2 if W<=32 else 3
    y,x=np.mgrid[0:16,0:16*n]+.5;g=((x-8*n-.0)/(W/2))**2+((y-(15.5-al/2))/(al/2))**2<=1
    co=np.array([PP[OMB] if g[t].any() else 0 for t in range(16)],np.uint8)
    return [(16*k-8*n+(2 if W>30 else 1),-14,pk1(g[:,16*k:16*k+16]),bytes(co)) for k in range(n)]
TAGN=40;KC=2;CPIC=27                                      # i piccoli restano in vista fino a qui, se manca la misura di mezzo
def SETF(k,cwb=64): return [(33,32,0,0,13,20,1),((38 if T==1 else 42),32,0,0,15,28,1),(54,48,KC,KC,22,40,0),(72,cwb,KC,KC,31,40,0),(88,cwb,KC,k,38,64,0)]
# misura, larghezza massima, davanti, davanti nelle due file basse, righe possibili (dalla prima all'ultima), zona
MAPG=[[1]*NP,[1]*NP]
def ordina(x_,b_):
    """se manca posto si tolgono dal principio: luci, poi ombra, poi i tre pezzetti piu' piccoli del corpo"""
    c=sorted([v for v in b_ if v[1]!=-14],key=lambda v:sum(bin(q).count('1') for q in v[2]));return sorted(x_,key=lambda v:v[1])+[v for v in b_ if v[1]==-14]+c[:3]+sorted(c[3:],key=lambda v:v[1])
FMAX=int(os.environ.get('FMAX',{1:'15',5:'19',14:'19'}.get(T,'17')))
def largo(q):
    """pieno fino a terra: a 64 punti mangerebbe tutti gli sprite della riga"""
    a=np.asarray(q[0].convert('RGBA'))[...,3]>128;h=a.shape[0];return a[int(h*.6):int(h*.95)].mean()>.6
for ka,kb_ in ((KC,KC),(0,KC),(KC,0),(0,1),(1,0),(0,0)) if T not in (3,5,12,14) else ((KC,KC),(KC,0),(1,0),(0,0)):
    SETT=[SETF(ka,48 if IA is not None and largo(IA) else 64),SETF(kb_,48 if IB is not None and largo(IB) else 64)]
    if IA is not None and largo(IA): SETT[0]=[(a_,b_,min(1,c_),min(1,d_))+z_ for a_,b_,c_,d_,*z in SETT[0] for z_ in [tuple(z)]]   # rocce larghe: 3+1 sprite per riga, cosi' c'e' posto per il secondo oggetto e le auto
    MI=[[fai_misura(q,hs,cw,99,K,Kb,T==1 and o_==1) for hs,cw,K,Kb,*_ in SETT[o_]] for o_,q in enumerate((IA,IB))]
    fis=[]
    for o_ in (0,1):
        for (hs,cw,K,Kb,c0,c1,zo),(f_,x_,b_) in zip(SETT[o_],MI[o_]):
            for dx,dy,p,c in x_+b_:
                if c1+dy+16>TAGN and p not in fis: fis.append(p)
    if len(fis)<=FMAX: break
SET=SETT[0];print('bassi',ka,kb_)
print('fissi',len(fis),'liberi',nF-len(PSB)-len(P68)-len(set(P45)|set(fis))-1)
vu=bytes(32)
FISP=[p for p in fis if p not in P45]
VP0,_s=oggs(0)
NH=len(HP)
for o_,q in enumerate((IA,IB)):                         # anche i piccoli: pieni, un colore a riga
    for k in range(4): VP0[o_*8+k]=[(dx,dy,[(p,np.frombuffer(c,np.uint8))]) for dx,dy,p,c in fai_misura(q,HP[min(k,NH-1)],48,99,0,0,T==1 and o_==1,True)[2]]
com=[vu]+P45+FISP
def usate(o_,k): return [c for c in range(CPIC) if MISN[c]==k]
VS=[];VG=[]                                             # sopra e sotto: solo i pezzi che possono servire
for n,L in enumerate(VP0):
    o_,k=n//8,n%8;cs=usate(o_,k)
    VS.append([v for v in L if any(c+v[1]<0 for c in cs)]);VG.append([v for v in L if any(c+v[1]>=-15 for c in cs)])
alto=list(com)
vg=list(alto)
for L in VG: registra(vg,L)
vg=vg[len(alto):]
if T==1: k_=26-len(alto);alto=(alto+vg[:k_]+[vu]*26)[:26]+[vu]*2+vg[k_:]   # 26 e 27: i pali dell'arco di partenza
else: alto+=vg
NDS=len(alto)
ps=[vu]
for L in VS: registra(ps,L)
NUS=len(ps);assert NUS<=37,NUS
ps=ps+[vu]*(48-len(ps))+[bytes([217]*32)]*8+[vu]*4+lista([(0,0,FRE)])
PV=FISP;modo=0;VP=[[(a,b,[c]) for a,b,*c in x_+b_] for o_ in (0,1) for f_,x_,b_ in MI[o_]]
print('modo',modo,'fissi',len(FISP),'alto',NDS,'sopra',NUS);assert NDS<=36,NDS
assert len(com)<=nF-len(PSB)-len(P68),(len(com),nF-len(PSB)-len(P68))
lon=com+[vu]*(nF-len(PSB)-len(P68)-len(com))+P68+PSB;assert len(lon)==nF
alto=alto+[vu]*(51-len(alto))+P03+[vu]*8;assert len(P03)==5 and len(alto)==64
# ---- libreria per la RAM: vedi grandi.asm
import struct
LIB=0x8D00
FU=list(range(NUS,48))+list(range(56,60));FD=list(range(NDS,51))
def usi(o_,i):
    """per ogni voce: serve sopra?, serve sotto (non fissa)?"""
    hs,cw,K,Kb,c0,c1,zo=SET[i];f_,x_,b_=MI[o_][i];r=ordina(x_,b_);u=[];d=[];X=[]
    for v in r:
        t0=c0+99+v[1];t1=c1+99+v[1];X.append(v[2] in com)
        u.append(t0<99);d.append(not X[-1] and t1>=84 and t0<125)
    return r,u,d,X
U_={(o_,i):usi(o_,i) for o_ in (0,1) for i in range(5)}
nu=lambda o_,i:len({U_[o_,i][0][k][2] for k in range(len(U_[o_,i][0])) if U_[o_,i][1][k]})
nd=lambda o_,i:len({U_[o_,i][0][k][2] for k in range(len(U_[o_,i][0])) if U_[o_,i][2][k]})
au=max(nu(o_,i) for o_ in (0,1) for i in (2,3,4));ad=max(nd(o_,i) for o_ in (0,1) for i in (2,3,4))
print('posti sopra',len(FU),'usa',au,'giu',len(FD),'usa',ad,[(o_,SET[i][0],MI[o_][i][0],nu(o_,i),nd(o_,i)) for o_ in (0,1) for i in range(5)])
assert au<=len(FU) and ad<=len(FD),'posti'
lb_=bytearray([PP[1]*17,0,0,0])+bytearray(32);zero=len(lb_);lb_+=bytes(8);dirr=len(lb_);lb_+=bytes(32)   # +0 colore del prato all'orizzonte; +44 righe
for o_ in (0,1):
    for i in range(8):
        struct.pack_into('<H',lb_,4+2*(o_*8+i),LIB+zero)
        if i>4: continue
        r,u,d,X=U_[o_,i];zb=SET[i][6];pu=FU[max(nu(0,i+3),nu(1,i+3)):] if zb else FU;pd=FD[max(nd(0,i+3),nd(1,i+3)):] if zb else FD   # 33 sta col 72, 42 con l'88
        if zb and (nu(o_,i)>len(pu) or nd(o_,i)>len(pd)):   # ci sta senza l'ombra?
            MI[o_][i]=(MI[o_][i][0],MI[o_][i][1],[v for v in MI[o_][i][2] if v[1]!=-14]);r,u,d,X=U_[o_,i]=usi(o_,i)
        if nu(o_,i)>len(pu) or nd(o_,i)>len(pd): print('SENZA',o_,SET[i][0],nu(o_,i),len(pu),nd(o_,i),len(pd));continue
        while (LIB+len(lb_))%256>248: lb_+=b'\0'
        h=len(lb_);struct.pack_into('<H',lb_,4+2*(o_*8+i),LIB+h)
        cu=[];pat=[];su={};gi={}
        for (dx,dy,p,c),a,b in zip(r,u,d):
            if c not in cu: cu.append(c)
            if a and p not in su: su[p]=pu[len(su)]
            if b and p not in gi: gi[p]=pd[len(gi)]
            if (a or b) and p not in pat: pat.append(p)
        assert len(cu)<=31 and len(r)<=40,(len(cu),len(r))
        lb_+=bytes(8)
        nf_=len(MI[o_][i][1])
        for j_,((dx,dy,p,c),a,b,x) in enumerate(zip(r,u,d,X)):
            sd=com.index(p)*4|1 if x else gi[p]*4 if b else 255
            lb_+=bytes([dx&255,dy&255,cu.index(c)*8|(j_>=nf_ and dy!=-14),su[p]*4 if a else 255,sd])
        for c in cu: lb_+=c
        lu=len(lb_);pb=lu+3*(len(su)+len(gi))
        for z in (su,gi):
            for p,q_ in z.items(): lb_+=bytes([q_])+struct.pack('<H',LIB+pb+32*pat.index(p))
        for p in pat: lb_+=p
        struct.pack_into('<BBBHBH',lb_,h,len(r),len(cu),len(su),LIB+lu,len(gi),LIB+lu+3*len(su))
def righe(v_):
    """per ogni riga del disegno il tratto pieno piu' lungo e il suo colore: tappa la riga 99, dove gli sprite non ci sono"""
    im=np.full((112,160),-1)
    for dx,dy,p,c in v_[::-1]:
        if dy==-14: continue
        u=np.unpackbits(np.frombuffer(p,np.uint8)).reshape(2,16,8);m=np.concatenate([u[0],u[1]],1)>0
        for y in range(16):
            for x in range(16):
                if m[y,x] and 0<=112+dy+y<112 and 0<=80+dx+x<160: im[112+dy+y,80+dx+x]=c[y]&15
    ys=np.flatnonzero((im>=0).any(1));h=112-ys[0];o=bytes([h])
    for y in range(112-h,112):
        q=im[y]>=0;be=(0,0,0);x=0
        for x0 in np.flatnonzero(q):            # si saltano i buchi fino a 2 punti
            if x0<x: continue
            x1=x0
            while x1<159 and q[x1+1:x1+4].any(): x1+=1
            while not q[x1]: x1-=1
            x=x1+1;n_=int(q[x0:x].sum())
            if n_>be[0]: be=(n_,int(x0),int(x))
        n_,x0,x1=be
        if n_<2: o+=bytes(3);continue
        v,k=np.unique(im[y,x0:x1][im[y,x0:x1]>=0],return_counts=True);o+=bytes([(x0-80)&255,x1-x0,int(v[k.argmax()])*17])
    return o
for o_ in (0,1):
    for i in range(8):
        v_=U_[o_,i][0] if i<5 else [(v[0],v[1],v[2][0][0],bytes(v[2][0][1])) for v in VP0[o_*8+min(i-5,NH-1)]]
        struct.pack_into('<H',lb_,dirr+2*(o_*8+i),LIB+len(lb_));lb_+=righe(v_)
print('libreria',len(lb_),'byte');assert len(lb_)<=0x3000
open(OUT+'grandi.bin','wb').write(lb_)
if 'FOGLIO' in os.environ:
    im=np.zeros((130,1160,3),np.uint8);im[:]=np.array(C[1])*255//7
    for y in range(30,130,24): im[y:y+12]=np.array(C[2])*255//7
    im[:30]=(120,180,230);x0=30
    for o_ in (0,1):
        for i in (5,6,7,0,1,2,3,4):
            v_=U_[o_,i][0] if i<5 else [(v[0],v[1],v[2][0][0],bytes(v[2][0][1])) for v in VP0[o_*8+min(i-5,NH-1)]]
            x0+=16 if i>4 else 28
            for dx,dy,p,c in v_[::-1]:
                u=np.unpackbits(np.frombuffer(p,np.uint8)).reshape(2,16,8);m=np.concatenate([u[0],u[1]],1)>0
                for y in range(16):
                    for x in range(16):
                        if m[y,x] and 0<=125+dy+y<130 and 0<=x0+dx+x<1160: im[125+dy+y,x0+dx+x]=np.array(C.get(INV[c[y]&15],(7,0,7)))*255//7
            x0+=16 if i>4 else 40 if i>1 else 28
    Image.fromarray(im).save('./tmp/m2p/fg_%d%s.png'%(T,os.environ.get('NOMEF','')))
    Image.fromarray(im).resize((2000,260),0).save('./tmp/m2p/gr_%d.png'%T)
