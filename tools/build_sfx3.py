# World 3'un seslerini uretir:  python -X utf8 tools/build_sfx3.py [ad...]   (ad: w3_ on eki olmadan, ornek: kes hav)
# Eski oyun konsolu gibi uc kanal: kare dalga (pulse), basamakli ucgen (tri), kaydirmali gurultu (lfsr). Kayit ve gercek calgi yok.
# Yukseklik esitleme ve dosya yazma build_sfx.py'dedir; oyundaki dB degerleri scripts/w3/w3_audio.gd DB tablosundadir.
import math
import random
import sys
from multiprocessing import Pool

import build_sfx as base
from build_sfx import RATE, VOWEL, frames, mix, ramp, resonate, soften


# ---------------------------------------------------------------- kanallar

def note(n):
    return 440 * 2 ** ((n - 69) / 12)


def loud(points, t):
    """Eski konsol gibi 16 basamakli ses yuksekligi."""
    return round(ramp(points, t) * 15) / 15


def pulse(curve, sec, duty=.5, env=None, vib=0.0, rate=0.0):
    env, phase, out = env or [(0, 1), (sec, 0)], 0.0, []
    for i in frames(sec):
        t = i / RATE
        # Perde 60 Hz'lik adimlarla degisir: kaymanin 8-bit "tirtiklari" buradan gelir.
        tick = int(t * 60) / 60 if sec > .05 else t
        f = ramp(curve, tick) * (1 + (vib if int(t * rate * 2) % 2 else -vib))
        phase = (phase + f / RATE) % 1
        width = ramp(duty, t) if isinstance(duty, list) else duty
        out.append((1.0 if phase < width else -1.0) * loud(env, t))
    return out


def tri(curve, sec, env=None):
    env, phase, out = env or [(0, 1), (sec * .6, .8), (sec, 0)], 0.0, []
    for i in frames(sec):
        t = i / RATE
        phase = (phase + ramp(curve, t) / RATE) % 1
        out.append(round((4 * abs(phase - .5) - 1) * 7.5) / 7.5 * loud(env, t))
    return out


def lfsr(curve, sec, env=None, short=False):
    """Kaydirmali yazmac gurultusu. short: metalik, vizildayan kisa dongu."""
    env, reg, clock, out = env or [(0, 1), (sec, 0)], 1 + random.randrange(1, 16000), 0.0, []
    for i in frames(sec):
        t = i / RATE
        clock += ramp(curve, t) / RATE
        while clock >= 1:
            clock -= 1
            reg = (reg >> 1) | (((reg ^ (reg >> (6 if short else 1))) & 1) << 14)
        out.append((1.0 if reg & 1 else -1.0) * loud(env, t))
    return out


def run(notes, each, duty=.25, hold=None, fade=.35):
    """Hizli nota merdiveni; son nota hold kadar uzar."""
    parts = []
    for i, n in enumerate(notes):
        sec = hold if hold and i == len(notes) - 1 else each
        parts.append((pulse([(0, note(n))], sec, duty, [(0, 1), (sec * .5, .7), (sec, fade if sec == each else 0)]), i * each, 1))
    return mix(*parts)


def crush(buf, hold=2, bits=4):
    q, out, last = 2 ** (bits - 1), [], 0.0
    top = max(1e-6, max(map(abs, buf)))
    for i, v in enumerate(buf):
        if i % hold == 0:
            last = round(v / top * q) / q
        out.append(last)
    return out


def mouth(curve, sec, vowel, duty=.3, env=None, vib=0.0, rate=0.0, grit=.1, hold=3):
    """Hayvan agzi: kare dalga + rezonans, sonra 4 bite ezilir."""
    raw = [v + random.uniform(-grit, grit) for v in pulse(curve, sec, duty, env or [(0, 0), (.012, 1), (sec * .7, .9), (sec, 0)], vib, rate)]
    body = [resonate(raw, f, w * 1.5) for f, w in VOWEL[vowel]]
    return crush([.25 * raw[i] + 2.2 * body[0][i] + 1.6 * body[1][i] + .7 * body[2][i] for i in range(len(raw))], hold, 5)


# ---------------------------------------------------------------- bicak ve av

def kes(v):
    """Imlec bicagi havayi keser. Saniyede uc kez calar: tizi torpulenmistir."""
    k = (1.0, 1.22, .8)[v]
    return soften(mix((lfsr([(0, 6200 * k), (.07, 1500 * k)], .085, [(0, .2), (.014, 1), (.085, 0)]), 0, .8), (tri([(0, 900 * k), (.06, 260 * k)], .07, [(0, 1), (.07, 0)]), .004, .7)), .42)


def et(v):
    """Dosya kesildi: tok vurus ve kisa ciyak."""
    k = (1.0, .84, 1.16)[v]
    return soften(mix((tri([(0, 300 * k), (.08, 80 * k)], .1), 0, 1.1), (lfsr([(0, 3600 * k), (.07, 900)], .075), 0, .5), (tri([(0, 360 * k), (.03, 480 * k), (.07, 200 * k)], .075), .012, .35)), .35)


def ol(v):
    """Av silindi: asagi merdiven ve puf."""
    return soften(mix((run([76, 71, 67, 60, 52], .028, .5, .06), 0, .7), (lfsr([(0, 4200), (.2, 700)], .22), .09, .5), (tri([(0, 220), (.16, 60)], .17), .1, .9)), .5)


def vur(v):
    """Oyuncu carpildi."""
    return mix((pulse([(0, 520), (.06, 300), (.2, 98)], .22, .5), 0, .8), (lfsr([(0, 2600), (.14, 500)], .15), 0, .7), (tri([(0, 160), (.18, 45)], .2), 0, 1))


def siper(v):
    """Hamle geri cevrildi: metal cin."""
    return mix((lfsr([(0, 9000)], .05, short=True), 0, .6), (pulse([(0, note(91))], .06, .125), 0, .7), (pulse([(0, note(98))], .2, .25, [(0, 1), (.05, .6), (.2, 0)]), .045, .7), (pulse([(0, note(98) * 1.012)], .2, .25, [(0, .8), (.2, 0)]), .05, .4))


# ---------------------------------------------------------------- hareket

def zipla(v):
    return pulse([(0, 250), (.04, 330), (.12, 720)], .125, .25, [(0, .9), (.08, .7), (.125, 0)])


def kon(v):
    return mix((tri([(0, 190), (.06, 55)], .075), 0, 1), (lfsr([(0, 1500)], .035), 0, .5))


def adim(v):
    return mix((lfsr([(0, 3600), (.016, 1500)], .02), 0, .6), (tri([(0, 250), (.02, 130)], .026), 0, .9))


def kay(v):
    """Merdivenden kayis: kisa surtunme."""
    return mix((lfsr([(0, 5200), (.09, 3200)], .1, [(0, .3), (.02, 1), (.1, 0)], True), 0, .5), (pulse([(0, 620), (.09, 470)], .09, .125, [(0, .5), (.09, 0)]), 0, .5))


def atil(v):
    """Ctrl+X: ileri atilis."""
    return mix((lfsr([(0, 1800), (.06, 9500), (.16, 2600)], .17, [(0, .3), (.05, 1), (.17, 0)]), 0, .8), (pulse([(0, 260), (.08, 1150)], .1, [(0, .125), (.1, .5)]), 0, .55))


def basamak(v):
    """Yeni basamak cakildi: tak, tak, din."""
    knock = lambda f: mix((tri([(0, f * 1.7), (.04, f)], .055), 0, 1), (lfsr([(0, 4200)], .02), 0, .6))
    return mix((knock(230), 0, 1), (knock(290), .085, 1), (pulse([(0, note(88))], .16, .25, [(0, 1), (.04, .5), (.16, 0)]), .17, .6))


def kapi(v):
    """Kilit doner, pencere acilir."""
    return mix((lfsr([(0, 7000)], .02, short=True), 0, .7), (lfsr([(0, 5000)], .03, short=True), .08, .8), (tri([(0, 70), (.3, 150)], .32, [(0, .6), (.3, 1), (.32, 0)]), .13, .8),
               (lfsr([(0, 700), (.3, 3200)], .3, [(0, .2), (.28, .7), (.3, 0)]), .13, .4), (run([60, 64, 67, 72, 76, 79], .045, .25, .3), .42, .8), (tri([(0, note(48))], .4), .5, .8))


# ---------------------------------------------------------------- farkli kaydet

def kopya(v):
    """Ayni bip iki kez: kopya."""
    bip = lambda: mix((pulse([(0, note(81))], .05, .5, [(0, 1), (.05, .2)]), 0, .7), (pulse([(0, note(88))], .05, .125, [(0, 1), (.05, .2)]), 0, .5))
    return mix((bip(), 0, 1), (bip(), .085, .75), (lfsr([(0, 9000)], .012), 0, .4))


def yapis(v):
    """Damga gibi yapisir, sonra kural calismaya baslar."""
    return mix((tri([(0, 420), (.03, 120), (.14, 48)], .16), 0, 1), (lfsr([(0, 8000), (.06, 1400)], .07), 0, .8), (run([69, 76, 81], .04, .5, .1), .1, .55))


def sok(v):
    """Yapistirilan kural sokulur."""
    return mix((lfsr([(0, 2200), (.09, 8800)], .1, [(0, .3), (.08, 1), (.1, 0)]), 0, .7), (pulse([(0, 1050), (.12, 260)], .13, .25), .03, .6))


def karisim(v):
    """Yeni karisim: iki ses ayri baslar, ust uste gelip tek olur."""
    left, right = run([60, 64, 67, 71], .07, .25), run([79, 76, 74, 71], .07, .125)
    chord = [(pulse([(0, note(n) * d)], .55, .25, [(0, 1), (.12, .7), (.55, 0)], .006, 9), .3 + i * .02, .42) for i, (n, d) in enumerate(((72, 1), (76, 1.004), (79, .997), (84, 1.003)))]
    spark = [(pulse([(0, note(n))], .05, .125), .42 + i * .055, .28) for i, n in enumerate((96, 91, 96, 100, 103))]
    return mix((left, 0, .6), (right, 0, .5), (lfsr([(0, 9000), (.2, 1500)], .22), .29, .5), (tri([(0, note(48) * 2), (.04, note(48))], .5), .3, .9), *chord, *spark)


def top(v):
    """Yumak yuvarlanir."""
    return mix((tri([(0, 230), (.12, 75)], .14), 0, 1), (lfsr([(0, 900), (.1, 500)], .1), 0, .45), (pulse([(0, 190), (.05, 260), (.12, 150)], .13, .5), .01, .3))


def hayalet(v):
    """Tekrar: kesisin yankisi kendi kendine gelir; her yanki daha yumusak ve daha gec."""
    whoo = lambda soft: soften(pulse([(0, 300), (.13, 640), (.24, 520)], .25, .5, [(0, 0), (.12, 1), (.25, 0)], .025, 14), soft)
    slash = lambda: lfsr([(0, 10000), (.05, 3500)], .06, [(0, .4), (.01, 1), (.06, 0)])
    return mix((slash(), 0, .8), (whoo(.5), .02, .9), (slash(), .18, .35), (whoo(.3), .19, .55), (whoo(.18), .37, .4))


def bulas(v):
    """Bulasma: kabarciklar siçrar."""
    return mix(*[(pulse([(0, 520 * 1.21 ** i), (.024, 700 * 1.21 ** i)], .026, .125), i * .03, .8) for i in range(6)], (lfsr([(0, 6000)], .15, [(0, .4), (.15, 0)], True), .03, .35))


def sis(v):
    """Sisip soner."""
    return mix((lfsr([(0, 7500), (.32, 1300)], .34, [(0, .3), (.04, 1), (.34, 0)]), 0, .6), (pulse([(0, 480), (.3, 130)], .32, .5, None, .05, 22), 0, .4))


def patla(v):
    return mix((lfsr([(0, 9000), (.05, 3200), (.34, 420)], .36, [(0, 1), (.08, .7), (.36, 0)]), 0, 1), (tri([(0, 260), (.05, 110), (.26, 36)], .28), 0, 1), (pulse([(0, 700), (.07, 140)], .08, .5), 0, .4))


# ---------------------------------------------------------------- avlar

def me(v):
    """Kisayol koyunu."""
    return mouth([(0, 470), (.05, 560), (.3, 500)], .33, "e", .25, None, .07, 13)


def mo(v):
    """Kisayol inegi."""
    return mouth([(0, 118), (.12, 165), (.4, 150), (.55, 105)], .56, "u", .4, [(0, 0), (.05, 1), (.4, .9), (.56, 0)], .015, 9, .06, 4)


def pencere(v):
    """Reklam penceresi acildi: pat pat pat."""
    return mix((run([67, 74, 79], .032, .5, .07), 0, .8), (lfsr([(0, 8000)], .012), 0, .5))


def carpi(v):
    """Tam X'e bastin: tik ve ezilme."""
    return mix((pulse([(0, 2100)], .018, .5), 0, .7), (lfsr([(0, 9500), (.09, 1600)], .1), .016, .8), (tri([(0, 520), (.1, 70)], .12), .016, 1), (run([86, 91], .04, .25, .09), .06, .5))


def balik(v):
    """Indirilen balik sudan cikar: uc kabarcik ve su sicramasi."""
    blub = lambda f: tri([(0, f), (.045, f * 3.2)], .05, [(0, 1), (.03, .9), (.05, 0)])
    return mix((blub(260), 0, .9), (blub(340), .06, .9), (blub(450), .115, .8), (soften(lfsr([(0, 5200), (.08, 10500), (.26, 3000)], .28, [(0, .2), (.05, 1), (.28, 0)]), .55), .05, .55))


def yarasa(v):
    """Zip yarasasi: ciyak ve iki kanat."""
    flap = lambda: lfsr([(0, 1900), (.03, 900)], .035, [(0, .3), (.01, 1), (.035, 0)])
    return mix((pulse([(0, 2500), (.09, 2050)], .1, .125, None, .12, 32), 0, .55), (flap(), .02, .7), (flap(), .09, .6))


def zipac(v):
    """Zip acilir: disler tek tek, giderek hizli."""
    parts, at = [], 0.0
    for i in range(16):
        parts.append((mix((lfsr([(0, 2600 + i * 420)], .012), 0, .7), (pulse([(0, 380 + i * 62)], .013, .25), 0, .6)), at, .55 + .03 * i))
        at += .026 - i * .001
    return mix(*parts, (tri([(0, 500), (.08, 90)], .1), at, .9), (lfsr([(0, 6000), (.08, 1500)], .09), at, .6))


# ---------------------------------------------------------------- Boss

def sihir(v):
    """Kurulum sihirbazi asasini sallar: tam ses merdiveni."""
    return mix((run([64, 68, 72, 76, 80, 84, 88, 92], .027, .125, .1), 0, .7), (run([60, 66, 70, 76, 82, 88], .036, .5, .08), .02, .3), (lfsr([(0, 3000), (.24, 11000)], .3, [(0, .1), (.22, .7), (.3, 0)], True), 0, .35))


def ileri(v):
    """"Ileri >" dugmesi iner."""
    return mix((tri([(0, 300), (.05, 90)], .065), 0, 1), (pulse([(0, note(76))], .035, .5), .012, .5), (pulse([(0, note(83))], .06, .5), .05, .5))


def yuzde(v):
    """%99: dolar, dolar, takilir ve coker."""
    climb = [(pulse([(0, note(52 + i * 2))], .04, .25), i * .042, .5) for i in range(12)]
    stuck = [(pulse([(0, note(76))], .035, .5), .53 + i * .075, .6) for i in range(4)]
    return mix(*climb, *stuck, (pulse([(0, 330), (.12, 160), (.34, 62)], .36, .5, None, .06, 26), .85, .8), (tri([(0, 150), (.3, 40)], .34), .85, 1), (lfsr([(0, 2400), (.3, 500)], .32), .85, .4))


def ofke(v):
    """Yeniden baslatma gerekiyor: hirlama yukselir, ekran carpar."""
    growl = pulse([(0, 62), (.55, 124)], .6, [(0, .5), (.3, .125), (.6, .5)], [(0, .3), (.5, 1), (.6, .8)], .09, 24)
    return mix((growl, 0, .7), (lfsr([(0, 500), (.55, 7000)], .58, [(0, .1), (.55, .9), (.58, 0)]), 0, .4), (tri([(0, 210), (.08, 70), (.5, 34)], .55), .58, 1.2), (lfsr([(0, 8000), (.3, 500)], .4), .58, .8),
               *[(pulse([(0, note(n))], .4, .5, [(0, .9), (.4, 0)]), .58, .3) for n in (40, 47, 52)])


# ---------------------------------------------------------------- Buldok ve arayuz

def buldok(v):
    """Buldok konusur: hiriltili, dusen tek hece."""
    a, b, vowel = ((250, 128, "a"), (225, 112, "o"), (275, 140, "u"))[v]
    return mix((mouth([(0, a * .85), (.02, a), (.13, b)], .14, vowel, .3, [(0, .3), (.015, 1), (.1, .8), (.14, 0)], .08, 38, .3, 3), 0, 1), (lfsr([(0, 1500), (.06, 700)], .06, [(0, .7), (.06, 0)]), 0, .22))


def disket(v):
    """Disket konusur: ince, iki basamakli hece; altinda surucu motorunun tiktigi duyulur."""
    a, b, vowel = ((430, 520, "e"), (470, 400, "u"), (390, 470, "o"))[v]
    return mix((mouth([(0, a), (.04, a), (.045, b), (.1, b * .94)], .11, vowel, .5, [(0, .4), (.01, 1), (.08, .8), (.11, 0)], .02, 30, .06, 3), 0, 1), (lfsr([(0, 4200)], .012, [(0, 1), (.012, 0)], True), 0, .3))


def dene(v):
    """Hic kullanilmamis agiz: once tik, sonra kafa kizaga takilir, sonra yarim hece."""
    tick = lambda k: mix((pulse([(0, 180 * k), (.02, 90 * k)], .025, .5, [(0, 1), (.025, 0)]), 0, 1), (lfsr([(0, 5200)], .012, short=True), 0, .6))
    if v == 0:
        return tick(1)
    if v == 1:
        return mix((pulse([(0, 96), (.12, 150), (.28, 118)], .3, [(0, .5), (.3, .15)], [(0, .2), (.05, 1), (.24, .8), (.3, 0)], .12, 28), 0, .8), (lfsr([(0, 900), (.3, 2600)], .3, [(0, .3), (.2, .7), (.3, 0)], True), 0, .35), (tick(1.2), .34, 1), (tick(1.4), .43, 1))
    return mix((mouth([(0, 210), (.06, 250), (.07, 190), (.16, 300)], .18, "u", .4, [(0, .3), (.02, 1), (.06, .1), (.08, 1), (.18, 0)], .1, 34, .25, 4), 0, 1), (tick(.8), .2, .8))


def kokla(v):
    """Hif hif: iki kisa, yukselen gurultu cekisi."""
    sniff = lambda k: lfsr([(0, 1500 * k), (.11, 5200 * k)], .13, [(0, 0), (.03, .5), (.1, 1), (.13, 0)])
    return soften(mix((sniff(1), 0, .9), (sniff(1.25), .17, 1)), .3)


def hav(v):
    """HAV HAV! Perde once firlar, sonra duser."""
    bark = lambda k: mix((mouth([(0, 300 * k), (.025, 620 * k), (.05, 560 * k), (.12, 230 * k)], .125, "a", .3, [(0, .5), (.015, 1), (.07, .9), (.125, 0)], .05, 45, .3, 3), 0, 1), (crush(lfsr([(0, 5200), (.04, 1800)], .045), 2, 4), 0, .35))
    return mix((bark(1), 0, 1), (bark(.86), .17, .85))


def kilit(v):
    """LOCK IN: hava cekilir, dipten vurur, hirilti kalir."""
    suck = lfsr([(0, 900), (.24, 10000)], .25, [(0, 0), (.24, .8), (.25, 0)])
    growl = soften(pulse([(0, 58), (.3, 52), (.95, 44)], 1.0, [(0, .5), (.5, .2), (1, .5)], [(0, 1), (.3, .6), (1, 0)], .08, 21), .35)
    return mix((suck, 0, .5), (tri([(0, 240), (.05, 74), (.6, 34)], .8), .25, 1.4), (lfsr([(0, 9000), (.2, 700)], .3), .25, .7), (growl, .27, .8), (pulse([(0, note(45))], .6, .125, [(0, .7), (.6, 0)]), .25, .3), (lfsr([(0, 11000)], .07, short=True), .25, .5))


def para(v):
    """Kisa ve yumusak: arka arkaya cok calar, oyun her seferinde biraz tizlestirir."""
    return soften(mix((tri([(0, note(74))], .03, [(0, 1), (.03, .7)]), 0, 1), (tri([(0, note(79))], .09, [(0, 1), (.03, .6), (.09, 0)]), .026, 1)), .35)


def al(v):
    """Pano ya da kart satin alindi."""
    return mix((run([72, 76, 81], .04, .25, .12), 0, .8), (tri([(0, note(57))], .13), 0, .7), (lfsr([(0, 8000)], .015), 0, .4))


def ret(v):
    """Olmaz: iki kalin bip."""
    return mix((pulse([(0, note(52))], .06, .5, [(0, 1), (.06, .5)]), 0, .8), (pulse([(0, note(48))], .11, .5, [(0, 1), (.11, 0)]), .08, .8))


THREE = (kes, et, buldok, disket, dene)
NAMES = (kes, et, ol, vur, siper, zipla, kon, adim, kay, atil, basamak, kapi, kopya, yapis, sok, karisim, top, hayalet, bulas, sis, patla, me, mo, pencere, carpi, balik, yarasa, zipac, sihir, ileri, yuzde, ofke, buldok, disket, dene, kokla, hav, kilit, para, al, ret)
base.SOUNDS.update({"w3_" + f.__name__: (f, 3 if f in THREE else 1) for f in NAMES})


def job(work):
    return base.render(work)


if __name__ == "__main__":
    names = ["w3_" + n for n in sys.argv[1:]] or ["w3_" + f.__name__ for f in NAMES]
    with Pool(4) as pool:
        print("\n".join(pool.map(job, [(n, v, base.SOUNDS[n][1]) for n in names for v in range(base.SOUNDS[n][1])], chunksize=2)))
