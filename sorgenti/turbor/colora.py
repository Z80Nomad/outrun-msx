LIMB=.36                                              # sassi e colonne: quasi pieni
# un oggetto grande: base piena, un colore per riga; davanti K sprite liberi per ogni fila di 16 righe, con colori loro
def ridotto(im,w,h):
    a=np.asarray(im.convert('RGBA')).astype(float);al=a[...,3:]/255;p=np.concatenate([a[...,:3]*al,al*255],-1)
    ch=[np.asarray(Image.fromarray(p[...,k].astype(np.float32),'F').resize((w,h),Image.BOX)) for k in range(4)]
    A=ch[3]/255;Q=np.stack([ch[k]/np.maximum(A,1e-3) for k in range(3)],-1)
    W=A[...,None];md=arte.sfoca(Q*W)/np.maximum(arte.sfoca(W),1e-3);Q=np.clip(Q+(Q-md)*.5,0,255);return Q,A>.45
def scelte():
    """colori ammessi: tavolozza 1..15 della tappa"""
    return [c for c in range(3,16)]
def pezzi(im,w,h,K,CAM=.0009,usa=None,ubase=None,Kb=None,fissa=None):
    """-> maschera, colore base per riga, [(fila,x,maschera 16x16,colori)]"""
    Q,m=ridotto(im,w,h);US=usa or scelte();ub=ubase or US;Lp=arte.lab(RGB[US]);Li=arte.lab(Q);E=(((Li[:,:,None]-Lp[None,None])**2)*np.array([1.,1.3,1.3])).sum(-1);E[~m]=0
    # file basse senza sprite davanti: dove il terreno somiglia di piu' al disegno si lascia un buco (dietro li' c'e' sempre il prato)
    bas=np.zeros(h,bool)
    if Kb==0: bas[max(0,h-32):]=True
    ter=np.minimum(*[((Li-arte.lab(RGB[[k]])[0])**2*np.array([1.,1.3,1.3])).sum(-1) for k in (1,2)])
    v=np.pad(m,1);den=m&v[:-2,1:-1]&v[2:,1:-1]&v[1:-1,:-2]&v[1:-1,2:]&bas[:,None]
    E0=E.copy();E=np.where(den[...,None],np.minimum(E,ter[...,None]+(.004 if LIMB>.3 else .012)),E) if LIMB>.15 else E
    # base: per riga, con pochi cambi
    co=E.sum(1)+np.array([0 if c in ub else 1e6 for c in US])*m.any(1)[:,None];n=len(US);T=co.copy();da=np.zeros((h,n),int);pen=CAM*np.maximum(8,m.sum(1))*3
    for y in range(1,h):
        b=T[y-1].argmin()
        for k in range(n):
            if T[y-1,k]<=T[y-1][b]+pen[y]: da[y,k]=k;T[y,k]+=T[y-1,k]
            else: da[y,k]=b;T[y,k]+=T[y-1][b]+pen[y]
    k=T[-1].argmin();base=np.zeros(h,int)
    for y in range(h-1,-1,-1): base[y]=k;k=da[y,k]
    if fissa: base=np.array([US.index(c) for c in fissa])
    att=np.take_along_axis(E,base[:,None,None].repeat(w,1),2)[...,0]
    eb=np.take_along_axis(E0,base[:,None,None].repeat(w,1),2)[...,0];bu=den&(ter+.004<eb)
    vv=np.pad(bu,1).astype(int);bu&=(vv[:-2,1:-1]+vv[2:,1:-1]+vv[1:-1,:-2]+vv[1:-1,2:])>0
    lim=LIMB*max(1,(m&bas[:,None]).sum())                 # troppi: restano quelli dove si guadagna di piu'
    if bu.sum()>lim:
        gu=np.where(bu,eb-ter,-9);so=np.sort(gu[bu])[::-1][int(lim)];bu=gu>so
        vv=np.pad(bu,1).astype(int);bu&=(vv[:-2,1:-1]+vv[2:,1:-1]+vv[1:-1,:-2]+vv[1:-1,2:])>0
    pieno=m;m=m&~bu
    ex=[]
    for f in range((h+15)//16):
        y1=h-16*f;y0=max(0,y1-16)
        for _ in range(K if Kb is None or f>1 else Kb):
            best=(0,)
            for x in range(0,max(1,w-15)):
                e=E[y0:y1,x:x+16];a=att[y0:y1,x:x+16];g=np.maximum(0,a[...,None]-e-.0006)*(m[y0:y1,x:x+16,None]);s=g.sum(1);kk=s.argmax(1);G=s[np.arange(y1-y0),kk].sum()
                if G>best[0]: best=(G,x,kk)
            if best[0]<.02: break
            _,x,kk=best;e=np.take_along_axis(E[y0:y1,x:x+16],kk[:,None,None].repeat(min(16,w-x),1),2)[...,0];a=att[y0:y1,x:x+16];mm=(a-e>.0006)&m[y0:y1,x:x+16]
            # via i puntini soli
            v=np.pad(mm,1).astype(int);vic=v[:-2,1:-1]+v[2:,1:-1]+v[1:-1,:-2]+v[1:-1,2:];mm&=vic>0
            att[y0:y1,x:x+16]=np.where(mm,e,a);ex.append((f,y0,x,mm,[US[k] for k in kk]))
    return m,[US[k] for k in base],ex
def colora(im,w,h,K):
    m,b,ex=pezzi(im,w,h,K);o=np.zeros((h,w,4),np.uint8)
    for y in range(h): o[y,m[y],:3]=RGB[b[y]];o[y,m[y],3]=255
    for f,y0,x,mm,c in ex:
        for y in range(mm.shape[0]):
            for q in range(mm.shape[1]):
                if mm[y,q]: o[y0+y,x+q,:3]=RGB[c[y]]
    return o
