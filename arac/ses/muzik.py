"""Oyunun müzikleri. Hepsi aynı ana temadan (TEMA_A, TEMA_B) beslenir; çöl parçaları Hicaz dizisinde,
boss'lar 9/8'lik aksak ölçüdedir. Her parça döngülüdür: sonu başına bağlanır."""
from calgi import *

TEMA_A = "D5:1.5 E5:.5 F5:1 A5:1 | G5:1.5 F5:.5 E5:2 | F5:1.5 G5:.5 A5:1 C6:1 | A5:3 -:1 | Bb5:1.5 A5:.5 G5:1 D5:1 | A5:1.5 G5:.5 F5:2 | G5:1 F5:.5 E5:.5 C#5:1 E5:1 | D5:4"
TEMA_B = "D6:2 C6:1 Bb5:1 | A5:2 F5:2 | Bb5:1.5 A5:.5 G5:1 Bb5:1 | A5:3 F5:.5 G5:.5 | D6:1.5 E6:.5 F6:1 D6:1 | E6:1.5 D6:.5 C6:2 | C#6:2 A5:1 B5:.5 C#6:.5 | A5:4"
TEMA_HICAZ = "D4:1.5 Eb4:.5 F#4:1 A4:1 | G4:1.5 F#4:.5 Eb4:2 | F#4:1.5 G4:.5 A4:1 C5:1 | A4:3 -:1 | Bb4:1.5 A4:.5 G4:1 D4:1 | A4:1.5 G4:.5 F#4:2 | G4:1 F#4:.5 Eb4:.5 C4:1 Eb4:1 | D4:4"
AKOR = {"Dm": "D3 A3 D4 F4", "C": "C3 G3 C4 E4", "F": "F2 C3 A3 F4", "Am": "A2 E3 C4 E4", "Gm": "G2 D3 Bb3 G4", "A": "A2 E3 C#4 G4", "Bb": "Bb2 F3 D4 F4", "D": "D3 A3 D4 F#4", "Eb": "Eb3 G3 Bb3 Eb4", "Cm": "C3 G3 C4 Eb4",
        "G": "G2 D3 B3 G4", "Bm": "B2 F#3 B3 F#4", "Em": "E3 G3 B3 E4", "Asus": "A2 E3 A3 D4", "D7": "D3 A3 C4 F#4", "Ab": "Ab2 Eb3 C4 Ab4", "F#m": "F#2 C#3 A3 F#4"}
A_AKOR = "Dm C F Am Gm Dm A Dm".split(); B_AKOR = "Bb F Gm Dm Bb C A A".split()
PARCALAR = {}


def parca(is_): PARCALAR["muzik_" + is_.__name__] = is_; return is_
def ac(akorlar): return [AKOR[a] for a in akorlar]


def yastik(p, calgi, akorlar, bas=0, uzun=4.0, guc=.4, oda=.4, siddet=1.0, kes=0):
    """Her akoru boydan boya tutar."""
    for i, a in enumerate(akorlar):
        for q, ad in enumerate(AKOR[a].split()[kes:]): p.ses(bas + i * uzun, calgi(nota(ad), round(uzun * .98 * p.v, 3), guc), siddet * guc ** .7, .5 * ((q % 2) * 2 - 1), oda)


def kokler(p, akorlar, desen, bas=0, uzun=4.0, guc=.6, siddet=1.0, calgi=bas, alt=0):
    """Bas: desen = [(vuruş, süre, aralık), …]"""
    for i, a in enumerate(akorlar):
        k = nota(AKOR[a].split()[0]); k = k - 12 if k >= 48 + alt else k
        for v, s, ar in desen: p.ses(bas_an(bas, i, uzun, v), calgi(k + ar, round(s * p.v, 3), guc), siddet * guc ** .7, 0, .12)


def bas_an(bas_, i, uzun, v): return bas_ + i * uzun + v


@parca
def menu():
    p = Parca(76, 96)
    for b, ak in ((0, A_AKOR), (32, A_AKOR), (64, B_AKOR)): p.dizi(arp, ac(ak), [0, 1, 2, 3, 4, 3, 2, 1], b, .5, 4, .45, -.1, .4, .8, 1.5); kokler(p, ak, [(0, 4, 0)], b, 4, .5, .55 if b else .35)
    yastik(p, yayli, A_AKOR, 0, 4, .25, .5, .45); yastik(p, yayli, A_AKOR, 32, 4, .35, .5, .6); yastik(p, yayli, B_AKOR, 64, 4, .42, .5, .7)
    p.yaz(flut, TEMA_A, 0, .55, -.15, .45, 0, .97, 1, .95); p.yaz(yayli, TEMA_A, 32, .55, .1, .45, 0, 1.0, 1, 1.15); p.yaz(celesta, TEMA_A, 32, .4, .35, .5, 12, 1, 1, .30)
    p.yaz(yayli, TEMA_B, 64, .6, 0, .45, 0, 1, 1, 1.15); p.yaz(bakir, TEMA_B, 64, .42, -.25, .5, -12, 1, 1, .85); p.yaz(koro, "D4+F4+Bb4:4 C4+F4+A4:4 D4+G4+Bb4:4 D4+F4+A4:4 D4+F4+Bb4:4 E4+G4+C5:4 E4+A4+C#5:8", 64, .35, 0, .6, 0, 1, 1, .5)
    for a in (28, 60, 92): p.ses(a, zil(1, 4 * p.v, 1), .22, 0, .4)
    for i in range(24): p.ses(i * 4 + 2.5, celesta(nota("D6 A5 F6 E6 Bb5 A5 C#6 D6".split()[i % 8]), 1, .3), .18, .5, .7)
    return p.bitir(2.6, -20)


@parca
def meydan():
    p = Parca(80, 96, .006)
    for b in range(0, 96, 8): p.ses(b, yayli(nota("D2"), 7.8 * p.v, .3), .55, -.2, .4); p.ses(b, yayli(nota("A2"), 7.8 * p.v, .25), .42, .2, .4); p.ses(b + 4, koro_u(nota("D3"), 3.8 * p.v, .25), .30, 0, .7)
    R = "D3:1 A3:.5 Bb3:.5 A3:1 F#3:.5 G3:.5 | A3:1.5 G3:.5 F#3:.5 Eb3:.5 D3:1 | D3:1 F#3:.5 G3:.5 A3:.5 Bb3:.5 A3:.5 G3:.5 | F#3:1 Eb3:1 D3:2"
    for b in (0, 16, 48, 64, 80): p.yaz(ud, R, b, .55, .22, .3, 0, 1.2, 1, .75)
    p.yaz(ney, "A4:2 Bb4:.5 A4:.5 G4:1 | F#4:1.5 G4:.5 A4:2 | G4:1 F#4:.5 Eb4:.5 F#4:1 Eb4:1 | D4:3 -:1", 16, .5, -.2, .55, 0, 1, 1, .95)
    p.yaz(ney, "D5:2 C5:.5 Bb4:.5 A4:1 | Bb4:1 A4:1 G4:2 | A4:1 G4:.5 F#4:.5 Eb4:1 F#4:1 | D4:3 -:1", 32, .55, -.2, .55, 0, 1, 1, .95)
    p.yaz(bakir, TEMA_HICAZ, 48, .35, .1, .55, 0, 1, 1, .85); yastik(p, yayli, "D Cm D D Gm D Cm D".split(), 48, 4, .3, .5, .55, 1); p.yaz(ney, "D5:3 Eb5:.5 D5:.5 | C5:1.5 Bb4:.5 A4:2 | Bb4:.5 A4:.5 G4:1 F#4:1 G4:.5 A4:.5 | D4:4", 80, .5, -.2, .55, 0, 1, 1, .85)
    for b in range(8, 92, 4): p.vur(def_, "01.10.1.", b, .5, .42 if b < 48 else .5, .3, .3)
    for b in range(48, 80, 4): p.vur(davul, "0.....0.", b, .5, .40, 0, .3); p.vur(salla, "0.1.0.1.", b, .5, .45, -.4, .2)
    for i, (a, m) in enumerate(((6.5, "A5"), (14, "D6"), (22.5, "F#5"), (30, "A5"), (39, "Bb5"), (47, "D6"), (71, "F#6"), (87, "D6"))): p.ses(a, celesta(nota(m), 1, .3), .22, .5 * (-1) ** i, .8)
    return p.bitir(2.8, -21)


ARI = "A5:.25 Bb5:.25 A5:.25 G#5:.25 A5:.25 Bb5:.25 B5:.25 Bb5:.25 A5:.25 G#5:.25 G5:.25 G#5:.25 A5:.25 Bb5:.25 A5:.25 G#5:.25"      # arıların kıvrılan nağmesi


@parca
def dovus():
    p = Parca(140, 96, .003)
    r1 = "D2:.5! D2:.5 D3:.5 D2:.5! Eb3:.5 D2:.5 D3:.5! D2:.5"; r2 = "D2:.5! D2:.5 F#3:.5 D2:.5! G3:.5 F#3:.5 Eb3:.5! D3:.5"
    for i in range(24):
        ko = 0 if i < 8 or i >= 16 else {"Dm": 0, "C": -2, "F": 3, "Am": -5, "Gm": 5, "A": -5}[A_AKOR[i - 8]]
        if 8 <= i < 16: m = "D2:.5! D2:.5 D3:.5 D2:.5! A2:.5 D2:.5 D3:.5! A2:.5"
        else: m = r2 if i % 4 == 3 else r1
        p.yaz(yayli_sert, m, i * 4, .62, -.15, .22, ko + (12 if ko < -4 else 0), .9, 1, 1.05); p.yaz(bas, m, i * 4, .5, 0, .08, ko + (12 if ko < -4 else 0), .8, 1, .55)
        p.vur(davul, "0'..0..0." if i % 4 != 3 else "0'..0.000'", i * 4, .5, .95, 0, .28); p.vur(davul, "..1...1." if i >= 4 else "......1.", i * 4, .5, .6, .3, .3); p.vur(def_, "1.12101." if i % 2 else "0112.112", i * 4, .5, .42, -.35, .2); p.vur(salla, "0101010101010101", i * 4, .25, .26, .45, .1)
    p.yaz(bakir, "D4+A4:.5! -:3.5 | -:4 | D4+A4:.5! -:1 Eb4+Bb4:.5! -:2 | D4+A4:1.5! -:2.5", 0, .75, .15, .35, 0, 1, 1, .8)
    p.yaz(bakir, "D4:1 Eb4:.5 F#4:.5 G4:1 A4:1 | Bb4:1.5 A4:.5 G4:1 F#4:1 | G4:1 F#4:.5 Eb4:.5 F#4:1 Eb4:1 | D4:3 -:1", 16, .72, .15, .35, 0, .95, 1, 1.05); p.yaz(yayli, "D5:1 Eb5:.5 F#5:.5 G5:1 A5:1 | Bb5:1.5 A5:.5 G5:1 F#5:1 | G5:1 F#5:.5 Eb5:.5 F#5:1 Eb5:1 | D5:3 -:1", 16, .5, -.1, .35, 0, 1, 1, .6)
    p.yaz(yayli_sert, ARI, 12, .5, -.3, .3, 0, .9, 1, .5)
    p.yaz(yayli, TEMA_A, 32, .7, -.1, .35, 0, 1, 1, 1.1); p.yaz(bakir, TEMA_A, 32, .62, .2, .35, -12, .96, 1, .95); yastik(p, titrek, A_AKOR, 32, 4, .4, .35, .42, 1)
    U = "D4:.5 D4:.25 Eb4:.25 F#4:.5 G4:.5 A4:.5 G4:.25 F#4:.25 G4:.5 F#4:.5 | Eb4:.5 F#4:.25 Eb4:.25 D4:.5 C4:.5 D4:1 A3:.5 C4:.5"
    p.yaz(ud, U, 64, .75, .2, .25, 0, 1.1, 3, 1.15); p.yaz(klarnet, U, 72, .6, -.25, .3, 12, .9, 2, .6)
    p.yaz(titrek, "D4+A4:4 Eb4+Bb4:4 F#4+C5:4 G4+D5:2 A4+Eb5:2", 80, .55, 0, .35, 12, 1, 1, .7); p.yaz(bakir, "D3+A3:4 Eb3+Bb3:4 D3+A3+D4:3 -:1 Eb3+Bb3+Eb4:2 A2+E3+A3:2", 80, .7, 0, .35, 0, .95, 1, .8); p.yaz(yayli_sert, ARI, 88, .55, -.3, .3, 0, .9, 1, .5); p.yaz(yayli_sert, ARI, 92, .6, .3, .3, 1, .9, 1, .55)
    for a in (0, 32, 64): p.ses(a, zil(0, 1, 1), .6, .1, .4)
    for a in (28, 60, 92): p.ses(a, zil(1, 4 * p.v, 1), .5, 0, .3)
    return p.bitir(1.6, -18.5, 1.1)


@parca
def boss():
    p = Parca(330, 288, .003)                                                                    # vuruş = sekizlik, ölçü 9/8 (2+2+2+3)
    r1 = "D3:1! D3:1 Eb3:1! D3:1 F#3:1! G3:1 A3:1! G3:1 F#3:1"; r2 = "D3:1! D3:1 C3:1! D3:1 Eb3:1! F#3:1 G3:1! F#3:1 Eb3:1"
    for i in range(32):
        b = i * 9; ko = 0 if i < 16 or i >= 24 else [5, 5, -2, -2, 5, -2, 0, 0][i - 16]
        p.yaz(yayli_sert, r2 if i % 2 else r1, b, .65, -.2, .22, ko, .9, 1, 1.0); p.yaz(bas, "D2:2! D2:2 D2:2! D2:3!", b, .6, 0, .08, ko, .8, 1, .85)
        p.vur(davul, "0'.1.0.1.1" if i % 4 != 3 else "0'.1.0.0'0'0'", b, 1, .95, 0, .28); p.vur(def_, "0121012131"[:9] if i >= 4 else "0.1.0.1.3", b, 1, .45, -.35, .2); p.vur(salla, "010101011", b, 1, .36, .45, .1)
    M1 = "A4:2 Bb4:2 A4:2 G4:1 F#4:1 G4:1 | A4:6 -:3 | G4:2 A4:2 G4:2 F#4:1 Eb4:1 F#4:1 | D4:6 -:3"; M2 = "D5:2 C5:2 Bb4:2 A4:1 Bb4:1 C5:1 | Bb4:2 A4:2 G4:2 A4:3 | G4:2 F#4:2 Eb4:2 F#4:1 G4:1 A4:1 | D4:6 -:3"
    p.yaz(klarnet, M1 + "|" + M2, 36, .75, .2, .3, 0, .92, 1, 1.1); p.yaz(ud, M1 + "|" + M2, 36, .7, -.2, .3, 0, 1, 1, .8); p.yaz(zilofon, "D6:9 -:9 F#6:2 D6:2 Eb6:2 D6:3 -:9 A6:9 G6:9 F#6:2 G6:2 A6:2 F#6:3 D6:9", 36, .5, .5, .5, 0, 1, 1, .35)
    p.yaz(bakir, "D4+A4:2! -:2 Eb4+Bb4:2! D4+A4:3! | -:9 | D4+A4:2! -:2 Eb4+Bb4:2! F#4+C5:3! | D4+A4+D5:6! -:3", 108, .85, .1, .35, 0, .9, 1, .9); p.yaz(bakir, "D3+A3:6! -:3", 0, .8, 0, .4, 0, 1, 2, .7)
    p.yaz(koro, "G3+Bb3+D4+G4:18 F3+C4+Eb4+A4:18 G3+Bb3+D4+Bb4:9 F3+C4+F4+A4:9 F#3+A3+D4+A4:18", 144, .6, 0, .5, 0, 1, 1, .95); p.yaz(yayli_sert, "G5:1 A5:1 Bb5:1 A5:1 G5:1 F5:1 G5:1 D5:1 F5:1", 144, .55, -.3, .3, 0, .9, 2, .6); p.yaz(yayli_sert, "F5:1 G5:1 A5:1 G5:1 F5:1 Eb5:1 F5:1 C5:1 Eb5:1", 162, .55, -.3, .3, 0, .9, 2, .6)
    p.yaz(titrek, "D5+G5:9 C5+F5:9 D5+F#5:9 D5+A5:9", 180, .55, -.2, .35, 0, 1, 1, .6)
    p.yaz(bakir, M1 + "|" + M2, 216, .85, .1, .35, 0, .95, 1, 1.05); p.yaz(yayli, M1 + "|" + M2, 216, .65, -.1, .35, 12, 1, 1, .85); p.yaz(koro, "D4+A4:18 C4+G4:9 D4+F#4:9 D4+G4+Bb4:9 G4+Bb4:9 C4+Eb4:9 D4+F#4+A4:9", 216, .5, 0, .5, 0, 1, 1, .7)
    for a in (0, 36, 108, 144, 216): p.ses(a, zil(0, 1, 1), .6, .1, .4)
    for a in (27, 99, 135, 207, 279): p.ses(a, zil(1, 9 * p.v, 1), .5, 0, .3)
    return p.bitir(1.6, -18.5, 1.1)


@parca
def kamp():
    p = Parca(96, 96, .006); ak = "F Dm Bb C F Am Bb F".split(); a2 = "Dm Am Bb F Gm C F F".split()
    for b, a in ((0, ak), (32, a2), (64, ak)): p.dizi(ud, ac(a), [0, 2, 3, 2, 1, 2, 3, 2], b, .5, 4, .5, .25, .25, .7, .8); kokler(p, a, [(0, 1.5, 0), (2, 1.5, 7)], b, 4, .55, .75, pizz)
    for b in range(0, 96, 4): p.vur(def_, "0.1.0.12", b, .5, .36, -.3, .25); p.vur(salla, ".0.0.0.0", b, .5, .32, .4, .2)
    M = "A5:1 C6:.5 A5:.5 G5:1 F5:1 | A5:1.5 G5:.5 F5:1 D5:1 | D5:.5 F5:.5 Bb5:1 A5:1 G5:1 | G5:3 -:1 | A5:1 C6:.5 A5:.5 G5:1 F5:1 | E5:.5 F5:.5 G5:1 A5:2 | Bb5:1 A5:.5 G5:.5 F5:1 G5:1 | F5:3 -:1"
    p.yaz(flut, M, 0, .55, -.15, .35, 0, .95, 1, .9); p.yaz(klarnet, "F4:2 A4:1 D5:1 | C5:1.5 B4:.5 C5:2 | D5:1 C5:.5 Bb4:.5 A4:1 Bb4:1 | A4:3 -:1 | Bb4:1 A4:.5 G4:.5 Bb4:1 D5:1 | C5:1.5 Bb4:.5 G4:1 E4:1 | F4:4 | -:4", 32, .5, .2, .35, 0, .95, 1, .95)
    p.yaz(yayli, "A3+C4+F4:4 A3+D4+F4:4 Bb3+D4+F4:4 G3+C4+E4:4 A3+C4+F4:4 A3+C4+E4:4 Bb3+D4+G4:4 A3+C4+F4:4", 64, .3, 0, .45, 0, 1, 1, .55); p.yaz(flut, M, 64, .55, -.15, .35, 0, .95, 1, .85); p.yaz(marimba, M, 64, .45, .3, .3, -12, 1, 1, .7)
    p.yaz(marimba, "-:.5 C5:.5 A4:.5 C5:.5 -:.5 C5:.5 A4:.5 C5:.5", 32, .35, .35, .3, 0, 1, 8, .32)
    return p.bitir(1.5, -21)


@parca
def magara():
    p = Parca(60, 72, .02)
    for i, a in enumerate(("D3+A3+F4", "Bb2+F3+D4", "G2+D3+Bb3", "A2+E3+A3", "D3+A3+F4", "F3+C4+A4", "Eb3+Bb3+G4", "D3+A3+Eb4", "A2+E3+C#4")): p.yaz(koro_u, a + ":8", i * 8, .35, 0, .8, 0, 1, 1, .75); p.ses(i * 8, yayli(nota("D2" if i not in (3, 8) else "A1"), 7.9, .2), .6, 0, .5); p.ses(i * 8 + 4, timpani(nota("D2"), 1, .5), .28, 0, .7)
    r = np.random.default_rng(12); perde = "D5 F5 A5 C6 D6 E5 G5 Bb5 F6 Eb6".split()
    for i in range(34):
        a = i * 2.1 + r.uniform(-.4, .5); m = nota(perde[int(r.integers(0, 10))]); y = r.uniform(-.7, .7)
        for k in range(3): p.ses(a + .62 * k, celesta(m, 1, .4), .30 * .45 ** k, y * (-1) ** k, .75)
    for a in (11, 29.5, 46, 63): p.vur(tokmak, "0.12", a, .33, .28, .5, .9); 
    p.yaz(klarnet, "-:2 D4:1.5 F4:.5 E4:2 C#4:2 | -:6 A3:1 C4:1 D4:4", 32, .35, -.3, .7, 0, 1, 1, .5); p.yaz(ney, "A4:3 G4:1 F4:2 E4:2 D4:4", 56, .35, .3, .75, 0, 1, 1, .5)
    return p.bitir(3.6, -23, .85)


@parca
def ucus():
    p = Parca(342, 288, .004); a1 = "F F Bb Bb C C F F Dm Dm Bb Bb Gm C F F".split(); a2 = "Dm Dm C C Bb Bb F F Gm Gm Dm Dm Eb Eb C C".split()                  # 6/8, vuruş = sekizlik
    M = "C5:3 F5:3 | A5:3 G5:2 F5:1 | D6:3 C6:2 Bb5:1 | Bb5:3 F5:3 | G5:3 A5:2 Bb5:1 | C6:4 Bb5:1 G5:1 | A5:6 | -:3 C5:3 | F5:3 A5:3 | D6:4 C6:2 | Bb5:3 A5:2 G5:1 | F5:3 D5:3 | G5:2 A5:1 Bb5:2 D6:1 | C6:3 E5:2 G5:1 | F5:6 | -:6"
    for b, a in ((0, a1), (96, a2), (192, a1)): p.dizi(yayli_sert, ac(a), [1, 2, 3, 5, 3, 2], b, 1, 6, .5, -.2, .3, .75, .9); p.dizi(arp, ac(a), [0, 2, 3, 6, 3, 2], b, 1, 6, .45, .25, .35, .65, 2); kokler(p, a, [(0, 2.8, 0), (3, 2.8, 7)], b, 6, .55, .8); yastik(p, yayli, a, b, 6, .35, .45, .45, 1)
    p.yaz(bakir, M, 0, .6, .1, .4, -12, .97, 1, 1.05); p.yaz(yayli, M, 192, .65, -.1, .4, 0, 1, 1, 1.1); p.yaz(bakir, M, 192, .6, .2, .4, -12, .97, 1, .9); yastik(p, koro, a1, 192, 6, .4, .5, .5, 1)
    p.yaz(flut, "A5:3 D6:3 | F6:4 E6:1 D6:1 | E6:3 G5:3 | C6:6 | D6:3 C6:2 Bb5:1 | F5:3 Bb5:3 | A5:6 | -:6 | Bb5:3 D6:3 | G6:4 F6:2 | F6:3 D6:3 | A5:6 | G5:3 Bb5:3 | Eb6:4 D6:2 | C6:6 | E6:3 G6:3", 96, .6, -.2, .4, 0, .97, 1, .95)
    for i in range(48): p.vur(davul, "0..0.." if i % 8 != 7 else "0..000", i * 6, 1, .5 if i < 32 else .75, 0, .3); p.vur(salla, "011011", i * 6, 1, .35, .4, .15)
    for a in (0, 96, 192): p.ses(a, zil(0, 1, 1), .45, .1, .4)
    for a in (84, 180, 276): p.ses(a, zil(1, 12 * p.v, 1), .4, 0, .3)
    return p.bitir(2.2, -19.5)


@parca
def karakol():
    p = Parca(116, 96, .005); ak = "Gm Gm Cm Cm D7 D7 Gm Gm Eb Eb Ab Ab D7 D7 Gm Gm".split()                                                    # 3/4
    M = "G4:1 Bb4:.5 A4:.5 G4:1 | D5:2 C#5:1 | C5:1 Eb5:.5 D5:.5 C5:1 | G4:3 | F#4:1 A4:.5 G4:.5 F#4:1 | C5:2 Bb4:1 | Bb4:1 A4:.5 G4:.5 F#4:.5 A4:.5 | G4:3 | Bb4:1 G4:1 Eb5:1 | D5:2 Bb4:1 | C5:1 Ab4:1 Eb5:1 | C5:3 | A4:.5 Bb4:.5 C5:1 A4:1 | F#4:1 G4:1 A4:1 | G4:3 | -:3"
    for b in (0, 48):
        kokler(p, ak, [(0, 1, 0)], b, 3, .65, .95, pizz)
        for i, a in enumerate(ak):
            for v in (1, 2):
                for q, ad in enumerate(AKOR[a].split()[1:]): p.ses(b + i * 3 + v, pizz(nota(ad), .4, .4), .42, .4 * (q - 1), .3)
        p.vur(def_, "0.2.1." * 16, b, .5, .32, -.35, .3); p.vur(tokmak, "..1.0." * 16, b, .5, .20, .4, .4)
    p.yaz(klarnet, M, 0, .6, .1, .4, 0, .92, 1, 1.0); p.yaz(marimba, M, 48, .6, .2, .35, 0, 1, 1, .95); p.yaz(klarnet, M, 48, .5, -.2, .4, -12, .92, 1, .75); yastik(p, yayli, ak, 48, 3, .28, .5, .5, 1)
    for i, a in enumerate((9, 21, 33, 57, 69, 81, 93)): p.ses(a, celesta(nota("D6 G5 Bb5 F#6 G6 C6 D6".split()[i]), 1, .4), .28, .6 * (-1) ** i, .7)
    return p.bitir(1.8, -21)


@parca
def maden():
    p = Parca(108, 96, .004); r1 = "D2:1! -:.5 F2:.5 G2:1! A2:.5 C3:.5"; r2 = "D2:1! -:.5 D2:.5 C3:.5 A2:.5 G2:.5 F2:.5"
    for i in range(24):
        ko = [0, 0, 5, 0, 0, 0, 7, 0][i % 8] if 8 <= i < 16 else 0; b = i * 4; p.yaz(bas, r2 if i % 2 else r1, b, .7, 0, .1, ko, .9, 1, 1.05); p.yaz(pizz, r2 if i % 2 else r1, b, .5, -.2, .2, ko + 12, 1, 1, .5)
        p.vur(ors, "..0...1." if i % 4 != 3 else "..0..01.", b, .5, .62, .3, .4); p.vur(davul, "0..00...", b, .5, .72, 0, .25); p.vur(tokmak, "1.121.121.121.12", b, .25, .22, -.45, .25)
    M = "D4:.5 F4:.5 G4:.5 A4:.5 -:.5 A4:.5 G4:1 | F4:.5 G4:.5 F4:.5 D4:.5 C4:1 D4:1 | D4:.5 F4:.5 G4:.5 A4:.5 -:.5 C5:.5 A4:1 | G4:.5 A4:.5 G4:.5 F4:.5 D4:2"; N = "G4:.5 Bb4:.5 D5:1 C5:.5 Bb4:.5 A4:1 | A4:.5 G4:.5 F4:.5 G4:.5 A4:2 | A4:.5 C#5:.5 E5:1 D5:.5 C#5:.5 A4:1 | D5:3 -:1"
    p.yaz(klarnet, M, 16, .7, .1, .3, 0, .85, 1, 1.05); p.yaz(klarnet, M + "|" + N, 32, .7, .1, .3, 0, .85, 1, 1.05); p.yaz(marimba, M + "|" + N, 32, .55, -.3, .3, 12, 1, 1, .5)
    p.yaz(koro_o, "D3+A3:1.5 -:.5 F3+C4:1 G3+D4:1 | D3+A3:3 -:1 | D3+A3:1.5 -:.5 F3+C4:1 G3+D4:1 | C3+G3:2 D3+A3:2", 64, .6, 0, .4, 0, .95, 2, 1.0); p.yaz(bakir, "-:4 | D4:.5! F4:.5 D4:3 | -:4 | C4:1! D4:3!", 64, .7, .2, .4, 0, .9, 2, .7)
    return p.bitir(1.8, -20)


@parca
def firtina():
    p = Parca(372, 288, .004); ak = "Dm Dm Eb Eb Dm Dm Cm Cm".split()                                                                       # 6/8
    for i in range(48):
        b = i * 6; a = ak[(i // 2 * 2 // 2) % 8] if i < 32 else "Dm Bb Gm A".split()[(i - 32) // 4]; n = nota(AKOR[a].split()[0]) % 12 + 60; ucuncu = 3 if a in ("Dm", "Cm", "Gm") else 4
        for k, ar in enumerate((0, ucuncu, 7, 12, 7, ucuncu)): p.ses(b + k, yayli_sert(n + ar, round(.9 * p.v, 3), .55), .66 * (1.25 if k % 3 == 0 else 1), -.25, .3); p.ses(b + k, yayli_sert(n + ar - 12, round(.9 * p.v, 3), .5), .5, .25, .3)
        p.yaz(bas, "D2:2.8! D2:2.8!", b, .65, 0, .1, (n - 62) if n - 62 > -4 else n - 50, .9, 1, .9); p.vur(davul, ("0'..0.1", "0'.10.1", "0'..0.1", "0'11000'")[i % 4], b, 1, .85, 0, .3); p.vur(salla, "011011", b, 1, .42, .4, .15)
    p.yaz(ney, "-:12 A5:9 G5:3 | Bb5:6 A5:3 G5:3 | F5:9 -:3 | D5:6 F5:6 | A5:9 C6:3 | Bb5:6 G5:6 | A5:12 | -:12", 0, .65, -.2, .5, 0, .98, 1, 1.0); p.yaz(bakir, "D4:6 F4:3 A4:3 | G4:9 F4:3 | Eb4:6 G4:6 | F4:12 | D4:6 A4:6 | Bb4:9 A4:3 | G4:6 Eb4:6 | D4:12", 96, .7, .15, .4, 0, .97, 1, 1.0)
    p.yaz(yayli, "D5:6 F5:3 A5:3 | A5:6 D5:6 | F5:9 G5:3 | F5:6 D5:6 | Bb5:6 A5:3 G5:3 | D6:12 | C#6:6 A5:6 | E5:6 G5:3 C#5:3", 192, .7, -.1, .4, 0, 1, 1, 1.1); p.yaz(koro, "D4+F4+A4:24 D4+F4+Bb4:24 D4+G4+Bb4:24 C#4+E4+A4:24", 192, .5, 0, .5, 0, 1, 1, .8)
    for a in (0, 96, 192): p.ses(a, zil(0, 1, 1), .55, .1, .4)
    for a in (84, 180, 276): p.ses(a, zil(1, 12 * p.v, 1), .5, 0, .3)
    return p.bitir(1.9, -19)


@parca
def kovan():
    p = Parca(66, 64, .01)
    for i, a in enumerate(("D3+A3+D4", "D3+Ab3+Eb4", "C3+G3+Eb4", "D3+A3+C4", "Bb2+F3+D4", "G2+D3+Bb3", "Eb3+Bb3+G4", "A2+E3+C#4")): p.yaz(koro_u, a + ":8", i * 8, .4, 0, .7, 0, 1, 1, .8); p.yaz(titrek, "D2+A2:8" if i != 7 else "A1+E2:8", i * 8, .35, 0, .4, 0, 1, 1, .75)
    for i in range(16): p.ses(i * 4, timpani(nota("D2"), 1, .6), .5, 0, .4); p.ses(i * 4 + .75, timpani(nota("D2"), 1, .5), .34, 0, .4)
    p.yaz(celesta, "D5:3 E5:1 F5:2 A5:2 | G5:3 F5:1 E5:4 | F5:3 G5:1 A5:2 C6:2 | A5:8 | Bb5:3 A5:1 G5:2 D5:2 | A5:3 G5:1 F5:4 | G5:2 F5:1 E5:1 C#5:2 E5:2 | D5:8", 0, .45, .3, .6, 0, 1, 1, .62)
    p.yaz(klarnet, "-:4 D3:2 Eb3:2 | -:4 C3:2 D3:2", 0, .5, -.3, .5, 0, 1, 2, .7); p.yaz(yayli, "F4:4 E4:4 | D4:4 C#4:4 | D4:6 F4:2 | E4:8", 32, .4, -.2, .5, 12, 1, 1, .6)
    for a in (14, 30, 46, 62): p.ses(a, zil(1, 2 * p.v, 1), .25, 0, .5)
    return p.bitir(3.0, -22, .9)


@parca
def kralice():
    p = Parca(152, 160, .003); r = "D3:.5! D3:.5 Eb3:.5 D3:.5! F3:.5 D3:.5 Ab3:.5! G3:.5"; r3 = "D3:.5! D3:.5 Eb3:.5 D3:.5! F3:.5 Eb3:.5 C3:.5! C#3:.5"
    for i in range(40):
        b = i * 4; bol = i // 8; ko = {"Dm": 0, "C": -2, "F": 3, "Am": -5, "Gm": 5, "A": -5, "Bb": -4}[(A_AKOR if bol == 1 else B_AKOR)[i % 8]] if bol in (1, 4) else 0
        m = (r3 if i % 4 == 3 else r) if bol not in (1, 4) else "D3:.5! D3:.25 D3:.25 A3:.5 D3:.5! D3:.5 A3:.5 D4:.5! A3:.5"
        if bol != 3: p.yaz(yayli_sert, m, b, .7, -.2, .22, ko, .9, 1, .95); p.yaz(bas, m, b, .6, 0, .08, ko - 12 if ko > -4 else ko, .8, 1, .65)
        p.vur(davul, ("0'..0..0." if i % 4 != 3 else "0'.000'.00'") if bol != 3 else "0'...0...", b, .5, 1.0, 0, .3); p.vur(davul, "..1.1.1." if bol in (1, 2, 4) else "..1...1.", b, .5, .6, .3, .3); p.vur(salla, "0101010101010101", b, .25, .26, .45, .1)
    p.yaz(koro, "D4+F4+A4:1! -:1.5 Eb4+G4+Bb4:1! -:.5 | D4+F4+A4:3 -:1 | D4+F4+A4:1! -:1.5 F4+Ab4+D5:1! -:.5 | Eb4+G4+Bb4:2 C#4+E4+A4:2", 0, .8, 0, .4, 0, .95, 2, 1.0); p.yaz(bakir, "D3+A3+D4:1! -:1.5 Eb3+Bb3+Eb4:1! -:.5 | D3+A3+D4:3 -:1 | D3+A3+D4:1! -:1.5 F3+Ab3+D4:1! -:.5 | Eb3+Bb3+Eb4:2 C#3+A3+E4:2", 0, .85, .1, .35, 0, .95, 2, .75)
    p.yaz(bakir, TEMA_A, 32, .85, .1, .35, -12, .97, 1, 1.1); p.yaz(yayli, TEMA_A, 32, .7, -.1, .35, 0, 1, 1, 1.0); yastik(p, koro, A_AKOR, 32, 4, .5, .45, .6, 1)
    p.yaz(bakir, "D4:1.5! Eb4:1.5! F4:1! | Ab4:1.5! G4:1.5! F4:1 | D4:1.5! Eb4:1.5! C4:1! | D4:4", 64, .85, .1, .35, 0, .92, 2, 1.0); p.yaz(yayli_sert, ARI, 64, .6, -.3, .3, 0, .9, 8, .5); p.yaz(koro, "D4+F4:4 F4+Ab4:4 Eb4+G4:4 D4+F4:4", 64, .55, 0, .45, 0, 1, 2, .75)
    p.yaz(koro, "D4+A4:4 Eb4+Bb4:4 F4+C5:4 F#4+C#5:4 G4+D5:4 Ab4+Eb5:4 A4+E5:4 A4+C#5+G5:4", 96, .6, 0, .5, 0, 1, 1, 1.0); p.yaz(titrek, "D5:4 Eb5:4 F5:4 F#5:4 G5:4 Ab5:4 A5:4 Bb5:2 C#6:2", 96, .6, -.2, .4, 0, 1, 1, .8); p.yaz(celesta, "D5:1.5 E5:.5 F5:1 A5:1 | G5:1.5 F5:.5 E5:2 | F5:1.5 G5:.5 A5:1 C6:1 | A5:4", 96, .5, .4, .6, 0, 1, 1, .6)
    for i in range(8): p.ses(96 + i * 4, timpani(nota("D2") + i, 1, .8), .7, 0, .35); p.ses(98 + i * 4, timpani(nota("D2") + i, 1, .8), .55, 0, .35)
    p.yaz(yayli, TEMA_B, 128, .8, -.1, .35, 0, 1, 1, 1.05); p.yaz(bakir, TEMA_B, 128, .85, .1, .35, -12, .97, 1, 1.05); yastik(p, koro, B_AKOR, 128, 4, .6, .45, .75, 1)
    for a in (0, 32, 64, 128): p.ses(a, zil(0, 1, 1), .65, .1, .4)
    for a in (28, 60, 92, 124, 156): p.ses(a, zil(1, 4 * p.v, 1), .55, 0, .3)
    return p.bitir(1.9, -18, 1.1)


@parca
def son():
    p = Parca(72, 96, .008); a1 = "D A D Bm G D A D".split(); a2 = "G D Em Bm G A D D".split()
    M = "D5:1.5 E5:.5 F#5:1 A5:1 | G5:1.5 F#5:.5 E5:2 | F#5:1.5 G5:.5 A5:1 C#6:1 | D6:3 -:1 | B5:1.5 A5:.5 G5:1 D5:1 | A5:1.5 G5:.5 F#5:2 | G5:1 F#5:.5 E5:.5 C#5:1 E5:1 | D5:4"
    N = "D6:2 B5:1 G5:1 | A5:2 F#5:2 | G5:1.5 A5:.5 B5:1 E6:1 | D6:3 C#6:.5 B5:.5 | B5:1.5 A5:.5 G5:1 B5:1 | A5:1 B5:.5 C#6:.5 E6:2 | D6:4 | -:4"
    for b, a in ((0, a1), (32, a2), (64, a1)): p.dizi(arp, ac(a), [0, 1, 2, 3, 4, 3, 2, 1], b, .5, 4, .5, -.1, .4, .85, 1.5); kokler(p, a, [(0, 3.8, 0)], b, 4, .5, .6); yastik(p, yayli, a, b, 4, .3 if b == 0 else .42, .5, .55)
    p.yaz(celesta, M, 0, .5, .2, .5, 0, 1, 1, .55); p.yaz(flut, M, 0, .5, -.15, .45, 0, .97, 1, .75); p.yaz(yayli, N, 32, .6, 0, .45, 0, 1, 1, 1.15); p.yaz(bakir, N, 32, .45, .2, .5, -12, 1, 1, .7)
    p.yaz(yayli, M, 64, .7, 0, .45, 0, 1, 1, 1.2); p.yaz(bakir, M, 64, .6, .2, .5, -12, .97, 1, .95); yastik(p, koro, a1, 64, 4, .45, .5, .7, 1); p.yaz(flut, "F#5:2 A5:2 | C#6:4 | A5:2 F#5:2 | F#5:4 | G5:2 B5:2 | F#5:4 | E5:4 | F#5:4", 64, .5, -.3, .45, 12, 1, 1, .4)
    for i in range(8): p.ses(64 + i * 4, timpani(nota("D2" if a1[i] in ("D", "Bm") else "A2" if a1[i] == "A" else "G2"), 1, .6), .4, 0, .4)
    for a in (28, 60): p.ses(a, zil(1, 4 * p.v, 1), .35, 0, .4)
    for a in (32, 64): p.ses(a, zil(0, 1, 1), .35, .1, .5)
    return p.bitir(2.8, -20)


@parca
def zafer():
    """Boss yenilince: kısa, tek sefer."""
    p = Parca(120, 20, .003); p.yaz(bakir, "D4+A4:.5! D4+A4:.25 D4+A4:.25 F4+Bb4:1! C4+G4+C5:1! | D4+F#4+A4+D5:4!", 0, .85, .1, .4, 0, .95, 1, 1.0); p.yaz(yayli, "D5:1 F5:1 G5:1 | A5:1.5 G5:.5 F#5:2", 0, .7, -.1, .4, 0, 1, 1, .9); yastik(p, koro, ["D"], 3, 5, .55, .5, .8)
    p.dizi(arp, ["D3 A3 D4 F#4 A4 D5"], [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11], 3, .125, 1.5, .6, .2, .5, .7, 3); p.yaz(zilofon, "D6:.5 F#6:.5 A6:1 D7:2", 3.5, .5, .4, .6, 0, 1, 1, .4)
    for a, g in ((0, .9), (1, .7), (2, .7), (3, 1.0)): p.ses(a, davul(0, 1, 1), g, 0, .3)
    p.ses(3, zil(0, 1, 1), .6, 0, .4); x = p.bitir(2.0, -18); x[-int(1.5 * SR):] *= np.linspace(1, 0, int(1.5 * SR))[:, None] ** 2; return x
