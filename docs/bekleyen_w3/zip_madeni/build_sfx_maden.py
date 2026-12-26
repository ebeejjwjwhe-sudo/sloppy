# Zip Madeni'nin sesleri:  python -X utf8 tools/build_sfx_maden.py [ad...]   Kanallar build_sfx3.py'den gelir (8-bit; kayit yok).
import sys
from multiprocessing import Pool

import build_sfx as base
from build_sfx3 import crush, lfsr, pulse, run, tri


def mix(*parts):
    return base.mix(*[(buf, at, 1.0) for buf, at in parts])


def kazma(v):
    """Kucuk metalik tik ve toprak; uc cesit."""
    k = 1 + v * .13
    return mix((lfsr([(0, 9000 * k), (.05, 2500)], .06, [(0, .8), (.06, 0)]), 0), (pulse([(0, 1500 * k), (.03, 700 * k)], .04, .125, [(0, .5), (.04, 0)]), 0))


def kirildi(v):
    return mix((lfsr([(0, 5200), (.14, 700)], .17, [(0, 1), (.05, .7), (.17, 0)]), 0), (tri([(0, 210), (.12, 70)], .13), 0), (run([76, 83], .03, .25, .05), .03))


def tas(v):
    """Kirilmayan sey: tok ve donuk."""
    return mix((pulse([(0, 420), (.05, 380)], .09, .125, [(0, .8), (.09, 0)]), 0), (lfsr([(0, 12000), (.05, 9000)], .05, [(0, .4), (.05, 0)], True), 0))


def sikistir(v):
    """Fermuar kapanir: hizlanan tirtik, sonra 'tik'."""
    parts = [(lfsr([(0, 3000 + n * 420), (.02, 2400 + n * 420)], .022, [(0, .55), (.022, 0)], True), n * (.03 - n * .0009)) for n in range(14)]
    parts.append((pulse([(0, 300), (.26, 1500)], .27, .25, [(0, .15), (.24, .55), (.27, 0)]), 0))
    parts.append((run([88, 95], .035, .5, .09), .29))
    return mix(*parts)


def acildi(v):
    """Zip patlayarak acilir: ters kayma ve gumleme."""
    return mix((pulse([(0, 1400), (.12, 240)], .13, .25, [(0, .6), (.13, 0)]), 0), (lfsr([(0, 1800), (.25, 300)], .3, [(0, 1), (.08, .7), (.3, 0)]), .07), (tri([(0, 170), (.2, 45)], .24), .07))


def cevher(v):
    return run([83, 88, 95], .03, .25, .1)


def firlat(v):
    """Yazici kagit tukurur."""
    return crush(mix((lfsr([(0, 6000), (.09, 1500)], .11, [(0, .9), (.11, 0)]), 0), (pulse([(0, 180), (.05, 90)], .07, .5), 0)))


def asansor(v):
    return mix((run([64, 71], .08, .5, .12), 0), (lfsr([(0, 700), (.4, 1500)], .45, [(0, .15), (.2, .4), (.45, 0)], True), .06))


def deneme(v):
    """Deneme suresi doldu: bozuk pencere uyarisi, alcalan uc nota ve titreyen dip."""
    return mix((pulse([(0, 622), (.16, 610)], .17, .5, vib=.03, rate=18), 0), (pulse([(0, 466), (.16, 455)], .17, .5, vib=.04, rate=18), .17), (pulse([(0, 311), (.5, 262)], .6, .5, [(0, 1), (.4, .7), (.6, 0)], .07, 14), .34), (lfsr([(0, 900), (.6, 300)], .7, [(0, .2), (.3, .5), (.7, 0)], True), .3))


def gulle(v):
    """Koca top harekete gecer."""
    return mix(*[(lfsr([(0, 700), (.09, 250)], .1, [(0, 1), (.1, 0)]), n * .11) for n in range(6)], (tri([(0, 60), (.3, 85), (.7, 55)], .7), 0))


def sandik(v):
    return mix((lfsr([(0, 2500), (.06, 800)], .08), 0), (run([72, 76, 79, 84, 91], .05, .25, .2), .07))


THREE = (kazma,)
NAMES = (kazma, kirildi, tas, sikistir, acildi, cevher, firlat, asansor, deneme, gulle, sandik)
base.SOUNDS.update({"w3_" + f.__name__: (f, 3 if f in THREE else 1) for f in NAMES})

if __name__ == "__main__":
    names = ["w3_" + n for n in sys.argv[1:]] or ["w3_" + f.__name__ for f in NAMES]
    with Pool(4) as pool:
        print("\n".join(pool.map(base.render, [(n, v, base.SOUNDS[n][1]) for n in names for v in range(base.SOUNDS[n][1])])))
