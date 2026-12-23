# Oyunun kendi piksel yazi tipini uretir:  python -X utf8 tools/build_font.py
# Her harf 5 piksel genislik, satir basina iki onaltilik basamak. 7 satirdan sonrasi alt uzantidir.
# Baska kaynaktan harf alinmadi, bu yuzden lisans gerekmez. build_cast.py de bu tabloyu kullanir.
import os
import struct

RAW = """
A 0E11111F111111|B 1E11111E11111E|C 0E11101010110E|D 1E11111111111E|E 1F10101E10101F|F 1F10101E101010|G 0E11101711110F
H 1111111F111111|I 0E04040404040E|J 0702020202120C|K 11121418141211|L 1010101010101F|M 111B1515111111|N 11111915131111
O 0E11111111110E|P 1E11111E101010|Q 0E11111115120D|R 1E11111E141211|S 0F10100E01011E|T 1F040404040404|U 1111111111110E
V 11111111110A04|W 1111111515150A|X 11110A040A1111|Y 11110A04040404|Z 1F01020408101F
a 00000E010F110F|b 10101E1111111E|c 00000E1010100E|d 01010F1111110F|e 00000E111F100E|f 06081C08080808|g 00000F1111110F010E
h 10101E11111111|i 04000404040404|j 0100010101010101 06|k 10101214181412|l 04040404040404|m 00001A15151515|n 00001E11111111
o 00000E1111110E|p 00001E1111111E1010|q 00000F1111110F0101|r 00001618101010|s 00000F100E011E|t 08081C08080806|u 0000111111110F
v 00001111110A04|w 0000111115150A|x 0000110A040A11|y 0000111111110F010E|z 00001F0204081F
0 0E11131519110E|1 040C040404040E|2 0E11010608101F|3 1E01010E01011E|4 02060A121F0202|5 1F101E0101110E|6 0608101E11110E
7 1F010204080808|8 0E11110E11110E|9 0E11110F01020C
! 04040404040004|" 0A0A0000000000|# 0A0A1F0A1F0A0A|$ 040F140E051E04|% 191A020408 0B13|& 0C12140815120D|' 04040000000000
( 02040808080402|) 08040202020408|* 00150E1F0E1500|+ 0004041F040400|, 0000000000000404 08|- 0000001F000000|. 00000000000004|/ 01010204081010
: 00000400000400|; 000004000004 0408|< 02040810080402|= 00001F001F0000|> 08040201020408|? 0E110102040004|@ 0E11171517100E
[ 0E08080808080E|\\ 10100804020101|] 0E02020202020E|^ 040A1100000000|_ 0000000000001F|` 08040000000000|{ 06040408040406
} 0C04040204040C|~ 0000081502 0000|\u2022 00000E0E0E0000|\u00b7 00000004000000|\u2192 0004021F020400|\u00d7 0000110A040A11
\u2013 0000000E000000|\u2014 0000001F000000|\u2018 02040000000000|\u2019 04080000000000|\u201c 050A0000000000|\u201d 0A140000000000
\u20ba 0406 0C060D110E|\u2713 0001020214 0800|\u2605 04041F0E0E1100|\u0131 00000404040404
"""
SPLIT_PIPE = "| 04040404040404"


def _rows(code):
    code = code.replace(" ", "")
    return [int(code[i:i + 2], 16) for i in range(0, len(code), 2)]


GLYPHS = {}  # harf -> {satir: 5 bitlik maske}; ust isaretler eksi satirdadir
for line in RAW.strip().splitlines():
    for part in line.split("|"):
        GLYPHS[part[0]] = dict(enumerate(_rows(part[1:])))
GLYPHS["|"] = dict(enumerate(_rows("04040404040404")))
GLYPHS[" "] = {}
GLYPHS["\u00a0"] = {}
GLYPHS["\u2026"] = {6: 0x15}


def _mark(base, extra):
    glyph = dict(GLYPHS[base])
    glyph.update(extra)
    return glyph


for a, b, up in (("\u00d6", "O", -2), ("\u00dc", "U", -2), ("\u00f6", "o", 0), ("\u00fc", "u", 0)):
    GLYPHS[a] = _mark(b, {up: 0x0A})
GLYPHS["\u0130"] = _mark("I", {-2: 0x04})
GLYPHS["\u011e"] = _mark("G", {-3: 0x11, -2: 0x0E})
GLYPHS["\u011f"] = _mark("g", {-1: 0x11, 0: 0x0E})
for a, b in (("\u015e", "S"), ("\u00c7", "C"), ("\u015f", "s"), ("\u00e7", "c")):
    GLYPHS[a] = _mark(b, {7: 0x04, 8: 0x0C})
for a, b in (("\u00c2", "A"), ("\u00ce", "I"), ("\u00db", "U")):
    GLYPHS[a] = _mark(b, {-3: 0x04, -2: 0x0A})
for a, b in (("\u00e2", "a"), ("\u00ee", "\u0131"), ("\u00fb", "u")):
    GLYPHS[a] = _mark(b, {-1: 0x04, 0: 0x0A})


def cells(ch):
    """(piksel listesi, ilerleme). Bos sutunlar kirpilir, rakamlar sabit genislikte kalir."""
    glyph = GLYPHS.get(ch, GLYPHS["?"])
    dots = [(x, y) for y, mask in glyph.items() for x in range(5) if mask & (16 >> x)]
    if not dots:
        return [], 3
    if ch.isdigit():
        return dots, 6
    left = min(x for x, _ in dots)
    return [(x - left, y) for x, y in dots], max(x for x, _ in dots) - left + 2


UNIT = 100  # bir piksel
EM = 1000


def _outline(dots, fat):
    """Yatay kosulari tek dikdortgen yapar. fat: kalin yazi icin saga tasma."""
    rects = []
    for y in sorted({y for _, y in dots}):
        xs = sorted(x for x, yy in dots if yy == y)
        start = prev = xs[0]
        for x in xs[1:] + [None]:
            if x is None or x != prev + 1:
                rects.append((start * UNIT, (6 - y) * UNIT, (prev + 1) * UNIT + fat, (7 - y) * UNIT))
                start = x
            prev = x
    return rects


def _glyf(rects):
    if not rects:
        return b"", (0, 0, 0, 0)
    pts = [p for x0, y0, x1, y1 in rects for p in ((x0, y0), (x0, y1), (x1, y1), (x1, y0))]
    box = (min(p[0] for p in pts), min(p[1] for p in pts), max(p[0] for p in pts), max(p[1] for p in pts))
    out = struct.pack(">hhhhh", len(rects), *box)
    out += b"".join(struct.pack(">H", i * 4 + 3) for i in range(len(rects))) + struct.pack(">H", 0)
    out += b"\x01" * len(pts)
    for axis in (0, 1):
        last = 0
        for p in pts:
            out += struct.pack(">h", p[axis] - last)
            last = p[axis]
    return out + b"\0" * (-len(out) % 4), box


def build(path, family, fat):
    chars = sorted(GLYPHS)
    order = [None] + chars
    glyf, loca, hmtx, boxes, most, contours = b"", [0], b"", [], 0, 0
    for ch in order:
        dots, step = cells(ch if ch else "?")
        rects = _outline(dots, fat)
        data, box = _glyf(rects)
        glyf += data
        loca.append(len(glyf))
        hmtx += struct.pack(">Hh", step * UNIT + fat, box[0])
        boxes.append(box)
        most, contours = max(most, len(rects) * 4), max(contours, len(rects))
    n = len(order)
    lo = [min(b[i] for b in boxes) for i in (0, 1)]
    hi = [max(b[i] for b in boxes) for i in (2, 3)]
    up, down = 1000, 300
    codes = [ord(c) for c in chars]
    segs = [(c, c, (i + 1 - c) & 0xFFFF) for i, c in enumerate(codes)] + [(0xFFFF, 0xFFFF, 1)]
    k = len(segs)
    power = 1
    while power * 2 <= k:
        power *= 2
    sub = struct.pack(">HHHH", k * 2, power * 2, power.bit_length() - 1, k * 2 - power * 2)
    sub += b"".join(struct.pack(">H", s[1]) for s in segs) + b"\0\0" + b"".join(struct.pack(">H", s[0]) for s in segs)
    sub += b"".join(struct.pack(">H", s[2]) for s in segs) + b"\0\0" * k
    sub = struct.pack(">HHH", 4, len(sub) + 6, 0) + sub
    names = {1: family, 2: "Regular", 3: family, 4: family, 6: family.replace(" ", "")}
    text, records = b"", b""
    for key, value in names.items():
        raw = value.encode("utf-16-be")
        records += struct.pack(">HHHHHH", 3, 1, 0x409, key, len(raw), len(text))
        text += raw
    tables = {
        b"OS/2": struct.pack(">HhHHHhhhhhhhhhhh10s4I4sHHHhhhHH2I", 4, 500, 400, 5, 0, 600, 600, 0, 100, 600, 600, 0, 400, 50, 300, 0,
                             b"\0" * 10, 0, 0, 0, 0, b"SLOP", 0x40, min(codes), max(codes), up, -down, 0, up, down, 1, 0)
        + struct.pack(">hhHHH", 500, 700, 0, 32, 1),
        b"cmap": struct.pack(">HHHHI", 0, 1, 3, 1, 12) + sub,
        b"glyf": glyf,
        b"head": struct.pack(">IIIIHHqqhhhhHHhhh", 0x10000, 0x10000, 0, 0x5F0F3CF5, 0, EM, 0, 0, *lo, *hi, 0, 8, 2, 1, 0),
        b"hhea": struct.pack(">IhhhHhhhhhhhhhhhH", 0x10000, up, -down, 0, 800, 0, 0, hi[0], 1, 0, 0, 0, 0, 0, 0, 0, n),
        b"hmtx": hmtx,
        b"loca": b"".join(struct.pack(">I", x) for x in loca),
        b"maxp": struct.pack(">IHHHHHHHHHHHHHH", 0x10000, n, most, contours, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0),
        b"name": struct.pack(">HHH", 0, len(names), 6 + 12 * len(names)) + records + text,
        b"post": struct.pack(">IIhhIIIII", 0x30000, 0, -100, 50, 0, 0, 0, 0, 0),
    }
    count = len(tables)
    out = struct.pack(">IHHHH", 0x10000, count, 128, 3, count * 16 - 128)
    offset, body = 12 + 16 * count, b""
    for tag in sorted(tables):
        data = tables[tag]
        padded = data + b"\0" * (-len(data) % 4)
        total = sum(struct.unpack(">%dI" % (len(padded) // 4), padded)) & 0xFFFFFFFF
        out += tag + struct.pack(">III", total, offset + len(body), len(data))
        body += padded
    with open(path, "wb") as f:
        f.write(out + body)


if __name__ == "__main__":
    root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "fonts")
    os.makedirs(root, exist_ok=True)
    build(os.path.join(root, "sloppy.ttf"), "Sloppy Pixel", 22)
    build(os.path.join(root, "sloppy_kalin.ttf"), "Sloppy Pixel Kalin", 60)
    print(len(GLYPHS), "harf")
