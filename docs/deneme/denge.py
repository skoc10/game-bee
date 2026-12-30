"""Arı Oyunu başlangıç denge değerleri: seviye, dövüş süresi, para, malzeme benzetimi.
Oyun kodu değildir; plandaki tabloların tutarlı olup olmadığını sınar."""
import math, random, sys
random.seed(7)

LV_TAVAN = 20
xp_gerek = lambda lv: 50 + 35 * (lv - 1)
can      = lambda lv: 100 + 10 * (lv - 1)
carpan   = lambda lv: 1 + 0.06 * (lv - 1)
KILIC_ART = 0.15
TABAN_DPS = 25.0        # ikiz kılıç: 1,2 sn'de 10 hasarlık 3 vuruş
VURMA_ORANI = 0.45      # boss dövüşünde oyuncunun gerçekten vurduğu zaman payı
olcek = lambda b: 1 + 0.25 * (b - 1)
polcek = lambda b: 1 + 0.10 * (b - 1)   # para daha yavaş büyür

DUSMAN = {              # can, hasar, xp, para
 "normal":    (30,  8, 10,  2),
 "igneci":    (22,  9, 14,  3),
 "akinci":    (25, 10, 12,  3),
 "tombul":    (90, 18, 25,  6),
 "sov_kilic": (80, 16, 35, 10),
 "sov_mizrak":(70, 20, 40, 10),
}
DUSME = {               # malzeme: olasılık (tam sayı kısmı kesin düşer)
 "normal":    {"igne": .5, "balmumu": .5},
 "igneci":    {"igne": 1.0},
 "akinci":    {"igne": .5, "balmumu": .3},
 "tombul":    {"balmumu": 2.0},
 "sov_kilic": {"demir": .5},
 "sov_mizrak":{"demir": .5, "igne": .5},
}
BOLUM = {
 1: dict(ad="Kum Meydanı",     d=dict(normal=29, igneci=4, sov_mizrak=1),                               boss=("Para Arısı kaçar", 1500, 20, 80, 40),                                sandik=2, sp=15, yerden={}),
 2: dict(ad="Mağara",          d=dict(normal=18, igneci=8, tombul=3),                                  boss=("Kömür Arısı", 1600, 25, 180, 60),  sandik=4, sp=20, yerden={"komur": 20}),
 3: dict(ad="Karakol",         d=dict(normal=14, akinci=12, igneci=6, sov_kilic=4),                    boss=("Para Arısı",  2400, 32, 260, 200), sandik=3, sp=25, yerden={"bal": 9}),
 4: dict(ad="Maden",           d=dict(normal=12, igneci=8, tombul=6, sov_kilic=7, sov_mizrak=3),       boss=("Demir Arı",   3200, 38, 340, 100), sandik=6, sp=30, yerden={"demir": 10, "komur": 10, "bal": 9}),
 5: dict(ad="Fırtına Vadisi",  d=dict(normal=10, akinci=10, igneci=6, tombul=5, sov_kilic=6, sov_mizrak=6), boss=("Kum Arısı", 4200, 42, 420, 120), sandik=4, sp=35, yerden={}),
 6: dict(ad="Dev Kovan",       d=dict(normal=12, igneci=8, tombul=6, sov_kilic=10, sov_mizrak=10),     boss=("Kraliçe Arı", 7500, 48, 0, 0),     sandik=3, sp=40, yerden={"bal": 6}),
}
GELISTIRME = {1: 40, 2: 80, 3: 140, 4: 220, 5: 340}      # bölüm b sonunda/öncesinde +b
# (bölüm, ad, para, malzeme)  -> o bölümün bitişinde üretilebilir olmalı
TARIF = [
 (1, "Ayak Bıçağı",  20, {"igne": 8,  "balmumu": 8}),
 (2, "Mızrak",       40, {"igne": 12, "komur": 6}),
 (2, "Kor Kılıcı",   80, {"komur": 10, "balmumu": 8}),
 (3, "Altın Kılıç",  80, {"bal": 5, "igne": 6}),
 (4, "Demir Kılıç",  80, {"demir": 10, "komur": 5}),
 (4, "Bal Kılıcı",   80, {"bal": 6}),
 (5, "Cam Kılıç",   80, {"demir": 4, "balmumu": 10}),
]
# her bölümde önerilen tüketim alışverişi (para)
SARF = {1: ("2 nektar", 24), 2: ("3 nektar", 36), 3: ("yay + 20 ok + 2 nektar", 90+20+24),
        4: ("4 bopçu + 3 nektar", 60+36), 5: ("20 ok + 2 bopçu + 3 nektar", 20+30+36), 6: ("4 bopçu + 20 ok + 4 nektar", 60+20+48)}

def seviye(lv, xp):
    while lv < LV_TAVAN and xp >= xp_gerek(lv):
        xp -= xp_gerek(lv); lv += 1
    return lv, xp

def ilerleme():
    lv, xp, para_top, harcama = 1, 0.0, 0.0, 0
    out = []
    for b, B in BOLUM.items():
        o = olcek(b); lv0 = lv; gelir = 0
        for ad, n in B["d"].items():
            xp += n * DUSMAN[ad][2] * o; gelir += n * DUSMAN[ad][3] * polcek(b)
        gelir += B["sandik"] * B["sp"]
        lvb, xpb = seviye(lv, xp)
        kilic = b - 1                               # boss'a girerken kılıç +(b-1)
        dps = TABAN_DPS * carpan(lvb) * (1 + KILIC_ART * kilic)
        boss = B["boss"]
        sure = boss[1] / (dps * VURMA_ORANI) if boss else None
        vurus = can(lvb) / boss[2] if boss else None
        if boss: xp += boss[3]; gelir += boss[4]
        lv, xp = seviye(lv, xp)
        ort = (lv0 + lv) / 2
        n_can = DUSMAN["normal"][0] * o; s_can = DUSMAN["sov_kilic"][0] * o
        v = 10 * carpan(round(ort)) * (1 + KILIC_ART * kilic)
        gider = SARF[b][1] + (GELISTIRME[b] if b <= 5 else 0) + sum(p for (tb, _, p, _) in TARIF if tb == b)
        para_top += gelir; harcama += gider
        out.append(dict(b=b, ad=B["ad"], lv0=lv0, lvb=lvb, lv=lv, normal=math.ceil(n_can/v), sov=math.ceil(s_can/v),
                        olum=can(round(ort))/(DUSMAN["normal"][1]*o), sure=sure, vurus=vurus,
                        gelir=round(gelir), gider=gider, kalan=round(para_top - harcama)))
    return out

def dusur(p):
    t = int(p); return t + (random.random() < p - t)

def malzeme(n=20000):
    basari = {t[1]: 0 for t in TARIF}
    for _ in range(n):
        s = dict(igne=0, balmumu=0, komur=0, bal=0, demir=0)
        for b, B in BOLUM.items():
            for ad, adet in B["d"].items():
                for _ in range(adet):
                    for m, p in DUSME[ad].items(): s[m] += dusur(p)
            for m, a in B["yerden"].items(): s[m] += a
            for tb, ad, _, g in TARIF:
                if tb == b and all(s[m] >= k for m, k in g.items()):
                    basari[ad] += 1
                    for m, k in g.items(): s[m] -= k
    return {k: v / n for k, v in basari.items()}

if __name__ == "__main__":
    print(f"{'bölüm':<17}{'Lv':>8}{'boss Lv':>9}{'normal':>8}{'şövalye':>9}{'ölüm':>7}{'boss sn':>9}{'boss vuruş':>12}{'gelir':>7}{'gider':>7}{'kalan':>7}")
    for r in ilerleme():
        print(f"{r['b']} {r['ad']:<15}{str(r['lv0'])+'-'+str(r['lv']):>8}{r['lvb']:>9}{r['normal']:>8}{r['sov']:>9}{r['olum']:>7.1f}"
              f"{(f'{r['sure']:.0f}' if r['sure'] else '-'):>9}{(f'{r['vurus']:.1f}' if r['vurus'] else '-'):>12}{r['gelir']:>7}{r['gider']:>7}{r['kalan']:>7}")
    print("\nek arı kesmeden üretebilenlerin oranı:")
    for k, v in malzeme().items(): print(f"  {k:<13}{v:6.1%}")
