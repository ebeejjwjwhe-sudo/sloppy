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
# Katlar. Geliştirmeleri, kural ve kombo yazıları scripts/w3/kat/w3_kat_<id>.gd içindedir.
# id|ad|yol|para|para sayfasi|renk|kural|alan|kapi|basamak|ortam|isik|muzik|oda resmi|fiyat carpani|sayi gelistirmesinin dikligi|sayi gelistirmesinin ek carpani (tempo; ucubeler uymaz)
ROOMS = """
gol|İndirme Gölü|C:\\İndirilenler|TOHUM|tohum|7ee05a|tekrar|-532,56,480,260|0|5|6f86b8|bfe8ff|run_2|selale|1|1|1
parkur|Parkur Salonu|C:\\Oyunlar|TIK|tik|ffd84a|yercekimsiz|52,250,480,224|110|5|8a80b0|ffd0e6|run_1|bahce|1|1|1
poligon|Slop Poligonu|C:\\Resimlerim\\Altı Parmak|YALDIZ|yaldiz|ffc45a|kavga|-552,400,500,240|150|5|7c6896|ffd8ec|run_0|galeri|1.3|1.3|1.7
maden|Dev Madeni|C:\\Resimlerim\\gülümse_son(2).png|DİŞ|dis|8fdcff|bulasma|52,600,500,224|230|5|8c6480|ffd0c0|run_1|agiz|2.7|1.3|2.2
kuzu|Kuzuların İntikamı|C:\\Masaüstü\\Kısayollar|YAMA|yama|ffa94d|yuvarla|-532,1240,480,194|900|5|6a6aa0|fff0b8|run_0|otlak|4|1.4|4
piyango|Sistem Piyangosu|C:\\Program Dosyaları\\Çakışmalar|HATA|hata|ff5c5c|miknatis|52,1360,500,260|1375|5|6a4868|ffc8c8|run_1|cakisma|5|1.35|3
bufe|Slop Büfe|C:\\Program Dosyaları\\Güncelleme|ÇEREZ|cerez|e8a45a|buyume|-552,1560,500,240|1750|5|5c6c90|ffe2b8|run_2|bant|6|1.4|4.5
etiket|Etiket Sökme|C:\\Masaüstü\\altında ne var|LEKE|leke|ff8fc0||52,1720,500,260|2300|5|7a6ca0|fff0c8|run_0|tuval|7|1.4|4.5
beyan|Beyan Esastır|C:\\Sistem\\Gümrük|PUL|pul|5fe0c0||-552,1920,500,240|2900|5|5c7288|ffe8c0|run_1|gumruk|8|1.6|6
asfalt|Akordiyon Asfalt|C:\\Sistem\\Sürücüler|JANT|jant|ff8a5c||52,2080,500,260|3500|5|8a6a9c|ffdcb8|run_2|garaj|9|1.6|6
hece|Hece Haczi|C:\\Sistem\\Sesler|HECE|hece|ff7496||-552,2240,500,240|4200|5|6a5c94|ffd8e4|run_0|reji|10|1.6|6
gulle|Buldok Güllesi|C:\\Sistem\\Yedekler\\buldok(2)|KEMİK|kemik|ffe2a0||52,2400,500,260|3200|5|7a5c80|ffe0c8|run_1|ornek|11|1.6|6
ust|Üst Üste|C:\\Masaüstü\\pencere\\pencere|PİKSEL|piksel|7fd0ff||-552,2560,500,240|3600|5|5a5c98|e0d4ff|run_2|ekranlar|12|1.6|6
ameliyat|Çift Tık Ameliyatı|C:\\Sistem\\Onarım\\hasta|HAP|hap|8fe0c8||52,2720,500,260|4000|5|4a7a80|d8fff4|run_0|klinik|13|1.6|6
korku|Sen Bak Ben Korkayım|C:\\Sistem\\Kamera\\gece|PİL|pil|b79bff||-552,2880,500,240|4400|5|4a4478|e8dcff|run_1|nobet|14|1.6|6
nakliyat|Kırık Dökük Nakliyat|C:\\Sistem\\Taşınanlar\\kargo|KOLİ|koli|f0b070||52,3040,500,260|4800|5|8a6a58|ffe8c8|run_2|depo|15|1.6|6
kale|Bizim Kale Kaçtı|C:\\Sistem\\Fikstür\\deplasman|KUPA|kupa|ffd24a||-552,3200,500,240|5200|5|4a8a6a|e8ffd8|run_0|stad|16|1.6|6
gures|Altı Parmak Serbest|C:\\Sistem\\Ring\\serbest|KEMER|kemer|ff8a5a||52,3360,500,250|5600|5|7a4a7e|ffd8e8|run_1|ring|17|1.6|6
muze|Müze Hırsızı|C:\\Sistem\\Müze\\dokunma|MUZ|muz|ffe14a||-552,3530,500,240|6000|0|7a4a5e|ffe8c8|run_0|sergi|18|1.6|6
"""

# Parkurların yeri ve rengi: eski odaların dış yanı (sıra W3Tracks.LIST). Yalnız alan, renk ve ışık okunur.
PISTS = """
otlak|Kısayol Otlağı|C:\\Masaüstü\\Kısayollar|TIK|tik|ffd84a|yuvarla|-532,56,480,194|0|6|3|1.22|1|4|8f8fb4|fff0b8|run_0|45|2.1|.30
bahce|Pencere Bahçesi|C:\\Masaüstü\\Açılır Pencereler|ÇEREZ|cerez|e8a45a|buyume|52,206,480,224|14|6|6|1.20|1|10|8a80b0|ffd0e6|run_1|70|2.1|.24
selale|İndirme Şelalesi|C:\\İndirilenler|TOHUM|tohum|7ee05a|tekrar|-532,420,480,260|60|6|10|1.22|1|22|6f86b8|bfe8ff|run_2|90|2.1|.24
zip|Zip Mağarası|C:\\İndirilenler\\yeni klasör (4)|DİŞ|dis|8fdcff|bulasma|52,626,500,224|200|6|30|1.32|1|46|7468ac|ffd07a|run_1|110|2.1|.18
galeri|Altı Parmak Galerisi|C:\\Resimlerim\\Altı Parmak|YALDIZ|yaldiz|ffc45a||-552,1240,500,240|6800|9|360|1.24|1|140|7c6896|ffd8ec|run_0|1560|2.0|.22
tuval|Boş Tuval|C:\\Resimlerim\\adsiz_katman.png|LEKE|leke|ff8fc0||52,1440,500,260|5400|9|450|1.24|1|225|6e849c|e6fff9|run_1|1800|2.0|.20
bant|Güncelleme Bandı|C:\\Program Dosyaları\\Güncelleme|YAMA|yama|ffa94d||-552,1860,500,240|7200|10|540|1.25|1|360|5c6c90|ffe2b8|run_2|2100|2.0|.20
cakisma|Çakışma Arenası|C:\\Program Dosyaları\\Çakışmalar|HATA|hata|ff5c5c||52,2090,500,260|9600|10|660|1.25|1|570|6a4868|ffc8c8|run_1|2400|2.0|.18
cop|Geri Dönüşüm Kutusu|C:\\Geri Dönüşüm|TIK|tik|a8e86a||-552,2900,500,240|0|6|3|1.2|1|4|5f8a78|e8ffd0|run_2|45|2|.2
mavi|Mavi Ekran|C:\\KAÇ|ÇEREZ|cerez|8fc4ff||52,3000,500,240|0|6|3|1.2|1|4|4a62a8|d0e4ff|run_1|45|2|.2
ray|İndirme Rayı|C:\\İndirilenler\\hızlı|TOHUM|tohum|7ee0c0||-552,3700,500,240|0|6|3|1.2|1|4|3f7a88|c8fff0|run_0|45|2|.2
ters|Ekran Döndü|C:\\İndirilenler\\ters|DİŞ|dis|ffc06a||52,3800,500,240|0|6|3|1.2|1|4|9a6a58|ffe6c0|run_2|45|2|.2
bekci|Gece Bekçisi|C:\\Resimlerim\\gece|YALDIZ|yaldiz|ffc45a||-552,4500,500,240|0|6|3|1.2|1|4|5a5478|ffe0b0|run_1|45|2|.2
punto|Yazı Boyutu 72|C:\\Resimlerim\\yazı|LEKE|leke|e3be86||52,4600,500,240|0|6|3|1.2|1|4|a08468|fff0d8|run_0|45|2|.2
buz|Yanıt Vermiyor|C:\\System32\\bekle|YAMA|yama|a8e4ff||-552,5300,500,240|0|6|3|1.2|1|4|6890a8|e0f8ff|run_2|45|2|.2
sistem|System32|C:\\System32|HATA|hata|ff6a5c||52,5400,500,240|0|6|3|1.2|1|4|7a3c48|ffc8b8|run_1|45|2|.2
"""

# id|ad|aciklama|para|ucret|buyume|en cok|onceki|etki|deger|kac oda acik
CARDS = """
klasor|Yeni Klasör|Her büyük av boş bir klasörle başlar. Bütün gelir +%10.|tohum|15|1|1||gelir|.10|0
bileme|Bileği Taşı|Her katta vuruş +%20: tüfek, kazma, çan, Boss bıçağı. Mouse altlığına sürtülerek yapılır.|tohum|40|1.9|6|klasor|hasar|.20|0
uzun|Uzun İmleç|Menzil +%10: bıçak, mıknatıs, patlama. Boyut önemliymiş.|tohum|70|2.2|3|bileme|menzil|.10|0
cifttik|Çift Tık|Ateş, kazı, sarma, servis ve bıçak %8 daha hızlı. İşletim sistemi yetişmeye çalışıyor.|tik|24|1.8|5|bileme|hiz|.08|0
sagtik|Sağ Tık|Her kazancın +%5 ihtimalle iki kat öder. Menüsü de var.|tik|50|1.8|5|cifttik|kritik|.05|0
ucuncu|Kes, Kes, Kes|Her üçüncü kazancın iki kat öder. Boss'ta her üçüncü kesiş kocamandır.|tik|90|1|1|cifttik|ucuncu|1|0
surukle|Sürükle ve Bırak|Boss dövüşünde aşağı keserek inersen yer sarsılır.|yaldiz|40|1|1|ucuncu|dalis|1|0
kesctrl|Ctrl+X|[Shift] ile ileri atıl, yolundakini kes. Zaten atılıyorsan iki kat çabuk dolar.|yaldiz|80|1|1|sagtik|atilma|1|0
ram|Ek RAM|Bir kopya daha yapıştırırsın (+64 KB). Tarayıcı fark etmesin.|tik|60|7|2|klasor|ram|1|0
kalite|Yüksek Kalite|Yapıştırdığın kurallar %15 daha güçlü.|tik|80|1.9|5|ram|kural|.15|0
kasif|Meraklı Kopya|Yeni karışım bulunca iki kat ödül.|tohum|220|1|1|ram|kasif|1|0
cig|Kartopu Etkisi|Yapıştırdığın bütün kurallar %10 daha güçlü. Yuvarlandıkça büyüyor.|tohum|400|2|4|kalite|kural|.10|0
sinirsiz|Sınırsız Büyüme|Yapıştırdığın bütün kurallar %8 daha güçlü. Sınır koyan klasör silindi.|tik|200|2|4|kalite|kural|.08|0
yanki|Yankının Yankısı|Yapıştırdığın bütün kurallar %10 daha güçlü. güçlü. güçlü.|yaldiz|90|2|4|kalite|kural|.10|0
salgin|Bağışıklık Yok|Yapıştırdığın bütün kurallar %10 daha güçlü. Aşısı yok.|dis|50|2.4|3|kalite|kural|.10|0
mama|Kuru Mama|Yavrular +%25 kazanır. Ambalajında 'ödül .zip' yazıyor.|tohum|110|1.8|6|klasor|yavru|.25|0
tasma|Tasmayı Çöz|Yavrular +%30 kazanır, terbiyeleri -%30.|tik|120|1.9|5|mama|yavru|.30|0
kardes|Kardeşi de Gelsin|Açık her katta bir bedava yavru daha.|yaldiz|110|4|2|tasma|kardes|1|0
iz|İz Sürme|Nadir balık, nadir maden, altın hedef: hepsinin şansı +%50.|tohum|260|2|4|mama|nadir|.5|0
kemik|Gömülü Kemik|Alt katlar üsttekileri %20 daha çok büyütür.|dis|40|2|5|tasma|derin|.20|0
yagli|Yağlı Merdiven|%10 daha hızlı koş, tırman, kay.|tohum|50|1.9|3|klasor|kosu|.10|0
geri|Geri Al|Havada bir kez daha zıpla. Ctrl+Z ayak için.|tohum|130|1|1|yagli|zipla|1|0
kacak|Kaçak İşçilik|Kapılar %8 ucuz. Ustası sigortasız.|tik|45|1.9|5|yagli|kapi|.08|0
toptan|Toptan Alım|Bütün kat tezgâhları %6 ucuz.|tik|110|1.9|5|kacak|pano|.06|0
yedek|Yedek Al|Bir şey sana çarpınca artık para düşürmezsin.|yaldiz|60|1|1|geri|yedek|1|0
kask|Sektör Kalkanı|Boss dövüşünde ve KUZU gecesinde bir can daha.|dis|40|1.9|3|yedek|can|1|0
parlak|Ekran Parlaklığı|Fenerin +%15 uzağı görür (maden dahil), bütün gelir +%8.|dis|35|1.9|4|toptan|isik|.15|0
varak|Altın Varak|Bıçağı yaldıza batırdın, +%25 hasar. Çerçeveci hâlâ arıyor.|yama|720|1.8|5|uzun|hasar|.25|5
altin_kopru|Altın Kısayol Ağı|Bulduğun her gizli altın kısayol yavrulara +%3 kazandırır.|yama|1080|1.7|4|iz|kopru_altin|.03|5
katmaniz|Hayalet Katman|Her kazancın havada asılı kalır, az sonra %25'ini bir daha öder.|hata|960|1.9|3|surukle|katmaniz|.25|6
sanalram|Sanal Bellek|Bir kopya daha yapıştırırsın. RAM'in yetmediği yerde hayal gücü var.|hata|2100|1|1|yanki|ram|1|6
gorevyon|Görev Yöneticisi|Canı azalan düşmanın görevi tek dokunuşta sonlanır (%10). Yanıt vermiyordu zaten.|cerez|1440|1.9|2|kesctrl|infaz|.10|7
copcu|Çöpçü Yavru|Yavrular +%35 kazanır. Çöpü değil, çöpün içini topluyorlar.|cerez|1080|1.8|5|kemik|yavru|.35|7
karsivurus|Hızlı Geri Al|Darbe yedikten az sonraki ilk kazancın iki kat öder.|cerez|720|2.1|2|yedek|karsivurus|1|7
imza_bicagi|Sanatçının İmzası|Keşfettiğin her karışım bıçağa +%1 hasar katar, 28'den sonra +%0.4.|cerez|1320|1.7|5|varak|kopru_karisim|.01|7
geri_sar|Geri Sar|Turda düşünce diskete değil, son bastığın sağlam yere dönersin. Tur başına +1 kez.|tik|70|2.6|3|klasor|geri_sar|1|1
hatira|Hatıra Kutusu|Hatıralar %50 daha çabuk birikir. Kutunun içinde başka kutu var.|tohum|180|2.2|2|geri_sar|hatira|.50|1
oldukce|Öldükçe Öğren|Her 10 hatıra bütün gelire +%1 katar (kart başına en çok +%10).|yaldiz|70|2.2|3|hatira|hatirla|.01|2
dal_guc|Kalın Dal|Giydiğin formun iyi yanı %15 daha güçlü.|tik|130|1.9|4|geri_sar|dal_guc|.15|1
dal_bedel|Ucuz Atlattın|Giydiğin formun bedeli %20 daha hafif. Fişini isteme.|yaldiz|75|2|3|dal_guc|dal_bedel|.20|2
tasinir|Taşınabilir Yedek|[R] ile formunu her yerde değiştirirsin. Baki artık cebinde, biraz terliyor.|yaldiz|110|1|1|dal_guc|tasinir|1|2
son_yedek|Son Yedek|Boss dövüşünde son canın gidince bir kez 1 canla geri yüklenirsin.|dis|90|1|1|oldukce|son_yedek|1|3
"""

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
    def room(folder, i, r, look, scale, steep=1, dear=1):
        area = ", ".join(r[7].split(","))
        write(os.path.join(ROOT, folder, f"{i + 1}_{r[0]}.tres"), "resources/w3/w3_room_data.gd", "W3RoomData", [
            ("id", text(r[0])), ("title", text(r[1])), ("look", text(look)), ("path", text(r[2])), ("coin", text(r[3])), ("coin_sheet", text(r[4])), ("coin_tint", color(r[5])), ("rule", text(r[6])),
            ("area", f"Rect2({area})"), ("door_cost", r[8]), ("steps", r[9]), ("worth", 1), ("hp", 1),
            ("ambient", color(r[10 if folder == "rooms" else 14])), ("light", color(r[11 if folder == "rooms" else 15])), ("music", text(r[12 if folder == "rooms" else 16])), ("scale", scale), ("steep", steep), ("dear", dear), ("pup_rate", .10)])
    for i, r in enumerate(rows(ROOMS.replace("\\\\", "\\"))):
        room("rooms", i, r, r[13], *r[14:17])
    for i, r in enumerate(rows(PISTS.replace("\\\\", "\\"))): room("pists", i, r, r[0], 1)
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
    _c = _r.split("|"); AREAS[_c[13]] = tuple(int(v) for v in _c[7].split(",")); TITLES[_c[13]] = _c[2]
AREAS["kurulum"], TITLES["kurulum"] = (-330, 950, 660, 230), "ÜCRETSİZ_FULL_KURULUM.EXE (yanıt vermiyor)"
# cubuk rengi, zemin ustu, zemin alti
LOOK = {"otlak": ("3f8a3a", "6fb53f", "7a5234"), "bahce": ("c04a86", "b8674a", "6a3a3c"), "selale": ("1f6fae", "5f7f9a", "33486a"), "agiz": ("c0406a", "e27a96", "7c2c48"), "kurulum": ("2a2f9c", "8a5a4a", "4a2c3c")}
# Raflar oyundakiyle ayni: iceri uzaklik, genislik, yukseklik
## Bu odalarin resimleri tools/build_kat3_oda.py'dedir; bant ve cakisma tools/build_kat4.py, gumruk tools/build_gumruk.py, garaj tools/build_garaj.py, reji tools/build_reji.py'dedir. Burada yalniz kesitteki delikleri acilir.
ELSEWHERE = ("galeri", "tuval", "bant", "cakisma", "gumruk", "garaj", "reji", "ornek", "ekranlar", "klinik", "nobet", "depo", "stad", "ring", "sergi")
LEDGES = {"otlak": [(372, 84, 52)], "bahce": [(322, 68, 54)], "selale": [(182, 54, 54), (268, 104, 56), (354, 58, 54), (430, 112, 60), (346, 160, 50)],
          "agiz": [(212, 52, 52), (300, 100, 60), (392, 56, 50), (456, 104, 48)], "kurulum": [(125, 56, 76), (330, 84, 76), (535, 56, 76)]}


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
    tops = {"otlak": ("6fb6f0", "d8f2ff"), "bahce": ("f08ab8", "ffe6d2"), "selale": ("123a66", "6fc0e0"), "agiz": ("3a1026", "a83a5c"), "kurulum": ("141a78", "6a86ff")}[key]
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
    elif key == "agiz":  # yapay zekanin cizdigi agiz: gereginden cok dis, uc sira
        d.ellipse([W * .16, H * .2, W * .84, H * 1.15], fill=rgb("1c0814"))
        d.ellipse([W * .3, H * .66, W * .7, H * 1.3], fill=rgb("c8466c")); d.line([W // 2, int(H * .7), W // 2, H], fill=rgb("8c2a4a"), width=4)
        for row, (count, high, tone) in enumerate(((30, 40, "c9a88e"), (22, 58, "e4cdb0"), (15, 78, "f6ead2"))):
            for side in (0, 1):
                for i in range(count):
                    wide = W / count; a = i * wide; arch = math.sin((i + .5) / count * math.pi)
                    y0 = (H * .02 + 46 - row * 26 + arch * 16) if side == 0 else H - (30 - row * 16) - arch * 8
                    tall = high * rng.uniform(.8, 1.15); y1 = y0 + tall if side == 0 else y0 - tall * .7
                    d.rounded_rectangle([a, min(y0, y1), a + wide - 3, max(y0, y1)], 6, fill=rgb(tone), outline=rgb(INK))
                    if rng.random() < .12: d.ellipse([a + wide * .3, (y0 + y1) / 2, a + wide * .6, (y0 + y1) / 2 + 9], fill=rgb("5a3a2c"))
        for i in range(0, W, 24): d.ellipse([i - 6, -22, i + 34, 18 + i // 24 % 2 * 6], fill=ramp("d05678")[2]); d.ellipse([i - 6, H - 14, i + 34, H + 24], fill=ramp("b03e60")[2])
        write_on(s.im, W // 2, int(H * .56), "347 DİŞ (NORMAL)", "ffb8c8", 2)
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
    wood = {"otlak": "a8703c", "bahce": "c08a9a", "selale": "5b6f8c", "agiz": "a04a66"}.get(key)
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
        elif key == "agiz":  # raflar birer azi disidir
            for i in range(max(1, (b - a) // 76)):
                n = max(1, (b - a) // 76); u, v = a + (b - a) * i // n, a + (b - a) * (i + 1) // n; t = ramp("f0e0c4")
                d.rounded_rectangle([u, top, v, H + 14], 9, fill=rgb(INK)); d.rounded_rectangle([u + 2, top + 2, v - 2, H + 14], 8, fill=t[3]); d.rounded_rectangle([u + 4, top + 3, v - 4, top + 11], 5, fill=t[4])
                d.rectangle([v - 9, top + 14, v - 4, H], fill=t[2]); d.polygon([((u + v) // 2 - 9, H), ((u + v) // 2 + 9, H), ((u + v) // 2, H - 26)], fill=rgb("7c2c48"))
                if i == 0: d.ellipse([u + 14, top + 22, u + 30, top + 34], fill=rgb("4a2e26")); d.line([u + 30, top + 30, u + 40, top + 40], fill=rgb("4a2e26"), width=2)
        elif key == "bahce":
            c = "b07a4a"
            slab(d, a + 4, top + 6, b - 4, H, c); slab(d, a, top, b, top + 9, mix(c, "ffffff", .2))
            write_on(im, (a + b) // 2, top + 34, "ÇEREZ GÜBRESİ", "fff0d8")
        else:
            rng = random.Random(n); pts = [(a, top), (b, top)] + [(b - rng.randrange(2, 14), top + (H - top) // 2), (b - 4, H), (a + 4, H), (a + rng.randrange(2, 14), top + (H - top) // 2)]
            t = ramp(("5f7f9a", "54708c", "6a88a0")[n % 3]); d.polygon(pts, fill=t[2], outline=rgb(INK)); d.polygon([(a, top), (b, top), (b - 8, top + 9), (a + 8, top + 9)], fill=t[4])
            for i in range(5): u, v = rng.randrange(a + 14, b - 18), rng.randrange(top + 18, H - 6); d.line([u, v, u + 9, v + 3], fill=t[1], width=2)
    signs = {"otlak": (200, "NEREYE? (o da bilmiyor)", "a8703c"), "bahce": (452, "X'E BASMAYINIZ", "c04a86"), "selale": (150, "YÜZMEK ÜCRETLİ", "3f6f9c"), "agiz": (168, "FIRÇALAMAK YASAK", "a04a66"), "kurulum": (40, "FULL + CRACK", "b0743c")}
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
    for v, words in ((140, "AŞAĞIDA SLOP VAR"), (330, "DÜŞEN DİZİN"), (530, "İTMEYİNİZ ÇEKİNİZ"), (740, "WIFI ÇEKMİYOR"), (880, "BEDAVA! BEDAVA!"), (1230, "BURASI PLANDA YOKTU"), (1420, "BOYA KOKUYOR"), (1640, "PARMAK SAYMAYINIZ"), (1860, "FİŞİ ÇEKMEYİN"), (2150, "GÜNCELLEME VAR"), (2260, "KAVGA SESİ GELİYOR"), (1960, "BURAYA İLAN ASMAYIN"), (2050, "BEYANSIZ GEÇİLMEZ"), (2330, "HIZ SINIRI: EVET"), (2440, "AĞZINI TOPLA")):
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