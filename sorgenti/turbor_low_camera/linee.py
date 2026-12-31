# linee e cordoli al punto giusto: per ogni riga, secondo la frazione del centro, quali pezzetti spostare di un punto
import numpy as np,re,subprocess
H='./trb/';D=H+'b2/';N=112;M=82
PP=list(map(int,open('./msx2p/g15_v11_prima_alberi2/perm.txt').read().split()))
R=lambda v:int(np.floor(v+.5))
W=[R(4+1.65*i) for i in range(N)];HE=[w+max(1,R(.13*w)) for w in W];HP=[R(.318*w) for w in W];HT=[min(4,max(1,R(.036*w))) for w in W]
def riga(f,i,sl=0,sr=0,kl=0,kr=0):
    r=np.full(512,1 if f==0 else 2);h,he,hp,ht=W[i],HE[i],HP[i],HT[i]
    if i>=1: r[256-he+kl:256+he+kr]=6 if f==0 else 5
    if i<5: 
        if i>=1: r[256-he:256+he]=3
    else:
        r[256-h:256+h]=3 if f==0 else 4
        if f==0: r[256-hp-ht+sl:256-hp+sl]=5;r[256+hp+sr:256+hp+ht+sr]=5
    q=np.array(PP)[r];return (q[0::2]<<4|q[1::2]).astype(np.uint8)
def pagine():
    s=np.stack([np.stack([riga(f,i) for i in range(M)]) for f in (0,1)]);return [s[f,:,128*m:128*m+128].tobytes() for f in (0,1) for m in (0,1)]
def ritocca(d):
    for t in range(1,16):
        p=d+'t%02d/banchi.bin'%t;b=bytearray(open(p,'rb').read());g=pagine()
        for k,o in ((0,7),(1,11)): b[o*8192:o*8192+2*M*128]=g[2*k]+g[2*k+1]
        open(p,'wb').write(b)
# spostamenti: 16 frazioni; 4 pezzi: linea sin., linea destra, cordolo sin., destro
S=np.zeros((4,N,16),int)
for i in range(5,M):
    for q in range(16):
        e=(q+.5)/16-.5;w=W[i]
        S[:,i,q]=R(e-.318*w)+HP[i],R(e+.318*w)-HP[i],R(e-1.13*w)+HE[i],R(e+1.13*w)-HE[i]
CE=np.zeros((4,N,16),int)  # 1 = sicuro: lo stesso anche un pelo prima o dopo
for i in range(5,M):
    for q in range(16):
        e=(q+.5)/16-.5;w=W[i];g=lambda x:np.array([R(x-.318*w)+HP[i],R(x+.318*w)-HP[i],R(x-1.13*w)+HE[i],R(x+1.13*w)-HE[i]])
        CE[:2,i,q]=(g(e-.07)==g(e+.07))[:2];CE[2:,i,q]=(g(e-.17)==g(e+.17))[2:]
V=np.zeros((4,N),int)      # l'unico spostamento diverso da zero
for a in range(4):
    for i in range(N):
        u=set(S[a,i])-{0};assert len(u)<=1 and abs(sum(u))<=1,(a,i,u);V[a,i]=sum(u)
print('ritoccati in media',[round(float((S[a,5:M]!=0).mean()),2) for a in range(4)])
def dati():
    T=bytearray(8*256)
    for q in range(16):
        for i in range(N): T[(q>>1)*256+(q&1)*128+i]=sum(int(S[a,i,q]!=0)<<a|int(CE[a,i,q])<<a+4 for a in range(4))
    # voci: 16 byte a riga per i cordoli (sin., destro: indirizzo, A0 A1 B0 B1, 2 vuoti) e 16 per le linee (indirizzo, 3 fermi, 3 spostati)
    KO=bytearray(16*N);LI=bytearray(16*N)
    for i in range(5,M):
        for l in (0,1):
            z={}
            for f in (0,1): z[f]=(riga(f,i),riga(f,i,kl=V[2,i]*(l==0),kr=V[3,i]*(l==1)))
            d=[np.flatnonzero(z[f][0]!=z[f][1]) for f in (0,1)];x=int(d[0][0]) if len(d[0]) else 127+l
            assert all(set(k)<={x} for k in d);assert x//128==l or not x
            KO[16*i+8*l:16*i+8*l+6]=bytes([2*(x%128),130+i&63|64,z[0][0][x],z[0][1][x],z[1][0][x],z[1][1][x]])
            A=riga(0,i);B=riga(0,i,V[0,i]*(l==0),V[1,i]*(l==1));d=np.flatnonzero(A!=B)
            x=min(int(d[0]),128*l+125) if len(d) else 125+3*l;assert not len(d) or d[-1]<=x+2,(i,d)
            LI[16*i+8*l:16*i+8*l+8]=bytes([2*(x%128),130+i&63|64])+A[x:x+3].tobytes()+B[x:x+3].tobytes()
    IDX=[int(round(k*111/81)) for k in range(M)];LI[96*16:96*16+M]=bytes(IDX)      # riga nuova -> vecchia, per le strisce
    return bytes(T),bytes(KO),bytes(LI)

def assembla():
    for n,b in zip('tkl',dati()): open(H+'linee_%s.bin'%n,'wb').write(b)
    sy=dict(re.findall(r'^(\S+)\s+EQU 0?([0-9A-F]+)H',open(D+'gioco.sym').read(),re.M))
    open(H+'linee_equ.asm','w').write(''.join('%s equ 0%sh\n'%(k,sy[k]) for k in 'LNZ TETV COSTO FRQ RTV R2T SCB DLR PG6 BFA BDT BIV ZFO POS BVZ0 RTP'.split())+'BASF equ %d\n'%(PP[4]*17))
    q=subprocess.run(['pasmo','linee.asm','linee.bin','linee.sym'],cwd=H,capture_output=True,text=True);assert q.returncode==0 and not q.stdout+q.stderr,q.stdout+q.stderr
    b=open(H+'linee.bin','rb').read();print('linee',len(b),re.search(r'FINE_C.*',open(H+'linee.sym').read()).group(0));assert len(b)<=0x1C00
if __name__=='__main__': assembla()
