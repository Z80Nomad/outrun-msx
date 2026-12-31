# scrive musica_psg.bin/.asm (stesso formato e stessi posti di msx2/psg_enc.py) con l'arrangiamento nuovo, e lo mette in msx2, m2b, msx1
import sys,re,pickle,shutil;sys.path.insert(0,'./psg2');sys.path.insert(0,'./msx2')
from arr import *
def gioco(R):  # il lettore toglie 2 al volume della C quando suona solo il tono: si rimette qui
    return pacca([(A,B,(C[0],min(15,C[1]+2) if C[1] and not n_ else C[1]),no,(0 if t==0 and n_==0 else t),n_) for A,B,C,no,t,n_ in R])
REC=14;PB=8192//REC;dati=bytearray();tab=[];B0=96
for n,k0,L,P in S:
    if (L-k0)%2: L+=1
    f=gioco(arr(n,k0,L+P));r=[f[i]+f[i+1] for i in range(0,len(f)-1,2)];lo=(L-k0)//2;b=len(dati)//8192
    for i in range(0,len(r),PB): dati+=b''.join(r[i:i+PB]).ljust(8192,b'\xff')
    pos=lambda i:(B0+b+i//PB,0xA000+(i%PB)*REC);tab.append((pos(0),pos(lo),pos(len(r))))
o='FINP equ %d\nBRANIP:\n'%(0xA000+PB*REC)+''.join(''.join('        db %d\n        dw %d\n'%z for z in q) for q in tab)
assert o==open('./bk/psg_vecchia/musica_psg.asm').read(),'indirizzi diversi'
for d in ('msx2/','m2b/'): open('./'+d+'musica_psg.bin','wb').write(dati);open('./'+d+'musica_psg.asm','w').write(o)
p='./msx1/g15/banchi.pkl';K=pickle.load(open(p,'rb'));v=open('./bk/psg_vecchia/musica_psg.bin','rb').read();m0=int(re.search(r'db (\d+)',open('./msx1/g15/musica.asm').read())[1])
K0=pickle.load(open('./bk/psg_vecchia/msx1_g15/banchi.pkl','rb'))
for i in range(len(v)//8192):
    assert bytes(K0[m0+i]).ljust(8192,b'\xff')==v[i*8192:i*8192+8192],i
    K[m0+i]=bytes(dati[i*8192:i*8192+8192])
pickle.dump(K,open(p,'wb'));print('ok banchi',len(dati)//8192)
