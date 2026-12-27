Prima versione di prova di **TuxLifeguard**, una live di soccorso per PC Linux e Windows basata su Debian testing.
*First test release of TuxLifeguard, a Debian-based rescue live system. English instructions below.*

> **Attenzione:** è stata provata solo in macchina virtuale. Non usarla su dati di cui non hai una copia,
> e usala solo su computer tuoi o su cui hai un'autorizzazione.

## Come si usa

Scarica **tutte** le parti e `SHA256SUMS` nella stessa cartella, poi ricomponi la ISO.

**Linux**
```bash
cat @ISO@.part* > @ISO@
sha256sum -c SHA256SUMS --ignore-missing
```
**macOS**
```bash
cat @ISO@.part* > @ISO@
shasum -a 256 @ISO@
```
**Windows** (Prompt dei comandi)
```bat
copy /b @ISO@.part* @ISO@
certutil -hashfile @ISO@ SHA256
```

SHA-256 della ISO: `@SHA@`

Poi scrivila su una chiavetta da almeno 4 GB con balenaEtcher, oppure con Rufus in modalità «Immagine DD».
**La chiavetta viene cancellata.** Utente live: `tux`, password: `live`.

## Cosa c'è

- Programma guidato e comando `tlg`: avvio, password, dischi, file persi, malware, hardware
- Super GRUB2 Disk e memtest86+ nel menu di avvio
- Modalità forense sperimentale, con i dischi in sola lettura: non sostituisce un write blocker hardware
- Lanterna, WebForensicPage, Vedetta e le wordlist di Fabio Carletti

Limiti e prove fatte sono nel [README](https://github.com/fabiocarlettiryuw/tuxlifeguard#readme).
Com'è andata sul tuo PC? Raccontalo nelle [segnalazioni](https://github.com/fabiocarlettiryuw/tuxlifeguard/issues).

## English

Download all the parts and `SHA256SUMS`, join them with the command for your system above, check the SHA-256, then write
the ISO to a USB stick of at least 4 GB (it will be erased). For English and a US keyboard choose *Altre opzioni* in the
boot menu. Tested in virtual machines only: do not use it on data you have no copy of.

## Licenze e sorgenti

TuxLifeguard è GPL-3.0. L'elenco dei pacchetti con le versioni è nel file `.packages`; i sorgenti dei pacchetti Debian
sono su [snapshot.debian.org](https://snapshot.debian.org).

*Progetto ideato da Fabio Carletti aka Ryuw.*
