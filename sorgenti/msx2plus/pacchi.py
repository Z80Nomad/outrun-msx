# pacchi compressi: fasce del punteggio e schermate -> tutto.bin dal banco BSCH + tabella
import sys,os,subprocess,numpy as np
G='./msx2p/g15/';sys.path.insert(0,G)
def lz(b,off=0):
    open('./tmp/m2p/lz.in','wb').write(bytes(b));subprocess.run([G+'lz','./tmp/m2p/lz.in','./tmp/m2p/lz.out',str(off)],check=True,capture_output=True);r=open('./tmp/m2p/lz.out','rb').read();assert slz(r,off)==bytes(b);return r
def slz(r,off=0):
    o=bytearray();i=0
    while 1:
        c=r[i];i+=1
        if c==254: return bytes(o)
        if c==255: i=(-off)%8192+((i+off%8192-1)//8192+0)*8192 if 0 else ((off+i-1)//8192+1)*8192-off;continue
        l=(c&63)+(1 if c<64 else 3)
        if c<64: o+=r[i:i+l];i+=l;continue
        if c<128: d=r[i]+1;i+=1
        elif c<192: d=r[i]|r[i+1]<<8;i+=2
        else: d=256
        for _ in range(l): o.append(o[-d])
def cod(a,dith=.3,ya=False):
    v=a.astype(float)*31/255;B=np.array([[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]])/16-.47;t=np.tile(B,(v.shape[0]//4+1,v.shape[1]//4))[:v.shape[0]]
    Yr=v[...,2]/2+v[...,0]/4+v[...,1]/8;m=lambda q:q.reshape(q.shape[0],-1,4).mean(-1);j=np.repeat(np.clip(np.round(m(v[...,0]-Yr)),-32,31).astype(int),4,1);k=np.repeat(np.clip(np.round(m(v[...,1]-Yr)),-32,31).astype(int),4,1)
    w=(.30,.55,.15);y=w[0]*(v[...,0]-j)+w[1]*(v[...,1]-k)+w[2]*(v[...,2]+j/2+k/4)/1.25
    Y=np.clip(np.round(y/2+(t*.8 if dith else 0)),0,15).astype(int)*2 if ya else np.clip(np.round(y+t*dith),0,31).astype(int)
    o=Y<<3;ju=j&63;ku=k&63;o[:,0::4]|=(ku&7)[:,0::4];o[:,1::4]|=(ku>>3)[:,1::4];o[:,2::4]|=(ju&7)[:,2::4];o[:,3::4]|=(ju>>3)[:,3::4];return o.astype(np.uint8)
def delta(a,b):
    """dove cambia la posa: dw indirizzo, db lunghezza, dati; 0 = fine"""
    a=a.ravel();b=b.ravel();d=np.flatnonzero(a!=b);o=[];i=0
    while i<len(d):
        s=e=d[i]
        while i<len(d) and d[i]-e<=4 and d[i]-s<255: e=d[i];i+=1
        o.append((int(s),bytes(b[s:e+1])))
    return o
def spezza(z,posti):
    """pacco lz senza salti -> pezzi per gli avanzi dei banchi: [(banco, inizio, spazio)] -> [(banco, inizio, dati)]"""
    i=0;T=[]
    while 1:
        c=z[i]
        if c==254: T.append(z[i:i+1]);break
        if c==255: i=(i//8192+1)*8192;continue
        n=2+(c&63) if c<64 else 2 if c<128 else 3 if c<192 else 1
        T.append(z[i:i+n]);i+=n
    O=[];k=0;b=b''
    for t in T:
        if len(b)+len(t)+1>posti[k][2]: O.append(posti[k][:2]+(b+b'\xff',));k+=1;b=b''
        b+=t
    O.append(posti[k][:2]+(b,));return O
if __name__=='__main__':
    import quadri as Q
    BSCH=216;out=bytearray();tab=[]
    def agg(b): tab.append((BSCH+len(out)//8192,0x8000+len(out)%8192));out.extend(b)
    R_=[cod(Q.radio(k),.12) for k in range(3)];[(R_[k].__setitem__((slice(None),slice(0,36)),R_[0][:,:36]),R_[k].__setitem__((slice(None),slice(216,256)),R_[0][:,216:])) for k in (1,2)];assert (R_[0][:100]==R_[1][:100]).all() and (R_[0][:100]==R_[2][:100]).all();agg(lz(R_[0][:100].tobytes(),len(out)));print('titolo',len(out));n=len(out)
    agg(lz(cod(Q.classifica(),0,ya=True).tobytes(),len(out)));print('classifica',len(out)-n)
    A=[cod(a) for a in Q.arrivi()]
    for k in range(5):
        n=len(out);agg(lz(A[2*k].tobytes(),len(out)));m=len(out);tab.append((BSCH+len(out)//8192,0x8000+len(out)%8192))
        for s,q in delta(A[2*k],A[2*k+1]):
            r=8192-len(out)%8192
            if r<len(q)+4: out.extend(b'\xff'*r)            # FFh = banco dopo
            out.extend(bytes([len(q),s&255,s>>8])+q)
        out.extend(b'\0');print('arrivo',k,m-n,len(out)-m)
    for t in range(1,16):
        x=open(G+'t%02d/banchi.bin'%t,'rb').read();agg(lz(x[:4096],len(out)))
    RADP=len(tab);n=len(out)
    for k in range(3): agg(lz(R_[k][100:].tobytes(),len(out)))
    print('autoradio',len(out)-n)
    import pickle;TZ=spezza(lz(cod(Q.titolo(),.12).tobytes()),((255,0,8192),(45,92,8100),(77,2192,6000),(94,4192,4000)));TITP=len(tab);tab.append((TZ[0][0],0x8000+TZ[0][1]));MAPP=len(tab);_ps=(((246,3200,4980),(254,4096,4090)),((25,4210,3970),));M1=spezza(lz(cod(Q.mappa(1),.12).tobytes()),_ps[0]);M0=spezza(lz(cod(Q.mappa(0),.12).tobytes()),_ps[1]);assert len(M0)==1;tab+=[(M1[0][0],0x8000+M1[0][1]),(M0[0][0],0x8000+M0[0][1])];print('percorso',[len(q) for _,_,q in M1+M0]);pickle.dump(TZ+M1+M0,open(G+'inizio.pkl','wb'));print('schermata d inizio',[len(q) for _,_,q in TZ])
    sys.path.insert(0,'./msx1/g15');import finali;fo=Q.segni()
    cl=open('./msx2p/classifica.bin','rb').read();assert len(cl)==112 and max(cl)<40;S=' 0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ.-';riga=bytes(S.index(c) for c in 'I TUOI PT:'.replace(':','.'))
    open(G+'schermi.bin','wb').write(out);print('totale',len(out),'banchi',len(out)/8192)
    open(G+'schermi.asm','w').write('BSCH equ %d\nRADP equ %d\nTITP equ %d\nMAPP equ %d\n'%(BSCH,RADP,TITP,MAPP)+'MAPT:\n'+''.join('        db %d\n        dw %d\n'%(b,0x8000+o) for b,o,_ in M1[1:])+'TITT:\n'+''.join('        db %d\n        dw %d\n'%(b,0x8000+o) for b,o,_ in TZ[1:])+'SCHT:\n'+''.join('        db %d\n        dw %d\n'%t for t in tab)+''.join(n+':\n'+''.join('        db '+','.join(map(str,b[k:k+16]))+'\n' for k in range(0,len(b),16)) for n,b in (('SEGNI',fo),('CLAD',cl),('RIGP',riga))))
