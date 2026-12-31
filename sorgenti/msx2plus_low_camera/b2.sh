cd ./msx2p; rm -rf b2; cp -r g15 b2; python3 b2_fai.py || exit 1
cd b2; for t in $(seq -w 1 15); do (cd t$t; pasmo tappa.asm tappa.bin tappa.sym | head -3); done; grep -h "^F1\|^F2" t*/tappa.sym | sort | tail -1; bash fai.sh 2>&1 | grep -v "vicini\|lontani" | tail -6 | cut -c1-300; python3 ../fantasmi.py $PWD/OUTRUN2P.ROM $PWD/ | grep posa; grep "FINER\|^YT\|^XT" gioco.sym; md5sum OUTRUN2P.ROM
