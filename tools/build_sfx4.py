# World 4'un kendi seslerini uretir:  python -X utf8 tools/build_sfx4.py [ad...]   (ornek: terlik bas)
# Kanallar build_sfx3.py'dedir (kare dalga, basamakli ucgen, gurultu); her ayakkabinin adimi ayri duyulur, hepsi kisadir cunku cok calar.
# Dosya: assets/audio/sfx/w3_w4_*.wav. dB degerleri scripts/w3/w3_audio.gd DB tablosundadir.
import sys
from multiprocessing import Pool

import build_sfx as base
from build_sfx import mix, soften
from build_sfx3 import lfsr, note, pulse, run, tri


def low(n, sec, drop=12):
    """Kalin, dusen govde."""
    return tri([(0, note(n)), (sec, note(n - drop))], sec, [(0, 1), (sec, 0)])


def terlik(v):  # sap: ince saplak
    return mix((lfsr([(0, 9000), (.04, 3000)], .05), 0, .8), (pulse([(0, note(76)), (.05, note(64))], .06, .25), .008, .6))


def bot(v):  # kut
    return mix((low(45, .13), 0, 1), (lfsr([(0, 1800), (.06, 500)], .07), 0, .6))


def topuklu(v):  # tik
    return mix((pulse([(0, note(96))], .025, .125), 0, .8), (pulse([(0, note(88)), (.07, note(100))], .07, .25), .02, .5))


def paten(v):  # tekerlek hizlanir
    return mix((pulse([(0, note(57)), (.16, note(81))], .16, .125, [(0, .5), (.1, 1), (.16, 0)]), 0, .7), (lfsr([(0, 5000), (.16, 11000)], .16, short=True), 0, .25))


def cizme(v):  # vicik: iki baloncuk
    return mix((tri([(0, note(52)), (.06, note(71))], .06), 0, 1), (tri([(0, note(57)), (.08, note(78))], .08), .07, .8), (soften(lfsr([(0, 2500)], .1), .3), 0, .5))


def palet(v):  # dalga
    return mix((soften(lfsr([(0, 1500), (.12, 6000), (.26, 900)], .26, [(0, .3), (.1, 1), (.26, 0)]), .4), 0, 1), (low(55, .2, 7), 0, .5))


def isikli(v):  # cizirti
    return run([88, 81, 93, 76, 98], .018, .125, .05)


def takunya(v):  # iki tahta tik
    return mix((pulse([(0, note(69)), (.03, note(62))], .04, .5), 0, .9), (pulse([(0, note(64)), (.05, note(50))], .06, .5), .055, 1), (lfsr([(0, 4000)], .02), .055, .5))


def ciplak(v):
    return soften(mix((low(57, .06), 0, 1), (lfsr([(0, 3000)], .03), 0, .4)), .5)


def tut(v):  # ayak kalkar, gerilir
    return pulse([(0, note(55)), (.09, note(67)), (.13, note(65))], .13, [(0, .5), (.13, .125)], [(0, .8), (.13, 0)])


def dolu(v):  # tam birikti
    return run([79, 86, 91], .035, .25, .11)


def bas(v):  # birikmis basis
    return mix((low(50, .34, 24), 0, 1), (lfsr([(0, 7000), (.1, 900), (.3, 250)], .32), 0, .8), (pulse([(0, note(62)), (.2, note(34))], .2, .5), .01, .6))


def fitil(v):
    return lfsr([(0, 9000), (.2, 14000)], .2, [(0, .5), (.16, 1), (.2, 0)], short=True)


def iz(v):  # izin patlamasi: bas'tan ince
    return mix((lfsr([(0, 6000), (.18, 600)], .2), 0, .9), (pulse([(0, note(74)), (.14, note(45))], .15, .25), 0, .7))


def kapak(v):  # tencere kapagi
    return mix((pulse([(0, note(83))], .26, .125, [(0, 1), (.26, 0)], .012, 18), 0, .6), (pulse([(0, note(90))], .2, .25, [(0, .8), (.2, 0)]), .004, .5), (lfsr([(0, 9000)], .02), 0, .7))


def calindi(v):  # hirsiz kikirdar
    return run([72, 76, 72, 79, 74, 83], .045, .25, .09)


def sis(v):  # sisik kutu patlar
    return mix((lfsr([(0, 3500), (.1, 1200), (.3, 200)], .34), 0, 1), (low(43, .28, 14), 0, .9), (tri([(0, note(86)), (.05, note(60))], .05), 0, .5))


def hatira(v):
    return mix((run([67, 74, 79, 86, 91], .06, .25, .3), 0, .8), (tri([(0, note(43))], .5), 0, .7))


def soltek(v):  # sol tekin adimi: ters perdeden
    return mix((pulse([(0, note(48)), (.06, note(60))], .07, .5), 0, .8), (lfsr([(0, 4000)], .02), 0, .4))


def bulus(v):  # iki tek ayni anda
    return mix((run([60, 67, 72], .03, .5, .14), 0, .8), (low(48, .16), 0, .8))


def bagir(v):  # ayakkabi bagirir: catlak, dalgali
    return mix((pulse([(0, note(55)), (.08, note(74)), (.3, note(70)), (.42, note(48))], .42, [(0, .5), (.42, .25)], [(0, .6), (.05, 1), (.42, 0)], .5, 21), 0, .9), (lfsr([(0, 7000), (.4, 2500)], .4, [(0, .4), (.4, 0)]), 0, .4))


def iade(v):  # vurus kendi agzina doner: tersine kayar, cat diye oturur
    return mix((pulse([(0, note(45)), (.12, note(88))], .13, .25), 0, .7), (low(52, .3, 26), .12, 1), (lfsr([(0, 8000), (.2, 400)], .24), .12, .8), (run([79, 83, 86], .04, .25, .12), .16, .6))


def buyu(v):  # organ cikar: vicik gerilme, sonra patlayip cikis
    return mix((tri([(0, note(40)), (.16, note(58)), (.2, note(70))], .2), 0, 1), (soften(lfsr([(0, 1800), (.18, 4200)], .2, [(0, .2), (.18, 1), (.2, 0)]), .4), 0, .6), (pulse([(0, note(82)), (.05, note(94))], .07, .25), .2, .8))


def yut(v):  # gluk
    return mix((tri([(0, note(62)), (.1, note(40)), (.2, note(52)), (.34, note(33))], .36), 0, 1), (soften(lfsr([(0, 900)], .3), .5), .04, .6))


def dustu(v):  # esya yere duser, seker
    return mix((pulse([(0, note(91))], .03, .125), 0, .7), (pulse([(0, note(86))], .03, .125), .08, .5), (pulse([(0, note(93))], .05, .125), .13, .4))


def giy(v):  # cirt, oturdu
    return mix((lfsr([(0, 4000), (.08, 9000)], .08, short=True), 0, .6), (low(57, .1), .07, 1), (pulse([(0, note(79))], .05, .25), .08, .5))


def ani(v):  # UCUBE ANI: butun kanallar birden kabarir
    return mix((run([36, 43, 48, 55, 60, 67, 72, 79], .05, .5, .5), 0, .8), (tri([(0, note(28)), (.4, note(40)), (.9, note(28))], .9), 0, 1), (lfsr([(0, 500), (.4, 9000), (.9, 300)], .9, [(0, .2), (.4, 1), (.9, 0)]), 0, .6))


def catla(v):  # Boss kabugu catlar: kuru cit
    return mix((lfsr([(0, 12000), (.05, 2600)], .07, short=True), 0, .8), (pulse([(0, note(84)), (.05, note(67))], .06, .125), .004, .7), (low(50, .08), 0, .6))


def kir(v):  # kabuk dagilir: catirti, cam gibi dokulen notalar, kalin gum
    return mix((lfsr([(0, 9000), (.1, 14000), (.5, 1200)], .5, [(0, 1), (.12, .7), (.5, 0)]), 0, .7), (run([91, 86, 88, 81, 84, 76, 79, 72], .035, .125, .06), .03, .6), (low(43, .45, 19), 0, 1))


def hami(v):  # kapi zili: hami geldi, bir nota tekler
    return mix((run([76, 72, 79], .085, .25, .16), 0, .8), (run([64, 60, 67], .085, .5, .16), 0, .4), (pulse([(0, note(91)), (.05, note(90))], .06, .125), .3, .4))


def siyir(v):  # ÇEKECEK: metal boydan boya siyirir, sonunda tin
    return mix((lfsr([(0, 3000), (.16, 15000)], .17, [(0, .3), (.14, 1), (.17, 0)], short=True), 0, .7), (pulse([(0, note(62)), (.16, note(86))], .16, .125), 0, .5), (pulse([(0, note(98))], .12, .125), .16, .5))


def supur(v):  # SUPURGE: motor kalkar, lup diye yutar
    return mix((pulse([(0, note(33)), (.3, note(57))], .34, .5, 0, .2, 30), 0, .7), (soften(lfsr([(0, 1500), (.3, 9000)], .34, [(0, .3), (.3, 1), (.34, 0)]), .3), 0, .7), (low(55, .16), .33, 1))


NAMES = (siyir, supur, catla, kir, hami, bagir, iade, buyu, yut, dustu, giy, ani, terlik, bot, topuklu, paten, cizme, palet, isikli, takunya, ciplak, tut, dolu, bas, fitil, iz, kapak, calindi, sis, hatira, soltek, bulus)
base.SOUNDS.update({"w3_w4_" + f.__name__: (f, 1) for f in NAMES})


def job(work):
    return base.render(work)


if __name__ == "__main__":
    names = ["w3_w4_" + n for n in sys.argv[1:]] or ["w3_w4_" + f.__name__ for f in NAMES]
    with Pool(4) as pool:
        print("\n".join(pool.map(job, [(n, 0, 1) for n in names], chunksize=2)))
