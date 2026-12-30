import sys;sys.path.insert(0,'./msx1/g15')
from lettere import ps
V=[(102,'SELECT TIME',None),(117,'EASY     MORE TIME',1),(129,'NORMAL   ORIGINAL',1),(141,'HARD     LESS TIME',1)]
N=18;V=[(y,t.ljust(N) if k else t,k) for y,t,k in V];BX=(128-(N+2)*4)//2
C=[' ']+sorted({c for _,t,_ in V for c in t}-{' '})
o='BX equ %d\nBL equ %d\n'%(BX,(N+2)*4)
for i,(y,t,k) in enumerate(V):
    x=BX+4 if k else (128-len(t)*4)//2
    o+='T%d: db %d,%d,%s,255\n'%(i,y,x,','.join(str(C.index(c)) for c in t))
o+='FONT:\n'
for c in C: o+=' db '+','.join(str(int(''.join(map(str,r)),2)) for r in ps(c))+'\n'
open('scelta.inc','w').write(o)
