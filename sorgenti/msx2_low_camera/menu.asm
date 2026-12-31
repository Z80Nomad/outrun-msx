; ---- schermate: titolo e scelta della musica, arrivi, classifica
PUN   equ W+32                ; 7 cifre
POSTO equ W+40
CURN  equ W+41
RIPE  equ W+42
FREL  equ W+43
FDUR  equ W+44
INK   equ W+46
SMO   equ W+47                ; valore di R25 per la schermata
FTM   equ W+48
MPRE  equ W+49
CLA   equ W+64                ; 7 x (nome 8, punti 7, tappa)
GBUF  equ W+192
TIP     equ W+60              ; dove continua la schermata d'inizio (0 = pacchi normali)
TSC     equ W+62              ; 0 schermata d'inizio, 1 autoradio
TITOLO: ld sp,0F000h
        di
        ld hl,TITT
        ld (TIP),hl
        ld a,TITP
        ld h,8
        call mscher
        ld hl,0
        ld (TIP),hl
        ld hl,TXSA            ; la scritta che lampeggia e il pezzo di strada vuota, nella pagina nascosta
        ld c,1
        call radb
        call accendi
        ld hl,1800
        ld (FDUR),hl
        xor a
        ld (TSC),a
        ld (FREL),a
        ld (MPRE),a
        jp ti2
RADIO:  xor a
        ld h,8
        call mscher
        call rad2             ; l'autoradio con la canzone di adesso
        ld de,0E000h          ; livelli del display: due sprite
        ld c,0
        call vset
        xor a
        ld b,64
        call rad3
        ld de,0D800h
        ld c,0
        call vset
        call radc
        call radc
        ld de,0DA00h
        ld c,0
        call vset
        ld hl,RADS
        ld bc,0998h
        otir
        call accendi
        call radm             ; le altre due immagini nella pagina nascosta
        ld hl,1800            ; mezzo minuto e si vede la classifica
        ld (FDUR),hl
        xor a
        ld (FREL),a
        ld (MPRE),a
        inc a
        ld (TSC),a
ti2:    ld a,(TSC)
        or a
        push af
        call nz,livel
        pop af
        call z,lampo
        call battito
        ld hl,(FDUR)
        dec hl
        ld (FDUR),hl
        ld a,h
        or l
        jr nz,ti3
        ld a,255
        ld (POSTO),a
        call mostrcl
        jp TITOLO
ti3:    in a,(0AAh)           ; tasto P: musica FM o PSG, se c'e' il chip FM
        and 0F0h
        or 4
        out (0AAh),a
        ld a,(PKE)
        ld b,a
        in a,(0A9h)
        and 20h
        ld (PKE),a
        jr nz,ti3b
        ld a,b
        or a
        jr z,ti3b
        ld a,(FMP)            ; FM -> SCC -> PSG, solo quelli che ci sono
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
        ld hl,PSGZ
        ld b,4
ti3e:   ld a,(hl)
        out (0A0h),a
        inc hl
        ld a,(hl)
        out (0A1h),a
        inc hl
        djnz ti3e
        ld a,(MCN)
        call brano
        ld hl,1800
        ld (FDUR),hl
ti3b:   call premuto
        ld a,(TSC)
        jr z,ti3x
        or a
        jp z,RADIO
        jp ti6
ti3x:   or a
        jp z,ti2
        ld a,c                ; frecce: su e sinistra la canzone prima, giu' e destra quella dopo
        and 0F0h
        ld hl,MPRE
        cp (hl)
        ld (hl),a
        jp z,ti2
        ld b,a
        and 30h
        ld a,(MCN)
        jr z,ti4
        or a
        jp z,ti2
        dec a
        jr ti5
ti4:    ld c,a
        ld a,b
        and 0C0h
        jp z,ti2
        ld a,c
        cp 2
        jp z,ti2
        inc a
ti5:    call brano
        call radk
        ld hl,1800
        ld (FDUR),hl
        jp ti2
; righe 100-211: la mano sul tasto e il titolo nel display
rad2:   ld de,6400h
        ld c,0
        call vset
        ld a,(MCN)
        add a,RADP
        jp spacca
; pagina nascosta: prossima canzone nelle righe 256-367, quella dopo 368-479, quella di partenza a pezzi negli spazi che restano
RBUF    equ 0E3F1h            ; registri del comando (15)
RAD0    equ W+63              ; canzone di partenza
radm:   ld a,(MCN)
        ld (RAD0),a
        call radn
        push af
        ld de,0
        ld c,4
        call vset
        pop af
        push af
        add a,RADP
        call spacca
        pop af
        call radn
        push af
        ld de,7000h
        ld c,4
        call vset
        pop af
        add a,RADP
        call spacca
        ld hl,RADT0
        ld c,1                ; dallo schermo alla pagina nascosta
        jr radb
radn:   inc a
        cp 3
        ret c
        xor a
        ret
radk:   ld a,(RAD0)           ; canzone MCN sullo schermo
        ld b,a
        ld a,(MCN)
        sub b
        jr nc,radk1
        add a,3
radk1:  ld c,0
        ld hl,RADT0
        jr z,radb
        ld hl,RADT1
        dec a
        jr z,radb
        ld hl,RADT2
; elenco di rettangoli: larghezza (0 = fine), altezza, x e y nella pagina nascosta, x e y sullo schermo
radb:   ld a,(hl)
        or a
        ret z
        inc hl
        ld (RBUF+8),a
        ld a,(hl)
        inc hl
        ld (RBUF+10),a
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        push de
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ex (sp),hl            ; HL = nascosta, DE = schermo
        ld b,1                ; pagina di partenza
        ld a,c
        or a
        jr z,radb1
        ex de,hl
        ld b,0
radb1:  ld a,l
        ld (RBUF+0),a
        ld a,h
        ld (RBUF+2),a
        ld a,b
        ld (RBUF+3),a
        xor 1
        ld (RBUF+7),a
        ld a,e
        ld (RBUF+4),a
        ld a,d
        ld (RBUF+6),a
        xor a
        ld (RBUF+1),a
        ld (RBUF+5),a
        ld (RBUF+9),a
        ld (RBUF+11),a
        ld (RBUF+12),a
        ld (RBUF+13),a
        ld a,0D0h             ; HMMM
        ld (RBUF+14),a
        push bc
radb2:  call fatto
        jr c,radb2
        outr 32,17
        ld hl,RBUF
        ld bc,0F9Bh
        otir
radb3:  call fatto
        jr c,radb3
        pop bc
        pop hl
        jr radb
RADT1:  db 180,112, 36,0, 36,100, 0
RADT2:  db 180,112, 36,112, 36,100, 0
RADT0:  db 36,112, 0,0, 36,100, 40,112, 216,0, 72,100, 36,112, 0,112, 112,100, 40,112, 216,112, 148,100
        db 28,28, 0,224, 188,100, 28,28, 28,224, 188,128, 28,28, 56,224, 188,156, 28,28, 84,224, 188,184, 0
radc:   ld a,8                ; un colore a riga
        ld b,1
        call rad3
        ld a,8                ; arancione (SCREEN 8: colori fissi)
        ld b,15
rad3:   out (98h),a
        nop
        nop
        djnz rad3
        ret
RADS:   db 108,168,0,0, 108,184,4,0, 216
; PREMI SPAZIO: due terzi di secondo si', un terzo no
lampo:  ld a,(FDUR)
        and 63
        ld hl,TXNO
        cp 20
        jr z,lam1
        ld hl,TXSI
        or a
        ret nz
lam1:   ld c,0
        jp radb
TXSA:   db 104,10, 0,0, 64,150, 104,10, 0,16, 64,162, 0
TXSI:   db 104,10, 0,0, 64,150, 0
TXNO:   db 104,10, 0,16, 64,150, 0
; un'immagine dei livelli ogni 4 quadri: 6 righe per 4 colonne di 8 punti
livel:  ld a,(FDUR)
        and 3
        ret nz
        ld a,(FDUR)
        rrca
        rrca
        and 31
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        ld d,h
        ld e,l
        add hl,hl
        add hl,de             ; x24
        ld de,LIVEL
        add hl,de
        ld de,0E000h
        ld b,4
lv1:    push bc
        push de
        ld c,0
        call vset
        ld bc,0698h
        otir
        pop de
        ld a,e
        add a,16
        ld e,a
        pop bc
        djnz lv1
        ret
LIVEL:
        db 136,136,138,170,170,170,0,0,2,2,170,170,32,168,168,168,170,170,0,0,0,0,160,160
        db 0,40,40,168,168,170,0,2,2,10,138,170,128,128,160,168,168,170,0,0,0,0,160,160
        db 32,160,160,160,160,170,0,10,10,10,10,170,0,0,32,32,32,170,0,0,32,32,32,160
        db 0,128,160,160,160,170,2,10,10,10,138,170,0,0,0,2,10,170,0,0,32,32,32,160
        db 128,130,130,162,170,170,2,10,10,10,170,170,2,2,2,2,170,170,32,32,32,32,160,160
        db 0,0,130,170,170,170,0,10,138,138,138,170,2,2,2,2,10,170,32,32,32,32,160,160
        db 0,0,2,10,170,170,128,128,130,130,130,170,0,0,128,130,162,170,0,32,32,32,160,160
        db 0,8,8,10,170,170,0,128,130,162,162,170,2,130,130,162,162,170,0,0,32,160,160,160
        db 8,8,8,8,170,170,0,32,160,170,170,170,0,0,160,170,170,170,0,128,128,128,160,160
        db 8,8,8,8,138,170,0,128,128,128,168,170,0,32,160,168,168,170,0,0,0,128,128,160
        db 0,8,8,10,10,170,0,0,0,8,170,170,0,32,40,40,40,170,0,0,128,128,128,160
        db 0,0,2,130,130,170,8,8,8,40,40,170,32,40,42,42,42,170,0,0,0,0,160,160
        db 2,130,130,162,170,170,8,40,40,168,170,170,42,42,170,170,170,170,160,160,160,160,160,160
        db 0,128,130,130,170,170,0,32,32,40,42,170,0,8,170,170,170,170,0,0,128,160,160,160
        db 0,128,168,168,170,170,0,32,32,160,168,170,2,2,2,138,170,170,32,160,160,160,160,160
        db 0,8,136,168,168,170,0,32,32,32,162,170,0,0,0,10,138,170,32,32,160,160,160,160
        db 8,136,168,170,170,170,32,32,160,160,170,170,0,8,8,8,170,170,160,160,160,160,160,160
        db 0,32,42,42,42,170,160,160,160,162,170,170,0,0,32,40,40,170,128,128,160,160,160,160
        db 0,34,34,170,170,170,136,138,170,170,170,170,0,0,0,0,160,170,128,128,128,160,160,160
        db 32,34,34,34,162,170,10,170,170,170,170,170,0,128,162,162,170,170,0,128,128,128,128,160
        db 32,32,32,34,170,170,138,170,170,170,170,170,160,160,162,162,170,170,128,128,128,128,160,160
        db 0,0,128,168,168,170,0,0,34,42,42,170,32,32,32,162,162,170,0,0,128,128,160,160
        db 0,8,40,168,168,170,0,2,2,34,34,170,0,34,34,34,162,170,0,0,128,128,128,160
        db 0,0,136,136,138,170,2,34,34,34,34,170,0,0,2,34,42,170,0,0,32,160,160,160
        db 136,138,138,138,170,170,0,2,34,162,170,170,0,0,40,42,170,170,32,32,160,160,160,160
        db 130,138,138,138,138,170,0,0,128,162,170,170,0,0,0,136,138,170,0,32,32,32,160,160
        db 0,0,8,8,10,170,0,8,8,8,136,170,0,0,136,136,138,170,32,32,32,32,160,160
        db 0,0,0,128,128,170,8,136,136,136,168,170,128,128,136,136,168,170,0,32,32,32,160,160
        db 0,0,0,32,170,170,8,136,168,168,170,170,8,10,10,42,170,170,32,32,32,32,160,160
        db 0,0,0,34,170,170,128,128,128,128,170,170,2,34,34,42,42,170,0,0,0,0,128,160
        db 0,0,42,42,42,170,0,0,128,136,168,170,8,40,42,42,42,170,0,0,0,0,0,160
        db 2,10,10,42,42,170,0,0,0,2,130,170,0,8,40,42,42,170,0,0,0,0,0,160
ti6:    ; ---- si parte
        ld hl,PUN
        ld b,7
ti7:    ld (hl),0
        inc hl
        djnz ti7
        outr 2,1
        call strada
        call tnuovo
        ld hl,0
        ld (VEL),hl
        ld (LAT),hl
        ld (CUR),hl
        xor a
        ld (MARCIA),a
        ld (ARR),a
        ld (URT),a
        ld (SGO),a
        ld (NUOVA),a
        ld (ARCF),a
        inc a
        call carica
        ld a,4                ; cielo spento per i primi giri: li' c'e' ancora il cruscotto
        ld (BUIO),a
        call semdis
        ld hl,PSGI
        ld b,4
ps9:    ld a,(hl)
        out (0A0h),a
        inc hl
        ld a,(hl)
        out (0A1h),a
        inc hl
        djnz ps9
        jp GIRO
; ---- la corsa e' finita
FINECO: ld sp,0F000h
        ld a,(ARR)
        or a
        call nz,arrivo
        call percor
        call classi
        jp TITOLO
; ---- percorso a fine gara: le tappe fatte si accendono una alla volta
PER     equ 0EBF0h            ; tappa fatta in ogni colonna (5)
segnat: ld a,(TAP)            ; dal cronometro, ogni tanto
        ld hl,COLO+4
        ld c,4
sg_1:   cp (hl)
        jr nc,sg_2
        dec hl
        dec c
        jr sg_1
sg_2:   ld hl,PER
        ld b,0
        add hl,bc
        ld (hl),a
        ret
COLO:   db 1,2,4,7,11
percor: call segnat
        ld a,c
        ld (PERN),a
        ld hl,MAPT            ; le caselle accese, nella pagina 1
        ld (TIP),hl
        ld a,MAPP
        ld h,8
        call mscher
        ld hl,0
        ld (TIP),hl
        outr 32,17
        ld hl,COPIA
        ld bc,0F9Bh
        otir
pe_1:   call fatto
        jr c,pe_1
        ld a,MAPP+1
        ld h,8
        call mscher
        call accendi
        xor a
pe_2:   ld (PERC),a
        call riga_t           ; C = colonna, B = posto nella colonna
        ld a,c
        or a
        jr z,pe_4
        push bc               ; la strada da quella prima
        dec c
        call riga_c
        ld d,b                ; posto di prima
        pop hl
        ld a,h
        cp d
        ld b,d
        push af
        call cella            ; D = x, E = y della casella di prima
        ld a,d
        add a,36
        ld d,a
        pop af
        ld a,e
        jr z,pe_3
        add a,18
pe_3:   sub 6
        ld e,a
        ld hl,18*256+12       ; alta 18, larga 12
        call accen
        ld b,10
        call aspett
pe_4:   call riga_t
        call cella
        ld hl,24*256+36
        call accen
        ld b,28
        call aspett
        ld a,(PERN)
        ld b,a
        ld a,(PERC)
        cp b
        jr nc,pe_5
        inc a
        jr pe_2
pe_5:   ld hl,420
        ld (FDUR),hl
pe_6:   call battito
        ld hl,(FDUR)
        dec hl
        ld (FDUR),hl
        ld a,h
        or l
        ret z
        call premuto
        jr z,pe_6
        ret
PERN    equ 0EBF5h
PERC    equ 0EBF6h
riga_t: ld a,(PERC)
        ld c,a
riga_c: ld b,0                ; C = colonna -> B = posto
        ld hl,PER
        add hl,bc
        ld a,(hl)
        ld hl,COLO
        add hl,bc
        sub (hl)
        ld b,a
        ret
cella:  ld a,c                ; x = 12+48c
        add a,a
        add a,c
        add a,a
        add a,a
        add a,a
        add a,a
        add a,12
        ld d,a
        ld a,b                ; y = 102+18*(2b-c)
        add a,a
        sub c
        ld e,a
        add a,a
        add a,a
        add a,a
        add a,e
        add a,a
        add a,102
        ld e,a
        ret
accen:  push hl               ; copia D,E largo L alto H dalla pagina 1 alla 0
        outr 32,17
        pop hl
        ld c,9Bh
        xor a
        out (c),d
        out (9Bh),a
        out (c),e
        inc a
        out (9Bh),a
        dec a
        out (c),d
        out (9Bh),a
        out (c),e
        out (9Bh),a
        out (c),l
        out (9Bh),a
        out (c),h
        out (9Bh),a
        out (9Bh),a
        out (9Bh),a
        ld a,0D0h
        out (9Bh),a
ac_1:   call fatto
        jr c,ac_1
        ret
aspett: push bc
        call battito
        pop bc
        djnz aspett
        ret
arrivo: ld a,(TAP)
        sub 11
        add a,a
        add a,2
        push af
        ld h,8
        call mscher
        ; copia nella pagina 1 e poi solo quello che si muove
        outr 32,17
        ld hl,COPIA
        ld bc,0F9Bh
        otir
        outr 2,15
ar1:    call fatto
        jr c,ar1
        pop af
        inc a
        call trova
ar2:    ld a,(hl)
        inc hl
        or a
        jr z,ar4
        cp 255
        jr nz,ar3
        call avanti
        jr ar2
ar3:    ld b,a
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        push bc
        ld c,4
        call vset
        pop bc
        ld c,98h
        otir
        call tic
        jr ar2
ar4:    call accendi
        xor a
        ld (FREL),a
        ld hl,900
        ld (FDUR),hl
ar5:    call battito
        ld hl,(FDUR)
        dec hl
        ld (FDUR),hl
        ld a,h
        or l
        ret z
        ld a,l
        and 1Fh
        jr nz,ar6
        bit 5,l
        ld a,1Fh
        jr z,ar7
        ld a,3Fh
ar7:    out (99h),a
        ld a,82h
        out (99h),a
ar6:    call premuto
        jr z,ar5
        ret
COPIA:  dw 0,0,0,256,256,212
        db 0,0,0D0h
; ---- una schermata intera. A = quale, H = R25
mscher: ld l,a
        ld a,h
        ld (SMO),a
        push hl
        outr 2,1
        outr 0,7              ; bordo nero: qui il colore e' a 8 bit
        outr 0,15
        outr 0,23
        ld hl,PSGZ
        ld b,4
ms1:    ld a,(hl)
        out (0A0h),a
        inc hl
        ld a,(hl)
        out (0A1h),a
        inc hl
        djnz ms1
        outr 0Eh,0            ; SCREEN 8
        outr 0,7              ; qui il bordo e' un colore a 8 bit
        xor a
        ld (SCA),a
        ld (BL2),a
        outr 0,23
        outr 1Fh,2
        outr 0B7h,5
        outr 1,11
        outr 1Ch,6
        outr 0,16
        ld hl,PALM
        ld bc,209Ah
        otir
        ld de,0D800h
        ld c,0
        call vuota
        ld de,0
        ld c,0
        call vset
        pop hl
        ld a,l
; ---- pacco A nella memoria video, dal posto gia' scritto
spacca: call trova
        ld de,0C000h
sp1:    ld a,(hl)
        inc hl
        ld c,a
        and 3Fh
        ld b,a
        ld a,c
        cp 40h
        jr nc,sp3
        inc b
sp2:    ld a,(hl)             ; lettere
        inc hl
        ld (de),a
        out (98h),a
        inc e
        jp nz,sp2b
        call giro4
sp2b:   djnz sp2
        jr sp1
sp3:    cp 254
        ret z
        jr c,sp4
        call avanti
        jr sp1
sp4:    inc b
        inc b
        inc b
        cp 80h
        jr nc,sp5
        ld a,(hl)
        inc hl
        cpl                   ; -(dist) = -(a+1) = cpl a
        push hl
        ld l,a
        ld h,255
        jr sp7
sp5:    cp 0C0h
        jr nc,sp6
        ld c,(hl)
        inc hl
        ld a,(hl)
        inc hl
        push hl
        ld h,a
        ld l,c
        xor a
        sub l
        ld l,a
        ld a,0
        sbc a,h
        ld h,a
        jr sp7
sp6:    push hl
        ld hl,0FF00h
sp7:    add hl,de
        ld a,h
        and 0Fh
        or 0C0h
        ld h,a
sp8:    ld a,(hl)
        ld (de),a
        out (98h),a
        inc l
        jp nz,sp9
        inc h
        ld a,h
        and 0Fh
        or 0C0h
        ld h,a
sp9:    inc e
        jp nz,sp9b
        call giro4
sp9b:   djnz sp8
        pop hl
        jr sp1
giro4:  inc d
        ld a,d
        and 0Fh
        or 0C0h
        ld d,a
        jp tic
trova:  ld l,a                ; A = pacco -> HL, banco inserito
        ld h,0
        ld d,h
        ld e,l
        add hl,hl
        add hl,de
        ld de,SCHT
        add hl,de
        ld a,(hl)
        inc hl
        ld (LBK),a
        ld (9000h),a
        ld (BKS),a
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ret
avanti: ld hl,(TIP)           ; la schermata d'inizio e' a pezzi, negli avanzi dei banchi
        ld a,h
        or a
        jr z,avan1
        ld a,(hl)
        inc hl
        push de
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld (TIP),hl
        ex de,hl
        pop de
        ld (LBK),a
        ld (9000h),a
        ld (BKS),a
        ret
avan1:  ld hl,8000h
        ld a,(LBK)
        inc a
        ld (LBK),a
        ld (9000h),a
        ld (BKS),a
        ret
accendi: outr 42h,1
        ret
PSGZ:   db 7,0BFh, 8,0, 9,0, 10,0
; colori delle schermate: 8 rosso 10 azzurro 11 giallo 12 grigio 14 blu notte 15 bianco
PALM:   dw 0,0,0,0,0,0,0,0, 0171h,0,0637h,0672h,0444h,0,0112h,0777h
; ---- strada comune a tutte le tappe
strada: outr NERO,7
        outr 6,0              ; via dalla SCREEN 8: li' gli indirizzi sono intrecciati
        ld b,80
        djnz $
        ; ---- strada: disegni a 2000h+4000h*k, colori a 4000h*k
        ld a,BDIS
        ld (PRO),a
        call pagina
        ld bc,400h
        ld de,2000h
di1:    push bc
        push de
        call posto
        ld b,8
        call bl
        pop de
        pop bc
        ld a,d
        add a,40h
        ld d,a
        jr nc,di2
        ld c,4
di2:    djnz di1
        ld a,BCOL
        ld (PRO),a
        call pagina
        ld bc,800h
        ld de,0
co_1:   push bc
        push de
        call posto
        ld b,8
        call bl
        pop de
        pop bc
        ld a,d
        add a,40h
        ld d,a
        jr nc,co_2
        ld c,4
co_2:   djnz co_1
        ; nomi: 32 tabelle, righe 12-26 di ognuna
        ld a,BNOM
        ld (PRO),a
        call pagina
        ld c,0
        ld de,0A00h
        ld b,6
no_1:   push bc
        ld b,6
no_2:   push bc
        push de
        call posto
        ld bc,0E098h
        otir                  ; 480 byte
        ld b,0
        otir
        pop de
        ld a,h
        cp 0BCh               ; finite le 32
        jr z,no_4
        inc d
        inc d
        inc d
        inc d
        pop bc
        djnz no_2
        ld a,d
        add a,8
        ld d,a
        pop bc
        djnz no_1
        jr no_5
no_4:   pop bc
        pop bc
no_5:   ret
; ---- un ritorno verticale, con la musica
battito: in a,(99h)           ; gia' passato?
        rlca
        jr c,bt9
        outr 2,15             ; altrimenti si guarda il livello del ritorno (S#2 bit 6): chiedere di continuo a S#0
bt1:    in a,(99h)            ; sulla macchina vera ogni tanto cancella il segnale proprio mentre arriva
        bit 6,a
        jr nz,bt1
bt2:    in a,(99h)
        bit 6,a
        jr z,bt2
        outr 0,15
        in a,(99h)
bt9:    jp tic1
; pulsante A del joystick (bit 4 di B): vale solo se resta premuto; l'autofire e i contatti ballerini non contano. A = 1 a ogni quadro, 2 ogni due
joya:   push hl
        ld hl,JF
        bit 4,b
        jr nz,jy1
        ld (hl),0
        pop hl
        ret
jy1:    add a,(hl)
        cp 7
        jr c,jy3
        ld (hl),7
        pop hl
        ret
jy3:    ld (hl),a
        res 4,b
        pop hl
        ret
; comandi -> C (come fisica): 7 destra 6 giu' 5 su 4 sinistra 0 spazio
leggi:  in a,(0AAh)
        and 0F0h
        or 8
        out (0AAh),a
        in a,(0A9h)
        cpl
        and 0F1h
        ld c,a
        ld a,15
        out (0A0h),a
        in a,(0A2h)
        and 80h
        or 0Fh
        out (0A1h),a
        ld a,14
        out (0A0h),a
        in a,(0A2h)
        cpl
        ld b,a
        bit 0,b
        jr z,lg1
        set 5,c
lg1:    bit 1,b
        jr z,lg2
        set 6,c
lg2:    bit 2,b
        jr z,lg3
        set 4,c
lg3:    bit 3,b
        jr z,lg4
        set 7,c
lg4:    ld a,1
        call joya
        ld a,b
        and 30h
        ret z
        set 0,c
        ret
premuto: call leggi           ; NZ = spazio premuto dopo essere stato lasciato
        ld a,c
        and 1
        jr nz,pr1
        ld a,(FREL)           ; lasciato: contano solo 12 quadri di fila (i pulsanti veri rimbalzano)
        cp 12
        jr nc,pr0
        inc a
        ld (FREL),a
pr0:    xor a
        ret
pr1:    ld a,(FREL)
        cp 12
        jr nc,pr2
        xor a
        ld (FREL),a
        ret
pr2:    or a
        ret
attesa: ld (FDUR),hl
        xor a
        ld (FREL),a
at1:    call premuto
        ret nz
        call battito
        ld hl,(FDUR)
        dec hl
        ld (FDUR),hl
        ld a,h
        or l
        jr nz,at1
        ret
; ---- punteggio: a ogni passo le decine crescono con la velocita'
punti:  ld a,(VEL+1)
        ld hl,PUN+5
pu1:    add a,(hl)            ; A = quanto aggiungere alla cifra HL
        ld (hl),a
pu2:    cp 10
        ret c
        sub 10
        ld (hl),a
        dec hl
        inc (hl)
        ld a,l
        cp PUN AND 255
        ret c
        ld a,(hl)
        jr pu2
premio: ld a,(TIMU)           ; tempo rimasto x 10.000
        ld hl,PUN+2
        call pu1
        ld a,(TIMD)
        ld hl,PUN+1
        jr pu1
; ---- un segno 8x12. A = segno, D = riga in punti, E = colonna; INK = colore. Lo sfondo pulito sta nella pagina 1
segno:  push hl
        push de
        push bc
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        ld b,h
        ld c,l
        add hl,hl
        add hl,bc             ; x12
        ld bc,SEGNI
        add hl,bc
        ld a,e
        add a,a
        add a,a
        add a,a
        ld e,a
        ld b,12
se1:    push bc
        ld c,4
        call vget
        push hl
        ld a,(hl)
        ld hl,GBUF
        ld c,a
        ld b,8
se2:    in a,(98h)
        rlc c
        jr nc,se3
        ld a,(INK)
se3:    ld (hl),a
        inc hl
        djnz se2
        ld c,0
        call vset
        ld hl,GBUF
        ld bc,0898h
        otir
        pop hl
        inc hl
        inc d
        pop bc
        djnz se1
        pop bc
        pop de
        pop hl
        jp tic                ; la musica non si ferma
; riporto = il chip video sta ancora copiando; intanto la musica
fatto:  outr 2,15
        in a,(99h)
        ld b,a
        outr 0,15
        push bc
        call tic
        pop bc
        ld a,b
        rrca
        ret
vget:   ld a,d
        rlca
        rlca
        and 3
        or c
        out (99h),a
        ld a,8Eh
        out (99h),a
        ld a,e
        out (99h),a
        ld a,d
        and 3Fh
        out (99h),a
        nop
        ret
frase:  ld a,(hl)             ; B segni da HL
        inc hl
        call segno
        inc e
        djnz frase
        ret
numero: ld b,7                ; 7 cifre da HL, senza gli zeri davanti
        ld c,0
ce1:    ld a,(hl)
        inc hl
        or a
        jr nz,ce2
        cp c
        jr nz,ce2
        ld a,b
        dec a
        jr z,ce2
        xor a
        jr ce3
ce2:    dec hl
        ld a,(hl)
        inc hl
        inc a
        ld c,1
ce3:    call segno
        inc e
        djnz ce1
        ret
classi: ld hl,CLA+8
        ld bc,7*256
cl1:    push hl
        push bc
        ld de,PUN
        ld b,7
cl2:    ld a,(de)
        cp (hl)
        jr c,cl3
        jr nz,cl4
        inc hl
        inc de
        djnz cl2
cl3:    pop bc
        pop hl
        ld de,16
        add hl,de
        inc c
        djnz cl1
        ld a,255
        ld (POSTO),a
        jr mostrcl
cl4:    pop bc
        pop hl
        ld a,c
        ld (POSTO),a
        ld a,6                ; si fa posto
        sub c
        jr z,cl5
        add a,a
        add a,a
        add a,a
        add a,a
        ld c,a
        ld b,0
        ld hl,CLA+95
        ld de,CLA+111
        lddr
cl5:    call nostro
        ld b,8
        xor a
cl6:    ld (hl),a
        inc hl
        djnz cl6
        ex de,hl
        ld hl,PUN
        ld bc,7
        ldir
        ld a,(TAP)
        ld b,1
        ld hl,PRO5
cl7:    cp (hl)
        jr c,cl8
        inc b
        inc hl
        jr cl7
cl8:    ld a,b
        ld (de),a
mostrcl: ld a,1
        ld h,18h
        call mscher
        outr 32,17            ; copia pulita nella pagina 1
        ld hl,COPIA
        ld bc,0F9Bh
        otir
        outr 2,15
mc0:    call fatto
        jr c,mc0
        ld b,0
mc1:    push bc
        call rigacl
        pop bc
        inc b
        ld a,b
        cp 7
        jr nz,mc1
        ld a,0DCh             ; sotto: il punteggio appena fatto
        ld (INK),a
        ld hl,RIGP
        ld de,190*256+6
        ld b,10
        call frase
        ld hl,PUN
        ld de,190*256+17
        call numero
        call accendi
        ld a,(POSTO)
        inc a
        jr nz,nome
        ld b,120              ; due secondi in cui i tasti non contano
mc9:    push bc
        call battito
        pop bc
        djnz mc9
        ld hl,480
        jp attesa
PRO5:   db 2,4,7,11,255
nostro: ld a,(POSTO)          ; HL = la nostra riga
nost1:  add a,a
        add a,a
        add a,a
        add a,a
        ld l,a
        ld h,0
        ld de,CLA
        add hl,de
        ret
rigacl: ld a,(POSTO)          ; B = riga 0-6
        cp b
        ld a,0FFh
        jr nz,rc_1
        ld a,0DCh
rc_1:   ld (INK),a
        call rigay
        ld e,3
        ld a,b
        add a,2
        call segno
        ld a,b
        push de
        call nost1
        pop de
        ld e,6
        ld b,8
        call frase
        ld e,17
        call numero
        ld e,27
        ld a,(hl)
        inc a
        jp segno
rigay:  ld a,b                ; riga B -> D
        add a,a
        add a,a
        ld d,a
        add a,a
        add a,a
        add a,d
        add a,42
        ld d,a
        ret
; ---- si scrive il nome: frecce o leva, oppure i tasti delle lettere; spazio o invio = fatto
nome:   call nostro
        ld (hl),11
        xor a
        ld (CURN),a
        ld (FREL),a
        ld (MPRE),a
        ld (RIPE),a
        ld hl,3600            ; un minuto al massimo
        ld (FDUR),hl
no1_:   ld a,(POSTO)
        ld b,a
        call rigacl
no2:    call battito
        ld hl,(FDUR)
        dec hl
        ld (FDUR),hl
        ld a,h
        or l
        jp z,no9
        call premuto
        jp nz,no9
        ld a,(FDUR)
        and 15
        jr nz,no3
        ld a,(FDUR)           ; lampeggia
        and 16
        ld a,0DCh
        jr z,no2b
        ld a,0E8h
no2b:   ld (INK),a
        call quila
        ld a,(CURN)
        add a,6
        ld e,a
        ld a,(POSTO)
        ld b,a
        call rigay
        ld a,(hl)
        or a
        jr nz,no2c
        ld a,38               ; posto vuoto: un trattino
no2c:   call segno
no3:    call tasto            ; lettere
        ld hl,MPRE
        cp (hl)
        ld (hl),a
        jr z,no4
        or a
        jr z,no4
        cp 254
        jr z,no9
        cp 253
        jr z,no3b
        push af
        call quila
        pop af
        ld (hl),a
        jr noav
no3b:   call quila
        ld (hl),0
        jr noin
no4:    ld a,(JF)             ; seconda lettura nello stesso quadro: il conto del pulsante non cambia
        push af
        call leggi            ; frecce, con ripetizione
        pop af
        ld (JF),a
        ld a,c
        and 0F0h
        ld hl,RIPE
        jr nz,no5
        ld (hl),a
        jr no2
no5:    inc (hl)
        ld b,a
        ld a,(hl)
        cp 1
        jr z,no6
        cp 16
        jp c,no2
        ld (hl),11
no6:    push bc
        call quila
        pop bc
        ld a,(hl)
        bit 5,b
        jr nz,no7
        bit 6,b
        jr nz,no8
        bit 7,b
        jr nz,noav
noin:   ld hl,CURN            ; indietro
        ld a,(hl)
        or a
        jp z,no1_
        dec (hl)
        jp no1_
noav:   ld hl,CURN            ; avanti
        ld a,(hl)
        cp 7
        jp z,no1_
        inc (hl)
        jp no1_
no7:    inc a
        cp 39
        jr c,no8b
        xor a
        jr no8b
no8:    dec a
        jp p,no8b
        ld a,38
no8b:   ld (hl),a
        jp no1_
no9:    ld a,(POSTO)          ; fatto: si guarda un momento
        ld b,a
        call rigacl
        ld hl,240
        jp attesa
quila:  call nostro
        ld a,(CURN)
        ld e,a
        ld d,0
        add hl,de
        ret
; tasto premuto -> A = segno (lettere), 253 indietro, 254 invio, 0 niente
tasto:  ld b,2
ta1:    call rigat
        jr z,ta3
        ld c,a
        ld a,b
        add a,a
        add a,a
        add a,a
        sub 12                ; riga 2 bit 6 = A = 11
        ld d,a
ta2:    inc d
        srl c
        jr nc,ta2
        ld a,d
        cp 11
        jr c,ta3
        cp 37
        ret c
ta3:    inc b
        ld a,b
        cp 6
        jr nz,ta1
        ld b,7
        call rigat
        ld b,a
        ld a,254
        bit 7,b
        ret nz
        dec a
        bit 5,b
        ret nz
        xor a
        ret
rigat:  in a,(0AAh)
        and 0F0h
        or b
        out (0AAh),a
        in a,(0A9h)
        cpl
        or a
        ret
        include "schermi.asm"

BUIO    equ W+59              ; quadri al buio prima della partenza
buio:   dec a
        ld (BUIO),a
        ret
