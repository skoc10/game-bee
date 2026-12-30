"""Ses efektleri. Her işlev bir ses üretir; adının sonunda sayı olanlar aynı sesin çeşitleridir."""
from temel import *

SESLER = {}      # ad -> (işlev, tepe, döngü mü)


def ses(ad, tepe_=.8, cesit=0, dongulu=False):
    def ek(is_):
        for i in range(max(1, cesit)): SESLER[ad if not cesit else f"{ad}_{i + 1}"] = (is_, i, tepe_, dongulu)
        return is_
    return ek


# --- yardımcılar

def hisirti(sure, f0, f1, f2, genis=.6, doruk=.4):
    """Havayı yaran şey: bandı f0 -> f1 -> f2 diye kayan gürültü."""
    g = supur(gurultu(sure), lambda u: f0 * (f1 / f0) ** (u / doruk) if u < doruk else f1 * (f2 / f1) ** ((u - doruk) / (1 - doruk)), genis)
    u = np.linspace(0, 1, len(g)); return g * np.where(u < doruk, (u / doruk) ** 1.6, (1 - (u - doruk) / (1 - doruk)) ** 1.8)


def kum_tanesi(sure, sonme, alt=900, ust=4200): return suz(gurultu(sure), alt, ust) * son(sure, sonme)
def gum(sure, f0, f1, hiz, sonme): return kay(sure, f0, f1, hiz) * son(sure, sonme)


SESLI = {"a": (760, 1250, 2600), "e": (500, 1850, 2550), "i": (310, 2250, 3000), "o": (480, 860, 2450), "u": (330, 760, 2300), "ı": (380, 1350, 2400), "ö": (420, 1450, 2250)}


def agizdan(sure, f, sesli, basi=None, kisik=.03, zarf=None, puruz=0.0):
    """Gırtlak ve ağız: harmonikler, ağzın o anki biçimine göre güçlenir. f: Hz dizisi."""
    n = int(sure * SR); t = T(sure); F = np.array(SESLI[sesli], float)[:, None] * np.ones(n); m = np.clip(t / .045, 0, 1)
    if basi is not None: F = np.array(basi, float)[:, None] * (1 - m) + F * m
    faz = 2 * np.pi * np.cumsum(f) / SR; c = np.zeros(n)
    bicim = lambda fr: sum(g / (1 + ((fr - F[i]) / b) ** 2) for i, (g, b) in enumerate(((1.0, 95), (.62, 130), (.28, 190)))) + .02
    for k in range(1, 40):
        fr = k * f
        if fr.min() > 6500: break
        c += np.sin(k * faz + k * k * .13) * bicim(fr) / k ** .75 * (fr < 7500)
    if puruz: c *= 1 - puruz * (.5 + .5 * np.sin(2 * np.pi * 31 * t + 2 * np.sin(2 * np.pi * 7 * t)))
    c += kisik * suz(gurultu(sure), 900, 5000)[:n]
    return c * (zarf if zarf is not None else egri(sure, (0, 0), (.012, 1), (sure * .6, .8), (sure, 0)))


# --- kahraman

@ses("hece", .5, 7)
def hece(i):
    sesli = "aeiouıö"[i]; sure = .125 + .012 * (i % 3); t = T(sure); f = 205 * (1 + .07 * np.exp(-t * 30) - .11 * t / sure + .02 * np.sin(i * 2.1))
    basi = [(280, 900, 2200), (250, 1700, 2600), (260, 2100, 2900), (240, 700, 2200), (290, 1200, 2300), (300, 1900, 2500), (250, 1000, 2100)][i]
    c = agizdan(sure, f, sesli, basi)
    if i in (1, 4, 6): c = np.concatenate([.35 * agizdan(.035, np.full(int(.035 * SR), 205.0), "u", (250, 1000, 2200), zarf=egri(.035, (0, 0), (.01, 1), (.035, 1))), c])
    if i in (2, 5): c[:600] += .6 * cit(.003)[:600]
    return c


@ses("zipla", .45)
def zipla(i): return hisirti(.24, 320, 900, 500, .7, .35) * 1.2 + .25 * gum(.24, 150, 260, -4, 14)[:int(.24 * SR)]


@ses("kanat", .5)
def kanat(i):
    t = T(.42); return hisirti(.42, 260, 620, 340, .9, .3) * (.35 + .65 * np.abs(np.sin(2 * np.pi * 15 * t)) ** .7)


@ses("inis", .5, 2)
def inis(i): return .9 * gum(.3, 130, 58, 40, 17) + .55 * suz(gurultu(.3), 300, 2200) * son(.3, 22) + .2 * kum_tanesi(.3, 12)


@ses("dalis", .7)
def dalis(i): return hisirti(.55, 1500, 700, 240, .7, .15) + .16 * cinla(.55, [2100, 3350, 5200], [1, .6, .4], [9, 12, 16])


@ses("savur", .6, 4)
def savur(i): return hisirti(.24 + .02 * i, 420 + 60 * i, 1500 + 170 * i, 520, .55, .42) + .10 * hisirti(.24 + .02 * i, 3000, 5200, 3400, .4, .45)


@ses("siyril", .5)
def siyril(i): return hisirti(.34, 260, 1100, 300, .8, .28) + .22 * kum_tanesi(.34, 9)


@ses("firlat", .5)
def firlat(i): return hisirti(.3, 300, 900, 1500, .5, .5)


@ses("yara", .75, 3)
def yara(i):
    sure = .28; t = T(sure); f = (250 - 12 * i) * (1.18 - .5 * t / sure)
    return agizdan(sure, f, "aıe"[i], (300, 1000, 2200), .10, egri(sure, (0, 0), (.015, 1), (.12, .7), (sure, 0))) + .5 * gum(sure, 170, 70, 30, 18)


@ses("yenilgi", .7)
def yenilgi(i):
    c = np.zeros(int(2.4 * SR)); koy(c, 0, gum(.7, 120, 46, 14, 6), .9)
    for k, m in enumerate((74, 70, 67, 62, 50)): koy(c, .12 + k * .26, cinla(1.3, [hz(m) * h for h in (1, 2, 3, 4)], [1, .45, .22, .1], [2.6, 4, 6, 9]), .42)
    return c


@ses("adim", .42, 5)
def adim(i):
    c = np.zeros(int(.2 * SR)); koy(c, 0, kum_tanesi(.12, 34, 500, 2600), .8); koy(c, .045 + .006 * i, kum_tanesi(.15, 26, 1100, 4800), .6); koy(c, 0, gum(.1, 120, 70, 30, 40), .5); return c


@ses("adim_sert", .42, 4)
def adim_sert(i):
    c = np.zeros(int(.16 * SR)); koy(c, 0, gum(.12, 260 + 25 * i, 130, 50, 42), .9); koy(c, .002, cit(.006, 1200), .5); koy(c, .05, cit(.004, 1800), .22); return c


@ses("kusursuz", .55)
def kusursuz(i):
    c = np.zeros(int(1.1 * SR)); koy(c, 0, hisirti(.35, 900, 3200, 5200, .5, .8), .5)
    for k, m in enumerate((86, 90, 93, 98)): koy(c, .10 + k * .035, cinla(.9, [hz(m), hz(m) * 2.76, hz(m) * 5.4], [1, .28, .1], [5, 9, 16]), .4)
    return c


@ses("bos", .35)
def bos(i):
    c = np.zeros(int(.22 * SR)); koy(c, 0, gum(.1, 210, 170, 20, 34)); koy(c, .08, gum(.12, 170, 135, 20, 30), .9); return c


@ses("yay", .7)
def yay(i): return .8 * cinla(.5, [147, 294, 441, 590, 882], [1, .6, .4, .25, .12], [13, 17, 22, 28, 34], .3) + .8 * hisirti(.5, 2400, 1500, 700, .5, .08) + .3 * np.pad(cit(.003), (0, int(.5 * SR) - len(cit(.003))))


# --- vuruş

@ses("vurus", .85, 4)
def vurus(i):
    s = .3; c = .85 * gum(s, 230 - 14 * i, 72, 46, 18) + .8 * suz(gurultu(s), 260, 1900) * son(s, 30) + .28 * suz(gurultu(s), 2600, 8000) * son(s, 60)
    return np.tanh(1.7 * c) + .12 * cinla(s, [2700 + 240 * i, 4150, 6100], [1, .6, .3], [30, 38, 46])


@ses("vurus_agir", .95, 2)
def vurus_agir(i):
    s = .55; c = 1.1 * gum(s, 190, 48, 24, 9) + .9 * suz(gurultu(s), 160, 1400) * son(s, 16) + .3 * suz(gurultu(s), 2400, 8000) * son(s, 42)
    return np.tanh(2.2 * c) + .15 * cinla(s, [1900 + 160 * i, 3100, 4700], [1, .7, .4], [16, 20, 26])


@ses("kalkan", .8, 3)
def kalkan(i):
    f = np.array([1180, 1710, 2590, 3480, 4650, 6100]) * (1 + .05 * i); return cinla(.6, f, [.8, 1, .75, .55, .35, .2], [11, 12, 15, 18, 24, 30]) + .9 * np.pad(cit(.004, 900), (0, int(.6 * SR) - int(.03 * SR))) + .5 * gum(.6, 320, 180, 40, 34)


@ses("kalkan_acil", .85)
def kalkan_acil(i):
    c = np.zeros(int(1.0 * SR)); koy(c, 0, kalkan(0), .9)
    for k in range(7): koy(c, .10 + .11 * k * (1 - .055 * k), cinla(.3, np.array([1450, 2350, 3700]) * (1 + .03 * k), [1, .7, .4], [20, 24, 30]), .5 * .78 ** k)
    return c


@ses("metal", .75, 2)
def metal(i): return cinla(1.1, np.array([410, 873, 1390, 2110, 3040, 4400]) * (1 + .09 * i), [1, .9, .8, .5, .3, .2], [5, 6, 8, 11, 16, 24]) + .7 * np.pad(cit(.005, 700), (0, int(1.1 * SR) - int(.03 * SR)))


@ses("saplan", .6, 2)
def saplan(i): return .9 * gum(.35, 300, 120, 60, 26) + .5 * np.pad(cit(.004, 1500), (0, int(.35 * SR) - int(.03 * SR))) + .22 * cinla(.35, [830 + 60 * i, 1660, 2510], [1, .5, .3], [12, 15, 20]) * (1 + .4 * np.sin(2 * np.pi * 34 * T(.35)))


@ses("cam", .6)
def cam(i): return .7 * cinla(.9, [2093, 3520, 4186, 5920, 7040], [1, .7, .6, .35, .25], [7, 9, 10, 14, 18]) + .5 * hisirti(.9, 2200, 5200, 3000, .5, .15)


@ses("bop", 1.0, 3)
def bop(i):
    s = .95; c = np.tanh(2.6 * (1.2 * gum(s, 430 - 40 * i, 62, 26, 7.5) + .8 * suz(gurultu(s), 120, 1500) * son(s, 13) + .5 * suz(gurultu(s), 1500, 7000) * son(s, 26)))
    for k in range(16): koy(c, .10 + rast(0, .55), gum(.05, rast(700, 1500), rast(300, 500), 90, 80), rast(.12, .34))
    return c


@ses("isirik", .8)
def isirik(i):
    c = np.zeros(int(.3 * SR)); koy(c, 0, cit(.003, 900)); koy(c, .035, cit(.006, 700), 1.2); koy(c, .035, gum(.14, 520, 190, 60, 30), .8); koy(c, .06, suz(gurultu(.18), 700, 3600) * son(.18, 26), .4); return c


# --- arılar

@ses("vizilti", .5, 0, True)
def vizilti(i):
    return dongu(3.0, lambda f: sum(np.exp(-.5 * ((f - 196 * k) / (1.6 + 1.1 * k)) ** 2) / k ** .85 * (1 + 1.2 * tepe(np.array([196.0 * k]), 900, .7)[0]) for k in range(1, 22)))


@ses("vizilti_agir", .6, 0, True)
def vizilti_agir(i):
    return dongu(3.0, lambda f: sum(np.exp(-.5 * ((f - 92 * k) / (1.4 + .8 * k)) ** 2) / k ** .7 * (1 + 1.4 * tepe(np.array([92.0 * k]), 520, .7)[0]) for k in range(1, 34)))


def vizz(sure, f, parlak=.8, puruz=.25):
    """Tek seferlik vızıltı; f Hz dizisi."""
    n = int(sure * SR); f = f[:n] * (1 + .012 * np.interp(np.arange(n), np.linspace(0, n, 40), rng.standard_normal(40)))
    c = oku(tablo([1 / k ** parlak * (1 + 1.1 * tepe(np.array([200.0 * k]), 950, .7)[0]) for k in range(1, 28)]), f); return c * (1 - puruz * (.5 + .5 * np.sin(2 * np.pi * 37 * T(sure)[:n])))


@ses("uyari", .7)
def uyari(i):
    s = .42; t = T(s); return .55 * vizz(s, 250 + 330 * (t / s) ** 1.6) * egri(s, (0, 0), (.03, .8), (.3, 1), (s, 0)) + .5 * cinla(s, [1568, 3136, 4704], [1, .4, .2], [9, 13, 18])


@ses("dalis_ari", .7)
def dalis_ari(i):
    s = .6; t = T(s); return .8 * vizz(s, 230 + 260 * np.exp(-((t - .24) / .13) ** 2)) * egri(s, (0, 0), (.08, .6), (.24, 1), (s, 0)) + .5 * hisirti(s, 400, 1500, 420, .6, .42)


@ses("polen", .7, 2)
def polen(i):
    c = np.zeros(int(1.1 * SR)); koy(c, 0, suz(gurultu(.5), 180, 1300) * egri(.5, (0, 0), (.02, 1), (.5, 0)) ** 1.5, 1.0); koy(c, 0, gum(.3, 210, 80, 22, 14), .6)
    for k in range(18): koy(c, .05 + .75 * rng.beta(1.2, 2.2), cinla(.25, [rast(2400, 6200)], [1], [rast(16, 30)]), rast(.03, .11))
    return c


@ses("kukre", .95, 2)
def kukre(i):
    s = 1.7; t = T(s); f = (88 - 10 * i) * (1 + .5 * np.exp(-((t - .35) / .3) ** 2) - .25 * t / s); z = egri(s, (0, 0), (.12, .9), (.5, 1), (1.1, .7), (s, 0))
    a = agizdan(s, f, "a", (300, 700, 2200), .12, z, .6); return np.tanh(1.6 * a / np.abs(a).max()) + .5 * vizz(s, f * 2.02, .6, .6) * z / 4 + .4 * suz(gurultu(s), 300, 2200) * z * .25


# --- eşya ve arayüz

@ses("para", .5, 4)
def para(i):
    c = np.zeros(int(.7 * SR)); f = 2350 * (1 + .06 * i)
    koy(c, 0, cinla(.6, [f, f * 1.52, f * 2.42], [1, .55, .3], [13, 16, 22])); koy(c, .055, cinla(.6, [f * 1.335, f * 2.04, f * 3.2], [1, .5, .25], [9, 13, 18]), .9); return c


@ses("topla", .45, 3)
def topla(i):
    c = np.zeros(int(.4 * SR)); koy(c, 0, gum(.1, 340, 620 + 50 * i, -9, 26), .8); koy(c, .06, cinla(.32, [hz(81 + 2 * i), hz(81 + 2 * i) * 2, hz(81 + 2 * i) * 3], [1, .3, .12], [12, 18, 26]), .7); return c


@ses("para_yagmuru", .75)
def para_yagmuru(i):
    c = np.zeros(int(2.2 * SR))
    for k in range(46): koy(c, 1.5 * rng.beta(1.3, 1.8), para(int(rng.integers(0, 4))) * rast(.5, 1), rast(.14, .5))
    return c


@ses("menu_ac", .35)
def menu_ac(i): return .5 * np.pad(hisirti(.16, 900, 2600, 1800, .7, .4), (0, int(.24 * SR))) [:int(.4 * SR)] + .6 * cinla(.4, [hz(74), hz(81)], [.7, 1], [11, 9])


@ses("menu_kapat", .35)
def menu_kapat(i): return .5 * np.pad(hisirti(.16, 2400, 1500, 800, .7, .3), (0, int(.24 * SR)))[:int(.4 * SR)] + .6 * cinla(.4, [hz(74), hz(69)], [1, .8], [12, 10])


@ses("tik", .25)
def tik(i): return cinla(.09, [1350, 2700], [1, .4], [70, 90]) + .3 * np.pad(cit(.002), (0, int(.06 * SR)))


@ses("sec", .4)
def sec(i):
    c = np.zeros(int(.4 * SR)); koy(c, 0, cinla(.3, [hz(76), hz(76) * 2], [1, .3], [15, 20]), .8); koy(c, .06, cinla(.34, [hz(81), hz(81) * 2], [1, .3], [11, 16])); return c


@ses("damga", .9)
def damga(i):
    c = np.zeros(int(.9 * SR)); koy(c, 0, np.tanh(2 * gum(.5, 170, 52, 30, 12))); koy(c, 0, suz(gurultu(.2), 400, 3400) * son(.2, 34), .8); koy(c, .30, suz(gurultu(.25), 700, 2600) * egri(.25, (0, 0), (.08, 1), (.25, 0)), .22); return c


@ses("odul", .8)
def odul(i):
    c = np.zeros(int(3.0 * SR))
    for k, m in enumerate((62, 66, 69, 74, 78, 81, 86, 90, 93, 98)): koy(c, .032 * k, cinla(1.4, [hz(m) * h for h in (1, 2, 3, 4, 5)], [1, .5, .3, .16, .08], [3, 4.5, 7, 10, 14]), .22)
    for k, a in enumerate(((62, 69, 74, 78), (62, 69, 74, 81))):
        for m in a: koy(c, .34 + .26 * k, oku(tablo([1 / h ** 1.25 * (h < 14) for h in range(1, 16)]), np.full(int((.24 if k == 0 else 1.7) * SR), hz(m)) * (1 + .003 * np.sin(2 * np.pi * 5 * T(.24 if k == 0 else 1.7)))) * egri(.24 if k == 0 else 1.7, (0, 0), (.03, 1), (.2, .8), (1.7, 0)), .13)
    for k, m in enumerate((93, 98, 102)): koy(c, .62 + .09 * k, cinla(1.6, [hz(m), hz(m) * 2.76], [1, .2], [3.2, 8]), .16)
    return yankila(c, 1.4, .3).mean(1)


@ses("seviye", .75)
def seviye(i):
    c = np.zeros(int(2.2 * SR))
    for k, m in enumerate((69, 74, 78, 81, 86)): koy(c, .085 * k, cinla(1.2, [hz(m) * h for h in (1, 2, 3, 4)], [1, .5, .25, .12], [4, 6, 9, 13]), .34)
    for m in (62, 69, 74, 78): koy(c, .42, cinla(1.6, [hz(m) * h for h in (1, 2, 3)], [1, .4, .2], [2.4, 3.6, 6]), .22)
    koy(c, .40, hisirti(.6, 2500, 6500, 4500, .6, .3), .25); return yankila(c, 1.2, .3).mean(1)


@ses("flas", .85)
def flas(i):
    c = np.zeros(int(1.1 * SR)); t = T(.42); koy(c, 0, np.sin(2 * np.pi * np.cumsum(1800 + 5200 * (t / .42) ** 2) / SR) * (t / .42) ** 2 * .10); koy(c, .42, suz(gurultu(.35), 250, 7000) * son(.35, 17), .9); koy(c, .42, gum(.3, 210, 75, 30, 15), .8)
    for a in (.40, .47): koy(c, a, cit(.003, 1300), .9)
    koy(c, .55, cinla(.4, [5200, 6900], [1, .6], [14, 18]), .08); return c


@ses("makara", .4)
def makara(i):
    c = np.zeros(int(1.2 * SR))
    for k in range(26): koy(c, .04 * k + rast(0, .004), cit(.002, 1600), .7); koy(c, .04 * k, gum(.03, 420, 330, 40, 90), .35)
    return c * egri(1.2, (0, .4), (.3, 1), (.9, 1), (1.2, .2))


@ses("sandik_titre", .6)
def sandik_titre(i):
    c = np.zeros(int(.75 * SR))
    for k in range(13): koy(c, .05 * k + rast(0, .012), gum(.08, rast(230, 330), 140, 50, 48), .5 + .04 * k); koy(c, .05 * k + rast(0, .02), cinla(.12, [rast(2200, 3400), rast(3800, 5000)], [1, .5], [45, 55]), .16 + .012 * k)
    return c


@ses("sandik_ac", .75)
def sandik_ac(i):
    c = np.zeros(int(1.1 * SR)); koy(c, 0, metal(1), .4); t = T(.55); gic = oku(tablo([1 / k for k in range(1, 18)]), 95 + 60 * t / .55 + 18 * np.sin(2 * np.pi * 9 * t)); koy(c, .08, suz(gic, 500, 2600) * egri(.55, (0, 0), (.1, .7), (.45, 1), (.55, 0)), .7); koy(c, .60, gum(.4, 190, 80, 30, 14), .9); koy(c, .60, suz(gurultu(.3), 300, 2200) * son(.3, 24), .4); return c


@ses("karistir", .5, 3)
def karistir(i):
    c = np.zeros(int(.5 * SR))
    for k in range(5): koy(c, .07 * k + rast(0, .03), hisirti(.13, rast(500, 900), rast(1200, 2200), 700, .7, .4), rast(.4, .9))
    for k in range(5): koy(c, rast(0, .36), cinla(.12, [rast(1800, 4200), rast(3000, 6000)], [1, .5], [38, 50]), rast(.05, .2))
    return c


@ses("cekic", .8, 3)
def cekic(i): return cinla(1.3, np.array([1230, 1985, 2870, 3960, 5500, 7100]) * (1 + .02 * i), [.8, 1, .6, .5, .3, .2], [5, 6, 9, 12, 18, 25]) + 1.2 * np.pad(cit(.004, 800), (0, int(1.3 * SR) - int(.03 * SR))) + .8 * gum(1.3, 260, 130, 50, 30)


@ses("yaz", .3, 4)
def yaz_(i): return hisirti(.13, 1300 + 200 * i, 2700, 1700, .5, .45)


@ses("pusula", .5)
def pusula(i):
    c = np.zeros(int(1.6 * SR)); an = 0.0
    for k in range(13): koy(c, an, cinla(.08, [2900, 4700], [1, .5], [70, 90]), .5); an += .045 + .009 * k
    koy(c, an, cinla(.6, [hz(93), hz(93) * 2.76, hz(98)], [1, .2, .6], [7, 12, 8]), .8); return c


# --- ateş, bal, güç, petler

@ses("kibrit", .7)
def kibrit(i):
    c = np.zeros(int(1.3 * SR)); koy(c, 0, suz(gurultu(.22), 1800, 8000) * egri(.22, (0, .2), (.16, 1), (.22, .3)) * (1 + .5 * np.sign(np.sin(2 * np.pi * 70 * T(.22)))), .5); koy(c, .19, supur(gurultu(1.0), lambda u: 1500 * (1 - .75 * u) + 200, .9) * egri(1.0, (0, 0), (.05, 1), (.35, .5), (1.0, 0)), 1.3)
    for k in range(9): koy(c, .25 + rast(0, .7), cit(.002, 2200), rast(.08, .3))
    return c


@ses("sonme", .55)
def sonme(i): return supur(gurultu(.8), lambda u: 5200 * (1 - .8 * u) + 300, .7) * egri(.8, (0, 0), (.03, 1), (.25, .5), (.8, 0))


@ses("alev", .4, 0, True)
def alev(i):
    c = .5 * dongu(4.0, lambda f: tepe(f, 260, 1.1) + .15 * tepe(f, 2200, .9)); c *= 1 + .35 * np.sin(2 * np.pi * .5 * np.arange(len(c)) / SR) * np.sin(2 * np.pi * 1.25 * np.arange(len(c)) / SR + 1)
    for k in range(38): koy_dongu(c, rast(0, 4), cit(rast(.0015, .005), rast(700, 2600)), rast(.1, .8) ** 2)
    return c


@ses("guc", .9)
def guc(i):
    c = np.zeros(int(1.6 * SR)); koy(c, 0, np.tanh(2 * gum(1.2, 150, 42, 9, 4))); koy(c, 0, hisirti(1.2, 300, 2400, 600, .9, .22), .9)
    for m in (62, 69, 74, 81): koy(c, .02, cinla(1.5, [hz(m) * h for h in (1, 2, 3)], [1, .5, .3], [3, 4, 6]), .16)
    return c


@ses("bal", .7, 2)
def bal(i):
    c = np.zeros(int(.8 * SR)); koy(c, 0, suz(gurultu(.4), 160, 900) * egri(.4, (0, 0), (.03, 1), (.4, 0)), .9)
    for k in range(7): koy(c, .02 + .085 * k + rast(0, .03), gum(.13, rast(130, 210), rast(330, 560), -8, 20), rast(.25, .6))
    return c


@ses("pet", .5)
def pet(i):
    c = np.zeros(int(.7 * SR))
    for k, (a, f) in enumerate(((0, 1150), (.12, 1450), (.25, 1850))): t = T(.13); koy(c, a, np.sin(2 * np.pi * np.cumsum(f * (1 + .28 * np.sin(np.pi * t / .13))) / SR) * np.sin(np.pi * t / .13) ** .7 * (1 + .3 * np.sin(2 * np.pi * 55 * t)), .7)
    return c


@ses("pet_yara", .55)
def pet_yara(i):
    s = .36; t = T(s); return np.sin(2 * np.pi * np.cumsum(1500 - 800 * t / s + 70 * np.sin(2 * np.pi * 26 * t)) / SR) * egri(s, (0, 0), (.02, 1), (s, 0)) + .3 * gum(s, 200, 90, 30, 18)


@ses("cicek", .6)
def cicek(i):
    c = np.zeros(int(2.0 * SR))
    for k, m in enumerate((65, 69, 72, 76, 77, 81, 84, 89)): koy(c, .07 * k, cinla(1.4, [hz(m) * h for h in (1, 2, 3)], [1, .35, .15], [3.2, 5, 8]), .3)
    koy(c, 0, hisirti(1.0, 700, 2600, 3600, .8, .6), .25); return yankila(c, 1.2, .3).mean(1)


# --- büyük şeyler

@ses("gumbur", 1.0, 2)
def gumbur(i):
    s = 1.5; c = np.tanh(2.4 * (1.2 * gum(s, 120 - 12 * i, 34, 12, 4) + .7 * suz(gurultu(s), 50, 500) * son(s, 6)))
    for k in range(20): koy(c, .1 + 1.0 * rng.beta(1.1, 2.5), kum_tanesi(.1, 40, 400, 3000), rast(.06, .3))
    return c


@ses("patla", 1.0)
def patla(i):
    s = 2.8; c = np.tanh(2.8 * (1.3 * gum(s, 170, 30, 9, 2.6) + .9 * suz(gurultu(s), 60, 900) * son(s, 4) + .5 * suz(gurultu(s), 1200, 8000) * son(s, 9)))
    for k in range(46): f = rast(1400, 5200); koy(c, .08 + 2.0 * rng.beta(1.2, 2.2), cinla(.5, [f, f * 2.01], [1, .35], [rast(9, 16), 20]), rast(.03, .12))
    return c


@ses("catla", .9, 2)
def catla(i):
    c = np.zeros(int(.9 * SR)); an = 0.0
    for k in range(8): koy(c, an, cit(rast(.003, .009), rast(500, 1300)), rast(.5, 1.1)); koy(c, an, gum(.1, rast(260, 420), 120, 50, 38), .7); an += rast(.012, .07) * (1 + .3 * k)
    koy(c, .05, suz(gurultu(.7), 250, 2400) * son(.7, 9), .35); return c


@ses("kapi", .85)
def kapi(i):
    s = 2.6; t = T(s); c = .8 * suz(gurultu(s), 40, 260) * egri(s, (0, 0), (.2, 1), (2.0, .8), (s, 0)); g = oku(tablo([1 / k ** .8 for k in range(1, 22)]), 52 + 14 * t / s + 6 * np.sin(2 * np.pi * 3.1 * t)); c = c + .16 * suz(g, 180, 1300) * egri(s, (0, 0), (.3, 1), (2.1, .7), (s, 0)); koy(c, 0, gumbur(0)[:int(.8 * SR)], .5); koy(c, 2.05, gum(.5, 110, 42, 18, 8), .9); return c


@ses("fis", .9)
def fis(i):
    s = 3.2; t = T(s); f = 100 * np.exp(-t * .75) + 8; c = np.zeros(len(t))
    for k in range(9): koy(c, rast(0, .3), cit(rast(.002, .006), 1200), rast(.5, 1.2))
    koy(c, 0, suz(gurultu(.35), 1500, 9000) * son(.35, 12) * (np.sin(2 * np.pi * 50 * T(.35)) > 0), .7); koy(c, 0, gum(.4, 260, 90, 40, 14), .8)
    return c + .5 * oku(tablo([1, .6, .5, .3, .25, .15, .1]), f) * son(s, 1.1) + .5 * supur(gurultu(s), lambda u: 700 * (1 - u) ** 2 + 70, .8) * (1 - t / s) ** 1.5


@ses("su", .4, 0, True)
def su(i):
    c = .5 * dongu(4.0, lambda f: tepe(f, 900, 1.0) + .5 * tepe(f, 3200, .8))
    for k in range(60): koy_dongu(c, rast(0, 4), gum(.09, rast(380, 900), rast(900, 1900), -7, 34), rast(.05, .3))
    return c


@ses("ruzgar", .45, 0, True)
def ruzgar(i):
    n = int(8 * SR); u = 2 * np.pi * np.arange(n) / n; a = dongu(8, lambda f: tepe(f, 210, .8)); b = dongu(8, lambda f: tepe(f, 620, .45)); d = dongu(8, lambda f: tepe(f, 1500, .5))
    return a * (.8 + .3 * np.sin(u + 1)) + .55 * b * (.5 + .5 * np.sin(2 * u)) ** 1.5 + .22 * d * (.5 + .5 * np.sin(3 * u + 2)) ** 2


@ses("firtina", .6, 0, True)
def firtina(i):
    n = int(8 * SR); u = 2 * np.pi * np.arange(n) / n; a = dongu(8, lambda f: tepe(f, 240, .9)); b = dongu(8, lambda f: tepe(f, 760, .35)); d = dongu(8, lambda f: tepe(f, 3600, .8))
    return a * (.9 + .3 * np.sin(2 * u + 1)) + .8 * b * (.55 + .45 * np.sin(3 * u)) ** 1.5 + .35 * d * (.6 + .4 * np.sin(5 * u + 2))


@ses("damla", .35, 0, True)
def damla(i):
    c = .12 * dongu(9, lambda f: tepe(f, 120, .7)); iz = oda_izi(2.0).mean(1)
    for k in range(9):
        d = np.zeros(int(2.2 * SR)); koy(d, 0, gum(.12, rast(700, 1200), rast(1500, 2600), -14, 30)); y = np.fft.irfft(np.fft.rfft(d, 2 * len(d)) * np.fft.rfft(iz, 2 * len(d)))[:len(d)]; koy_dongu(c, k + rast(0, .8), d + .8 * y, rast(.2, .8))
    return c


@ses("ugultu", .5, 0, True)
def ugultu(i): return dongu(6.0, lambda f: sum(np.exp(-.5 * ((f - 73.4 * k) / (1 + .9 * k)) ** 2) / k for k in range(1, 14)) + .25 * tepe(f, 170, .8)) * (1 + .18 * np.sin(2 * np.pi * np.arange(int(6 * SR)) / SR / 3))


@ses("vantilator", .6, 0, True)
def vantilator(i):
    n = int(3 * SR); t = np.arange(n) / SR; return .7 * dongu(3, lambda f: tepe(f, 150, 1.0) + .3 * tepe(f, 900, .8)) * (.45 + .55 * (.5 + .5 * np.sin(2 * np.pi * 5 * t)) ** 2) + .22 * sum(np.sin(2 * np.pi * 50 * k * t) / k for k in (1, 2, 3, 4, 6))


@ses("matkap", .55, 0, True)
def matkap(i):
    n = int(1.5 * SR); t = np.arange(n) / SR; c = sum(np.sin(2 * np.pi * 140 * k * t + k * k) / k ** .9 for k in range(1, 26)) * (1 + .5 * np.sin(2 * np.pi * 28 * t))
    return .5 * np.tanh(c) + .5 * dongu(1.5, lambda f: tepe(f, 2600, .7)) * (.6 + .4 * np.sin(2 * np.pi * 56 * t))


@ses("miknatis", .6, 0, True)
def miknatis(i):
    n = int(2 * SR); t = np.arange(n) / SR; return sum(np.sin(2 * np.pi * 50 * k * t) * a for k, a in ((1, 1), (2, .8), (3, .35), (4, .5), (6, .25), (9, .14))) * (1 + .35 * np.sin(2 * np.pi * 3 * t)) + .12 * dongu(2, lambda f: tepe(f, 3400, .5)) * (.5 + .5 * np.sin(2 * np.pi * 3 * t)) ** 2


@ses("horultu", .6, 0, True)
def horultu(i):
    """Derinden gelen horultu: soluk alırken tıkırdar, verirken ıslık çalar."""
    s = 4.0; c = np.zeros(int(s * SR)); a = 1.5; t = T(a); z = np.sin(np.pi * np.clip(t / a, 0, 1)) ** .8
    koy(c, .05, suz(gurultu(a), 70, 420) * z * (.25 + .75 * np.maximum(0, np.sin(2 * np.pi * 21 * t)) ** 2), 1.0); koy(c, .05, np.tanh(3 * np.sin(2 * np.pi * 42 * t)) * z * .35 * np.maximum(0, np.sin(2 * np.pi * 21 * t)))
    b = 1.6; t = T(b); z = np.sin(np.pi * np.clip(t / b, 0, 1)); koy(c, 2.0, suz(gurultu(b), 250, 900) * z * .30 + .05 * np.sin(2 * np.pi * np.cumsum(430 + 60 * np.sin(np.pi * t / b)) / SR) * z); return c


@ses("kostebek", .95)
def kostebek(i):
    """Dev köstebeğin homurtusu: kalın bir gümbürtüyle başlar, burnundan bir ciyaklamayla biter."""
    s = 1.9; t = T(s); f = 62 + 26 * np.exp(-((t - .5) / .35) ** 2) - 12 * t / s; z = egri(s, (0, 0), (.10, .9), (.7, 1), (1.3, .6), (s, 0)); a = agizdan(s, f, "o", (300, 600, 2000), .10, z, .7)
    c = np.tanh(2.0 * a / np.abs(a).max()) + .5 * suz(gurultu(s), 60, 500) * z; b = .55; u = T(b); g = 520 + 260 * np.sin(np.pi * u / b); koy(c, 1.05, agizdan(b, g, "i", None, .05, egri(b, (0, 0), (.05, 1), (.3, .7), (b, 0)), .3), .30); return c


@ses("kokla", .5, 2)
def kokla(i): return suz(gurultu(.16), 500, 3800) * egri(.16, (0, 0), (.05, 1), (.11, .8), (.16, 0)) * (1 + .5 * np.sin(2 * np.pi * (60 + 12 * i) * T(.16)))


@ses("hapsuruk", .95)
def hapsuruk(i):
    c = np.zeros(int(1.5 * SR)); koy(c, 0, suz(gurultu(.32), 400, 3000) * egri(.32, (0, 0), (.26, 1), (.32, 0)), .5); s = 1.0; t = T(s)
    koy(c, .34, np.tanh(3 * (suz(gurultu(s), 300, 7000) * son(s, 7) + .8 * gum(s, 190, 60, 9, 6)))); koy(c, .36, agizdan(.4, 170 * np.exp(-T(.4) * 1.6), "u", (300, 1400, 2600), .1), .5); return c


@ses("ray", .55, 0, True)
def ray(i):
    c = .55 * dongu(2.0, lambda f: tepe(f, 130, .9) + .25 * tepe(f, 1300, .8))
    for a in (0, .11, .5, .61, 1.0, 1.11, 1.5, 1.61): koy_dongu(c, a, cinla(.2, [510, 1240, 2300], [1, .6, .3], [26, 34, 44]) + gum(.2, 200, 90, 40, 26), .5)
    return c


@ses("kayma", .5, 0, True)
def kayma(i):
    c = .7 * dongu(2.0, lambda f: tepe(f, 420, .9) + .5 * tepe(f, 2300, .8))
    for k in range(34): koy_dongu(c, rast(0, 2), cit(rast(.003, .008), rast(400, 1200)), rast(.15, .6))
    return c


@ses("kum_alti", .6, 0, True)
def kum_alti(i): return dongu(3.0, lambda f: tepe(f, 95, .6) + .45 * tepe(f, 700, .9)) * (1 + .3 * np.sin(2 * np.pi * np.arange(int(3 * SR)) / SR * 7))


@ses("kanat_buyuk", .5, 0, True)
def kanat_buyuk(i):
    n = int(2 * SR); t = np.arange(n) / SR; return dongu(2, lambda f: tepe(f, 330, .9) + .3 * tepe(f, 1700, .7)) * (.25 + .75 * np.abs(np.sin(np.pi * 26 * t)) ** 1.4) + .25 * dongu(2, lambda f: sum(np.exp(-.5 * ((f - 52 * k) / 1.5) ** 2) / k for k in range(1, 8)))


# --- Fırtına Vadisi

@ses("islik", .55)
def islik(i):
    s = 2.0; t = T(s); z = egri(s, (0, 0), (.5, .35), (1.45, 1), (s, 0)); c = np.zeros(len(t))
    for f0, f1, g, faz in ((620, 1500, 1.0, 0), (910, 2050, .5, 1.7), (430, 960, .6, 3.1)):      # dar boğazlardan geçen rüzgârın ıslığı
        f = f0 * (f1 / f0) ** np.clip(t / 1.5, 0, 1) * (1 + .05 * np.sin(2 * np.pi * 2.3 * t + faz)); c += g * np.sin(2 * np.pi * np.cumsum(f) / SR + 2.2 * suz(gurultu(s), 3, 60)) * (.55 + .45 * np.sin(2 * np.pi * 1.3 * t + faz))
    return .55 * c * z ** 1.6 + .9 * supur(gurultu(s), lambda u: 260 * (4.2 ** u), .8) * z


@ses("kivilcim", .6, 3)
def kivilcim(i):
    c = np.zeros(int(.34 * SR))
    for k in range(7 + 3 * i): koy(c, rast(0, .24), cit(rast(.001, .005), rast(1500, 3200)), rast(.4, 1.2))
    koy(c, 0, suz(gurultu(.2), 2600, 9000) * son(.2, 17) * (np.sin(2 * np.pi * 100 * T(.2)) > .2), .6); return c


@ses("cam_dokul", .6, 2)
def cam_dokul(i):
    c = np.zeros(int(1.1 * SR))
    for k in range(13): f = rast(1900, 5200); koy(c, rast(0, .55) ** 1.3, cinla(.35, [f, f * 1.52, f * 2.31], [1, .5, .3], [16, 22, 30]), rast(.15, .6))
    return c
