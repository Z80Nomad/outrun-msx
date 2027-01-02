# Out Run per MSX1, MSX2, MSX2+ e turbo R

*(English below)*

Out Run rifatto con grafica nuova, in quattro versioni: una per ogni generazione di MSX. **Non serve la V9990.** Progetto amatoriale e gratuito.

![Le quattro versioni](schermata.png)

> **Qui trovi solo le patch.** La ROM del gioco e i BIOS non li posso includere, quindi serve la tua copia. Grazie per la comprensione!

**Novità della v1.6**

- **[Una pagina crea la ROM](https://z80nomad.github.io/outrun-msx/):** scegli il tuo MSX, scegli la tua ROM di Out Run e scarichi il gioco pronto. Fa tutto il browser, niente viene caricato in rete
- L'inquadratura bassa ora è quella normale in MSX2, MSX2+ e turbo R, con la strada più larga e le righe più fitte. Quella di prima resta, come **inquadratura alta**
- Auto nuova in MSX2, MSX2+ e turbo R, e testacoda ridisegnato in tutte
- Archi di pietra lungo la strada (tappe 2 e 13) e fumo delle gomme in MSX2, MSX2+ e turbo R, con l'inquadratura normale
- Nella MSX1 lo sterzo è più pronto
- Magical Sound Shower è nella tonalità della sala giochi
- La scritta EXTENDED PLAY! quando arriva il tempo in più

Le novità di prima sono nella [storia dei file](../../commits).

## Cosa c'è

- Le 15 tappe con i bivi, i 5 arrivi e la mappa del percorso
- Circa 30 fotogrammi al secondo
- Tre musiche a scelta e la classifica con il nome

## Quale versione

| Versione | Per chi | Musica |
|---|---|---|
| **MSX1** | qualsiasi MSX | SCC o PSG |
| **MSX2** | MSX2 con 128 KB di memoria video | FM, SCC o PSG |
| **MSX2+** | MSX2+ o turbo R: più colori | FM |
| **turbo R** | FS-A1ST o FS-A1GT: oggetti più grandi e dettagliati | FM |
| **MSX2, high camera** | come la MSX2, con la strada vista da più in alto | FM, SCC o PSG |
| **MSX2+, high camera** | come la MSX2+, vista da più in alto | FM |
| **turbo R, high camera** | come la turbo R, vista da più in alto | FM |

La musica si sceglie da sola: prima l'FM, poi l'SCC, poi il PSG. Il tasto **P** la cambia: nella MSX2 dalla schermata del titolo, nella MSX1 in qualsiasi momento.

Serve una cartuccia flash da almeno 2 MB, oppure un emulatore. MSX1 e MSX2 (anche high camera) hanno due patch, il gioco è identico:

- **normale**, mapper ASCII8. Usa l'SCC se sta in un'altra cartuccia
- **SCC cartridge**, mapper Konami SCC. Per chi carica il gioco da una cartuccia che ha l'SCC dentro, come la MegaFlashROM SCC+ SD

Provate su macchine vere: la MSX1 su un Sony HB-501P, le altre su un Panasonic FS-A1GT, tranne la MSX2 high camera SCC cartridge, provata solo in emulatore. **Su un MSX2 e un MSX2+ veri questa versione non è ancora stata provata:** se ne hai uno, scrivi in [Issues](../../issues) com'è andata.

## Come si avvia

> **La ROM di partenza è cambiata.** Ora serve quella con le tre canzoni classiche: la versione MSX2 del 1988 con la patch *Enhanced SMS BGM* di ToughkidCST (`OutRun_SMSBGMEnhanced_20240919.ips`). *Enhanced SMS 3D BGM*, usata prima, ha altre canzoni e non va bene.

Il modo più semplice è [la pagina che crea la ROM](https://z80nomad.github.io/outrun-msx/). Se preferisci fare da te:

1. Scarica [OutRun_MSX_v1.6_patch.zip](https://github.com/Z80Nomad/outrun-msx/raw/main/OutRun_MSX_v1.6_patch.zip)
2. Con [RomPatcher.js](https://www.marcrobledo.com/RomPatcher.js) applica il file `.bps` della tua macchina alla tua copia di `Outrun - Sega (1988) [Enhanced SMS BGM].rom` (409600 byte, CRC32 `DE4514C0`)
3. Con la MegaFlashROM SCC+ SD, usando SofaROM: `SROM /E /D9 /R3 OUTRUN1.ROM`, oppure `SROM /E /D9 /R5 OUTRUN1K.ROM` per le patch SCC cartridge. Vale per la SofaROM 3.2: dalla 3.4 scrivi `/D10` al posto di `/D9`

I comandi e i codici di controllo sono nel file `LEGGIMI.txt`.

## Riuso

Se vuoi partire da qui per migliorarlo o farne qualcosa di simile, sei il benvenuto: basta citare il progetto e, se ti va, farcelo sapere in [Issues](../../issues). Il codice è nella cartella [`sorgenti`](sorgenti), per ora fermo alla v1.5. Questo vale solo per le nostre modifiche: il gioco originale resta di Sega e la musica FM è di ToughkidCST.

---

## English

Out Run remade with new graphics, in four versions: one for each MSX generation. **No V9990 needed.** A free, non-commercial fan project.

> **This page contains the patches only.** I can't include the game ROM or the BIOS files, so you will need your own copy. Thanks for understanding!

**New in v1.6**

- **[One page makes the ROM](https://z80nomad.github.io/outrun-msx/):** pick your MSX, pick your own Out Run ROM and download the game, ready to load. Your browser does it all, nothing is uploaded
- The low camera is now the normal one on MSX2, MSX2+ and turbo R, with a wider road and closer lane markings. The previous view is still there, as **high camera**
- New car on MSX2, MSX2+ and turbo R, and a redrawn spin in every version
- Stone arches over the road (stages 2 and 13) and tyre smoke on MSX2, MSX2+ and turbo R, with the normal camera
- Quicker steering on MSX1
- Magical Sound Shower is now in the arcade key
- An EXTENDED PLAY! message when you get more time

Earlier changes are in the [file history](../../commits).

- All 15 stages with the forks, the 5 endings and the route map
- About 30 frames per second
- Three songs to choose from and a high score table with names

| Version | For | Music |
|---|---|---|
| **MSX1** | any MSX | SCC or PSG |
| **MSX2** | MSX2 with 128 KB of video memory | FM, SCC or PSG |
| **MSX2+** | MSX2+ or turbo R: more colours | FM |
| **turbo R** | FS-A1ST or FS-A1GT: larger, more detailed objects | FM |
| **MSX2, high camera** | same as MSX2, seen from higher up | FM, SCC or PSG |
| **MSX2+, high camera** | same as MSX2+, seen from higher up | FM |
| **turbo R, high camera** | same as turbo R, seen from higher up | FM |

The music is chosen automatically: first FM, then SCC, then PSG. The **P** key changes it: on the title screen in the MSX2 version, at any time in the MSX1 version.

You need a flash cartridge of 2 MB or more, or an emulator. MSX1 and MSX2 (high camera too) come with two patches, the game is the same:

- **standard**, ASCII8 mapper. Uses an SCC if it is in another cartridge
- **SCC cartridge**, Konami SCC mapper. If you load the game from a cartridge with its own SCC, such as the MegaFlashROM SCC+ SD

Tested on real machines: the MSX1 version on a Sony HB-501P, the others on a Panasonic FS-A1GT, except the MSX2 high camera SCC cartridge one, only tried on emulator. **This version has not been tried on a real MSX2 or MSX2+ yet:** if you have one, tell me how it went in [Issues](../../issues).

> **The base ROM has changed.** You now need the one with the three classic songs: the 1988 MSX2 version with the *Enhanced SMS BGM* patch by ToughkidCST (`OutRun_SMSBGMEnhanced_20240919.ips`). *Enhanced SMS 3D BGM*, used before, has other songs and will not work.

The easiest way is [the page that makes the ROM](https://z80nomad.github.io/outrun-msx/). If you would rather do it yourself:

1. Download [OutRun_MSX_v1.6_patch.zip](https://github.com/Z80Nomad/outrun-msx/raw/main/OutRun_MSX_v1.6_patch.zip)
2. Use [RomPatcher.js](https://www.marcrobledo.com/RomPatcher.js) to apply the `.bps` file for your machine to your own copy of `Outrun - Sega (1988) [Enhanced SMS BGM].rom` (409600 bytes, CRC32 `DE4514C0`)
3. With the MegaFlashROM SCC+ SD, using SofaROM: `SROM /E /D9 /R3 OUTRUN1.ROM`, or `SROM /E /D9 /R5 OUTRUN1K.ROM` for the SCC cartridge patches. This is for SofaROM 3.2: from 3.4 on, use `/D10` instead of `/D9`

Controls and checksums are in `README.txt`, inside the zip. The text in the game is in Italian.

## Reuse

If you want to build on this, improve it or make something similar, you're welcome to: just credit the project and, if you like, let us know in [Issues](../../issues). The source code is in the [`sorgenti`](sorgenti) folder, still at v1.5 for now. This covers our changes only: the original game belongs to Sega and the FM music is by ToughkidCST.

---

## Crediti / Credits

- Gioco originale / original game: Out Run, Sega / Pony Canyon (1988)
- Queste versioni / these versions: Livio, con l'aiuto di Claude (AI) / with the help of Claude (AI)
- Musica FM / FM music: "Enhanced SMS BGM", ToughkidCST (2024)

### Grazie a / Thanks to

Marcel Delorme, Gianluca Lazzari, Cristiano Almeida Gonçalves, Rodolphe Carrion e Gius, per le prove, le idee e le segnalazioni.

Marcel Delorme, Gianluca Lazzari, Cristiano Almeida Gonçalves, Rodolphe Carrion and Gius, for their tests, ideas and reports.

Out Run è un marchio di Sega. Progetto amatoriale, non affiliato a Sega.
Out Run is a trademark of Sega. Fan project, not affiliated with Sega.
