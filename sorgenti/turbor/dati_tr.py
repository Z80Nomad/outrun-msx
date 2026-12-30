# dati di una tappa per il turbo R: parte da dati_t.py della MSX2+, oggetti grandi a misure fitte (grandi.bin)
import os,sys
SRC='./msx2p/g15_v11_prima_alberi2/';T_=int(os.environ['T']);DST='./msxtr/tappe/t%02d/'%T_
sys.path.insert(0,SRC)
s=open('./msxtr/dati_t_base.py').read()   # base di prima dei nuovi alberi MSX2/2+
s=s.replace("from arte_t import *\n","from arte_t import *\nOUT='%s'\nfor _k,_c in {2:{11:(5,6,2)},11:{11:(4,5,1)},14:{11:(3,5,3),12:(2,4,3)}}.get(T,{}).items(): C[_k]=_c;RGB[_k]=np.array(_c)*255/7   # mai la stessa tinta del prato\n"%DST)
i=s.index("    vu=bytes(32)\n    for modo in range(8):");j=s.index("    print('comuni',len(com)")
NUOVO='''
    exec(open('./msxtr/grandi.py').read(),globals())
'''
s=s[:i]+NUOVO.lstrip('\n')+s[j:]
def r(a,b):
    global s
    assert s.count(a)==1,(s.count(a),a);s=s.replace(a,b)
r("r0=[voc(alto,L) for L in VP]","r0=[voc(alto,L) for L in VG]")
r("rs=[voc(ps,L) for L in VP]","rs=[voc(ps,L) for L in VS]")
r("alt=np.array([8+1.28*i for i in range(N)]);mis=[int(np.argmin([abs(a-h)*(1 if h<=a*1.15 else 2) for h in HS])) for a in alt]","mis=MISN")
r("fuori=np.round(hw*1.2+8).astype(int)","fuori=FUON")
# auto vicine (accanto alla Ferrari restano 2 sprite per riga): larghe 32, prima due pezzi pieni con la sagoma, poi i dettagli in OR
r("G_C='./msx2p/g15_v11_prima_alberi2/comune.pkl'","G_C='./msxtr/comune_tr.pkl'")
r("    for s in range(len(WA)):\n        A0,A1=ALT","    exec(open('./msxtr/autovic.py').read(),globals())\n    for s in range(len(WA)):\n        A0,A1=ALT")
r("        VA[0].append(r0);VA[1].append(r1)\n","        if s>=7: r0,r1=vicina(s==8)\n        VA[0].append(r0);VA[1].append(r1)\n")
r("for a in lar];corsia","for a in lar];misa=[m if m<7 else 8 if k_+101>=186 else 7 for k_,m in enumerate(misa)];corsia")
r("    if T==1: pickle.dump","    if 'AUTO' in os.environ: pickle.dump")   # le auto si rifanno solo da sole: AUTO=1 T=1 (due programmi insieme si rovinano ./tmp/au/o.rgba)
# le funzioni devono stare tutte nello stesso spazio dei nomi
exec(compile(s,'dati_tr','exec'),{'__name__':'__main__','__file__':SRC+'dati_t.py'})
