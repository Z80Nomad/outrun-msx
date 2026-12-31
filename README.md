# Out Run per MSX1, MSX2, MSX2+ e turbo R

*(English below)*

Out Run rifatto con grafica nuova, in quattro versioni: una per ogni generazione di MSX. **Non serve la V9990.** Progetto amatoriale e gratuito.

![Le quattro versioni](schermata.png)

> **Qui trovi solo le patch.** La ROM del gioco e i BIOS non li posso includere, quindi serve la tua copia. Grazie per la comprensione!

**Novità della v1.5:** le musiche per il **PSG** sono tutte nuove. Magical Sound Shower, Passing Breeze e Splash Wave sono riarrangiate per il chip a tre voci: accordi ad arpeggio, basso più presente, batteria più viva ed eco nelle pause. Si sentono nella MSX1 e nella MSX2 quando non c'è l'FM o l'SCC, oppure premendo **P**. Grazie a chi me l'ha fatto notare su YouTube! In più, anche la **MSX2** ha la versione con l'inquadratura bassa. Quella di prima resta.

**Novità della v1.4:** due versioni in più, per **MSX2+** e **turbo R**, con l'inquadratura più bassa. La strada si vede più da dietro, la prospettiva è migliore e le auto da raggiungere si vedono prima. Ho corretto anche il fumo, che ora esce da dietro le ruote, e la Ferrari, che all'inizio del testacoda si rompeva in pezzi per un attimo. **Le versioni di prima restano uguali:** scegli quella che ti piace di più.

**Novità della v1.3:** nella versione turbo R, dalla seconda partita l'autoradio aveva una macchia e le barrette ferme: corretto. Le altre versioni sono uguali alla v1.2.

**Novità della v1.2:** su un MSX1 a 50 Hz il gioco non va più lento. Con il tasto **V**, nella scelta della musica, si passa dalla velocità da 60 Hz a quella da 50 Hz. Le altre versioni sono uguali alla v1.1.

**Novità della v1.1:** le canzoni ora sono quelle giuste: Magical Sound Shower, Passing Breeze e Splash Wave. Prima i titoli erano questi, ma due canzoni su tre erano altre.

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
| **MSX2, low camera** | come la MSX2, con l'inquadratura più bassa | FM, SCC o PSG |
| **MSX2+, low camera** | come la MSX2+, con l'inquadratura più bassa | FM |
| **turbo R, low camera** | come la turbo R, con l'inquadratura più bassa | FM |

La musica si sceglie da sola: prima l'FM, poi l'SCC, poi il PSG. Il tasto **P** la cambia: nella MSX2 dalla schermata del titolo, nella MSX1 in qualsiasi momento.

Serve una cartuccia flash da almeno 2 MB, oppure un emulatore. MSX1 e MSX2 hanno due patch, il gioco è identico:

- **normale**, mapper ASCII8. Usa l'SCC se sta in un'altra cartuccia
- **SCC cartridge**, mapper Konami SCC. Per chi carica il gioco da una cartuccia che ha l'SCC dentro, come la MegaFlashROM SCC+ SD

Provate su macchine vere: la MSX1 su un Sony HB-501P, la MSX2 su un Sony HB-F700P, la MSX2+ e la turbo R su un Panasonic FS-A1GT. **Su un MSX2+ vero non ancora:** se ne hai uno, scrivi in [Issues](../../issues) com'è andata.

## Come si avvia

> **La ROM di partenza è cambiata.** Ora serve quella con le tre canzoni classiche: la versione MSX2 del 1988 con la patch *Enhanced SMS BGM* di ToughkidCST (`OutRun_SMSBGMEnhanced_20240919.ips`). *Enhanced SMS 3D BGM*, usata prima, ha altre canzoni e non va bene.

1. Scarica [OutRun_MSX_v1.5_patch.zip](https://github.com/Z80Nomad/outrun-msx/raw/main/OutRun_MSX_v1.5_patch.zip)
2. Con [RomPatcher.js](https://www.marcrobledo.com/RomPatcher.js) applica il file `.bps` della tua macchina alla tua copia di `Outrun - Sega (1988) [Enhanced SMS BGM].rom` (409600 byte, CRC32 `DE4514C0`)
3. Con la MegaFlashROM SCC+ SD, usando SofaROM: `SROM /E /D9 /R3 OUTRUN1.ROM`, oppure `SROM /E /D9 /R5 OUTRUN1K.ROM` per le patch SCC cartridge. Vale per la SofaROM 3.2: dalla 3.4 scrivi `/D10` al posto di `/D9`

I comandi e i codici di controllo sono nel file `LEGGIMI.txt`.

## Riuso

Se vuoi partire da qui per migliorarlo o farne qualcosa di simile, sei il benvenuto: basta citare il progetto e, se ti va, farcelo sapere in [Issues](../../issues). Il codice è nella cartella [`sorgenti`](sorgenti). Questo vale solo per le nostre modifiche: il gioco originale resta di Sega e la musica FM è di ToughkidCST.

---

## English

Out Run remade with new graphics, in four versions: one for each MSX generation. **No V9990 needed.** A free, non-commercial fan project.

> **This page contains the patches only.** I can't include the game ROM or the BIOS files, so you will need your own copy. Thanks for understanding!

**New in v1.5:** the **PSG** music is all new. Magical Sound Shower, Passing Breeze and Splash Wave have been rearranged for the three-voice chip: arpeggiated chords, a stronger bass, livelier drums and an echo in the pauses. You hear it in the MSX1 and MSX2 versions when there is no FM or SCC, or by pressing **P**. Thanks to the person who pointed this out on YouTube! The **MSX2** version now also comes with the lower camera. The previous view is still there.

**New in v1.4:** two more versions, for **MSX2+** and **turbo R**, with a lower camera. The road is seen more from behind, the perspective is better and you can see the cars ahead earlier. I also fixed the smoke, which now comes out from behind the wheels, and the Ferrari, which broke into pieces for a moment at the start of a spin. **The earlier versions are unchanged:** pick the one you like best.

**New in v1.3:** in the turbo R version, from the second game on the car radio had a spot and its level bars did not move: fixed. The other versions are the same as v1.2.

**New in v1.2:** on a 50 Hz MSX1 the game no longer runs slower. The **V** key, on the music screen, switches between 60 Hz speed and 50 Hz speed. The other versions are the same as v1.1.

**New in v1.1:** the songs are now the right ones: Magical Sound Shower, Passing Breeze and Splash Wave. The titles were these before, but two songs out of three were different ones.

- All 15 stages with the forks, the 5 endings and the route map
- About 30 frames per second
- Three songs to choose from and a high score table with names

| Version | For | Music |
|---|---|---|
| **MSX1** | any MSX | SCC or PSG |
| **MSX2** | MSX2 with 128 KB of video memory | FM, SCC or PSG |
| **MSX2+** | MSX2+ or turbo R: more colours | FM |
| **turbo R** | FS-A1ST or FS-A1GT: larger, more detailed objects | FM |
| **MSX2, low camera** | same as MSX2, with a lower camera | FM, SCC or PSG |
| **MSX2+, low camera** | same as MSX2+, with a lower camera | FM |
| **turbo R, low camera** | same as turbo R, with a lower camera | FM |

The music is chosen automatically: first FM, then SCC, then PSG. The **P** key changes it: on the title screen in the MSX2 version, at any time in the MSX1 version.

You need a flash cartridge of 2 MB or more, or an emulator. MSX1 and MSX2 come with two patches, the game is the same:

- **standard**, ASCII8 mapper. Uses an SCC if it is in another cartridge
- **SCC cartridge**, Konami SCC mapper. If you load the game from a cartridge with its own SCC, such as the MegaFlashROM SCC+ SD

Tested on real machines: the MSX1 version on a Sony HB-501P, the MSX2 version on a Sony HB-F700P, the MSX2+ and turbo R versions on a Panasonic FS-A1GT. **Not yet on a real MSX2+:** if you have one, tell me how it went in [Issues](../../issues).

> **The base ROM has changed.** You now need the one with the three classic songs: the 1988 MSX2 version with the *Enhanced SMS BGM* patch by ToughkidCST (`OutRun_SMSBGMEnhanced_20240919.ips`). *Enhanced SMS 3D BGM*, used before, has other songs and will not work.

1. Download [OutRun_MSX_v1.5_patch.zip](https://github.com/Z80Nomad/outrun-msx/raw/main/OutRun_MSX_v1.5_patch.zip)
2. Use [RomPatcher.js](https://www.marcrobledo.com/RomPatcher.js) to apply the `.bps` file for your machine to your own copy of `Outrun - Sega (1988) [Enhanced SMS BGM].rom` (409600 bytes, CRC32 `DE4514C0`)
3. With the MegaFlashROM SCC+ SD, using SofaROM: `SROM /E /D9 /R3 OUTRUN1.ROM`, or `SROM /E /D9 /R5 OUTRUN1K.ROM` for the SCC cartridge patches. This is for SofaROM 3.2: from 3.4 on, use `/D10` instead of `/D9`

Controls and checksums are in `README.txt`. The text in the game is in Italian.

## Reuse

If you want to build on this, improve it or make something similar, you're welcome to: just credit the project and, if you like, let us know in [Issues](../../issues). The source code is in the [`sorgenti`](sorgenti) folder. This covers our changes only: the original game belongs to Sega and the FM music is by ToughkidCST.

---

## Crediti / Credits

- Gioco originale / original game: Out Run, Sega / Pony Canyon (1988)
- Queste versioni / these versions: Livio, con l'aiuto di Claude (AI) / with the help of Claude (AI)
- Musica FM / FM music: "Enhanced SMS BGM", ToughkidCST (2024)

Out Run è un marchio di Sega. Progetto amatoriale, non affiliato a Sega.
Out Run is a trademark of Sega. Fan project, not affiliated with Sega.
