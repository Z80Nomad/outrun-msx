        include "vars.asm"
        org 9800h
        jp cuci
        jp cuciz
; Al cambio di modo il video non mostra sprite per una riga, e gli alberi sembravano tagliati in due.
; Il tratto degli oggetti piu' vicini si disegna nello sfondo (riga 100 delle pagine 0 e 1, che scorre col cielo). I comandi li manda il raster A.
; Tabella T99 (cuci.asm della tappa): per ogni riga del piede e tipo di oggetto: x, punti/4*16 + colore
NOG     equ 2                 ; oggetti
CMDL    equ 0F0A0h            ; prima NOG che cancellano, poi NOG che disegnano (12 byte l'uno), gli altri vuoti
DIS     equ CMDL+12*NOG
cuciz:  ld hl,CMDL            ; stampo dei comandi
        ld b,8
cuz1:   push bc
        ex de,hl
        ld hl,CZ
        ld bc,12
        ldir
        ex de,hl
        pop bc
        djnz cuz1
        ret
CZ:     db 0,0,130,0,2,0,1,0,0,0,0,0           ; comando 0: niente
ARCF    equ 0EBE7h
cuci:   ld a,(ARCF)           ; cartellone: i pali
        or a
        jr nz,cuc0
        ld a,(BIV)            ; al bivio il tempo e' poco: si cancella e basta
        or a
        jr z,cuc0
        ld a,(CMDL+12*NOG+4)
        ld hl,CMDL+12*NOG+16
        or (hl)
        cp 2
        jr nz,cuc0
        xor a
        ld (CMDL+10),a
        ld (CMDL+22),a
        ret
cuc0:                         ; quelli di prima si cancellano (srotolato: qui il tempo conta)
        ld hl,(DIS+0)
        ld (CMDL+0),hl
        ld a,(DIS+0+3)
        ld (CMDL+0+3),a
        ld a,(DIS+0+4)
        ld (CMDL+0+4),a
        ld a,2
        ld (DIS+0+4),a
        ld hl,(DIS+12)
        ld (CMDL+12),hl
        ld a,(DIS+12+3)
        ld (CMDL+12+3),a
        ld a,(DIS+12+4)
        ld (CMDL+12+4),a
        ld a,2
        ld (DIS+12+4),a
        ld a,(T99P)
        ld (CMDL+8),a
        ld (CMDL+20),a
        ld (DIS+8),a
        ld (DIS+20),a
        ld a,0C0h             ; HMMV
        ld (CMDL+10),a
        ld (CMDL+22),a
        ld (DIS+10),a
        ld (DIS+22),a
        ld a,(ARCF)
        or a
        jp nz,ARCC_
        ld a,(BIV)
        or a
        ret nz
        ld a,(OLN)
        or a
        ret z
        cp 5                  ; si guardano al massimo i quattro piu' vicini
        jr c,cuc9
        ld a,4
cuc9:   ld b,a
        ld ix,OL
cup0:   ld a,(ix+1)           ; fuori dallo schermo?
        or a
        jr nz,cuf0
        ld a,(ix+2)
        sub 133               ; lontanissimo
        cp 58
        jr nc,cuf0
        add a,2
        bit 4,(ix+3)
        jr z,cuc20
        add a,60
cuc20:  add a,a
        ld h,T99/256          ; T99 = xx0Eh: 120 voci da 2, tutte nella stessa pagina
        add a,T99 AND 255
        ld l,a
        ld e,(hl)             ; x, col segno
        inc l
        ld a,(hl)
        or a
        jr z,cuf0
        ld c,a                ; punti e colore
        ld a,e
        rlca
        sbc a,a
        ld d,a
        ld l,(ix+0)
        ld h,0
        add hl,de
        ld a,h
        or a
        jr nz,cuf0
        ld de,(SKP)           ; il cielo scorre
        add hl,de
        ld de,-7
        add hl,de
        res 0,l
        ld a,h
        and 1
        ld h,0
        ld (DIS+0),hl
        ld (DIS+0+3),a
        ld a,c
        rrca
        rrca
        and 3Ch
        ld h,a
        add a,l               ; non oltre il bordo della pagina
        jr nc,cuc30
        xor a
        sub l
        ld h,a
cuc30:  ld a,h
        ld (DIS+0+4),a
        ld a,c
        and 15
        ld h,a
        add a,a
        add a,a
        add a,a
        add a,a
        or h
        ld (DIS+0+8),a
        ld de,4
        add ix,de
        dec b
        ret z
        jr cup1
cuf0:   ld de,4
        add ix,de
        djnz cup0
        ret
cup1:   ld a,(ix+1)           ; fuori dallo schermo?
        or a
        jr nz,cuf1
        ld a,(ix+2)
        sub 133               ; lontanissimo
        cp 58
        jr nc,cuf1
        add a,2
        bit 4,(ix+3)
        jr z,cuc21
        add a,60
cuc21:  add a,a
        ld h,T99/256          ; T99 = xx0Eh: 120 voci da 2, tutte nella stessa pagina
        add a,T99 AND 255
        ld l,a
        ld e,(hl)             ; x, col segno
        inc l
        ld a,(hl)
        or a
        jr z,cuf1
        ld c,a                ; punti e colore
        ld a,e
        rlca
        sbc a,a
        ld d,a
        ld l,(ix+0)
        ld h,0
        add hl,de
        ld a,h
        or a
        jr nz,cuf1
        ld de,(SKP)           ; il cielo scorre
        add hl,de
        ld de,-7
        add hl,de
        res 0,l
        ld a,h
        and 1
        ld h,0
        ld (DIS+12),hl
        ld (DIS+12+3),a
        ld a,c
        rrca
        rrca
        and 3Ch
        ld h,a
        add a,l               ; non oltre il bordo della pagina
        jr nc,cuc31
        xor a
        sub l
        ld h,a
cuc31:  ld a,h
        ld (DIS+12+4),a
        ld a,c
        and 15
        ld h,a
        add a,a
        add a,a
        add a,a
        add a,a
        or h
        ld (DIS+12+8),a
        ret
cuf1:   ld de,4
        add ix,de
        djnz cup1
        ret
