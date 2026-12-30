"""Maden'in eşyaları: barikat, iskele, kopuk ray, mıknatıs ve renkli ampul. Ölçüler metredir, önleri -Y'dir."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mekan import *


def seritli(ad, c, b, don=None, dilim=7):
    """Kırmızı beyaz boyalı buz çubuğu."""
    M = Matrix.Translation(c) @ (don if don else Matrix()); w = b[0] / dilim
    for q in range(dilim): donustur(kutu(ad, (-b[0] / 2 + w * (q + .5), 0, 0), (w + .004, b[1], b[2]), "pas_kirmizi" if q % 2 == 0 else "pas_beyaz", .0 if 0 < q < dilim - 1 else .05), M)


def barikat():
    """Tek rayı kapatan engel; tepesinde uyarı lambası yanar."""
    basla(91)
    for s, _ in YANLAR:
        for y in (-1, 1): tahta("ayak", (s * 1.05, y * .34, .95), (.20, .20, 2.05), "ahsap_koyu", don=Matrix.Rotation(y * math.radians(19), 4, "X"))
    seritli("ust", (0, 0, 1.62), (2.9, .16, .46)); seritli("alt", (0, -.10, .88), (2.8, .16, .40), Matrix.Rotation(math.radians(-7), 4, "Y"))
    seritli("capraz", (0, .16, 1.22), (2.9, .12, .30), Matrix.Rotation(math.radians(20), 4, "Y"))
    for s, _ in YANLAR:
        boru("duy", [(s * 1.12, 0, 1.82), (s * 1.12, 0, 2.00)], [.15, .13], 18, "siyah_metal", yukari=DIK); elips("lamba", (s * 1.12, 0, 2.16), (.19, .19, .23), 22, 14, "lamba_kirmizi", eksen="Z")
        for z in (.88, 1.62): elips("civi", (s * 1.10, -.12, z), (.06, .05, .06), 12, 8, "pirinc")
    bitir("barikat")


def iskele():
    """Boşluğun üstünden geçen rayları taşıyan kibrit ayak: 9 m yüksek, üstü üç raya yeter. Üst üste konabilir."""
    basla(92); H = 9.0
    for y in (-.75, .75):
        for x0, x1 in ((-6.0, -4.3), (-2.1, -1.5), (2.1, 1.5), (6.0, 4.3)): d = Vector((x1 - x0, 0, H)); tahta("dikme", ((x0 + x1) / 2, y, -H / 2), (.44, .44, d.length), "kibrit", don=Matrix.Rotation(math.atan2(x1 - x0, H), 4, "Y"))
        for z in (-.5, -4.7, -8.5): tahta("yatay", (0, y + math.copysign(.30, y), z), (10.0 + .38 * -z, .24, .50), "ahsap_acik")
        for z0, z1 in ((-.6, -4.6), (-4.8, -8.4)):
            for s in (-1, 1): a = Vector((s * 4.6, 0, z0)); b = Vector((-s * 5.0, 0, z1)); d = b - a; tahta("capraz", ((a + b) / 2) + Vector((0, y + math.copysign(.10, y) * s, 0)), (d.length, .18, .34), "ahsap_koyu", don=Matrix.Rotation(-math.atan2(d.z, d.x), 4, "Y"))
    for x in (-4.4, -1.6, 1.6, 4.4): tahta("bag", (x, 0, -.5), (.34, 2.1, .34), "ahsap_koyu"); tahta("bag", (x * 1.18, 0, -4.7), (.30, 2.0, .30), "ahsap_koyu")
    tahta("bas", (0, 0, -.12), (10.6, 1.9, .34), "ahsap_acik")
    for x in (-4.3, 4.3):
        for y in (-.75, .75): boru("ip", [(x + .36 * math.cos(a), y + .36 * math.sin(a), -.62 + .30 * i / 64) for i, a in enumerate([2 * math.pi * k / 16 for k in range(65)])], [.055] * 65, 8, "ip")
    bitir("iskele")


def kopuk_ray():
    """Rayın koptuğu yer: demirler yukarı kıvrılmış, son travers sarkıyor. Kopuk ucu -Y'dedir."""
    basla(93)
    for q in range(3): tahta(f"t{q}", (random.uniform(-.06, .06), 1.6 - 1.0 * q, .06 - .05 * q * q), (2.3, .34, .16), "ahsap_koyu", don=Matrix.Rotation(math.radians((0, 5, -14)[q]), 4, "Z") @ Matrix.Rotation(math.radians((0, 0, 12)[q]), 4, "Y"))
    for s, _ in YANLAR:
        P = catmull([(s * .70, 2.1, .25), (s * .70, .8, .25), (s * .72, -.2, .30), (s * (.80 + .06 * s), -1.0, .62), (s * (.98 + .1 * s), -1.45, 1.25 + .25 * s)], 26)
        boru("ray", P, [(.045, .07)] * 27, 8, "pas_gri"); boru("ust", [p + Vector((0, 0, .09)) for p in P], [(.065, .032)] * 27, 8, "celik")
    bitir("kopuk_ray")


def miknatis():
    """Hurdalığın vincinden sarkan dev at nalı mıknatıs. Asıldığı yer başlangıç noktasıdır; ağzı aşağı bakar."""
    basla(94); K = 7.0; R = 1.35
    for i in range(15):
        z = -.22 - i * .44; M = Matrix.Translation((0, 0, z)) @ Matrix.Rotation(math.pi / 2 * (i % 2), 4, "Z"); donustur(boru("halka", [(.16 * math.cos(a), 0, .29 * math.sin(a)) for a in [2 * math.pi * k / 26 for k in range(27)]], [.062] * 27, 10, "demir_dovme", yukari=(0, 1, 0)), M)
    boru("mapa", [(.20 * math.cos(a), 0, -K + .12 + .24 * math.sin(a)) for a in [2 * math.pi * k / 26 for k in range(27)]], [.085] * 27, 12, "pirinc", yukari=(0, 1, 0)); boru("taban", [(0, 0, -K - .02), (0, 0, -K - .20)], [.42, .60], 28, "pirinc", yukari=DIK)
    yay = [Vector((R * math.cos(a), 0, -K - 1.72 + R * math.sin(a))) for a in [math.pi * k / 30 for k in range(31)]]; ust = [Vector((R, 0, -K - 1.72 - .95 + .95 * k / 6)) for k in range(6)]; alt = [Vector((-R, 0, -K - 1.72 - .95 * (k + 1) / 6)) for k in range(6)]
    boru("nal", ust + yay + alt, [(.46, .46)] * 43, 4, "pas_kirmizi", yukari=(0, 1, 0), sekil=lambda t, a: 1.25)
    for s in (-1, 1): boru("uc", [(s * R, 0, -K - 1.72 - .95 - .72 * k / 3) for k in range(4)], [(.46, .46)] * 4, 4, "celik", yukari=(0, 1, 0), sekil=lambda t, a: 1.25)
    bitir("miknatis")


def noel_ampulu():
    """Tüneli aydınlatan ip ampulü: duy ve renkli cam. Rengi oyunda verilir."""
    basla(95); parca("duy", None); boru("d", [(0, 0, z) for z in (.02, .0, -.16, -.18)], [.045, .085, .10, .08], 16, "plastik_yesil", yukari=DIK); boru("kanca", [(0, 0, .0), (0, 0, .07)], [.03, .03], 8, "plastik_yesil", yukari=DIK)
    parca("cam", None); boru("c", [(0, 0, z) for z in (-.16, -.20, -.27, -.36, -.45, -.52, -.57, -.60)], [.075, .10, .135, .14, .11, .07, .035, .004], 18, "ampul_cam", yukari=DIK); bitir("noel_ampulu")


def dev_kostebek():
    """Tünellerin sahibi: kayıp gözlükleri burnunun ucuna takmış, bir kulağına yüzük geçirmiş dev köstebek.

    Oyunda altı kat büyütülür. Baş ve kollar kendi eklemlerinde döner."""
    basla(96); TUY = (.185, .128, .155); ACIK = (.46, .33, .31)
    def tuy(uzun): return lambda t, a, p: (*[x * (1 - k) + y * k for x, y, k in zip(TUY, ACIK, [yum(.05, -.75, p.z / max(.2, p.length)) * .8] * 3)], uzun)
    def kapsul(ad, P, r, uzun, n=40):
        hat = catmull(P, n); return boru(ad, hat, [ara(r, i / n) if not isinstance(r[0], tuple) else tuple(ara([q[k] for q in r], i / n) for k in (0, 1)) for i in range(n + 1)], 72, "kurk_dev", renkf=tuy(uzun))
    govde = kapsul("kurk_govde", [(0, 2.6, -.10), (0, 1.9, .02), (0, 1.0, .06), (0, .2, .02), (0, -.35, -.02)], [(.42, .36), (.88, .80), (.98, .90), (.84, .78), (.52, .50)], .95, 56)
    BOYUN = (0, -.15, .02); L = []; U = []
    bas = bagla(kapsul("kurk_bas", [(0, .15, .04), (0, -.35, .09), (0, -.80, .05), (0, -1.15, -.03), (0, -1.40, -.06)], [(.50, .46), (.66, .60), (.52, .46), (.30, .26), (.165, .15)], .62, 48), BOYUN, govde)
    # pembe burun, kesici dişler, bıyıklar
    L.append(elips("burun", (0, -1.50, -.02), (.205, .135, .155), 36, 24, "burun")); [L.append(elips("delik", (s * .085, -1.615, .005), (.040, .030, .046), 14, 10, "goz_bebek")) for s in (1, -1)]
    L.append(elips("cene", (0, -1.24, -.30), (.150, .20, .075), 28, 18, "burun"))
    for s in (1, -1):
        L.append(kutu("dis", (s * .062, -1.40, -.255), (.110, .055, .23), "plastik_beyaz", .022, Matrix.Rotation(math.radians(8), 4, "X")))
        for q in range(5): b = Vector((s * .15, -1.33 + .02 * q, -.06 - .028 * q)); L.append(boru("biyik", catmull([b, b + Vector((s * .30, -.05 + .05 * q, .09 - .05 * q)), b + Vector((s * .66, .06 + .07 * q, .06 - .10 * q))], 10), [.0085 * (1 - i / 11) + .001 for i in range(11)], 6, "kitin"))
    # yuvarlak gözlük: mercekleri şişe dibi gibi kalın, arkasında minicik gözler
    for s in (1, -1):
        M = Matrix.Translation((s * .235, -1.06, .375)) @ Matrix.Rotation(math.radians(-32), 4, "X") @ Matrix.Rotation(s * math.radians(13), 4, "Z")
        L.append(donustur(boru("cerceve", [(.215 * math.cos(a), 0, .215 * math.sin(a)) for a in [2 * math.pi * k / 48 for k in range(49)]], [.026] * 49, 12, "pirinc", yukari=(0, 1, 0)), M)); L.append(donustur(elips("mercek", (0, 0, 0), (.200, .060, .200), 34, 20, "cam_ince"), M))
        L.append(donustur(elips("goz", (0, .070, 0), (.165, .10, .165), 28, 18, "goz_ak"), M)); L.append(donustur(elips("bebek", (-s * .030, -.020, -.020), (.070, .024, .082), 20, 14, "goz_bebek"), M)); L.append(donustur(elips("pirilti", (.004, -.042, .018), (.020, .010, .020), 10, 8, "goz_ak"), M))
        # uyurken görünen göz kapağı ve kirpik çizgisi
        U.append(donustur(elips("kapak", (0, .052, 0), (.174, .112, .174), 28, 18, "burun"), M)); U.append(donustur(boru("kirpik", catmull([(x, -.066 + .9 * x * x, -.012 - .052 * (1 - (x / .125) ** 2)) for x in (-.125, -.07, 0, .07, .125)], 18), [.011] * 19, 8, "kitin"), M))
        L.append(boru("sap", catmull([(s * .43, -.97, .37), (s * .60, -.72, .33), (s * .66, -.42, .24)], 14), [.020] * 15, 8, "pirinc"))
    L.append(boru("kopru", catmull([(-.045, -1.075, .385), (0, -1.11, .425), (.045, -1.075, .385)], 10), [.022] * 11, 8, "pirinc"))
    L.append(boru("yuzuk", [(.635 + .115 * math.cos(a), -.30, .02 + .115 * math.sin(a)) for a in [2 * math.pi * k / 40 for k in range(41)]], [.026] * 41, 12, "altin_parlak", yukari=(0, 1, 0))); L.append(elips("tas", (.635, -.30, -.125), (.050, .050, .058), 8, 6, "camtop"))
    bagla(birlestir("bas_yuz", L), BOYUN, bas); bagla(birlestir("bas_uyku", U), BOYUN, bas)
    # kürek gibi ön ayaklar
    for s, yan in YANLAR:
        omuz = (s * .62, .30, -.10); kol = bagla(kapsul(f"kurk_kol_{yan}", [(s * .52, .42, -.05), (s * .84, .10, -.16), (s * 1.02, -.34, -.26), (s * 1.05, -.62, -.30)], [(.30, .30), (.33, .32), (.25, .23), (.17, .13)], .5, 26), omuz, govde); P = []
        P.append(elips("aya", (s * 1.06, -.80, -.32), (.255, .275, .105), 36, 22, "burun"))
        for q in range(5):
            a = math.radians(-46 + 23 * q); d = Vector((math.sin(a) * .9, -math.cos(a), 0)); k = Vector((s * 1.06, -.80, -.32)) + Vector((d.x * .20, d.y * .22, 0)); P.append(elips("parmak", k, (.075, .085, .070), 18, 12, "burun"))
            P.append(boru("tirnak", catmull([k, k + d * .24 + Vector((0, 0, .035)), k + d * .50 + Vector((0, 0, -.06 ))], 14), [(.050 * (1 - (i / 14) ** 1.6) + .003, .036 * (1 - (i / 14) ** 1.6) + .003) for i in range(15)], 12, "tirnak"))
        bagla(birlestir(f"pence_{yan}", P), (s * 1.05, -.62, -.30), kol)
    disa(os.path.join(cikis, "kostebek_dev.glb"))


if __name__ == "__main__":
    for is_ in (barikat, iskele, kopuk_ray, miknatis, noel_ampulu, dev_kostebek):
        if not os.environ.get("ESYA") or is_.__name__ in os.environ["ESYA"].split(","): is_()
