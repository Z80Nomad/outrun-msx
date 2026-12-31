# auto lontane piu' grandi e piu' chiare (tester del 31/12): ritocca i dati gia' pronti delle 15 tappe. Si applica alla copia di partenza (argomento 1)
import re,sys,numpy as np
B=sys.argv[1]+'/';N=112
PP=list(map(int,open('perm.txt').read().split())) if __import__('os').path.exists('perm.txt') else list(map(int,open('../perm.txt').read().split()))
WH,RED,BOR,DK,COR,YE,BR,LI,GR=PP[5],PP[6],PP[7],PP[8],PP[9],PP[10],PP[14],PP[15],PP[4]
def pat(R):
    m=np.zeros((16,16),bool)
    for y,r in enumerate(R): m[16-len(R)+y,:len(r)]=[c=='#' for c in r]
    return np.packbits(np.concatenate([m[:,:8],m[:,8:]]),axis=1).tobytes() if 0 else b''.join(np.packbits(q,axis=1).tobytes() for q in (m[:,:8],m[:,8:]))
def col(L): return [0]*(16-len(L))+L
# v3 : 4x3, 6x5, 8x6, 11x8 e poi le solite. Una misura in piu' (10 per tinta).
P4=['.##.','####','####']
P6=['.####.','.####.','######','######','##..##']
P8=['.######.','.######.','########','########','########','##....##']
P11=['..#######..','..#######..','.#########.','###########','###########','###########','###########','##.......##']
C4=[[WH,WH,DK],[YE,YE,DK]]
C6=[[WH,DK,WH,LI,DK],[YE,DK,YE,COR,DK]]
C8=[[WH,DK,WH,WH,LI,DK],[YE,DK,YE,YE,COR,DK]]
C11=[[WH,DK,DK,WH,WH,RED,LI,DK],[YE,DK,DK,YE,YE,RED,COR,DK]]
def patr(L):
    m=np.zeros((16,16),bool)
    for y0,R in L:
        for y,r in enumerate(R): m[y0+y,:len(r)]=[c=='#' for c in r]
    return b''.join(np.packbits(q,axis=1).tobytes() for q in (m[:,:8],m[:,8:]))
# misura per riga: come l'auto della MSX1 alla stessa distanza, poi raggiunge quella di prima
WA=[8,8,11,15,20,26,32,38,46];hw=[4+.98*i for i in range(N)]
old=[min(range(9),key=lambda k:abs([6,8,11,15,20,26,32,38,46][k]-.43*w)) for w in hw]
SO=[(0,0),(8,1),(13,2),(19,3),(28,4),(40,5),(53,6),(79,9)]
mi=[max(k for a_,k in SO if i>=a_) for i in range(N)]
if '1' in sys.argv[2:]: print([(m,mi.index(m),round(4400/(mi.index(m)+4.3)) ) for m in sorted(set(mi))])
def dbn(s,nome,n,v):
    a=s.index(nome+':\n')+len(nome)+2;L=s[a:].split('\n');k=q=0
    while q<n: q+=L[k].count(',')+1;k+=1
    assert q>=n;x=[int(z) for l in L[:k] for z in l.split('db')[1].split(',')]
    for o,w in v: x[o:o+len(w)]=w
    return s[:a]+'\n'.join('        db '+','.join(map(str,x[i:i+24])) for i in range(0,len(x),24))+'\n'+'\n'.join(L[k:])
for t in range(1,16):
    d='t%02d/'%t;s=open(B+d+'dati.asm').read();s=dbn(s,'MISA',N,[(0,mi)])
    q=open(B+d+'dat2.asm').read();off={}
    for u in (0,1):
        for k in (0,1,2): off[u,k]=int(re.search(r'lc%d_%d: db 1\n.*\n\s+dw COL\+(\d+)'%(u,k),q).group(1))
        q=q.replace('lc%d_0: db 1\n        db 240,253,236'%u,'lc%d_0: db 1\n        db 240,253,236'%u)
    q=q.replace('OGA: dw '+','.join('lc%d_%d'%(u,k) for u in (0,1) for k in range(9)),'OGA: dw '+','.join('lc%d_%s'%(u,k) for u in (0,1) for k in ('a','b','c','d',3,4,5,6,7,8)));assert 'lc0_a,' in q
    for u in (0,1):
        o0=off[u,0];assert off[u,1]==o0+16 and off[u,2]==o0+32
        a=q.index('lc%d_0: db 1'%u);b=q.index('lc%d_3:'%u);V=[('a',240,254,59,0),('b',251,253,60,16),('c',240,252,60,22),('d',248,251,61,38)]
        q=q[:a]+''.join('lc%d_%s: db 1\n        db %d,%d,%d,0\n        dw COL+%d\n'%(u,n_,dy,dx,p*4,o0+k) for n_,dy,dx,p,k in V)+q[b:]
        riga_=[0]*13+C4[u]+C6[u]+[0]*11+C8[u]+C11[u]+[0]*2;assert len(riga_)==48
        s=dbn(s,'COL',o0+48,[(o0,riga_)])
        x=[int(z) for l in s[s.index('\nCOL:\n')+6:].split('\n')[:26] for z in (l.split('db')[1].split(',') if 'db' in l else [])];assert x[o0+48:o0+54]==[0]*6,x[o0+48:o0+54]
    open(d+'dati.asm','w').write(s);open(d+'dat2.asm','w').write(q)
    b=bytearray(open(B+d+'banchi.bin','rb').read());bp=int(re.search(r'BPAT equ (\d+)',open(d+'banchi.asm').read()).group(1));o=(bp-4)*8192;al=o+2048*7
    assert b[o+59*32:o+60*32]==bytes(32)
    # TAV basso: i disegni 59-61 li' non servono (misure sotto la 6 = tabella alta)
    for base,i,p in ((o,59,[(13,P4)]),(al,59,[(13,P4)]),(al,60,[(0,P6),(10,P8)]),(al,61,[(0,P11)])): b[base+i*32:base+i*32+32]=patr(p)
    open(d+'banchi.bin','wb').write(b)
