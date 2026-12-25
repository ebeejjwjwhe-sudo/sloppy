# World 3, 3. kat (Resimlerim) seslerini uretir:  python -X utf8 tools/build_sfx_kat3.py [ad...]
# Ad: w3_ on eki olmadan (ornek: tirnak cit basyapit_giris). Yardimcilar build_sfx3.py'dendir (pulse, tri, lfsr, mouth).
# Tarz: kuru, kisa, 8-bit ve ucube; gercek calgi, kayit, zurna/saz/darbuka/Hicaz yok. dB ayarlari W3Audio.DB'dedir.
import array
import math
import os
import random
import sys
import wave
from multiprocessing import Pool

from build_sfx3 import (
    RATE,
    base,
    crush,
    lfsr,
    mix,
    mouth,
    note,
    pulse,
    ramp,
    resonate,
    run,
    soften,
    tri,
)


# ---------------------------------------------------------------- dongu yardimcilari

def loop_wrap(buf, length, blend=1323):
    """Gurultu parcasini basina esit guclu bindirip tikirtisiz dongu yapar."""
    blend = min(blend, length, len(buf) - length)
    out = list(buf[:length])
    for i in range(blend):
        angle = i / blend * math.pi * 0.5
        out[i] = out[i] * math.sin(angle) + buf[length + i] * math.cos(angle)
    return out


def cyclic_soften(buf, amount):
    """Dongu sinirinda filtre sicramasi olmasin diye iki tur yumusatip ikinciyi alir."""
    return soften(buf + buf, amount)[len(buf):]


# ---------------------------------------------------------------- parkur ve hareket (Resimlerim)

def tirnak(v):
    """Tirnaga takilma: cerceve civisine oturan kuru, keskin cengel tikirtisi."""
    return mix(
        (lfsr([(0, 8600), (.024, 3400)], .028, [(0, 1), (.028, 0)], short=True), 0, .75),
        (pulse([(0, 520), (.022, 1180), (.065, 920)], .07, .125, [(0, 1), (.03, .75), (.07, 0)]), .004, .65),
        (tri([(0, 340), (.05, 195)], .055, [(0, 1), (.055, 0)]), 0, .85),
    )


def tavan_cek(v):
    """Tavanda cekilme: tizsiz, kesintisiz donen 0.40 sn'lik tel ve civi surtunme dongusu."""
    sec = .4
    length = int(sec * RATE)  # 8820 ornek; 135 Hz = 54 tam dalga, 270 Hz = 108 tam dalga, 10 Hz = 4 tam vurus.
    rail_env = [(0.0, .74), (.05, 1.0), (.10, .74), (.15, 1.0), (.20, .74), (.25, 1.0), (.30, .74), (.35, 1.0), (.40, .74)]
    duty_wave = [(0.0, .125), (.10, .22), (.20, .125), (.30, .22), (.40, .125)]
    hum = tri([(0, 135.0)], sec, rail_env)
    whine = pulse([(0, 270.0)], sec, duty_wave, rail_env)
    raw = loop_wrap(lfsr([(0, 2500)], .48, [(0, 1), (.48, 1)], short=True), length, 1323)
    scrape = [raw[i] * (.72 + .28 * math.cos(math.tau * 10.0 * i / RATE)) for i in range(length)]
    return cyclic_soften(mix((hum, 0, .95), (whine, 0, .26), (scrape, 0, .42)), .34)


def avuc(v):
    """Avuc kapanisi: Disket'i icine toplayan boguk, kapanan etsi kavrama."""
    return soften(mix(
        (tri([(0, 380), (.05, 220), (.12, 132)], .13, [(0, .4), (.02, 1), (.13, 0)]), 0, 1.1),
        (lfsr([(0, 2600), (.09, 850)], .10, [(0, .3), (.025, 1), (.10, 0)]), 0, .55),
        (pulse([(0, 270), (.045, 215), (.10, 172)], .11, .5, [(0, .2), (.03, .85), (.11, 0)]), .02, .45),
    ), .44)


def birak(v):
    """'BIRAK!' hazir sesi: avuc dolunca net duyulan iki notali parlak yesil isik biplemesi."""
    return mix(
        (run([79, 86], .042, .25, .10), 0, .85),
        (pulse([(0, note(91))], .055, .125, [(0, .8), (.055, 0)]), .046, .35),
        (lfsr([(0, 9200)], .025, [(0, .7), (.025, 0)], short=True), .042, .30),
    )


def cit(v):
    """CIT firlatma: once kuru parmak saklamasi, ardindan yukari yayli firlayis."""
    return mix(
        (lfsr([(0, 11200), (.018, 2200)], .022, [(0, 1), (.022, 0)]), 0, 1.0),
        (tri([(0, 780), (.026, 185)], .03, [(0, 1), (.03, 0)]), 0, .95),
        (pulse([(0, 310), (.04, 680), (.11, 1260)], .115, .25, [(0, .9), (.07, .7), (.115, 0)]), .018, .65),
        (tri([(0, 240), (.09, 640)], .095, [(0, .8), (.095, 0)]), .02, .55),
    )


def firca_yukari(v):
    """Firca yukari: Bos Tuval'de yukari kalkan hafif, tizi torpulenmis kil savrulmasi."""
    return soften(mix(
        (lfsr([(0, 2200), (.085, 7400)], .095, [(0, .2), (.02, 1), (.095, 0)]), 0, .75),
        (tri([(0, 350), (.09, 860)], .10, [(0, .9), (.06, .7), (.10, 0)]), 0, .85),
        (pulse([(0, 440), (.08, 920)], .085, .125, [(0, .7), (.085, 0)]), .008, .28),
    ), .45)


def firca_asagi(v):
    """Firca asagi: Bos Tuval'de asagi inen daha dolgun ve tok firca darbesi."""
    return soften(mix(
        (lfsr([(0, 5800), (.09, 1400)], .10, [(0, .25), (.02, 1), (.10, 0)]), 0, .75),
        (tri([(0, 580), (.09, 195)], .105, [(0, 1), (.06, .7), (.105, 0)]), 0, .95),
        (pulse([(0, 420), (.085, 172)], .09, .5, [(0, .75), (.09, 0)]), .006, .30),
    ), .42)


def cetvel(v):
    """Cetvel atilmasi: tahta cetvel kenar carpisi ve dumduz titreyen yatay kayma."""
    return soften(mix(
        (lfsr([(0, 7400), (.024, 2400)], .028, [(0, 1), (.028, 0)]), 0, .85),
        (tri([(0, 450), (.04, 210)], .048, [(0, 1), (.048, 0)]), 0, .95),
        (pulse([(0, 330), (.06, 490), (.21, 520)], .22, .25, [(0, .85), (.15, .65), (.22, 0)], .045, 34), .012, .62),
        (lfsr([(0, 3200), (.20, 4600)], .21, [(0, .15), (.05, .45), (.21, 0)], short=True), .02, .28),
    ), .48)


def silgi(v):
    """Silgiye degme: kagitta iki kez 'firt-firt' lastik surtunmesi ve tazelenme tinisi."""
    rub1 = mix(
        (lfsr([(0, 3400), (.055, 1700)], .06, [(0, .2), (.02, 1), (.06, 0)]), 0, .8),
        (pulse([(0, 620), (.05, 470)], .055, .5, [(0, .3), (.02, .7), (.055, 0)]), 0, .32),
    )
    rub2 = mix(
        (lfsr([(0, 1900), (.055, 3900)], .06, [(0, .2), (.02, 1), (.06, 0)]), 0, .8),
        (pulse([(0, 500), (.05, 710)], .055, .5, [(0, .3), (.02, .7), (.055, 0)]), 0, .32),
    )
    return soften(mix(
        (rub1, 0, .95),
        (rub2, .065, .9),
        (tri([(0, note(84))], .055, [(0, .9), (.055, 0)]), .11, .55),
    ), .48)


def islak_boya(v):
    """Islak boyaya degme: vick diye sican boya lekesi, iki damla ve bozulan hata kaymasi."""
    raw_splat = lfsr([(0, 4200), (.11, 1100)], .12, [(0, 1), (.05, .75), (.12, 0)])
    wet = crush(mix((resonate(raw_splat, 920, 260), 0, 1.4), (resonate(raw_splat, 1950, 420), 0, .9)), 3, 5)
    drop1 = tri([(0, 310), (.04, 760)], .045, [(0, 1), (.025, .85), (.045, 0)])
    drop2 = tri([(0, 250), (.04, 610)], .045, [(0, 1), (.025, .85), (.045, 0)])
    return soften(mix(
        (tri([(0, 460), (.08, 92)], .095, [(0, 1), (.095, 0)]), 0, 1.05),
        (wet, 0, .75),
        (drop1, .065, .62),
        (drop2, .125, .52),
        (pulse([(0, 340), (.18, 152)], .19, .5, [(0, .75), (.19, 0)], .04, 18), .04, .45),
    ), .52)


def cirt(v):
    """CIRT tavana yapisma: dokuz hizli cirt-cirt disi ve tavana kilitlenen tok vurus."""
    teeth = [
        (lfsr([(0, 1800 + i * 560)], .0095, [(0, 1), (.0095, .2)]), i * .012, .65 + .035 * i)
        for i in range(9)
    ]
    return mix(
        *teeth,
        (pulse([(0, 260), (.11, 680)], .115, .25, [(0, .4), (.08, 1), (.115, 0)], .06, 42), 0, .48),
        (tri([(0, 270), (.04, 115)], .045, [(0, 1), (.045, 0)]), .105, 1.0),
    )


# ---------------------------------------------------------------- Kat 3 avlari (Resimlerim)

def el_yuru(v):
    """Alti parmakli el yurumesi: kisa, kuru, yormayan uc parmak ucu tikirtisi."""
    taps = []
    for at, f0, f1 in ((0.0, 390, 210), (.026, 470, 240), (.054, 340, 180)):
        taps.append((tri([(0, f0), (.018, f1)], .02, [(0, 1), (.02, 0)]), at, .85))
        taps.append((lfsr([(0, 4200)], .01, [(0, .8), (.01, 0)]), at, .42))
    return soften(mix(*taps), .44)


def el_vur(v):
    """Alti parmakli el vurulma: eklem kutlemesi ve sikismis kisa ciyak."""
    return soften(mix(
        (lfsr([(0, 6800), (.024, 1800)], .028, [(0, 1), (.028, 0)]), 0, .8),
        (tri([(0, 320), (.05, 112)], .06, [(0, 1), (.06, 0)]), 0, .95),
        (mouth([(0, 560), (.065, 370)], .072, "e", .25, [(0, .3), (.012, 1), (.072, 0)], .04, 32, .12, 3), .012, .62),
    ), .5)


def el_ol(v):
    """Alti parmakli el olumu: alti parmak tek tek kivrilip patlar, sonra pelte gibi duser."""
    fingers = [
        (pulse([(0, 820 - i * 95), (.02, 620 - i * 75)], .022, .25, [(0, 1), (.022, 0)]), i * .025, .75 - .05 * i)
        for i in range(6)
    ]
    return soften(mix(
        *fingers,
        (lfsr([(0, 4800), (.15, 1100)], .16, [(0, .5), (.04, .9), (.16, 0)]), .02, .45),
        (tri([(0, 195), (.11, 58)], .12, [(0, 1), (.12, 0)]), .155, 1.05),
    ), .5)


def portre_homur(v):
    """Portre homurdanmasi: burnu havada tablonun iki heceli boguk miriltisi ve cerceve gicirtisi."""
    s1 = mouth([(0, 142), (.04, 158), (.11, 124)], .11, "o", .4, [(0, 0), (.018, .9), (.08, .85), (.11, 0)], .03, 20, .18, 4)
    s2 = mouth([(0, 128), (.05, 114), (.16, 86)], .16, "u", .45, [(0, 0), (.02, 1), (.11, .85), (.16, 0)], .04, 17, .24, 4)
    creak = lfsr([(0, 1300), (.12, 820)], .14, [(0, .2), (.04, .7), (.14, 0)], short=True)
    return soften(mix((s1, 0, .95), (s2, .115, 1.0), (creak, .02, .22)), .55)


def portre_ol(v):
    """Portre olumu: ahsap cerceve catlar, bez yirtilir, tablo son kez oflar."""
    return soften(mix(
        (lfsr([(0, 4400), (.06, 950)], .07, [(0, 1), (.07, 0)]), 0, .9),
        (tri([(0, 290), (.04, 95)], .048), 0, .95),
        (tri([(0, 240), (.04, 78)], .048), .045, .8),
        (lfsr([(0, 2200), (.06, 7800), (.14, 1700)], .15, [(0, .3), (.05, 1), (.15, 0)]), .06, .68),
        (mouth([(0, 175), (.08, 122), (.22, 68)], .23, "o", .4, [(0, .3), (.02, 1), (.15, .7), (.23, 0)], .035, 14, .2, 4), .10, .82),
    ), .54)


def taslak_vur(v):
    """Taslak vurulma: kuru kursun kalem cizigi ve ince kagit fiskelemesi."""
    return soften(mix(
        (lfsr([(0, 5400), (.03, 8800), (.065, 3400)], .07, [(0, .4), (.012, 1), (.07, 0)], short=True), 0, .85),
        (pulse([(0, 980), (.042, 610)], .046, .125, [(0, .9), (.046, 0)]), 0, .55),
        (tri([(0, 420), (.03, 250)], .035, [(0, .7), (.035, 0)]), .004, .42),
    ), .48)


def taslak_ol(v):
    """Taslak olumu: burusan kagit citirtisi ve ustu hizla karalanan cizgi sesi."""
    crinkle = [(lfsr([(0, 4200 - i * 520)], .036, [(0, .9), (.036, .15)]), i * .038, .75 - .08 * i) for i in range(4)]
    scribble = pulse(
        [(0, 1140), (.04, 720), (.08, 860), (.13, 420), (.19, 210)],
        .195,
        .125,
        [(0, .85), (.13, .65), (.195, 0)],
        .05,
        36,
    )
    return soften(mix(*crinkle, (scribble, .02, .62)), .5)


def silgi_vur(v):
    """Silgi yaratigi vurulma: esnek lastik ciyaklamasi ve kaucuk sekmesi."""
    return soften(mix(
        (pulse([(0, 280), (.032, 540), (.092, 235)], .096, .5, [(0, .9), (.05, .8), (.096, 0)], .03, 28), 0, .72),
        (tri([(0, 210), (.03, 350), (.08, 148)], .086, [(0, 1), (.086, 0)]), 0, .95),
        (lfsr([(0, 2400), (.04, 1500)], .045, [(0, .6), (.045, 0)]), 0, .42),
    ), .52)


def silgi_ol(v):
    """Silgi yaratigi olumu: lastik gerilip kopar, ardindan masaya yedi silgi kirintisi dokulur."""
    crumbs = []
    for i, f in enumerate((720, 540, 880, 490, 660, 430, 580)):
        at = .095 + i * .023
        crumbs.append((tri([(0, f), (.016, f * .72)], .018, [(0, 1), (.018, 0)]), at, .65 - .05 * i))
        crumbs.append((lfsr([(0, 3200 + i * 240)], .012, [(0, .7), (.012, 0)]), at, .35 - .03 * i))
    return soften(mix(
        (pulse([(0, 260), (.055, 690), (.105, 175)], .11, .5, [(0, .8), (.06, 1), (.11, 0)], .04, 24), 0, .82),
        (lfsr([(0, 5200), (.05, 1900)], .055, [(0, .8), (.055, 0)]), .05, .55),
        *crumbs,
    ), .52)


def kedi_miyav(v):
    """Altin kedi miyavi: ucube 8-bit 'm-i-y-a-a-v' ve hafif altin pariltisi."""
    m1 = mouth([(0, 440), (.03, 620), (.11, 900), (.13, 880)], .13, "e", .25, [(0, 0), (.025, .9), (.09, 1), (.13, 0)], .02, 16, .07, 3)
    m2 = mouth([(0, 890), (.05, 860), (.14, 690), (.17, 610)], .17, "a", .3, [(0, 0), (.035, 1), (.12, .9), (.17, 0)], .03, 14, .09, 3)
    m3 = mouth([(0, 620), (.06, 520), (.13, 420)], .13, "o", .35, [(0, 0), (.025, .85), (.08, .6), (.13, 0)], .02, 12, .11, 3)
    return soften(mix(
        (m1, 0, .95),
        (m2, .08, 1.0),
        (m3, .19, .88),
        (pulse([(0, note(96))], .045, .125, [(0, .7), (.045, 0)]), .05, .16),
        (pulse([(0, note(100))], .055, .125, [(0, .7), (.055, 0)]), .115, .16),
    ), .58)


def kedi_ol(v):
    """Altin kedi olumu: saskin 'mrr-yov!' ve altin ucube yakalama zil selalesi."""
    chirp = mouth([(0, 860), (.05, 960), (.15, 410)], .16, "e", .25, [(0, .4), (.02, 1), (.16, 0)], .04, 24, .1, 3)
    # G major uclusu: {G, B, D}, Hicaz araligi yok.
    shine = run([79, 83, 86, 91, 95], .038, .125, .12)
    return soften(mix(
        (chirp, 0, .82),
        (shine, .07, .78),
        (tri([(0, note(67))], .24, [(0, .9), (.15, .6), (.24, 0)]), .07, .65),
        (lfsr([(0, 9600), (.12, 4200)], .14, [(0, .4), (.14, 0)], short=True), .08, .28),
    ), .58)


# ---------------------------------------------------------------- iki yeni para (Kat 3)

def para_galeri(v):
    """Galeri parasi (Alti Parmak Galerisi): arka arkaya yormayan, ince cam-cerceve altili tinisi."""
    return soften(mix(
        (tri([(0, note(76))], .026, [(0, 1), (.026, .65)]), 0, 1.0),
        (tri([(0, note(85))], .082, [(0, 1), (.03, .6), (.082, 0)]), .022, 1.0),
        (pulse([(0, note(88))], .032, .125, [(0, .7), (.032, 0)]), .024, .22),
    ), .34)


def para_tuval(v):
    """Tuval parasi (Bos Tuval): yumusak, ziplamali boya damlasi 'plip' sesi."""
    return soften(mix(
        (tri([(0, 290), (.04, 660)], .044, [(0, .9), (.044, .7)]), 0, .95),
        (tri([(0, note(81))], .072, [(0, 1), (.025, .65), (.072, 0)]), .038, 1.0),
        (pulse([(0, note(69))], .032, .5, [(0, .6), (.032, 0)]), .006, .20),
    ), .32)


# ---------------------------------------------------------------- Boss BASYAPIT

def basyapit_giris(v):
    """Boss BASYAPIT girisi: pes ve topallayan uc adim, gicirdayan cerceve, sonda yanlis tuslu kibirli tek pes akor."""
    # Yalniz {C, D, G} (kok, buyuk ikili, besli): yarim ses, genis aralik ve yukselen arpej yok.
    def stomp(midi, dur, hit_hi, hit_lo, grit_hi, grit_lo, weight, short_grit=False):
        body = tri([(0, hit_hi), (min(.045, dur * .32), note(midi)), (dur, hit_lo)], dur, [(0, 1), (dur * .6, .78), (dur, 0)])
        tone = soften(pulse([(0, note(midi))], dur * .86, .5, [(0, .92), (dur * .48, .66), (dur * .86, 0)]), .52)
        scuff = lfsr([(0, grit_hi), (dur * .5, grit_lo)], dur * .54, [(0, 1), (dur * .2, .65), (dur * .54, 0)], short=short_grit)
        return mix((body, 0, 1.05 * weight), (tone, 0, .44 * weight), (scuff, 0, .56 * weight))

    step1 = stomp(36, .15, 145, 52, 1900, 520, 1.0)
    step2 = stomp(38, .095, 165, 64, 2600, 950, .72, short_grit=True)
    step3 = stomp(36, .165, 160, 46, 2400, 480, 1.15)

    # Cerceve gicirtisi: cubuk-kayma (stick-slip) darbe dizisi + iki kuru ahsap govde rezonansi.
    creak_raw = pulse([(0, 24), (.10, 48), (.21, 20)], .24, .125, [(0, 1), (.24, 1)])
    creak_imp = [0.0] + [creak_raw[i] - creak_raw[i - 1] for i in range(1, len(creak_raw))]
    creak_imp = [creak_imp[i] * ramp([(0, .35), (.06, 1.0), (.18, .88), (.24, 0)], i / RATE) for i in range(len(creak_imp))]
    wood_a = resonate(creak_imp, 360, 90)
    wood_b = resonate(creak_imp, 710, 140)
    creak_wood = crush([wood_a[i] + .7 * wood_b[i] for i in range(len(creak_imp))], 2, 4)
    creak_grit = lfsr([(0, 2200), (.11, 1300), (.23, 2800)], .24, [(0, .2), (.08, .7), (.19, .55), (.24, 0)], short=True)
    settle_tock = mix(
        (tri([(0, 420), (.02, 220)], .024, [(0, 1), (.024, 0)]), 0, .55),
        (lfsr([(0, 3600)], .014, [(0, .8), (.014, 0)], short=True), 0, .35),
    )

    # Kibirli ama yanlis tusa basmis tek pes akor: C2+G2+C3 guc akorunun icine ayni oktavda D2 ve D3 cakilir.
    chord_env = [(0, 1), (.26, .82), (.44, 0)]
    chord_tones = soften(mix(
        (pulse([(0, note(36))], .44, .5, chord_env), 0, .46),
        (pulse([(0, note(38))], .44, .5, chord_env), 0, .38),
        (pulse([(0, note(43))], .44, .5, chord_env), 0, .42),
        (pulse([(0, note(48))], .44, .25, chord_env), 0, .40),
        (pulse([(0, note(50))], .44, .25, chord_env), 0, .44),
    ), .62)
    chord_sub = tri([(0, 165), (.04, note(36)), (.44, note(36))], .44, [(0, 1), (.26, .8), (.44, 0)])
    chord_hit = lfsr([(0, 3400), (.09, 520)], .10, [(0, .95), (.03, .55), (.10, 0)])

    return mix(
        (step1, 0.0, 1.0),
        (step2, .27, 1.0),
        (step3, .43, 1.0),
        (creak_wood, .54, .92),
        (creak_grit, .54, .24),
        (settle_tock, .75, .75),
        (chord_sub, .82, 1.12),
        (chord_hit, .82, .48),
        (chord_tones, .82, 1.0),
    )


def basyapit_firca(v):
    """Boss BASYAPIT firca savurma: dev fircanin havayi bicen genis savrusu ve boya kamcisi."""
    whip = crush(resonate(lfsr([(0, 3400), (.07, 8200)], .08, [(0, .5), (.02, 1), (.08, 0)]), 1400, 380), 3, 5)
    return soften(mix(
        (lfsr([(0, 1400), (.11, 7800), (.24, 1100)], .25, [(0, .2), (.10, 1), (.25, 0)]), 0, .9),
        (tri([(0, 420), (.09, 250), (.21, 96)], .22, [(0, .7), (.08, 1), (.22, 0)]), 0, 1.0),
        (pulse([(0, 520), (.11, 175)], .12, .25, [(0, .9), (.12, 0)], .05, 30), .085, .52),
        (whip, .09, .55),
    ), .56)


def basyapit_ofke(v):
    """Boss BASYAPIT ofkesi: yirtilan tuval, yukselip patlayan sanatci krizi ve ciglik."""
    growl = pulse([(0, 56), (.45, 132)], .48, [(0, .5), (.24, .125), (.48, .5)], [(0, .35), (.42, 1), (.48, .8)], .09, 26)
    rip = lfsr([(0, 1100), (.44, 8600)], .46, [(0, .15), (.40, 1), (.46, 0)])
    roar = mouth([(0, 110), (.16, 178), (.38, 74)], .40, "a", .4, [(0, .4), (.05, 1), (.28, .85), (.40, 0)], .06, 22, .35, 4)
    # {F, B} triton guc akoru: gergin ama Hicaz degil.
    clash = [(pulse([(0, note(n))], .40, .5, [(0, .95), (.40, 0)]), .48, .32) for n in (41, 47, 53)]
    return mix(
        (growl, 0, .72),
        (rip, 0, .52),
        (tri([(0, 220), (.07, 68), (.40, 34)], .44), .48, 1.25),
        (lfsr([(0, 8500), (.28, 600)], .34), .48, .78),
        (roar, .50, .78),
        *clash,
    )


def basyapit_darbe(v):
    """Boss BASYAPIT darbe: hizli kesiste kulagi yormayan gergin tuval ve ahsap cerceve tokmagi."""
    return soften(mix(
        (tri([(0, 215), (.08, 66)], .095, [(0, 1), (.095, 0)]), 0, 1.15),
        (lfsr([(0, 3800), (.045, 1200)], .05, [(0, .9), (.05, 0)]), 0, .62),
        (pulse([(0, 195), (.055, 128)], .062, .5, [(0, .8), (.062, 0)]), .008, .45),
    ), .42)


def basyapit_olum(v):
    """Boss BASYAPIT olumu: cerceve parcalanir, pentatonik cokusun ardindan komik ve abartili bir ic cekisle soner."""
    # {C, D, F, G} pentatonik inis: Hicaz araligi yok.
    collapse = run([72, 67, 65, 62, 60, 55, 53, 48], .055, .25, .18)
    cracks = [
        (lfsr([(0, 7400 - i * 1400), (.08, 1200)], .09, [(0, 1), (.09, 0)], short=True), .12 + i * .17, .55)
        for i in range(3)
    ]
    sigh_gasp = mouth(
        [(0, 195), (.06, 275), (.16, 235)],
        .16,
        "o",
        .35,
        [(0, 0), (.025, 1), (.11, .9), (.16, 0)],
        .055,
        18,
        .16,
        4,
    )
    sigh_deflate = mouth(
        [(0, 235), (.11, 155), (.24, 92), (.34, 56)],
        .34,
        "u",
        .4,
        [(0, 0), (.04, 1), (.24, .82), (.34, 0)],
        .09,
        16,
        .22,
        4,
    )
    sigh_squeak = mouth(
        [(0, 170), (.034, 350), (.068, 210)],
        .068,
        "e",
        .25,
        [(0, .2), (.014, 1), (.068, 0)],
        .035,
        28,
        .12,
        3,
    )
    return mix(
        (lfsr([(0, 9500), (.24, 1100)], .26, [(0, 1), (.08, .75), (.26, 0)]), 0, .92),
        (tri([(0, 240), (.08, 86), (.32, 38)], .35), 0, 1.15),
        (collapse, .08, .72),
        *cracks,
        (sigh_gasp, .61, .78),
        (sigh_deflate, .73, .84),
        (sigh_squeak, 1.085, .56),
        (tri([(0, 190), (.06, 65)], .075), 1.14, .85),
        (lfsr([(0, 3600), (.07, 1100)], .08, [(0, .7), (.08, 0)]), 1.14, .48),
    )


# ---------------------------------------------------------------- kayit ve uretim

LOOPS = {"w3_tavan_cek"}
NAMES = (
    tirnak,
    tavan_cek,
    avuc,
    birak,
    cit,
    firca_yukari,
    firca_asagi,
    cetvel,
    silgi,
    islak_boya,
    cirt,
    el_yuru,
    el_vur,
    el_ol,
    portre_homur,
    portre_ol,
    taslak_vur,
    taslak_ol,
    silgi_vur,
    silgi_ol,
    kedi_miyav,
    kedi_ol,
    para_galeri,
    para_tuval,
    basyapit_giris,
    basyapit_firca,
    basyapit_ofke,
    basyapit_darbe,
    basyapit_olum,
)
KAT3 = {"w3_" + f.__name__: (f, 1) for f in NAMES}
base.SOUNDS.update(KAT3)


def render_loop(work):
    """Dongu seslerini son 90 ornegi kisip tikirtiya yol acmadan yazar."""
    name, v, count = work
    random.seed(name + str(v))
    buf = base.SOUNDS[name][0](v)
    mean = sum(buf) / len(buf)
    buf = [x - mean for x in buf]
    gain = .26 / max(1e-6, base.level_of(buf))
    data = array.array("h", (int(32000 * .9 * math.tanh(x * gain / .9)) for x in buf))
    file = name + ("_%d" % v if count > 1 else "") + ".wav"
    with wave.open(os.path.join(base.ROOT, file), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(data.tobytes())
    return "%-20s %.2f sn  tepe %.2f  rms %.2f  [dongu]" % (file, len(buf) / RATE, max(map(abs, data)) / 32768, base.level_of(data) / 32768)


def job(work):
    return render_loop(work) if work[0] in LOOPS else base.render(work)


if __name__ == "__main__":
    os.makedirs(base.ROOT, exist_ok=True)
    if sys.argv[1:]:
        names = [n if n.startswith("w3_") else "w3_" + n for n in sys.argv[1:]]
        missing = [n for n in names if n not in KAT3]
        if missing:
            raise SystemExit("Bilinmeyen ses: %s\nSecenekler: %s" % (", ".join(missing), " ".join(f.__name__ for f in NAMES)))
    else:
        names = ["w3_" + f.__name__ for f in NAMES]
    works = [(n, v, base.SOUNDS[n][1]) for n in names for v in range(base.SOUNDS[n][1])]
    if len(works) == 1:
        print(job(works[0]))
    else:
        with Pool(min(4, len(works))) as pool:
            print("\n".join(pool.map(job, works, chunksize=2)))
