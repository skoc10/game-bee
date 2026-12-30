"""Kahramanın üç dostu ve çiçekler: yusufçuk, geyik böceği, ateş böceği, Çiçek Adam ve çiçek halkı."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ortak import *

cikis = sys.argv[sys.argv.index("--") + 1]
YANLAR = ((1, "sol"), (-1, "sag")); DIK = (0, 1, 0)


def basla(tohum): random.seed(tohum); sifirla()
def bitir(ad): parcalari_kur(); disa(os.path.join(cikis, ad + ".glb"))
def dogrult(p, yon): return Matrix.Translation(p) @ Vector(yon).to_track_quat("Z", "Y").to_matrix().to_4x4()


def sevimli_goz(c, r, yon, bebek=.55, renk="goz_renk"):
    """Dostların gözü: aklı, bebekli, parlak; düşmanların petek gözünden kolayca ayrılır."""
    c = Vector(c); y = Vector(yon).normalized(); M = dogrult((0, 0, 0), y).to_3x3()
    elips("ak", c, (r, r, r), 26, 18, "goz_ak"); elips("renk", c + y * r * .62, (r * bebek * 1.25, r * bebek * 1.35, r * .42), 22, 14, renk, eksen="Z", don=M)
    elips("bebek", c + y * r * .82, (r * bebek * .78, r * bebek * .88, r * .26), 20, 12, "goz_bebek", eksen="Z", don=M)
    elips("isik", c + y * r * 1.0 + Vector((r * .20, 0, r * .30)), (r * .17, r * .12, r * .19), 12, 8, "goz_ak")


def yusufcuk():
    basla(41); parca("govde", None)
    elips("gogus", (0, 0, 0), (.27, .46, .29), 44, 30, "kabuk_mavi"); elips("sirt", (0, .02, .11), (.20, .40, .23), 36, 22, "kabuk_yesil")
    for s, _ in YANLAR:
        for q in range(3): boru(f"serit{s}{q}", catmull([(s * .10, -.34 + .26 * q, .26), (s * .245, -.30 + .26 * q, .08), (s * .235, -.24 + .26 * q, -.13)], 12), [(.030 * math.sin(math.pi * (i + 1) / 14), .010) for i in range(13)], 8, "altin_parlak", yukari=(0, 1, 0))
    # eyer ve dizgin
    kes(elips("eyer", (0, .06, .205), (.215, .30, .165), 36, 24, "deri"), (0, 0, .20), (0, 0, -1)); boru("eyer_on", [(.17 * math.cos(a), -.19, .30 + .085 * math.sin(a)) for a in [math.pi * i / 16 for i in range(17)]], [.030] * 17, 12, "deri_acik", yukari=(0, 1, 0)); boru("eyer_arka", [(.19 * math.cos(a), .33, .27 + .13 * math.sin(a)) for a in [math.pi * i / 16 for i in range(17)]], [.032] * 17, 12, "deri_acik", yukari=(0, 1, 0))
    boru("kolan", [(.285 * math.cos(a), .06, .02 + .315 * math.sin(a)) for a in [2 * math.pi * i / 40 for i in range(41)]], [(.012, .040)] * 41, 8, "deri_acik", yukari=(0, 1, 0))
    for s, _ in YANLAR: boru(f"dizgin{s}", catmull([(s * .06, -.12, .40), (s * .17, -.34, .33), (s * .21, -.62, .16), (s * .15, -.80, .03)], 18), [.013] * 19, 8, "kirmizi_ip")
    parca("kuyruk", None, (0, .40, .02), (0, .40, .02)); P = catmull([(0, .36, .02), (0, .75, .07), (0, 1.35, .10), (0, 1.95, .04), (0, 2.42, -.08)], 90)
    boru("k", P, [ara([.17, .125, .095, .088, .090, .105, .100, .05], i / 90) * (1 + .10 * math.sin(math.pi * ((i / 90 * 9) % 1)) ** .6) for i in range(91)], 26, "kabuk_mavi")
    for q in range(1, 9): i = q * 10; r = ara([.17, .125, .095, .088, .090, .105, .100, .05], i / 90) * 1.03; M = dogrult(P[i], P[min(i + 1, 90)] - P[i - 1]); donustur(boru(f"h{q}", [(0, 0, -.022), (0, 0, .022)], [r, r], 24, "altin_parlak" if q % 3 == 0 else "kabuk_yesil", yukari=DIK), M)
    for s, _ in YANLAR: boru(f"kuyruk_uc{s}", catmull([P[-1], P[-1] + Vector((s * .05, .10, .0)), P[-1] + Vector((s * .075, .22, .03))], 8), [(.034 * (1 - i / 8.6), .012) for i in range(9)], 8, "kabuk_yesil")
    parca("bas", None, (0, -.50, .02), (0, -.50, .02)); elips("kafa", (0, -.60, .02), (.17, .155, .165), 32, 22, "kabuk_yesil")
    for s, _ in YANLAR:
        elips(f"petek_goz{s}", (s * .145, -.635, .085), (.150, .150, .175), 34, 24, "goz_petek", don=Matrix.Rotation(s * .3, 3, "Y")); sevimli_goz((s * .165, -.745, .110), .066, (s * .25, -1, .08), .62)
        boru(f"anten{s}", catmull([(s * .05, -.72, .18), (s * .09, -.83, .27), (s * .15, -.93, .28)], 8), [.010] * 9, 6, "kitin")
    elips("burun", (0, -.745, -.02), (.105, .075, .075), 24, 16, "kabuk_mavi"); boru("agiz", [(-.055, -.790, -.060), (0, -.812, -.078), (.055, -.790, -.060)], [.006, .010, .006], 8, "goz_bebek")
    for s, yan in YANLAR:
        for ad, L, W, kok, yon in (("on", 2.05, .62, (s * .12, -.16, .24), (6, 9, -4)), ("arka", 1.90, .70, (s * .12, .16, .23), (-14, 7, -4))): parca(f"kanat_{ad}_{yan}", None, kok, kok); kanat("zar", L, W, kok, yon, s, "kanat_mavi"); elips("benek", Vector(kok) + Vector((s * L * .84, (.02 if ad == "on" else -.42), .42)), (.001, .001, .001), 4, 3, "kabuk_mavi")
        for q, (y, z) in enumerate(((-.30, -.20), (-.12, -.25), (.08, -.25))): parca(f"bacak_{q}_{yan}", None, (s * .12, y, z), (s * .12, y, z)); boru("b", catmull([(s * .12, y, z), (s * .25, y - .10, z - .12), (s * .22, y - .24, z - .28), (s * .13, y - .32, z - .32)], 14), [ara([.030, .028, .018, .010], i / 14) for i in range(15)], 8, "kitin")
    bitir("pet_yusufcuk")


def geyik():
    basla(42); parca("govde", None)
    for s, _ in YANLAR:  # iki kanat kını
        o = elips(f"kin{s}", (0, .20, .19), (.27, .37, .20), 48, 30, "kabuk_kestane"); kes(o, (s * .006, 0, 0), (-s, 0, 0)); kes(o, (0, 0, .13), (0, 0, -1)); boru(f"kin_kenar{s}", [(s * .010, .20 - .37 * math.cos(b) * .97, .19 + .20 * math.sin(b) * 1.0) for b in [math.pi * (.10 + .80 * i / 20) for i in range(21)]], [.008] * 21, 6, "kitin", yukari=(1, 0, 0))
    elips("karin", (0, .19, .14), (.245, .35, .10), 40, 22, "kitin"); elips("gogus", (0, -.17, .19), (.245, .150, .150), 40, 26, "kabuk_kestane"); elips("gogus_alt", (0, -.17, .14), (.21, .14, .09), 30, 18, "kitin")
    parca("bas", None, (0, -.27, .18), (0, -.27, .18)); elips("kafa", (0, -.365, .185), (.170, .120, .110), 36, 24, "kabuk_kestane")
    for s, yan in YANLAR:
        sevimli_goz((s * .125, -.430, .235), .058, (s * .35, -1, .25), .60)
        boru(f"anten{s}", catmull([(s * .10, -.46, .20), (s * .20, -.52, .26), (s * .27, -.60, .25)], 10), [.011] * 9 + [.020, .014], 6, "kitin")
        parca(f"kiskac_{yan}", "bas", Vector((s * .075, -.45, .165)) - Vector((0, -.27, .18)), (s * .075, -.45, .165))
        P = catmull([(s * .075, -.44, .165), (s * .175, -.56, .18), (s * .20, -.72, .21), (s * .12, -.84, .235), (s * .035, -.87, .245)], 26); boru("k", P, [(ara([.050, .046, .036, .026, .004], i / 26), ara([.042, .034, .026, .019, .004], i / 26)) for i in range(27)], 12, "kabuk_kestane")
        for i, b in ((13, .075), (18, .055)): boru(f"dis{i}", [P[i], P[i] + Vector((-s * b * .6, -b * .2, .008)), P[i] + Vector((-s * b, -b * .35, .014))], [.022, .013, .001], 8, "kabuk_kestane", yukari=(0, 0, 1))
        for q, (y, dy) in enumerate(((-.20, -.20), (.02, .02), (.22, .22))):
            kok = Vector((s * .19, y, .13)); parca(f"bacak_{q}_{yan}", None, kok, kok); boru("b", catmull([kok, kok + Vector((s * .14, dy * .5, .09)), kok + Vector((s * .24, dy * .95, -.03)), kok + Vector((s * .29, dy * 1.25, -.128))], 16), [ara([.034, .030, .020, .010], i / 16) for i in range(17)], 8, "kitin")
    boru("gulus", [(-.055, -.482, .130), (0, -.497, .118), (.055, -.482, .130)], [.005, .009, .005], 8, "goz_bebek"); bitir("pet_geyik")


def ates():
    basla(43); parca("govde", None); elips("gogus", (0, -.02, .0), (.085, .095, .082), 30, 20, "kabuk_kestane")
    boru("karin", catmull([(0, .04, 0), (0, .13, -.02), (0, .23, -.07), (0, .30, -.13)], 26), [ara([.050, .092, .098, .078, .02], i / 26) * (1 + .05 * math.sin(math.pi * ((i / 26 * 4) % 1))) for i in range(27)], 26, "isik_yesil")
    parca("bas", None, (0, -.09, .02), (0, -.09, .02)); elips("kafa", (0, -.155, .035), (.098, .088, .090), 32, 22, "kabuk_kestane")
    for s, yan in YANLAR:
        sevimli_goz((s * .052, -.212, .062), .042, (s * .22, -1, .10), .62, "goz_yesil"); boru(f"anten{s}", catmull([(s * .035, -.19, .115), (s * .06, -.23, .20), (s * .11, -.27, .22)], 10), [.006] * 9 + [.013, .009], 6, "kitin")
        kok = (s * .035, .0, .075); parca(f"kanat_on_{yan}", None, kok, kok); kanat("z", .30, .16, kok, (20, 26, -8), s)
        kok = (s * .045, -.03, .070); parca(f"kin_{yan}", None, kok, kok); o = elips("kin", (s * .10, .06, .115), (.045, .125, .018), 20, 14, "kabuk_kirmizi", don=Matrix.Rotation(s * -.55, 3, "Z") @ Matrix.Rotation(s * -.5, 3, "Y"))
        parca_don("govde")
        for q in range(2): boru(f"b{s}{q}", catmull([(s * .06, -.04 + .07 * q, -.05), (s * .10, -.07 + .08 * q, -.09), (s * .08, -.10 + .09 * q, -.14)], 8), [.010, .010, .010, .009, .008, .007, .006, .005, .004], 6, "kitin")
        parca_don("bas")
    boru("gulus", [(-.022, -.236, .012), (0, -.243, .004), (.022, -.236, .012)], [.003, .005, .003], 8, "goz_bebek"); bitir("pet_ates")


# ================================================================ çiçekler

def tac_yaprak(M, boy, en, mat, kiv=.25, ad="petal"):
    """Tek taç yaprağı; kökü sıfırda, +Y'ye uzanır, ucu +Z'ye kıvrılır."""
    v = []; uv = []; f = []; X, Y = 12, 7
    for i in range(X + 1):
        t = i / X; w = en * math.sin(math.pi * min(1, .10 + .86 * t)) ** .65 * (1 if t < .98 else .8)
        for j in range(Y + 1): u = j / Y * 2 - 1; v.append(M @ Vector((u * w, boy * (t - .035 * abs(u) * t), kiv * boy * t * t - .10 * en * (1 - u * u) + .012 * math.sin(t * 9 + u * 2)))); uv.append((t, j / Y))
    for i in range(X):
        for j in range(Y): k = i * (Y + 1) + j; f.append((k, k + 1, k + Y + 2, k + Y + 1))
    return kalinlastir(nesne(ad, v, f, uv, mat=mat, kaynak=False), .008)


def cicek(ad, petal, petal2=None, adet=15, kat=2, biyik=False, saksi=True, boy=1.0, diken=False, yuz=.17):
    """Saksılı ya da köklü çiçek insan. Yüzü taç yapraklarının ortasındadır; kolları yapraktır."""
    basla(len(ad) * 7); parca("govde", None); SZ = .46 if saksi else .10
    if saksi:
        S = 64; v = []; uv = []; f = []; prof = [(0, .02), (.23, .02), (.25, .04), (.325, .40), (.385, .405), (.400, .43), (.400, .53), (.385, .55), (.345, .55), (.335, .50), (.300, .47), (0, .47)]
        for i, (r, z) in enumerate(prof):
            for j in range(S + 1):
                a = 2 * math.pi * j / S; kr = max(0, math.cos(a - 1.1)) ** 8; zz = z - (kr * .24 + .05 * kr * math.sin(a * 23)) * yum(.36, .5, z) if r > .32 else z; v.append((r * math.cos(a), r * math.sin(a), zz)); uv.append((j / S, i / 11))
        for i in range(len(prof) - 1):
            for j in range(S): k = i * (S + 1) + j; f.append((k, k + 1, k + S + 2, k + S + 1))
        yumusat_aci(nesne("saksi", v, f, uv, mat="kil"), 40); elips("toprak", (0, 0, .455), (.325, .325, .055), 36, 14, "toprak", eksen="Z")
        for q in range(9): a = random.uniform(0, 6.28); r = random.uniform(.12, .28); tas(f"cakil{q}", (r * math.cos(a), r * math.sin(a), .505), random.uniform(.018, .036), "tas", .5, 2)
        boru("bant", [(.352 * math.cos(a), .352 * math.sin(a), .30) for a in [2 * math.pi * i / 40 for i in range(41)]], [(.008, .022)] * 41, 8, "kirmizi_ip")
    else:
        for q in range(6): a = q * math.pi / 3 + .3; boru(f"kok{q}", catmull([(0, 0, .14), (.09 * math.cos(a), .09 * math.sin(a), .09), (.20 * math.cos(a), .20 * math.sin(a), .015)], 8), [ara([.045, .034, .008], i / 8) for i in range(9)], 8, "sap")
    sap = catmull([(0, 0, SZ), (.015, .03, SZ + .20 * boy), (0, .02, SZ + .42 * boy), (0, -.03, SZ + .58 * boy)], 24); boru("sap", sap, [ara([.056, .046, .044, .038], i / 24) for i in range(25)], 16, "sap", yukari=DIK)
    if diken:
        for q in range(9): p = sap[3 + 2 * q]; a = q * 2.4; d = Vector((math.cos(a), math.sin(a), .35)); boru(f"diken{q}", [p + d * .03, p + d * .07, p + d * .12], [.022, .010, .001], 7, "yaprak_solgun", yukari=(-math.sin(a), math.cos(a), 0))
    if biyik:  # Çiçek Adam'ın papyonu ve yeleği
        for s in (1, -1): boru(f"papyon{s}", [sap[17] + Vector((s * x, -.055, 0)) for x in (0, .03, .10, .115)], [.012, .024, .050, .044], 14, "kumas_kirmizi", yukari=(0, 1, 0))
        elips("papyon_d", sap[17] + Vector((0, -.058, 0)), (.020, .020, .022), 14, 10, "kumas_hardal")
    for s, yan in YANLAR:
        kok = sap[13] + Vector((s * .03, 0, 0)); parca(f"yaprak_{yan}", None, kok, kok)
        P = catmull([kok, kok + Vector((s * .16, -.05, .06)), kok + Vector((s * .30, -.12, -.02))], 10); boru("dal", P, [.018 - .0008 * i for i in range(11)], 8, "sap")
        M = Matrix.Translation(P[-1]) @ Matrix.Rotation(s * math.radians(-108), 4, "Z") @ Matrix.Rotation(math.radians(-18), 4, "X"); tac_yaprak(M, .30, .105, "yaprak", -.35, "el")
        for q in (-1, 1): tac_yaprak(M @ Matrix.Rotation(q * .75, 4, "Z"), .16, .050, "yaprak", -.3, "parmak")
        if diken and s < 0:  # dikenden mızrak
            u = P[-1] + Vector((s * .10, -.10, 0)); boru("mizrak", [u + Vector((0, .10, -.42)), u + Vector((0, 0, .2)), u + Vector((0, -.12, .66)), u + Vector((0, -.17, .92))], [.018, .017, .020, .001], 8, "yaprak_solgun", yukari=DIK)
    bas = Vector((0, -.055, SZ + .62 * boy + yuz * .35)); parca("bas", None, sap[-1], sap[-1])
    egim = Matrix.Translation(bas) @ Matrix.Rotation(math.radians(82), 4, "X")   # taç yaprakları yüzün çevresinde
    for k in range(kat):
        for i in range(adet):
            a = 2 * math.pi * (i + .5 * k) / adet; tac_yaprak(egim @ Matrix.Translation((0, 0, -.035 - .03 * k)) @ Matrix.Rotation(a, 4, "Z") @ Matrix.Translation((0, yuz * .80, 0)) @ Matrix.Rotation(math.radians(8 - 12 * k + random.uniform(-5, 5)), 4, "X"), (.235 + .045 * k) * random.uniform(.92, 1.06), .062 * 15 / adet, (petal2 or petal) if k else petal, .16)
    elips("yuz", bas, (yuz, yuz * .62, yuz), 40, 28, "cicek_yuz", eksen="Z")
    for i in range(90): a = i * 2.39996; r = math.sqrt(.55 + .45 * i / 90) * yuz * .97; d = math.sqrt(max(0, 1 - (r / yuz) ** 2)); elips(f"tane{i}", bas + Vector((r * math.cos(a), -yuz * .62 * d - .001, r * math.sin(a))), (.0125, .010, .0125), 8, 6, "cicek_orta")
    for s, yan in YANLAR:
        g = bas + Vector((s * yuz * .36, -yuz * .53, yuz * .16)); parca_don("bas"); sevimli_goz(g, yuz * .235, (s * .10, -1, 0), .62, "goz_yesil")
        parca(f"kapak_{yan}", "bas", g - sap[-1], g); o = elips("kapak", g, (yuz * .262,) * 3, 24, 16, "cicek_yuz"); kes(o, g + Vector((0, 0, yuz * .10)), (0, 0, -1)); kalinlastir(o, .004, -1)
        k = g + Vector((0, -yuz * .14, yuz * .34)); parca(f"kas_{yan}", "bas", k - sap[-1], k); boru("kas", catmull([k + Vector((-s * yuz * .20, 0, -.008)), k + Vector((0, -.004, .010)), k + Vector((s * yuz * .22, .012, -.004))], 8), [ara([.007, .013, .005], i / 8) for i in range(9)], 8, "yaprak")
    parca_don("bas"); elips("burun", bas + Vector((0, -yuz * .66, -yuz * .10)), (yuz * .13, yuz * .13, yuz * .11), 18, 12, "petal_turuncu")
    if biyik:
        for s in (1, -1): boru(f"biyik{s}", catmull([bas + Vector((s * .004, -yuz * .66, -yuz * .27)), bas + Vector((s * yuz * .28, -yuz * .66, -yuz * .34)), bas + Vector((s * yuz * .56, -yuz * .52, -yuz * .22)), bas + Vector((s * yuz * .62, -yuz * .48, -yuz * .04))], 12), [ara([.008, .017, .012, .003], i / 12) for i in range(13)], 10, "yaprak")
        boru("sapka_kenar", [bas + Vector((.03, .02, yuz * 1.02 + q)) for q in (0, .004, .014, .018)], [.130, .150, .150, .130], 30, "kumas_kahve", yukari=DIK); boru("sapka", [bas + Vector((.03 + .02 * q, .02, yuz * 1.02 + .012 + .13 * q)) for q in (0, .2, .5, .85, 1)], [.100, .098, .092, .096, .070], 28, "kumas_kahve", yukari=DIK); boru("sapka_bant", [bas + Vector((.03, .02, yuz * 1.02 + q)) for q in (.020, .048)], [.103, .101], 28, "kumas_kirmizi", yukari=DIK)
    m = bas + Vector((0, -yuz * .60, -yuz * .46)); parca("agiz", "bas", m - sap[-1], m); boru("a", [m + Vector((yuz * .28 * u, .006 * u * u - .004, yuz * .09 * u * u)) for u in [q / 6 - 1 for q in range(13)]], [.0045 + .0055 * math.sin(math.pi * q / 12) for q in range(13)], 10, "goz_bebek")
    bitir(ad)


yusufcuk(); geyik(); ates()
cicek("cicek_adam", "petal_beyaz", "petal_beyaz", 17, 2, biyik=True)
cicek("cicek_halki_1", "petal_mor", "petal_mavi", 11, 2, saksi=False, boy=1.05, diken=True, yuz=.145)
cicek("cicek_halki_2", "petal_sari", "petal_turuncu", 19, 2, saksi=False, boy=.85, diken=True, yuz=.160)
cicek("cicek_halki_3", "petal_pembe", "petal_beyaz", 8, 2, saksi=False, boy=1.20, diken=True, yuz=.135)
