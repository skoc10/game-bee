"""Ses üretiminin ortak parçaları: süzgeçler, zarflar, yankı ve dosyaya yazma."""
import os, zlib
import numpy as np

SR = 44100
rng = np.random.default_rng(1)


def tohumla(ad):
    """Aynı ad hep aynı sesi üretsin."""
    rng.bit_generator.state = np.random.default_rng(zlib.crc32(ad.encode())).bit_generator.state


def T(sure): return np.arange(int(sure * SR)) / SR
def gurultu(sure): return rng.standard_normal(int(sure * SR))
def son(sure, hiz): return np.exp(-T(sure) * hiz)
def rast(a, b): return float(rng.uniform(a, b))
def hz(m): return 440.0 * 2 ** ((m - 69) / 12)


def kenar(x, giris=.003, cikis=.012):
    """Başta ve sonda çıt sesi olmasın."""
    x = np.array(x, float); a = min(len(x), int(giris * SR)); b = min(len(x), int(cikis * SR))
    if a: x[:a] = (x[:a].T * np.sin(np.linspace(0, np.pi / 2, a)) ** 2).T
    if b: x[-b:] = (x[-b:].T * np.cos(np.linspace(0, np.pi / 2, b)) ** 2).T
    return x


def egri(sure, *noktalar):
    """egri(1, (0, 0), (.1, 1), (1, 0)): zaman noktaları arasında yumuşak geçiş."""
    t = T(sure); z, d = zip(*noktalar); return np.interp(t, z, d)


def suz(x, alt=None, ust=None, egim=2):
    """Bandın dışını kısar: alt'ın altı ve ust'ün üstü."""
    n = len(x); X = np.fft.rfft(x, n + 2048, axis=0); f = np.maximum(np.fft.rfftfreq(n + 2048, 1 / SR), 1e-3); H = np.ones(len(f))
    if alt: H = H / np.sqrt(1 + (alt / f) ** (2 * egim))
    if ust: H = H / np.sqrt(1 + (f / ust) ** (2 * egim))
    return np.fft.irfft(X * (H if x.ndim == 1 else H[:, None]), n + 2048, axis=0)[:n]


def supur(x, merkez, genis=.5, pencere=1024):
    """Zamanla kayan bant süzgeci. merkez: 0..1 -> Hz, genis: oktav cinsinden yarı genişlik."""
    atla = pencere // 4; n = len(x); d = np.concatenate([np.zeros(pencere), x, np.zeros(pencere)]); kare = 1 + (len(d) - pencere) // atla
    w = np.hanning(pencere + 1)[:-1]; ix = np.arange(pencere)[None, :] + atla * np.arange(kare)[:, None]
    X = np.fft.rfft(d[ix] * w, axis=1); f = np.maximum(np.fft.rfftfreq(pencere, 1 / SR), 20.0)
    u = np.clip((atla * np.arange(kare) - pencere / 2) / n, 0, 1)
    m = np.array([merkez(a) for a in u])[:, None]; g = np.array([genis(a) if callable(genis) else genis for a in u])[:, None]
    Y = np.fft.irfft(X * np.exp(-.5 * (np.log2(f[None, :] / m) / g) ** 2), axis=1) * w; c = np.zeros(len(d))
    for i in range(kare): c[i * atla:i * atla + pencere] += Y[i]
    return c[pencere:pencere + n] / 1.5


def cinla(sure, frekanslar, gucler, sonmeler, egilme=0.0):
    """Çınlayan cisim: her biri kendi hızıyla sönen sinüsler."""
    t = T(sure); c = np.zeros(len(t))
    for f, g, s in zip(frekanslar, gucler, sonmeler): c += g * np.sin(2 * np.pi * f * (t + egilme * np.exp(-t * 30) / 30) + rast(0, 6.28)) * np.exp(-t * s)
    return c


def cit(sure=.004, alt=1500):
    """Kısacık çıt: çarpma ve kırılma sesinin ilk anı."""
    return suz(gurultu(.03), alt, 9000) * son(.03, 1 / sure)


def kay(sure, f0, f1, hiz):
    """f0'dan f1'e hızla inen (ya da çıkan) sinüs: davul derisi, patlama, damla."""
    t = T(sure); return np.sin(2 * np.pi * np.cumsum(f1 + (f0 - f1) * np.exp(-t * hiz)) / SR)


def koy(hedef, an, x, guc=1.0):
    """x'i hedefin 'an' saniyesine ekler, taşan kısmı atar."""
    i = int(an * SR); n = min(len(x), len(hedef) - i)
    if n > 0: hedef[i:i + n] += x[:n] * guc
    return hedef


def koy_dongu(hedef, an, x, guc=1.0):
    """Döngülü sese ekler: taşan kısım başa sarar."""
    np.add.at(hedef, (int(an * SR) + np.arange(len(x))) % len(hedef), x * guc); return hedef


def dongu(sure, tayf):
    """Başı sonuna eklenen gürültü. tayf: Hz dizisi -> genlik."""
    n = int(sure * SR); f = np.fft.rfftfreq(n, 1 / SR); X = tayf(f) * np.exp(1j * rng.uniform(0, 2 * np.pi, len(f))); X[0] = 0; X[f > 16000] = 0
    x = np.fft.irfft(X, n); return x / (np.abs(x).max() + 1e-9)


def tepe(f, merkez, genis): return np.exp(-.5 * (np.log2(np.maximum(f, 1) / merkez) / genis) ** 2)


_oda = {}
def oda_izi(sure, ust=6000):
    """Yankı izi: tizler baslardan önce söner, iki kulağa ayrı gelir."""
    if (sure, ust) in _oda: return _oda[(sure, ust)]
    r = np.random.default_rng(77); n = int(sure * SR); t = np.arange(n) / SR; iz = np.zeros((n, 2))
    for alt, ub, oran, g in ((90, 400, 1.0, 1.0), (400, 1600, .85, .9), (1600, 4000, .6, .6), (4000, ust * 1.5, .38, .35)):
        iz += g * suz(r.standard_normal((n, 2)), alt, min(ub, ust), 2) * np.exp(-6.9 * t / (sure * oran))[:, None]
    iz *= np.minimum(1, t / .012)[:, None] ** 2
    for gec, g in ((.011, .9), (.017, .7), (.023, .6), (.031, .5), (.043, .4)): iz[int(gec * SR), int(gec * 1e4) % 2] += g * 6
    _oda[(sure, ust)] = iz / np.sqrt((iz ** 2).sum(0)).max(); return _oda[(sure, ust)]


def yankila(x, sure=1.2, karisim=.25, ust=6000, dongulu=False):
    """Tek ya da çift kanallı sesi odaya koyar; dongulu ise kuyruk başa sarar."""
    s = x if x.ndim == 2 else np.stack([x, x], 1); iz = oda_izi(sure, ust); n = len(s) if dongulu else len(s) + len(iz)
    if dongulu and len(iz) > n: iz = iz[:n]
    y = np.fft.irfft(np.fft.rfft(s, n, axis=0) * np.fft.rfft(iz, n, axis=0), n, axis=0); k = np.zeros((n, 2)); k[:len(s)] = s
    return k + y * karisim


def tablo(genlikler, fazlar=None):
    """Harmoniklerin genliğinden tek devirlik dalga."""
    X = np.zeros(1025, complex); g = np.asarray(genlikler, float)[:1000]; X[1:len(g) + 1] = g * np.exp(1j * (np.zeros(len(g)) if fazlar is None else fazlar)) * -1j
    return np.fft.irfft(X, 2048) * 1024


def oku(dalga, f):
    """Dalgayı, zamanla değişen f (Hz) dizisiyle çalar."""
    faz = np.cumsum(f) / SR; return np.interp((faz % 1) * 2048, np.arange(2049), np.append(dalga, dalga[0]))


EK = 8192       # OGG son örnekleri bozar: döngülerin sonuna başlarından bu kadar eklenir, Ses.gd eki atlar


def yaz(klasor, ad, x, tepe_=.8, dongulu=False):
    """Kısa sesleri tek kanallı WAV, döngüleri ve müziği OGG olarak yazar."""
    import aud
    x = np.asarray(x, float); x = x - x.mean(0); x = x * (tepe_ / (np.abs(x).max() + 1e-9)); ogg = dongulu or x.ndim == 2
    if x.ndim == 1: x = x[:, None]
    if dongulu:                                             # Godot döngü biterken 256 örnek boyunca eki kısarak başa ekler: baş da aynı oranda açılmalı
        x = np.concatenate([x, x[:EK]]); x[:256] *= (np.arange(256) / 256)[:, None]
    elif not ogg: x = kenar(x, .001, .01)
    yol = os.path.join(klasor, ad + (".ogg" if ogg else ".wav")); s = aud.Sound.buffer(np.ascontiguousarray(x, np.float32), SR)
    if ogg: s.write(yol, SR, x.shape[1], aud.FORMAT_S16, aud.CONTAINER_OGG, aud.CODEC_VORBIS, 144000, 4096)
    else: s.write(yol, SR, 1, aud.FORMAT_S16, aud.CONTAINER_WAV, aud.CODEC_PCM, 0, 4096)
    r = np.sqrt((x ** 2).mean()); print(f"SES {ad:16s} {len(x) / SR:6.2f} sn  tepe {np.abs(x).max():.2f}  ort {20 * np.log10(r + 1e-9):6.1f} dB", flush=True)
