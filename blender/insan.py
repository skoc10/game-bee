"""İnsan karakterler: kahraman, ablası, demirci ve kameramanlar. Hepsi aynı iskeleti paylaşır.

Uzuvlar düz sarkan duruşta ve kendi eklemlerinin etrafında modellenir.
Duruşu ve hareketi Godot'da kahraman/beden.gd verir; parça adları orada kullanılır.
"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ortak import *

# gövdenin sabit noktaları
KALCA = Vector((0, .02, .50)); BEL = Vector((0, .017, .535)); GOGUS = Vector((0, -.05, .80))
BOYUN = Vector((0, -.09, .905)); BAS = Vector((0, -.115, 1.075))
# uzuv boyları
UST_BACAK, ALT_BACAK, BILEK = .235, .235, .100
UST_KOL, ALT_KOL, AVUC = .235, .215, .045
DIK = (0, 1, 0)
YANLAR = ((1, "sol"), (-1, "sag"))
N = 44; KEMER = 15
# elin içindeki eksenler: silahın +X'i öne, keskin ağzı (-Y) aşağı bakar
TUTUS = Matrix(((0, 0, -1), (-1, 0, 0), (0, 1, 0))).to_4x4()

KAHRAMAN = dict(kilo=1.0, kol=1.0, bacak=1.0, etek="tunik", atki=True, kanat=True, makas=True, sac="kisa", sapka="palamut", sakal=None, gozluk=False, agiz=False, kas=1.0, ten_yuz=1.0,
    mat=dict(tunik="tunik", tunik_ic="tunik_ic", pantolon="pantolon", deri="deri", deri_acik="deri_acik", eldiven="eldiven", ten="ten", sac="sac", ip="ip", taban="taban", goz_renk="goz_renk"))


def dikey(z0, z1, n, x=0.0, y=0.0):
    return [(x, y, z0 + (z1 - z0) * i / n) for i in range(n + 1)]


def halka(merkez, rx, ry, dalga=.003, n=19):
    return [(merkez[0] + rx * math.cos(q * 2 * math.pi / (n - 1)), merkez[1] + ry * math.sin(q * 2 * math.pi / (n - 1)), merkez[2] + dalga * math.sin(q)) for q in range(n)]


hat = catmull([KALCA + Vector((0, .015, -.20)), KALCA + Vector((0, .01, -.08)), KALCA + Vector((0, -.005, .04)), (KALCA + GOGUS) / 2, GOGUS,
               BOYUN + Vector((0, .01, -.035)), BOYUN], N)


def govde(A, M):
    k = A["kilo"]; gobek = A.get("gobek", 0.0)
    en = [(ara([.235, .195, .150, .158, .178, .120, .070], i / N) * (1 + (k - 1) * (1 - yum(.75, 1, i / N))), ara([.205, .168, .122, .128, .138, .098, .066], i / N) * (1 + (k - 1 + gobek * math.exp(-((i / N - .45) / .22) ** 2)) * (1 - yum(.75, 1, i / N)))) for i in range(N + 1)]
    kivrim = lambda t, a: 1 + .070 * (1 - yum(0, .42, t)) * math.sin(9 * a + 1.3 * math.sin(2 * a)) + .018 * math.sin(5 * a + t * 16) * yum(.3, .5, t)
    parca("kalca", None, (0, 0, UST_BACAK + ALT_BACAK + BILEK))
    parca("etek", "kalca", (0, 0, 0), KALCA)
    if A["etek"] == "elbise":
        elbise()
    else:
        boru("t_etek", hat[:KEMER + 1], en[:KEMER + 1], 72, M["tunik"], yukari=DIK, kapak=False, uvy=(0, KEMER / N), sekil=lambda t, a: kivrim(t * KEMER / N, a))
        boru("t_astar", hat[:KEMER + 1], [(x * .93, z * .93) for x, z in en[:KEMER + 1]], 72, M["tunik_ic"], yukari=DIK, sekil=lambda t, a: kivrim(t * KEMER / N * .5, a))
    parca("govde", "kalca", BEL - KALCA, BEL)
    boru("t_ust", hat[KEMER - 1:], en[KEMER - 1:], 72, M["tunik"], yukari=DIK, kapak=False, uvy=((KEMER - 1) / N, 1), sekil=lambda t, a: kivrim((KEMER - 1 + t * (N - KEMER + 1)) / N, a))
    if A["etek"] != "elbise":
        for i in range(3):
            boru(f"kemer{i}", [BEL + Vector((.158 * k * math.cos(q * math.pi / 24), .130 * k * (1 + gobek * .8) * math.sin(q * math.pi / 24), .021 * i - .018 + .004 * math.sin(q * .9 + i))) for q in range(49)], [.0135] * 49, 10, M["ip"])
        boru("kese", [Vector(p) * 1 + Vector((.135 * (k - 1), 0, 0)) for p in catmull([(.135, .075, .555), (.150, .090, .50), (.152, .095, .445), (.148, .09, .405)], 16)], [ara([.018, .050, .060, .030], i / 16) for i in range(17)], 24, M["deri_acik"],
             sekil=lambda t, a: 1 + .05 * math.sin(7 * a) * (1 - t))
    return en


def elbise():
    """Taç yapraklarından iki katlı etek; her yaprak uçta dışa kıvrılır."""
    for kat, (adet, boy, acik, mat) in enumerate(((9, .345, .175, "petal_pembe"), (8, .235, .150, "petal_beyaz"))):
        for i in range(adet):
            a0 = 2 * math.pi * (i + .5 * kat) / adet; v = []; uv = []; f = []; A, B = 16, 10
            for q in range(A + 1):
                t = q / A; gen = (.55 + .62 * math.sin(math.pi * min(1, t * .92 + .10)) ** .8) * (1 if t < .97 else .72) * 2 * math.pi / adet * .72
                r = .128 + acik * (t ** .8) + .035 * max(0, t - .8) * 5 * .5; z = .555 - boy * t + .030 * max(0, t - .82) * 4
                for w in range(B + 1):
                    u = w / B * 2 - 1; a = a0 + u * gen; kiv = 1 + .05 * math.cos(u * math.pi) + .018 * math.sin(u * 9 + i)
                    v.append((math.cos(a) * r * kiv * 1.05, .017 + math.sin(a) * r * kiv * .95, z - .035 * t * u * u + .008 * kat)); uv.append((t, w / B))
            for q in range(A):
                for w in range(B): k = q * (B + 1) + w; f.append((k, k + 1, k + B + 2, k + B + 1))
            kalinlastir(nesne(f"yaprak{kat}{i}", v, f, uv, mat=mat, kaynak=False), .006)
    boru("etek_ic", hat[:KEMER + 1], [(ara([.20, .17, .135], i / KEMER), ara([.18, .15, .115], i / KEMER)) for i in range(KEMER + 1)], 48, "kumas_krem", yukari=DIK)


def bacaklar(A, M):
    b = A["bacak"]; pant = lambda i: 1 + .055 * math.sin(i * 1.25) + .03 * math.sin(i * 2.7)
    for s, yan in YANLAR:
        parca(f"bacak_ust_{yan}", "kalca", (s * .088 * (1 + (A["kilo"] - 1) * .5), 0, 0))
        elips("kalca_top", (0, 0, 0), (.106 * b, .106 * b, .100 * b), 28, 18, M["pantolon"], eksen="Z")
        boru("uyluk", dikey(0, -UST_BACAK, 17), [ara([.106, .110, .098], i / 17) * pant(i + s) * b for i in range(18)], 28, M["pantolon"], yukari=DIK, uvy=(0, .5), sekil=lambda t, a: 1 + .035 * math.sin(3 * a + t * 5))
        parca(f"bacak_alt_{yan}", f"bacak_ust_{yan}", (0, 0, -UST_BACAK))
        elips("diz", (0, 0, 0), (.097 * b, .099 * b, .097 * b), 28, 18, M["pantolon"], eksen="Z")
        boru("baldir", dikey(0, -.19, 15), [ara([.097, .096, .086], i / 15) * pant(i + 3 * s) * b for i in range(16)], 28, M["pantolon"], yukari=DIK, uvy=(.5, 1), sekil=lambda t, a: 1 + .035 * math.sin(3 * a + 5 + t * 5))
        boru("konc", dikey(-.165, -.295, 10), [(.092 - .0016 * i) * b for i in range(11)], 28, M["deri"], yukari=DIK)
        boru("konc_kivrim", dikey(-.148, -.192, 3), [.090 * b, .108 * b, .108 * b, .092 * b], 28, M["deri_acik"], yukari=DIK)
        for k in range(3): boru(f"bilek_ip{k}", halka((0, 0, -.252 + .018 * k), .090 * b, .090 * b), [.0075] * 19, 8, M["ip"])
        parca(f"ayak_{yan}", f"bacak_alt_{yan}", (0, 0, -ALT_BACAK))
        boru("cizme", catmull([(0, .080, -.048), (0, .035, -.034), (0, -.045, -.030), (s * .012, -.125, -.044), (s * .018, -.190, -.056)], 20),
             [(ara([.045, .082, .086, .088, .045], i / 20), ara([.045, .066, .068, .052, .028], i / 20)) for i in range(21)], 26, M["deri"])
        boru("taban", catmull([(0, .090, -.088), (0, .035, -.088), (0, -.045, -.088), (s * .012, -.125, -.088), (s * .018, -.200, -.086)], 20),
             [(ara([.05, .088, .088, .094, .048], i / 20), .013) for i in range(21)], 22, M["taban"])


def makas():
    """Bıçak +X yönünde uzar, keskin ağzı -Y tarafındadır, parmak halkası -X'tedir."""
    L = [(-.05, -.022), (.03, -.030), (.10, -.044)]
    L += [(.12 + .86 * i / 12, -.046 + .040 * (i / 12) ** 1.5) for i in range(13)]
    L += [(.98 - .080 * i, -.006 + .046 * (i / 10) ** .8 + .012 * math.sin(math.pi * i / 10)) for i in range(1, 11)]
    L += [(.10, .034), (.03, .024), (-.05, .020)]
    delik = [(.105 + .0135 * math.cos(q * math.pi / 8), -.004 + .0135 * math.sin(q * math.pi / 8)) for q in range(16)][::-1]
    agiz = [(.15 + .82 * i / 12, -.0555 + .0405 * (i / 12) ** 1.5) for i in range(13)] + [(.15 + .82 * i / 12, -.0405 + .034 * (i / 12) ** 1.5) for i in range(12, -1, -1)]
    return [
        yumusat_aci(egri("bicak", L, [delik], kalin=.012, pah=.0095, mat="celik", pahcoz=1), 32),
        egri("agiz", agiz, kalin=.0335, pah=.0004, mat="keskin", pahcoz=0),
        boru("sap", catmull([(-.02, 0, 0), (-.09, -.004, 0), (-.17, .006, 0), (-.245, .012, 0)], 14), [(.024, .018)] * 15, 16, "celik"),
        boru("sargi", [(-.035 - .150 * i / 48, -.001 + .008 * (i / 48), 0) for i in range(49)], [(.030 + .0045 * abs(math.sin(i * 1.18)), .025 + .0045 * abs(math.sin(i * 1.18))) for i in range(49)], 16, "kirmizi_ip"),
        boru("parmak_halkasi", [(-.325 + .088 * math.cos(q * math.pi / 20), .014 + .066 * math.sin(q * math.pi / 20), 0) for q in range(41)], [(.0185, .0215)] * 41, 16, "celik"),
        boru("vida", [(.105, -.004, -.030), (.105, -.004, -.026), (.105, -.004, .026), (.105, -.004, .030)], [.015, .021, .021, .015], 20, "pirinc", yukari=(1, 0, 0)),
    ]


def kollar(A, M):
    k = A["kol"]; ciplak = A.get("ciplak_kol", False); kolmat = M["ten"] if ciplak else M["tunik"]
    for s, yan in YANLAR:
        parca(f"kol_ust_{yan}", "govde", Vector((s * .148 * (1 + (A["kilo"] - 1) * .75), -.050, .842)) - BEL)
        elips("omuz", (0, 0, 0), (.084 * k, .084 * k, .080 * k), 28, 18, M["tunik"], eksen="Z")
        if ciplak: boru("kisa_kol", dikey(.02, -.085, 6), [.080 * k, .088 * k, .090 * k, .090 * k, .091 * k, .088 * k, .070 * k], 26, M["tunik"], yukari=DIK)
        sekil = (lambda t, a: 1 + .10 * math.sin(math.pi * min(1, t * 1.25)) * (1 if math.sin(a) < 0 else .5)) if ciplak else (lambda t, a: 1 + .03 * math.sin(4 * a + t * 11))
        boru("kol", dikey(0, -UST_KOL, 24), [ara([.080, .078, .072, .068, .066], i / 24) * k * (1 if ciplak else 1 + .05 * math.sin(i * 1.5)) for i in range(25)], 26, kolmat, yukari=DIK, sekil=sekil)
        parca(f"kol_alt_{yan}", f"kol_ust_{yan}", (0, 0, -UST_KOL))
        elips("dirsek", (0, 0, 0), (.066 * k, .066 * k, .066 * k), 26, 16, kolmat, eksen="Z")
        if ciplak:
            boru("onkol", dikey(-.0, -ALT_KOL - .01, 13), [ara([.066, .071, .058, .046], i / 13) * k for i in range(14)], 22, M["ten"], yukari=DIK)
            boru("bileklik", dikey(-.135, -.195, 5), [.050 * k, .060 * k, .061 * k, .060 * k, .058 * k, .046 * k], 24, M["deri"], yukari=DIK)
        else:
            boru("manset", dikey(.006, -.060, 5), [.062 * k, .078 * k, .081 * k, .080 * k, .076 * k, .056 * k], 26, M["tunik_ic"], yukari=DIK)
            boru("onkol", dikey(-.02, -ALT_KOL - .01, 13), [ara([.052, .049, .044, .046], i / 13) * k for i in range(14)], 22, M["onkol"] if "onkol" in M else M["deri"], yukari=DIK)
            for q in range(4): boru(f"kol_sargi{q}", halka((0, 0, -.095 - .025 * q), .050 * k, .050 * k), [.0085] * 19, 8, M["ip"])
        parca(f"el_{yan}", f"kol_alt_{yan}", (0, 0, -ALT_KOL))
        yer = Matrix.Translation((0, 0, -AVUC)) @ TUTUS; e = 1 + (k - 1) * .5
        donustur(elips("avuc", (0, 0, 0), (.058 * e, .050 * e, .047 * e), 24, 16, M["eldiven"]), yer)
        for q in range(4):
            px = (-.042 + .028 * q) * e
            donustur(boru(f"parmak{q}", [(px, .052 * e * math.cos(math.radians(-150 + 300 * i / 14)), .050 * e * math.sin(math.radians(-150 + 300 * i / 14))) for i in range(15)], [(.0165 + .002 * math.sin(i * .9)) * e for i in range(15)], 12, M["eldiven"], yukari=(1, 0, 0)), yer)
        if A["makas"]:
            parca(f"makas_{yan}", f"el_{yan}", (0, 0, -AVUC))
            for o in makas(): donustur(o, TUTUS @ Matrix.Translation((.105, 0, 0)))


def atki():
    parca("atki", "govde", BOYUN - BEL, BOYUN)
    boru("atki_alt", [BOYUN + Vector((.112 * math.cos(q * math.pi / 16), .100 * math.sin(q * math.pi / 16) + .005, .012 + .018 * math.sin(q * math.pi / 16 + .6))) for q in range(33)],
         [(.044 + .008 * math.sin(q * 1.7), .050 + .007 * math.sin(q * 2.3)) for q in range(33)], 20, "atki", sekil=lambda t, a: 1 + .06 * math.sin(5 * a + t * 30))
    boru("atki_ust", [BOYUN + Vector((.102 * math.cos(q * math.pi / 16), .096 * math.sin(q * math.pi / 16) + .002, .054 + .014 * math.sin(q * math.pi / 16 + 2.1))) for q in range(33)],
         [(.036 + .006 * math.sin(q * 1.4), .038) for q in range(33)], 18, "atki", sekil=lambda t, a: 1 + .06 * math.sin(5 * a + t * 24))
    elips("atki_dugum", BOYUN + Vector((.012, .128, .020)), (.044, .034, .046), 24, 16, "atki", eksen="Z")
    # iki uç düz şerittir; dalgalanmayı golgelendirici/atki.gdshader ile kahraman/atki.gd verir
    for no, yer, boy, gen in ((1, (.030, .140, .925), .86, .125), (2, (-.012, .140, .912), .62, .110)):
        parca(f"atki_uc{no}", "govde", Vector(yer) - BEL)
        A, B = 48, 10; v = []; uv = []; f = []
        for i in range(A + 1):
            w = gen * ara([.55, 1, 1.08, 1.0, .96], i / A)
            for j in range(B + 1): v.append(((j / B - .5) * w, i / A * boy, 0)); uv.append((i / A * 3.2, j / B))
        for i in range(A):
            for j in range(B): k = i * (B + 1) + j; f.append((k, k + 1, k + B + 2, k + B + 1))
        kalinlastir(nesne(f"serit{no}", v, f, uv, mat="atki_uc", kaynak=False), .011)


def kanatlar():
    for s, yan in YANLAR:
        for ad, L, W, kok, yon in (("on", .66, .30, (s * .040, .085, .815), (13, 27, -10)), ("arka", .46, .23, (s * .040, .090, .760), (20, -13, -6))):
            parca(f"kanat_{ad}_{yan}", "govde", Vector(kok) - BEL, kok)
            kanat(f"zar_{ad}_{yan}", L, W, kok, yon, s)


# ---------------------------------------------------------------- baş

def yuz(A, M):
    g = A["ten_yuz"]
    parca("bas", "govde", BOYUN - BEL, BOYUN)
    elips("kafa", BAS, (.150 * g, .158, .172), 40, 28, M["ten"], eksen="Z")
    if A["agiz"]:  # atkısı olmayanların çenesi ve yanakları görünür
        elips("cene", BAS + Vector((0, -.055, -.115)), (.098 * g, .092, .070), 28, 20, M["ten"], eksen="Z")
        for s, _ in YANLAR: elips(f"yanak{s}", BAS + Vector((s * .082 * g, -.108, -.066)), (.042, .036, .036), 20, 14, M["ten"])
    boru("ense", [BOYUN + Vector((0, 0, -.03)), BOYUN + Vector((0, 0, .04)), BAS + Vector((0, .01, -.10))], [.062 * A["kilo"] ** .5, .058 * A["kilo"] ** .5, .070], 24, M["ten"], yukari=DIK)
    b = A.get("burun", 1.0)
    elips("burun", BAS + Vector((0, -.160, -.052)), (.019 * b, .022 * b, .017 * b), 20, 14, M["ten"])
    for s, yan in YANLAR:
        boru(f"kulak{s}", catmull([(s * .140, -.105, 1.035), (s * .166, -.088, 1.05), (s * .186, -.066, 1.085), (s * .176, -.075, 1.125), (s * .146, -.10, 1.12)], 16),
             [(ara([.018, .026, .024, .022, .014], i / 16), ara([.012, .017, .015, .014, .010], i / 16)) for i in range(17)], 14, M["ten"])
        goz = BAS + Vector((s * .060, -.128, -.016)); don = Matrix.Rotation(math.radians(14 * s), 3, "Z")
        elips(f"goz_ak{s}", goz, (.043, .030, .050), 28, 20, "goz_ak", don=don)
        on = goz + don @ Vector((-s * .004, -.0215, -.002))
        elips(f"goz_renk{s}", on, (.027, .0125, .031), 24, 16, M["goz_renk"], don=don)
        elips(f"goz_bebek{s}", on + don @ Vector((0, -.0075, 0)), (.0145, .0075, .0175), 20, 14, "goz_bebek", don=don)
        elips(f"goz_isik{s}", on + don @ Vector((.009, -.0125, .012)), (.0062, .0040, .0068), 12, 8, "goz_ak", don=don)
        elips(f"goz_isik_alt{s}", on + don @ Vector((-.008, -.0112, -.011)), (.0034, .0024, .0036), 10, 7, "goz_ak", don=don)
    if A["agiz"]:
        parca("agiz", "bas", BAS + Vector((0, -.150, -.104)) - BOYUN, BAS + Vector((0, -.150, -.104)))
        P = [BAS + Vector((.040 * u, -.148 - .008 * (1 - u * u), -.104 + .012 * u * u)) for u in [q / 8 - 1 for q in range(17)]]
        boru("dudak", P, [.0045 + .0045 * math.sin(math.pi * q / 16) for q in range(17)], 12, "goz_bebek")
    # göz kapakları ve kaşlar oynar: duyguyu bunlar taşır
    for s, yan in YANLAR:
        goz = BAS + Vector((s * .060, -.128, -.016)); don = Matrix.Rotation(math.radians(14 * s), 3, "Z")
        parca(f"kapak_{yan}", "bas", goz - BOYUN, goz)
        kapak = elips("goz_kapak", goz, (.047, .036, .053), 28, 20, M["ten"], don=don)
        kes(kapak, goz + Vector((0, 0, .020)), (s * .20, 0, -1)); kalinlastir(kapak, .004, -1)
        if A.get("kirpik"):
            for q in range(5):
                a = math.radians(-34 + 17 * q) * s; d = don @ Vector((math.sin(a) * .046, -math.cos(a) * .034, .019)); u = don @ Vector((math.sin(a) * .060 + s * .006, -math.cos(a) * .050, .030 + .004 * q))
                boru(f"kirpik{q}", [goz + d, goz + (d + u) / 2 + Vector((0, 0, -.002)), goz + u], [.0028, .0022, .0006], 6, "goz_bebek", yukari=(0, 0, 1))
        kasn = BAS + Vector((s * .060, -.166, .046)); parca(f"kas_{yan}", "bas", kasn - BOYUN, kasn); kk = A["kas"]
        boru("kas", catmull([BAS + Vector((s * .020, -.168, .034)), BAS + Vector((s * .060, -.168, .050)), BAS + Vector((s * .106, -.138, .038))], 12),
             [(ara([.008, .0135, .004], i / 12) * kk, ara([.007, .010, .003], i / 12) * kk) for i in range(13)], 10, M["sac"])
    parca_don("bas")


def tutam(ad, P, en, kalin, mat, yukari, n=9):
    return boru(ad, catmull(P, n), [(en * (1 - (k / n) ** 1.7) + .0015, kalin * (1 - (k / n) ** 1.7) + .001) for k in range(n + 1)], 7, mat, yukari=yukari)


def sac(A, M):
    tur = A["sac"]; mat = M["sac"]
    if tur == "kisa":
        for i in range(176):
            a = math.radians(random.uniform(-52, 232)); y = random.uniform(0, 1)
            r0 = Vector((math.cos(a) * .150, math.sin(a) * .152, .055 - .075 * y + random.uniform(-.01, .01)))
            if r0.y < -.105: continue
            kisa = 1 - .45 * yum(-.02, -.10, r0.y)
            d = Vector((math.cos(a) * .05, math.sin(a) * .05 + .012, (-.085 - .035 * random.random()) * kisa)); q = Vector((random.uniform(-.018, .018), random.uniform(-.01, .022), 0))
            tutam(f"sac{i}", [BAS + r0 * .97, BAS + r0 * 1.05 + d * .35, BAS + r0 * 1.02 + d * .75 + q * .6, BAS + r0 * .98 + d * 1.08 + q + Vector((math.cos(a), math.sin(a), .4)) * .016], .021, .011, mat, (math.cos(a), math.sin(a), .1))
    elif tur == "orgu":
        # taranmış saç: tepeden ayrılıp arkada toplanan kalın tutamlar
        kes(elips("sac_kap", BAS + Vector((0, .012, .012)), (.164, .168, .180), 40, 28, mat, eksen="Z"), BAS + Vector((0, -.068, .070)), (0, -1, -.62))
        ense = BAS + Vector((0, .165, -.075))
        for i in range(74):
            a = math.radians(-64 + 308 * (i + .5) / 74); y0 = math.sin(a) * .150; x0 = math.cos(a) * .148
            tepe = BAS + Vector((x0 * .30, -.060 + .05 * math.sin(a), .176)); orta = BAS + Vector((x0 * 1.13, y0 * 1.10 + .012, .078 + .02 * math.sin(i * 2.3)))
            tutam(f"sac{i}", [tepe, orta, orta.lerp(ense, .55) + Vector((math.copysign(.030, x0), .018, -.020)), ense + Vector((random.uniform(-.02, .02), 0, random.uniform(-.02, .02)))], .024, .012, mat, (math.cos(a), math.sin(a), .4), 10)
        for s, _ in YANLAR:  # yüze düşen iki lüle
            tutam(f"lule{s}", [BAS + Vector((s * .110, -.098, .110)), BAS + Vector((s * .158, -.122, .045)), BAS + Vector((s * .160, -.112, -.045)), BAS + Vector((s * .148, -.128, -.105)), BAS + Vector((s * .166, -.120, -.150))], .020, .012, mat, (s, -.4, 0), 14)
        yol = catmull([ense, ense + Vector((0, .045, -.075)), ense + Vector((.012, .030, -.20)), ense + Vector((.030, .035, -.335)), ense + Vector((.045, .060, -.44))], 72)
        for tel in range(3):
            P = []; faz = tel * 2 * math.pi / 3
            for i, p in enumerate(yol):
                w = i / 72 * 2 * math.pi * 4.6 + faz; k = ara([.85, 1.05, .95, .55], i / 72); P.append(p + Vector((.026 * k * math.sin(w), .016 * k * math.sin(2 * w), 0)))
            boru(f"orgu{tel}", P, [ara([.027, .031, .028, .017], i / 72) for i in range(73)], 12, mat, yukari=DIK)
        boru("kurdele", halka(yol[-3], .030, .030, .002), [.012] * 19, 10, "kumas_kirmizi")
        for s in (-1, 1): donustur(elips(f"fiyonk{s}", (s * .036, 0, 0), (.036, .012, .022), 16, 10, "kumas_kirmizi"), Matrix.Translation(yol[-3] + Vector((0, .030, 0))) @ Matrix.Rotation(s * .35, 4, "Y"))
        for i in range(9): tutam(f"orgu_uc{i}", [yol[-1], yol[-1] + Vector((random.uniform(-.012, .012), .008, -.030)), yol[-1] + Vector((random.uniform(-.026, .026), .014, -.075))], .012, .008, mat, DIK, 5)
    elif tur == "kel":  # yanlarda kalan saç
        for i in range(86):
            a = math.radians(random.uniform(-26, 206)); z = random.uniform(-.055, .030)
            r0 = Vector((math.cos(a) * .152, math.sin(a) * .154, z)); d = Vector((math.cos(a) * .030, math.sin(a) * .030, -.045))
            tutam(f"sac{i}", [BAS + r0 * .97, BAS + r0 * 1.04 + d * .4, BAS + r0 * 1.02 + d], .016, .010, mat, (math.cos(a), math.sin(a), .1), 6)
    elif tur == "daginik":  # şapkanın altından fışkıran saç
        for i in range(120):
            a = math.radians(random.uniform(-46, 226)); r0 = Vector((math.cos(a) * .150, math.sin(a) * .152, random.uniform(-.03, .055)))
            if r0.y < -.10: continue
            d = Vector((math.cos(a) * .075, math.sin(a) * .075, random.uniform(-.060, .012))); q = Vector((random.uniform(-.02, .02), random.uniform(-.02, .02), .012))
            tutam(f"sac{i}", [BAS + r0 * .97, BAS + r0 * 1.04 + d * .5, BAS + r0 * 1.02 + d + q], .019, .010, mat, (math.cos(a), math.sin(a), .2), 6)


def sakal(tur, mat):
    if tur == "uzun":
        for i in range(150):
            a = math.radians(random.uniform(-168, -12)); t = random.uniform(0, 1); r0 = Vector((math.cos(a) * .138, math.sin(a) * .138 - .012, -.062 - .062 * t))
            boy = (.10 + .16 * (1 - abs(math.cos(a))) ** 1.2) * random.uniform(.75, 1.1); d = Vector((math.cos(a) * .02 - r0.x * .45, -.024, -boy)); q = Vector((random.uniform(-.018, .018), random.uniform(-.018, .01), 0))
            tutam(f"sakal{i}", [BAS + r0 * .95, BAS + r0 * 1.06 + d * .35, BAS + r0 * 1.02 + d * .75 + q * .5, BAS + r0 * .96 + d * 1.05 + q], .022, .013, mat, (math.cos(a), math.sin(a), .1), 8)
    for s, _ in YANLAR:  # bıyık
        k = 1.0 if tur != "burma" else .8
        P = [BAS + Vector((s * .004, -.172, -.074)), BAS + Vector((s * .036, -.180, -.084)), BAS + Vector((s * .074, -.160, -.100))]
        P += [BAS + Vector((s * .108, -.138, -.088)), BAS + Vector((s * .118, -.136, -.058))] if tur == "burma" else [BAS + Vector((s * .100, -.138, -.140))]
        boru(f"biyik{s}", catmull(P, 16), [(ara([.012, .021, .018, .010, .003] if tur == "burma" else [.016, .028, .024, .006], i / 16) * k, ara([.011, .016, .014, .008, .003] if tur == "burma" else [.014, .020, .017, .005], i / 16) * k) for i in range(17)], 12, mat)


# ---------------------------------------------------------------- başlıklar

def palamut():
    """İç kabuk ve sarmal dizilmiş pullar."""
    SB = BAS + Vector((0, .006, .062)); SR = (.205, .210, .150)
    kes(elips("sapka_ic", SB, (SR[0] * .95, SR[1] * .95, SR[2] * .93), 40, 24, "palamut_koyu", eksen="Z"), SB + Vector((0, 0, -.035)), (0, 0, -1))
    ALTIN_ACI = math.pi * (3 - 5 ** .5); PUL = 330
    for i in range(PUL):
        z = 1 - (i + .5) / PUL * 1.24
        if z < -.22: break
        r = math.sqrt(max(0, 1 - z * z)); a = i * ALTIN_ACI; n = Vector((r * math.cos(a), r * math.sin(a), z)); p = SB + Vector((n.x * SR[0], n.y * SR[1], n.z * SR[2]))
        nn = Vector((n.x / SR[0], n.y / SR[1], n.z / SR[2])).normalized(); asagi = Vector((0, 0, -1)) - nn * nn.dot(Vector((0, 0, -1)))
        asagi = asagi.normalized() if asagi.length > 1e-3 else Vector((1, 0, 0)); yanal = nn.cross(asagi); bo = .0205 * (.75 + .35 * r)
        M = Matrix((yanal, asagi, nn)).transposed() @ Matrix.Rotation(math.radians(-17), 3, "X"); ton = random.uniform(.78, 1.12)
        donustur(elips(f"pul{i}", (0, 0, 0), (bo * 1.02, bo * 1.32, bo * .46), 10, 7, "palamut", eksen="Z", renkf=lambda t, a_, p_: (ton, ton, ton, 1)), Matrix.Translation(p) @ M.to_4x4())
    boru("sapka_sap", catmull([SB + Vector((0, 0, .14)), SB + Vector((.004, .006, .19)), SB + Vector((.022, .016, .235)), SB + Vector((.050, .022, .262))], 14),
         [ara([.034, .021, .018, .024], i / 14) for i in range(15)], 14, "palamut_koyu", yukari=DIK, sekil=lambda t, a: 1 + .12 * math.sin(5 * a))


def objektif_kapagi():
    """Kameramanın beresi: yana yatmış bir objektif kapağı."""
    don = Matrix.Translation(BAS + Vector((.030, .020, .112))) @ Matrix.Rotation(math.radians(17), 4, "Y") @ Matrix.Rotation(math.radians(-7), 4, "X")
    kesit = [(.05, .070), (.150, .066), (.176, .060), (.190, .044), (.192, .010), (.190, -.012), (.178, -.016), (.172, .0), (.165, .040), (.05, .046)]
    v = []; uv = []; f = []; S = 72
    for i, (r, z) in enumerate(kesit):
        for j in range(S + 1): a = 2 * math.pi * j / S; q = r * (1 + (.012 * (j % 2) if 3 <= i <= 5 else 0)); v.append((q * math.cos(a), q * math.sin(a), z)); uv.append((j / S, i / len(kesit)))
    for i in range(len(kesit) - 1):
        for j in range(S): k = i * (S + 1) + j; f.append((k, k + 1, k + S + 2, k + S + 1))
    donustur(yumusat_aci(nesne("kapak_b", v, f, uv, mat="plastik_siyah"), 35), don)
    donustur(elips("kapak_ust", (0, 0, .062), (.150, .150, .010), 40, 10, "plastik_siyah", eksen="Z"), don)
    for r, k in ((.105, .006), (.060, .005)): donustur(boru(f"kapak_halka{r}", halka((0, 0, .072), r, r, 0, 49), [k] * 49, 8, "pirinc"), don)
    for s in (-1, 1): donustur(elips(f"kapak_tirnak{s}", (s * .120, 0, .070), (.024, .034, .010), 16, 8, "plastik_gri", eksen="Z"), don)


def mercek_gozluk():
    """Alnına kaldırılmış, tek camlı kuyumcu gözlüğü."""
    boru("kayis", [BAS + Vector((.166 * math.cos(q * math.pi / 24), .170 * math.sin(q * math.pi / 24), .052 + .012 * math.sin(q * math.pi / 24))) for q in range(49)], [(.006, .015)] * 49, 8, "deri")
    m = BAS + Vector((-.068, -.158, .086)); don = Matrix.Translation(m) @ Matrix.Rotation(math.radians(-24), 4, "X") @ Matrix.Rotation(math.radians(-20), 4, "Z")
    donustur(boru("cerceve", [(0, .012, 0), (0, .010, 0), (0, -.034, 0), (0, -.044, 0), (0, -.046, 0)], [.036, .046, .042, .050, .046], 30, "pirinc", yukari=(0, 0, 1)), don)
    donustur(elips("cam", (0, -.044, 0), (.040, .014, .040), 26, 14, "mercek"), don)


def igne_tac():
    """Çengelli iğneden taç: tel halka, tokası ve üstünde çiy damlaları."""
    c = BAS + Vector((0, .000, .108)); R = Matrix.Translation(c) @ Matrix.Rotation(math.radians(-8), 4, "X"); n = 56
    for kat, (r, z) in enumerate(((.150, 0), (.158, .040))):
        donustur(boru(f"tel{kat}", [(r * math.cos(a), r * math.sin(a) * 1.02, z + (.022 * abs(math.sin(a * 2.5)) if kat else 0)) for a in [math.radians(-90 + 24 + (360 - 48) * q / n) for q in range(n + 1)]], [.0072] * (n + 1), 10, "altin_parlak"), R)
    donustur(boru("toka", [(.054, -.142, .020), (.0, -.160, .020), (-.054, -.142, .020)], [(.012, .034), (.014, .040), (.012, .034)], 18, "altin_parlak"), R)
    for q in range(5):
        a = math.radians(-90 + (q - 2) * 34); y = .064 + .024 * (1 - abs(q - 2) / 2); p = (.156 * math.cos(a), .158 * math.sin(a), y)
        donustur(boru(f"dis{q}", [(p[0], p[1], .018), p], [.006, .003], 8, "altin_parlak", yukari=DIK), R)
        donustur(elips(f"damla{q}", (p[0], p[1], y + .010), (.013, .013, .015), 18, 12, "camtop", eksen="Z"), R)


# ---------------------------------------------------------------- giysi ekleri

def onluk(k, gobek):
    """Demircinin deri önlüğü: göğüsten dize iner, kenarı dikişlidir."""
    def yuzey(ad, z0, z1, gen, kat, ust):
        v = []; uv = []; f = []; A, B = 18, 16
        for i in range(A + 1):
            t = i / A; z = z0 + (z1 - z0) * t; q = max(0, min(1, (z - (KALCA.z - .20)) / (BOYUN.z - KALCA.z + .20)))
            m = min(range(N + 1), key=lambda w: abs(hat[w].z - z)); rx = ara([.235, .195, .150, .158, .178, .120, .070], m / N) * k + kat; ry = ara([.205, .168, .122, .128, .138, .098, .066], m / N) * (k + gobek * math.exp(-((m / N - .45) / .22) ** 2)) + kat
            for j in range(B + 1):
                a = -math.pi / 2 + (j / B - .5) * 2 * gen(t); v.append((hat[m].x + math.cos(a) * rx, hat[m].y + math.sin(a) * ry, z)); uv.append((j / B, t))
        for i in range(A):
            for j in range(B): w = i * (B + 1) + j; f.append((w, w + 1, w + B + 2, w + B + 1))
        kalinlastir(nesne(ad, v, f, uv, mat="deri_acik" if ust else "deri", kaynak=False), .012, 1)
    parca_don("govde"); yuzey("onluk_ust", BEL.z - .01, GOGUS.z + .035, lambda t: .95 - .42 * t, .016, True)
    parca_don("etek"); yuzey("onluk_alt", KALCA.z - .205, BEL.z + .01, lambda t: .98, .020, True)
    parca_don("govde")
    for s, _ in YANLAR:  # omuz askıları
        boru(f"aski{s}", catmull([GOGUS + Vector((s * .082, -.150 * k, .02)), GOGUS + Vector((s * .098, -.09, .098)), GOGUS + Vector((s * .085, .045, .085)), GOGUS + Vector((s * .02, .135 * k, -.05)), BEL + Vector((-s * .06, .135 * k, .02))], 20), [(.017, .006)] * 21, 8, "deri", yukari=(1, 0, .2))
    for i, x in enumerate((-.055, .0, .055)):  # cepteki aletler
        boru(f"alet{i}", dikey(.60, .705 + .02 * i, 4, x, -.050 - .152 * k), [.010, .011, .011, .012, .008], 10, ("celik", "ahsap_acik", "pirinc")[i], yukari=DIK)


def film_kusak(k):
    """Omuzdan bele çapraz dolanan film şeridi."""
    v = []; uv = []; f = []; n = 80
    for i in range(n + 1):
        a = 2 * math.pi * i / n; c = Vector((0, -.018, .690)); d = Vector((math.cos(a) * .182 * k, math.sin(a) * .152 * k, math.cos(a) * .150)); yon = Vector((0, 0, 1)) - Vector((.5, 0, 0)) * math.copysign(1, 1) * .55
        for j in (0, 1): p = c + d + yon.normalized() * (j - .5) * .075; v.append(p); uv.append((j, i / n * 2.0))
    for i in range(n): w = i * 2; f.append((w, w + 1, w + 3, w + 2))
    nesne("kusak", v, f, uv, mat="film", kaynak=False)


def yelek_cepleri(k):
    for s, _ in YANLAR:
        for z in (.76, .635):
            p = Vector((s * .088 * k, -.050 - (.128 if z > .7 else .108) * k, z)); don = Matrix.Translation(p) @ Matrix.Rotation(s * .42, 4, "Z")
            donustur(elips(f"cep{s}{z}", (0, 0, 0), (.040, .016, .038), 18, 12, "kumas_haki"), don); donustur(elips(f"cep_kapak{s}{z}", (0, -.006, .024), (.043, .017, .014), 18, 10, "deri_acik"), don)


def insan(dosya, tohum=5, **ek):
    A = {**KAHRAMAN, **ek}; M = {**KAHRAMAN["mat"], **ek.get("mat", {})}
    random.seed(tohum); sifirla()
    govde(A, M); bacaklar(A, M); kollar(A, M)
    if A["atki"]: atki()
    if A["kanat"]: kanatlar()
    yuz(A, M); sac(A, M)
    if A["sakal"]: sakal(A["sakal"], M["sac"])
    {"palamut": palamut, "kapak": objektif_kapagi, "tac": igne_tac, None: lambda: None}[A["sapka"]]()
    if A["gozluk"]: mercek_gozluk()
    if A["etek"] == "onluk": onluk(A["kilo"], A.get("gobek", 0))
    if A.get("kusak"): parca_don("govde"); film_kusak(A["kilo"]); yelek_cepleri(A["kilo"])
    if A.get("yaka"):
        parca_don("govde")
        for i in range(10):  # prensesin yaprak yakası
            a = 2 * math.pi * i / 10; don = Matrix.Translation(BOYUN + Vector((0, .012, -.030))) @ Matrix.Rotation(a, 4, "Z") @ Matrix.Translation((.112, 0, 0)) @ Matrix.Rotation(math.radians(28), 4, "Y")
            donustur(elips(f"yaka{i}", (0, 0, 0), (.058, .036, .007), 18, 10, "petal_beyaz", eksen="Z"), don)
        for i in range(2): boru(f"kusak{i}", [BEL + Vector((.150 * math.cos(q * math.pi / 24), .124 * math.sin(q * math.pi / 24), .022 * i + .006)) for q in range(49)], [.0125] * 49, 10, "kumas_kirmizi")
    parcalari_kur(); disa(os.path.join(cikis, dosya))


if __name__ == "__main__":
    cikis = sys.argv[sys.argv.index("--") + 1]
    insan("kahraman.glb")
    insan("prenses.glb", 11, kilo=.90, kol=.80, bacak=.86, etek="elbise", atki=False, makas=False, sac="orgu", sapka="tac", agiz=True, kas=.72, kirpik=True, yaka=True, burun=.85,
          mat=dict(tunik="petal_pembe", tunik_ic="petal_beyaz", pantolon="kumas_krem", eldiven="ten", onkol="ten", deri="kumas_mor", ip="kumas_mor", goz_renk="goz_renk"))
    insan("demirci.glb", 7, kilo=1.36, gobek=.22, kol=1.42, bacak=1.22, etek="onluk", atki=False, kanat=False, makas=False, sac="kel", sapka=None, sakal="uzun", agiz=True, kas=1.75, burun=1.55, ciplak_kol=True, ten_yuz=1.08,
          mat=dict(tunik="kumas_kirmizi", tunik_ic="kumas_gri", pantolon="kumas_gri", ten="ten_koyu", eldiven="deri", sac="sac_gri", goz_renk="goz_altin_koyu"))
    insan("kameraman.glb", 9, kilo=1.10, gobek=.12, kol=1.02, etek="tunik", atki=False, kanat=False, makas=False, sac="daginik", sapka="kapak", sakal="burma", gozluk=True, agiz=True, kas=1.25, burun=1.35, kusak=True,
          mat=dict(tunik="kumas_haki", tunik_ic="kumas_krem", pantolon="kumas_kahve", eldiven="ten", onkol="kumas_krem", sac="sac_kizil", ip="deri"))
    insan("kameraman_2.glb", 21, kilo=.98, kol=.95, etek="tunik", atki=False, kanat=False, makas=False, sac="daginik", sapka="kapak", sakal=None, gozluk=True, agiz=True, kas=.95, burun=1.1, kusak=True,
          mat=dict(tunik="kumas_lacivert", tunik_ic="kumas_krem", pantolon="kumas_gri", ten="ten_koyu", eldiven="ten_koyu", onkol="kumas_krem", sac="sac_siyah", ip="deri"))
