# Buyuk sahne aleti: pixel_lab.py esyalarini hava perspektifi, bulut, sis ve isikla tek resimde toplar.
# Lab tek parcayi boyar, Scene parcalari derinlige dizer. Gecisler dama desenlidir, sonunda renk sayisi azaltilir.
import functools
import math
import random

from PIL import Image, ImageChops, ImageDraw
from build_font import cells
from pixel_lab import hashed, lit, mix, ramp, rgb

BAY = [[0, 32, 8, 40, 2, 34, 10, 42], [48, 16, 56, 24, 50, 18, 58, 26], [12, 44, 4, 36, 14, 46, 6, 38], [60, 28, 52, 20, 62, 30, 54, 22],
       [3, 35, 11, 43, 1, 33, 9, 41], [51, 19, 59, 27, 49, 17, 57, 25], [15, 47, 7, 39, 13, 45, 5, 37], [63, 31, 55, 23, 61, 29, 53, 21]]


@functools.lru_cache(16)
def bayer(w, h, top):
    """0..top arasi dama deseni, w x h."""
    cell = Image.new("L", (8, 8))
    cell.putdata([int(BAY[i // 8][i % 8] * top / 64) for i in range(64)])
    page = Image.new("L", (w, h))
    page.paste(cell, (0, 0))
    k = 8
    while k < max(w, h):
        page.paste(page.crop((0, 0, k, k)), (k, 0)); page.paste(page.crop((0, 0, k * 2, k)), (0, k)); k *= 2
    return page


def steps(mask, n):
    """Yumusak maskeyi n basamaga, basamak arasini dama desenine cevirir."""
    unit = 255 / n
    return ImageChops.add(mask, bayer(*mask.size, int(unit))).point([int(int(v / unit + .001) * unit) if v < 255 else 255 for v in range(256)])


def field(w, h, cell, seed, octaves=3, stretch=1.0):
    """Hizli gurultu: kucuk rastgele resim buyutulur."""
    out = None
    for i in range(octaves):
        c = max(1.5, cell / 2 ** i)
        rng = random.Random(seed * 131 + i)
        gw, gh = int(w / (c * stretch)) + 4, int(h / c) + 4
        im = Image.new("L", (gw, gh))
        im.putdata([rng.randrange(256) for _ in range(gw * gh)])
        im = im.resize((int(gw * c * stretch), int(gh * c)), Image.BICUBIC).crop((int(c * stretch), int(c), int(c * stretch) + w, int(c) + h))
        out = im if out is None else Image.blend(out, im, .5 ** i * .62)
    return out


@functools.lru_cache(None)
def puff(r, c, low=1, high=4, flat=.0):
    """Bulut topagi: rampanin low..high tonlari."""
    s = r * 2 + 1
    im = Image.new("RGBA", (s, s))
    px, tones = im.load(), ramp(c)
    for y in range(s):
        for x in range(s):
            u, v = (x - r) / (r + .3), (y - r) / (r + .3)
            q = u * u + v * v
            if q <= 1:
                d = lit(u * (1 - flat), v * (1 - flat)) * .5 + .5 + (BAY[y % 8][x % 8] / 63 - .5) * .16
                px[x, y] = tones[max(low, min(high, low + int((d - .22) / .78 * (high - low + 1))))] + (255,)
    return im


def tint(im, c, k):
    """Resmi c ile carpar: ortam isigi."""
    a = im.getchannel("A")
    base = im.convert("RGB")
    return Image.merge("RGBA", (*Image.blend(base, ImageChops.multiply(base, Image.new("RGB", im.size, rgb(c))), k).split(), a))


def turn(im, angle):
    """Pikselleri bozmadan dondurme: buyut, dondur, kucult."""
    if not angle: return im
    big = im.resize((im.width * 4, im.height * 4), Image.NEAREST).rotate(angle, Image.NEAREST, expand=True)
    return trim(big.resize((big.width // 4, big.height // 4), Image.NEAREST))


def trim(im):
    return im.crop(im.getbbox())


def done(lab, rim=True):
    return trim(lab.finish(rim=rim))


def big_text(s, x, y, word, k, face, side, shine=None):
    """Kalin tabela harfleri: k piksel basina kare, saga asagi derinlik."""
    x -= (sum(cells(ch)[1] for ch in word) - 1) * k / 2
    marks = []
    for ch in word:
        dots, step = cells(ch)
        marks += [(x + dx * k, y + dy * k) for dx, dy in dots]
        x += step * k
    for i in range(max(1, k // 2), 0, -1):
        for u, v in marks: s.fr(u + i, v + i, k, k, side)
    for u, v in marks: s.fr(u, v, k, k, face)
    if shine:
        spots = {(round(u), round(v)) for u, v in marks}
        for u, v in marks:
            if (round(u), round(v - k)) not in spots: s.fr(u, v, k, 1, shine)
    return s


def _soft(t):
    t = max(0, min(1, t))
    return t * t * (3 - 2 * t)


class Scene:
    def __init__(self, w, h, seed):
        self.w, self.h = w, h
        self.im = Image.new("RGB", (w, h))
        self.rng = random.Random(seed)
        self.air = self.im

    # ------------------------------------------------------------ gok
    def sky(self, stops, bands=46, wave=26, seed=1):
        """stops: [(y, renk)...] yukaridan asagi. Serit sinirlari dalgalidir."""
        tall = self.h + wave * 4
        lines = []
        for y in range(tall):
            v = y - wave * 2
            i = 0
            while i < len(stops) - 2 and v > stops[i + 1][0]: i += 1
            (y0, a), (y1, b) = stops[i], stops[i + 1]
            lines.append(mix(a, b, max(0, min(1, (v - y0) / (y1 - y0)))))
        size = tall / bands
        tile = Image.new("RGB", (8, tall))
        px = tile.load()
        for y in range(tall):
            for x in range(8):
                k = min(bands - 1, int(y / size + BAY[y % 8][x] / 64 - .5))
                px[x, y] = lines[int(max(0, k) * size)]
        for i in range(self.w // 8 + 1):
            drift = wave * (math.sin(i * .061 + seed) + .5 * math.sin(i * .137 + seed * 2.3)) + wave * 2
            self.im.paste(tile.crop((0, int(drift) // 8 * 8, 8, int(drift) // 8 * 8 + self.h)), (i * 8, 0))
        self.air = self.im.copy()
        return self

    def mist(self, c, mask, power=1.0, n=5):
        """Maskeye gore renk serer; maske parlakligi yogunluktur."""
        if power != 1: mask = mask.point([int(v * power) for v in range(256)])
        self.im.paste(rgb(c), (0, 0), steps(mask, n))
        return self

    def band(self, c, y0, y1, power=.8, seed=1, cell=60, stretch=4.0, n=5, cut=.35, side=0.0):
        """Yatay sis seridi: ortasi dolu, ustu ve alti erir. side > 0 ise orta sutunda incelir."""
        h = y1 - y0
        cloud = field(self.w, h, cell, seed, 3, stretch).point([int(max(0, min(1, (v / 255 - cut) / (1 - cut) * 1.7)) * 255) for v in range(256)])
        fade = Image.new("L", (1, h))
        fade.putdata([int(255 * math.sin(math.pi * (i + .5) / h) ** 1.1) for i in range(h)])
        mask = ImageChops.multiply(cloud, fade.resize((self.w, h)))
        if side: mask = ImageChops.multiply(mask, flank(self.w, h, 1 - side))
        page = Image.new("L", (self.w, self.h)); page.paste(mask, (0, y0))
        return self.mist(c, page, power, n)

    def glow(self, x, y, r, c, a=.5, squash=1.0, n=6):
        """Basamakli isik halkasi, ekran karisimi."""
        w, h = int(r * 2), int(r * 2 * squash)
        mask = ImageChops.invert(Image.radial_gradient("L").resize((w, h), Image.BILINEAR)).point([int(max(0, (v - 75) / 180) ** 1.35 * 255 * a) for v in range(256)])
        box = (int(x - w / 2), int(y - h / 2), int(x - w / 2) + w, int(y - h / 2) + h)
        part = self.im.crop(box)
        part.paste(ImageChops.screen(part, Image.new("RGB", part.size, rgb(c))), (0, 0), steps(mask, n))
        self.im.paste(part, box[:2])
        return self

    # ------------------------------------------------------------ parcalar
    def put(self, im, x, y, haze=0.0, shadow=0.0, foot=True, light=None):
        """im'i x ortada, y tabanda basar. haze: ne kadari havaya karisir. light: (renk, guc) carpim."""
        if light: im = tint(im, *light)
        x, y = int(x - im.width / 2), int(y - (im.height if foot else im.height / 2))
        a = im.getchannel("A")
        if shadow:
            veil = a.point([int(v * shadow) for v in range(256)])
            self.im.paste(rgb("160c1c"), (x + 4, y + 6), veil)
        body = im.convert("RGB")
        if haze: body = Image.blend(body, self.air.crop((x, y, x + im.width, y + im.height)), haze)
        self.im.paste(body, (x, y), a)
        return self

    def shape(self, pts, c, haze=0.0, texture=None):
        """Buyuk duz kutle. texture: (L gurultu, koyu renk, guc)."""
        mask = Image.new("L", (self.w, self.h))
        ImageDraw.Draw(mask).polygon(pts, fill=255)
        body = Image.new("RGB", (self.w, self.h), rgb(c))
        if texture:
            grain, dark, k, n = texture
            body.paste(rgb(dark), (0, 0), steps(grain.point([int(v * k) for v in range(256)]), n))
        if haze: body = Image.blend(body, self.air, haze)
        self.im.paste(body, (0, 0), mask)
        return self

    def ridge(self, y, amp, cell, c, seed, haze, x0=0, x1=None, bend=0.0, jag=0, shine=None):
        """Ufuk siluetinin profili; bend > 0 ise ortada alcalir (vadi)."""
        x1 = x1 or self.w
        rng = random.Random(seed)
        knots = [rng.random() for _ in range(int((x1 - x0) / cell) + 4)]
        pts, last = [], 0
        for x in range(x0, x1 + 1, 2):
            t = (x - x0) / cell
            i, f = int(t), t - int(t)
            f = f * f * (3 - 2 * f)
            v = knots[i] + (knots[i + 1] - knots[i]) * f
            if jag: v += (hashed(x // jag, 7, seed) - .5) * .5
            sink = max(0, 1 - abs(x - self.w / 2) / (self.w * .46)) ** 1.2 * bend
            pts.append((x, int(y - v * amp + sink)))
        self.shape(pts + [(x1, self.h), (x0, self.h)], c, haze)
        if shine:
            pen = ImageDraw.Draw(self.im)
            pen.line(pts, fill=mix(shine, self.air.getpixel((x0, min(self.h - 1, max(0, int(y))))), haze), width=2)
        return pts

    def bank(self, pts, c, r, seed=1, rows=3, haze=0.0, fall=.62, tones=(1, 2, 3, 4), squash=.86):
        """Bulut kumesi: pts boyunca topaklar. Isik topak topak degil, sira sira birlesir; boylece patates yigini gibi durmaz."""
        rng = random.Random(seed)
        for row in range(rows):
            spots = []
            for (ax, ay), (bx, by) in zip(pts, pts[1:]):
                n = max(1, int(math.dist((ax, ay), (bx, by)) / (r * .56)))
                for i in range(n):
                    t = (i + rng.random() * .8) / n
                    spots.append((ax + (bx - ax) * t, ay + (by - ay) * t + row * r * fall + rng.uniform(-.3, .3) * r, max(4, r * (.42 + .80 * rng.random() ** 1.4) * (1 - row * .05))))
            self.clump(spots, c, haze, tones, squash)
        return self

    def clump(self, spots, c, haze=0.0, tones=(1, 2, 3, 4), squash=.86):
        """Topaklarin birlesimi: her ton bir oncekinin icine, isiga dogru kayarak basilir."""
        x0, x1 = int(min(s[0] - s[2] for s in spots)) - 2, int(max(s[0] + s[2] for s in spots)) + 3
        y0, y1 = int(min(s[1] - s[2] for s in spots)) - 2, int(max(s[1] + s[2] for s in spots)) + 3
        w, h = x1 - x0, y1 - y0
        body, keep = Image.new("RGB", (w, h)), None
        for k, (tone, size, move) in enumerate(zip(tones, (1, .86, .60, .30), (0, .13, .30, .50))):
            mask = Image.new("L", (w, h))
            pen = ImageDraw.Draw(mask)
            for x, y, q in spots:
                u, v, a = x - x0 - q * move * .62, y - y0 - q * move * squash, q * size
                pen.ellipse([u - a, v - a * squash, u + a, v + a * squash], fill=255)
            if keep is None: keep = mask
            else:
                # Ton siniri iki piksellik dama ile kirilir.
                mask = ImageChops.multiply(ImageChops.lighter(mask, ImageChops.multiply(ImageChops.offset(mask, 1, 2), bayer(w, h, 255).point([255 if v > 127 else 0 for v in range(256)]))), keep)
            body.paste(ramp(c)[tone], (0, 0), mask)
        if haze: body = Image.blend(body, self.air.crop((x0, y0, x1, y1)), haze)
        self.im.paste(body, (x0, y0), keep)
        return self

    def smoke(self, x, y, tall, c, r0, r1, lean=.3, haze=.4, seed=1):
        """Bacadan yukari buyuyen duman; yukseldikce havaya karisir."""
        rng = random.Random(seed)
        n = int(tall / (r0 * .5 + r1 * .3)) + 3
        spots = []
        for i in range(n):
            t = i / n
            q = (r0 + (r1 - r0) * t ** .8) * rng.uniform(.8, 1.15)
            spots.append((x + lean * tall * t ** 1.5 + math.sin(t * 7 + seed) * r1 * .3 + rng.uniform(-.2, .2) * r1, y - tall * t, q, t))
        for part in range(5, -1, -1):
            group = [s[:3] for s in spots if part / 6 - .06 <= s[3] < (part + 1) / 6 + .04]
            if group: self.clump(group, c, min(.93, haze + (part + .5) / 6 * .5), (1, 2, 3), .95)
        return self

    def disc(self, x, y, r, top, low, haze=0.0):
        """Gunes, ay: cizgisiz, ustten alta tonu degisen yuvarlak."""
        size = r * 2 + 1
        mask = Image.new("L", (size, size)); ImageDraw.Draw(mask).ellipse([0, 0, size - 1, size - 1], fill=255)
        body = Image.new("RGB", (size, size), rgb(top))
        fade = Image.new("L", (1, size)); fade.putdata([int(255 * i / size) for i in range(size)])
        body.paste(rgb(low), (0, 0), steps(fade.resize((size, size)), 6))
        if haze: body = Image.blend(body, self.air.crop((x - r, y - r, x - r + size, y - r + size)), haze)
        self.im.paste(body, (x - r, y - r), mask)
        return self

    def wire(self, a, b, sag, c, w=2, haze=0.0):
        """Sarkan tel; ustundeki noktayi bulmak icin fonksiyon dondurur."""
        def spot(t): return a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t + sag * 4 * t * (1 - t)
        n = int(math.dist(a, b) / 6) + 2
        pts = [tuple(map(int, spot(i / n))) for i in range(n + 1)]
        mid = pts[len(pts) // 2]
        base = self.air.getpixel((max(0, min(self.w - 1, mid[0])), max(0, min(self.h - 1, mid[1]))))
        ImageDraw.Draw(self.im).line(pts, fill=mix(c, base, haze), width=w)
        return spot

    # ------------------------------------------------------------ bitis
    def calm(self, c, power=.34, half=90, soft=230):
        """Kulenin durdugu orta sutunu sakinlestirir: koyu, kontrasti dusuk."""
        lane = Image.new("L", (self.w, 1))
        lane.putdata([int(255 * power * _soft(1 - (abs(x - self.w / 2) - half) / soft)) for x in range(self.w)])
        self.im.paste(rgb(c), (0, 0), steps(lane.resize((self.w, self.h)), 16))
        return self

    def settle(self, c, k=.2, gray=.14):
        """Butun resmi geri iter: rengi soldurur, koyuya yaklastirir. Karakterler boylece one cikar."""
        flat = Image.blend(self.im, self.im.convert("L").convert("RGB"), gray)
        self.im.paste(Image.blend(flat, Image.new("RGB", self.im.size, rgb(c)), k), (0, 0), flank(self.w, self.h, .4))
        return self

    def edge(self, c, power=.4, reach=150):
        """Yan kenarlari koyultur; on plan boylece oturur."""
        lane = Image.new("L", (self.w, 1))
        lane.putdata([int(255 * power * max(0, 1 - min(x, self.w - 1 - x) / reach) ** 1.4) for x in range(self.w)])
        self.im.paste(rgb(c), (0, 0), steps(lane.resize((self.w, self.h)), 8))
        return self

    def finish(self, colors=176, accents=()):
        """Renk sayisini indirir. accents: az yer kaplayan ama kaybolmamasi gereken isik renkleri."""
        soft = ImageChops.add(self.im, Image.merge("RGB", [bayer(self.w, self.h, 7)] * 3), 1, -3)
        first = soft.quantize(colors, Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
        extra = []
        for c in accents:
            for t in (.25, .5, .75, 1): extra += list(mix(self.air.getpixel((self.w // 2, self.h // 2)), c, t))
            extra += list(mix(c, "ffffff", .5))
        table = first.getpalette()[:colors * 3] + extra
        page = Image.new("P", (1, 1)); page.putpalette(table + table[:3] * (256 - len(table) // 3))
        return soft.quantize(palette=page, dither=Image.Dither.NONE)


def flank(w, h, floor_=0.0, half=130, soft=150):
    """Ortada floor_, yanlarda 1 olan maske."""
    lane = Image.new("L", (w, 1))
    lane.putdata([int(255 * (floor_ + (1 - floor_) * max(0, min(1, (abs(x - w / 2) - half) / soft)))) for x in range(w)])
    return lane.resize((w, h))
