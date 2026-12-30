; OR88 senza sfarfallio: il centro della Ferrari sono caratteri di sfondo (4 sprite per riga invece di 6). Banco 32 visto a A000h
VAR     equ 0F7D0h
PAG     equ VAR
POS     equ VAR+1
TM      equ VAR+2
SETN    equ VAR+3
VIS     equ VAR+4             ; 4: gruppo in vista (posti: pagine 0 1 2 e 5 = archi)
TAG     equ VAR+8             ; 8: posa caricata, posto*2+gruppo
ULT     equ VAR+16            ; 4: 0 = strada, 1/2 = gruppo scritto nella mappa in video
UCO     equ VAR+20            ; 4: a quale colonna
COL     equ VAR+24
SOGL    equ VAR+25
FIS     equ VAR+26            ; pagina vera del video
GUA     equ VAR+27            ; ora dell'ultimo giro
FBUF    equ 0F080h            ; fine della mappa appena scompattata (256 o 512 byte prima)
MAPPE   equ 0F100h            ; righe 20-23 dei 4 posti (128 l'uno)
        include "ram.inc"
        org 0B620h
        jp uno
        jp due
        jp tre
uno:    call sfuma
        ld a,(0FC9Eh)         ; mezzo secondo di silenzio = partita o tappa nuova, disegni ricaricati: i nostri pezzi non ci sono piu'
        ld hl,GUA
        ld b,a
        sub (hl)
        ld (hl),b
        cp 30
        call nc,scorda
        call posto
        jp nc,no
        ld a,(0C009h)
        ld b,a
        ld a,(0C0BFh)
        or b
        jp nz,no
        ld hl,(0C39Bh)
        ld a,l
        cp 9Fh
        jp nz,no
        ld a,(PAG)            ; sotto gli archi va di 14 in 14: al multiplo di 8 piu' vicino, per stare sui caratteri
        cp 3
        jr nz,un0
        ld a,h
        add a,4
        and 0F8h
        sub h
        jr z,un0
        ld c,a
una:    ld hl,0C39Ch
        ld de,4
        ld b,12
unb:    ld a,(hl)
        add a,c
        ld (hl),a
        add hl,de
        djnz unb
        ld a,(0C39Ch)
        ld h,a
un0:    ld a,h                ; di 8 in 8
        and 7
        jp nz,no
        ld a,h
        cp 20h
        jp c,no
        cp 0D0h
        jp nc,no
        rrca
        rrca
        rrca
        inc a
        inc a
        ld (COL),a
        ld a,(0EA06h)
        dec a
        cp 9
        jp nc,no
        ld (POS),a
        ld a,h
        inc a
        ld c,a                ; un'auto dietro il centro? i caratteri starebbero sotto di lei: allora sprite
        ld hl,0C3CBh
        ld b,19
oc1:    ld a,(hl)
        inc hl
        sub 145
        cp 46
        jr nc,oc2
        ld a,(hl)
        sub c
        cp 31
        jp c,oc3
oc2:    inc hl
        inc hl
        inc hl
        djnz oc1
        ld a,0D9h             ; i 4 sprite del centro fuori dallo schermo
        ld (0C3A3h),a
        ld (0C3A7h),a
        ld (0C3BBh),a
        ld (0C3BFh),a
        ld a,1
        ld (TM),a
carica: ld a,(0FC9Eh)         ; circa una volta al secondo si rimandano comunque: se qualcosa li rovina, si riparano da soli
        and 63
        cp 4
        jr nc,car0
        ld a,(PAG)
        ld e,a
        ld d,0
        ld hl,TAG
        add hl,de
        add hl,de
        ld (hl),d
        inc hl
        ld (hl),d
car0:   ld a,(PAG)            ; la posa e' gia' in uno dei due gruppi della pagina?
        call mappa
        ld a,(COL)
        ld e,a
        ld d,0
        add hl,de
        ld a,(POS)
        inc a
        ld c,a
        ld a,(hl)
        cp 40h
        jr nz,ca1
        set 6,c               ; sopra il tetto c'e' sabbia
ca1:    inc hl
        ld a,(hl)
        cp 40h
        jr nz,ca2
        set 7,c
ca2:    ld a,(PAG)
        ld e,a
        ld hl,TAG
        add hl,de
        add hl,de
        ld a,(hl)
        cp c
        jr nz,un1
        xor a
        ld (SETN),a
        ret
un1:    inc hl
        ld a,(hl)
        cp c
        ld a,1
        jr nz,un2
        ld (SETN),a
        ret
un2:    dec hl
        push hl
        ld hl,VIS
        add hl,de
        ld a,(hl)
        xor 1
        and 1
        ld (SETN),a
        ld e,a
        pop hl
        add hl,de
        ld (hl),c
        push bc
        ld a,(POS)            ; dati: POSE+posa*128 (64 disegni, 64 colori)
        ld h,a
        ld l,0
        srl h
        rr l
        ld bc,POSE
        add hl,bc
        ex de,hl
        ld b,10h+40h          ; disegni 1000h
        call otto
        ld b,30h+40h          ; colori 3000h
        call otto
        pop bc                ; le 4 righe sopra il tetto: color sabbia
        bit 6,c
        ld a,0
        call nz,tetto
        bit 7,c
        ret z
        ld a,1
tetto:  push bc
        ld c,a
        call gruppo
        ld b,0
        add hl,bc
        ld l,(hl)
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        set 4,h
        set 5,h
        set 6,h
        call vad
        ld a,(POS)            ; 3, 4 o 5 righe secondo la posa
te0:    sub 3
        jr nc,te0
        add a,6
        ld b,a
        ld a,66h
te1:    out (98h),a
        nop
        nop
        djnz te1
        pop bc
        ret
otto:   call gruppo
        ld c,8
ot1:    ld a,(hl)
        inc hl
        push hl
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        ld a,h
        add a,b
        ld h,a
        call vad
        ex de,hl
        push bc
        ld c,98h
        rept 8
        outi
        nop
        endm
        pop bc
        ex de,hl
        pop hl
        dec c
        jr nz,ot1
        ret
gruppo: ld a,(SETN)           ; HL = gli 8 caratteri del gruppo
gru2:   ld l,a
        ld a,(PAG)
        cp 3
        ld a,l
        jr nz,gru3
        add a,2               ; archi: caratteri loro
gru3:   add a,a
        add a,a
        add a,a
        add a,CAR & 255
        ld l,a
        ld h,CAR / 256
        ret nc
        inc h
        ret
mappa:  ld h,a                ; HL = MAPPE+A*128
        ld l,0
        srl h
        rr l
        ld a,h
        add a,MAPPE / 256
        ld h,a
        ret
; auto dietro il centro: sprite di sempre
oc3:    call scam
        xor a
        ld (TM),a
        jr no2
no:     xor a
        ld (TM),a
        call scorda
no2:    ld a,(0C3A3h)
        cp 0D9h
        ret nz
        ld a,9Fh
        ld (0C3A3h),a
        ld (0C3A7h),a
        ld a,0AFh
        ld (0C3BBh),a
        ld (0C3BFh),a
        ret
scorda: ld hl,TAG
        ld b,8
        xor a
no1:    ld (hl),a
        inc hl
        djnz no1
        ret
; pezzi a destra del centro: la colonna di destra (quella che si vede) prima dell'altra. C = X della Ferrari+1
scam:   ld a,c
        add a,8
        ld (SOGL),a
        ld ix,0C3CBh
        ld de,0C267h          ; colori del posto 13
        ld b,16
sc1:    ld a,(ix+0)
        cp 145
        jr c,sc2
        cp (ix+4)
        jr nz,sc2
        cp (ix+8)
        jr nz,sc2
        cp (ix+12)
        jr nz,sc2
        ld a,(SOGL)
        ld c,a
        ld a,(ix+1)
        cp c
        jr c,sc2
        cp (ix+5)
        jr nz,sc2
        add a,16
        cp (ix+9)
        jr nz,sc2
        cp (ix+13)
        jr nz,sc2
        push ix
        pop hl
        push bc
        ld b,8
        ld c,8
        push de
        ld de,8
        call sw
        pop de
        ld h,d
        ld l,e
        push de
        ld b,32
        ld de,32
        call sw
        pop de
        pop bc
        ld hl,64
        add hl,de
        ex de,hl
        push de
        ld de,16
        add ix,de
        pop de
        ld a,b
        sub 4
        ret c
        ret z
        ld b,a
        jr sc1
sc2:    push de
        ld de,4
        add ix,de
        pop de
        ld hl,16
        add hl,de
        ex de,hl
        djnz sc1
        ret
sw:     ex de,hl              ; scambia B byte fra DE e DE+HL
        add hl,de
sw1:    ld a,(de)
        ld c,(hl)
        ld (hl),a
        ld a,c
        ld (de),a
        inc hl
        inc de
        djnz sw1
        ret
; cielo sfumato: solo in corsa. La tabella si rifa' quando il gioco cambia il colore 0
sfuma:  ld a,(0E7B8h)
        or a
        ret z
        ld a,(0C0BFh)
        or a
        ret nz
        ld hl,(B0)
        ld de,(BD)
        or a
        sbc hl,de
        jr z,sf9
        add hl,de
        ld (BD),hl
        ex de,hl              ; E = RB, D = G
        ld hl,TAB
        ld a,e                ; in alto: tutto un gradino piu' scuro
        and 70h
        jr z,sf1
        ld a,e
        sub 10h
        jr sf2
sf1:    ld a,e
sf2:    ld c,a
        and 7
        ld a,c
        jr z,sf3
        dec a
sf3:    ld (hl),a
        inc hl
        ld a,d
        or a
        jr z,sf4
        dec a
sf4:    ld (hl),a
        inc hl
        ld (hl),30
        inc hl
        ld bc,RIGHE
        call sfm
        call sfg              ; poi piu' chiaro: verde, rosso (o blu), verde, rosso
        call sfr
        call sfg
        call sfr
        ex de,hl              ; in fondo (coperto dalla strada) torna il colore dell'alto: bordo di sotto tutto uguale
        ld hl,TAB
        ld bc,3
        ldir
sf9:    ld a,1
        ld (GR),a
        ld a,255
        ld (B0+2),a
        ld hl,SK
        ld (0FD9Bh),hl
        ld a,0C3h
        ld (0FD9Ah),a
        di                    ; interruzione di riga
        ld a,14h
        out (99h),a
        ld a,80h
        ei
        out (99h),a
        ret
sfg:    ld a,d
        cp 7
        jr nc,sfm
        inc d
        jr sfm
sfr:    ld a,e                ; il rosso se non e' piu' alto del blu
        rrca
        rrca
        rrca
        rrca
        and 7
        push bc
        ld b,a
        ld a,e
        and 7
        cp b
        pop bc
        jr c,sfb
        ld a,e
        and 70h
        cp 70h
        jr z,sfm
        ld a,e
        add a,10h
        ld e,a
        jr sfm
sfb:    ld a,e
        and 7
        cp 7
        jr z,sfm
        inc e
sfm:    ld (hl),e
        inc hl
        ld (hl),d
        inc hl
        ld a,(bc)
        inc bc
        ld (hl),a
        inc hl
        ret
RIGHE:  db 59,81,99,114,189
; pagina in uso -> PAG (posto 0-3) e FIS. NC = pagina non nostra
posto:  ld a,(0C01Ch)
        ld (FIS),a
        cp 3
        jr nc,po1
        ld (PAG),a
        ret
po1:    cp 5
        ld hl,PAG
        jr z,po2
        ld (hl),4
        or a
        ret
po2:    ld (hl),3
        scf
        ret
; indirizzo HL nella pagina
vad:    di
        ld a,(FIS)
        out (99h),a
        ld a,8Eh
        out (99h),a
        ld a,l
        out (99h),a
        ld a,h
        ei
        out (99h),a
        ret
; la mappa, un attimo prima del cambio di pagina: solo se cambia qualcosa
due:    ld a,(0C01Ch)         ; la pagina puo' essere cambiata dopo `uno`
        ld hl,FIS
        cp (hl)
        jr z,du0
        call posto
        ret nc
        ld a,(TM)
        or a
        call nz,carica
du0:    ld a,(PAG)
        cp 4
        ret nc
        ld e,a
        ld d,0
        ld a,(TM)
        or a
        jr z,du1
        ld a,(SETN)
        inc a
du1:    ld c,a                ; C = che cosa si vuole
        ld hl,ULT
        add hl,de
        cp (hl)
        jr nz,du2
        or a
        ret z
        ld hl,UCO
        add hl,de
        ld a,(COL)
        cp (hl)
        ret z
du2:    ld a,(0C096h)         ; sulla pagina in vista si aspetta il quadro
        or a
        jr z,du4
        ld hl,0FC9Eh
        ld a,(hl)
du3:    cp (hl)
        jr z,du3
du4:    ld hl,ULT
        add hl,de
        ld b,(hl)
        ld (hl),c
        ld hl,UCO
        add hl,de
        ld a,(hl)
        push de
        push bc
        push hl
        inc b
        dec b
        jr z,du5
        ld b,a                ; colonna vecchia: torna la strada
        ld a,(PAG)
        call mappa
        ld a,b
        add a,l
        ld l,a
        ld de,31
        ld a,b
        call celle
du5:    pop hl
        ld a,(COL)
        ld (hl),a
        ld b,a
        pop hl                ; L = C
        ld a,l
        pop de
        or a
        ret z
        dec a
        ld hl,VIS
        add hl,de
        ld (hl),a
        call gru2
        ld de,1
        ld a,b
; 4 righe di 2 caratteri da HL (DE = passo dal secondo al primo della riga dopo) alla colonna A
celle:  add a,80h
        ld c,a
        ld b,4
ce1:    push hl
        ld l,c
        ld h,3Ah+40h
        call vad
        pop hl
        ld a,(hl)
        out (98h),a
        inc hl
        ld a,(hl)
        nop
        out (98h),a
        add hl,de
        ld a,c
        add a,32
        ld c,a
        djnz ce1
        ret
; mappa della strada gia' scompattata prima di FBUF (le ultime 4 righe sono le 20-23): copia, nostri caratteri, invio.
; D = indirizzo alto, E = A16, B = lunghezza/256
tre:    ld a,d
        rlca
        rlca
        and 3
        bit 0,e
        jr z,tr0
        set 2,a
tr0:    ld e,a                ; E = pagina vera
        push bc
        push de
        cp 3
        jr c,tr1
        ld a,3                ; archi
tr1:    push af
        call mappa
        ex de,hl
        ld hl,FBUF-80h
        ld bc,128
        ldir
        pop af
        ld c,a
        ld b,0
        ld hl,UCO
        add hl,bc
        ld e,(hl)
        ld hl,ULT
        add hl,bc
        ld a,(hl)
        or a
        jr z,tr5
        dec a
        and 1
        bit 0,c
        jr z,tr3
        bit 1,c
        jr z,tr3
        add a,2
tr3:    call gru3
        ld d,(FBUF-80h) / 256
        ex de,hl              ; HL = posto nella mappa, DE = caratteri
        ld b,4
tr2:    ld a,(de)
        ld (hl),a
        inc hl
        inc de
        ld a,(de)
        ld (hl),a
        inc de
        ld a,l
        add a,31
        ld l,a
        djnz tr2
tr5:    pop de
        pop bc
        di
        ld a,e
        out (99h),a
        ld a,8Eh
        out (99h),a
        xor a
        out (99h),a
        ld a,d
        and 3Fh
        or 40h
        ei
        out (99h),a
        ld a,FBUF / 256
        sub b
        ld h,a
        ld l,80h
        ld a,b
        add a,a
        add a,a
        add a,a
        add a,a
        ld c,98h
tr6:
        rept 16
        outi
        endm
        dec a
        jp nz,tr6
        ret
CAR:
        include "car.inc"
POSE:
        incbin "pose.bin"
FINE:
