# dopo fai15.py e prima di toppa2.py: orizzonte alla riga 128 (SHY=29), strada 83 righe, cruscotto a riga 144 della pagina 3
import re
class T:
    def __init__(s,f): s.f=f;s.s=open(f).read()
    def r(o,a,b,n=1): assert o.s.count(a)==n,(o.f,o.s.count(a),a[:100]);o.s=o.s.replace(a,b)
    def w(o): open(o.f,'w').write(o.s)
ym=lambda c:int(round(c*82/111))
g=T('gioco.asm')
g.r("        ld hl,8800h\n        ld de,8800h\n        ld bc,8*256+4\n        call lungo\n","        ld hl,8800h\n        ld de,0C800h          ; riga 144 della pagina 3\n        ld bc,8*256+4\n        call lungo\n        ld de,0D000h          ; quattro righe scure di scorta, per il cambio alla riga 16\n        ld c,4\n        call vset\n        ld bc,2\n        ld a,NERO*17\ncbu1:   out (98h),a\n        djnz cbu1\n        dec c\n        jr nz,cbu1\n")
g.r("        ld hl,8000h\n        ld de,9000h\n        ld bc,26*256+4\n        call lungo\n","        ld hl,8000h\n        ld de,8800h\n        ld bc,32*256+4\n        call lungo\n        ld a,(SBK)\n        add a,2\n        ld (LBK),a\n        ld (7000h),a\n        ld hl,8000h\n        ld de,0A800h\n        ld bc,8*256+4\n        call lungo\n")
g.r("        add a,16\n        rrca\n        ld d,a\n        and 80h\n        srl e\n","        add a,144\n        rrca\n        ld d,a\n        and 80h\n        srl e\n")
g.r("        add a,83\n        ld (CMD2+6),a\n","        add a,96\n        ld (CMD2+6),a\n")
# registri
g.r("        outr 16h,0\n        outr 7Fh,2\n        outr 16,23\n        outr 90,19            ; la riga da guardare prima di r9sped (R23 = 16: vale 74)\n","        outr 16h,0\n        outr 7Fh,2\n        outr 144,23           ; cruscotto: righe 144-159 della pagina 3; alla riga 16 si passa a zero (cambio16)\n        outr 159,19           ; la riga 15\n        outr 0Ah,8            ; niente sprite sul cruscotto (i pali della partenza)\n")
g.r("        ld a,109\n        sub b\n","        ld a,122\n        sub b\n",2)
g.r("orol:   ld a,85\n","orol:   ld a,85\n") if "orol:   ld a,85" in g.s else None
# conti della strada: tabella delle righe
g.r("centro: ld a,(RTN+1)          ; C = riga -> DE = centro della strada, B = 0\n        ld h,a\n        ld l,c\n","centro: ld a,c                ; C = riga vecchia (distanza) -> DE = centro della strada, B = 0\n        add a,128\n        ld l,a\n        ld h,YT/256\n        ld l,(hl)\n        ld a,(RTN+1)\n        ld h,a\n")
g.r("""        add hl,de
        sra h                 ; meta'""","""        ld b,h                ; strada piu' larga: x1,875
        ld c,l
        ld h,d
        ld l,e
        add hl,hl
        or a
        sbc hl,bc
        sra h                 ; meta'""")
g.r("        add a,100\n        ld (ix+2),a\n","        ld l,a\n        ld h,YT/256\n        ld a,(hl)\n        ld (ix+2),a\n")
g.r("        add a,101\n        ld (iy+2),a\n","        ld l,a\n        inc l\n        ld h,YT/256\n        ld a,(hl)\n        ld (iy+2),a\n")
g.r("        add a,15\n        db 0FDh\n        ld l,a","        dec a\n        db 0FDh\n        ld l,a");g.r("cp 114\n","cp 127\n",2);g.r("        cp 84\n","        cp 113\n",2)
g.r("fr_4:   ex af,af'\n        ld a,52\n","fr_4:   ex af,af'\n        ld a,36\n")
# auto: 10 misure per tinta, niente ruote da sole all'orizzonte
g.r("        dec l\n        jr nz,ub1\n        add a,9\n","        dec l\n        jr nz,ub1\n        add a,10\n")
g.r("        ld (iy+1),h\n        ; tamponamento\n","        ld (iy+1),h\n        ld a,c                ; all'orizzonte si vedrebbero solo le ruote\n        cp 2\n        jr nc,uax\n        ld (iy+1),128\nuax:    ; tamponamento\n")
# testacoda: la prima vista nel posto della posa che non si vede
g.r("        ld (ARCF),a\n        ld (GFA),a\n        ld (NCP),a\n","        ld (ARCF),a\n        ld (GFA),a\n        ld (NCP),a\n        ld a,(POSA)\n        cp 2\n        ld a,0\n        adc a,a\n        ld (GSL),a\n")
# il giro: alla riga 16 il registro 23 passa a zero, con un'interruzione mentre si fanno i conti (niente video, li')
g.r("        call avanza\n        call fisica\n        call fas2\n        call costrt\n        call fas2\n        call riga99           ; con gli stessi oggetti degli elenchi appena fatti\n        call bvst\n        call trini\n        call calc\n","        call avanza\n        call apri16\n        call fisica\n        call costrt\n        call chiu16\n        call fas2\n        call riga99           ; con gli stessi oggetti degli elenchi appena fatti\n        call bvst\n        call trini\n        call calc\n")
i=g.s.index("        call bvb\n        call tvu\n        call scambia\n");j=g.s.index("gb1:    call fas2\n",i);k=g.s.index("        call fas2\n        call bassi\n",j)
b=g.s[i:j];p=g.s[j:k]
b=b.replace("        call bvb\n","",1)
_m="        ld a,(FMP)\n" if "        ld a,(FMP)\n" in b else None;q=b.index("        ld a,(MBK+1)\n")
g.s=g.s[:i]+b[:q]+"        call apri16\n"+b[q:]+p.replace("gb1:    call fas2\n","gb1:\n")+"        call chiu16\n        call bvb\n"+g.s[k:]
g.r("; scambio: tutto quello che e' pronto diventa visibile\n","""; mentre si fanno i conti: alla riga 15 (R19 = 159) un'interruzione mette a zero il registro 23
apri16: ld hl,39h
        ld a,(38h)
        cp 0C3h
        jr z,ap2
        cp 6                  ; c'e' il nostro programma in pagina 0?
        jr nz,ap3
ap2:    ld a,0C3h
        ld (38h),a
        ld hl,int16
        ld (39h),hl
ap3:    xor a
        ld (F16),a
        ei
        ret
int16:  push af
        outr 0,23
        outr 8,8              ; da qui si rivedono gli sprite
        outr 98,19            ; la riga da guardare prima di r9sped
        in a,(99h)
        ld a,1
        ld (F16),a
        pop af
        ret
chiu16: ld a,(F16)
        or a
        jr z,chiu16
        di
        ld a,6
        ld (38h),a
        ld hl,100Bh
        ld (39h),hl
        ret
F16     equ 0EBEEh
SHY     equ 29
; scambio: tutto quello che e' pronto diventa visibile
""")
# fumo davanti alle gomme: posti 0 e 1, la Ferrari passa a 2-13, gli altri dal 14
g.r("        ld e,192\n        ld c,4\n        call vset\n        ld a,(NB)\n","        ld e,224\n        ld c,4\n        call vset\n        ld a,(NB)\n")
g.r("        ld d,a\n        ld e,48\n        ld c,4\n        call vset\n        ld a,(NB)\n","""        ld d,a
        ld e,0
        ld c,4
        push de
        call vset
        ld hl,(FUP)
        ld c,98h
        outi
        outi
        outi
        outi
        inc hl
        inc hl
        outi
        outi
        outi
        outi
        pop de
        ld e,56
        ld c,4
        call vset
        ld a,(NB)
""")
g.r("""        ld b,a                ; posto
        ld a,(PSP)
        cp (hl)
        ret z
        ld (hl),a
        call listaf
        push hl
        push bc
        ld d,b
        ld e,0
""","""        ld b,a                ; posto
        ld a,(hl)
        inc a
        jr nz,fe0
        push hl               ; blocco nuovo: anche i colori del fumo
        push bc
        ld d,b
        ld e,0
        ld c,4
        call vset
        ld a,2
fe00:   ld hl,(FUMI+4)
        ld bc,1098h
        otir
        dec a
        jr nz,fe00
        pop bc
        pop hl
fe0:    ld a,(PSP)
        cp (hl)
        ret z
        ld (hl),a
        call listaf
        push hl
        push bc
        ld d,b
        ld e,32
""")
g.r("""        inc d
        inc d
        ld e,0
        ld c,4
        call vset
        pop hl
        ld a,12
""","""        inc d
        inc d
        ld e,8
        ld c,4
        call vset
        pop hl
        ld a,12
""")
i=g.s.index("cb2:                          ; il fumo");j=g.s.index("cb3:    xor a\n",i)
g.s=g.s[:i]+"""cb2:    ld hl,FUNO            ; fumo: niente con un'auto di fianco o in testacoda (al massimo 8 sprite per riga)
        ld (FUP),hl
        ld a,(SGO)
        or a
        jr z,cb3
        ld a,(CRA)
        or a
        jr nz,cb3
        ld hl,OC+1
        call fuv
        jr nc,cb3
        ld hl,OC+7
        call fuv
        jr nc,cb3
        ld a,(CONT)           ; due sbuffi alle ruote
        and 6
        add a,a
        ld c,a
        add a,a
        add a,c
        ld c,a
        ld b,0
        ld hl,FUMI
        add hl,bc
        ld (FUP),hl
        jr cb3
fuv:    ld a,(hl)             ; riporto = non da' fastidio
        cp 128
        ccf
        ret c
        inc l
        inc l
        ld a,(hl)
        cp 75
        ret
FUNO:   db 217,0,0,0,0,0,217,0,0,0
FUP     equ 0E3F2h
"""+g.s[j:]
# elenchi di sopra: subito dopo lo scambio (sono quelli in mostra), prima i posti; intanto si guarda se passa la riga 16
i=g.s.index("sopra:  ld a,(SCA)\n");j=g.s.index("        jp posiz\n",i)+len("        jp posiz\n")
g.s=g.s[:i]+"""sopra:  xor a
        ld (F16),a
        in a,(99h)
        ld a,(SCA)
        add a,a
        add a,a
        add a,0E0h
        ld d,a
        ld e,PVU*16
        push de
        inc d
        inc d
        ld e,0
        ld c,4
        call vset
        ld b,PVU              ; i primi posti vuoti: il video vero li guarda ancora mentre la tabella cambia, e ci disegnava pezzi di Ferrari all'orizzonte
so0:    ld a,217
        out (98h),a
        nop
        nop
        out (98h),a
        nop
        nop
        out (98h),a
        nop
        nop
        out (98h),a
        djnz so0
        ld a,(NT)
        ld hl,TA
        call posiz
        pop de
        ld c,4
        call vset
        ld a,(NT)
        ld hl,TA
        or a
        ret z
        ld c,98h
        ld de,4
        add hl,de
        ld (TMP),sp
        ld sp,hl
so1:    ex af,af'
        pop hl
        rept 16
        outi
        endm
        pop de
        pop de
        in a,(99h)
        rrca
        jr nc,so2
        outr 0,23
        outr 8,8
        outr 98,19
        ld a,1
        ld (F16),a
so2:    ex af,af'
        dec a
        jp nz,so1
        ld sp,(TMP)
        ret
PVU     equ 11
apri1b: ld a,(F16)
        or a
        ret nz
        jp apri16
"""+g.s[j:]
i=g.s.index("        call scambia\n");j=g.s.index("        call apri16\n",i);b=g.s[i:j]
fa=b[len("        call scambia\n"):].replace("        call sopra\n","").replace("        pop af\n        call nz,fas2\n        call fas2\n","        pop af\n        call nz,fas2\n")
g.s=g.s[:i]+"        call scambia\n        call sopra\n        call apri1b\n"+g.s[j+len("        call apri16\n"):]
k=g.s.index("        call chiu16\n        call bvb\n")
g.s=g.s[:k]+"        call chiu16\n"+fa+g.s[k+len("        call chiu16\n"):]
# oggetto che esce a sinistra: il pezzo di fondo salta, e con lui i dettagli che gli stavano sopra (se no restano soli coi colori sbagliati)
for n,c in (('1','127\n        jr nc,'),('2','113\n        jr c,')):
    i=g.s.index("metti%s:"%n);a=g.s.index("le%s:   ld a,(hl)\n"%n,i);j=g.s.index("        pop ix\n        ret\n",g.s.index("lt%s:   inc hl\n"%n,a))+len("        pop ix\n        ret\n")
    testa=g.s[i:a].replace("jr nz,le%s\n"%n,"jp nz,qi%s\n"%n).replace("jr nc,le%s\n"%n,"jp nc,qi%s\n"%n);assert testa.count("qi"+n)==2
    corpo="""qiN:    xor a
        ld (LSX),a
        push hl
        inc hl
        call qcol
        ld (LSN),a
        pop hl
leN:    ld a,(hl)
        inc hl
        db 0FDh
        add a,l
        cp @ltN
        ld (de),a
        inc e
        ld a,(hl)
        db 0DDh
        add a,l
        ld (de),a
        db 0DDh
        ld a,h
        adc a,0
        bit 7,(hl)
        jr z,lqN
        dec a
lqN:    or a
        jr nz,lrN
        ld a,(LSX)
        or a
        jr z,qkN
        push bc
        ld b,a
        ld a,(de)
        cp b
        pop bc
        jr nc,qkN
        call qdet
        jr nz,qvN             ; dettaglio rimasto senza fondo
qkN:    inc hl
        inc e
        ldi
        ldi
        ldi
        ldi
        db 0FDh
        dec h
        jr z,lefN
        dec b
        jp nz,leN
lefN:   pop ix
        ret
lrN:    inc a
        call z,qsin
qvN:    dec e
ltN:    inc hl
        inc hl
        inc hl
        inc hl
        inc hl
        dec b
        jp nz,leN
        pop ix
        ret
""".replace("@",c).replace("N",n).replace("LS"+n,"LSN").replace("(LSX)","(LSX)")
    corpo=corpo.replace("ld (LSN),a","ld (LSN),a")
    g.s=g.s[:i]+testa+corpo+g.s[j:]
g.r("metti2:  ","""qcol:   push hl               ; HL = scostamento x della voce -> A = colore
        inc hl
        inc hl
        inc hl
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,(hl)
        and 15
        pop hl
        ret
qdet:   push bc               ; NZ = dettaglio
        ld a,(LSN)
        ld b,a
        call qcol
        cp b
        pop bc
        ret
qsin:   call qdet             ; pezzo di fondo a cavallo del bordo: i dettagli prima della sua fine saltano
        ret nz
        ld a,(de)
        add a,16
        ret nc
        push bc
        ld b,a
        ld a,(LSX)
        cp b
        jr nc,qsi1
        ld a,b
        ld (LSX),a
qsi1:   pop bc
        ret
LSX     equ 0E3F4h
LSN     equ 0E3F5h
metti2:  """)
yt=[0]+[130+ym(c) for c in range(112)]
i=re.search(r'^FINER.*$',g.s,re.M).start()
g.s=g.s[:i]+"        if ($ AND 255)>0\n        ds 256-($ AND 255)\n        endif\nYT:     db "+','.join(map(str,yt+[0]*15+[ym(c) for c in range(112)]))+"\n"+g.s[i:]
g.w()
# colori di riserva del cambio di tappa: 40 blocchi di cielo fermo
t=T('tras.asm')
t.r("NTU     equ 2*(23+26+32+8)\n","NTU     equ 2*(23+40+32+8)\n")
t.r("""        ld hl,8090h           ; banco 0 della tappa: righe ferme -> 19000h
        ld c,0
        cp 26
        jr c,tu_3
        sub 26
        ld hl,8008h           ; banco 1: fascia -> 10800h e 14800h
        inc c
""","""        ld hl,8088h           ; banco 0 della tappa: righe ferme -> 18800h
        ld c,0
        cp 32
        jr c,tu_3
        sub 32
        ld hl,80A8h           ; e nel banco 2 le ultime 16
        ld c,2
        cp 8
        jr c,tu_3
        sub 8
        ld hl,8008h           ; banco 1: fascia -> 10800h e 14800h
        ld c,1
""")
t.r("orol:   ld a,85\n","orol:   ld a,159\n")
t.w()
m=T('menu.asm');m.r("        ld de,980h\n        ld b,6\n","        ld de,0A00h\n        ld b,6\n");m.w()
z=T('riga99.asm')
z.r("        ld de,0B180h\n","        ld de,0B200h\n");z.r("        ld de,0B1C0h ","        ld de,0B220h ");z.r("        ld de,0B580h ","        ld de,0B600h ");z.r("        ld de,0B5C0h\n","        ld de,0B620h\n")
z.r("2503h","2500h");z.r("0503h","0500h");z.r("6403h","6400h");z.r("6404h","6401h");z.r("4404h","4401h");z.r("4403h","4400h")
z.r("        add a,a\n        add a,a\n        add a,a\n        add a,3\n","        add a,a\n        add a,a\n        add a,a\n",2)
z.r("        cp 102                ; lontanissimi\n        ret c\n        sub 101\n","        cp 131                ; lontanissimi\n        ret c\n        sub 130\n")
z.r("        jr z,r9g3\n        inc a\n        ret nz\n        ld a,h                ; comincia fuori a sinistra\n        or a\n        ret nz\n        ld e,0\n","        ret nz                ; comincia fuori a sinistra: li' gli sprite non ci sono, niente trattino da solo\n")
z.w()
c=T('curva.asm');c.r("        rept 80\n","        rept 51\n",3);c.w()

# raster: prima la tabella degli sprite di sotto, poi la misura normale (il chip comincia a scegliere gli sprite a inizio riga)
x=T('raster15.py');a="reg('ld a,42h',8,1)      # sprite normali (sopra possono essere ingranditi)\n    ";b="e('db 0FDh',5);e('ld a,l',5);e('out (99h),a',12,1);e('ld a,85h',8);e('out (99h),a',12,1);"
x.r("t+=p;"+a+b,"t+=p;"+b+"reg('ld a,42h',8,1);");x.w()
