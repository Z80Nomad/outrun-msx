        include "vars.asm"
SPR     equ 00E71BH
        org 0A000h
        jp a0
        jp a1
        jp a2
        jp b0
        jp b1
        jp b2
a0:
K       defl 0
        rept 32
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        ld (RT0+K),a
K       defl K+1
        endm
v0:     ld sp,(SPR)
        rept 51
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        ld (RT0+K),a
K       defl K+1
        endm
        ld sp,(TMP)
        ret
b0:
K       defl 0
        rept 32
        pop bc
        add hl,bc
        add hl,de
        ld b,TB/256
        ld c,h
        ld a,(bc)
        ld (RT0+K),a
K       defl K+1
        endm
        ld bc,0C000h
        add hl,bc
        jp v0
a1:
K       defl 0
        rept 32
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        ld (RT1+K),a
K       defl K+1
        endm
v1:     ld sp,(SPR)
        rept 51
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        ld (RT1+K),a
K       defl K+1
        endm
        ld sp,(TMP)
        ret
b1:
K       defl 0
        rept 32
        pop bc
        add hl,bc
        add hl,de
        ld b,TB/256
        ld c,h
        ld a,(bc)
        ld (RT1+K),a
K       defl K+1
        endm
        ld bc,0C000h
        add hl,bc
        jp v1
a2:
K       defl 0
        rept 32
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        ld (RT2+K),a
K       defl K+1
        endm
v2:     ld sp,(SPR)
        rept 51
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        ld (RT2+K),a
K       defl K+1
        endm
        ld sp,(TMP)
        ret
b2:
K       defl 0
        rept 32
        pop bc
        add hl,bc
        add hl,de
        ld b,TB/256
        ld c,h
        ld a,(bc)
        ld (RT2+K),a
K       defl K+1
        endm
        ld bc,0C000h
        add hl,bc
        jp v2
