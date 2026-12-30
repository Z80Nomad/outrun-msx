# le tre canzoni per il PSG: melodia, basso, terza voce ad arpeggio con la batteria. 7 byte a quadro
from psg_an import *
Q='./msx2/'
SOST={1,4,5,7,8,9,10,11,13}
PRIO={2:(0,2),0:(0,4,2),1:(0,3)}
def per(m): 
    while m>95: m-=12
    return min(4095,max(1,int(round(111861/(440*2**((m-69)/12))))))
def vol(ins,t,base):
    if ins in SOST: return base if t<4 else base-1 if t<12 else base-2
    if ins==14: return max(base-6,base-t//5)
    return max(base-8,base-t//6)
def psg(n,k0,fine):
    o,_=note(n,k0,fine);eta=[0]*9;R=[];dr=[99]*5;att=0
    for k,(vo,d) in enumerate(o):
        for c in range(9): eta[c]=0 if vo[c][3] or vo[c][0] is None else eta[c]+1
        for b in range(5): dr[b]=0 if d>>b&1 else dr[b]+1
        le=next((c for c in PRIO[n] if vo[c][0] is not None),None)
        A=(0,0);B=(0,0);C=(0,0);mix=0b111000;no=0
        if le is not None:
            m,i,v,_=vo[le];t=eta[le];p=per(m)
            if t>16 and i in SOST: p+=(0,1,1,0,0,-1,-1,0)[(t//2)&7]*max(1,p//220)   # vibrato leggero
            A=(p,vol(i,t,13))
        if vo[1][0] is not None: m,i,v,_=vo[1];B=(per(m),vol(14,eta[1],13))
        al=[c for c in range(2,6) if c!=le and vo[c][0] is not None]+([0] if le not in (None,0) and vo[0][0] is not None else [])
        # note diverse, senza ripetere la melodia
        u={}
        for c in al:
            m=vo[c][0];q=round(m)
            while q>86: q-=12;m-=12
            if q not in u and not(le is not None and abs(q-vo[le][0])<.5): u[q]=(m,c)
        if u:
            z=[u[q] for q in sorted(u)][-3:];m,c=z[(k//2)%len(z)];C=(per(m),max(5,vol(vo[c][1],eta[c],11)))
        # batteria: cassa sul basso, rullante e piatti sulla terza voce
        if dr[4]<3: B=((420,700,1100)[dr[4]],(15,14,12)[dr[4]])
        if dr[3]<6: no=(9,11,12,13,14,14)[dr[3]];mix=0b011100 if dr[3]<3 else 0b011000;C=(C[0],(14,13,12,10,8,7)[dr[3]])
        elif dr[1]<8: no=1;mix=0b011100;C=(C[0],(12,11,10,9,8,7,6,5)[dr[1]])
        elif dr[0]<2: no=2;mix=0b011100;C=(C[0],(10,7)[dr[0]])
        b=bytes([A[0]&255,A[0]>>8|A[1]<<4,B[0]&255,B[0]>>8|B[1]<<4,C[0]&255,C[0]>>8|C[1]<<4])
        # ultimo byte: rumore 5 bit, bit 7 = nota spenta sulla C, bit 6 = rumore spento sulla C
        R.append(b+bytes([no|(mix&4)<<5|(mix&32)<<1]))
    return R
REC=14;PB=8192//REC;dati=bytearray();tab=[]
if __name__=='__main__':
    B0=96
    for n,k0,L,P in S:
        if (L-k0)%2: L+=1
        f=psg(n,k0,L+P);r=[f[i]+f[i+1] for i in range(0,len(f)-1,2)];lo=(L-k0)//2;b=len(dati)//8192
        for i in range(0,len(r),PB): dati+=b''.join(r[i:i+PB]).ljust(8192,b'\xff')
        pos=lambda i:(B0+b+i//PB,0xA000+(i%PB)*REC);tab.append((pos(0),pos(lo),pos(len(r))));print(n,len(r))
    open(Q+'musica_psg.bin','wb').write(dati);assert B0*8192+len(dati)<=1<<20,len(dati)
    o='FINP equ %d\nBRANIP:\n'%(0xA000+PB*REC)
    for q in tab: o+=''.join('        db %d\n        dw %d\n'%z for z in q)
    open(Q+'musica_psg.asm','w').write(o);print(len(dati)//8192,'banchi')
