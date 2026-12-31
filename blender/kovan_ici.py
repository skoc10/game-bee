"""Dev Kovan'ın içi: duvarları örten petek gözleri, altıgen döşeme basamakları, bal sarkıtları ve uyuyan larva.

Gözlerin ağzı -Y'ye (Godot'da +Z), sivri köşeleri yukarı bakar. Köşe rengi R derinliktir: ağız 1, dip 0."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mekan import *

DIK = (0, 1, 0); R = 1.5


def halka(r, yuvarlak=.10, kose=3):
    """Köşeleri yuvarlatılmış, sivri ucu yukarı bakan altıgen: (x, z) noktaları."""
    l = []
    for i in range(6):
        a = math.pi / 2 + i * math.pi / 3
        for k in range(kose): b = a + (k / (kose - 1) - .5) * math.pi / 3 * (1 if kose > 1 else 0); m = Vector((math.cos(a), math.sin(a))) * (r - yuvarlak * r * 2 / math.sqrt(3)); l.append((m.x + math.cos(b) * yuvarlak * r, m.y + math.sin(b) * yuvarlak * r))
    return l


def kabuk(ad, profil, mat, tohum=0, oynak=.0, tepe=None):
    """profil: (yarıçap payı, derinlik, renk). tepe: ortadaki noktanın (derinlik, renk)'i."""
    v, f, c = [], [], []; n = 18
    for r, d, k in profil:
        for x, z in halka(r * R): q = Vector((x, d, z)); v.append(q + Vector((0, oynak * noise.noise(q * 2.3 + Vector((tohum, 0, 0))), 0))); c.append((k, k, k, 1))
    for i in range(len(profil) - 1):
        for j in range(n): a, b = i * n + j, i * n + (j + 1) % n; f.append((a, b, b + n, a + n))
    if tepe: v.append(Vector((0, tepe[0], 0))); c.append((tepe[1],) * 3 + (1,)); s = (len(profil) - 1) * n; f += [(s + j, s + (j + 1) % n, len(v) - 1) for j in range(n)]
    return nesne(ad, v, f, None, c, mat, False)


AGIZ = [(1.0, .12, .7), (1.0, -.01, .95), (.975, -.07, 1), (.925, -.07, 1), (.895, -.01, .95)]


def goz_bos(): basla(201); kabuk("goz", AGIZ + [(.88, .28, .70), (.87, .85, .38), (.85, 1.35, .16), (.52, 1.62, .05)], "petek_ic", tepe=(1.72, 0)); bitir("goz_bos")


def goz_bal():
    basla(202); kabuk("goz", AGIZ + [(.88, .26, .6)], "petek_ic"); kabuk("bal", [(.89, .16, 1), (.80, .06, 1), (.55, -.02, 1), (.25, -.05, 1)], "bal_ic", 3, .05, (-.06, 1)); bitir("goz_bal")


def goz_kapak():
    basla(203); kabuk("goz", AGIZ, "petek_ic"); kabuk("kapak", [(.90, .05, .30), (.86, -.02, .52), (.72, -.12, .60), (.46, -.17, .56), (.2, -.18, .62)], "petek_ic", 5, .12, (-.18, .6)); bitir("goz_kapak")


def goz_damla():
    """Ağzından bal süzülen göz."""
    basla(204); kabuk("goz", AGIZ + [(.88, .26, .6)], "petek_ic"); kabuk("bal", [(.89, .16, 1), (.80, .05, 1), (.55, -.05, 1), (.25, -.10, 1)], "bal_ic", 3, .05, (-.12, 1))
    for x, boy, r in ((-.35, 2.6, .17), (.22, 4.2, .22), (.62, 1.7, .13)): n = 18; boru("d", [(x + .05 * math.sin(i * .7), -.10 - .16 * yum(0, .2, i / n), -.55 - boy * i / n) for i in range(n + 1)], [r * ara([1.6, 1.0, .75, .7, .8, 1.35, .15], i / n) for i in range(n + 1)], 10, "bal_ic", yukari=DIK)
    bitir("goz_damla")


def doseme(ad, tohum, kok=2.6):
    """Üstünde yürünen altıgen petek; üst yüzü z=0'da. kok doluysa altı balmumundan bir kök gibi incelip +Y'deki duvara uzanır."""
    basla(tohum); RR = 2.6; n = 60 if kok else 36
    def sinir(r, a): k = (a - math.pi / 6) % (math.pi / 3) - math.pi / 6; return r * math.cos(math.pi / 6) / math.cos(k)      # köşesi +Y'de olan altıgen
    v, f, c = [], [], []; prof = [(.975, -.015, 1), (.995, -.05, 1), (1.0, -.12, 1), (.985, -.22, .85), (1.0, -.34, .8), (.985, -.48, .7), (.95, -.62, .6)]
    if kok: m = 14; prof += [(ara([.95, .80, .62, .47, .36, .27, .16], i / m), -.62 - (kok - .62) * (i / m) ** .85, ara([.6, .5, .42, .36, .3, .26, .2], i / m)) for i in range(1, m + 1)]
    else: prof += [(.80, -.80, .4)]
    for r, z, k in prof:
        for j in range(n):
            a = 2 * math.pi * j / n; yu = yum(-.6, -1.5, z); b = sinir(r * RR, a) * (1 - yu) + r * RR * .95 * yu      # aşağı indikçe altıgen yuvarlaklaşır
            q = Vector((math.cos(a) * b, math.sin(a) * b + max(0, -z - .6) * .62, z)); e = yum(-.4, -1.0, z)
            q += Vector((math.cos(a), math.sin(a), .3)) * (.34 * noise.noise(q * .75 + Vector((tohum, 0, 0))) + .10 * noise.noise(q * 2.2)) * e
            v.append(q); c.append((k, k, k, 1))
    for i in range(len(prof) - 1):
        for j in range(n): a, b = i * n + j, i * n + (j + 1) % n; f.append((a, a + n, b + n, b))
    s = (len(prof) - 1) * n; v.append(sum((v[s + j] for j in range(n)), Vector()) / n + Vector((0, 0, -.12))); c.append((.2, .2, .2, 1)); f += [(s + j, len(v) - 1, s + (j + 1) % n) for j in range(n)]
    v.append(Vector((0, 0, -.06))); c.append((.8, .8, .8, 1)); o = len(v) - 1; f += [(j, (j + 1) % n, o) for j in range(n)]
    # kabartma: küçük gözlerin sırtları
    K = .60; w = math.sqrt(3) * K
    for q in range(-3, 4):
        for p in range(-3, 4):
            m = Vector((w * (p + q / 2), 1.5 * K * q, 0))
            if max(abs(m.x), abs(m.x) * .5 + abs(m.y) * .866) > (RR - K) * .866: continue
            b0 = len(v); cukur = random.uniform(.07, .16); H = [(K * .99, -.06, .7), (K * .955, -.005, 1), (K * .93, .012, 1), (K * .82, .012, 1), (K * .78, -.02, .85), (K * .74, -cukur, .42)]
            for r, z, k in H:
                for j in range(6): a = math.pi / 6 + j * math.pi / 3; v.append(m + Vector((r * math.cos(a), r * math.sin(a), z))); c.append((k, k, k, 1))
            for i in range(len(H) - 1):
                for j in range(6): a, b = b0 + i * 6 + j, b0 + i * 6 + (j + 1) % 6; f.append((a, b, b + 6, a + 6))
            f.append(tuple(b0 + 6 * (len(H) - 1) + j for j in range(6)))
            if random.random() < .30: bal = [m + Vector((K * .77 * math.cos(math.pi / 6 + j * math.pi / 3), K * .77 * math.sin(math.pi / 6 + j * math.pi / 3), -.025)) for j in range(6)]; nesne("bal", bal, [tuple(range(6))], None, None, "bal_ic", False)
    nesne("doseme", v, f, None, c, "petek_ic", False)
    if kok:
        for q in range(6): a = random.uniform(-3.4, .3); r = sinir(RR * .975, a); boy = random.uniform(.6, 2.4); boru("damla", [(math.cos(a) * r, math.sin(a) * r, -.10 - boy * i / 12) for i in range(13)], [ara([.05, .16, .12, .09, .10, .16, .03], i / 12) for i in range(13)], 8, "bal_ic", yukari=DIK)
    bitir(ad)


def larva():
    """Kıvrılıp uyuyan bebek arı: gövdesi hilal gibi, yüzü -Y'ye (Godot'da +Z) bakar. Tabanı z=0'da."""
    basla(206); n = 46; M = Vector((-.06, 0, .80))
    P = [M + Vector((.50 * math.cos(a), .05 * math.sin(a * 2), .50 * math.sin(a))) for a in [math.radians(62 + 262 * i / n) for i in range(n + 1)]]
    boru("govde", P, [ara([.27, .31, .33, .325, .29, .21, .05], i / n) * (1 + .06 * abs(math.sin(math.pi * i / n * 8))) for i in range(n + 1)], 26, "larva", yukari=(0, 1, 0))
    b = M + Vector((.30, -.10, .44)); elips("bas", b, (.37, .34, .34), 28, 20, "larva"); e = Matrix.Translation(b) @ Matrix.Rotation(math.radians(-16), 4, "Y")
    for s in (1, -1):
        donustur(boru("goz", [(s * (.145 + .080 * u), -.318 + .03 * u * u, .035 - .045 * (1 - u * u)) for u in [q / 5 - 1 for q in range(11)]], [.017] * 11, 6, "goz_bebek"), e); donustur(elips("yanak", (s * .235, -.262, -.075), (.060, .026, .042), 12, 8, "yanak"), e)
        donustur(boru("anten", catmull([(s * .10, -.06, .30), (s * .15, -.12, .44), (s * .22, -.24, .47)], 8), [.024] * 7 + [.05, .035], 8, "kitin"), e)
    donustur(boru("gulus", [(.060 * u, -.345 + .01 * u * u, -.075 + .022 * u * u) for u in [q / 5 - 1 for q in range(11)]], [.013] * 11, 6, "goz_bebek"), e); bitir("larva")


def sarkit():
    """Tavandan sarkan bal: kalın kökler, uzun damlalar."""
    basla(207)
    for x, y, boy, r in ((0, 0, 9.0, .75), (1.3, .5, 6.2, .50), (-1.1, .7, 7.3, .58), (.4, -1.2, 4.6, .42), (-.7, -.9, 3.2, .34)): n = 34; boru("d", [(x + .12 * math.sin(i * .5 + x), y + .10 * math.cos(i * .43), .3 - boy * i / n) for i in range(n + 1)], [r * ara([1.9, 1.0, .62, .45, .40, .42, .74, .10], i / n) * (1 + .06 * math.sin(i * 1.3)) for i in range(n + 1)], 16, "bal_ic", yukari=DIK)
    bitir("bal_sarkit")


def vitray():
    """Taht odasının arkasındaki dev pencere: balmumu kurşunlu, her gözü ayrı renkte bal camı. Önü -Y, ortası 0."""
    basla(208); K = 1.5; w = math.sqrt(3) * K; renkler = ("bal_cam_1", "bal_cam_2", "bal_cam_3")
    for q in range(-4, 5):
        for p in range(-4, 5):
            h = max(abs(q), abs(p), abs(p + q))
            if h > 4 or (h == 4 and (q == 0 or p == 0 or p + q == 0)): continue
            m = Vector((w * (p + q / 2), 0, 1.5 * K * q)); d = [(K * 1.02, .30, .5), (K * 1.02, -.12, .8), (K * .99, -.24, 1), (K * .90, -.24, 1), (K * .86, -.12, .8), (K * .86, .30, .5)]; v = []; f = []; c = []
            for r, y, k in d:
                for j in range(6): a = math.pi / 2 + j * math.pi / 3; v.append(m + Vector((r * math.cos(a), y, r * math.sin(a)))); c.append((k, k, k, 1))
            for i in range(len(d) - 1):
                for j in range(6): a, b = i * 6 + j, i * 6 + (j + 1) % 6; f.append((a, b, b + 6, a + 6))
            nesne("k", v, f, None, c, "petek_ic", False)
            if h: cam = [m + Vector((K * .88 * math.cos(math.pi / 2 + j * math.pi / 3), .04, K * .88 * math.sin(math.pi / 2 + j * math.pi / 3))) for j in range(6)] + [m + Vector((0, -.07, 0))]; nesne("c", cam, [(j, (j + 1) % 6, 6) for j in range(6)], None, None, renkler[(h + (1 if (q * p) % 2 else 0)) % 3], False)
    # ortadaki göz: altın taç
    donustur(egri("tac", [(-.95, -.55), (.95, -.55), (1.05, .45), (.55, .02), (0, .72), (-.55, .02), (-1.05, .45)], kalin=.16, pah=.04, mat="altin_parlak"), Matrix.Translation((0, -.10, 0)) @ Matrix.Rotation(math.pi / 2, 4, "X")); donustur(elips("t", (0, -.24, -.30), (.15, .06, .15), 14, 10, "camtop"), Matrix()); bitir("vitray")


def sancak():
    """Kraliçe'nin sancağı: altın çıtaya asılı mor kumaş, ucunda püskül, ortasında taç. Asıldığı yer 0, önü -Y."""
    basla(209); nx, nz = 22, 44; v, uv, f = [], [], []
    for i in range(nz + 1):
        for j in range(nx + 1):
            x = j / nx * 2 - 1; t = i / nz; boy = 6.2 + .9 * (1 - abs(x)); v.append((x * 1.35 * (1 - .05 * t), .16 * math.sin(x * 7.0 + t * 1.2) * (.25 + .75 * t) + .10 * math.sin(t * 5 + 1), -.12 - boy * t)); uv.append((j / nx, t))
    for i in range(nz):
        for j in range(nx): a = i * (nx + 1) + j; f.append((a, a + nx + 1, a + nx + 2, a + 1))
    kalinlastir(nesne("kumas", v, f, uv, None, "kumas_mor", False), .035); boru("cita", [(-1.62, 0, 0), (1.62, 0, 0)], [.075, .075], 12, "altin_parlak", yukari=DIK)
    for s_ in (1, -1): elips("top", (s_ * 1.68, 0, 0), (.15, .15, .15), 14, 10, "altin_parlak"); boru("ip", [(s_ * 1.2, 0, 0), (0, 0, .95)], [.022, .022], 6, "altin_parlak", yukari=DIK)
    alt = [Vector(v[nz * (nx + 1) + j]) for j in range(nx + 1)]; boru("serit", alt, [.05] * len(alt), 8, "altin_parlak", yukari=DIK)
    for s_ in (0, nx): boru("kenar", [Vector(v[i * (nx + 1) + s_]) for i in range(0, nz + 1, 2)], [.038] * (nz // 2 + 1), 7, "altin_parlak", yukari=DIK)
    p = alt[nx // 2]; boru("puskul", [p, p + Vector((0, 0, -.16)), p + Vector((0, 0, -.62))], [.05, .09, .17], 12, "altin_parlak", yukari=DIK)
    donustur(egri("tac", [(-.70, -.38), (.70, -.38), (.82, .42), (.42, .06), (0, .62), (-.42, .06), (-.82, .42)], kalin=.05, pah=.02, mat="altin_parlak"), Matrix.Translation((0, -.20, -2.7)) @ Matrix.Rotation(math.pi / 2, 4, "X"))
    for x, z in ((-.82, .50), (0, .72), (.82, .50)): elips("t", (x, -.22, -2.7 + z), (.09, .07, .09), 12, 8, "camtop")
    bitir("sancak")


def fener():
    """Bal feneri: altıgen balmumu kafesin içinde ışıldayan bir bal damlası. Asıldığı yer 0."""
    basla(210); boru("ip", [(0, 0, 0), (.03, 0, -.6), (0, 0, -1.2)], [.05, .04, .06], 8, "balmumu", yukari=DIK)
    for z, r, h in ((-1.32, .52, .20), (-2.62, .46, .16)): donustur(egri("k", altigen(r), kalin=h, pah=.05, mat="balmumu"), Matrix.Translation((0, 0, z)))
    donustur(boru("cati", [(0, 0, -1.24), (0, 0, -.98)], [.40, .10], 6, "balmumu", yukari=DIK), Matrix())
    for i in range(6): a = math.pi / 6 + i * math.pi / 3; boru("d", [(math.cos(a) * .44, math.sin(a) * .44, -1.36), (math.cos(a) * .47, math.sin(a) * .47, -2.0), (math.cos(a) * .40, math.sin(a) * .40, -2.60)], [.050, .040, .050], 6, "balmumu", yukari=DIK)
    n = 18; boru("bal", [(0, 0, -1.44 - 1.06 * i / n) for i in range(n + 1)], [.34 * ara([.25, .55, .86, 1.0, .96, .72, .12], i / n) for i in range(n + 1)], 18, "bal_cam_1", yukari=DIK); boru("uc", [(0, 0, -2.66), (0, 0, -2.86), (0, 0, -3.10)], [.06, .085, .01], 8, "bal_ic", yukari=DIK); bitir("bal_fener")


if __name__ == "__main__":
    for ad, is_ in (("goz", lambda: (goz_bos(), goz_bal(), goz_kapak(), goz_damla())), ("doseme", lambda: (doseme("basamak_1", 211), doseme("basamak_2", 212, 3.4), doseme("doseme", 213, 0))), ("larva", larva), ("sarkit", sarkit), ("vitray", vitray), ("sancak", sancak), ("fener", fener)):
        if not os.environ.get("ESYA") or ad in os.environ["ESYA"].split(","): is_()
