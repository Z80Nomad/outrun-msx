# musica SCC automatica nella versione MSX2: si applica agli .asm fatti da fai15.py. K5=1 = mappa Konami SCC
import sys,os,re;sys.path.insert(0,'./scc')
import enc,pickle
K5=int(os.environ.get('K5','0'));G='./msx2/g15/'
g=open(G+'gioco.asm').read();m=open(G+'menu.asm').read();t=open(G+'tras.asm').read()
def r(s,a,b,n=1):
    assert s.count(a)==n,(s.count(a),a);return s.replace(a,b)
g=r(g,"        ld (FMC),a\n        ld (FMP),a\n","""        ld (FMC),a
        ld (FMP),a
        call cercas           ; senza FM: SCC se c'e', se no PSG
        ld a,(FMP)
        or a
        jr nz,is1
        ld a,(SCT)
        or a
        jr z,is1
        ld a,2
        ld (FMP),a
is1:
""")
g=r(g,"tic1:   ld a,(TICM)\n","""tic1:   ld a,(FMP)
        cp 2
        jr nz,tic0
        push bc
        push de
        push hl
        call suscc
        jp tic3
tic0:   ld a,(TICM)
""")
g=r(g,"        ld a,(MBA)\n        ld (7800h),a\n        ld hl,(MPA)\n        ld a,(FMP)\n        or a\n        jr z,ga1\n","""        ld a,(FMP)
        cp 2
        jr nz,ga0
        call suscc
        call mzk
        jr ga2
ga0:    or a
        ld a,(MBA)
        ld (7800h),a
        ld hl,(MPA)
        jr z,ga1
""")
g=r(g,"        ld a,(MBK+1)\n        ld (7800h),a\n        ld hl,(MPB)\n        ld a,(FMP)\n        or a\n        jr z,gb2\n","""        ld a,(FMP)
        cp 2
        jr nz,gb0
        call suscc
        jr gb3
gb0:    or a
        ld a,(MBK+1)
        ld (7800h),a
        ld hl,(MPB)
        jr z,gb2
""")
g=r(g,"        ld (MPA),hl\n        in a,(0AAh)           ; tasti 1 2 3: canzone\n","        ld (MPA),hl\nmzk:    in a,(0AAh)           ; tasti 1 2 3: canzone\n")
g=r(g,"brano:  ld (MCN),a\n        ld c,a\n","""brano:  ld (MCN),a
        ld c,a
        ld a,(FMP)
        cp 2
        ld a,c
        jr nz,br0
        add a,a
        add a,c
        ld c,a
        ld b,0
        ld hl,BRANIS
        add hl,bc
        ld de,SPB
        ld bc,3
        ldir
        xor a
        ld (SCB_),a
        ret
br0:
""")
g=r(g,"su1:    ld a,(FMP)            ; con la musica PSG niente motore: solo le botte\n        or a\n        jr nz,su5\n","""su1:    ld a,(FMP)            ; con la musica PSG niente motore: solo le botte
        cp 2
        jr nz,su1b
        xor a                 ; con l'SCC la voce C e' dei tamburi: si tocca solo per gomme e botte
        ld (SOLO),a
        ex de,hl
        ld hl,1500
        or a
        sbc hl,de
        ld a,8                ; il motore un gradino sotto: l'SCC suona piu' piano dell'FM
        out (0A0h),a
        ld a,11
        out (0A1h),a
        ld a,9
        out (0A0h),a
        ld a,10
        out (0A1h),a
        ld a,(SGO)
        ld c,a
        ld a,(URT)
        or c
        jr nz,su1c
        ld a,(SBU)
        or a
        jp z,fm0
        xor a
        ld (SBU),a
        ld a,10
        out (0A0h),a
        xor a
        out (0A1h),a
        jp fm0
su1c:   ld (SBU),a
        jr su7
su1b:   or a
        jr nz,su5
""")
g=r(g,"        sbc hl,de\n        ld a,5\n        out (0A0h),a\n","        sbc hl,de\nsu7:    ld a,5\n        out (0A0h),a\n")
B,ini=enc.fai([(b,0) for b in (22,23,26,27,28,29,30,31,126,127,128,129,130,231,232,233,234,235,236)]);pickle.dump(B,open(G+'scc.pkl','wb'))
g=r(g,'        include "musica_psg.asm"\n','        include "musica_psg.asm"\nBRANIS:\n'+''.join('        db %d\n        dw %d\n'%x for x in ini)+
 'SV equ 0EC00h\nBKS equ SV+14\nSBU equ SV+15\nKBA equ %s\nK5 equ %d\n        include "../../scc/suonascc.asm"\n'%('0B000h' if K5 else '7800h',K5))
g=r(g,"        add a,BTAP\n        ld (SBK),a\n","        add a,BTAP\n        cp BTAP+30            ; la tappa 7 sta prima: il banco 127 in 8000h accenderebbe l'SCC\n        jr nz,sbk1\n        ld a,17\nsbk1:   ld (SBK),a\n")
t=r(t,"        add a,BTAP\n        ld (TSB),a\n","        add a,BTAP\n        cp BTAP+30\n        jr nz,sbk2\n        ld a,17\nsbk2:   ld (TSB),a\n")
a=m.index("        ld a,(FMC)\n        or a\n        jr z,ti3b\n");b=m.index("        ld hl,PSGZ\n        ld b,4\nti3e:")
m=m[:a]+"""        ld a,(FMP)            ; FM -> SCC -> PSG, solo quelli che ci sono
        ld c,a
        dec a
        jr nz,tp1
        ld a,(SCT)
        or a
        jr z,tp3
        ld a,2
        jr tp3
tp1:    dec a
        jr z,tp3              ; dall'SCC al PSG
        ld a,(FMC)
        or a
        jr nz,tp3
        ld a,(SCT)
        or a
        jr z,tp3
        ld a,2
tp3:    cp c
        jr z,ti3b
        ld (FMP),a
        call sczit
        ld a,(FMC)
        or a
        jr z,tp4
        ld d,20h              ; zitte tutte le voci FM
        ld b,9
ti3c:   ld a,d
        out (7Ch),a
        xor a
        nop
        nop
        out (7Dh),a
        ld a,12
ti3d:   dec a
        jr nz,ti3d
        inc d
        djnz ti3c
        ld a,0Eh
        out (7Ch),a
        ld a,20h
        nop
        nop
        out (7Dh),a
tp4:
"""+m[b:]
F={'gioco':g,'menu':m,'tras':t}
for f in ('sema','biv','cartello'): F[f]=open(G+f+'.asm').read()
if K5:
    n=0
    for f in F:
        s=F[f];n+=s.count('ld (7000h),a')
        s=s.replace('ld (7000h),a','ld (9000h),a\n        ld (BKS),a').replace('ld (7800h),a','ld (0B000h),a').replace('ld (6000h),a','ld (5000h),a').replace('ld (6800h),a','ld (7000h),a')
        F[f]=s
    print('Konami SCC, cambi in 8000h:',n)
for f in F: open(G+f+'.asm','w').write(F[f])
