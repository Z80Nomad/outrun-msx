# pezzi delle due versioni di partenza
import re
A=open('./msx2p/base_msx2/gioco.asm').read();M=open('./msx2/gioco.asm').read()
def pezzo(s,a,b): i=s.index('\n'+a)+1;j=s.index('\n'+b,i)+1;return s[i:j]
