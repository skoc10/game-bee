#!/bin/bash
# Web paketini GitHub Pages'te herkese açar.   arac/yayinla.sh ["yayın notu"]
# Önce arac/paket.sh web. cikti/web klasörü gh-pages dalına tek commit olarak gider; dal her yayında baştan yazılır, yoksa her
# sürümün iki yüz megabaytı depoda birikir. Pages kapalıysa açılır. Gereken: gh (giriş yapılmış).
set -euo pipefail
cd "$(dirname "$0")/.."
if [ ! -s cikti/web/index.html ]; then
	echo "Önce web paketini çıkarın: arac/paket.sh web" >&2
	exit 1
fi
adres=$(git remote get-url origin)
depo=$(gh repo view "$adres" --json nameWithOwner --jq .nameWithOwner)
gecici=$(mktemp -d)
trap 'rm -rf "$gecici"' EXIT

# Ayrı bir depo: bu deponun Git LFS kuralları oraya uygulanmasın. GitHub Pages LFS'teki dosyaları sunmaz.
yayin() { git --git-dir="$gecici" --work-tree=cikti/web -c core.autocrlf=false -c core.compression=0 "$@"; }
yayin init --quiet --initial-branch=gh-pages
yayin add --all --force
yayin -c "user.name=$(git config user.name)" -c "user.email=$(git config user.email)" commit --quiet -m "Web sürümü ($(git rev-parse --short HEAD))" ${1:+-m "$1"}
yayin push --force "$adres" gh-pages

if ! gh api "repos/$depo/pages" >/dev/null 2>&1; then
	gh api --method POST "repos/$depo/pages" -f build_type=legacy -f "source[branch]=gh-pages" -f "source[path]=/" >/dev/null
fi
site=$(gh api "repos/$depo/pages" --jq .html_url)
surum=$(yayin rev-parse gh-pages)
echo "Gönderildi, GitHub siteyi hazırlıyor (birkaç dakika)."
for _ in $(seq 60); do
	sleep 10
	durum=$(gh api "repos/$depo/pages/builds/latest" --jq '.commit + " " + .status' 2>/dev/null || true)
	case $durum in
		"$surum built") echo "Yayında: $site"; exit 0 ;;
		"$surum errored") echo "GitHub siteyi hazırlayamadı: depo sayfasındaki Actions sekmesine bakın." >&2; exit 1 ;;
	esac
done
echo "Hâlâ hazırlanıyor. Bitince adres: $site"
