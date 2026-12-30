# MSX1: banco della musica + flusso SCC. uso: monta1.py K5
import sys,re,subprocess,pickle,os,shutil;sys.path.insert(0,'./scc');import enc
K5=int(sys.argv[1]);G='./msx1/g15/';W=G+('k5/' if K5 else 'a8/');shutil.rmtree(W,ignore_errors=True);os.makedirs(W)
B={k:bytes(v).ljust(8192,b'\xff') for k,v in pickle.load(open(G+'banchi.pkl','rb')).items()}
# la musica PSG (record da 14 byte = 2 quadri) si rilegge dai suoi banchi e si ricomprime insieme a quella SCC: stessi valori
V=[int(x) for x in re.findall(r'd[bw] (\d+)',open(G+'musica.asm').read())];fp=int(re.search(r'FINP equ (\d+)',open(G+'musica.asm').read())[1]);PSG=[]
for i in range(3):
    b_,a_,lb,la,fb,fa=V[6*i:6*i+6];F=[];lo=None
    while (b_,a_)!=(fb,fa):
        if (b_,a_)==(lb,la): lo=len(F)
        q=B[b_][a_-0xA000:a_-0xA000+14];F+=[q[:7],q[7:]];a_+=14
        if a_==fp: b_+=1;a_=0xA000
    PSG.append(([bytes([min(q[0],254)])+q[1:] for q in F],lo))
MB=range(V[0],V[0]+32)
for k in MB: del B[k]
lib=[(k,0) for k in (*MB,254,255)]
S,ini=enc.fai(lib,PSG)
for b,o,x in S:
    z=bytearray(B.get(b,b'\xff'*8192));assert len(set(z[o:]))==1;z[o:o+len(x)]=x;B[b]=bytes(z)
T='BRANIS:\n'+''.join('        db %d\n        dw %d\n'%x for x in ini[:3])+'BRANIP:\n'+''.join('        db %d\n        dw %d\n'%x for x in ini[3:])+'K5 equ %d\n'%K5
for f in os.listdir(G):
    if f.endswith('.asm'):
        s=open(G+f).read()
        s=s.replace('"../../scc/','"./scc/')
        if K5:
            s=re.sub(r'ld \(7000h\),a','ld (BKS),a\n        ld (9000h),a',s).replace('ld (7800h),a','ld (0B000h),a').replace('ld (6800h),a','ld (7000h),a').replace('equ 7800h','equ 0B000h')
            if f=='gioco.asm': s='BKS equ 0EC0Eh\n'+s
        open(W+f,'w').write(s)
open(W+'scc_tab.asm','w').write(T)
def asm(n):
    for _ in range(90):
        r=subprocess.run(['pasmo',n+'.asm',n+'.bin',n+'.sym'],cwd=W,capture_output=True,text=True);r=r.stdout+r.stderr
        if not r.strip(): return open(W+n+'.bin','rb').read()
        m=re.search(r'on line (\d+) of file (\S+?\.asm)',r);assert m and 'out of range' in r,r
        L=open(W+m[2]).read().split('\n');i=int(m[1])-1;L[i]=L[i].replace('jr ','jp ') if 'jr ' in L[i] else re.sub(r'djnz (.*)',r'dec b\n        jp nz,\1',L[i]);open(W+m[2],'w').write('\n'.join(L))
    raise SystemExit('troppi giri')
b=asm('gioco');assert len(b)==24576,len(b)
E=dict(re.findall(r'^(\S+)\s+EQU\s+0?([0-9A-F]+)H',open(W+'gioco.sym').read(),re.M))
open(W+'mus_equ.asm','w').write(''.join('%s equ 0%sh\n'%(n,E[n]) for n in 'VEL MBA MPA MLB MLP MFB MFP MCN MET C50 STP SGO URT B78 LESTO'.split()))
m=asm('mus');assert len(m)<=8192
r=bytearray(b'\xff'*(256*8192));r[:16384]=b[:16384];n=int(open(G+'bini.txt').read());r[n*8192:n*8192+8192]=b[16384:]
for k,v in B.items(): assert k not in (0,1,n,253);r[k*8192:k*8192+8192]=v
r[253*8192:253*8192+len(m)]=m
N='OUTRUN1K' if K5 else 'OUTRUN1';open(G+N+'.ROM','wb').write(r);shutil.copy(W+'gioco.sym',G+N+'.sym');print(N,'ok, banco musica',len(m),'FINE',E['FINE'],'FINI',E['FINI'])
