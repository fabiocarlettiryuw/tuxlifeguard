# Diario delle modifiche

## [0.1.0] "Boa" — 2026-12-27

Prima versione di prova.

### Aggiunto
- Live basata su Debian testing con desktop XFCE, in italiano o in inglese
- Menu di avvio unico per UEFI e BIOS, con Super GRUB2 Disk e memtest86+
- Programma guidato TuxLifeguard e comando `tlg`
- Modalità forense sperimentale con dischi in sola lettura e verifica `tlg prova-forense`
- Recupero dati, partizioni, cloni, password, malware, diagnosi hardware
- Progetti di Fabio Carletti: Lanterna, WebForensicPage, Vedetta, wordlist, adBlock, Clessidra
- Logo, sfondo, schermata di avvio e tema Plymouth

### Corretto
- Il fuso orario della live restava su UTC

### Non incluso
- Vuurmuur: non è in Debian, al suo posto Gufw
- bcachefs, reiserfs e reiser4: Debian testing non ne ha più gli strumenti
- Assistente AI locale: previsto più avanti
