"""Boss'lar. Her biri kendi mekânının malzemesinden yapılmış dev bir arıdır.

Parça adları arilar/ari_bedeni.gd'nin beklediği adlardır. Adı zirh_ ile başlayan parçalar dövüşte kopar.
Ölçü normal arınınkidir; son boyu veri/bosslar.json'daki olcek verir.
"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ortak import *
import ari as A
from ari import YANLAR, KARIN, BOYUN, KARIN_HATTI, BACAKLAR, godot_yeri

cikis = sys.argv[sys.argv.index("--") + 1]
A.cikis = cikis
YUKARI = (0, 1, 0)


def basla(tohum): random.seed(tohum); sifirla()
def bitir(ad): parcalari_kur(); disa(os.path.join(cikis, ad + ".glb"))


def iskelet():
    """Bütün boss'ların ortak eklemleri."""
    parca("govde", None)
    parca("karin", None, KARIN, KARIN); parca("bas", None, BOYUN, BOYUN); parca("bas_goz", "bas", (0, 0, 0), BOYUN)


def bacaklar(cizim, boy=1.0):
    for s, yan in YANLAR:
        for ad, p in BACAKLAR.items():
            k = Vector(p[0]); P = [k + (Vector(q) - k) * boy for q in p]; P = [Vector((s * q.x, q.y, q.z)) for q in P]
            parca(f"bacak_{ad}_{yan}", None, P[0], P[0]); cizim(catmull(P, 30), s, ad)


def kanatlar(mat, boy=1.0, en=1.0, yuk=0.0):
    for s, yan in YANLAR:
        for ad, L, W, kok, yon in (("on", 1.16, .50, (s * .15, -.02, .25 + yuk), (24, 33, -8)), ("arka", .80, .38, (s * .14, .14, .21 + yuk), (44, 20, -6))):
            parca(f"kanat_{ad}_{yan}", None, kok, kok); kanat("zar", L * boy, W * en, kok, yon, s, mat)


def dogrult(nokta, yon, ust=None):
    """Yerel +Z'si verilen yöne bakan yer matrisi."""
    return Matrix.Translation(nokta) @ Vector(yon).to_track_quat("Z", "Y").to_matrix().to_4x4()


def yol_yonu(P, i):
    return (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized()


def sar(n, bas=1.0, son=-1.0):
    """Küre yüzeyine eşit aralıklı yönler."""
    for i in range(n):
        z = bas + (son - bas) * (i + .5) / n; r = math.sqrt(max(0, 1 - z * z)); a = i * math.pi * (3 - 5 ** .5); yield i, Vector((r * math.cos(a), r * math.sin(a), z))


# ================================================================ Para Arısı

def sikke(M, r, kalin=.16, seg=26):
    """UV'si yüzde 0..1, kenarda y = 2 olan tek para."""
    h = r * kalin; prof = [(0, .60), (.80, .60), (.84, 1), (.96, 1), (1.0, .7)]; prof = prof + [(1.0, -.7)] + [(q, -z) for q, z in prof[:-1][::-1]]; v = []; uv = []; f = []
    for i, (q, z) in enumerate(prof):
        for j in range(seg + 1): a = 2 * math.pi * j / seg; v.append(M @ Vector((r * q * math.cos(a), r * q * math.sin(a), h * z))); uv.append((.5 + q * .5 * math.cos(a), .5 + q * .5 * math.sin(a)))
    n = len(prof)
    for i in range(n - 1):
        if i == 4: continue
        for j in range(seg): k = i * (seg + 1) + j; f.append((k, k + 1, k + seg + 2, k + seg + 1))
    b = len(v)
    for i in (4, 5):
        for j in range(seg + 1): v.append(v[i * (seg + 1) + j]); uv.append((j / seg, 2.0))
    for j in range(seg): k = b + j; f.append((k, k + 1, k + seg + 2, k + seg + 1))
    return nesne("sikke", v, f, uv, mat="sikke", kaynak=False)


def pul(c, r, n, boy, egim=20, bas=1.0, son=-1.0, atla=None):
    """Elipsoidi balık pulu gibi paralarla kaplar."""
    for i, d in sar(n, bas, son):
        p = Vector((d.x * r[0], d.y * r[1], d.z * r[2])); nn = Vector((d.x / r[0], d.y / r[1], d.z / r[2])).normalized()
        if atla and atla(d): continue
        ark = Vector((0, 1, -.25)); yan = nn.cross(ark); yan = yan.normalized() if yan.length > .05 else Vector((1, 0, 0)); ileri = yan.cross(nn)
        R = Matrix((yan, ileri, nn)).transposed().to_4x4() @ Matrix.Rotation(math.radians(egim + random.uniform(-7, 7)), 4, "X") @ Matrix.Rotation(random.uniform(0, 6), 4, "Z")
        sikke(Matrix.Translation(Vector(c) + p) @ R, boy * random.uniform(.88, 1.12), .15, 18)


def para_arisi():
    basla(31); iskelet(); parca_don("govde")
    elips("ic", (0, 0, 0), (.30, .33, .29), 32, 22, "para"); pul((0, 0, 0), (.325, .355, .315), 110, .098)
    parca_don("karin"); hat = catmull(KARIN_HATTI, 60); R = [.20, .30, .36, .385, .38, .35, .30, .235, .16, .09]
    for i, r in enumerate(R):
        q = int((i + .4) / len(R) * 60); y = yol_yonu(hat, q); kay = Vector((random.uniform(-.022, .022), 0, random.uniform(-.02, .02)))
        sikke(dogrult(hat[q] + kay, y) @ Matrix.Rotation(random.uniform(-.07, .07), 4, "X") @ Matrix.Rotation(random.uniform(0, 6), 4, "Z"), r, .058 / r, 40)
        if i % 3 == 1: sikke(dogrult(hat[q] + kay + Vector((.10 * (-1) ** i, 0, 0)) + y * .055, y), r * .86, .05 / r, 34)
    boru("igne", [hat[-1] + Vector((0, .02 + .05 * i, -.03 - .055 * i)) for i in range(9)], [.050 * (1 - i / 8.3) + .002 for i in range(9)], 14, "celik")
    parca_don("bas"); BC = Vector((0, -.47, -.02)); elips("kafa", BC, (.225, .165, .215), 30, 20, "para")
    pul(BC, (.250, .185, .235), 46, .082, 24, 1.0, -.75, lambda d: d.y < -.62 and d.z < .45)
    for s, _ in YANLAR:
        g = Vector((s * .135, -.612, .030)); don = Matrix.Rotation(s * math.radians(26), 3, "Z") @ Vector((0, -1, .10)); sikke(dogrult(g, don), .128, .17, 32)
        kas_y = dogrult(g + don.normalized() * .034 + Vector((s * .004, 0, .095)), don) @ Matrix.Rotation(s * math.radians(-26), 4, "Z")
        donustur(egri(f"kas{s}", [(-.115, -.022), (.115, -.022), (.105, .045), (-.105, .045)], kalin=.05, pah=.010, mat="para"), kas_y)
        for q in range(5): u = q / 4; sikke(dogrult(Vector((s * (.13 - .105 * u ** 1.6), -.585 - .13 * math.sin(u * 1.7), -.150 - .13 * u)), (s * .6, -.5, .4 - u)), .062 * (1 - .52 * u), .26, 16)
        P = catmull([(s * .07, -.56, .17), (s * .12, -.70, .36), (s * .20, -.88, .40), (s * .26, -1.02, .28)], 12)
        boru(f"anten{s}", P, [.012] * 13, 8, "altin_parlak")
        for q in (4, 7, 10): sikke(dogrult(P[q], yol_yonu(P, q)), .034, .3, 14)
        sikke(dogrult(P[-1], (s, 0, .2)), .070, .18, 22)
    parca_don("bas_goz")
    for s, _ in YANLAR: don = Matrix.Rotation(s * math.radians(26), 3, "Z"); elips(f"goz{s}", Vector((s * .135, -.612, .030)) + don @ Vector((0, -.012, .0)), (.074, .034, .074), 26, 18, "goz_altin", don=don)
    def bacak(P, s, ad):
        boru("mil", P, [.020] * 31, 8, "altin_parlak"); boy = 30
        for q in range(2, 29, 2): sikke(dogrult(P[q], yol_yonu(P, q)) @ Matrix.Rotation(random.uniform(-.1, .1), 4, "X"), ara([.052, .064, .050, .044, .034, .022], q / boy), .42, 14)
        boru("pence", [P[28], P[29], P[30] + Vector((0, -.03, -.05))], [.026, .018, .002], 8, "celik")
    bacaklar(bacak); kanatlar("kanat_altin", 1.05); bitir("para_arisi")


# ================================================================ Kömür Arısı

def komur_arisi():
    basla(32); iskelet(); parca_don("govde"); elips("ic", (0, 0, 0), (.24, .27, .23), 28, 18, "kor_agiz")
    for i, d in sar(34): tas(f"t{i}", (d.x * .235, d.y * .265, d.z * .225), random.uniform(.105, .145), "komur_kor", .8, 2, (1, 1, .9))
    for i in range(5): tas(f"diken{i}", (random.uniform(-.05, .05), -.18 + .11 * i, .33 + .03 * math.sin(i * 2)), .080 - .006 * i, "komur", .7, 2, (.7, .8, 1.7))
    parca_don("karin"); hat = catmull(KARIN_HATTI, 60); R = [.17, .27, .32, .325, .29, .23, .15, .08]
    boru("ic", hat, [ara([.08, .20, .25, .25, .22, .16, .08, .02], i / 60) for i in range(61)], 22, "kor_agiz")
    for i, r in enumerate(R):
        q = int((i + .5) / len(R) * 60); M = dogrult(hat[q], yol_yonu(hat, q)); n = max(3, int(r * 27))
        for k in range(n): a = 2 * math.pi * (k + .5 * (i % 2)) / n; tas(f"k{i}{k}", M @ Vector((math.cos(a) * r * .84, math.sin(a) * r * .84, random.uniform(-.02, .02))), random.uniform(.085, .115) * (.62 + r * 1.25), "komur_kor", .8, 2, (1, 1.15, 1))
    boru("igne", [hat[-1] + Vector((0, .02 + .05 * i, -.03 - .055 * i)) for i in range(9)], [.055 * (1 - i / 8.3) + .002 for i in range(9)], 10, "kor_agiz")
    parca_don("bas"); BC = Vector((0, -.46, -.02)); tas("kafa", BC, .275, "komur_kor", .55, 4, (1.0, .78, .92))
    for s, _ in YANLAR:
        tas(f"kas{s}", (s * .120, -.625, .128), .108, "komur", .5, 2, (1.15, .55, .42)); tas(f"yanak{s}", (s * .205, -.52, -.135), .105, "komur_kor", .6, 2); tas(f"boynuz{s}", (s * .165, -.42, .245), .090, "komur", .6, 2, (.7, .7, 1.9))
        for q in range(4): u = q / 3; tas(f"cene{s}{q}", (s * (.145 - .10 * u), -.60 - .10 * math.sin(u * 1.6), -.180 - .12 * u), .070 * (1 - .45 * u), "komur", .5, 2)
        P = catmull([(s * .09, -.58, .19), (s * .15, -.74, .35), (s * .22, -.90, .36), (s * .28, -1.0, .24)], 10); boru(f"anten{s}", P, [.018 - .0008 * i for i in range(11)], 6, "komur"); tas(f"antenu{s}", P[-1], .045, "kor_agiz", .4, 2)
    boru("agiz", [(-.085, -.635, -.115), (0, -.665, -.135), (.085, -.635, -.115)], [.018, .034, .018], 10, "kor_agiz")
    parca_don("bas_goz")
    for s, _ in YANLAR: don = Matrix.Rotation(s * math.radians(24), 3, "Z") @ Matrix.Rotation(s * math.radians(22), 3, "Y"); elips(f"goz{s}", (s * .118, -.622, .046), (.078, .045, .050), 22, 14, "goz_kor", don=don)
    def bacak(P, s, ad):
        for a, b, r in ((0, 9, .062), (8, 18, .054), (17, 25, .044), (24, 30, .032)):
            o = (P[a] + P[b]) / 2; d = P[b] - P[a]; donustur(tas("c", (0, 0, 0), r, "komur", .5, 2, (1, 1, d.length * .56 / r)), dogrult(o, d))
        for q in (9, 18, 25): elips("eklem", P[q], (.040, .040, .040), 12, 8, "kor_agiz")
    bacaklar(bacak); kanatlar("kanat_kor", 1.02); bitir("komur_arisi")


# ================================================================ Demir Arı

def levha(ad, c, r, a0, a1, b0, b1, mat, kalin=.022, sis=1.0):
    """Elipsoit yüzeyinden kesilmiş, perçinli zırh parçası. Açılar derecedir; a: çevre, b: tepeden iniş."""
    v = []; uv = []; f = []; X, Y = 18, 12; c = Vector(c)
    P = lambda u, w: c + Vector((math.cos(math.radians(a0 + (a1 - a0) * u)) * math.sin(math.radians(b0 + (b1 - b0) * w)) * r[0] * sis, math.sin(math.radians(a0 + (a1 - a0) * u)) * math.sin(math.radians(b0 + (b1 - b0) * w)) * r[1] * sis, math.cos(math.radians(b0 + (b1 - b0) * w)) * r[2] * sis))
    for i in range(X + 1):
        for j in range(Y + 1): v.append(P(i / X, j / Y) + (P(i / X, j / Y) - c).normalized() * .008 * noise.noise(Vector((i * .4, j * .4, a0)))); uv.append((i / X, j / Y))
    for i in range(X):
        for j in range(Y): k = i * (Y + 1) + j; f.append((k, k + 1, k + Y + 2, k + Y + 1))
    o = kalinlastir(nesne(ad, v, f, uv, mat=mat, kaynak=False), kalin, 1); yumusat_aci(uygula(o), 40)
    for i in range(1, X, 4):
        for w in (.07, .93): p = P(i / X, w); elips("percin", p + (p - c).normalized() * .012, (.016, .016, .016), 10, 6, "demir_dovme")


def demir_arisi():
    basla(33); iskelet(); parca_don("govde"); elips("cekirdek", (0, 0, 0), (.195, .22, .19), 30, 20, "goz_buz")
    for q in range(3):
        a = q * math.pi / 3; boru(f"kafes{q}", [Matrix.Rotation(a, 3, "Y") @ Vector((.265 * math.cos(t), .30 * math.sin(t), 0)) for t in [2 * math.pi * i / 40 for i in range(41)]], [.024] * 41, 8, "demir_dovme", yukari=(math.sin(a), 0, math.cos(a)))
    for s in (-1, 1): boru(f"disli{s}", [(s * .27, 0, 0), (s * .30, 0, 0), (s * .34, 0, 0), (s * .35, 0, 0)], [.165, .185, .185, .16], 60, "pas_gri", yukari=YUKARI, sekil=lambda t, a: 1 + .10 * (1 if math.sin(10 * a) > .1 else 0)); elips(f"mil{s}", (s * .355, 0, 0), (.04, .070, .070), 18, 10, "pirinc")
    boru("yay_boyun", [(.115 * math.cos(i * .55), -.24 - .10 * i / 40, .115 * math.sin(i * .55)) for i in range(41)], [.018] * 41, 8, "celik")
    hat = catmull(KARIN_HATTI, 60); parca_don("karin"); R = [.19, .285, .325, .33, .30, .245, .18]
    boru("omurga", hat[:54], [ara([.12, .20, .235, .24, .20, .10], i / 53) for i in range(54)], 26, "goz_buz")
    for i, r in enumerate(R):
        q = int((i + .5) / len(R) * 58); M = dogrult(hat[q], yol_yonu(hat, q))
        donustur(boru(f"halka{i}", [(0, 0, z) for z in (-.050, -.044, -.020, .020, .044, .050)], [r * k for k in (.90, .96, .92, .92, .96, .90)], 40, "pas_koyu" if i % 2 else "demir_dovme", yukari=YUKARI, kapak=False), M)
        donustur(boru(f"ic{i}", [(0, 0, -.03), (0, 0, .03)], [r * .88, r * .88], 30, "siyah_metal", yukari=YUKARI), M)
    boru("matkap", [hat[-3] + Vector((0, .0 + .42 * i / 30, -.42 * i / 30)) for i in range(31)], [(.085 * (1 - i / 31) + .004) for i in range(31)], 20, "celik", sekil=lambda t, a: 1 + .28 * math.sin(2 * a - t * 26))
    parca_don("bas"); BC = Vector((0, -.46, -.02)); elips("kafa", BC, (.215, .165, .20), 30, 20, "pas_koyu", eksen="Z")
    for s, _ in YANLAR:
        g = Vector((s * .122, -.590, .030)); don = Matrix.Rotation(s * math.radians(20), 3, "Z") @ Vector((0, -1, .02)); M = dogrult(g, don)
        donustur(boru(f"far{s}", [(0, 0, -.05), (0, 0, 0), (0, 0, .035), (0, 0, .048), (0, 0, .040)], [.075, .098, .104, .098, .080], 28, "pirinc", yukari=YUKARI, kapak=False), M)
        P = catmull([(s * .15, -.55, -.13), (s * .20, -.70, -.17), (s * .15, -.84, -.22), (s * .05, -.90, -.24)], 16)
        boru(f"cene{s}", P, [(ara([.055, .062, .050, .026], i / 16), ara([.050, .045, .038, .020], i / 16)) for i in range(17)], 10, "demir_dovme", yukari=(0, 0, 1), sekil=lambda t, a: 1 + (.12 * (1 if math.sin(t * 60) > 0 else 0) if t > .4 else 0))
        boru(f"anten{s}", [Vector((s * (.075 + .10 * i / 60), -.56 - .22 * i / 60, .17 + .16 * i / 60)) + Vector((.024 * math.cos(i * .9), 0, .024 * math.sin(i * .9))) for i in range(61)], [.0085] * 61, 6, "celik"); elips(f"ampul{s}", (s * .178, -.795, .345), (.040, .040, .046), 18, 12, "goz_buz", eksen="Z")
    parca_don("bas_goz")
    for s, _ in YANLAR: don = Matrix.Rotation(s * math.radians(20), 3, "Z"); elips(f"goz{s}", Vector((s * .122, -.590, .030)) + don @ Vector((0, -.030, 0)), (.082, .030, .082), 26, 16, "goz_buz", don=don)
    # kopan zırh
    parca("zirh_govde", None); levha("z1", (0, 0, 0), (.345, .385, .335), 15, 165, 14, 78, "pas_kirmizi"); levha("z2", (0, 0, 0), (.345, .385, .335), 195, 345, 14, 72, "pas_kirmizi")
    for s in (-1, 1): levha(f"z3{s}", (0, 0, 0), (.36, .40, .34), -52 if s > 0 else 128, 52 if s > 0 else 232, 72, 128, "pas_sari")
    parca("zirh_bas", "bas", (0, 0, 0), BOYUN); levha("vizor", BC, (.250, .200, .235), 188, 352, 6, 62, "pas_sari"); levha("ense", BC, (.250, .200, .235), 8, 172, 10, 95, "pas_kirmizi")
    for i, (q, r, mat) in enumerate(((13, .345, "pas_mavi"), (30, .375, "pas_kirmizi"), (46, .315, "pas_mavi"))):
        parca(f"zirh_karin_{i + 1}", "karin", (0, 0, 0), KARIN); p = hat[q]; y = yol_yonu(hat, q); M = dogrult((0, 0, 0), y)
        v = []; uv = []; f = []; X, Y = 26, 8
        for a in range(X + 1):
            for b in range(Y + 1): t = math.radians(-28 + 236 * a / X); z = (b / Y - .5) * .25; rr = r * (1 - .10 * (z * 4) ** 2 - .16 * max(0, z) * 2) + .006 * noise.noise(Vector((a * .5, b * .5, i))); v.append(p + M.to_3x3() @ Vector((math.cos(t) * rr, 0, 0)) * 1.0 + Vector((0, 0, 1)) * math.sin(t) * rr + y * z); uv.append((a / X, b / Y))
        for a in range(X):
            for b in range(Y): k = a * (Y + 1) + b; f.append((k, k + 1, k + Y + 2, k + Y + 1))
        yumusat_aci(uygula(kalinlastir(nesne("levha", v, f, uv, mat=mat, kaynak=False), .022, 1)), 40)
        for a in range(1, X, 4): k = a * (Y + 1) + 1; elips("percin", Vector(v[k]) + (Vector(v[k]) - p).normalized() * .012, (.016, .016, .016), 10, 6, "demir_dovme")
    def bacak(P, s, ad):
        for a, b, r in ((0, 10, .046), (10, 20, .038), (20, 30, .028)): boru("kol", [P[a], P[(a + b) // 2], P[b]], [r * .8, r, r * .7], 8, "pas_gri" if a == 10 else "demir_dovme")
        for q in (10, 20): donustur(egri("somun", altigen(.062), [daire(.024, 14, ters=True)], kalin=.05, pah=.008, mat="pirinc", pahcoz=1), Matrix.Translation(P[q]) @ Matrix.Rotation(math.pi / 2, 4, "Y"))
        for k in (-1, 0, 1): boru("pence", [P[30], P[30] + Vector((k * .03, -.04, -.03)), P[30] + Vector((k * .045, -.07, -.09))], [.016, .013, .002], 6, "celik", yukari=(1, 0, 0))
    bacaklar(bacak); kanatlar("kanat_demir", 1.0); bitir("demir_arisi")


# ================================================================ Bal Arısı

def yumru(o, guc, sik=3.0, kay=0.0):
    """Yüzeyi yumuşak dalgalarla şişirir."""
    for v in o.data.vertices: v.co += v.normal * guc * noise.noise(v.co * sik + Vector((kay, kay * .7, 0)))
    o.data.update(); return o


def akinti(ad, p, boy, r, mat="bal_parlak"):
    boru(ad, [Vector(p) + Vector((.006 * math.sin(i * .7), .004 * i / 14, -boy * i / 14)) for i in range(15)], [r * ara([1.25, .62, .46, .48, .85, .52, .03], i / 14) for i in range(15)], 14, mat, yukari=YUKARI)


def bal_arisi():
    basla(34); iskelet(); parca_don("govde"); yumru(elips("govde_b", (0, 0, 0), (.335, .375, .325), 60, 40, "bal_parlak"), .05)
    for i in range(9): a = random.uniform(0, 6.28); akinti(f"ak{i}", (math.cos(a) * .22, math.sin(a) * .24, -.22), random.uniform(.10, .26), random.uniform(.030, .050))
    for i, (x, y) in enumerate([(0, 0), (.115, 0), (-.115, 0), (.058, .10), (-.058, .10), (.058, -.10), (-.058, -.10)]): donustur(egri(f"petek{i}", altigen(.066, don=math.pi / 6), [altigen(.046, don=math.pi / 6, ters=True)], kalin=.12, pah=.008, mat="balmumu", pahcoz=1), Matrix.Translation((x, y, .325 - 1.2 * (x * x + y * y))) @ Matrix.Rotation(-y * 2.4, 4, "X") @ Matrix.Rotation(x * 2.4, 4, "Y"))
    parca_don("karin"); hat = catmull(KARIN_HATTI, 84); N = 84
    yumru(boru("karin_b", hat, [ara([.12, .27, .345, .37, .345, .28, .18, .04], i / N) * (1 + .09 * math.sin(math.pi * ((i / N * 6) % 1)) ** .7) for i in range(N + 1)], 56, "bal_parlak"), .035, 3.4, 2)
    for i in range(12): q = random.randint(10, 74); a = random.uniform(-.7, .7); akinti(f"akk{i}", hat[q] + Vector((math.sin(a) * .26, 0, -.27 * math.cos(a) * (1 - abs(q - 40) / 70))), random.uniform(.10, .30), random.uniform(.028, .050))
    for i in (1, 2, 3): q = int(i / 4.4 * N); r = .385 - .02 * abs(i - 2); M = dogrult(hat[q], yol_yonu(hat, q)); boru(f"kusak{i}", [M @ Vector((r * math.cos(t), r * math.sin(t), 0)) for t in [2 * math.pi * k / 48 for k in range(49)]], [(.020, .034)] * 49, 8, "balmumu", yukari=tuple(yol_yonu(hat, q)))
    boru("igne", [hat[-1] + Vector((0, .02 + .05 * i, -.03 - .055 * i)) for i in range(9)], [.055 * (1 - i / 8.3) + .002 for i in range(9)], 14, "balmumu")
    parca_don("bas"); yumru(elips("kafa", (0, -.46, -.02), (.268, .205, .25), 48, 32, "bal_parlak"), .035, 3, 5)
    for s, _ in YANLAR:
        don = Matrix.Rotation(s * math.radians(24), 3, "Z") @ Matrix.Rotation(s * math.radians(28), 3, "Y"); boru(f"kas{s}", catmull([(s * .035, -.690, .095), (s * .125, -.690, .150), (s * .235, -.590, .185)], 12), [(ara([.020, .040, .016], i / 12), ara([.018, .030, .014], i / 12)) for i in range(13)], 12, "balmumu")
        boru(f"cene{s}", catmull([(s * .11, -.60, -.15), (s * .135, -.69, -.215), (s * .075, -.745, -.275), (s * .015, -.75, -.29)], 14), [.050 * (1 - (i / 14) ** 1.8) + .008 for i in range(15)], 12, "balmumu")
        P = catmull([(s * .07, -.60, .17), (s * .13, -.74, .34), (s * .20, -.90, .38), (s * .26, -1.02, .27)], 14); boru(f"anten{s}", P, [.020] * 15, 10, "bal_parlak"); elips(f"antent{s}", P[-1], (.050, .050, .050), 18, 12, "bal_parlak"); akinti(f"yuzak{s}", (s * .16, -.52, -.20), .13, .034)
    parca_don("bas_goz")
    for s, _ in YANLAR: don = Matrix.Rotation(s * math.radians(24), 3, "Z") @ Matrix.Rotation(s * math.radians(-13), 3, "Y"); elips(f"goz{s}", (s * .150, -.585, .035), (.092, .085, .125), 30, 20, "goz", eksen="Z", don=don)
    def bacak(P, s, ad): boru("b", P, [ara([.060, .070, .045, .052, .034, .040, .020], i / 30) * (1 + .14 * math.sin(i * 1.1)) for i in range(31)], 16, "bal_parlak"); akinti("dam", P[12], .12, .026)
    bacaklar(bacak); kanatlar("kanat_bal", 1.0, 1.05); bitir("bal_arisi")


# ================================================================ Kum Arısı

def kum_arisi():
    basla(35); iskelet(); parca_don("govde")
    halka = lambda t, a: 1 + .035 * math.sin(t * 46 + 1.2 * math.sin(a * 2)) + .02 * math.sin(a * 7 + t * 20)
    boru("govde_k", [(0, -.36 + .74 * i / 40, 0) for i in range(41)], [(.345 * math.sin(math.pi * (i + 1.5) / 43) ** .6, .335 * math.sin(math.pi * (i + 1.5) / 43) ** .6) for i in range(41)], 52, "kum_beden", sekil=halka)
    for i, d in sar(14, 1.0, .1): r = random.uniform(.10, .22); donustur(yumusat_aci(boru(f"cam{i}", [(0, 0, -.04), (0, 0, r * .4), (0, 0, r * 1.5)], [.040, .046, .002], 5, "cam", yukari=YUKARI), 8), dogrult((d.x * .29, d.y * .30, d.z * .28), d + Vector((0, .6, .3))))
    parca_don("karin"); hat = catmull(KARIN_HATTI, 90)
    boru("karin_k", hat, [ara([.13, .28, .355, .37, .335, .26, .16, .03], i / 90) * (1 + .07 * ((i / 90 * 9) % 1) ** 1.5) for i in range(91)], 52, "kum_beden", sekil=lambda t, a: 1 + .02 * math.sin(9 * a + t * 34))
    for i in range(6): q = 12 + 11 * i; donustur(yumusat_aci(boru(f"camk{i}", [(0, 0, -.03), (0, 0, .07), (0, 0, .24 - .02 * i)], [.036, .040, .002], 5, "cam", yukari=YUKARI), 8), dogrult(hat[q] + Vector((0, 0, ara([.24, .33, .33, .28, .18], i / 5))), (0, .6, 1)))
    boru("igne", [hat[-1] + Vector((0, .02 + .055 * i, -.03 - .06 * i)) for i in range(9)], [.060 * (1 - i / 8.3) + .002 for i in range(9)], 6, "cam")
    parca_don("bas"); boru("kafa", [(0, -.70 + .42 * i / 28, -.02) for i in range(29)], [(.262 * math.sin(math.pi * (i + 1.5) / 31) ** .55, .245 * math.sin(math.pi * (i + 1.5) / 31) ** .55) for i in range(29)], 44, "kum_beden", sekil=halka)
    for s, _ in YANLAR:
        for q in range(3): donustur(yumusat_aci(boru(f"tac{s}{q}", [(0, 0, -.03), (0, 0, .05), (0, 0, .24 - .05 * q)], [.034, .038, .002], 5, "cam", yukari=YUKARI), 8), dogrult((s * (.05 + .085 * q), -.42 + .02 * q, .205 - .04 * q), (s * (.25 + .4 * q), .35, 1)))
        boru(f"kas{s}", catmull([(s * .030, -.715, .080), (s * .12, -.705, .140), (s * .235, -.60, .180)], 12), [(ara([.026, .048, .020], i / 12), ara([.022, .034, .016], i / 12)) for i in range(13)], 10, "kum_beden")
        boru(f"cene{s}", catmull([(s * .12, -.60, -.14), (s * .19, -.74, -.19), (s * .12, -.87, -.24), (s * .02, -.90, -.25)], 14), [.056 * (1 - (i / 14) ** 1.8) + .004 for i in range(15)], 6, "cam")
        P = catmull([(s * .07, -.62, .16), (s * .14, -.76, .33), (s * .21, -.93, .36), (s * .27, -1.06, .24)], 14); boru(f"anten{s}", P, [.020 - .001 * i for i in range(15)], 8, "kum_beden")
    parca_don("bas_goz")
    for s, _ in YANLAR: don = Matrix.Rotation(s * math.radians(24), 3, "Z") @ Matrix.Rotation(s * math.radians(20), 3, "Y"); elips(f"goz{s}", (s * .135, -.640, .045), (.090, .050, .064), 26, 16, "goz_buz", don=don)
    def bacak(P, s, ad): boru("b", P, [ara([.056, .070, .046, .050, .034, .022, .006], i / 30) * (1 + .10 * math.sin(i * 1.6)) for i in range(31)], 12, "kum_beden"); donustur(boru("cam", [(0, 0, -.02), (0, 0, .03), (0, 0, .12)], [.024, .026, .002], 5, "cam", yukari=YUKARI), dogrult(P[13], (s, .3, .6)))
    bacaklar(bacak); kanatlar("kanat_kum", 1.06); bitir("kum_arisi")


# ================================================================ Kraliçe Arı

def tac(parent_bas):
    """Mumdan ve iğnelerden taç; ortasında bal damlası."""
    l = []; M = Matrix.Translation((0, -.42, .195)) @ Matrix.Rotation(math.radians(-14), 4, "X")
    l.append(donustur(boru("halka", [(.205 * math.cos(a), .165 * math.sin(a), 0) for a in [2 * math.pi * i / 60 for i in range(61)]], [(.018, .040)] * 61, 12, "altin_parlak"), M))
    for q in range(9):
        a = math.radians(-90 + (q - 4) * 34); p = Vector((.205 * math.cos(a), .165 * math.sin(a), 0)); h = .30 - .035 * abs(q - 4); d = Vector((p.x * .55, p.y * .35, h))
        l.append(donustur(boru(f"dis{q}", [p, p + d * .5, p + d], [.020, .013, .003], 10, "altin_parlak", yukari=YUKARI), M))
        l.append(donustur(elips(f"inci{q}", p + d * (.52 if q % 2 else .35), (.026, .026, .026), 16, 10, "camtop" if q % 2 else "petal_beyaz"), M))
    l.append(donustur(elips("tas", (0, -.178, .055), (.050, .026, .068), 24, 16, "bal_parlak", eksen="Z"), M)); l.append(donustur(egri("tas_c", altigen(.075, don=math.pi / 6), [altigen(.054, don=math.pi / 6, ters=True)], kalin=.020, pah=.007, mat="altin_parlak"), M @ Matrix.Translation((0, -.172, .055)) @ Matrix.Rotation(math.pi / 2, 4, "X")))
    bagla(birlestir("bas_tac", l), BOYUN, parent_bas)


def kralice():
    ALTIN = (1.0, .60, .10); MOR = (.115, .020, .110)
    def donat(bas, karin):
        tac(bas); l = []
        for s, _ in YANLAR:  # kirpikler ve altın yanak süsü
            for q in range(4): a = -.5 + .34 * q; l.append(boru(f"kirpik{s}{q}", catmull([(s * (.165 + .05 * a), -.625, .13 - .03 * q * .3), (s * (.20 + .11 * a), -.70, .185), (s * (.23 + .17 * a), -.735, .245)], 6), [.0085 - .0011 * i for i in range(7)], 6, "kitin"))
            P = catmull([(s * .06, -.60, .15), (s * .14, -.76, .40), (s * .27, -.93, .50), (s * .40, -1.04, .40), (s * .43, -1.06, .24)], 24); l.append(boru(f"anten{s}", P, [.016] * 25, 10, "kitin")); l.append(elips(f"antent{s}", P[-1], (.040, .040, .055), 18, 12, "altin_parlak", eksen="Z"))
            for q in (6, 11, 16): l.append(elips(f"antenh{s}{q}", P[q], (.024, .024, .024), 12, 8, "altin_parlak"))
        bagla(birlestir("bas_sus", l), BOYUN, bas)
        # beyaz kürk yaka
        bagla(boru("kurk_yaka", [(.235 * math.cos(a), -.245 + .05 * math.sin(a), .235 * math.sin(a) - .015) for a in [2 * math.pi * i / 48 for i in range(49)]], [(.085, .095)] * 49, 20, "kurk", renkf=lambda t, a, p: (1.0, .93, .84, .95), yukari=(0, 1, 0), kapak=False), (0, -.2, 0))
        d = []
        for q in range(7):  # karnındaki altın petek süsler
            t = .16 + .105 * q; h = catmull([(x, .30 + (y - .30) * 1.55, z * 1.35) for x, y, z in KARIN_HATTI], 60); i = int(t * 60); r = .82 * ara([.10, .25, .325, .345, .325, .27, .17, .03], t)
            d.append(donustur(egri(f"sus{q}", altigen(.052 - .004 * abs(q - 2)), [altigen(.032 - .003 * abs(q - 2), ters=True)], kalin=.018, pah=.007, mat="altin_parlak", pahcoz=1), dogrult(h[i] + Vector((0, 0, r + .055)), (0, -yol_yonu(h, i).z, yol_yonu(h, i).y)))); d.append(elips(f"susi{q}", h[i] + Vector((0, 0, r + .055)), (.026, .026, .016), 14, 8, "bal_parlak", eksen="Z"))
        A.ust(birlestir("karin_sus", d), karin)
        asa = [boru("a", [(0, -1.15 + 2.5 * i / 30, 0) for i in range(31)], [.026] * 31, 14, "altin_parlak"), boru("ai", [(0, -.02 + .40 * i / 40, 0) for i in range(41)], [.036 + .004 * abs(math.sin(i)) for i in range(41)], 14, "kumas_mor"), boru("auc", [(0, -1.12, 0), (0, -1.22, 0), (0, -1.72, 0)], [.034, .046, .002], 14, "celik"),
               elips("ak", (0, 1.44, 0), (.105, .13, .105), 28, 20, "bal_parlak")] + [boru(f"at{q}", catmull([(math.cos(q * math.pi / 2) * .03, 1.30, math.sin(q * math.pi / 2) * .03), (math.cos(q * math.pi / 2) * .15, 1.40, math.sin(q * math.pi / 2) * .15), (math.cos(q * math.pi / 2) * .12, 1.56, math.sin(q * math.pi / 2) * .12), (math.cos(q * math.pi / 2) * .02, 1.66, math.sin(q * math.pi / 2) * .02)], 12), [.018 - .001 * i for i in range(13)], 8, "altin_parlak", yukari=(math.sin(q * math.pi / 2), 0, -math.cos(q * math.pi / 2))) for q in range(4)]
        birlestir("mizrak", asa).matrix_world = godot_yeri((8, -12, 0), (-.50, -.36, .22))
        zirhlar(bas, karin)
    A.ari("kralice.glb", donat, antenli=False, altin=ALTIN, krem=(1.0, .80, .42), koyu=MOR, amber=(.86, .24, .30), sis=.82, boy=1.55, halka=9, gogus_olcek=(.90, .95, .92), kanat_boyu=1.32, bacak_boyu=1.14, polen=False, goz="goz_mor")


def zirhlar(bas, karin):
    """Kraliçe'nin ikinci evrede giydiği, yenilen boss'ların malzemesinden beş zırh parçası."""
    s0 = set(bpy.context.scene.objects)
    def topla(ad, bag, eklem):
        global_yeni = [o for o in bpy.context.scene.objects if o not in s0]; o = birlestir(ad, global_yeni); s0.add(o)
        if bag: bagla(o, eklem, bag)
    for i, d in sar(30, 1.0, .05):
        p = Vector((d.x * .345, d.y * .385, d.z * .345)); sikke(dogrult(p, d + Vector((0, .3, .1))), .105, .15, 18)
    topla("zirh_para", None, None)
    h = catmull([(x, .30 + (y - .30) * 1.55, z * 1.35) for x, y, z in KARIN_HATTI], 60)
    for i in range(13): q = 14 + 2 * i; a = (i % 3 - 1) * .75; r = .82 * ara([.10, .25, .325, .345, .325, .27, .17, .03], q / 60) + .05; donustur(tas(f"k{i}", (0, 0, .06), .080, "komur_kor", .7, 2, (.8, .8, 1.7)), dogrult(h[q] + Vector((math.sin(a) * r, 0, math.cos(a) * r)), (math.sin(a), .5, math.cos(a))))
    topla("zirh_komur", karin, KARIN)
    levha("vizor", (0, -.46, -.03), (.300, .225, .285), 196, 344, 8, 50, "pas_koyu"); levha("yan1", (0, -.46, -.03), (.300, .225, .285), -40, 38, 40, 118, "demir_dovme"); levha("yan2", (0, -.46, -.03), (.300, .225, .285), 142, 220, 40, 118, "demir_dovme"); topla("zirh_demir", bas, BOYUN)
    for i in range(5): q = 24 + 6 * i; r = .82 * ara([.10, .25, .325, .345, .325, .27, .17, .03], q / 60) + .035; M = dogrult(h[q], yol_yonu(h, q)); boru(f"b{i}", [h[q] + Vector((math.cos(t) * r, 0, math.sin(t) * r)) for t in [math.radians(-200 + 220 * k / 26) for k in range(27)]], [(.030, .045)] * 27, 10, "bal_parlak", yukari=tuple(yol_yonu(h, q))); akinti(f"ba{i}", h[q] + Vector((0, 0, -r)), .20, .04)
    topla("zirh_bal", karin, KARIN)
    for s, _ in YANLAR:
        for q in range(6): donustur(yumusat_aci(boru(f"c{s}{q}", [(0, 0, -.05), (0, 0, .10), (0, 0, .42 - .04 * q)], [.045, .050, .002], 5, "cam", yukari=YUKARI), 8), dogrult((s * .24, -.16 + .07 * q, .19 - .02 * q), (s * (1.1 - .1 * q), .1 + .16 * q, .75)))
        boru(f"omuz{s}", [(s * .26, -.20 + .42 * i / 10, .16) for i in range(11)], [(.075, .055)] * 11, 12, "kum_beden")
    topla("zirh_kum", None, None)


if __name__ == "__main__":
    secilen = os.environ.get("BOSS", "").split(",") if os.environ.get("BOSS") else ["para_arisi", "komur_arisi", "demir_arisi", "bal_arisi", "kum_arisi", "kralice"]
    for ad in secilen: globals()[ad]()
