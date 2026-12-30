"""Yarık: Kum Meydanı ile Karakol arasındaki derin kanyon. Ölçüler veri/yarik.json'dan gelir, eksenler Godot'nunkidir.

Kanyon, kemerler, üstüne inilen sütunlar ve Karakol'un düzlüğü tek bir uzaklık alanıdır; ic.py'nin araçlarıyla ağa çevrilir.
"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import json; from ic import *

B = json.load(open(os.path.join(cikis, "..", "veri", "yarik.json")))
g = 1.0; X, Y, Z = np.arange(-128, 128, g), np.arange(B["dip"] - 5, 38, g), np.arange(-700, 62, g)
gx, gz = np.meshgrid(X, Z, indexing="ij"); yy = Y[None, :, None].astype(np.float32); T = 21


def yumusak(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)


def duzlem_gurultu(siklik, tohum): return dagit((X, np.zeros(1), Z), siklik, tohum)[:, 0, :]


# --- kanyonun ortası ve genişliği
k = np.array(B["kanyon"], float); yol = yolu_ornekle([(a, 0, b, c) for a, b, c in k]); en = np.full(gx.shape, 1e9); W = np.zeros(gx.shape)
for i in range(len(yol) - 1):
    a, e = yol[i, [0, 2]], yol[i + 1, [0, 2]]; ab = e - a; t = np.clip(((gx - a[0]) * ab[0] + (gz - a[1]) * ab[1]) / (ab @ ab), 0, 1)
    u = (gx - a[0] - ab[0] * t) ** 2 + (gz - a[1] - ab[1] * t) ** 2; m = u < en; en[m] = u[m]; W[m] = (yol[i, 3] * (1 - t) + yol[i + 1, 3] * t)[m]
u = np.sqrt(en) + duzlem_gurultu(.045, T) * 7 + duzlem_gurultu(.14, T + 1) * 2.4

# --- tepenin yüksekliği: tepecikler, sonda Karakol'un düzlüğü
du = B["duzluk"]; ust = 9 + duzlem_gurultu(.018, T + 2) * 5 + duzlem_gurultu(.06, T + 3) * 1.6 + 5 * yumusak(-420, -540, gz)
q = np.sqrt(((gx - du["x"]) / du["rx"]) ** 2 + ((gz - du["z"]) / du["rz"]) ** 2); ust = du["y"] + (ust - du["y"]) * yumusak(.80, 1.12, q) + 13 * yumusak(1.02, 1.45, q) * yumusak(-600, -660, gz)
ust = ust + .22 * duzlem_gurultu(.10, T + 4)

# --- basamaklı duvarlar: sert katlar dışarı taşar
kat = Y * .115 + 40; basamak = np.floor(kat) + yumusak(.55, 1.0, kat - np.floor(kat)); w = .70 + .30 * yumusak(B["dip"], 6, Y)
d = (u[:, None, :] - W[:, None, :] * w[None, :, None] - ((basamak - kat) * 5.2)[None, :, None]).astype(np.float32); dip = B["dip"] + 4 + duzlem_gurultu(.05, T + 5) * 4
d = yumusak_en_cok(d, dip[:, None, :].astype(np.float32) - yy, 5.0); d = yumusak_en_az(d, (ust[:, None, :].astype(np.float32) - yy) * .86, 3.2).astype(np.float32)

for s in B["kemerler"]:
    a = math.radians(s["yon"]); l = (gx - s["x"]) * math.cos(a) + (gz - s["z"]) * math.sin(a); f = -(gx - s["x"]) * math.sin(a) + (gz - s["z"]) * math.cos(a)
    l, f = l[:, None, :], f[:, None, :]; sirt = s["ust"] - (l / 26) ** 2 * 5; delik = 1 - np.sqrt((l / s["rl"]) ** 2 + ((yy - s["orta"]) / s["rh"]) ** 2)
    kemer = np.maximum(np.maximum(np.abs(f) - s["kalin"] / 2 - (l / 24) ** 2 * 3, yy - sirt), delik * min(s["rl"], s["rh"])); kemer = np.maximum(kemer, np.abs(l) - 46); d = yumusak_en_cok(d, -kemer.astype(np.float32), 2.5).astype(np.float32)
for x, z, r, tepe in B["sutunlar"]:
    boyun = r * (1 + .10 * np.sin(yy * .33 + x) + .28 * yumusak(tepe - 12, B["dip"], yy) - .16 * yumusak(tepe - 1.5, tepe - 5, yy) * yumusak(tepe - 12, tepe - 5, yy)); q = np.hypot(gx - x, gz - z)[:, None, :] + duzlem_gurultu(.16, T + 7)[:, None, :] * .8
    d = yumusak_en_cok(d, -np.maximum(q - boyun, yy - tepe).astype(np.float32), 1.4).astype(np.float32)

# --- taş yüzü: düz yerler sakin, duvarlar kırıklı ve yatay katmanlı
e = np.gradient(d, g, axis=1); duvar = 1 - .97 * np.clip((-e - .45) / .35, 0, 1)
d += (dagit((X, Y, Z), .11, T + 10) * 2.2 + dagit((X, Y, Z), .30, T + 11) * .9) * duvar + np.sin(yy * 1.55 + dagit((X, Y, Z), .05, T + 12) * 4) * .38 * duvar
i = np.nonzero(np.abs(d) < 2.2); p = np.stack([X[i[0]], Y[i[1]], Z[i[2]]], 1); d[i] += (kirik(p, 7.0, T) * 1.5 + kirik(p, 3.0, T + 3) * .62) * duvar[i]
aga_cevir("yarik", {"goz": g, "sadelik": .05, "bolme": 64.0, "malzeme": "kaya_yarik", "aci": 62, "ac": [["y", -1, B["dip"] - 3.0], ["x", 1, 125], ["x", -1, -125], ["z", 1, 59], ["z", -1, -697], ["y", 1, 36]]}, d.astype(np.float32), X, Y, Z, kapali(d, g, 6.0))
