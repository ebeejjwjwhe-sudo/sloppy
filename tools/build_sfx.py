# Tum ses efektlerini uretir:  python -X utf8 tools/build_sfx.py [ad...]
# Orkestra: darbuka, cay bardagi, tef, saz, zurna, kazoo, yay, koli bandi, kepenk ve agizdan cikan sesler.
# Her ses bir fonksiyondur ve ornek listesi dondurur. Kayit yok, hepsi hesapla uretilir.
import array
import math
import os
import random
import sys
import wave
from multiprocessing import Pool

RATE = 22050
TAU = math.tau


# ---------------------------------------------------------------- yardimcilar

def frames(sec):
    return range(int(sec * RATE))


def mix(*parts):
    """(ornekler, baslangic sn, kazanc) parcalarini ust uste koyar."""
    out = [0.0] * max(int(at * RATE) + len(buf) for buf, at, _ in parts)
    for buf, at, gain in parts:
        k = int(at * RATE)
        for i, v in enumerate(buf):
            out[k + i] += v * gain
    return out


def ramp(points, t):
    """[(zaman, deger), ...] arasinda dogrusal gecis."""
    for (t0, a), (t1, b) in zip(points, points[1:]):
        if t < t1:
            return a + (b - a) * max(0.0, (t - t0) / (t1 - t0))
    return points[-1][1]


def edges(t, dur, attack=.004, release=.03):
    return min(1.0, t / attack, max(0.0, (dur - t) / release))


def resonate(buf, freq, width):
    """Tek rezonans: agiz boslugu ya da metal govde."""
    r = math.exp(-math.pi * width / RATE)
    a, b = 2 * r * math.cos(TAU * freq / RATE), -r * r
    y1 = y2 = 0.0
    out = []
    for v in buf:
        y = v * (1 - r) + a * y1 + b * y2
        y2, y1 = y1, y
        out.append(y)
    return out


def soften(buf, amount):
    y, out = 0.0, []
    for v in buf:
        y += (v - y) * amount
        out.append(y)
    return out


def noise(sec):
    return [random.uniform(-1, 1) for _ in frames(sec)]


# ---------------------------------------------------------------- calgilar

def dum(f=95, sec=.2, drop=2.2):
    """Darbukanin ortasi."""
    phase, out = 0.0, []
    for i in frames(sec):
        t = i / RATE
        phase += TAU * f * (1 + drop * math.exp(-t * 55)) / RATE
        out.append(math.sin(phase) * math.exp(-t * 4.2 / sec) * min(1, i / 12))
    return out


def tek(f=900, sec=.07):
    """Darbukanin kenari."""
    modes = [(1, 1), (1.62, .6), (2.41, .45), (3.3, .2)]
    return [(sum(g * math.sin(TAU * f * m * i / RATE) for m, g in modes) + random.uniform(-.7, .7) * math.exp(-i / 60)) * math.exp(-i / RATE * 5.5 / sec) for i in frames(sec)]


def clink(f=1700, sec=.25, bright=1.0):
    """Cay kasigi ince belliye degdi."""
    modes = [(1, 1, 5), (2.74, .5 * bright, 8), (5.2, .22 * bright, 13)]
    return [sum(g * math.sin(TAU * f * m * i / RATE) * math.exp(-i / RATE * d / sec) for m, g, d in modes) * min(1, i / 20) for i in frames(sec)]


def jingle(sec=.16):
    """Tef zili."""
    pairs = [(random.uniform(3600, 7800), random.uniform(0, TAU)) for _ in range(9)]
    return [sum(math.sin(TAU * f * i / RATE + p) for f, p in pairs) / 9 * math.exp(-i / RATE * 6 / sec) * (.6 + .4 * math.sin(i / RATE * TAU * 38)) for i in frames(sec)]


def saz(f, sec=.4, bright=.55):
    """Telli calgi (Karplus-Strong)."""
    size = max(2, int(RATE / f))
    line = soften([random.uniform(-1, 1) for _ in range(size)], bright)
    out = []
    for i in frames(sec):
        v = line[i % size]
        line[i % size] = .497 * (v + line[(i + 1) % size])
        out.append(v * edges(i / RATE, sec, .001, .05))
    return out


def reed(curve, sec, buzz=3.0, tones=((900, 180), (2300, 320)), vibrato=.018, rate=6.5, release=.04):
    """Zurna ve kazoo ailesi: vizildayan kaynak + iki rezonans."""
    phase, raw = 0.0, []
    for i in frames(sec):
        t = i / RATE
        f = ramp(curve, t) * (1 + vibrato * math.sin(TAU * rate * t) * min(1, t * 8))
        phase = (phase + f / RATE) % 1
        raw.append(math.tanh(buzz * (2 * phase - 1 + .4 * math.sin(TAU * phase))))
    body = [resonate(raw, f, w) for f, w in tones]
    return [(.18 * raw[i] + sum(b[i] for b in body) * 1.4) * edges(i / RATE, sec, .008, release) for i in range(len(raw))]


def kazoo(curve, sec, **more):
    return reed(curve, sec, 2.0, ((650, 260), (1500, 300)), .03, 7.5, **more)


VOWEL = {"a": ((760, 90), (1250, 110), (2600, 170)), "e": ((520, 80), (1850, 110), (2550, 170)), "o": ((480, 80), (860, 90), (2500, 170)), "u": ((330, 70), (760, 90), (2300, 170))}


def voice(curve, sec, vowel="a", breath=.12, attack=.012, release=.05):
    """Agizdan cikan ses."""
    phase, raw = 0.0, []
    for i in frames(sec):
        t = i / RATE
        phase = (phase + ramp(curve, t) * (1 + .012 * math.sin(TAU * 27 * t)) / RATE) % 1
        raw.append((1 - phase) ** 3 * 2 - .5 + random.uniform(-breath, breath))
    body = [resonate(raw, f, w) for f, w in VOWEL[vowel]]
    return [(body[0][i] + .7 * body[1][i] + .3 * body[2][i]) * 3 * edges(i / RATE, sec, attack, release) for i in range(len(raw))]


def boing(f=190, sec=.3, wobble=16, rise=1.6):
    """Kapi stoperi yayi."""
    phase, out = 0.0, []
    for i in frames(sec):
        t = i / RATE
        phase += TAU * f * (1 + (rise - 1) * t / sec + .32 * math.exp(-t * 5 / sec) * math.sin(TAU * wobble * t)) / RATE
        out.append((math.sin(phase) + .35 * math.sin(2 * phase) + .15 * math.sin(3 * phase)) * math.exp(-t * 3.4 / sec) * min(1, i / 40))
    return out


def plop(f=260, top=980, sec=.07):
    """Damla ya da mantar patlamasi."""
    phase, out = 0.0, []
    for i in frames(sec):
        t = i / RATE / sec
        phase += TAU * (f + (top - f) * t * t) / RATE
        out.append(math.sin(phase) * math.sin(math.pi * min(1, t * 1.02)) ** .6 * (1 - t * .6))
    return out


def whistle(curve, sec, air=.05):
    phase, out = 0.0, []
    for i in frames(sec):
        t = i / RATE
        phase += TAU * ramp(curve, t) * (1 + .012 * math.sin(TAU * 9 * t)) / RATE
        out.append((math.sin(phase) + random.uniform(-air, air)) * edges(t, sec, .012, .05))
    return out


def crackle(sec, start, end, f=2400, width=1500):
    """Tikirti dizisi: bant sokme, fermuar, cips. start/end = saniyedeki tikirti."""
    raw, wait = [], 0.0
    for i in frames(sec):
        t = i / RATE / sec
        wait -= 1 / RATE
        if wait <= 0:
            wait = random.uniform(.6, 1.4) / (start + (end - start) * t)
            raw.append(random.choice((-1, 1)) * random.uniform(.6, 1))
        else:
            raw.append(raw[-1] * .55 if raw else 0.0)
    a, b = resonate(raw, f, width), resonate(raw, f * 1.9, width)
    return [(a[i] + b[i] + .15 * raw[i]) * 2 * edges(i / RATE, sec, .003, .03) for i in range(len(raw))]


def shutter(sec=.42, hits=13, up=True):
    """Kepenk: art arda seken sac dilimleri."""
    parts = []
    for n in range(hits):
        t = n / hits
        f = 340 + (260 * t if up else 260 * (1 - t)) + random.uniform(-20, 20)
        parts.append((mix((tek(f, .06), 0, 1), (tek(f * 2.7, .04), 0, .5)), sec * t ** .85, .5 + .5 * random.random()))
    return mix(*parts)


def tune(notes, beat, play, gate=1.0):
    """[(frekans ya da None, vurus)] dizisini calar."""
    parts, at = [], 0.0
    for f, length in notes:
        if f:
            parts.append((play(f, length * beat * gate), at, 1))
        at += length * beat
    return mix(*parts)


def note(name):
    """'A4', 'Bb4' gibi nota adini frekansa cevirir."""
    step = {"C": -9, "D": -7, "E": -5, "F": -4, "G": -2, "A": 0, "B": 2}[name[0]] + name.count("#") - name.count("b")
    return 440 * 2 ** (step / 12 + int(name[-1]) - 4)


def zurna(f, sec):
    return reed([(0, f * .94), (.03, f), (9, f)], sec, release=.02)


# ---------------------------------------------------------------- sesler

def hit(v):
    return mix((tek([820, 960, 1090][v], .055), 0, .8), (plop(300 + 60 * v, 620, .04), 0, .5))


def thump(v): return dum(120, .1, 1.4)
def slam(v): return mix((dum(62, .34, 3), 0, 1), (shutter(.16, 5, False), .02, .35), (soften(noise(.1), .3), 0, .4))


def final(v):
    """Orb kirildi: mantar + kagit yirtilmasi + bardak."""
    return mix((plop(240, 1100 + 150 * v, .06), 0, 1), (crackle(.1, 260, 120, 1900 + 300 * v), .03, .5), (clink([1568, 1760, 1976][v], .22, .7), .045, .45), (dum(105, .12), 0, .6))


def brk(v): return mix((plop(300, 900, .05), 0, .8), (crackle(.08, 300, 150, 2200), .02, .6), (tek(700, .06), 0, .5))


def squish(v):
    """Pat + minik 'iik'."""
    f = [620, 720, 540][v]
    return mix((soften(noise(.05), .35), 0, 1.1), (plop(420, 130, .08), .0, 1), (kazoo([(0, f * 1.35), (.09, f * .7)], .1), .045, .4))


def bite(v): return mix((crackle(.12, 90, 60, 1300, 700), 0, 1), (dum(110, .13), 0, .8))
def collect(v): return clink(1175, .13, .8)
def ram(v): return mix((clink(880, .12, .5), 0, 1), (clink(1320, .14, .5), .06, 1))
def tick(v): return tek(1650, .035)
def danger(v): return mix((tek(620, .07), 0, 1), (tek(760, .06), .09, .7))


def upgrade(v):
    """Defterin damgasi, sonra kasa zili."""
    return mix((dum(85, .13, 2.5), 0, 1), (soften(noise(.04), .4), 0, .7), (tek(480, .05), .055, .4), (clink(2093, .16, .6), .1, .5), (clink(2637, .3, .6), .16, .6))


def crit(v): return mix((jingle(.17), 0, 1.3), (tek(1300, .06), 0, .8), (boing(330, .17, 20, 2.0), .01, .6))
def level(v): return mix((tune([(note("G4"), 1), (note("G4"), .5), (note("C5"), 1), (note("E5"), 2)], .085, lambda f, d: kazoo([(0, f), (1, f)], d), .92), 0, 1), (jingle(.2), .21, .5), (clink(2093, .3), .23, .4))
def connect(v): return mix((shutter(.36, 12, True), 0, .8), (dum(95, .18), .36, 1), (tek(950, .07), .48, .9), (tek(1050, .07), .56, .7))
def disconnect(v): return mix((tune([(note("E4"), 1), (note("Eb4"), 1), (note("D4"), 2.4)], .15, lambda f, d: kazoo([(0, f * 1.02), (d, f * .93)], d), .95), 0, 1), (shutter(.24, 8, False), .42, .6), (dum(70, .25), .66, .9))
def overtime(v): return mix((reed([(0, 415), (1, 415)], .1, 3, ((800, 200), (1700, 260)), 0), 0, 1), (reed([(0, 415), (1, 415)], .16, 3, ((800, 200), (1700, 260)), 0), .15, 1))
def full(v): return voice([(0, 105), (.08, 128), (.2, 84), (.27, 70)], .27, "o", .5)


def boss_intro(v):
    roll = [(dum(100, .1) if n % 3 == 0 else tek(800 + 20 * n, .06), .055 * n, .35 + .04 * n) for n in range(12)]
    return mix(*roll, (reed([(0, 300), (.35, 587), (.75, 587), (.95, 440)], .95, vibrato=.035, rate=7), .12, .8), (dum(60, .4, 3), .68, 1.2), (jingle(.3), .68, .5))


def boss_cry(v):
    """Kotu adam kahkahasi, ama kumesten."""
    return mix(*[(voice([(0, 205 - 14 * n), (.07, 150 - 9 * n)], .095, "e" if n % 2 else "a", .25), .115 * n, 1 - .08 * n) for n in range(5)])


def boss_phase(v): return mix((tune([(note("D5"), 1), (note("Eb5"), .5), (note("D5"), .5), (note("C#5"), .5), (note("D5"), 1.6)], .105, zurna), 0, .8), (dum(70, .3, 3), 0, 1), (tek(900, .07), .21, .8), (dum(80, .3), .26, 1))
def boss_stun(v): return mix((whistle([(0, 1500), (.34, 420)], .36), 0, .7), (boing(150, .3, 11, .7), .3, 1), *[(clink(1976 + 260 * (n % 2), .12, .4), .36 + .075 * n, .35) for n in range(4)])


def boss_defeat(v):
    """9/8 oyun havasi: 2+2+2+3. Ezgi bu oyuna ozeldir."""
    b = .098
    lick = [("A4", 1), ("C#5", 1), ("D5", 1), ("E5", 1), ("D5", 1), ("C#5", 1), ("Bb4", 1), ("C#5", 1), ("A4", 1),
            ("E5", 1), ("F5", 1), ("E5", 1), ("D5", 1), ("C#5", 1), ("Bb4", 1), ("A4", 3)]
    drums = [(dum(75, .2, 2.5) if n % 9 in (0, 4, 7) else tek(880, .06), n * b, 1 if n % 9 in (0, 4, 7) else .45) for n in range(16)]
    return mix((tune([(note(n), d) for n, d in lick], b, zurna, .94), 0, .75), *drums, (jingle(.35), 15 * b, .8), (dum(65, .35, 3), 15 * b, 1.1))


def pulse(f, sec, duty=.25):
    """8-bit kare dalga (keygen)."""
    return [(1.0 if (i * f / RATE) % 1 < duty else -.45) * edges(i / RATE, sec, .002, .02) for i in frames(sec)]


def melody(text, beat, play, gate=.94):
    """'A4:2 -:1 C5' gibi yazilan ezgiyi calar; '-' sustur, vurus yazilmazsa 1'dir."""
    notes = []
    for word in text.split():
        name, _, length = word.partition(":")
        notes.append((None if name == "-" else note(name), float(length or 1)))
    return tune(notes, beat, play, gate)


def win_rifki(v):
    """Davetsiz misafir kovuldu: apartman halayi. Kazoo, davul, alkis."""
    b = .12
    lead = melody("G4 G4 A4 B4 D5:2 B4 A4 G4 A4 B4 G4 A4:2 E4:2 G4 G4 A4 B4 D5:2 E5 D5 B4 A4 G4:4", b, lambda f, d: kazoo([(0, f * .96), (.03, f), (9, f)], d))
    beat = [(dum(72, .22, 2.6), n * b * 2, 1.1 if n % 2 == 0 else .7) for n in range(16)] + [(tek(760, .06), (n * 2 + 1) * b, .5) for n in range(15)]
    claps = [(soften(noise(.05), .6), (n * 4 + 2) * b, .7) for n in range(8)]
    return mix((lead, 0, .85), *beat, *claps, (jingle(.4), 28 * b, .8))


def win_ceo(v):
    """Hisse coktu: asansor muzigi, sonra kasa zili ve huzunlu trombon."""
    b = .15
    bell = melody("E5 G5 B5 G5 A5 F5 D5:2 D5 F5 A5 F5 G5 E5 C5:2", b, lambda f, d: clink(f, d * 1.8, .5), 1)
    bass = melody("C3:2 G3:2 F3:2 G3:2 D3:2 A3:2 G3:2 C3:2", b, lambda f, d: saz(f, d, .5), 1)
    brush = [(soften(noise(.05), .8), (n * 2 + 1) * b, .22) for n in range(8)]
    sad = melody("Eb4:1.4 D4:1.4 Db4:1.4 C4:4", b, lambda f, d: kazoo([(0, f * 1.03), (d, f * .95)], d))
    return mix((bell, 0, .8), (bass, 0, .8), *brush, (sad, 16 * b, .8), (clink(2093, .3), 24.6 * b, .7), (clink(2637, .4), 25.2 * b, .7))


def win_truva(v):
    """Truva silindi: 8-bit keygen muzigi."""
    b = .085
    arps = [("A3", "C4", "E4"), ("F3", "A3", "C4"), ("G3", "B3", "D4"), ("E3", "G#3", "B3")]
    parts = []
    for bar in range(8):
        chord = arps[bar % 4]
        for n in range(4):
            at = (bar * 4 + n) * b
            parts.append((pulse(note(chord[n % 3]) * 2, b * .9, .125), at, .28))
        parts.append((pulse(note(chord[0]) / 2, b * 3.6, .5), bar * 4 * b, .4))
        parts.append((dum(85, .1, 3), bar * 4 * b, .8))
        parts.append((soften(noise(.05), .9), (bar * 4 + 2) * b, .3))
    lead = melody("A4:2 E5:2 D5 C5 B4:2 C5:2 A4 C5 F5:2 E5:2 D5:2 G5:2 F5 E5 D5:2 E5:4 E5:2 G#5:2", b, lambda f, d: pulse(f, d, .25))
    return mix(*parts, (lead, 0, .5), (pulse(note("A5"), .5, .25), 34 * b, .5), (dum(65, .3, 3), 34 * b, 1))


def win_agi(v):
    """Fis cekildi: gorkemli koro, sonra pili biten oyuncak gibi yavaslar."""
    b = .3
    parts = []
    for k, (chord, vowel) in enumerate(((("A3", "C4", "E4"), "a"), (("F3", "A3", "C4"), "o"), (("C4", "E4", "G4"), "a"), (("G3", "B3", "D4"), "e"))):
        for name in chord:
            parts.append((voice([(0, note(name)), (9, note(name))], b * 2, vowel, .06, .05, .1), k * 2 * b, .4))
        parts.append((dum(55, .4, 3), k * 2 * b, .9))
        parts.append((clink(note(chord[2]) * 4, .4), (k * 2 + 1) * b, .3))
    end = 8 * b
    fall = [(0, 440), (.25, 440), (1.2, 60)]
    parts += [(voice(fall, 1.2, "a", .1, .02, .2), end, .8), (reed([(t, f / 2) for t, f in fall], 1.2, 2.5), end, .5)]
    return mix(*parts, (modem(0), end + 1.2, .5), (tek(500, .06), end + 1.4, .8), (disconnect(0), end + 1.45, .5))


def evade(v): return mix((whistle([(0, 620), (.1, 1650)], .12), 0, .7), (plop(400, 1300, .05), .09, .8))
def charge(v): return whistle([(0, 520), (.45, 1500), (.55, 1580)], .56, .35)
def parry(v): return mix(([sum(g * math.sin(TAU * f * i / RATE) * math.exp(-i / RATE * d) for f, g, d in ((523, 1, 9), (1187, .8, 11), (1890, .55, 14), (2960, .3, 20))) for i in frames(.36)], 0, 1), (tek(1500, .05), 0, .8))
def ready(v): return mix((clink(1319, .22), 0, .8), (clink(1047, .32), .12, .8), (jingle(.2), .12, .4))
def rage(v): return mix((voice([(0, 150), (.1, 260), (.34, 300), (.42, 190)], .42, "a", .4), 0, 1), (dum(80, .25, 3), 0, .8), (jingle(.25), .05, .4))
def nova(v): return mix((dum(55, .6, 4), 0, 1.2), (shutter(.4, 14, False), .03, .5), (jingle(.4), 0, .7), (soften(noise(.3), .15), 0, .5))
def kernel_panic(v): return mix((saz(110, .4, .9), 0, .8), (saz(116.5, .4, .9), .01, .8), (saz(155.6, .4, .9), .02, .8), (dum(60, .3, 3), 0, 1))
def zap(v): return mix((reed([(0, 190), (.12, 240)], .12, 6, ((2100, 300), (3400, 400)), .2, 41), 0, .9), (tek(1900, .03), 0, .5))


def zap_chain(v):
    """Mail gitti: vizt + islik."""
    return mix((reed([(0, 180), (.16, 260)], .1, 6, ((2100, 300), (3400, 400)), .2, 41), 0, .8), (whistle([(0, 900), (.09, 1900)], .1), .06, .5))


def bolt(v): return mix((saz(392, .11, .8), 0, 1), (tek(1200, .03), 0, .4))
def cmos(v): return mix(([.6 * math.tanh(3 * math.sin(TAU * 988 * i / RATE)) * edges(i / RATE, .05) for i in frames(.05)], 0, 1), ([.6 * math.tanh(3 * math.sin(TAU * 1318 * i / RATE)) * edges(i / RATE, .07) for i in frames(.07)], .07, 1))
def bsod(v): return mix((reed([(0, 175), (.2, 98)], .22, 2.5, ((420, 200), (900, 260)), .03), 0, .9), (dum(80, .16), 0, .8))
def zipper(v): return mix((crackle(.2, 90, 520, 2600), 0, 1), (plop(300, 1300, .06), .2, 1), (clink(1760, .16, .6), .23, .4))
def stack(v): return mix(*[(clink(f, .16, .6), .055 * n, .8) for n, f in enumerate((880, 988, 1175, 1319, 1760))])
def overcharge(v): return mix((boing(260, .24, 24, 2.6), 0, 1), (jingle(.14), .08, .5))
def segfault(v): return mix((voice([(0, 240), (.04, 420)], .06, "u", .2, .004, .015), 0, 1), (plop(700, 260, .05), .07, .8), (voice([(0, 260), (.05, 520)], .07, "u", .2, .004, .015), .16, 1))
def reveal(v): return mix((crackle(.18, 420, 200, 2100), 0, .8), (clink(1319, .25), .17, .7), (saz(330, .3), .17, .7))
def legend(v): return mix(*[(saz(note(n), .6, .8), .075 * k, .8) for k, n in enumerate(("A3", "E4", "A4", "C#5", "E5", "A5"))], (jingle(.4), .42, .9), (kazoo([(0, 880), (.3, 880)], .32), .45, .5), (dum(80, .3, 3), .42, .8))
def discovery(v): return mix((crackle(.1, 480, 260, 2300), 0, .7), (clink(1319, .16), .1, .7), (clink(1760, .24), .18, .7))
def epic(v): return mix((crackle(.1, 480, 260, 2300), 0, .6), *[(saz(note(n), .35, .75), .1 + .08 * k, .8) for k, n in enumerate(("C4", "E4", "G4", "C5"))], (clink(2093, .3), .34, .5))
def mythic(v): return mix((epic(0), 0, 1), (tune([(note("G4"), 1), (note("C5"), 1), (note("E5"), 2.5)], .09, lambda f, d: kazoo([(0, f), (1, f)], d), .92), .36, .7), (jingle(.35), .54, .7))
def modem(v): return reed([(0, 1050), (.02, 1800), (.04, 900), (.06, 1500), (.08, 1200)], .085, 2, ((1700, 300), (2600, 300)), .06, 60)
def mech(v): return mix((tek(1500, .03), 0, 1), (tek(640, .045), .018, .9), (dum(170, .05, .5), .018, .6))
def crt(v): return mix((plop(900, 140, .06), 0, 1), (crackle(.05, 700, 300, 3200), 0, .5))
def laser(v): return whistle([(0, 1900), (.1, 330)], .11, 0)


# Kasa gosterisi: imlec ele gecirilir, cogalir, isin atar, yutulur, kusulur, catlar.
def case_hack(v): return mix((modem(0), 0, .9), (modem(0), .1, .7), (reed([(0, 620), (.3, 180), (.5, 520)], .5, 5, ((900, 200), (2600, 320)), .3, 33), .16, .8), (tek(900, .05), .6, .8))
def case_copy(v): return mix((plop(300, 1500, .06), 0, 1), (plop(420, 1900, .05), .05, .8), (tek(1500, .03), .08, .5))
def case_beam(v): return mix((reed([(0, 90), (1.1, 420)], 1.1, 6, ((700, 200), (2400, 400)), .06, 19), 0, .8), (whistle([(0, 300), (1.1, 1900)], 1.1, .2), 0, .4), (crackle(1.0, 30, 260, 2600), .1, .4))
def case_gulp(v): return mix((whistle([(0, 1500), (.24, 200)], .25, .3), 0, .5), (plop(520, 90, .14), .24, 1), (voice([(0, 160), (.14, 70)], .16, "u", .2), .26, .8), (dum(60, .2), .34, .8))
def case_burp(v): return mix((voice([(0, 130), (.1, 95), (.34, 118), (.55, 58)], .56, "o", .55), 0, 1), (voice([(0, 88), (.55, 49)], .56, "a", .7), .01, .7), (plop(200, 900, .07), .5, .7))
# Bittekin: salak mirildanma, ciddi ses, sumuk cekip kilitlenme, tarak darbesi, ekranin kirilmasi ve geri sarilmasi.
def bit_goof(v): return voice([[(0, 190), (.05, 290), (.1, 170)], [(0, 250), (.05, 150), (.11, 230)], [(0, 150), (.04, 320), (.1, 210)]][v], .11, "oeu"[v], .3, .006, .02)
def bit_serious(v): return voice([(0, [84, 76, 92][v]), (.08, [78, 72, 82][v])], .085, "oae"[v], .1, .006, .02)
def bit_lock(v): return mix((voice([(0, 90), (.3, 260)], .32, "u", 1.6), 0, .8), (whistle([(0, 300), (.3, 1500)], .3, .5), 0, .4), (dum(48, .7, 4), .36, 1.4), (clink(1319, .7, 1.4), .36, .4), (reed([(0, 73), (.6, 73)], .6, 4, ((300, 160), (700, 220)), 0), .36, .6))
def bit_slash(v): return mix((whistle([(0, 700), (.12, 2600)], .14, .6), 0, .8), (clink(2349, .5, 1.6), .1, .7), (soften(noise(.1), .7), .08, .5))
def bit_shatter(v): return mix((dum(50, .5, 4), 0, 1.3), (soften(noise(.18), .8), 0, .7), *[(clink(random.uniform(1500, 4200), random.uniform(.12, .5), 1.5), random.uniform(0, .75) ** 1.4, random.uniform(.2, .6)) for _ in range(34)])
def bit_rewind(v): return mix((bit_shatter(0)[::-1], 0, .8), (whistle([(0, 300), (.9, 2200)], .95, .2), .2, .4), (plop(300, 1200, .06), 1.2, .9))
def heart(at, gain=1.0): return [(dum(46, .22, 1.6), at, 1.5 * gain), (dum(40, .26, 1.4), at + .2, 1.1 * gain)]
def growl(points, sec, vowel="o"): return mix((voice(points, sec, vowel, .9, .05, .2), 0, 1), (voice([(t, f * .5) for t, f in points], sec, "u", .7, .05, .2), .01, .9))
# Ara sahnelerin agiti: dem sesi ustunde agir saz, arada zurna. 24 sn, film kisaysa kesilir.
def bit_saga(v):
    line = "A3 . E4 F4 E4 . D4 C4 | B3 . C4 D4 C4 B3 A3 . | E4 . A4 G#4 A4 . F4 E4 | D4 F4 E4 D4 C4 B3 A3 .".replace("|", "").split()
    parts = [(saz(note(n), 1.7, .4), .5 + k * .7, .9) for k, n in enumerate(line) if n != "."]
    parts += [(saz(note(n), 2.6, .3), .5 + k * 2.8, .8) for k, n in enumerate(("A2", "D3", "E3", "A2", "F3", "E3", "D3", "A2"))]
    drone = [.16 * (math.sin(TAU * 55 * t) + .6 * math.sin(TAU * 82.5 * t + .4 * math.sin(t))) * min(1, t, (24 - t) / 2) for t in (i / RATE for i in frames(24))]
    return mix((drone, 0, 1), (zurna(note("E4"), 1.6), 11.7, .1), (zurna(note("F4"), .8), 13.3, .1), (zurna(note("E4"), 2.0), 14.1, .1), *parts)
# Bosluk: ugultu, hizlanan kalp, nefes. screen_shatter.gd'nin sahnesi kadar surer.
def bit_dread(v):
    hum = [.22 * (math.sin(TAU * 36 * t) + math.sin(TAU * 38.3 * t) + .4 * math.sin(TAU * 103 * t + 3 * math.sin(t * .7))) * min(1, t * .7, (11 - t) * 2) for t in (i / RATE for i in frames(11))]
    beats, at = [], .8
    while at < 10.4:
        beats += heart(at, .7 + .04 * at); at += max(.46, 1.15 - at * .085)
    air = [x * abs(math.sin(math.pi * i / RATE / 1.7)) ** 2 * .5 for i, x in enumerate(soften(noise(10), .09))]
    return mix((hum, 0, 1), (air, .6, 1), (whistle([(0, 1900), (4, 2350)], 4.2, .3), 5.2, .035), *beats)
def bit_near(v): return mix((dum(34, .9, 5), 0, 1.5), (reed([(0, 92), (.8, 61)], .85, 7, ((300, 200), (980, 260)), .05, 23), 0, .5), (soften(noise(.5), .2), 0, .3))
def bit_threat(v): return growl([(0, 74), (.35, 92), (.75, 58), (1.1, 50)], 1.15)
def bit_lick(v): return mix((plop(180, 620, .16), 0, .8), (soften(noise(.3), .35), .05, .4), (voice([(0, 160), (.3, 330)], .3, "e", .5), .08, .5), (plop(300, 1500, .07), .36, 1))
def bit_splat(v): return mix((plop(700, 120, .12), 0, 1), (soften(noise(.16), .4), .04, .7), (plop(240, 620, .09), .12, .7))
def bit_gift(v): return mix((boing(230, .3, 20, 2.2), 0, 1), (kazoo([(0, 523), (.12, 523), (.13, 784), (.4, 784)], .42), .16, .6), (jingle(.2), .3, .5))
def case_birth(v): return mix((crackle(.22, 120, 520, 1500), 0, 1), (plop(240, 1200, .08), .2, 1), (soften(noise(.12), .3), .2, .8), (boing(210, .4, 13, 1.7), .24, .8), (dum(70, .25), .2, .9))


# Arayuz: ayarlar, dugmeler, agac, Slopdex, kusanma. Oyun duraklasa da calar (audio_manager.gd play_ui).
def ui_click(v): return mix((tek([1180, 1290, 1080][v], .03), 0, .9), (plop(420 + 40 * v, 760, .035), .004, .7))
def ui_slide(v): return tek(1900, .022)
def ui_open(v): return mix((crackle(.07, 420, 220, 2300), 0, .5), (plop(320, 980, .07), .03, 1), (clink(1568, .16, .5), .08, .4))
def ui_close(v): return mix((plop(900, 300, .07), 0, 1), (tek(620, .05), .05, .7))
def ui_page(v): return mix((soften([x * math.sin(math.pi * i / (.17 * RATE)) for i, x in enumerate(noise(.17))], .5), 0, 1), (crackle(.1, 160, 380, 2600), .06, .4), (tek(700, .05), .17, .8))
def ui_sticker(v): return mix((crackle(.06, 500, 260, 2500), 0, .7), (plop(380, 1250, .06), .04, 1), (clink(1760, .14, .5), .07, .4))
def ui_equip(v): return mix((crackle(.09, 200, 520, 2400), 0, .8), (dum(130, .1), .09, 1), (clink(1319, .16, .6), .11, .6), (clink(1976, .26, .6), .18, .6))
def ui_unequip(v): return mix((crackle(.1, 520, 180, 2100), 0, .8), (plop(760, 260, .08), .08, 1))
def ui_on(v): return mix((tek(900, .04), 0, .8), (clink(1568, .16, .5), .03, .7))
def ui_off(v): return mix((tek(900, .04), 0, .8), (clink(1047, .16, .4), .03, .7))
def ui_locked(v): return mix((tek(420, .05), 0, 1), (tek(390, .05), .07, .9), (jingle(.09), .01, .4))


def ui_broke(v):
    """Para yetmedi: bos kasa cekmecesi + 'ih-ih'."""
    return mix((dum(95, .09), 0, .8), (tek(520, .05), .01, .6), (kazoo([(0, 233), (.08, 220)], .09), .05, .8), (kazoo([(0, 185), (.16, 155)], .17), .17, 1))


# World 2 (audio_manager.gd play_td).
def w2_fan(v): return [x * math.sin(math.pi * min(1, i / (.2 * RATE))) for i, x in enumerate(soften(noise(.2), .18))]
def w2_splat(v): return mix((plop(520, 130, .1), 0, 1), (soften(noise(.1), .35), .03, .6))
def w2_print(v): return mix((crackle(.12, 420, 500, 1700), 0, .7), (tek(560, .05), .1, 1), (plop(300, 900, .05), .12, .6))
def w2_boom(v): return mix((dum(48, .34, 4), 0, 1.2), (soften(noise(.22), .3), .01, .9), (crackle(.2, 300, 200, 2600), .05, .4))
def w2_horn(v): return mix((zurna(392, .16), 0, .8), (zurna(392, .1), .2, .8), (zurna(523, .3), .32, .9), (dum(90, .2), 0, .6))
def w2_message(v): return mix((clink(1175, .16, .5), 0, .8), (clink(1568, .24, .5), .08, .9))
def w2_wake(v): return mix((boing(260, .2, 16, 1.6), 0, 1), (clink(1760, .18, .5), .1, .6))
def w2_air(v): return mix(([x * math.exp(-i / (.32 * RATE)) for i, x in enumerate(soften(noise(.75), .75))], 0, 1.1), (plop(900, 200, .2), 0, .7))
def w2_bsod(v): return mix((dum(60, .3), 0, .9), (pulse(440, .13, .25), .05, .5), (pulse(311, .34, .25), .2, .5), (kazoo([(0, 233), (.25, 196), (.7, 110)], .75), .5, .8))


SOUNDS = {f.__name__: (f, 3 if f in (hit, final, squish, bit_goof, bit_serious, ui_click) else 1) for f in (ui_click, ui_slide, ui_open, ui_close, ui_page, ui_sticker, ui_equip, ui_unequip, ui_on, ui_off, ui_locked, ui_broke, hit, thump, slam, final, brk, squish, bite, collect, ram, tick, danger, upgrade, crit, level, connect, disconnect,
    overtime, full, boss_intro, boss_cry, boss_phase, boss_stun, boss_defeat, win_rifki, win_ceo, win_truva, win_agi, evade, charge, parry, ready, rage, nova, kernel_panic, zap, zap_chain, bolt, cmos, bsod, stack, overcharge,
    segfault, reveal, legend, discovery, epic, mythic, modem, mech, crt, laser, case_hack, case_copy, case_beam, case_gulp, case_burp, case_birth, bit_goof, bit_serious, bit_lock, bit_slash, bit_shatter, bit_rewind, bit_saga, bit_dread, bit_near, bit_threat, bit_lick, bit_splat, bit_gift,
    w2_fan, w2_splat, w2_print, w2_boom, w2_horn, w2_message, w2_wake, w2_air, w2_bsod)}
SOUNDS["break"] = (SOUNDS.pop("brk")[0], 1)
SOUNDS["zip"] = (zipper, 1)
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio", "sfx")


def level_of(buf):
    """En yuksek 50 ms'lik parcanin RMS degeri: kulagin duydugu yukseklik."""
    size = int(.05 * RATE)
    best = max(sum(v * v for v in buf[k:k + size]) / size for k in range(0, max(1, len(buf) - size // 2), size // 2))
    return math.sqrt(best)


def render(job):
    name, v, count = job
    random.seed(name + str(v))
    buf = SOUNDS[name][0](v)
    mean = sum(buf) / len(buf)
    buf = [x - mean for x in buf]
    # Hepsi ayni yukseklikte: ince ayar audio_manager.gd'deki dB degerleridir.
    gain = .26 / max(1e-6, level_of(buf))
    tail = min(len(buf), 90)
    data = array.array("h", (int(32000 * .9 * math.tanh(x * gain / .9) * min(1, (len(buf) - i) / tail)) for i, x in enumerate(buf)))
    file = name + ("_%d" % v if count > 1 else "") + ".wav"
    with wave.open(os.path.join(ROOT, file), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE); w.writeframes(data.tobytes())
    return "%-16s %.2f sn  tepe %.2f  rms %.2f" % (file, len(buf) / RATE, max(map(abs, data)) / 32768, level_of(data) / 32768)


if __name__ == "__main__":
    os.makedirs(ROOT, exist_ok=True)
    jobs = [(n, v, SOUNDS[n][1]) for n in (sys.argv[1:] or SOUNDS) for v in range(SOUNDS[n][1])]
    with Pool(4) as pool:
        print("\n".join(pool.map(render, jobs, chunksize=2)))
