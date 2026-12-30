cd ./msx1/g15; [ -n "$DATI" ] && { python3 dati15.py > dati.log 2>&1 || { tail -5 dati.log; exit 1; }; }
python3 ../../scc/monta1.py 0 && python3 ../../scc/monta1.py 1
