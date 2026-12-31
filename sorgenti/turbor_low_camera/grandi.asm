; oggetti grandi del turbo R, terza maniera. RAM veloce, segmento 8, pagina 2; la libreria della tappa comincia a LIB
; Due tavole di disegni: una si vede, nell'altra si prepara di nascosto il contenuto dopo; si scambiano solo quando e' tutto pronto.
; Contenuto q = casella*4+fase: fase 0 = casella n a 54; 1 = n a 72, n+1 a 33; 2 = n a 88, n+1 a 42
        include "grandi_equ.asm"
LIB     equ 8D00h
DIRR    equ LIB+44            ; righe piene di ogni misura (3 in piu': i piccoli)
DIRM    equ LIB+4             ; indirizzi delle misure: 33 42 54 72 88 del primo tipo, 3 vuote, poi il secondo tipo
CAPU    equ 7                 ; disegni al massimo in un giro, sopra e sotto
CAPD    equ 10
MAXV    equ 21                ; voci di un oggetto, sopra o sotto
VR      equ 8C80h
QU      equ 8C00h             ; da mandare: posto, disegno
QD      equ 8C40h
NQU     equ VR
NQD     equ VR+1
BUF     equ VR+2
COLP    equ VR+4
NOGG    equ VR+6
QDOK    equ VR+7
QDV     equ VR+8              ; contenuto che si vede
QJ      equ VR+9              ; contenuto che si prepara
JST     equ VR+10             ; 0 niente, 1 si carica, 2 pronto
COLB    equ VR+11
QW      equ VR+13             ; contenuto giusto per adesso
QL      equ VR+14             ; e per il giro dopo
NB      equ VR+15             ; casella piu' vicina
DD      equ VR+16             ; e la sua distanza (1..32)
VX      equ VR+19
VY      equ VR+20
LIBS    equ VR+21             ; 0 niente, 1 si copia, 2 si apre, 3 pronta
LIBV    equ VR+22
LIBN    equ VR+24
LIBD    equ VR+25
SRC     equ VR+26
DST     equ VR+28
VPZ     equ VR+30
POSV    equ VR+32             ; POSO del giro prima
JU      equ VR+40             ; pezzi da mandare sopra: quanti, dove; due volte
JD      equ VR+46             ; e sotto
LU      equ VR+52             ; quante, dove si scrive, inizio
LD_     equ VR+57
FAS     equ VR+62             ; misura dell'oggetto
RIGA    equ VR+63
TIPI    equ VR+64             ; oggetti delle prossime caselle
NSEG    equ VR+72             ; tratti per la riga 99: x, quanti punti, colore (4)
SEGV    equ VR+73
C99     equ VR+99             ; sprite sulla riga 99, e in tutto sopra: oltre 8 (o 22) il video li salta
TOTU    equ VR+100
NOLD    equ VR+86             ; quelli disegnati: DX, pagina, quanti (6)
OLDV    equ VR+87
BIS     equ VR+104            ; pezzi del corpo, sotto, dei primi oggetti: devono starci tutti
LEV     equ VR+108
YS      equ 8BC0h
LISU    equ 0BD00h            ; elenchi: 128 byte per oggetto
LISD    equ 0BE80h
CBUF    equ 0DF00h            ; di passaggio, per la libreria
COLB_   equ 0CD80h            ; colori in pagina 3 (640): li leggono lo Z80 e il raster
COLF    equ 0D000h
        org 8000h
        jp grandi             ; 00 R800: dopo pali2
        jp grsop              ; 03 R800: voci di sopra dell'oggetto IX in DE, IYH posti
        jp grsot              ; 06 R800: voci di sotto
        jp mandad             ; 09 Z80: disegni di sotto, nel ritorno verticale (SCREEN 5)
        jp mandau             ; 0C Z80: disegni di sopra, col cielo in vista (SCREEN 12)
        jp caric              ; 0F Z80: un pezzo della libreria dalla cartuccia a CBUF
        jp inlib              ; 12 Z80: comincia la libreria della tappa (LIBT)
        jp fetta              ; 15 R800: il pezzo in RAM, poi si apre
        jp arcsg              ; 18 R800: cartelloni, dopo arcb
        jp sopr2              ; 1B Z80: colori di sopra oltre il sedicesimo
        jp cuci               ; 1E R800: comandi per la riga 99 nello sfondo
        jp autob              ; 21 R800: fumo e auto di sotto, lasciando il posto agli alberi
        jp righ8              ; 24 R800: al massimo 8 per riga, togliendo le luci e mai i corpi
; ================= R800 =================
grandi: ld hl,0
        ld (NQU),hl
        xor a
        ld (NSEG),a
        ld (C99),a
        ld (TOTU),a
        ld (BIS+2),a
        ld h,a
        ld l,a
        ld (BIS),hl
        ld a,(LIBS)
        cp 3
        jr nz,gr0
        ld a,(CKS)            ; disegni del CHECK in memoria video: niente oggetti grandi
        dec a
        cp 2
        jr c,gr0
        ld a,(ARCF)
        or a
        jr z,gr1
gr0:    xor a                 ; niente libreria: tutti piccoli
        ld (QDOK),a
        ld (JST),a
        ret
gr1:    ld hl,(POSO)
        ld a,l
        and 127
        ld e,a
        ld a,128
        sub e
        srl a
        srl a
        ld (DD),a
        ld c,a
        push hl
        ld de,(POSV)          ; quanto si e' andati avanti, in quarti
        ld (POSV),hl
        or a
        sbc hl,de
        ld b,0
        ld a,h
        or a
        jr nz,gr2
        ld a,l
        cp 64
        jr nc,gr2
        srl a
        srl a
        ld b,a
gr2:    pop hl
        add hl,hl
        ld l,h
        ld h,0
        rl h
        inc hl
        ld a,l
        ld (NB),a
        ld de,OBT
        add hl,de
        ld de,TIPI
        push bc
        ld bc,5
        ldir
        pop bc
        ld a,c
        call qual
        ld (QW),a
        ld a,c
        sub b
        jr z,gr3
        jr nc,gr4
gr3:    ld a,1
gr4:    call qual
        ld (QL),a
; ---- la preparazione
        ld a,(PTN)            ; la tavola nascosta
        xor 20h
        rlca
        rlca
        rlca
        and 1
        ld (BUF),a
        ld a,(JST)
        or a
        jr z,gr6
        ld a,(QJ)             ; quella in corso serve ancora?
        ld c,a
        ld a,(QW)
        sub c
        jp m,gr5
        cp 2
        jr nc,gr5a
        jr gr8
gr5:    cp -7
        jr nc,gr8
gr5a:   xor a
        ld (JST),a
gr6:    ld a,(QDOK)           ; si comincia: quella dopo la visibile, o quella che ci vuole fra un giro
        or a
        ld a,(QL)
        jr z,gr7
        ld c,a
        ld a,(QDV)
        call dopo
        ld b,a
        sub c                 ; b-c >= 0: siamo in anticipo
        jp m,gr7a
        cp 32
        jr nc,gr7a
        ld a,b
        jr gr7
gr7a:   ld a,c
gr7:    ld (QJ),a
        call inizia
        ld a,1
        ld (JST),a
gr8:    ld a,(JST)
        dec a
        jr nz,gr9
        ld hl,JU
        ld de,QU
        ld a,(NSOT)           ; molti sprite sotto: il tempo del quadro A serve ai loro colori
        cp 15
        ld b,CAPU
        jr c,gr8b
        ld b,3
gr8b:   push bc
        call pezzi
        pop af
        sub b
        ld (NQU),a
        ld hl,JD
        ld de,QD
        ld a,(TRA)            ; mentre cambia il paesaggio c'e' meno tempo
        or a
        ld b,CAPD
        jr z,gr8a
        ld b,3
gr8a:   push bc
        call pezzi
        pop af
        sub b
        ld (NQD),a
        ld hl,JU              ; finito tutto?
        ld a,(hl)
        ld l,(JU+3) AND 255
        or (hl)
        ld l,JD AND 255
        or (hl)
        ld l,(JD+3) AND 255
        or (hl)
        jr nz,gr9
        ld a,2
        ld (JST),a
gr9:    ld a,(JST)
        cp 2
        jr nz,gr10
        ld a,(QJ)             ; pronta: si scambia quando e' ora
        ld c,a
        ld a,(QDOK)
        or a
        jr z,gr9a
        ld a,c                ; una casella nuova aspetta che la vecchia sia sparita
        and 3
        ld a,(QL)
        jr nz,gr9b
        ld a,(QW)
gr9b:   sub c
        jp m,gr10
gr9a:   ld a,c
        ld (QDV),a
        ld a,1
        ld (QDOK),a
        dec a
        ld (JST),a
        ld a,(PTN)
        xor 20h
        ld (PTN),a
; ---- gli elenchi
gr10:   ld a,(QDOK)
        or a
        ret z
        ld a,(OLN)
        or a
        ret z
        ld b,a
        ld hl,COLB_
        ld (COLP),hl
        xor a
        ld (NOGG),a
        ld ix,OL
gr11:   push bc
        ld c,(ix+2)           ; che casella e': dalla riga
        ld a,(DD)
        ld l,a
        ld h,ZIR/256
        ld a,(NB)
        ld b,a
gr12:   ld e,(hl)             ; riga vecchia -> riga sullo schermo
        inc e
        ld d,YT/256
        ld a,(de)
        cp c
        jr z,gr13
        inc b
        ld a,l
        add a,32
        ld l,a
        jr nc,gr12
        jr gr19
gr13:   ld a,(QDV)
        ld c,a
        srl a
        srl a
        ld e,a
        ld a,b
        sub e
        and 63
        ld b,a
        ld a,c
        and 3
        ld c,a                ; fase
        ld a,b
        or a
        jr z,gr14
        dec a
        jr nz,gr19
        ld a,c
        sub 1                 ; il secondo: 33 nella fase 1, 42 nella 2
        jr c,gr19
        jr gr15
gr14:   ld a,c
        add a,2
gr15:   ld (FAS),a
        bit 4,(ix+3)
        jr z,gr16
        add a,8
gr16:   add a,a
        ld l,a
        ld h,0
        ld de,DIRM
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,(hl)             ; quante voci: 0 = questa misura non c'e'
        or a
        jr z,gr19
        call voci
        ld a,(FAS)
        call tratto
        ld hl,NOGG
        ld a,(ix+3)
        and 10h
        or 80h
        or (hl)
        ld (ix+3),a
        inc (hl)
        ld a,(hl)
        cp 3
        jr z,gr20
        jr gr18
gr19:   ld a,(ix+2)
        ld (RIGA),a
        ld a,(ix+3)
        srl a
        and 7
        add a,5
        call tratto
gr18:   ld bc,4
        add ix,bc
        pop bc
        djnz gr11
        ret
gr20:   pop bc
        ret
; il pezzo della riga 99 dell'oggetto IX, misura A: li' gli sprite non si vedono, lo si disegna nello sfondo
tratto: ld (FAS),a
        ld c,a
        cp 5
        ld a,c
        jr nc,tt0             ; i piccoli si contano dalla larghezza
        ld a,(C99)
        cp 9
        ret nc
        ld a,(TOTU)
        cp 23
        ret nc
        ld a,c
tt0:    bit 4,(ix+3)
        jr z,tt1
        add a,8
tt1:    add a,a
        ld l,a
        ld h,0
        ld de,DIRR
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        ld a,(NSEG)
        cp 4
        ret nc
        ld a,(de)             ; altezza
        ld c,a
        ld a,(RIGA)
        ld b,a
        ld a,RIGT
        sub b
        add a,c
        cp c                  ; fuori, sopra o sotto
        ret nc
        inc de
        ld l,a
        ld h,0
        ld c,l
        ld b,h
        add hl,hl
        add hl,bc
        add hl,de
        ld e,(hl)
        inc hl
        ld b,(hl)             ; quanti punti
        inc hl
        ld c,(hl)             ; colore
        ld a,b
        or a
        ret z
        ld a,(FAS)
        cp 5
        jr c,tt5
        ld a,b
        cp 9
        ld a,1
        jr c,tt4
        inc a
tt4:    ld d,a
        ld hl,C99
        add a,(hl)
        ld (hl),a
        cp 9
        ret nc
        inc l
        ld a,(hl)
        add a,d
        add a,d
        ld (hl),a
        cp 23
        ret nc
tt5:
        ld a,e
        rlca
        sbc a,a
        ld d,a
        ld l,(ix+0)
        ld h,(ix+1)
        add hl,de
        ld a,h
        or a
        jr z,tt2
        inc a
        ret nz
        ld a,l                ; comincia fuori a sinistra
        add a,b
        ret nc
        ret z
        ld b,a
        ld l,0
tt2:    ld a,l
        add a,b
        jr nc,tt3
        sub b
        neg                   ; 256-x
        ld b,a
tt3:    ld e,l
        ld a,(NSEG)
        ld l,a
        inc a
        ld (NSEG),a
        ld a,l
        add a,a
        add a,l
        add a,SEGV AND 255
        ld l,a
        ld h,SEGV/256
        ld (hl),e
        inc l
        ld (hl),b
        inc l
        ld (hl),c
        ret
RIGT    equ 130
; A = distanza della prima casella -> contenuto giusto
qual:   ld e,2
        cp 11
        jr nc,qu1
        ld a,(NB)             ; gia' passata: la prossima, a 54
        inc a
        add a,a
        add a,a
        ret
qu1:    cp 25
        jr c,qu2
        dec e
        cp 31
        jr c,qu2
        dec e
qu2:    ld a,(NB)
        add a,a
        add a,a
        add a,e
        ret
dopo:   ld e,a
        and 3
        cp 2
        ld a,e
        jr c,do1
        inc a
do1:    inc a
        ret
; prepara gli elenchi di pezzi del contenuto QJ
inizia: ld hl,JU
        ld b,12
        xor a
in1:    ld (hl),a
        inc hl
        djnz in1
        ld a,(QJ)
        ld c,a
        and 3
        ld b,a
        ld a,(NB)             ; quale delle caselle lette: (QJ/4 - NB) modulo 64
        ld e,a
        ld a,c
        srl a
        srl a
        sub e
        and 63
        cp 4
        ret nc
        add a,TIPI AND 255
        ld l,a
        ld h,TIPI/256
        push hl
        push bc
        ld a,b
        add a,2
        ld de,JU
        call in2
        pop bc
        pop hl
        inc l
        ld a,b
        sub 1
        ret c
        ld de,JU+3
in2:    ld c,a                ; HL = casella, A = misura, DE = dove
        ld a,(hl)
        or a
        ret z
        and 2
        add a,a
        add a,a
        add a,c
        add a,a
        ld l,a
        ld h,0
        ld bc,DIRM
        add hl,bc
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,(hl)
        or a
        ret z
        inc l                 ; la testa non passa mai da una pagina all'altra
        inc l
        call in3              ; sopra: quanti, dove
        ld a,e
        add a,JD-JU-3
        ld e,a
in3:    ldi
        ldi
        ldi
        ret
; copia da due elenchi (HL) nella coda DE, al massimo B
pezzi:  call pe1
        inc l
pe1:    ld a,(hl)
        or a
        jr z,pe5
        inc l
        ld a,b
        or a
        jr z,pe4
        push hl
        dec l
        ld c,(hl)
        inc l
        ld a,(hl)
        inc l
        ld h,(hl)
        ld l,a
pe2:    push bc
        ldi
        ldi
        ldi
        pop bc
        dec c
        jr z,pe3
        djnz pe2
        inc b
pe3:    dec b
        ex (sp),hl            ; HL = JU+1, in pila dove si e' arrivati
        dec l
        ld (hl),c
        inc l
        ex de,hl
        ex (sp),hl
        ex de,hl
        ld (hl),e
        inc l
        ld (hl),d
        pop de
        ret
pe4:    inc l
        ret
pe5:    inc l
        inc l
        ret
; elenchi di sopra e di sotto dell'oggetto IX, numero NOGG; HL = la sua misura
voci:   push hl
        ld a,(NOGG)
        rrca
        and 128
        ld l,a                ; x128
        ld a,(NOGG)
        srl a
        ld h,a
        ld de,LISU
        add hl,de
        ld (LU+3),hl
        inc l
        ld (LU+1),hl
        dec l
        ld de,LISD-LISU
        add hl,de
        ld (LD_+3),hl
        inc l
        ld (LD_+1),hl
        xor a
        ld (LU),a
        ld (LD_),a
        pop hl
        ld b,(hl)             ; quante voci
        inc hl
        ld c,(hl)             ; quanti colori
        ld de,7
        add hl,de
        push hl               ; la prima voce
        push bc
        ld a,b                ; colori dopo tutte le voci (x5)
        ld e,a
        ld d,0
        add hl,de
        ex de,hl
        ld h,0
        ld l,a
        add hl,hl
        add hl,hl
        add hl,de
        ld b,0
        sla c
        sla c
        sla c
        sla c
        rl b
        ld de,(COLP)
        push hl               ; ci stanno?
        ld h,d
        ld l,e
        add hl,bc
        ld a,h
        cp COLF/256
        pop hl
        jr c,vo1
        pop bc
        pop hl
        jr vo8
vo1:    ld (COLB),de
        ldir
        ld (COLP),de
        pop bc
        pop iy
        ld c,(ix+2)           ; fino al 72 i piedi non passano la riga 140: li' cambiano i disegni
        ld a,(FAS)
        cp 4
        jr z,vo4
        ld a,c
        cp 160
        jr c,vo4
        ld c,159
vo4:    ld a,c
        ld (RIGA),a
vo5:    push bc
        ld l,(ix+0)
        ld h,(ix+1)
        ld a,(iy+0)
        ld e,a
        rlca
        sbc a,a
        ld d,a
        add hl,de
        ld a,h
        or a
        jr nz,vo9
        ld a,(RIGA)
        dec a
        add a,(iy+1)
        ld h,a
        ld (VX),hl            ; VX e VY
        cp 129
        jr nc,vo7
        ld c,(iy+3)
        inc c
        jr z,vo6
        dec c
        cp 113
        jr c,vo5a
        ld hl,C99
        inc (hl)
vo5a:   ld hl,TOTU
        inc (hl)
        ld hl,LU
        call segna
vo6:    ld a,(VY)
        cp 114
        jr c,vo9
vo7:    ld c,(iy+4)
        cp 143
        jr c,vo7a
        bit 0,c               ; oltre la riga 140 solo i pezzi fissi (bit 0)
        jr z,vo9
vo7a:   ld a,c
        inc a
        jr z,vo9
        ld a,(VY)             ; gia' uscito in basso
        cp 211
        jr nc,vo9
        res 0,c
        bit 0,(iy+2)          ; corpo?
        jr z,vo7b
        ld a,(NOGG)
        add a,BIS AND 255
        ld l,a
        ld h,BIS/256
        inc (hl)
vo7b:
        ld hl,LD_
        call segna
vo9:    ld bc,5
        add iy,bc
        pop bc
        djnz vo5
vo8:    ld hl,(LU+3)
        ld a,(LU)
        ld (hl),a
        ld hl,(LD_+3)
        ld a,(LD_)
        ld (hl),a
        ret
; una voce nell'elenco: HL = contatore (dopo c'e' il puntatore), C = posto x4
segna:  ld a,(hl)
        cp MAXV
        ret nc
        inc (hl)
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        push hl
        ld hl,(VX)
        ld a,h
        ld (de),a
        inc e
        ld a,l
        ld (de),a
        inc e
        ld a,c
        ld (de),a
        inc e
        ld a,(iy+2)           ; quarto byte: il video non lo guarda; 1 = luce o ombra, si puo' togliere
        cpl
        and 1
        ld (de),a
        inc e
        ld a,(iy+2)           ; colori: x8, qui x16
        and 0F8h
        add a,a
        ld b,0
        rl b
        ld c,a
        ld hl,(COLB)
        add hl,bc
        ld a,l
        ld (de),a
        inc e
        ld a,h
        ld (de),a
        inc e
        pop hl
        ld (hl),d
        dec hl
        ld (hl),e
        ret
grsop:  ld hl,LISU
        jr gs0
grsot:  ld a,(ix+3)           ; il primo lascia il posto al corpo del secondo
        and 3
        ld hl,LISD
        jr nz,gs0
        ld a,(BIS+1)
        ld b,a
        db 0FDh
        ld a,h
        sub b
        jr c,gs0
        jr z,gs0
        db 0FDh
        ld h,a
        push bc
        call gs0
        pop bc
        db 0FDh
        ld a,h
        add a,b
        db 0FDh
        ld h,a
        ret
gs0:    ld a,(ix+3)
        and 3
        ld b,a
        rrca
        and 128
        ld c,a
        srl b
        add hl,bc
        ld a,(hl)
        inc hl
        or a
        ret z
        ld b,a
        db 0FDh
        sub h
        jr c,gs2
        jr z,gs2
        ld c,a                ; di troppo: x6
        add a,a
        add a,c
        add a,a
        ld c,a
        ld a,b
        ld b,0
        add hl,bc
        ld b,a
        db 0FDh
        ld a,h
        or a
        ret z
        ld b,a
gs2:    db 0FDh
        ld a,h
        sub b
        db 0FDh
        ld h,a
        inc b
        jr gs3
gs1:
        ld c,255
        ldi
        ldi
        ldi
        ldi
        ldi
        ldi
gs3:    djnz gs1
        ret
righ8:  ld a,(ARCF)
        or a
        ret nz
        ld a,(NSOT)
        cp 9
        ret c
        ld b,a
        ld hl,BA              ; le sole righe, in fila: si conta piu' in fretta
        ld de,YS
rh0:    ld a,(hl)
        ld (de),a
        inc e
        ld a,l
        add a,6
        ld l,a
        djnz rh0
        ld a,(NSOT)           ; il resto a 255: non conta
        neg
        add a,20
        jr z,rh0b
        ld b,a
        ld a,255
rh0a:   ld (de),a
        inc e
        djnz rh0a
rh0b:   ld a,(NSOT)
        ld b,a
        ld hl,YS
        ld c,0
rh1:    ld a,(hl)
        cp c                  ; pezzi in fila: stessa riga, gia' vista
        jr z,rh6a
        ld c,a
        sub 114
        cp 50                 ; accanto alla Ferrari gli alberi sono gia' fuori
        jr nc,rh6a
        push hl
        push bc
        ld hl,YS
        ld de,0
rh3:    rept 20
        ld a,c
        sub (hl)
        inc l
        cp 16                 ; riporto = ci passa
        ld a,e
        adc a,d
        ld e,a
        endm
        cp 9
        call nc,rh7
        pop bc
        pop hl
rh6a:   inc l
        djnz rh1
        ret
rh7:    sub 8
        ld e,a                ; di troppo
        ld hl,BA
        ld a,(NSOT)
        ld b,a
rh5:    ld a,c
        sub (hl)
        cp 16
        jr nc,rh5a
        inc l
        inc l
        inc l
        ld a,(hl)
        dec l
        dec l
        dec l
        or a
        jr z,rh5a
        ld (hl),217
        dec e
        ret z
rh5a:   ld a,l
        add a,6
        ld l,a
        djnz rh5
        ret
; fumo e auto di sotto. Se poi il corpo degli alberi non ci sta: prima via il fumo, poi le auto della misura appena piu' piccola
autob:  xor a
ab0:    ld (LEV),a
        ld de,BA
        ld iy,MAXB*256
        ld ix,OC
        call ab3
        ld ix,OC+6
        call ab3
        ld hl,FUNO            ; fumo: posti fissi davanti alla Ferrari (sotto in gioco.asm); con un'auto di fianco niente
        ld (FUP),hl
        ld a,(SGO)
        or a
        jr z,ab1
        ld a,(CRA)
        or a
        jr nz,ab1
        ld hl,OC+1
        call fuv
        jr nc,ab1
        ld hl,OC+7
        call fuv
        jr nc,ab1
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
        jr ab1
fuv:    ld a,(hl)             ; riporto = non da' fastidio
        cp 128
        ccf
        ret c
        inc l
        inc l
        ld a,(hl)
        cp 75
        ret
ab1:    ld hl,(BIS)
        ld a,h
        add a,l
        ld l,a
        db 0FDh
        ld a,h
        cp l
        ret nc
        ld a,(LEV)
        inc a
        cp 3
        jr c,ab0
        ret
ab3:    ld a,(ix+1)
        cp 128
        ret z
        ld l,(ix+4)
        ld h,(ix+5)
        ld a,(LEV)
        cp 2
        jp nz,metti2
        ex de,hl              ; quale misura: tabella OGA (2 file da 9)
        push hl
        ld hl,OGA
        ld b,20
ab4:    ld a,(hl)
        inc hl
        cp e
        jr nz,ab5
        ld a,(hl)
        cp d
        jr z,ab4b
ab5:    inc hl
        djnz ab4
ab4b:   ld a,b
        cp 11
        jr c,ab4c
        sub 10
ab4c:   cp 3                  ; 9 = la piu' lontana ... 1 = la piu' vicina
        jr c,ab7
        cp 6
        jr nc,ab5b
        dec hl                ; quella prima
        dec hl
        ld d,(hl)
        dec hl
        ld e,(hl)
ab5b:   ex de,hl
        pop de
        jp metti2
ab7:    ex de,hl
        pop de
        db 0FDh
        ld a,h
        sub 4
        ld c,a
        push bc
        db 0FDh
        ld h,4
        call metti2
        pop bc
        db 0FDh
        ld a,h
        add a,c
        db 0FDh
        ld h,a
        ret
; ================= Z80 =================
outi32: rept 32
        outi
        endm
        ret
mandad: ld a,(NQD)
        or a
        ret z
        ld b,a
        xor a
        ld (NQD),a
        ld a,(BUF)
        add a,a
        add a,a
        add a,2               ; 8000h o 18000h
        out (99h),a
        ld a,8Eh
        out (99h),a
        ld hl,QD
        ld e,40h
        jr md1
mandau: ld a,(NQU)
        or a
        ret z
        ld b,a
        xor a
        ld (NQU),a
        ld a,3
        out (99h),a
        ld a,8Eh
        out (99h),a
        ld a,(BUF)
        add a,a
        add a,a
        add a,a
        add a,60h             ; E000h o E800h (interlacciate)
        ld e,a
        ld hl,QU
md1:    push bc
        ld a,(hl)
        inc hl
        ld c,a
        rrca
        rrca
        rrca
        ld b,a
        and 0E0h
        out (99h),a
        ld a,b
        and 7
        or e
        out (99h),a
        ld a,(hl)
        inc hl
        push hl
        ld h,(hl)
        ld l,a
        ld c,98h
        call outi32
        pop hl
        inc hl
        pop bc
        djnz md1
        ret
; colori degli sprite di sopra oltre il sedicesimo: nel quadro A, nel blocco nascosto
sopr2:  ld a,(NT)
        sub 16
        ret c
        ret z
        push af
        ld a,(SCA)
        xor 1
        add a,a
        add a,a
        add a,0D9h
        ld d,a
        ld e,0
        ld c,0
        call vset
        pop af
        ld hl,TA+96
        jp colori
; riga 99 (R800, dopo gcalc): l'elenco dei comandi che il raster del quadro A manda al chip video; si toglie quello che c'era
; e si disegnano i tratti nuovi (la riga usa lo scorrimento del cielo). 8 comandi da 12 byte; 0 = niente
cuci:   ld hl,CMDL
        ld de,CMDL+1
        ld bc,95
        ld (hl),0
        ldir
        ld de,CMDL
        ld hl,NOLD
        ld a,(hl)
        or a
        jr z,cu3
        ld (hl),0
        ld b,a
        inc l
cu1:    push bc
        ld a,(hl)
        inc l
        ld c,(hl)
        inc l
        ld b,(hl)
        inc l
        push hl
        ld h,a
        ld a,(LIB)            ; il prato
        ld l,a
        ld a,h
        call cmd
        pop hl
        pop bc
        djnz cu1
cu3:    ld a,(NSEG)
        or a
        ret z
        ld b,a
        ld hl,SEGV
cu4:    push bc
        ld c,(hl)
        inc l
        ld b,(hl)
        inc l
        ld a,(hl)
        inc l
        push hl
        ld (CMDC),a
        ld hl,(SKP)
        ld a,l
        add a,c
        ld l,a
        jr nc,cu4a
        inc h
cu4a:   ld a,l
        sub 7
        ld l,a
        jr nc,cu4b
        dec h                 ; H bit 0 = pagina
cu4b:   res 0,l
        inc b
        res 0,b
        ld a,h
        and 1
        ld c,a
        ld a,l
        add a,b
        jr c,cu6
cu5:    ld a,l
        call segno
        jr cu7
cu6:    jr z,cu5              ; a cavallo delle due pagine
        push af
        ld a,l
        neg
        ld b,a
        ld a,l
        push bc
        call segno
        pop bc
        pop af
        ld b,a
        ld a,c
        xor 1
        ld c,a
        xor a
        call segno
cu7:    pop hl
        pop bc
        djnz cu4
        ret
segno:  ld h,a                ; A = DX, C = pagina, B = punti: si segna e si disegna
        ld a,(NOLD)
        cp 4
        ret nc
        push hl
        ld l,a
        inc a
        ld (NOLD),a
        ld a,l
        add a,a
        add a,l
        add a,OLDV AND 255
        ld l,a
        ld a,h
        ld h,OLDV/256
        ld (hl),a
        inc l
        ld (hl),c
        inc l
        ld (hl),b
        pop hl
        ld a,(CMDC)
        ld l,a
        ld a,h
cmd:    ld (de),a             ; A = DX, L = colore
        inc de
        inc de
        ld a,130
        ld (de),a             ; DY
        inc de
        ld a,c
        ld (de),a
        inc de
        ld a,b
        ld (de),a             ; NX
        inc de
        inc de
        ld a,1
        ld (de),a             ; NY
        inc de
        inc de
        ld a,l
        ld (de),a
        inc de
        inc de
        ld a,0C0h             ; HMMV
        ld (de),a
        inc de
        inc de
        ret
CMDC    equ VR+71
CMDL    equ 0F0A0h            ; 96 byte liberi in pagina 3
; comincia la libreria della tappa LIBT
inlib:  ld hl,0               ; la RAM all'accensione e' a caso
        ld (NQU),hl
        xor a
        ld (QDOK),a
        ld (JST),a
        ld (NOLD),a
        ld (NSEG),a
        ld a,(PTN)            ; prima volta: tabella dei disegni
        or a
        jr nz,inl1
        ld a,10h
        ld (PTN),a
        ld (DLR),a
inl1:
        ld a,(LIBT)
        add a,a
        ld l,a
        ld h,0
        ld de,INIZI-2
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld (LIBV),de
        push de
        ld d,0
        ld a,e
        ld e,a
        ld a,40h
        ld d,a
        ld (SRC),de           ; dentro il segmento 9, visto a 4000h
        pop de
        ld c,(hl)
        inc hl
        ld b,(hl)
        dec bc
        ld a,b
        sub d
        inc a
        ld (LIBN),a
        ld a,40h
        ld (LIBD),a
        ld hl,LIB
        ld (DST),hl
        ld a,1
        ld (LIBS),a
        ld (LIBP),a
        ret
caric:  ld a,(LIBS)
        dec a
        ret nz
        ld a,(LIBV+1)
        cp 224
        jr nc,ca1
        ld c,a
        rlca
        rlca
        rlca
        and 7
        ld l,a
        ld h,0
        ld de,BANL
        add hl,de
        ld b,(hl)
        ld a,c
        and 31
        jr ca3
ca1:    sub 224-2
        cp 32
        jr nc,ca2
        ld b,2
        jr ca3
ca2:    sub 32-13
        ld b,28
ca3:    add a,60h
        ld h,a
        ld l,0
        ld a,b
        ld (6800h),a
        ld de,CBUF
        ld bc,256
        ldir
        ld a,1
        ld (6800h),a
        ld hl,LIBV+1
        inc (hl)
        ret
; R800: il pezzo nel segmento 9; quando ci sono tutti si apre, un po' per volta
fetta:  ld a,(LIBS)
        dec a
        jr z,fe1
        dec a
        jr z,fe2
        jr fe9
fe1:    ld a,9
        out (0FDh),a
        ld a,(LIBD)
        ld d,a
        inc a
        ld (LIBD),a
        ld e,0
        ld hl,CBUF
        ld bc,256
        ldir
        ld hl,LIBN
        dec (hl)
        jr nz,fe9
        ld a,2
        ld (LIBS),a
        jr fe9
fe2:    ld a,9
        out (0FDh),a
        ld hl,(DST)
        ld bc,700
        add hl,bc
        ld (VPZ),hl
        ld hl,(SRC)
        ld de,(DST)
fd1:    ld a,(hl)
        inc hl
        cp 254
        jr z,fd9
        ld c,a
        and 63
        ld b,a
        ld a,c
        cp 64
        jr nc,fd2
        ld c,b
        ld b,0
        inc bc
        ldir
        jr fd6
fd2:    inc b
        inc b
        inc b
        cp 128
        jr nc,fd3
        ld a,(hl)
        inc hl
        push hl
        cpl
        ld l,a
        ld h,255
        jr fd5
fd3:    cp 192
        jr nc,fd4
        ld a,(hl)
        inc hl
        push hl
        ld h,(hl)
        cpl
        ld l,a
        ld a,h
        cpl
        ld h,a
        inc hl
        jr fd5
fd4:    push hl
        ld hl,-256
fd5:    add hl,de
        ld a,c
        ld c,b
        ld b,0
        ldir
        pop hl
        cp 128
        jr c,fd6
        cp 192
        jr nc,fd6
        inc hl
fd6:    ld bc,(VPZ)
        ld a,d
        cp b
        jr c,fd1
        ld (SRC),hl
        ld (DST),de
        jr fe9
fd9:    ld a,3
        ld (LIBS),a
fe9:    ld a,4
        out (0FDh),a
        ld a,(LIBS)
        ld (LIBP),a
        ret
BANL:   db 23,29,30,31,95,243,255
        include "inizi.inc"
; ================= cartelloni (R800): i pali fra i tratti della riga 99 =================
arcsg:  push de
        ld a,(AHD+5)
        or a
        jr z,as9
        ld c,a
        and 15
        ld b,a
        add a,a
        add a,a
        add a,a
        add a,a
        or b
        ld b,a                ; colore
        ld a,c
        rrca
        rrca
        rrca
        rrca
        and 15
        ld c,a                ; punti
        ld de,SEGV
        ld hl,(AHD+6)
        call as1
        ld hl,(AHD+8)
        call as1
as9:    pop de
        ret
as1:    push de
        ld de,(ASP)
        add hl,de
        pop de
        ld a,h
        or a
        ret nz
        ld a,l
        ld (de),a
        inc e
        ld a,c
        ld (de),a
        inc e
        ld a,b
        ld (de),a
        inc e
        ld hl,NSEG
        inc (hl)
        ret
FINEG:
