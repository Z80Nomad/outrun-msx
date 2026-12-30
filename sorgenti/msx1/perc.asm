; ---- percorso a fine gara (nel banco BINI, a 8000h; i disegni si leggono da A000h)
perc:   ld a,(TAP)
        call prof
        ld a,b
        ld (PERN),a
        ld c,0                ; colonna
pe1:    push bc
        ld a,c
        or a
        jr z,pe3
        ; strada dalla casella prima: riga di prima, +2 se si e' andati a destra
        dec a
        push af
        call ppos            ; A = colonna -> D = riga, E = colonna in caratteri, B = posto nella colonna
        ld l,b
        pop af
        inc a
        push de
        push hl
        call ppos
        pop hl
        pop de
        ld a,b
        sub l
        add a,a
        add a,d
        ld d,a
        ld a,e
        add a,4
        ld e,a
        ld bc,103h
        call ppez
        ld b,12
        call ppau
pe3:    pop bc
        push bc
        ld a,c
        call ppos
        ld bc,304h
        call ppez
        ld b,22
        call ppau
        pop bc
        inc c
        ld a,(PERN)
        cp c
        jr nz,pe1
        ret
ppau:  push bc
        call battito
        pop bc
        djnz ppau
        ret
ppos:  ld c,a
        ld hl,PER
        add a,l
        ld l,a
        ld b,(hl)             ; tappa
        ld hl,PBAS
        ld a,c
        add a,l
        ld l,a
        ld a,b
        sub (hl)
        ld b,a                ; posto nella colonna
        add a,a
        add a,a
        add a,12
        sub c
        sub c
        ld d,a
        ld a,c
        add a,a
        ld e,a
        add a,a
        add a,e
        add a,c
        ld e,a
        ret
PBAS:   db 1,2,4,7,11
; D,E = riga e colonna, B righe, C colonne: copia dalla schermata accesa
ppez:  push bc
        push de
        ld b,c
pq1:    push bc
        push de
        ld a,e
        add a,a
        add a,a
        add a,a
        ld e,a                ; DE = indirizzo in VRAM (riga*256 + colonna*8)
        ld a,BPER+2
        call otte
        set 5,d
        ld a,BPER+3
        call otte
        pop de
        inc e
        pop bc
        djnz pq1
        pop de
        inc d
        pop bc
        djnz ppez
        ret
otte:   ld (B78),a
        ld (7800h),a
        ld a,d
        and 1Fh
        or 0A0h
        ld h,a
        ld l,e
        jp otto
