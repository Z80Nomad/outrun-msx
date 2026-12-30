        include "mus_equ.asm"
; ---- musica: PSG (musica_psg) o SCC (suonascc.asm). Banco BMUS, finestra 6000h
        org 6000h
        jp suona_
        jp brano_
        jp cersc_
        jp zitto_
        jp velo_
SV      equ 0EC00h
BKS     equ SV+14
SBU     equ SV+15
MODU     equ SV+112            ; 0 PSG, 2 SCC
TPK     equ SV+113
SMU     equ SV+114            ; 1 = zittito: riaccendere le voci
KBA     equ 7800h
suona_: call tastop
        ld a,(MODU)
        cp 2
        jr z,suos
        call suopsg
        call stridio
        call cinq
        jr nz,sn2
        call suopsg
sn2:    ld a,(B78)
        ld (7800h),a
        ret
suopsg: call su_l             ; un quadro di musica (7 byte)
        dec hl
        push hl
        call psg
        pop hl
        ld de,7
        add hl,de
        jp su_f0
; Z = MSX1 a 50 Hz: ogni 5 quadri se ne suona uno in piu'
cinq:   ld a,(2Dh)
        or a
        ret nz
        ld a,(2Bh)
        cpl
        and 80h
        ret nz
        ld hl,C50
        inc (hl)
        ld a,(hl)
        cp 5
        jr c,cinq1
        xor a
        ld (hl),a
        ret
cinq1:  or a                  ; mai zero qui
        ret
; con l'SCC: la voce C del PSG e' dei tamburi e di gomme e botte
suos:   ld a,(SMU)
        or a
        jr z,so1
        xor a
        ld (SMU),a
        ld e,1Fh
        call scvoc
so1:    xor a
        ld (NSC),a
        call suscc
        ld a,(NSC)            ; tante scritture = ritorno verticale accorciato: niente scritture veloci in questo quadro
        cp 9
        jr c,so1b
        xor a
        ld (LESTO),a
so1b:
        call stridio
        ld a,(SGO)
        ld c,a
        ld a,(URT)
        or c
        jr nz,so2
        ld a,(SBU)            ; finite gomme e botte: zitta la voce
        or a
        jr z,so3
        ld a,10
        out (0A0h),a
        xor a
        out (0A1h),a
so2:    ld (SBU),a
so3:    call cinq
        jr nz,sn2
        call suscc
        jr sn2
brano_: ld (MCN),a
        ld c,a
        add a,a
        add a,c
        ld c,a
        ld b,0
        ld hl,BRANIP
        ld a,(MODU)
        cp 2
        jr nz,br1
        ld hl,BRANIS
br1:    add hl,bc
        ld de,SPB
        ld bc,3
        ldir
        xor a
        ld (SCB_),a
        ld (SMU),a            ; il primo quadro rimette tutto
        ld (C50),a
        ret
psg:    ld c,0A1h
        xor a
        out (0A0h),a
        outi
        inc a
        out (0A0h),a
        ld a,(hl)
        out (0A1h),a          ; conta solo la meta' bassa
        ld d,8
        call psgv
        ld a,2
        out (0A0h),a
        outi
        inc a
        out (0A0h),a
        ld a,(hl)
        out (0A1h),a
        inc d
        call psgv
        ld a,(SGO)
        ld e,a
        ld a,(URT)
        or e
        ret nz
        ld a,4
        out (0A0h),a
        outi
        inc a
        out (0A0h),a
        ld a,(hl)
        out (0A1h),a
        inc d
        call psgv
        dec hl                ; l'arpeggio un po' piu' piano: da solo sembrava uno stridio
        ld a,(hl)
        inc hl
        bit 6,(hl)
        jr z,pg0
        rrca
        rrca
        rrca
        rrca
        and 15
        sub 2
        jr nc,pg0b
        xor a
pg0b:   out (0A1h),a
pg0:    ld a,6
        out (0A0h),a
        ld a,(hl)
        and 1Fh
        out (0A1h),a
        ld a,7
        out (0A0h),a
        ld a,98h
        bit 7,(hl)
        jr z,pg1
        or 4
pg1:    bit 6,(hl)
        jr z,pg2
        or 20h
pg2:    out (0A1h),a
        ret
psgv:   ld a,d
        out (0A0h),a
        ld a,(hl)
        rrca
        rrca
        rrca
        rrca
        and 15
        out (0A1h),a
        inc hl
        ret
stridio:
        ld a,(SGO)
        or a
        ret z
        ld hl,STRI
        ld a,(STP)
        inc a
        cp 3
        jr c,sr1
        xor a
sr1:    ld (STP),a
        add a,a
        ld e,a
        ld d,0
        add hl,de
        ld a,4                ; fischio acuto con fruscio: diverso dalle note della musica
        out (0A0h),a
        ld a,(hl)
        out (0A1h),a
        inc hl
        ld a,5
        out (0A0h),a
        xor a
        out (0A1h),a
        ld a,6
        out (0A0h),a
        ld a,3
        out (0A1h),a
        ld a,10
        out (0A0h),a
        ld a,(hl)
        out (0A1h),a
        ret
STRI:   db 84,10, 93,9, 79,10
; tasto P: SCC o PSG
tastop: ld a,(SCT)
        or a
        ret z
        in a,(0AAh)
        ld c,a
        and 0F0h
        or 4
        out (0AAh),a
        nop
        in a,(0A9h)
        ld b,a
        ld a,c
        out (0AAh),a
        ld a,b
        cpl
        and 20h
        ld hl,TPK
        cp (hl)
        ld (hl),a
        ret z
        or a
        ret z
        call zitto_
        ld a,(MODU)
        xor 2
        ld (MODU),a
        ld a,(MCN)
        jp brano_
zitto_: ld hl,ZI_
        ld b,3
zi1:    ld a,(hl)
        out (0A0h),a
        xor a
        out (0A1h),a
        inc hl
        djnz zi1
        ld a,1
        ld (SMU),a
        jp sczit
ZI_:    db 8,9,10
cersc_: call cercas
        xor a
        ld (VPN),a
        ld (VPC),a
        ld (VPK),a
        ld (VX),a
        ld (VX+1),a
        ld (TPK),a
        ld (SMU),a
        ld a,(SCT)
        or a
        jr z,cs1
        ld a,2
cs1:    ld (MODU),a
        ld hl,ZI_             ; voci del PSG a zero
        ld b,3
cs2:    ld a,(hl)
        out (0A0h),a
        xor a
        out (0A1h),a
        inc hl
        djnz cs2
        ret
; ---- MSX1 a 50 Hz: il gioco puo' andare forte come a 60 (di partenza) o restare piu' lento. Tasto V nella scelta della musica
VPN     equ SV+115            ; 0 = piena, 1 = normale
VPC     equ SV+116            ; conta i passi
VPK     equ SV+117            ; tasto V al giro prima
VX      equ SV+118            ; velocita' in piu' (2)
velo_:  ld a,(2Dh)            ; solo MSX1...
        or a
        ret nz
        ld a,(2Bh)            ; ...a 50 Hz
        cpl
        and 80h
        ret nz
        dec b
        jr z,vepas
        dec b
        jr z,vescr
        in a,(0AAh)           ; riga 5, bit 3 = V
        and 0F0h
        or 5
        out (0AAh),a
        nop
        in a,(0A9h)
        cpl
        and 8
        ld hl,VPK
        cp (hl)
        ld (hl),a
        ret z
        or a
        ret z
        ld a,(VPN)
        xor 1
        ld (VPN),a
vescr:  ld a,(VPN)            ; riga 23 dello schermo: disegno e colori
        or a
        ld hl,VETX
        jr z,vs1
        ld hl,VETX+256
vs1:    ld de,17h*256+4000h
        call vdov
        ld b,0
vs2:    ld a,(hl)
        out (98h),a
        inc hl
        djnz vs2
        ld de,37h*256+4000h
        call vdov
vs3:    ld a,0B1h
        out (98h),a
        djnz vs3
        ret
vdov:   ld a,e
        out (99h),a
        ld a,d
        out (99h),a
        ret
vepas:  ld hl,0
        ld a,(VPN)
        or a
        jr nz,vp9
        ld hl,(VEL)           ; un quinto: 1/8 + 1/16 + 1/64
        ld b,3
vp1:    srl h
        rr l
        djnz vp1
        ld d,h
        ld e,l
        srl d
        rr e
        add hl,de
        srl d
        rr e
        srl d
        rr e
        add hl,de
        ld (VX),hl
        ld hl,VPC
        inc (hl)
        ld a,(hl)
        cp 6                  ; 5 passi normali e uno in piu'
        jr z,vp3
        cp 5
        ret                   ; Z al quinto
vp3:    ld (hl),0
        or a                  ; mai zero qui
        ret
vp9:    ld (VX),hl
        or a
        ret
VETX:   incbin "./msx1/g15/velo.bin"
        include "scc_tab.asm"
        include "../../scc/suonascc.asm"
FINM:
