# alberi, sassi, case della MSX2 e MSX2+: sagoma piena, un colore per riga; luci = sprite CC=1 sopra UN quadro del corpo, dopo di lui nell'elenco:
# i colori si sommano (OR), e se mancano posti (32 in tutto, 8 per riga) spariscono le luci, mai il corpo. Nessun conto in piu' per lo Z80.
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
def prep(q,hs,cw,ch,omb,K=1):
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
    return im,w,h,usa,ub
def colore_ombra():
    """dalla tavolozza: il piu' vicino al terreno scurito"""
    t=(RGB[1]+RGB[2])/2;b=arte.lab(t*.58);L=arte.lab(RGB);d=((L-b)**2*np.array([1.,2.,2.])).sum(-1);v=arte.lab(RGB[2])
    for k in range(16):
        if k in (0,1,2) or L[k][0]>v[0]-.05: d[k]=9
    return int(d.argmin())
OMB=colore_ombra();print('COLORI',C);print('ombra',OMB,C[OMB],'terreno',C[1],C[2])

PIOLI=[]
def misura_or(q,hs,cw,luci,om,omb=False):
    """-> [(dx,dy,[(disegno,colori)])]: prima il corpo, poi le luci (CC=1, libere, anche a cavallo di due quadri), poi l'ombra. luci = quante per fila di 16"""
    cap=luci//10 or 99;luci%=10      # 2+10*n: due per fila, ma solo le n migliori
    im,w,h,usa,ub=prep(q,hs,cw,200,omb);k_=(T,0 if q is IA else 1);CASA=q is not None and k_==(10,1)
    if omb: ub=[5,8];usa=[5,6,8]
    elif k_ in BRUNE and q is not None: usa=[11,13,14];ub=[14]
    elif not CASA: usa=[c for c in usa if c not in (1,2,3,4,7,9,15) and not (c==11 and T in (4,7))];ub=[c for c in ub if c in usa] or usa[:1]      # i colori del paesaggio cambiano sopra l'orizzonte (MSX2)
    if CASA: usa=[5,6,7,8,15]
    Q,m=ridotto(im,w,h);Li=arte.lab(Q);LP=arte.lab(RGB);W_=np.array([1.,1.3,1.3]);ax=int(round(w*.5));E=(((Li[:,:,None]-LP[None,None])**2)*W_).sum(-1)
    ok=set(usa)|set(ub);IN=np.array(INV)
    # base e luci scelte insieme: costo di un colore = meta' da solo, meta' col meglio che si ottiene sommandogli un altro numero
    US=sorted(set(ub) if (CASA or omb) else ok-{5,6,7,15,1,2} if k_ not in BRUNE else [14,13]);co_=np.zeros((h,len(US)));PES=.45 if luci else 1.
    for n,c in enumerate(US):
        solo_=np.where(m,E[:,:,c],0).sum(1);ra=[k for k in ok if PP[k]|PP[c]==PP[k]]
        best=np.minimum.reduce([(np.where(m,np.minimum(E[:,:,c],E[:,:,k]),0)).sum(1) for k in ra]);co_[:,n]=PES*solo_+(1-PES)*best+(0 if c in ub or luci else .3)*m.any(1)
    pen=(.0045 if q is not None else .0012)*np.maximum(8,m.sum(1))*3;T_=co_.copy();da=np.zeros((h,len(US)),int)
    for y in range(1,h):
        b=T_[y-1].argmin()
        for k in range(len(US)):
            if T_[y-1,k]<=T_[y-1][b]+pen[y]: da[y,k]=k;T_[y,k]+=T_[y-1,k]
            else: da[y,k]=b;T_[y,k]+=T_[y-1][b]+pen[y]
    k=T_[-1].argmin();base=[0]*h
    for y in range(h-1,-1,-1): base[y]=US[k];k=da[y,k]
    if CASA: base=[6 if y<.36*h else 5 for y in range(h)]
    if q is None and not omb:      # palma: nelle righe color tronco si tiene solo il tronco, non le punte delle foglie (sembravano puntini staccati)
        br=[y for y in range(h) if base[y]==14 and m[y].any()]
        if br:
            fo=np.flatnonzero(m[br[-1]]);cx=fo.mean()
            for y in reversed(br):
                xs=np.flatnonzero(m[y]);g=np.split(xs,np.flatnonzero(np.diff(xs)>1)+1);b_=min(g,key=lambda v:0 if v[0]-1<=cx<=v[-1]+1 else min(abs(v[0]-cx),abs(v[-1]-cx)))
                for v in g:
                    if v is not b_: m[y,v]=False
                cx=b_.mean()
            from scipy.ndimage import label as _lab
            q_,n_=_lab(m,np.ones((3,3)))
            for k in range(1,n_+1):
                if (q_==k).sum()<7: m[q_==k]=False
    cur=np.array([PP[c] for c in base])[:,None].repeat(w,1)                   # numero di colore di ogni punto, adesso
    fila={}
    for f_,y1 in enumerate(range(h,0,-16)):
        y0=y1-16;z=np.zeros((16,w),bool);z[max(0,-y0):]=m[max(0,y0):y1];xs=np.flatnonzero(z.any(0))
        if not len(xs) or (y0<0 and z.sum()<5): continue
        cc=np.array([PP[base[y0+y]] if y0+y>=0 and z[y].any() else 0 for y in range(16)],np.uint8);x0=xs[0];rig=[]
        while x0<=xs[-1]:
            t=np.zeros((16,16),bool);v=z[:,x0:x0+16];t[:,:v.shape[1]]=v
            if t.any(): rig.append((x0-ax,y0-h,t,cc))
            x0+=16
        # luci: la finestra di 16 punti dove si guadagna di piu', un colore da sommare per riga
        lu=[]
        for _ in range(luci):
            be=(.02,)
            for x in range(0,max(1,w-15)):
                g=0;mm=np.zeros((16,16),bool);cj=np.zeros(16,np.uint8);xe=min(w,x+16)
                for y in range(16):
                    if y0+y<0 or not z[y,x:xe].any(): continue
                    c0=cur[y0+y,x:xe];e0=E[y0+y,np.arange(x,xe),IN[c0]];b=(0,)
                    for j_ in range(1,16):
                        c1=c0|j_
                        gg=np.where(z[y,x:xe]&(c1!=c0)&np.isin(IN[c1],list(ok)),e0-E[y0+y,np.arange(x,xe),IN[c1]]-.0006,0).clip(0);t_=gg.sum()
                        if t_>b[0]: b=(t_,j_,gg>0)
                    if b[0]>0: g+=b[0];cj[y]=b[1];mm[y,:xe-x]=b[2]
                if g>be[0]: be=(g,x,mm,cj)
            if len(be)<2: break
            g,x,mm,cj=be;vv=np.pad(mm,1).astype(int);mm=mm&((vv[:-2,1:-1]+vv[2:,1:-1]+vv[1:-1,:-2]+vv[1:-1,2:])>0);cj=np.where(mm.any(1),cj,0).astype(np.uint8)
            if mm.sum()<5: break
            xe=min(w,x+16)
            for y in range(max(0,-y0),16): cur[y0+y,x:xe]|=np.where(mm[y,:xe-x],cj[y],0)
            lu.append((g,x-ax,y0-h,mm,cj))
        fila[f_]=(rig,lu)
    tot=sorted((l[0] for r_,lu in fila.values() for l in lu),reverse=True)
    r=[];d=[]
    for f_,(rig,lu) in fila.items():
        n=len(rig);rig=rig if n<3 else [rig[1],rig[0]]+rig[2:]                  # il primo della fila (CC=0) e' quello in mezzo: ai bordi dello schermo i quadri spariscono da fuori in dentro
        for k,(dx,dy,t,cc) in enumerate(rig): r.append((dx,dy,[(pk1(t),cc|0x40 if k and lu else cc.copy())]))
        d+=lu
    d.sort(key=lambda v:-v[0]);d=d[:cap];r+=[(dx,dy,[(pk1(mm),cj|0x40)]) for g,dx,dy,mm,cj in d]
    if om and not omb:
        n=2 if w>=30 else 1;al=3 if n==1 else 4;W=15 if n==1 else 30;y,x=np.mgrid[0:16,0:16*n]+.5;g=((x-8*n)/(W/2))**2+((y-(15.5-al/2))/(al/2))**2<=1;c_=np.array([PP[OMB] if g[t].any() else 0 for t in range(16)],np.uint8)
        f=np.flatnonzero(m[-3:].any(0))
        if len(f) and f[-1]-f[0]+1<=.45*w: r+=[(16*k-8*n,-14,[(pk1(g[:,16*k:16*k+16]),c_)]) for k in range(n)]
    return r
OMB=colore_ombra()
MODI=[((0,0,0,1,1,1,2,2),(0,0,0,0,1,1,1,2),(5,6,7),()),((0,0,0,0,1,1,2,2),(0,0,0,0,0,1,1,2),(5,6,7),()),((0,0,0,0,1,1,1,2),(0,0,0,0,0,1,1,1),(6,7),()),((0,0,0,0,1,1,1,2),(0,0,0,0,0,0,1,1),(6,7),()),((0,0,0,0,0,1,1,2),(0,0,0,0,0,0,1,1),(6,7),((11,10),)),
 ((0,0,0,0,0,1,1,1),(0,0,0,0,0,0,1,1),(6,7),((11,10),)),((0,0,0,0,0,1,1,1),(0,0,0,0,0,0,1,1),(6,7),((11,10),(13,14))),((0,0,0,0,0,0,1,1),(0,0,0,0,0,0,0,1),(6,7),((11,10),(13,14))),((0,0,0,0,0,0,1,1),(0,0,0,0,0,0,1,1),(6,7),((11,10),(13,14),(5,6))),((0,0,0,0,0,0,0,1),(0,)*8,(7,),((11,10),(13,14),(5,6))),((0,0,0,0,0,0,0,1),(0,)*8,(7,),((11,10),(13,14),(5,6),(3,4))),((0,0,0,0,0,0,0,1),(0,)*8,(),((11,10),(13,14),(5,6))),((0,0,0,0,0,0,0,1),(0,)*8,(),((11,10),(13,14),(5,6),(3,4))),((0,)*8,(0,)*8,(),((11,10),(13,14),(5,6),(3,4)))]
if T==1: MODI=[((0,0,0,0,0,0,b,2+10*c),(0,0,0,0,0,0,1,1),om,so) for c in (5,4,3,2,1) for om in ((6,7),(7,),()) for b in (1,0) for so in (((11,10),(13,14)),((11,10),(13,14),(5,6)),((11,10),(13,14),(5,6),(3,4)))]
_C={}
def modi(m):
    luci,luciB,om,sost=MODI[m];VP=[]
    for o_,q in enumerate((IA,IB)):
        for s,hs in enumerate(HS):
            cw={20:16,27:32,35:32,46:32}.get(hs,48);cw=16 if hs<20 else cw;k=(o_,s,(luci,luciB)[o_][s],s in om)
            if o_ and T in (1,10): k=(o_,s,((0,0,0,0,0,1,1,2) if m<8 else (0,0,0,0,0,0,1,2) if T==1 else (0,0,0,0,0,0,1,1))[s],s in om)
            if k not in _C: _C[k]=misura_or(q,hs,cw,k[2],k[3],T==1 and o_==1)
            VP.append(_C[k])
    for a,b in sost: VP[a]=VP[b]
    return VP,[a for a,_ in sost]
