import subprocess,sys
R='./orig3/'
K5=len(sys.argv)>2;open('k5.inc','w').write('K5 equ %d\n'%K5)
subprocess.run(['pasmo','fms.asm','fms.bin','fms.sym'],check=True);c=open('fms.bin','rb').read()
d=bytearray(open(R+'n1_slot3.rom','rb').read())
B=50*8192+0x260;v=d[B:B+len(c)];assert len(c)<8192-0x260 and len(set(v))==1,(len(c),set(v));d[B:B+len(c)]=c
assert bytes(d[0x156e:0x1580]).hex()=='1600060b217fc17ad3a07ed3a1142310f6c9',d[0x156e:0x1580].hex()
d[0x156e:0x1580]=bytes.fromhex('3e32320068cd60623e01320068c9').ljust(18,b'\0')
# senza FM il motore usa la strada dell'FM (che tiene la copia dei registri), senza le attese; la terza voce fa da segno
t=0x40e2b;assert bytes(d[t:t+9])==bytes.fromhex('c31e4fc3e14dc3f44d');d[t:t+6]=bytes.fromhex('c3f051c39c4f');u=0x411f0;assert not any(d[u:u+16]);d[u:u+8]=bytes.fromhex('3e01321bedc3a94e')
if K5: # mappa Konami SCC: 5000h 7000h 9000h B000h
    n=0
    for a,b in ((0x7000,0x9000),(0x6800,0x7000),(0x6000,0x5000),(0x7800,0xB000)):
        p=bytes([0x32,a&255,a>>8]);i=d.find(p)
        while i>=0: d[i:i+3]=bytes([0x32,b&255,b>>8]);n+=1;i=d.find(p,i+3)
    print('cambi di banco',n)
open(sys.argv[1],'wb').write(d)
