        include "tr.inc"
        org 5314h
h1:     ld hl,0B620h
        call TRA
        ld a,(0C0C1h)
        ret
