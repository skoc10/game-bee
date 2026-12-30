"""Silahlar ve toplanan küçük eşyalar.

Silahlar +X yönünde uzar, keskin ağızları -Y'dedir, tutulan yerleri sıfır noktasıdır;
tut() onları kahramanın elindeki yöne çevirir. Ok ve iğnenin ucu öne (-Y) bakar.
"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ortak import *
from insan import TUTUS

cikis = sys.argv[sys.argv.index("--") + 1]
DIK = (0, 1, 0)


def yeni(tohum=3):
    random.seed(tohum); sifirla()


def bitir(ad, olcek=1.0, don=None):
    o = birlestir(ad, [o for o in bpy.context.scene.objects if o.type == "MESH"])
    donustur(o, Matrix.Scale(olcek, 4) @ (don if don else Matrix())); disa(os.path.join(cikis, ad + ".glb"))


def tut(ad): bitir(ad, 1.0, TUTUS)


def agizli(ad, n, x, ust, alt, kalin, mat, agiz=None, agiz_pay=.22):
    """Baklava kesitli bıçak: sırtı yukarıda, ağzı aşağıda. x, ust, alt, kalin: t -> sayı."""
    def dizi(p0, p1, m, son):
        v = []; f = []; uv = []; K = 6
        for i in range(n + 1):
            t = i / n; X = x(t); u, a, h = ust(t), alt(t), kalin(t) / 2; y = lambda q: a + (u - a) * q
            kesit = [(y(1), 0), (y(.92), h * .75), (y(.45), h), (y(agiz_pay), h * .62), (y(0), 0), (y(agiz_pay), -h * .62), (y(.45), -h), (y(.92), -h * .75)]
            for k, (yy, z) in enumerate(kesit): v.append((X, yy, z)); uv.append((t, k / 8))
        for i in range(n):
            for k in range(8): b = i * 8; f.append((b + k, b + (k + 1) % 8, b + 8 + (k + 1) % 8, b + 8 + k))
        f.append(tuple(range(8))[::-1]); f.append(tuple(n * 8 + k for k in range(8)))
        return nesne(ad, v, f, uv, mat=mat)
    o = yumusat_aci(dizi(0, 1, mat, True), 24)
    if agiz:  # keskin şerit
        v = []; f = []; uv = []
        for i in range(n + 1):
            t = i / n; X = x(t); u, a, h = ust(t), alt(t), kalin(t) / 2; ya = a + (u - a) * agiz_pay
            for yy, z in ((ya, h * .62 + .0012), (a - .002, 0), (ya, -h * .62 - .0012)): v.append((X, yy, z)); uv.append((t, 0))
        for i in range(n): b = i * 3; f += [(b, b + 1, b + 4, b + 3), (b + 1, b + 2, b + 5, b + 4)]
        nesne(ad + "_agiz", v, f, uv, mat=agiz, kaynak=False)
    return o


def sap(x0, x1, r, ip="kirmizi_ip", adet=48):
    """İple sarılmış kabza."""
    boru("sap", [(x0 + (x1 - x0) * i / 6, 0, 0) for i in range(7)], [r * .8] * 7, 12, "ahsap_koyu")
    boru("sargi", [(x0 + (x1 - x0) * i / adet, 0, 0) for i in range(adet + 1)], [(r + r * .16 * abs(math.sin(i * 1.18)), r * .86 + r * .16 * abs(math.sin(i * 1.18))) for i in range(adet + 1)], 14, ip)


# ================================================================ kılıçlar

# --- Kor Kılıcı: ortası yarıklı jilet, ağzı kızgın; dibinde köz parçası
yeni(4)
L = [(.12, -.085), (.98, -.085), (1.06, -.03), (1.10, .035), (1.04, .085), (.12, .085)]
yarik = [(.30, 0), (.33, .018), (.42, .018), (.45, .030), (.50, .030), (.53, .018), (.66, .018), (.69, .030), (.74, .030), (.77, .018), (.88, .018), (.91, 0)]
yarik = yarik + [(x, -y) for x, y in yarik[1:-1][::-1]]
yumusat_aci(egri("jilet", L, [yarik], kalin=.010, pah=.006, mat="jilet", pahcoz=1), 30)
egri("kizgin", [(.16, -.099), (.98, -.099), (1.075, -.03), (1.045, -.022), (.97, -.074), (.16, -.074)], kalin=.026, pah=.001, mat="kor_agiz", pahcoz=0)
egri("yarik_koru", [(x, y * .93) for x, y in yarik], kalin=.008, pah=.0, mat="kor_agiz", pahcoz=0)
for i, (x, y, z, r) in enumerate(((.105, .0, .0, .085), (.085, .070, .020, .052), (.085, -.075, -.012, .056), (.150, .035, -.042, .040), (.140, -.030, .046, .044))): tas(f"koz{i}", (x, y, z), r, "komur_kor", .5)
sap(.04, -.17, .027, "ip"); tas("topuz", (-.20, 0, 0), .050, "komur_kor", .4)
tut("silah_kor")

# --- Altın Kılıç: bilenmiş paradan eğri pala
yeni(5)
egr = lambda t: .16 * math.sin(math.pi * .52 * t) ** 1.6
agizli("altin", 26, lambda t: .10 + .98 * t, lambda t: .052 + egr(t) + .035 * math.sin(math.pi * t) - .070 * yum(.86, 1, t), lambda t: -.066 + egr(t) - .050 * math.sin(math.pi * min(1, t * 1.1)) + .055 * yum(.80, 1, t), lambda t: .040 * (1 - .72 * t), "altin_parlak", "keskin", .26)
for q in range(5): donustur(egri(f"petek{q}", altigen(.034), [altigen(.024, ters=True)], kalin=.046, pah=.003, mat="para"), Matrix.Translation((.20 + .115 * q, .010 + egr(.10 + .115 * q / .98) * .95, 0)))
para = donustur(egri("kabza_para", [(r * math.cos(a), r * math.sin(a)) for a, r in ((2 * math.pi * i / 96, .128 - .005 * (i % 2)) for i in range(96))], kalin=.026, pah=.007, mat="para", pahcoz=1), Matrix.Translation((.085, 0, 0)) @ Matrix.Rotation(math.pi / 2, 4, "Y") @ Matrix.Scale(.62, 4, (1, 0, 0)))
sap(.06, -.16, .026); donustur(egri("topuz", altigen(.044), kalin=.030, pah=.010, mat="altin_parlak"), Matrix.Translation((-.185, 0, 0)))
tut("silah_altin")

# --- Demir Kılıç: yassı dövülmüş dev çivi; çivinin başı topuzdur
yeni(6)
kab = lambda t: 1 + .035 * math.sin(t * 31) + .025 * math.sin(t * 57 + 1)
agizli("demir", 34, lambda t: .13 + 1.02 * t, lambda t: (.098 * kab(t) if t < .86 else .098 * kab(t) * (1 - (t - .86) / .14) ** .8 - .005), lambda t: -(.098 * kab(t + .3) if t < .82 else .098 * kab(t + .3) * (1 - ((t - .82) / .18) ** 1.4)), lambda t: .062 * (1 - .45 * t), "demir_dovme", "celik", .20)
boru("govde", [(-.02, 0, 0), (.05, 0, 0), (.10, 0, 0), (.17, 0, 0)], [.036, .038, .046, .030], 4, "demir_dovme", sekil=lambda t, a: 1.15)
for q in range(4): boru(f"bogum{q}", [(.045 + .018 * q, .042 * math.cos(a), .042 * math.sin(a)) for a in [2 * math.pi * i / 24 for i in range(25)]], [.0085] * 25, 8, "demir_dovme", yukari=(1, 0, 0))
sap(.03, -.17, .029, "ip"); boru("civi_basi", [(-.165, 0, 0), (-.172, 0, 0), (-.196, 0, 0), (-.204, 0, 0)], [.060, .082, .084, .070], 28, "demir_dovme")
tut("silah_demir")

# --- Bal Kılıcı: donmuş bal; kabzası bal kepçesi
yeni(7)
agizli("bal", 40, lambda t: .11 + 1.0 * t, lambda t: (.088 + .016 * math.sin(t * 9)) * (1 - max(0, (t - .84) / .16) ** 1.6), lambda t: -(.090 + .014 * math.sin(t * 11 + 1)) * (1 - max(0, (t - .84) / .16) ** 1.6) - .002, lambda t: .080 * (1 - .5 * t), "bal_parlak", None, .18)
for x, b in ((.26, .10), (.45, .14), (.62, .075), (.80, .11)): boru(f"damla{x}", [(x, -.070 - b * i / 12, 0) for i in range(13)], [ara([.026, .015, .013, .024, .004], i / 12) for i in range(13)], 12, "bal_parlak", yukari=(1, 0, 0))
for q in range(9): elips(f"kabarcik{q}", (.18 + .09 * q, .03 * math.sin(q * 2.1), .012 * math.cos(q * 1.7)), (.014, .014, .014), 12, 8, "balmumu")
for q in range(4): boru(f"kepce{q}", [(.105 - .036 * q + d, 0, 0) for d in (-.013, -.008, .008, .013)], [.050 - .004 * q, .066 - .005 * q, .066 - .005 * q, .050 - .004 * q], 26, "ahsap_acik")
boru("kepce_sap", [(.12 - .32 * i / 14, 0, 0) for i in range(15)], [ara([.040, .026, .023, .025, .030, .018], i / 14) for i in range(15)], 16, "ahsap_acik")
tut("silah_bal")

# --- Cam Kılıç: kumdan eritilmiş, köşeli kırık cam
yeni(8)
P = [(.10, -.060), (.34, -.096), (.52, -.078), (.80, -.098), (1.13, .030), (.90, .064), (.70, .046), (.46, .088), (.24, .056), (.10, .058)]
v = [(x, y, 0) for x, y in P]; orta = [(.16, 0, .036), (.40, -.004, .046), (.62, -.012, .040), (.86, -.012, .028)]
v += [(x, y, z) for x, y, z in orta] + [(x, y, -z) for x, y, z in orta]; f = []; n = len(P); esle = [0, 1, 1, 2, 3, 3, 2, 2, 1, 0]
for yuz in (0, 1):
    b = n + 4 * yuz
    for i in range(n):
        j = (i + 1) % n; a0, a1 = esle[i], esle[j]; q = [i, j, b + a1] if a0 == a1 else [i, j, b + a1, b + a0]
        f.append(tuple(q if yuz == 0 else q[::-1]))
o = nesne("cam", v, f, [(x, y) for x, y, _ in v], mat="cam"); yumusat_aci(o, 5)
for i, (x, y, z, r) in enumerate(((.10, .0, .0, .064), (.105, .052, .018, .040), (.10, -.055, -.012, .042), (.135, .02, -.036, .030))): tas(f"kumtasi{i}", (x, y, z), r, "kum_beden", .8)
sap(.05, -.17, .026, "ip"); elips("topuz", (-.198, 0, 0), (.036, .036, .036), 20, 14, "cam")
tut("silah_cam")

# --- Mızrak: yorgan iğnesi; ucu +2,0'da, deliği arkada
yeni(9)
boru("igne", [(-.62 + 2.66 * i / 60, 0, 0) for i in range(61)], [ara([.014, .034, .040, .034, .032, .030, .028, .025, .020, .012, .0015], i / 60) for i in range(61)], 18, "celik")
delik = [(-.565 + .060 * math.cos(a), .0, .017 * math.sin(a)) for a in [2 * math.pi * i / 28 for i in range(29)]]
boru("delik", delik, [.012] * 29, 10, "celik", yukari=(0, 1, 0))
boru("sargi", [(-.24 + .48 * i / 110, 0, 0) for i in range(111)], [.041 + .006 * abs(math.sin(i * 1.05)) for i in range(111)], 16, "kirmizi_ip")
boru("ip", catmull([(-.565, .02, .0), (-.60, -.05, .01), (-.66, -.16, .03), (-.64, -.28, .02), (-.70, -.36, .04)], 24), [.010] * 25, 8, "kirmizi_ip")
boru("ip2", catmull([(-.565, -.02, .0), (-.56, -.09, -.02), (-.60, -.20, -.03), (-.55, -.30, -.01)], 24), [.010] * 25, 8, "kirmizi_ip")
for q in range(3): boru(f"bant{q}", [(.27 + .035 * q + d, 0, 0) for d in (-.010, -.006, .006, .010)], [.036, .046, .046, .036], 18, "pirinc")
tut("silah_mizrak")

# --- Yay: saç tokası. Kolları ±Y'de, ipi -X'te; ip iki parçadır, gerilirken kod çevirir
yeni(10)
parca("govde", None)
for s in (1, -1):
    kol = catmull([(.030, 0, 0), (.045, s * .12, 0), (.010, s * .28, 0), (.050, s * .40, 0), (.0, s * .54, 0), (-.090, s * .70, 0), (-.085, s * .77, 0)], 40)
    boru(f"kol{s}", kol, [(ara([.034, .036, .030, .027, .024, .020, .016], i / 40), ara([.022, .020, .017, .016, .015, .014, .014], i / 40)) for i in range(41)], 14, "plastik_kirmizi", yukari=(1, 0, 0))
    boru(f"serit{s}", [p + Vector((.018, 0, 0)) for p in kol[4:34]], [.0065] * 30, 8, "altin_parlak", yukari=(1, 0, 0))
    elips(f"uc{s}", (-.085, s * .775, 0), (.026, .026, .026), 18, 12, "camtop")
boru("sargi", [(.038 + .003 * math.sin(i), -.095 + .19 * i / 44, 0) for i in range(45)], [(.038 + .004 * abs(math.sin(i * 1.1)), .028 + .004 * abs(math.sin(i * 1.1))) for i in range(45)], 14, "ip", yukari=(1, 0, 0))
elips("cicek_orta", (.088, 0, 0), (.022, .028, .028), 16, 10, "cicek_orta")
for q in range(6): a = q * math.pi / 3; donustur(elips(f"yaprak{q}", (0, 0, 0), (.007, .026, .020), 14, 8, "petal_beyaz"), Matrix.Translation((.080, .042 * math.cos(a), .042 * math.sin(a))) @ Matrix.Rotation(a, 4, "X"))
for ad, s in (("ip_ust", 1), ("ip_alt", -1)):
    # birim boyda (1 m), kökü tokanın ucunda; kod uzunluğunu ve yönünü ayarlar
    parca(ad, "govde", TUTUS.to_3x3() @ Vector((-.085, s * .765, 0)), (0, 0, 0)); boru("tel", [(0, 0, -i / 4) for i in range(5)], [.0052] * 5, 8, "ip", yukari=DIK)
parca_g = [o for o in bpy.context.scene.objects if o["parca"] == "govde"]
for o in parca_g: donustur(uygula(o), TUTUS)
parcalari_kur(); disa(os.path.join(cikis, "silah_yay.glb"))


def ok(z=0.0, x=0.0, boy=.92):
    """Ucu -Y'de; ortası sıfırda."""
    y0 = boy * .55
    boru("cop", [(x, y0 - boy * i / 8, z) for i in range(9)], [.0115] * 9, 10, "ahsap_acik")
    boru("uc", [(x, y0 - boy * .93, z), (x, y0 - boy * .97, z), (x, y0 - boy * 1.10, z)], [.015, .013, .001], 12, "celik")
    elips("bas", (x, y0 - boy * .93, z), (.024, .020, .024), 16, 10, "camtop")
    for q in range(3):
        a = q * 2 * math.pi / 3 + .5; d = Vector((math.cos(a), 0, math.sin(a))); K = [Vector((x, y0 - .02, z)), Vector((x, y0 - .20, z)), Vector((x, y0 - .15, z)) + d * .052, Vector((x, y0 + .02, z)) + d * .056]
        kalinlastir(nesne(f"tuy{q}", K, [(0, 1, 2, 3)], [(0, 0), (1, 0), (1, 1), (0, 1)], mat="petal_beyaz", kaynak=False), .003)


yeni(11); ok(); bitir("silah_ok")

# --- İkiz Kılıç: yalnızca çanta ve demircide görünen çapraz makas (kahramanın elindeki onun modelindedir)
from insan import makas
yeni(13)
for s_ in (1, -1):
    for o in makas(): donustur(o, Matrix.Rotation(math.radians(s_ * 24), 4, "Z") @ Matrix.Translation((-.32, 0, s_ * .02)) @ Matrix.Diagonal((1, s_, s_, 1)))
bitir("silah_makas", 1.0, TUTUS)

# --- Ayak Bıçağı: kalemtıraş bıçağı, çizmenin burnuna bağlanır (Blender: +Z yukarı, -Y öne)
yeni(12)
L = [(-.050, .02), (.050, .02), (.050, -.115), (.040, -.128), (-.040, -.128), (-.050, -.115)]
o = egri("bicak", L, [daire(.017, 18, 0, -.030, True), daire(.008, 12, -.028, -.075, True), daire(.008, 12, .028, -.075, True)], kalin=.008, pah=.004, mat="celik", pahcoz=1); yumusat_aci(o, 30)
donustur(o, Matrix.Translation((0, -.170, -.045)) @ Matrix.Rotation(math.radians(-10), 4, "X"))
o = egri("agiz", [(-.050, -.112), (.050, -.112), (.041, -.140), (-.041, -.140)], kalin=.017, pah=.0004, mat="keskin", pahcoz=0); donustur(o, Matrix.Translation((0, -.170, -.045)) @ Matrix.Rotation(math.radians(-10), 4, "X"))
boru("vida", [(0, -.197, -.052), (0, -.197, -.044), (0, -.197, -.026), (0, -.197, -.020)], [.018, .024, .024, .016], 18, "pirinc", yukari=DIK)
for q, y in enumerate((-.055, -.105)): boru(f"kayis{q}", [(.098 * math.cos(a), y, -.047 + .062 * math.sin(a)) for a in [2 * math.pi * i / 32 for i in range(33)]], [(.0075, .016)] * 33, 10, "deri_acik", yukari=DIK)
bitir("silah_ayak_bicagi")

# ================================================================ malzemeler ve özler

yeni(13)  # para: çapı 0,38
prof = [(0, .022), (.150, .022), (.158, .034), (.182, .034), (.190, .024), (.190, -.024), (.182, -.034), (.158, -.034), (.150, -.022), (0, -.022)]; S = 60; v = []; uv = []; f = []
for i, (r, z) in enumerate(prof):
    for j in range(S + 1): a = 2 * math.pi * j / S; q = r - (.005 if j % 2 and r > .185 else 0); v.append((q * math.cos(a), z, q * math.sin(a))); uv.append((j / S, i / 9))
for i in range(len(prof) - 1):
    for j in range(S): k = i * (S + 1) + j; f.append((k, k + 1, k + S + 2, k + S + 1))
yumusat_aci(nesne("para", v, f, uv, mat="para"), 30)
for y in (.022, -.022):
    for a in range(7):
        c = (0, 0) if a == 6 else (.078 * math.cos(a * math.pi / 3 + math.pi / 6), .078 * math.sin(a * math.pi / 3 + math.pi / 6)); donustur(egri(f"k{y}{a}", altigen(.040, *c), [altigen(.029, *c, ters=True)], kalin=.012, pah=.003, mat="para", pahcoz=1), Matrix.Translation((0, y, 0)) @ Matrix.Rotation(math.pi / 2, 4, "X"))
bitir("esya_para")

yeni(14)  # iğne: ucu -Y'de
boru("govde", [(0, .26 - .62 * i / 20, 0) for i in range(21)], [.0135 if i < 16 else .0135 * (1 - (i - 15.8) / 4.3) for i in range(21)], 12, "celik"); elips("bas", (0, .285, 0), (.058, .058, .058), 24, 16, "camtop"); bitir("esya_igne")

yeni(15)  # balmumu: bir avuç petek gözü
for i, (x, y) in enumerate([(0, 0)] + [(.150 * math.cos(a * math.pi / 3 + math.pi / 6), .150 * math.sin(a * math.pi / 3 + math.pi / 6)) for a in range(5)]):
    h = .12 + .05 * math.sin(i * 2.3); donustur(egri(f"goz{i}", altigen(.088, x, y), [altigen(.060, x, y, ters=True)], kalin=h, pah=.010, mat="balmumu"), Matrix.Translation((0, 0, h / 2)))
    egri(f"dip{i}", altigen(.066, x, y), kalin=h * (.4 if i % 2 else .8), pah=.0, mat="balmumu" if i % 2 else "bal_parlak").location = (0, 0, h * .4)
bitir("esya_balmumu", 1.0, Matrix.Rotation(math.radians(62), 4, "X") @ Matrix.Translation((0, 0, -.06)))

yeni(16)  # kömür
tas("k0", (0, 0, 0), .165, "komur_kor", .7, 3, (1.1, .9, .85)); tas("k1", (.13, .05, -.05), .085, "komur", .6); tas("k2", (-.12, -.06, -.06), .080, "komur", .6); bitir("esya_komur")

yeni(17)  # bal kristali
for i, (x, y, b, r, eg, yn) in enumerate(((0, 0, .36, .070, 0, 0), (.075, .02, .24, .050, 24, 0), (-.070, .03, .27, .052, 22, 180), (.01, .080, .21, .045, 24, 90), (.02, -.075, .19, .044, 26, -90))):
    v = []; f = []
    for z, q in ((0, .8), (b * .22, 1), (b * .74, .92)): v += [(r * q * math.cos(k * math.pi / 3), r * q * math.sin(k * math.pi / 3), z) for k in range(6)]
    v += [(0, 0, b), (0, 0, -.02)]
    for q in range(2): f += [(q * 6 + k, q * 6 + (k + 1) % 6, q * 6 + 6 + (k + 1) % 6, q * 6 + 6 + k) for k in range(6)]
    f += [(12 + k, 12 + (k + 1) % 6, 18) for k in range(6)] + [((k + 1) % 6, k, 19) for k in range(6)]
    donustur(yumusat_aci(nesne(f"kr{i}", v, f, [(p[0] * 3, p[2] * 3) for p in v], mat="bal_parlak"), 10), Matrix.Translation((x, y, -.14)) @ Matrix.Rotation(math.radians(yn), 4, "Z") @ Matrix.Rotation(math.radians(eg), 4, "Y"))
bitir("esya_bal_kristali")

yeni(18)  # demir: somun ve cıvata
donustur(yumusat_aci(egri("somun", altigen(.150), [daire(.078, 28, ters=True)], kalin=.095, pah=.012, mat="pas_gri", pahcoz=1), 30), Matrix.Rotation(math.radians(74), 4, "X"))
donustur(birlestir("civata", [yumusat_aci(egri("cb", altigen(.085), kalin=.055, pah=.010, mat="demir_dovme", pahcoz=1), 30), boru("cg", [(0, 0, -.27 + .25 * i / 40) for i in range(41)], [.040 + .006 * math.sin(i * 1.6) for i in range(41)], 14, "demir_dovme", yukari=DIK)]), Matrix.Translation((.10, -.06, .06)) @ Matrix.Rotation(math.radians(58), 4, "Y"))
bitir("esya_demir")


def oz(ad, isik, kabuk):
    """Boss özü: ışıyan bir çekirdek ve çevresinde o boss'un malzemesinden parçalar."""
    yeni(19); elips("cekirdek", (0, 0, 0), (.095, .095, .095), 28, 18, isik)
    for i in range(12):
        z = 1 - 2 * (i + .5) / 12; r = math.sqrt(1 - z * z); a = i * 2.39996; d = Vector((r * math.cos(a), r * math.sin(a), z)); kabuk(i, d, Matrix.Translation(d * .165) @ d.to_track_quat("Z", "Y").to_matrix().to_4x4())
    bitir(ad)


oz("esya_oz_para", "goz_altin", lambda i, d, M: donustur(egri(f"p{i}", daire(.056, 26), [altigen(.024, ters=True)], kalin=.012, pah=.005, mat="para", pahcoz=1), M))
oz("esya_oz_komur", "kor_agiz", lambda i, d, M: tas(f"p{i}", d * .150, .052, "komur_kor", .6, 2))
oz("esya_oz_demir", "goz_buz", lambda i, d, M: donustur(boru(f"p{i}", [(0, 0, -.03), (0, 0, .02), (0, 0, .095)], [.030, .024, .002], 4, "demir_dovme", yukari=DIK), M))
oz("esya_oz_bal", "goz_altin", lambda i, d, M: donustur(elips(f"p{i}", (0, 0, 0), (.050, .050, .030 + .012 * (i % 3)), 18, 12, "bal_parlak", eksen="Z"), M))
oz("esya_oz_kum", "goz_buz", lambda i, d, M: donustur(boru(f"p{i}", [(.05 * math.cos(k * .5) * (1 - k / 14), .05 * math.sin(k * .5) * (1 - k / 14), -.02 + .007 * k) for k in range(13)], [.013 * (1 - k / 14) + .002 for k in range(13)], 8, "kum_beden"), M))

# ================================================================ kullanılanlar

yeni(20)  # bopçu: kızgın mısır tanesi
boru("tane", [(0, 0, -.150 + .30 * i / 22) for i in range(23)], [(ara([.030, .060, .100, .126, .128, .104, .030], i / 22), ara([.026, .050, .076, .090, .092, .078, .026], i / 22)) for i in range(23)], 28, "misir", yukari=DIK)
elips("uc", (0, 0, -.146), (.044, .036, .032), 18, 10, "petal_beyaz", eksen="Z"); elips("oz", (0, -.080, -.02), (.055, .022, .070), 18, 12, "misir_oz", eksen="Z")
bitir("esya_bopcu")

yeni(21)
for z, x in ((0, 0), (.035, .045), (.035, -.045)): ok(z, x, .62)
boru("bag", [(.066 * math.cos(a), .02 + .012 * math.sin(a * 2.5), .012 + .050 * math.sin(a)) for a in [2 * math.pi * i / 60 for i in range(61)]], [.012] * 61, 8, "kirmizi_ip", yukari=DIK); bitir("esya_ok", 1.0, Matrix.Rotation(math.radians(50), 4, "X"))

yeni(22)  # nektar: çan çiçeğinden şişe
boru("can", [(0, 0, -.14 + .30 * i / 24) for i in range(25)], [ara([.030, .085, .112, .100, .085, .108, .140], i / 24) for i in range(25)], 30, "petal_pembe", yukari=DIK, kapak=False, sekil=lambda t, a: 1 + .10 * max(0, t - .72) * 3.5 * math.cos(5 * a))
elips("nektar", (0, 0, .085), (.090, .090, .014), 26, 8, "bal_parlak", eksen="Z"); elips("dip", (0, 0, -.135), (.040, .040, .030), 18, 10, "sap", eksen="Z")
for q in range(5): a = q * 2 * math.pi / 5; donustur(elips(f"canak{q}", (0, 0, 0), (.020, .008, .062), 12, 10, "sap", eksen="Z"), Matrix.Rotation(a, 4, "Z") @ Matrix.Translation((0, -.080, -.090)) @ Matrix.Rotation(math.radians(38), 4, "X"))
boru("kulp", catmull([(.09, 0, .10), (.17, 0, .08), (.175, 0, -.02), (.085, 0, -.06)], 16), [.012] * 17, 8, "sap", yukari=DIK); bitir("esya_nektar")

# ================================================================ altın sandıktan çıkan kalıcı gelişmeler

yeni(23)  # can: petek madalyon
yumusat_aci(egri("cerceve", altigen(.215), [altigen(.165, ters=True)], kalin=.050, pah=.012, mat="altin_parlak"), 30)
for i, c in enumerate([(0, 0)] + [(.098 * math.cos(a * math.pi / 3 + math.pi / 6), .098 * math.sin(a * math.pi / 3 + math.pi / 6)) for a in range(6)]): egri(f"g{i}", altigen(.052, *c), kalin=.030, pah=.010, mat="bal_parlak" if i else "camtop")
boru("halka", [(.045 * math.cos(a), .235 + .045 * math.sin(a), 0) for a in [2 * math.pi * i / 24 for i in range(25)]], [.011] * 25, 10, "altin_parlak"); bitir("gelisme_can", 1.0, Matrix.Rotation(math.pi / 2, 4, "X"))

yeni(24)  # kanat: ipek makarası ve iki ince kanat
for z in (-.13, .13): boru(f"m{z}", [(0, 0, z + d) for d in (-.022, -.016, .016, .022)], [.100, .118, .118, .100], 30, "ahsap_acik", yukari=DIK)
boru("ip", [(0, 0, -.108 + .216 * i / 60) for i in range(61)], [.086 + .006 * abs(math.sin(i * 1.3)) for i in range(61)], 24, "camtop_mavi", yukari=DIK)
for s in (1, -1): kanat(f"k{s}", .34, .20, (s * .08, .02, .05), (6, 34, 70), s)
bitir("gelisme_kanat")

yeni(25)  # kibrit: uzun kibritler ve kutusu
b = [(-.13, -.045), (.13, -.045), (.13, .045), (-.13, .045)]; donustur(egri("kutu", b, kalin=.22, pah=.004, mat="kumas_lacivert"), Matrix.Translation((0, 0, -.06))); donustur(egri("etiket", [(-.10, -.03), (.10, -.03), (.10, .03), (-.10, .03)], kalin=.13, pah=0, mat="kagit"), Matrix.Translation((0, 0, -.06)) @ Matrix.Scale(1.55, 4, (0, 1, 0)))
for i, x in enumerate((-.085, -.03, .03, .085)): boru(f"c{i}", dik := [(x, 0, -.02 + (.30 + .03 * (i % 2)) * k / 6) for k in range(7)], [.013] * 7, 6, "kibrit", yukari=DIK); elips(f"b{i}", (x, 0, dik[-1][2] + .012), (.022, .022, .032), 14, 10, "kibrit_bas", eksen="Z")
bitir("gelisme_kibrit")

yeni(26)  # güç: cam bilye
elips("bilye", (0, 0, 0), (.20, .20, .20), 48, 32, "cam", eksen="Z")
for i in range(3): boru(f"girdap{i}", [(.11 * math.sin(k * .22 + i * 2.09) * math.sin(math.pi * k / 24), .11 * math.cos(k * .22 + i * 2.09) * math.sin(math.pi * k / 24), -.15 + .30 * k / 24) for k in range(25)], [(.040 * math.sin(math.pi * k / 24) + .002, .010) for k in range(25)], 10, ("goz_mor", "goz_buz", "goz_altin")[i])
bitir("gelisme_guc")

yeni(27)  # hasar: bileği taşı ve üstünde kıvılcım izli bıçak
donustur(egri("tas", [(-.21, -.075), (.21, -.075), (.21, .075), (-.21, .075)], kalin=.10, pah=.014, mat="tas"), Matrix()); donustur(egri("sirt", [(-.205, -.072), (.205, -.072), (.205, .072), (-.205, .072)], kalin=.05, pah=.01, mat="petal_solgun"), Matrix.Translation((0, 0, -.060)))
donustur(egri("bicak", [(-.24, -.02), (.10, -.03), (.25, .02), (.10, .035), (-.24, .03)], kalin=.010, pah=.005, mat="celik"), Matrix.Translation((.02, 0, .085)) @ Matrix.Rotation(math.radians(20), 4, "X") @ Matrix.Rotation(.3, 4, "Z")); bitir("gelisme_hasar", 1.0, Matrix.Rotation(math.radians(-18), 4, "X"))

yeni(28)  # hız: yaylı çizmeler
for s in (1, -1):
    x = s * .105
    boru(f"cizme{s}", catmull([(x, .070, .06), (x, .030, .078), (x, -.045, .078), (x, -.125, .058), (x, -.170, .048)], 18), [(ara([.045, .072, .074, .072, .040], i / 18), ara([.045, .062, .060, .046, .026], i / 18)) for i in range(19)], 20, "deri_acik")
    boru(f"konc{s}", [(x, .030, .08 + .16 * i / 8) for i in range(9)], [.066, .068, .066, .066, .068, .070, .078, .082, .076], 22, "deri", yukari=DIK)
    boru(f"yay{s}", [(x + .052 * math.cos(k * .62), -.02 + .052 * math.sin(k * .62), -.135 + .145 * k / 44) for k in range(45)], [.0105] * 45, 8, "celik", yukari=DIK); boru(f"pul{s}", [(x, -.02, -.150 + d) for d in (0, .004, .018, .022)], [.050, .068, .068, .05], 24, "plastik_kirmizi", yukari=DIK)
bitir("gelisme_hiz")
