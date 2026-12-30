"""Karakol: içi oyulmuş bal dolu buz kalıbı. Üstü açık üç kare oda yan yanadır; ortadakinin önünde kapı vardır.

Ölçüler Godot'nun eksenlerindedir (y yukarı, ön +z). Odaların ortası x = -ARA, 0, ARA; içleri 2 x YARI genişliktedir.
"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ic import *
from mekan import kutu, donustur, basla, DIK

ARA, YARI, KALIN, BOY = 21.0, 9.2, 2.6, 7.4      # duvar kalınlığı en incede ARA - 2 x YARI
DIS_X, DIS_Z = ARA + YARI + KALIN, YARI + KALIN
g = .17; T = 31
X, Y, Z = np.arange(-DIS_X - 1.4, DIS_X + 1.4, g), np.arange(-.9, BOY + 1.8, g), np.arange(-DIS_Z - 1.4, DIS_Z + 1.4, g)
x, y, z = X[:, None, None].astype(np.float32), Y[None, :, None].astype(np.float32), Z[None, None, :].astype(np.float32)


def kutu_uzakligi(cx, cz, rx, rz, r):
    """Köşeleri yuvarlatılmış dikdörtgenin yatay uzaklığı."""
    qx, qz = np.abs(x - cx) - rx + r, np.abs(z - cz) - rz + r; return np.hypot(np.maximum(qx, 0), np.maximum(qz, 0)) + np.minimum(np.maximum(qx, qz), 0) - r


def kemer(u, v, gen, boy): return np.maximum(np.where(v > boy - gen, np.hypot(u, v - (boy - gen)), np.abs(u)) - gen, -v - 1)


# katı bal: dış kutu, üç oda oyulur, kapılar delinir; tepesi dalgalı ve yumuşaktır
dalga = dagit((X, np.zeros(1), Z), .30, T)[:, :, :] * .55 + dagit((X, np.zeros(1), Z), .9, T + 1) * .16
kati = np.maximum(kutu_uzakligi(0, 0, DIS_X, DIS_Z, 1.7), y - BOY - dalga).astype(np.float32)
for i in (-1, 0, 1): kati = yumusak_en_cok(kati, -kutu_uzakligi(i * ARA, 0, YARI, YARI, 1.8), .9)
kati = yumusak_en_cok(kati, -np.maximum(kemer(x, y, 2.5, 4.9), -(z - YARI + 1)), .5)
for s in (-1, 1): kati = yumusak_en_cok(kati, -np.maximum(kemer(z - 1.0, y, 2.3, 4.6), np.abs(x - s * ARA / 2) - 3.0), .5)
# tabana doğru kalınlaşan etek ve duvarlardan süzülen damlalar
kati = kati - .55 * np.exp(-np.maximum(y, 0) * 1.5) - .12 * dagit((X, Y, Z), .5, T + 2)
r = np.random.default_rng(T)
for n in range(150):
    i = r.integers(-1, 2); yan = r.integers(0, 4); t = r.uniform(-7.6, 7.6); ic_ = r.random() < .62; m = YARI if ic_ else YARI + KALIN
    if yan == 0: px, pz = i * ARA + t, m
    elif yan == 1: px, pz = i * ARA + t, -m
    else:
        if not ic_: i = 1 if yan == 2 else -1
        px, pz = i * ARA + (m if yan == 2 else -m), t
    if abs(px) < 3.4 and pz > 0 or (abs(abs(px) - ARA / 2) < 2.8 and abs(pz - 1) < 3.2): continue
    ust = BOY - r.uniform(-.2, .9); alt = ust - r.uniform(1.0, 5.2) * (.6 + .4 * r.random()); kal = r.uniform(.16, .30)
    ax, az = np.abs(X - px) < 1.6, np.abs(Z - pz) < 1.6; ay = (Y > alt - 1.2) & (Y < ust + 1.0); ix = np.ix_(ax, ay, az)
    u = np.hypot(x[ax] - px, z[:, :, az] - pz); yk = y[:, ay]; govde = np.maximum(np.maximum(u - kal * (1 + .25 * np.sin(yk * 2.1 + n)), yk - ust), alt - yk); damla = np.sqrt(u ** 2 + ((yk - alt) * .72) ** 2) - kal * 1.75
    kati[ix] = yumusak_en_az(kati[ix], np.minimum(govde, damla).astype(np.float32), .38)
kati = np.maximum(kati, -y - .5).astype(np.float32)
aga_cevir("karakol_bal", {"goz": g, "sadelik": .012, "bolme": 11.0, "malzeme": "bal_kalin", "aci": 80, "disi": -9.0, "ac": [["y", -1, -.35]]}, -kati, X, Y, Z, kapali(-kati, g, .8))

# --- kalıbın plastiği ve petek döşeme
basla(77); KX, KZ, KH = DIS_X + 1.3, DIS_Z + 1.3, 2.7
kutu("dip", (0, 0, -.45), (2 * KX, 2 * KZ, .5), "plastik_buz", .2, None, 3)
for s in (-1, 1):
    kutu("yan", (s * KX, 0, KH / 2 - .5), (.7, 2 * KZ, KH), "plastik_buz", .25, None, 3); kutu("yan_dudak", (s * (KX + .35), 0, KH - .55), (1.5, 2 * KZ + 1.4, .4), "plastik_buz", .18, None, 3)
    b0, b1 = 4.6, KX; kutu("on", (s * (b0 + b1) / 2, -KZ, KH / 2 - .5), (b1 - b0, .7, KH), "plastik_buz", .25, None, 3); kutu("on_dudak", (s * (b0 + b1) / 2, -KZ - .35, KH - .55), (b1 - b0, 1.5, .4), "plastik_buz", .18, None, 3)
    for q in range(3): kutu("kirik", (s * (b0 - .2 - q * .35), -KZ - .3 * q - random.uniform(0, .6), .18 + .1 * q), (random.uniform(.5, 1.0), .5, random.uniform(.5, 1.1)), "plastik_buz", .08, Matrix.Rotation(random.uniform(-.7, .7), 4, "Y") @ Matrix.Rotation(random.uniform(-.5, .5), 4, "Z"))
kutu("arka", (0, KZ, KH / 2 - .5), (2 * KX, .7, KH), "plastik_buz", .25, None, 3); kutu("arka_dudak", (0, KZ + .35, KH - .55), (2 * KX, 1.5, .4), "plastik_buz", .18, None, 3)
R = .82; adim_x, adim_y = R * math.sqrt(3), R * 1.5; v, f, uv = [], [], []
for j in range(int(-(DIS_Z + .8) / adim_y), int((DIS_Z + 2.4) / adim_y) + 1):
    for i in range(int(-(DIS_X + .6) / adim_x) - 1, int((DIS_X + .6) / adim_x) + 2):
        cx, cy = (i + .5 * (j % 2)) * adim_x, -j * adim_y
        if abs(cx) > DIS_X + .6: continue
        if cy < -(DIS_Z + .5) and abs(cx) > 4.0: continue
        h = -.02 + .045 * noise.noise(Vector((cx * .7, cy * .7, 3))); k = len(v)
        for rr, zz in ((R * .985, h - .14), (R * .95, h - .02), (R * .86, h + .015)):
            for q in range(6): a = math.pi / 6 + q * math.pi / 3; v.append((cx + rr * math.cos(a), cy + rr * math.sin(a), zz)); uv.append((cx * .2 + rr * math.cos(a) * .2, cy * .2 + rr * math.sin(a) * .2))
        for t in range(2):
            for q in range(6): f.append((k + t * 6 + q, k + t * 6 + (q + 1) % 6, k + t * 6 + 6 + (q + 1) % 6, k + t * 6 + 6 + q))
        f.append(tuple(range(k + 12, k + 18)))
yumusat_aci(nesne("petek", v, f, uv, mat="petek_doseme"), 30); kutu("dolgu", (0, 0, -.16), (2 * DIS_X + 1.2, 2 * DIS_Z + 1.2, .14), "bal_parlak", 0); kutu("dolgu_on", (0, -DIS_Z - 1.4, -.16), (8.6, 2.6, .14), "bal_parlak", 0)
birlestir("karakol_kalip", [o for o in bpy.context.scene.objects if o.type == "MESH"]); disa(os.path.join(cikis, "karakol_kalip.glb"))
