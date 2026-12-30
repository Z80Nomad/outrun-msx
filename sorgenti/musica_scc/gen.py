# musica SCC gia' pronta: fa girare il traduttore di OR88 (fms.bin k5) sullo spartito FM e registra i registri dell'SCC e i tamburi
import sys,subprocess,pickle,shutil,os
sys.path.insert(0,'./tmp/mus');sys.path.insert(0,'./msx2p')
import z80
from fai import serie
S=[(2,1752,3876,16128),(0,1752,3300,5990),(1,1752,3500,5946)]
D='./scc/'
M='./orig3/mus88/'
os.makedirs(D+'w',exist_ok=True)
for f in ('fms.asm','tab.inc'): shutil.copy(M+f,D+'w/'+f)
open(D+'w/k5.inc','w').write('K5 equ 1\n')
subprocess.run(['pasmo','fms.asm','fms.bin','fms.sym'],check=True,cwd=D+'w');B=open(D+'w/fms.bin','rb').read()
def corri(n,k0,fine):
    ev=serie(n);m=z80.Z80Machine();mem=m.memory
    m.set_memory_block(0x6260,B)
    m.set_memory_block(0x0C,b'\x3e\xff\xc9');m.set_memory_block(0x14,b'\xc9');m.set_memory_block(0x24,b'\xc9')
    m.set_memory_block(0xECCC,b'\xf4\x4d')
    m.set_memory_block(0xC17F,bytes([0,0,0,0,0,0,0,0xBF,0,0,0]))
    m.set_input_callback(lambda p:0xFF);m.set_output_callback(lambda p,v:None)
    m.set_memory_block(0x100,b'\xcd\x60\x62\x76')
    r=[0]*64
    for k in sorted(ev):
        if k<k0:
            for a,v in ev[k]: r[int(a)&63]=int(v)
    for c in range(9): r[0x20+c]&=~16
    out=[]
    for k in range(k0-2,fine):
        E=ev.get(k,()) if k>=k0 else ()
        for a,v in E:
            a=int(a)&63;v=int(v)
            if 0x20<=a<=0x25 and v&16 and not r[a]&16: # tasto lasciato e ripreso nello stesso quadro
                z=0xED20+(a-0x20)*16+9;mem[z]=mem[z]&~16
            if a==14: mem[0xED04]=mem[0xED04]&r[14]&(v|0xE0) if 0 else mem[0xED04]
            r[a]=v
        for i,x in enumerate(r): mem[0xEB00+i]=x
        if E: mem[0xED1B]=1
        m.pc=0x100;m.sp=0xF000
        for _ in range(9):
            m.run()
            if m.halted: break
        assert m.halted;m.halted=False
        if k>=k0:
            b=bytes(mem[0xED10:0xED1B]);s=bytes(mem[0x9800:0x9890])
            out.append((s,b,bytes(mem[0xED00:0xED10])))
    return out
if __name__=='__main__':
    R=[]
    for n,k0,L,P in S:
        if (L-k0)%2: L+=1
        o=corri(n,k0,L+P);R.append((n,L-k0,o));print(n,len(o),o[600][0][128:].hex(),o[600][1].hex())
    pickle.dump(R,open(D+'stati.pkl','wb'))
