"""Arı türleri: normal, iğneci, akıncı, tombul ve iki şövalye.

Kanatlar, bacaklar, karın ve baş ayrı parçadır; hareketi Godot'da arilar/ari_bedeni.gd verir.
Adı kurk_ ile başlayan parçalar içe aktarılırken tüylenir (arac/model_aktar.gd).
"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ortak import *

ALTIN = (1.0, .64, .085); KREM = (1.0, .86, .46); KOYU = (.040, .020, .014); AMBER = (.98, .54, .06)
KARIN = (0, .27, .02); BOYUN = (0, -.31, -.02)
YANLAR = ((1, "sol"), (-1, "sag"))
GODOT = Matrix(((1, 0, 0, 0), (0, 0, 1, 0), (0, -1, 0, 0), (0, 0, 0, 1)))
BACAKLAR = {"on": [(.17, -.16, -.22), (.37, -.30, -.24), (.44, -.42, -.47), (.34, -.52, -.63), (.31, -.60, -.67)],
            "orta": [(.20, .0, -.24), (.48, .0, -.27), (.62, -.02, -.55), (.57, -.03, -.80), (.60, -.09, -.88)],
            "arka": [(.17, .15, -.22), (.42, .27, -.25), (.52, .47, -.55), (.47, .58, -.86), (.50, .52, -.97)]}
KARIN_HATTI = [(0, .30, .02), (0, .50, .05), (0, .78, .00), (0, 1.02, -.13), (0, 1.20, -.32)]


def kar(a, b, t):
    return tuple(x * (1 - t) + y * t for x, y in zip(a, b))


def godot_yeri(aci, yer, olcek=(1, 1, 1)):
    """Godot'daki dönüşü (derece) ve yeri Blender matrisine çevirir."""
    x, y, z = (math.radians(q) for q in aci)
    donus = Matrix.Rotation(y, 4, "Y") @ Matrix.Rotation(x, 4, "X") @ Matrix.Rotation(z, 4, "Z")
    return GODOT.inverted() @ (Matrix.Translation(yer) @ Matrix.Diagonal((*olcek, 1)) @ donus) @ GODOT


def govde(altin=ALTIN, krem=KREM, koyu=KOYU, amber=AMBER, sis=1.0, boy=1.0, halka=6, gogus_olcek=(1, 1, 1), tuy=1.0):
    """Tüylü göğüs, karın ve baş. sis: karnın kalınlığı, boy: uzunluğu. Başı döndürür."""
    # renklerin alfa kanalı tüyün uzunluğunu verir
    def gogus(t, a, p):
        n = noise.noise(Vector(p) * 3.1) * .10; sirt = yum(-.2, .5, p.z)
        bant = yum(.10, .0, abs(p.y - .02 + n) - .13) * yum(-.1, .35, p.z)
        r = kar(kar(altin, krem, .45 * yum(-.2, .9, -p.y)), koyu, .92 * bant)
        return (*kar(kar(koyu, r, .55), r, sirt), (.72 + .28 * sirt) * tuy)
    elips("kurk_gogus", (0, 0, 0), tuple(a * b for a, b in zip((.335, .37, .325), gogus_olcek)), 56, 36, "kurk", renkf=gogus)

    N = 84; H = halka; hat = catmull([(x, .30 + (y - .30) * boy, z * boy) for x, y, z in KARIN_HATTI], N); yaricap = []
    for i in range(N + 1):
        t = i / N; r = sis * ara([.10, .25, .325, .345, .325, .27, .17, .03], t) * (1 + .055 * ((t * H) % 1) ** 1.6 * (1 if t < .97 else 0)); yaricap.append((r * 1.03, r))
    def halkali(t, a, p):
        b = t * H; n = noise.noise(Vector(p) * 5) * .07; k = yum(.40, .52, b % 1 + n) if b >= 1 else yum(.7, .85, b % 1 + n)
        return (*kar(kar(altin, amber, min(1, t * 1.3)), koyu, k), ((.62 * (1 - yum(.05, .55, t)) + .13) * (1 - .35 * k)) * tuy)
    karin = bagla(boru("kurk_karin", hat, yaricap, 56, "karin", renkf=halkali), KARIN)
    uc = hat[-1]
    bagla(boru("igne", catmull([uc + Vector((0, -.03, .03)), uc + Vector((0, .07, -.10)), uc + Vector((0, .13, -.28))], 10), [.035 * (1 - i / 10) + .002 for i in range(11)], 12, "kitin"), KARIN, karin)

    def yuz(t, a, p):
        on = yum(.35, .75, -p.y); ust = yum(.0, .6, p.z)
        return (*kar(kar(koyu, altin, .75 * ust), koyu, .55 * on), .52 * (1 - on) * (.4 + .6 * ust) * tuy)
    return bagla(elips("kurk_bas", (0, -.46, -.03), (.265, .185, .25), 48, 30, "kurk", renkf=yuz), BOYUN), karin


def kas(s, don):
    """Gözün üstüne inen öfkeli kaş plakası."""
    v = []; f = []; uv = []; A, B = 18, 8; merkez = Vector((s * .185, -.515, .012)); egim = don @ Matrix.Rotation(s * math.radians(30), 3, "Y")
    for i in range(A + 1):
        for j in range(B + 1):
            u = i / A; w = j / B; th = math.radians(-78 + 156 * u); ph = math.radians(8 + 62 * w * (.72 + .28 * math.sin(math.pi * u)))
            v.append(merkez + egim @ Vector((math.sin(th) * math.sin(ph) * .115, -math.cos(th) * math.sin(ph) * .145, math.cos(ph) * .185))); uv.append((u, w))
    for i in range(A):
        for j in range(B): k = i * (B + 1) + j; f.append((k, k + 1, k + B + 2, k + B + 1))
    return kalinlastir(nesne(f"kas{s}", v, f, uv, mat="kitin"), .016, 1)


def anten(s):
    return boru(f"anten{s}", catmull([(s * .065, -.615, .10), (s * .12, -.74, .27), (s * .17, -.88, .33), (s * .215, -1.02, .25), (s * .24, -1.12, .12)], 22), [.017 + .012 * yum(.45, .8, i / 22) for i in range(23)], 12, "kitin")


def ari(dosya, donat=None, antenli=True, kanat_boyu=1.0, bacak_boyu=1.0, polen=True, goz="goz", **bicim):
    """donat(bas, karin): arıya takımını giydiren işlev."""
    random.seed(3); sifirla(); bas, karin = govde(**bicim); kitin = []; gozler = []
    for s, yan in YANLAR:
        don = Matrix.Rotation(s * math.radians(24), 3, "Z") @ Matrix.Rotation(s * math.radians(-13), 3, "Y")
        gozler.append(elips(f"goz{s}", (s * .185, -.515, .012), (.098, .125, .165), 36, 24, goz, eksen="Z", don=don))
        kitin.append(kas(s, don))
        kitin.append(boru(f"cene{s}", catmull([(s * .10, -.585, -.165), (s * .125, -.66, -.225), (s * .075, -.715, -.275), (s * .015, -.725, -.285)], 14), [.042 * (1 - (i / 14) ** 1.8) + .006 for i in range(15)], 12, "kitin"))
        if antenli: kitin.append(anten(s))
        for ad, p in BACAKLAR.items():
            k = Vector(p[0]); P = [k + (Vector(q) - k) * bacak_boyu for q in p]; P = [(s * q.x, q.y, q.z) for q in P]; r = [.040, .056, .036, .052 if ad == "arka" else .032, .022, .012]
            bacak = bagla(boru(f"bacak_{ad}_{yan}", catmull(P, 30), [ara(r, i / 30) * (1 + .10 * math.sin(i * 1.2)) for i in range(31)], 14, "kitin"), P[0])
            if ad == "arka" and polen:
                bagla(elips(f"kurk_polen_{yan}", (s * .515, .51, -.69), (.085, .075, .12), 28, 18, "polen", renkf=lambda t, a, p: (1, .62, .08, .55)), P[0], bacak)
        for ad, L, W, kok, yon in (("on", 1.16, .50, (s * .15, -.02, .25), (24, 33, -8)), ("arka", .80, .38, (s * .14, .14, .21), (44, 20, -6))):
            bagla(kanat(f"kanat_{ad}_{yan}", L * kanat_boyu, W * kanat_boyu ** .5, kok, yon, s), kok)
    bagla(birlestir("bas_kitin", kitin), BOYUN, bas); bagla(birlestir("bas_goz", gozler), BOYUN, bas)
    if donat: donat(bas, karin)
    disa(os.path.join(cikis, dosya))


def ust(o, bag):
    """Nesneyi yerini bozmadan arının bir parçasına bağlar."""
    bpy.context.view_layer.update(); dunya = o.matrix_world.copy(); o.parent = bag; o.matrix_world = dunya; return o


# ---------------------------------------------------------------- şövalye takımı

def tirtikli_kapak(mat):
    v = []; uv = []; f = []; S = 252
    kenar = [(0, .0), (.20, -.004), (.36, -.006), (.445, -.002), (.485, .018), (.505, .05), (.52, .10), (.548, .165), (.556, .18), (.545, .182), (.50, .10), (.47, .04), (.42, .022), (.2, .02), (0, .02)]
    for r, z in kenar:
        for j in range(S + 1):
            a = 2 * math.pi * j / S; t = max(0, min(1, (r - .47) / .07)); rr = r * (1 + .040 * t * math.cos(21 * a))
            v.append((rr * math.cos(a), z + .010 * t * math.cos(21 * a), rr * math.sin(a))); uv.append((.5 + r * math.cos(a) / 1.15, .5 + r * math.sin(a) / 1.15))
    for i in range(len(kenar) - 1):
        for j in range(S): k = i * (S + 1) + j; f.append((k, k + 1, k + S + 2, k + S + 1))
    return nesne("kalkan", v, f, uv, mat=mat)


def yuksuk(bas):
    v = []; uv = []; f = []; S = 120; ince = []
    kesit = [(0, .33), (.09, .325), (.17, .30), (.225, .25), (.250, .18), (.268, .08), (.285, -.02), (.30, -.10), (.325, -.115), (.332, -.13), (.32, -.145), (.295, -.135)]
    for a, b in zip(kesit, kesit[1:]): ince += [tuple(a[k] * (1 - q / 8) + b[k] * q / 8 for k in (0, 1)) for q in range(8)]
    ince.append(kesit[-1])
    for i, (r, z) in enumerate(ince):
        for j in range(S + 1): a = 2 * math.pi * j / S; v.append((r * math.cos(a), r * math.sin(a), z)); uv.append((j / S, i / len(ince)))
    for i in range(len(ince) - 1):
        for j in range(S): k = i * (S + 1) + j; f.append((k, k + 1, k + S + 2, k + S + 1))
    y = nesne("yuksuk", v, f, uv, mat="yuksuk"); yer = godot_yeri((-13, 0, 0), (0, .300, .375), (1.02, .98, 1.0))
    y.parent = bas; bpy.context.view_layer.update(); y.matrix_world = yer


def mizrakli(bas, karin):
    """Gazoz kapağı kalkan, toplu iğne mızrak ve yüksük miğfer."""
    tirtikli_kapak("kapak").matrix_world = godot_yeri((-10, -16, 12), (.40, -.52, .80), (1.02,) * 3); n = 40
    birlestir("mizrak", [
        boru("m_govde", [(0, -1.75 + 3.1 * i / n, 0) for i in range(n + 1)], [.004 + .026 * min(1, (i / n) / .16) ** .8 for i in range(n + 1)], 20, "celik"),
        elips("m_top", (0, 1.42, 0), (.125, .125, .125), 36, 24, "camtop"),
        boru("m_ip", [(0, .05 + .42 * i / 60, 0) for i in range(61)], [.040 + .006 * abs(math.sin(i * 1.05)) for i in range(61)], 18, "ip"),
    ]).matrix_world = godot_yeri((6, -13, 0), (-.46, -.38, .25))
    yuksuk(bas)


def kilicli(bas, karin):
    """Maket bıçağından kılıç; kalkanı mavi gazoz kapağı."""
    tirtikli_kapak("kapak_mavi").matrix_world = godot_yeri((-10, -16, 12), (.40, -.52, .80), (1.02,) * 3); parcalar = []
    for q in range(6):  # kırılınca yenilenen bıçak dilimleri
        a, b = -.20 - .19 * q, -.20 - .19 * (q + 1) + .006; e = .055
        L = [(-.075, a), (.075, a + e), (.075, b + e), (-.075, b)] if q < 5 else [(-.075, a), (.075, a + e), (-.075, b - .06)]
        parcalar.append(donustur(yumusat_aci(egri(f"dilim{q}", L[::-1], kalin=.010, pah=.004, mat="celik", pahcoz=1), 30), Matrix.Rotation(math.pi / 2, 4, "Y")))
    parcalar.append(donustur(egri("agiz", [(-.084, -.20), (-.070, -.20), (-.070, -1.28), (-.084, -1.36)], kalin=.016, pah=0, mat="keskin", pahcoz=0), Matrix.Rotation(math.pi / 2, 4, "Y")))
    parcalar.append(boru("sap", [(0, y, 0) for y in (-.27, -.255, -.20, .0, .22, .36, .385)], [(.046, .094), (.058, .104), (.058, .104), (.054, .098), (.052, .092), (.050, .086), (.036, .070)], 20, "plastik_sari"))
    parcalar.append(boru("surgu", [(.052, -.12, 0), (.060, -.11, 0), (.060, -.02, 0), (.052, -.01, 0)], [(.020, .030)] * 4, 12, "plastik_siyah"))
    for q in range(6): parcalar.append(boru(f"oluk{q}", [(0, .06 + .034 * q, 0), (0, .070 + .034 * q, 0)], [(.056, .099)] * 2, 20, "plastik_siyah"))
    birlestir("kilic", parcalar).matrix_world = godot_yeri((-24, -12, 0), (-.50, -.34, .52)); yuksuk(bas)


# ---------------------------------------------------------------- diğer takımlar

def igne_yastigi(bas, karin):
    """İğnecinin sırtında dikiş iğnesi yastığı; iğnelerini oradan çeker."""
    don = Matrix.Translation((0, .06, .40)) @ Matrix.Rotation(math.radians(-14), 4, "X"); l = []
    l.append(donustur(elips("yastik", (0, 0, 0), (.225, .225, .155), 44, 26, "kumas_kirmizi", eksen="Z"), don))
    for q in range(8):
        a = q * math.pi / 4; l.append(donustur(boru(f"dikis{q}", [(math.cos(a) * .232 * math.sin(b), math.sin(a) * .232 * math.sin(b), .160 * math.cos(b)) for b in [math.pi * i / 14 for i in range(15)]], [.010] * 15, 8, "kumas_yesil", yukari=(-math.sin(a), math.cos(a), 0)), don))
    for q in range(13):
        z = 1 - (q + .5) / 13 * .82; r = math.sqrt(1 - z * z); a = q * 2.4; d = Vector((r * math.cos(a), r * math.sin(a), z)); k = Vector((d.x * .21, d.y * .21, d.z * .145)); u = k + d * (.17 + .05 * (q % 3))
        l.append(donustur(boru(f"i{q}", [k, k.lerp(u, .5), u], [.007] * 3, 6, "celik", yukari=(d.y + .3, -d.x, .2)), don)); l.append(donustur(elips(f"t{q}", u, (.026, .026, .026), 14, 10, ("camtop", "camtop_mavi", "petal_beyaz")[q % 3]), don))
    for s, _ in YANLAR: l.append(boru(f"kayis{s}", catmull([(s * .14, .02, .34), (s * .26, -.08, .24), (s * .34, -.10, .02), (s * .27, -.08, -.20), (s * .06, -.05, -.32)], 20), [(.022, .008)] * 21, 8, "deri", yukari=(0, 1, 0)))
    birlestir("yastik", l)


def pilot(bas, karin):
    """Akıncının deri başlığı, gözlüğü ve kuyruğunda bez şerit."""
    l = [kes(elips("baslik", (0, -.44, -.01), (.292, .215, .285), 40, 26, "deri", eksen="Z"), (0, -.50, .055), (0, -.80, -.62))]
    for s, _ in YANLAR:
        g = Vector((s * .118, -.600, .150)); don = Matrix.Translation(g) @ Matrix.Rotation(math.radians(-30), 4, "X") @ Matrix.Rotation(s * math.radians(16), 4, "Z")
        l.append(donustur(boru(f"cerceve{s}", [(0, .05, 0), (0, .04, 0), (0, -.030, 0), (0, -.044, 0)], [.076, .092, .092, .078], 26, "pirinc", yukari=(0, 0, 1)), don))
        l.append(donustur(elips(f"cam{s}", (0, -.036, 0), (.076, .022, .076), 24, 12, "mercek"), don))
        l.append(boru(f"kulaklik{s}", [(s * .262, -.42, -.07), (s * .285, -.42, -.07), (s * .315, -.42, -.07), (s * .325, -.42, -.07)], [.070, .080, .074, .05], 20, "deri_acik", yukari=(0, 1, 0)))
    l.append(boru("bant", [(.305 * math.cos(a), -.44 + .228 * math.sin(a), .165 - .02 * math.sin(a)) for a in [math.radians(-28 + 236 * i / 40) for i in range(41)]], [(.008, .026)] * 41, 8, "deri_acik"))
    bagla(birlestir("bas_baslik", l), BOYUN, bas)
    v = []; uv = []; f = []; n = 26
    for i in range(n + 1):
        t = i / n; y = 1.10 + .95 * t; w = .10 * (1 - .25 * t); z = -.10 - .10 * t + .055 * math.sin(t * 9)
        for j in range(5): u = j / 4 - .5; v.append((u * w * 2 + .03 * math.sin(t * 7), y, z + (.05 if i == n and j == 2 else 0))); uv.append((t * 3, j / 4))
    for i in range(n):
        for j in range(4): k = i * 5 + j; f.append((k, k + 1, k + 6, k + 5))
    ust(kalinlastir(nesne("serit", v, f, uv, mat="kumas_kirmizi", kaynak=False), .010), karin)


def ceviz(bas, karin):
    """Tombul arının ceviz kabuğu miğferi ve karnındaki düğme."""
    def yuzey(t, a): return 1 + .040 * math.sin(a * 9 + 3 * math.sin(t * 9)) * math.sin(math.pi * min(1, t * 1.1)) + .025 * math.sin(a * 23 + t * 17)
    l = [donustur(boru("kabuk", [(0, 0, .30 - .30 * (1 - math.cos(b))) for b in [math.pi * .5 * i / 22 for i in range(23)]], [.315 * math.sin(math.pi * .5 * i / 22) + .004 for i in range(23)], 60, "ceviz", yukari=(0, 1, 0), kapak=False, sekil=yuzey), godot_yeri((-10, 0, 0), (0, .115, .455)))]
    l.append(donustur(boru("agiz", [(.312 * math.cos(a), .312 * math.sin(a), 0) for a in [2 * math.pi * i / 48 for i in range(49)]], [(.020, .026)] * 49, 10, "ceviz"), godot_yeri((-10, 0, 0), (0, .115, .455))))
    for o in l: kalinlastir(o, .012)
    bagla(birlestir("bas_ceviz", l), BOYUN, bas)
    don = Matrix.Translation((0, .74, -.62)) @ Matrix.Rotation(math.radians(-14), 4, "X"); d = []
    d.append(donustur(egri("dugme", daire(.215, 48), [daire(.030, 14, x * .055, y * .055, True) for x in (-1, 1) for y in (-1, 1)], kalin=.030, pah=.014, mat="dugme"), don))
    d.append(donustur(boru("dugme_kenar", [(.225 * math.cos(a), .225 * math.sin(a), -.005) for a in [2 * math.pi * i / 48 for i in range(49)]], [(.036, .030)] * 49, 12, "dugme"), don))
    for q in (1, -1): d.append(donustur(boru(f"ip{q}", catmull([(-.055, -.055 * q, .02), (0, 0, -.045 - .01 * q), (.055, .055 * q, .02)], 10), [.013] * 11, 8, "kirmizi_ip", yukari=(0, 0, 1)), don))
    ust(birlestir("dugme", d), karin)


def kubbeli_somun(bas, karin):
    """Madenci arının kubbeli somundan kaskı, alın lambası ve önündeki matkap ucu."""
    don = Matrix.Translation((0, -.405, .125)) @ Matrix.Rotation(math.radians(13), 4, "X"); l = []
    l.append(donustur(egri("somun", altigen(.355), [daire(.245, 40, ters=True)], kalin=.15, pah=.018, mat="pas_sari", pahcoz=2), don @ Matrix.Translation((0, 0, .06))))
    l.append(donustur(boru("kubbe", [(0, 0, .12 + .235 * math.sin(b)) for b in [math.pi * .5 * i / 16 for i in range(17)]], [.285 * math.cos(math.pi * .5 * i / 16) + .003 for i in range(17)], 40, "pas_sari", yukari=(0, 1, 0), kapak=False), don))
    l.append(donustur(boru("sira", [(.292 * math.cos(a), .292 * math.sin(a), .135) for a in [2 * math.pi * i / 48 for i in range(49)]], [.022] * 49, 8, "pirinc"), don))
    for s, _ in YANLAR: l.append(boru(f"kayis{s}", catmull([(s * .27, -.40, .12), (s * .285, -.42, -.05), (s * .19, -.47, -.20), (0, -.50, -.255)], 18), [(.020, .008)] * 19, 8, "deri", yukari=(0, 1, 0)))
    lamba = don @ Matrix.Translation((0, -.215, .285)) @ Matrix.Rotation(math.radians(-6), 4, "X")
    l.append(donustur(boru("lamba", [(0, y, 0) for y in (.09, .06, -.06, -.10, -.085)], [.05, .085, .105, .11, .09], 26, "pirinc", yukari=(0, 0, 1)), lamba)); l.append(donustur(elips("isik", (0, -.088, 0), (.090, .030, .090), 22, 12, "isik_sari"), lamba))
    bagla(birlestir("bas_kask", l), BOYUN, bas)
    M = Vector((0, -.66, .135)); m = [boru("yuva", [M + Vector((0, y, 0)) for y in (.06, .03, -.05, -.07)], [.10, .125, .125, .10], 24, "demir_dovme", yukari=(0, 0, 1)),
        boru("uc", [M + Vector((0, -.06 - .60 * i / 40, 0)) for i in range(41)], [(.092 if i < 24 else .092 * (1 - (i - 24) / 16.4)) + .003 for i in range(41)], 26, "celik", yukari=(0, 0, 1), sekil=lambda t, a: 1 - .34 * max(0, math.sin(2 * a - t * 24)) ** 1.5)]
    bagla(birlestir("matkap", m), M, bas)


def kagit_sapka(bas, karin):
    """Paraşütçü arının gazete kâğıdından katlanmış şapkası ve tohumu tutan kayışları."""
    L, W, H = .43, .30, .40; N = 28; l = []; don = Matrix.Translation((0, -.395, .150)) @ Matrix.Rotation(math.radians(12), 4, "X")
    def on(x, s, t): k = abs(x); return Vector((x * L, s * W * (1 - k ** 1.7) * (1 - t) ** .85 + s * .012, H * t * (1 - .82 * k ** 1.15) + .05 * k * (1 - t)))
    def yuzey(ad, f, mat, M=8):
        v = []; uv = []; y = []
        for i in range(N + 1):
            for j in range(M + 1): v.append(f(i / N * 2 - 1, j / M)); uv.append((i / N * 5, j / M * 3))
        for i in range(N):
            for j in range(M): k = i * (M + 1) + j; y.append((k, k + M + 1, k + M + 2, k + 1))
        l.append(donustur(kalinlastir(nesne(ad, v, y, uv, mat=mat, kaynak=False), .008), don))
    for s, _ in YANLAR:
        yuzey(f"on{s}", lambda x, t: on(x, s, t), "kagit_beyaz")
        yuzey(f"kenar{s}", lambda x, t: on(x, s, .02 + .30 * t) + Vector((0, s * (.018 + .040 * t), 0)), "kagit_kirmizi", 4)
        for q in range(5):      # gazetenin satırları
            z = .42 + .075 * q
            if q == 2: continue
            m = [on(-.42 + .84 * i / 12 * (1 - .10 * q), s, z) + Vector((0, s * .012, 0)) for i in range(13)]; l.append(donustur(boru("satir", m, [(.006, .010)] * 13, 4, "goz_bebek", yukari=(0, 0, 1)), don))
    bagla(birlestir("bas_sapka", l), BOYUN, bas)
    k = []
    for s, _ in YANLAR:
        k.append(boru(f"kayis{s}", catmull([(s * .05, .10, .44), (s * .26, .06, .28), (s * .37, .02, .02), (s * .28, .00, -.22), (s * .05, .00, -.34)], 22), [(.026, .009)] * 23, 8, "deri", yukari=(0, 1, 0)))
        k.append(boru(f"kayis2{s}", catmull([(s * .05, .10, .44), (s * .24, -.12, .30), (s * .33, -.24, .06), (s * .22, -.28, -.16), (s * .03, -.22, -.30)], 22), [(.022, .008)] * 23, 8, "deri", yukari=(0, 1, 0)))
    k.append(boru("halka", [(.075 * math.cos(a), .10, .52 + .075 * math.sin(a)) for a in [2 * math.pi * i / 26 for i in range(27)]], [.017] * 27, 8, "pirinc", yukari=(0, 1, 0)))
    birlestir("kayis", k)


if __name__ == "__main__":
    cikis = sys.argv[sys.argv.index("--") + 1]
    istenen = os.environ.get("ARI")
    if istenen:      # yalnızca bir tanesi
        _ari = ari
        def ari(dosya, *a, **b): return _ari(dosya, *a, **b) if dosya[:-4] in istenen.split(",") else None
    ari("ari.glb")
    ari("sovalye_ari.glb", mizrakli, antenli=False)
    ari("sovalye_kilic.glb", kilicli, antenli=False, altin=(.98, .52, .10), krem=(1.0, .76, .42))
    ari("igneci.glb", igne_yastigi, altin=(1.0, .50, .06), krem=(1.0, .74, .34), koyu=(.10, .016, .020), sis=.78, boy=1.10, halka=7, polen=False)
    ari("akinci.glb", pilot, altin=(.96, .60, .16), krem=(.96, .84, .60), koyu=(.030, .040, .075), sis=.86, boy=1.06, kanat_boyu=1.16, antenli=False, polen=False)
    ari("tombul.glb", ceviz, altin=(1.0, .66, .16), krem=(1.0, .90, .62), koyu=(.10, .050, .025), sis=1.62, boy=.98, gogus_olcek=(1.18, 1.06, 1.14), kanat_boyu=.90, bacak_boyu=1.10, antenli=False)
    ari("madenci.glb", kubbeli_somun, altin=(.86, .50, .14), krem=(.95, .76, .46), koyu=(.075, .050, .040), sis=1.12, boy=.92, gogus_olcek=(1.06, 1.0, 1.05), kanat_boyu=.95, antenli=False, polen=False)
    ari("parasutcu.glb", kagit_sapka, altin=(.98, .70, .30), krem=(1.0, .90, .70), koyu=(.16, .085, .050), sis=.94, boy=.88, gogus_olcek=(1.08, .98, 1.06), kanat_boyu=.80, antenli=False, polen=False)
