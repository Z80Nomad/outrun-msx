; schermata di scelta del tempo: dopo il titolo (il logo resta), tre voci. Banco 47, si copia in RAM perche' 942Bh cambia il banco
SCE     equ 0F814h            ; ultima scelta: 0 normale, 1 difficile, 2 facile
DIF     equ 0E7BFh            ; secondi in piu' o in meno per tappa
        org 0C950h            ; la copia in RAM la fa monta.py
IN0:    ld a,(DIF)            ; H o E tenuti premuti: gia' sulla voce
        or a
        jr z,s1
        ld b,1
        jp m,s0
        inc b
s0:     ld a,b
        ld (SCE),a
s1:     ld a,98              ; pulisce sotto il logo
        ld b,56
s2:     push bc
        push af
        ld c,0
        call punta
        ld b,128
        xor a
s3:     out (98h),a
        nop
        djnz s3
        ei
        pop af
        inc a
        pop bc
        djnz s2
        ld hl,T0
        ld de,0088h           ; giallo su nero
        call riga
        ld a,(SCE)            ; 0 1 2 -> riga 1 2 0
        inc a
        cp 3
        jr c,s4
        xor a
s4:     ld c,a
lascia: call tutte
l1:     call leggi
        and 10h
        jr nz,l1
giro:   call leggi
        ld b,a
        and 10h
        jr nz,fatto
        ld a,b
        and 15                ; 8 su, 4 giu', 2 sinistra, 1 destra
        jr z,giro
        and 10
        ld a,c
        jr z,giu
        dec a
        jp m,l2
        jr nuova
giu:    inc a
        cp 3
        jr z,l2
nuova:  ld c,a
        call tutte
l2:     call leggi
        and 15
        jr nz,l2
        jr giro
fatto:  ld a,c
        dec a
        jp p,f1
        ld a,2
f1:     ld (SCE),a
        ld hl,VAL
        ld e,a
        ld d,0
        add hl,de
        ld a,(hl)
        ld (DIF),a
        ld b,3                ; lampeggia la voce scelta
f2:     push bc
        push bc
        ld c,9
        call tutte
        ld a,4
        call 6DFCh
        pop bc
        ld a,(SCE)
        inc a
        cp 3
        jr c,f3
        xor a
f3:     ld c,a
        call tutte
        ld a,4
        call 6DFCh
        pop bc
        djnz f2
        jp 59F9h
VAL:    db 0,-10,4
leggi:  push bc
        ld a,1
        call 6DFCh
        call 942Bh
        pop bc
        ld a,(0C022h)
        ret
; le tre voci, c = quella scelta
tutte:  push bc
        ld hl,T1
        ld b,0
t1:     push bc
        ld a,(VEC)            ; solo le voci che cambiano, cosi' le altre non tremolano
        cp 255
        jr z,t4
        cp b
        jr z,t4
        ld a,b
        cp c
        jr z,t4
        ld de,3+18
        add hl,de
        jr t5
t4:     ld de,00FFh           ; bianco su nero
        ld a,b
        cp c
        jr nz,t2
        ld de,55FFh           ; bianco su rosso
t2:     ld a,(hl)             ; barra: una riga sopra e due sotto
        push hl
        push de
        call barra
        pop de
        pop hl
        call riga
t5:     pop bc
        inc b
        ld a,b
        cp 3
        jr nz,t1
        pop bc
        ld a,c
        ld (VEC),a
        ret
VEC:    db 255
; a = riga del testo, d = colore
barra:  sub 2
        ld b,11
b1:     push bc
        push af
        ld c,BX
        call punta
        ld b,BL
b2:     ld a,d
        out (98h),a
        djnz b2
        ei
        pop af
        inc a
        pop bc
        djnz b1
        ret
; hl: riga, colonna (byte), caratteri, 0FFh. d fondo, e lettera
riga:   ld b,(hl)
        inc hl
        ld c,(hl)
        inc hl
r1:     ld a,(hl)
        inc hl
        cp 0FFh
        ret z
        push hl
        push bc
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        push de
        ld de,FONT
        add hl,de
        pop de
        ld a,8
r2:     push af
        ld a,b
        call punta
        push bc
        ld c,(hl)
        inc hl
        ld b,4
r3:     xor a
        rl c
        jr nc,r4
        ld a,0F0h
r4:     rl c
        jr nc,r5
        or 0Fh
r5:     push hl
        ld h,a
        and e
        ld l,a
        ld a,h
        cpl
        and d
        or l
        pop hl
        out (98h),a
        djnz r3
        ei
        pop bc
        inc b
        pop af
        dec a
        jr nz,r2
        pop bc
        pop hl
        inc c
        inc c
        inc c
        inc c
        jr r1
; a = riga, c = colonna: punta la VRAM (resta DI)
punta:   push hl
        ld h,a
        ld l,0
        srl h
        rr l
        ld a,l
        or c
        ld l,a
        di
        ld a,h
        rlca
        rlca
        and 3
        out (99h),a
        ld a,8Eh
        out (99h),a
        ld a,l
        out (99h),a
        ld a,h
        and 3Fh
        or 40h
        out (99h),a
        pop hl
        ret
        include "scelta.inc"
FINE:
