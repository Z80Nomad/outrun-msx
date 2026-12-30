TPASSO  equ 41                ; un'unita' ogni 1,37 secondi (misurato nell'originale)
tempo:  ld (hl),TPASSO
        ld a,(ARR)
        or a
        ret nz
        ld hl,TIMU
        ld a,(hl)
        or a
        jr z,te2
        dec (hl)
        ret
te2:    inc hl
        or (hl)
        ret z                 ; finito
        dec (hl)
        dec hl
        ld (hl),9
        ret
