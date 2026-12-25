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


# Ucuz 90'lar ses karti (Gorev 60): Boss'lar ve yeni muzikler bunlari kullanir.
def fm(f, sec, ratio=1.0, top=4.0, keep=1.0, fall=8.0, fade=2.0, scoop=0.0, vib=0.0, attack=.008, release=.04):
    """Iki dalgali FM: `top`tan `keep`e inen parlaklik, `scoop` kadar alttan kayarak girer."""
    phase, out = 0.0, []
    for i in frames(sec):
        t = i / RATE
        phase += TAU * f * (1 - scoop * math.exp(-t * 26)) * (1 + vib * math.sin(TAU * 5.5 * t) * min(1, t * 5)) / RATE
        out.append(math.sin(phase + (keep + (top - keep) * math.exp(-t * fall)) * math.sin(phase * ratio)) * math.exp(-t * fade) * edges(t, sec, attack, release))
    return out


def brass(f, sec): return soften(fm(f, sec, 1, 3.6, 1.9, 7, .7, .05, .006, .014), .7)


def tuba(f, sec):
    """Gazi kacan tuba."""
    return [v * (1 + .55 * math.sin(TAU * f * .5 * i / RATE)) for i, v in enumerate(fm(f, sec, 1, 3.2, 1.5, 10, 1.2, .16, .01, .018))]


def growl_low(f, sec):
    """Hirlayan bas: tehlike buradan gelir."""
    out = []
    for i in frames(sec):
        t = i / RATE
        out.append(math.tanh(2.6 * math.sin(TAU * f * t) + 1.5 * math.sin(TAU * 2.01 * f * t + math.sin(TAU * 5 * t))) * (.8 + .2 * math.sin(TAU * 27 * t)) * edges(t, sec, .005, .03))
    return soften(out, .35)


def crush(buf, hold=3, levels=10):
    """Bit ezme: gercek kayit gibi durmasin."""
    top = max(map(abs, buf)) or 1
    return [round(buf[i - i % hold] / top * levels) / levels * top for i in range(len(buf))]


def blast(sec, start, end, fall):
    """Patlama hisirtisi: `start`tan `end`e kararir."""
    y, out = 0.0, []
    for i in frames(sec):
        t = i / RATE / sec
        y += (random.uniform(-1, 1) - y) * (start * (1 - t) ** 2 + end)
        out.append(y * math.exp(-i / RATE * fall) * min(1, i / 8, (1 - t) * 12))
    return out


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
def danger(v):
    """Alarm: 'dii-daa dii-daa'. Kisik calsa da vuruslarin ustunden duyulur."""
    return mix(*[(soften(pulse(f, .1, .4), .6), .11 * n, 1) for n, f in enumerate((932, 659, 932, 659))], (dum(75, .16, 2.4), 0, .8), (dum(75, .16, 2.4), .22, .8))


def upgrade(v):
    """Defterin damgasi, sonra kasa zili."""
    return mix((dum(85, .13, 2.5), 0, 1), (soften(noise(.04), .4), 0, .7), (tek(480, .05), .055, .4), (clink(2093, .16, .6), .1, .5), (clink(2637, .3, .6), .16, .6))


def crit(v):
    """Agir yumruk, sac levha ve yirtilan bant."""
    return mix((tek(520, .05), 0, 1), (blast(.05, .9, .3, 30), 0, 1.2), (dum(46, .46, 6), .035, 2.1), (blast(.34, .8, .06, 9), .035, 1.7), (crackle(.16, 520, 120, 1700), .05, .5), (soften(pulse(988, .07, .25), .6), .05, .3), (soften(pulse(1319, .2, .25), .6), .11, .3))
def level(v): return mix((tune([(note("G4"), 1), (note("G4"), .5), (note("C5"), 1), (note("E5"), 2)], .085, lambda f, d: kazoo([(0, f), (1, f)], d), .92), 0, 1), (jingle(.2), .21, .5), (clink(2093, .3), .23, .4))
def connect(v): return mix((shutter(.36, 12, True), 0, .8), (dum(95, .18), .36, 1), (tek(950, .07), .48, .9), (tek(1050, .07), .56, .7))
def disconnect(v): return mix((tune([(note("E4"), 1), (note("Eb4"), 1), (note("D4"), 2.4)], .15, lambda f, d: kazoo([(0, f * 1.02), (d, f * .93)], d), .95), 0, 1), (shutter(.24, 8, False), .42, .6), (dum(70, .25), .66, .9))
def overtime(v): return mix((reed([(0, 415), (1, 415)], .1, 3, ((800, 200), (1700, 260)), 0), 0, 1), (reed([(0, 415), (1, 415)], .16, 3, ((800, 200), (1700, 260)), 0), .15, 1))
def full(v): return voice([(0, 105), (.08, 128), (.2, 84), (.27, 70)], .27, "o", .5)


def boss_intro(v):
    """Gazi kacan bando: 'pa pa pa PAAA', sonuncusu yanlis nota."""
    parts = []
    for at, hold, names in ((0, .13, ("C3", "G3")), (.17, .13, ("C3", "G3")), (.34, .13, ("C3", "G3")), (.52, .82, ("F#2", "C3", "F#3", "A3"))):
        parts += [(brass(note(n), hold), at, .6) for n in names] + [(dum(55, .3, 4), at, 1.1)]
    return mix(*parts, (tuba(note("F#2"), .82), .52, .7), (blast(.6, .5, .06, 6), .52, .8))


def boss_cry(v):
    """Kotu adam kahkahasi, ama kumesten."""
    return mix(*[(voice([(0, 205 - 14 * n), (.07, 150 - 9 * n)], .095, "e" if n % 2 else "a", .25), .115 * n, 1 - .08 * n) for n in range(5)])


def boss_phase(v):
    """Ofke: kabaran homurtu, siren, sonra tokmak."""
    roar = [math.tanh(3 * x) for x in voice([(0, 62), (.35, 120), (.75, 92), (.95, 58)], .95, "a", .9, .05, .2)]
    roar = crush(roar, 4, 6)
    return mix((roar, 0, .8), (growl_low(46, .95), 0, .7), (soften(pulse(311, .3, .3), .3), .1, .35), (soften(pulse(440, .4, .3), .3), .4, .4), (dum(44, .5, 5), .42, 1.6), (blast(.45, .6, .06, 8), .42, 1.1))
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
def charge(v):
    """Silah doluyor: sikliga binen vizilti ve titresim; komik islik degil, uyari."""
    out, phase = [], 0.0
    for i in frames(.56):
        t = i / RATE / .56
        phase = (phase + (150 + 520 * t * t) / RATE) % 1
        out.append((1 if phase < .35 else -.55) * (.45 + .55 * (math.sin(TAU * (9 + 22 * t) * i / RATE) > 0)) * (.35 + .65 * t) * min(1, (1 - t) * 30))
    return mix((soften(out, .4), 0, 1), *[(tek(1400 + 90 * n, .03), .56 * (1 - .8 ** n) * 1.15, .35) for n in range(7)])
def parry(v): return mix(([sum(g * math.sin(TAU * f * i / RATE) * math.exp(-i / RATE * d) for f, g, d in ((523, 1, 9), (1187, .8, 11), (1890, .55, 14), (2960, .3, 20))) for i in frames(.36)], 0, 1), (tek(1500, .05), 0, .8))
def ready(v): return mix((clink(1319, .22), 0, .8), (clink(1047, .32), .12, .8), (jingle(.2), .12, .4))
def rage(v): return mix((voice([(0, 150), (.1, 260), (.34, 300), (.42, 190)], .42, "a", .4), 0, 1), (dum(80, .25, 3), 0, .8), (jingle(.25), .05, .4))
def nova(v): return mix((dum(40, .8, 6), 0, 1.7), (blast(.75, .85, .04, 5), 0, 1.6), (dum(70, .3, 4), .05, .8), (clink(392, .7, 1.2), .02, .35), (jingle(.3), .02, .4))
def kernel_panic(v): return mix((saz(110, .4, .9), 0, .8), (saz(116.5, .4, .9), .01, .8), (saz(155.6, .4, .9), .02, .8), (dum(60, .3, 3), 0, 1))
def zap(v): return mix((reed([(0, 190), (.12, 240)], .12, 6, ((2100, 300), (3400, 400)), .2, 41), 0, .9), (tek(1900, .03), 0, .5))


def zap_chain(v):
    """Mail gitti: vizt + islik."""
    return mix((reed([(0, 180), (.16, 260)], .1, 6, ((2100, 300), (3400, 400)), .2, 41), 0, .8), (whistle([(0, 900), (.09, 1900)], .1), .06, .5))


def bolt(v): return mix((saz(392, .11, .8), 0, 1), (tek(1200, .03), 0, .4))
def cmos(v): return mix(([.6 * math.tanh(3 * math.sin(TAU * 988 * i / RATE)) * edges(i / RATE, .05) for i in frames(.05)], 0, 1), ([.6 * math.tanh(3 * math.sin(TAU * 1318 * i / RATE)) * edges(i / RATE, .07) for i in frames(.07)], .07, 1))
def bsod(v):
    """Hata akoru cokerek patlar."""
    fall = [(soften(pulse(f, .07, .5), .5), .05 * n, .7) for n, f in enumerate((494, 370, 247))]
    return mix(*fall, (dum(60, .28, 4.5), .1, 1.5), (blast(.24, .7, .08, 14), .1, 1.3))
def zipper(v): return mix((crackle(.2, 90, 520, 2600), 0, 1), (plop(300, 1300, .06), .2, 1), (clink(1760, .16, .6), .23, .4))
def stack(v): return mix(*[(clink(f, .16, .6), .055 * n, .8) for n, f in enumerate((880, 988, 1175, 1319, 1760))])
def overcharge(v): return mix((boing(260, .24, 24, 2.6), 0, 1), (jingle(.14), .08, .5))
def segfault(v):
    """Takilan kayit: ayni parca uc kez, sonra bozuk veri dokulur."""
    chunk = [round(3 * x) / 3 for x in mix((soften(pulse(330, .035, .3), .7), 0, 1), (soften(pulse(466, .02, .3), .7), .015, 1))]
    junk = []
    for k in range(9): junk += [(1 if (i * random.choice((180, 260, 700, 1100)) / RATE) % 1 < .5 else -1) * (1 - k / 10) for i in range(int(.014 * RATE))]
    return mix(*[(chunk, .042 * n, 1) for n in range(3)], (soften(junk, .55), .126, .9), (dum(90, .14, 3), .126, 1))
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
def bit_lock(v):
    """Kilitlenme: icine ceken hava, bir an bosluk, tok darbe ve soguk cinlama."""
    pull = [x * (i / RATE / .34) ** 2.4 for i, x in enumerate(soften(noise(.34), .3))]
    cold = [(.5 * math.sin(TAU * 110 * t) + .35 * math.sin(TAU * 164.8 * t) + .2 * math.sin(TAU * 220.6 * t)) * min(1, t * 30) * math.exp(-t * 3) for t in (i / RATE for i in frames(.8))]
    return mix((crush(pull, 4, 8), 0, 1.4), (dum(44, .7, 5), .38, 1.7), (tek(300, .09), .38, .8), (crush(cold, 5, 7), .38, 1), (soften(pulse(110, .5, .5), .25), .38, .5))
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
def halis_goof(v): return mix((voice([(0, 520 + 60 * v), (.04, 700 + 40 * v), (.09, 560)], .1, "e", .35), 0, .9), (clink(1400 + 120 * v, .05, .6), .01, .35))
def halis_serious(v): return mix((voice([(0, 210), (.11, 196)], .12, "a", .15), 0, 1), (clink(880, .06, .3), 0, .18))
def halis_lock(v): return mix((whistle([(0, 1500), (.5, 300)], .55, .15), 0, .7), (clink(1760, .5, .4), .45, .8), (clink(2637, .5, .4), .52, .5), (dum(80, .3), .45, .9))
def halis_relapse(v): return mix((clink(784, .12, .7), 0, .8), (clink(622, .14, .7), .11, .8), (boing(300, .3, 12, .7), .2, .8), (crackle(.18, 90, 260, 1800), .2, .35))
def kule_kat(v): return mix((clink(523, .16, .7), 0, 1), (plop(420, 900, .04), 0, .5))
def w2_vinc(v): return mix((crackle(.3, 60, 90, 1100, 600), 0, .8), (whistle([(0, 420), (.34, 300)], .36, .3), 0, .4), (dum(110, .16), .32, 1), (clink(880, .2, .5), .33, .5))
def w2_isir(v): return mix((crackle(.06, 320, 200, 1500, 700), 0, .9), (dum(150, .06), 0, .6))
def w2_kirik(v): return mix((crackle(.28, 420, 120, 1700), 0, 1), (soften(noise(.2), .4), 0, .7), (dum(66, .3, 3), .02, 1.1), (boing(170, .3, 9, .6), .12, .5))
def w2_devril(v): return mix((whistle([(0, 1100), (.42, 260)], .44, .3), 0, .8), (voice([(0, 300), (.2, 420), (.42, 190)], .44, "o", .4), 0, .7), (crackle(.4, 40, 220, 1300), 0, .5))
def w2_devril_dip(v): return mix((dum(42, .6, 4), 0, 1.4), (soften(noise(.35), .35), 0, .9), (jingle(.4), .05, .7), (crackle(.4, 400, 90, 2100), .04, .6), (boing(120, .5, 8, .6), .2, .5))
def kes_grab(v): return mix((crackle(.08, 260, 620, 2500), 0, .8), (plop(420, 980, .05), .05, .6))
def kes_snap(v): return mix((tek(1250, .05), 0, 1.2), (dum(120, .16, 1.8), 0, 1), (crackle(.05, 700, 500, 2900), .005, .6), (boing(300, .2, 26, 1.8), .03, .7), (clink(1568, .2, .6), .04, .4))
def kes_new(v): return mix((tune([(note("C5"), 1), (note("E5"), 1), (note("G5"), 1), (note("C6"), 2)], .07, lambda f, d: kazoo([(0, f), (1, f)], d), .9), .05, .8), (jingle(.2), .22, .5))
def kes_original(v): return mix(*[(saz(note(n), .8, .8), .07 * k, .7) for k, n in enumerate(("C4", "G4", "C5", "E5", "G5"))], (voice([(0, 392), (.3, 523), (1.0, 523)], 1.05, "a", .2, .05, .3), .3, .5), (jingle(.5), .35, .8), (clink(2093, .7), .42, .5), (dum(70, .4, 3), 0, .9))
def kes_gece(v): return mix((tek(900, .05), 0, 1.1), (dum(70, .35, 3), .03, 1), (plop(500, 90, .3), .03, .5))
def kes_isik(v): return mix((tek(1700, .05), 0, 1.4), (dum(140, .14, 1.8), 0, 1), (clink(2093, .3, .6), .02, .6), (crackle(.12, 500, 200, 2600), .02, .6))
def kes_makas(v): return mix((tek(2100, .04), 0, .8), (crackle(.12, 700, 900, 3200), .02, .8), (tek(1500, .06), .14, 1.2), (dum(110, .16), .15, .7))
def kes_kalp(v): return mix((dum(58, .16, 2), 0, 1), (dum(50, .2, 2), .17, .8))
def w2_bodrum(v): return mix((plop(420, 70, .35), 0, .8), (dum(46, .4, 4), .22, 1.2), (crackle(.3, 260, 80, 1200), .2, .6))
def w2_fis(v): return mix((tek(1300, .05), 0, 1.1), (clink(1175, .14, .5), .03, .5), (crackle(.06, 600, 300, 2600), .03, .5))
def w2_dongu(v): return mix((pulse(330, .05, .25), 0, .4), (pulse(494, .06, .25), .05, .4), (tek(900, .04), 0, .5))
def w2_sigorta(v): return mix((crackle(.4, 900, 90, 3000), 0, 1.1), (dum(44, .5, 4), .02, 1.3), (soften(noise(.3), .3), .02, .8), (plop(900, 60, .5), .1, .5))
def kes_pop(v): return mix((crackle(.07, 700, 200, 1900), 0, .8), (plop(700, 200, .09), .02, .9))


def w2_fan(v): return [x * math.sin(math.pi * min(1, i / (.2 * RATE))) for i, x in enumerate(soften(noise(.2), .18))]
def w2_splat(v): return mix((plop(520, 130, .1), 0, 1), (soften(noise(.1), .35), .03, .6))
def w2_print(v): return mix((crackle(.12, 420, 500, 1700), 0, .7), (tek(560, .05), .1, 1), (plop(300, 900, .05), .12, .6))
def w2_boom(v): return mix((dum(48, .34, 4), 0, 1.2), (soften(noise(.22), .3), .01, .9), (crackle(.2, 300, 200, 2600), .05, .4))
def w2_horn(v): return mix((zurna(392, .16), 0, .8), (zurna(392, .1), .2, .8), (zurna(523, .3), .32, .9), (dum(90, .2), 0, .6))
def w2_message(v): return mix((clink(1175, .16, .5), 0, .8), (clink(1568, .24, .5), .08, .9))
def w2_wake(v): return mix((boing(260, .2, 16, 1.6), 0, 1), (clink(1760, .18, .5), .1, .6))
def w2_air(v): return mix(([x * math.exp(-i / (.32 * RATE)) for i, x in enumerate(soften(noise(.75), .75))], 0, 1.1), (plop(900, 200, .2), 0, .7))
def w2_bsod(v): return mix((dum(60, .3), 0, .9), (pulse(440, .13, .25), .05, .5), (pulse(311, .34, .25), .2, .5), (kazoo([(0, 233), (.25, 196), (.7, 110)], .75), .5, .8))


# Acilis filmi (opening_film.gd, audio_manager.gd play_film). Uzun olanlar plan degisince susturulur.
def film_box(v):
    """Onceki hayatin muzigi: muzik kutusu ve altinda usul usul saz. 18 sn."""
    b = .4
    tune_ = melody("E5 A5 B5 C6:2 B5 A5 E5 F5 E5:3 D5 F5 A5 G5:2 F5 E5 C5 D5 E5:3 E5 A5 B5 C6:2 D6 B5 G#5 A5 B5:2 E5 F5 A5 C6 B5 A5 G#5 A5:3", b, lambda f, d: clink(f, d * 2.6, .35), 1)
    roots = ["A2", "A2", "F2", "A2", "D3", "G2", "C3", "E2", "A2", "F2", "E2", "E2", "D3", "E2", "A2"]
    thirds = [("C4", "E4"), ("C4", "E4"), ("A3", "C4"), ("C4", "E4"), ("A3", "D4"), ("B3", "D4"), ("G3", "C4"), ("G#3", "B3"), ("C4", "E4"), ("A3", "C4"), ("G#3", "B3"), ("G#3", "D4"), ("A3", "D4"), ("G#3", "B3"), ("C4", "E4")]
    parts = [(tune_, 0, .8)]
    for k, root in enumerate(roots):
        parts.append((saz(note(root), 1.15, .4), k * 3 * b, .75))
        for n in (1, 2):
            for name in thirds[k]: parts.append((saz(note(name), .5, .3), (k * 3 + n) * b + .008 * n, .26))
    return mix(*parts)
def film_lullaby(v):
    """Ayni ezgi, kurmasi bitmek uzere olan muzik kutusundan."""
    parts, at = [], .1
    for k, (name, hold) in enumerate((("E5", .55), ("A5", .6), ("B5", .66), ("C6", 1.3), ("B5", .85), ("A5", 1.6))):
        parts.append((clink(note(name) * .992, 1.5, .3), at, .9 - .06 * k)); at += hold
    return mix(*parts)
def film_rain(v):
    """Yagmur: arkada cok kisik bir ugultu, onde tek tek duyulan damlalar. Hisirti one cikarsa televizyon karincasi gibi olur."""
    sec = 9.0
    deep = soften(soften(noise(sec), .1), .3)
    out = [1.1 * x * min(1, i / RATE / .4, (sec - i / RATE) / .8) for i, x in enumerate(deep)]
    drops = []
    for _ in range(40):
        f = random.choice((520, 700, 900, 1200, 1600))
        drops.append(resonate([random.uniform(-1, 1) * math.exp(-i / 14) for i in range(420)], f, 260))
    for _ in range(620):
        at, gain = int(random.uniform(.05, sec - .3) * RATE), random.random() ** 2.5 * 1.5 + .12
        for i, x in enumerate(random.choice(drops)):
            out[at + i] += x * gain
    return out
def scratch(sec, f=3000):
    """Kursun kalemin tek cizgisi."""
    raw = noise(sec); n = len(raw)
    a, b = resonate(raw, f, 1500), resonate(raw, f * 1.7, 2200)
    return [(a[i] + .8 * b[i]) * math.sin(math.pi * i / n) ** .7 * (.75 + .25 * math.sin(i / RATE * TAU * 70)) for i in range(n)]
def film_pencil(v):
    parts, at = [], .02
    while at < 2.7:
        sec = random.choice((.07, .09, .12, .2, .3)); parts.append((scratch(sec, random.uniform(2500, 3600)), at, random.uniform(.5, 1))); at += sec + random.choice((.02, .04, .05, .14))
    return mix(*parts)
def film_erase(v):
    """Silgi: kagitta gidip gelen yumusak lastik."""
    def rub(sec, f): return [x * math.sin(math.pi * i / (sec * RATE)) ** 1.3 for i, x in enumerate(resonate(soften(noise(sec), .35), f, 500))][:int(sec * RATE)]
    return mix(*[(rub(.115, 620 + 210 * (n % 2)), n * .098, 1 - .06 * n) for n in range(6)], *[(dum(150, .05, .3), n * .098, .05) for n in range(6)])
def film_tick(v): return mix((tek(1250, .05), 0, 1), (clink(1760, .1, .3), .004, .3))
def film_ding(v): return mix((clink(1568, .5, .4), 0, .9), (clink(2093, .8, .4), .09, .9), (saz(note("C5"), .6, .4), .09, .4))
def film_slap(v): return mix((tek(620, .06), 0, 1), (soften(noise(.05), .6), 0, 1), (dum(130, .16), 0, 1), (boing(240, .3, 18, 1.5), .05, .6))
def film_keys(v): return mix(*[(mix((tek(random.uniform(1300, 1900), .03), 0, 1), (dum(210, .03, .4), 0, .4)), n * .056 + random.uniform(0, .02), random.uniform(.6, 1)) for n in range(22)])
def film_engine(v):
    """Makine: ugultu, disli, arada modem ciyaklamasi. Plan bitince kesilir."""
    sec = 10.0
    hum = [(.3 * math.sin(TAU * 58 * t + 1.5 * math.sin(TAU * 7 * t)) + .16 * math.sin(TAU * 174 * t + 2 * math.sin(TAU * 3.5 * t))) * min(1, t * 5, (sec - t) * 3) for t in (i / RATE for i in frames(sec))]
    parts = [(hum, 0, 1)] + [(tek(520 if n % 4 else 760, .04), n * .125, .22) for n in range(78)]
    return mix(*parts, *[(modem(0), .5 + n * .86 + .2 * random.random(), .2) for n in range(10)])
def film_jackpot(v):
    b = .055
    return mix(*[(clink(note(n), .3, .7), k * b, .6) for k, n in enumerate(("C5", "E5", "G5", "C6", "E5", "G5", "C6", "E6", "G5", "C6", "E6", "G6"))], (melody("G4 C5 E5 G5:3 E5 G5:5", .1, lambda f, d: kazoo([(0, f), (1, f)], d)), .3, .7), (jingle(.7), .6, .8), (dum(70, .3, 3), 0, .9), (dum(70, .3, 3), .6, .9))
def film_likes(v):
    parts, at, n = [], 0.0, 0
    while at < 1.7:
        parts.append((clink(1000 * 2 ** (at * .8), .07, .6), at, .5 + .25 * at)); at += max(.022, .16 - at * .16); n += 1
    return mix(*parts)
def film_flood(v):
    """Cikartma saganagi: once tek tuk, sonra her yandan; en sonda bir tokmak."""
    parts = []
    for k in range(120):
        at = .25 + 2.95 * (k / 120) ** .62
        parts.append((mix((tek(random.uniform(500, 1500), .04), 0, 1), (plop(random.uniform(200, 500), random.uniform(700, 1500), .05), 0, .8)), at, .35 + .3 * k / 120))
    for k in range(9): parts.append((random.choice((boing(random.uniform(170, 330), .25, 18, 1.8), kazoo([(0, random.uniform(300, 700)), (.12, random.uniform(300, 700))], .13), voice([(0, 260), (.1, 330)], .12, random.choice("aeu"), .3))), 1.0 + k * .24, .55))
    return mix(*parts, (slam(0), 3.45, 1.7), (jingle(.5), 3.45, .8), (film_jackpot(0)[:int(.7 * RATE)], 3.47, .4))
def film_papers(v):
    """Ucusan kagitlar."""
    def leaf(sec, rate): return [x * abs(math.sin(math.pi * i / RATE * rate)) ** 1.5 * math.sin(math.pi * i / (sec * RATE)) for i, x in enumerate(soften(noise(sec), .7))]
    return mix(*[(leaf(random.uniform(.3, .8), random.uniform(9, 17)), random.uniform(0, 1.0) ** 1.3, random.uniform(.4, 1)) for _ in range(9)])
def film_stamp(v): return mix((dum(70, .26, 3.4), 0, 1.4), (soften(noise(.07), .45), 0, 1), (tek(330, .08), .004, .9), (tek(480, .06), .13, .3))
def film_steps(v):
    """Islak adimlar: 'plaf' diye basar, su kenara acilir, damlalar geri duser. Son adimin suyu da duyulur."""
    def splash():
        sec = .42
        raw = noise(sec); y1 = y2 = 0.0; body = []
        for i, x in enumerate(raw):
            t = i / RATE; f = 420 + 1500 * min(1, t / .13) - 500 * max(0, t - .13)
            r = math.exp(-math.pi * 420 / RATE); y = x * (1 - r) + 2 * r * math.cos(TAU * f / RATE) * y1 - r * r * y2
            y2, y1 = y1, y; body.append(y * min(1, t / .02) * math.exp(-max(0, t - .05) * 11))
        drops = [(plop(random.uniform(380, 620), random.uniform(900, 1500), random.uniform(.03, .05)), random.uniform(.1, .36), random.uniform(.12, .3)) for _ in range(7)]
        return mix((body, 0, 2.4), *drops)
    parts = []
    for n in range(7): parts += [(splash(), .27 + n * .582, 1 if n % 2 else .8), (dum([88, 74][n % 2], .07, 1), .27 + n * .582, .22)]
    return mix(*parts, ([0.0] * int(.05 * RATE), 4.15, 1))
def film_motor(v):
    """Yaklasan kamyon."""
    sec = 2.3; out = reed([(0, 46), (1.6, 58), (2.3, 84)], sec, 5, ((180, 120), (520, 260)), .05, 21)
    return [x * (.12 + .88 * (i / RATE / sec) ** 2.2) for i, x in enumerate(mix((out, 0, 1), (soften(noise(sec), .2), 0, .6)))]
def film_truck(v):
    """Korna ve fren; donma aninda bicak gibi kesilir."""
    horn = lambda sec: mix((reed([(0, 311), (sec, 311)], sec, 4, ((700, 200), (1500, 260)), .004), 0, 1), (reed([(0, 392), (sec, 392)], sec, 4, ((700, 200), (1500, 260)), .004), 0, .9), (reed([(0, 466), (sec, 466)], sec, 4, ((900, 200), (1900, 260)), .004), 0, .7))
    brake = [x * min(1, i / RATE * 2) for i, x in enumerate(whistle([(0, 2300), (.7, 2500), (1.0, 2050)], 1.0, .5))]
    return mix((horn(.22), 0, .7), (horn(1.18), .34, 1), (brake, .52, .6))[:int(1.53 * RATE)]
def film_freeze(v):
    ring = [.22 * math.sin(TAU * 3140 * t) * min(1, t * 6) * math.exp(-t * 1.6) for t in (i / RATE for i in frames(1.2))]
    return mix((dum(44, .8, 5), 0, 1.4), (ring, .05, 1))
def film_crash(v):
    """Carpma gosterilmez: toz, teneke, yuvarlanan jant kapagi."""
    parts = [(dum(42, .7, 5), 0, 1.6), (soften(noise(.4), .35), 0, 1), (shutter(.3, 8, False), .04, .5), (film_papers(0), .15, .8)]
    at, gap = .55, .17
    while gap > .02: parts.append((clink(1180, .12, 1.3), at, .32)); at += gap; gap *= .82
    return mix(*parts)
def film_snap(v):
    """SLAK: iki yarim birbirine yapisti."""
    return mix((tek(760, .05), 0, 1.2), (soften(noise(.035), .85), 0, 1.3), (dum(150, .16, 2.6), .004, 1.2), (crackle(.07, 700, 260, 2500), .02, .5), (clink(1976, .3, .8), .03, .55))
def film_loom(v):
    """Karaltilar yukselir."""
    parts = [(reed([(0, f * .7), (1.6, f), (2.6, f)], 2.6, 3, ((260, 120), (700, 220)), .02, 5, release=.6), k * .12, .5) for k, f in enumerate((55, 82, 98))]
    return mix(*parts, (dum(40, .6, 4), 0, 1), (dum(40, .6, 4), .9, 1.1), *[(voice([(0, 120 - 8 * n), (.09, 90 - 6 * n)], .12, "aeo"[n % 3], .4), 1.3 + .15 * n, .5) for n in range(5)])
def film_blink(v): return mix((dum(58, .3, 3), .05, 1.2), (soften(noise(.26), .14), 0, .9), (plop(420, 110, .16), .03, .6), (voice([(0, 105), (.3, 78)], .34, "u", .7), .12, .4))
def film_wake(v): return mix((soften(noise(.5), .12), 0, .6), *[(saz(note(n), .9, .6), .06 * k, .6) for k, n in enumerate(("A3", "E4", "A4", "B4", "C#5", "E5"))], (clink(note("A6"), .7, .5), .36, .5), (jingle(.4), .3, .3))
def film_dark(v):
    """Goz kapaginin ici: kalp ve ugultu."""
    beats = [part for k in range(9) for part in heart(.6 + 1.25 * k, .8)]
    hum = [.1 * (math.sin(TAU * 44 * t) + math.sin(TAU * 46.5 * t)) * min(1, t, (12 - t)) for t in (i / RATE for i in frames(12))]
    return mix((hum, 0, 1), *beats)
FILM = (film_box, film_lullaby, film_rain, film_pencil, film_erase, film_tick, film_ding, film_slap, film_keys, film_engine, film_jackpot, film_likes, film_flood, film_papers, film_stamp, film_steps, film_motor, film_truck, film_freeze, film_crash, film_snap, film_loom, film_blink, film_wake, film_dark)


SOUNDS = {f.__name__: (f, 3 if f in (hit, final, squish, bit_goof, bit_serious, ui_click) else 1) for f in (ui_click, ui_slide, ui_open, ui_close, ui_page, ui_sticker, ui_equip, ui_unequip, ui_on, ui_off, ui_locked, ui_broke, hit, thump, slam, final, brk, squish, bite, collect, ram, tick, danger, upgrade, crit, level, connect, disconnect,
    overtime, full, boss_intro, boss_cry, boss_phase, boss_stun, boss_defeat, win_rifki, win_ceo, win_truva, win_agi, evade, charge, parry, ready, rage, nova, kernel_panic, zap, zap_chain, bolt, cmos, bsod, stack, overcharge,
    segfault, reveal, legend, discovery, epic, mythic, modem, mech, crt, laser, case_hack, case_copy, case_beam, case_gulp, case_burp, case_birth, bit_goof, bit_serious, bit_lock, bit_slash, bit_shatter, bit_rewind, bit_saga, bit_dread, bit_near, bit_threat, bit_lick, bit_splat, bit_gift,
    w2_fan, w2_splat, w2_print, w2_boom, w2_horn, w2_message, w2_wake, w2_air, w2_bsod)}
SOUNDS["break"] = (SOUNDS.pop("brk")[0], 1)
SOUNDS["zip"] = (zipper, 1)
# Bu on eklerle baslayan her fonksiyon kendiliginden listeye girer.
SOUNDS.update({name: (f, 1) for name, f in list(globals().items()) if name.startswith(("kes_", "film_", "kule_", "halis_", "w2_"))})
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
