# Oyunun muziklerini uretir:  python -X utf8 tools/build_music.py [ad...]      (ffmpeg gerekir)
# Her parca SONGS'ta bir kayittir ve kusursuz doner: tasan notalar basa sarilir. Calgilar build_sfx.py'dendir.
#   beat   : bir adimin suresi (sn), steps : olcudeki adim sayisi (8 = 4/4, 9 = 9/8, 7 = 7/8, 6 = vals)
#   form   : bolum harfleri. Ekler: '~' ikinci ezgi calgisi, '-' ezgisiz, '+' ezgiyi bir de canlar ikiler
#   ezgi   : 'A4:2 C5 -:3' (nota:adim, '-' sus), olculer '|' ile ayrilir ve tam dolmalidir
#   desen  : olcuye esit yayilan harfler. comp/bass: akorun kacinci sesi, davul: vuruslar, '.' bos
import array
import os
import random
import subprocess
import sys
from functools import lru_cache
from multiprocessing import Pool

import math
from build_sfx import RATE, TAU, clink, dum, frames, jingle, kazoo, level_of, noise, note, pulse, saz, soften, tek, voice, zurna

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


PLAY = {
    "saz": lambda f, d: saz(f, max(.35, d * 1.5), .5), "tel": lambda f, d: saz(f, max(.16, d), .75),
    "can": lambda f, d: clink(f, max(.4, d * 1.8), .45), "kazoo": lambda f, d: soften(kazoo([(0, f * .97), (.03, f), (9, f)], d), .55),
    "zurna": lambda f, d: soften(zurna(f, d), .6), "bit": lambda f, d: soften(pulse(f, d, .25), .5), "ince": lambda f, d: soften(pulse(f, d, .125), .45),
    "koro": choir("a"), "ugultu": choir("u"), "low": low, "asit": lambda f, d: soften(pulse(f, d, .5), .28), "pad": pad,
}
DRUMS = {
    "K": lambda: dum(52, .26, 3.4), "D": lambda: dum(82, .2, 2.4), "T": lambda: tek(880, .07), "t": lambda: tek(1080, .045),
    "S": lambda: soften(noise(.11), .55), "h": lambda: [v * math.exp(-i / 260) for i, v in enumerate(noise(.05))], "J": lambda: jingle(.13), "B": lambda: dum(40, .6, 4),
}
LOUD = {"K": 1.0, "D": .85, "T": .5, "t": .3, "S": .5, "h": .16, "J": .3, "B": 1.25}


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

SHAPES = {"": (0, 4, 7), "m": (0, 3, 7), "7": (0, 4, 10)}


def tone(chord, index, octave):
    cut = 2 if chord[1:2] in ("#", "b") else 1
    shape = SHAPES[chord[cut:]]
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
    parts = {key: (text[0].split(), bars_of(name, text[1], steps)) for key, text in song["parts"].items()}
    for key, (chords, bars) in parts.items():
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
                yield mark, at + i * step, hold * step

    first, second = song["lead"]
    at = 0.0
    index = 0
    for piece in form:
        chords, bars = parts[piece[0]]
        for chord, bar in zip(chords, bars):
            for mark, when, hold in pattern(song["bass"], index, at):
                put(left, sound(song.get("low", "low"), tone(chord, int(mark), 2), round(hold, 4)), when, .62)
                put(right, sound(song.get("low", "low"), tone(chord, int(mark), 2), round(hold, 4)), when, .62)
            for mark, when, hold in pattern(song["comp"], index, at):
                f = tone(chord, int(mark), 4 if piece[1:] == "-" else 3)
                put(left, sound(song["chord"], f, round(hold, 4)), when, .36)
                put(right, sound(song["chord"], f, round(hold, 4)), when, .18)
            if "pad" in song:
                for k in range(3):
                    f = tone(chord, k, 3)
                    put(left, sound("pad", f, round(steps * beat + .12, 4)), at, song["pad"] * .6)
                    put(right, sound("pad", f, round(steps * beat + .12, 4)), at, song["pad"])
            for row in song["drums"]:
                for mark, when, _ in pattern(row, index, at):
                    soft = 1 if mark in "KDB" else random.uniform(.8, 1.0)
                    put(left, drum(mark), when, LOUD[mark] * soft * (.8 if mark in "hJt" else 1))
                    put(right, drum(mark), when, LOUD[mark] * soft)
            when = at
            for word in bar:
                pitch, _, length = word.partition(":")
                span = float(length or 1) * beat
                if pitch != "-" and "-" not in piece:
                    f = note(pitch) * song.get("up", 1)
                    put(lead, sound(second if "~" in piece else first, f, round(span * .95, 4)), when, song.get("loud", .75))
                    if "+" in piece:
                        put(lead, sound("can", f * 2, round(span * .95, 4)), when, .3)
                when += span
            at += steps * beat
            index += 1

    # Ezgiye iki yana dagilan yanki.
    late, later = round(beat * 3 * RATE), round(beat * 5 * RATE)
    for i in range(size):
        left[i] += lead[i] + .26 * lead[i - late]
        right[i] += lead[i] + .2 * lead[i - later]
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
    # Turlar: ucu sirayla calar.
    "run_0": dict(beat=.15, form="A A~ B~ B~ A+ B", lead=("saz", "kazoo"), chord="tel", comp="0.1.2.1.", bass="0..00.1.", loud=.62,
        drums=["D.T...T.D...T...", "..t.t.t...t.t.tt", "....J.......J..."],
        parts={"A": ("D D Cm D D Gm Eb D", "D4 D4 F#4 G4 A4:2 G4 F#4 | G4:2 F#4 Eb4 D4:4 | C4 D4 Eb4 G4 F#4:2 Eb4:2 | D4:6 -:2 | A4 A4 Bb4 C5 D5:2 C5 Bb4 | Bb4:2 A4 G4 D4:4 | G4 F#4 Eb4 F#4 G4:2 Bb4:2 | A4:2 F#4:2 D4:4"),
               "B": ("Gm Cm D D Gm F Eb D", "Bb4:3 A4 G4:2 D5:2 | C5:3 Bb4 G4:2 Eb5:2 | D5:2 C5 Bb4 A4:2 F#4:2 | A4:6 -:2 | G4 A4 Bb4 C5 D5:4 | C5 Bb4 A4 C5 F4:4 | G4 F#4 G4 Bb4 Eb5:2 D5 C5 | D5:4 A4:2 F#4:2")}),
    "run_1": dict(beat=.14, form="A A B~ A+ B~ B", lead=("bit", "saz"), chord="tel", comp=".0.2.0.1", bass="0.0..012/0..0.0.1", loud=.55,
        drums=["K.....K.K.......", "....S.......S...", "h.h.h.hhh.h.h.h."],
        parts={"A": ("Am F G Em Am F E E", "A4 - C5 A4 E5:2 D5 C5 | A4 - C5 F5 E5:2 C5:2 | D5 - B4 G4 D5:2 E5 D5 | B4:3 G4 E4:4 | A4 - C5 A4 E5:2 G5 E5 | F5:2 E5 C5 A4:4 | G#4 B4 D5 E5 D5:2 B4:2 | E5:6 -:2"),
               "B": ("Dm G C Am Dm E Am Am", "D5:2 F5 D5 A4:2 D5:2 | B4:2 D5 B4 G4:4 | E5:2 G5 E5 C5:2 E5:2 | C5:2 A4:2 E4:4 | F5 E5 D5 C5 B4 C5 D5:2 | E5:2 D5:2 B4:2 G#4:2 | A4:3 C5 E5:4 | A4:6 -:2")}),
    "run_2": dict(beat=.15, steps=7, form="A A~ B~ A A+ B", lead=("saz", "kazoo"), chord="tel", comp="0.1.2.1", bass="0.0.1.0", loud=.62,
        drums=["D...T...D.T...", "..t...t.....t.", "........J....."],
        parts={"A": ("Gm F Eb D Gm Cm D Gm", "G4:2 A4:2 Bb4:2 A4 | A4:2 C5:2 F4:3 | G4:2 Bb4:2 Eb5:2 D5 | D5:2 C5:2 A4:3 | Bb4:2 C5:2 D5:2 G5 | Eb5:2 D5:2 C5:3 | D5:2 C5:2 A4:2 F#4 | G4:4 -:3"),
               "B": ("Eb F Gm Gm Cm F D D", "G4:2 Bb4:2 Eb5:3 | F5:2 Eb5:2 C5:3 | D5:4 Bb4:3 | G4:4 D5:3 | Eb5:2 C5:2 G4:3 | A4:2 C5:2 F5:3 | F#5:2 D5:2 A4:3 | D5:4 -:3")}),
    # Boss'lar: boss_<surum>_<faz>. Faz 0 normal, 1 ofke (%50), 2 gardiyanlar (%10).
    # Rifki: apartman halayi, sirketi bozuk dugun, kapici marsi.
    "boss_0_0": dict(beat=.13, form="A A~ B B~ A+", lead=("zurna", "kazoo"), chord="tel", comp="0.2.0.2.", bass="0.0.1.0.", loud=.6,
        drums=["D...D..TD...T...", "....S.......S...", "..t...t...t.t.t."],
        parts={"A": ("Gm Gm F Gm Gm Eb D Gm", "G4 G4 Bb4 C5 D5:2 C5 Bb4 | C5 Bb4 A4 Bb4 G4:4 | F4 F4 A4 C5 F5:2 Eb5 C5 | D5:4 Bb4:2 G4:2 | D5 D5 Eb5 D5 C5:2 Bb4 C5 | Bb4 G4 Bb4 Eb5 D5:4 | C5 Bb4 A4 F#4 A4:2 C5:2 | Bb4:2 A4:2 G4:4"),
               "B": ("Cm Gm Cm D", "Eb5:2 D5 C5 G4:2 C5:2 | D5:2 C5 Bb4 G4:4 | Eb5 D5 C5 Eb5 G5:2 F5 Eb5 | D5:4 F#5:2 A5:2")}),
    "boss_0_1": dict(beat=.108, form="A A~ A- A+", lead=("kazoo", "zurna"), chord="tel", comp="02120212", bass="00100010", loud=.6,
        drums=["K.K.K.K.K.K.K.K.", "....S..S....S.SS", "T.tT.tT.T.tT.tTT"],
        parts={"A": ("Am Bb Am Bb Am Bb G Am", "A4 A4 C5 A4 Bb4 A4 G4 A4 | Bb4 Bb4 D5 Bb4 F5:2 D5:2 | A4 C5 E5 C5 D5 C5 Bb4 C5 | Bb4:2 D5:2 F5:4 | E5 E5 F5 E5 D5 C5 D5 E5 | F5:2 E5 D5 Bb4:4 | G4 Bb4 D5 F5 E5 D5 C5 Bb4 | A4:4 E5:4")}),
    "boss_0_2": dict(beat=.17, form="A A~ A- A+", lead=("zurna", "koro"), chord="tel", comp="0..00.2.", bass="0..00.1.", pad=.14, loud=.58,
        drums=["B...K...B.K.K...", "....S.S.....S.SS", "J.......J......."],
        parts={"A": ("Dm Dm C Dm Dm Bb A Dm", "D4:3 E4 F4:2 D4:2 | A4:3 G4 F4:4 | E4:3 F4 G4:2 E4:2 | F4:2 E4:2 D4:4 | D5:3 C5 A4:4 | Bb4:3 A4 F4:4 | G4:2 F4:2 E4:2 C#4:2 | D4:6 -:2")}),
    # Cevdet Bey: asansor, borsa cokusu, yonetim kurulu valsi.
    "boss_1_0": dict(beat=.15, form="A A~ A- A+", lead=("can", "bit"), chord="saz", comp=".1.2.1.2", bass="0.1.2.1.", pad=.1, loud=.6,
        drums=["K.....K.K.....K.", "....S.......S...", "h.hhh.hhh.hhh.hh"],
        parts={"A": ("Cm Fm G Cm Ab Fm G G", "G4:2 Eb5 C5 - G4 C5:2 | Ab4:2 C5 F5 - Eb5 C5:2 | B4:2 D5 G5 - F5 D5:2 | Eb5:3 D5 C5:4 | C5:2 Eb5 Ab5 - G5 Eb5:2 | F5:2 Ab5 F5 C5:4 | D5 Eb5 F5 D5 B4:2 G4:2 | G5:4 -:4")}),
    "boss_1_1": dict(beat=.115, form="A A~ A- A+", lead=("bit", "zurna"), chord="ince", low="asit", comp="0.20.20.", bass="00000000", loud=.55,
        drums=["K...K...K...K...", "....S.......S..S", "..h...h...h...h.", "T......T..T....."],
        parts={"A": ("Cm Db Cm Db Fm F# G G", "C5 G4 C5 Eb5 G5:2 Eb5:2 | Db5 Ab4 Db5 F5 Ab5:4 | G5 F5 Eb5 D5 C5 D5 Eb5 C5 | Db5:2 F5:2 Ab5:2 F5:2 | C5 F5 Ab5 F5 C5 F5 Ab5:2 | Bb4 Db5 Gb5 Db5 Bb4:4 | B4 D5 G5 F5 Eb5 D5 B4 D5 | G5:2 F5:2 D5:2 B4:2")}),
    "boss_1_2": dict(beat=.17, steps=6, form="A A~ A- A+ A", lead=("koro", "can"), chord="saz", comp="..1.2.", bass="0.....", pad=.18, loud=.6,
        drums=["B.....", "..S.S.", "....t."],
        parts={"A": ("Cm Cm Fm G Ab Fm G Cm", "C5:2 Eb5:2 G5:2 | F#5:3 G5:3 | Ab5:2 F5:2 C5:2 | D5:3 B4:3 | C5:2 Eb5:2 Ab5:2 | Ab5:2 G5:2 F5:2 | D5 Eb5 D5 B4 G4:2 | C5:6")}),
    # Setup Hasan: keygen, fidye asidi, silinen dosyalara agit.
    "boss_2_0": dict(beat=.12, form="A A~ A- A+", lead=("bit", "ince"), chord="ince", low="asit", comp="01240124", bass="0.0.2.0.", loud=.55,
        drums=["K...K...K...K...", "....S.......S...", "..h...h...h...hh"],
        parts={"A": ("Am F G E Am F G E", "A4:2 E5 D5 C5 B4 C5:2 | F4:2 C5 B4 A4:2 C5:2 | G4 B4 D5 G5 F5 E5 D5:2 | E5:2 G#4:2 B4:4 | A5:2 G5 E5 C5:2 E5:2 | F5:2 E5 C5 A4:4 | B4 C5 D5 E5 G5:2 F5 D5 | E5:4 G#5:4")}),
    "boss_2_1": dict(beat=.104, form="A A~ A- A+", lead=("ince", "kazoo"), chord="ince", low="asit", comp="0.24.24.", bass="0020002000200120", loud=.55,
        drums=["K..KK...K..KK.K.", "....S.......S.S.", "hhhhhhhhhhhhhhhh"],
        parts={"A": ("Em F Em F G F Em Em", "E5 E4 E5 F5 E5 D5 B4 D5 | F5 F4 F5 A5 F5 C5 A4 C5 | E5 G5 B5 G5 E5 D5 B4 G4 | A4 C5 F5 C5 A5:4 | G5 D5 B4 D5 G5 A5 B5:2 | A5 F5 C5 F5 A5 G5 F5:2 | E5 F5 E5 D5 B4 D5 E5 F5 | E5:4 B4:4")}),
    "boss_2_2": dict(beat=.16, form="A A~ A- A+", lead=("bit", "koro"), chord="ince", low="asit", comp="02420242", bass="0..0..0.", pad=.16, loud=.55,
        drums=["B.....K.B...K...", "........S.....S.", "h...h...h...h.h."],
        parts={"A": ("Em C Am B Em C Am B", "E4:3 G4 B4:4 | C5:3 B4 G4:4 | A4:2 C5:2 E5:2 D5 C5 | B4:4 D#5:4 | E5:3 F#5 G5:4 | E5:3 D5 C5:4 | A4:2 B4:2 C5:2 A4:2 | B4:2 D#5:2 F#5:4")}),
    # IV. Hamam: 9/8 oyun havasi, hizlisi, sonra bos hamamda yanki.
    "boss_3_0": dict(beat=.12, steps=9, form="A A~ A- A+", lead=("zurna", "saz"), chord="tel", comp="0.2.1.2.1", bass="0.0.1.0.1", loud=.6,
        drums=["D.T.D.TT.", "..t...t.t", "J.....J.."],
        parts={"A": ("A Bb A Gm Dm A Bb A", "A4 C#5 D5 E5 D5 C#5 Bb4 C#5 A4 | Bb4 D5 F5:2 E5 D5 Bb4:3 | E5 E5 F5 E5 D5 C#5 D5 E5 C#5 | D5 C5 Bb4 D5 G4:2 Bb4:3 | F5:2 E5 D5 F5:2 D5:3 | E5 D5 C#5 E5 A4:2 C#5:3 | F5 E5 D5 C#5 Bb4:2 D5 C#5 Bb4 | A4:6 -:3")}),
    "boss_3_1": dict(beat=.095, steps=9, form="A A~ A- A+ A", lead=("kazoo", "zurna"), chord="tel", comp="021202102", bass="0.0.0.001", loud=.6,
        drums=["K.K.K.K.K", "..S...S.S", "T.t.T.TtT.t.T.TtTt"],
        parts={"A": ("D Eb D Cm Gm D Eb D", "D5 D5 Eb5 D5 C5 D5 Eb5 F#5 D5 | Eb5 G5 Eb5 C5 Bb4 C5 Eb5:3 | F#5 G5 A5 G5 F#5 Eb5 F#5 Eb5 D5 | C5 Eb5 G5 Eb5 C5:2 G4:3 | Bb4 D5 G5:2 F5 D5 Bb4:3 | A5 G5 F#5 Eb5 D5 Eb5 F#5:3 | G5 F#5 Eb5 D5 Eb5 C5 Bb4 C5 Eb5 | D5:6 A4:3")}),
    "boss_3_2": dict(beat=.17, form="A A~ A- A+", lead=("ugultu", "zurna"), chord="saz", comp="0...2.1.", bass="0..0....", pad=.2, loud=.6,
        drums=["B...D...B.D.D...", "......T.......TT", "J...J...J...J..."],
        parts={"A": ("E E F E Am Dm F E", "E4:4 F4:2 G#4:2 | A4:3 G#4 F4:2 E4:2 | A4:4 C5:4 | B4:2 G#4:2 E4:4 | C5:3 B4 A4:4 | D5:3 C5 A4:4 | C5:2 A4:2 F4:2 A4:2 | G#4:2 F4:2 E4:4")}),
    # AGI: makine korosu, tekillik, son mars.
    "boss_4_0": dict(beat=.14, form="A A~ A- A+", lead=("koro", "bit"), chord="ince", low="asit", comp="01242101", bass="0.00.00.", pad=.12, loud=.6,
        drums=["K.....K.K.K.....", "....S.......S...", "h.h.h.h.h.h.h.h."],
        parts={"A": ("Am F C G Am F Dm E", "A4:4 C5:2 E5:2 | F5:4 C5:4 | E5:3 D5 C5:2 G4:2 | D5:6 B4:2 | A4:2 C5:2 E5:2 A5:2 | G5:2 F5:2 C5:4 | D5:2 F5:2 A5:2 F5:2 | E5:4 G#5:4")}),
    "boss_4_1": dict(beat=.105, form="A A~ A- A+", lead=("bit", "koro"), chord="ince", low="asit", comp="02420242", bass="00000000", pad=.08, loud=.55,
        drums=["K.K.K.K.K.K.K.K.", "....S.......S..S", "hhhhhhhhhhhhhhhh", "..........T..T.."],
        parts={"A": ("Bm G A F# Bm C F# F#", "B4 D5 F#5 B5 A5 F#5 D5 F#5 | G5:2 F#5 D5 B4:4 | A4 C#5 E5 A5 G5 E5 C#5 E5 | F#5:2 E5 C#5 A#4:4 | B5 A5 F#5 D5 B4 D5 F#5 B5 | C5 E5 G5 C6 G5:4 | F#5 G5 F#5 E5 C#5 E5 F#5 A#5 | F#5:4 C#5:4")}),
    "boss_4_2": dict(beat=.155, form="A A~ A- A+", lead=("koro", "zurna"), chord="tel", low="asit", comp="0.000.20", bass="0.000.10", pad=.2, loud=.6,
        drums=["B..K..K.B..K..K.", "....S.......S.SS", "J...h...J...h..."],
        parts={"A": ("Cm Ab Fm G Cm Db G Cm", "C4:3 D4 Eb4:2 G4:2 | Ab4:4 Eb4:4 | F4:3 G4 Ab4:2 C5:2 | B4:4 G4:4 | C5:3 D5 Eb5:4 | F5:3 Eb5 Db5:4 | D5:2 B4:2 G4:2 B4:2 | C5:6 -:2")}),
    # World 2 turlari: tamirhane tavlasi, dugun salonu 9/8'i, gece vardiyasi.
    "run_3": dict(beat=.16, form="A A~ B~ A+ B", lead=("saz", "bit"), chord="tel", comp="0.2.1.2.", bass="0..0.1../0..0.01.", loud=.58,
        drums=["D..T..D.D..T....", "..t.t.t...t.t.t.", "......J.......J."],
        parts={"A": ("Am Am Dm E Am F E Am", "A4:2 C5 B4 A4:2 E4:2 | A4 B4 C5 D5 E5:4 | F5:2 E5 D5 F5:2 D5:2 | E5:2 D5 B4 G#4:4 | C5:2 B4 A4 E5:2 C5:2 | A4 C5 F5:2 E5:2 C5:2 | B4:2 G#4 B4 D5:2 B4:2 | A4:6 -:2"),
               "B": ("F C Dm Am F G E E", "A4:2 C5:2 F5:4 | E5:2 G5:2 E5:4 | F5 E5 D5 E5 F5:2 A5:2 | E5:3 D5 C5:4 | F5:2 E5 C5 A4:4 | G5:2 F5 D5 B4:4 | E5 D5 B4 G#4 B4:2 D5:2 | E5:6 -:2")}),
    "run_4": dict(beat=.145, steps=9, form="A A~ A+ A~", lead=("kazoo", "saz"), chord="tel", comp="0.2.1.2.1", bass="0...1.0..", loud=.58,
        drums=["D.T.T.D.T", "..t...t.t", "....J...."],
        parts={"A": ("Dm Gm A Dm Bb C A Dm", "D5:2 C5 Bb4 A4:2 F4:3 | G4:2 A4 Bb4 D5:2 Bb4:3 | C#5:2 D5 E5 C#5:2 A4:3 | D5:4 A4:2 F4:3 | F5:2 E5 D5 Bb4:2 D5:3 | E5:2 D5 C5 G4:2 C5:3 | C#5 E5 G5 E5 C#5:2 A4:3 | D5:6 -:3")}),
    "run_5": dict(beat=.135, form="A A~ A- A+", lead=("bit", "can"), chord="ince", low="asit", comp="01240124", bass="0.0.0.1.", pad=.08, loud=.52,
        drums=["K...K...K...K...", "....S.......S...", "..h...h...h...hh"],
        parts={"A": ("Em C D B Em G C B", "E5:2 B4 E5 G5:2 F#5 E5 | E5:2 C5 E5 G5:4 | F#5:2 D5 F#5 A5:2 G5 F#5 | D#5:4 B4:4 | B5:2 A5 G5 E5:2 G5:2 | D5:2 G5 B5 A5:2 G5:2 | C5 E5 G5 E5 C5:2 E5:2 | D#5:2 F#5:2 B5:4")}),
    # Akrabalar: dugun halayi ve kavgaya donen hali. Babaanne: mehter, sonra terlik.
    "boss_5_0": dict(beat=.125, form="A A~ A- A+", lead=("zurna", "kazoo"), chord="tel", comp="0.2.0.2.", bass="0.0.1.0.", loud=.6,
        drums=["D..DT...D..DT...", "....S.......S...", "..t...t...t.t.t."],
        parts={"A": ("Gm Gm Cm D Gm F Eb D", "G5 G5 F5 D5 Eb5:2 D5:2 | Bb4 C5 D5 Eb5 D5:4 | C5 C5 Eb5 G5 F5:2 Eb5:2 | D5:2 C5 A4 F#4:4 | G4 Bb4 D5 G5 G5:2 F5:2 | A5:2 G5 F5 C5:4 | G5 F5 Eb5 D5 Eb5:2 G5:2 | F#5:4 D5:4")}),
    "boss_5_1": dict(beat=.105, form="A A~ A- A+", lead=("zurna", "bit"), chord="ince", low="asit", comp="0.20.20.", bass="00.000.0", loud=.56,
        drums=["K.K.K.K.K.K.K.K.", "....S.......S.SS", "T.t.T.t.T.t.TtTt"],
        parts={"A": ("Gm Ab Gm D Gm Cm D D", "G5 D5 G5 Bb5 A5 G5 F5 D5 | Ab5 Eb5 Ab5 C6 Bb5:2 Ab5:2 | G5 F5 Eb5 D5 C5 D5 Eb5 G5 | F#5 A5 D5 F#5 A5:4 | D5 G5 Bb5 G5 D5 G5 Bb5:2 | C5 Eb5 G5 C6 Bb5 G5 Eb5:2 | F#5 G5 F#5 D5 C5 D5 F#5 A5 | D5:4 F#5:4")}),
    "boss_6_0": dict(beat=.15, form="A A~ A- A+", lead=("koro", "zurna"), chord="saz", comp="0...2.1.", bass="0..00...", pad=.16, loud=.6,
        drums=["B...D.D.B...D...", "......T.......TT", "J...J...J...J..."],
        parts={"A": ("Dm Gm A Dm Bb Gm A Dm", "D5:3 E5 F5:2 D5:2 | G5:3 F5 D5:4 | E5:2 C#5:2 A4:4 | D5:6 -:2 | F5:3 G5 Bb5:4 | A5:2 G5:2 D5:4 | C#5 D5 E5 G5 F5:2 E5:2 | D5:4 A4:4")}),
    "boss_6_1": dict(beat=.108, form="A A~ A- A+", lead=("zurna", "koro"), chord="tel", low="asit", comp="02420242", bass="00000000", pad=.08, loud=.58,
        drums=["K..KK...K..KK.K.", "....S.......S..S", "J.h.J.h.J.h.J.hh"],
        parts={"A": ("Dm Eb Dm A Dm Gm A A", "D5 A4 D5 F5 E5 D5 C#5 A4 | Eb5 Bb4 Eb5 G5 F5:2 Eb5:2 | D5 F5 A5 F5 D5 F5 A5:2 | C#5 E5 A5 G5 E5:4 | F5 E5 D5 F5 A5 G5 F5 D5 | G5 F5 D5 Bb4 G4:4 | A4 C#5 E5 G5 F5 E5 C#5 E5 | A5:4 C#5:4")}),
}


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    with Pool() as pool:
        for line in pool.imap(build, sys.argv[1:] or SONGS):
            print(line, flush=True)
