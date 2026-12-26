# Dis Madeni'nin sesleri:  python -X utf8 tools/build_sfx_maden.py [ad...]   Kanallar build_sfx3.py'den gelir (8-bit; kayit yok).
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


def ip(v):
    """Dis ipi makaradan bosalir: hizlanan ince vizilti."""
    return mix((pulse([(0, 520), (.11, 1900)], .12, .125, [(0, .3), (.08, .5), (.12, 0)]), 0), (lfsr([(0, 7000), (.1, 14000)], .11, [(0, .35), (.11, 0)], True), 0))


def ger(v):
    """Gerilen ip: tek kisa tel sesi; oyun tizlestirerek calar."""
    return mix((pulse([(0, 330), (.05, 350)], .06, .125, [(0, .6), (.06, 0)], .04, 40), 0), (tri([(0, 165), (.05, 175)], .05), 0))


def slap(v):
    """Dis yerinden cikar: SLAK, sonra agzin icinde yankilanan 'pop'."""
    return mix((lfsr([(0, 9000), (.05, 1500)], .07, [(0, 1), (.07, 0)]), 0), (tri([(0, 90), (.09, 620)], .1), .02), (pulse([(0, 700), (.07, 1500)], .08, .25, [(0, .6), (.08, 0)]), .06))


def kaynak(v):
    """Uc dis kaynar: civata cizirtisi ve yukari ziplayan uc nota."""
    return mix((lfsr([(0, 4000), (.12, 11000)], .14, [(0, .5), (.14, 0)], True), 0), (run([72, 79, 84, 91], .035, .5, .22), .06), (tri([(0, 130), (.16, 260)], .18), .04))


def uyandi(v):
    """Agiz uyanir: inen esneme, titreyen dip."""
    return crush(mix((pulse([(0, 150), (.35, 260), (1.0, 62)], 1.05, .5, [(0, .2), (.3, 1), (.8, .7), (1.05, 0)], .05, 9), 0), (lfsr([(0, 300), (.5, 900), (1.0, 200)], 1.0, [(0, .1), (.4, .5), (1.0, 0)]), .05)))


def yala(v):
    """Islak ve kocaman bir yalama."""
    return mix((lfsr([(0, 500), (.2, 3200), (.34, 700)], .36, [(0, .3), (.2, 1), (.36, 0)]), 0), (pulse([(0, 160), (.2, 620), (.34, 220)], .36, .25, [(0, .3), (.2, .7), (.36, 0)], .08, 26), 0))


def cevher(v):
    return run([83, 88, 95], .03, .25, .1)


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


THREE = (kazma,)
NAMES = (kazma, kirildi, tas, ip, ger, slap, kaynak, uyandi, yala, cevher, firlat, asansor, gulle, sandik)
base.SOUNDS.update({"w3_" + f.__name__: (f, 3 if f in THREE else 1) for f in NAMES})

if __name__ == "__main__":
    names = ["w3_" + n for n in sys.argv[1:]] or ["w3_" + f.__name__ for f in NAMES]
    with Pool(4) as pool:
        print("\n".join(pool.map(base.render, [(n, v, base.SOUNDS[n][1]) for n in names for v in range(base.SOUNDS[n][1])])))
