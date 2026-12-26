# World 3'un karakterlerini cizer (ucuncu nesil):  python -X utf8 tools/build_cast3.py [ad...]
# Fark: karakterler gercek uc boyutlu heykeldir (kure, kapsul, kutu; yumusak kaynasir), dik izdusumle piksele dokulur.
# Boylece her kare ayni govdeden cikar, golge ve isik tutarlidir. Her sayfanin yaninda isik haritasi (_n) ve parlayan
# pikseller (_e) de uretilir; oyundaki PointLight2D karakterin hacmini gercekten aydinlatir.
# Eksenler: x sag, y asagi, z izleyiciye. (0,0) karenin ortasi. Ust detaylar pixel_lab.py ile duz boyanir.
import functools
import os
import sys
from multiprocessing import Pool

import pixel_lab
from pixel_lab import *

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "sprites", "w3")
FLAT = (0.0, -.12, .993)
_last = [None]
_plain_lit = pixel_lab.lit


def _lit(nx, ny):
    """pixel_lab'in duz sekilleri de yuzey yonunu biraksin diye araya girer."""
    nz = math.sqrt(max(0, 1 - nx * nx - ny * ny))
    _last[0] = (nx, ny, nz)
    return _plain_lit(nx, ny)


pixel_lab.lit = _lit


# ---------------------------------------------------------------- donmeler
def turn3(yaw=0.0, pitch=0.0, roll=0.0):
    """Once roll (ekranda), sonra pitch (one egilme), sonra yaw (saga donme)."""
    cy, sy, cp, sp, cr, sr = math.cos(yaw), math.sin(yaw), math.cos(pitch), math.sin(pitch), math.cos(roll), math.sin(roll)
    a = ((cr, -sr, 0), (sr, cr, 0), (0, 0, 1))
    b = ((1, 0, 0), (0, cp, -sp), (0, sp, cp))
    c = ((cy, 0, sy), (0, 1, 0), (-sy, 0, cy))
    return mul(c, mul(b, a))


def mul(a, b):
    return tuple(tuple(sum(a[i][k] * b[k][j] for k in range(3)) for j in range(3)) for i in range(3))


def app(m, p):
    x, y, z = p
    return (m[0][0] * x + m[0][1] * y + m[0][2] * z, m[1][0] * x + m[1][1] * y + m[1][2] * z, m[2][0] * x + m[2][1] * y + m[2][2] * z)


ONE = ((1, 0, 0), (0, 1, 0), (0, 0, 1))


# ---------------------------------------------------------------- uc boyutlu parcalar
class Part:
    __slots__ = ("kind", "a", "b", "m", "r", "s", "c", "g", "k", "cx", "cy", "cz", "far", "fuzz", "pts", "glow")

    def dist(self, x, y, z):
        kind = self.kind
        if kind == 1:  # kapsul: a -> b, yaricap r[0] -> r[1]
            ax, ay, az = self.a
            dx, dy, dz = self.b
            x -= ax; y -= ay; z -= az
            t = (x * dx + y * dy + z * dz) * self.s
            t = 0.0 if t < 0 else 1.0 if t > 1 else t
            x -= dx * t; y -= dy * t; z -= dz * t
            return math.sqrt(x * x + y * y + z * z) - self.r[0] - (self.r[1] - self.r[0]) * t
        ax, ay, az = self.a
        x -= ax; y -= ay; z -= az
        m = self.m
        if m is not None:
            x, y, z = m[0][0] * x + m[1][0] * y + m[2][0] * z, m[0][1] * x + m[1][1] * y + m[2][1] * z, m[0][2] * x + m[1][2] * y + m[2][2] * z
        rx, ry, rz = self.r
        if kind == 0:  # yumurta
            u, v, w = x / rx, y / ry, z / rz
            k0 = math.sqrt(u * u + v * v + w * w)
            u /= rx; v /= ry; w /= rz
            k1 = math.sqrt(u * u + v * v + w * w)
            return k0 * (k0 - 1) / k1 if k1 > 1e-9 else -min(self.r)
        if kind == 2:  # koseleri yuvarlak kutu
            e = self.s
            x = abs(x) - rx + e; y = abs(y) - ry + e; z = abs(z) - rz + e
            far = max(x, y, z)
            x = x if x > 0 else 0; y = y if y > 0 else 0; z = z if z > 0 else 0
            return math.sqrt(x * x + y * y + z * z) + (far if far < 0 else 0) - e
        if kind == 3:  # z eksenli teker
            u = math.sqrt(x * x + y * y) - rx + self.s
            w = abs(z) - rz + self.s
            far = max(u, w)
            u = u if u > 0 else 0; w = w if w > 0 else 0
            return math.sqrt(u * u + w * w) + (far if far < 0 else 0) - self.s
        if kind == 5:  # simit
            u = math.sqrt(x * x + y * y) - rx
            return math.sqrt(u * u + z * z) - rz
        # 4: levhadan kesilmis cokgen
        pts = self.pts
        best, inside = 1e18, False
        px, py = pts[-1]
        for qx, qy in pts:
            ex, ey, wx, wy = px - qx, py - qy, x - qx, y - qy
            t = (wx * ex + wy * ey) / (ex * ex + ey * ey)
            t = 0.0 if t < 0 else 1.0 if t > 1 else t
            bx, by = wx - ex * t, wy - ey * t
            far = bx * bx + by * by
            if far < best: best = far
            if (qy > y) != (py > y) and x < (px - qx) * (y - qy) / (py - qy) + qx: inside = not inside
            px, py = qx, qy
        u = math.sqrt(best)
        if inside: u = -u
        e = self.s
        u += e
        w = abs(z) - rz + e
        far = max(u, w)
        u = u if u > 0 else 0; w = w if w > 0 else 0
        return math.sqrt(u * u + w * w) + (far if far < 0 else 0) - e


class Lab3(Lab):
    """Lab + heykel. mold(...) ile parcalar eklenir, bake() onlari acik katmana doker, cut() katmani kapatir."""

    def __init__(self, w, h, rim="7fd6ff", power=.5):
        super().__init__(w, h)
        self.nb, self.nc, self.em, self.ec = {}, {}, {}, set()
        self.dim = {}
        self.parts = []
        self.m, self.o, self.group, self.zoom = ONE, (0, 0, 0), 0, 1.0
        self.rim, self.power = rgb(rim), power

    def _put(self, x, y, c, d):
        if 0 <= x < self.w and 0 <= y < self.h:
            self.cur[x, y] = (c, d)
            self.nc[x, y] = None if d is None else (_last[0] or FLAT)
            self.ec.discard((x, y))
        _last[0] = None

    # ------------------------------------------------------------ iskelet
    def at(self, o=(0, 0, 0), m=ONE):
        """Sonraki parcalarin yeri ve yonu."""
        self.o, self.m = o, m
        return self

    def P(self, x, y, z=0):
        q, k = app(self.m, (x, y, z)), self.zoom
        return (q[0] + self.o[0]) * k, (q[1] + self.o[1]) * k, (q[2] + self.o[2]) * k

    def fresh(self):
        """Yeni grup: aralarindaki kaynasma biter."""
        self.group += 1
        return self

    def _add(self, kind, a, r, c, k, s=0.0, b=None, m=None, far=0.0, fuzz=None, pts=None, glow=False):
        p = Part()
        if self.zoom != 1:
            q = self.zoom
            r, k, far = tuple(v * q for v in r), k * q, far * q
            if kind != 1: s *= q
            if pts: pts = [(u * q, v * q) for u, v in pts]
        p.kind, p.a, p.b, p.m, p.r, p.s, p.c, p.g, p.k, p.fuzz, p.pts, p.glow = kind, a, b, m, r, s, c, self.group, k, fuzz, pts, glow
        p.cx, p.cy, p.cz, p.far = a[0], a[1], a[2], far + k
        if kind == 1:
            p.cx, p.cy, p.cz = (a[i] + b[i] / 2 for i in range(3))
        self.parts.append(p)
        return self

    def egg(self, x, y, z, rx, ry, rz, c, k=0.0, rot=None, fuzz=None, glow=False):
        m = mul(self.m, rot) if rot else (self.m if self.m is not ONE else None)
        return self._add(0, self.P(x, y, z), (rx, ry, rz), c, k, m=m, far=max(rx, ry, rz), fuzz=fuzz, glow=glow)

    def bone(self, p, q, c, r1, r2=None, k=0.0, fuzz=None, glow=False):
        a, b = self.P(*p), self.P(*q)
        d = tuple(b[i] - a[i] for i in range(3))
        size = sum(v * v for v in d) or 1e-6
        r2 = r1 if r2 is None else r2
        return self._add(1, a, (r1, r2), c, k, 1 / size, d, far=math.sqrt(size) / 2 / self.zoom + max(r1, r2), fuzz=fuzz, glow=glow)

    def chain(self, pts, c, r1, r2=None, k=0.0, fuzz=None):
        r2 = r1 if r2 is None else r2
        n = len(pts) - 1
        for i in range(n):
            self.bone(pts[i], pts[i + 1], c, r1 + (r2 - r1) * i / n, r1 + (r2 - r1) * (i + 1) / n, k, fuzz)
        return self

    def brick(self, x, y, z, w, h, d, c, r=1.5, rot=None, k=0.0, fuzz=None, glow=False):
        """w, h, d: yari boylar."""
        m = mul(self.m, rot) if rot else (self.m if self.m is not ONE else None)
        return self._add(2, self.P(x, y, z), (w, h, d), c, k, min(r, w, h, d), m=m, far=math.sqrt(w * w + h * h + d * d), fuzz=fuzz, glow=glow)

    def disc3(self, x, y, z, r, d, c, e=1.0, rot=None, k=0.0, glow=False):
        m = mul(self.m, rot) if rot else (self.m if self.m is not ONE else None)
        return self._add(3, self.P(x, y, z), (r, r, d), c, k, min(e, d), m=m, far=math.hypot(r, d), glow=glow)

    def ring3(self, x, y, z, r, thick, c, rot=None, k=0.0):
        m = mul(self.m, rot) if rot else (self.m if self.m is not ONE else None)
        return self._add(5, self.P(x, y, z), (r, r, thick), c, k, m=m, far=r + thick)

    def plate(self, x, y, z, pts, d, c, e=.6, rot=None, k=0.0, fuzz=None, glow=False):
        """pts: yerel duzlemde cokgen, d: yari kalinlik."""
        m = mul(self.m, rot) if rot else (self.m if self.m is not ONE else None)
        return self._add(4, self.P(x, y, z), (0, 0, d), c, k, min(e, d), m=m, far=max(math.hypot(*p) for p in pts) + d, pts=pts, fuzz=fuzz, glow=glow)

    # ------------------------------------------------------------ dokum
    def bake(self, shade=True, ao=.34, dither=.10, lines=2.2, lift=0.0):
        """Biriken parcalari acik katmana doker."""
        parts, self.parts = self.parts, []
        if not parts: return self
        ox, oy = self.w / 2, self.h / 2
        depth = {}
        tile = 6
        L = LIGHT
        for ty in range(0, self.h, tile):
            for tx in range(0, self.w, tile):
                mx, my = tx + tile / 2 - ox, ty + tile / 2 - oy
                near = [p for p in parts if (p.cx - mx) ** 2 + (p.cy - my) ** 2 < (p.far + tile) ** 2]
                if not near: continue
                near.sort(key=lambda p: p.g)
                top = max(p.cz + p.far for p in near)
                low = min(p.cz - p.far for p in near)
                for py in range(ty, min(self.h, ty + tile)):
                    for px in range(tx, min(self.w, tx + tile)):
                        x, y, z = px + .5 - ox, py + .5 - oy, top + .5
                        hit = None
                        for _ in range(60):
                            d, who = field3(near, x, y, z)
                            if d < .09: hit = who; break
                            z -= d * .92 if d > .14 else .13
                            if z < low: break
                        if hit is None: continue
                        e = .55
                        nx = field3(near, x + e, y, z)[0] - field3(near, x - e, y, z)[0]
                        ny = field3(near, x, y + e, z)[0] - field3(near, x, y - e, z)[0]
                        nz = field3(near, x, y, z + e)[0] - field3(near, x, y, z - e)[0]
                        if hit.fuzz:
                            amp, size = hit.fuzz
                            u, v = x / size, (y + z * .5) / size
                            q = noise(u, v, 7)
                            nx += (noise(u + .35, v, 7) - q) * amp; ny += (noise(u, v + .35, 7) - q) * amp
                        size = math.sqrt(nx * nx + ny * ny + nz * nz) or 1
                        nx /= size; ny /= size; nz /= size
                        if nz < 0: nz = 0.02
                        light = nx * L[0] + ny * L[1] + nz * L[2]
                        if ao:
                            near_ = field3(parts, x + nx * 3.2, y + ny * 3.2, z + nz * 3.2)[0]
                            light -= ao * max(0.0, 1 - near_ / 3.2)
                        if shade and light > -.1:
                            t = 1.6
                            for _ in range(14):
                                d = field3(parts, x + nx + L[0] * t, y + ny + L[1] * t, z + nz + L[2] * t)[0]
                                if d < .12: light = min(light * .35 - .12, .30); break
                                t += max(d, .8)
                                if t > 46: break
                        if dither: light += (BAYER[py % 4][px % 4] / 15 - .5) * dither
                        c = hit.c
                        if callable(c): c = c(*self._local(hit, x, y, z))
                        self.cur[px, py] = (c, light + lift)
                        self.nc[px, py] = (nx, ny, nz)
                        if hit.glow: self.ec.add((px, py)); self.cur[px, py] = (c, None)
                        else: self.ec.discard((px, py))
                        depth[px, py] = (z, hit.g)
        if lines:
            # Onde duran parcanin arkasinda kalan piksel murekkeple kararir.
            for (px, py), (z, g) in depth.items():
                for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    o = depth.get((px + i, py + j))
                    if o and o[0] > z + lines and (px, py) not in self.ec:
                        self.dim[px, py] = .72 if o[1] != g else .4
                        break
        return self

    @staticmethod
    def _local(p, x, y, z):
        x -= p.a[0]; y -= p.a[1]; z -= p.a[2]
        m = p.m
        if m is None: return x, y, z
        return m[0][0] * x + m[1][0] * y + m[2][0] * z, m[0][1] * x + m[1][1] * y + m[2][1] * z, m[0][2] * x + m[1][2] * y + m[2][2] * z

    def fur(self, flow, count, long_=(4, 9), seed=1, power=1, only=None):
        """Acik katmana kisa firca darbeleri: flow(x, y) -> yon acisi. Tonu alttakinden alir."""
        spots = [q for q, (c, d) in self.cur.items() if d is not None and (only is None or rgb(c) in only)]
        if not spots: return self
        spots.sort()
        old = dict(self.cur)
        for i in range(count):
            x, y = spots[int(hashed(i, 3, seed) * len(spots)) % len(spots)]
            c, d = old[x, y]
            a = flow(x - self.w / 2, y - self.h / 2) + (hashed(i, 5, seed) - .5) * .5
            d += (hashed(i, 9, seed) - .5) * .55 * power
            n = long_[0] + int(hashed(i, 7, seed) * (long_[1] - long_[0]))
            for k in range(n):
                spot = (int(x + math.cos(a) * k), int(y + math.sin(a) * k))
                if spot in old and old[spot][1] is not None and abs(old[spot][1] - old[x, y][1]) < .5: self.cur[spot] = (old[spot][0], d)
        return self

    def lamp(self, c=None):
        """Acik katmandaki duz boya karanlikta da parlar."""
        for spot, (old, d) in self.cur.items():
            if d is None: self.ec.add(spot)
        return self

    def cut(self, outline=True, shadow=True):
        cur, nc, base = self.cur, self.nc, self.base
        if shadow:
            for (x, y) in cur:
                for k, (i, j) in ((.66, (1, 1)), (.66, (0, 2)), (.80, (1, 3))):
                    spot = (x + i, y + j)
                    if spot in base and spot not in cur and not base[spot][1]:
                        base[spot] = (tuple(int(v * k) for v in base[spot][0]), True)
        rim = self.rim
        for spot, (c, d) in cur.items():
            if d is None: tint = rgb(c)
            else:
                tint = ramp(c)[tone(d)]
                n = nc.get(spot) or FLAT
                # Sag arkadan gelen soguk isik kenari yalar.
                edge = (n[0] * .86 + n[1] * .18) * (1 - n[2]) * 1.5
                if edge > .52: tint = mix(tint, rim, self.power * (1 if edge > .74 else .55))
                if spot in self.dim: tint = mix(tint, mix(ramp(c)[0], INK, .5), self.dim[spot])
            base[spot] = (tint, False)
            if d is not None or spot not in self.nb: self.nb[spot] = nc.get(spot) or FLAT
            if spot in self.ec: self.em[spot] = tint
            else: self.em.pop(spot, None)
        if outline:
            for (x, y), (c, d) in cur.items():
                for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    spot = (x + i, y + j)
                    if spot not in cur and 0 <= spot[0] < self.w and 0 <= spot[1] < self.h:
                        base[spot] = (mix(ramp(c)[0], INK, .55 if d is not None else .8), True)
                        self.em.pop(spot, None)
                        self.nb.setdefault(spot, FLAT)
        self.cur, self.nc, self.ec, self.dim = {}, {}, set(), {}
        for spot in base: base[spot] = (base[spot][0], False)
        return self

    def shift(self, k, c):
        """Bitmis resmi bir renge calar."""
        for spot, (old, d) in list(self.base.items()): self.base[spot] = (mix(old, c, k), d)
        return self

    def pages(self, rim=False, border=True):
        """(renk, yuzey, isilti) resimleri."""
        body = super().finish(rim, border)
        flat = Image.new("RGBA", (self.w, self.h), (128, 128, 255, 0))
        px, bp = flat.load(), body.load()
        for y in range(self.h):
            for x in range(self.w):
                if bp[x, y][3]:
                    n = self.nb.get((x, y), FLAT)
                    px[x, y] = (int(127.5 + n[0] * 127), int(127.5 - n[1] * 127), int(127.5 + n[2] * 127), 255)
        lamp = None
        if self.em:
            lamp = Image.new("RGBA", (self.w, self.h))
            lp = lamp.load()
            for (x, y), c in self.em.items(): lp[x, y] = rgb(c) + (255,)
        return body, flat, lamp


def field3(parts, x, y, z):
    """Sahnenin uzakligi ve en yakin parca. Ayni gruptakiler k ile kaynasir."""
    best, who = 1e9, None
    g, gd, gw, gn = None, 1e9, None, 1e9
    for p in parts:
        v = p.dist(x, y, z)
        if p.g != g:
            if gd < best: best, who = gd, gw
            g, gd, gw, gn = p.g, v, p, v
            continue
        if v < gn: gn, gw = v, p
        k = p.k
        if k:
            h = k - abs(gd - v)
            gd = min(gd, v) - (h * h / k * .25 if h > 0 else 0)
        elif v < gd: gd = v
    if gd < best: best, who = gd, gw
    return best, who


def knee(hip, foot, l1, l2, side=1):
    """Iki kemikli bacak: diz nerede kirilir."""
    dx, dy = foot[0] - hip[0], foot[1] - hip[1]
    far = min(math.hypot(dx, dy), l1 + l2 - .01)
    a = math.acos(max(-1, min(1, (l1 * l1 + far * far - l2 * l2) / (2 * l1 * far)))) if far > .1 else 1.2
    base = math.atan2(dy, dx)
    return hip[0] + math.cos(base - a * side) * l1, hip[1] + math.sin(base - a * side) * l1


# ================================================================ AVCI DISKET
DISK, DISK2, STEEL3, BAG, CORD, BAND, BOOT, GLOVE3 = "3f6fe0", "2c4aa8", "b9c3dc", "3a3450", "f4c23a", "e0423a", "5a3a34", "ece6f4"


def disket_kare(s, ox, oy, lean=0.0, yaw=.62, roll=0.0, squint=.0, look=0.0, eyes="ffb52e", visor=0.0):
    """Govde: 3.5 inc disket. Metal surgu inmis, sovalye siperligi olmus: ortasi sirtli, cenesi sivri."""
    m = mul(turn3(0, 0, lean + roll), turn3(yaw, .04))
    s.at((ox, oy, 0), m).fresh()
    s.brick(0, 0, 0, 16, 17, 3.6, DISK, 2.2)
    s.fresh().brick(12.6, 13.4, 3.4, 1.6, 1.8, .8, "24367c", .3)
    # Etiket: ustu cizilmis 1.44, altina elle MB yazilmis
    s.fresh().brick(0, 11.0, 4.0, 10.8, 5.0, .7, "f1e6cc", .4)
    # Siperlik: iki egik levha ortada birlesir
    for side in (-1, 1):
        s.fresh().plate(side * .2, -4.6 + visor, 4.9, [(0, -8.4), (side * 13.6, -8.4), (side * 14.2, 2.4), (side * 9.5, 7.2), (0, 11.2)], 1.5, STEEL3, .9, turn3(side * .22, .05))
    s.fresh().bone((0, -13 + visor, 6.4), (0, 6.2 + visor, 6.8), "e4eafa", 1.1, .7)
    for side in (-1, 1): s.fresh().disc3(side * 14.2, -6 + visor, 5.0, 2.3, 1.2, CORD, .6)
    s.bake().cut()
    # Goz yarigi: catik iki kor
    for u, inner, outer in ((-1, -3.4, -11.6), (1, 3.4, 11.8)):
        pts = [s.P(inner, -3.2 + visor, 7.0)[:2], s.P(outer, -6.4 + visor, 6.0)[:2], s.P(outer, -1.8 + visor, 6.0)[:2], s.P(inner, -.2 + visor, 7.0)[:2]]
        s.fp(pts, "120c1c")
    s.flat()
    for u, wide in ((-7.2, 4), (7.6, 5)):
        x, y, _ = s.P(u + look, -3.4 + visor, 6.4)
        if squint >= 1: s.fr(x - wide / 2, y, wide, 1, eyes); continue
        s.fr(x - wide / 2, y - 1, wide, 3 - round(squint), eyes).fr(x - wide / 2 + 1, y - 1, wide - 2, 2 - round(squint), "fff4c0")
    s.lamp().flat()
    x, y, _ = s.P(5.2, 3.6 + visor, 6.6); s.fl(x, y, x + 3, y - 2, "7d86a4").flat()
    a, b, _ = s.P(-8, 9.4, 5); c, d, _ = s.P(1, 9.4, 5); s.fl(a, b, c, d, "c4401f", 1)
    a, b, _ = s.P(-6, 13, 5); c, d, _ = s.P(7, 13, 5); s.fl(a, b, c, d, "a99a80")
    return s.flat()

def pelerin(s, x, y, reach, drop, flap, tail=6, c=BAG, seed=0):
    """Cop posetinden pelerin: yirtik etekli, kivrimli."""
    n = 9
    low = []
    for i in range(n + 1):
        t = i / n
        wave = math.sin(flap + t * 4.2) * 3.2 * (.3 + t)
        px = x - reach * t + wave * .35
        py = y + 4 + drop * (1 - t * .42) + wave * .5 + (3.4 if i % 2 else -2.6) * (1 if 0 < i < n else 0)
        low.append((px, py))
    top = [(x + 6, y - 5), (x - 3, y - 7), (x - reach * .5, y - 3 + math.sin(flap + 1.8) * 2 + drop * .05), (x - reach * .92, y + drop * .16 + math.sin(flap + 3.6) * 3)]
    if drop < 0:
        # Duserken poset parasut gibi acilir
        top = [(x + 7, y + 6), (x - 2, y + 9), (x - reach * .55, y + 2), (x - reach * .95, y - 9)]
        low = [(x + 4 - (reach + 2) * i / n, y - 6 + drop * (.35 + .85 * i / n) + (3 if i % 2 else -2) + math.sin(flap + i) * 1.4) for i in range(n + 1)]
    s.poly(top + low[::-1], c, 1.5)
    # Plastik kivrimlari
    for spot, (old, d) in list(s.cur.items()):
        u, v = spot[0] - s.w / 2 - x, spot[1] - s.h / 2 - y
        a = math.atan2(v + 10, -u + 8) * 9 + flap * .5
        fold = math.sin(a) * .5
        n_ = (math.cos(a) * .55, -.2, .8)
        s.cur[spot] = (old, .12 + fold + (.3 if math.sin(a) > .93 else 0) - v * .006)
        s.nc[spot] = n_
    s.cut()
    # Buzgu ipi
    s.chain([(x + 8, y - 5, 8), (x + 1, y - 2.5, 9), (x - 6, y - 5, 5)], CORD, 1.3).bake(ao=0).cut()
    return s


def kurdele(s, x, y, flap, back=1.0, size=1.0):
    """Alin bandinin iki ucu."""
    for k, (dy, long_) in enumerate(((0, 15), (3, 11))):
        pts = []
        for i in range(5):
            t = i / 4
            pts.append((x - (long_ * back) * size * t, y + dy + math.sin(flap + t * 3 + k) * 2.6 * t + (1 - back) * 10 * t, -2 - k))
        s.fresh().chain(pts, BAND, 2.0, 1.2)
    return s.bake(ao=0).cut()


def bacak(s, hx, hy, fx, fy, toe=0.0, back=False, side=1):
    kx, ky = knee((hx, hy), (fx, fy - 3), 7.4, 7.4, side)
    z = -4 if back else 3
    c = "26397e" if back else "3152b4"
    s.fresh().bone((hx, hy, z), (kx, ky, z), c, 2.7, 2.4).bone((kx, ky, z), (fx, fy - 3, z), c, 2.4, 2.0)
    b = "43291f" if back else BOOT
    ca, sa = math.cos(toe), math.sin(toe)
    s.fresh().bone((fx - 1, fy - 3.4, z), (fx + 3.6 * ca, fy - 1.6 + 3.6 * sa, z), b, 3.0, 2.3, 2).bone((fx, fy - 6, z), (fx, fy - 4, z), "8a5a44" if not back else "5a3a30", 2.9)
    return s


DISKET = ["bekle"] * 4 + ["kos"] * 8 + ["cik", "in"] + ["merdiven"] * 4 + ["kes"] * 4 + ["yara", "kon", "kopya", "kopya"]


def disket(f):
    """0-3 bekler, 4-11 kosar, 12 ziplar, 13 duser, 14-17 merdiven, 18-21 keser, 22 yara, 23 yere konar, 24-25 kopyalar."""
    s = Lab3(112, 104)
    s.power = .62
    mode = DISKET[f]
    G = 44
    if mode == "bekle":
        k = f; b = (0, .8, 1.4, .8)[k]
        s = _disket(s, 1, 10 + b, 0, .05 * k, 20, 32, k * 1.57, [(-6, 26 + b * .5, -7, G), (5, 26 + b * .5, 7, G)], back=.55)
    elif mode == "kos":
        k = f - 4; a = k / 8 * math.tau
        b = -abs(math.sin(a)) * 3.2 + 1
        legs3 = []
        for off in (math.pi, 0):
            q = a + off
            fx = 2 + math.cos(q) * 13
            up = max(0, -math.sin(q)) * 11
            legs3.append((0 + (2 if off == 0 else -2), 25 + b, fx, G - up, .5 if up > 5 else -.2 if math.cos(q) > .6 else 0))
        s = _disket(s, 4, 9 + b, .20, 0, 34, 17, a * 2, legs3, back=1.15)
    elif mode == "cik":
        s = _disket(s, 3, 6, .12, 0, 20, 40, 1.0, [(-4, 22, -9, G - 6, .7), (5, 22, 8, G - 13, .3)], back=.5)
    elif mode == "in":
        s = _disket(s, 2, 8, -.08, 0, 30, -16, 2.2, [(-5, 24, -10, G - 3, .4), (4, 24, 9, G - 6, -.3)], back=.9)
    elif mode == "merdiven":
        k = f - 14; a = k / 4 * math.tau
        s = _ladder(s, a, G)
    elif mode == "kes":
        k = f - 18
        lean, ox = ((-.24, -3), (.30, 6), (.36, 8), (.14, 4))[k]
        s = _disket(s, ox, 11, lean, 0, (16, 38, 40, 28)[k], (30, 12, 16, 26)[k], k * 1.9, [(-6 + ox * .5, 27, -13 + (k == 0) * 4, G, 0), (5 + ox * .5, 27, 13 - (k == 0) * 5, G, 0)], back=(.4, 1.3, 1.2, .8)[k], squint=.6)
    elif mode == "yara":
        s = _disket(s, -5, 10, -.42, 0, 12, 34, 4.0, [(-4, 25, 3, G - 2, -.5), (2, 25, 13, G - 7, -.6)], back=-.4, squint=1, eyes="ff5a4a")
    elif mode == "kon":
        s = _disket(s, 2, 18, .10, 0, 30, 18, .5, [(-7, 32, -12, G, 0), (6, 32, 11, G, 0)], back=.9)
    else:
        k = f - 24
        s = _disket(s, 2, 9 - k, -.06, 0, 22, 32, k * 2.0, [(-6, 26, -7, G, 0), (5, 26, 8, G, 0)], back=.6, eyes="7af0ff")
    return s


def _disket(s, x, y, lean, look, reach, drop, flap, legs3, back=1.0, squint=0.0, eyes="ffb52e"):
    legs3 = [tuple(v) + (0,) * (5 - len(v)) for v in legs3]
    neck = (x - 9 + lean * 10, y - 9)
    pelerin(s, neck[0], neck[1], reach, drop + 4, flap)
    bacak(s, *legs3[0], back=True).bake(shade=False).cut()
    bacak(s, *legs3[1]).bake(shade=False).cut()
    kurdele(s, x - 13 + lean * 14, y - 12 + lean * -2, flap, back)
    disket_kare(s, x, y, lean, look=look * 0, squint=squint, eyes=eyes)
    # Alin bandi
    m = s.m
    s.fresh().brick(0, -14.6, .2, 16.7, 1.5, 4.5, BAND, .8).egg(-16.6, -14.4, 0, 2.6, 2.6, 2.6, BAND).bake(ao=0).cut()
    for i in range(4):
        a, b, _ = s.P(-9 + i * 6.6, -14.6, 5.4); s.fr(a, b - .5, 1, 1, "ffe0c8")
    s.flat()
    return s.at()


def _ladder(s, a, G):
    """Arkasi donuk tirmanir: pelerin gorunur, eller basamakta."""
    k = math.sin(a) * 5
    for side, q in ((-1, k), (1, -k)):
        s.fresh().bone((side * 5, 24, 0), (side * 6.5, 32 + q, 3), "3152b4", 2.7, 2.3).bone((side * 6.5, 32 + q, 3), (side * 6, 39 + q, 0), "3152b4", 2.3, 2)
        s.fresh().egg(side * 6, 41 + q, 1, 3.4, 2.6, 4, BOOT)
    s.bake().cut()
    s.at((0, 8, 0), turn3(math.pi + .15 * math.sin(a), 0, .04 * math.sin(a))).fresh().brick(0, 0, 0, 16, 17, 3.6, DISK, 2.2).bake().cut().at()
    s.fresh().brick(0, -7.6, 1, 16.6, 1.9, 4.6, BAND, .8).bake(ao=0).cut()
    pts = [(-15, -4), (15, -4), (19 + math.sin(a) * 2, 27), (13, 23), (9, 31), (4, 25), (-1, 32), (-6, 25), (-11, 30), (-14, 24), (-19 + math.sin(a) * 2, 28)]
    s.poly([(x, y) for x, y in pts], BAG, 1.5)
    for spot, (old, d) in list(s.cur.items()):
        u, v = spot[0] - s.w / 2, spot[1] - s.h / 2
        q = u * (.62 - v * .006) + math.sin(a) * .6
        s.cur[spot] = (old, .10 + math.sin(q) * .5 - v * .004); s.nc[spot] = (math.cos(q) * .55, -.2, .8)
    s.cut()
    s.chain([(-15, -3.5, 6), (0, -1, 8), (15, -3.5, 6)], CORD, 1.3).bake(ao=0).cut()
    for side, q in ((-1, -k), (1, k)):
        s.fresh().bone((side * 17, -2, 4), (side * 15, -14 + q, 4), "3152b4", 2.4, 2.2).bake(shade=False).cut()
        s.fresh().egg(side * 14, -17 + q, 5, 4.2, 4, 4, GLOVE3).bake().cut()
    return s


def disket_el(f):
    """Uzay eldiveni gibi bos gezen el: 0 kabza tutar, 1 acik, 2 isaret eder."""
    s = Lab3(24, 24)
    if f == 0:
        s.fresh().egg(0, 0, 0, 5, 4.6, 4.4, GLOVE3, 1.5)
        for i in range(4): s.bone((1 + i * .3, -3.6 + i * 2.3, 2.6), (4.6, -3.4 + i * 2.2, 2), GLOVE3, 1.5, 1.4, .4)
    elif f == 1:
        s.fresh().egg(-1, 1, 0, 4.6, 4.4, 3.4, GLOVE3, 1.5)
        for i in range(5):
            a = -2.4 + i * .52; s.bone((math.cos(a) * 3, 1 + math.sin(a) * 3, 0), (math.cos(a) * 8, 1 + math.sin(a) * 8, 1), GLOVE3, 1.7, 1.5, .8)
    else:
        s.fresh().egg(-2, 0, 0, 4.8, 4.4, 4, GLOVE3, 1.5).bone((1, -1, 1), (8.6, -2, 1), GLOVE3, 1.8, 1.5, .8)
        for i in range(3): s.bone((-1, 1 + i * 1.2, 2.4), (2.4, 1.2 + i * 1.4, 2.6), GLOVE3, 1.5, 1.4, .4)
    s.bake().cut()
    s.fresh().ring3(-4.4, .5, 0, 3.2, 1.3, BAND, turn3(1.3)).bake(ao=0).cut()
    return s


def disket_bicak(f):
    """Imlec okundan bicak; saga bakar. 0 duz, 1 parlar, 2 kural yuklu."""
    s = Lab3(76, 40)
    c = ("f4f6ff", "ffffff", "bff6ff")[f]
    s.fresh().bone((-30, 0, 0), (-14, 0, 0), "6a4334", 2.3, 2.3)
    for i in range(4): s.fresh().ring3(-28 + i * 4, 0, 0, 2.5, 1.0, BAND if i % 2 else "a33028", turn3(1.45))
    s.fresh().egg(-32, 0, 0, 3, 3, 3, CORD)
    # Ok ucu: imlecin kendisi
    s.fresh().plate(0, 0, 0, [(-15, -3), (-13, -13), (32, 0), (-13, 13), (-15, 3), (-9, 0)], 2.2, c, 1.4)
    s.bake(ao=.2).cut()
    s.fl(-6, 0, 26, 0, "9fb0d8").flat()
    s.fl(-8, -6.6, 18, -2.6, "ffffff").flat()
    s.fr(4, 3, 2, 3, "8c96b8").fr(14, 2, 2, 2, "8c96b8").flat()
    if f == 2: s.glow(4, 0, 30, "6fe6ff", .4)
    return s


# ================================================================ KISAYOL OTLAGI
WOOL, SKIN3, ICON = "f2eefc", "e9b48a", "4f9be8"


def rozet(s, x, y, z, k=1.0, rot=None):
    """Kisayol oku: beyaz karede kivrik mavi ok. Kisayolun kimligidir."""
    s.fresh().brick(x, y, z, 5.4 * k, 5.4 * k, 1.0, "ffffff", .6, rot)
    return s


def rozet_oku(s, x, y, k=1.0, c="2456c8"):
    s.fl(x - 3 * k, y + 3 * k, x - 1 * k, y - 1 * k, c, 2).fl(x - 1 * k, y - 1 * k, x + 2 * k, y - 1 * k, c, 2)
    return s.fp([(x + 1 * k, y - 4 * k), (x + 4.6 * k, y - .6 * k), (x + 1 * k, y + 2.4 * k)], c).flat()


def koyun(f, wool=WOOL, tile=ICON, gold=False):
    """Kisayol Koyunu: masaustunde otlar, bes bacagi var, nereye gittigini bilmez."""
    s = Lab3(72, 64)
    a = f / 6 * math.tau if f < 6 else .6
    hop = -abs(math.sin(a)) * 4 if f < 6 else -3
    G = 27
    for i, x in enumerate((-13, -7, -1, 5, 11)):
        q = a + i * 1.9
        up = max(0, math.sin(q)) * 5 if f < 6 else (i % 2) * 4
        s.fresh().bone((x, 12 + hop, (-5 if i % 2 else 4)), (x + math.cos(q) * 3, G - 2 - up, (-5 if i % 2 else 4)), SKIN3, 1.9, 1.7).egg(x + math.cos(q) * 3 + .8, G - 1.4 - up, (-5 if i % 2 else 4), 2.9, 2.0, 2.8, "4a3a52")
    s.bake(shade=False).cut()
    s.fresh()
    puffs = [(0, 2, 0, 14, 11, 10), (-11, 0, 1, 8, 8, 8), (9, -2, 0, 8, 8, 8), (-5, -7, 1, 8, 7, 8), (4, -8, 0, 8, 6.5, 8), (-14, 6, 3, 6, 6, 6), (1, 8, 5, 10, 6, 7), (-7, 6, 7, 7, 6, 6)]
    for i, (x, y, z, rx, ry, rz) in enumerate(puffs): s.egg(x, y + hop + math.sin(a + i) * .5, z, rx, ry, rz, wool, 2.6)
    s.bake(ao=.5, dither=.16).cut()
    # Kuyruk
    s.fresh().egg(-19, 1 + hop, 0, 3.6, 3.4, 3.4, wool).bake().cut()
    # Yuz: kopmus bir masaustu simgesi
    hy = -3 + hop * .7 + (2 if f in (1, 4) else 0)
    m = turn3(.5, .05, .10 * math.sin(a))
    s.at((16, hy, 8), m).fresh().brick(0, 0, 0, 8.6, 9.4, 3.4, tile, 2.4)
    s.fresh().egg(-10, -4, -1, 5, 2.4, 1.6, SKIN3, rot=turn3(0, 0, .5)).egg(10, -4, -1, 5, 2.4, 1.6, SKIN3, rot=turn3(0, 0, -.5))
    s.fresh().egg(0, 5.4, 3.4, 6.2, 4.2, 2.6, "f7cdb0")
    s.fresh().egg(-2, -10, 0, 4.4, 3.4, 4, wool, 1.4).egg(3, -10.4, 1, 3.8, 3, 3.4, wool, 1.4)
    s.bake().cut()
    x1, y1, _ = s.P(-4.4, -2, 4); x2, y2, _ = s.P(4.6, -2.4, 4); mx, my, _ = s.P(0, 6, 6)
    if f == 6:
        dead(s, x1, y1, 2); dead(s, x2, y2, 2); s.flat(); cry(s, mx, my, 3.4, 3); s.flat()
    else:
        eye(s, x1, y1, 3.0, (-.6, .4), "3f9a6a"); eye(s, x2, y2, 3.6, (.7, -.2), "8a5ad0"); s.flat()
        s.fr(mx - 3, my - 1, 1, 1, "8a4a3a").fr(mx + 2, my - 1, 1, 1, "8a4a3a").fr(mx - 2, my + 1.4, 5, 1, "7a3a34").fr(mx + 1, my + 2.4, 2, 2, "ffffff").flat()
    s.at()
    rozet(s, -9, 6 + hop, 12.5, .95, turn3(-.2, -.1)).bake(ao=0).cut(); rozet_oku(s, -9.4, 6 + hop, .95)
    if gold: s.glow(0, 0, 32, "ffd84a", .30)
    return s


def inek(f):
    """Klasor Inegi: icinde 4.812 dosya var, hepsi 'Yeni Metin Belgesi'."""
    s = Lab3(104, 84)
    a = f / 6 * math.tau if f < 6 else .4
    b = -abs(math.sin(a)) * 1.6
    G = 36
    for i, (x, z) in enumerate(((-24, -6), (-18, 7), (12, -6), (18, 7))):
        q = a + (0, math.pi, math.pi, 0)[i]
        up = max(0, math.sin(q)) * 4 if f < 6 else 0
        s.fresh().bone((x, 14 + b, z), (x + math.cos(q) * 4, G - 5 - up, z), "f4c84a", 4.0, 3.2).egg(x + math.cos(q) * 4 + 1, G - 3 - up, z, 4.6, 3.4, 4, "4a3a3a")
    s.bake(shade=False).cut()
    s.fresh().bone((-31, -8 + b, 0), (-38, 2 + b + math.sin(a) * 3, 0), "f4c84a", 1.6).bone((-38, 2 + b + math.sin(a) * 3, 0), (-37, 10 + b, 0), "f4c84a", 1.4).egg(-37, 13 + b, 0, 3, 4.4, 3, "3a2a34").bake().cut()

    def spots(x, y, z):
        return "3a2f3e" if noise(x / 9 + 3.2, (y + z * .6) / 8 + 1.7, 5) > .60 else "f7c93e"
    s.at((-3, 0 + b, 0), turn3(-.26, .07)).fresh()
    s.brick(0, 1, -3, 27, 15.5, 9, spots, 2.4)
    s.fresh().brick(-13, -16.4, -8, 11, 3.6, 3, "e0a92e", 1.6)
    s.fresh().brick(3, -14, 1, 23, 4, 3.2, "f7f2e4", .5, turn3(0, 0, -.03))
    s.fresh().brick(0, 3, 6.6, 27.4, 13.8, 1.6, spots, 1.4, turn3(0, -.10))
    s.bake().cut()
    s.fresh().egg(-10, 18, 2, 8, 5, 6, "f0a0b0")
    for x in (-14, -10, -6): s.bone((x, 21, 4), (x, 25, 4), "e07a92", 1.5, 1.2)
    s.bake().cut()
    s.at((31, -6 + b * 1.4 + (3 if f in (2, 3) else 0), 6), turn3(.45, .08, .04 * math.sin(a))).fresh()
    s.brick(0, -2, 0, 9.4, 10, 7, "f7c93e", 3).fresh().egg(1, 8, 4, 10, 6.4, 6, "f7cdb8", 1)
    s.fresh().egg(-13, -6, 0, 6, 3, 2.4, "e0a92e", rot=turn3(0, 0, .3)).egg(13, -6, 0, 6, 3, 2.4, "e0a92e", rot=turn3(0, 0, -.3))
    # Boynuzlar USB fisidir
    for side in (-1, 1): s.fresh().bone((side * 7, -11, 0), (side * 10, -16, 0), "5a5470", 2.4).brick(side * 11.4, -19, 0, 2.6, 3.2, 1.6, "d6dcec", .4, turn3(0, 0, side * .4))
    s.bake().cut()
    x1, y1, _ = s.P(-5, -4, 7); x2, y2, _ = s.P(5.4, -4, 7); mx, my, _ = s.P(1, 9, 10)
    if f == 6: dead(s, x1, y1, 2.6); dead(s, x2, y2, 2.6); s.flat(); cry(s, mx, my, 5, 3.4); s.flat()
    else:
        eye(s, x1, y1, 4, (.2, .5), "7a5230", .34, "f7c93e"); eye(s, x2, y2, 4, (-.4, .5), "7a5230", .34, "f7c93e"); s.flat()
        s.fe(mx - 4, my - 2.4, 1.6, 1.2, "8a4a4a").fe(mx + 4, my - 2.4, 1.6, 1.2, "8a4a4a").flat()
        chew = (0, 1, 2, 1, 0, -1)[f]
        s.fr(mx - 4 + chew, my + 2, 9, 1, "7a3a34").fl(mx + 5 + chew, my + 2, mx + 11 + chew, my - 1, "6fae4a").fr(mx + 10 + chew, my - 3, 3, 3, "ff7aa8").flat()
    s.at()
    rozet(s, -20, 9 + b, 15, 1.2, turn3(-.26)).bake(ao=0).cut(); rozet_oku(s, -20.4, 9 + b, 1.2)
    return s


# ================================================================ PENCERE BAHCESI
def _kitle(s, x, y, w, h, bar, body, yaw=0.0, roll=0.0):
    """Pencere govdesi: baslik cubugu onde, kenari pahli."""
    s.at((x, y, 0), turn3(yaw, .06, roll)).fresh().brick(0, 0, 0, w, h, 3.2, "cfd4e6", 1.4)
    s.fresh().brick(0, -h + 6.2, 2.4, w - 2.2, 4.6, 1.6, bar, .7)
    s.fresh().brick(0, 5, 2.4, w - 2.6, h - 8.4, 1.4, body, .8)
    return s.bake().cut()


POPS = {"tebrik": ("f0a51e", "fff0b0", "TEBRİKLER!"), "yalniz": ("e0528e", "ffd6e6", "YALNIZ SLOP"), "virus": ("d8362e", "ffe2d6", "37 VİRÜS!!")}


def pencere(f, kind):
    """Acilir pencere cicegi. 0-1 bekler, 2 kizdi, 3 darbe."""
    bar, body, title = POPS[kind]
    s = Lab3(104, 88)
    r = (0, .04, -.05, .10)[f]
    _kitle(s, 0, 0, 44, 34, bar, body, .16, r)
    x, y, _ = s.P(-6, -27, 5); s.text(x, y - 3, title, "ffffff").flat()
    ex, ey, _ = s.P(0, 0, 5)
    if kind == "tebrik":
        if f == 3: dead(s, ex - 13, ey, 5); dead(s, ex + 13, ey, 5); s.flat(); cry(s, ex, ey + 14, 8, 6)
        else:
            eye(s, ex - 13, ey, 8, (.3, .1), "e08a1e"); eye(s, ex + 13, ey, 6.4, (-.5, .2), "e08a1e"); s.flat()
            maw(s, ex, ey + 15, 17, 5, 5, 3, f == 2, "f0a51e")
        s.flat()
        for i in range(9): s.fr(-38 + i * 9.4, 27 - (i * 7) % 5, 2, 2, ("e0528e", "4a86d8", "63b84e")[i % 3])
        s.flat()
    elif kind == "yalniz":
        if f == 3: dead(s, ex - 12, ey, 5); dead(s, ex + 12, ey, 5); s.flat(); cry(s, ex, ey + 14, 6, 6)
        else:
            for u in (-13, 13):
                eye(s, ex + u, ey, 7, (0, .3) if f < 2 else (0, -.5), "b04ad0", .30 if f < 2 else 0, body)
                for k in (-1, 0, 1): s.fl(ex + u + k * 4, ey - 7, ex + u + k * 7, ey - 11, INK)
            s.flat()
            s.ball(ex - 4.4, ey + 14, 5.4, 3.4, "e0325e").ball(ex + 4.4, ey + 14, 5.4, 3.4, "e0325e").ball(ex, ey + 17, 7.6, 3, "e0325e").cut().fr(ex - 8, ey + 15, 17, 1, "7a1030")
            s.fe(ex - 24, ey + 8, 5, 3, "ff9ac0").fe(ex + 24, ey + 8, 5, 3, "ff9ac0")
        s.flat()
    else:
        s.fp([(ex, ey - 15), (ex + 18, ey + 14), (ex - 18, ey + 14)], INK).fp([(ex, ey - 11), (ex + 14, ey + 12), (ex - 14, ey + 12)], "f7c331").flat()
        if f == 3: dead(s, ex - 5, ey + 3, 2.4); dead(s, ex + 5, ey + 3, 2.4)
        else: eye(s, ex - 5, ey + 3, 3.6, (0, .4), "d8362e"); eye(s, ex + 5, ey + 3, 3.6, (0, .4), "d8362e")
        s.flat(); s.fr(ex - 5, ey + 9, 11, 2, INK).flat()
        for u in (-31, 31): s.fr(ex + u - 2, ey - 8, 4, 13, "d8362e").fr(ex + u - 2, ey + 8, 4, 4, "d8362e")
        s.flat()
    if f == 2:
        for side in (-1, 1): s.fl(ex + side * 20, ey - 13, ex + side * 7, ey - 7, INK, 3)
        s.flat(); s.glow(0, 0, 50, bar, .3)
    return s.at()


def carpi(f):
    """Kapat dugmesi: kacar. 0 sakin, 1 isirilmis gibi."""
    s = Lab3(26, 26)
    s.at((0, 0, 0), turn3(.1, .1, .1 * f)).fresh().brick(0, 0, 0, 9, 9, 3, ("e2483d", "ff8a6a")[f], 1.8).bake().cut()
    s.fl(-4, -4, 4, 4, "ffffff", 2).fl(4, -4, -4, 4, "ffffff", 2).lamp().flat()
    return s.at()


def saksi(f):
    """Cerez saksisi: topragi kirinti."""
    s = Lab3(48, 46)
    s.fresh().bone((0, 4, 0), (0, 15, 0), "c4633a", 14, 10).fresh().disc3(0, -2, 0, 16.4, 3.2, "d8764a", 1.4, turn3(0, math.pi / 2 - .22))
    s.bake().cut()
    s.fe(0, -4.6, 13.4, 3.6, "4a2e22").flat()
    for i in range(8): s.ball(-10 + i * 2.9, -5 + (i * 5) % 3, 2, 1.5, ("a8693c", "c98a4e")[i % 2])
    s.cut()
    if f == 0: eye(s, -5, 9, 3, (.3, -.4), "3f9a6a"); eye(s, 5, 9, 3, (.3, -.4), "3f9a6a")
    else: s.fr(-7, 9, 5, 1, INK).fr(3, 9, 5, 1, INK)
    s.flat().fr(-3, 14, 7, 1, "5a2414").flat()
    return s


# ================================================================ INDIRME SELALESI
def balik(f, kind="mp3"):
    """Akintiyla inen dosyalar. 0-5 yuzer, 6 darbe."""
    c, belly, tag, tagc = {"mp3": ("ef8432", "ffe2b0", "MP3", "7a3a14"), "film": ("7a8cc8", "e6ecff", "AVI", "2c3a78"), "korsan": ("8a5ad0", "f0d8ff", "CRACK", "f7e27a")}[kind]
    big = {"mp3": 1.0, "film": 1.34, "korsan": 1.12}[kind]
    s = Lab3(96, 72)
    a = f / 6 * math.tau if f < 6 else 1
    w = math.sin(a)
    B = big
    s.fresh().egg(4 * B, 0, 0, 20 * B, 11.4 * B, 8 * B, c, 5).egg(-12 * B, w * 1.5, 0, 12 * B, 7 * B, 5.4 * B, c, 5)
    s.fresh().plate(-23 * B, w * 3, 0, [(3 * B, -3 * B), (-12 * B, -13 * B), (-7 * B, 0), (-12 * B, 12 * B), (3 * B, 3 * B)], 1.4, belly, .8, turn3(w * .7))
    s.fresh().plate(3 * B, -10 * B, 0, [(-10 * B, 3), (-5 * B, -8 * B), (2 * B, -4 * B), (7 * B, -7 * B), (11 * B, 3)], 1.3, belly, .8)
    s.bake().cut()
    s.ball(6 * B, 6.4 * B, 14 * B, 4.4 * B, belly).flat()
    s.poly([(0, 5 * B), (-9 * B, 14 * B + w * 2), (6 * B, 8 * B)], belly, 1).cut()
    ex = 14 * B
    if f == 6: dead(s, ex, -3 * B, 3); s.flat(); cry(s, 20 * B, 5 * B, 4, 3); s.flat()
    else:
        eye(s, ex, -3 * B, 4.6 * B, (.4, .1), {"mp3": "3f9a6a", "film": "c4401f", "korsan": "f0b429"}[kind]); s.flat()
        s.fp([(17 * B, 4 * B), (25 * B, 2 * B), (23 * B, 6 * B)], INK).fr(19 * B, 3.6 * B, 2, 2, "ffffff").flat()
    if kind == "mp3":
        # Kulaklik
        s.tube([(10, -13), (13, -15), (18, -12)], "3a3450", 1.4).cut().ball(8, -4, 4, 5, "3a3450").cut()
    elif kind == "film":
        for i in range(7): s.fr(-19 + i * 5.4, -9 + abs(i - 3), 3, 3, "20203a").fr(-19 + i * 5.4, 7 - abs(i - 3), 3, 3, "20203a")
        s.flat()
    else:
        s.fe(ex, -3 * B, 5.4, 5, INK).fl(ex - 14, -14, ex + 9, -5, INK, 2).flat()
        s.poly([(2, -14), (24, -12), (26, -17), (13, -23), (0, -19)], "2a2438", 1.4).cut().fe(13, -17.6, 2.6, 2.4, "ffffff").fr(11, -18, 1, 1, INK).fr(14, -18, 1, 1, INK).flat()
    s.text(-5 * B, -3, tag, tagc).flat()
    return s


# ================================================================ ZIP MAGARASI
def yarasa(f):
    """Zip Yarasasi: agzi fermuar. 0 uyur, 1 uyanir, 2-5 cirpar, 6 darbe."""
    s = Lab3(108, 80)
    c, wing = "e8b83e", "6a5430"
    if f == 0:
        s.fresh().bone((-4, -34, 0), (-4, -26, 0), "4a3a52", 1.6).bone((4, -34, 0), (4, -26, 0), "4a3a52", 1.6)
        s.fresh().brick(0, -10, 0, 12, 16, 7, c, 3).fresh().plate(-7, -8, 5, [(-7, -16), (4, -18), (6, 14), (-3, 19), (-9, 8)], 1.6, wing, 1).fresh().plate(7, -8, 5.6, [(7, -16), (-4, -18), (-6, 14), (3, 19), (9, 8)], 1.6, wing, 1)
        s.bake().cut()
        s.fl(-6, 8, -2, 8, INK).fl(2, 8, 6, 8, INK).flat()
        return s
    lift = {1: -.9, 2: -.7, 3: .1, 4: .75, 5: .1, 6: -.3}[f]
    b = {2: 3, 3: 0, 4: -3, 5: 0}.get(f, 0)
    for side in (-1, 1):
        tip = (side * 46, b - 6 + lift * 22)
        mid = (side * 27, b - 12 + lift * 9)
        s.fresh().poly([(side * 8, b - 6), mid, tip, (side * 39, b + 6 + lift * 12), (side * 31, b + 3 + lift * 7), (side * 23, b + 10 + lift * 5), (side * 16, b + 5), (side * 8, b + 9)], wing, 1.4)
        s.cut()
        s.tube([(side * 8, b - 5), mid, tip], "8a6e3c", 1.8, 1).cut()
        s.fl(mid[0], mid[1], side * 31, b + 3 + lift * 7, "4a3a22").fl(mid[0], mid[1], side * 16, b + 5, "4a3a22").flat()
    s.at((0, b, 6), turn3(0, .1)).fresh().brick(0, 0, 0, 14, 13, 6, c, 3).fresh().brick(-7, -13.6, -1, 6, 2.6, 4, "c9962a", 1)
    s.fresh().plate(-10, -14, 0, [(-3, 3), (-4, -8), (4, 1)], 2, c, 1).plate(10, -14, 0, [(3, 3), (4, -8), (-4, 1)], 2, c, 1)
    s.bake().cut()
    if f == 6: dead(s, -5, b - 4, 2.6); dead(s, 6, b - 4, 2.6)
    else: eye(s, -5.4, b - 4, 4.2, (.2, .3), "ff5a3c", 0 if f > 1 else .4, c); eye(s, 6, b - 4, 3.6, (-.2, .3), "ff5a3c", 0 if f > 1 else .4, c)
    s.lamp().flat()
    # Fermuar agiz
    s.fp([(-11, b + 3), (11, b + 3), (8, b + 10), (0, b + 12), (-8, b + 10)], "3a0f1e")
    for i in range(6): s.fr(-10 + i * 3.6, b + 3, 2, 3, "e6e9f6").fr(-8 + i * 3, b + 8.5 + (1 if 1 < i < 4 else 0), 2, 2, "c8cde2")
    s.flat(); s.box(9, b + 1, 5, 7, "cfd4e6", 1).cut().fr(11, b + 4, 1, 2, INK).flat()
    return s.at()


def cikti(f):
    """Zip'ten dokulen dosya: alti bacakli, cok telasli. 0-3 kosar, 4 darbe."""
    s = Lab3(38, 36)
    a = f / 4 * math.tau
    for i in range(6):
        x = -8 + (i % 3) * 8; z = -3 if i < 3 else 4
        q = a + i * 2.1
        s.fresh().bone((x, 6, z), (x + math.cos(q) * 3, 14 - max(0, math.sin(q)) * 3, z), "5a4a7a", 1.2, 1)
    s.bake(shade=False).cut()
    b = abs(math.sin(a)) * -1.4
    s.at((0, -2 + b, 0), turn3(.4, .1, .06)).fresh().plate(0, 0, 0, [(-9, -11), (4, -11), (9, -6), (9, 9), (-9, 9)], 2, "f4ecdc", .8).fresh().plate(6, -8, 1, [(-2, -3), (3, 2), (-2, 2)], 1.6, "c9bfd8", .4)
    s.bake().cut()
    if f == 4: dead(s, -3, -4, 1.6); dead(s, 4, -4, 1.6)
    else: eye(s, -3, -5 + b, 2.6, (.5, .1), "8a5ad0"); eye(s, 4, -5 + b, 2.6, (.5, .1), "8a5ad0")
    s.flat().fr(-4, 1 + b, 8, 1, "9a90b0").fr(-4, 4 + b, 6, 1, "9a90b0").flat()
    return s.at()


# ================================================================ YAVRU ve KURULUM YAVRUSU
def yavru(f):
    """Buldok'un yavrusu. 0-5 kosar, 6-7 oturur, 8 isirir."""
    s = Lab3(56, 48)
    c, dark, ear = "d9a066", "8a5a3a", "7a4a34"
    if f in (6, 7):
        s.fresh().egg(-3, 8, 0, 8.6, 9.6, 7, c, 4).egg(3, 1, 2, 7, 6, 6, c, 4)
        s.fresh().bone((3, 8, 5), (5, 18, 6), c, 2.6, 2.3).bone((-1, 8, 5), (-1, 18, 7), c, 2.6, 2.3).egg(6, 19, 7, 3.4, 2, 3, "f4e2c4").egg(0, 19, 8, 3.4, 2, 3, "f4e2c4").egg(-8, 17, 3, 6, 4, 5, c, 3)
        hx, hy, r = 5, -5, .12 * (f - 6)
        s.fresh().bone((-10, 14, -2), (-17, 8 - (f - 6) * 5, -3), dark, 2, 1.4)
    else:
        a = f / 6 * math.tau if f < 6 else 0
        gather = math.sin(a)
        for i, (x, z) in enumerate(((-9, -3), (-7, 4), (7, -3), (9, 4))):
            q = a + (0, .5, math.pi, math.pi + .5)[i]
            s.fresh().bone((x, 9, z), (x + math.cos(q) * 7, 18 - max(0, math.sin(q)) * 5, z), dark if z < 0 else c, 2.5, 2).egg(x + math.cos(q) * 7 + 1, 19 - max(0, math.sin(q)) * 5, z, 2.8, 1.8, 2.4, "f4e2c4")
        s.bake(shade=False).cut()
        s.fresh().egg(-6, 6 + gather, 0, 8, 7, 6, c, 5).egg(6, 5 - gather, 0, 8, 7.4, 6, c, 5)
        s.fresh().bone((-12, 3, 0), (-19, -4 + math.sin(a * 2) * 4, 0), dark, 2, 1.3)
        hx, hy, r = 14, -3 - gather, .1 * math.sin(a) + (.2 if f == 8 else 0)
    s.bake().cut()
    s.at((hx, hy, 6), turn3(.55, .05, r)).fresh().egg(0, 0, 0, 9, 8.4, 7.6, c, 3).egg(2, 4, 6, 5.4, 4.2, 4.6, "f4e2c4", 2)
    s.fresh().egg(2, 1.6, 10.6, 2.4, 1.8, 1.6, "2a1a24")
    s.fresh().egg(-9, 2, 0, 3, 7, 3.4, ear, rot=turn3(0, 0, .35 - r * 2)).egg(9, 2, 0, 3, 7, 3.4, ear, rot=turn3(0, 0, -.35 - r * 2))
    s.bake().cut()
    x1, y1, _ = s.P(-3.6, -1.6, 7); x2, y2, _ = s.P(4.6, -1.6, 7)
    eye(s, x1, y1, 2.7, (-.5, .1), "7a5230"); eye(s, x2, y2, 2.7, (.6, .1), "7a5230"); s.flat()
    mx, my, _ = s.P(2, 7, 9)
    if f == 8: cry(s, mx, my, 4, 3.4)
    else: s.fr(mx - 1, my, 3, 4, "e0607e").fr(mx - 3, my - 1, 7, 1, INK)
    s.flat().at()
    # Tasma: .DOC kunyesi
    s.fresh().ring3(hx - 5, hy + 8.4, 4, 5.4, 1.3, "e0423a", turn3(.7, 1.2)).bake(ao=0).cut().ball(hx - 3, hy + 13, 2.2, 2.2, CORD).cut()
    return s


def cubuk(f):
    """Arac cubugu yavrusu: kurulumla bedava gelir. 0-3 yurur, 4 darbe."""
    s = Lab3(66, 40)
    a = f / 4 * math.tau
    for i, x in enumerate((-20, -8, 8, 20)):
        q = a + i * 1.7
        s.fresh().bone((x, 6, 0), (x + math.cos(q) * 3, 15 - max(0, math.sin(q)) * 4, 0), "3a3f66", 2, 1.7)
    s.bake(shade=False).cut()
    b = -abs(math.sin(a)) * 1.6
    s.at((0, b - 1, 0), turn3(.12, .1, .03 * math.sin(a))).fresh().brick(0, 0, 0, 28, 8, 4, "c4cbe4", 1.6).fresh().brick(6, 0, 3.6, 13, 4.4, 1, "ffffff", .5)
    for i, k in enumerate(("e2483d", "63b84e", "4a86d8")): s.fresh().egg(24 - i * 0, -99, 0, 1, 1, 1, k)
    s.bake().cut()
    for i, k in enumerate(("63b84e", "f7c331")): s.ball(22 + i * 5 - 1, b - 1, 2.2, 2.2, k)
    s.cut(); s.text(6, b - 4, "ARA...", "8a90a8").flat()
    if f == 4: dead(s, -21, b - 2, 2); dead(s, -12, b - 2, 2)
    else: eye(s, -21, b - 2, 3.6, (.4, .2), "d8362e"); eye(s, -12, b - 2, 3, (.4, .2), "d8362e")
    s.flat().fr(-21, b + 3.6, 10, 2, INK).fr(-20, b + 3.6, 2, 1, "ffffff").fr(-16, b + 3.6, 2, 1, "ffffff").flat()
    return s.at()


# ================================================================ PARALAR, KURALLAR
def para(f, kind):
    """0 Tik, 1 Cerez, 2 Tohum, 3 Dis. 4 karede doner."""
    s = Lab3(20, 20)
    t = f / 4 * math.pi
    if kind == 0:
        s.at((0, 0, 0), turn3(t)).fresh().disc3(0, 0, 0, 7, 1.8, "f7c331", .8).fresh().plate(-1, 0, 0, [(-2.6, -4.4), (4, 1), (.6, 1.2), (-1.4, 4)], 2.8, "ffffff", .4)
    elif kind == 1:
        s.at((0, 0, 0), turn3(t * .5 - .4, .2)).fresh().disc3(0, 0, 0, 7, 2.2, "c98a4e", 1.6)
        for x, y in ((-3, -2), (2, -4), (3.4, 2), (-1, 3)): s.fresh().egg(x, y, 2.2, 1.5, 1.4, 1, "5a3324")
    elif kind == 2:
        s.at((0, 0, 0), turn3(t, 0, .4)).fresh().egg(0, 1, 0, 4.4, 6.4, 3.4, "6fd86a").fresh().egg(0, 1, 2, 1, 4.6, 1.8, "e6ffd0").fresh().bone((0, -5, 0), (2, -8, 0), "3c8650", 1.2, .8)
    else:
        s.at((0, 0, 0), turn3(t, 0, -.3)).fresh().brick(0, 0, 0, 4, 6.4, 1.8, "8fdcff", 1).fresh().brick(3.4, -3, 0, 2.4, 1.8, 1.6, "c4f0ff", .7).fresh().brick(3.4, 3, 0, 2.4, 1.8, 1.6, "c4f0ff", .7)
    s.bake(ao=.2).cut()
    return s.at()


RULES3 = {"yuvarla": "ff9a3c", "buyume": "7ee05a", "tekrar": "6fd6ff", "bulasma": "c77dff", "kavga": "ff5c5c", "miknatis": "ff7fb0", "yercekimsiz": "b8c4ff"}


def dosya(f):
    """Duvardaki kural dosyasi: 0 yuvarla, 1 buyume, 2 tekrar, 3 bulasma, 4 bos yuva, 5 kavga, 6 miknatis, 7 yercekimsiz."""
    s = Lab3(56, 64)
    if f == 4:
        s.at((0, 2, 0), turn3(.0, .05)).fresh().brick(0, 0, 0, 20, 25, 1.4, "39324a", 1.6).bake().cut()
        for i in range(12): s.fr(-17 + i * 3, -21, 2, 1, "8a80a8").fr(-17 + i * 3, 24, 2, 1, "8a80a8")
        for i in range(15): s.fr(-18, -20 + i * 3, 1, 2, "8a80a8").fr(17, -20 + i * 3, 1, 2, "8a80a8")
        s.fr(-1, -6, 3, 15, "8a80a8").fr(-7, 0, 15, 3, "8a80a8").flat()
        return s.at()
    name = list(RULES3)[f if f < 4 else f - 1]; c = RULES3[name]
    s.at((0, 2, 0), turn3(.12, .06, -.03)).fresh().plate(0, 0, 0, [(-19, -25), (9, -25), (19, -15), (19, 25), (-19, 25)], 2.2, "fbf3df", .8)
    s.fresh().plate(13, -20, 2, [(-5, -5.4), (6, 5), (-5, 5)], 1.4, mix(c, "ffffff", .3), .4)
    s.fresh().brick(0, 19, 2, 19.4, 5, 1.4, c, .8)
    s.bake().cut()
    dark = mix(c, INK, .45)
    if f == 0:
        s.ball(0, -3, 10, 10, c).cut().fe(-4, -6, 2, 2, INK).fe(4, -5, 1.6, 1.6, INK).fr(-4, 1, 8, 2, INK).flat()
        s.fl(-17, 10, -9, 10, dark, 2).fl(-16, 5, -11, 5, dark, 2).flat()
    elif f == 1:
        s.ball(-9, 5, 3.4, 3.4, c).cut().ball(-2, 1, 5, 5, c).cut().ball(9, -6, 8, 8, c).cut()
        s.fe(6, -8, 1.4, 1.4, INK).fe(12, -8, 1.4, 1.4, INK).fr(7, -4, 5, 2, INK).flat()
    elif f == 2:
        for i, k in ((0, .7), (1, .35), (2, 0)): s.poly([(-13 + i * 7, -13), (-1 + i * 7, -3), (-13 + i * 7, 8)], mix(c, "fbf3df", k), 1.4).cut()
    elif f == 5:
        # Iki surat burun buruna, ortada carpisma yildizi
        for way in (-1, 1):
            s.ball(way * 8.5, -2, 7, 7, c if way < 0 else mix(c, "ffb04a", .6)).cut()
            s.fl(way * 13, -8, way * 6, -5, INK, 2).fe(way * 7, -2.5, 1.6, 1.6, INK).fr(way * 8 - 2, 1, 4, 2, INK).flat()
        s.fp([(math.cos(i * math.pi / 5) * (6 if i % 2 else 2.6), -10 + math.sin(i * math.pi / 5) * (6 if i % 2 else 2.6)) for i in range(10)], "ffe66a").flat()
    elif f == 6:
        # Nal miknatis, uclarinda kivilcim
        for way in (-1, 1): s.rod(way * 8, -9, way * 8, 1, c, 3.6).rod(way * 8, -12, way * 8, -9, "f4f0ff", 3.6)
        for i in range(8):
            a = i * math.pi / 8; b = (i + 1) * math.pi / 8
            s.rod(math.cos(a) * 8, 1 + math.sin(a) * 8, math.cos(b) * 8, 1 + math.sin(b) * 8, c, 3.6)
        s.cut()
        s.fl(-3, -14, 0, -10, "ffe66a", 2).fl(0, -10, 3, -14, "ffe66a", 2).fe(-4, 4, 1.6, 1.6, INK).fe(4, 4, 1.6, 1.6, INK).fr(-2, 8, 4, 1, INK).flat()
    elif f == 7:
        # Balonla havalanan surat, altinda bosluk
        s.ball(0, -11, 7, 7.6, c).cut().fl(0, -4, 0, 2, dark, 1).flat()
        s.ball(0, 6, 5.4, 4.6, mix(c, "fbf3df", .45)).cut()
        s.fe(-2, 5, 1.3, 1.3, INK).fe(2.4, 5, 1.3, 1.3, INK).fe(0, 8, 1.4, 1.4, INK).fe(-2, -14, 1.6, 1.6, "ffffff").flat()
        for x, y in ((-13, 9), (13, 6), (-12, -6), (12, -9)): s.fl(x, y, x, y - 5, dark, 2).fl(x - 2, y - 3, x, y - 5, dark, 1).fl(x + 2, y - 3, x, y - 5, dark, 1)
        s.flat()
    else:
        s.ball(0, -3, 6.4, 6.4, c).cut()
        for i in range(6):
            a = i * 1.047; s.rod(math.cos(a) * 6, -3 + math.sin(a) * 6, math.cos(a) * 11, -3 + math.sin(a) * 11, c, 1.4).ball(math.cos(a) * 12, -3 + math.sin(a) * 11, 2.4, 2.4, c).cut()
        s.fe(-2, -4, 1.6, 1.6, INK).fe(2.4, -4, 1.6, 1.6, INK).fr(-1, 0, 4, 1, INK).flat()
    s.glow(0, 0, 30, c, .28)
    return s.at()


# ================================================================ BULDOK
FUR, MASK, CREAM3, NOSE = "c98a52", "7a4a34", "f7e6cc", "2a1c26"


def buyutec(s, x, y, a, r=17, grip=30, z=30):
    """Buyutec; a: sapin yonu."""
    ca, sa = math.cos(a), math.sin(a)
    s.fresh().bone((x + ca * (r + 2), y + sa * (r + 2), z), (x + ca * (r + grip), y + sa * (r + grip), z), "8f4a30", 3.6, 4.6).bone((x + ca * (r + 1), y + sa * (r + 1), z), (x + ca * (r + 6), y + sa * (r + 6), z), CORD, 4.2)
    s.fresh().ring3(x, y, z, r, 3.0, "cfd6ea")
    return s


def buldok(f):
    """Arama kopegi. 0-1 sirit, 2 goz kirp, 3 konus, 4 bagir, 5 kokla, 6 durtuldu, 7 gurur."""
    s = Lab3(212, 214)
    b = (0, 2, 0, -1, -4, 3, 6, -3)[f]
    tilt = (-.05, .05, -.05, .08, -.08, .16, .2, -.12)[f]
    # Kuyruk, arka
    s.fresh().bone((38, 72, -14), (62, 58 - b * 2, -16), FUR, 6, 4).bone((62, 58 - b * 2, -16), (70, 42 - b * 3, -16), FUR, 4, 3)
    s.fresh().egg(0, 48 + b * .3, 0, 43, 41, 30, FUR, 10).egg(-32, 78, 8, 21, 17, 22, FUR, 9).egg(32, 78, 8, 21, 17, 22, FUR, 9)
    for side in (-1, 1): s.fresh().egg(side * 35, 91, 24, 17, 8, 15, CREAM3)
    s.bake(ao=.4, dither=.16).fur(lambda x, y: 1.4 + x * .008, 700, (3, 7), 3, .7).cut()
    # Gogsundeki belge: .DOC onlugu
    s.at((0, 46 + b * .3, 30), turn3(0, -.16, -.04)).fresh().plate(0, 0, 0, [(-27, -30), (17, -30), (27, -20), (28, 30), (17, 34), (6, 30), (-6, 35), (-17, 30), (-28, 33)], 2, "f7f3e6", .8)
    s.fresh().plate(20, -24, 2, [(-5, -7), (8, 6), (-5, 6)], 1.4, "a9c4f0", .4).bake().cut()
    x, y, _ = s.P(-14, -16, 3); s.fr(x - 9, y - 6, 17, 13, "2f5fd0").text(x, y - 3, "W", "ffffff")
    for i in range(6): s.fr(-22 + (12 if i < 1 else 0) + 8 * (i < 1), 40 + b * .3 + i * 6, (22, 44, 38, 43, 30, 14)[i], 2, "b9b4c4" if i != 3 else "e0607e")
    s.flat().at()
    # Patiler
    paw = (-46, 40) if f != 5 else (-40, 30)
    s.fresh().bone((-32, 28 + b, 18), (paw[0], paw[1] + 16, 34), FUR, 10, 9, 4).egg(paw[0] + 2, paw[1] + 14, 40, 13, 11, 11, CREAM3, 3)
    if f == 7: s.fresh().bone((34, 28 + b, 18), (54, 4, 26), FUR, 10, 9, 4).egg(56, -4, 28, 13, 12, 11, CREAM3, 3)
    else: s.fresh().bone((34, 28 + b, 18), (44, 62, 34), FUR, 10, 9, 4).egg(43, 68, 38, 13, 10, 11, CREAM3, 3)
    s.bake(ao=.3).cut()
    # Ters tutulmus buyutec: camindan yakalamis, sapi havada
    up = (-1.9, -1.8, -1.9, -2.0, -2.2, -1.2, -2.4, -1.7)[f]
    buyutec(s, paw[0] - 2, paw[1] + 12, up, 15, 32, 52).bake(ao=0).cut()
    s.fe(paw[0] - 2, paw[1] + 12, 12, 12, "9fdcf4").fe(paw[0] - 5, paw[1] + 8, 4, 3, "ffffff").flat()
    for i in range(3): s.fresh().bone((paw[0] - 9 + i * 7, paw[1] + 24, 56), (paw[0] - 8 + i * 6, paw[1] + 16, 58), CREAM3, 3.6, 3.2)
    s.bake(ao=0).cut()
    _buldok_kafa(s, f, b, tilt)
    return s


def _buldok_kafa(s, f, b, tilt):
    hx, hy = (0, 3, 0, 2, -2, -10, 8, 0)[f], -34 + b + (14 if f == 5 else 0)
    # Kulaklar arkada
    flop = (0, .12, 0, .2, .5, -.1, .7, .1)[f]
    s.at((hx, hy, 14), turn3(0, 0, tilt))
    for side in (-1, 1):
        s.fresh().egg(side * 42, -8 - flop * 18, -4, 13, 27, 8, MASK, rot=turn3(0, 0, side * (-.35 - flop)))
    s.bake(ao=.2).fur(lambda x, y: 1.5, 160, (4, 8), 9, .8).cut()
    s.at((hx, hy, 14), turn3(0, 0, tilt)).fresh()

    def coat(x, y, z):
        return CREAM3 if abs(x + 1) < 7 + max(0, y) * .3 and z > 0 else FUR
    s.egg(0, -6, 0, 40, 34, 32, coat, 8).egg(-20, -20, 14, 15, 11, 14, FUR, 9).egg(20, -20, 14, 15, 11, 14, FUR, 9)
    # Sarkik yanaklar
    sag = (0, 2, 0, -2, -5, 3, -4, 0)[f]
    s.fresh().egg(-17, 21 + sag, 24, 20, 21, 17, CREAM3, 7).egg(17, 21 - sag * .4, 24, 20, 21, 17, CREAM3, 7).egg(0, 8, 30, 14, 10, 12, CREAM3, 7)
    if f in (3, 4, 6): s.fresh().egg(0, 38, 20, 19, 13 if f == 4 else 9, 14, CREAM3)
    s.bake(ao=.45, dither=.16).fur(lambda x, y: math.atan2(y - hy, (x - hx) * .7), 520, (3, 7), 5, .7).cut()
    # Alin kirisiklari
    for k, wide in ((0, 13), (1, 9)):
        pts = [s.P(-wide + i * wide / 3, -29 + k * 5 + abs(i - 3) * 1.1, 32)[:2] for i in range(7)]
        for p, q in zip(pts, pts[1:]): s.fl(*p, *q, ramp(FUR)[1], 2)
    s.flat()
    if f in (3, 4, 6):
        x, y, _ = s.P(0, 34, 40); tall = 14 if f == 4 else 8
        s.fe(x, y, 15, tall, INK).ball(x + 2, y + tall * .5, 10, tall * .5, "e0607e").flat()
        for u in (-10, 9): s.fp([(x + u - 3, y - tall * .5), (x + u + 3, y - tall * .5), (x + u, y + 3)], "fff8e8")
        s.flat()
    else:
        # Dil disarida, biraz yana
        x, y, _ = s.P(9, 38 + sag, 42)
        s.poly([(x - 7, y - 6), (x + 7, y - 6), (x + 8, y + 10), (x + 3, y + 16), (x - 4, y + 15), (x - 8, y + 8)], "ee7a94", 2).cut().fl(x, y - 4, x, y + 9, "b84a68").flat()
        a, c = s.P(-15, 37 + sag, 42)[:2], s.P(15, 36, 42)[:2]
        s.fl(a[0], a[1], (a[0] + c[0]) / 2, a[1] - 5, INK, 2).fl((a[0] + c[0]) / 2, a[1] - 5, c[0], c[1], INK, 2).flat()
        x, y, _ = s.P(-13, 36 + sag, 42); s.fp([(x - 3, y), (x + 4, y), (x, y - 7)], "fff8e8").flat()
    for u, v in ((-24, 16), (-18, 22), (-27, 24), (24, 16), (18, 22), (27, 24)):
        x, y, _ = s.P(u, v + sag * .5, 40); s.fr(x, y, 2, 2, "b98a6a")
    s.flat()
    # Burun
    s.at((hx, hy, 14), turn3(0, 0, tilt)).fresh().egg(0, 2 - (3 if f == 5 else 0), 46, 12, 8.4, 8, NOSE, 2).bake(ao=0).cut()
    x, y, _ = s.P(0, 2, 54); s.fr(x - 6, y - 5, 5, 2, "8f8aa8").fe(x - 5, y + 3, 2.4, 1.6, "0c0810").fe(x + 5, y + 3, 2.4, 1.6, "0c0810").flat()
    # Gozler ayri yerlere bakar
    l, r = s.P(-19, -11, 30)[:2], s.P(19, -13, 30)[:2]
    if f == 2:
        s.fe(*l, 11, 10, FUR).fl(l[0] - 9, l[1] + 2, l[0] + 9, l[1] + 3, INK, 2).fe(*r, 13, 12, FUR).fl(r[0] - 10, r[1] + 2, r[0] + 10, r[1] + 1, INK, 2).flat()
    elif f == 6: dead(s, *l, 6); dead(s, *r, 7); s.flat()
    else:
        wander = ((-.8, .5), (-.6, -.4), 0, (-.9, 0), (-.7, -.7), (.2, .9), 0, (-.5, -.6))[f]
        other = ((.8, -.5), (.7, .6), 0, (.9, .4), (.6, .7), (.9, .4), 0, (.5, -.6))[f]
        eye(s, *l, 10, wander, "5f8a3f", .14, FUR); eye(s, *r, 12, other, "8a5a2a", .10, FUR); s.flat()
        for q, w in ((l, 9), (r, 11)): s.fl(q[0] - w * .7, q[1] + w + 2, q[0] + w * .7, q[1] + w + 2, ramp(FUR)[1], 2)
        s.flat()
    s.at()
    # Tasma
    s.fresh().ring3(0, 14 + b * .4, 12, 27, 5, "d8433b", turn3(0, 1.25)).bake(ao=0)
    for spot in [q for q in s.cur if q in s.base and q[1] - s.h / 2 < 16 + b * .4]: s.cur.pop(spot)
    s.cut()
    s.fresh().disc3(0, 30 + b * .4, 42, 9, 2, CORD, 1).bake(ao=0).cut().text(0, 27 + round(b * .4), "DOC", "7a3a14").flat()


def buldok_k(f):
    """Dunyadaki kucuk Buldok, copun yaninda oturur: 0-1 bekler, 2 konusur, 3 koklar."""
    s = Lab3(84, 80)
    b = (0, 1, -1, 2)[f]
    s.fresh().bone((15, 25, -5), (25, 19 - b * 2, -5), FUR, 2.6, 1.6)
    s.fresh().egg(0, 17 + b * .4, 0, 17, 16, 12, FUR, 4).egg(-12, 29, 4, 8, 7, 8, FUR, 3).egg(12, 29, 4, 8, 7, 8, FUR, 3)
    for side in (-1, 1): s.fresh().egg(side * 13, 34, 10, 7, 3.4, 6, CREAM3)
    s.bake().cut()
    s.at((0, 18 + b * .4, 11), turn3(0, -.16, -.04)).fresh().plate(0, 0, 0, [(-10, -11), (7, -11), (10, -8), (10, 12), (4, 14), (-2, 11), (-10, 13)], 1.2, "f7f3e6", .5).bake().cut()
    s.fr(-7, 11 + b * .4, 6, 5, "2f5fd0").fr(-7, 20, 13, 1, "b9b4c4").fr(-7, 23, 10, 1, "b9b4c4").flat().at()
    hx, hy, r = (0, 1, 0, 9)[f], -13 + b + (12 if f == 3 else 0), (-.05, .05, .1, .3)[f]
    s.at((hx, hy, 6), turn3(.25, 0, r))
    for side in (-1, 1): s.fresh().egg(side * 16, -2, -2, 5, 10, 3.4, MASK, rot=turn3(0, 0, side * -.35))
    s.bake(ao=.2).cut().at((hx, hy, 6), turn3(.25, 0, r))
    s.fresh().egg(0, -2, 0, 15, 13, 12, FUR, 3)
    s.fresh().egg(-6, 8, 9, 8, 8, 7, CREAM3, 3).egg(7, 8, 9, 8, 8, 7, CREAM3, 3)
    if f == 2: s.fresh().egg(0, 15, 8, 7, 5, 5, CREAM3)
    s.bake().cut()
    if f == 2: x, y, _ = s.P(1, 13, 16); s.fe(x, y, 5, 4, INK).fe(x + 1, y + 2, 3, 1.6, "e0607e").flat()
    else: x, y, _ = s.P(4, 16, 16); s.fr(x - 2, y - 1, 5, 6, "ee7a94").fr(x - 7, y - 2, 13, 1, INK).flat()
    s.fresh().egg(1, 1, 17, 4.6, 3.4, 3, NOSE).bake(ao=0).cut()
    x1, y1, _ = s.P(-7, -5, 11); x2, y2, _ = s.P(8, -5, 11)
    eye(s, x1, y1, 4, (-.8, .4) if f != 3 else (.2, .8), "5f8a3f"); eye(s, x2, y2, 4.6, (.8, -.4) if f != 3 else (.3, .8), "8a5a2a")
    return s.flat().at()



# ================================================================ KURULUM SIHIRBAZI
def sihirbaz(f):
    """Bos kutudan cuppe, sivri sapka, tuplu ekrandan yuz. 0-1 bekler, 2 kurulur, 3 atilir, 4 buyu, 5 takildi, 6 aci, 7 ofke."""
    s = Lab3(170, 190, "ff8ad0", .5)
    lean = {2: -.18, 3: .40, 5: .12, 6: -.22}.get(f, 0)
    ROBE, GOLD, BEIGE = "5a4ae0", "f0c23a", "d8ccb0"
    s.at((0, 10 + (2 if f == 1 else 0), 0), turn3(.32, 0, lean))
    s.fresh().bone((0, 44, 0), (0, -14, 0), ROBE, 34, 19, 6)
    for i in range(7): s.egg(-30 + i * 10, 70 + (i % 2) * 5, 10 - abs(i - 3) * 4, 8, 9, 8, ROBE, 5)
    s.fresh().brick(0, 26, 34, 15, 12, 3, "e8e2d0", 1.5).bake().cut()
    up = {4: -46, 7: -40, 3: 4, 5: 26}.get(f, 12)
    for side in (-1, 1):
        x = side * (46 if f != 3 else 40)
        s.fresh().chain([(side * 18, -8, 8), (side * 36, (up - 8) / 2 + 6, 14), (x, up, 18)], ROBE, 9, 7, 4)
        s.fresh().egg(x + side * 4, up - 3, 20, 8, 8, 7, "f6f0e4", 3)
        for k in (-1, 0, 1): s.bone((x + side * 5, up - 5, 22), (x + side * 9 + k * 5, up - 14, 24), "f6f0e4", 2.6, 2.2, 2)
    s.fresh().brick(0, -36, 6, 25, 19, 15, BEIGE, 4).fresh().brick(0, -37, 21, 20, 14, 2, "1c1a3c", 3)
    s.fresh().disc3(0, -56, 4, 32, 3, ROBE, 2, turn3(0, 1.25)).fresh().bone((0, -58, 2), (10, -88, -4), ROBE, 19, 4, 4).fresh().ring3(0, -59, 4, 19, 3, GOLD, turn3(0, 1.4))
    for k in range(5): s.fresh().chain([(-16 + k * 8, -18, 20), (-18 + k * 9, -4, 25), (-14 + k * 7, 8 + (k % 2) * 7, 26)], ("c8503c", "3f8fc0", "f0c23a", "5fae5a", "d8d4e4")[k], 2.6, 1.6)
    s.bake().cut()
    x, y, _ = s.P(0, 26, 38); s.text(x, y - 7, "FULL", "c4401f").text(x, y + 2, "%100", "3a3048").flat()
    glow = "ff4a3a" if f == 7 else "ffe08a" if f in (2, 3) else "8affc0"
    for side in (-1, 1):
        x, y, _ = s.P(side * 9, -40, 24)
        if f == 5: s.fl(x - 4, y - 4, x + 4, y + 4, glow, 2).fl(x + 4, y - 4, x - 4, y + 4, glow, 2)
        elif f == 6: s.fl(x - 4, y - side * 2, x + 4, y + side * 2, glow, 3)
        else: s.fe(x, y, 5, 5 if f != 7 else 4, glow).fe(x + 1, y + 1, 2, 2, "1c1a3c")
        if f in (3, 7): s.fl(x - 6, y - 4 * side - 5, x + 6, y + 4 * side - 5, glow, 2)
    x, y, _ = s.P(0, -29, 24)
    if f in (4, 7): s.fr(x - 10, y - 2, 20, 6, glow).fr(x - 8, y, 16, 2, "1c1a3c")
    else: s.fr(x - 10, y, 20, 4, glow).fr(x - 9, y + 1, 18 if f != 5 else 16, 2, "2f9a3a")
    s.lamp().flat()
    x, y, _ = s.P(4, -72, 18); s.fp([(x, y - 7), (x + 3, y - 1), (x + 8, y), (x + 3, y + 3), (x, y + 9), (x - 3, y + 3), (x - 8, y), (x - 3, y - 1)], GOLD)
    return s.lamp().flat()


def sihirbaz_el(f):
    s = Lab3(56, 42, "ff8ad0", .4)
    s.bone((-24, 0, 0), (-12, 0, 0), "5a4ae0", 10, 9).fresh().egg(-3, 0, 2, 10, 9.5, 8, "f6f0e4", 3)
    s.bone((4, -5, 4), (22, -5 + (f % 2), 4), "f6f0e4", 3.6, 3, 2)
    for k in range(3): s.egg(6, 1 + k * 4, 7, 4, 2.8, 4, "f6f0e4", 1)
    return s.bake().cut()


def cop(f):
    """Geri Donusum Kutusu; 1. karede kapagi aralik."""
    s = Lab3(92, 122, "7fd6ff", .4)
    s.plate(0, 18, 0, [(-34, -38), (34, -38), (27, 38), (-27, 38)], 16, "8fb8d8", 4)
    for x in (-18, 0, 18): s.fresh().bone((x * 1.1, -14, 17), (x * .85, 48, 17), "6f98bc", 1.6)
    s.fresh().bone((-37, -20, 6), (37, -20, 6), "b8dcf0", 5).bake().cut()
    for i in range(3):
        a = math.tau * i / 3 - 1.57
        s.fp([(math.cos(a + q) * r, 20 + math.sin(a + q) * r) for q, r in ((-.7, 11), (.5, 11), (.5, 6), (1.0, 14), (.5, 20), (.5, 17), (-.7, 17))], "e8fff0")
    s.flat().at((0, -27 if not f else -36, 0), turn3(0, 0, 0 if not f else -.3)).fresh().brick(0, 0, 4, 38, 5, 14, "8fb8d8", 3).fresh().bone((-9, -8, 6), (9, -8, 6), "6f98bc", 3)
    return s.bake().cut()


def exe(f):
    s = Lab3(70, 70, "ff8ad0", .4)
    s.at((0, 4, 0), turn3(.45, .3)).brick(0, 4, 0, 20, 20, 13, "5a4ae0", 2).fresh().brick(0, 4, 13, 15, 14, 1, "f1e6cc", 1).fresh().disc3(8, 14, 16, 11, 1.4, "b9c3dc", .6).bake().cut()
    x, y, _ = s.P(-2, -1, 15); s.text(x, y - 4, "FREE", "c4401f").flat()
    return s


# ================================================================ calistirma
W = functools.partial
PAGES3 = {
    "disket": (disket, 26), "disket_el": (disket_el, 3), "disket_bicak": (disket_bicak, 3),
    "koyun": (koyun, 7), "koyun_pembe": (W(koyun, wool="ffc4dc", tile="63b84e"), 7), "koyun_altin": (W(koyun, wool="ffd84a", tile="e0528e", gold=True), 7), "inek": (inek, 7),
    "tebrik": (W(pencere, kind="tebrik"), 4), "yalniz": (W(pencere, kind="yalniz"), 4), "virus": (W(pencere, kind="virus"), 4), "carpi": (carpi, 2), "saksi": (saksi, 2),
    "mp3": (W(balik, kind="mp3"), 7), "film": (W(balik, kind="film"), 7), "korsan": (W(balik, kind="korsan"), 7),
    "yarasa": (yarasa, 7), "cikti": (cikti, 5), "yavru": (yavru, 9), "cubuk": (cubuk, 5),
    "tik": (W(para, kind=0), 4), "cerez": (W(para, kind=1), 4), "tohum": (W(para, kind=2), 4), "dis": (W(para, kind=3), 4), "dosya": (dosya, 8),
    "sihirbaz": (sihirbaz, 8), "sihirbaz_el": (sihirbaz_el, 4), "cop": (cop, 2), "exe": (exe, 1),
    "buldok": (buldok, 8), "buldok_k": (buldok_k, 4),
}


def render3(job):
    name, f = job
    lab = PAGES3[name][0](f)
    return name, f, lab.pages(border=getattr(lab, "border", True))


def build(names):
    os.makedirs(OUT, exist_ok=True)
    jobs = [(n, f) for n in names for f in range(PAGES3[n][1])]
    found = {}
    with Pool(12) as pool:
        for name, f, trio in pool.imap_unordered(render3, jobs, 1):
            found.setdefault(name, {})[f] = trio
            if len(found[name]) == PAGES3[name][1]:
                rows = [found[name][i] for i in range(PAGES3[name][1])]
                strip([r[0] for r in rows]).save(os.path.join(OUT, name + ".png"))
                strip([r[1] for r in rows]).save(os.path.join(OUT, name + "_n.png"))
                if any(r[2] for r in rows):
                    blank = Image.new("RGBA", rows[0][0].size)
                    strip([r[2] or blank for r in rows]).save(os.path.join(OUT, name + "_e.png"))
                print(name, rows[0][0].size, len(rows), flush=True)


if __name__ == "__main__":
    build(sys.argv[1:] or list(PAGES3))
