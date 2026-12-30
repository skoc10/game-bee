"""Fırtına Vadisi'nin eşyaları: rüzgâr gülü, hava üfleyen boru, kokteyl şemsiyesi, uçurtma, karahindiba tohumu, pıtrak.

Ölçüler oyundaki metredir, önleri -Y'dir (Godot'da +Z)."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mekan import *

KAGIT = ("kagit_kirmizi", "kagit_sari", "kagit_mavi", "kagit_beyaz", "kagit_yesil", "kagit_pembe")


def yuzey(ad, f, N, M, mat, kalin=.05, tekrar=(1, 1)):
    """f(u, w) noktalarından bükük kâğıt."""
    v = []; uv = []; y = []
    for i in range(N + 1):
        for j in range(M + 1): v.append(f(i / N, j / M)); uv.append((i / N * tekrar[0], j / M * tekrar[1]))
    for i in range(N):
        for j in range(M): k = i * (M + 1) + j; y.append((k, k + M + 1, k + M + 2, k + 1))
    o = nesne(ad, v, y, uv, mat=mat, kaynak=False); return kalinlastir(o, kalin) if kalin else o


def firildak():
    """Çubuğa iğnelenmiş kâğıt rüzgâr gülü: esinti gelince hızlanır. Çark Y ekseninde döner."""
    basla(101); Z = 11.0; R = 3.6; parca("cubuk", None)
    boru("c", [(0, 0, -3), (.05, .02, 4), (0, 0, Z + .5)], [.30, .28, .24], 18, "ahsap_acik", yukari=DIK); elips("tepe", (0, 0, Z + .5), (.30, .30, .22), 18, 10, "plastik_kirmizi")
    boru("mil", [(0, .1, Z), (0, -.95, Z)], [.10, .10], 12, "celik")
    parca("cark", None, (0, -.55, Z), (0, -.55, Z)); n = 6
    for q in range(n):
        a0 = 2 * math.pi * q / n
        def f(u, w):
            a = a0 + math.radians(66) * w * (1 - .12 * u); r = R * u * (1 - .30 * w ** 1.6); on = -.42 * R * u ** .8 * math.sin(w * math.pi * .56) ** 1.5 * (1.05 - .25 * u)
            return (r * math.cos(a), -.55 + on, Z + r * math.sin(a))
        yuzey("k", f, 16, 12, KAGIT[q], .05)
    boru("gobek", [(0, y, Z) for y in (-1.30, -1.22, -1.02, -.98)], [.10, .42, .46, .20], 26, "plastik_sari", yukari=(0, 0, 1)); boru("arka", [(0, -.40, Z), (0, -.30, Z)], [.34, .30], 20, "plastik_sari", yukari=(0, 0, 1)); bitir("firildak")


def boru_agzi():
    """Kumdan çıkan boğumlu drenaj borusu; ağzından hava fışkırır."""
    basla(102); R = 2.7; H = 1.7; n = 40
    dis = [(0, 0, -3 + (H + 3) * i / n) for i in range(n + 1)]; yar = [R * (1 + .045 * math.sin(i * 2 * math.pi / 4.4)) for i in range(n + 1)]
    boru("dis", dis, yar, 64, "plastik_sari", yukari=DIK, kapak=False); boru("ic", [p for p in reversed(dis)], [r - .22 for r in reversed(yar)], 64, "lastik", yukari=DIK, kapak=False)
    boru("agiz", [(0, 0, H - .28), (0, 0, H + .02), (0, 0, H + .10), (0, 0, H + .02), (0, 0, H - .24)], [R + .06, R + .30, R + .06, R - .22, R - .24], 72, "plastik_sari", yukari=DIK, kapak=False)
    boru("dip", [(0, 0, -1.6), (0, 0, -1.55)], [R - .2, R - .2], 48, "lastik", yukari=DIK)
    for q in range(3): a = math.pi * q / 3 + .3; boru("izgara", [(-math.cos(a) * (R - .15), -math.sin(a) * (R - .15), H - .55), (math.cos(a) * (R - .15), math.sin(a) * (R - .15), H - .55)], [.10, .10], 10, "celik", yukari=DIK)
    boru("cember", [((R * .55) * math.cos(a), (R * .55) * math.sin(a), H - .55) for a in [2 * math.pi * k / 40 for k in range(41)]], [.09] * 41, 8, "celik", yukari=DIK); bitir("boru_agzi")


def semsiye():
    """Bardaktan düşmüş kâğıt kokteyl şemsiyesi."""
    basla(103); R = 6.2; H = 11.0; n = 8
    boru("cop", [(0, 0, -3.5), (0, 0, -2.6), (0, 0, H - .4), (0, 0, H + 1.0)], [.03, .20, .20, .13], 16, "kibrit", yukari=DIK); elips("boncuk", (0, 0, H + .55), (.42, .42, .34), 22, 14, "plastik_kirmizi")
    def dam(r): return H - .18 * r - .040 * r * r
    for q in range(n):
        a0 = 2 * math.pi * q / n
        for k, (r0, r1, mat) in enumerate(((.25, 2.0, "kagit_sari"), (2.0, 4.5, "kagit_pembe" if q % 2 else "kagit_beyaz"), (4.5, R, "kagit_kirmizi"))):
            def f(u, w):
                r = r0 + (r1 - r0) * u; a = a0 + 2 * math.pi / n * w; cok = .26 * math.sin(math.pi * w) * (r / R) ** 1.5; r2 = r - (.45 * math.sin(math.pi * w) if k == 2 else 0) * u
                return (r2 * math.cos(a), r2 * math.sin(a), dam(r2) - cok)
            yuzey("kagit", f, 8, 10, mat, .04)
        c, s = math.cos(a0), math.sin(a0); boru("tel", [(r * c, r * s, dam(r) - .10) for r in (.3, 1.6, 3.2, 4.8, R + .12)], [.055] * 5, 8, "kibrit"); boru("destek", [(.2 * c, .2 * s, H - 4.2), (3.3 * c, 3.3 * s, dam(3.3) - .16)], [.05, .05], 8, "kibrit")
    boru("bilezik", [(0, 0, H - 4.5), (0, 0, H - 3.9)], [.36, .36], 20, "kibrit", yukari=DIK); bitir("semsiye")


def ucurtma():
    """Göğe takılıp kalmış uçurtma. Merkezi (0, 0, 0), kuyruğu aşağı sarkar."""
    basla(104); K = [(0, 5.2), (3.6, 1.0), (0, -5.0), (-3.6, 1.0)]; orta = (0, 1.0); parca("govde", None)
    for q in range(4):
        a, b = K[q], K[(q + 1) % 4]
        def f(u, w): x = orta[0] + ((a[0] + (b[0] - a[0]) * w) - orta[0]) * u; z = orta[1] + ((a[1] + (b[1] - a[1]) * w) - orta[1]) * u; return (x, .55 * u * (1 - u * .45) * math.sin(math.pi * w) + .10 * abs(x), z)
        yuzey("k", f, 12, 12, KAGIT[(1, 0, 1, 0)[q]], .05)
    boru("dik", [(0, -.06, -5.1), (0, -.10, 0), (0, -.06, 5.3)], [.10] * 3, 10, "kibrit"); boru("yatay", [(-3.7, .32, 1.0), (0, -.10, 1.0), (3.7, .32, 1.0)], [.09] * 3, 10, "kibrit", yukari=DIK)
    for a, b in zip(K, K[1:] + K[:1]): boru("kenar", [(a[0], .10 * abs(a[0]), a[1]), (b[0], .10 * abs(b[0]), b[1])], [.05, .05], 8, "ip")
    parca("kuyruk", None, (0, 0, -5.0), (0, 0, -5.0)); yol = catmull([(0, 0, -5.0), (.8, .5, -7.6), (-.9, 1.4, -10.4), (.9, 2.6, -13.2), (-.4, 4.0, -16.0), (.7, 5.2, -18.4)], 80); boru("ip", yol, [.045] * 81, 6, "ip")
    for q in range(7):
        p = yol[8 + q * 11]
        for s in (1, -1):
            def f(u, w): e = .10 + .62 * u; return (p.x + s * 1.05 * u, p.y + .18 * math.sin(u * 3 + q), p.z + (w - .5) * 2 * e - .25 * u * s * .5)
            yuzey("fiyonk", f, 6, 6, KAGIT[q % 6], .04)
        elips("dugum", p, (.13, .13, .13), 12, 8, "ip")
    bitir("ucurtma")


def tohum():
    """Karahindiba tohumu: arıların paraşütü. Sapının altı (0, 0, 0), tüyleri yukarıda."""
    basla(105); H = 2.0; boru("sap", [(0, 0, 0), (.03, 0, H * .5), (0, 0, H)], [.030, .022, .020], 8, "sap_kuru", yukari=DIK)
    boru("cekirdek", [(0, 0, z) for z in (-.62, -.50, -.28, -.08, .02)], [.02, .09, .12, .08, .03], 14, "ceviz", yukari=DIK, sekil=lambda t, a: 1 + .12 * math.sin(a * 6)); elips("dugum", (0, 0, H), (.07, .07, .05), 12, 8, "sap_kuru")
    for q in range(54):
        a = q * 2.39996; k = math.radians(28 + 58 * ((q + .5) / 54) ** .7); L = 1.35 * random.uniform(.92, 1.06); d = Vector((math.cos(a) * math.sin(k), math.sin(a) * math.sin(k), math.cos(k))); c = Vector((0, 0, H))
        m = [c + d * L * t + Vector((0, 0, .18 * t * t * L)) for t in (0, .35, .7, 1)]; boru("tel", m, [.012, .010, .008, .004], 4, "tuy_beyaz")
        for j in range(5):
            t = .52 + .115 * j; p = c + d * L * t + Vector((0, 0, .18 * t * t * L)); yon = Vector((random.uniform(-1, 1), random.uniform(-1, 1), random.uniform(-.2, 1))).normalized(); boru("tuycuk", [p, p + yon * .15], [.006, .002], 3, "tuy_beyaz")
    bitir("tohum")


def pitrak():
    """Kancalı pıtrak: paraşütçülerin attığı dikenli top. Yarıçapı 0,4."""
    basla(106); elips("oz", (0, 0, 0), (.25, .25, .25), 26, 18, "yaprak_solgun")
    for q in range(84):
        z = 1 - 2 * (q + .5) / 84; a = q * 2.39996; r = math.sqrt(1 - z * z); d = Vector((r * math.cos(a), r * math.sin(a), z)); y = d.orthogonal().normalized(); boru("kanca", [d * .20, d * .36, d * .43 + y * .012, d * .425 + y * .05], [.020, .011, .008, .003], 5, "kabuk_yesil" if q % 3 else "ceviz")
    bitir("pitrak")


def kum_topu():
    """Kum Arısı'nın fırlattığı sıkışmış kum topağı, içinden cam parçaları çıkar. Yarıçapı 0,45."""
    basla(107); o = tas("topak", (0, 0, 0), .42, "kum_beden", .30, 3)
    for q in range(9):
        z = 1 - 2 * (q + .5) / 9; a = q * 2.39996; r = math.sqrt(1 - z * z); d = Vector((r * math.cos(a), r * math.sin(a), z)); donustur(yumusat_aci(boru("cam", [(0, 0, 0), (0, 0, .14), (0, 0, random.uniform(.24, .36))], [.05, .055, .003], 5, "cam", yukari=DIK), 8), dogrult(d * .30, d))
    bitir("kum_topu")


def cam_kirik():
    """Yıldırım yemiş kumdan cam kırığı; Kum Arısı dağılınca saçılır."""
    basla(108); yumusat_aci(boru("cam", [(0, 0, -.30), (.02, 0, -.10), (0, .02, .16), (.02, 0, .46)], [.02, .12, .10, .004], 5, "cam", yukari=DIK), 8); yumusat_aci(boru("cam", [(.05, 0, -.18), (.16, .02, .05), (.24, .03, .26)], [.06, .06, .003], 5, "cam"), 8); bitir("cam_kirik")


if __name__ == "__main__":
    for is_ in (firildak, boru_agzi, semsiye, ucurtma, tohum, pitrak, kum_topu, cam_kirik):
        if not os.environ.get("ESYA") or is_.__name__ in os.environ["ESYA"].split(","): is_()
