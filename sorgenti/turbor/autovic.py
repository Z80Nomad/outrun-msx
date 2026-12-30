
# auto vicina: 2 quadri per fila; A pieno (CC=0), B pieno (CC=1, non si toccano), poi i dettagli (CC=1) che fanno OR col pieno
_IM=[(CB,[3,4,5,15,6,8,10]),(CY,[10,9,14,6,8,5,4])]
_H=int(round(38*CB.height/CB.width))
AV=[np.asarray(sm(im_,32,_H,c_,.45,.5)) for im_,c_ in _IM]
def _colori(q,m1,peso=.3,solo=False):
    """pieno i, dove c'e' il dettaglio i|j; m1 None: si sceglie anche la forma"""
    ci=np.zeros(16,np.uint8);cj=np.zeros(16,np.uint8);M=np.zeros((16,16),bool)
    for y in range(16):
        z=q[y];on=z>0
        if not on.any(): continue
        be=(9e18,);fo=None;zz=solo;L_c=lambda c:np.array(C[c]).sum()
        nz=[c for c in FISSI if (z[on]==c).any()]
        SC=min(FISSI,key=L_c);RO=max(FISSI,key=lambda c:C[c][0]*2-C[c][1]*2-C[c][2]*2)
        if zz and (z==SC).sum()>.5*on.sum(): fo=SC
        if zz and (z==RO).sum()>=4: fo=RO
        BR=[c for c in FISSI if C[c][0]>2 and C[c][1]<2 and c!=RO]
        for i in range(1,16):
            if INV[i] not in FISSI or INV[i] in BR or (fo and INV[i]!=fo): continue
            ei=Df[z,INV[i]]*on
            for j in range(0,16):
                k=i|j
                if INV[k] not in FISSI or INV[k] in BR: continue
                if not zz and (z==RO).sum()>=3 and INV[k]!=RO: continue
                ek=Df[z,INV[k]]*on;m=(ek<ei) if m1 is None else m1[y]&on
                t=np.where(m,ek,ei).sum()+peso*ei.sum()+(1e-3 if j else 0)
                if t<be[0]: be=(t,i,j,m.copy() if j else np.zeros(16,bool))
        _,ci[y],cj[y],m=be;M[y]=m
    return ci,cj,M
def vicina(solo=False):
    A0,A1=AV;h=A0.shape[0];A1=np.where((A1==0)&(A0>0),10,A1);A1=np.where(A0==0,0,A1);R0=[[],[]];R1=[[],[]]
    for dy in (-32,-16):
        for n_,dx in enumerate((-16,0)):
            qs=[]
            for A in (A0,A1):
                q=np.zeros((16,16),np.uint8)
                for y in range(16):
                    if 0<=h+dy+y<h: q[y]=A[h+dy+y,16+dx:32+dx]
                qs.append(q)
            pi=pk1(qs[0]>0);a0=_colori(qs[0],None,solo=solo);a1=_colori(qs[1],a0[2],solo=solo);cc=0x40 if n_ else 0
            for R,(ci,cj,_) in ((R0,a0),(R1,a1)):
                R[0].append((dx,dy,[(pi,ci|cc)]));R[1].append((dx,dy,[(pk1(a0[2]),cj|0x40)]))
    return (R0[0],R1[0]) if solo else (R0[0]+R0[1],R1[0]+R1[1])
if 1:
    from PIL import Image as _I
    r_=vicina();im=np.zeros((40,2*3*44,3),np.uint8);im[:]=(110,110,150)
    for t in (0,1):
        for k_,L in enumerate((None,r_[t],vicina(True)[t])):
            ox=(t*3+k_)*44+22
            if L is None:
                A=AV[t]
                for y in range(A.shape[0]):
                    for x in range(32):
                        if A[y,x]: im[38-A.shape[0]+y,ox-16+x]=np.array(C[A[y,x]])*255//7
                continue
            ix=np.zeros(im.shape[:2],int)
            for dx,dy,v in L:
                for p,c in v:
                    u=np.unpackbits(np.frombuffer(p,np.uint8)).reshape(2,16,8);m=np.concatenate([u[0],u[1]],1)>0
                    for y in range(16):
                        for x in range(16):
                            if m[y,x]: ix[38+dy+y,ox+dx+x]|=int(c[y])&15
            for y,x in zip(*np.nonzero(ix)): im[y,x]=np.array(C.get(INV[ix[y,x]],(7,0,7)))*255//7
    print('FISSI',{c:(C[c],PP[c]) for c in FISSI})
    _I.fromarray(im).resize((im.shape[1]*6,240),0).save('./tmp/auto.png')
