# Ilk Boss'un (kurulum penceresi) sesleri:  python -X utf8 tools/build_sfx_boss3.py [ad...]   Kanallar build_sfx3.py'den gelir (8-bit; kayit yok).
import sys
from multiprocessing import Pool

import build_sfx as base
from build_sfx3 import crush, lfsr, mouth, pulse, tri
from build_sfx_maden import mix, muffle


def dilim(v):
    """DILIM: bicak bastan sona gecer; yukselen isiltili SVIIIN, sonunda ince cinlama."""
    return mix((lfsr([(0, 5000), (.1, 15000), (.2, 9000)], .22, [(0, .1), (.07, .8), (.22, 0)]), 0), (pulse([(0, 900), (.12, 3300)], .14, .125, [(0, .1), (.1, .6), (.14, 0)]), 0), (pulse([(0, 3136), (.3, 3120)], .32, .25, [(0, .55), (.06, .25), (.32, 0)]), .11), (pulse([(0, 4699), (.24, 4680)], .26, .125, [(0, .3), (.26, 0)]), .13))


def yavas(v):
    """Zaman yavaslar: ses bant gibi asagi kayar, bogulur."""
    return muffle(mix((tri([(0, 620), (.32, 92)], .36, [(0, .9), (.2, .7), (.36, 0)]), 0), (pulse([(0, 310), (.32, 46)], .36, .5, [(0, .5), (.36, 0)]), 0)), .2)


def makas(v):
    """Makas doldu: cit-cit, iki ince celik."""
    return mix((pulse([(0, 2350), (.02, 2900)], .03, .125, [(0, .9), (.03, 0)]), 0), (pulse([(0, 3136), (.05, 3136)], .09, .25, [(0, .9), (.09, 0)]), .055), (lfsr([(0, 14000), (.02, 10000)], .02, [(0, .4), (.02, 0)], True), .05))


def bant(v):
    """Koli bandi: CIIRT diye cekilir, sonra tok bir pat."""
    rip = mix(*[(lfsr([(0, 9000 + 900 * i), (.02, 5200 + 700 * i)], .024, [(0, .75), (.024, 0)], True), .021 * i) for i in range(11)])
    return mix((rip, 0), (tri([(0, 190), (.07, 70)], .1), .235), (lfsr([(0, 2600), (.05, 900)], .06, [(0, .8), (.06, 0)]), .235))


def cokus(v):
    """Pencere yere duser: agir, bogusuk, cam sarsintili."""
    return crush(mix((tri([(0, 170), (.12, 48), (.34, 34)], .42, [(0, 1), (.12, .8), (.42, 0)]), 0), (lfsr([(0, 4200), (.1, 1300), (.35, 420)], .4, [(0, 1), (.1, .6), (.4, 0)]), 0), (pulse([(0, 1900), (.03, 1500)], .05, .125, [(0, .3), (.05, 0)]), .06), (pulse([(0, 2500), (.03, 2100)], .05, .125, [(0, .22), (.05, 0)]), .11)))


def robot(v):
    """Yanlis cevap: iki basamak asagi inen huysuz hata sesi."""
    return mix((pulse([(0, 233), (.13, 231)], .14, .5, [(0, .9), (.11, .8), (.14, 0)]), 0), (pulse([(0, 156), (.24, 148)], .27, .5, [(0, .9), (.18, .7), (.27, 0)]), .15), (pulse([(0, 165), (.24, 157)], .27, .25, [(0, .6), (.27, 0)]), .15))


def boss_ses(v):
    """Sihirbaz konusur: tek hece, kibirli genizden "me". Harf cikarken pes pese calar."""
    return mouth([(0, 205), (.02, 232), (.06, 214)], .065, "e", .3, [(0, .2), (.01, 1), (.045, .8), (.065, 0)], .02, 28, .08, 4)


def boss_ses_deli(v):
    """Delirmis hece: ses hece ortasinda yirtilir; hem bogulur (kulagi tirmalamasin) hem sonunda bosluk kalir."""
    a = mouth([(0, 300), (.018, 215), (.024, 370), (.045, 175)], .046, "a", .45, [(0, .5), (.008, 1), (.036, .85), (.046, 0)], .12, 60, .2, 4)
    return muffle(crush(mix((a, 0), (lfsr([(0, 2600), (.03, 1200)], .03, [(0, .16), (.03, 0)], True), 0)), 4, 4), .34) + [0.0] * 500


def boss_laf(v):
    """Agzindan bir soz firlar: kisa, yukari kacan HA!"""
    return crush(mix((mouth([(0, 240), (.05, 430), (.16, 300)], .17, "a", .4, [(0, .3), (.02, 1), (.1, .8), (.17, 0)], .1, 40, .3, 4), 0), (lfsr([(0, 3000), (.12, 900)], .12, [(0, .3), (.12, 0)]), .01)), 3, 4)


def boss_glitch(v):
    """Goruntu atlar: ayni kucuk ses uc kez takilip kaybolur, kisa bosluk, sonra baska yerde pat diye belirir."""
    bit = lambda k: pulse([(0, 700 * k), (.018, 1500 * k)], .02, .25, [(0, .8), (.02, .2)])
    return crush(mix((bit(1), 0), (bit(1.1), .027), (bit(1.25), .054), (lfsr([(0, 12000), (.05, 4000)], .055, [(0, .5), (.055, 0)], True), .075), (bit(.6), .165), (bit(.4), .19), (tri([(0, 330), (.05, 110)], .07), .17)), 3, 4)


def boss_atil(v):
    """Atilma: kekeleyerek kurulan bir zip, sonra ustune inen deli bir VIYYY."""
    wind = mix(*[(pulse([(0, 260 + 130 * i), (.02, 420 + 150 * i)], .022, .25, [(0, .6), (.022, .1)]), .028 * i) for i in range(4)])
    howl = mouth([(0, 780), (.05, 1050), (.14, 420), (.26, 130)], .27, "a", .35, [(0, .4), (.03, 1), (.17, .8), (.27, 0)], .1, 38, .2, 4)
    return crush(mix((wind, 0), (howl, .1), (lfsr([(0, 2000), (.06, 9000), (.22, 1200)], .24, [(0, .1), (.06, .5), (.24, 0)]), .1), (tri([(0, 210), (.2, 50)], .22), .1)), 3, 4)


def boss_ciglik(v):
    """Son forma giris: uzun, tiz, catlayan robot cigligi; sonunda bogulup kapanir."""
    cry = mouth([(0, 260), (.12, 620), (.5, 700), (.8, 560), (1.05, 120)], 1.1, "a", .4, [(0, .2), (.06, 1), (.8, .9), (1.1, 0)], .09, 21, .4, 4)
    rip = pulse([(0, 300), (.12, 930), (.5, 1050), (.8, 830), (1.05, 90)], 1.1, .25, [(0, 0), (.1, .35), (.8, .35), (1.1, 0)], .14, 33)
    return crush(mix((cry, 0), (rip, 0), (lfsr([(0, 1200), (.2, 7000), (.9, 3000)], 1.0, [(0, .1), (.15, .35), (1.0, 0)]), 0)), 4, 4)


def boss_mavi(v):
    """Mavi ekran sutunu iner: DUMM ve elektrik hisirtisi."""
    return crush(mix((tri([(0, 140), (.1, 52), (.45, 40)], .48, [(0, 1), (.2, .8), (.48, 0)]), 0), (pulse([(0, 120), (.4, 118)], .42, .5, [(0, .7), (.42, 0)], .5, 30), 0), (lfsr([(0, 9000), (.35, 5000)], .4, [(0, .6), (.1, .3), (.4, 0)], True), 0)), 3, 4)


NAMES = (dilim, yavas, makas, bant, cokus, robot, boss_ses, boss_ses_deli, boss_laf, boss_glitch, boss_atil, boss_ciglik, boss_mavi)
base.SOUNDS.update({"w3_" + f.__name__: (f, 1) for f in NAMES})

if __name__ == "__main__":
    names = ["w3_" + n for n in sys.argv[1:]] or ["w3_" + f.__name__ for f in NAMES]
    with Pool(4) as pool:
        print("\n".join(pool.map(base.render, [(n, v, base.SOUNDS[n][1]) for n in names for v in range(base.SOUNDS[n][1])])))
