# TuxLifeguard

```
            :::::::             
        ###:::::::::###         
     #######:::::::#######      
    ######           ######     T u x L i f e g u a r d
   :####   =========   ####:    Boot. Recupera. Ripara.
  :::::   =====o=====   :::::   Progetto ideato da Fabio Carletti
  :::::  ====ooooo====  :::::   
  :::::   =====o=====   :::::   
   :####   =========   ####:    
    ######           ######     
     #######:::::::#######      
        ###:::::::::###         
            :::::::             
```

Una chiavetta di soccorso per PC con Linux e Windows, basata su Debian testing.
Riprende l'idea di Rescatux (fermo dal 2021) con programmi che gli sviluppatori mantengono ancora.

*Ideato e realizzato da Fabio Carletti aka Ryuw. Licenza GPL-3.0.*

*Read this page in [English](README.en.md).*

![Menu di avvio](docs/avvio.png)

## Scarica

**[Versione 0.1.0 "Boa"](https://github.com/fabiocarlettiryuw/tuxlifeguard/releases/tag/v0.1.0)**, una prima versione
di prova: circa 3,1 GB, divisa in parti. Nella pagina ci sono le istruzioni per ricomporla e verificarla.

La ISO intera, in un solo file, è su **[SourceForge](https://sourceforge.net/projects/tuxlifeguard/files/latest/download)**.

**Non usarla su dati di cui non hai una copia.** Finora è stata provata solo in macchina virtuale.

| Provato | Non ancora provato |
|---|---|
| Avvio UEFI, desktop in italiano, programma guidato | PC reali, Secure Boot, chiavetta USB |
| GParted, Lanterna e WebForensicPage si aprono | Acquisizioni con WebForensicPage, estensioni di Firefox |
| Modalità forense: dischi segnati in sola lettura | Validazione forense |
| Su una live di prova: avvio BIOS, ripristino di GRUB in BIOS | Ripristino di GRUB in UEFI |
| Su un sistema di prova: password Linux, sudoers, ext4 | Password di Windows, altri filesystem |

Se la provi, racconta com'è andata nelle [segnalazioni](https://github.com/fabiocarlettiryuw/tuxlifeguard/issues).

## Avvio

| Voce | A cosa serve |
|---|---|
| Riparazione | il sistema live con tutti gli strumenti |
| Forense (sperimentale) | ogni disco è in sola lettura dal primo istante, le riparazioni sono bloccate |
| Super GRUB2 Disk | avvia un sistema installato che non parte più |
| Memtest86+ | prova la RAM (con Secure Boot attivo potrebbe non partire) |

Il menu è lo stesso in UEFI e in BIOS. Utente live: `tux`, password: `live`.

## Strumenti

Il programma **TuxLifeguard** si apre da solo. Da terminale c'è `tlg`, con le stesse funzioni:
`tlg` elenca i comandi, `tlg check` mostra cosa c'è a bordo.

![Programma guidato](docs/programma.png)

Prima di scrivere, `tlg` chiede conferma e copia ciò che sta per cambiare.

Limiti da conoscere:

- Le password di Windows si azzerano solo per gli account locali, non per gli account Microsoft.
- Un disco BitLocker si apre solo con la chiave di ripristino.
- bcachefs, reiserfs e reiser4 non sono supportati: Debian testing non ne ha più gli strumenti.
- Il ripristino di GRUB copre Debian, Ubuntu, Arch e derivate; non Fedora e openSUSE.

Per cercare malware aggiorna prima le firme, con internet: `tlg firme`.

**Uso consentito:** solo su computer tuoi o su cui hai un'autorizzazione.

## Modalità forense

Una regola udev, presente anche nell'initramfs, imposta ogni disco in sola lettura appena compare.
Per salvare una copia autorizza solo la destinazione: `tlg sblocca-scrittura`.
`tlg prova-forense` verifica la protezione tentando di riscrivere gli stessi dati.

È una protezione software: **non sostituisce un write blocker hardware** e non è stata validata
per l'acquisizione di prove.

## Costruire la ISO

Servono Docker e 25 GB liberi.

```bash
./build.sh --verifica   # controlla che i pacchetti esistano in Debian testing
./build.sh              # costruisce la ISO
```

| File | Contenuto |
|---|---|
| `config.env` | nome, versione, contenuti facoltativi |
| `pacchetti/*.txt` | programmi per categoria; `!` segna quelli indispensabili |
| `progetti/progetti.conf` | progetti presi da GitHub, a un commit fissato (`progetti/aggiorna.sh` li aggiorna) |
| `release.sh` | divide la ISO e la pubblica su GitHub |
| `grafica/genera.py` | ridisegna logo, sfondo, avvio e Plymouth |

## Progetti di Fabio inclusi

[Lanterna](https://github.com/fabiocarlettiryuw/lanterna-av),
[WebForensicPage](https://github.com/fabiocarlettiryuw/WebForensicPage),
[Vedetta LAN](https://github.com/fabiocarlettiryuw/vedetta-lan),
[cyber-wordlists-lab](https://github.com/fabiocarlettiryuw/cyber-wordlists-lab) (in parte),
[sqli-injection-wordlists](https://github.com/fabiocarlettiryuw/sqli-injection-wordlists) e, in Firefox,
[adBlock](https://github.com/fabiocarlettiryuw/fabioblock) (d8e46bf) e
[Clessidra](https://github.com/fabiocarlettiryuw/clessidra) (1c719ca).

Le due estensioni non sono ancora firmate da Mozilla: il controllo della firma in Firefox è spento e, in cambio,
nessun'altra estensione può essere installata. Per escluderle: `CON_ESTENSIONI_FIREFOX="no"`.

## Componenti di altri

Super GRUB2 Disk di Adrian Gibanel Lopez (GPL-3.0), Linux Malware Detect di R-fx Networks (GPL-2.0),
Auditbeat OSS di Elastic (Apache-2.0). Gli altri programmi arrivano dagli archivi Debian, ognuno con la sua licenza.

Progetto indipendente, non affiliato a Debian, Rescatux o Super GRUB2 Disk.
