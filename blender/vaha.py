"""Kuru Vaha'nın çiçekleri: başları ve taç yaprakları ayrı parçalardır, oyunda kapanıp açılırlar."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mekan import *

DIK = (0, 1, 0)


def karis(a, b, t): return tuple(x + (y - x) * t for x, y in zip(a, b))


def yaprak(ad, M, boy, en, renk, kiv=.35, canak=.30, sivri=.75, mat="tac", nu=14, nv=8, kalin=.05, dalga=0.0):
    """Kökü başlangıçta, +Y'ye uzanan yaprak. renk: kökten uca (r, g, b) ikilisi ya da tek ad."""
    v, f, c = [], [], []
    for i in range(nu + 1):
        u = i / nu; w = en * (math.sin(math.pi * min(1, .12 + .88 * u) ** sivri)) ** .8 if u < 1 else .02 * en
        for j in range(nv + 1):
            s = j / nv * 2 - 1; z = kiv * boy * u * u - canak * w * (1 - s * s) * (1 - .35 * u) + dalga * math.sin(u * 9 + s * 2) * u
            v.append(M @ Vector((s * w, boy * u, z))); t = min(1, u * 1.15) ** 1.2 * (1 - .18 * abs(s)); c.append((*karis(renk[0], renk[1], t), 1) if renk else (1, 1, 1, 1))
    for i in range(nu):
        for j in range(nv): k = i * (nv + 1) + j; f.append((k, k + 1, k + nv + 2, k + nv + 1))
    return uygula(kalinlastir(nesne(ad, v, f, None, c, mat, False), kalin))


def sap(boy, r, yapraklar, tohum=0):
    """Hafif kıvrık sap ve yaprakları; tepesi (0, 0, boy)."""
    yol = catmull([(0, 0, -1.2), (0, 0, 0), (.20 * math.sin(tohum), .16, boy * .36), (-.18, .10 * math.cos(tohum), boy * .72), (0, 0, boy)], 26)
    boru("sap", yol, [r * (1.25 - .45 * i / 26) for i in range(27)], 14, "sap", yukari=DIK)
    for z, a, l, w in yapraklar:
        k = int((z / boy) * 21) + 5; yaprak("yaprak", Matrix.Translation(yol[min(26, k)]) @ Matrix.Rotation(math.radians(a), 4, "Z") @ Matrix.Rotation(math.radians(38), 4, "X"), l, w, None, -.42, .35, .62, "yaprak", dalga=.03)


def cicek(ad, boy, sap_r, yapraklar, katlar, orta, tohum):
    """katlar: [adet, uzunluk, yarı en, kök yarıçapı, yatıklık (derece), renk, kıvrım, çanak, yükseklik]."""
    basla(tohum); parca("sap", None); sap(boy, sap_r, yapraklar, tohum); parca("bas", None, (0, 0, boy), (0, 0, boy)); T = Vector((0, 0, boy)); orta(T); no = 0
    boru("canak", [T + Vector((0, 0, z)) for z in (-.55, -.35, -.10, .06)], [sap_r * .8, sap_r * 1.9, sap_r * 3.0, sap_r * 2.6], 18, "sap", yukari=DIK)
    for k, (adet, l, w, r, yat, renk, kiv, canak, yuk) in enumerate(katlar):
        for i in range(adet):
            a = 2 * math.pi * (i + .5 * k) / adet + random.uniform(-.03, .03); kok = T + Vector((-math.sin(a) * r, math.cos(a) * r, yuk)); parca(f"petal_{no}", "bas", kok - T, kok); no += 1
            yaprak("petal", Matrix.Translation(kok) @ Matrix.Rotation(a, 4, "Z") @ Matrix.Rotation(math.radians(yat + random.uniform(-4, 4)), 4, "X"), l * random.uniform(.94, 1.05), w, renk, kiv, canak)
    bitir(ad)


def gobek(r, mat, tepe, cikinti=90, yas=.7):
    """Ayçekirdeği düzeninde kabarcıklı göbek."""
    def is_(T):
        elips("orta", T + Vector((0, 0, .04)), (r, r, r * yas), 26, 16, mat, eksen="Z")
        for q in range(cikinti): u = math.sqrt((q + .5) / cikinti); a = q * 2.39996; s = Vector((math.cos(a) * u * r * .93, math.sin(a) * u * r * .93, math.sqrt(max(0, 1 - (u * .93) ** 2)) * r * yas + .04)); elips("tane", T + s, (r * .075,) * 3, 7, 5, tepe if q > cikinti * .35 else mat)
    return is_


def tepecik(T):
    """Uçları topuzlu ince teller."""
    elips("orta", T + Vector((0, 0, .05)), (.42, .42, .34), 20, 14, "petal_sari", eksen="Z")
    for q in range(26): a = q * 2.39996; u = .25 + .75 * math.sqrt((q + .5) / 26); d = Vector((math.cos(a) * u * .75, math.sin(a) * u * .75, 1.0)); p = T + d * .28; s = T + d * random.uniform(.95, 1.2); boru("tel", [p, p.lerp(s, .5) + Vector((0, 0, .05)), s], [.028, .024, .022], 6, "petal_sari", yukari=(0, 1, .2)); elips("topuz", s, (.075, .075, .10), 8, 6, "petal_turuncu", eksen="Z")


def lotus(): cicek("vaha_pembe", 5.2, .17, [(1.0, 40, 2.6, .55), (2.0, 200, 2.3, .50), (3.0, 300, 1.8, .40)], [(9, 2.5, .72, .48, 14, ((1.0, .50, .58), (.80, .03, .22)), .16, .55, .00), (8, 2.1, .62, .36, 38, ((1.0, .66, .60), (.88, .08, .28)), .10, .55, .06), (6, 1.5, .46, .26, 60, ((1.0, .80, .52), (.94, .24, .34)), .05, .55, .12)], tepecik, 11)
def papatya(): cicek("vaha_beyaz", 6.8, .16, [(1.0, 0, 2.8, .42), (2.2, 130, 2.5, .40), (3.4, 250, 2.2, .34)], [(17, 2.6, .34, .78, 4, ((.98, .86, .55), (.96, .94, .90)), -.05, .30, -.05), (15, 2.3, .31, .70, 16, ((1.0, .90, .60), (1.0, .98, .95)), -.02, .30, .04)], gobek(.95, "petal_sari", "petal_turuncu", 120), 12)
def canan(): cicek("vaha_mavi", 4.4, .15, [(.8, 80, 2.2, .46), (1.8, 260, 2.0, .42)], [(7, 2.2, .86, .30, 46, ((.70, .55, 1.0), (.05, .08, .62)), .20, .75, .00), (7, 1.7, .60, .22, 64, ((.92, .78, 1.0), (.20, .14, .78)), .12, .75, .08)], tepecik, 13)


def nilufer():
    """Suda yüzen yapraklar ve ortadaki küçük çiçek; su düzeyi z=0."""
    basla(14); parca("yapraklar", None)
    for x, y, r, a in ((0, 0, 1.55, .4), (2.1, .9, 1.05, 2.2), (-1.0, 1.9, .85, 4.0)):
        v, f = [(x, y, .02)], []; n = 40
        for h, k in ((.55, .015), (.96, .02), (1.0, .16)):
            for i in range(n + 1): q = a + .16 + (2 * math.pi - .32) * i / n; v.append((x + math.cos(q) * r * h, y + math.sin(q) * r * h, k + (.03 * math.sin(q * 5) if h == 1 else 0)))
        for i in range(n): f.append((0, 1 + i, 2 + i))
        for s in range(2):
            for i in range(n): p = 1 + s * (n + 1) + i; f.append((p, p + n + 1, p + n + 2, p + 1))
        uygula(kalinlastir(nesne("yaprak", v, f, None, None, "yaprak"), .05))
    T = Vector((.25, .2, .12)); parca("bas", None, T, T); elips("orta", T, (.16, .16, .14), 14, 10, "petal_sari", eksen="Z"); no = 0
    for k, (adet, l, w, r, yat) in enumerate(((9, .95, .27, .16, 16), (8, .78, .23, .12, 40), (6, .55, .17, .08, 62))):
        for i in range(adet): a = 2 * math.pi * (i + .5 * k) / adet; kok = T + Vector((-math.sin(a) * r, math.cos(a) * r, .02 * k)); parca(f"petal_{no}", "bas", kok - T, kok); no += 1; yaprak("petal", Matrix.Translation(kok) @ Matrix.Rotation(a, 4, "Z") @ Matrix.Rotation(math.radians(yat), 4, "X"), l, w, ((1.0, .93, .80), (.98, .66, .74)), .10, .5, nu=8, nv=5, kalin=.025)
    bitir("nilufer")


if __name__ == "__main__":
    for is_ in (lotus, papatya, canan, nilufer):
        if is_.__name__ in os.environ.get("ESYA", "lotus,papatya,canan,nilufer").split(","): is_()
