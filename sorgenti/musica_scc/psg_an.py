import sys;sys.path.insert(0,'./tmp/mus');sys.path.insert(0,'./msx2p')
import numpy as np,collections,math
from fai import serie
S=[(2,1752,3876,16128),(0,1752,3300,5990),(1,1752,3500,5946)]
def note(n,k0,fine):
    """stato per quadro: 9 voci (midi float o None, strumento, volume, nuova) e batteria"""
    ev=serie(n);r=np.zeros(64,int);out=[]
    for k in sorted(ev):
        if k<k0:
            for a,v in ev[k]: r[int(a)&63]=int(v)
    for k in range(k0,fine):
        on=set();dr=0
        for a,v in ev.get(k,()):
            a=int(a)&63;v=int(v);old=r[a];r[a]=v
            if 0x20<=a<=0x28 and v&16 and not old&16: on.add(a-0x20)
            if a==14: dr|=v&31&~old
        vo=[]
        for c in range(9):
            q=r[0x20+c]
            if q&16:
                f=(r[0x10+c]|(q&1)<<8);b=q>>1&7;hz=f*49716/2**(19-b) if f else 0
                vo.append((69+12*math.log2(hz/440) if hz else None,r[0x30+c]>>4,r[0x30+c]&15,c in on))
            else: vo.append((None,0,15,False))
        out.append((vo,dr if r[14]&32 else 0))
    return out,r
if __name__=='__main__':
    for n,k0,L,P in S:
        o,r=note(n,k0,k0+P);print('canzone',n,'patch utente',[int(x) for x in r[:8]])
        for c in range(9):
            m=[v[c] for v,_ in o if v[c][0] is not None]
            if m: a=np.array([x[0] for x in m]);print(' voce',c,'attiva %.2f'%(len(m)/len(o)),'nota %.0f %.0f %.0f'%tuple(np.percentile(a,(5,50,95))),'strum',collections.Counter(x[1] for x in m).most_common(4),'vol',collections.Counter(x[2] for x in m).most_common(4),'attacchi',sum(x[3] for x in m))
        print(' batteria',collections.Counter(d for _,d in o if d).most_common(8))
