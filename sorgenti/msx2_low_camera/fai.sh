cd ./m2b/b2
[ -n "$DATI" ] && { python3 dati15.py || exit 1; }
[ -n "$SCH" ] && { python3 pacchi2.py || exit 1; }
python3 fai15.py || exit 1
grep -v NERO ./msx2p/b2/tappe.asm > tappe.asm
python3 ../bassa_asm.py || exit 1
python3 ../toppa2.py || exit 1
for k in $(seq 1 90); do r=$(pasmo gioco.asm gioco.bin gioco.sym 2>&1); [ -z "$r" ] && break; e=$(echo "$r" | sed -n 's/.*on line \([0-9]*\) of file \([a-z0-9_]*.asm\).*/\1 \2/p' | head -1); set -- $e; echo "$r" | grep -q "out of range" && [ -n "$1" ] || { echo "$r"; exit 1; }; sed -i -e "${1}s/djnz \(.*\)/dec b\n        jp nz,\1/" -e "${1}s/jr /jp /" $2; done
grep "^FINER" gioco.sym
sed -i "s/SPR_/0$(awk '$1=="SPR"{print $3}' gioco.sym)/" curva.asm; pasmo curva.asm curva.bin curva.sym || exit 1
python3 raster15.py || exit 1
for x in n l; do pasmo raster_$x.asm raster_$x.bin raster_$x.sym || exit 1; done
python3 cartello_c.py $PWD/ 0 8 13 129 || exit 1
python3 - <<'P'
b=open('gioco.bin','rb').read();assert len(b)==16384,len(b);r=bytearray(b'\xff'*(1<<21));r[:16384]=b
def m(k,f,n):
    x=open(f,'rb').read();assert len(x)<=n*8192,(f,len(x));r[k*8192:k*8192+len(x)]=x
m(2,'arco.bin',2);m(4,'comune.bin',12);m(16,'curva.bin',1);m(24,'raster_n.bin',1);m(25,'raster_l.bin',1);m(32,'../musica.bin',64);m(96,'tappe.bin',75);m(171,'../musica_psg.bin',32);m(204,'schermi.bin',52)
import pickle,os
r[17*8192:22*8192]=r[126*8192:131*8192];r[126*8192:131*8192]=b'\xff'*40960
for b_,o_,q in pickle.load(open('scc.pkl','rb')):
    z=b_*8192+o_;assert set(r[z:z+len(q)])=={255},b_;r[z:z+len(q)]=q
for b_,o_,q in pickle.load(open('inizio.pkl','rb')):
    z=b_*8192+o_;assert set(r[z:z+len(q)])=={255},(b_,o_);r[z:z+len(q)]=q
K='K' if os.environ.get('K5')=='1' else '';open('OUTRUN2%s.ROM'%K,'wb').write(r);print('ok')
P
N=OUTRUN2; [ "$K5" = 1 ] && N=OUTRUN2K
python3 ./msxtr/ferrom.py $PWD/$N.ROM && mv $PWD/$N.ROM.nuova $PWD/$N.ROM
