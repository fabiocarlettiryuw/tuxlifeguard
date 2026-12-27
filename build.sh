#!/usr/bin/env bash
# ./build.sh            controlla i pacchetti e costruisce la ISO in Docker
# ./build.sh --verifica solo il controllo dei pacchetti (pochi minuti, consigliato la prima volta)
# ./build.sh --pulisci  toglie gli artefatti; le ISO vengono prima messe al sicuro
set -euo pipefail
cd "$(dirname "$0")"
. ./config.env
ARCHIVIO="${ARCHIVIO:-$HOME/iso-release/$DISTRO_SLUG}"

archivia() {
  local f d
  for f in ./*.iso; do
    [ -e "$f" ] || continue
    d="$ARCHIVIO/$(date -r "$f" +%Y%m%d-%H%M)"
    mkdir -p "$d"; mv -n "$f" "$d/"
    [ -e "$f.sha256" ] && mv -n "$f.sha256" "$d/"
    echo ">> ISO precedente archiviata in $d"
  done
}
branding() {
  local e=config/includes.chroot/etc
  mkdir -p "$e"
  cat > "$e/os-release" <<EOF
PRETTY_NAME="${DISTRO_NAME} ${DISTRO_VERSION} (${DISTRO_CODENAME})"
NAME="${DISTRO_NAME}"
VERSION_ID="${DISTRO_VERSION}"
VERSION="${DISTRO_VERSION} (${DISTRO_CODENAME})"
VERSION_CODENAME=${DEBIAN_SUITE}
ID=${DISTRO_SLUG}
ID_LIKE=debian
HOME_URL="${DISTRO_HOME}"
SUPPORT_URL="${DISTRO_HOME}/issues"
BUG_REPORT_URL="${DISTRO_HOME}/issues"
EOF
  cat > "$e/lsb-release" <<EOF
DISTRIB_ID=${DISTRO_NAME}
DISTRIB_RELEASE=${DISTRO_VERSION}
DISTRIB_CODENAME=${DEBIAN_SUITE}
DISTRIB_DESCRIPTION="${DISTRO_NAME} ${DISTRO_VERSION}"
EOF
  : > "$e/motd"
  echo "${DISTRO_NAME} ${DISTRO_VERSION} \\n \\l" > "$e/issue"
  local s=config/includes.chroot/usr/share/tuxlifeguard
  cp config.env "$s/build.conf"; cp progetti/progetti.conf "$s/progetti.conf"
}
verifica() {
  echo ">> controllo pacchetti in Debian ${DEBIAN_SUITE}"
  docker pull -q debian:testing >/dev/null
  docker run --rm -v "$PWD":/build -e HOST_UID="$(id -u)" -e HOST_GID="$(id -g)" \
    debian:testing bash /build/pacchetti/verifica.sh
}

command -v docker >/dev/null || { echo "ERRORE: manca Docker"; exit 1; }
case "${1:-}" in
  --verifica) verifica; exit ;;
  --pulisci)
    archivia
    docker run --rm -v "$PWD":/build debian:trixie bash -c \
      'cd /build && rm -rf .build cache chroot binary local chroot.* binary.* .lock config/{binary,bootstrap,chroot,common,source} *.contents *.files *.packages'
    exit ;;
  "") ;;
  *) echo "Opzione sconosciuta: $1"; exit 2 ;;
esac

libero=$(df -Pk . | awk 'NR==2 {print int($4/1048576)}')
[ "$libero" -ge 25 ] || { echo "ERRORE: servono almeno 25 GB liberi, qui ce ne sono $libero"; exit 1; }
archivia
verifica
branding
echo ">> preparo il builder"
docker build -q -t "${DISTRO_SLUG}-builder" -f docker/Dockerfile.builder docker/ >/dev/null
echo ">> costruisco la ISO (da mezz'ora in su, dipende soprattutto dalla linea)"
docker run --rm --privileged -v "$PWD":/build -w /build \
  -e HOST_UID="$(id -u)" -e HOST_GID="$(id -g)" "${DISTRO_SLUG}-builder" bash -c '
    trap "chown -R ${HOST_UID}:${HOST_GID} /build/config /build/pacchetti /build/*.iso /build/*.log /build/*.packages 2>/dev/null" EXIT
    set -e -o pipefail
    lb clean || true
    lb config
    lb build'
iso=$(ls -1 "${DISTRO_SLUG}-${DISTRO_VERSION}"*.iso 2>/dev/null | head -1 || true)
[ -n "$iso" ] || { echo "ERRORE: nessuna ISO prodotta. Guarda: tail -40 build.log"; exit 1; }
finale="${DISTRO_SLUG}-${DISTRO_VERSION}-${ARCH}.iso"
[ "$iso" = "$finale" ] || mv "$iso" "$finale"
sha256sum "$finale" | tee "$finale.sha256"
ls -lh "$finale"
echo "--- avvisi della build ---"
grep -E '^(W|E): \[TLG\]' build.log || echo "nessuno"
cat pacchetti/esito.txt
