import json
N=112;GR=json.load(open('gruppi.json'));R=dict(l.split(' equ ') for l in open('ritardi.asm').read().split('\n') if l)
T_={'ld a,0':8,'nop':5,'inc de':7,'ld hl,0':11}
def pad(n):
    for a in range(n//11+1):
        for b in range(n//8+1):
            for c in range(n//7+1):
                r=n-11*a-8*b-7*c
                if r>=0 and r%5==0: return ['ld hl,0']*a+['ld a,0']*b+['inc de']*c+['nop']*(r//5)
    raise SystemExit('pad %d'%n)
def pad0(n):      # attese che non toccano HL e DE
    for a in range(n//8,-1,-1):
        if (n-8*a)%5==0: return ['ld a,0']*a+['nop']*((n-8*a)//5)
    if n>=14: return ['ld a,(SCB)']+pad0(n-14)
    raise SystemExit('pad0 %d'%n)
for w,nome in ((0,'n'),(1,'l')):
    o='        include "vars.asm"\nR9KV    equ 0E3C1h\n        org 8000h\n';L=[];t=0
    def e(s,k,u=0):
        global t;L.append(s);t+=k+u*w
    # t = cicli da qui; l'aggancio e' a riga 94, qui siamo circa 17 cicli dentro la riga 95
    # IXL e IYH: prera
    # tavolozza di sotto dalla RAM, per gruppi vicini
    e('push hl',12) if 0 else None
    e('ld hl,TGB',11);e('ld c,9Ah',8)
    for i,n,p in GR:
        e('ld a,%d'%i,8);e('out (99h),a',12,1);e('ld a,90h',8);e('out (99h),a',12,1)
        for _ in range(2*n): e('outi',18,1)
    e('ld bc,8299h',11)
    def reg(s,ct,r):
        e(s,ct);e('out (99h),a',12,1);e('ld a,%d'%(128+r),8);e('out (99h),a',12,1)
    e('ld a,(SCB)',14);e('add a,a',5);e('add a,a',5);e('add a,a',5);e('or 0D7h',8);e('db 0FDh',5);e('ld l,a',5)        # R5 di sotto, pronto: si cambia solo a riga 99 (prima gli sprite sparivano per 4 righe)
    def dati(K):
        e('db 0FDh',5);e('ld a,h',5);e('ld h,a',5);e('ld l,%d'%K,8);e('ld a,(ZST+%d)'%K,14);e('db 0DDh',5);e('add a,l',5);e('add a,a',5);e('and 80h',8);e('or (hl)',8);e('ld l,a',5);e('ld h,RG2/256',8);e('ld e,(hl)',8);e('inc h',5)
    # riga 99: nomi suoi (B000h) e la copia giusta dei disegni (riga99.asm)
    e('ld a,(SCB)',14);e('ld h,a',5);e('add a,a',5);e('add a,a',5);e('add a,a',5);reg('add a,4',8,4);reg('ld a,h',5,10)
    e('ld l,97h',8);e('ld d,80h',8)
    # riga 98: elenco e disegni degli sprite di sotto. Il video vero sceglie gli sprite di una riga durante quella prima e perde la riga dopo il cambio:
    # cosi' e' la 99, ridipinta nello sfondo (riga99.asm). Stesso punto della riga che sul turbo R vero perdeva solo la 100
    m=int(R['BASE%s'%nome.upper()]);LIV=(3+w)*228+m
    T5=LIV-138;p=T5-t-10-40-2*w;assert p>=0,(nome,'R5',p)
    for z in pad0(p): L.append(z)
    t+=p;reg('ld a,42h',8,1)      # sprite normali (sopra possono essere ingranditi)
    e('db 0FDh',5);e('ld a,l',5);e('out (99h),a',12,1);e('ld a,85h',8);e('out (99h),a',12,1);reg('ld a,2Eh',8,6)
    # fine riga 98: scambio di modo. bersaglio 208 cicli dentro la riga
    e('ld a,(R9KV)',14);p=LIV-t-12-8-w;assert p>=0,(nome,p);print(nome,'avanzano',p)      # nomi della riga 99
    e('out (99h),a',12,1)
    for z in pad0(p): L.append(z)
    t+=p;e('ld a,82h',8)
    # primo colpo: R2; poi R0 = SCREEN 4, R23 = 0
    c0=t;e('out (99h),a',12,1);e('ld a,14h',8);e('out (99h),a',12,1);e('out (c),d',14,1);e('xor a',5);e('out (99h),a',12,1);e('out (c),l',14,1)
    prev=c0+228
    for K in range(N):
        i0=len(L);t0=t
        if K==0: continue            # uguale a quella prima
        if K==44:   # riga uguale a quella prima: qui cambiano i disegni degli sprite (pose della Ferrari)
            t=0;e('ld a,(PSA)',14);e('add a,tpos AND 255',8);e('ld l,a',5);e('ld h,tpos/256',8);e('ld a,(hl)',8);e('out (99h),a',12,1);e('ld a,86h',8);e('out (99h),a',12,1);SAL=228-t;t=t0+0;prev-=0;ex=t0;t=t0+(228-SAL);prev=prev+228;continue
        dati(K);e('ld d,(hl)',8);e('inc h',5);e('ld a,(hl)',8);e('ld l,84h',8);e('out (99h),a',12,1);e('ld a,8Ah',8)
        p=prev+228-t;assert p>=0,(K,p)
        while 1:
            try: q=pad(p);break
            except SystemExit: p+=1;assert K<2,(K,p)
        L[i0:i0]=q;t+=p;prev=t
        e('out (99h),a',12,1);e('out (c),e',14,1);e('out (c),b',14,1);e('out (c),d',14,1);e('out (c),l',14,1)
    L+=['ld b,11','djnz $','ret'];o+=''.join('        '+x+'\n' for x in L)+'''        ds 8000h+1FF0h-$,0
tpos:   db 24h,25h,26h,27h,2Ch,24h,2Ch
'''
    open('raster_%s.asm'%nome,'w').write(o)
