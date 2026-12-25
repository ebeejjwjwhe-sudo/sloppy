# World 3 verisi -> resources/w3/{rooms,cards}/*.tres ve chapter_3.tres
# Manzaralar tools/build_rooms3.py yerine bu dosyanin altindadir:  python -X utf8 tools/build_world3.py [veri|resim]
import functools
import glob
import math
import os
import random
import sys
from multiprocessing import Pool

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", "resources", "w3"))

# id|ad|yol|para|kare sayfasi|para rengi|kural|x,y,g,y|kapi|basamak|ucret|buyume|deger|can|karartma|isik|muzik|yavru ucreti|buyume|hiz
ROOMS = """
otlak|Kısayol Otlağı|C:\\Masaüstü\\Kısayollar|TIK|tik|ffd84a|yuvarla|-532,56,480,194|0|6|3|1.22|1|4|8f8fb4|fff0b8|run_0|45|2.1|.30
bahce|Pencere Bahçesi|C:\\Masaüstü\\Açılır Pencereler|ÇEREZ|cerez|e8a45a|buyume|52,206,480,224|14|6|6|1.20|1|10|8a80b0|ffd0e6|run_1|70|2.1|.24
selale|İndirme Şelalesi|C:\\İndirilenler|TOHUM|tohum|7ee05a|tekrar|-532,420,480,260|60|6|10|1.22|1|22|6f86b8|bfe8ff|run_2|90|2.1|.24
zip|Zip Mağarası|C:\\İndirilenler\\yeni klasör (4)|DİŞ|dis|8fdcff|bulasma|52,626,500,224|200|6|30|1.32|1|46|7468ac|ffd07a|run_1|110|2.1|.18
galeri|Altı Parmak Galerisi|C:\\Resimlerim\\Altı Parmak|YALDIZ|yaldiz|ffc45a||-552,1240,500,240|6800|9|360|1.24|1|140|7c6896|ffd8ec|run_0|1560|2.0|.22
tuval|Boş Tuval|C:\\Resimlerim\\adsiz_katman.png|LEKE|leke|ff8fc0||52,1440,500,260|5400|9|450|1.24|1|225|6e849c|e6fff9|run_1|1800|2.0|.20
bant|Güncelleme Bandı|C:\\Program Dosyaları\\Güncelleme|YAMA|yama|ffa94d||-552,1860,500,240|7200|10|540|1.25|1|360|5c6c90|ffe2b8|run_2|2100|2.0|.20
cakisma|Çakışma Arenası|C:\\Program Dosyaları\\Çakışmalar|HATA|hata|ff5c5c||52,2090,500,260|9600|10|660|1.25|1|570|6a4868|ffc8c8|run_1|2400|2.0|.18
"""

# oda|ad|aciklama|ucret|buyume|en cok|deger
BOARDS = """
otlak|KESKİN İMLEÇ|Bıçağın her yerde daha derin keser.|5|1.42|20|.45
otlak|SÜRÜ ÇANI|Otlakta bir koyun daha. Kimse çağırmadı, geldiler.|14|2.1|6|1
otlak|YÜN PRİMİ|Kısayollar daha çok TIK bırakır.|12|1.50|20|.40
bahce|YENİ SAKSI|Bir saksı daha. Kapattıkça açılıyorlar.|16|2.2|4|1
bahce|EKRAN GÜBRESİ|Pencereler çabuk olgunlaşır, değerlenir.|14|1.55|14|.22
bahce|X MERCEĞİ|Çarpıya isabet daha çok keser ve kazandırır.|18|1.52|15|.40
selale|BANT GENİŞLİĞİ|Saniyede daha çok dosya düşer.|18|1.65|12|.16
selale|SABIR BONUSU|Son anda kesilen indirme daha değerli.|22|1.52|15|.35
selale|DALGAKIRAN|Dosyalar daha yavaş iner, kesmeye vakit kalır.|30|1.8|6|.10
zip|FENER PİLİ|Işığın büyür, karanlıkta para görünür.|22|1.55|12|.25
zip|SIKIŞTIRMA|Her zip'ten bir dosya daha dökülür.|40|2.1|5|1
zip|FERMUAR DİŞLİSİ|Mağarada bıçağın daha derin keser.|26|1.52|15|.40
galeri|ÇERÇEVE TUZAĞI|Yere altın çerçeve kurar. İçinden geçen bekçi donar, iki kat eder.|264|2.25|3|1
galeri|YEDİNCİ PARMAK|Fazladan parmak çıkarırlar. Her kesişte biraz YALDIZ sızar.|456|2.05|4|1
galeri|FLAŞLI ÇEKİM|Her av daha çok YALDIZ. Dolunca her 5. avda flaş patlar.|312|1.42|10|.35
tuval|BOYA KOVASI|Tavana kova asar. Kes, patlasın: boyanan av değerlenir.|312|2.25|3|1
tuval|LASTİK ÇERÇEVE|Savurduğun taslak duvardan seker, her sekişte yaralanır.|432|1.85|5|.30
tuval|CMYK PALETİ|Her av daha çok LEKE. Dolunca biten taslak YALDIZ da verir.|360|1.42|10|.35
bant|15 DK ERTELE|Kaçan paket düşmez, bandın başına geri seker.|360|2.25|3|1
bant|BETA KANALI|Üç kat eden beta paketleri gelir. Zinciri iki uzatırlar.|528|2.00|4|1
bant|FİBER YAMA|Her av daha çok YAMA. Dolunca her 15 zincirde BÜYÜK SÜRÜM patlar.|408|1.42|10|.32
cakisma|SİSTEM KAFESİ|Ortaya elektrikli kafes kurar. İçinde kazanan iki kat ganimet yutar.|408|2.20|3|1
cakisma|MAVİ EKRAN DÜDÜĞÜ|Kavganın üstüne dalarsan ikisi de diskalifiye olur, bir buçuk kat öder.|576|1.95|4|1
cakisma|HATA GÜNLÜĞÜ|Her av daha çok HATA. Dolunca nakavt olan da öder.|432|1.40|10|.35
"""

# id|ad|aciklama|para|ucret|buyume|en cok|onceki|etki|deger|kac oda acik
CARDS = """
klasor|Yeni Klasör|Her büyük av boş bir klasörle başlar. Bütün gelir +%10.|tik|15|1|1||gelir|.10|0
bileme|Bileği Taşı|Bıçak +%20 hasar. Mouse altlığına sürtülerek yapılır.|tik|40|1.9|6|klasor|hasar|.20|0
uzun|Uzun İmleç|Menzil +%10. Boyut önemliymiş.|tik|70|2.2|3|bileme|menzil|.10|0
cifttik|Çift Tık|%8 daha hızlı kes. İşletim sistemi yetişmeye çalışıyor.|cerez|24|1.8|5|bileme|hiz|.08|0
sagtik|Sağ Tık|Her kesişte +%5 ihtimalle x2.5 hasar. Menüsü de var.|cerez|50|1.8|5|cifttik|kritik|.05|0
ucuncu|Kes, Kes, Kes|Her üçüncü kesiş kocamandır, x2 vurur.|cerez|90|1|1|cifttik|ucuncu|1|0
surukle|Sürükle ve Bırak|Aşağı keserek yere inersen çevredekiler havaya uçar.|tohum|40|1|1|ucuncu|dalis|1|0
kesctrl|Ctrl+X|[Shift] ile ileri atıl, yolundakini kes. Zaten atılıyorsan iki kat çabuk dolar.|tohum|80|1|1|sagtik|atilma|1|0
ram|Ek RAM|Bir kopya daha yapıştırırsın (+64 KB). Tarayıcı fark etmesin.|cerez|60|7|2|klasor|ram|1|0
kalite|Yüksek Kalite|Yapıştırdığın kurallar %15 daha güçlü.|cerez|80|1.9|5|ram|kural|.15|0
kasif|Meraklı Kopya|Yeni karışım bulunca iki kat ödül.|tik|220|1|1|ram|kasif|1|0
cig|Kartopu Etkisi|YUVARLA topları +%25 değerli.|tik|400|2|4|kalite|yuvarla|.25|0
sinirsiz|Sınırsız Büyüme|BÜYÜME %15 daha ileri gider.|cerez|200|2|4|kalite|buyume|.15|0
yanki|Yankının Yankısı|TEKRAR hayaletleri +%20 öder.|tohum|90|2|4|kalite|tekrar|.20|0
salgin|Bağışıklık Yok|BULAŞMA bir av fazla sıçrar.|dis|50|2.4|3|kalite|bulasma|1|0
mama|Kuru Mama|Yavrular +%25 kazanır. Ambalajında 'ödül .zip' yazıyor.|tik|110|1.8|6|klasor|yavru|.25|0
tasma|Tasmayı Çöz|Yavrular +%30 kazanır, terbiyeleri -%30.|cerez|120|1.9|5|mama|yavru|.30|0
kardes|Kardeşi de Gelsin|Açık her odada bir bedava yavru daha.|tohum|110|4|2|tasma|kardes|1|0
iz|İz Sürme|Altın kısayol ve nadir av ihtimali +%50.|tik|260|2|4|mama|nadir|.5|0
kemik|Gömülü Kemik|Alt odalar üsttekileri %20 daha çok büyütür.|dis|40|2|5|tasma|derin|.20|0
yagli|Yağlı Merdiven|%10 daha hızlı koş, tırman, kay.|tik|50|1.9|3|klasor|kosu|.10|0
geri|Geri Al|Havada bir kez daha zıpla. Ctrl+Z ayak için.|tik|130|1|1|yagli|zipla|1|0
kacak|Kaçak İşçilik|Basamaklar %8 ucuz. Ustası sigortasız.|cerez|45|1.9|5|yagli|basamak|.08|0
toptan|Toptan Alım|Basmalı av tezgâhları %6 ucuz.|cerez|110|1.9|5|kacak|pano|.06|0
yedek|Yedek Al|Avlar çarpınca artık para düşürmezsin.|tohum|60|1|1|geri|yedek|1|0
kask|Sektör Kalkanı|Boss dövüşünde bir can daha.|dis|40|1.9|3|yedek|can|1|0
parlak|Ekran Parlaklığı|Fenerin +%15 uzağı görür, bütün gelir +%8.|dis|35|1.9|4|toptan|isik|.15|0
varak|Altın Varak|Bıçağı yaldıza batırdın, +%25 hasar. Çerçeveci hâlâ arıyor.|yaldiz|720|1.8|5|uzun|hasar|.25|5
altin_kopru|Altın Kısayol Ağı|Bulduğun her gizli altın kısayol yavrulara +%6 kazandırır.|yaldiz|1080|1.7|4|iz|kopru_altin|.06|5
katmaniz|Hayalet Katman|Kesişin havada asılı kalır, az sonra bir daha keser (+%25 hasarla).|leke|960|1.9|3|surukle|katmaniz|.25|6
sanalram|Sanal Bellek|Bir kopya daha yapıştırırsın. RAM'in yetmediği yerde hayal gücü var.|leke|2100|1|1|yanki|ram|1|6
gorevyon|Görev Yöneticisi|Canı azalan avın görevi tek dokunuşta sonlanır (%10). Yanıt vermiyordu zaten.|yama|1440|1.9|2|kesctrl|infaz|.10|7
copcu|Çöpçü Yavru|Yavrular +%35 kazanır. Çöpü değil, çöpün içini topluyorlar.|yama|1080|1.8|5|kemik|yavru|.35|7
karsivurus|Hızlı Geri Al|Darbe yedikten sonra 1 sn içinde kesersen şok dalgası yayılır.|hata|720|2.1|2|yedek|karsivurus|1|8
imza_bicagi|Sanatçının İmzası|Keşfettiğin her karışım bıçağa +%1 hasar katar, 28'den sonra +%0.4.|hata|1320|1.7|5|varak|kopru_karisim|.01|8
geri_sar|Geri Sar|Turda düşünce diskete değil, son bastığın sağlam yere dönersin. Tur başına +1 kez.|cerez|70|2.6|3|klasor|geri_sar|1|1
hatira|Hatıra Kutusu|Hatıralar %50 daha çabuk birikir. Kutunun içinde başka kutu var.|tik|180|2.2|2|geri_sar|hatira|.50|1
oldukce|Öldükçe Öğren|Her 10 hatıra bütün gelire +%1 katar (kart başına en çok +%10).|tohum|70|2.2|3|hatira|hatirla|.01|2
dal_guc|Kalın Dal|Giydiğin formun iyi yanı %15 daha güçlü.|cerez|130|1.9|4|geri_sar|dal_guc|.15|1
dal_bedel|Ucuz Atlattın|Giydiğin formun bedeli %20 daha hafif. Fişini isteme.|tohum|75|2|3|dal_guc|dal_bedel|.20|2
tasinir|Taşınabilir Yedek|[R] ile formunu her yerde değiştirirsin. Baki artık cebinde, biraz terliyor.|tohum|110|1|1|dal_guc|tasinir|1|2
son_yedek|Son Yedek|Boss dövüşünde son canın gidince bir kez 1 canla geri yüklenirsin.|dis|90|1|1|oldukce|son_yedek|1|3
"""

# Duvardan kopyalanan ama kendi odasinda kendiliginden islemeyen kural (ROOMS'taki kural surekli calisir).
FILES = {"cakisma": "kavga"}

BRANCHES = ["bileme", "ram", "mama", "geri_sar", "yagli"]


def esc(value):
    return str(value).replace("\\", "\\\\").replace('"', '\\"')


def text(value): return '"%s"' % esc(value)


def color(code):
    return "Color(%.4f, %.4f, %.4f, 1)" % tuple(int(code[i:i + 2], 16) / 255 for i in (0, 2, 4))


def write(path, script, kind, fields):
    lines = [f'[gd_resource type="Resource" script_class="{kind}" format=3]', "", f'[ext_resource type="Script" path="res://{script}" id="1"]', "", "[resource]", 'script = ExtResource("1")']
    lines += ["%s = %s" % pair for pair in fields]
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as f: f.write("\n".join(lines) + "\n")


def rows(table):
    return [[c.strip() for c in line.split("|")] for line in table.strip().splitlines()]


def layout():
    """Kok ortada; her dal kendi yonune dagilir."""
    cards = {r[0]: r for r in rows(CARDS)}
    kids = {k: [c for c in cards if cards[c][7] == k] for k in cards}
    spot = {"klasor": (0.0, 0.0)}

    def weight(i): return max(1, sum(weight(k) for k in kids[i]))

    def place(i, a0, a1, depth):
        total, at = weight(i), a0
        for k in kids[i]:
            span = (a1 - a0) * weight(k) / total
            a = at + span / 2
            r = 112 * (depth + 1) + (26 if len(kids[i]) > 3 else 0)
            spot[k] = (math.cos(a) * r * 1.18, math.sin(a) * r)
            place(k, at, at + span, depth + 1)
            at += span
    for i, head in enumerate(BRANCHES):
        a = -math.pi * 3 / 4 + i * math.tau / len(BRANCHES)
        spot[head] = (math.cos(a) * 130, math.sin(a) * 108)
        place(head, a - .58, a + .58, 1)
    # Ust uste binenleri it
    for _ in range(400):
        for p in spot:
            for q in spot:
                if p >= q: continue
                dx, dy = spot[q][0] - spot[p][0], spot[q][1] - spot[p][1]
                if abs(dx) < 92 and abs(dy) < 74:
                    push = 2 if dx >= 0 else -2; lift = 2 if dy >= 0 else -2
                    for who, k in ((p, -1), (q, 1)):
                        if who != "klasor": spot[who] = (spot[who][0] + push * k * .5, spot[who][1] + lift * k)
    return cards, spot


def data():
    for old in glob.glob(os.path.join(ROOT, "*", "*.tres")): os.remove(old)
    boards = rows(BOARDS)
    for i, r in enumerate(rows(ROOMS.replace("\\\\", "\\"))):
        area = ", ".join(r[7].split(","))
        own = ["|".join(b[1:]) for b in boards if b[0] == r[0]]
        write(os.path.join(ROOT, "rooms", f"{i + 1}_{r[0]}.tres"), "resources/w3/w3_room_data.gd", "W3RoomData", [
            ("id", text(r[0])), ("title", text(r[1])), ("path", text(r[2])), ("coin", text(r[3])), ("coin_sheet", text(r[4])), ("coin_tint", color(r[5])), ("rule", text(r[6])),
            *([("file", text(FILES[r[0]]))] if r[0] in FILES else []),
            ("area", f"Rect2({area})"), ("door_cost", r[8]), ("steps", r[9]), ("step_cost", r[10]), ("step_growth", r[11]), ("worth", r[12]), ("hp", r[13]),
            ("ambient", color(r[14])), ("light", color(r[15])), ("music", text(r[16])), ("pup_cost", r[17]), ("pup_growth", r[18]), ("pup_rate", "0" + r[19]),
            ("board", "PackedStringArray(%s)" % ", ".join(text(b) for b in own))])
    cards, spot = layout()
    for i, r in enumerate(cards.values()):
        x, y = spot[r[0]]
        write(os.path.join(ROOT, "cards", f"{i + 1:02d}_{r[0]}.tres"), "resources/upgrade_data.gd", "UpgradeData", [
            ("id", text(r[0])), ("title", text(r[1])), ("description", text(r[2])), ("currency_type", text(r[3])), ("base_cost", float(r[4])), ("cost_multiplier", float(r[5])),
            ("max_level", r[6]), ("required_upgrade_id", text(r[7])), ("effect_type", text(r[8])), ("effect_value", float(r[9])), ("min_prestige", r[10]), ("tree_position", "Vector2(%d, %d)" % (round(x), round(y)))])
    write(os.path.join(ROOT, "chapter_3.tres"), "resources/world_data.gd", "WorldData", [
        ("id", text("chapter_3")), ("world_index", 3), ("world_name", text("Masaüstü Avı")), ("subtitle", text("Dosyaların arasında bir şey var")),
        ("background_color", color("1c2444")), ("accent_color", color("6fd6ff")), ("desk_color", color("24305a")), ("desk_stripe", color("2c3a6a")), ("tape_color", color("8fdcff")),
        ("desk_note", text("AVLANMAK YASAKTIR\n(imza: hiç kimse)")), ("break_goal", 10), ("upgrades_dir", text("res://resources/w3/cards")), ("boss_goal", 1), ("slopdex_dir", text("res://resources/slopdex"))])
    print("oda", len(rows(ROOMS)), "kart", len(cards))


# ================================================================ MANZARALAR (mantik pikseli x 1.5 = resim pikseli)
from PIL import Image, ImageChops, ImageDraw, ImageFilter

from build_cast3 import FLAT, INK, Lab3
from build_font import cells
from pixel_lab import mix, ramp, rgb
from pixel_scene import Scene, field, steps

ART = os.path.normpath(os.path.join(HERE, "..", "assets", "sprites", "w3"))
AREAS, TITLES = {}, {}
for _r in ROOMS.replace("\\\\", "\\").strip().split("\n"):
    _c = _r.split("|"); AREAS[_c[0]] = tuple(int(v) for v in _c[7].split(",")); TITLES[_c[0]] = _c[2]
AREAS["kurulum"], TITLES["kurulum"] = (-330, 950, 660, 230), "ÜCRETSİZ_FULL_KURULUM.EXE (yanıt vermiyor)"
# cubuk rengi, zemin ustu, zemin alti
LOOK = {"otlak": ("3f8a3a", "6fb53f", "7a5234"), "bahce": ("c04a86", "b8674a", "6a3a3c"), "selale": ("1f6fae", "5f7f9a", "33486a"), "zip": ("5a3f9a", "6a5a86", "352a52"), "kurulum": ("2a2f9c", "8a5a4a", "4a2c3c")}
# Raflar oyundakiyle ayni: iceri uzaklik, genislik, yukseklik
## Bu odalarin resimleri tools/build_kat3_oda.py'dedir; bant ve cakisma tools/build_kat4.py'dedir. Burada yalniz kesitteki delikleri acilir.
ELSEWHERE = ("galeri", "tuval", "bant", "cakisma")
LEDGES = {"otlak": [(372, 84, 52)], "bahce": [(322, 68, 54)], "selale": [(182, 54, 54), (268, 104, 56), (354, 58, 54), (430, 112, 60), (346, 160, 50)],
          "zip": [(212, 52, 52), (300, 100, 60), (392, 56, 50), (456, 104, 48)], "kurulum": [(125, 56, 76), (330, 84, 76), (535, 56, 76)]}


def P(v): return int(round(v * 1.5))


def write_on(im, x, y, word, c, k=1, center=True):
    pen = ImageDraw.Draw(im)
    if center: x -= (sum(cells(ch)[1] for ch in word) - 1) * k // 2
    for ch in word:
        dots, step = cells(ch)
        for dx, dy in dots: pen.rectangle([x + dx * k, y + dy * k, x + dx * k + k - 1, y + dy * k + k - 1], fill=rgb(c))
        x += step * k


def slab(d, x0, y0, x1, y1, c):
    """Pahli kutu."""
    t = ramp(c)
    d.rectangle([x0, y0, x1, y1], fill=rgb(INK)); d.rectangle([x0 + 1, y0 + 1, x1 - 1, y1 - 1], fill=t[2])
    d.rectangle([x0 + 1, y0 + 1, x1 - 1, y0 + 3], fill=t[4]); d.rectangle([x0 + 1, y1 - 4, x1 - 1, y1 - 1], fill=t[1])


def back(key):
    x, y, w, h = AREAS[key]
    W, H = P(w + 40), P(h + 16)
    rng = random.Random(len(key) + w)
    tops = {"otlak": ("6fb6f0", "d8f2ff"), "bahce": ("f08ab8", "ffe6d2"), "selale": ("123a66", "6fc0e0"), "zip": ("1c1436", "4a3a7c"), "kurulum": ("141a78", "6a86ff")}[key]
    s = Scene(W, H, 4).sky([(0, tops[0]), (H, tops[1])], 26, 10, 2)
    if key in ("otlak", "bahce"):
        for i in range(5): s.bank([(i * W // 5 + 20, H * .3 + rng.randrange(-30, 30)), (i * W // 5 + 110, H * .3 + rng.randrange(-30, 30))], "ffffff", 20, i, 2, .25)
        for i, (c, haze) in enumerate((("7ab86a", .45), ("5a9f4a", .25), ("468a3c", .08))): s.ridge(int(H * (.68 + i * .10)), 46 - i * 8, 120, c if key == "otlak" else mix(c, "c04a86", .35), 5 + i, haze)
    d = ImageDraw.Draw(s.im)
    if key == "otlak":
        for bx, k in ((150, 3), (430, 4), (620, 2)):  # klasor ahirlar
            by = int(H * .74)
            d.rectangle([bx, by - 14 * k, bx + 10 * k, by - 11 * k], fill=rgb("c08a34")); d.rectangle([bx, by - 12 * k, bx + 24 * k, by], fill=rgb("e0ac48")); d.rectangle([bx + 9 * k, by - 7 * k, bx + 15 * k, by], fill=rgb("7a4a24"))
        write_on(s.im, 478, int(H * .74) - 40, "AHIR", "7a4a24")
    elif key == "bahce":
        for i in range(0, W, 74): d.line([i, 0, i, H], fill=rgb("f6e6ea"), width=5); d.line([i + 5, 0, i + 5, H], fill=rgb("a8607e"), width=1)
        for j in (70, 170): d.line([0, j, W, j], fill=rgb("f6e6ea"), width=4)
        write_on(s.im, 300, 96, "REKLAMSIZ BÖLGE", "a8306a", 2)
    elif key == "selale":
        for i in range(150):
            a, c = rng.randrange(60, W - 60), rng.choice(("a8e0f4", "4a9cc8", "d8f6ff", "2f78ac"))
            d.line([a, rng.randrange(-40, H), a, rng.randrange(40, H)], fill=rgb(c), width=rng.randrange(1, 5))
        for i in range(220): write_on(s.im, rng.randrange(20, W - 20), rng.randrange(20, H - 16), rng.choice("01"), rng.choice(("e8fbff", "2f78ac")))
        for a in (90, W // 2, W - 110): slab(d, a - 46, -4, a + 46, 40, "5b6f8c")
        write_on(s.im, W // 2, 24, "İNDİR", "f2fbff")
    elif key == "zip":
        for i in range(26):
            a, t = rng.randrange(W), rng.randrange(30, 110)
            d.polygon([(a - 16, 0), (a + 16, 0), (a, t)], fill=ramp("5a4a90")[rng.randrange(1, 3)]); a = rng.randrange(W); d.polygon([(a - 20, H), (a + 20, H), (a, H - t)], fill=ramp("4a3a78")[rng.randrange(1, 3)])
        for i in range(0, W, 14): d.rectangle([i, 58 + (i // 14 % 2) * 6, i + 8, 72 + (i // 14 % 2) * 6], fill=rgb("c9a24a"))
        write_on(s.im, 320, 150, "ŞİFRE: 1234", "9a8cd0", 2)
    else:
        slab(d, 210, 60, W - 210, H - 70, "c9c4dc"); d.rectangle([214, 64, W - 214, 86], fill=rgb("2a3fd0")); write_on(s.im, W // 2, 70, "KURULUM SİHİRBAZI", "ffffff", 1)
        d.rectangle([250, 150, W - 250, 176], fill=rgb(INK)); d.rectangle([253, 153, W - 270, 173], fill=rgb("4fc04a")); write_on(s.im, W // 2, 116, "Bitmek üzere (3 yıldır)", "3a3048", 2); write_on(s.im, W // 2, 158, "%99", "ffffff", 2)
        for a, word in ((W - 420, "< GERİ"), (W - 310, "İLERİ >")): slab(d, a - 48, H - 116, a + 48, H - 86, "b0a8c8"); write_on(s.im, a, H - 105, word, "3a3048")
        for side in (0, 1):
            for i in range(9): c = ramp("a02a4a")[1 + i % 3]; a = i * 17; d.rectangle([a if not side else W - a - 17, 0, a + 17 if not side else W - a, H - i * 9], fill=c)
    s.settle("2a2048", .10, .06)
    s.finish(150).convert("RGB").save(os.path.join(ART, "oda_%s_arka.png" % key))


def middle(key):
    """Pano duvari, raflar ve on esyalar; raflarin ustu carpisma cizgisiyle ayni yerdedir."""
    x, y, w, h = AREAS[key]
    W, H = P(w), P(h)
    im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
    flip = x < 0 and key != "kurulum"
    at = lambda v: W - P(v) if flip else P(v)
    wood = {"otlak": "a8703c", "bahce": "c08a9a", "selale": "5b6f8c", "zip": "5a4a80"}.get(key)
    if wood:  # dosya, yuva ve panolarin asili durdugu duvar
        a, b = sorted((at(12), at(140)))
        for i in range(a, b, 16): slab(d, i, H - 150, i + 16, H, mix(wood, INK, .28 + .08 * ((i // 16) % 2)))
        slab(d, a - 6, H - 160, b + 8, H - 148, wood)
    for n, (dist, wide, tall) in enumerate(LEDGES[key]):
        a, b, top = at(dist) - P(wide) // 2, at(dist) + P(wide) // 2, H - P(tall)
        if key == "otlak":
            for row, count in ((0, 3), (1, 3)):
                for i in range(count):
                    q = (b - a) // count; cx = a + q * i + q // 2; cy = H - 20 - row * 37
                    d.ellipse([cx - 21, cy - 19, cx + 21, cy + 19], fill=rgb(INK)); d.ellipse([cx - 19, cy - 17, cx + 19, cy + 17], fill=ramp("e0c070")[3 - row % 2]); d.arc([cx - 12, cy - 10, cx + 12, cy + 10], 0, 300, fill=ramp("e0c070")[1], width=2); d.arc([cx - 5, cy - 4, cx + 5, cy + 5], 40, 340, fill=ramp("e0c070")[1], width=2)
            slab(d, a, top, b, top + 7, "f0d488")
        elif key == "kurulum":
            for leg in (a + 14, b - 20): slab(d, leg, top + 8, leg + 7, H, "5a5478")
            slab(d, a, top, b, top + 22, "e8e2d0"); slab(d, a + 6, top + 5, a + 20, top + 18, "ffffff"); d.line([a + 9, top + 11, a + 12, top + 15, a + 18, top + 6], fill=rgb("2f9a3a"), width=2); write_on(im, (a + b) // 2 + 10, top + 8, "KABUL", "3a3048")
        elif key == "bahce" or key == "zip":
            c = "b07a4a" if key == "bahce" else "7a5ab0"
            slab(d, a + 4, top + 6, b - 4, H, c); slab(d, a, top, b, top + 9, mix(c, "ffffff", .2))
            if key == "zip":
                for i in range(top + 14, H - 6, 8): d.rectangle([(a + b) // 2 - 7 + (i // 8 % 2) * 6, i, (a + b) // 2 + 1 + (i // 8 % 2) * 6, i + 4], fill=rgb("d8b04a"))
            else: write_on(im, (a + b) // 2, top + 34, "ÇEREZ GÜBRESİ", "fff0d8")
        else:
            rng = random.Random(n); pts = [(a, top), (b, top)] + [(b - rng.randrange(2, 14), top + (H - top) // 2), (b - 4, H), (a + 4, H), (a + rng.randrange(2, 14), top + (H - top) // 2)]
            t = ramp(("5f7f9a", "54708c", "6a88a0")[n % 3]); d.polygon(pts, fill=t[2], outline=rgb(INK)); d.polygon([(a, top), (b, top), (b - 8, top + 9), (a + 8, top + 9)], fill=t[4])
            for i in range(5): u, v = rng.randrange(a + 14, b - 18), rng.randrange(top + 18, H - 6); d.line([u, v, u + 9, v + 3], fill=t[1], width=2)
    signs = {"otlak": (200, "NEREYE? (o da bilmiyor)", "a8703c"), "bahce": (452, "X'E BASMAYINIZ", "c04a86"), "selale": (150, "YÜZMEK ÜCRETLİ", "3f6f9c"), "zip": (168, "YENİ KLASÖR (3) RIP", "6a5a86"), "kurulum": (40, "FULL + CRACK", "b0743c")}
    dist, word, c = signs[key]
    cx = at(dist); half = sum(cells(ch)[1] for ch in word) // 2 + 7
    slab(d, cx - 3, H - 36, cx + 3, H, mix(c, INK, .4)); slab(d, cx - half, H - 56, cx + half, H - 36, c); write_on(im, cx, H - 50, word, "fff6e0")
    if key == "kurulum":  # devami kapisi
        slab(d, P(600), H - 96, P(644), H, "3a3468"); slab(d, P(605), H - 88, P(639), H, "20183c"); write_on(im, P(622), H - 60, "KİLİTLİ", "9a8cff")
    rng = random.Random(9); g = ramp(LOOK[key][1])
    for i in range(0, W, 4):
        if rng.random() < (.8 if key == "otlak" else .3): q = rng.randrange(4, 12); d.polygon([(i, H), (i + 4, H), (i + 2 + rng.randrange(-3, 4), H - q)], fill=g[rng.randrange(1, 5)])
    im.save(os.path.join(ART, "oda_%s_orta.png" % key))


def frame(key):
    x, y, w, h = AREAS[key]
    bar_c, top, low = LOOK[key]
    W, bar, side, floor_ = P(w + 16), P(18), P(8), P(h + 4)
    im = Image.new("RGBA", (W, floor_ + 24)); d = ImageDraw.Draw(im); door = floor_ - P(46)
    for edge in (0, W - side):
        open_ = (edge == 0) == (x > 0) and key != "kurulum"
        slab(d, edge, bar - 3, edge + side - 1, door if open_ else floor_, "d9cdb8")
    slab(d, 0, 0, W - 1, bar - 1, "d9cdb8")
    for i in range(4, W - 4): d.line([i, 4, i, bar - 6], fill=mix(bar_c, "ffffff", .4 * (i * 12 // W) / 12))
    d.rectangle([11, 8, 25, 19], fill=rgb("f0c050")); write_on(im, 32, 10, TITLES[key], "ffffff", 1, False)
    slab(d, W - 26, 5, W - 10, 21, "d8483a"); d.line([W - 21, 9, W - 15, 17], fill=rgb("ffffff"), width=2); d.line([W - 15, 9, W - 21, 17], fill=rgb("ffffff"), width=2)
    rng = random.Random(3); g, q = ramp(top), ramp(low)
    for i in range(24): d.line([0, floor_ + i, W, floor_ + i], fill=g[4] if i < 2 else g[3] if i < 5 else g[2] if i < 8 else q[2] if i < 16 else q[1])
    for i in range(W // 3): a, b = rng.randrange(W), rng.randrange(6, 22); d.rectangle([a, floor_ + b, a + rng.randrange(2, 9), floor_ + b + 1], fill=rng.choice((g[1], q[3], q[0])))
    im.save(os.path.join(ART, "oda_%s_cerceve.png" % key))


def earth():
    """Kesit: ustte gorev cubugu, altta dosya katmanlari; odalarin yeri delik, boslugun ici dolu."""
    # Boy karo karo buyur (karo 260 mantik pikseli): en alttaki odanin tabanindan biraz asagi iner.
    last = max(y + h for x, y, w, h in AREAS.values())
    W, H, ox = 2280, P(260 * math.ceil((last + 200) / 260)), 1140
    rng = random.Random(3)
    im = Scene(W, H, 5).sky([(0, "8a6f86"), (620, "5f5f9c"), (1300, "4d4a80"), (1950, "3a3360"), (H, "2c2450")], 60, 10, 3).im
    d = ImageDraw.Draw(im); y = 40
    while y < H:
        thick, x = rng.choice((3, 4, 6, 9)), -rng.randrange(80)
        while x < W:
            w = rng.randrange(40, 190); k = rng.uniform(-.24, .24); c = mix(im.getpixel((max(0, min(W - 1, x)), min(H - 1, y + 1))), "efe2d0" if k > 0 else "1c1230", abs(k)); v = y + int(3 * math.sin(x * .006 + y * .01))
            if rng.random() < .82: d.rectangle([x, v, x + w - 2, v + thick - 1], fill=c); d.line([x, v, x + w - 2, v], fill=mix(c, "ffffff", .14)); d.line([x, v + thick, x + w - 2, v + thick], fill=mix(c, INK, .5))
            x += w
        y += thick + rng.choice((1, 2, 5))
    wires = ("c8503c", "3f8fc0", "d0a038", "5fae5a", "8a5ac0", "3f8fc0")
    for i, c in enumerate((wires * 4)[:H // 325]):  # kablolar
        pts = [(a, 200 + i * 290 + 60 * math.sin(a * .004 + i * 2) + 18 * math.sin(a * .017 + i)) for a in range(0, W + 20, 12)]
        for size, k in ((12, 0), (8, 1), (3, 3)): d.line(pts, fill=mix(ramp(c)[k], "50406a", .3), width=size, joint="curve")
    im.paste(rgb("241a38"), (0, 0), steps(field(W, H, 40, 13, 3, 1.6).point([int(max(0, min(1, (v / 255 - .5) * 3)) * 130) for v in range(256)]), 5))
    holes, tunnel = Image.new("L", (W, H)), Image.new("L", (W, H))
    for x, y, w, h in AREAS.values(): ImageDraw.Draw(holes).rectangle([ox + P(x), P(y), ox + P(x + w) - 1, P(y + h) - 1], fill=255)
    t = ImageDraw.Draw(tunnel); t.rectangle([ox - 66, 0, ox + 65, P(950) - 1], fill=255); t.rectangle([ox - 66, P(1180), ox + 65, P(last + 26)], fill=255)
    for key, (x, y, w, h) in AREAS.items():
        if key != "kurulum": a, b = (44, 52) if x > 0 else (-52, -44); t.rectangle([ox + P(a), P(y + h - 46), ox + P(b) - 1, P(y + h) - 1], fill=255)
    solid = ImageChops.lighter(holes, tunnel)
    near = solid.resize((W // 8, H // 8)).filter(ImageFilter.GaussianBlur(11)).resize((W, H), Image.BICUBIC)
    im.paste(rgb("140d26"), (0, 0), steps(near.point([int(max(0, .66 - v / 255 * 1.9) * 255) for v in range(256)]), 12))
    im.paste(rgb("1a1030"), (0, 0), ImageChops.subtract(solid.filter(ImageFilter.MaxFilter(7)), solid))
    wall = Image.new("RGB", (W, H), rgb("2f2a52")); d = ImageDraw.Draw(wall)
    for row in range(0, P(last + 40), 18):
        for k in range(5): x = ox - 90 + k * 44 + (row // 18 % 2) * 22; slab(d, x, row, x + 43, row + 17, ("4a4478", "544c80", "3f3a68")[(k * 7 + row // 18 * 5) % 3])
    for v in [*range(100, 950, 100), *range(1300, last, 100)]: write_on(wall, ox + 40, P(v) - 4, str(v), "a99ad8")
    for v, words in ((140, "AŞAĞIDA SLOP VAR"), (330, "DÜŞEN DİZİN"), (530, "İTMEYİNİZ ÇEKİNİZ"), (740, "WIFI ÇEKMİYOR"), (880, "BEDAVA! BEDAVA!"), (1230, "BURASI PLANDA YOKTU"), (1420, "BOYA KOKUYOR"), (1640, "PARMAK SAYMAYINIZ"), (1860, "FİŞİ ÇEKMEYİN"), (2150, "GÜNCELLEME VAR"), (2260, "KAVGA SESİ GELİYOR")):
        for i, word in enumerate(words.split(" ")): write_on(wall, ox - 34, P(v) + i * 11, word, "a99ad8")
    im.paste(wall, (0, 0), tunnel)
    out = im.convert("RGBA"); d = ImageDraw.Draw(out)
    for i in range(39): d.line([0, i, W, i], fill=mix("7aa0f6" if i < 3 else "5c86e8", "2d4cb4", i / 39))
    d.rectangle([0, 39, W, 44], fill=rgb("16204e"))
    slab(d, ox - 580, 4, ox - 456, 35, "4fae4a"); write_on(out, ox - 518, 11, "başlama", "f6fff0", 2)
    for x, w, word in ((-440, 110, "Çöp (boş)"), (-322, 110, "slop.exe"), (118, 130, "Avlanıyor... %3"), (260, 104, "Buldok.doc")): slab(d, ox + x, 6, ox + x + w, 34, "4a74dc"); write_on(out, ox + x + w // 2, 16, word, "f2f6ff")
    slab(d, ox + 440, 2, ox + 588, 37, "3aa0e0"); write_on(out, ox + 514, 11, "03:00", "f2faff", 2)
    out.paste(im.crop((ox - 66, 0, ox + 66, 46)), (ox - 66, 0))
    for side in (-72, 66): d.rectangle([ox + side, 0, ox + side + 6, 46], fill=rgb("f0c040"))
    out.putalpha(ImageChops.invert(ImageChops.subtract(holes, tunnel))); out.save(os.path.join(ART, "kesit.png"))


def desk():
    """Duvar kagidi: tepeler ve Disket'in calinan alti bacakli kedisi (filmlerdeki cizgi, td_flashback.gd _cat). Iki yaninda masaustu simgeleri."""
    W, H = 1700, 760
    s = Scene(W, H, 8).sky([(0, "3f7fe0"), (430, "bfe6ff"), (H, "e8f8ff")], 40, 16, 3)
    for i in range(9): s.bank([(i * 200 + 20, 170 + 50 * (i % 3)), (i * 200 + 150, 160 + 50 * (i % 3))], "ffffff", 30, i, 2, .15)
    for i, c in enumerate(("7cc05a", "5fae48", "4c9a3c")): s.ridge(500 + i * 55, 90 - i * 20, 300, c, 6 + i, .3 - i * .12)
    d = ImageDraw.Draw(s.im); cx, cy = W // 2 + 40, 372
    def scribble(points, width=6):
        path = [(cx - 14 + x * 1.5, cy - 14 + y * 1.5) for x, y in points]
        d.line(path, fill=rgb("3c3a48"), width=width, joint="curve")
        for x, y in path: d.ellipse([x - width / 2 + .5, y - width / 2 + .5, x + width / 2 - .5, y + width / 2 - .5], fill=rgb("3c3a48"))
    round_ = lambda x, y, w, h: [(x + math.cos(i * math.tau / 28) * w, y + math.sin(i * math.tau / 28) * h) for i in range(29)]
    for x, y, w, h in ((20, 16, 66, 30), (-62, -18, 31, 27)):
        d.polygon([(cx - 14 + px * 1.5, cy - 14 + py * 1.5) for px, py in round_(x, y, w, h)], fill=rgb("fff4dc")); scribble(round_(x, y, w, h))
    for e in (-1, 1):
        scribble([(-62 + e * 26, -34), (-62 + e * 28, -66), (-62 + e * 8, -43)]); scribble(round_(-62 + e * 11, -22, 2, 2.4), 5)
        for w in range(2): scribble([(-62 + e * 14, -10 + w * 5), (-62 + e * 44, -16 + w * 11)], 3)
    for i in range(6): x = -34 + i * 21; scribble([(x, 44), (x - 3 + i % 2 * 5, 74), (x - 10 + i % 2 * 5, 76)])
    scribble([(84, 6), (108, -12), (102, -40), (116, -56)]); scribble([(-72, -8), (-66, -3), (-61, -9), (-55, -3), (-50, -8)], 4)
    write_on(s.im, cx, cy + 116, "çizen: ANA MODEL", "8c1f18", 2)
    for i, (word, c) in enumerate((("Bilgisayarım", "b8c4dc"), ("yeni klasör", "f0c050"), ("yeni klasör (2)", "f0c050"), ("ödev_SON", "ffffff"), ("ödev_SON2", "ffffff"), ("virüs değil", "e0503c"))):
        x, y = W // 2 + (-330 if i < 3 else 330), 250 + i % 3 * 92; slab(d, x - 20, y, x + 20, y + 34, c); write_on(s.im, x + 1, y + 43, word, "1c2444"); write_on(s.im, x, y + 42, word, "ffffff")
    s.finish(190).convert("RGB").save(os.path.join(ART, "masaustu.png"))


def bits():
    s = Lab3(40, 48, "7fd6ff", .2)
    for x in (-13, 13): s.brick(x, 0, 0, 2.6, 40, 2.4, "c98a4e", 1.2)
    for y in (-18, -6, 6, 18): s.fresh().bone((-15, y, 2.5), (15, y, 2.5), "f0c23a", 1.9)
    s.bake(ao=.2).cut(True, False).pages(border=False)[0].save(os.path.join(ART, "merdiven.png"))
    im = Image.new("RGBA", (54, 18)); d = ImageDraw.Draw(im); slab(d, 0, 1, 53, 9, "b0743c"); d.polygon([(40, 10), (53, 10), (53, 17)], fill=rgb("5b6078")); im.save(os.path.join(ART, "sahanlik.png"))
    im = Image.new("RGBA", (132, 82)); d = ImageDraw.Draw(im)
    for x in (8, 121): d.line([x, 0, x, 72], fill=rgb("d8c08a"), width=2)
    slab(d, 0, 69, 131, 80, "a86a38"); slab(d, 88, 40, 116, 60, "f0c23a"); d.line([102, 60, 102, 69], fill=rgb("8d93ac"), width=2); write_on(im, 102, 42, "USTA", "3a2434"); write_on(im, 102, 51, "YOK", "3a2434"); im.save(os.path.join(ART, "iskele.png"))


JOBS = {"kesit": earth, "masaustu": desk, "parca": bits}
for _key in AREAS:
    if _key not in ELSEWHERE: JOBS["arka_" + _key], JOBS["orta_" + _key], JOBS["cerceve_" + _key] = (functools.partial(f, _key) for f in (back, middle, frame))


def paint(name):
    JOBS[name](); return name


if __name__ == "__main__":
    want = sys.argv[1:] or ["veri", "resim"]
    if "veri" in want: data()
    names = [n for n in JOBS if "resim" in want or n in want]
    if names:
        with Pool(min(8, len(names))) as pool: print("cizildi", *pool.imap_unordered(paint, names))