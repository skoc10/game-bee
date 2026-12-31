#!/bin/bash
# Paketleri çıkarır: cikti/mac/Arı Oyunu.app (gönderilecek hâli Ari Oyunu.zip) ve cikti/windows/Ari Oyunu.exe.   arac/paket.sh [mac|windows]
# Godot penceresi yarım dakika açılır, kapatmayın: ekransız (--headless) dışa aktarma çizim programlarını pakete koymaz, ilk açılış uzar.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
gunluk=$(mktemp)
trap 'rm -f "$gunluk"' EXIT
for hedef in ${1:-mac windows}; do
	case $hedef in
		mac) ad=Mac; dosya="cikti/mac/Ari Oyunu.zip" ;;
		windows) ad=Windows; dosya="cikti/windows/Ari Oyunu.exe" ;;
		*) echo "Bilinmeyen hedef: $hedef (mac ya da windows)" >&2; exit 2 ;;
	esac
	mkdir -p "cikti/$hedef"
	touch cikti/.gdignore
	rm -rf .godot/exported       # önceki dışa aktarmanın çıktısı karışırsa çizim programları eksik kalır, yarım kalmışsa oyun açılışta çöker
	rm -f "$dosya"
	if ! "$GODOT" --path . --export-release "$ad" "$dosya" >"$gunluk" 2>&1 || [ ! -s "$dosya" ]; then
		grep -E "ERROR|WARNING" "$gunluk" | sort | uniq -c >&2 || true
		rm -f "$dosya"
		echo "$ad paketi çıkmadı." >&2
		exit 1
	fi
	grep -E "ERROR|WARNING" "$gunluk" | sort | uniq -c || true
	if [ "$hedef" = mac ] && [ "$(uname)" = Darwin ]; then
		rm -rf "cikti/mac/Arı Oyunu.app"
		ditto -x -k "$dosya" cikti/mac
	fi
	ls -lh "$dosya" | awk -v d="$dosya" '{print d "  " $5}'
done
