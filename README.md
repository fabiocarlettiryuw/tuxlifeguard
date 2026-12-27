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

**Stato: 0.1.0 "Boa", in sviluppo. Non usarla ancora su dati di cui non hai una copia.**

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

Prima di scrivere, `tlg` chiede conferma e copia ciò che sta per cambiare.

Limiti da conoscere:

- Le password di Windows si azzerano solo per gli account locali, non per gli account Microsoft.
- Un disco BitLocker si apre solo con la chiave di ripristino.
- bcachefs, reiserfs e reiser4 non sono supportati: Debian testing non ne ha più gli strumenti.
- Il ripristino di GRUB copre Debian, Ubuntu, Arch e derivate; non Fedora e openSUSE.

**Uso consentito:** solo su computer tuoi o su cui hai un'autorizzazione.

## Modalità forense

Una regola udev, presente anche nell'initramfs, imposta ogni disco in sola lettura appena compare.
Per salvare una copia autorizza solo la destinazione: `sudo tlg sblocca-scrittura`.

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
| `grafica/genera.py` | ridisegna logo, sfondo, avvio e Plymouth |

## Componenti di altri

Super GRUB2 Disk di Adrian Gibanel Lopez (GPL-3.0), Linux Malware Detect di R-fx Networks (GPL-2.0),
Auditbeat OSS di Elastic (Apache-2.0). Gli altri programmi arrivano dagli archivi Debian, ognuno con la sua licenza.

Progetto indipendente, non affiliato a Debian, Rescatux o Super GRUB2 Disk.
