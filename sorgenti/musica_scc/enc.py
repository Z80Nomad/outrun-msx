# registri SCC -> flusso compatto: quadri = testata (bit7: segue un byte tamburo; 0-6 quante scritture) + coppie registro,valore
# FFh banco lo hi n = i prossimi n quadri si leggono li' (n=0: si salta e basta)
import pickle
D='./scc/'
TIPI=[(None),(0x20,0,1017),(0x04,9,0),(0x04,3,0),(0x04,1,0),(0x20,0,932)]
def stato(s): return s
def quadri(o,lo):
    """lista di (tamburo o None, [(reg,val)...]); i primi 4 caricano i timbri; ritorna anche il quadro della ripresa"""
    st=[]
    for s,b,x in o:
        s=bytearray(s[:0x90]);s[0x8f]=0x1f
        for v in range(5):  # voce muta: la frequenza non conta
            s[0x8a+v]&=15;s[0x81+2*v]&=15
        v=b[10] if (b[7]&0x24)!=0x24 else 0
        if v:
            k=(b[7]&0x24,b[6] if not b[7]&32 else 0,(b[4]|b[5]<<8) if not b[7]&4 else 0);t=TIPI.index(k)
        else: t=0
        st.append((s,t<<4|v if v else 0))
    n=len(st)
    # frequenza delle voci mute: resta quella di prima
    for k in range(1,n):
        for v in range(5):
            if st[k][0][0x8a+v]==0: st[k][0][0x80+2*v:0x82+2*v]=st[k-1][0][0x80+2*v:0x82+2*v]
    # timbri: 8 byte a quadro nei 4 quadri prima, se la voce tace
    tardi=0
    orig=[bytes(x[0]) for x in st]
    for k in range(4,n):
        for v in range(4):
            a=v*32;w=orig[k][a:a+32]
            if w!=orig[k-1][a:a+32]:
                vv=(v,) if v<3 else (3,4)
                m=0
                while m<4 and all(st[k-1-m][0][0x8a+q]==0 for q in vv) and orig[k-1-m][a:a+32]==orig[k-1][a:a+32] : m+=1
                if m<4: tardi+=1
                w0=orig[k-1][a:a+32];ini_=k-m   # 8 byte a quadro, a cavallo dell'attacco se non c'e' silenzio
                for j in range(4):
                    if ini_+j<n and (ini_+j<k or bytes(st[ini_+j][0][a:a+32])==w):
                        z=8*(j+1);st[ini_+j][0][a:a+32]=w[:z]+w0[z:]
    F=[]
    f0=st[0][0]
    for v in range(4):
        L=[(0x8f,0)]+[(0x8a+q,0) for q in range(5)] if v==0 else []
        F.append((0 if v==0 else None,L+[(v*32+i,f0[v*32+i]) for i in range(32)]))
    pre=bytearray(f0);pre[0x8a:0x8f]=bytes(5);pre[0x80:0x8a]=b'\xff'*10;pre[0x8f]=0;pd=0
    base=len(F)
    for k,(s,d) in enumerate(st):
        rif=[(pre,pd)]
        if k==lo: rif.append(st[-1])
        L=[(i,s[i]) for i in range(0x90) if any(p[0][i]!=s[i] for p in rif)]
        L.sort(key=lambda x:(x[0]>=0x8a,x[0]))   # prima le altezze, poi i volumi
        dr=d if (any(p[1]!=d for p in rif) or d) else None
        F.append((dr,L));pre,pd=s,d
    return F,base+lo,tardi
def bytesq(f):
    d,L=f;return bytes([(128 if d is not None else 0)|len(L)])+(bytes([d]) if d is not None else b'')+b''.join(bytes(x) for x in L)
def comprimi(Q,banchi,base=0xA000):
    """Q = lista di (lista quadri in byte, indice ripresa). banchi = lista di (banco, da) liberi. Ritorna {banco:(da,bytes)} e gli inizi"""
    ban=[(b,o,bytearray()) for b,o in banchi];cur=[0]
    CAP=lambda i:8192-ban[i][1]
    pos=lambda:(ban[cur[0]][0],base+ban[cur[0]][1]+len(ban[cur[0]][2]))
    def dati(x):
        i=cur[0]
        if len(ban[i][2])+len(x)+5>CAP(i):
            cur[0]+=1;j=cur[0];a=base+ban[j][1];ban[i][2].extend(bytes([255,ban[j][0],a&255,a>>8,0]))
        ban[cur[0]][2].extend(x)
    lett=[] # quadri gia' scritti per esteso: (bytes, posizione, corsa)
    idx={};K=4;corsa=0;ini=[]
    for F,lo in Q:
        i=0;ini.append(None);rip=None;corsa+=1;n=len(F)
        while i<n:
            if i==lo or i==0:
                # punto in cui si deve poter saltare
                dati(b'')
                if i==0: ini[-1]=pos()
                if i==lo: rip=pos();corsa+=1
            lim=(lo if i<lo else n)-i
            best=0
            if lim>=K:
                key=tuple(F[i:i+K])
                for p in idx.get(key,())[-400:]:
                    m=K
                    while m<lim and m<255 and p+m<len(lett) and lett[p+m][2]==lett[p][2] and lett[p+m][0]==F[i+m]: m+=1
                    if m>best: best=m;bp=p
            if best and sum(len(x) for x in F[i:i+best])>6:
                b,a=lett[bp][1];dati(bytes([255,b,a&255,a>>8,best]));i+=best;corsa+=1;continue
            c0=cur[0];x=F[i]
            if len(ban[c0][2])+len(x)+5>CAP(c0): corsa+=1
            dati(x);p=pos();lett.append((x,(p[0],p[1]-len(x)),corsa));j=len(lett)-K
            if j>=0 and lett[j][2]==corsa: idx.setdefault(tuple(q[0] for q in lett[j:]),[]).append(j)
            i+=1
        dati(bytes([255,rip[0],rip[1]&255,rip[1]>>8,0]))
    return [(b,o,bytes(x)) for b,o,x in ban if x],ini
def decodifica(M,ini,n):
    """M: (banco,indirizzo)->byte. Rifa' i quadri come il lettore del gioco"""
    b,a=ini;c=0;out=[]
    while len(out)<n:
        h=M(b,a)
        if h==255:
            assert c==0;nb,l,hh,k=(M(b,a+j) for j in (1,2,3,4))
            if k: rit=(b,a+5);c=k
            b,a=nb,l|hh<<8;continue
        m=(1 if h&128 else 0)+2*(h&127)+1;out.append(bytes(M(b,a+j) for j in range(m)));a+=m
        if c:
            c-=1
            if c==0: b,a=rit
    return out
def fai(banchi,altre=()):
    R=pickle.load(open(D+'stati.pkl','rb'));Q=[];X={}
    for n,lo,o in R:
        F,l,t=quadri(o,lo);q=[bytesq(f) for f in F];Q.append((q,l));X[n]=len(Q)-1
        print('canzone',n,'quadri',len(q),'timbri a voce accesa',t,'byte',sum(map(len,q)))
    Q+=list(altre);B,ini=comprimi(Q,banchi);d={b:(o,x) for b,o,x in B}
    M=lambda b,a:d[b][1][a-0xA000-d[b][0]]
    for (q,l),i in list(zip(Q,ini))[:3]:
        v=decodifica(M,i,2*len(q)-l);assert v==q+q[l:],'diverso'
    for (q,l),i in list(zip(Q,ini))[3:]:
        b,a=i;c=0;v=[]
        while len(v)<2*len(q)-l:
            if M(b,a)==255:
                nb,x,h,k=(M(b,a+j) for j in (1,2,3,4))
                if k: rit=(b,a+5);c=k
                b,a=nb,x|h<<8;continue
            v.append(bytes(M(b,a+j) for j in range(7)));a+=7
            if c:
                c-=1
                if c==0: b,a=rit
        assert v==q+q[l:],'psg diverso'
    print('totale',sum(len(x) for _,_,x in B),'banchi',len(B));return B,ini   # ini nell'ordine 2,0,1 come BRANI
if __name__=='__main__': fai([(b,0) for b in range(40)])
