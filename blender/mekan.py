"""Mekânların dev eşyaları. Ölçüler oyundaki metredir, önleri -Y'dir (Godot'da +Z)."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ortak import *

cikis = sys.argv[sys.argv.index("--") + 1]
DIK = (0, 1, 0); YANLAR = ((1, "sol"), (-1, "sag"))


def basla(tohum): random.seed(tohum); sifirla()
def dogrult(p, yon): return Matrix.Translation(p) @ Vector(yon).to_track_quat("Z", "Y").to_matrix().to_4x4()


def bitir(ad):
    if any(o.get("parca") for o in bpy.context.scene.objects): parcalari_kur()
    else: birlestir(ad, [o for o in bpy.context.scene.objects if o.type == "MESH"])
    disa(os.path.join(cikis, ad + ".glb"))


def kutu(ad, c, b, mat, pah=.05, don=None, seg=2):
    """Kenarları yuvarlatılmış kutu. c: merkez, b: boyutlar."""
    m = bmesh.new(); bmesh.ops.create_cube(m, size=1)
    for v in m.verts: v.co = Vector((v.co.x * b[0], v.co.y * b[1], v.co.z * b[2]))
    if pah: bmesh.ops.bevel(m, geom=m.edges[:], offset=pah, segments=seg, affect="EDGES", profile=.5)
    me = bpy.data.meshes.new(ad); m.to_mesh(me); m.free(); o = bpy.data.objects.new(ad, me); bpy.context.collection.objects.link(o)
    donustur(o, Matrix.Translation(c) @ (don if don else Matrix())); yumusat_aci(o, 35)
    from ortak import _kaydet
    return _kaydet(o, mat)


def tahta(ad, c, b, mat="ahsap_koyu", egri_=.0, don=None):
    """Hafif eğri büğrü tahta; damarı uzun kenarı boyunca gider."""
    o = kutu(ad, (0, 0, 0), b, mat, min(b) * .12, None, 1)
    for v in o.data.vertices: v.co += Vector((noise.noise(v.co * .7 + Vector((c[0], 0, 0))), noise.noise(v.co * .7 + Vector((0, c[1], 9))), noise.noise(v.co * .6 + Vector((3, 0, c[2]))))) * min(b) * .16
    return donustur(o, Matrix.Translation(c) @ (don if don else Matrix()))


def makara(c, r, h, iplik, don=None, ad="makara"):
    M = Matrix.Translation(c) @ (don if don else Matrix()); l = []
    for z in (0, h): l.append(donustur(boru(ad + "u", [(0, 0, z + d * r) for d in (-.10, -.085, .085, .10)], [r * .92, r, r, r * .92], 40, "ahsap_acik", yukari=DIK), M))
    n = 90; l.append(donustur(boru(ad + "i", [(0, 0, r * .10 + (h - r * .20) * i / n) for i in range(n + 1)], [r * (.80 + .020 * abs(math.sin(i * 1.57))) for i in range(n + 1)], 40, iplik, yukari=DIK), M))
    l.append(donustur(boru(ad + "d", [(0, 0, h + r * .102), (0, 0, h + r * .104)], [r * .22, r * .22], 20, "goz_bebek", yukari=DIK), M)); return l


# ================================================================ kamp

def dikis_kutusu():
    basla(51); W, D, H = 15.0, 8.5, 5.4
    # ön duvar: ortasında kapı, iki yanında pencere boşluğu
    for x0, x1, z0, z1 in ((-W / 2, -5.2, 0, H), (-5.2, -3.0, 0, 2.0), (-5.2, -3.0, 3.6, H), (-3.0, -1.15, 0, H), (-1.15, 1.15, 3.1, H), (1.15, 3.0, 0, H), (3.0, 5.2, 0, 2.0), (3.0, 5.2, 3.6, H), (5.2, W / 2, 0, H)): kutu("on", ((x0 + x1) / 2, -D / 2, (z0 + z1) / 2), (x1 - x0 + .02, .42, z1 - z0 + .02), "ahsap_buyuk", .0)
    kutu("arka", (0, D / 2, H / 2), (W, .42, H), "ahsap_buyuk", .06)
    for s, _ in YANLAR: kutu("yan", (s * W / 2, 0, H / 2), (.42, D + .4, H), "ahsap_buyuk", .06)
    for z in (.18, H - .10): kutu("silme", (0, -D / 2 - .16, z), (W + .7, .22, .34), "ahsap_koyu", .06); kutu("silme_a", (0, D / 2 + .16, z), (W + .7, .22, .34), "ahsap_koyu", .06)
    for s, _ in YANLAR:
        for z in (.18, H - .10): kutu("silme_y", (s * (W / 2 + .16), 0, z), (.22, D + .7, .34), "ahsap_koyu", .06)
        for y in (-D / 2, D / 2):
            for z in (.62, H - .62): kutu("kose", (s * W / 2, y, z), (1.2, 1.2, 1.2), "pirinc", .10); [elips("civi", (s * (W / 2 - .28 + .56 * q), y + math.copysign(.62, y), z + dz), (.07, .05, .07), 10, 6, "pirinc") for q in (0,) for dz in (-.35, .35)]
    # kapı ve pencereler
    boru("kemer", [(1.32 * math.cos(a), -D / 2 - .16, 1.95 + 1.32 * math.sin(a)) for a in [math.pi * i / 24 for i in range(25)]], [(.17, .20)] * 25, 10, "ahsap_koyu", yukari=(0, 1, 0))
    for s, _ in YANLAR: kutu("sove", (s * 1.32, -D / 2 - .16, 1.0), (.34, .40, 2.0), "ahsap_koyu", .05)
    v = [(0, -D / 2 - .02, 1.9)] + [(1.25 * math.cos(math.pi * i / 24), -D / 2 - .02, 1.95 + 1.22 * math.sin(math.pi * i / 24)) for i in range(25)] + [(-1.25, -D / 2 - .02, 0), (1.25, -D / 2 - .02, 0)]; nesne("kapi", v, [tuple(range(1, 28))], [(p[0] * .4, p[2] * .4) for p in v], mat="ahsap_kirmizi")
    for q in range(4): kutu("kapi_t", (-.93 + .62 * q, -D / 2 - .08, 1.35), (.50, .10, 2.5 if 0 < q < 3 else 2.1), "ahsap_kirmizi", .04)
    donustur(egri("kapi_dugme", daire(.17, 24), [daire(.03, 10, x * .05, y * .05, True) for x in (-1, 1) for y in (-1, 1)], kalin=.06, pah=.03, mat="dugme"), Matrix.Translation((.82, -D / 2 - .18, 1.3)) @ Matrix.Rotation(math.pi / 2, 4, "X"))
    for s, _ in YANLAR:
        kutu("isik", (s * 4.1, -D / 2 + .10, 2.8), (2.2, .05, 1.6), "pencere_isigi", 0)
        for dx in (-1.1, 0, 1.1): kutu("cita", (s * 4.1 + dx, -D / 2 - .10, 2.8), (.14, .22, 1.75), "ahsap_koyu", .03)
        for dz in (-.8, 0, .8): kutu("cita_y", (s * 4.1, -D / 2 - .10, 2.8 + dz), (2.4, .22, .14), "ahsap_koyu", .03)
        for q in range(5): elips("perde", (s * 4.1 + (-.95 + .47 * q), -D / 2 - .02, 3.40), (.27, .10, .36), 16, 10, "kumas_kirmizi")
        kutu("saksilik", (s * 4.1, -D / 2 - .45, 1.86), (2.3, .55, .30), "ahsap_koyu", .05)
        for q in range(6): x = s * 4.1 - .95 + .38 * q; boru("cs", [(x, -D / 2 - .5, 2.0), (x + .04, -D / 2 - .55, 2.35 + .12 * (q % 2))], [.03, .02], 6, "sap", yukari=DIK); elips("cb", (x + .04, -D / 2 - .57, 2.40 + .12 * (q % 2)), (.15, .10, .15), 12, 8, ("petal_beyaz", "petal_mor", "petal_sari")[q % 3])
    # kapak: arkadan açık, içinde ipek astar ve boş makas kılıfı
    K = Matrix.Translation((0, D / 2 + .1, H)) @ Matrix.Rotation(math.radians(-108), 4, "X"); donustur(kutu("kapak", (0, -D / 2, .3), (W + .2, D + .2, .55), "ahsap_buyuk", .08), K); donustur(kutu("astar", (0, -D / 2, -.02), (W - 1.0, D - 1.0, .22), "kumas_mor", .10), K)
    for x in (-5.4, -3.6, -1.8, 0): donustur(elips("cep", (x, -D * .30, -.16), (.80, 1.5, .16), 24, 14, "kumas_krem"), K)
    for q in range(5): donustur(boru("igne", [(2.6 + .7 * q, -D * .28, -.20), (2.6 + .7 * q, -D * .72, -.20)], [.05, .018], 8, "celik", yukari=(0, 0, 1)), K)
    # içinden taşanlar
    makara((-4.9, .6, 2.6), 1.45, 3.6, "camtop_mavi"); makara((-1.6, 1.4, 2.9), 1.25, 3.4, "kumas_kirmizi"); makara((5.4, 1.2, 2.2), 1.5, 3.7, "kumas_hardal", Matrix.Rotation(.16, 4, "Y"))
    c = Vector((2.0, .4, 5.1)); elips("yastik", c, (1.75, 1.75, 1.35), 48, 30, "kumas_kirmizi", eksen="Z")
    for q in range(8): a = q * math.pi / 4; boru("dikis", [c + Vector((math.cos(a) * 1.80 * math.sin(b), math.sin(a) * 1.80 * math.sin(b), 1.39 * math.cos(b))) for b in [math.pi * .7 * i / 14 for i in range(15)]], [.07] * 15, 8, "kumas_yesil", yukari=(-math.sin(a), math.cos(a), 0))
    for q in range(9): z = 1 - (q + .5) / 9 * .7; r = math.sqrt(1 - z * z); a = q * 2.4; d = Vector((r * math.cos(a), r * math.sin(a), z)); p = c + Vector((d.x * 1.6, d.y * 1.6, d.z * 1.3)); boru("ti", [p, p + d * 1.6], [.045] * 2, 6, "celik", yukari=(d.y + .3, -d.x, .2)); elips("tb", p + d * 1.6, (.20, .20, .20), 16, 10, ("camtop", "petal_beyaz", "camtop_mavi")[q % 3])
    boru("kumas", catmull([(6.6, -2.2, 3.0), (6.9, -3.2, 5.2), (7.4, -4.4, 5.6), (7.7, -5.0, 4.2), (7.5, -5.1, 2.6), (7.9, -5.3, 1.2)], 30), [(ara([1.0, 1.2, 1.3, 1.1, .8], i / 30), .10) for i in range(31)], 18, "kumas_mor", yukari=(1, 0, .2), sekil=lambda t, a: 1 + .05 * math.sin(9 * a + t * 9))
    for q in range(5): kutu("basamak", (0, -D / 2 - .75 - .0 * q, .10), (3.0, 1.3, .24), "ahsap_koyu", .05) if q == 0 else None
    bitir("dikis_kutusu")


def ors():
    basla(52); yumusat_aci(boru("kutuk", [(0, 0, 0), (0, 0, .06), (0, 0, .52), (0, 0, .58)], [.50, .54, .50, .47], 40, "ahsap_kabuk", yukari=DIK, sekil=lambda t, a: 1 + .04 * math.sin(a * 11) + .03 * math.sin(a * 5 + 1)), 50)
    donustur(yumusat_aci(egri("somun", altigen(.52), [daire(.25, 40, ters=True)], kalin=.36, pah=.045, mat="pas_gri", pahcoz=2), 30), Matrix.Translation((0, 0, .80)))
    kutu("tabla", (0, 0, 1.04), (1.30, .50, .12), "demir_dovme", .03); boru("boynuz", [(.60, 0, 1.03), (.80, 0, 1.03), (1.05, 0, 1.05)], [.10, .08, .008], 16, "demir_dovme", yukari=(0, 1, 0))
    M = Matrix.Translation((-.22, .02, 1.16)) @ Matrix.Rotation(.5, 4, "Z"); donustur(kutu("jilet", (0, 0, 0), (.62, .20, .02), "kor_agiz", .006), M); bitir("ors")


def cay_mumu():
    basla(53); S = 90; prof = [(1.30, .02), (1.36, .06), (1.42, .90), (1.52, .96), (1.50, 1.01), (1.38, .98), (1.34, .70)]; v = []; uv = []; f = []
    for i, (r, z) in enumerate(prof):
        for j in range(S + 1): a = 2 * math.pi * j / S; q = r * (1 + (.012 * math.sin(a * 45) if 1 <= i <= 2 else 0)); v.append((q * math.cos(a), q * math.sin(a), z)); uv.append((j / S, i / 6))
    for i in range(len(prof) - 1):
        for j in range(S): k = i * (S + 1) + j; f.append((k, k + 1, k + S + 2, k + S + 1))
    nesne("kap", v, f, uv, mat="teneke_parlak"); boru("mum", [(0, 0, .03), (0, 0, .70), (0, 0, .74), (0, 0, .72)], [1.33, 1.34, 1.05, .2], 50, "mum", yukari=DIK); elips("erimis", (0, 0, .725), (.85, .85, .03), 40, 8, "bal", eksen="Z"); boru("fitil", [(0, 0, .70), (.02, 0, .86), (.06, .01, 1.0)], [.05, .045, .03], 10, "goz_bebek", yukari=DIK); bitir("cay_mumu")


def tezgah():
    """Demircinin arkasındaki alet askılığı: iki kalem arasına gerilmiş mezura."""
    basla(54)
    for s, _ in YANLAR:
        boru("kalem", [(s * 1.9, 0, 0), (s * 1.9, 0, 2.9)], [.17, .17], 6, "plastik_sari" if s > 0 else "plastik_kirmizi", yukari=DIK); boru("uc", [(s * 1.9, 0, 2.9), (s * 1.9, 0, 3.25), (s * 1.9, 0, 3.42)], [.17, .07, .005], 6, "ahsap_acik", yukari=DIK); boru("ucu", [(s * 1.9, 0, 3.27), (s * 1.9, 0, 3.44)], [.064, .003], 6, "goz_bebek", yukari=DIK)
    for z in (1.15, 2.25): kutu("raf", (0, 0, z), (4.1, .12, .26), "ahsap_koyu", .03)
    for i, x in enumerate((-1.4, -.85, -.3, .3, .9, 1.4)):
        boru("kanca", [(x, -.08, 2.22), (x, -.20, 2.18), (x, -.16, 2.06)], [.02] * 3, 6, "celik", yukari=(1, 0, 0)); boy = .75 + .2 * math.sin(i * 2.1)
        if i % 3 == 0: donustur(egri("b", [(-.07, 0), (.07, 0), (.05, -boy), (0, -boy - .12), (-.05, -boy)], kalin=.02, pah=.008, mat="celik"), Matrix.Translation((x, -.16, 2.08)) @ Matrix.Rotation(math.pi / 2, 4, "X"))
        elif i % 3 == 1: boru("t", [(x, -.16, 2.08), (x, -.16, 2.08 - boy)], [.028, .028], 8, "demir_dovme", yukari=DIK); donustur(egri("s", altigen(.14), [daire(.06, 18, ters=True)], kalin=.08, pah=.012, mat="pas_gri"), Matrix.Translation((x, -.16, 2.0 - boy)) @ Matrix.Rotation(math.pi / 2, 4, "X"))
        else: boru("c", [(x, -.16, 2.08), (x, -.16, 2.0 - boy)], [.035, .030], 10, "ahsap_acik", yukari=DIK); kutu("cb", (x, -.16, 1.96 - boy), (.36, .16, .16), "demir_dovme", .03)
    for q, x in enumerate((-1.2, -.5, .35, 1.1)): boru("kav", [(x, -.02, 1.28 + z) for z in (0, .03, .26, .34, .36)], [.13, .16, .15, .10, .10], 20, ("camtop_mavi", "kil", "pas_kirmizi", "bal")[q], yukari=DIK)
    bitir("tezgah")


def tabela():
    basla(55); tahta("direk", (0, .06, 1.1), (.30, .12, 2.5), "kibrit"); o = egri("levha", [(1.15 * math.copysign(1, x) if False else x, y) for x, y in [(-1.2, -.32), (1.0, -.32), (1.45, 0), (1.0, .32), (-1.2, .32), (-1.36, .16), (-1.36, -.16)]], kalin=.09, pah=.03, mat="kibrit"); donustur(o, Matrix.Translation((.1, -.05, 1.95)) @ Matrix.Rotation(math.pi / 2, 4, "X"))
    for x in (-.12, .12): elips("civi", (x, -.12, 1.95), (.05, .03, .05), 12, 8, "celik")
    bitir("tabela")


# ================================================================ mangal ve mağara ağzı

def mangal():
    """Yan devrilmiş küre mangal; ağzı -Y'ye bakar, ayakları havadadır."""
    basla(56); R = 8.5; S = 96; prof = []; v = []; uv = []; f = []
    for i in range(25): b = math.pi * .5 * i / 24; prof.append((R * math.sin(b) + .02, -R * .92 * math.cos(b)))
    prof += [(R + .30, .05), (R + .34, .30), (R + .10, .42), (R - .30, .30)] + [((R - .34) * math.sin(b), -(R - .34) * .92 * math.cos(b)) for b in [math.pi * .5 * (23 - i) / 24 for i in range(24)]]
    for i, (r, z) in enumerate(prof):
        for j in range(S + 1): a = 2 * math.pi * j / S; v.append((r * math.cos(a), r * math.sin(a), z)); uv.append((j / S, i / len(prof)))
    for i in range(len(prof) - 1):
        for j in range(S): k = i * (S + 1) + j; f.append((k, k + 1, k + S + 2, k + S + 1))
    l = [yumusat_aci(nesne("canak", v, f, uv, mat="pas_kirmizi"), 45)]
    for q in range(3): a = q * 2 * math.pi / 3 + math.pi / 2; d = Vector((math.cos(a), math.sin(a), 0)); l.append(boru("ayak", [d * R * .55 + Vector((0, 0, -R * .74)), d * R * 1.05 + Vector((0, 0, -R * 1.75))], [.34, .30], 16, "pas_gri", yukari=(-d.y, d.x, 0))); l.append(elips("lastik", d * R * 1.06 + Vector((0, 0, -R * 1.77)), (.48, .48, .40), 18, 12, "plastik_siyah"))
    for s in (1, -1): l.append(boru("kulp", catmull([(s * (R + .1), -1.6, .1), (s * (R + 1.2), -1.3, .1), (s * (R + 1.2), 1.3, .1), (s * (R + .1), 1.6, .1)], 16), [.22] * 17, 10, "ahsap_koyu", yukari=(0, 0, 1)))
    M = Matrix.Translation((0, 0, R * .80)) @ Matrix.Rotation(math.radians(64), 4, "X")   # ağzı öne ve biraz yukarı
    for o in l: donustur(uygula(o), M)
    # yarısı düşmüş ızgara teli
    for q in range(-8, 9): x = q * .92; y = math.sqrt(max(0, 1 - (x / 8.1) ** 2)) * 8.1; donustur(boru("tel", [(x, -y, 0), (x, y, 0)], [.11] * 2, 8, "demir_dovme", yukari=(0, 0, 1)), Matrix.Translation((10.2, -8.5, 2.6)) @ Matrix.Rotation(math.radians(58), 4, "Y") @ Matrix.Rotation(math.radians(20), 4, "X"))
    donustur(boru("cember", [(8.1 * math.cos(a), 8.1 * math.sin(a), 0) for a in [2 * math.pi * i / 72 for i in range(73)]], [.17] * 73, 10, "demir_dovme"), Matrix.Translation((10.2, -8.5, 2.6)) @ Matrix.Rotation(math.radians(58), 4, "Y") @ Matrix.Rotation(math.radians(20), 4, "X"))
    bitir("mangal")


def komur_yigini():
    basla(57)
    elips("ic", (0, 0, -.6), (4.6, 4.6, 3.0), 40, 16, "komur", eksen="Z")
    for i in range(120):   # tepeden eteğe eşit aralıklı, üst üste binen parçalar
        u = (i + .5) / 120; r = 5.0 * math.sqrt(u); a = i * 2.39996; z = 2.6 * math.sqrt(max(0, 1 - (r / 5.1) ** 2)) - .25; b = random.uniform(.60, 1.05) * (1.12 - .06 * r); tas(f"k{i}", (r * math.cos(a) + random.uniform(-.2, .2), r * math.sin(a) + random.uniform(-.2, .2), z), b, "komur_kor" if random.random() < .30 else "komur", .7, 2, (1, random.uniform(.75, 1.1), random.uniform(.7, 1)))
    bitir("komur_yigini")
    for q in range(3): basla(58 + q); tas("k", (0, 0, .75), 1.0, "komur_kor" if q == 0 else "komur", .8, 3, (1, .9, .85)); bitir(f"komur_{q + 1}")


# ================================================================ Karakol

def karakol_dis():
    """Buz kalıbının üç gözü: kenarlıklı plastik, içinde taşmış bal. Gözler x = -17, 0, 17'dedir."""
    basla(60); G, Y, A = 16.0, 9.0, 17.0
    kutu("taban", (0, 0, .5), (A * 3 + 1.6, G + 2.4, 1.0), "plastik_buz", .3, None, 3)
    for z, k in ((2.2, .5), (Y - .6, .9)): pass
    for x in (-1.5, -.5, .5, 1.5): kutu("bolme", (x * A, 0, 1.9), (.9, G + 1.6, 3.4), "plastik_buz", .3, None, 3)
    for y in (-1, 1): kutu("kenar", (0, y * (G / 2 + .6), 1.9), (A * 3 + 1.4, .9, 3.4), "plastik_buz", .3, None, 3); kutu("dudak", (0, y * (G / 2 + 1.1), 3.5), (A * 3 + 2.6, 1.6, .5), "plastik_buz", .2, None, 3)
    for x in (-1, 1): kutu("dudak_y", (x * (A * 1.5 + 1.0), 0, 3.5), (1.6, G + 3.6, .5), "plastik_buz", .2, None, 3)
    for i in (-1, 0, 1):
        o = kutu("bal", (0, 0, 0), (G - .3, G - .3, Y), "bal_duvar_dis", 1.1, None, 5); b = bmesh.new(); b.from_mesh(o.data); bmesh.ops.subdivide_edges(b, edges=b.edges[:], cuts=5, use_grid_fill=True); b.to_mesh(o.data); b.free()
        for v in o.data.vertices: v.co += v.co.normalized() * .30 * noise.noise(v.co * .25 + Vector((i * 7, 0, 0))) + Vector((0, 0, .35 * noise.noise(v.co * .4) if v.co.z > 2 else 0))
        for p in o.data.polygons: p.use_smooth = True
        donustur(o, Matrix.Translation((i * A, 0, Y / 2 + .4)))
        for q in range(16):
            yan = q % 4; t = random.uniform(-6.8, 6.8); p = [(t, -8.1), (t, 8.1), (-8.1, t), (8.1, t)][yan]; boy = random.uniform(1.2, 3.8); boru("akinti", [Vector((i * A + p[0], p[1], Y - .1 - boy * k / 14)) for k in range(15)], [random.uniform(.32, .5) * ara([.5, .8, .62, .58, .95, .62, .04], k / 14) if False else .42 * ara([.5, .8, .62, .58, .95, .62, .04], k / 14) for k in range(15)], 12, "bal", yukari=DIK)
    # kapı kemeri: petekten çerçeve, orta gözde
    for i in range(13): a = math.pi * i / 12; p = Vector((2.6 * math.cos(a), -9.0, 3.1 + 2.4 * math.sin(a))); donustur(egri("petek", altigen(.62, don=math.pi / 6), [altigen(.40, don=math.pi / 6, ters=True)], kalin=1.0, pah=.07, mat="balmumu"), Matrix.Translation(p) @ Matrix.Rotation(math.pi / 2, 4, "X"))
    for s, _ in YANLAR:
        for q in range(3): donustur(egri("petek_y", altigen(.62, don=math.pi / 6), [altigen(.40, don=math.pi / 6, ters=True)], kalin=1.0, pah=.07, mat="balmumu"), Matrix.Translation((s * 2.75, -9.0, .75 + 1.08 * q)) @ Matrix.Rotation(math.pi / 2, 4, "X"))
    bitir("karakol_dis")


# ================================================================ Maden

def ray():
    basla(61)
    for q in range(4): tahta(f"travers{q}", (random.uniform(-.05, .05), -1.5 + q, .06), (2.3, .34, .16), "ahsap_koyu")
    for s, _ in YANLAR:
        kutu("ray_a", (s * .70, 0, .17), (.20, 4.0, .05), "pas_gri", 0); kutu("ray_g", (s * .70, 0, .235), (.055, 4.0, .10), "pas_gri", 0); kutu("ray_u", (s * .70, 0, .30), (.12, 4.0, .055), "celik", .012)
    bitir("ray")


def vagon():
    """Oyuncak trenin açık vagonu; iki yanda tekerlekler ayrı parçadır."""
    basla(62); parca("govde", None)
    kutu("sasi", (0, 0, .62), (1.30, 3.0, .16), "pas_koyu", .03)
    for s, _ in YANLAR: kutu("yan", (s * .74, 0, 1.12), (.10, 3.0, .92), "pas_mavi", .035); kutu("yan_ust", (s * .74, 0, 1.60), (.18, 3.1, .10), "pas_sari", .03); [elips("percin", (s * .80, -1.3 + .43 * q, zz), (.035, .035, .035), 8, 6, "pirinc") for q in range(7) for zz in (.78, 1.46)]
    for y in (-1, 1): kutu("on", (0, y * 1.48, 1.02), (1.5, .10, .72), "pas_mavi", .035); kutu("on_ust", (0, y * 1.48, 1.40), (1.62, .18, .10), "pas_sari", .03); boru("tampon", [(0, y * 1.55, .62), (0, y * 1.86, .62), (0, y * 1.90, .62)], [.07, .07, .05], 12, "demir_dovme", yukari=(0, 0, 1)); elips("tampon_u", (0, y * 1.94, .62), (.22, .05, .22), 20, 10, "pirinc")
    kutu("taban", (0, 0, .73), (1.40, 2.9, .06), "ahsap_koyu", 0); donustur(boru("fener", [(0, 0, 0), (0, -.10, 0), (0, -.24, 0), (0, -.28, 0)], [.10, .17, .19, .17], 20, "pirinc", yukari=(0, 0, 1)), Matrix.Translation((0, -1.56, 1.24))); elips("fener_isik", (0, -1.83, 1.24), (.155, .05, .155), 18, 10, "isik_sari")
    donustur(egri("yildiz", [((.26 if i % 2 == 0 else .11) * math.cos(math.pi / 2 + i * math.pi / 5), (.26 if i % 2 == 0 else .11) * math.sin(math.pi / 2 + i * math.pi / 5)) for i in range(10)], kalin=.03, pah=.01, mat="pas_sari"), Matrix.Translation((.80, 0, 1.12)) @ Matrix.Rotation(math.pi / 2, 4, "Y"))
    for y, ad in ((-.95, "on"), (.95, "arka")):
        parca(f"teker_{ad}", None, (0, y, .30 + .33), (0, y, .33)); boru("aks", [(-.80, y, .33), (.80, y, .33)], [.05, .05], 10, "demir_dovme", yukari=(0, 0, 1))
        for s, _ in YANLAR: donustur(egri("teker", daire(.33, 40), [daire(.075, 12, .19 * math.cos(q * 2.094), .19 * math.sin(q * 2.094), True) for q in range(3)], kalin=.08, pah=.02, mat="pas_kirmizi"), Matrix.Translation((s * .70, y, .33)) @ Matrix.Rotation(math.pi / 2, 4, "Y")); donustur(egri("flans", daire(.39, 40), [daire(.30, 40, ters=True)], kalin=.03, pah=.008, mat="celik"), Matrix.Translation((s * .62, y, .33)) @ Matrix.Rotation(math.pi / 2, 4, "Y"))
    bitir("vagon")


def ahsap_destek():
    """Maden tünelini tutan kapı: iki kibrit ve üstünde buz çubuğu."""
    basla(63)
    for s, _ in YANLAR: tahta("d", (s * 3.0, 0, 2.3), (.46, .46, 4.8), "kibrit"); tahta("c", (s * 2.35, 0, 4.15), (1.5, .30, .30), "kibrit", don=Matrix.Rotation(s * math.radians(45), 4, "Y"))
    tahta("u", (0, 0, 4.75), (7.2, .60, .42), "ahsap_acik")
    for s, _ in YANLAR: boru("ip", [(s * 3.0 + .33 * math.cos(a), .33 * math.sin(a), 4.40 + .05 * math.sin(a * 3) + .02 * i / 9) for i, a in enumerate([2 * math.pi * k / 16 for k in range(49)])], [.055] * 49, 8, "ip")
    bitir("destek")


def hurda():
    """Hurdalığın yığınları."""
    for no in range(2):
        basla(64 + no)
        elips("ic", (0, 0, -.4), (3.7, 3.7, 2.3), 36, 14, "toprak", eksen="Z")
        for i in range(64):
            r = 4.2 * math.sqrt((i + .5) / 64); a = i * 2.39996 + no; z = 2.2 * math.sqrt(max(0, 1 - (r / 4.3) ** 2)) - .15; M = Matrix.Translation((r * math.cos(a), r * math.sin(a), z + .2)) @ Matrix.Rotation(random.uniform(0, 6), 4, "Z") @ Matrix.Rotation(random.uniform(-1.2, 1.2), 4, "X") @ Matrix.Rotation(random.uniform(-1, 1), 4, "Y"); m = random.choice(["pas_gri", "pas_koyu", "pas_mavi", "pas_kirmizi", "demir_dovme", "pas_sari"]); t = i % 6; b = random.uniform(.7, 1.3)
            if t == 0: donustur(yumusat_aci(egri("s", altigen(.62 * b), [daire(.32 * b, 24, ters=True)], kalin=.42 * b, pah=.05, mat=m, pahcoz=1), 30), M)
            elif t == 1: donustur(boru("civi", [(0, 0, -1.5 * b), (0, 0, 1.3 * b), (0, 0, 1.32 * b), (0, 0, 1.42 * b)], [.02, .13 * b, .32 * b, .32 * b], 14, "demir_dovme", yukari=DIK), M)
            elif t == 2: donustur(boru("yay", [(.42 * b * math.cos(k * .6), .42 * b * math.sin(k * .6), -.9 * b + 1.8 * b * k / 60) for k in range(61)], [.055] * 61, 7, "celik", yukari=DIK), M)
            elif t == 3: donustur(egri("disli", [(q * b * math.cos(w), q * b * math.sin(w)) for q, w in [((.92 if k % 4 < 2 else .74), 2 * math.pi * k / 48) for k in range(48)]], [daire(.25 * b, 20, ters=True)], kalin=.24 * b, pah=.03, mat=m, pahcoz=1), M)
            elif t == 4: donustur(boru("boru", [(0, 0, -1.1 * b), (0, 0, 1.1 * b)], [.30 * b, .30 * b], 22, m, yukari=DIK, kapak=False), M); kalinlastir(bpy.context.scene.objects[-1], .05)
            else: donustur(kutu("levha", (0, 0, 0), (1.7 * b, 1.1 * b, .07), m, .02), M)
        bitir(f"hurda_{no + 1}")


# ================================================================ Fırtına Vadisi

def vantilator():
    basla(66); parca("govde", None); Z = 17.0
    boru("taban", [(0, 0, z) for z in (0, .3, 1.4, 1.9, 2.0)], [7.6, 8.0, 7.6, 5.0, 1.5], 72, "pas_beyaz", yukari=DIK); boru("direk", [(0, 1.0, 1.8), (0, 1.2, 8), (0, 1.4, Z - 1)], [1.5, 1.05, 1.0], 32, "pas_gri", yukari=DIK)
    for q in range(4): kutu("dugme", (-3.0 + 2.0 * q, -6.0, 1.75), (1.1, 1.0, .9), "plastik_kirmizi" if q == 3 else "plastik_gri", .15)
    boru("motor", [(0, y, Z) for y in (-.6, -.2, 2.6, 4.4, 5.0)], [2.3, 2.6, 2.6, 1.9, .6], 48, "pas_beyaz", yukari=(0, 0, 1)); R = 10.5
    for y, r in ((-4.0, R * .30), (-3.7, R * .62), (-2.6, R * .88), (-.6, R), (.9, R * .85)): boru("cember", [(r * math.cos(a), y, Z + r * math.sin(a)) for a in [2 * math.pi * i / 72 for i in range(73)]], [.14 if abs(r - R) > .1 else .30] * 73, 8, "celik", yukari=(0, 1, 0))
    for q in range(30):
        a = 2 * math.pi * q / 30; d = Vector((math.cos(a), 0, math.sin(a))); c = Vector((0, 0, Z)); boru("tel", catmull([c + d * 1.6 + Vector((0, -4.1, 0)), c + d * R * .62 + Vector((0, -3.7, 0)), c + d * R * .90 + Vector((0, -2.4, 0)), c + d * R + Vector((0, -.6, 0)), c + d * R * .85 + Vector((0, .9, 0)), c + d * 2.3 + Vector((0, 1.3, 0))], 16), [.075] * 17, 6, "celik", yukari=(-d.z, 0, d.x))
    boru("gobek_k", [(0, -4.3, Z), (0, -4.2, Z), (0, -3.95, Z)], [1.4, 1.75, 1.75], 40, "pas_kirmizi", yukari=(0, 0, 1))
    parca("pervane", None, (0, -1.6, Z), (0, -1.6, Z)); boru("gobek", [(0, y, Z) for y in (-2.9, -2.6, -.7, -.5)], [.9, 1.35, 1.35, .9], 36, "plastik_gri", yukari=(0, 0, 1))
    for q in range(4):
        v = []; f = []; uv = []; X, Y = 22, 14; R4 = Matrix.Translation((0, 0, Z)) @ Matrix.Rotation(q * math.pi / 2, 4, "Y") @ Matrix.Translation((0, 0, -Z))
        for i in range(X + 1):
            t = i / X; r = 1.1 + 8.2 * t; w = 1.5 + 3.1 * math.sin(math.pi * min(1, t * .86 + .10)) ** .7
            for j in range(Y + 1): u = j / Y * 2 - 1; bk = math.radians(38 - 16 * t); v.append(R4 @ Vector((u * w * math.cos(bk) + .25 * r * t, -1.6 + u * w * math.sin(bk) * .62 + .18 * (1 - u * u), Z + r - .22 * u * u * t * 2))); uv.append((t, j / Y))
        for i in range(X):
            for j in range(Y): k = i * (Y + 1) + j; f.append((k, k + 1, k + Y + 2, k + Y + 1))
        kalinlastir(nesne("kanat", v, f, uv, mat="pas_mavi", kaynak=False), .16)
    bitir("vantilator")


def fis():
    """Uzatma kablosunun prizi ve içindeki fiş. Fiş -Y'ye çekilir."""
    basla(67); parca("priz", None); kutu("priz", (0, 2.4, 1.3), (4.6, 4.2, 2.6), "plastik_beyaz", .40, None, 4); donustur(boru("yuva", [(0, .27, 1.35), (0, .30, 1.35), (0, .9, 1.35)], [1.02, .95, .92], 40, "plastik_siyah", yukari=(0, 0, 1)), Matrix()); kutu("anahtar", (1.55, 2.4, 2.62), (.7, 1.3, .30), "plastik_kirmizi", .08); boru("kablo_p", catmull([(0, 4.4, 1.2), (0, 6.2, 1.0), (.6, 8.2, .32), (2.0, 11, .30)], 24), [.36] * 25, 16, "lastik")
    parca("fis", None); boru("fis_g", [(0, y, 1.35) for y in (.42, .36, -.10, -.55, -1.15, -1.7, -1.95)], [.90, .92, .92, 1.10, .92, .62, .46], 36, "lastik", yukari=(0, 0, 1))
    for s, _ in YANLAR: boru("dis", [(s * .42, .40, 1.35), (s * .42, 1.25, 1.35), (s * .42, 1.32, 1.35)], [.13, .13, .08], 14, "pirinc", yukari=(0, 0, 1)); boru("kulp", catmull([(s * .55, -.9, 1.35), (s * 1.35, -1.0, 1.35), (s * 1.30, -1.75, 1.35), (s * .45, -1.7, 1.35)], 14), [.14] * 15, 10, "plastik_kirmizi", yukari=(0, 0, 1))
    boru("kablo", catmull([(0, -1.9, 1.35), (0, -3.0, 1.25), (-.5, -4.4, .5), (-1.4, -6.2, .32), (-1.2, -9.0, .30)], 30), [.34] * 31, 16, "lastik"); bitir("fis")


# ================================================================ Dev Kovan

def petek_kapi():
    """Kovan'ın balmumundan kapısı: çerçeve ve iki kanat."""
    basla(68); parca("cerceve", None)
    for i in range(6):
        a, b = (Vector((6.4 * math.cos(math.pi / 3 * (i + q)), 0, 5.4 + 6.4 * math.sin(math.pi / 3 * (i + q)))) for q in (0, 1)); n = 5
        for k in range(n): p = a.lerp(b, (k + .5) / n); donustur(egri("p", altigen(.95, don=math.pi / 6), [altigen(.62, don=math.pi / 6, ters=True)], kalin=1.8, pah=.10, mat="balmumu"), Matrix.Translation(p) @ Matrix.Rotation(math.pi / 2, 4, "X"))
        boru("kenar", [a, b], [.42, .42], 14, "balmumu", yukari=(0, 1, 0))
    for s, yan in YANLAR:
        parca(f"kanat_{yan}", None, (s * 5.4, 0, 0), (s * 5.4, 0, 0))
        for x in range(4):
            for z in range(7):
                cx = s * (.72 + 1.42 * x); cz = .3 + 1.64 * z + (.82 if x % 2 else 0)
                if abs(cx) * .866 + abs(cz - 5.4) * .5 < 5.4 * .97 and abs(cz - 5.4) < 5.2: donustur(egri("k", altigen(.90), [altigen(.70, ters=True)], kalin=.55, pah=.06, mat="balmumu"), Matrix.Translation((cx, 0, cz)) @ Matrix.Rotation(math.pi / 2, 4, "X")); donustur(egri("b", altigen(.74), kalin=.28, pah=.04, mat="bal_parlak" if (x + z) % 3 else "balmumu"), Matrix.Translation((cx, 0, cz)) @ Matrix.Rotation(math.pi / 2, 4, "X"))
    bitir("petek_kapi")


def bal_kafes():
    """Prensesin kafesi: baldan parmaklıklar, tavanda petek. Parmaklıklar ayrı parçadır, kırılınca saçılır."""
    basla(69); parca("govde", None); boru("taban", [(0, 0, z) for z in (0, .10, .34, .42)], [1.75, 1.95, 1.90, 1.6], 48, "balmumu", yukari=DIK); boru("tavan", [(0, 0, 3.5 + z) for z in (0, .10, .40, .85, 1.25)], [1.70, 1.95, 1.75, 1.0, .20], 48, "balmumu", yukari=DIK)
    for q in range(10): a = 2 * math.pi * q / 10 + .2; p = Vector((1.75 * math.cos(a), 1.75 * math.sin(a), 3.52)); boru("damla", [p + Vector((0, 0, -.55 * i / 10)) for i in range(11)], [ara([.20, .11, .09, .13, .02], i / 10) for i in range(11)], 12, "bal_parlak", yukari=DIK)
    for q in range(12): a = 2 * math.pi * q / 12; parca(f"parmak_{q}", None); p = Vector((1.62 * math.cos(a), 1.62 * math.sin(a), 0)); boru("p", [p + Vector((.03 * math.sin(i * .8 + q), .03 * math.cos(i * .7), .38 + 3.2 * i / 20)) for i in range(21)], [ara([.20, .13, .10, .12, .11, .13, .20], i / 20) for i in range(21)], 12, "bal_parlak", yukari=DIK)
    bitir("bal_kafes")


def taht():
    basla(70)
    for i, (r, z, h) in enumerate(((5.2, 0, .55), (4.0, .55, .55), (2.9, 1.10, .55))): donustur(yumusat_aci(egri("basamak", altigen(r, don=math.pi / 6), kalin=h, pah=.12, mat="balmumu"), 30), Matrix.Translation((0, 0, z + h / 2)))
    kutu("oturak", (0, .3, 2.1), (2.4, 1.9, .9), "balmumu", .2, None, 3); kutu("minder", (0, .2, 2.62), (2.1, 1.6, .34), "kumas_mor", .15, None, 3)
    for x in range(-2, 3):
        for z in range(6 - abs(x)): donustur(egri("s", altigen(.62, don=math.pi / 6), [altigen(.42, don=math.pi / 6, ters=True)], kalin=.55, pah=.06, mat="altin_parlak" if z == 5 - abs(x) else "balmumu"), Matrix.Translation((x * 1.02 + (.0 if z % 2 == 0 else 0), 1.35, 2.3 + z * .98 + (.49 if x % 2 else 0))) @ Matrix.Rotation(math.pi / 2, 4, "X"))
    for s, _ in YANLAR: boru("kol", catmull([(s * 1.35, .9, 2.4), (s * 1.42, .2, 3.05), (s * 1.42, -.8, 3.0), (s * 1.50, -1.05, 2.5)], 16), [.20] * 17, 14, "altin_parlak", yukari=(1, 0, 0)); boru("mesale", [(s * 3.2, -.4, 1.0), (s * 3.2, -.4, 4.2), (s * 3.2, -.4, 4.5)], [.13, .13, .34], 14, "altin_parlak", yukari=DIK); elips("alev", (s * 3.2, -.4, 4.75), (.30, .30, .42), 18, 14, "bal_parlak", eksen="Z")
    bitir("taht")


def petek_sutun():
    basla(71); boru("s", [(0, 0, 12 * i / 40) for i in range(41)], [ara([2.4, 1.35, 1.0, .95, 1.1, 1.6, 2.8], i / 40) for i in range(41)], 30, "balmumu", yukari=DIK, sekil=lambda t, a: 1 + .06 * math.sin(6 * a + t * 5) + .04 * math.sin(a * 13 - t * 20))
    for q in range(12): a = random.uniform(0, 6.28); z = random.uniform(5, 11); r = ara([2.4, 1.35, 1.0, .95, 1.1, 1.6, 2.8], z / 12) * .98; boy = random.uniform(.8, 2.6); boru("a", [Vector((r * math.cos(a), r * math.sin(a), z - boy * i / 12)) for i in range(13)], [.17 * ara([.4, .8, .7, .7, 1.1, .7, .05], i / 12) for i in range(13)], 10, "bal_parlak", yukari=DIK)
    bitir("petek_sutun")


# ================================================================ dağınık eşyalar ve bahçe

def esyalar():
    for no, ip in enumerate(("camtop_mavi", "kumas_kirmizi", "kumas_yesil")): basla(80 + no); makara((0, 0, .16), 1.55, 3.5, ip); bitir(f"makara_{no + 1}")
    basla(83)
    boru("kalem", [(-6, 0, .55), (4.6, 0, .55)], [.60, .60], 6, "plastik_yesil", yukari=(0, 0, 1)); boru("uc", [(4.6, 0, .55), (6.0, 0, .55)], [.60, .19], 24, "ahsap_acik", yukari=(0, 0, 1)); boru("kursun", [(6.0, 0, .55), (6.55, 0, .55)], [.19, .01], 16, "goz_bebek", yukari=(0, 0, 1)); boru("bilezik", [(-6.75 + .05 * i, 0, .55) for i in range(16)], [.60 + .035 * (i % 3 == 0) for i in range(16)], 30, "pirinc", yukari=(0, 0, 1)); boru("silgi", [(-7.7, 0, .55), (-7.55, 0, .55), (-6.75, 0, .55)], [.45, .56, .57], 26, "petal_pembe", yukari=(0, 0, 1)); bitir("kalem")
    for no, m in enumerate(("plastik_kirmizi", "plastik_mavi")):
        basla(84 + no); kutu("kup", (0, 0, 1.5), (3, 3, 3), "ahsap_acik", .22, None, 3)
        for (n, d) in ((0, (0, -1, 0)), (1, (1, 0, 0)), (2, (0, 1, 0)), (3, (-1, 0, 0)), (4, (0, 0, 1))):
            M = Matrix.Translation(Vector((0, 0, 1.5)) + Vector(d) * 1.49) @ Vector(d).to_track_quat("Z", "Y").to_matrix().to_4x4(); donustur(egri("cer", [(-1.15, -1.15), (1.15, -1.15), (1.15, 1.15), (-1.15, 1.15)], [[(-.98, -.98), (-.98, .98), (.98, .98), (.98, -.98)]], kalin=.08, pah=.02, mat=m), M)
            sekil = [daire(.62, 30), [(.75 * math.cos(math.pi / 2 + k * 2.094), .75 * math.sin(math.pi / 2 + k * 2.094)) for k in range(3)], altigen(.70), [((.80 if k % 2 == 0 else .34) * math.cos(math.pi / 2 + k * math.pi / 5), (.80 if k % 2 == 0 else .34) * math.sin(math.pi / 2 + k * math.pi / 5)) for k in range(10)], [(-.55, -.55), (.55, -.55), (.55, .55), (-.55, .55)]][(n + no) % 5]; donustur(egri("s", sekil, kalin=.10, pah=.025, mat=m), M)
        bitir(f"tahta_kup_{no + 1}")
    basla(86)
    for s in (1, -1): donustur(tahta("m", (0, 0, 0), (5.6, .62, .34), "ahsap_acik"), Matrix.Translation((0, 0, .52 + s * .30)) @ Matrix.Rotation(s * math.radians(4.5), 4, "Y"))
    boru("yay", [(.25 + .010 * i, .34 * math.cos(i * .7), .52 + .46 * math.sin(i * .7)) for i in range(36)], [.05] * 36, 8, "celik", yukari=(1, 0, 0)); bitir("mandal")
    basla(87); P = []
    for (cx, cy, r, a0, a1) in ((2.0, 0, .75, -90, 90), (-2.0, 0, .75, 90, 270), (1.4, .16, .55, -90, 90), (-1.3, .16, .52, 90, 230)): P += [(cx + r * math.cos(math.radians(a0 + (a1 - a0) * i / 10)), cy + r * math.sin(math.radians(a0 + (a1 - a0) * i / 10)), .12) for i in range(11)]
    boru("atac", catmull(P, 150), [.10] * 151, 10, "camtop_mavi"); bitir("atac")
    basla(88); boru("bas", [(0, 0, z) for z in (1.0, 1.08, 1.22, 1.30, 2.0, 2.10, 2.22, 2.30)], [.95, 1.05, 1.02, .50, .46, .80, .82, .55], 40, "plastik_sari", yukari=DIK); boru("uc", [(0, 0, 1.05), (0, 0, .3), (0, 0, -.6)], [.09, .08, .004], 12, "celik", yukari=DIK); bitir("raptiye")
    for no, m in enumerate(("goz_mor", "goz_buz", "goz_altin")): basla(89 + no); elips("b", (0, 0, 1.2), (1.2, 1.2, 1.2), 56, 36, "cam", eksen="Z"); boru("g", [(.62 * math.sin(k * .22) * math.sin(math.pi * k / 24), .62 * math.cos(k * .22) * math.sin(math.pi * k / 24), .35 + 1.7 * k / 24) for k in range(25)], [(.24 * math.sin(math.pi * k / 24) + .01, .05) for k in range(25)], 10, m); bitir(f"misket_{no + 1}")
    # oyuncak kova ve kürek
    basla(93); S = 80; prof = [(4.6, 0), (4.8, .3), (6.4, 10.6), (7.0, 10.8), (7.0, 11.4), (6.3, 11.4), (4.5, .6)]; v = []; uv = []; f = []
    for i, (r, z) in enumerate(prof):
        for j in range(S + 1): a = 2 * math.pi * j / S; q = r + (.35 if i in (1, 2) and (j // 5) % 2 else 0); v.append((q * math.cos(a), q * math.sin(a), z)); uv.append((j / S, i / 6))
    for i in range(len(prof) - 1):
        for j in range(S): k = i * (S + 1) + j; f.append((k, k + 1, k + S + 2, k + S + 1))
    yumusat_aci(nesne("kova", v, f, uv, mat="plastik_kirmizi"), 35); boru("kum", [(0, 0, 8.6), (0, 0, 9.4), (0, 0, 10.6)], [6.0, 4.2, .3], 40, "kum_beden", yukari=DIK); boru("sap", catmull([(6.9, 0, 11.0), (6.0, 3.8, 15.4), (0, 5.6, 17.4), (-6.0, 3.8, 15.4), (-6.9, 0, 11.0)], 40), [.34] * 41, 12, "plastik_beyaz", yukari=(0, 0, 1)); bitir("kova")
    basla(94); boru("sap", [(0, 0, z) for z in (7, 8, 16, 17, 21)], [.9, .75, .70, .80, .70], 20, "plastik_mavi", yukari=DIK); boru("tutamak", [(1.9 * math.cos(a), 0, 22.6 + 1.6 * math.sin(a)) for a in [2 * math.pi * i / 32 for i in range(33)]], [.55] * 33, 14, "plastik_mavi", yukari=(0, 1, 0))
    v = []; f = []; uv = []; X, Y = 20, 14
    for i in range(X + 1):
        t = i / X; w = 3.4 * (1 - .10 * t) * (1 if t < .8 else math.sqrt(max(.02, 1 - ((t - .8) / .2) ** 2)))
        for j in range(Y + 1): u = j / Y * 2 - 1; v.append((u * w, -.9 * u * u * (1 - .4 * t) + .5 * t * t, 8.2 - 9.4 * t)); uv.append((t, j / Y))
    for i in range(X):
        for j in range(Y): k = i * (Y + 1) + j; f.append((k, k + 1, k + Y + 2, k + Y + 1))
    kalinlastir(nesne("agiz", v, f, uv, mat="plastik_mavi", kaynak=False), .40); bitir("kurek")


def bahce():
    basla(95)   # çit: 5 tahta
    for q in range(5): x = -16 + 8 * q; tahta("c", (x, 0, 26 + random.uniform(-1, 1)), (6.6, 1.0, 52), "cit"); boru("uc", [(x, 0, 51.5), (x, 0, 55)], [4.4, .1], 4, "cit", yukari=(1, 1, 0))
    for z in (12, 40): tahta("k", (0, 1.2, z), (40, 1.2, 4), "cit")
    bitir("cit")
    basla(96); tahta("t", (0, 0, 4), (60, 5, 9), "cit"); [elips("civi", (s * 27, -2.6, 4 + z), (.6, .4, .6), 14, 8, "pas_gri") for s in (1, -1) for z in (-2.4, 2.4)]; bitir("havuz_kenari")
    basla(97)   # ot: bir tutam
    for q in range(9):
        a = random.uniform(0, 6.28); r = random.uniform(.0, .9); h = random.uniform(5.5, 10); eg = random.uniform(.6, 2.6); k = Vector((r * math.cos(a), r * math.sin(a), 0)); d = Vector((math.cos(a), math.sin(a), 0)); yan = Vector((-d.y, d.x, 0)); v = []; uv = []; f = []
        for i in range(8): t = i / 7; p = k + d * eg * t * t + Vector((0, 0, h * t * (1 - .12 * t))); w = .34 * (1 - t) ** .7 + .01; v += [p - yan * w, p + d * .08, p + yan * w]; uv += [(0, t), (.5, t), (1, t)]
        for i in range(7): b = i * 3; f += [(b, b + 1, b + 4, b + 3), (b + 1, b + 2, b + 5, b + 4)]
        nesne("o", v, f, uv, mat="ot", kaynak=False)
    bitir("ot")
    basla(98)   # ağaç: gövde ve yaprak kümeleri
    P = catmull([(0, 0, -4), (1, 0, 30), (-2, 2, 70), (3, -2, 110), (0, 0, 150)], 40); boru("g", P, [ara([17, 11, 9.5, 8, 5], i / 40) for i in range(41)], 40, "ahsap_kabuk", yukari=DIK, sekil=lambda t, a: 1 + .07 * math.sin(a * 9 + 3 * math.sin(t * 7)) + .05 * math.sin(a * 17 + t * 30) + .35 * max(0, .12 - t) * 6 * (.5 + .5 * math.cos(5 * a)))
    for q in range(7): a = q * .9 + .4; b = P[22 + 2 * q]; boru("d", catmull([b, b + Vector((math.cos(a) * 22, math.sin(a) * 22, 16)), b + Vector((math.cos(a) * 48, math.sin(a) * 48, 26))], 12), [ara([4.5, 3, 1], i / 12) for i in range(13)], 14, "ahsap_kabuk", yukari=(0, 0, 1))
    for q in range(26): a = random.uniform(0, 6.28); r = random.uniform(8, 56); yumak = tas("y", (r * math.cos(a), r * math.sin(a), 120 + random.uniform(0, 60) * (1 - r / 90)), random.uniform(17, 27), "yaprak_kume", 1.6, 3)
    bitir("agac")
    basla(99)   # ev: duvar, çatı, ışıklı pencere
    kutu("d", (0, 0, 130), (420, 60, 260), "ev_duvar", 0); kutu("c", (0, -10, 268), (460, 110, 24), "ahsap_kirmizi", 2)
    for x in (-130, 0, 130):
        kutu("p", (x, -31, 150), (74, 3, 100), "pencere_isigi", 0)
        for dx in (-38, 0, 38): kutu("cr", (x + dx, -33, 150), (6, 6, 108), "petal_beyaz", 1)
        for dz in (-52, 0, 52): kutu("cy", (x, -33, 150 + dz), (82, 6, 6), "petal_beyaz", 1)
    bitir("ev")


# ================================================================ mağara

def mantarlar():
    """Karanlıkta parlayan mantar öbekleri."""
    for no, (tohum, liste) in enumerate(((81, ((0, 0, 1.0, .62), (.62, .18, .62, .42), (-.50, .30, .46, .34), (.22, -.52, .34, .26))), (82, ((0, 0, 1.55, .46), (.46, -.12, 1.05, .34), (-.40, .10, .80, .30), (-.10, -.44, .55, .24), (.30, .46, .40, .22)))), 1):
        basla(tohum)
        for x, y, h, r in liste:
            ex = x * .30 + random.uniform(-.06, .06); ey = y * .30 - .05
            boru("sap", catmull([(x, y, -.10), (x + ex * .2, y + ey * .2, h * .45), (x + ex, y + ey, h)], 14), [r * (.26 - .10 * math.sin(math.pi * i / 14)) for i in range(15)], 14, "mantar_sap", yukari=DIK)
            n = 16; bas = [(math.sin(math.pi * .5 * i / n) ** .8, math.cos(math.pi * .5 * i / n)) for i in range(n + 1)]; D = dogrult((x + ex, y + ey, h - r * .10), (ex * .5, ey * .5, 1))
            donustur(boru("kapak", [(0, 0, r * .72 * c) for q, c in reversed(bas)] + [(0, 0, -.05 * r), (0, 0, .05 * r), (0, 0, .16 * r)], [max(.002, r * q) for q, c in reversed(bas)][::1] + [r * .93, r * .55, r * .20], 34, "mantar_kapak", yukari=DIK, kapak=False, sekil=lambda t, a: 1 + .035 * math.sin(a * 5 + x * 9)), D)
            donustur(boru("alt", [(0, 0, -.03 * r), (0, 0, .10 * r), (0, 0, .17 * r)], [r * .94, r * .52, r * .20], 34, "mantar_isik", yukari=DIK, kapak=False), D)
            for q in range(5): a = q * 2.4 + x * 5; b = .35 + .22 * (q % 3); elips("benek", D @ Vector((r * math.sin(b) ** .8 * math.cos(a), r * math.sin(b) ** .8 * math.sin(a), r * .72 * math.cos(b))), (r * .10, r * .10, r * .05), 10, 6, "mantar_isik")
        bitir(f"mantar_{no}")


def kizak():
    """Kömür yokuşunda üstüne binilen gazoz kapağı; dişleri yukarı bakar."""
    basla(83); S = 252; v = []; uv = []; f = []
    kenar = [(0, .0), (.40, -.008), (.72, -.012), (.89, -.004), (.97, .036), (1.01, .10), (1.04, .20), (1.096, .33), (1.112, .36), (1.09, .364), (1.0, .20), (.94, .08), (.84, .044), (.4, .04), (0, .04)]
    for r, z in kenar:
        for j in range(S + 1):
            a = 2 * math.pi * j / S; t = max(0, min(1, (r - .94) / .14)); rr = r * (1 + .040 * t * math.cos(21 * a)); v.append((rr * math.cos(a), rr * math.sin(a), z + .020 * t * math.cos(21 * a))); uv.append((.5 + r * math.cos(a) / 2.3, .5 + r * math.sin(a) / 2.3))
    for i in range(len(kenar) - 1):
        for j in range(S): k = i * (S + 1) + j; f.append((k, k + 1, k + S + 2, k + S + 1))
    nesne("kapak", v, f, uv, mat="kapak"); bitir("kizak")


# ================================================================ Yarık

def ag():
    """İki dala gerilmiş eski file; yusufçuk buna takılır. Ortadan iki yana ayrılır (ag_sol, ag_sag)."""
    basla(81); GEN, ALT, UST = 2.9, .35, 4.3
    for s, ad in YANLAR:
        parca("direk_" + ad, None); boru("dal", [(s * (GEN + .05 + .10 * math.sin(q * .9 + s)), .10 * math.cos(q * 1.3), -.8 + q * .62) for q in range(10)], [.17 - .009 * q for q in range(10)], 12, "ahsap_kabuk", yukari=DIK, sekil=lambda t, a: 1 + .10 * math.sin(a * 3 + t * 20))
        boru("surgun", [(s * GEN, 0, 3.0), (s * (GEN + .5), -.1, 3.5), (s * (GEN + .7), -.05, 4.1)], [.08, .06, .03], 8, "ahsap_kabuk", yukari=DIK)
        for z in (.6, 1.8, 3.0, 4.1): boru("bag", [(s * (GEN + .05) + .21 * math.cos(a), .21 * math.sin(a), z + .03 * math.sin(a * 3)) for a in [i * .45 for i in range(29)]], [.028] * 29, 6, "ip", yukari=(0, 0, 1))
    def y(u, z): return -.75 * (1 - u * u) * math.sin(math.pi * (z - ALT) / (UST - ALT)) ** .7 if ALT < z < UST else 0.0
    def nokta(u, w): u += .035 * noise.noise(Vector((u * 4, w * 4, 1))); z = ALT + (UST - ALT) * w - .22 * (1 - u * u) * w; return Vector((u * GEN, y(u, z), z + .05 * noise.noise(Vector((u * 5, w * 5, 7)))))
    for s, ad in YANLAR:
        parca("ag_" + ad, None, (s * GEN, 0, 2.2), (s * GEN, 0, 2.2)); N = 9
        for q in range(N + 1): u = s * q / N; boru("dik", [nokta(u, i / 24) for i in range(25)], [.022 if 0 < q else .03] * 25, 5, "ip", yukari=DIK)
        for q in range(14): w = q / 13; boru("yatay", [nokta(s * i / 16, w) for i in range(17)], [.036 if q in (0, 13) else .022] * 17, 5, "ip", yukari=(0, 0, 1))
    bitir("ag")


def camasir():
    """Yarık'ın iki yakasına gerilmiş çamaşır ipi: çoraplar ve bir mendil. Ortası x = 0, uçları x = ±38."""
    basla(82); ip = lambda x: 6.0 * (x / 38) ** 2 - 6.0
    boru("ip", [(x, 0, ip(x)) for x in [-38 + 76 * i / 90 for i in range(91)]], [.17] * 91, 8, "ip", yukari=DIK, sekil=lambda t, a: 1 + .16 * math.sin(a * 3 + t * 900))
    def mandal(x):
        for s in (1, -1): kutu("m", (x, s * .22, ip(x) - .35), (.55, .26, 2.6), "ahsap_acik", .06, Matrix.Rotation(s * .10, 4, "X"))
        boru("yay", [(x - .34 + .68 * i / 20, .30 * math.cos(i * 1.9), ip(x) - .1 + .30 * math.sin(i * 1.9)) for i in range(21)], [.05] * 21, 6, "celik", yukari=DIK)
    def corap(x, renk, renk2, yon=1, boy=8.6):
        z0 = ip(x) - .9; m = catmull([(x, 0, z0), (x + .1 * yon, .1, z0 - boy * .35), (x + .1 * yon, 0, z0 - boy * .70), (x + .7 * yon, -.1, z0 - boy * .92), (x + 2.4 * yon, -.1, z0 - boy * 1.02), (x + 4.3 * yon, 0, z0 - boy * 1.0)], 72)
        n = len(m); r = [(ara([1.55, 1.42, 1.30, 1.38, 1.62, 1.45, 1.28, .30], i / (n - 1)), ara([.42, .55, .70, .85, .95, .85, .70, .15], i / (n - 1))) for i in range(n)]; adim = 6
        for q in range(0, n - 1, adim): bit = min(n, q + adim + 1); boru("corap", m[q:bit], r[q:bit], 26, renk if (q // adim) % 2 == 0 or q > n - 12 else renk2, yukari=DIK, kapak=q + adim >= n - 1, sekil=lambda t, a: 1 + .018 * math.sin(a * 30))
        boru("lastik", [m[0] + Vector((0, 0, d)) for d in (.18, .10, -.75, -.85)], [(1.45, .36), (1.68, .52), (1.68, .58), (1.5, .5)], 30, renk2, yukari=DIK, kapak=False, sekil=lambda t, a: 1 + .035 * math.sin(a * 26))
        mandal(x - .9); mandal(x + .9)
    corap(-20.5, "kumas_kirmizi", "kumas_krem"); corap(-11.5, "kumas_kirmizi", "kumas_krem", 1, 9.2); corap(20.0, "kumas_mor", "kumas_hardal", -1, 7.6)
    v = []; uv = []; f = []; W, H = 9.0, 7.5; N = 26   # mendil: ipten sarkan, rüzgârda kabarmış kumaş
    for i in range(N + 1):
        for j in range(N + 1): u, w = i / N, j / N; x = 8.6 + (u - .5) * W * (1 - .06 * math.sin(math.pi * u) * w); v.append((x, .55 * math.sin(u * 11 + w * 2) * w ** .6 + 1.5 * w * w * math.sin(math.pi * u), ip(x) - .1 - H * w - .5 * math.sin(math.pi * u) * w)); uv.append((u * 4, w * 4))
    for i in range(N):
        for j in range(N): k = i * (N + 1) + j; f.append((k, k + 1, k + N + 2, k + N + 1))
    kalinlastir(nesne("mendil", v, f, uv, mat="kumas_mavi"), .10); mandal(4.6); mandal(12.6)
    bitir("camasir")


ORUMCEK_DELIK = (5.0, 1.5, 4.0)      # x, y (yukarı), yarıçap; dunya/ucus.gd ile aynı

def orumcek():
    """Kanyonu kapatan örümcek ağı; bir yeri yırtık. Merkezi (0, 0), göbeğinden 30 m öteye tutunur."""
    basla(83); hx, hz, hr = ORUMCEK_DELIK; N = 18; aci = [2 * math.pi * i / N + random.uniform(-.09, .09) for i in range(N)]; boy = [random.uniform(27, 33) * (1 if abs(math.cos(a)) > .5 else .72) for a in aci]
    def acik(p): return math.hypot(p.x - hx, p.z - hz) > hr + .35 * math.sin(math.atan2(p.z - hz, p.x - hx) * 7)
    def ciz(ad, p, r):
        parcalar = [[]]
        for q in p:
            if acik(q): parcalar[-1].append(q)
            elif parcalar[-1]: parcalar.append([])
        for l in parcalar:
            if len(l) > 2: boru(ad, l, [r] * len(l), 5, "ipek", yukari=DIK)
    for a, b in zip(aci, boy): ciz("kol", [Vector((math.cos(a) * b * i / 40, .4 * math.sin(i * .16), math.sin(a) * b * i / 40)) for i in range(41)], .075)
    for q in range(13):
        r = 1.6 + q * 1.28; l = []
        for i in range(N + 1):
            a0, a1 = aci[i % N] + (2 * math.pi if i >= N else 0), aci[(i + 1) % N] + (2 * math.pi if i + 1 >= N else 0)
            for j in range(6): t = j / 6; a = a0 + (a1 - a0) * t; l.append(Vector((math.cos(a), 0, math.sin(a))) * (r + 1.28 * i / N) * (1 - .10 * math.sin(math.pi * t)) + Vector((0, .15 * math.sin(a * 3 + q), 0)))
            if i == N: break
        ciz("tur", l, .055)
        for i in range(0, len(l), 5):
            if acik(l[i]) and random.random() < .55: elips("cig", l[i] + Vector((0, 0, -.12)), (.17, .17, .20), 10, 7, "cig")
    for q in range(9): a = 2 * math.pi * q / 9; p = Vector((hx + math.cos(a) * hr, 0, hz + math.sin(a) * hr)); boru("sarkan", [p + Vector((.25 * math.sin(i * 1.1 + q), 0, -i * random.uniform(.18, .34))) for i in range(6)], [.045] * 6, 4, "ipek", yukari=DIK)
    bitir("orumcek")


def kok_boru(ad, yol, r0, r1, seg=22, sal=.35, adim=70):
    """Boğumlu, burulan kök: kalın başlar, incelir."""
    m = catmull([Vector(q) for q in yol], adim); n = len(m); f = random.uniform(0, 99)
    m = [q + Vector((noise.noise(Vector((i * .16, f, 0))), noise.noise(Vector((i * .16, f, 5))), noise.noise(Vector((i * .16, f, 9))))) * sal * min(1, i / 6) for i, q in enumerate(m)]
    r = [(r0 + (r1 - r0) * (i / (n - 1)) ** .85) * (1 + .16 * noise.noise(Vector((i * .22, f, 3)))) for i in range(n)]
    d = (m[1] - m[0]).normalized(); boru(ad, m, r, seg, "ahsap_kabuk", yukari=(0, 1, 0) if abs(d.y) < .8 else (0, 0, 1), sekil=lambda t, a: 1 + .13 * math.sin(a * 3 + t * 9 + f) + .07 * math.sin(a * 7 - t * 15), uvy=(0, 6)); return m


def dev_kokler():
    """Yarık'ın duvarından çıkan kökler. kok_dik ortada aşağı sarkar (x = 0), kok_yatay karşıdan karşıya geçer (z = 0)."""
    basla(84); m = kok_boru("ana", [(-36, 2, 15), (-24, 0, 14), (-12, -1.5, 12.5), (-4, -.6, 8), (-.4, 0, 0), (.4, .3, -11), (-.3, 0, -22), (.3, .2, -34)], 2.3, .12)
    for i, (dx, dy, boy, r) in {14: (-3, 2, 9, .42), 22: (2, -3, 7, .36), 30: (3.5, 1.5, 12, .45), 38: (-3.2, 1.6, 9, .34), 46: (2.6, -1.4, 8, .28), 54: (-2.2, -1.2, 6, .2)}.items():
        p = m[i]; kok_boru("yan", [p, p + Vector((dx * .5, dy * .5, -boy * .2)), p + Vector((dx, dy, -boy * .6)), p + Vector((dx * 1.1, dy * 1.2, -boy))], r, .03, 12, .2, 26)
    bitir("kok_dik"); basla(85)
    m = kok_boru("ana", [(-38, 0, 5), (-24, 1, 2.6), (-10, -.6, .3), (0, 0, 0), (12, .6, .4), (25, -.8, 2.2), (38, 0, 6)], 1.9, 1.25, 22, .3)
    for i in range(6, 66, 6): p = m[i]; boy = random.uniform(2.5, 6.5); x, y = random.uniform(-1, 1), random.uniform(-1, 1); kok_boru("sacak", [p, p + Vector((x * .4, y * .4, -boy * .35)), p + Vector((x, y, -boy))], random.uniform(.12, .26), .02, 9, .15, 16)
    kok_boru("dal", [m[20], m[20] + Vector((3, 3, 2.5)), m[20] + Vector((9, 4, 3.5)), m[20] + Vector((17, 1, 1.5))], .7, .3, 14, .2, 34); bitir("kok_yatay")


if __name__ == "__main__":
    hepsi = [dikis_kutusu, ors, cay_mumu, tezgah, tabela, mangal, komur_yigini, karakol_dis, ray, vagon, ahsap_destek, hurda, vantilator, fis, petek_kapi, bal_kafes, taht, petek_sutun, esyalar, bahce, mantarlar, kizak, ag, camasir, orumcek, dev_kokler]
    istenen = os.environ.get("ESYA", "").split(",") if os.environ.get("ESYA") else None
    for is_ in hepsi:
        if not istenen or is_.__name__ in istenen: is_()
