        include "vars.asm"
        org 0A000h
; curva a differenze: HL = centro 8.8 in unita' da 2 punti (+ 3C00h), DE = passo laterale, SP = curva, ritorno a IX
; R26 = NOT (H/4), R27 = 2H + mezzo passo: i bit in piu' il V9958 non li guarda (chi legge le tabelle li toglie)
        jp a0
        jp a1
        jp a2
        jp b0
        jp b1
        jp b2
        jp c0
        jp c1
        jp c2
        jp d0
        jp d1
        jp d2
a0:
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+0),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+1),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+2),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+3),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+4),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+5),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+6),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+7),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+8),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+9),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+10),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+11),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+12),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+13),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+14),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+15),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+16),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+17),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+18),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+19),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+20),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+21),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+22),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+23),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+24),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+25),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+26),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+27),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+28),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+29),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+30),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+31),a
        jp (ix)
a1:
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+0),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+1),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+2),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+3),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+4),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+5),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+6),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+7),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+8),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+9),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+10),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+11),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+12),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+13),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+14),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+15),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+16),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+17),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+18),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+19),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+20),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+21),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+22),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+23),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+24),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+25),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+26),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+27),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+28),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+29),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+30),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+31),a
        jp (ix)
a2:
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+0),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+1),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+2),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+3),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+4),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+5),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+6),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+7),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+8),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+9),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+10),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+11),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+12),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+13),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+14),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+15),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+16),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+17),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+18),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+19),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+20),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+21),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+22),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+23),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+24),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+25),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+26),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+27),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+28),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+29),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+30),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+31),a
        jp (ix)
b0:
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+32),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+33),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+34),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+35),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+36),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+37),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+38),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+39),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+40),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+41),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+42),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+43),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+44),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+45),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+46),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+47),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+48),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+49),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+50),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+51),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+52),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+53),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+54),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+55),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+56),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+57),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+58),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+59),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+60),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+61),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+62),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+63),a
        jp (ix)
b1:
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+32),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+33),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+34),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+35),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+36),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+37),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+38),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+39),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+40),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+41),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+42),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+43),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+44),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+45),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+46),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+47),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+48),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+49),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+50),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+51),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+52),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+53),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+54),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+55),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+56),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+57),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+58),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+59),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+60),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+61),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+62),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+63),a
        jp (ix)
b2:
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+32),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+33),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+34),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+35),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+36),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+37),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+38),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+39),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+40),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+41),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+42),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+43),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+44),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+45),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+46),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+47),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+48),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+49),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+50),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+51),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+52),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+53),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+54),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+55),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+56),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+57),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+58),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+59),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+60),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+61),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+62),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+63),a
        jp (ix)
c0:
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+64),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+65),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+66),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+67),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+68),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+69),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+70),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+71),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+72),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+73),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+74),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+75),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+76),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+77),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+78),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+79),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+80),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+81),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+82),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+83),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+84),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+85),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+86),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+87),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+88),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+89),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+90),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+91),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+92),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+93),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+94),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+95),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+96),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+97),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+98),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+99),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+100),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+101),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+102),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+103),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+104),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+105),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+106),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+107),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+108),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+109),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+110),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+111),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+112),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+113),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+114),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+115),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+116),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+117),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+118),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+119),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+120),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+121),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+122),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+123),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+124),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+125),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+126),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+127),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+128),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+129),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+130),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+131),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+132),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+133),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+134),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+135),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+136),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+137),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+138),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+139),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+140),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+141),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+142),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+143),a
        jp (ix)
c1:
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+64),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+65),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+66),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+67),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+68),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+69),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+70),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+71),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+72),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+73),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+74),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+75),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+76),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+77),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+78),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+79),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+80),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+81),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+82),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+83),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+84),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+85),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+86),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+87),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+88),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+89),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+90),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+91),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+92),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+93),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+94),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+95),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+96),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+97),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+98),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+99),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+100),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+101),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+102),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+103),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+104),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+105),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+106),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+107),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+108),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+109),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+110),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+111),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+112),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+113),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+114),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+115),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+116),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+117),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+118),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+119),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+120),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+121),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+122),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+123),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+124),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+125),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+126),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+127),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+128),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+129),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+130),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+131),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+132),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+133),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+134),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+135),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+136),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+137),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+138),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+139),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+140),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+141),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+142),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+143),a
        jp (ix)
c2:
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+64),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+65),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+66),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+67),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+68),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+69),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+70),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+71),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+72),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+73),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+74),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+75),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+76),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+77),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+78),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+79),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+80),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+81),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+82),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+83),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+84),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+85),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+86),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+87),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+88),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+89),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+90),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+91),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+92),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+93),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+94),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+95),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+96),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+97),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+98),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+99),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+100),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+101),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+102),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+103),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+104),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+105),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+106),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+107),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+108),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+109),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+110),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+111),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+112),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+113),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+114),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+115),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+116),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+117),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+118),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+119),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+120),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+121),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+122),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+123),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+124),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+125),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+126),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+127),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+128),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+129),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+130),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+131),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+132),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+133),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+134),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+135),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+136),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+137),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+138),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+139),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+140),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+141),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+142),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+143),a
        jp (ix)
d0:
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+144),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+145),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+146),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+147),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+148),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+149),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+150),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+151),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+152),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+153),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+154),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+155),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+156),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+157),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+158),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+159),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+160),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+161),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+162),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+163),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+164),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+165),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+166),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+167),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+168),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+169),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+170),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+171),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+172),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+173),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+174),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+175),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+176),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+177),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+178),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+179),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+180),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+181),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+182),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+183),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+184),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+185),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+186),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+187),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+188),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+189),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+190),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+191),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+192),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+193),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+194),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+195),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+196),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+197),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+198),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+199),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+200),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+201),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+202),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+203),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+204),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+205),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+206),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+207),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+208),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+209),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+210),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+211),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+212),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+213),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+214),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+215),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+216),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+217),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+218),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+219),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+220),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+221),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT0+222),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT0+223),a
        jp (ix)
d1:
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+144),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+145),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+146),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+147),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+148),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+149),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+150),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+151),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+152),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+153),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+154),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+155),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+156),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+157),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+158),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+159),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+160),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+161),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+162),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+163),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+164),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+165),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+166),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+167),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+168),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+169),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+170),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+171),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+172),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+173),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+174),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+175),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+176),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+177),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+178),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+179),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+180),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+181),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+182),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+183),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+184),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+185),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+186),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+187),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+188),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+189),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+190),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+191),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+192),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+193),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+194),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+195),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+196),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+197),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+198),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+199),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+200),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+201),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+202),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+203),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+204),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+205),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+206),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+207),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+208),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+209),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+210),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+211),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+212),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+213),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+214),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+215),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+216),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+217),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+218),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+219),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+220),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+221),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT1+222),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT1+223),a
        jp (ix)
d2:
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+144),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+145),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+146),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+147),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+148),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+149),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+150),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+151),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+152),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+153),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+154),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+155),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+156),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+157),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+158),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+159),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+160),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+161),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+162),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+163),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+164),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+165),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+166),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+167),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+168),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+169),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+170),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+171),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+172),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+173),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+174),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+175),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+176),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+177),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+178),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+179),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+180),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+181),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+182),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+183),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+184),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+185),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+186),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+187),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+188),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+189),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+190),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+191),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+192),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+193),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+194),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+195),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+196),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+197),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+198),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+199),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+200),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+201),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+202),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+203),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+204),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+205),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+206),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+207),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+208),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+209),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+210),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+211),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+212),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+213),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+214),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+215),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+216),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+217),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+218),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+219),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+220),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+221),a
        pop bc
        add hl,bc
        add hl,de
        ld a,h
        rrca
        rrca
        cpl
        ld (RT2+222),a
        ld a,l
        add a,a
        ld a,h
        adc a,a
        ld (RT2+223),a
        jp (ix)
