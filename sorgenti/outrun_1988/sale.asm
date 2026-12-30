        org 783Bh
        call 7760h
        jr z,sa1
        dec a
        ld (0EA07h),a
sa1:    pop af
        jp 787Ch
h2:     ld hl,0B623h
        call tr
        jp 7A20h
h3:     push af
        ld a,h
        cp 0BBh               ; non la pagina 3
        jr nc,h4
        and 3Fh
        cp 3Ah
        jp z,9FEAh
h4:     pop af
        jp 9731h
tr:     push af
        ld a,(0C0B3h)
        push af
        ld a,20h
        call 73E2h
        call sal
        pop af
        call 73E2h
        pop af
        ret
sal     equ 9016h
SFINE:
