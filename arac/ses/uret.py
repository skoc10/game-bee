"""Sesleri ve müzikleri üretip ses/ klasörüne yazar. Blender'ın içinde çalışır (numpy ve OGG yazımı onda var).

    arac/ses/uret.sh              hepsi
    arac/ses/uret.sh bop vurus    yalnızca adı böyle başlayanlar
"""
import sys, os
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import temel, efekt, muzik

arg = sys.argv[sys.argv.index("--") + 1:]; klasor = arg[0]; sira, kac = map(int, arg[1].split("/")); secilen = arg[2:]
uyar = lambda ad: not secilen or any(ad == s or ad.startswith(s) for s in secilen)
isler = [("m", ad) for ad in muzik.PARCALAR if uyar(ad)] + [("e", ad) for ad in efekt.SESLER if uyar(ad)]
for i, (tur, ad) in enumerate(isler):
    if i % kac != sira: continue
    temel.tohumla(ad)
    if tur == "e":
        is_, no, tepe, dongulu = efekt.SESLER[ad]; temel.yaz(klasor, ad, is_(no), tepe, dongulu)
    else:
        x = muzik.PARCALAR[ad](); temel.yaz(klasor, ad, x, min(.95, abs(x).max()), ad != "muzik_zafer")
