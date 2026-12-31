# arrangiamento nuovo per il PSG (3 voci + rumore), dallo spartito del gioco. Stesso formato di prima: 7 byte a quadro, tutto gia' calcolato
import sys,math;sys.path.insert(0,'./msx2')
import numpy as np
from psg_an import note,S
CAN={2:dict(mel=0,bas=1,acc=(2,3,5),riff=2,eco=21),0:dict(mel=4,bas=0,acc=(1,2,3),riff=3,eco=22),1:dict(mel=4,bas=0,acc=(1,2,3),riff=3,eco=17)}
def per(m): return min(4095,max(1,int(round(111861/(440*2**((m-69)/12))))))
def tab(t,l,fine): return l[t] if t<len(l) else fine
LEAD=(14,15,15,15,14,14,14,14,13,13,13,13);RIFF=(15,15,14,14,13,13,12,12,12,11,11,11,10,10,10)
BASS=(15,15,15,14,14,14,14,13,13,13,13,13,12,12,12,12,12);CHO=(13,13,12,12,12,11,11,11,11,10,10,10,10,9,9,9,9,9)
def arr(n,k0,fine,par=None):
    c=dict(CAN[n]);o,_=note(n,k0,fine);N=len(o);eta=np.zeros((9,N),int);dur=np.zeros((9,N),int)
    for v in range(9):
        t=0
        for k in range(N):
            x=o[k][0][v];t=0 if x[3] or x[0] is None else t+1;eta[v,k]=t
        # quadri che mancano alla fine della nota
        r=0
        for k in range(N-1,-1,-1):
            x=o[k][0][v]
            if x[0] is None:r=0
            else:
                r=1 if (k+1>=N or o[k+1][0][v][0] is None or o[k+1][0][v][3]) else r+1
            dur[v,k]=r
    mel,bas,acc=c['mel'],c['bas'],c['acc'] or tuple(v for v in range(6) if v not in(c['mel'],c['bas']))
    att=np.array([o[k][0][mel][0] is not None for k in range(N)],float);vic=np.convolve(att,np.ones(113),'same')>0
    dr=[99]*5;R=[];storia=[];cod=99;ul=None;ac_t=99;ac=[]
    for k,(vo,d) in enumerate(o):
        for b in range(5): dr[b]=0 if d>>b&1 else dr[b]+1
        A=B=C=(0,0);tC,nC,no=1,0,0
        # ---- A: melodia; negli spazi coda ed eco. Senza melodia, la voce alta del riff
        melodia=vic[k]
        if melodia: le=mel
        else:                                    # riff: guida la voce piu' alta fra quella degli accordi e il raddoppio
            r2=2 if n==2 else c['riff'];r4=4 if n==2 else c['riff'];le=r4 if vo[r4][0] is not None and (vo[r2][0] is None or vo[r4][0]>vo[r2][0]+1) else r2
        x=vo[le]
        if x[0] is not None:
            m=x[0];t=eta[le,k];tot=t+dur[le,k]
            if melodia:
                v=tab(t,LEAD,13)
                if t==0 and tot>=4: m+=12;v=14           # attacco brillante
                elif t==1 and tot>12: m-=.4              # portamento
                elif t>=13: m+=.22*min(1,(t-12)/16)*math.sin((t-13)*2*math.pi/10)
                if dur[le,k]==1 and tot>5: v=9           # stacco fra due note
            else:
                v=tab(t,RIFF,9)
                if t<2: m+=12
                elif t>18: m+=.15*math.sin(t*2*math.pi/10)
                if dur[le,k]==1 and tot>5: v=8
            A=(per(m),v);ul=(m,v);cod=0
        else:
            cod+=1;e=storia[k-c['eco']] if c['eco'] and k>=c['eco'] else None
            if ul and cod<=3: A=(per(ul[0]),(11,9,7)[cod-1])
            elif melodia and e and e[1]>=12: A=(per(e[0]),e[1]-6)
        storia.append((ul[0],A[1]) if x[0] is not None else (0,0))
        # ---- B: basso che pizzica e tiene, con la cassa che scende di tono sull'attacco
        x=vo[bas]
        if x[0] is not None:
            m=x[0];t=eta[bas,k];v=tab(t,BASS,11)
            if t==0: m+=12
            if dur[bas,k]==1 and t>4: v=8
            B=(per(m),v)
        if dr[4]<7:
            tom=dr[2]==dr[4];q=((230,420,680,980) if tom else (260,520,860))
            if dr[4]<len(q): B=(q[dr[4]],(15,15,15,14)[dr[4]])
            elif x[0] is None: B=((1250,1600,1900,2200)[dr[4]-len(q)] if dr[4]-len(q)<4 else 0,(12,10,8,6)[dr[4]-len(q)] if dr[4]-len(q)<4 else 0)
        # ---- C: accordo ad arpeggio veloce (una nota a quadro), con attacco e coda
        u={};aa=acc if melodia or n!=2 else (2,3,4,5)
        for v in aa:
            if v!=le and vo[v][0] is not None:
                m=vo[v][0]
                while m>81:m-=12
                while m<55:m+=12
                u.setdefault(round(m),m)
        if any(vo[v][3] for v in aa if v!=le) or (melodia and vo[c['riff']][3]): ac_t=0
        else: ac_t+=1
        if melodia and vo[c['riff']][0] is not None and c['riff']!=le: u.setdefault(round(vo[c['riff']][0]),vo[c['riff']][0])
        if u: ac=[u[q] for q in sorted(u)];vivo=True;ac_c=0
        elif ac: vivo=False;ac_c+=1
        if ac:
            z=ac[-3:]
            if len(z)==1: z=[z[0],z[0],z[0]+12]
            elif len(z)==2: z=[z[0],z[1],z[0]+12]
            v=tab(ac_t,CHO,8)
            if not vivo: v=max(0,v-2*ac_c) if ac_c<5 else 0
            C=(per(z[ac_t%3]),v)
        # ---- batteria sulla C
        if dr[3]<9:
            i=dr[3];no=(4,8,7,9,10,12,13,14,15)[i];nC=1
            if i<2: tC=1;C=((430,560)[i],15)
            else: tC=1 if i>=5 and C[1] else 0;C=(C[0],max((15,15,14,13,12,11,10,8,7)[i],C[1] if tC else 0))
        elif dr[1]<16:
            i=dr[1];nC=1 if i%2==0 or i<4 else 0;tC=1-nC;no=2+i//6
            if nC: C=(C[0],(14,13,12,12,11,11,10,10,9,9,8,8,7,7,6,6)[i])
        elif dr[0]<2:
            i=dr[0];nC=1;no=1;tC=i;forte=dr[4]==i
            C=(C[0],(12 if forte else 11,9)[i] if i==0 else max(9,C[1]-1))
            if i==1 and C[0]==0: tC=0
        R.append((A,B,C,no,tC,nC))
    return R
def pacca(R): return [bytes([A[0]&255,A[0]>>8|A[1]<<4,B[0]&255,B[0]>>8|B[1]<<4,C[0]&255,C[0]>>8|C[1]<<4,(no&31)|(0 if t else 128)|(0 if n_ else 64)]) for A,B,C,no,t,n_ in R]
