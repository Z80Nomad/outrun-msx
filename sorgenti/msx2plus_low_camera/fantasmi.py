# al cambio di modo (riga 129) il video legge per un attimo i disegni 56-57 come posti di sprite: li' niente byte 113-130 nelle posizioni pari
import re,sys
f=sys.argv[1];D=sys.argv[2];r=bytearray(open(f,'rb').read())
bad=lambda p:100*sum(113<=p[z]<=130 for z in range(0,32,2))+sum(98<=p[z]<=130 for z in range(0,32,2))   # 98: sprite ingranditi (cartelloni)
for t in range(1,16):
    o=(96+(t-1)*8)*8192;sy={k:int(v,16) for k,v in re.findall(r'^(\w+)\s+EQU 0?([0-9A-F]+)H',open(D+'t%02d/tappa.sym'%t).read(),re.M)}
    for k in range(5):
        T=o+43008+2048*(1+k);l=o+7*8192+0x1000+sy['la%d'%k]-0xD800;n=r[l];cel=sorted({r[l+1+6*i+2]//4 for i in range(n)})
        P={c:bytes(r[T+c*32:T+c*32+32]) for c in cel};B={c:bad(P[c]) for c in cel}
        if t==1: print('posa',k,'celle',cel,'difetti',[B[c] for c in cel])
        for d in (56,57):
            if d not in P: continue
            if bad(P[d]):
                g=sorted([c for c in cel if c not in (56,57) and bad(P[c])<bad(P[d])],key=lambda c:bad(P[c]))
                if not g:
                    if t==1: print('  senza scambio',k,d);
                    continue
                c=g[0]
                if t==1: print('  posa',k,d,'<->',c,'resta',bad(P[c]))
                P[c],P[d]=P[d],P[c]
                for q in (c,d): r[T+q*32:T+q*32+32]=P[q]
                for i in range(n):
                    a=l+1+6*i+2;v=r[a]//4
                    if v in (c,d): r[a]=4*(d if v==c else c)
open(f,'wb').write(r)
