#!/bin/bash
# Gira dentro debian:testing. Prova ogni pacchetto e scrive le liste per live-build.
# Un pacchetto facoltativo che manca viene saltato e segnalato; uno con ! ferma tutto.
set -u
cd /build || exit 1
. ./config.env
rm -f /etc/apt/sources.list /etc/apt/sources.list.d/*
echo "deb ${DEBIAN_MIRROR} ${DEBIAN_SUITE} main contrib non-free non-free-firmware" > /etc/apt/sources.list
apt-get update -qq || { echo "ERRORE: mirror Debian non raggiungibile"; exit 1; }
mkdir -p config/package-lists
trap 'chown -R "${HOST_UID:-0}:${HOST_GID:-0}" config/package-lists pacchetti' EXIT
rm -f config/package-lists/tlg-*.list.chroot
: > pacchetti/esito.txt
tutti=(); mancano_forti=()
for f in pacchetti/[0-9]*.txt; do
  echo "  $(basename "$f" .txt)..."
  lista="config/package-lists/tlg-$(basename "$f" .txt).list.chroot"
  : > "$lista"
  while read -r a b _; do
    case "$a" in ''|'#'*) continue ;; '!') p="$b"; forte=1 ;; *) p="$a"; forte=0 ;; esac
    case "$p" in
      chromium|python3-reportlab|python3-warcio) [ "$CON_WEBFORENSICPAGE" = si ] || continue ;;
    esac
    if apt-get install -s -qq "$p" >/dev/null 2>&1; then
      echo "$p" >> "$lista"; tutti+=("$p")
    else
      echo "MANCA $([ $forte = 1 ] && echo INDISPENSABILE || echo facoltativo): $p" | tee -a pacchetti/esito.txt
      [ $forte = 1 ] && mancano_forti+=("$p")
    fi
  done < "$f"
done
echo "Trovati: ${#tutti[@]} pacchetti" | tee -a pacchetti/esito.txt
if [ ${#mancano_forti[@]} -gt 0 ]; then echo "ERRORE: mancano pacchetti indispensabili"; exit 1; fi
if ! apt-get install -s "${tutti[@]}" > /tmp/insieme 2>&1; then
  echo "ERRORE: i pacchetti non si installano tutti insieme:"; tail -20 /tmp/insieme; exit 1
fi
apt-get install --print-uris -qq -y "${tutti[@]}" 2>/dev/null | awk '{s+=$3} END {printf "Da scaricare: circa %.0f MB\n", s/1e6}' | tee -a pacchetti/esito.txt
