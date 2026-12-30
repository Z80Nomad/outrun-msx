; riga 99-100: il codice sta nel banco del raster A (cuci_b.asm, da 9800h), qui solo le chiamate
cuciz:  ld a,BSTR
        ld (7000h),a
        jp 9803h
cuci:   ld a,BSTR
        ld (7000h),a
        jp 9800h
