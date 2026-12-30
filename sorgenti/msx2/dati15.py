# banchi comuni (4-15) e delle tappe (96-170, 5 l'una)
import sys,re,numpy as np
from multiprocessing import Pool
sys.path.insert(0,'./msx2/g15')
from cieli2 import *
def bn(z,n=1): z=bytes(z);assert len(z)<=8192*n,len(z);return z.ljust(8192*n,b'\xff')
v5=lambda p:(p[:,0::2]<<4|p[:,1::2]).astype(np.uint8).tobytes()
def pal(C,L): return b''.join(bytes([C[INV[i]][0]<<4|C[INV[i]][2],C[INV[i]][1]]) if INV[i] in C and i else b'\0\0' for i in L)
LL=sorted(PP[c] for c in LIB)
def tappa(T):
    S,G,C,CT,h=fai(T);t='%st%02d/'%(P2,T)
    b0=bn(v5(S));b1=bn(v5(G[:,:256])+v5(G[:,256:]))
    p=open(t+'banchi.bin','rb').read()[17*8192:19*8192];sp=bn(b'\xff'*2048+p[:12288]+p[14336:],2)
    q=open(t+'tappa.bin','rb').read();assert set(q[0x1EC0:0x2000])=={255} and set(q[0x1000:0x1800])=={255},('dati troppo lunghi',T);ram=q[:0x1000]+q[0x1800:0x1800+0x6C0]
    ram+=pal(CT,range(16))+pal(C,LL)+bytes([h])
    return b0+b1+sp+bn(ram)
if __name__=='__main__':
    import bivio2 as Bv,strada15 as W,geom
    base=Bv.costruisci();pat=np.zeros((4,256,8),np.uint8);col=np.zeros((8,256,8),np.uint8)
    for t,n in W.tile.items():
        for s in range(4):
            for y in range(8): pat[s,n,y],col[s,n,y],col[s+4,n,y]=t[s*8+y]
    for (r,m,s,y),(p,a,b) in base.items(): n=W.FB[r,m+W.M0];pat[s,n,y],col[s,n,y],col[s+4,n,y]=p,a,b
    old=open('./msx2/banchi.bin','rb').read();d=dict(re.findall(r'(\w+) equ (\d+)',open('./msx2/banchi.asm').read()));o=lambda n:old[(int(d[n])-4)*8192:]
    # fascia del punteggio e cifre
    os.chdir('./v9_hd');sys.path.insert(0,'.');import classi;os.chdir(Q)
    H=np.full((16,256),PP[8],np.uint8)
    def scrivi(tx,x,y,c):
        for ch in tx:
            if ch!=' ':
                g=classi.glifo(ch)
                for r in range(12):
                    for q in range(8):
                        if g[r,q]==1: H[y+r,x+q]=PP[c]
            x+=8
    scrivi('TIME',8,2,10);scrivi('67',48,2,5);scrivi('SPEED',152,2,10);scrivi('KM',228,2,10)
    sys.path.insert(0,P2);import cruscotto
    def gl(g): q=np.array(PP,np.uint8)[np.where(g==0,8,g)];return (q[:,0::2]<<4|q[:,1::2]).tobytes()
    cif=b''.join(gl(g) for g in cruscotto.segni(classi.glifo))
    tab=(bytes(W.TB).ljust(1024,b'\0')+bytes(W.RG2)+bytes(W.RG4)+bytes(W.RG10)).ljust(2048,b'\0')
    v=np.frombuffer(geom.curve(range(112),.5),'<u2').astype(int).reshape(65,112);v=(np.diff(v,axis=1,prepend=0)&65535).astype('<u2');CURVE=v[:33].tobytes().ljust(8192,b'\xff')+v[32:].tobytes()
    com=[('BDIS',bn(pat.tobytes())),('BCOL',bn(col.tobytes(),2)),('BNOM',bn(W.nomi.tobytes(),2)),('BCUR',bn(CURVE,2)),('BTAB',bn(tab+v5(H)+cif)),('BGIR',bn(open(P2+'spin.bin','rb').read())),('BBIV_',open('bivio.bin','rb').read().ljust(3*8192,b'\xff'))]
    k=4;S='';R=b''
    for n,z in com: S+='%s equ %d\n'%(n,k);R+=z;k+=len(z)//8192
    assert k==16;S+='CIF equ 9000h\nNERO equ %d\nBTAP equ 96\n'%PP[8]
    open('comune.bin','wb').write(R);open('banchi.asm','w').write(S)
    with Pool(2) as p: L=p.map(tappa,range(1,16))
    open('tappe.bin','wb').write(b''.join(L));print(S.replace('\n',' '),'liberi',LL,'tappe',len(b''.join(L))/8192)
    # gruppi di colori vicini, per le macchine della tavolozza
    g=[]
    for n,i in enumerate(LL):
        if g and g[-1][0]+g[-1][1]==i: g[-1][1]+=1
        else: g.append([i,1,n])
    json.dump(g,open('gruppi.json','w'));print(g)
