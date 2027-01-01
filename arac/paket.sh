#!/bin/bash
# Paketleri çıkarır:   arac/paket.sh [mac|windows|web]
#   mac      cikti/mac/Arı Oyunu.app (gönderilecek hâli Ari Oyunu.zip)
#   windows  cikti/windows/Ari Oyunu.exe
#   web      cikti/web/, olduğu gibi yayınlanacak site (arac/yayinla.sh). Denemek için: python3 -m http.server -d cikti/web
# Mac ve Windows paketinde Godot penceresi yarım dakika açılır, kapatmayın: ekransız (--headless) dışa aktarma çizim programlarını
# pakete koymaz, ilk açılış uzar. Web paketinde böyle bir şey yok.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
gunluk=$(mktemp)
trap 'rm -f "$gunluk"' EXIT

# Godot, modelleri içe aktaran betik değişince modelleri kendiliğinden yenilemez. Betikten eski kalanlar silinir, yeniden üretilir.
bayat=$(find .godot/imported \( -name '*.glb-*' -o -name '*.gltf-*' \) ! -newer arac/model_aktar.gd 2>/dev/null || true)
if [ -n "$bayat" ]; then
	echo "$bayat" | tr '\n' '\0' | xargs -0 rm -f
	"$GODOT" --headless --path . --import >"$gunluk" 2>&1 || { cat "$gunluk" >&2; exit 1; }
fi
for hedef in ${1:-mac windows web}; do
	komut=(--path . --export-release)
	case $hedef in
		mac) ad=Mac; dosya="cikti/mac/Ari Oyunu.zip" ;;
		windows) ad=Windows; dosya="cikti/windows/Ari Oyunu.exe" ;;
		web) ad=Web; dosya="cikti/web-ham/oyun.pck"; komut=(--headless --path . --export-pack) ;;
		*) echo "Bilinmeyen hedef: $hedef (mac, windows ya da web)" >&2; exit 2 ;;
	esac
	mkdir -p "$(dirname "$dosya")"
	touch cikti/.gdignore
	rm -rf .godot/exported       # önceki dışa aktarmanın çıktısı karışırsa çizim programları eksik kalır, yarım kalmışsa oyun açılışta çöker
	rm -f "$dosya"
	if ! "$GODOT" "${komut[@]}" "$ad" "$dosya" >"$gunluk" 2>&1 || [ ! -s "$dosya" ]; then
		grep -E "ERROR|WARNING" "$gunluk" | sort | uniq -c >&2 || true
		rm -f "$dosya"
		echo "$ad paketi çıkmadı." >&2
		exit 1
	fi
	grep -E "ERROR|WARNING" "$gunluk" | grep -v "at exit" | sort | uniq -c || true
	if [ "$hedef" = mac ] && [ "$(uname)" = Darwin ]; then
		rm -rf "cikti/mac/Arı Oyunu.app"
		ditto -x -k "$dosya" cikti/mac
	fi
	if [ "$hedef" = web ]; then
		veri="${XDG_DATA_HOME:-$HOME/.local/share}/godot"
		[ "$(uname)" = Darwin ] && veri="$HOME/Library/Application Support/Godot"
		surum=$("$GODOT" --version | sed -E 's/^([0-9.]+[a-z0-9]+).*/\1/')
		python3 arac/web/paketle.py "$dosya" "$veri/export_templates/$surum" cikti/web
	else
		ls -lh "$dosya" | awk -v d="$dosya" '{print d "  " $5}'
	fi
done
