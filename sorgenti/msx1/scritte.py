# scritte sugli striscioni: START, CHECK, GOAL -> banco BTRA (248): righe pronte di 64 caratteri + disegni e colori
import numpy as np
F={'S':['.#####.','##...##','##.....','.#####.','.....##','##...##','.#####.'],'T':['#######']+['..###..']*6,'A':['..###..','.##.##.','##...##','##...##','#######','##...##','##...##'],
'R':['######.','##...##','##...##','######.','##.##..','##..##.','##...##'],'C':['.#####.','##...##','##.....','##.....','##.....','##...##','.#####.'],'H':['##...##']*3+['#######']+['##...##']*3,
'E':['#######','##.....','##.....','######.','##.....','##.....','#######'],'K':['##...##','##..##.','##.##..','####...','##.##..','##..##.','##...##'],'G':['.#####.','##...##','##.....','##.####','##...##','##...##','.#####.'],
'O':['.#####.']+['##...##']*5+['.#####.'],'L':['##.....']*6+['#######']}
RED,CHK,PIC,MED,GPI,GRA,GGR=253,252,246,236,230,80,104
def img(p,sx,sy,W,H,pas):
    m=np.zeros((H,W),bool);x=(W-pas*len(p)+(pas-7*sx))//2
    for ch in p:
        g=np.array([[c=='#' for c in r] for r in F[ch]]).repeat(sy,0).repeat(sx,1);y=(H-g.shape[0]+1)//2;m[y:y+g.shape[0],x:x+g.shape[1]]=g;x+=pas
    return m
car=lambda m:b''.join(np.packbits(m[y:y+8,x:x+8]).tobytes() for y in range(0,m.shape[0],8) for x in range(0,m.shape[1],8))
def riga(n,k): r=bytearray([RED]*64);r[32-k//2:32-k//2+k]=bytes(range(n,n+k));return bytes(r)
def banco():
    """-> banco, voci (destinazione, posto+2000h, lunghezza) per START, CHECK, GOAL"""
    b=bytearray();V=[]
    for w in ('START','CHECK','GOAL'):
        g=w=='GOAL';b+=riga(GPI if g else PIC,6)+(riga(GPI,6) if g else riga(MED,10))+riga(GGR if g else GRA,12)+riga((GGR if g else GRA)+12,12)
    def ag(x): o=0xA000+len(b);b.extend(x);return o
    col=ag(b'\xf8'*192);chk=bytes([0xCC,0xCC,0x33,0x33]*2)
    for w in ('START','CHECK','GOAL'):
        g=w=='GOAL';sm=car(img(w,1,1,48,8,8));p=sm if g else car(img(w,2,1,80,8,16))+sm+chk+bytes(8);n=GPI if g else MED;v=[];a=ag(p)
        for t in (0,0x800): v.append((t+n*8,a,len(p)))
        c=col if g else ag(b'\xf8'*128+b'\x88'+b'\x1f'*7+b'\xf8'*8)   # la prima riga dei quadretti resta rossa: stacca la scritta
        for t in (0x2000,0x2800): v.append((t+n*8,c,len(p)))
        l=car(img(w,2,2,96,16,18 if g else 16));q=(GGR if g else GRA)*8;v+=[(q,ag(l),192),(0x2000+q,col,192)];V.append(v)
    assert len(b)<=8192;return bytes(b),V
