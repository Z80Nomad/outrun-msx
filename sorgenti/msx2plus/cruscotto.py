# segni del cruscotto 12x8 (colori logici, 0 = fondo): cifre, L, H, freccia su, freccia giu', tacche del contagiri
import numpy as np
def segni(glifo):
    G=[]
    for d in range(10): g=glifo(str(d));G.append(np.where(g[:12]==1,5,np.where(g[:12]>0,8,0)))
    for c in 'LH': g=glifo(c);G.append(np.where(g[:12]==1,6,np.where(g[:12]>0,8,0)))
    f=['...XX...','..XXXX..','.XXXXXX.','XXXXXXXX','...XX...','...XX...','...XX...','...XX...']
    a=np.zeros((12,8),int)
    for y,r in enumerate(f):
        for x,k in enumerate(r):
            if k=='X': a[y+1,x]=10
    G+=[a,np.concatenate([a[8:0:-1],a[9:]*0,a[:1]*0])[:12] if False else np.flipud(a)]
    for col,n in ((0,0),(5,1),(5,2),(10,1),(10,2),(6,1),(6,2)):
        q=np.zeros((12,8),int)
        for k in (0,1):
            q[9,4*k:4*k+3]=14
            if k<n: q[1:10,4*k:4*k+3]=col
        G.append(q)
    return [g.astype(np.uint8) for g in G]
