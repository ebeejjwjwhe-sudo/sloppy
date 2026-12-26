"""World 3'ün ilk Boss'unun resimleri: kesilebilen kurulum penceresi (3 sayfa), yamalar, ileri düğmesi, çerez, makas, robot soruları, uçan laflar, donmuş kopya ve son formun çıplak ekran kafası.
python -X utf8 tools/build_boss3.py [önizleme dosyası]
Ölçüler W3BossGovde ile aynıdır: 1 mantık pikseli = 1.5 resim pikseli. Düğmelerin yeri değişirse W3BossGovde.PAGES / PATCHES de değişir.
"""
import sys
from pathlib import Path
from random import Random
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets/sprites/w3"
INK, FACE, LIGHT, DARK, DEEP = "#171329", "#c3bddb", "#f3efff", "#7f78a3", "#3a3358"
GREEN, AMBER, RED, BLUE, BROWN, CREAM = "#6fcf4a", "#f7b731", "#e5484d", "#4a7be0", "#a8683a", "#fbf3df"
THIN = ImageFont.truetype(str(ROOT / "assets/fonts/sloppy.ttf"), 10)
BOLD = ImageFont.truetype(str(ROOT / "assets/fonts/sloppy_kalin.ttf"), 10)
HUGE = ImageFont.truetype(str(ROOT / "assets/fonts/sloppy_kalin.ttf"), 20)


class Page:
    def __init__(self, w, h, fill=None):
        self.im = Image.new("RGBA", (w, h), fill or (0, 0, 0, 0))
        self.pen = ImageDraw.Draw(self.im)
        self.pen.fontmode = "1"

    def box(self, x, y, w, h, c):
        self.pen.rectangle((x, y, x + w - 1, y + h - 1), fill=c)

    def raised(self, x, y, w, h, c=FACE, up=True):
        """Kabartma levha: üst sol ışık, alt sağ gölge."""
        self.box(x, y, w, h, INK)
        self.box(x + 1, y + 1, w - 2, h - 2, LIGHT if up else DARK)
        self.box(x + 3, y + 3, w - 4, h - 4, DARK if up else LIGHT)
        self.box(x + 3, y + 3, w - 6, h - 6, c)

    def text(self, x, y, words, c=INK, font=THIN, center=False):
        if center:
            x -= self.pen.textlength(words, font=font) // 2
        self.pen.text((x, y), words, font=font, fill=c)

    def shade(self, x, y, w, h, a, b):
        """Dikey renk geçişi, iki piksellik basamaklarla."""
        lo, hi = [tuple(int(c[i:i + 2], 16) for i in (1, 3, 5)) for c in (a, b)]
        for i in range(0, h, 2):
            t = i / max(1, h - 1)
            self.box(x, y + i, w, min(2, h - i), tuple(round(p + (q - p) * t) for p, q in zip(lo, hi)))

    def dots(self, x, y, w, h, c, step=4):
        for j in range(y, y + h, step):
            for i in range(x + (j // step % 2) * step // 2, x + w, step):
                self.im.putpixel((i, j), tuple(int(c[k:k + 2], 16) for k in (1, 3, 5)) + (255,))


def eyes(p, x, y, r=5, gap=13, look=1):
    for i in (0, 1):
        cx = x + i * gap
        p.pen.ellipse((cx - r, y - r, cx + r, y + r), fill="white", outline=INK)
        p.pen.ellipse((cx - 1 + look, y - 1, cx + 2 + look, y + 2), fill=INK)


def hand(p, x, y):
    """Küçük işaret eden el."""
    glove = Image.open(OUT / "sihirbaz_el.png").convert("RGBA").crop((0, 0, 56, 42))
    p.im.paste(glove, (x, y), glove)


def frame(title, bar, face, foot):
    p = Page(348, 198)
    p.raised(0, 0, 348, 198, face)
    p.shade(4, 4, 340, 20, *bar)
    p.box(4, 24, 340, 2, INK)
    p.box(8, 8, 12, 12, AMBER)
    p.box(10, 10, 8, 8, DEEP)
    p.text(25, 8, title, "white", BOLD)
    for i, sign in enumerate("-□x"):
        x = 292 + i * 17
        p.raised(x, 6, 15, 15, FACE if sign != "x" else RED)
        if sign == "-":
            p.box(x + 4, 15, 7, 2, INK)
        elif sign == "□":
            p.pen.rectangle((x + 4, 10, x + 10, 16), outline=INK)
        else:
            p.pen.line((x + 4, 10, x + 10, 16), fill="white", width=2)
            p.pen.line((x + 10, 10, x + 4, 16), fill="white", width=2)
    # Sihirbazın sahnesi
    p.raised(112, 34, 124, 122, INK, False)
    p.shade(115, 37, 118, 116, "#2a2350", "#6a53b8")
    p.dots(115, 37, 118, 116, "#8a76d8", 8)
    if foot:
        p.box(8, 162, 332, 1, DARK)
        p.box(8, 163, 332, 1, LIGHT)
        p.text(14, 172, foot, DEEP)
    return p


def next_button(p, x, y):
    p.box(x - 3, y - 3, 102, 40, GREEN)
    p.raised(x, y, 96, 34, "#d6f5c4")
    p.text(x + 48, y + 6, "İLERİ >", INK, HUGE, True)


def toolbar(p, x, y):
    p.box(x - 3, y - 3, 102, 62, AMBER)
    p.raised(x, y, 96, 56, CREAM)
    p.raised(x + 6, y + 6, 14, 14, "white", False)
    p.pen.line((x + 9, y + 12, x + 12, y + 16, x + 18, y + 7), fill=RED, width=2)
    p.text(x + 25, y + 7, "ARAÇ", INK, BOLD)
    p.text(x + 25, y + 18, "ÇUBUĞU", INK, BOLD)
    p.raised(x + 5, y + 33, 86, 17, FACE)
    eyes(p, x + 16, y + 41, 4, 11)
    p.box(x + 36, y + 38, 34, 7, "white")
    for i, c in enumerate((RED, GREEN, BLUE)):
        p.box(x + 73 + i * 5, y + 39, 4, 5, c)


def helper(p, x, y):
    p.box(x - 3, y - 3, 102, 56, BLUE)
    p.raised(x, y, 96, 50, "#cfe0ff")
    p.text(x + 48, y + 4, "EL DESTEĞİ", INK, BOLD, True)
    p.im.paste(BLUE, (x + 8, y + 24, x + 22, y + 40))
    hand(p, x + 22, y + 12)


def contract(p, x, y, h):
    p.box(x - 3, y - 3, 102, h + 6, RED)
    p.raised(x, y, 96, h, CREAM, False)
    p.text(x + 7, y + 5, "SÖZLEŞME", RED, BOLD)
    r = Random(4)
    for j in range(y + 19, y + h - 7, 5):
        i = x + 7
        while i < x + 78:
            w = r.randint(4, 15)
            p.box(i, j, min(w, x + 82 - i), 2, "#8a7b8e")
            i += w + 3
    p.box(x + 86, y + 3, 7, h - 6, FACE)
    p.raised(x + 86, y + 5, 7, 14)


def cookie(p, x, y, back, r=17):
    p.pen.ellipse((x - r, y - r, x + r, y + r), fill="#d99a55", outline=INK)
    p.pen.ellipse((x - r + 3, y - r + 2, x + r - 6, y + r - 7), fill="#eebb77")
    for a, b in ((-8, -7), (5, -9), (8, 4), (-3, 8), (-10, 3)):
        p.box(x + a, y + b, 4, 4, "#6b3a22")
    p.pen.ellipse((x + r - 7, y - r - 3, x + r + 5, y - r + 9), fill=back)
    eyes(p, x - 4, y - 1, 4, 9)


def cookies(p, x, y):
    p.box(x - 3, y - 3, 102, 56, BROWN)
    p.raised(x, y, 96, 50, "#f6dcb8")
    cookie(p, x + 21, y + 25, "#f6dcb8")
    p.text(x + 43, y + 8, "ÇEREZ?", INK, BOLD)
    p.raised(x + 42, y + 24, 48, 18, "#d6f5c4")
    p.text(x + 66, y + 28, "KABUL", INK, THIN, True)


def pages():
    first = frame("1/3  HOŞ GELDİNİZ", ("#7467ec", "#3f35b8"), FACE, "Kurulum sizi bilgisayarınıza kuracak.")
    helper(first, 10, 36)
    toolbar(first, 10, 97)
    first.text(294, 40, "BEDAVA!", RED, HUGE, True)
    first.text(294, 63, "Yalnız ruhunuz", DEEP, THIN, True)
    first.text(294, 75, "yeterlidir.", DEEP, THIN, True)
    first.box(250, 92, 88, 1, DARK)
    first.text(294, 98, "(okumayınız)", DARK, THIN, True)
    next_button(first, 246, 117)

    second = frame("2/3  SÖZLEŞME", ("#e0665a", "#8f2b4b"), "#d8c9c6", "Okudum, anladım, ağladım, kabul ettim.")
    contract(second, 10, 36, 62)
    helper(second, 10, 107)
    cookies(second, 246, 36)
    second.text(294, 96, "18 yaşındayım", DEEP, THIN, True)
    second.text(294, 106, "(kurulum öyle)", DARK, THIN, True)
    next_button(second, 246, 122)

    third = frame("3/3  KURULUYOR", ("#3fae5a", "#14524a"), "#8f88b4", "")
    toolbar(third, 10, 34)
    contract(third, 10, 99, 54)
    helper(third, 246, 34)
    next_button(third, 246, 104)
    third.box(6, 160, 336, 32, GREEN)
    third.raised(8, 162, 332, 28, "#241d3a", False)
    page = Image.new("RGBA", (348 * 3, 198))
    for i, p in enumerate((first, second, third)):
        page.paste(p.im, (i * 348, 0))
    page.save(OUT / "boss_pencere.png")
    return page


def patches():
    """Yama: Boss'un kendine yapıştırdığı hurda pencereler (108x75). Sıra W3BossGovde.PATCHES ile aynı."""
    def base(title, bar, face=FACE):
        p = Page(108, 75)
        p.raised(0, 0, 108, 75, face)
        p.box(3, 3, 102, 14, bar)
        p.text(7, 5, title, "white", BOLD)
        p.raised(91, 4, 12, 12, RED)
        return p
    a = base("HATA", RED)
    a.pen.ellipse((10, 26, 38, 54), fill=RED, outline=INK)
    a.pen.line((18, 34, 30, 46), fill="white", width=4)
    a.pen.line((30, 34, 18, 46), fill="white", width=4)
    a.text(46, 26, "Hata yok.", INK)
    a.text(46, 38, "Hata bu.", INK)
    a.raised(46, 52, 50, 16)
    a.text(71, 55, "TAMAM", INK, THIN, True)
    b = base("ÇEREZ", BROWN, "#f6dcb8")
    cookie(b, 24, 46, "#f6dcb8", 15)
    b.text(48, 26, "Bir tane", INK)
    b.text(48, 36, "daha?", INK)
    b.raised(46, 52, 54, 16, "#d6f5c4")
    b.text(73, 55, "KABUL", INK, THIN, True)
    c = base("REKLAM", "#c2459b", "#ffe36e")
    c.text(54, 17, "%100", RED, HUGE, True)
    c.text(54, 37, "BEDAVA", INK, HUGE, True)
    c.text(54, 61, "(aylık 900)", DEEP, THIN, True)
    d = base("ARAÇ ÇUBUĞU", AMBER, CREAM)
    d.raised(6, 26, 96, 20, FACE)
    eyes(d, 18, 35, 5, 13)
    d.box(42, 32, 40, 8, "white")
    for i, k in enumerate((RED, GREEN, BLUE)):
        d.box(84 + i * 6, 33, 5, 6, k)
    d.text(54, 54, "(17 tane daha)", DEEP, THIN, True)
    e = base("GÜNCELLEME", BLUE, "#dfe9ff")
    e.text(54, 22, "Yeni sürüm!", INK, THIN, True)
    e.text(54, 33, "Eskisi daha iyiydi.", DEEP, THIN, True)
    e.raised(8, 50, 92, 17, "#d6f5c4")
    e.text(54, 53, "İLERİ >", INK, BOLD, True)
    f = base("YARDIM", "#5a4bd0", "#cfe0ff")
    f.box(14, 30, 14, 16, BLUE)
    hand(f, 28, 19)
    f.text(54, 58, "Yardım edemem.", INK, THIN, True)
    page = Image.new("RGBA", (108 * 6, 75))
    for i, p in enumerate((a, b, c, d, e, f)):
        page.paste(p.im, (i * 108, 0))
    page.save(OUT / "boss_yama.png")
    return page


def bits():
    arrow = Page(192, 36)
    for i, (words, c) in enumerate((("İLERİ >", GREEN), ("< GERİ", RED))):
        arrow.raised(i * 96, 0, 96, 36, c)
        arrow.text(i * 96 + 49, 9, words, INK, HUGE, True)
        arrow.text(i * 96 + 48, 7, words, "white", HUGE, True)
    arrow.im.save(OUT / "boss_ok.png")

    snack = Page(156, 60)
    for i in (0, 1):
        x = i * 78
        snack.raised(x, 0, 78, 60, "#f6dcb8" if i == 0 else "#ff9f86")
        snack.box(x + 3, 3, 72, 13, BROWN if i == 0 else RED)
        snack.text(x + 7, 4, "ÇEREZ" if i == 0 else "KABUL!", "white", BOLD)
        cookie(snack, x + 38, 38, "#f6dcb8" if i == 0 else "#ff9f86", 16)
    snack.im.save(OUT / "boss_cerez.png")

    tool = Page(54, 27)
    for i in (0, 1):
        x, steel, grip = i * 27, ("#4b4568", "#eef2ff")[i], ("#3a3358", RED)[i]
        for way in (1, -1):
            a = (x + 13 - 7 * way, 2, x + 13 + 3 * way, 16)
            tool.pen.line(a, fill=INK, width=6)
            tool.pen.line(a, fill=steel, width=3)
        for way in (1, -1):
            cx = x + 13 + 6 * way
            tool.pen.ellipse((cx - 5, 15, cx + 5, 25), fill=INK)
            tool.pen.ellipse((cx - 4, 16, cx + 4, 24), fill=grip)
            tool.pen.ellipse((cx - 2, 18, cx + 2, 22), fill=(0, 0, 0, 0))
        tool.box(x + 12, 12, 3, 3, INK)
    tool.im.save(OUT / "boss_makas.png")

    # Robot sorusunun resimleri: oyunun kendi yaratıkları.
    quiz = Page(78 * 4, 78)
    for i, (name, count) in enumerate((("koyun", 7), ("mp3", 7), ("yavru", 9), ("mike", 0))):
        x = i * 78
        quiz.raised(x, 0, 78, 78, "#cfe0ff")
        if count:
            art = Image.open(OUT / (name + ".png")).convert("RGBA")
            art = art.crop((0, 0, art.width // count, art.height))
            art = art.crop(art.getbbox())
            k = min(64 / art.width, 64 / art.height, 1.0)
            art = art.resize((round(art.width * k), round(art.height * k)), Image.NEAREST)
            quiz.im.paste(art, (x + 39 - art.width // 2, 39 - art.height // 2), art)
        else:
            quiz.raised(x + 17, 22, 44, 36, DARK)
            eyes(quiz, x + 31, 36, 6, 16, 0)
            quiz.box(x + 28, 48, 22, 4, INK)
            quiz.box(x + 38, 12, 3, 10, INK)
            quiz.pen.ellipse((x + 35, 7, x + 43, 15), fill=RED, outline=INK)
    quiz.im.save(OUT / "boss_robot.png")
    return arrow.im, snack.im, tool.im, quiz.im


SCREAMS = ["YENEMZ", "YENEMEZ!", "OLAMAZ", "OLZAMO", "İZİN YOK", "VERMİYORUM", "ÇÖP", "SİL SİL", "KAPATMA", "HAYIR", "KESME", "ÇÖP ÇÖP"]
CLAUSES = ["MADDE 1: RUHUN BİZİMDİR.", "MADDE 14: BÖBREK OPSİYONEL.", "MADDE 88: KESMEK YASAKTIR.", "MADDE 404: BULUNAMADI.", "MADDE 7: ÇÖP İTİRAZ EDEMEZ.", "MADDE 9: YENEMEZ. YENEMEZ."]


def words():
    """Boss'un ağzından çıkıp uçan şeyler: son formun çığlıkları (174x33) ve sözleşme maddeleri (246x24)."""
    big = ImageFont.truetype(str(ROOT / "assets/fonts/sloppy_kalin.ttf"), 20)
    r = Random(9)
    loud = Page(174 * len(SCREAMS), 33)
    for i, line in enumerate(SCREAMS):
        wide = sum(loud.pen.textlength(c, font=big) for c in line) + len(line)
        x = i * 174 + (174 - wide) / 2
        for c in line:
            y = 4 + r.randint(-3, 3)
            for dx, dy, tint in ((-3, 1, "#35e0e8"), (3, -1, "#7a1030")):
                loud.pen.text((x + dx, y + dy), c, font=big, fill=tint)
            for dx, dy in ((-2, 0), (2, 0), (0, -2), (0, 2), (-1, -1), (1, 1), (1, -1), (-1, 1)):
                loud.pen.text((x + dx, y + dy), c, font=big, fill=INK)
            loud.pen.text((x, y), c, font=big, fill="#ff5a5a" if r.random() < .7 else "white")
            x += loud.pen.textlength(c, font=big) + 1
    loud.im.save(OUT / "boss_laf.png")
    law = Page(246 * len(CLAUSES), 24)
    for i, line in enumerate(CLAUSES):
        x = i * 246
        law.raised(x, 0, 246, 24, CREAM)
        law.box(x + 4, 4, 5, 16, RED)
        law.box(x + 237, 4, 5, 16, RED)
        law.text(x + 123, 7, line, INK, BOLD, True)
    law.im.save(OUT / "boss_madde.png")
    return loud.im, law.im


def copy_window():
    """Donan pencerenin arkasında bıraktığı kopya (117x69): soluk, "yanıt vermiyor"."""
    p = Page(117, 69)
    p.raised(0, 0, 117, 69, "#dcd8ea")
    p.box(3, 3, 111, 13, "#a9a3d6")
    p.text(6, 4, "(yanıt vermiyor)", "white", THIN)
    p.raised(38, 20, 42, 42, "#8f88b4", False)
    face = Image.open(OUT / "sihirbaz.png").convert("RGBA").crop((38, 8, 128, 92))
    face = face.resize((37, 35), Image.NEAREST)
    p.im.paste(face, (41, 24), face)
    p.raised(6, 26, 27, 12, "#cfe0ff")
    p.raised(6, 44, 27, 12, CREAM)
    p.raised(85, 44, 27, 14, "#d6f5c4")
    veil = Image.new("RGBA", p.im.size, (255, 255, 255, 70))
    p.im.alpha_composite(veil)
    p.im.save(OUT / "boss_kopya.png")
    return p.im


def head():
    """Son form: pencere bitince kalan kare. Çatlak ekran kafa, 8 kare, her biri 102x90. Yüz ışıyan kırmızı çizgidir."""
    names = ["sakin", "kiz", "ciglik", "ciglik2", "kahkaha", "mavi", "sersem", "bozuk"]
    W, H = 102, 90
    page = Page(W * len(names), H)
    red, hot, dim = "#ff3b4a", "#ffd0c8", "#5a0f22"
    for i, name in enumerate(names):
        p = Page(W, H)
        r = Random(20 + i)
        # Kasa: köşeleri kırık bej plastik, yanı gölgeli.
        shell = [(8, 14), (20, 6), (84, 4), (96, 12), (97, 70), (90, 82), (70, 80), (62, 86), (18, 85), (6, 74)]
        p.pen.polygon(shell, fill=INK)
        body = [(10, 16), (21, 8), (83, 6), (94, 13), (95, 69), (89, 80), (70, 78), (61, 84), (19, 83), (8, 73)]
        p.pen.polygon(body, fill="#cbb89a")
        p.pen.polygon([(10, 16), (21, 8), (83, 6), (94, 13), (88, 15), (22, 15), (14, 20)], fill="#f0e3c8")
        p.pen.polygon([(95, 69), (89, 80), (70, 78), (61, 84), (19, 83), (8, 73), (14, 70), (22, 76), (60, 76), (72, 71), (86, 72), (89, 60)], fill="#8d7a68")
        p.dots(12, 72, 76, 8, "#6f5f55", 4)
        # Kırıklar ve sökük köşe: içinden devre görünür.
        p.pen.polygon([(80, 5), (97, 11), (96, 27), (88, 22), (86, 13)], fill=INK)
        p.pen.polygon([(84, 9), (94, 13), (94, 22), (89, 19)], fill="#1f6a4a")
        p.box(88, 14, 3, 3, AMBER)
        p.pen.line([(8, 40), (15, 44), (11, 52), (17, 58)], fill=INK, width=2)
        p.pen.line([(40, 84), (43, 78), (38, 74)], fill=INK, width=2)
        # Ekran
        glass = {"mavi": "#1c3fd0", "sersem": "#141021", "bozuk": "#20202c"}.get(name, "#23060f")
        p.box(16, 17, 70, 55, INK)
        p.box(18, 19, 66, 51, glass)
        if name not in ("mavi", "bozuk"):
            p.shade(18, 19, 66, 51, "#3a0a18" if name != "sersem" else "#1c1730", glass)
        if name == "bozuk":
            for y in range(19, 70, 2):
                for x in range(18, 84, 2):
                    p.box(x, y, 2, 2, r.choice(["#101018", "#5a5a6a", "#b9b9c8", "#33333f", "#ff3b4a" if r.random() < .2 else "#24242e"]))
        elif name == "mavi":
            p.text(30, 24, ":(", "white", HUGE)
            for y, w in ((48, 50), (53, 38), (58, 46), (63, 20)):
                p.box(24, y, w, 2, "#cfe0ff")
        else:
            for y in range(20, 70, 3):
                p.box(18, y, 66, 1, dim if name != "sersem" else "#241f3a")
            pen = p.pen
            def stroke(points, w=4):
                pen.line(points, fill=red, width=w + 2, joint="curve")
                pen.line(points, fill=hot, width=max(1, w - 2), joint="curve")
            if name == "sersem":
                for cx in (36, 66):
                    stroke([(cx - 6, 30), (cx + 6, 42)], 3)
                    stroke([(cx + 6, 30), (cx - 6, 42)], 3)
                stroke([(34, 58), (42, 54), (50, 59), (58, 54), (68, 58)], 3)
            else:
                # Gözler: çatık, biri kocaman, içinde titrek nokta.
                big = {"sakin": (7, 9), "kiz": (6, 11), "ciglik": (11, 8), "ciglik2": (8, 12), "kahkaha": (8, 8)}[name]
                for cx, size in ((36, big[0]), (66, big[1])):
                    pen.ellipse((cx - size, 34 - size, cx + size, 34 + size), fill=red)
                    pen.ellipse((cx - size + 3, 34 - size + 3, cx + size - 3, 34 + size - 3), fill="#23060f")
                    dx, dy = r.randint(-2, 2), r.randint(-2, 2)
                    pen.ellipse((cx - 2 + dx, 32 + dy, cx + 2 + dx, 36 + dy), fill="white")
                stroke([(24, 22), (45, 28)], 3)
                stroke([(79, 21), (57, 28)], 3)
                if name == "sakin":
                    stroke([(32, 57), (38, 54), (44, 59), (50, 54), (56, 59), (62, 54), (70, 58)], 3)
                elif name == "kiz":
                    pen.rectangle((30, 50, 72, 62), fill=red)
                    for x in range(32, 71, 6):
                        pen.rectangle((x, 52, x + 3, 60), fill="white")
                elif name == "kahkaha":
                    pen.pieslice((28, 34, 74, 70), 0, 180, fill=red)
                    for x in range(32, 70, 7):
                        pen.polygon([(x, 53), (x + 5, 53), (x + 2, 59)], fill="white")
                else:
                    top = 46 if name == "ciglik" else 48
                    pen.ellipse((31, top, 71, 69), fill=red)
                    pen.ellipse((35, top + 4, 67, 68), fill="#120309")
                    for x in range(38, 64, 7):
                        pen.polygon([(x, top + 2), (x + 6, top + 2), (x + 3, top + 9)], fill="white")
        # Cam çatlağı ve parıltı
        for line in ([(84, 24), (70, 30), (74, 40), (62, 44)], [(70, 30), (60, 26)], [(18, 60), (28, 56), (30, 66)]):
            p.pen.line(line, fill="#ffd9d0" if name != "mavi" else "white", width=1)
        p.box(21, 22, 8, 2, "#ffffff")
        # Şapkadan kalan yırtık parça
        p.pen.polygon([(24, 9), (30, 0), (40, 3), (46, 0), (52, 8)], fill=INK)
        p.pen.polygon([(27, 8), (31, 2), (39, 5), (45, 2), (49, 8)], fill="#6a53d8")
        p.box(26, 8, 26, 3, AMBER)
        page.im.paste(p.im, (i * W, 0), p.im)
    page.im.save(OUT / "boss_kafa.png")
    return page.im


if __name__ == "__main__":
    made = [pages(), patches(), *bits(), *words(), copy_window(), head()]
    if len(sys.argv) > 1:
        view = Image.new("RGB", (1500, sum(m.height + 8 for m in made)), "#4b4470")
        y = 4
        for m in made:
            view.paste(m, (4, y), m)
            y += m.height + 8
        view.resize((view.width * 3 // 2, view.height * 3 // 2), Image.NEAREST).save(sys.argv[1])
