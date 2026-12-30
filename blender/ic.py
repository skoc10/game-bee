"""İç mekânların duvarları: veri/ic_mekanlar.json'daki yollar, odalar ve çukurlar kadar boşluk oyar, kabuğunu model yapar.

Ölçüler ve eksenler Godot'nunkidir (y yukarı, ilerisi -z). Yol noktası [x, y, z, yarı genişlik, yükseklik],
oda [x, y, z, yarı x, yarı z, yükseklik], çukur [x, y, z, yarı x, yarı z, derinlik] biçimindedir; y hep tabandır.
Çalıştırmak için:  IC=magara blender/uret.sh ic
"""
import sys, os, json; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, openvdb
from ortak import *

cikis = sys.argv[sys.argv.index("--") + 1]
BILGI = json.load(open(os.path.join(cikis, "..", "veri", "ic_mekanlar.json")))


def yumusak_en_az(a, b, k):
    h = np.clip(.5 + .5 * (b - a) / k, 0, 1); return b * (1 - h) + a * h - k * h * (1 - h)


def yumusak_en_cok(a, b, k): return -yumusak_en_az(-a, -b, k)


def dagit(koseler, sikligi, tohum):
    """Düzgün ızgarada yumuşak gürültü (-1..1). koseler: üç eksenin koordinatları."""
    r = np.random.default_rng(tohum); W = []; boy = []
    for k in koseler:
        u = (k - k[0]) * sikligi + 1; i = np.floor(u).astype(int); f = u - i; n = i.max() + 4; w = np.zeros((len(k), n), np.float32); s = np.arange(len(k))
        w[s, i - 1] = (1 - f) ** 3 / 6; w[s, i] = (3 * f ** 3 - 6 * f ** 2 + 4) / 6; w[s, i + 1] = (-3 * f ** 3 + 3 * f ** 2 + 3 * f + 1) / 6; w[s, i + 2] = f ** 3 / 6; W.append(w); boy.append(n)
    a = r.uniform(-1, 1, boy).astype(np.float32); a = np.einsum("ai,ijk->ajk", W[0], a); a = np.einsum("bj,ajk->abk", W[1], a); a = np.einsum("ck,abk->abc", W[2], a)
    return a * 1.9


def kirik(p, boy, tohum):
    """Kırık taş yüzü: her Voronoi hücresi rastgele eğik bir düzlemdir. p: (n, 3)."""
    c = np.floor(p / boy).astype(np.int64); en = np.full(len(p), 1e9, np.float32); deger = np.zeros(len(p), np.float32)
    def rast(ix, k): h = (ix[:, 0] * 73856093 ^ ix[:, 1] * 19349663 ^ ix[:, 2] * 83492791 ^ (k * 2654435761 + tohum * 7919)) & 0xffffffff; h = (h ^ (h >> 13)) * 1274126177 & 0xffffffff; return ((h ^ (h >> 16)) & 0xffff) / 65535.0
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1):
            for dz in (-1, 0, 1):
                ix = c + (dx, dy, dz); m = (ix + np.stack([rast(ix, k) for k in range(3)], 1)) * boy; f = p - m; u = (f ** 2).sum(1); yeni = u < en
                if yeni.any(): e = np.stack([rast(ix[yeni], k) for k in (3, 4, 5)], 1) * 2 - 1; deger[yeni] = (f[yeni] * e).sum(1) / boy + (rast(ix[yeni], 6) - .5) * .8; en[yeni] = u[yeni]
    return deger


def yolu_ornekle(noktalar):
    """Godot'daki Rota.ornekle ile aynı eğri: noktalardan geçen Catmull-Rom, her arada 16 adım."""
    P = np.array(noktalar, float); P = np.vstack([P[0] * 2 - P[1], P, P[-1] * 2 - P[-2]]); c = []
    for i in range(1, len(P) - 2):
        a, b, e, d = P[i - 1:i + 3]
        for u in np.arange(16) / 16: c.append(.5 * ((2 * b) + (e - a) * u + (2 * a - 5 * b + 4 * e - d) * u * u + (3 * b - a - 3 * e + d) * u ** 3))
    c.append(P[-2]); return np.array(c)


def oy(b):
    """Boşluğun işaretli uzaklık alanı (içi eksi) ve ızgaranın eksenleri."""
    g = b["goz"]; yollar = [yolu_ornekle(y) for y in b.get("yollar", [])]; odalar = b.get("odalar", []); cukurlar = b.get("cukurlar", []); oluk = b.get("oluk", 0.0)
    alt = np.full(3, 1e9); ust = -alt
    for y in yollar: r = y[:, 3:4]; alt = np.minimum(alt, (y[:, :3] - np.hstack([r, r * 0 + 1, r])).min(0)); ust = np.maximum(ust, (y[:, :3] + np.hstack([r, y[:, 4:5], r])).max(0))
    for x, y, z, rx, rz, h in odalar: alt = np.minimum(alt, (x - rx, y - 1, z - rz)); ust = np.maximum(ust, (x + rx, y + h, z + rz))
    for x, y, z, rx, rz, h in cukurlar: alt = np.minimum(alt, (x - rx, y - h, z - rz))
    alt -= 2.5; ust += 2.5; X, Y, Z = [np.arange(alt[i], ust[i], g) for i in range(3)]
    d = np.full((len(X), len(Y), len(Z)), 9.0, np.float32); gx, gz = np.meshgrid(X, Z, indexing="ij"); yy = Y[None, :, None]
    for yol in yollar:
        en = np.full(gx.shape, 1e9); no = np.zeros(gx.shape, int); kesir = np.zeros(gx.shape)
        for i in range(len(yol) - 1):
            a, e = yol[i, [0, 2]], yol[i + 1, [0, 2]]; ab = e - a; t = np.clip(((gx - a[0]) * ab[0] + (gz - a[1]) * ab[1]) / max(1e-6, ab @ ab), 0, 1)
            u = (gx - a[0] - ab[0] * t) ** 2 + (gz - a[1] - ab[1] * t) ** 2; yeni = u < en; en[yeni] = u[yeni]; no[yeni] = i; kesir[yeni] = t[yeni]
        deger = yol[no] * (1 - kesir[..., None]) + yol[no + 1] * kesir[..., None]; u = np.sqrt(en); r = deger[..., 3]; h = deger[..., 4]
        v = yy - (deger[..., 1] + oluk * u * u)[:, None, :]; q = np.sqrt((u / r)[:, None, :] ** 2 + np.maximum(0, (v / h[:, None, :] - .35) / .65) ** 2)
        d = yumusak_en_az(d, yumusak_en_cok((q - 1) * np.minimum(r, h * .65)[:, None, :], -v, .7), 1.2 if (d < 8).any() else .01).astype(np.float32)
    for x, y, z, rx, rz, h in odalar:
        v = yy - y; q = np.sqrt((((gx - x) / rx) ** 2 + ((gz - z) / rz) ** 2)[:, None, :] + np.maximum(0, (v / h - .35) / .65) ** 2); d = yumusak_en_az(d, yumusak_en_cok((q - 1) * min(rx, rz, h * .65), -v, .8), 1.4).astype(np.float32)
    for x, y, z, rx, rz, h in cukurlar:
        q = np.sqrt(((gx - x) / rx) ** 2 + ((gz - z) / rz) ** 2)[:, None, :]; v = yy - y; d = np.minimum(d, np.maximum((q - 1) * min(rx, rz), np.maximum(-h - v, v - 1.5))).astype(np.float32)
    return d, X, Y, Z


def puruzle(d, X, Y, Z, b):
    """Duvarları kabartır; yürünen tabanı neredeyse düz bırakır."""
    g = b["goz"]; e = np.gradient(d, g, axis=1); taban = np.clip((-e - .55) / .35, 0, 1); duvar = 1 - .90 * taban; t = b.get("tohum", 1); k = b.get("puruz", .8)
    n = dagit((X, Y, Z), .24, t) * 1.15 + dagit((X, Y, Z), .62, t + 1) * .42 + dagit((X, Y, Z), 1.4, t + 2) * .14; d = d + n * k * duvar
    if b.get("parca", 0) > 0:
        i = np.nonzero(np.abs(d) < 1.3); p = np.stack([X[i[0]], Y[i[1]], Z[i[2]]], 1); d[i] += (kirik(p, 2.6, t) * .62 + kirik(p, 1.05, t + 3) * .24) * b["parca"] * duvar[i]
    if b.get("kat", 0) > 0: d = d + np.sin(Y[None, :, None] * 2.4 + dagit((X, Y, Z), .15, t + 5) * 3) * b["kat"] * duvar
    return d.astype(np.float32)


def kapali(d, g, uzak=1.3):
    """Köşelerin loşluğu: her noktanın çevresindeki boşluk payı (0..1)."""
    a = (d < 0).astype(np.float32); n = max(1, int(round(uzak / g)))
    for e in range(3):
        c = np.cumsum(np.pad(a, [(n + 1, n) if i == e else (0, 0) for i in range(3)], mode="edge"), axis=e); c = np.moveaxis(c, e, 0); a = np.moveaxis((c[2 * n + 1:] - c[:-2 * n - 1]) / (2 * n + 1), 0, e)
    return a


def kabuk(ad):
    b = BILGI[ad]; d, X, Y, Z = oy(b); d = puruzle(d, X, Y, Z, b); aga_cevir(ad, b, d, X, Y, Z, kapali(d, b["goz"]))


def aga_cevir(ad, b, d, X, Y, Z, los):
    """Uzaklık alanının sıfır yüzeyini boşluğa bakan parçalı ağa çevirip yazar."""
    sifirla(); g = b["goz"]
    i = openvdb.FloatGrid(b.get("disi", 9.0)); i.copyFromArray(d); p, uc, dort = i.convertToPolygons(0.0, b.get("sadelik", .02)); alt = np.array([X[0], Y[0], Z[0]])
    ix = np.clip(np.round(p).astype(int), 0, np.array(d.shape) - 1); a = los[ix[:, 0], ix[:, 1], ix[:, 2]]; p = p * g + alt
    yuz = [tuple(int(x) for x in q) for q in uc] + [tuple(int(x) for x in q) for q in dort]
    # yüzler boşluğa baksın: ilk büyük yüzün yönü alanın eğimiyle karşılaştırılır
    n = np.cross(p[[q[1] for q in yuz]] - p[[q[0] for q in yuz]], p[[q[2] for q in yuz]] - p[[q[0] for q in yuz]]); m = np.stack([p[list(q)].mean(0) for q in yuz]); im = np.clip(np.round((m - alt) / g).astype(int), 1, np.array(d.shape) - 2)
    e = np.stack([d[im[:, 0] + 1, im[:, 1], im[:, 2]] - d[im[:, 0] - 1, im[:, 1], im[:, 2]], d[im[:, 0], im[:, 1] + 1, im[:, 2]] - d[im[:, 0], im[:, 1] - 1, im[:, 2]], d[im[:, 0], im[:, 1], im[:, 2] + 1] - d[im[:, 0], im[:, 1], im[:, 2] - 1]], 1)
    ters = (n * e).sum() < 0        # eğim katıya doğru artar; yüz onun tersine bakmalı (Godot'ya geçince el yönü değişmez)
    kesik = b.get("ac", []); kalan = np.ones(len(yuz), bool)
    for eksen, yon, yer, *yakin in kesik:        # ağız: düzlemin ötesi açılır; yakin [x, z, r] verilmişse yalnızca o çevrede
        disari = (m[:, "xyz".index(eksen)] - yer) * yon >= 0
        if yakin: disari &= np.hypot(m[:, 0] - yakin[0][0], m[:, 2] - yakin[0][1]) < yakin[0][2]
        kalan &= ~disari
    # ızgara ızgara böl: uzaktaki parçalar çizilmesin
    boy = b.get("bolme", 28.0); grup = {}
    for q, orta, k in zip(yuz, m, kalan):
        if k: grup.setdefault((int(orta[0] // boy), int(orta[2] // boy)), []).append(q if ters else q[::-1])
    for no, (k, l) in enumerate(sorted(grup.items())):
        kose = sorted({x for q in l for x in q}); yeni = {x: i for i, x in enumerate(kose)}
        o = nesne(f"{ad}_{no}", [(p[x, 0], -p[x, 2], p[x, 1]) for x in kose], [tuple(yeni[x] for x in q) for q in l], None, [(float(a[x]),) * 3 + (1.0,) for x in kose], b.get("malzeme", "kaya_" + ad), False)
        yumusat_aci(o, b.get("aci", 32))
    disa(os.path.join(cikis, ad + ".glb"))


if __name__ == "__main__":
    for ad in (os.environ.get("IC") or ",".join(BILGI)).split(","): kabuk(ad)
