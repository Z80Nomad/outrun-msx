        include "k5.inc"
; OR88: musica senza FM. Il motore del 1988 continua a leggere lo spartito FM e tiene in EB00h una copia dei registri
; dell'OPLL; a ogni giro la si traduce in SCC (5 voci, piu' la sesta e la batteria sul PSG A) o in PSG (A solista, C basso).
; Banco 47, a 6260h nella finestra 6000h. Chiamato da 556Eh (scrittura del PSG nell'interruzione) al posto della copia semplice.
        org 6260h
OPL     equ 0EB00h
PSGG    equ 0C17Fh           ; 11 registri del PSG preparati dal gioco
JSTOP   equ 0ECCCh           ; terza voce del motore musicale: 4DF4h = niente FM
VAR     equ 0ED00h
tipo    equ VAR+0            ; 0 da vedere, 1 PSG, 2 SCC in un altro slot, 3 SCC della MegaFlashROM che ci ospita
slo     equ VAR+1            ; slot dell'SCC
nos     equ VAR+2            ; il nostro
giro    equ VAR+3
batp    equ VAR+4            ; batteria: registro 0Eh del giro prima
batv    equ VAR+5            ; volume 8.8
batd    equ VAR+7            ; quanto cala
batn    equ VAR+9            ; periodo del rumore; bit 7 = tono che scende
batt    equ VAR+10           ; periodo del tono
batq    equ VAR+12           ; importanza
buf     equ VAR+16           ; copia dei registri del PSG (11)
voci    equ VAR+32           ; 6 voci da 16
viba    equ VAR+13
pari    equ VAR+14
tipv    equ VAR+28           ; l'SCC trovato
tasp    equ VAR+29           ; tasto P al giro prima
muto    equ VAR+30
even    equ VAR+27           ; lo mette a 1 il motore (monta88.py)
ond     equ VAR+15           ; c'e' un timbro nuovo
prov    equ VAR+130
; musica PSG gia' pronta (or/psg2): flusso a quadri nei banchi da 64 in su
stin    equ VAR+152          ; 1 = una canzone parte adesso (stub a 5200h)
satt    equ VAR+153          ; 1 = si sta leggendo
spb     equ VAR+154          ; banco e posto
spp     equ VAR+155
srip    equ VAR+157          ; quadri che restano del pezzo ripetuto, e dove si torna
srb     equ VAR+158
srp     equ VAR+159
srec    equ VAR+161          ; il quadro: 7 byte

        ld hl,(JSTOP)
        ld de,4DF4h
        or a
        sbc hl,de
        ld hl,PSGG
        jp nz,scrivi         ; c'e' l'FM, o la musica non e' ancora partita: tutto come sempre
        ld a,(tipo)
        or a
        call z,cerca
        call tastop
        ld hl,PSGG
        ld de,buf
        ld bc,11
        ldir
        call avan
        ld a,(tipo)
        dec a
        jr nz,norm
        ld a,(satt)
        or a
        jp nz,strm
norm:   ld hl,giro
        inc (hl)
        ld a,(hl)
        cp 9
        jr c,gi1
        ld (hl),0
gi1:    ld a,(pari)
        cpl
        ld (pari),a
        ld e,(hl)
        ld d,0
        ld hl,VIB
        add hl,de
        ld a,(hl)
        ld (viba),a
        ld hl,even           ; il motore ha letto qualcosa dallo spartito?
        ld a,(hl)
        ld (hl),0
        or a
        jr nz,gi3
        ld ix,voci           ; no: solo inviluppi e vibrato, tre voci per giro
        ld a,(pari)
        or a
        jr z,gi4
        ld ix,voci+16
gi4:    ld b,3
gi5:    push bc
        call vgiro
        ld bc,32
        add ix,bc
        pop bc
        djnz gi5
        jr gi6
gi3:    ld ix,voci
        ld hl,OPL+10h
        ld b,6
gi2:    push bc
        push hl
        call voce
        pop hl
        inc l
        ld de,16
        add ix,de
        pop bc
        djnz gi2
gi6:    call batte
        ld a,(tipo)
        dec a
        jp z,solo
        call scc
        ; sesta voce sul PSG A, batteria sul C (quando il gioco non li usa)
        ld ix,voci+80
        call psga
        ld hl,buf+8          ; un po' sotto le voci dell'SCC
        ld a,(hl)
        sub 3
        jr nc,sv1
        xor a
sv1:    ld (hl),a
        call psgr
fuori:  ld a,(buf+7)          ; canali muti: volume a zero, se no ogni colpo di batteria fa uno scatto ("tac")
        ld c,a
        and 24h
        cp 24h
        jr nz,fu1
        xor a
        ld (buf+10),a
fu1:    ld a,c
        and 12h
        cp 12h
        jr nz,fu2
        xor a
        ld (buf+9),a
fu2:    ld a,c
        and 9
        cp 9
        jr nz,fu3
        xor a
        ld (buf+8),a
fu3:    ld hl,buf
scrivi: ld d,0
        ld b,11
sc1:    ld a,d
        out (0A0h),a
        ld a,(hl)
        out (0A1h),a
        inc d
        inc hl
        djnz sc1
        ret
; avanti di un quadro
avan:   ld a,(stin)
        or a
        jr z,av1
        xor a
        ld (stin),a
        ld (srip),a
        ld a,(0ECCEh)        ; numero della canzone: solo le tre della corsa
        cp 3
        jr nc,avno
        ld c,a
        add a,a
        add a,c
        ld c,a
        ld b,0
        ld hl,BRANI
        add hl,bc
        ld de,spb
        ld bc,3
        ldir
        ld a,1
        ld (satt),a
        call avq             ; il motore e' avanti di un quadro
av1:    ld a,(satt)
        or a
        ret z
        ld a,(0F750h)        ; il motore suona ancora?
        cp 50h
        jr z,avq
avno:   xor a
        ld (satt),a
        ret
avq:    ld a,(spb)
        ld (7800h),a
        ld hl,(spp)
avq1:   ld a,(hl)
        cp 255
        jr nz,avq3
        inc hl               ; salto: banco, posto, quanti quadri (0 = si resta di la')
        ld d,(hl)
        inc hl
        ld c,(hl)
        inc hl
        ld b,(hl)
        inc hl
        ld a,(hl)
        inc hl
        or a
        jr z,avq2
        ld (srip),a
        ld (srp),hl
        ld a,(spb)
        ld (srb),a
avq2:   ld h,b
        ld l,c
        ld a,d
        ld (spb),a
        ld (7800h),a
        jr avq1
avq3:   ld de,srec
        ld bc,7
        ldir
        ld a,(srip)
        or a
        jr z,avq4
        dec a
        ld (srip),a
        jr nz,avq4
        ld a,(srb)
        ld (spb),a
        ld hl,(srp)
avq4:   ld (spp),hl
        ld a,(0C13Ch)        ; torna il banco del gioco
        inc a
        and 7Fh
        ld (7800h),a
        ret
; il quadro sui canali che il gioco non sta usando per gli effetti
strm:   ld a,(buf+7)
        ld c,a
        ld hl,srec
        and 9
        cp 9
        jr nz,st1
        ld de,buf
        call stt
        ld (buf+8),a
        res 0,c
st1:    ld hl,srec+2
        ld a,c
        and 12h
        cp 12h
        jr nz,st2
        ld de,buf+2
        call stt
        ld (buf+9),a
        res 1,c
st2:    ld hl,srec+4
        ld a,c
        and 24h
        cp 24h
        jr nz,st5
        ld de,buf+4
        call stt
        ld (buf+10),a
        ld a,(srec+6)
        bit 7,a
        jr nz,st3
        res 2,c
st3:    bit 6,a
        jr nz,st5
        ld b,a
        ld a,c               ; rumore usato su un altro canale: si lascia il suo
        and 18h
        cp 18h
        jr nz,st4
        ld a,b
        and 1Fh
        ld (buf+6),a
st4:    res 5,c
st5:    ld a,c
        ld (buf+7),a
        jp fuori
stt:    ld a,(hl)            ; periodo; A = volume
        ld (de),a
        inc hl
        inc de
        ld a,(hl)
        and 15
        ld (de),a
        ld a,(hl)
        rrca
        rrca
        rrca
        rrca
        and 15
        ret
; solo PSG: A = solista, B = accompagnamento (se il motore tace), C = basso con la batteria
solo:   ld ix,voci           ; la 1a; se tace la 5a, poi la 3a
        call suona
        ld iy,voci+64
        jr c,so1
        ld ix,voci+64
        call suona
        ld iy,voci+32
        jr c,so1
        ld ix,voci+32
        ld iy,voci+48
so1:    call psga
        push iy              ; accompagnamento: la prima che suona
        pop ix
        call suona
        jr c,so2
        ld ix,voci+48
        call suona
        jr c,so2
        ld ix,voci+80
so2:    ld a,(buf+7)
        ld c,a
        and 12h
        cp 12h
        jr nz,so3
        ld l,(ix+5)
        ld h,(ix+6)
        inc hl
        ld (buf+2),hl
        call volp
        or a
        jr z,so2a
        dec a                ; un gradino sotto la solista
so2a:   ld (buf+9),a
        ld a,c
        and 0FDh
        ld (buf+7),a
so3:    ld a,(buf+7)
        ld c,a
        and 24h
        cp 24h
        jp nz,fuori
        ld ix,voci+16
        call psgc
        call psgr
        jp fuori
; riporto = la voce si sente
suona:  ld a,(ix+7)
        cp 30
        ret
; voce IX sul canale A
psga:   ld a,(buf+7)
        ld c,a
        and 9
        cp 9
        ret nz
        ld l,(ix+5)
        ld h,(ix+6)
        inc hl
        ld (buf),hl
        call volp
        ld (buf+8),a
        ld a,c
        and 0FEh
        ld (buf+7),a
        ret
; voce IX sul canale C
psgc:   ld l,(ix+5)
        ld h,(ix+6)
        inc hl
        ld (buf+4),hl
        call volp
        ld (buf+10),a
        ld a,c
        and 0FBh
        ld (buf+7),a
        ret
volp:   ld l,(ix+7)
        ld h,0
        ld de,VPSG
        add hl,de
        ld a,(hl)
        ret
; batteria sul canale C: rumore (insieme al basso, se c'e') o tono che scende (al suo posto)
psgr:   ld a,(batv+1)
        or a
        ret z
        ld b,a
        ld hl,buf+7
        ld a,(hl)
        and 20h              ; rumore gia' acceso: e' un effetto del gioco
        ret z
        ld a,(tipo)
        dec a
        jr z,pr3             ; solo PSG: il canale e' gia' nostro
        ld a,(hl)
        and 4
        ret z
pr3:    ld a,(batn)
        bit 7,a
        jr nz,pr5
        ld c,a
        ld a,(hl)
        and 18h
        cp 18h               ; rumore usato su un altro canale: si lascia il suo
        jr nz,pr4
        ld a,c
        ld (buf+6),a
pr4:    res 5,(hl)
        jr pr6
pr5:    ld de,(batt)
        ld (buf+4),de
        res 2,(hl)
pr6:    ld a,(tipo)          ; con l'SCC la batteria sta un po' sotto
        dec a
        jr z,pr6a
        ld a,b
        sub 1
        jr nc,pr6b
        xor a
pr6b:   ld b,a
pr6a:   ld a,(buf+10)
        bit 2,(hl)           ; canale senza tono: vale solo il colpo
        jr nz,pr7
        cp b
        ret nc
pr7:    ld a,b
        ld (buf+10),a
        ret
; un giro di batteria: attacchi nuovi e volume che cala
batte:  ld hl,(batv)
        ld de,(batd)
        or a
        sbc hl,de
        jr nc,bt1
        ld hl,0
        ld a,l
        ld (batq),a
bt1:    ld (batv),hl
        ld hl,batp
        ld a,(OPL+0Eh)
        bit 5,a
        jr nz,bt2
        xor a
bt2:    ld c,(hl)
        ld (hl),a
        ld b,a
        ld a,c
        cpl
        and b                ; colpi nuovi
        and 1Fh
        ret z
        ld hl,colpi
        ld b,5
bt3:    ld c,(hl)            ; dal piu' importante
        inc hl
        ld e,a
        and c
        ld a,e
        jr nz,bt4
        ld de,6
        add hl,de
        djnz bt3
        ret
bt4:    ld a,(batq)
        cp b
        jr z,bt5
        ret nc               ; suona ancora qualcosa di piu' importante
bt5:    ld a,b
        ld (batq),a
        ld de,batv+1
        ldi                  ; volume
        ld a,(hl)
        inc hl
        ld (batd),a
        ld a,(hl)
        inc hl
        ld (batd+1),a
        ld a,(hl)
        inc hl
        ld (batn),a
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld (batt),hl
        xor a
        ld (batv),a
        ret
;            bit volume cala rumore tono
colpi:  db 08h,13            ; misurati sull'FM (dr.tcl): la cassa dura 3 quadri, il piatto si sente appena
        dw 420
        db 9
        dw 0                 ; rullante
        db 10h,14
        dw 1200
        db 80h
        dw 1017              ; cassa: 110 Hz fissi
        db 04h,12
        dw 450
        db 80h
        dw 932               ; tom: 120 Hz
        db 02h,6
        dw 70
        db 3
        dw 0                 ; piatto
        db 01h,7
        dw 450
        db 1
        dw 0                 ; charleston
; tasto P: passa dall'SCC al PSG e viceversa
tastop: in a,(0AAh)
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
        ld hl,tasp
        cp (hl)
        ld (hl),a
        ret z
        or a
        ret z
        ld a,(tipo)
        dec a
        jr z,tp1
        inc a
        ld (tipv),a
        dec a
        ld hl,muto
        ld (hl),1
        call scc
        ld a,1
        ld (tipo),a
        ret
tp1:    ld a,(tipv)          ; c'era un SCC: ci si torna, tutto da riscrivere
        or a
        ret z
        ld (tipo),a
        xor a
        ld (muto),a
        ld hl,0
        ld (prov),hl
        ld (prov+2),hl
        inc a
        ld (ond),a
        ld hl,voci+15
        ld de,16
        ld b,5
        ld a,3
tp2:    ld (hl),a
        add hl,de
        djnz tp2
        ret
; una voce: HL = registro 10h+n della copia, IX = stato. Si rifanno i conti solo di quello che cambia
; stato (16): 0-1 tavola dello strumento, 2-3 inviluppo dB 8.8, 4 fase (0 attacco, 1 decade, 2 rilascio, 3 tenuta, 4 ferma),
; 5-6 periodo, 7 attenuazione, 8-10 registri di prima, 11 bandiere, 12-13 periodo senza vibrato, 14 volume*2
voce:   ld e,(hl)            ; altezza
        ld a,l
        add a,10h
        ld l,a
        ld d,(hl)            ; 20h+n: sostegno, tasto, ottava, bit 8
        add a,10h
        ld l,a
        ld a,(hl)            ; 30h+n: strumento, volume
        cp (ix+10)
        call nz,vstr
        ld l,(ix+8)
        ld h,(ix+9)
        or a
        sbc hl,de
        call nz,vnot
        ld hl,pari           ; inviluppi e vibrato: tre voci per giro (i passi delle tabelle sono doppi)
        ld a,(hl)
        cpl
        ld (hl),a
        or a
        ret z
vgiro:  ld a,(ix+4)
        cp 4
        jp nz,vinv
; vibrato: solo dove serve
vvib:   bit 0,(ix+11)
        ret z
        ld a,(viba)          ; 0 niente, 1 +1/256, 2 +1/128, 3 -1/256, 4 -1/128
        ld l,(ix+12)
        ld h,(ix+13)
        or a
        jr z,vv5
        ld c,h
        ld b,0
        dec a
        rra
        jr nc,vv3
        sla c
        bit 7,l
        jr z,vv3
        inc c
vv3:    or a
        jr nz,vv4
        add hl,bc
        jr vv5
vv4:    or a
        sbc hl,bc
vv5:    ld a,l
        cp (ix+5)
        ret z
        ld (ix+5),l
        ld (ix+6),h
        set 1,(ix+15)        ; frequenza da riscrivere
        ret
; inviluppo
vinv:   ld l,(ix+2)
        ld h,(ix+3)
        push iy
        ld e,(ix+0)
        ld d,(ix+1)
        push de
        pop iy
        or a
        jr nz,vk3
        ld a,h               ; attacco
        sub (iy+1)
        jr c,vk2a
        ld h,a
        cp (iy+10)
        jr z,vk2a
        jr nc,vk8
vk2a:   ld l,0
        ld h,(iy+10)
        ld (ix+4),1
        jr vk8
vk3:    dec a
        jr nz,vk4
        ld c,(iy+2)          ; decadimento fino alla tenuta
        ld b,(iy+3)
        ld a,b
        or c
        jr nz,vk3a
        ld (ix+4),4          ; non cala: resta cosi'
        jr vk8
vk3a:   add hl,bc
        ld a,h
        cp (iy+4)
        jr c,vk8
        ld l,0
        ld h,(iy+4)
        ld (ix+4),3
        ld a,(iy+5)
        or (iy+6)
        jr nz,vk8
        ld (ix+4),4
        jr vk8
vk4:    dec a
        jr nz,vk5
        ld bc,1946           ; rilascio
        bit 5,(ix+9)         ; sostegno: si spegne piano
        jr z,vk6
        ld bc,314
        jr vk6
vk5:    ld c,(iy+5)          ; tenuta degli strumenti che si spengono da soli
        ld b,(iy+6)
vk6:    add hl,bc
        ld a,h
        cp 60
        jr c,vk8
        ld hl,60*256
        ld (ix+4),4
vk8:    ld (ix+2),l
        ld (ix+3),h
        pop iy
        call vatt
        jp vvib
; attenuazione totale: 2 dB per passo di volume invece di 3 (sui pochi gradini dell'SCC le voci basse sparirebbero)
vatt:   ld a,(ix+3)
        add a,(ix+14)
        cp 60
        jr c,vk9
        ld a,99
vk9:    cp (ix+7)
        ret z
        ld (ix+7),a
        set 0,(ix+15)        ; volume da riscrivere
        ret
; strumento o volume nuovo
vstr:   ld c,a
        xor (ix+10)
        and 0F0h
        jr z,vst1
        ld (ond),a
        ld a,c
vst1:   ld (ix+10),c
        ld a,c
        and 15
        add a,a
        ld (ix+14),a
        ld a,c
        and 0F0h
        rrca
        rrca                 ; strumento*4
        ld c,a
        add a,a
        add a,c              ; *12
        ld c,a
        ld b,0
        ld hl,STRU
        add hl,bc
        ld (ix+0),l
        ld (ix+1),h
        ld bc,9
        add hl,bc
        ld a,(hl)
        cp (ix+11)
        ld (ix+11),a
        call nz,vper
        jr vatt
; nota o tasto nuovi
vnot:   ld a,(ix+9)
        ld (ix+8),e
        ld (ix+9),d
        xor d
        and 10h
        jr z,vper
        bit 4,d
        jr nz,vn1
        ld (ix+4),2          ; tasto lasciato
        jr vper
vn1:    ld (ix+4),0          ; attacco
        ld l,(ix+0)
        ld h,(ix+1)
        ld a,(hl)
        ld (ix+2),0
        ld (ix+3),a
        call vatt
vper:   ld a,d
        and 1
        ld h,a
        ld l,e
        add hl,hl
        ld bc,PERI
        add hl,bc
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,d
        rrca
        and 7
        bit 1,(ix+11)        ; strumento a meta' frequenza: un'ottava sotto
        jr z,vo0
        dec a
        jp p,vo0
        xor a
vo0:    or a
        jr z,vo2
        ld b,a
vo1:    srl h
        rr l
        djnz vo1
        jr nc,vo2
        inc hl
vo2:    dec hl               ; N dell'SCC
        ld a,h
        cp 10h
        jr c,vo6
        ld hl,0FFFh
vo6:    ld (ix+5),l
        ld (ix+6),h
        ld (ix+12),l
        ld (ix+13),h
        set 1,(ix+15)        ; frequenza da riscrivere
        ret
; --- SCC
scc:    dec a                ; 1 = altro slot, 2 = MegaFlashROM
        jr nz,sm1
        ld a,(slo)
        ld h,80h
        call 24h
        di
        ld a,3Fh
        ld (9000h),a
        call sccw
        ld a,(nos)
        ld h,80h
        call 24h
        di
        ret
sm1:    call apri
        call sccw
; torna la mappa ASCII8 coi banchi che il gioco ha appena messo
        if K5
chiudi: ld a,(0C13Ch)        ; mappa Konami SCC: basta rimettere il banco
        ld (9000h),a
        ret
apri:   di
        ld a,3Fh
        ld (9000h),a
        ret
        else
chiudi: ld a,(0C13Ch)
        ld (9000h),a
        inc a
        and 7Fh
        ld (0B000h),a
        ld a,80h
        ld (7FFFh),a
        ret
; MegaFlashROM: mappa Konami SCC, stessi banchi, SCC a 9800h
apri:   di
        xor a
        ld (7FFFh),a
        ld a,3Fh
        ld (9000h),a
        ret
        endif
sccw:   ld a,(muto)
        or a
        jr z,sw0
        xor a
        ld (988Fh),a
        ret
sw0:    ; timbri cambiati
        ld a,(ond)
        or a
        jr z,sw3i
        xor a
        ld (ond),a
        ld ix,voci
        ld iy,prov
        ld de,9800h
        ld b,4
sw1:    ld a,(ix+10)
        rrca
        rrca
        rrca
        rrca
        and 15
        inc a
        cp (iy+0)
        jr z,sw2
        ld (iy+0),a
        push bc
        push de
        dec a
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ld bc,ONDE
        add hl,bc
        ld bc,32
        ldir
        pop de
        pop bc
sw2:    ld hl,32
        add hl,de
        ex de,hl
        ld hl,16
        push de
        ex de,hl
        add ix,de
        pop de
        inc iy
        djnz sw1
sw3i:   ld ix,voci
        ld hl,9880h
        ld de,16
        ld bc,058Ah          ; B voci, C = registro del volume
sw3:    ld a,(ix+15)
        or a
        jr z,sw5
        ld (ix+15),0
        bit 1,a              ; la frequenza solo se e' cambiata: riscriverla fa ripartire il contatore del chip
        jr z,sw4
        ld a,(ix+5)
        ld (hl),a
        inc l
        ld a,(ix+6)
        ld (hl),a
        dec l
sw4:    push hl
        ld a,(ix+7)
        add a,VSCC AND 255
        ld l,a
        ld a,VSCC/256
        adc a,0
        ld h,a
        ld a,(hl)
        ld h,98h
        ld l,c
        ld (hl),a
        pop hl
sw5:    inc l
        inc l
        inc c
        add ix,de
        djnz sw3
        ld a,1Fh
        ld (988Fh),a
        ret
; --- c'e' un SCC? Prima negli altri slot, poi nella MegaFlashROM da cui giriamo
cerca:  ld hl,VAR
        ld de,VAR+1
        ld bc,175
        ld (hl),0
        ldir
        ld b,6
        ld ix,voci
ce0:    ld (ix+3),60         ; voci spente, tutto da rifare
        ld (ix+4),4
        ld (ix+7),99
        ld (ix+10),0FFh
        ld (ix+11),0FFh
        ld hl,STRU
        ld (ix+0),l
        ld (ix+1),h
        ld de,16
        add ix,de
        djnz ce0
        ld a,1
        ld (even),a
        in a,(0A8h)          ; il nostro slot (pagina 2)
        rrca
        rrca
        rrca
        rrca
        and 3
        ld c,a
        ld b,0
        ld hl,0FCC1h
        add hl,bc
        ld a,(hl)
        and 80h
        jr z,ce1
        or c
        ld c,a
        inc hl
        inc hl
        inc hl
        inc hl
        ld a,(hl)
        rrca
        rrca
        and 0Ch
        or c
        ld c,a
ce1:    ld a,c
        ld (nos),a
        xor a
ce2:    ld (slo),a
        ld hl,nos
        cp (hl)              ; il nostro si prova dopo
        jr z,ce3
        call prova
        jr z,cetr
ce3:
        ld a,(slo)
        bit 7,a
        jr z,ce4
        add a,4
        bit 4,a
        jr z,ce2
ce4:    and 3
        inc a
        cp 4
        jr nc,cemf
        ld c,a
        ld b,0
        ld hl,0FCC1h
        add hl,bc
        ld a,(hl)
        and 80h
        or c
        jr ce2
cetr:   ld a,2
        ld (tipo),a
        ret
cemf:   call apri
        ld hl,9800h
        ld a,(hl)
        ld c,a
        cpl
        ld (hl),a
        cp (hl)
        ld (hl),c
        push af
        call chiudi
        if K5
        else
        ld a,(0C13Ch)        ; se non era una MegaFlashROM, rimette il banco in A000h
        inc a
        and 7Fh
        ld (7800h),a
        endif
        pop af
        ld a,3
        jr z,ce5
        ld a,1
ce5:    ld (tipo),a
        ret
; slot A: Z = ha un SCC. Quello che si scrive si rimette a posto (potrebbe essere RAM)
prova:  ld hl,9000h
        call leggi
        ld (prov+8),a
        ld e,3Fh
        call scri
        ld hl,9800h
        call leggi
        ld (prov+9),a
        cpl
        ld (prov+10),a
        ld e,a
        call scri
        call leggi
        ld hl,prov+10
        cp (hl)
        jr nz,pr1            ; non si scrive
        ld hl,9000h
        ld e,0
        call scri
        ld hl,9800h          ; con un altro banco non si deve poter scrivere: se no e' RAM
        call leggi
        cpl
        ld (prov+10),a
        ld e,a
        call scri
        call leggi
        ld hl,prov+10
        cp (hl)
        jr z,pr1
        ld hl,9000h
        ld e,3Fh
        call scri
        xor a
        ret
pr1:    ld a,(prov+9)
        ld e,a
        ld hl,9800h
        call scri
        ld a,(prov+8)
        ld e,a
        ld hl,9000h
        call scri
        or 1
        ret
leggi:  push hl
        ld a,(slo)
        call 0Ch
        di
        pop hl
        ret
scri:   push hl
        ld a,(slo)
        call 14h
        di
        pop hl
        ret
        include "brani.inc"
        include "tab.inc"
finef:
