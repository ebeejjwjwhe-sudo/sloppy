# Oyunun muziklerini uretir:  python -X utf8 tools/build_music.py [ad...]      (ffmpeg gerekir)
# Her parca SONGS'ta bir kayittir ve kusursuz doner: tasan notalar basa sarilir. Calgilar build_sfx.py'dendir.
#   beat   : bir adimin suresi (sn), steps : olcudeki adim sayisi (8 = 4/4, 9 = 9/8, 7 = 7/8, 6 = vals)
#   form   : bolum harfleri. Ekler: '~' ikinci ezgi calgisi, '-' ezgisiz, '+' ezgiyi bir de canlar (ya da `double`) ikiler
#   ezgi   : 'A4:2 C5 -:3' (nota:adim, '-' sus), olculer '|' ile ayrilir ve tam dolmalidir
#   desen  : olcuye esit yayilan harfler. comp/bass: akorun kacinci sesi ('c' butun akor, 'v' besli), davul: vuruslar, '.' bos
#   Bolumun ucuncu parcasi sozluktur; o bolumde sarkinin ayarini ezer (lead, bass, comp, drums, low, up...). Yalniz bolumde olanlar:
#   riff   : notayla yazilmis bas (olculer sirayla doner),  gag : "olcu.adim:vurus*kazanc" listesi (tek seferlik komik sesler)
#   under  : bas notalarini bir de `homurtu` ile, bu kazancla calar (Boss'un tehlikesi buradan gelir)
#   shade  : (calgi, kazanc) ezgiyi bir oktav asagidan da calar; padkind: `pad` hangi calgiyla (koro, ugultu)
#   swing  : 0-0.33 sallanma, drunk : ezginin sent olarak akort bozuklugu, up : ezgi oktavi (.5 = bir oktav pes)
# World 1'in Boss ve tur muzikleri (Gorev 60) bilerek zurna, saz, darbuka ve Hicaz araligi KULLANMAZ: Misir gibi duyuluyordu.
import array
import os
import random
import subprocess
import sys
from functools import lru_cache
from multiprocessing import Pool

import math
from build_sfx import RATE, TAU, boing, brass, clink, crackle, dum, fm, frames, growl_low, jingle, kazoo, level_of, mix, modem, noise, note, plop, pulse, reed, saz, shutter, soften, tek, tuba, voice, whistle, zurna

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio", "music")


# ---------------------------------------------------------------- calgilar (frekans, sure)

def low(f, d):
    """Yuvarlak bas."""
    return [(math.sin(TAU * f * t) + .45 * math.sin(2 * TAU * f * t) + .16 * math.sin(3 * TAU * f * t)) * math.exp(-t * 2.2) * min(1, t / .006, (d - t) / .03) for t in (i / RATE for i in frames(d))]


def pad(f, d):
    """Arkadaki yumusak org."""
    return [(math.sin(TAU * f * t) + .5 * math.sin(TAU * f * 1.004 * t) + .22 * math.sin(2 * TAU * f * t)) * min(1, t / .18, (d - t) / .2) for t in (i / RATE for i in frames(d))]


def choir(vowel):
    return lambda f, d: voice([(0, f), (9, f)], d + .08, vowel, .05, .04, .1)


def bars(f, d, modes, tick=0.0):
    """Tahta ya da metal cubuk: (kat, kazanc, sonme) kipleri."""
    return [(sum(g * math.sin(TAU * f * m * t) * math.exp(-t * k) for m, g, k in modes) + random.uniform(-tick, tick) * math.exp(-t * 400)) * min(1, t / .001, (d - t) / .02) for t in (i / RATE for i in frames(d))]


def toy(f, d):
    """Akordu kacmis oyuncak piyano."""
    d = max(.3, d * 1.4)
    return mix((bars(f, d, ((1, 1, 5), (3.02, .4, 9), (6.1, .15, 18)), .5), 0, 1), (bars(f * 1.009, d, ((1, .7, 5), (3.02, .25, 9))), 0, 1))


def squeezebox(f, d):
    """Korugu delik akordeon: iki akortsuz dil."""
    out = []
    for t in (i / RATE for i in frames(d)):
        v = sum(math.sin(TAU * f * k * t) / k + .8 * math.sin(TAU * f * 1.011 * k * t) / k for k in (1, 2, 3, 5))
        out.append(v * (1 + .15 * math.sin(TAU * 6 * t)) * min(1, t / .015, (d - t) / .04))
    return out


def wide(f, d):
    """Keygen kare dalgasi: genisligi surekli oynar."""
    out = []
    for i in frames(d):
        t = i / RATE
        out.append((1.0 if (f * t) % 1 < .3 + .18 * math.sin(TAU * 1.7 * t) else -.6) * min(1, t / .003, (d - t) / .02) * (.65 + .35 * math.exp(-t * 7)))
    return soften(out, .5)


def robot(f, d):
    """Guler yuzlu musteri temsilcisi: titresimsiz, heceli."""
    return mix((voice([(0, f * .97), (.02, f), (9, f)], d, "aeo"[round(f) % 3], .02, .01, .04), 0, 1), (soften(pulse(f, d, .5), .2), 0, .25))


PLAY = {
    "tuba": tuba, "bando": brass, "homurtu": growl_low, "oyuncak": toy, "akordeon": squeezebox, "keygen": wide, "robot": robot,
    "kemik": lambda f, d: bars(f, max(.22, d), ((1, 1, 9), (3.95, .45, 22), (9.1, .2, 45)), .6),
    "porselen": lambda f, d: mix((clink(f, max(.45, d * 2), .5), 0, 1), (clink(f * 1.014, max(.45, d * 2), .3), .012, .6)),
    "klavsen": lambda f, d: [v * math.exp(-i / RATE * 6) for i, v in enumerate(soften(pulse(f, max(.2, d), .1), .7))],
    "hayalet": lambda f, d: fm(f, d, 1, .5, .3, 3, .3, .11, .022, .03),
    "slap": lambda f, d: fm(f, max(.12, d), 1, 6, 1.1, 20, 4, 0, 0, .002),
    "ordek": lambda f, d: reed([(0, f * .56), (.05, f * .5), (9, f * .485)], d, 1.6, ((1150, 260), (1900, 320)), .01, 7),
    "saz": lambda f, d: saz(f, max(.35, d * 1.5), .5), "tel": lambda f, d: saz(f, max(.16, d), .75),
    "can": lambda f, d: clink(f, max(.4, d * 1.8), .45), "kazoo": lambda f, d: soften(kazoo([(0, f * .97), (.03, f), (9, f)], d), .55),
    "zurna": lambda f, d: soften(zurna(f, d), .6), "bit": lambda f, d: soften(pulse(f, d, .25), .5), "ince": lambda f, d: soften(pulse(f, d, .125), .45),
    "koro": choir("a"), "ugultu": choir("u"), "low": low, "asit": lambda f, d: soften(pulse(f, d, .5), .28), "pad": pad,
}
DRUMS = {
    "K": lambda: dum(52, .26, 3.4), "D": lambda: dum(82, .2, 2.4), "T": lambda: tek(880, .07), "t": lambda: tek(1080, .045),
    # Ev ve bilgisayar esyasi (Gorev 60)
    "s": lambda: mix((snap(.17, 26), 0, 1), (dum(185, .1, .8), 0, .9)), "C": lambda: mix((snap(.02, 200), 0, .7), (snap(.02, 200), .012, .7), (snap(.13, 40), .024, 1)), "O": lambda: snap(.2, 14),
    "k": lambda: mix((tek(1900, .018), 0, 1), (tek(1500, .015), .03, .5)), "y": lambda: mix((tek(random.uniform(1200, 1700), .03), 0, 1), (dum(230, .03, .4), 0, .5)),
    "p": lambda: plop(300, 900, .06), "b": lambda: mix((plop(240, 560, .09), 0, 1), (plop(420, 980, .06), .06, .6)), "x": lambda: mix((snap(.03, 120), 0, 1), (tek(420, .05), .02, 1), (snap(.03, 120), .07, .7)),
    "R": lambda: mix((dum(62, .3, 3), 0, 1.4), (snap(.2, 22, .35), 0, 1), (tek(240, .12), .01, 1), (tek(310, .08), .1, .4)), "G": lambda: bars(210, .7, ((1, 1, 6), (1.51, .8, 7), (2.63, .6, 9), (4.2, .4, 14)), .8),
    "F": lambda: reed([(0, 420), (.12, 610), (.2, 520), (.42, 880)], .42, 2.2, ((900, 200), (1700, 260)), .09, 23), "f": lambda: tuba(62, .34), "q": lambda: PLAY["ordek"](520, .14), "c": lambda: whistle([(0, 900), (.07, 1500), (.16, 1150)], .17, .03),
    "d": lambda: clink(1480, .7, .4), "m": lambda: mix(*[(modem(0), .085 * n, 1) for n in range(5)]), "P": lambda: crackle(.3, 70, 90, 700, 500), "V": lambda: mix((snap(.32, 9, .5), 0, .6), (dum(48, .34, 4), .22, 1.5)),
    "e": lambda: mix(*[(fm(f, .4, 2, 1.2, .2, 9, 5), 0, 1) for f in (262, 330, 370)]), "N": lambda: mix(*[(brass(f * (1 - .02 * n), .13), .12 * n, 1) for n, f in enumerate((660, 588, 494, 392, 294, 196))]), "o": lambda: boing(170, .32, 15, 2.2),
    "S": lambda: soften(noise(.11), .55), "h": lambda: [v * math.exp(-i / 260) for i, v in enumerate(noise(.05))], "J": lambda: jingle(.13), "B": lambda: dum(40, .6, 4),
}
LOUD = {"s": .72, "C": .5, "O": .2, "k": .28, "y": .24, "p": .35, "b": .2, "x": .34, "R": .9, "G": .5, "F": .3, "f": .7, "q": .3, "c": .22, "d": .42, "m": .2, "P": .32, "V": 1.0, "e": .42, "N": .34, "o": .26,
    "K": 1.0, "D": .85, "T": .5, "t": .3, "S": .5, "h": .16, "J": .3, "B": 1.25}


def snap(sec, fall, amount=.8):
    """Trampet, alkis, zimba: sonen hisirti."""
    return [v * math.exp(-i / RATE * fall) for i, v in enumerate(soften(noise(sec), amount))]


def even(buf, fade=True):
    """Her calgi ayni yukseklikte baslar; ayar kazanclardadir."""
    gain = .2 / max(1e-6, level_of(buf))
    tail = min(len(buf), 200)
    return [v * gain * min(1, (len(buf) - i) / tail) for i, v in enumerate(buf)]


@lru_cache(None)
def sound(kind, f, d):
    return even(PLAY[kind](f, d))


@lru_cache(None)
def drum(key):
    return even(DRUMS[key]())


# ---------------------------------------------------------------- dizici

SHAPES = {"": (0, 4, 7), "m": (0, 3, 7), "7": (0, 4, 10), "dim": (0, 3, 6), "+": (0, 4, 8), "M7": (0, 4, 11), "m7": (0, 3, 10), "5": (0, 7, 12)}


def tone(chord, index, octave):
    cut = 2 if chord[1:2] in ("#", "b") else 1
    shape = SHAPES[chord[cut:]]
    if index == "v":
        return note(chord[:cut] + str(octave)) * 2 ** ((6 if "dim" in chord else 7) / 12)
    index = int(index)
    return note(chord[:cut] + str(octave)) * 2 ** ((shape[index % 3] + 12 * (index // 3)) / 12)


def bars_of(name, text, steps):
    bars = [bar.split() for bar in text.split("|")]
    for k, bar in enumerate(bars):
        total = sum(float(word.partition(":")[2] or 1) for word in bar)
        assert total == steps, "%s: %d. olcu %g adim, %g olmali" % (name, k + 1, total, steps)
    return bars


def build(name):
    song = SONGS[name]
    random.seed(name)
    beat, steps = song["beat"], song.get("steps", 8)
    form = song["form"].split()
    parts = {key: (text[0].split(), bars_of(name, text[1], steps), text[2] if len(text) > 2 else {}) for key, text in song["parts"].items()}
    for key, (chords, bars, _) in parts.items():
        assert len(chords) == len(bars), "%s %s: %d akor, %d olcu" % (name, key, len(chords), len(bars))
    size = round(sum(len(parts[f[0]][0]) for f in form) * steps * beat * RATE)
    left, right, lead = ([0.0] * size for _ in range(3))

    def put(bus, buf, at, gain):
        k = round(at * RATE) % size
        for v in buf:
            bus[k] += v * gain
            k += 1
            if k == size:
                k = 0

    swing = song.get("swing", 0.0)

    def warp(step):
        """Sallanma: adim ciftinin ilki uzar, ikincisi gecikir."""
        base, rest = step // 2 * 2, step % 2
        return base + (rest * (1 + swing) if rest < 1 else 1 + swing + (rest - 1) * (1 - swing))

    def pattern(text, index, at):
        """Olcu sirasina gore desen: '/' ile ayrilan desenler donusumlu calar."""
        options = text.split("/")
        row = options[index % len(options)]
        step = steps * beat / len(row)
        for i, mark in enumerate(row):
            if mark != ".":
                hold = 1
                while i + hold < len(row) and row[i + hold] == "." and hold < 4:
                    hold += 1
                yield mark, at + (warp(i * steps / len(row)) * beat if swing else i * step), hold * step

    at = 0.0
    index = 0
    for piece in form:
        chords, bars, extra = parts[piece[0]]
        look = {**song, **extra}
        first, second = look["lead"]
        riff = bars_of(name, look["riff"], steps) if "riff" in look else None
        for gag in look.get("gag", ()):
            place, _, what = gag.partition(":")
            bar, _, step = place.partition(".")
            mark, _, gain = what.partition("*")
            when = at + ((int(bar) - 1) * steps + warp(float(step))) * beat
            put(left, drum(mark), when, LOUD[mark] * float(gain or 1))
            put(right, drum(mark), when, LOUD[mark] * float(gain or 1))
        for place, (chord, bar) in enumerate(zip(chords, bars)):
            low_kind, low_gain, under = look.get("low", "low"), look.get("lowgain", .62), look.get("under", 0)
            if riff:
                when = 0.0
                for word in riff[place % len(riff)]:
                    pitch, _, length = word.partition(":")
                    span = float(length or 1)
                    if pitch != "-":
                        buf = sound(low_kind, note(pitch), round(span * beat * .95, 4))
                        put(left, buf, at + warp(when) * beat, low_gain)
                        put(right, buf, at + warp(when) * beat, low_gain)
                        if under:
                            buf = sound("homurtu", note(pitch), round(span * beat * .95, 4))
                            put(left, buf, at + warp(when) * beat, under)
                            put(right, buf, at + warp(when) * beat, under)
                    when += span
            else:
                for mark, when, hold in pattern(look["bass"], index, at):
                    buf = sound(low_kind, tone(chord, mark, 2), round(hold, 4))
                    put(left, buf, when, low_gain)
                    put(right, buf, when, low_gain)
                    if under:
                        buf = sound("homurtu", tone(chord, mark, 2), round(hold, 4))
                        put(left, buf, when, under)
                        put(right, buf, when, under)
            for mark, when, hold in pattern(look["comp"], index, at):
                for k in (0, 1, 2) if mark == "c" else (mark,):
                    f = tone(chord, k, 4 if piece[1:] == "-" else 3)
                    share = look.get("compgain", 1.0) * (.55 if mark == "c" else 1)
                    put(left, sound(look["chord"], f, round(hold * look.get("gate", 1), 4)), when, .36 * share)
                    put(right, sound(look["chord"], f, round(hold * look.get("gate", 1), 4)), when, .18 * share)
            if "pad" in look:
                for k in range(3):
                    f = tone(chord, k, 3)
                    put(left, sound(look.get("padkind", "pad"), f, round(steps * beat + .12, 4)), at, look["pad"] * .6)
                    put(right, sound(look.get("padkind", "pad"), f, round(steps * beat + .12, 4)), at, look["pad"])
            for row in look["drums"]:
                for mark, when, _ in pattern(row, index, at):
                    soft = 1 if mark in "KDB" else random.uniform(.8, 1.0)
                    put(left, drum(mark), when, LOUD[mark] * soft * (.8 if mark in "hJt" else 1))
                    put(right, drum(mark), when, LOUD[mark] * soft)
            spot = 0.0
            for word in bar:
                pitch, _, length = word.partition(":")
                span = float(length or 1)
                when = at + (warp(spot) if swing else spot) * beat
                if pitch != "-" and "-" not in piece:
                    f = note(pitch) * look.get("up", 1)
                    if "drunk" in look:
                        f *= 2 ** (random.choice((-1, 0, 0, 1)) * look["drunk"] / 1200)
                    put(lead, sound(second if "~" in piece else first, f, round(span * beat * .95, 4)), when, look.get("loud", .75))
                    if "shade" in look:
                        put(lead, sound(look["shade"][0], f / 2, round(span * beat * .95, 4)), when, look["shade"][1])
                    if "+" in piece:
                        put(lead, sound(look.get("double", "can"), f * 2, round(span * beat * .95, 4)), when, .3)
                spot += span
            at += steps * beat
            index += 1

    # Ezgiye iki yana dagilan yanki.
    wet = song.get("echo", 1.0)
    late, later = round(beat * 3 * RATE), round(beat * 5 * RATE)
    for i in range(size):
        left[i] += lead[i] + .26 * wet * lead[i - late]
        right[i] += lead[i] + .2 * wet * lead[i - later]
    rms = math.sqrt(sum(v * v for v in left) / size)
    gain = .15 / rms
    data = array.array("h", bytes(size * 4))
    for i in range(size):
        data[2 * i] = int(30000 * math.tanh(left[i] * gain))
        data[2 * i + 1] = int(30000 * math.tanh(right[i] * gain))
    file = os.path.join(OUT, name + ".ogg")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "s16le", "-ar", str(RATE), "-ac", "2", "-i", "-", "-fflags", "+bitexact", "-c:a", "libvorbis", "-q:a", "3", file], input=data.tobytes(), check=True)
    seam = abs(data[0] - data[-2]) / 32768
    return "%-12s %5.1f sn  %4d KB  tepe %.2f  dikis %.3f" % (name, size / RATE, os.path.getsize(file) // 1024, max(map(abs, data)) / 32768, seam)


# ---------------------------------------------------------------- parcalar

SONGS = {
    # Ana menu: aksamustu cay bahcesi.
    "menu": dict(beat=.22, form="A A~ B A+", lead=("saz", "can"), chord="saz", comp="0.2.1.2.", bass="0...2.../0...2.1.", pad=.1,
        drums=["D.....T.D...T...", "..h...h...h...h."],
        parts={"A": ("Dm Bb F C Dm Gm A A", "D4:2 F4 A4:3 G4 F4 | D4:2 F4 Bb4:3 A4:2 | C5:3 A4 F4:2 G4 A4 | G4:4 E4:2 C4:2 | D4:2 F4 A4:3 Bb4 A4 | G4:2 Bb4 D5:3 C5 Bb4 | A4:3 G4 F4 E4 F4 E4 | A4:6 -:2"),
               "B": ("Bb C Am Dm Gm C F A", "D5:3 C5 Bb4:2 F4:2 | E5:3 D5 C5:2 G4:2 | C5:3 A4 E4:2 A4:2 | D5:6 A4:2 | Bb4:2 D5 G5:3 F5 D5 | E5:2 C5 G4:3 A4 Bb4 | A4:3 C5 F5:2 E5 D5 | C#5:4 E5:2 C#5:2")}),
    # Yetenek agaci: hesap defteri basinda sakin sakin.
    "tree": dict(beat=.24, form="A A~ B~ A", lead=("can", "saz"), chord="saz", comp="0.1.2.4./0.2.1.2.", bass="0.....2./0...1...", pad=.16, loud=.55,
        drums=["K.........K.....", "....t.......t...", "..h...h...h...h."],
        parts={"A": ("Em C G D Em Am C D", "G4:2 B4:2 E5:4 | -:2 D5:2 C5:2 G4:2 | B4:3 A4 G4:4 | -:2 A4:2 D5:2 F#4:2 | G4:2 B4:2 E5:3 F#5 | E5:3 C5 A4:4 | G4:2 C5:2 E5:2 D5:2 | D5:2 A4:6"),
               "B": ("C D Bm Em Am D G B", "E5:3 D5 C5:2 G4:2 | F#5:3 E5 D5:2 A4:2 | D5:3 B4 F#4:2 B4:2 | G4:3 F#4 E4:4 | C5:2 B4:2 A4:2 E4:2 | D5:2 C5:2 A4:2 F#4:2 | G4:3 A4 B4:4 | D#5:4 B4:4")}),
    # World 2 turlari (Gorev 60): kule insaati, topallayan sirk, gece vardiyasi. Dugun ve mehter yok, akraba temasi kalkti.
    "run_3": dict(beat=.16, form="A A~ B~ A+ B", lead=("kemik", "bit"), chord="oyuncak", comp="0.2.1.2.", bass="0..0.0v./0..0..v.", low="tuba", loud=.62, echo=.4, double="oyuncak",
        drums=["K...K...K...K...", "....s.......s.../....s.......s.ss", "k.k.k.kkk.k.k.kk"],
        parts={"A": ("Am Am Dm G Am F G Am", "A4:2 C5 B4 A4:2 E4:2 | A4 B4 C5 D5 E5:4 | F5:2 E5 D5 F5:2 D5:2 | D5:2 B4 D5 G4:4 | C5:2 B4 A4 E5:2 C5:2 | A4 C5 F5:2 E5:2 C5:2 | B4:2 G4 B4 D5:2 B4:2 | A4:6 -:2"),
               "B": ("F C Dm Am F G Em Em", "A4:2 C5:2 F5:4 | E5:2 G5:2 E5:4 | F5 E5 D5 E5 F5:2 A5:2 | E5:3 D5 C5:4 | F5:2 E5 C5 A4:4 | G5:2 F5 D5 B4:4 | E5 D5 B4 G4 B4:2 D5:2 | E5:6 -:2")}),
    "run_4": dict(beat=.145, steps=9, form="A A~ A+ A~", lead=("kazoo", "tuba"), chord="akordeon", comp=".cc.cc.cc", compgain=.7, gate=.5, bass="0..v..0..", low="tuba", loud=.62, echo=.4, double="porselen",
        drums=["K........", "...s..s../...s..sss", "h.hh.hh.h"],
        parts={"A": ("F Bb C Dm Bb C C7 F", "A5:2 C6 A5:2 F5 C5:3 | D5:2 F5 Bb5:2 F5 D5:3 | E5:2 G5 C6:2 G5 E5:3 | F5:2 D5 A4:6 | Bb5:2 A5 G5:2 F5 D5:3 | G5:2 E5 C5:2 E5 G5:3 | C6 Bb5 A5 G5 F5 E5 D5 C5 B4 | F5:3 C5:3 F5:3", dict(up=.5))}),
    "run_5": dict(beat=.135, form="A A~ A- A+", lead=("bit", "can"), chord="ince", low="asit", comp="01240124", bass="0.0.0.1.", pad=.08, loud=.52,
        drums=["K...K...K...K...", "....S.......S...", "..h...h...h...hh"],
        parts={"A": ("Em C D Bm Em G C Bm", "E5:2 B4 E5 G5:2 F#5 E5 | E5:2 C5 E5 G5:4 | F#5:2 D5 F#5 A5:2 G5 F#5 | D5:4 B4:4 | B5:2 A5 G5 E5:2 G5:2 | D5:2 G5 B5 A5:2 G5:2 | C5 E5 G5 E5 C5:2 E5:2 | D5:2 F#5:2 B5:4")}),
    # Buyuk sloplar: icinden tuba cikan fabrika marsi. Ana Model: sunucu odasinin korosu ve robot sesi.
    "boss_5_0": dict(beat=.125, form="A A~ A- A+", lead=("bando", "kazoo"), shade=("homurtu", .4), chord="bando", comp="c..c..c.", compgain=.6, gate=.5, low="homurtu", lowgain=.9, bass="0.0.v.0.", loud=.6, echo=.4, double="oyuncak",
        drums=["K..K..K.K..K....", "....s.......s.../....s.......s.ss", "k.k.k.k.k.k.k.k.", "............/........G..."],
        parts={"A": ("Gm Gm Cm Dm Gm F Eb F", "G5 G5 F5 D5 Eb5:2 D5:2 | Bb4 C5 D5 Eb5 D5:4 | C5 C5 Eb5 G5 F5:2 Eb5:2 | D5:2 C5 A4 F4:4 | G4 Bb4 D5 G5 G5:2 F5:2 | A5:2 G5 F5 C5:4 | G5 F5 Eb5 D5 Eb5:2 G5:2 | F5:4 C5:4")}),
    "boss_5_1": dict(beat=.105, form="A A~ A- A+", lead=("bando", "keygen"), shade=("homurtu", .4), chord="keygen", comp="0.20.20.", low="homurtu", lowgain=.9, bass="00.000.0", loud=.56, echo=.4, up=.5, double="keygen",
        drums=["K.K.K.K.K.K.K.K.", "....s.......s.ss", "h.hhh.hhh.hhh.hh", "............V..."],
        parts={"A": ("Gm F Gm Dm Gm Cm F Dm", "G5 D5 G5 Bb5 A5 G5 F5 D5 | F5 C5 F5 A5 C6:2 A5:2 | G5 F5 Eb5 D5 C5 D5 Eb5 G5 | F5 A5 D5 F5 A5:4 | D5 G5 Bb5 G5 D5 G5 Bb5:2 | C5 Eb5 G5 C6 Bb5 G5 Eb5:2 | F5 G5 F5 C5 A4 C5 F5 A5 | D5:4 F5:4")}),
    "boss_6_0": dict(beat=.15, form="A A~ A- A+", lead=("koro", "robot"), shade=("bando", .35), chord="robot", comp="0...2.1.", low="homurtu", lowgain=.95, bass="0.000.0.", pad=.2, padkind="koro", loud=.6, echo=.5, double="porselen",
        drums=["B...K.K.B...K...", "....s.......s.ss", "h.h.h.h.h.h.h.h."],
        parts={"A": ("Dm Gm C Dm Bb Gm C Dm", "D5:3 E5 F5:2 D5:2 | G5:3 F5 D5:4 | E5:2 C5:2 G4:4 | D5:6 -:2 | F5:3 G5 Bb5:4 | A5:2 G5:2 D5:4 | C5 D5 E5 G5 F5:2 E5:2 | D5:4 A4:4")}),
    "boss_6_1": dict(beat=.108, form="A A~ A- A+", lead=("robot", "koro"), shade=("homurtu", .45), chord="keygen", low="homurtu", lowgain=.9, comp="02420242", compgain=.7, bass="00000000", pad=.14, padkind="koro", loud=.6, echo=.4, up=.5, double="keygen",
        drums=["K..KK...K..KK.K.", "....s.......s..s", "h.h.h.h.h.h.h.hh", "............V..."],
        parts={"A": ("Dm C Dm Am Dm Gm Am Bb", "D5 A4 D5 F5 E5 D5 C5 A4 | E5 C5 E5 G5 C6:2 G5:2 | D5 F5 A5 F5 D5 F5 A5:2 | C5 E5 A5 G5 E5:4 | F5 E5 D5 F5 A5 G5 F5 D5 | G5 F5 D5 Bb4 G4:4 | A4 C5 E5 G5 F5 E5 C5 E5 | Bb5:4 F5:4")}),
}


# World 1 turlari ve Boss'lari (Gorev 60): ucube ev-ofis-bilgisayar muzikleri. bpm / 2 adim = 1 vurus.
def bpm(speed): return 30.0 / speed


SONGS.update({
    # Masaustu temizligi: korsan CD'den cikma ofis funk'i.
    "run_0": dict(beat=bpm(138), form="A A~ B A+ B~", lead=("kemik", "ordek"), chord="akordeon", comp=".c.c.c.c", compgain=.7, gate=.5, low="slap", bass="0..0.0v...0.v.0.", loud=.62, echo=.4, up=1, double="oyuncak",
        drums=["K.....K.K.......", "....s.......s.../....s.......s.ss", "k.k.k.kkk.k.k.kk"],
        parts={"A": ("C7 C7 F7 C7 C7 A7 D7 G7", "C5 E5 G5 A5 Bb5 A5 G5 E5 | C5 - Eb5 E5 C5:2 -:2 | F5 A5 C6 A5 Eb5:2 F5:2 | E5 Eb5 C5 A4 G4:2 -:2 | C5 E5 G5 A5 Bb5 A5 G5 E5 | C#5 E5 G5 E5 A5:2 G5:2 | F#5 A5 C6 A5 F#5 D5 C5 A4 | B4 D5 F5 D5 G5:2 -:2", dict(gag=["4.6:c", "8.6:e"])),
               "B": ("F7 F#dim C A7 Dm G7 C G7", "A5:2 F5 C5 A4:2 C5:2 | C5 D#5 F#5 A5:2 F#5 D#5:2 | G5:2 E5 C5 G4:2 C5:2 | G5 E5 C#5 E5 A5:4 | F5 A5 F5 D5 A4:2 D5:2 | F5 D5 B4 D5 G5:2 F5:2 | E5 - G5 - E5 C5 A4 G4 | G4 A4 A#4 B4 C5 C#5 D5 F5", dict(up=.5, lead=("bando", "kemik"), gag=["4.5:q", "8.7:c"]))}),
    # Kagit sikistiran fotokopi makinesinin swing'i.
    "run_1": dict(beat=bpm(146), swing=.3, form="A A~ B A+ B~", lead=("oyuncak", "bando"), chord="klavsen", comp="..c...c.", low="slap", bass="0.v.0.v./0.v.01v.", loud=.66, echo=.3, drunk=9, double="kemik",
        drums=["K...K...K...K...", "....s.......s.../....s.......s.s.", "h..hh..hh..hh..h", "................/............P..."],
        parts={"A": ("Am Am Dm Am Am F7 E7 Am", "A4 C5 D5 D#5 E5 - G5 E5 | A5:2 G5 E5 C5 A4 -:2 | D5 F5 A5 F5 G#5 A5 F5 D5 | E5 - C5 - A4:2 -:2 | A4 C5 D5 D#5 E5 - G5 A5 | A5 F5 Eb5 C5 A4 C5 Eb5:2 | E5 D5 B4 G#4 E4 G#4 B4 D5 | C5 A4 G4 E4 A4:2 -:2", dict(gag=["4.6:P", "8.6:f"])),
               "B": ("C G#dim Am D7 C B7 E7 E7", "G5:2 E5 G5 C6:2 G5:2 | G#5 F5 D5 B4 G#4:2 B4:2 | A5:2 E5 C5 A4:2 C5:2 | F#5 A5 C6 A5 F#5:2 D5:2 | G5 E5 C5 E5 G5 A5 G5 E5 | F#5 D#5 B4 D#5 A5:2 F#5:2 | E5:2 D5 B4 G#4:2 B4:2 | E5 D#5 D5 C#5 C5 B4 Bb4 G#4", dict(up=.5, lead=("bando", "oyuncak"), comp=".c.c.c.c", gag=["4.6:x", "8.0:P"]))}),
    # Internet coplugu: ucuz eurodance, olmek uzere olan modem.
    "run_2": dict(beat=bpm(156), form="A A~ B A+ B~", lead=("keygen", "kemik"), chord="keygen", comp="..0...1...2...1.", compgain=.8, low="slap", bass="0.0.0.0.0.0.0.v.", loud=.66, echo=.5, up=.5, double="oyuncak",
        drums=["K...K...K...K...", "....C.......C.../....C.......C.CC", "..h...h...h...h."],
        parts={"A": ("F C Dm Bb F Am Bb C", "A5:2 F5 C5:2 F5 G5 A5 | G5:2 E5 C5 E5:4 | F5:2 A5 D6:2 C6 A5 F5 | D5:3 F5 Bb5:4 | A5:2 F5 C5:2 F5 A5 C6 | C6:2 A5 E5 A5:4 | Bb5 A5 F5 D5 F5 A5 Bb5:2 | G5 C5 E5 G5 C6 Bb5 G5 E5", dict(gag=["8.4:m"])),
               "B": ("F C Dm Bb Gm C7 F C", "A5 - F5 - C5 - A4 C5 | G5 - E5 - C5 - G4 C5 | F5 - D5 - A4 - D5 F5 | D5 C#5 C5 B4 Bb4:2 -:2 | G5 D5 Bb4 D5 G5 A5 Bb5:2 | E5 G5 Bb5 G5 E5 C5 E5 G5 | A5:2 G5 F5 C5:2 F5:2 | E5 F5 F#5 G5 G#5 A5 A#5 B5", dict(up=1, lead=("oyuncak", "kemik"), drums=["K..K..K.K..K..K.", "....s.......s...", "h.h.h.h.h.h.h.hh"], gag=["4.6:q", "8.0:m"]))}),
})


def boss(version, normal, angry, heavy, parts):
    """Uc fazin da ezgisi ayni bolumlerden gelir: A ve B normal, R ofke, H gardiyan. Boylece Boss'u kulaktan tanirsin."""
    for phase, look in enumerate((normal, {**normal, **angry}, {**normal, **heavy})):
        used = {key: value for key, value in parts.items() if key in look["form"]}
        SONGS["boss_%d_%d" % (version, phase)] = {**look, "parts": used}


# Rifki: atletiyle buzdolabina dadanan hirsizin polkasi.
boss(0, dict(beat=bpm(152), under=.75, swing=.3, form="A B A+ B~", lead=("kemik", "tuba"), chord="akordeon", comp=".c.c.c.c", compgain=.75, gate=.45, low="tuba", bass="0...v...", loud=.72, echo=.25, double="oyuncak",
        drums=["K...K...K...K...", "....s.......s.../....s.......s.ss", "..y...y...y...y."]),
    dict(beat=bpm(170), shade=("homurtu", .4), under=.6, swing=.12, form="R A R B~", lead=("bando", "kemik"), up=.5, low="slap", bass="0.v.0.v.", loud=.66, drums=["K.K.K.K.K.K.K.K.", "....s.......s..s/....s..s....s.ss", "y.yyy.yyy.yyy.yy", "............R..."]),
    dict(beat=bpm(146), pad=.3, padkind="koro", shade=("bando", .4), under=0, swing=0, form="H A~ H+", lead=("tuba", "bando"), up=.5, low="homurtu", chord="bando", comp="c.....c.", compgain=.8, loud=.72, lowgain=.95, drums=["B..K..K.B.K...K.", "....s.......s.../....s.......s.ss", "h.h.h.h.h.h.h.h.", "........R......."]),
    {"A": ("Cm Cm F7 Cm Cm Ab7 Bb7 Cm", "C5 - Eb5 - F5 F#5 G5 - | Bb4 - C5:2 -:2 G4 Bb4 | A4 - C5 - Eb5 D5 C5 - | G4:2 Eb4:2 C4:2 -:2 | C5 - Eb5 - F5 F#5 G5 Bb5 | Ab5 - Gb5 - Eb5 C5 Ab4 - | Bb4 D5 F5 Ab5 G5 F5 D5 Bb4 | C5:2 G4 F#4 F4 Eb4 C4:2", dict(gag=["2.4:R*.7", "4.6:F"])),
     "B": ("Fm Cdim Cm Adim D7 G7 Cm G7", "F5:2 C5 Ab4 F4:2 Ab4 C5 | Eb5 D5 Eb5 F#5 A5:2 F#5 Eb5 | G5:3 F5 Eb5 C5 G4:2 | A4 C5 Eb5 F#5 A5:2 -:2 | F#5 - D5 - C5 A4 F#4 A4 | B4 D5 F5 D5 B4 G4 F4 D4 | Eb4 G4 C5 Eb5 D5 C5 Bb4 G4 | G4:2 -:2 G5:.5 F#5:.5 F5:.5 E5:.5 Eb5 D5", dict(gag=["8.2:f"])),
     "R": ("Cm Cm Ab Bb Fm Gm Ab Bb", "C5 C5 Eb5 C5 F5 C5 G5 Eb5 | C5 G4 C5 D5 Eb5 D5 C5 Bb4 | Ab4 C5 Eb5 C5 Ab5 Eb5 C5 Eb5 | Bb5 A5 Ab5 G5 F5 D5 Bb4 D5 | F5 C5 F5 G5 Ab5 G5 F5 C5 | G5 D5 G5 A5 Bb5 A5 G5 D5 | C6 - Ab5 - Eb5 - C5 - | D5 D5 F5 D5 G5 F5 D5 Bb4", dict(gag=["4.7:R", "7.1:p", "7.3:p", "7.5:p", "8.5:F"])),
     "H": ("Cm Cm Gb Gb Fm Fm Ab Bb", "C4:3 Eb4 F#4:2 F4:2 | Eb4:2 C4:4 -:2 | Gb4:3 Bb4 Db5:2 C5:2 | Bb4:2 Gb4:4 -:2 | F4:3 Ab4 C5:2 Bb4:2 | C5:2 Ab4:2 F4:2 -:2 | Ab4:2 C5:2 Eb5:2 Ab5:2 | Bb5:2 Ab5:2 F5:2 D5:2", dict(up=1, riff="C2 C2 C2 C2 Eb2 Eb2 F#2 G2 | C2 C2 C2 C2 Bb2 G2 F#2 F2 | Gb2 Gb2 Gb2 Gb2 Bb2 Bb2 C3 Db3 | Gb2 Gb2 Gb2 Gb2 E2 Eb2 D2 Db2 | F2 F2 F2 F2 Ab2 Ab2 Bb2 C3 | F2 F2 F2 F2 C3 B2 Bb2 A2 | Ab2 Ab2 Ab2 Ab2 C3 C3 Eb3 F3 | Bb2 Bb2 Bb2 Bb2 Bb2 Bb2 A2 Ab2", gag=["6.6:F"]))})

# Cevdet Bey: sunum dosyasindan cikma ofis funk'i; hisseyle beraber ezgi de duser.
boss(1, dict(beat=bpm(142), under=.75, form="A B~ A+ B", lead=("bando", "porselen"), chord="klavsen", comp="..c..c..", low="slap", bass="0..0..v.0.0.1.v./0..0..v.0.v.3...", loud=.66, echo=.25, up=.5, double="porselen",
        drums=["K..K....K.K.....", "....C.......C.../....C.......C.xx", "x.x.x.x.x.x.x.x."]),
    dict(beat=bpm(160), shade=("homurtu", .4), under=.65, form="R A R B", lead=("bando", "keygen"), chord="bando", comp="c..c..c.", gate=.4, bass="0.0.0.v.0.0.1.v.", drums=["K...K.K.K...K.K.", "....s.......s.../....s..s....s.s.", "x.x.x.x.x.x.x.x.", "......P........."]),
    dict(beat=bpm(144), pad=.3, padkind="koro", shade=("bando", .4), under=0, form="H A~ H+", lead=("bando", "tuba"), chord="bando", comp="c..c..c.", low="homurtu", lowgain=.95, up=1, drums=["B..K..K.B..K..K.", "....s.......s.../....s.......s.ss", "x.x.x.x.x.x.x.x.", "............V..."]),
    {"A": ("Dm7 G7 Dm7 G7 Eb7 C7 BbM7 A7", "D5 - F5 D5 - G5 F5 D5 | B4 - D5 B4 - F5 D5:2 | D5 - F5 D5 - A5 G5 F5 | G5:2 F5 D5 B4:2 G4:2 | Eb5 G5 Bb5 Db6:2 Bb5 G5:2 | C5 E5 G5 Bb5:2 G5 E5:2 | A5:2 F5 D5 Bb4:2 D5:2 | A5 - A5 G#5 G5 - E5:2", dict(up=.5, bass="0..0..v.0.0.1.v.", gag=["8.4:N"])),
     "B": ("FM7 Dm7 Gm7 C7 FM7 Bdim Gm7 C7", "A5:3 G5 E5:2 C5:2 | F5:3 E5 D5:4 | Bb5:3 A5 F5:2 D5:2 | E5:2 G5:2 Bb5:2 C6:2 | A5:3 G5 E5 C5 A4 C5 | B4:2 D5 F5 G#5:4 | G5 F5 D5 Bb4 D5:2 F5:2 | E5 - Eb5 - D5 - C5 -", dict(gag=["4.6:d"])),
     "R": ("Dm Bb Dm C Dm F Gm Am", "D5 D5 F5 D5 G5 F5 D5 C5 | Bb4 D5 F5 D5 Bb5 A5 F5 D5 | D5 F5 A5 C6 A5 F5 D5 F5 | E5 C5 G4 C5 E5 G5 E5:2 | D5 D5 F5 D5 A5 G5 F5 D5 | F5 A5 C6 A5 F5 C5 A4 C5 | G4 Bb4 D5 G5 Bb5 G5 D5 Bb4 | A5 G5 F5 E5 D5 C5 B4 C5", dict(up=.5, gag=["4.5:P", "8.4:N"])),
     "H": ("F F Db Db Eb Eb F F", "F4:2 F4 A4 C5:2 A4:2 | G4:2 F4:4 -:2 | Db4:2 Db4 F4 Ab4:2 F4:2 | Eb4:2 Db4:4 -:2 | Eb4:2 G4:2 Bb4:2 Eb5:2 | Db5:2 Bb4:2 G4:2 Eb4:2 | F4:2 A4:2 C5:2 F5:2 | E5 Eb5 D5 Db5 C5 B4 Bb4 A4", dict(riff="F1 F1 F1 F1 A1 A1 C2 C2 | F1 F1 F1 F1 Eb2 Eb2 D2 C2 | Db2 Db2 Db2 Db2 F2 F2 Ab2 G2 | Db2 Db2 Db2 Db2 C2 C2 Bb1 Ab1 | Eb2 Eb2 Eb2 Eb2 G2 G2 Bb2 Bb2 | Eb2 Eb2 Eb2 Eb2 Db2 Db2 C2 Bb1 | F1 F1 F1 F1 A1 A1 C2 C2 | F2 E2 Eb2 D2 Db2 C2 B1 Bb1", gag=["2.6:x", "4.6:x", "8.0:N"]))})

# Setup Hasan: korsan keygen; ezgi %99'da takilir, sonra hickirarak surer.
boss(2, dict(beat=bpm(160), under=.6, form="A B A+ B~", lead=("keygen", "ince"), chord="ince", comp="01210121", compgain=.7, low="asit", bass="0.0.v.0.0.0.1.v.", loud=.62, echo=.5, up=.5, double="keygen",
        drums=["K.....K...K.....", "....s.......s.../....s..s....s.ss", "h.h.h.h.h.h.h.h."]),
    dict(beat=bpm(176), shade=("homurtu", .4), under=0, lowgain=.85, form="R A R B", lead=("keygen", "bando"), low="homurtu", bass="00.00.0000.00.v.", drums=["K.....K.K..K....", "....s..s....s.../....s..s....s.ss", "h.hhh.h.h.hhh.h."]),
    dict(beat=bpm(150), pad=.3, padkind="koro", shade=("bando", .4), under=0, form="H A~ H+", lead=("keygen", "bando"), low="homurtu", lowgain=.95, comp="c.......", chord="keygen", drums=["B..K....B.K.....", "....s.......s.../....s.......s.ss", "h.h.h.h.h.h.h.h.", "..............G."]),
    {"A": ("Em C G D Em C Am Bm", "E5 - B4 E5 G5 F#5 E5 D5 | E5 - C5 E5 G5:2 A5 G5 | B5:2 G5 D5 B4 D5 G5:2 | A5 G5 F#5 A5 D5:4 | E5 E5 E5 E5 E5 E5:.5 E5:.5 E5:.5 E5:.5 E5 | C6 - B5 - G5 - E5 - | A5 G5 E5 C5 A4 C5 E5 A5 | B5:2 A5 F#5 D5:2 B4:2", dict(gag=["5.7:e"])),
     "B": ("Am F C G Am F Dm G", "A5:2 E5:2 C5:2 E5:2 | F5:3 E5 C5:4 | G5:2 E5:2 C5:2 G5:2 | D5:3 B4 G4:4 | A5 B5 C6 B5 A5:2 E5:2 | A5 G5 F5 C5 A4:2 C5:2 | D5 F5 A5 F5 D5 F5 A5 C6 | B5:2 G5:2 D5 F5 G5:2", dict(gag=["4.4:P", "8.6:p"])),
     "R": ("C C G G F F G G", "E5 C5 G5 C5 E5 C5 G5 E5 | C6 B5 G5 E5 G5:2 C5:2 | D5 B4 G5 B4 D5 B4 G5 D5 | D5 D5:.5 D5:.5 D5 D5:.5 D5:.5 D5 G5 B4:2 | F5 A5 C6 A5 F5 C5 A4 C5 | E5 F5 F#5 G5 G#5 A5 A#5 B5 | B5 G5 D5 G5 B5 D6 B5 G5 | G5:4 -:4", dict(gag=["4.6:e", "8.4:m"])),
     "H": ("Em Em C C Em Em F#m Bm", "E4:3 E4 G4:2 F#4:2 | E4:6 -:2 | C5:3 C5 E5:2 D5:2 | C5:6 -:2 | E4 G4 B4 E5 D5:2 B4:2 | Bb4 B4 Bb4 A4 G4:2 E4:2 | F#4:2 A4:2 C#5:2 E5:2 | D5:2 B4:2 F#4:4", dict(up=1, riff="E2 E2 E2 E2 E2 E2 G2 Bb2 | E2 E2 E2 E2 E2 E2 D2 B1 | C2 C2 C2 C2 C2 C2 E2 G2 | C2 C2 C2 C2 C2 G1 A1 B1 | E2 E2 E2 E2 E2 E2 G2 Bb2 | E2 E2 E2 E2 E2 Bb2 A2 G2 | F#2 F#2 F#2 F#2 F#2 A2 C#3 A2 | B1 B1 B1 B1 B1 B1 C#2 D2", gag=["4.6:e"]))})

# IV. Hamam: porselen saray valsi; fazladan parmak gibi fazladan notalar.
boss(3, dict(beat=bpm(184), under=.8, steps=6, form="A B A+ B~ A~", lead=("porselen", "klavsen"), chord="klavsen", comp="..c.c.", low="tuba", bass="0.....", loud=.74, echo=.5, drunk=14, double="hayalet",
        drums=["K...........", "....s...s.../....s...s.s.", "h.h.h.h.h.h."]),
    dict(beat=bpm(208), shade=("homurtu", .4), under=0, lowgain=.9, form="R A R B~ A~", lead=("oyuncak", "porselen"), low="homurtu", bass="0.0.v.", drums=["K.....K.....", "....s...s.../....s...s.ss", "h.h.h.h.h.h."], loud=.7, up=.5),
    dict(beat=bpm(178), pad=.3, padkind="koro", shade=("bando", .4), under=0, form="H A~ H+ H~", lead=("bando", "porselen"), low="homurtu", lowgain=.95, chord="akordeon", comp="c.....", compgain=.7, drums=["B.....K.....", "....s...s.../....s...s.ss", "h.h.h.h.h.h.", "............/........V..."]),
    {"A": ("CM7 CM7 AbM7 AbM7 C Am Dm G7", "E5:2 G5:2 B5:2 | C6:3 B5 G5:2 | Eb5:2 G5:2 C6:2 | Bb5:3 G5 Eb5:2 | E5 G5 C6 G5 E5:.7 F5:.3 E5 | A5:2 E5:2 C5:2 | F5 A5 D6 A5 F5:2 | B5:2 G5:2 F5:1.6 F#5:.4", dict(gag=["4.4:b"])),
     "B": ("F Fm C A7 Dm G7 C+ C", "A5:2 F5:2 C5:2 | Ab5:2 F5:2 C5:2 | G5:2 E5:2 C5:2 | C#5 E5 G5 A5 G5:2 | F5 D5 A4 D5 F5:2 | D5 B4 G4 B4 F5:2 | C5 D5 E5 F#5 G#5 A#5 | C6:4 -:2", dict(gag=["4.4:b", "8.4:o"])),
     "R": ("Cm Bb Eb Fm Cm Ab Bb Gm", "C5 Eb5 G5 Eb5 C5 Eb5 | D5 F5 Bb5 F5 D5 Bb4 | Eb5 G5 Bb5 G5 Eb5 Bb4 | C5 F5 Ab5 F5 C5 Ab4 | C5 Eb5 G5 C6 G5 Eb5 | Ab4 C5 Eb5 Ab5 Eb5 C5 | Bb4 D5 F5 Bb5 F5 D5 | G5 F5 D5 C5 Bb4 D5", dict(gag=["4.3:b", "8.0:o"])),
     "H": ("C C Ab Ab F Fm Bb G", "C4:2 C4 E4 G4:2 | G#4:2 G4:4 | Ab4:2 Ab4 C5 Eb5:2 | D5:2 C5:4 | F4:2 A4:2 C5:2 | C5:2 G#4:2 F4:2 | Bb4:2 D5:2 F5:2 | G5:2 D5:2 B4:2", dict(riff="C2:2 C2 C2 E2:2 | C2:2 C2 B1 Bb1:2 | Ab1:2 Ab1 Ab1 C2:2 | Ab1:2 Ab1 G1 Gb1:2 | F1:2 F1 F1 A1:2 | F1:2 F1 G#1 C2:2 | Bb1:2 Bb1 Bb1 D2:2 | G1 G1 A1 Bb1 B1:2", gag=["8.4:b"]))})

# AGI: bekleme muzigi calan guler yuzlu felaket; tost makinesi her durumda "ding" der.
boss(4, dict(beat=bpm(152), lowgain=1.0, form="A B A+ B~", lead=("robot", "oyuncak"), chord="oyuncak", comp="0.2.1.2.", compgain=.9, low="homurtu", bass="0..00.0.0..0..v.", loud=.72, echo=.3, up=.5, double="oyuncak",
        drums=["K...K...K...K...", "....s.......s.../....s.......s.s.", "h.hhh.hhh.hhh.hh"]),
    dict(beat=bpm(172), shade=("homurtu", .4), lowgain=.9, form="R A R B", lead=("robot", "keygen"), chord="keygen", comp="02120212", compgain=.7, bass="0.000.000.000.v.", drums=["K.K.K.K.K.K.K.K.", "....s.......s.../....s..s....s.ss", "h.hhh.hhh.hhh.hh", "..........G....."]),
    dict(beat=bpm(148), pad=.3, padkind="koro", shade=("bando", .4), form="H A~ H+", lead=("robot", "bando"), chord="bando", comp="c.....c.", lowgain=1.0, drums=["B..K..K.B..K....", "....s.......s.../....s.......s.ss", "h.h.h.h.h.h.h.h.", "............V.../............G..."]),
    {"A": ("C Am F G C Am Dm G", "C5 - E5 - G5:2 E5:2 | A5 - G5 - E5:4 | F5 - A5 - C6:2 A5:2 | G5:2 D5:2 B4:4 | C5 E5 G5 C6 G5:2 E5:2 | A5 G5 E5 C5 A4:4 | D5 - F5 - A5 G5 F5 D5 | B4 - D5 - G5:4", dict(gag=["4.6:d"])),
     "B": ("F C G Am F C G7 C", "F5 - A5 C6 A5:2 F5:2 | E5 - G5 C6 G5:2 E5:2 | D5 - G5 B5 G5:2 D5:2 | E5:2 C5:2 A4:4 | A5 A5 A5 F5 C6:2 A5:2 | G5 G5 G5 E5 C6:2 G5:2 | F5 D5 B4 D5 G5 A5 B5 G5 | C6:2 G5:2 E5:2 C5:2", dict(gag=["4.6:e", "8.6:G*.7"])),
     "R": ("Cm F# Cm F# Ab Bb Cm Bb", "C5 Eb5 G5 C6 G5 Eb5 C5 Eb5 | C#5 F#5 A#5 F#5 C#5 A#4 C#5 F#5 | C5 Eb5 G5 C6 G5 Eb5 C5 Eb5 | A#5 A#5:.5 A#5:.5 F#5 F#5:.5 F#5:.5 C#5:2 A#4:2 | Ab5 Eb5 C5 Eb5 Ab5:2 C6:2 | Bb5 F5 D5 F5 Bb5:2 F5:2 | C6 G5 Eb5 G5 C6 Bb5 G5 Eb5 | D5 F5 Bb5 F5 D5 Bb4 D5:2", dict(gag=["4.6:d", "8.6:d"])),
     "H": ("Cm Cm Bbm Bbm Cm Cm Ab Fm", "C4:2 G4:2 F4:2 Eb4:2 | C4:6 -:2 | F4:2 Db5:2 C5:2 Bb4:2 | F4:6 -:2 | C5:2 C5:2 Eb5:2 D5:2 | C5:4 G4:4 | Ab4:2 C5:2 Eb5:2 C5:2 | C5:2 Ab4:2 F4:4", dict(up=1, riff="C2 C2 C2 C2 C2 C2 Eb2 F2 | C2 C2 C2 C2 Eb2 Eb2 C2 C2 | Bb1 Bb1 Bb1 Bb1 Bb1 Bb1 Db2 Eb2 | Bb1 Bb1 Bb1 Bb1 Db2 Db2 Bb1 Bb1 | C2 C2 C2 C2 C2 C2 Eb2 F2 | C2 C2 C2 C2 Bb1 Bb1 A1 A1 | Ab1 Ab1 Ab1 Ab1 C2 C2 D2 Eb2 | F1 F1 F1 F1 Ab1 Ab1 Bb1 B1", gag=["4.6:d"]))})


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    with Pool(8) as pool:
        for line in pool.imap(build, sys.argv[1:] or SONGS):
            print(line, flush=True)
