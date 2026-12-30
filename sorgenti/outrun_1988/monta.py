import subprocess,collections,itertools,sys,os
import numpy as np
import arte88 as A
d=bytearray(open('base88.rom','rb').read())
m=open('vr_3.bin','rb').read()[16:]
def ptr(p):
    q=2*8192+p-0x8000;b,lo,hi=d[q:q+3];return (b&127)*8192+(lo|hi<<8)-0xa000
MP=list(range(0x97f9,0x9a90,3))+list(range(0x9d33,0x9d42,3))
use=collections.Counter()
for p in MP:
    o=ptr(p)
    while d[o]: use[d[o+1]]+=d[o];o+=2
def img(p,c):
    o=p*0x4000;r=[]
    for l in range(8):
        b=m[o+0x1000+8*c+l];k=m[o+0x3000+8*c+l];r+=[(k>>4) if b>>(7-x)&1 else k&15 for x in range(8)]
    return r
I=[[img(p,c) for c in range(256)] for p in range(4)]
L=[]
for a in range(1,256):
    for b in range(1,256):
        if a!=b:
            n=max(sum(x!=y for x,y in zip(I[p][a],I[p][b])) for p in range(4))
            if n<=6:L.append((n*use[a],n,a,b))
L.sort();via={};tieni=set()
for w,n,a,b in L:
    if a in via or a in tieni or b in via: continue
    via[a]=b;tieni.add(b)
    if len(via)==15:break
print('tolti',via,'pixel spostati in 200 mappe',sum(w for w,n,a,b in L if via.get(a)==b))
CAR=[0]+sorted(via)
fatte=set()
for p in MP:
    o=ptr(p)
    if o in fatte: continue
    fatte.add(o)
    while d[o]:
        d[o+1]=via.get(d[o+1],d[o+1]);o+=2
open('car.inc','w').write('        db '+','.join(map(str,CAR+list(range(1,17))))+'\n')
open('mio.inc','w').write(''.join('        db '+','.join('1' if c+i in CAR else '0' for i in range(16))+'\n' for c in range(0,256,16)))
# pose
S=5;out=b''
for k in range(1,10):
    if not os.path.exists('posa_%d.bin'%k): k={4:5,6:5,7:8,9:8}[k]; print('posa mancante, uso',k)
    im=A.posa(k);o,_=A.tile(im,S)
    P=b'';C=b''
    for r in range(4):
        for c in (0,1):
            for l in range(8):
                s=list(o[r*8+l,16+8*c:24+8*c]);cc=sorted(set(s),key=lambda z:(z==S,z));f=cc[0];g=cc[1] if len(cc)>1 else S
                P+=bytes([sum((1<<(7-i)) for i in range(8) if s[i]==f)]);C+=bytes([int(f)<<4|int(g)])
    out+=P+C
open('pose.bin','wb').write(out)
r=subprocess.run(['pasmo','cielo2.asm','cielo2.bin','cielo2.sym'],capture_output=True,text=True);assert not r.stdout and not r.stderr,r.stdout+r.stderr
R_={l.split()[0]:int(l.split()[2].rstrip('H'),16) for l in open('cielo2.sym')};open('ram.inc','w').write(''.join('%s equ %d\n'%(k,R_[k]) for k in('SK','GR','PTR','B0','BD','TAB')))
for f in('centro','sale'):
    r=subprocess.run(['pasmo',f+'.asm',f+'.bin',f+'.sym'],capture_output=True,text=True);
    if r.returncode or r.stdout or r.stderr: print(r.stdout,r.stderr);sys.exit(1)
c=c0=open('centro.bin','rb').read();print('centro',len(c),'fino a',hex(0xb620+len(c)));assert 0xb620+len(c)<=0xc000
o=32*8192+0x1620;assert not any(d[o:o+len(c)]);d[o:o+len(c)]=c
s=open('sale.bin','rb').read();assert len(s)<=0x787c-0x783b,len(s);d[0x383b:0x383b+len(s)]=s
Y={l.split()[0]:int(l.split()[2].rstrip('H'),16) for l in open('sale.sym')}
open('tr.inc','w').write('TRA equ %d\nH3A equ %d\n'%(Y['tr'],Y['h3']))
r=subprocess.run(['pasmo','x1.asm','x1.bin'],capture_output=True,text=True);assert not r.stderr and not r.stdout,r.stderr+r.stdout
q=open('x1.bin','rb').read();assert len(q)==0x1f+6;d[0x5764:0x5764+13]=q[:13];d[0x5783:0x5783+6]=q[0x1f:]
r=subprocess.run(['pasmo','alto.asm','alto.bin'],capture_output=True,text=True);assert not r.stderr and not r.stdout
r=subprocess.run(['pasmo','coda.asm','coda.bin'],capture_output=True,text=True);assert not r.stderr and not r.stdout,r.stderr+r.stdout
q=open('alto.bin','rb').read();assert len(q)<=12 and not any(d[0x1314:0x1320]);d[0x1314:0x1314+len(q)]=q
c=open('coda.bin','rb').read();assert len(c)<=22;d[2*8192+0x1fea:2*8192+0x1fea+len(c)]=c
def P(a,old,new):
    p=a-0x4000 if a<0x8000 else 2*8192+a-0x8000;old=bytes.fromhex(old);assert d[p:p+len(old)]==old,(hex(a),d[p:p+len(old)].hex());d[p:p+len(new)]=new
P(0x77f3,'3ac1c0',b'\xcd'+0x5314.to_bytes(2,'little'))
P(0x79d1,'cd207a',b'\xcd'+Y['h2'].to_bytes(2,'little'))
P(0x7937,'cd3197',b'\xcd\x64\x97');P(0x794d,'cd3197',b'\xcd\x64\x97')
P(0x86b3,'cd3197',b'\xcd'+Y['h3'].to_bytes(2,'little'))
P(0x77df,'ee01',b'\xe6\xfe')
# cielo: copia in RAM all'avvio (stub a 7590h, banco 32), ganci
q=open('cielo2.bin','rb').read();assert len(q)<=160,len(q);z=0xb620+len(c0);assert z+len(q)<=0xc000,hex(z+len(q));o=32*8192+z-0xa000;assert not any(d[o:o+len(q)]);d[o:o+len(q)]=q
o=32*8192+0x1590;old=bytes(d[o:o+13]);assert old[-3]==0xc3
w=z-0xa000+0x6000
d[o:o+24]=old[:10]+b'\x21'+w.to_bytes(2,'little')+b'\x11'+R_['SK'].to_bytes(2,'little')+b'\x01'+len(q).to_bytes(2,'little')+b'\xed\xb0'+old[-3:]
x=o+21;assert not any(d[x+3:x+3+13]);d[x:x+16]=b'\x21\xd0\xf7\x11\xd1\xf7\x01\x1b\x00\x36\x00\xed\xb0'+old[-3:]   # variabili a zero: sulla macchina vera la memoria all'avvio e' sporca
P(0x41bb,'f5c5ed',b'\xc3'+R_['PAL'].to_bytes(2,'little'))
P(0x52f4,'000000',b'\xcd'+R_['QUA'].to_bytes(2,'little'))
P(0x818a,'3e0e',b'\x3e\x0c')   # il primo passo della sfumatura fra le tappe leggeva la riga della tappa dopo: lampo arancione
P(0x855d,'0609',b'\x06\x0a')
vu=bytes.fromhex('3a44c0473a2dc0fe173807fe27300bc39d8f78b7ca358fc39d8f78b7c2358fc39d8f');nu=bytes.fromhex('3a2dc0fe173a44c038123a2dc0fe27da858f3a44c0b7c2358fc3858fb7ca358f18f7')
P(0x8ebc,vu.hex(),nu)
# scelta nascosta dell'originale (tasto tenuto premuto all'avvio): E = facile (+4 s), H = difficile, da -1 a -10 s a ogni tappa e alla partenza
import scelta
for f in('scelta','scelta0'):
    r=subprocess.run(['pasmo',f+'.asm',f+'.bin',f+'.sym'],capture_output=True,text=True);assert not r.stdout and not r.stderr,r.stdout+r.stderr
q=open('scelta0.bin','rb').read();assert len(q)<=0x59f9-0x59c2,len(q);d[0x19c2:0x19c2+len(q)]=q
v=(0x59c2+len(q)-8).to_bytes(2,'little');P(0x58d2,'c2f959',b'\xc2'+v);P(0x58f2,'c2f959',b'\xc2'+v)
q=open('scelta.bin','rb').read();q=b'\x21\x0e\xa0\x11\x50\xc9\x01'+len(q).to_bytes(2,'little')+b'\xed\xb0\xc3\x50\xc9'+q;o=47*8192;assert not any(d[o:o+len(q)]);d[o:o+len(q)]=q;print('scelta',len(q))
# strada blu -> grigia nelle tappe 8 e 14 (si confondeva con alberi e cielo)
for a_,v_,n_ in ((0x35acc,'13011301130113013102','34033403340334033102'),(0x35b8c,'05010501050105014407','44044404440444044407')):
    assert d[a_-8:a_+2]==bytes.fromhex(v_);d[a_-8:a_+2]=bytes.fromhex(n_)
open('n1.rom','wb').write(d);print('spazio rimasto',0xc000-z-len(q))

# variante col cielo di sempre: sfuma = ret
Q_={l.split()[0]:int(l.split()[2].rstrip('H'),16) for l in open('centro.sym')};o=32*8192+Q_['sfuma']-0xa000;assert d[o]==0x3a;d[o]=0xc9
open('n1_liscio.rom','wb').write(d)

