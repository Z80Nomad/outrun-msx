# Sorgenti / Source code

*(English below)*

Il codice con cui sono fatte le versioni di Out Run per MSX. È pubblicato perché chi vuole possa leggerlo, riusarne dei pezzi o migliorarlo.

**Non basta da solo per ricostruire le ROM.** Mancano apposta le parti che vengono dal gioco originale: la ROM, i dati dei percorsi e la musica. Mancano anche i dati intermedi e alcuni disegni di partenza. I commenti sono in italiano e i percorsi delle cartelle sono quelli del nostro lavoro: vanno adattati.

| Cartella | Contenuto |
|---|---|
| `msx1` | gioco per MSX1: strada a caratteri, auto e oggetti |
| `msx2` | gioco per MSX2 (V9938). `fai15.py` parte dal codice MSX2+ e lo adatta |
| `msx2plus` | gioco per MSX2+ (V9958) |
| `turbor` | gioco per turbo R: oggetti grandi e codice R800 |
| `msx2_low_camera`, `msx2plus_low_camera`, `turbor_low_camera` | le versioni con l'inquadratura più bassa. `bassa_dati.py` e `bassa_asm.py` adattano il codice MSX2; `b2_fai.py` e `prova_fai.py` partono dal codice delle altre due e lo adattano |
| `musica_scc` | da FM a SCC e PSG: traduttore dal vivo (`fms.asm`), compressore (`enc.py`) e lettore (`suonascc.asm`) |
| `musica_psg` | arrangiamento per il PSG: `arr.py` lo crea, `suona.py` lo fa ascoltare sul PC, `dati.py` lo mette nel gioco. Usa `psg_an.py` di `musica_scc` |
| `outrun_1988` | modifiche alla versione MSX2 del 1988 |
| `schermate` | generatori di titolo, cartelloni e autoradio |

I file `.asm` si assemblano con [pasmo](https://pasmo.speccy.org/); gli strumenti sono in Python 3 con NumPy e Pillow.

**Riuso:** libero per le nostre modifiche, citando il progetto. Il gioco originale resta di Sega, la musica FM è di ToughkidCST. Scritto con l'aiuto di Claude (AI).

---

## English

The code behind the Out Run versions for MSX, published so that anyone can read it, reuse parts of it or improve it.

**It is not enough to rebuild the ROMs.** The parts that come from the original game are left out on purpose: the ROM, the course data and the music. Intermediate data and some source drawings are missing too. Comments are in Italian and folder paths are those of our own setup, so they need adapting.

| Folder | Contents |
|---|---|
| `msx1` | MSX1 game: character-based road, cars and objects |
| `msx2` | MSX2 (V9938) game. `fai15.py` starts from the MSX2+ code and adapts it |
| `msx2plus` | MSX2+ (V9958) game |
| `turbor` | turbo R game: large objects and R800 code |
| `msx2_low_camera`, `msx2plus_low_camera`, `turbor_low_camera` | the versions with the lower camera. `bassa_dati.py` and `bassa_asm.py` adapt the MSX2 code; `b2_fai.py` and `prova_fai.py` start from the code of the other two and adapt it |
| `musica_scc` | from FM to SCC and PSG: live translator (`fms.asm`), packer (`enc.py`) and player (`suonascc.asm`) |
| `musica_psg` | PSG arrangement: `arr.py` creates it, `suona.py` plays it on a PC, `dati.py` puts it in the game. Uses `psg_an.py` from `musica_scc` |
| `outrun_1988` | changes to the 1988 MSX2 version |
| `schermate` | generators for the title, billboards and car radio |

The `.asm` files are assembled with [pasmo](https://pasmo.speccy.org/); the tools are Python 3 with NumPy and Pillow.

**Reuse:** free for our changes, just credit the project. The original game belongs to Sega and the FM music is by ToughkidCST. Written with the help of Claude (AI).
