#!/usr/bin/env bash
# Porta i progetti all'ultimo commit pubblicato e mostra cosa e' cambiato.
set -euo pipefail
cd "$(dirname "$0")"
tmp=$(mktemp)
while IFS= read -r riga; do
  case "$riga" in ''|'#'*) printf '%s\n' "$riga" >> "$tmp"; continue ;; esac
  IFS='|' read -r nome url vecchio <<< "$riga"
  nuovo=$(git ls-remote "$url" HEAD | cut -f1)
  [ -n "$nuovo" ] || { echo "ERRORE: $url non risponde"; rm -f "$tmp"; exit 1; }
  [ "$nuovo" = "$vecchio" ] && echo "  = $nome" || echo "  + $nome  ${vecchio:0:8} -> ${nuovo:0:8}"
  printf '%s|%s|%s\n' "$nome" "$url" "$nuovo" >> "$tmp"
done < progetti.conf
cat "$tmp" > progetti.conf; rm -f "$tmp"
