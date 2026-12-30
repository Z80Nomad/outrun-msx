import sys
b=bytearray(open('base.rom','rb').read());f=open('acc2.bin','rb').read();print('codice',len(f));assert len(f)<=316
S={l.split()[0]:int(l.split()[2].rstrip('H'),16) for l in open('acc2.sym')}
o=2*8192+0x1EC4;b[o:o+len(f)]=f
def P(a,old,new):
    p=a-0x4000 if a<0x8000 else 2*8192+a-0x8000;old=bytes.fromhex(old);assert b[p:p+len(old)]==old,(hex(a),b[p:p+len(old)].hex());b[p:p+len(new)]=new
j=lambda n:b'\xc3'+S[n].to_bytes(2,'little')
P(0x877c,'4e234623eb',j('cerca'));P(0x9780,'79c6ff78ce00',j('manda'));P(0x9761,'79c6ff78ce00',j('manda'))
P(0x790b,'af210039',j('nomi'));P(0x78f0,'3219c8',j('cambia'))
P(0x850c,'cd1a73',j('posa'));P(0x77fe,'2a2bc8',j('blo1'));P(0x7814,'2a2dc8',j('blo2'));P(0x785d,'1197c1',j('blo3'))
q=open('pos0.bin','rb').read();assert len(q)<=29;P(0x5303,'00'*len(q),q);P(0x84dd,'3a09c0',b'\xc3\x03\x53')
open('p3.rom','wb').write(b)
f=open('cielo.bin','rb').read();assert len(f)<=0x777d-0x76cb;p=0x36cb
b[p:p+len(f)]=f;C={l.split()[0]:int(l.split()[2].rstrip('H'),16) for l in open('cielo.sym')}
P(0x55c5,'cd1041',b'\xcd'+C['passo'].to_bytes(2,'little'))
open('p4.rom','wb').write(b)
c=bytearray(b);c[0x15c5:0x15c8]=bytes.fromhex('cd1041');open('p4n.rom','wb').write(c)
