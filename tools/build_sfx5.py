# World 5'in kendi seslerini uretir:  python -X utf8 tools/build_sfx5.py [ad...]   (ornek: kopar sil)
# Kanallar build_sfx3.py'dedir. Zemin sesleri tas gibi kisa, BOSLUK'un yedikleri asagi kayan kalin yutmalardir.
# Dosya: assets/audio/sfx/w3_w5_*.wav. dB degerleri scripts/w3/w3_audio.gd DB tablosundadir.
import sys
from multiprocessing import Pool

import build_sfx as base
from build_sfx import mix, soften
from build_sfx3 import lfsr, note, pulse, run, tri
from build_sfx4 import low


def adim(v):  # tas kareye basma
    return mix((pulse([(0, note(67)), (.03, note(60))], .035, .5), 0, .7), (lfsr([(0, 3500)], .02), 0, .4))


def it(v):  # yumruk ve itme
    return mix((low(52, .14), 0, 1), (lfsr([(0, 6000), (.05, 1200)], .08), 0, .8), (pulse([(0, note(57)), (.12, note(72))], .12, .25), .03, .4))


def dus(v):  # bosluga dusen: islik ve yutma
    return mix((pulse([(0, note(88)), (.3, note(48))], .3, .25, [(0, .8), (.3, .1)]), 0, .7), (tri([(0, note(45)), (.05, note(57)), (.13, note(38))], .14), .28, 1))


def sil(v):  # silgi surtmesi
    return mix((soften(lfsr([(0, 7000), (.05, 12000), (.1, 6000), (.16, 13000)], .17), .2), 0, .8), (pulse([(0, note(79)), (.16, note(67))], .16, .125), 0, .4))


def kopar(v):  # koprunun kopusu
    return mix((lfsr([(0, 9000), (.04, 1500), (.3, 300)], .34), 0, .9), (low(48, .36, 20), .03, 1), (pulse([(0, note(71)), (.05, note(59))], .06, .5), 0, .7))


def ada(v):  # koca ada gider: iki catirti, uzun dusus, gegirme
    return mix((lfsr([(0, 9000), (.05, 1200)], .08), 0, .9), (lfsr([(0, 7000), (.5, 160)], .55), .09, 1), (low(52, .6, 30), .1, 1),
               (pulse([(0, note(36)), (.08, note(41)), (.2, note(31))], .22, .5, None, .012, 24), .62, .8))


def kur(v):  # Boss nisan alir
    return pulse([(0, note(50)), (.1, note(50)), (.11, note(56)), (.24, note(56))], .24, .25, [(0, .6), (.2, .9), (.24, 0)])


def ez(v):  # kirmizi kareler vurulur
    return mix((low(43, .22, 12), 0, 1), (lfsr([(0, 4500), (.16, 400)], .18), 0, .9))


def biter(v):  # kare geri gelir
    return tri([(0, note(64)), (.05, note(76))], .06, [(0, 1), (.06, 0)])


def kay(v):  # buz
    return pulse([(0, note(84)), (.18, note(96))], .18, .125, [(0, .3), (.09, .7), (.18, 0)], .006, 30)


def pil(v):
    return run([76, 88], .05, .25, .1)


def kup(v):
    return run([72, 79, 84, 91], .045, .25, .16)


def adak(v):  # sunak kapanir
    return mix((run([55, 51, 48, 43], .08, .5, .2), 0, .8), (low(36, .5, 5), 0, .8))


def kaynas(v):  # iki yama birlesir
    return mix((run([60, 67, 72, 79, 84], .05, .25, .3), 0, .8), (pulse([(0, note(48)), (.25, note(60))], .4, .5), 0, .5))


def catlak(v):
    return mix((lfsr([(0, 12000)], .02), 0, .9), (lfsr([(0, 8000)], .02), .04, .7), (lfsr([(0, 5000), (.05, 1500)], .06), .07, .8))


def boz(v):  # Boss'un saldirisi bozulur: plak gibi geri sarar
    return mix((pulse([(0, note(62)), (.08, note(74)), (.26, note(38))], .28, .5), 0, .9), (lfsr([(0, 9000), (.1, 2000)], .12, short=True), 0, .5))


def hal(v):  # Boss hal degistirir
    return mix((pulse([(0, note(38)), (.5, note(50))], .55, .5, [(0, .4), (.4, 1), (.55, 0)], .02, 11), 0, .9), (pulse([(0, note(39)), (.5, note(51))], .55, .25), 0, .5), (lfsr([(0, 400), (.5, 5000)], .55, [(0, .1), (.5, .8), (.55, 0)]), 0, .6))


def geri(v):  # zaman geri sarar
    return run([91, 86, 84, 79, 74, 72, 67], .028, .125, .08)


def sofra(v):  # catal bicak ve davet
    return mix((pulse([(0, note(100))], .1, .125), 0, .5), (pulse([(0, note(95))], .12, .125), .09, .5), (run([55, 59, 62, 67], .1, .5, .3), .2, .8))


def cek(v):  # tezgah cekilir: tahta takirtisi, gerilen ip, oturan mekik
    return mix((lfsr([(0, 2600), (.11, 5200)], .12, [(0, .3), (.1, .8), (.12, 0)]), 0, .6), (pulse([(0, note(52)), (.12, note(59))], .13, .25), 0, .5), (low(50, .12, 8), .12, 1), (lfsr([(0, 7000)], .02), .12, .7))


NAMES = (cek, adim, it, dus, sil, kopar, ada, kur, ez, biter, kay, pil, kup, adak, kaynas, catlak, boz, hal, geri, sofra)
base.SOUNDS.update({"w3_w5_" + f.__name__: (f, 1) for f in NAMES})


def job(work):
    return base.render(work)


if __name__ == "__main__":
    names = ["w3_w5_" + n for n in sys.argv[1:]] or ["w3_w5_" + f.__name__ for f in NAMES]
    with Pool(4) as pool:
        print("\n".join(pool.map(job, [(n, 0, 1) for n in names], chunksize=2)))
