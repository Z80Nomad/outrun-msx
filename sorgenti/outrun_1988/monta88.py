import subprocess,sys
sys.path.insert(0,'./psg2');sys.path.insert(0,'./scc')
from arr import arr,pacca,note,S
import importlib.util as _u;_s=_u.spec_from_file_location('encscc','./scc/enc.py');enc=_u.module_from_spec(_s);_s.loader.exec_module(enc)
Q=[]
for n,k0,L,P in S:                       # canzoni 0 1 2 del gioco = Magical, Splash, Passing
    F=[bytes([min(x[0],254)])+x[1:] for x in pacca(arr(n,k0,L+P))];Q.append((F,L-k0))
GIU=2   # musica due punti sotto, gli effetti della macchina si devono sentire
def piu_piano(f):
    f=bytearray(f)
    for i in (1,3,5):
        v=f[i]>>4
        if v: f[i]=f[i]&15|max(1,v-GIU)<<4
    return bytes(f)
Q=[([piu_piano(f) for f in F],l) for F,l in Q]
Q=[Q[0],Q[2],Q[1]];FLU,INI=enc.comprimi(Q,[(b,0) for b in range(64,128)]);print('flusso: banchi',len(FLU),'byte',sum(len(x) for _,_,x in FLU))
D_={b:x for b,_,x in FLU}
for (q,l),(b,a) in zip(Q,INI):           # prova: come il lettore del gioco
    c=0;v=[];M=lambda b,a:D_[b][a-0xA000]
    while len(v)<2*len(q)-l:
        if M(b,a)==255:
            nb,x,h,k=(M(b,a+j) for j in (1,2,3,4))
            if k: rit=(b,a+5);c=k
            b,a=nb,x|h<<8;continue
        v.append(bytes(M(b,a+j) for j in range(7)));a+=7
        if c:
            c-=1
            if c==0: b,a=rit
    assert v==q+q[l:]
open('brani.inc','w').write('BRANI:\n'+''.join('        db %d\n        dw %d\n'%x for x in INI))
R='./orig3/'
K5=len(sys.argv)>2;open('k5.inc','w').write('K5 equ %d\n'%K5)
subprocess.run(['pasmo','fms.asm','fms.bin','fms.sym'],check=True);c=open('fms.bin','rb').read()
d=bytearray(open(R+'n1_slot3.rom','rb').read())
B=50*8192+0x260;v=d[B:B+len(c)];assert len(c)<8192-0x260 and len(set(v))==1,(len(c),set(v));d[B:B+len(c)]=c
assert bytes(d[0x156e:0x1580]).hex()=='1600060b217fc17ad3a07ed3a1142310f6c9',d[0x156e:0x1580].hex()
d[0x156e:0x1580]=bytes.fromhex('3e32320068cd60623e01320068c9').ljust(18,b'\0')
# senza FM il motore usa la strada dell'FM (che tiene la copia dei registri), senza le attese; la terza voce fa da segno
t=0x40e2b;assert bytes(d[t:t+9])==bytes.fromhex('c31e4fc3e14dc3f44d');d[t:t+6]=bytes.fromhex('c3f051c39c4f');u=0x411f0;assert not any(d[u:u+16]);d[u:u+8]=bytes.fromhex('3e01321bedc3a94e')
assert bytes(d[0x3c000+0x516d:0x3c000+0x5170])==bytes.fromhex('cd0350');d[0x3c000+0x516d:0x3c000+0x5170]=bytes.fromhex('cd0052')
p=0x3c000+0x5200;assert not any(d[p:p+8]);d[p:p+8]=bytes.fromhex('3e013298edc30350')     # parte una canzone: segno per il lettore
d=d.ljust(1<<20,b'\xff')
for b,_,x in FLU: d[b*8192:b*8192+len(x)]=x
if K5: # mappa Konami SCC: 5000h 7000h 9000h B000h
    n=0
    for a,b in ((0x7000,0x9000),(0x6800,0x7000),(0x6000,0x5000),(0x7800,0xB000)):
        p=bytes([0x32,a&255,a>>8]);i=d.find(p)
        while i>=0: d[i:i+3]=bytes([0x32,b&255,b>>8]);n+=1;i=d.find(p,i+3)
    print('cambi di banco',n)
open(sys.argv[1],'wb').write(d)
