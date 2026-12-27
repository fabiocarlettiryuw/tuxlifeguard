#!/usr/bin/env bash
# Pubblica una ISO su GitHub, divisa in parti. Se la linea cade basta rilanciarlo: riprende da dove era.
#   ./release.sh /percorso/tuxlifeguard-X.Y.Z-amd64.iso
set -euo pipefail
cd "$(dirname "$0")"
. ./config.env
ISO="${1:?Uso: ./release.sh /percorso/della.iso}"
ISO=$(readlink -f "$ISO"); NOME=$(basename "$ISO"); TAG="v$DISTRO_VERSION"
REPO="${DISTRO_HOME#https://github.com/}"
NOTE="docs/note-$DISTRO_VERSION.md"
P="$(dirname "$ISO")/release"

[ "$NOME" = "$DISTRO_SLUG-$DISTRO_VERSION-$ARCH.iso" ] || { echo "ERRORE: $NOME non corrisponde alla versione $DISTRO_VERSION"; exit 1; }
[ -f "$NOTE" ] || { echo "ERRORE: manca $NOTE"; exit 1; }
[ -z "$(git status --porcelain)" ] || { echo "ERRORE: ci sono modifiche non registrate in git"; exit 1; }
git fetch -q origin
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] || { echo "ERRORE: prima fai git push"; exit 1; }
gh auth status >/dev/null 2>&1 || { echo "ERRORE: gh non e' collegato"; exit 1; }

echo ">> controllo la ISO"
(cd "$(dirname "$ISO")" && sha256sum -c "$NOME.sha256")
SHA=$(cut -d' ' -f1 "$ISO.sha256")

if [ "$(cat "$P/.pronto" 2>/dev/null || true)" != "$SHA" ]; then
  echo ">> divido la ISO in parti da 400 MB"
  mkdir -p "$P"; rm -f "$P/$NOME".part*
  split -b 400M -d -a 2 "$ISO" "$P/$NOME.part"
  [ "$(cat "$P/$NOME".part* | sha256sum | cut -d' ' -f1)" = "$SHA" ] || { echo "ERRORE: le parti non ricompongono la ISO"; exit 1; }
  (cd "$P" && { echo "$SHA  $NOME"; sha256sum "$NOME".part*; } > SHA256SUMS)
  echo "$SHA" > "$P/.pronto"
fi
[ -f "${NOME%.iso}.packages" ] && cp "${NOME%.iso}.packages" "$P/"
sed -e "s|@ISO@|$NOME|g; s|@SHA@|$SHA|g" "$NOTE" > "$P/.note.md"

if ! gh release view "$TAG" -R "$REPO" >/dev/null 2>&1; then
  echo ">> creo la bozza $TAG"
  gh release create "$TAG" -R "$REPO" --draft --prerelease --target "$(git rev-parse HEAD)" \
    --title "$DISTRO_NAME $DISTRO_VERSION \"$DISTRO_CODENAME\"" --notes-file "$P/.note.md"
fi

manca() {  # vero se il file non e' ancora sul sito con la dimensione giusta
  local elenco
  until elenco=$(gh release view "$TAG" -R "$REPO" --json assets --jq '.assets[] | "\(.name) \(.size)"'); do
    echo "   GitHub non risponde, riprovo tra poco"; sleep 20
  done
  ! grep -qxF "$(basename "$1") $(stat -c %s "$1")" <<< "$elenco"
}
file=("$P/SHA256SUMS" "$P"/*.packages "$P/$NOME".part*)
n=0
for f in "${file[@]}"; do
  n=$((n+1)); [ -e "$f" ] || continue
  t=0
  while manca "$f"; do
    t=$((t+1)); [ $t -le 20 ] || { echo "ERRORE: $(basename "$f") non passa. Rilancia lo script piu' tardi."; exit 1; }
    echo ">> $(date +%H:%M) $n/${#file[@]} carico $(basename "$f") (tentativo $t)"
    gh release upload "$TAG" "$f" -R "$REPO" --clobber || sleep 20
  done
  echo "   $n/${#file[@]} $(basename "$f") a posto"
done

gh release edit "$TAG" -R "$REPO" --draft=false --prerelease >/dev/null
echo "PUBBLICATA: $DISTRO_HOME/releases/tag/$TAG"
