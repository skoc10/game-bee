#!/bin/bash
# Web paketini GitHub Pages'te herkese açar.   arac/yayinla.sh ["yayın notu"]
# Önce arac/paket.sh web. cikti/web klasörü gh-pages dalına tek commit olarak gider; dal her yayında baştan yazılır, yoksa her
# sürümün iki yüz megabaytı depoda birikir. Pages kapalıysa açılır. Gereken: gh (giriş yapılmış).
# Büyük dosyalar önce geçici bir dala teker teker yüklenir, çünkü yavaş bağlantıda uzun süren gönderim yarıda kesiliyor. Betik
# yarıda kalırsa yeniden çalıştırın, kaldığı yerden sürer. Yayındaki sürümde zaten duran dosyalar yeniden yüklenmez.
set -euo pipefail
cd "$(dirname "$0")/.."
if [ ! -s cikti/web/index.html ]; then
	echo "Önce web paketini çıkarın: arac/paket.sh web" >&2
	exit 1
fi
adres=$(git remote get-url origin)
depo=$(gh repo view "$adres" --json nameWithOwner --jq .nameWithOwner)
hesap=$(gh api user --jq .login)
posta=$(gh api user --jq '"\(.id)+\(.login)@users.noreply.github.com"')      # site herkese açık: gerçek e-posta yazılmaz
yukleme=gh-pages-yukleme
gecici=$(mktemp -d)
trap 'rm -rf "$gecici"' EXIT

# Ayrı bir depo: bu deponun Git LFS kuralları oraya uygulanmasın. GitHub Pages LFS'teki dosyaları sunmaz.
yayin() {
	git --git-dir="$gecici" --work-tree=cikti/web -c core.autocrlf=false -c core.compression=0 -c pack.window=0 \
		-c "user.name=$hesap" -c "user.email=$posta" "$@"
}
gonder() {
	local deneme
	for deneme in 1 2 3 4 5 6; do
		if yayin push --quiet --force origin "$1" </dev/null 2>"$gecici/ileti"; then return 0; fi
		cat "$gecici/ileti" >&2
		echo "Gönderim kesildi, yeniden deneniyor ($deneme)." >&2
		sleep 5
	done
	return 1
}
yayin init --quiet --initial-branch=yukleme
yayin remote add origin "$adres"
# Ana dalın son commit'i, geçmişi ve dosyaları olmadan: git, birbirinden türemeyen iki commit'in ortak dosyalarını yalnızca böyle
# sığ bir depoda ayıklar. Bu satır olmazsa her parçayla birlikte öncekiler de baştan gider.
yayin fetch --quiet --depth=1 --filter=blob:none origin HEAD

# GitHub'da duran dosyaların yalnızca listesi iner: yayındaki sürümünki, bir de yarıda kalmış yüklemeninki.
for dal in gh-pages "$yukleme"; do
	yayin fetch --quiet --depth=1 --filter=blob:none origin "+refs/heads/$dal:refs/remotes/origin/$dal" 2>/dev/null || continue
	yayin ls-tree -r "origin/$dal" >>"$gecici/olanlar"
done
touch "$gecici/olanlar"

find cikti/web -type f -size +1024k | sort >"$gecici/buyukler"
toplam=$(wc -l <"$gecici/buyukler" | tr -d ' ')
sira=0
while read -r dosya; do
	sira=$((sira + 1))
	yol=${dosya#cikti/web/}
	yayin add --force -- "$yol"
	if grep -q "$(yayin rev-parse ":$yol")" "$gecici/olanlar"; then continue; fi
	agac=$(yayin write-tree)
	parca=$(yayin commit-tree "$agac" -m "Yükleniyor")
	gonder "$parca:refs/heads/$yukleme"
	echo "Yüklendi: $sira/$toplam"
done <"$gecici/buyukler"

yayin add --all --force
agac=$(yayin write-tree)
surum=$(yayin commit-tree "$agac" -m "Web sürümü ($(git rev-parse --short HEAD))" ${1:+-m "$1"})
gonder "$surum:refs/heads/gh-pages"
yayin push --quiet origin --delete "$yukleme" 2>/dev/null || true

if ! gh api "repos/$depo/pages" >/dev/null 2>&1; then
	gh api --method POST "repos/$depo/pages" -f build_type=legacy -f "source[branch]=gh-pages" -f "source[path]=/" >/dev/null
fi
site=$(gh api "repos/$depo/pages" --jq .html_url)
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
