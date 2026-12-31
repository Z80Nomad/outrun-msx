cd ./msx2p/b2; [ -n "$DATI" ] && bash tutte.sh
cp t01/banchi.asm banchi.asm
python3 ./msx2p/bivio_b.py > bivio.log || exit 1
[ -n "$DATI$SCH" ] && python3 pacchi.py
{ for s in ZIR ZST MIS FUO MISA CORS OGT FRECCE OGB OGA AUTO FUMI CURVE OBT T99 T99P LUN ZFO TPIU PALT; do grep "^$s\s" t01/tappa.sym | sed 's/EQU/equ/'; done; grep NERO t01/datr.asm; } > tappe.asm
for t in 02 03 04 05 06 07 08 09 10 11 12 13 14 15; do for s in ZIR ZST MIS FUO MISA CORS OGT FRECCE OGB OGA AUTO FUMI CURVE OBT T99 T99P LUN ZFO TPIU PALT; do [ "$(grep "^$s\s" t01/tappa.sym)" = "$(grep "^$s\s" t$t/tappa.sym)" ] || echo "DIVERSO $t $s"; done; done
for k in $(seq 1 60); do r=$(pasmo gioco.asm gioco.bin gioco.sym 2>&1); [ -z "$r" ] && break; e=$(echo "$r" | sed -n 's/.*on line \([0-9]*\) of file gioco.asm.*/\1/p' | head -1); echo "$r" | grep -q "out of range" && [ -n "$e" ] || { echo "$r"; exit 1; }; sed -i -e "${e}s/djnz \(.*\)/dec b\n        jp nz,\1/" -e "${e}s/jr /jp /" gioco.asm; done
python3 raster.py || exit 1
for x in nA nB lA lB; do pasmo raster_$x.asm raster_$x.bin raster_$x.sym || exit 1; done
pasmo curva.asm curva.bin curva.sym || exit 1
pasmo curva2.asm curva2.bin curva2.sym || exit 1
sed "s/ARCC_/0$(awk '$1=="arcc"{print $3}' gioco.sym)/" cuci_b.asm > cuci_c.asm
pasmo cuci_c.asm cuci_b.bin cuci_b.sym || exit 1
grep "^FINER" gioco.sym
python3 ./msx2p/cartello_b.py $PWD/ 0 4 13 130 || exit 1
python3 - <<'P'
import re
import re
b=open('gioco.bin','rb').read();assert len(b)==16384,len(b);r=bytearray(b'\xff'*(1<<21));r[:16384]=b
x=open('t01/banchi.bin','rb').read();r[32768:32768+len(x)]=x
x=open('arco.bin','rb').read();r[16384:16384+len(x)]=x
for i,n in enumerate(('nA','nB','lA','lB')):
    q=open('raster_%s.bin'%n,'rb').read();assert len(q)<=8192;o=(24+i)*8192;r[o:o+len(q)]=q
q=open('raster_nA.bin','rb').read();assert len(q)<=0x1800;q=open('cuci_b.bin','rb').read();assert len(q)<=0x800;r[24*8192+0x1800:24*8192+0x1800+len(q)]=q
q=open('curva.bin','rb').read();assert len(q)<=8192,len(q);r[29*8192:29*8192+len(q)]=q;print('curva',len(q));q=open('curva2.bin','rb').read();assert len(q)<=8192;r[28*8192:28*8192+len(q)]=q
m=open('../musica.bin','rb').read();r[32*8192:32*8192+len(m)]=m
import re
for t in range(1,16):
    d='t%02d/'%t;o=(96+(t-1)*8)*8192;q=open(d+'tappa.bin','rb').read();assert len(q)==8192;x=open(d+'banchi.bin','rb').read()
    sy=dict(re.findall(r'^(F[12])\s+EQU 0?([0-9A-F]+)H',open(d+'tappa.sym').read(),re.M));assert int(sy['F1'],16)<=0xCF0E and int(sy['F2'],16)<=0xDEC0,sy
    cif=b''.join(bytes(int(v) for v in l.split('db')[1].split(',')) for l in open(d+'datr.asm').read().split('PALE')[0].split('\n') if ' db ' in l);assert len(cif)==21*96,len(cif)
    p=x[17*8192:19*8192];c=x[4096:25600]+x[25600+4096:51200]+p[:12288]+p[14336:];assert p[12288:14336]==open('t01/banchi.bin','rb').read()[17*8192+12288:17*8192+14336];assert len(c)==7*8192,len(c)
    c+=(q[:0x1000]+q[0x1800:0x1800+0x6C0]+cif).ljust(8192,b'\xff');r[o:o+65536]=c
s=open('schermi.bin','rb').read();assert 216*8192+len(s)<=1<<21;r[216*8192:216*8192+len(s)]=s
s=open('spin.bin','rb').read();assert len(s)<=8192 and 216*8192+len(open('schermi.bin','rb').read())<=244*8192;r[244*8192:244*8192+len(s)]=s
s=open('bivio.bin','rb').read();assert len(s)<=16384;r[245*8192:245*8192+len(s)]=s
for t in range(15):
    o=247*8192+t*4096;r[o:o+4096]=open('t%02d/banchi.bin'%(t+1),'rb').read()[:4096]
x=open('curve_basse.bin','rb').read();r[19*8192:19*8192+len(x)]=x
x=open('strada_bassa.bin','rb').read();r[11*8192:11*8192+len(x)]=x
import pickle
for b_,o_,q in pickle.load(open('inizio.pkl','rb')):
    z=b_*8192+o_;assert set(r[z:z+len(q)])=={255},(b_,o_);r[z:z+len(q)]=q
XP,po=pickle.load(open('alto.pkl','rb'))
for q,(b_,p_) in zip(XP,po):
    z=b_*8192+p_*256;assert len(set(r[z:z+256]))==1 or b_ in (13,14,17,18),(b_,p_);r[z:z+256]=q
open('OUTRUN2P.ROM','wb').write(r);print('ok')
P
python3 ./msxtr/ferrom.py ./msx2p/b2/OUTRUN2P.ROM && mv ./msx2p/b2/OUTRUN2P.ROM.nuova ./msx2p/b2/OUTRUN2P.ROM
