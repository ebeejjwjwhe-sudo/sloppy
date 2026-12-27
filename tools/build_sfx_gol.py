# INDIRME GOLU'nun sesleri:  python -X utf8 tools/build_sfx_gol.py [ad...]   Kanallar build_sfx3.py'den gelir (8-bit; kayit ve gercek su sesi yok).
# Buranin suyu veridir: kabarcik bir ucgen dalga, sicrama bir gurultu yazmacidir. Yutulma pes, acilma tizdir.
import sys
from multiprocessing import Pool

import build_sfx as base
from build_sfx3 import crush, lfsr, pulse, run, tri
from build_sfx_maden import mix, muffle


def bubble(at, low, high, sec=.05, loud=1.0):
    return tri([(0, low), (sec, high)], sec, [(0, loud), (sec * .7, loud * .7), (sec, 0)]), at


def gol_dalis(v):
    """Veri suyuna dalis: plop, sonra uc kabarcik."""
    return mix((tri([(0, 170), (.03, 120), (.09, 620)], .1), 0), (lfsr([(0, 9000), (.16, 1200)], .18, [(0, .55), (.18, 0)]), .015), bubble(.12, 420, 760, .04, .5), bubble(.18, 520, 900, .035, .35), bubble(.23, 640, 1050, .03, .25))


def gol_yut(v):
    """GLUP: bogazdan inen iki yudum."""
    return mix((tri([(0, 520), (.09, 120)], .1), 0), (pulse([(0, 260), (.09, 60)], .1, .5, [(0, .35), (.1, 0)]), 0), (tri([(0, 110), (.05, 90), (.13, 330)], .14, [(0, .9), (.1, .7), (.14, 0)]), .11), (lfsr([(0, 1500), (.06, 400)], .07, [(0, .4), (.07, 0)]), .1))


def gol_buyu(v):
    """Artik daha buyuk bir balik: yukselen dort basamak, altinda sisen pes."""
    return mix((run([55, 59, 62, 67], .045, .25, .12), 0), (tri([(0, 70), (.2, 140)], .3, [(0, .8), (.2, .7), (.3, 0)]), 0))


def gol_ham(v):
    """Lokma: dis kapanir, hap."""
    return mix((lfsr([(0, 6500), (.02, 2500)], .022, [(0, .7), (.022, 0)]), 0), (tri([(0, 330), (.05, 140)], .06), .008), (pulse([(0, 520), (.03, 780)], .035, .25, [(0, .3), (.035, 0)]), .035))


def gol_gurk(v):
    """GURK: titreyen, kabaran, sonunda tukenen mide sesi."""
    return crush(mix((pulse([(0, 70), (.1, 150), (.34, 118), (.5, 58)], .54, [(0, .5), (.25, .2), (.54, .5)], [(0, .3), (.05, 1), (.38, .9), (.54, 0)], .14, 27), 0), (lfsr([(0, 500), (.2, 1100), (.5, 260)], .5, [(0, .15), (.1, .5), (.5, 0)]), .02), (tri([(0, 60), (.2, 92), (.5, 40)], .52), 0), bubble(.5, 260, 520, .05, .5)))


def gol_hat(v):
    """Hat bitiyor: kisa bir tik."""
    return mix((pulse([(0, 1180), (.02, 1100)], .028, .25, [(0, .8), (.028, 0)]), 0), (tri([(0, 590), (.02, 560)], .03), 0))


def gol_koptu(v):
    """Ip kopar: sak, sonra cekilen telin inleyisi."""
    return mix((lfsr([(0, 16000), (.03, 7000)], .035, [(0, 1), (.035, 0)], True), 0), (pulse([(0, 1700), (.08, 760), (.45, 170)], .46, .125, [(0, .9), (.12, .5), (.46, 0)], .09, 24), .02), (tri([(0, 190), (.2, 60)], .24), .02))


def gol_cek(v):
    """Makara: hizlanan tikirti ve yukari kayan ses."""
    clicks, t = [], 0.0
    for i in range(13):
        clicks.append((lfsr([(0, 9000), (.01, 5000)], .012, [(0, .6), (.012, 0)], True), t))
        t += .045 - .0026 * i
    return mix((pulse([(0, 130), (.36, 720)], .38, .25, [(0, .2), (.28, .55), (.38, 0)]), 0), *clicks)


def gol_firla(v):
    """Sudan goge firlayis: patlayan sicrama ve islik."""
    return mix((lfsr([(0, 1500), (.07, 12000), (.4, 2200)], .46, [(0, .4), (.06, 1), (.46, 0)]), 0), (tri([(0, 150), (.05, 70)], .1), 0), (pulse([(0, 240), (.3, 1250)], .32, .25, [(0, .5), (.2, .4), (.32, 0)]), .04))


def gol_ac(v):
    """Matruska acilir: mantar gibi pat, icinden bir nota cikar."""
    return mix((tri([(0, 260), (.035, 940)], .045), 0), (lfsr([(0, 5200), (.05, 1800)], .06, [(0, .5), (.06, 0)]), .01), (pulse([(0, 740), (.11, 740)], .13, .25, [(0, .5), (.13, 0)]), .04))


def gol_son(v):
    """Son anda: iki parlak nota."""
    return mix((run([84, 91], .05, .125, .16), 0), (run([72, 79], .05, .5, .12), 0))


def gol_buyuk(v):
    """Tertemiz: kisa fanfar, sonunda kabarciklar."""
    return mix((run([60, 64, 67, 72, 76], .06, .25, .3), 0), (run([48, 55, 60], .1, .5, .3), 0), bubble(.42, 700, 1300, .04, .4), bubble(.48, 800, 1500, .04, .35), bubble(.54, 950, 1700, .035, .3))


def gol_hop(v):
    """Boing."""
    return pulse([(0, 170), (.05, 430), (.2, 240)], .22, .5, [(0, 1), (.08, .6), (.22, 0)], .12, 22)


def gol_isin(v):
    """Isinlanma: once dagilir, sonra toplanir."""
    return crush(mix((run([88, 81, 74, 67], .016, .125, .02), 0), (run([67, 76, 86], .018, .125, .05), .085)))


def gol_yuz(v):
    return muffle(mix((lfsr([(0, 900), (.05, 2600), (.12, 700)], .13, [(0, .2), (.04, 1), (.13, 0)]), 0)), .18)


def gol_marti(v):
    """Marti: iki catlak gak."""
    cry = [(0, 760), (.04, 1320), (.13, 820)]
    return crush(mix((pulse(cry, .15, .125, [(0, .5), (.04, 1), (.15, 0)], .05, 30), 0), (pulse([(t, f * .92) for t, f in cry], .17, .125, [(0, .5), (.04, .9), (.17, 0)], .05, 30), .19)))


def gol_olay(v):
    """Olay geldi: iki kez sekip yukari cikan uyari."""
    return mix((run([67, 74, 67, 79], .07, .5, .2), 0), (tri([(0, 98), (.2, 98), (.21, 131), (.4, 131)], .42), 0))


def gol_dev(v):
    """Internetin tamami yaklasiyor: hoparloru yormayan pes ugultu, icinde modem."""
    return crush(mix((tri([(0, 58), (.5, 96), (1.2, 46)], 1.25, [(0, .1), (.4, 1), (1.25, 0)]), 0), (pulse([(0, 116), (.5, 190), (1.2, 92)], 1.2, .5, [(0, 0), (.4, .4), (1.2, 0)], .06, 7), 0), (lfsr([(0, 300), (.6, 1500), (1.2, 300)], 1.2, [(0, 0), (.5, .35), (1.2, 0)], True), 0)))


def gol_takildi(v):
    """%99: iki pes bip ve ayni yerde donen modem."""
    return mix((pulse([(0, 196), (.1, 196)], .1, .5), 0), (pulse([(0, 147), (.16, 147)], .17, .5), .13), (run([79, 80, 79, 80, 79, 80], .035, .125, .04), .32))


def gol_tipa(v):
    """Tipa: kocaman mantar sesi, ardindan gurul gurul bosalan su."""
    parts = [(tri([(0, 90), (.06, 700)], .08), 0), (lfsr([(0, 9000), (.12, 1500)], .16, [(0, 1), (.16, 0)]), .02)]
    for i in range(22):
        f = 620 - 20 * i + (90 if i % 3 == 0 else -40 if i % 3 == 1 else 30)
        parts.append(bubble(.2 + i * .068, f * .55, f, .06, .75 - .02 * i))
    parts.append((lfsr([(0, 2600), (1.5, 380)], 1.6, [(0, .1), (.3, .4), (1.6, 0)]), .15))
    return mix(*parts)


NAMES = (gol_dalis, gol_yut, gol_buyu, gol_ham, gol_gurk, gol_hat, gol_koptu, gol_cek, gol_firla, gol_ac, gol_son, gol_buyuk, gol_hop, gol_isin, gol_yuz, gol_marti, gol_olay, gol_dev, gol_takildi, gol_tipa)
base.SOUNDS.update({"w3_" + f.__name__: (f, 1) for f in NAMES})

if __name__ == "__main__":
    names = ["w3_" + n for n in sys.argv[1:]] or ["w3_" + f.__name__ for f in NAMES]
    with Pool(4) as pool:
        print("\n".join(pool.map(base.render, [(n, v, base.SOUNDS[n][1]) for n in names for v in range(base.SOUNDS[n][1])])))
