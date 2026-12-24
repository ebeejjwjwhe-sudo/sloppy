# World 2'nin bes haritasi: yollar, soketler, dalgalar. build_world2.py veriyi, build_maps2.py resmi buradan uretir.
# Yollar dik ya da capraz koselidir; koseler oyunda ve resimde ayni yayla yuvarlanir (scripts/td/td_board.gd ile AYNI olmali).
# Soket: x y [g altin | c soguk | h yuksek].  favors: bu diyarda guclu olan birim sinifi (hurda, cip ya da ikisi).
import math

BOARDS = [
    dict(id="hurdalik", title="Hurdalık Kapısı", subtitle="Atılan her şey burada uyanır.", ground="7a5a44", trace="d8a066", favors="hurda",
         paths=["-16 96 126 96 126 236 246 236 246 88 370 88 370 238 476 238 476 148 556 148"], cpu="584 148",
         sockets="76 138,82 200,186 128 h,176 188,206 278,308 134,300 190 c,310 262,424 128,420 186 g,524 200,520 96",
         boss="makarna", chips=2, hp=2.4, scrap=0.5, waves="""
parmak*6@1.2
parmak*9@.9
token*14@.4
parmak*6@.8 kopekbaligi*4@.8
halu*5@1.4 parmak*8@.7
kopekbaligi*8@.6 token*14@.3
kutuk*2@3 parmak*10@.6
halu*7@1 kopekbaligi*8@.5
kutuk*4@2 token*24@.22
parmak*8@.6 makarna*1@4 parmak*10@1.4"""),
    dict(id="bataklik", title="Lehim Bataklığı", subtitle="Köprüden ayrılma. Çamur maaş istiyor.", ground="2f5a52", trace="8ed46a", favors="hurda",
         paths=["-16 70 142 70 204 132 204 172 330 172 330 82 428 82 500 154 500 232 560 232", "-16 280 142 280 204 218 204 172 330 172 330 82 428 82 500 154 500 232 560 232"], cpu="588 232",
         sockets="96 114,146 132 c,96 236,150 196 h,250 128 g,252 216 h,320 222,286 90 g,376 126 c,430 146,444 214,546 172,414 270",
         boss="karides", chips=3, hp=22, scrap=1.1, waves="""
parmak*10@.8
kopekbaligi*8@.6 token*10@.35
yalaka*2@2 parmak*10@.7
halu*8@.9 kopekbaligi*6@.6
filtre*6@1 parmak*8@.6
token*30@.2 yalaka*2@2
kutuk*4@2 filtre*6@.8
kopekbaligi*18@.35
yalaka*4@1.5 halu*8@.8 kutuk*3@1.6
token*12@.3 karides*1@4 parmak*8@1 filtre*8@1.2"""),
    dict(id="sehir", title="Çip Şehri", subtitle="Kira transistör başına alınıyor.", ground="24505a", trace="f0b45a", favors="cip",
         paths=["-16 62 252 62 252 130 66 130 66 202 196 202 196 276 320 276 320 240", "656 62 388 62 388 130 574 130 574 202 444 202 444 276 320 276 320 240"], cpu="320 212",
         sockets="140 96 g,500 96 g,206 96,434 96,120 166 c,520 166 c,250 170,390 170,136 246,504 246,300 116 h,340 158 h,250 240",
         boss="kup", chips=4, hp=230, scrap=1.1, waves="""
parmak*12@.6
timsah*6@1.2 token*14@.3
filtre*10@.7
kopekbaligi*12@.4 timsah*6@.8
kamyon*2@4 parmak*10@.5
kutuk*6@1.5 yalaka*3@1.5
timsah*14@.5 halu*8@.7
kamyon*4@2.5 kopekbaligi*10@.4
filtre*14@.5 kutuk*5@1.2 yalaka*3@1
timsah*8@.6 kup*1@4 kopekbaligi*12@.8 kamyon*2@2"""),
    dict(id="col", title="GPU Çölü", subtitle="Kum değil o, satılmayan ekran kartı.", ground="c98a56", trace="ff7a4a", favors="cip",
         paths=["656 64 150 64 150 138 480 138 480 214 186 214", "-16 286 480 286 480 214 186 214"], cpu="156 214",
         sockets="214 101 c,300 101,386 101 g,100 104,524 128,226 176 h,310 176 g,396 176 h,524 196,240 250,330 250 c,420 250",
         boss="vayb", chips=5, hp=6000, scrap=1.1, waves="""
kopekbaligi*14@.45 parmak*8@.5
halu*14@.6
yalaka*5@1.2 filtre*10@.6
timsah*18@.4
kamyon*5@2 token*20@.2
kutuk*10@1 kopekbaligi*10@.4
filtre*20@.4 yalaka*4@1
timsah*14@.4 kamyon*5@1.6
kutuk*10@.9 halu*14@.5 yalaka*4@1
filtre*10@.5 vayb*1@4 timsah*10@.7 kopekbaligi*16@.6"""),
    dict(id="tapinak", title="Ana Model'in Tapınağı", subtitle="Eski çizimlerin burada, duvarlarda asılı.", ground="3a2f5e", trace="5fe0f0", favors="ikisi",
         paths=["-16 68 196 68 196 156 84 156 84 262 288 262", "656 68 444 68 444 156 556 156 556 262 352 262", "320 6 320 92 262 92 262 196 320 196 320 234"], cpu="320 258",
         sockets="140 112 g,500 112 g,40 112,600 112,136 208 c,504 208 c,196 212,444 212,226 118 h,376 150 h,376 92 g,248 228,392 228",
         boss="ana_model", chips=6, hp=30000, scrap=1.4, waves="""
parmak*18@.4 kopekbaligi*10@.4
filtre*16@.45 timsah*8@.6
kamyon*3@2.6 yalaka*4@1 parmak*10@.5
kutuk*12@.9 token*20@.2
timsah*18@.4 kopekbaligi*8@.4
halu*20@.4 yalaka*6@.8 kopekbaligi*14@.3
kamyon*9@1.2 filtre*14@.4
kutuk*16@.7 timsah*14@.4
yalaka*8@.7 kamyon*8@1 filtre*20@.3 kutuk*8@.7
kopekbaligi*20@.3 ana_model*1@6 timsah*12@.8 kutuk*10@1.2 kamyon*6@2"""),
]
CORNER = 18.0
ARC = 5


def points(numbers):
    n = [float(v) for v in numbers.split()]
    return list(zip(n[::2], n[1::2]))


def toward(a, b, step):
    size = math.dist(a, b)
    return b if size <= step else (a[0] + (b[0] - a[0]) * step / size, a[1] + (b[1] - a[1]) * step / size)


def smooth(path):
    """td_board.gd setup() ile ayni egri."""
    line = [path[0]]
    for a, p, b in zip(path, path[1:], path[2:]):
        reach = min(CORNER, math.dist(a, p) * .5, math.dist(p, b) * .5)
        s, e = toward(p, a, reach), toward(p, b, reach)
        for i in range(ARC + 1):
            t = i / ARC
            line.append(tuple((1 - t) ** 2 * s[k] + 2 * t * (1 - t) * p[k] + t * t * e[k] for k in (0, 1)))
    return line + [path[-1]]


def reach_of(p, a, b):
    size = (b[0] - a[0]) ** 2 + (b[1] - a[1]) ** 2 or 1
    t = max(0, min(1, ((p[0] - a[0]) * (b[0] - a[0]) + (p[1] - a[1]) * (b[1] - a[1])) / size))
    return math.dist(p, (a[0] + t * (b[0] - a[0]), a[1] + t * (b[1] - a[1])))


def layout(b):
    """(yollar, islemci, soketler, soket turleri); hatali yerlesimi yakalar."""
    paths = [points(p) for p in b["paths"]]
    cpu, spots, kinds = points(b["cpu"])[0], [], []
    for item in b["sockets"].split(","):
        part = item.split()
        spots.append((float(part[0]), float(part[1])))
        kinds.append({"g": 1, "c": 2, "h": 3}.get(part[2] if len(part) > 2 else "", 0))
    wrong = []
    for i, (x, y) in enumerate(spots):
        near = min(reach_of((x, y), p, q) for path in map(smooth, paths) for p, q in zip(path, path[1:]))
        others = min(math.dist((x, y), s) for j, s in enumerate(spots) if j != i)
        # Alt sinir: soket ne magaza cubugunun altinda kalsin ne de mesaj kutusunun.
        if near < 28 or others < 40 or math.dist((x, y), cpu) < 50 or not 44 <= y <= 292 or not 20 <= x <= 620 or (x > 450 and y > 262):
            wrong.append((b["id"], x, y, "yol %d" % near, "soket %d" % others))
    assert not wrong, wrong
    return paths, cpu, spots, kinds


if __name__ == "__main__":
    for b in BOARDS:
        try:
            paths, *_ = layout(b)
            print(b["id"], [round(sum(math.dist(p, q) for p, q in zip(s, s[1:]))) for s in map(smooth, paths)])
        except AssertionError as error:
            print("HATA", *error.args[0], sep="\n  ")
