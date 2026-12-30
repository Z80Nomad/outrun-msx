; ---- finali animati, griglia di partenza, classifica
fine:   ld sp,0F000h
        ld a,(ARR)
        or a
        jr z,fine1
        ld a,(TAP)
        sub 10
        ld hl,900
        call cinema
fine1:  call spegni
        ld a,BPER
        call quadr
        call accendi
        xor a
        ld (MUTO),a
        ei
        ld a,(TICK)
        ld (FTK),a
        ld a,BINI
        ld (7000h),a
        call perc
        ld hl,150
        call attesa
        call classi
        jp titolo
; aspetta fino a HL ritorni: NZ = premuto spazio
attesa: ld (FDUR),hl
        xor a
        ld (FREL),a
        ld a,(TICK)
        ld (FTK),a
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
battito: ld hl,FTK            ; un ritorno alla volta, senza perderne
ba1:    ld a,(TICK)
        cp (hl)
        jr z,ba1
        inc (hl)
        ret
premuto: call leggi           ; NZ se spazio premuto dopo essere stato lasciato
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
; A = film (0 partenza, 1-5 arrivi), HL = quanto dura
cinema: ld (FDUR),hl
        ld (FNUM),a
        call spegni
        ld a,BMIS
        ld (7000h),a
        ld a,(FNUM)
        ld e,a
        ld d,0
        ld hl,FTAB
        add hl,de
        ld a,(hl)
        ld (FBAN),a
        call quadr
        ld a,BMIS
        ld (7000h),a
        ld hl,SPRF
        ld de,3800h
        ld bc,512
        call manda
        call accendi
        call banc0
        ld hl,0A000h
        ld (FSEQ),hl
        ld a,(hl)
        ld (FT),a
        xor a
        ld (MUTO),a
        ld (FREL),a
        ld h,a
        ld l,a
        ld (FTM),hl
        ld a,(TICK)
        ld (FTK),a
        ei
ci1:    call battito
        call parti
        ld hl,(FTM)
        inc hl
        ld (FTM),hl
        ld de,(FDUR)
        or a
        sbc hl,de
        ret nc
        ld hl,(FTM)
        ld de,300             ; dopo un po' al posto della frase i punti
        or a
        sbc hl,de
        ld a,h
        or l
        jr nz,ci2
        ld a,(FNUM)
        or a
        call nz,rigap
ci2:    call premuto
        jr z,ci3
        ld hl,(FTM)
        ld a,h
        or a
        ret nz
        ld a,l
        cp 40
        ret nc
ci3:    ld hl,FT
        dec (hl)
        jr nz,ci1
        ld hl,(FSEQ)          ; si passa al disegno dopo: solo le celle cambiate
        inc hl
        ld a,(hl)
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld (FSEQ),hl
        ld hl,FBAN
        add a,(hl)
        add a,2
        ld (B78),a
        ld (7800h),a
        ex de,hl
ci5:    ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld a,d
        inc a
        jr z,ci7
        ld b,(hl)
        inc hl
        call dove
        ld c,98h
ci6:    outi
        jr nz,ci6
        jr ci5
ci7:    call banc0
        ld hl,(FSEQ)
        ld a,(hl)
        or a
        jr nz,ci8
        inc hl
        inc hl
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld (FSEQ),hl
        ld a,(hl)
ci8:    ld (FT),a
        jp ci1
banc0:  ld a,(FBAN)
        add a,2
        ld (B78),a
        ld (7800h),a
        ret
; fumo, cuori, fuochi e coriandoli
parti:  ld a,BMIS
        ld (7000h),a
        ld a,(FNUM)
        ld b,a
        ld hl,PART
        ld de,33
        inc b
pa1:    dec b
        jr z,pa2
        add hl,de
        jr pa1
pa2:    ld a,(hl)
        cp 255
        ret z
        ld c,a
        inc hl
        ld de,1B00h
        call dove
        ld b,8
pa3:    push bc
        ld e,(hl)             ; x
        inc hl
        ld b,(hl)             ; y
        inc hl
        ld a,(FTM)
        add a,(hl)
        inc hl
        and 127
        ld d,a                ; eta'
        ld a,c
        cp 2
        jr z,pa5
        jr nc,pa4
        ld a,d                ; sale
        srl a
        neg
        jr pa6
pa4:    ld a,d                ; scende
        srl a
        jr pa6
pa5:    ld a,d                ; scoppia e sparisce
        cp 48
        ld a,0
        jr c,pa6
        ld b,0C1h
pa6:    add a,b
        out (98h),a
        ld a,c
        dec a
        ld a,e
        jr nz,pa7
        bit 4,d               ; i cuori ondeggiano
        jr z,pa7
        add a,3
pa7:    out (98h),a
        ld a,c
        cp 2
        ld a,d
        jr nz,pa8
        add a,a
        cp 96
        jr c,pa8
        ld a,96
pa8:    rrca
        rrca
        rrca
        and 0Ch
        ld d,a
        ld a,c
        add a,a
        add a,a
        add a,a
        add a,a
        add a,d
        out (98h),a
        ld a,(hl)
        inc hl
        nop
        out (98h),a
        pop bc
        djnz pa3
        ld a,0D0h
        out (98h),a
        ret
; ---- scritte: un segno 8x16. A = segno, D = riga, E = colonna; INK = colore
segno:  push hl
        push de
        push bc
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld bc,GLI
        add hl,bc
        ld a,e
        add a,a
        add a,a
        add a,a
        ld e,a
        ld a,BMIS
        ld (7000h),a
        call otto
        inc d
        call otto
        ld a,d
        add a,1Fh
        ld d,a
        call colo8
        inc d
        call colo8
        pop bc
        pop de
        pop hl
        ret
otto:   call dove
        ld b,8
ot1:    ld a,(hl)
        inc hl
        out (98h),a
        djnz ot1
        ret
colo8:  call dove
        ld a,(INK)
        ld b,8
co81:   out (98h),a
        nop
        nop
        djnz co81
        ret
frase:  ld a,(hl)             ; B segni da HL
        inc hl
        call segno
        inc e
        djnz frase
        ret
cifre:  ld b,7                ; 7 cifre da HL, senza gli zeri davanti
        ld c,0
ce1:    ld a,(hl)
        inc hl
        or a
        jr nz,ce2
        cp c
        jr nz,ce2
        ld a,b
        dec a
        jr z,ce2b
        xor a
        jr ce3
ce2b:   xor a
ce2:    inc a
        ld c,1
ce3:    call segno
        inc e
        djnz ce1
        ret
rigap:  ld a,BMIS
        ld (7000h),a
        ld a,0B1h
        ld (INK),a
        ld hl,RIGP
        ld de,1600h
        ld b,32
        call frase
        ld a,0F1h
        ld (INK),a
        ld hl,PUN
        ld de,160Fh
        jr cifre
; ---- classifica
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
        push de
        call prof
        pop de
        ld a,b
        ld (de),a
mostrcl: call spegni
        ld a,BCLA
        call quadr
        ld b,0
mc1:    push bc
        call rigacl
        pop bc
        inc b
        ld a,b
        cp 7
        jr nz,mc1
        call accendi
        xor a
        ld (MUTO),a
        ei
        ld a,(POSTO)
        inc a
        jr nz,nome
        ld a,(TICK)           ; due secondi in cui i tasti non contano: chi stava ancora correndo non la salta
        ld (FTK),a
        ld b,120
mc9:    push bc
        call battito
        pop bc
        djnz mc9
        ld hl,480
        jp attesa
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
rigacl: ; B = riga 0-6
        ld a,(POSTO)
        cp b
        ld a,0F1h
        jr nz,rc_1
        ld a,0B1h
rc_1:   ld (INK),a
        ld a,b
        add a,a
        add a,4
        ld d,a
        ld e,4
        ld a,b
        add a,2
        call segno
        ld a,b
        push de
        call nost1
        pop de
        ld e,7
        ld b,8
        call frase
        ld e,18
        call cifre
        ld e,28
        ld a,(hl)
        inc a
        jp segno
; ---- si scrive il nome: frecce o leva, oppure i tasti delle lettere; spazio o invio = fatto
nome:   call nostro
        ld (hl),11
        xor a
        ld (CURN),a
        ld (FREL),a
        ld (TPRE),a
        ld (RIPE),a
        ld a,(TICK)
        ld (FTK),a
        ld hl,3600            ; un minuto al massimo
        ld (FDUR),hl
q_no1:    ld a,(POSTO)          ; riga e segno sotto il cursore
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
        ld a,(FTK)
        and 15
        jr nz,no3
        ld a,(FTK)            ; lampeggia
        and 16
        ld a,0B1h
        jr z,no2b
        ld a,18h
no2b:   ld (INK),a
        call nostro
        ld a,(CURN)
        ld e,a
        ld d,0
        add hl,de
        add a,7
        ld e,a
        ld a,(POSTO)
        add a,a
        add a,4
        ld d,a
        ld a,(hl)
        call segno
no3:    call tasto            ; lettere
        ld hl,TPRE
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
no4:    call leggi            ; frecce, con ripetizione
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
        jr c,no2
        ld (hl),11
no6:    call quila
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
        jp z,q_no1
        dec (hl)
        jp q_no1
noav:   ld hl,CURN            ; avanti
        ld a,(hl)
        cp 7
        jp z,q_no1
        inc (hl)
        jp q_no1
no7:    inc a
        cp 39
        jr c,no8b
        xor a
        jr no8b
no8:    dec a
        jp p,no8b
        ld a,38
no8b:   ld (hl),a
        jp q_no1
no9:    ld a,(POSTO)          ; fatto: si guarda un momento
        ld b,a
        call rigacl
        call lascia
        ld hl,240
        jp attesa
quila:  push bc
        call nostro
        ld a,(CURN)
        ld e,a
        ld d,0
        add hl,de
        pop bc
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
        sub 12                ; riga 2 bit 6 = A = 11 -> 28-17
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
