"""Kahraman: palamut şapkalı, kırmızı atkılı, iki makas yarısıyla dövüşen minik insan.

Uzuvlar düz sarkan duruşta ve kendi eklemlerinin etrafında modellenir.
Duruşu ve hareketi Godot'da kahraman/beden.gd verir; parça adları orada kullanılır.
"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ortak import *

cikis = sys.argv[sys.argv.index("--") + 1]
random.seed(5); sifirla()

# gövdenin sabit noktaları
KALCA = Vector((0, .02, .50)); BEL = Vector((0, .017, .535)); GOGUS = Vector((0, -.05, .80))
BOYUN = Vector((0, -.09, .905)); BAS = Vector((0, -.115, 1.075))
# uzuv boyları
UST_BACAK, ALT_BACAK, BILEK = .235, .235, .100
UST_KOL, ALT_KOL, AVUC = .235, .215, .045
DIK = (0, 1, 0)
YANLAR = ((1, "sol"), (-1, "sag"))


def dikey(z0, z1, n, x=0.0, y=0.0):
    return [(x, y, z0 + (z1 - z0) * i / n) for i in range(n + 1)]


def halka(merkez, rx, ry, dalga=.003, n=19):
    return [(merkez[0] + rx * math.cos(q * 2 * math.pi / (n - 1)), merkez[1] + ry * math.sin(q * 2 * math.pi / (n - 1)), merkez[2] + dalga * math.sin(q)) for q in range(n)]


# ---------------------------------------------------------------- tunik ve kemer
N = 44; KEMER = 15
hat = catmull([KALCA + Vector((0, .015, -.20)), KALCA + Vector((0, .01, -.08)), KALCA + Vector((0, -.005, .04)), (KALCA + GOGUS) / 2, GOGUS,
               BOYUN + Vector((0, .01, -.035)), BOYUN], N)
en = [(ara([.235, .195, .150, .158, .178, .120, .070], i / N), ara([.205, .168, .122, .128, .138, .098, .066], i / N)) for i in range(N + 1)]
kivrim = lambda t, a: 1 + .070 * (1 - yum(0, .42, t)) * math.sin(9 * a + 1.3 * math.sin(2 * a)) + .018 * math.sin(5 * a + t * 16) * yum(.3, .5, t)

parca("kalca", None, (0, 0, UST_BACAK + ALT_BACAK + BILEK))
parca("etek", "kalca", (0, 0, 0), KALCA)
boru("t_etek", hat[:KEMER + 1], en[:KEMER + 1], 72, "tunik", yukari=DIK, kapak=False, uvy=(0, KEMER / N), sekil=lambda t, a: kivrim(t * KEMER / N, a))
boru("t_astar", hat[:KEMER + 1], [(x * .93, z * .93) for x, z in en[:KEMER + 1]], 72, "tunik_ic", yukari=DIK, sekil=lambda t, a: kivrim(t * KEMER / N * .5, a))

parca("govde", "kalca", BEL - KALCA, BEL)
boru("t_ust", hat[KEMER - 1:], en[KEMER - 1:], 72, "tunik", yukari=DIK, kapak=False, uvy=((KEMER - 1) / N, 1), sekil=lambda t, a: kivrim((KEMER - 1 + t * (N - KEMER + 1)) / N, a))
for k in range(3):
    boru(f"kemer{k}", [BEL + Vector((.158 * math.cos(q * math.pi / 24), .130 * math.sin(q * math.pi / 24), .021 * k - .018 + .004 * math.sin(q * .9 + k))) for q in range(49)], [.0135] * 49, 10, "ip")
boru("kese", catmull([(.135, .075, .555), (.150, .090, .50), (.152, .095, .445), (.148, .09, .405)], 16), [ara([.018, .050, .060, .030], i / 16) for i in range(17)], 24, "deri_acik",
     sekil=lambda t, a: 1 + .05 * math.sin(7 * a) * (1 - t))

# ---------------------------------------------------------------- bacaklar
pant = lambda i: 1 + .055 * math.sin(i * 1.25) + .03 * math.sin(i * 2.7)
for s, yan in YANLAR:
    parca(f"bacak_ust_{yan}", "kalca", (s * .088, 0, 0))
    elips("kalca_top", (0, 0, 0), (.106, .106, .100), 28, 18, "pantolon", eksen="Z")
    boru("uyluk", dikey(0, -UST_BACAK, 17), [ara([.106, .110, .098], i / 17) * pant(i + s) for i in range(18)], 28, "pantolon", yukari=DIK, uvy=(0, .5), sekil=lambda t, a: 1 + .035 * math.sin(3 * a + t * 5))
    parca(f"bacak_alt_{yan}", f"bacak_ust_{yan}", (0, 0, -UST_BACAK))
    elips("diz", (0, 0, 0), (.097, .099, .097), 28, 18, "pantolon", eksen="Z")
    boru("baldir", dikey(0, -.19, 15), [ara([.097, .096, .086], i / 15) * pant(i + 3 * s) for i in range(16)], 28, "pantolon", yukari=DIK, uvy=(.5, 1), sekil=lambda t, a: 1 + .035 * math.sin(3 * a + 5 + t * 5))
    boru("konc", dikey(-.165, -.295, 10), [.092 - .0016 * i for i in range(11)], 28, "deri", yukari=DIK)
    boru("konc_kivrim", dikey(-.148, -.192, 3), [.090, .108, .108, .092], 28, "deri_acik", yukari=DIK)
    for k in range(3): boru(f"bilek_ip{k}", halka((0, 0, -.252 + .018 * k), .090, .090), [.0075] * 19, 8, "ip")
    parca(f"ayak_{yan}", f"bacak_alt_{yan}", (0, 0, -ALT_BACAK))
    boru("cizme", catmull([(0, .080, -.048), (0, .035, -.034), (0, -.045, -.030), (s * .012, -.125, -.044), (s * .018, -.190, -.056)], 20),
         [(ara([.045, .082, .086, .088, .045], i / 20), ara([.045, .066, .068, .052, .028], i / 20)) for i in range(21)], 26, "deri")
    boru("taban", catmull([(0, .090, -.088), (0, .035, -.088), (0, -.045, -.088), (s * .012, -.125, -.088), (s * .018, -.200, -.086)], 20),
         [(ara([.05, .088, .088, .094, .048], i / 20), .013) for i in range(21)], 22, "taban")


# ---------------------------------------------------------------- makasın yarısı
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


# elin içindeki eksenler: makasın +X'i öne, keskin ağzı aşağı bakar
TUTUS = Matrix(((0, 0, -1), (-1, 0, 0), (0, 1, 0))).to_4x4()

# ---------------------------------------------------------------- kollar
for s, yan in YANLAR:
    parca(f"kol_ust_{yan}", "govde", Vector((s * .148, -.050, .842)) - BEL)
    elips("omuz", (0, 0, 0), (.084, .084, .080), 28, 18, "tunik", eksen="Z")
    boru("kol", dikey(0, -UST_KOL, 24), [ara([.080, .078, .072, .068, .066], i / 24) * (1 + .05 * math.sin(i * 1.5)) for i in range(25)], 26, "tunik", yukari=DIK, sekil=lambda t, a: 1 + .03 * math.sin(4 * a + t * 11))
    parca(f"kol_alt_{yan}", f"kol_ust_{yan}", (0, 0, -UST_KOL))
    elips("dirsek", (0, 0, 0), (.066, .066, .066), 26, 16, "tunik", eksen="Z")
    boru("manset", dikey(.006, -.060, 5), [.062, .078, .081, .080, .076, .056], 26, "tunik_ic", yukari=DIK)
    boru("onkol", dikey(-.02, -ALT_KOL - .01, 13), [ara([.052, .049, .044, .046], i / 13) for i in range(14)], 22, "deri", yukari=DIK)
    for k in range(4): boru(f"kol_sargi{k}", halka((0, 0, -.095 - .025 * k), .050, .050), [.0085] * 19, 8, "ip")
    parca(f"el_{yan}", f"kol_alt_{yan}", (0, 0, -ALT_KOL))
    yer = Matrix.Translation((0, 0, -AVUC)) @ TUTUS
    donustur(elips("avuc", (0, 0, 0), (.058, .050, .047), 24, 16, "eldiven"), yer)
    for k in range(4):
        px = -.042 + .028 * k
        donustur(boru(f"parmak{k}", [(px, .052 * math.cos(math.radians(-150 + 300 * i / 14)), .050 * math.sin(math.radians(-150 + 300 * i / 14))) for i in range(15)], [.0165 + .002 * math.sin(i * .9) for i in range(15)], 12, "eldiven", yukari=(1, 0, 0)), yer)
    parca(f"makas_{yan}", f"el_{yan}", (0, 0, -AVUC))
    for o in makas(): donustur(o, TUTUS @ Matrix.Translation((.105, 0, 0)))

# ---------------------------------------------------------------- atkı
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

# ---------------------------------------------------------------- kendi kanatları
for s, yan in YANLAR:
    for ad, L, W, kok, yon in (("on", .66, .30, (s * .040, .085, .815), (13, 27, -10)), ("arka", .46, .23, (s * .040, .090, .760), (20, -13, -6))):
        parca(f"kanat_{ad}_{yan}", "govde", Vector(kok) - BEL, kok)
        kanat(f"zar_{ad}_{yan}", L, W, kok, yon, s)

# ---------------------------------------------------------------- baş
parca("bas", "govde", BOYUN - BEL, BOYUN)
elips("kafa", BAS, (.150, .158, .172), 40, 28, "ten", eksen="Z")
boru("ense", [BOYUN + Vector((0, 0, -.03)), BOYUN + Vector((0, 0, .04)), BAS + Vector((0, .01, -.10))], [.062, .058, .070], 24, "ten", yukari=DIK)
elips("burun", BAS + Vector((0, -.160, -.052)), (.019, .022, .017), 20, 14, "ten")
for s, yan in YANLAR:
    boru(f"kulak{s}", catmull([(s * .140, -.105, 1.035), (s * .166, -.088, 1.05), (s * .186, -.066, 1.085), (s * .176, -.075, 1.125), (s * .146, -.10, 1.12)], 16),
         [(ara([.018, .026, .024, .022, .014], i / 16), ara([.012, .017, .015, .014, .010], i / 16)) for i in range(17)], 14, "ten")
    # gözler: ağzı atkı örttüğü için duyguyu gözler ve kaşlar taşır
    goz = BAS + Vector((s * .060, -.128, -.016)); don = Matrix.Rotation(math.radians(14 * s), 3, "Z")
    elips(f"goz_ak{s}", goz, (.043, .030, .050), 28, 20, "goz_ak", don=don)
    on = goz + don @ Vector((-s * .004, -.0215, -.002))
    elips(f"goz_renk{s}", on, (.027, .0125, .031), 24, 16, "goz_renk", don=don)
    elips(f"goz_bebek{s}", on + don @ Vector((0, -.0075, 0)), (.0145, .0075, .0175), 20, 14, "goz_bebek", don=don)
    elips(f"goz_isik{s}", on + don @ Vector((.009, -.0125, .012)), (.0062, .0040, .0068), 12, 8, "goz_ak", don=don)
    kapak = elips(f"goz_kapak{s}", goz, (.047, .034, .054), 28, 20, "ten", don=don)
    kes(kapak, goz + Vector((0, 0, .020)), (s * .20, 0, -1))
    boru(f"kas{s}", catmull([BAS + Vector((s * .022, -.166, .030)), BAS + Vector((s * .060, -.166, .044)), BAS + Vector((s * .104, -.138, .034))], 12),
         [(ara([.007, .012, .004], i / 12), ara([.006, .009, .003], i / 12)) for i in range(13)], 10, "sac")
# saç tutamları
for i in range(176):
    a = math.radians(random.uniform(-52, 232)); y = random.uniform(0, 1)
    r0 = Vector((math.cos(a) * .150, math.sin(a) * .152, .055 - .075 * y + random.uniform(-.01, .01)))
    if r0.y < -.105: continue
    kisa = 1 - .45 * yum(-.02, -.10, r0.y)
    d = Vector((math.cos(a) * .05, math.sin(a) * .05 + .012, (-.085 - .035 * random.random()) * kisa)); q = Vector((random.uniform(-.018, .018), random.uniform(-.01, .022), 0))
    P = [BAS + r0 * .97, BAS + r0 * 1.05 + d * .35, BAS + r0 * 1.02 + d * .75 + q * .6, BAS + r0 * .98 + d * 1.08 + q + Vector((math.cos(a), math.sin(a), .4)) * .016]
    boru(f"sac{i}", catmull(P, 9), [(.021 * (1 - (k / 9) ** 1.7) + .0015, .011 * (1 - (k / 9) ** 1.7) + .001) for k in range(10)], 7, "sac", yukari=(math.cos(a), math.sin(a), .1))
# palamut şapkası: iç kabuk ve sarmal dizilmiş pullar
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

parcalari_kur()
disa(os.path.join(cikis, "kahraman.glb"))
