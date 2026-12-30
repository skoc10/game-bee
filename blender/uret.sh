#!/bin/bash
# Modelleri Blender'da yeniden üretip model/ klasörüne yazar.
#   blender/uret.sh            hepsini üretir
#   blender/uret.sh kahraman   yalnızca birini üretir (kahraman, ari ya da esya)
set -o pipefail
cd "$(dirname "$0")" || exit 1
mkdir -p ../model
[ $# -eq 0 ] && set -- kahraman ari esya
isler=(); hata=0
for b in "$@"; do
  blender --background --factory-startup --python-exit-code 1 --python "$b.py" -- "$PWD/../model" 2>&1 | grep -E '^MODEL|Error|line [0-9]+' &
  isler+=($!)
done
for i in "${isler[@]}"; do wait "$i" || hata=1; done
exit $hata
