        org 76CBh
; cielo e orizzonte: 8 righe da 32, in due pezzi (prima: un carattere alla volta con tutti i controlli)
        push ix
        push hl
        ld a,c
        and 0E0h
        or b
        rlca
        rlca
        rlca
        ld ixl,a
        ld c,0
        ld a,(0C0BFh)
        or a
        jr nz,ci9
        ld a,(0C018h)
        ld d,a
        ld a,(0C077h)
        dec a
        jr z,ci1
        dec a
        jr z,ci2
        dec a
        jr z,ci3
        dec a
        jr nz,ci9
        ld a,d
        cp 20h
        jr z,ci9
ci2:    inc c
        jr ci9
ci1:    ld a,d
        sub 20h
        ld d,a
ci3:    ld c,2
        ld a,d
        or a
        jr z,ci2
ci9:    ld ixh,c
        pop hl
        ld de,0E369h
ci10:   ld a,ixh
        rrca
        ld a,(0C01Ah)
        call seg
        ld bc,0E0h
        ld a,(0C019h)
        cp 3
        jr nz,ci11
        ld bc,-320h
ci11:   add hl,bc
        push bc
        ld a,ixh
        rrca
        rrca
        ld a,(0C01Bh)
        call seg
        pop bc
        or a
        sbc hl,bc
        dec ixl
        jr nz,ci10
        pop ix
        ret
seg:    ld b,0
        ld c,a
        jr c,seg1
        or a
        ret z
        ldir
        ret
seg1:   or a
        ret z
        add hl,bc
        push hl
        ld h,d
        ld l,e
        ld (hl),2Fh
        inc de
        dec c
        jr z,seg2
        ldir
seg2:   pop hl
        ret
; un giro ogni tre quadri del video, mai piu' svelto
passo:  ld hl,0EA09h
pa1:    ld a,(0FC9Eh)
        sub (hl)
        cp 3
        jr c,pa1
        add a,(hl)
        ld (hl),a
        jp 4110h
; NZ = la Ferrari va mandata tutta: ha cambiato posa, o non e' ancora in lista (allora si riscompatta)
fric:   ld a,(0EA07h)
        or a
        ret nz
        push hl
        push de
        ld hl,(0C82Bh)
        ld de,0C5B7h
        sbc hl,de
        pop de
        pop hl
        jr nc,fr9
        ld (0EA06h),a
        inc a
        ret
fr9:    xor a
        ret
CFINE:
