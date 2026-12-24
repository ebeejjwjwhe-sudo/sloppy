# World 2'nin butun verisini uretir:  python -X utf8 tools/build_world2.py
# Kuleler, sloplar, diyarlar (haritalar) ve yetenek agaci -> resources/td/{towers,enemies,boards,cards}/*.tres
# Haritalarin yolu, soketi ve dalgasi tools/world2_boards.py'dedir; resimlerini tools/build_maps2.py cizer.
# Denge ayari icin once buradaki sayilari degistir, sonra tools/td_check.tscn ile olc.
import collections
import glob
import math
import os
import re

from world2_boards import BOARDS, layout

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "resources", "td")

# ---------------------------------------------------------------- kuleler
# id | ad | sinif | renk | ne yapar | saldiri | lehim | hasar | aralik | menzil | guc | 3. seviye | acan kart
# sayfasi hep w2_<id>. Sinif: diyarin guclendirdigi tur (world2_boards.py favors).
ATTACKS = "SLIPPER GUST SMASH CHAIN PUDDLE SNIPE BEAM BLAST TEA".split()
TOWERS = """
dayi|Hurdacı Dayı|hurda|4a86d8|Tek hedefe terlik atar.|SLIPPER|50|10|0.85|98|0|Terliğin iki tekini de atar.|
fan|Hurda Fan|hurda|a9adb8|Etrafındakileri geri üfler.|GUST|60|4.5|0.7|66|9|Üflediğini yavaşlatır.|
stajyer|Stajyer Monitör|hurda|5bb450|Koşar, klavyeyle ezer. Uçana yetişemez.|SMASH|55|12.5|0.95|88|28|Vurduğu sersemler.|k_stajyer
bot|Reply-All Botu|cip|f7c331|Mail 3 kişiye seker.|CHAIN|80|11.5|1.2|108|3|Mail 6 kişiye seker.|k_bot
macun|Termal Macun|hurda|d5dae6|Yola macun döker: yavaşlatır, yakar.|PUDDLE|70|8|2.4|104|3|Birikinti iki kat geniş.|k_macun
yazici|Yazıcı|cip|e8d8b0|Çok uzağa tek ağır atış. Arada kağıt sıkışır.|SNIPE|95|34|2.1|190|0|Üç atıştan biri 3 kat vurur.|k_yazici
cayci|Çaycı|hurda|c4401f|Vurmaz. Yakınındaki kuleleri hızlandırır.|TEA|90|0|1|82|0.25|Çayı hasar da verir: +%20.|k_cayci
psu|Güç Kaynağı|cip|ef8432|Dolar, sonra geniş patlatır.|BLAST|130|62|3.0|122|46|Patlama sersemletir.|k_psu
gpu|RTX (36 Taksit)|cip|8ed454|Baktıkça ısınan ışın. Tek hedefte 3 kata çıkar.|BEAM|140|42|0.2|116|3|İki hedefe birden bakar.|k_gpu
""".strip().splitlines()

# ---------------------------------------------------------------- sloplar
# id | ad | can | hiz | isi | lehim | hurda | yaricap | boy | agirlik | huy | guc | ipucu        sayfasi hep w2_<id>
TRAITS = "NONE HEAL SPLIT ARMOR SHIELD CARRIER FLY BOSS".split()
PACE = 1.3  # butun sloplarin hiz carpani
ENEMIES = """
parmak|Altı Parmak|16|40|7|4|1|12|1|0|NONE|0|Altı Parmak geldi. Parmağını sayma, sayı değişiyor.
token|Token|6|50|3|1|0.35|8|1|0|NONE|0|Tokenlar sürüyle gelir. Alan hasarı şart.
kopekbaligi|Terlikli Köpekbalığı|13|82|6|4|1.1|13|0.95|0.1|NONE|0|Üç ayağı, üç spor ayakkabısı var. Çok hızlı. Yavaşlat ya da üfle.
yalaka|Yalaka Asistan|46|30|10|9|3|14|1|0.3|HEAL|0.05|Yalaka Asistan herkesi över, övülen iyileşir. Önce onu sustur.
halu|Halüsinasyon|26|36|6|4|1.4|13|1|0|SPLIT|3|Halüsinasyonu vurunca üç uydurma kaynağa bölünür.
kaynak|Uydurma Kaynak|7|52|2|1|0.3|7|1|0|NONE|0|
kutuk|Davulcu Kütük|85|25|18|13|4|15|1|0.75|ARMOR|0.09|Davulcu Kütük küçük vuruşu yutar. Ağır vur.
filtre|Filtreli Selfie|24|44|8|6|2|11|1|0.1|SHIELD|5|Güzellik filtresi ilk 5 vuruşu saymaz. Çok ve sık vur.
kamyon|Slop Kamyonu|130|31|20|16|5|17|1|0.6|CARRIER|6|Bu kamyonu tanıyorsun. Patlayınca içinden tokenlar saçılır.
timsah|Bombacı Timsah|20|46|7|6|1.8|11|1|0|FLY|0|Timsah kanatlı! Yolu izlemez, dümdüz Disket'e uçar.
makarna|Makarna Yiyen Adam|210|21|100|60|45|24|0.8|1|BOSS|0|
karides|Karides Guru|330|21|100|60|45|24|0.8|1|BOSS|0|
kup|Unutan Küp|330|20|100|60|45|24|0.8|1|BOSS|0|
vayb|Vayb Kodcu|360|20|100|60|45|24|0.8|1|BOSS|0|
ana_model|Ana Model|520|18|100|60|60|26|0.9|1|BOSS|0|
""".strip().splitlines()

# ---------------------------------------------------------------- yetenek agaci
# id | baslik | aciklama | para (h=Hurda, c=Cip) | fiyat | carpan | seviye | ebeveyn | etki | deger | diyar | (bos)
CARDS = """
tornavida|Dededen Kalma Tornavida|Yıldız uçlu. Hiçbir vidaya uymuyor. (+%15 kule hasarı)|h|5|1.5|10||hasar|0.15|0|

dayi_hasar|Ortopedik Terlik Pro|Tabanında anahtarlık var, acıtan o. (Dayı +%30 hasar)|h|8|1.55|7|tornavida|hasar_dayi|0.30|0|
dayi_hiz|Çift Vardiya|Eve gitmedi. Evi zaten hurdalık. (Dayı +%12 hız)|h|11|1.6|5|dayi_hasar|hiz_dayi|0.12|0|
dayi_cift|Sağ-Sol Kombinasyon|Ayağı üşüyor ama değdi. (Dayı +1 terlik)|h|14|3.2|2|dayi_hiz|ek_dayi|1|1|
dayi_hop|Hop Hemşerim!|Her 5. terlikte bağırır, duyan herkes donar.|h|22|1|1|dayi_cift|hop|1|1|
fan_hasar|Kanatçık Bileme|Parmak sokma. Sokan oldu. (Fan +%35 hasar)|h|10|1.55|7|tornavida|hasar_fan|0.35|0|
fan_itme|Ters Takılmış Fan|Üç yıl böyle çalışmış. (Fan +%25 itme)|h|14|1.7|4|fan_hasar|itme|0.25|0|
fan_toz|Uçak Motoru Sesi|Komşular belediyeyi aradı. (Fan +%15 menzil)|h|9|1.6|4|fan_itme|menzil_fan|0.15|1|
k_stajyer|Stajyer|Sigortası yok, klavyesi var. Yeni kule.|h|26|1|1|tornavida|kule|1|0|
stajyer_hasar|Junior Aranıyor (10 Yıl)|Deneyimi yok. Vuruyor. (Stajyer +%30 hasar)|h|13|1.55|7|k_stajyer|hasar_stajyer|0.30|0|
stajyer_alan|Yerine AI Aldılar|O da stajyeri işe aldı. (Stajyer +%20 alan)|h|10|1.7|4|stajyer_hasar|alan_stajyer|0.20|1|
stajyer_kosu|Kahve Getir Götür|Koşmayı orada öğrendi. (Stajyer +%14 hız)|h|11|1.6|5|stajyer_hasar|hiz_stajyer|0.14|1|
k_bot|Reply-All Botu|Hurdalıkta da internet varmış. Yeni kule.|h|55|1|1|k_stajyer|kule|1|0|
bot_hasar|Tabii, İşte E-postanız:|[İSMİNİZİ BURAYA YAZIN] kısmı duruyor. (Bot +%30 hasar)|h|26|1.55|7|k_bot|hasar_bot|0.30|0|
bot_zincir|CC: Bütün Evren|Ana Model bile cevap yazdı. (Mail +1 kişi)|h|13|2.0|3|bot_hasar|ek_bot|1|1|
bot_kritik|KONU: ÇOK ACİL|Değilmiş. (Bot +%14 hız)|h|10|1.6|5|bot_hasar|hiz_bot|0.14|1|
k_macun|Termal Macun|Pirinç tanesi kadar sürülür. Kovayla geldi. Yeni kule.|h|40|1|1|fan_hasar|kule|1|0|
macun_hasar|Pizzaya Yapıştırıcı|Arama motorunun özeti önerdi. (Macun +%40 hasar)|h|18|1.55|7|k_macun|hasar_macun|0.40|0|
macun_sure|Kurumayan Macun|Son kullanma tarihi 2011. (Birikinti +%25 kalır)|h|9|1.65|4|macun_hasar|sure_macun|0.25|1|
macun_yavas|Halıya Bulaştı|Çıkmaz artık. (Yavaşlatma +%6)|h|12|1.8|3|macun_sure|yavas|0.06|1|
k_yazici|Yazıcı|Siyah beyaz basmak için sarı istiyor. Yeni kule.|h|12|1|1|dayi_hiz|kule|1|1|
yazici_hasar|Avukatın Dilekçesi|İçindeki altı davanın hiçbiri yok. (Yazıcı +%35 hasar)|h|8|1.55|7|k_yazici|hasar_yazici|0.35|1|
yazici_sikisma|Kağıt Sıkışmaz|Yandan hafifçe vurdun. (Yazıcı bir daha takılmaz)|h|16|1|1|yazici_hasar|sikismaz|1|1|
yazici_hiz|Taslak Modu|Okunmuyor ama hızlı. (Yazıcı +%14 hız)|h|7|1.6|5|yazici_hasar|hiz_yazici|0.14|2|
k_cayci|Çaycı|Sipariş vermedin, geldi. Yeni kule.|h|15|1|1|k_bot|kule|1|1|
cay_guc|Tavşan Kanı|İçen gözünü kırpmıyor. (Çay gücü +%20)|h|9|1.6|6|k_cayci|cay|0.20|1|
cay_alan|Askılı Tepsi|Dökmeden üç kat çıkar. (Çaycı +%14 menzil)|h|7|1.7|4|cay_guc|menzil_cayci|0.14|2|
k_psu|Güç Kaynağı|Üstünde 750W yazıyor. Yazıyor. Yeni kule.|h|13|1|1|k_macun|kule|1|2|
psu_hasar|Sigorta Yerine Folyo|Çikolatanın folyosu. (PSU +%35 hasar)|h|8|1.55|7|k_psu|hasar_psu|0.35|2|
psu_hiz|Uzatmaya Uzatma|Uzatmanın ucunda uzatma. (PSU +%12 hız)|h|9|1.6|5|psu_hasar|hiz_psu|0.12|2|
psu_alan|Çok Güzel Kokuyor|Yanık değil, kestane. (PSU +%15 alan)|h|6|1.7|4|psu_hiz|alan_psu|0.15|3|
k_gpu|RTX (36 Taksit)|Son taksit torununda. Yeni kule.|h|14|1|1|k_yazici|kule|1|3|
gpu_hasar|Az Kullanılmış|Madenden çıkma ama beyefendiden. (RTX +%35 hasar)|h|8|1.55|7|k_gpu|hasar_gpu|0.35|3|
gpu_isi|Sahte Kare Üretimi|Üç kareden ikisi uydurma. (RTX ısınma tavanı +%25)|h|9|1.7|4|gpu_hasar|rampa|0.25|3|
gpu_menzil|Altına Kalem Koy|Çöküyordu. Artık çökmüyor. (RTX +%10 menzil)|h|7|1.6|4|gpu_hasar|menzil_gpu|0.10|3|

hiz_1|Kapağı Açık Kullan|İçine kedi girdi ama serin. (Kuleler +%7 hız)|h|16|1.65|6|tornavida|hiz|0.07|0|
menzil_1|Anten Yerine Askı|Çamaşır teli daha iyi çekiyor. (Kuleler +%6 menzil)|h|18|1.75|5|hiz_1|menzil|0.06|0|
hasar_1|BIOS'tan Overclock|Yazılar mavi, demek ki doğru yer. (+%20 kule hasarı)|h|7|1.55|8|hiz_1|hasar|0.20|1|
kritik|Çilekte Kaç R Var?|'İki' dedi. Emin. (Kuleler +%4 kritik)|h|9|1.6|6|hasar_1|kritik|0.04|1|
kritik_guc|RGB Daha Parlak|Uçaklar iniyor. (Kritik +%35 vurur)|h|11|1.65|5|kritik|kritik_guc|0.35|1|
zirh_del|Yıldız Uç Buldum|Çekmecenin dibindeymiş. (Zırhın %15'i sayılmaz)|h|8|1.7|4|kritik|zirh_del|0.15|1|
pin|Altın Kaplama Pin|Annenin yüzüğünden. (Özel soketler +%25 etkili)|h|10|1.7|4|menzil_1|soket|0.25|1|
usta|Prompt Mühendisi|'Lütfen' yazınca daha iyi oluyor. (Kule seviyeleri -%7 Lehim)|h|8|1.65|5|pin|usta|0.07|1|
hasar_2|Sıvı Azot|Gözlük tak dediler, taktın mı? (+%35 kule hasarı)|h|7|1.55|8|hasar_1|hasar|0.35|2|
hiz_2|Termal Limit Kaldırıldı|Uyarıyı kapattık, sorun çözüldü. (Kuleler +%9 hız)|h|10|1.65|5|hasar_2|hiz|0.09|2|
boss_hasar|'Bu AI' Yorumu|İlk yorumu sen attın, çöktü. (Büyük slopa +%25 hasar)|h|8|1.6|6|hasar_1|boss|0.25|1|
hasar_3|Kuantum Tornavida|Hem sıkıyor hem gevşetiyor. (+%55 kule hasarı)|h|7|1.55|8|hasar_2|hasar|0.55|3|
kidem|Eğitim Verisi|Bu sefer izin aldılar. (Kuleler 2. seviye başlar)|h|40|1|1|usta|kidem|1|3|
hasar_4|Mahalle GPT'si|Kahvede eğitildi, her şeyi biliyor. (+%90 kule hasarı)|h|7|1.55|7|hasar_3|hasar|0.90|4|

hurda_1|Hurdacı Geldi Hanım|Megafonu da biz aldık. (+%18 Hurda)|h|9|1.55|8|tornavida|hurda|0.18|0|
lehim_1|Lehim Teli|Kokusu kafa yapar, aç pencereyi. (+18 başlangıç Lehimi)|h|7|1.5|8|hurda_1|baslangic|18|0|
lehim_2|Babanın Havyası|Ucu eğri, kalbi temiz. (Düşmandan +%10 Lehim)|h|14|1.65|6|lehim_1|lehim|0.10|0|
tekrar|İleri > İleri > Son|Okumadan geçtin. Son dizilişin kendini kurar.|h|20|1|1|lehim_1|tekrar|1|0|
erken|Demo Sürümü|Oyun bitmedi ama fragmanı 4K. (Erken çağırma ödülü +%50)|h|12|1.7|4|lehim_2|erken|0.50|0|
harclik|Reklam Geliri|Karides videosuna üç reklam girdi. (Biten dalga +%35 Hurda)|h|13|1.6|6|hurda_1|dalga|0.35|0|
hurda_2|Eskiciyle Pazarlık|'Abla bunun bakırı var.' (+%25 Hurda)|h|7|1.55|8|hurda_1|hurda|0.25|1|
taki|31 Milyon Beğeni|Hepsi aynı teyzeden. (Büyük slop +%60 Hurda)|h|9|1.65|5|harclik|taki|0.60|1|
faiz|NFT Geri Döndü|Dönmedi. Lehim döndü. (Dalga sonu eldeki Lehim +%4)|h|10|1.75|4|lehim_2|faiz|0.04|1|
toptan|Toptan Alana İndirim|Aynı kule daha yavaş pahalanır.|h|11|1.8|4|faiz|toptan|0.03|1|
turbo|Turbo Düğmesi|Bu sefer işe yarıyor. (x3 hız açılır)|h|10|1|1|tekrar|turbo|1|1|
kasadan|Çöpten Çıkanlar|Düğme, pil, altıncı parmak. (Düşman %2 şansla 10 kat Hurda)|h|8|1.7|5|hurda_2|sansli|0.02|2|
hurda_3|Bakır Kablo Soyma|Televizyon izlerken yapılır. (+%35 Hurda)|h|7|1.55|7|hurda_2|hurda|0.35|2|
hurda_4|Pin Eritme|Bir çipten bir diş dolusu altın. (+%50 Hurda)|h|7|1.55|7|hurda_3|hurda|0.50|3|
hurda_5|Verilerini Sattık|Kimse almadı, geri verdiler, onu da sattık. (+%75 Hurda)|h|7|1.55|6|hurda_4|hurda|0.75|4|

can_1|Pamukla Alkol|Disketi sildin, biraz da sen kokladın. (+12 dayanma)|h|7|1.45|10|tornavida|can|12|0|
sogut_1|Vantilatörü Dayadım|Ayaklı olan. Başını da sallıyor. (Saniyede 0.25 soğur)|h|12|1.65|6|can_1|sogutma|0.25|0|
filtre|Çoraptan Filtre|Tek teki. (Gelen ısı -%6)|h|11|1.6|6|can_1|filtre|0.06|0|
pencere|Pencereyi Aç|Cereyan yapar dediler. (Dalga bitince 6 soğur)|h|7|1.65|5|sogut_1|dalga_sogut|6|1|
can_2|Yazma Koruması|Disketin köşesindeki küçük tırnak. Kaydırdın. (+45 dayanma)|h|7|1.5|8|can_1|can|45|1|
kilit|Ben Robot Değilim|Robotlar geçemedi. Sen de geçemedin. (İlk 1 kaçak sayılmaz)|h|12|2.0|3|filtre|kilit|1|1|
kapi|Çerezleri Kabul Et|342 ortakla tek tek tanışıyorlar. (Slop -%4 hız)|h|10|1.75|5|filtre|agir|0.04|1|
sogut_2|Buz Kalıbı|Poşete koydun değil mi? Koydun değil mi? (Saniyede 1.5 soğur)|h|8|1.6|6|pencere|sogutma|1.5|2|
kirmizi|Sunucular Yoğun|'Lütfen sonra deneyin.' Denemiyoruz. (Sıcakken +%12 hız)|h|9|1.7|4|can_2|sicak|0.12|2|
can_3|yeni_SON_son_v3|Yedeğin yedeğinin yedeği. (+220 dayanma)|h|7|1.5|8|can_2|can|220|3|

imlec_1|Islak Mendil|Ekranı da siler, altıncı parmağı da. (İmleç +%40 hasar)|h|6|1.5|8|tornavida|imlec|0.40|0|
imlec_alan|Süpürge Ucu|İnce olan. Hep kaybolan. (İmleç +3 px alan)|h|13|1.75|4|imlec_1|imlec_alan|3|0|
imlec_hiz|Çift Tık Hastalığı|Bir basıyorsun, iki basıyor. (İmleç +%12 hız)|h|12|1.65|5|imlec_1|imlec_hiz|0.12|0|
islak|Islak El|Prize değmesin. (İmlecin vurduğu yavaşlar)|h|12|1|1|imlec_alan|islak|1|1|
imlec_2|Usta Çekici|Hassas elektronik için. (İmleç +%80 hasar)|h|6|1.5|8|imlec_hiz|imlec|0.80|1|
imlec_3|Balyoz|Garanti dışı. (İmleç x2.2 hasar)|h|8|1.7|5|imlec_2|imlec|1.20|3|
overclock|OVERCLOCK|Üstünde yumurta pişer, kuleler coşar. Tuşa bas: 6 sn +%60 hız.|h|30|1|1|imlec_1|oc|1|0|
oc_sure|Sucuklu Olsun|Biraz daha dursun ocakta. (Overclock +1 sn)|h|9|1.65|5|overclock|oc_sure|1|1|
oc_guc|Kırmızı Bölge|İbre orada yaşamaya alıştı. (Overclock +%15 güç)|h|9|1.65|5|oc_sure|oc_guc|0.15|1|
oc_bekle|Fişi Çek Tak|Yirmi yıllık teknik servis sırrı. (Overclock -%9 bekleme)|h|7|1.65|4|oc_guc|oc_bekle|0.09|2|
hava|Basınçlı Hava|Ters tutma dedik. Tuşa bas: herkes geri uçar.|h|14|1|1|imlec_alan|hava|1|1|
hava_guc|Kompresör|Lastikçiden ödünç. (Hava +%20 iter)|h|8|1.65|5|hava|hava_guc|0.20|1|
hava_hasar|İçinde Çakıl Var|Sallayınca ses geliyordu. (Hava artık yakar)|h|7|1.6|6|hava_guc|hava_hasar|1|2|
hava_bekle|Yedek Tüp|Mangalın altındaki. (Hava -%9 bekleme)|h|7|1.65|4|hava_guc|hava_bekle|0.09|2|

c_windows|Kaçak Windows|Sağ altta yazı var, görmezden gel. (Kule hasarı x1.5)|c|2||1|hiz_1|hasar|0.5|1|
c_sahibinden|Sahibinden Temiz|Doktor kullanmış. Sadece Solitaire. (Hurda x1.5)|c|3||1|hurda_2|hurda|0.5|1|
c_ekip|Aile Değil, Ekibiz|Takım çalışması posteri asıldı. (Farklı her kule türü +%9 hasar)|c|3||1|usta|ekip|0.09|2|
c_format|Format At|Turda bir kez: mavi ekranda herkes silinir, sıcaklık düşer.|c|4||1|can_2|format|1|2|
c_cay|Sınırsız Çay|Bardak hiç boşalmıyor. (Çaycı bütün diyara yetişir)|c|3||1|cay_alan|sinirsiz_cay|1|2|
c_cekirdek|Çift Çekirdek|Biri çalışıyor, öbürü izliyor. (Kule hızı x1.35)|c|5||1|hiz_2|hiz|0.35|3|
c_agi|AGI (Bu Hafta Geldi)|Geldi, çay istedi. (Kule hasarı x2)|c|6||1|hasar_3|hasar|1.0|4|
""".strip().splitlines()

# Diyara gore Hurda fiyat carpani: denge ayari icin tek kol budur.
PRICE = [1.0, 9.0, 62.0, 330.0, 1700.0]


def esc(text):
    return text.replace("\\", "\\\\").replace('"', '\\"')


def write(folder, name, script, fields):
    lines = [f'[gd_resource type="Resource" script_class="{script[1]}" format=3]', "",
             f'[ext_resource type="Script" path="res://resources/{script[0]}" id="1"]', "", "[resource]", 'script = ExtResource("1")']
    lines += [f"{key} = {value}" for key, value in fields]
    with open(os.path.join(ROOT, folder, name + ".tres"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")


def text(value):
    return f'"{esc(value)}"'


def color(code):
    return "Color(%s, 1)" % ", ".join("%.5f" % (int(code[i:i + 2], 16) / 255) for i in (0, 2, 4))


def packed(pts):
    return "PackedVector2Array(%s)" % ", ".join(f"{x:g}, {y:g}" for x, y in pts)


for folder in ("towers", "enemies", "boards", "cards"):
    os.makedirs(os.path.join(ROOT, folder), exist_ok=True)
    for old in glob.glob(os.path.join(ROOT, folder, "*.tres")):
        os.remove(old)

card_ids = [row.split("|")[0] for row in CARDS if row.strip()]
for order, row in enumerate(TOWERS):
    v = row.split("|")
    assert not v[12] or v[12] in card_ids, v[12]
    write("towers", "%d_%s" % (order, v[0]), ("td/td_tower_data.gd", "TdTowerData"), [("id", text(v[0])), ("title", text(v[1])), ("sheet", text("w2_" + v[0])), ("kind", ["hurda", "cip"].index(v[2])), ("tint", color(v[3])), ("role", text(v[4])),
        ("attack", ATTACKS.index(v[5])), ("cost", v[6]), ("damage", float(v[7])), ("interval", float(v[8])), ("reach", float(v[9])), ("power", float(v[10])),
        ("master_text", text(v[11])), ("unlock_card", text(v[12]))])

enemy_ids = []
for row in ENEMIES:
    v = row.split("|")
    enemy_ids.append(v[0])
    write("enemies", v[0], ("td/td_enemy_data.gd", "TdEnemyData"), [("id", text(v[0])), ("title", text(v[1])), ("sheet", text("w2_" + v[0]))] +
        list(zip("hp speed heat pay scrap radius zoom weight".split(), [float(x) * (PACE if k == 1 else 1) for k, x in enumerate(v[2:10])])) + [("quirk", TRAITS.index(v[10])), ("power", float(v[11])), ("tip", text(v[12]))])

for order, b in enumerate(BOARDS):
    paths, cpu, spots, kinds = layout(b)
    waves = b["waves"].strip().splitlines()
    assert len(waves) == 10
    for wave in waves:
        for group in wave.split():
            assert re.fullmatch(r"(\w+)\*\d+@[\d.]+", group) and group.split("*")[0] in enemy_ids, group
    write("boards", "%d_%s" % (order, b["id"]), ("td/td_board_data.gd", "TdBoardData"), [("id", text(b["id"])), ("title", text(b["title"])), ("subtitle", text(b["subtitle"])),
        ("ground", color(b["ground"])), ("trace", color(b["trace"])), ("favors", ["hurda", "cip", "ikisi"].index(b["favors"])), ("paths", "Array[PackedVector2Array]([%s])" % ", ".join(map(packed, paths))), ("cpu", "Vector2(%g, %g)" % cpu),
        ("sockets", packed(spots)), ("socket_kinds", "PackedInt32Array(%s)" % ", ".join(map(str, kinds))), ("waves", "PackedStringArray(%s)" % ", ".join(map(text, waves))),
        ("hp_scale", float(b["hp"])), ("scrap_scale", float(b["scrap"])), ("boss", text(b["boss"])), ("chips", b["chips"])])

# ---------------------------------------------------------------- agac yerlesimi (build_world1_tree.py ile ayni yontem)
KEYS = "id title desc cur cost mult max parent effect value ring icon".split()
nodes = collections.OrderedDict()
for row in CARDS:
    if row.strip():
        n = dict(zip(KEYS, row.split("|")))
        assert len(row.split("|")) == 12 and n["id"] not in nodes, row
        if n["parent"]:
            assert int(n["ring"]) >= int(nodes[n["parent"]]["ring"]), n["id"]
        nodes[n["id"]] = n
kids = collections.defaultdict(list)
for n in nodes.values():
    kids[n["parent"]].append(n["id"])
root = kids[""][0]
assert len(kids[""]) == 1


def weight(i):
    return max(1.0, sum(weight(k) for k in kids[i]))


def place(i, a0, a1, depth):
    mid = (a0 + a1) / 2
    nodes[i]["pos"] = (round(104 * depth * 1.35 * math.cos(mid)), round(104 * depth * 0.72 * math.sin(mid)))
    total = sum(weight(k) for k in kids[i])
    a = a0
    for k in kids[i]:
        b = a + (a1 - a0) * weight(k) / total
        place(k, a, b, depth + 1)
        a = b


place(root, math.radians(100), math.radians(460), 0)


def under(card, a, b, gap=34):
    (px, py), (ax, ay), (bx, by) = card, a, b
    dx, dy = bx - ax, by - ay
    size = dx * dx + dy * dy or 1
    t = ((px - ax) * dx + (py - ay) * dy) / size
    if not 0.05 < t < 0.95:
        return None
    ox, oy = px - ax - t * dx, py - ay - t * dy
    far = math.hypot(ox, oy)
    if far >= gap:
        return None
    if far < 0.01:
        ox, oy, far = -dy, dx, math.sqrt(size)
    return ox / far * (gap - far), oy / far * (gap - far)


ids = list(nodes)
for step in range(4000):
    moved = False
    for x in range(len(ids)):
        for y in range(x + 1, len(ids)):
            a, b = nodes[ids[x]], nodes[ids[y]]
            dx, dy = b["pos"][0] - a["pos"][0], b["pos"][1] - a["pos"][1]
            ox, oy = 84 - abs(dx), 62 - abs(dy)
            if ox > 0 and oy > 0:
                push = min(ox, oy) / 2 + 0.5
                ux, uy = (math.copysign(1, dx), 0) if ox < oy else (0, math.copysign(1, dy))
                if ids[x] != root:
                    a["pos"] = (a["pos"][0] - ux * push, a["pos"][1] - uy * push)
                b["pos"] = (b["pos"][0] + ux * push, b["pos"][1] + uy * push)
                moved = True
    if step < 1500:
        for k, n in nodes.items():
            if n["parent"]:
                for i in ids:
                    if i not in (root, k, n["parent"]):
                        push = under(nodes[i]["pos"], n["pos"], nodes[n["parent"]]["pos"])
                        if push:
                            nodes[i]["pos"] = (nodes[i]["pos"][0] + push[0] * 0.35, nodes[i]["pos"][1] + push[1] * 0.35)
                            moved = True
    if not moved:
        break

totals = collections.Counter()
for n in nodes.values():
    ring = int(n["ring"])
    cost = float(n["cost"]) if n["cur"] == "c" else round(float(n["cost"]) * PRICE[ring])
    if n["cur"] == "h":
        totals[ring] += sum(cost * float(n["mult"]) ** k for k in range(int(n["max"])))
    # World 1 ile ayni kart turu: "byte" bu dunyanin ana parasi (Hurda), "core" Boss parasi (Cip) demektir.
    write("cards", n["id"], ("upgrade_data.gd", "UpgradeData"), [("id", text(n["id"])), ("title", text(n["title"])), ("description", text(n["desc"])), ("currency_type", text({"h": "byte", "c": "core"}[n["cur"]])),
        ("base_cost", float(cost)), ("cost_multiplier", float(n["mult"] or 1)), ("max_level", int(n["max"])), ("required_upgrade_id", text(n["parent"])), ("effect_type", text(n["effect"])), ("effect_value", float(n["value"])),
        ("min_prestige", ring), ("tree_position", "Vector2(%d, %d)" % (round(n["pos"][0]), round(n["pos"][1])))])
crossed = [(i, k) for k, n in nodes.items() if n["parent"] for i in nodes if i not in (k, n["parent"]) and under(nodes[i]["pos"], n["pos"], nodes[n["parent"]]["pos"], 26)]
print(len(nodes), "kart,", sum(int(n["max"]) for n in nodes.values()), "seviye, diyara gore", dict(sorted(collections.Counter(n["ring"] for n in nodes.values()).items())))
print("cakisma", "KALDI" if moved else "yok", "/ kart altindan gecen cizgi:", crossed)
print("katman toplam Hurda:", {k: round(v) for k, v in sorted(totals.items())}, " Cip:", sum(int(n["cost"]) for n in nodes.values() if n["cur"] == "c"))
