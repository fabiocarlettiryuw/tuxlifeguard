# TuxLifeguard

```
            :::::::             
        ###:::::::::###         
     #######:::::::#######      
    ######           ######     T u x L i f e g u a r d
   :####   =========   ####:    Boot. Recover. Repair.
  :::::   =====o=====   :::::   Created by Fabio Carletti
  :::::  ====ooooo====  :::::   
  :::::   =====o=====   :::::   
   :####   =========   ####:    
    ######           ######     
     #######:::::::#######      
        ###:::::::::###         
            :::::::             
```

A rescue USB stick for Linux and Windows PCs, based on Debian testing.
It follows the idea of Rescatux (inactive since 2021) with tools that are still maintained.

*Created by Fabio Carletti aka Ryuw. License: GPL-3.0. [Leggimi in italiano](README.md).*

## Download

**[Version 0.1.0 "Boa"](https://github.com/fabiocarlettiryuw/tuxlifeguard/releases/tag/v0.1.0)**, a first test release:
about 3.1 GB, split into parts. The page explains how to join and verify them.

The whole ISO, as a single file, is on **[SourceForge](https://sourceforge.net/projects/tuxlifeguard/files/latest/download)**.

**Do not use it on data you have no copy of.** So far it has been tested in virtual machines only. Not tested yet:
real PCs, USB sticks, Secure Boot, GRUB repair on UEFI, Windows passwords.

## Boot menu

| Entry | Purpose |
|---|---|
| Riparazione | live system with every tool |
| Forense (experimental) | every disk is read-only from the first moment, repairs are blocked |
| Super GRUB2 Disk | starts an installed system that no longer boots |
| Memtest86+ | RAM test |
| Altre opzioni | includes English language and US keyboard |

Live user `tux`, password `live`. The guided program and `tlg` are in Italian only for now.

Forensic mode is a software protection: it **does not replace a hardware write blocker** and has not been validated
for evidence acquisition.

**Permitted use:** only on computers you own or are authorized to work on.

## Build

You need Docker and 25 GB of free space.

```bash
./build.sh --verifica   # check that the packages exist in Debian testing
./build.sh              # build the ISO
```

Includes Super GRUB2 Disk (GPL-3.0), Linux Malware Detect (GPL-2.0) and Auditbeat OSS (Apache-2.0).
Independent project, not affiliated with Debian, Rescatux or Super GRUB2 Disk.
