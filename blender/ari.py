"""Normal arı ve şövalye arı.

Kanatlar, bacaklar, karın ve baş ayrı parçadır; hareketi Godot'da arilar/ari.gd verir.
Adı kurk_ ile başlayan parçalar içe aktarılırken tüylenir (arac/model_aktar.gd).
"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ortak import *

cikis = sys.argv[sys.argv.index("--") + 1]
ALTIN = (1.0, .64, .085); KREM = (1.0, .86, .46); KOYU = (.040, .020, .014); AMBER = (.98, .54, .06)
KARIN = (0, .27, .02); BOYUN = (0, -.31, -.02)
YANLAR = ((1, "sol"), (-1, "sag"))
GODOT = Matrix(((1, 0, 0, 0), (0, 0, 1, 0), (0, -1, 0, 0), (0, 0, 0, 1)))


def kar(a, b, t):
    return tuple(x * (1 - t) + y * t for x, y in zip(a, b))


def godot_yeri(aci, yer, olcek=(1, 1, 1)):
    """Godot'daki dönüşü (derece) ve yeri Blender matrisine çevirir."""
    x, y, z = (math.radians(q) for q in aci)
    donus = Matrix.Rotation(y, 4, "Y") @ Matrix.Rotation(x, 4, "X") @ Matrix.Rotation(z, 4, "Z")
    return GODOT.inverted() @ (Matrix.Translation(yer) @ Matrix.Diagonal((*olcek, 1)) @ donus) @ GODOT


def govde():
    # renklerin alfa kanalı tüyün uzunluğunu verir
    def gogus(t, a, p):
        n = noise.noise(Vector(p) * 3.1) * .10; sirt = yum(-.2, .5, p.z)
        bant = yum(.10, .0, abs(p.y - .02 + n) - .13) * yum(-.1, .35, p.z)
        r = kar(kar(ALTIN, KREM, .45 * yum(-.2, .9, -p.y)), KOYU, .92 * bant)
        return (*kar(kar(KOYU, r, .55), r, sirt), .72 + .28 * sirt)
    elips("kurk_gogus", (0, 0, 0), (.335, .37, .325), 56, 36, "kurk", renkf=gogus)

    N = 84; H = 6; hat = catmull([(0, .30, .02), (0, .50, .05), (0, .78, .00), (0, 1.02, -.13), (0, 1.20, -.32)], N); yaricap = []
    for i in range(N + 1):
        t = i / N; r = ara([.10, .25, .325, .345, .325, .27, .17, .03], t) * (1 + .055 * ((t * H) % 1) ** 1.6 * (1 if t < .97 else 0)); yaricap.append((r * 1.03, r))
    def halkali(t, a, p):
        b = t * H; n = noise.noise(Vector(p) * 5) * .07; koyu = yum(.40, .52, b % 1 + n) if b >= 1 else yum(.7, .85, b % 1 + n)
        return (*kar(kar(ALTIN, AMBER, min(1, t * 1.3)), KOYU, koyu), (.62 * (1 - yum(.05, .55, t)) + .13) * (1 - .35 * koyu))
    karin = bagla(boru("kurk_karin", hat, yaricap, 56, "karin", renkf=halkali), KARIN)
    bagla(boru("igne", catmull([(0, 1.17, -.29), (0, 1.27, -.42), (0, 1.33, -.60)], 10), [.035 * (1 - i / 10) + .002 for i in range(11)], 12, "kitin"), KARIN, karin)

    def yuz(t, a, p):
        on = yum(.35, .75, -p.y); ust = yum(.0, .6, p.z)
        return (*kar(kar(KOYU, ALTIN, .75 * ust), KOYU, .55 * on), .52 * (1 - on) * (.4 + .6 * ust))
    return bagla(elips("kurk_bas", (0, -.46, -.03), (.265, .185, .25), 48, 30, "kurk", renkf=yuz), BOYUN)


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


def ari(dosya, sovalye=False):
    random.seed(3); sifirla(); bas = govde(); kitin = []; gozler = []
    bacaklar = {"on": [(.17, -.16, -.22), (.37, -.30, -.24), (.44, -.42, -.47), (.34, -.52, -.63), (.31, -.60, -.67)],
                "orta": [(.20, .0, -.24), (.48, .0, -.27), (.62, -.02, -.55), (.57, -.03, -.80), (.60, -.09, -.88)],
                "arka": [(.17, .15, -.22), (.42, .27, -.25), (.52, .47, -.55), (.47, .58, -.86), (.50, .52, -.97)]}
    for s, yan in YANLAR:
        don = Matrix.Rotation(s * math.radians(24), 3, "Z") @ Matrix.Rotation(s * math.radians(-13), 3, "Y")
        gozler.append(elips(f"goz{s}", (s * .185, -.515, .012), (.098, .125, .165), 36, 24, "goz", eksen="Z", don=don))
        kitin.append(kas(s, don))
        kitin.append(boru(f"cene{s}", catmull([(s * .10, -.585, -.165), (s * .125, -.66, -.225), (s * .075, -.715, -.275), (s * .015, -.725, -.285)], 14), [.042 * (1 - (i / 14) ** 1.8) + .006 for i in range(15)], 12, "kitin"))
        if not sovalye:  # şövalyenin antenleri yüksüğün içinde kalır
            kitin.append(boru(f"anten{s}", catmull([(s * .065, -.615, .10), (s * .12, -.74, .27), (s * .17, -.88, .33), (s * .215, -1.02, .25), (s * .24, -1.12, .12)], 22), [.017 + .012 * yum(.45, .8, i / 22) for i in range(23)], 12, "kitin"))
        for ad, p in bacaklar.items():
            P = [(s * x, y, z) for x, y, z in p]; r = [.040, .056, .036, .052 if ad == "arka" else .032, .022, .012]
            bacak = bagla(boru(f"bacak_{ad}_{yan}", catmull(P, 30), [ara(r, i / 30) * (1 + .10 * math.sin(i * 1.2)) for i in range(31)], 14, "kitin"), P[0])
            if ad == "arka":
                bagla(elips(f"kurk_polen_{yan}", (s * .515, .51, -.69), (.085, .075, .12), 28, 18, "polen", renkf=lambda t, a, p: (1, .62, .08, .55)), P[0], bacak)
        for ad, L, W, kok, yon in (("on", 1.16, .50, (s * .15, -.02, .25), (24, 33, -8)), ("arka", .80, .38, (s * .14, .14, .21), (44, 20, -6))):
            bagla(kanat(f"kanat_{ad}_{yan}", L, W, kok, yon, s), kok)
    bagla(birlestir("bas_kitin", kitin), BOYUN, bas); bagla(birlestir("bas_goz", gozler), BOYUN, bas)
    if sovalye: donanim(bas)
    disa(os.path.join(cikis, dosya))


def donanim(bas):
    """Gazoz kapağı kalkan, toplu iğne mızrak ve yüksük miğfer."""
    v = []; uv = []; f = []; S = 252
    kenar = [(0, .0), (.20, -.004), (.36, -.006), (.445, -.002), (.485, .018), (.505, .05), (.52, .10), (.548, .165), (.556, .18), (.545, .182), (.50, .10), (.47, .04), (.42, .022), (.2, .02), (0, .02)]
    for r, z in kenar:
        for j in range(S + 1):
            a = 2 * math.pi * j / S; t = max(0, min(1, (r - .47) / .07)); rr = r * (1 + .040 * t * math.cos(21 * a))
            v.append((rr * math.cos(a), z + .010 * t * math.cos(21 * a), rr * math.sin(a))); uv.append((.5 + r * math.cos(a) / 1.15, .5 + r * math.sin(a) / 1.15))
    for i in range(len(kenar) - 1):
        for j in range(S): k = i * (S + 1) + j; f.append((k, k + 1, k + S + 2, k + S + 1))
    nesne("kalkan", v, f, uv, mat="kapak").matrix_world = godot_yeri((-10, -16, 12), (.40, -.52, .80), (1.02,) * 3)

    n = 40
    birlestir("mizrak", [
        boru("m_govde", [(0, -1.75 + 3.1 * i / n, 0) for i in range(n + 1)], [.004 + .026 * min(1, (i / n) / .16) ** .8 for i in range(n + 1)], 20, "celik"),
        elips("m_top", (0, 1.42, 0), (.125, .125, .125), 36, 24, "camtop"),
        boru("m_ip", [(0, .05 + .42 * i / 60, 0) for i in range(61)], [.040 + .006 * abs(math.sin(i * 1.05)) for i in range(61)], 18, "ip"),
    ]).matrix_world = godot_yeri((6, -13, 0), (-.46, -.38, .25))

    v = []; uv = []; f = []; S = 120; ince = []
    kesit = [(0, .33), (.09, .325), (.17, .30), (.225, .25), (.250, .18), (.268, .08), (.285, -.02), (.30, -.10), (.325, -.115), (.332, -.13), (.32, -.145), (.295, -.135)]
    for a, b in zip(kesit, kesit[1:]): ince += [tuple(a[k] * (1 - q / 8) + b[k] * q / 8 for k in (0, 1)) for q in range(8)]
    ince.append(kesit[-1])
    for i, (r, z) in enumerate(ince):
        for j in range(S + 1): a = 2 * math.pi * j / S; v.append((r * math.cos(a), r * math.sin(a), z)); uv.append((j / S, i / len(ince)))
    for i in range(len(ince) - 1):
        for j in range(S): k = i * (S + 1) + j; f.append((k, k + 1, k + S + 2, k + S + 1))
    yuksuk = nesne("yuksuk", v, f, uv, mat="yuksuk"); yer = godot_yeri((-13, 0, 0), (0, .300, .375), (1.02, .98, 1.0))
    yuksuk.parent = bas; bpy.context.view_layer.update(); yuksuk.matrix_world = yer


ari("ari.glb")
ari("sovalye_ari.glb", sovalye=True)
