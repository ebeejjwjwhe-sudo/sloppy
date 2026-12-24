# Ikinci nesil piksel sanat aleti (World 2 ve sonrasi). Birinci nesil (World 1) build_cast.py'deki duz "cikartma" tarzidir.
# Fark: her parcanin hacmi vardir. Isik sol ustten gelir, renk 6 tonluk rampaya bolunur (golge mora, isik sariya kayar),
# parcalar birbirine golge dusurur, murekkep cizgisi siyah degil parcanin koyu tonudur, alt kenara soguk yansima vurur.
# (0,0) sayfanin ortasidir. Sekiller katmana birikir, cut() katmani kapatir.
import colorsys
import functools
import math

from PIL import Image
from build_font import cells

INK = "1a1024"
RIM = (120, 150, 255)
LIGHT = (-.45, -.65, .61)
STEPS = (-.42, -.08, .36, .74, .93)
BAYER = ((0, 8, 2, 10), (12, 4, 14, 6), (3, 11, 1, 9), (15, 7, 13, 5))


def rgb(c):
    return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) if isinstance(c, str) else tuple(c)


def mix(a, b, t):
    a, b = rgb(a), rgb(b)
    return tuple(int(x + (y - x) * t) for x, y in zip(a, b))


def _toward(h, goal, share):
    gap = (goal - h + .5) % 1 - .5
    return (h + gap * share) % 1


@functools.lru_cache(None)
def ramp(c):
    """Renk rampasi: 0 en derin golge, 3 rengin kendisi, 5 parlama."""
    h, s, v = colorsys.rgb_to_hsv(*(x / 255 for x in rgb(c)))
    out = []
    for value, cool, warm, sat in ((.34, .30, 0, 1.12), (.56, .20, 0, 1.12), (.79, .08, 0, 1.05), (1, 0, 0, 1), (None, 0, .10, .74), (None, 0, .16, .34)):
        hue = _toward(_toward(h, .72, cool), .14, warm)
        bright = v * value if value else v + (1 - v) * (.48 if len(out) == 4 else .86)
        low = .10 if cool and s < .12 else 0
        out.append(tuple(round(255 * x) for x in colorsys.hsv_to_rgb(hue, min(1, s * sat + low), min(1, bright))))
    return out


def tone(d):
    for i, step in enumerate(STEPS):
        if d < step:
            return i
    return 5


def lit(nx, ny):
    nz = math.sqrt(max(0, 1 - nx * nx - ny * ny))
    return nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]


def hashed(x, y, seed=0):
    n = (x * 374761393 + y * 668265263 + seed * 1274126177) & 0xffffffff
    n = ((n ^ (n >> 13)) * 1274126177) & 0xffffffff
    return ((n ^ (n >> 16)) & 0xffff) / 65535


def noise(x, y, seed=0):
    """Yumusak deger gurultusu, 0-1."""
    ix, iy = math.floor(x), math.floor(y)
    fx, fy = x - ix, y - iy
    fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
    a = hashed(ix, iy, seed) + (hashed(ix + 1, iy, seed) - hashed(ix, iy, seed)) * fx
    b = hashed(ix, iy + 1, seed) + (hashed(ix + 1, iy + 1, seed) - hashed(ix, iy + 1, seed)) * fx
    return a + (b - a) * fy


class Lab:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.base = {}
        self.cur = {}
        self.halo = []

    # ------------------------------------------------------------ hacimli sekiller
    def _put(self, x, y, c, d):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.cur[x, y] = (c, d)

    def _span(self, x0, y0, x1, y1):
        ox, oy = self.w / 2, self.h / 2
        for y in range(max(0, math.floor(y0 + oy)), min(self.h, math.ceil(y1 + oy) + 1)):
            for x in range(max(0, math.floor(x0 + ox)), min(self.w, math.ceil(x1 + ox) + 1)):
                yield x, y, x + .5 - ox, y + .5 - oy

    def ball(self, x, y, rx, ry, c, rot=0, flatness=0):
        """Yumurta. flatness 0 tam kure, 1 duz tabak."""
        big = max(rx, ry) + 1
        ca, sa = math.cos(rot), math.sin(rot)
        for px, py, u, v in self._span(x - big, y - big, x + big, y + big):
            u, v = u - x, v - y
            a, b = (u * ca + v * sa) / rx, (-u * sa + v * ca) / ry
            q = a * a + b * b
            if q <= 1:
                k = 1 - flatness
                if flatness and q > .72: k = 1
                nx, ny = (a * ca - b * sa) * k, (a * sa + b * ca) * k
                self._put(px, py, c, lit(nx, ny))
        return self

    def box(self, x, y, w, h, c, bev=2, round_=1):
        """Sol ust kosesi x, y olan pahli kutu."""
        for px, py, u, v in self._span(x, y, x + w, y + h):
            a, b = u - x, v - y
            if not (0 <= a < w and 0 <= b < h):
                continue
            l, t, r, d = a, b, w - a, h - b
            if round_ and min(l, r) + min(t, d) < round_:
                continue
            near = min(l, t, r, d)
            if near < bev:
                k = .86
                n = (0, -k) if near == t else (0, k) if near == d else (-k, 0) if near == l else (k, 0)
                shade = lit(*n)
            else:
                shade = .62 + .16 * (1 - 2 * b / h) - .10 * (a / w)
            self._put(px, py, c, shade)
        return self

    def rod(self, x1, y1, x2, y2, c, r1, r2=None):
        """Boru; r1 ve r2 uclarin yaricapidir."""
        r2 = r1 if r2 is None else r2
        big = max(r1, r2) + 1
        dx, dy = x2 - x1, y2 - y1
        size = dx * dx + dy * dy or 1e-6
        for px, py, u, v in self._span(min(x1, x2) - big, min(y1, y2) - big, max(x1, x2) + big, max(y1, y2) + big):
            t = max(0, min(1, ((u - x1) * dx + (v - y1) * dy) / size))
            ex, ey = u - x1 - t * dx, v - y1 - t * dy
            r = r1 + (r2 - r1) * t
            if ex * ex + ey * ey <= r * r:
                self._put(px, py, c, lit(ex / r * .98, ey / r * .98))
        return self

    def tube(self, pts, c, r1, r2=None):
        """Kivrimli boru: noktalar arasi rod."""
        r2 = r1 if r2 is None else r2
        n = len(pts) - 1
        for i in range(n):
            self.rod(*pts[i], *pts[i + 1], c, r1 + (r2 - r1) * i / n, r1 + (r2 - r1) * (i + 1) / n)
        return self

    def poly(self, pts, c, bev=2, lift=0):
        area = sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(pts, pts[1:] + pts[:1]))
        edges = []
        for (ax, ay), (bx, by) in zip(pts, pts[1:] + pts[:1]):
            size = math.hypot(bx - ax, by - ay)
            if size:
                nx, ny = (by - ay) / size, -(bx - ax) / size
                edges.append((ax, ay, bx, by, size, nx if area > 0 else -nx, ny if area > 0 else -ny))
        xs, ys = [p[0] for p in pts], [p[1] for p in pts]
        top, tall = min(ys), max(1, max(ys) - min(ys))
        for px, py, u, v in self._span(min(xs), min(ys), max(xs), max(ys)):
            inside = False
            near, side = 1e9, (0, 0)
            for ax, ay, bx, by, size, nx, ny in edges:
                if (ay > v) != (by > v) and u < (bx - ax) * (v - ay) / (by - ay) + ax:
                    inside = not inside
                t = max(0, min(1, ((u - ax) * (bx - ax) + (v - ay) * (by - ay)) / size ** 2))
                far = math.hypot(u - ax - t * (bx - ax), v - ay - t * (by - ay))
                if far < near:
                    near, side = far, (nx, ny)
            if inside:
                d = lit(side[0] * .84, side[1] * .84) if near < bev else .62 + .16 * (1 - 2 * (v - top) / tall) + lift
                self._put(px, py, c, d)
        return self

    # ------------------------------------------------------------ duz boya (isik almaz)
    def fr(self, x, y, w, h, c):
        ox, oy = round(x + self.w / 2), round(y + self.h / 2)
        for j in range(round(h)):
            for i in range(round(w)):
                self._put(ox + i, oy + j, c, None)
        return self

    def fe(self, x, y, rx, ry, c):
        for px, py, u, v in self._span(x - rx, y - ry, x + rx, y + ry):
            if ((u - x) / rx) ** 2 + ((v - y) / ry) ** 2 <= 1:
                self._put(px, py, c, None)
        return self

    def fl(self, x1, y1, x2, y2, c, w=1):
        n = max(1, math.ceil(max(abs(x2 - x1), abs(y2 - y1))))
        for i in range(n + 1):
            self.fr(x1 + (x2 - x1) * i / n - (w - 1) / 2, y1 + (y2 - y1) * i / n - (w - 1) / 2, w, w, c)
        return self

    def fp(self, pts, c):
        xs, ys = [p[0] for p in pts], [p[1] for p in pts]
        for px, py, u, v in self._span(min(xs), min(ys), max(xs), max(ys)):
            inside = False
            for (ax, ay), (bx, by) in zip(pts, pts[1:] + pts[:1]):
                if (ay > v) != (by > v) and u < (bx - ax) * (v - ay) / (by - ay) + ax:
                    inside = not inside
            if inside:
                self._put(px, py, c, None)
        return self

    def text(self, x, y, word, c):
        x -= (sum(cells(ch)[1] for ch in word) - 1) // 2
        for ch in word:
            dots, step = cells(ch)
            for dx, dy in dots:
                self.fr(x + dx, y + dy, 1, 1, c)
            x += step
        return self

    # ------------------------------------------------------------ doku
    def grain(self, c, share, scale=5, seed=0):
        """Acik katmana ikinci malzeme lekesi (pas, yosun, yanik). Isik korunur."""
        for (x, y), (old, d) in list(self.cur.items()):
            if d is not None and noise(x / scale, y / scale, seed) * .75 + hashed(x, y, seed) * .25 > 1 - share:
                self.cur[x, y] = (c, d - .12)
        return self

    def dither(self, strength=.22):
        """Genis yuzeylerde ton gecisini dama desenine boler."""
        for (x, y), (c, d) in list(self.cur.items()):
            if d is not None:
                self.cur[x, y] = (c, d + (BAYER[y % 4][x % 4] / 15 - .5) * strength)
        return self

    # ------------------------------------------------------------ katman
    def cut(self, outline=True, shadow=True):
        cur, base = self.cur, self.base
        if shadow:
            for (x, y) in cur:
                for k, (i, j) in ((.66, (1, 1)), (.66, (0, 2)), (.80, (1, 3))):
                    spot = (x + i, y + j)
                    if spot in base and spot not in cur and not base[spot][1]:
                        base[spot] = (tuple(int(v * k) for v in base[spot][0]), True)
        for (x, y), (c, d) in cur.items():
            base[x, y] = (rgb(c) if d is None else ramp(c)[tone(d)], False)
        if outline:
            for (x, y), (c, d) in cur.items():
                for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    spot = (x + i, y + j)
                    if spot not in cur and 0 <= spot[0] < self.w and 0 <= spot[1] < self.h:
                        base[spot] = (mix(ramp(c)[0], INK, .55 if d is not None else .8), True)
        self.cur = {}
        for spot in base:
            base[spot] = (base[spot][0], False)
        return self

    def flat(self):
        """Yuzey ustu detay: cizgi ve golge yok."""
        return self.cut(False, False)

    def glow(self, x, y, r, c, a=.5):
        self.halo.append((x, y, r, c, a)); return self

    def finish(self, rim=True, border=True):
        out = Image.new("RGBA", (self.w, self.h))
        px, base = out.load(), self.base
        for x, y, r, c, a in self.halo:
            for qx, qy, u, v in self._span(x - r, y - r, x + r, y + r):
                far = math.hypot(u - x, v - y) / r
                if far < 1:
                    # Isik halkasi da piksel basamaklidir.
                    k = a * (math.floor((1 - far) * 4 + BAYER[qy % 4][qx % 4] / 16) / 4)
                    if k > 0 and round(255 * k) > px[qx, qy][3]:
                        px[qx, qy] = rgb(c) + (round(255 * k),)
        for (x, y), (c, _) in base.items():
            # Alt ve sag kenarda soguk yansima.
            if rim and (x, y + 2) not in base and (x, y + 1) in base:
                c = mix(c, RIM, .22)
            px[x, y] = c + (255,)
        if border:
            for (x, y) in list(base):
                for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    a, b = x + i, y + j
                    if (a, b) not in base and 0 <= a < self.w and 0 <= b < self.h:
                        px[a, b] = rgb(INK) + (255,)
        return out


# ---------------------------------------------------------------- yuz parcalari

def eye(s, x, y, r, look=(0, 0), iris="4a86d8", lid=0, skin="d9a066", white="f3eefc", pupil=INK, ry=None):
    """Islak goz: ak, iris, bebek, parlama, ust kapak golgesi. lid 0-1 arasi kapanma."""
    ry = ry or r
    s.fe(x, y, r + 1, ry + 1, INK).ball(x, y, r, ry, white)
    k = r * .62
    s.fe(x + look[0] * r * .34, y + look[1] * ry * .34, k, k, ramp(iris)[2]).fe(x + look[0] * r * .34, y + look[1] * ry * .34 + k * .3, k * .7, k * .6, ramp(iris)[4])
    s.fe(x + look[0] * r * .4, y + look[1] * ry * .4, max(.8, k * .5), max(.8, k * .55), pupil)
    if r >= 3:
        s.fr(x + look[0] * r * .34 - k * .7, y + look[1] * ry * .34 - k * .8, max(1, r * .3), max(1, r * .3), "ffffff")
    if lid:
        cover = (ry * 2 + 1) * lid
        for px, py, u, v in s._span(x - r - 1, y - ry - 1, x + r + 1, y - ry - 1 + cover):
            if ((u - x) / (r + 1)) ** 2 + ((v - y) / (ry + 1)) ** 2 <= 1 and v < y - ry - 1 + cover:
                s._put(px, py, skin if v < y - ry - 2 + cover else INK, .3 if v < y - ry - 2 + cover else None)
    return s


def dead(s, x, y, r, c=INK):
    return s.fl(x - r, y - r, x + r, y + r, c, 2).fl(x + r, y - r, x - r, y + r, c, 2)


def spiral(s, x, y, r):
    s.fe(x, y, r + 1, r + 1, INK).fe(x, y, r, r, "f3eefc")
    for i in range(40):
        a = i * .42
        s.fr(x + math.cos(a) * r * i / 44, y + math.sin(a) * r * i / 44, 1.5, 1.5, INK)
    return s


def maw(s, x, y, w, h, bend=0, teeth=4, tongue=False, lip=None):
    """Fazla disli AI agzi. bend > 0 siritir."""
    top = [(x - w + i * w / 5, y - h + bend * abs(i / 5 - 1) ** 2 * -1) for i in range(11)]
    low = [(x + w - i * w / 5, y + h * (1 - abs(i / 5 - 1) ** 2.4) + bend * -abs(i / 5 - 1) ** 2 - h * abs(i / 5 - 1) ** 2.4) for i in range(11)]
    if lip:
        s.fp([(a + (a - x) * .10, b - 1.6) for a, b in top] + [(a + (a - x) * .10, b + 1.6) for a, b in low], lip)
    s.fp(top + low, INK)
    if tongue:
        s.ball(x + w * .1, y + h * .55, w * .5, h * .42, "d84a6a")
    for i in range(1, int(w * 2) - 1):
        u = x - w + i
        k = abs(u + .5 - x) / w
        ceil_ = y - h - bend * k * k
        deep = h * (1 - k ** 2.4) * 2
        long_ = min(max(1, deep * .42), 4 + h * .2)
        if deep < 2: continue
        gap = teeth and i % teeth == 0
        s.fr(u, ceil_ + .6, 1, long_, "b9a8b8" if gap else ("fff8e8" if i % 3 else "e8dcc8"))
        if h > 4:
            s.fr(u, ceil_ + deep - long_ * .7, 1, long_ * .6, "8f7f92" if gap else "d8ccb8")
    return s


def cry(s, x, y, w, h):
    """Bagiran agiz."""
    s.fe(x, y, w, h, INK).ball(x, y + h * .5, w * .62, h * .4, "d84a6a").fr(x - w * .55, y - h * .82, w * 1.1, max(1, h * .28), "fff8e8")
    return s


def step(f, n=6, turn=0.0):
    return math.sin(math.tau * (f / n + turn))


def legs(s, y, f, gap, c, shoe, r=2.2, tall=8, n=6, foot=(5, 2.6)):
    """Yuruyen iki bacak; f >= n ise durur."""
    for side in (-1, 1):
        k = step(f, n, .5 if side > 0 else 0) if f < n else 0
        x, up = side * gap + k * 2.5, max(0, step(f, n, .25 + (.5 if side > 0 else 0))) * 3 if f < n else 0
        s.rod(side * gap, y - tall, x, y - up - 2, c, r).cut()
        s.ball(x + 1.5, y - up, foot[0], foot[1], shoe).fr(x - foot[0] + 2, y - up + foot[1] - 1, foot[0] * 2 - 2, 1, "efe6d8").cut()
    return s


def bolt(s, x, y):
    return s.fr(x, y, 2, 2, "e8e6f0").fr(x + 1, y + 1, 1, 1, "5a5570")


def strip(frames):
    w, h = frames[0].size
    page = Image.new("RGBA", (w * len(frames), h))
    for i, im in enumerate(frames):
        page.paste(im, (i * w, 0))
    return page


def stack(rows):
    page = Image.new("RGBA", (rows[0].width, sum(r.height for r in rows)))
    y = 0
    for r in rows:
        page.paste(r, (0, y)); y += r.height
    return page
