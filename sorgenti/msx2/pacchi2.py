# pacchi compressi: fasce del punteggio e schermate -> tutto.bin dal banco BSCH + tabella
import sys,os,subprocess,numpy as np
G='./msx2p/g15/';G2='./msx2/g15/';sys.path.insert(0,G)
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
import sys as _s;_s.path.insert(0,'./msx2/g15')
from ret8 import cod8
def cod(a,forza=.55): return cod8(a,forza)
def codm(a):
    z=cod(a)
    for c,b in (((18,14,56),1),((34,30,84),0x25),((74,74,120),0x4A),((160,160,210),0xB7),((255,216,72),0xDD),((8,6,26),0)): z[(a==c).all(-1)]=b
    return z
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
    BSCH=204;out=bytearray();tab=[]
    def agg(b): tab.append((BSCH+len(out)//8192,0x8000+len(out)%8192));out.extend(b)
    R_=[cod(Q.radio(k)) for k in range(3)];[(R_[k].__setitem__((slice(None),slice(0,36)),R_[0][:,:36]),R_[k].__setitem__((slice(None),slice(216,256)),R_[0][:,216:])) for k in (1,2)];assert (R_[0][:100]==R_[1][:100]).all() and (R_[0][:100]==R_[2][:100]).all();agg(lz(R_[0][:100].tobytes(),len(out)));print('titolo',len(out));n=len(out)
    _c=Q.classifica((0,0,85)).astype(float);_p=(_c==(0,0,85)).all(-1);_m=(_c.max(-1)<110)&~_p;_c[_m]*=.62;_z=cod(_c,.3);_z[_p]=1;agg(lz(_z.tobytes(),len(out)));print('classifica',len(out)-n)
    _Q=Q.arrivi();A=[]
    for k in range(5):
        a,b=_Q[2*k].astype(int),_Q[2*k+1].astype(int);p,q=cod(a),cod(b);d=np.abs(a-b).sum(-1)>0
        for _ in range(1): d=d|np.roll(d,1,0)|np.roll(d,1,1)|np.roll(d,-1,1)|np.roll(d,-1,0)
        A+=[p,np.where(d,q,p)]                     # la seconda posa cambia solo dove cambia il disegno
    for k in range(5):
        n=len(out);agg(lz(A[2*k].tobytes(),len(out)));m=len(out);tab.append((BSCH+len(out)//8192,0x8000+len(out)%8192))
        for s,q in delta(A[2*k],A[2*k+1]):
            r=8192-len(out)%8192
            if r<len(q)+4: out.extend(b'\xff'*r)            # FFh = banco dopo
            out.extend(bytes([len(q),s&255,s>>8])+q)
        out.extend(b'\0');print('arrivo',k,m-n,len(out)-m)
    RADP=len(tab);n=len(out)
    for k in range(3): agg(lz(R_[k][100:].tobytes(),len(out)))
    print('autoradio',len(out)-n)
    import pickle;TZ=spezza(lz(cod(Q.titolo('P: FM / SCC / PSG')).tobytes()),((247,0,8192),(248,0,8192),(249,0,8192),(250,0,8192)));TITP=len(tab);tab.append((TZ[0][0],0x8000+TZ[0][1]));MAPP=len(tab);_ps=(((252,0,8192),(253,0,8192)),((251,0,8192),));M1=spezza(lz(codm(Q.mappa(1)).tobytes()),_ps[0]);M0=spezza(lz(codm(Q.mappa(0)).tobytes()),_ps[1]);assert len(M0)==1;tab+=[(M1[0][0],0x8000+M1[0][1]),(M0[0][0],0x8000+M0[0][1])];print('percorso',[len(q) for _,_,q in M1+M0]);pickle.dump(TZ+M1+M0,open(G2+'inizio.pkl','wb'));print('schermata d inizio',[len(q) for _,_,q in TZ])
    sys.path.insert(0,'./msx1/g15');import finali;fo=Q.segni()
    cl=open('./msx2p/classifica.bin','rb').read();assert max(cl)<40;assert len(cl)==112;S=' 0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ.-';riga=bytes(S.index(c) for c in 'I TUOI PT:'.replace(':','.'))
    open(G2+'schermi.bin','wb').write(out);print('totale',len(out),'banchi',len(out)/8192)
    open(G2+'schermi.asm','w').write('BSCH equ %d\nRADP equ %d\nTITP equ %d\nMAPP equ %d\n'%(BSCH,RADP,TITP,MAPP)+'MAPT:\n'+''.join('        db %d\n        dw %d\n'%(b,0x8000+o) for b,o,_ in M1[1:])+'TITT:\n'+''.join('        db %d\n        dw %d\n'%(b,0x8000+o) for b,o,_ in TZ[1:])+'SCHT:\n'+''.join('        db %d\n        dw %d\n'%t for t in tab)+''.join(n+':\n'+''.join('        db '+','.join(map(str,b[k:k+16]))+'\n' for k in range(0,len(b),16)) for n,b in (('SEGNI',fo),('CLAD',cl),('RIGP',riga))))
