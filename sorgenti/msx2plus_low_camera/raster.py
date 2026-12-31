# i raster: quadro A (calcola le strisce) e quadro B (manda i colori degli sprite), tempi contati
import re
N=82;TAG=32;MAXB=20;IDX=[0, 1, 3, 4, 5, 7, 8, 10, 11, 12, 14, 15, 16, 18, 19, 21, 22, 23, 25, 26, 27, 29, 30, 32, 33, 34, 36, 37, 38, 40, 41, 42, 44, 45, 47, 48, 49, 51, 52, 53, 55, 56, 58, 59, 60, 62, 63, 64, 66, 67, 69, 70, 71, 73, 74, 75, 77, 78, 79, 81, 82, 84, 85, 86, 88, 89, 90, 92, 93, 95, 96, 97, 99, 100, 101, 103, 104, 106, 107, 108, 110, 111]
def pad(n):
    for b in range(n//8,-1,-1):
        if (n-8*b)%5==0: return ['ld a,0']*b+['nop']*((n-8*b)//5)
    raise SystemExit('pad %d'%n)
def prel(rit,r2,w):
    return f'''        ld (TMP),sp
        ld a,(PSA)
        ld e,a
        ld d,0
        ld hl,tpos_
        add hl,de
        ld a,(hl)
        ld (PG6),a
        ld a,(SCB)
        add a,a
        inc a
        ld d,a                ; R11
        ld a,(POS)
        db 0DDh
        ld l,a
        ld hl,(RTV)
        inc hl
        inc hl
        ld sp,hl
        ld a,(R2T)
        out (99h),a
        ld a,130
        out (99h),a
        exx
        ld hl,(MPA)
        ld c,CI_
        exx
        ld l,{rit}
1:      '''
import sys
R=dict(l.split(' equ ') for l in open('ritardi.asm').read().split('\n') if l)
SA,SB=11,3
def fai(w,nome):
    rit=int(R['RITARDB' if w else 'RITARDO']);r2=int(R['RITB2' if w else 'RIT2']);
    for q in 'AB':
        o='        include "vars.asm"\n        org 8000h\n        jp R%s\ntpos_:  db 30,31,62,63,15,30,15\n'%q
        p=prel(rit,r2,w).replace('1:      ',f'sd{q}:')
        senza=rit==0
        o+=f'R{q}:\n'+p+f'''{"" if senza else f"    dec l{chr(10)}        jr nz,sd{q}{chr(10)}"}
RI1_
        ld a,0DFh
        out (99h),a
        ld a,133
        out (99h),a
        ld a,d
        out (99h),a
        ld a,139
        out (99h),a
        ld a,2Fh
        out (99h),a
        ld a,134
        out (99h),a
        ld bc,9999h
        ld de,1603h
        ld hl,8000h
        ld a,146
RI3_
        out (c),l             ; R18 = 0: subito dopo l'ultimo punto della riga
        out (99h),a
        out (c),d             ; R0 = SCREEN 5 (prima di R25: cosi' il bordo resta del suo colore)
        out (c),h
        out (c),e             ; R25 = 3
        out (c),b
        ld bc,9A99h
        ld d,9Bh
        ld a,42h              ; sprite normali (sopra possono essere ingranditi)
        out (99h),a
        ld a,81h
        out (99h),a
        ld a,82h
'''+''.join('        '+x+'\n' for x in pad(r2-40-2*w))
        o=o.replace('CI_','7Ch' if q=='A' else '98h');n=0;g=0;tot=0;mu=0;cr=0;cp_=0
        for K in range(1,N):
            L=['pop hl',f'ld a,(R2T+{K})','ld e,a','ld a,82h','out (c),l','out (c),b','out (c),h','out (c),d','out (c),e','out (99h),a'];t=120+6*w
            if K==TAG: L+=['ld a,(PG6)','out (99h),a','ld a,86h','out (99h),a'];t+=46+2*w
            if q=='A':
                L+=[f'ld a,(0C100h+{IDX[K]})','db 0DDh','add a,l','and 40h','or 3Fh',f'ld (R2T+{K}),a'];t+=54
                if K!=TAG and K>=2 and mu<2*SA: L+=['exx','outi','dec c' if mu&1 else 'inc c','exx'];t+=33;mu+=1
                elif K>=24 and cr<28 and K!=TAG:      # riga 99: 8 comandi HMMV, 7 righe l'uno
                    if cr==0 and not cp_: L+=['exx','ld hl,0F0A0h','ld c,9Bh','exx'];t+=27;cp_=1
                    elif cr%7==0: L+=['ld a,36','out (99h),a','ld a,91h','out (99h),a'];t+=40+2*w;cr+=1
                    else: L+=['exx','outi','outi','exx'];t+=46+2*w;cr+=1
            elif K!=TAG and n<18:
                if g==0: L+=['exx',f'ld hl,(FP+{2*n})' if n<6 else f'ld hl,(BA+{6*n-32})'];t+=22
                else: L+=['exx'];t+=5
                L+=['outi']*4+['exx'];t+=72+4*w+5;g+=1
                if g==4: g=0;n+=1
            elif K!=TAG and mu<2*SB:
                if mu==0: L+=['exx','ld c,7Ch','ld hl,(MPB)','exx'];t+=35
                L+=['exx','outi','dec c' if mu&1 else 'inc c','exx'];t+=33;mu+=1
            tot+=228;m=tot-t
            # si recupera sulla riga dopo se il conto non torna al ciclo
            m=228-t+(debito if K>1 else 0)
            best=None
            for z in range(max(0,m),-1,-1):
                try: P=pad(z);best=z;break
                except SystemExit: pass
            if m<=0: P=[];best=0
            debito=m-best
            assert abs(debito)<14,(K,q,w,debito)
            o+=''.join('        '+x+'\n' for x in L+P)
        assert q=='B' or cr==28,cr
        assert mu==2*(SA if q=='A' else SB),mu
        o+='        ld sp,(TMP)\n        ret\n'
        open(nome%q,'w').write(o.replace('RI3_\n','').replace('RI1_\n',''.join('        '+x+'\n' for x in pad(int(R['RITB1' if w else 'RIT1'])))))
fai(0,'raster_n%s.asm');fai(1,'raster_l%s.asm')
