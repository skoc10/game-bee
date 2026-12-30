"""Çalgılar: her işlev bir notayı (midi no, süre, güç) ses dizisine çevirir. Ve parçayı birleştiren Parca."""
from functools import lru_cache
import temel
from temel import *


def nota(ad):
    p = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}[ad[0]]; i = 1
    while ad[i] in "#b": p += 1 if ad[i] == "#" else -1; i += 1
    return p + 12 * (int(ad[i:]) + 1)


# --- telli, vurarak çalınanlar

def _tel(m, sure, guc, vurus, sonme, artis, egim, kac=26, tahta=()):
    f = hz(m); t = T(sure); c = np.zeros(len(t))
    for k in range(1, kac):
        fk = f * k * np.sqrt(1 + .00006 * k * k)
        if fk > 13000: break
        g = abs(np.sin(np.pi * k * vurus)) / k ** (egim - .25 * guc) * (1 + sum(b * np.exp(-.5 * (np.log2(fk / a) / .45) ** 2) for a, b in tahta))
        c += g * np.sin(2 * np.pi * fk * t + k * 1.7) * np.exp(-t * (sonme + artis * k))
    return c


@lru_cache(4000)
def arp(m, sure, guc): return kenar(_tel(m, max(sure, 1.6) + .5, guc, .27, 1.3 + hz(m) / 700, .32, 1.55), .002, .3) * .62


@lru_cache(4000)
def ud(m, sure, guc):
    s = max(sure, .5) + .5; a = _tel(m, s, guc, .13, 2.6 + hz(m) / 400, .55, 1.35, 22, ((115, .8), (240, .9), (520, .5))); b = _tel(m + .06, s, guc, .15, 2.8 + hz(m) / 400, .6, 1.35, 22, ((240, .9), (520, .5)))
    c = a + np.concatenate([np.zeros(180), b[:-180]]) * .8; c[:900] += suz(rng.standard_normal(900), 700, 3500) * np.exp(-np.arange(900) / 160) * .18 * guc; return kenar(c, .001, .25) * .50


@lru_cache(4000)
def pizz(m, sure, guc):
    s = .75; c = sum(_tel(m + d, s, guc, .19, 6 + hz(m) / 200, 1.6, 1.5, 16, ((290, .7), (480, .5), (900, .3))) for d in (-.05, .02, .06)); return kenar(c, .002, .2) * .42


@lru_cache(4000)
def bas(m, sure, guc): return kenar(np.tanh(1.4 * _tel(m, max(sure, .4) + .35, guc, .22, 2.4, 1.3, 1.7, 14, ((95, .5), (180, .5)))), .004, .22) * .75


@lru_cache(4000)
def celesta(m, sure, guc): return kenar(cinla(2.0, [hz(m), hz(m) * 2.003, hz(m) * 4.02, hz(m) * 6.9], [1, .22, .22 * guc, .07 * guc], [2.6, 5, 9, 16]), .001, .3) * .55


@lru_cache(4000)
def zilofon(m, sure, guc): return kenar(cinla(1.6, [hz(m), hz(m) * 2.756, hz(m) * 5.4], [1, .30 * guc, .12 * guc], [3.4, 8, 16]), .001, .3) * .5


@lru_cache(4000)
def marimba(m, sure, guc): return kenar(cinla(1.0, [hz(m), hz(m) * 3.98, hz(m) * 9.9], [1, .26 * guc, .10 * guc], [5.5 + hz(m) / 220, 16, 34]) + .10 * guc * np.pad(cit(.003, 500), (0, SR - int(.03 * SR))), .001, .2) * .75


# --- yaylı, üflemeli, insan sesi

def _titre(n, hizi, derin, gec, faz=0.0):
    t = np.arange(n) / SR; return 1 + derin * np.clip((t - gec) / .35, 0, 1) * np.sin(2 * np.pi * hizi * t + faz)


@lru_cache(4000)
def yayli(m, sure, guc, sert=False):
    """Yaylı topluluğu; sert: kısa ve vurgulu."""
    f = hz(m); bosalma = .12 if sert else .38; n = int((sure + bosalma) * SR); c = np.zeros((n, 2)); K = min(46, int(10500 / f))
    g = [k ** -(1.12 - .22 * guc) / (1 + (k * f / (2300 + 2600 * guc)) ** 2) * (1 + .7 * tepe(np.array([k * f]), 460, .5)[0] + .5 * tepe(np.array([k * f]), 1150, .4)[0]) for k in range(1, K + 1)]
    for q, (d, y) in enumerate(((-7, -.7), (5, .7), (-2, .25), (8, -.3), (1, 0))):
        x = oku(tablo(g, rng.uniform(0, 6.28, K)), f * 2 ** (d / 1200) * _titre(n, 5.1 + .35 * q, .0035, .12, q * 1.9) * (1 + .0012 * np.interp(np.arange(n), np.linspace(0, n, 12), rng.standard_normal(12))))
        c[:, 0] += x * np.sqrt(.5 - .42 * y); c[:, 1] += x * np.sqrt(.5 + .42 * y)
    t = np.arange(n) / SR; gir = .018 if sert else min(.16, sure * .45 + .02); z = np.clip(t / gir, 0, 1) ** .8 * np.where(t < sure, 1, np.clip(1 - (t - sure) / bosalma, 0, 1) ** 1.6)
    if sert: z = z * (.45 + .55 * np.exp(-t * 7))
    return c * z[:, None] * .125


def yayli_sert(m, sure, guc): return yayli(m, sure, guc, True)


@lru_cache(2000)
def titrek(m, sure, guc):
    """Yaylıda tremolo."""
    c = yayli(m, sure, guc); n = len(c); t = np.arange(n) / SR; return c * (.45 + .55 * np.abs(np.sin(np.pi * 13.0 * t + .4 * np.sin(2 * np.pi * 1.3 * t))))[:, None] * 1.25


@lru_cache(2000)
def bakir(m, sure, guc):
    """Korno ve trombon: güçlü üflenince parlar."""
    f = hz(m); n = int((sure + .22) * SR); t = np.arange(n) / SR; K = min(34, int(9000 / f)); c = np.zeros((n, 2))
    koyu = [k ** -1.0 / (1 + (k * f / 760) ** 2.6) for k in range(1, K + 1)]; acik = [k ** -.72 / (1 + (k * f / 2700) ** 2.6) for k in range(1, K + 1)]
    z = np.clip(t / .055, 0, 1) ** 1.3 * np.where(t < sure, .80 + .20 * np.exp(-t * 5), np.clip(1 - (t - sure) / .22, 0, 1) ** 1.6); p = np.clip(guc * 1.15 * z * (.75 + .45 * np.exp(-t * 6)), 0, 1)
    for d, y in ((-4, -.5), (4, .5), (0, 0)):
        F = f * 2 ** (d / 1200) * _titre(n, 4.7, .002, .3, d) * (1 - .018 * np.exp(-t * 45)); fz = rng.uniform(0, .4, K); x = oku(tablo(koyu, fz), F) * (1 - p) + oku(tablo(acik, fz), F) * p
        c[:, 0] += x * np.sqrt(.5 - .4 * y); c[:, 1] += x * np.sqrt(.5 + .4 * y)
    return c * z[:, None] * .23


def _ufle(m, sure, guc, g, nefes, kayma, derin, gir=.05):
    f = hz(m); n = int((sure + .14) * SR); t = np.arange(n) / SR; z = np.clip(t / gir, 0, 1) * np.where(t < sure, 1 - .12 * np.exp(-((t - .25) / .15) ** 2), np.clip(1 - (t - sure) / .14, 0, 1) ** 1.5)
    x = oku(tablo(g), f * _titre(n, 5.2, derin, .22) * 2 ** (-kayma / 1200 * np.exp(-t * 26))); h = rng.standard_normal(n); h = suz(h, f * .8, f * 2.6) + .4 * suz(h, 2500, 7000); return (x * (1 + .10 * np.sin(2 * np.pi * 5.2 * t)) + nefes * h * (1 + 1.5 * np.exp(-t * 30))) * z


@lru_cache(2000)
def flut(m, sure, guc): return _ufle(m, sure, guc, [1, .34 * guc + .1, .12, .05, .02], .06, 12, .0045) * .42


@lru_cache(2000)
def ney(m, sure, guc): return _ufle(m, sure, guc, [1, .62, .40 * guc, .16, .10, .05], .15, 55, .0085, .08) * .38


@lru_cache(2000)
def klarnet(m, sure, guc): return _ufle(m, sure, guc, [1, .05, .42, .05, .22 * guc + .05, .04, .10, .02, .05], .02, 18, .003, .035) * .34


@lru_cache(2000)
def koro(m, sure, guc, sesli="a"):
    """Kelimesiz koro."""
    f = hz(m); n = int((sure + .55) * SR); t = np.arange(n) / SR; K = min(40, int(6500 / f)); F = {"a": (700, 1180, 2700), "u": (340, 760, 2400), "o": (470, 880, 2550)}[sesli]; c = np.zeros((n, 2))
    g = [k ** -.75 * (sum(b / (1 + ((k * f - a) / w) ** 2) for a, b, w in zip(F, (1, .55, .22), (130, 160, 260))) + .015) for k in range(1, K + 1)]
    for q in range(6):
        y = (q - 2.5) / 3; x = oku(tablo(g, rng.uniform(0, 6.28, K)), f * 2 ** (rng.normal(0, 9) / 1200) * _titre(n, 5 + rng.uniform(-.6, .7), .0065, .2, q * 1.1) * (1 + .002 * np.interp(np.arange(n), np.linspace(0, n, 14), rng.standard_normal(14)))); c[:, 0] += x * np.sqrt(.5 - .42 * y); c[:, 1] += x * np.sqrt(.5 + .42 * y)
    z = np.clip(t / min(.28, sure * .5 + .02), 0, 1) ** .9 * np.where(t < sure, 1, np.clip(1 - (t - sure) / .55, 0, 1) ** 1.8); return c * z[:, None] * .30


def koro_u(m, sure, guc): return koro(m, sure, guc, "u")
def koro_o(m, sure, guc): return koro(m, sure, guc, "o")


# --- vurmalılar (nota yerine çeşit no)

@lru_cache(400)
def davul(v, sure, guc):
    """0 dum, 1 çubuk, 2 kenar"""
    if v == 0: s = 1.1; return kenar(np.tanh(1.5 * (kay(s, 118, 54, 26) * son(s, 4.6) + .45 * cinla(s, [86, 116, 142], [1, .6, .4], [9, 12, 15]) + .5 * suz(gurultu(s), 60, 700) * son(s, 32))), .001, .2) * .95
    if v == 1: s = .25; return kenar(.8 * kay(s, 430, 300, 50) * son(s, 32) + .7 * suz(gurultu(s), 1500, 6500) * son(s, 42), .001, .05) * .55
    s = .18; return kenar(cinla(s, [780, 1340], [1, .5], [42, 55]) + .4 * suz(gurultu(s), 1200, 5000) * son(s, 60), .001, .05) * .45


@lru_cache(400)
def def_(v, sure, guc):
    """0 düm, 1 tek, 2 ka, 3 zilli"""
    if v == 0: s = .5; return kenar(kay(s, 190, 128, 40) * son(s, 10) + .3 * suz(gurultu(s), 200, 1400) * son(s, 40), .001, .1) * .8
    if v in (1, 2): s = .2; return kenar(cinla(s, [620 - 90 * v, 1130, 1720], [1, .7, .4], [30, 38, 46]) + .8 * suz(gurultu(s), 1300, 6000) * son(s, 46), .001, .05) * (.5 if v == 1 else .34)
    s = .35; return kenar(cinla(s, [5200, 6830, 8100, 9400], [1, .8, .6, .4], [16, 18, 22, 26]) + .5 * suz(gurultu(s), 5000, 12000) * son(s, 24), .001, .08) * .22


@lru_cache(400)
def salla(v, sure, guc): s = .12; return suz(gurultu(s), 4500, 12000) * egri(s, (0, 0), (.025 if v else .008, 1), (s, 0)) ** 1.4 * (.20 if v else .28)


@lru_cache(400)
def tokmak(v, sure, guc): s = .2; f = (920, 690, 1240)[v]; return cinla(s, [f, f * 2.45], [1, .4], [34, 50]) * .5


@lru_cache(400)
def ors(v, sure, guc): f = (1, 1.12, .84)[v]; return kenar(cinla(1.0, [1230 * f, 1985 * f, 2870 * f, 3960 * f], [.8, 1, .6, .4], [7, 9, 13, 18]) + .7 * np.pad(cit(.003, 900), (0, SR - int(.03 * SR))), .001, .2) * .30


@lru_cache(400)
def zil(v, sure, guc):
    """0 çarpma, 1 kabaran"""
    if v == 0: s = 2.4; return kenar((suz(gurultu(s), 3500, 13000) + .5 * cinla(s, [3100, 4270, 5630, 7010, 8800], [1, .8, .7, .6, .4], [2, 2.2, 2.5, 3, 3.5])) * (son(s, 2.6) * .7 + son(s, 22) * .5), .001, .5) * .28
    s = max(sure, .6); return kenar(suz(gurultu(s), 3000, 12000) * (T(s) / s) ** 2.6, .01, .02) * .26


@lru_cache(400)
def timpani(m, sure, guc): f = hz(m); return kenar(np.tanh(1.3 * (cinla(1.8, [f, f * 1.5, f * 1.99, f * 2.44], [1, .5, .3, .2], [2.4, 4, 6, 8], .06) + .3 * np.pad(suz(gurultu(.2), 80, 900) * son(.2, 40), (0, int(1.6 * SR))))), .001, .4) * .75


# --- parça

class Parca:
    """Bir müzik parçası: sesler vuruş numarasına konur, sonu başına kusursuz bağlanır."""

    def __init__(s, hiz, vurus, sallanti=.004):
        s.v = 60.0 / hiz; s.vurus = vurus; s.n = int(round(vurus * s.v * SR)); s.kuru = np.zeros((s.n, 2)); s.islak = np.zeros((s.n, 2)); s.sallanti = sallanti; s.r = np.random.default_rng(5)

    def ses(s, an, x, guc=1.0, yan=0.0, oda=.3):
        i = int(round((an * s.v + s.r.uniform(-s.sallanti, s.sallanti)) * SR)); g = guc * (1 + s.r.uniform(-.06, .06))
        y = np.stack([x * np.sqrt(.5 - .5 * yan), x * np.sqrt(.5 + .5 * yan)], 1) * 1.2 if x.ndim == 1 else x * np.array([min(1, 1 - yan), min(1, 1 + yan)])
        k = 0
        while k < len(y):                                   # taşan kuyruk başa sarar
            b = (i + k) % s.n; m = min(len(y) - k, s.n - b); s.kuru[b:b + m] += y[k:k + m] * g * (1 - oda * .45); s.islak[b:b + m] += y[k:k + m] * g * oda; k += m

    def yaz(s, calgi, metin, bas=0.0, guc=.6, yan=0.0, oda=.3, kaydir=0, pay=1.0, kez=1, siddet=1.0):
        """metin: "D5:1.5 E5:.5! -:1 D4+F4+A4:2 | ..."; ad:süre (vuruş), - sus, sondaki ! vurgu"""
        an = bas
        for _ in range(kez):
            for p in metin.replace("|", " ").split():
                vurgu = p.endswith("!"); ad, sure = p.rstrip("!").split(":"); sure = float(sure)
                if ad != "-":
                    for q, m in enumerate(ad.split("+")): s.ses(an, calgi(nota(m) + kaydir, round(sure * pay * s.v, 3), round(min(1, guc * (1.3 if vurgu else 1)), 2)), siddet * (guc ** .7) * (1.25 if vurgu else 1), yan, oda)
                an += sure
        return an

    def vur(s, calgi, metin, bas=0.0, adim=.5, guc=.7, yan=0.0, oda=.25, kez=1, siddet=1.0):
        """Vurmalı dizi: "0..1..0." her harf bir adım; sayı çeşit, . sus, büyük vurgu için ardından '"""
        an = bas
        for _ in range(kez):
            i = 0; m = metin.replace("|", "").replace(" ", "")
            while i < len(m):
                if m[i] != ".":
                    vurgu = i + 1 < len(m) and m[i + 1] == "'"; s.ses(an, calgi(int(m[i]), .3, 1), siddet * guc * (1.35 if vurgu else 1), yan, oda); i += vurgu
                i += 1; an += adim
        return an

    def dizi(s, calgi, akorlar, desen, bas=0.0, adim=.5, uzun=4.0, guc=.5, yan=0.0, oda=.3, siddet=1.0, sure=None):
        """Akorları kırarak çalar. akorlar: ["D3 A3 D4 F4", ...]; desen: akor içindeki sıra numaraları."""
        for a, akor in enumerate(akorlar):
            n = [nota(x) for x in akor.split()]
            for i in range(int(round(uzun / adim))):
                q = desen[i % len(desen)]
                if q is not None: s.ses(bas + a * uzun + i * adim, calgi(n[q % len(n)] + 12 * (q // len(n)), round((sure or adim) * s.v, 3), round(guc, 2)), siddet * guc ** .7 * (1.12 if i % len(desen) == 0 else 1), yan + .12 * ((q % 3) - 1), oda)

    def bitir(s, yanki=2.0, seviye=-19.0, tiz=1.0):
        tiz *= 1.55
        x = s.kuru + (yankila(s.islak, yanki, .9, 5200, True) - s.islak); X = np.fft.rfft(x, axis=0); f = np.fft.rfftfreq(len(x), 1 / SR)
        H = 1 / np.sqrt(1 + (34 / np.maximum(f, .1)) ** 6) * (1 + (tiz - 1) * np.clip(np.log2(np.maximum(f, 1) / 2000), 0, 1.5) / 1.5) / np.sqrt(1 + (f / 14500) ** 8); x = np.fft.irfft(X * H[:, None], len(x), axis=0)
        K = np.fft.irfft(np.fft.rfft(x.mean(1)) / np.sqrt(1 + (90 / np.maximum(f, .1)) ** 2) * (1 + .6 * np.clip(np.log2(np.maximum(f, 1) / 1000), 0, 1)), len(x)); x = x * 10 ** (seviye / 20) / np.sqrt((K ** 2).mean() + 1e-12)
        esik = .55; b = np.abs(x); return np.where(b > esik, np.sign(x) * (esik + (1 - esik) * .92 * np.tanh((b - esik) / (1 - esik))), x)
