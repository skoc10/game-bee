"""Fırtına Vadisi'nin kayaları: iki yanda katmanlı duvarlar, ortada derin yarık ve içindeki sütunlar.

Ölçüler veri/vadi.json'dan gelir, eksenler Godot'nunkidir. Kum zemini oyunda ayrıca döşenir (dunya/firtina_vadisi.gd).
"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import json; from ic import *

B = json.load(open(os.path.join(cikis, "..", "veri", "vadi.json")))
g = .9; X, Y, Z = np.arange(-66, 66, g), np.arange(-24, 42, g), np.arange(-168, 114, g)
gx, gz = np.meshgrid(X, Z, indexing="ij"); yy = Y[None, :, None].astype(np.float32); T = 31


def yumusak(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)


def duzlem_gurultu(siklik, tohum): return dagit((X, np.zeros(1), Z), siklik, tohum)[:, 0, :]


# --- vadinin ortası, genişliği ve kumun yüksekliği z boyunca değişir
P = np.array(B["orta"], float)[::-1]; orta, en, kum = [np.interp(gz, P[:, 0], P[:, k]) for k in (1, 2, 3)]
egim = np.gradient(np.interp(Z, P[:, 0], P[:, 1]), g); boy = np.sqrt(1 + egim ** 2)[None, :]
u = np.abs(gx - orta) / boy + duzlem_gurultu(.055, T) * 3.4 + duzlem_gurultu(.17, T + 1) * 1.5
ust = B["tepe"] + duzlem_gurultu(.03, T + 2) * 6 + duzlem_gurultu(.09, T + 3) * 2 - 11 * yumusak(-96, -128, gz)

# --- basamaklı duvarlar
kat = Y * .17 + 40; basamak = np.floor(kat) + yumusak(.55, 1.0, kat - np.floor(kat)); genis = .93 + .13 * yumusak(-2, 26, Y)
d = (u[:, None, :] - en[:, None, :] * genis[None, :, None] - ((basamak - kat) * 3.6)[None, :, None]).astype(np.float32)

# --- taban kumun hemen altındadır; yarığın kıyısında yüze çıkar (kıyının kıvrımı oyundaki _kiyi() ile aynıdır)
y = B["yarik"]; oynak = (.55 * np.sin(X * .37 + 1.0) + .40 * np.sin(X * .83 + 2.2))[:, None]; t = np.maximum(gz - y["on"] - oynak, y["arka"] - gz + oynak)
zemin = kum - .7 + .92 * np.exp(-np.clip(t, 0, None) / 2.8) + .10 * duzlem_gurultu(.3, T + 5)
duvar_d = d.copy(); d = yumusak_en_cok(d, zemin[:, None, :].astype(np.float32) - yy, 1.0)
cukur = yumusak_en_cok(np.maximum(t[:, None, :] + (np.sin(yy * .55) * .7 - .6), duvar_d - 1.5).astype(np.float32), y["dip"] + .5 * duzlem_gurultu(.12, T + 6)[:, None, :] - yy, 2.2)
d = np.minimum(d, np.maximum(cukur, yy - 14)); d = yumusak_en_az(d, (ust[:, None, :].astype(np.float32) - yy) * .86, 2.6).astype(np.float32)
for x, z, r, tepe in B["sutunlar"]:
    boyun = r * (1 + .09 * np.sin(yy * .6 + x) + .55 * yumusak(tepe - 10, y["dip"], yy) - .20 * yumusak(tepe - 1.0, tepe - 3.6, yy) * yumusak(tepe - 10, tepe - 3.6, yy)); q = np.hypot(gx - x, gz - z)[:, None, :] + duzlem_gurultu(.35, T + 7)[:, None, :] * .45
    d = yumusak_en_cok(d, -np.maximum(q - boyun, yy - tepe).astype(np.float32), .8).astype(np.float32)

# --- taş yüzü: düz yerler sakin, duvarlar kırıklı ve yatay katmanlı
e = np.gradient(d, g, axis=1); duvar = 1 - .97 * np.clip((-e - .45) / .35, 0, 1)
d += (dagit((X, Y, Z), .16, T + 10) * 1.3 + dagit((X, Y, Z), .42, T + 11) * .55) * duvar + np.sin(yy * 2.1 + dagit((X, Y, Z), .08, T + 12) * 4) * .26 * duvar
i = np.nonzero(np.abs(d) < 2.0); p = np.stack([X[i[0]], Y[i[1]], Z[i[2]]], 1); d[i] += (kirik(p, 5.0, T) * 1.1 + kirik(p, 2.1, T + 3) * .45) * duvar[i]
if os.environ.get("ESYA", "vadi") == "vadi": aga_cevir("vadi", {"goz": g, "sadelik": .05, "bolme": 48.0, "malzeme": "kaya_yarik", "aci": 62, "ac": [["y", -1, -21.5], ["x", 1, 63], ["x", -1, -63], ["z", 1, 111], ["z", -1, -165.5], ["y", 1, 40]]}, d.astype(np.float32), X, Y, Z, kapali(d, g, 5.0))


# ================================================================ vadinin Kum Meydanı'ndaki ağzı
# Önü +Z; geçit içeri doğru sağa kıvrılır ki sonu görünmesin.
g = .55; X, Y, Z = np.arange(-27, 27, g), np.arange(-4, 25, g), np.arange(-23, 13, g); gx, gz = np.meshgrid(X, Z, indexing="ij"); yy = Y[None, :, None].astype(np.float32); T = 57
orta = 5.5 * yumusak(-3, -17, gz) * 1.0; en = 4.3 - 1.0 * yumusak(4, -14, gz) + 2.2 * yumusak(3, 10, gz)
kutle = 13.5 * (1 - np.sqrt((gx / 23.0) ** 2 + ((gz + 6) / 13.5) ** 2)) + duzlem_gurultu(.07, T) * 4.0 + duzlem_gurultu(.21, T + 1) * 1.4
kat = Y * .24 + 40; basamak = np.floor(kat) + yumusak(.55, 1.0, kat - np.floor(kat)); cikinti = ((basamak - kat) * 2.4)[None, :, None] * (.55 + .8 * dagit((X, Y, Z), .09, T + 22))
d = np.minimum(kutle[:, None, :] - (yy - 2) * (.30 + .22 * dagit((X, Y, Z), .06, T + 20)) - cikinti * .42 + dagit((X, Y, Z), .11, T + 21) * 2.6, (np.abs(gx - orta) - en)[:, None, :] + .5 * np.sin(yy * .5 + 1) - cikinti * .5 - np.maximum(yy - 9, 0) * .10).astype(np.float32)
d = np.maximum(d, np.minimum(-gz[:, None, :] - 15.5, kutle[:, None, :] + 1.5)).astype(np.float32)          # arkası kapalı
ust = 14.5 + duzlem_gurultu(.06, T + 2) * 8 + duzlem_gurultu(.18, T + 3) * 3.4 + 4.0 * yumusak(4, -9, gx); d = yumusak_en_az(d, (ust[:, None, :].astype(np.float32) - yy) * .8, 1.8).astype(np.float32)
e = np.gradient(d, g, axis=1); duvar = 1 - .9 * np.clip((-e - .45) / .35, 0, 1)
d += (dagit((X, Y, Z), .24, T + 10) * .8 + dagit((X, Y, Z), .6, T + 11) * .34) * duvar + np.sin(yy * 3.0 + dagit((X, Y, Z), .12, T + 12) * 4) * .16 * duvar
i = np.nonzero(np.abs(d) < 1.6); p = np.stack([X[i[0]], Y[i[1]], Z[i[2]]], 1); d[i] += (kirik(p, 3.2, T) * .7 + kirik(p, 1.4, T + 3) * .3) * duvar[i]
dolu = np.zeros(d.shape, bool); dolu[:, 0, :] = d[:, 0, :] > 0           # yere değmeyen kırıntılar silinir
for _ in range(400):
    yeni = dolu.copy()
    for e in range(3): yeni |= np.roll(dolu, 1, e) | np.roll(dolu, -1, e)
    yeni &= d > 0
    if (yeni == dolu).all(): break
    dolu = yeni
d[(d > 0) & ~dolu] = -.4
aga_cevir("vadi_agzi", {"goz": g, "disi": -9.0, "sadelik": .05, "bolme": 60.0, "malzeme": "kaya_yarik", "aci": 62, "ac": [["y", -1, -3.2]]}, d.astype(np.float32), X, Y, Z, kapali(d, g, 3.0))
