import re,subprocess
H='./trb/'
sy=dict(re.findall(r'^(\S+)\s+EQU 0?([0-9A-F]+)H',open(H+'b2/gioco.sym').read(),re.M))
open(H+'grandi_equ.asm','w').write(''.join('%s equ 0%sh\n'%(k,sy[k]) for k in 'FUNO FUP CRA ARCF CKS AHD ASP OLN OL SCA LIBP LIBT POSO centro TA NT SEM VERDE GRAM vset colori OBT ZIR DLR PTN TRA SKP BA SGO CONT FUMI OC OGA metti2 MAXB'.split())+'YT equ 0%sh\nNSOT equ 0%sh\n'%(sy['YT'],sy['NB']))
L=open(H+'grandi.asm').read().split('\n')
for _ in range(40):
    open(H+'seg8.asm','w').write('\n'.join(L));q=subprocess.run(['pasmo','seg8.asm','seg8.bin','seg8.sym'],cwd=H,capture_output=True,text=True);e=q.stdout+q.stderr
    if q.returncode==0: break
    n=int(re.search(r'line (\d+) of file seg8',e).group(1))-1;assert 'out of range' in e,e
    L[n]=re.sub(r'\bjr ','jp ',L[n]) if 'jr ' in L[n] else re.sub(r'djnz (.*)','dec b\n        jp nz,\\1',L[n]);L='\n'.join(L).split('\n')
else: raise SystemExit(e)
b=open(H+'seg8.bin','rb').read();print('segmento 8',len(b));assert len(b)<=0xBC0
