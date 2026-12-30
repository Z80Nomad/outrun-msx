BCUR equ 19
BBIV equ 245
; turbo R: prepara la RAM veloce e sveglia l'R800. Gira a C000h, col BIOS ancora in pagina 0 e lo Z80 acceso
TRB     equ 0EA80h
        org 0C000h
        di
        ld hl,tr0
        ld de,TRB
        ld bc,trf-tr0
        ldir
        in a,(0A8h)
        ld (R8B),a
        ld c,a
        rlca
        rlca
        and 3
        ld b,a                ; slot della RAM di pagina 3
        rlca
        rlca
        ld d,a
        rlca
        rlca
        ld e,a                ; per la pagina 2
        or d
        ld d,a
        ld a,c
        and 0C3h
        or d
        ld (R8A),a
        ld a,c
        and 0CFh
        or e
        push af               ; solo la pagina 2 in RAM: per le copie
        ld a,b
        add a,0C1h
        ld l,a
        ld h,0FCh
        bit 7,(hl)
        jr z,nsub
        ld a,(0FFFFh)
        cpl
        ld c,a
        rlca
        rlca
        and 3
        rlca
        rlca
        ld d,a
        rlca
        rlca
        or d
        ld d,a
        ld a,c
        and 0C3h
        or d
        ld (0FFFFh),a
nsub:   pop af
        out (0A8h),a
        ld ix,COPIE
        ld b,10
cp1:    push bc
        ld a,(ix+0)
        ld (6800h),a
        ld a,(ix+1)
        out (0FEh),a
        ld d,(ix+2)
        ld e,0
        ld hl,6000h
        ld bc,2000h
        ldir
        ld bc,3
        add ix,bc
        pop bc
        djnz cp1
        ld a,1
        ld (6800h),a
        out (0FEh),a
        ld a,(R8B)
        out (0A8h),a
        ld a,4                ; il programma in RAM per l'R800
        out (0FDh),a
        ; ---- da questa CALL escono tutti e due: prima l'R800, poi lo Z80 quando l'R800 gli lascia il posto
        xor a
        ld (R8M),a
        ld a,81h
        call 180h
        di
        ld a,(R8M)
        or a
        jr nz,zeta
        inc a
        ld (R8M),a
        ld sp,0EB00h
        jp TRB+(ra-tr0)
zeta:   xor a
        ld (R8M),a
        ret
COPIE:  db 28,8,80h, 0,4,80h, 1,4,0A0h, BCUR,5,80h, BCUR+1,5,0A0h, 3,6,80h, 2,6,0A0h, BBIV,7,80h, BBIV+1,7,0A0h, 242,12,80h
; ---- in pagina 3. r8: lo Z80 fa eseguire HL all'R800, e intanto aspetta
tr0:    ld (R8V),hl
        ld a,1
        ld (R8M),a
        ld a,(R8A)
        out (0A8h),a
        ld a,6
        out (0E4h),a
        in a,(0E5h)
        and 0DFh
        out (0E5h),a
        nop
        nop
        ld a,(R8B)
        out (0A8h),a
        xor a
        ld (R8M),a
        ret
ra:     ld a,6
        out (0E4h),a
        in a,(0E5h)
        or 20h
        out (0E5h),a
        nop
        nop
        ld hl,TRB+(ra-tr0)
        push hl
        ld hl,(R8V)
        jp (hl)
v0:     ds 5
trf:
R8V     equ TRB+(v0-tr0)
R8M     equ R8V+2             ; 1 = sta girando l'R800
R8A     equ R8V+3
R8B     equ R8V+4
