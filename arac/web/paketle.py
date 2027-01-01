#!/usr/bin/env python3
"""Oyunun web sitesini kurar. Çıkan klasör olduğu gibi yayınlanır; sunucunun özel bir ayarı olması gerekmez.

    paketle.py <oyun.pck> <Godot dışa aktarma şablonlarının klasörü> <site klasörü>

GitHub Pages tek dosyada 100 MB'tan fazlasını kabul etmez ve .pck dosyalarını sıkıştırmadan yollar. Bu yüzden oyun ile motor
16 MB'lık parçalara bölünür, her parça ayrıca sıkıştırılır; sayfa (sayfa.js) onları indirip birleştirir. Parçaların adı
içeriklerinden gelir: yeni sürümde yalnızca değişen parçalar yeniden iner.

Motorun iki türü de siteye konur: iş parçacıklı olan asıl, öteki tarayıcı ona izin vermezse yedek. İkisi de yama.py'den geçer.
"""
import gzip
import hashlib
import json
import shutil
import sys
import zipfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

BURASI = Path(__file__).resolve().parent
sys.path.insert(0, str(BURASI))
import yama  # noqa: E402

BLOK = 16 << 20
MOTORLAR = {"cok": "web_release.zip", "tek": "web_nothreads_release.zip"}
# Sayfaya konma sırası: ilk üçü motorun çizim çağrılarını sarar, motordan önce hazır olmalı.
BETIKLER = ["tampon.js", "durum.js", "programlar.js", "sayfa.js"]


def kimlik(veri: bytes) -> str:
    return hashlib.sha256(veri).hexdigest()[:12]


def parcala(veri: bytes, klasor: Path, isciler: ThreadPoolExecutor) -> list:
    def yaz(bas: int) -> list:
        sikismis = gzip.compress(veri[bas:bas + BLOK], 9, mtime=0)
        ad = kimlik(sikismis) + ".bin"
        (klasor / ad).write_bytes(sikismis)
        return [ad, len(sikismis)]
    return list(isciler.map(yaz, range(0, len(veri), BLOK)))


def motoru_kur(tur: str, sablon: Path, site: Path, isciler: ThreadPoolExecutor) -> dict:
    with zipfile.ZipFile(sablon / MOTORLAR[tur]) as z:
        dosyalar = {ad: z.read("godot." + ad) for ad in ["js", "wasm", "audio.worklet.js", "audio.position.worklet.js"]}
    wasm = bytearray(dosyalar.pop("wasm"))
    yama.yamala(wasm)
    yol = f"motor/{tur}-{kimlik(wasm + dosyalar['js'])}/motor"
    (site / yol).parent.mkdir(parents=True)
    for ad, icerik in dosyalar.items():
        (site / f"{yol}.{ad}").write_bytes(icerik)
    return {"yol": yol, "parcalar": parcala(bytes(wasm), site / "veri", isciler)}


def kur(pck: Path, sablon: Path, site: Path) -> None:
    shutil.rmtree(site, ignore_errors=True)
    (site / "veri").mkdir(parents=True)
    oyun = pck.read_bytes()
    with ThreadPoolExecutor() as isciler:
        bildirim = {
            "blok": BLOK,
            "oyun": {"boy": len(oyun), "parcalar": parcala(oyun, site / "veri", isciler)},
            "motor": {tur: motoru_kur(tur, sablon, site, isciler) for tur in MOTORLAR},
        }
    betik = "const BILDIRIM = " + json.dumps(bildirim, separators=(",", ":")) + ";\n" + "\n".join((BURASI / ad).read_text("utf-8") for ad in BETIKLER)
    if "</script" in betik:
        sys.exit("paketle: betiklerde </script geçiyor, sayfa bozulur")
    (site / "index.html").write_text((BURASI / "sayfa.html").read_text("utf-8").replace("/*BETIKLER*/", betik), "utf-8")
    for ad in ["isci.js", "arka.webp", "simge.webp"]:
        shutil.copyfile(BURASI / ad, site / ad)
    yazi = BURASI.parents[1] / "arayuz/yazi"
    shutil.copyfile(yazi / "Baloo2.ttf", site / "Baloo2.ttf")
    (site / "lisanslar.txt").write_text((BURASI / "lisanslar.txt").read_text("utf-8") + (yazi / "OFL.txt").read_text("utf-8"), "utf-8-sig")
    (site / ".nojekyll").touch()          # GitHub Pages dosyaları olduğu gibi sunsun

    iner = sum(boy for _, boy in bildirim["oyun"]["parcalar"] + bildirim["motor"]["cok"]["parcalar"])
    tamami = sum(d.stat().st_size for d in site.rglob("*") if d.is_file())
    print(f"{site}: oyuncu {iner / 1048576:.0f} MB indirir, sitenin tamamı {tamami / 1048576:.0f} MB")


if __name__ == "__main__":
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    kur(*map(Path, sys.argv[1:]))
