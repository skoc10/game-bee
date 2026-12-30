"""Köstebek tepesi: Maden'in girişi. Kesekli toprak yığınının içine oyulmuş, önü +z'ye bakan bir tünel.

Ölçüler Godot'nun eksenlerindedir. Tünelin yarı genişliği 3,1, yüksekliği 5,0; ağzı z = 7'dedir.
"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ic import *

g = .22; T = 53
X, Y, Z = np.arange(-15, 15, g), np.arange(-1.6, 11.5, g), np.arange(-15, 14, g)
x, y, z = X[:, None, None].astype(np.float32), Y[None, :, None].astype(np.float32), Z[None, None, :].astype(np.float32)
q = np.hypot(x / 11.5, (z + 2.0) / 11.0)
sirt = 9.4 * np.exp(-(q * 1.32) ** 2.6) - .4 + dagit((X, np.zeros(1), Z), .28, T) * .9 * np.clip(1.4 - q, 0, 1)
kati = ((y - sirt) * .80).astype(np.float32)
r = np.random.default_rng(T)
for n in range(210):                         # toprak kesekleri
    a = r.uniform(0, 2 * math.pi); u = r.uniform(.05, 1.18) ** .8; px, pz = math.cos(a) * u * 11.0, math.sin(a) * u * 10.6 - 2.0; boy = r.uniform(.45, 1.35) * (1.15 - .4 * u)
    if abs(px) < 3.6 and pz > 2: continue
    tepe = 9.4 * math.exp(-(math.hypot(px / 11.5, (pz + 2) / 11.0) * 1.32) ** 2.6) - .4
    ix = np.ix_(np.abs(X - px) < boy + 1.4, np.abs(Y - tepe) < boy + 1.6, np.abs(Z - pz) < boy + 1.4)
    if min(len(i.ravel()) for i in ix) == 0: continue
    top = np.sqrt((x[ix[0].ravel()] - px) ** 2 + ((y[:, ix[1].ravel()] - tepe) * 1.15) ** 2 + (z[:, :, ix[2].ravel()] - pz) ** 2) - boy; kati[ix] = yumusak_en_az(kati[ix], top.astype(np.float32), .45)
# ağzı düz kesilir: destek kirişi buraya yaslanır
kati = yumusak_en_cok(kati, (z - 7.0 - .5 * (y > 6)).astype(np.float32), .7)
agiz = np.maximum(np.where(y > 5.0 - 2.4, np.sqrt((x / 3.1) ** 2 + ((y - 2.6) / 2.4) ** 2) - 1, np.abs(x) / 3.1 - 1) * 2.6, -(z + 8.5)); agiz = np.maximum(agiz, -y - .05) + dagit((X, Y, Z), .6, T + 1) * .16
kati = yumusak_en_cok(kati, -agiz.astype(np.float32), .4)
kati += dagit((X, Y, Z), .9, T + 2) * .16 + dagit((X, Y, Z), 2.0, T + 3) * .07
aga_cevir("kostebek", {"goz": g, "sadelik": .03, "bolme": 16.0, "malzeme": "kaya_maden", "aci": 50, "disi": -9.0, "ac": [["y", -1, -1.0]]}, -np.maximum(kati, -y - 1.3).astype(np.float32), X, Y, Z, kapali(-kati, g, .8))
