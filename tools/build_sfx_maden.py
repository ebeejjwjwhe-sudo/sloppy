# DEV MADENI'nin sesleri:  python -X utf8 tools/build_sfx_maden.py [ad...]   Kanallar build_sfx3.py'den gelir (8-bit; kayit yok).
import sys
from multiprocessing import Pool

import build_sfx as base
from build_sfx3 import crush, lfsr, pulse, run, tri


def mix(*parts):
    return base.mix(*[(buf, at, 1.0) for buf, at in parts])


def muffle(buf, cut=.06):
    """Iki kutuplu basit alcak geciren suzgec: ses etin icinden gelsin."""
    a = b = 0.0
    out = []
    for x in buf:
        a += (x - a) * cut
        b += (a - b) * cut
        out.append(b)
    return out


def matkap(v):
    """Etin icinde donen matkap: yumusak, bogusuk bir mirilti. Hep caldigi icin tiz ve sert OLMAZ; uclari yavas acilip kapanir, ust uste biner."""
    purr = [(i * .02, 112 if i % 2 else 126) for i in range(18)]
    return muffle(mix((tri(purr, .34, [(0, 0), (.09, .8), (.24, .8), (.34, 0)]), 0), (tri([(0, 63), (.34, 60)], .34, [(0, 0), (.1, .4), (.24, .4), (.34, 0)]), 0), (lfsr([(0, 700), (.34, 640)], .34, [(0, 0), (.1, .1), (.24, .1), (.34, 0)]), 0)))


def kesildi(v):
    """KESIM: metal cit-sak, sonra koca et parcasi pes bir darbeyle kopar."""
    return mix((pulse([(0, 3900), (.012, 3100)], .014, .125, [(0, 1), (.014, 0)]), 0), (lfsr([(0, 15000), (.02, 9000)], .022, [(0, 1), (.022, 0)], True), .04), (pulse([(0, 2900), (.02, 2300)], .024, .125, [(0, 1), (.024, 0)]), .04), (tri([(0, 210), (.16, 52)], .22), .07), (lfsr([(0, 3600), (.1, 700)], .13, [(0, .7), (.13, 0)]), .07))


def pit(v):
    """Parcadan bir dis firlar: agizdan cikan mantar. Oyun her diste yarim perde cikar."""
    return mix((tri([(0, 300), (.05, 900)], .06), 0), (pulse([(0, 880), (.05, 1320)], .07, .25, [(0, .5), (.07, 0)]), .012))


def buyuk(v):
    """Koca kesim: iki vuruslu teneke fanfar."""
    return mix((run([60, 67, 72], .055, .5, .1), 0), (run([72, 76, 79, 84], .05, .25, .34), .17), (lfsr([(0, 9000), (.3, 5000)], .34, [(0, .5), (.34, 0)], True), .17))


def kalp(v):
    """Dev uyaniyor: dum-DUM. Kucuk hoparlorde de duyulsun diye ustunde ince bir harmonik var."""
    return mix((tri([(0, 122), (.1, 44)], .15), 0), (pulse([(0, 230), (.07, 150)], .07, .5, [(0, .16), (.07, 0)]), 0), (tri([(0, 138), (.14, 40)], .21), .19), (pulse([(0, 260), (.08, 160)], .08, .5, [(0, .25), (.08, 0)]), .19))


def hapsu(v):
    """HAPSU: kisa es, sonra pes destekli tek 'PSU!'; ic cekisi oyunda bir saniye once uyandi calar."""
    return crush(mix((pulse([(0, 420), (.05, 640)], .06, .25, [(0, .2), (.06, .5)]), 0), (lfsr([(0, 14000), (.06, 9000), (.3, 3000), (.55, 900)], .58, [(0, 1), (.12, .85), (.58, 0)]), .09), (pulse([(0, 760), (.1, 420), (.5, 110)], .5, .5, [(0, .9), (.2, .5), (.5, 0)], .04, 18), .09), (tri([(0, 120), (.3, 42)], .45), .09)))


def kirildi(v):
    return mix((lfsr([(0, 5200), (.14, 700)], .17, [(0, 1), (.05, .7), (.17, 0)]), 0), (tri([(0, 210), (.12, 70)], .13), 0), (run([76, 83], .03, .25, .05), .03))


def tas(v):
    """Kirilmayan sey: tok ve donuk."""
    return mix((pulse([(0, 420), (.05, 380)], .09, .125, [(0, .8), (.09, 0)]), 0), (lfsr([(0, 12000), (.05, 9000)], .05, [(0, .4), (.05, 0)], True), 0))


def uyandi(v):
    """Agiz uyanir: inen esneme, titreyen dip."""
    return crush(mix((pulse([(0, 150), (.35, 260), (1.0, 62)], 1.05, .5, [(0, .2), (.3, 1), (.8, .7), (1.05, 0)], .05, 9), 0), (lfsr([(0, 300), (.5, 900), (1.0, 200)], 1.0, [(0, .1), (.4, .5), (1.0, 0)]), .05)))


def firlat(v):
    """Kurdan ya da dis firlar."""
    return crush(mix((lfsr([(0, 6000), (.09, 1500)], .11, [(0, .9), (.11, 0)]), 0), (pulse([(0, 180), (.05, 90)], .07, .5), 0)))


def asansor(v):
    return mix((run([64, 71], .08, .5, .12), 0), (lfsr([(0, 700), (.4, 1500)], .45, [(0, .15), (.2, .4), (.45, 0)], True), .06))


def gulle(v):
    """Koca top harekete gecer."""
    return mix(*[(lfsr([(0, 700), (.09, 250)], .1, [(0, 1), (.1, 0)]), n * .11) for n in range(6)], (tri([(0, 60), (.3, 85), (.7, 55)], .7), 0))


def sandik(v):
    return mix((lfsr([(0, 2500), (.06, 800)], .08), 0), (run([72, 76, 79, 84, 91], .05, .25, .2), .07))


NAMES = (matkap, kesildi, pit, buyuk, kalp, hapsu, kirildi, tas, uyandi, firlat, asansor, gulle, sandik)
base.SOUNDS.update({"w3_" + f.__name__: (f, 1) for f in NAMES})

if __name__ == "__main__":
    names = ["w3_" + n for n in sys.argv[1:]] or ["w3_" + f.__name__ for f in NAMES]
    with Pool(4) as pool:
        print("\n".join(pool.map(base.render, [(n, v, base.SOUNDS[n][1]) for n in names for v in range(base.SOUNDS[n][1])])))
