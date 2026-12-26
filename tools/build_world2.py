# World 2'nin butun verisini uretir:  python -X utf8 tools/build_world2.py
# Kule katlari, sloplar, diyarlar, olaylar ve yetenek agaci -> resources/td/{floors,enemies,boards,events,cards}/*.tres
# Manzaralari tools/build_sky.py, karakterleri tools/build_cast2.py, olay esyalarini tools/build_events2.py cizer.
# Denge ayari icin once buradaki sayilari degistir, sonra tools/td_check.tscn ile olc.
import collections
import glob
import math
import os
import re

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "resources", "td")

# ---------------------------------------------------------------- kule katlari
# id | ad | sinif | renk | ne yapar | is | hasar (sarjin kati) | guc | 3. seviye | acan kart | diyar | kesim ust-alt | boy
# Sayfasi w2_<id>, slop katlarda k2_<id> (dusman sayfasi w2_<id>). Kesim: ust yarimin karede basladigi ve makasin gectigi satir. Diyar: slop kat vincte ne zaman cikar.
ACTS = "SLIPPER GUST SMASH CHAIN PUDDLE SNIPE BLAST BEAM TEA TOKEN AGAIN PRAISE ECHO RUSH WALL FILTER CARGO BOMBS SPELL MATTER".split()
KINDS = ["hurda", "cip", "slop"]
FLOORS = """
dayi|Hurdacı Dayı|hurda|4a86d8|En yakındakine terlik atar.|SLIPPER|1.0|0|Terliğin iki tekini de atar.||0|18-56|1
fan|Hurda Fan|hurda|a9adb8|Kulenin dibindekileri üfler, yığını dağıtır.|GUST|0.45|92|Üflediği üşür, yavaşlar.||0|12-52|1
stajyer|Stajyer Monitör|hurda|5bb450|Klavyeyi en yakındaki kalabalığa indirir.|SMASH|1.0|36|Vurduğu sersemler.|k_stajyer|0|14-52|1
bot|Reply-All Botu|cip|f7c331|Maili 3 slopa sektirir.|CHAIN|0.7|3|Mail 6 slopa seker.|k_bot|0|28-66|1
macun|Termal Macun|hurda|d5dae6|Dibe macun döker: yavaşlatır, yakar.|PUDDLE|0.7|3|Birikinti yarı yarıya geniş.|k_macun|0|24-60|1
yazici|Yazıcı|cip|e8d8b0|En canlı slopa tek ağır fatura.|SNIPE|3.2|0|Üç faturadan biri 3 kat vurur.|k_yazici|0|16-54|1
cayci|Çaycı|hurda|c4401f|Vurmaz, prompt'u demler: üstündekiler +%30.|TEA|0|0.3|Çayı koyulaşır.|k_cayci|0|22-60|1
psu|Güç Kaynağı|cip|ef8432|İki prompt biriktirir, üçüncüde patlatır.|BLAST|5.5|50|Patlama sersemletir.|k_psu|0|10-50|1
gpu|RTX (36 Taksit)|cip|8ed454|Aynı hedefe baktıkça ısınan ışın, 3 kata çıkar.|BEAM|1.2|3|İki hedefe birden bakar.|k_gpu|0|6-46|1
token|Token|slop|ffc93c|Prompt'a sayı ekler. En altta en iyi.|TOKEN|0|0.5|Daha çok ekler.||0|8-33|1.3
parmak|Altı Parmak|slop|f0b090|Üstündeki vurucu kat bir kez daha çalışır.|AGAIN|0|0|İki kez daha çalıştırır.||0|5-42|1
halu|Halüsinasyon|slop|c77dff|Altındaki katı uydurur, onun işini yapar.|ECHO|0|0.7|Uydurması gerçeğini geçer.||0|4-40|1
kopekbaligi|Terlikli Köpekbalığı|slop|5fa8d8|Isırır. Prompt'lar %12 daha hızlı koşar.|RUSH|0.8|0.12|Daha hızlı koşturur.||0|15-46|1.1
yalaka|Yalaka Asistan|slop|ff9ecb|'Harika soru!' Üstündeki kat +%60 vurur.|PRAISE|0|0.6|Övgüsü katlanır.||1|9-46|1
filtre|Filtreli Selfie|slop|ffb0e0|Birkaç saniyede bir, en yaralı kata kalkan takar.|FILTER|0|0|İki ısırıklık kalkan.||1|4-42|1
kutuk|Davulcu Kütük|slop|a8693c|Dört kat canlı. Kendini ve komşularını onarır.|WALL|0|0.03|Daha çok onarır.||1|14-52|1
kamyon|Slop Kamyonu|slop|e05a4a|Dört prompt'ta bir, üst katlara fazladan prompt taşır.|CARGO|0|0.7|Kargosu tam doludur.||2|15-56|0.9
timsah|Bombacı Timsah|slop|6fae4a|Rastgele sloplara üç bomba bırakır.|BOMBS|0.6|2|Bir bomba daha.||2|12-46|1.05
rezistans|Rezistans|hurda|ff7043|Yakar. Üstündeki silahı alevlendirir.|SPELL|0.97|1|Alev yandakilere sıçrar.||0|9-54|1
damacana|Damacana|hurda|4fbeff|Grubu ıslatır. Üstündeki silah da ıslatır.|SPELL|0.61|2|Daha geniş alanı ıslatır.||0|9-54|1
aku|Akü|cip|ffdc47|Atışı keser. Üstündeki silaha elektrik verir.|SPELL|1.1|1|Kuru hedefte de seker.||0|9-54|1
dondurucu|Derin Dondurucu|cip|98f5ff|Yavaşlatır. Üstündeki silahı buzlar.|SPELL|0.86|1|Buzu bir hedefe daha yayar.||0|9-54|1
asit|Asit Bidonu|hurda|95e24a|Zırhı eritir. Üstündeki silah da eritir.|SPELL|0.78|1|Asidi alana püskürtür.||0|9-54|1
miknatis|Mıknatıs|cip|ca8bff|Toplar. Birindeki elementi hepsine bulaştırır.|SPELL|0.76|2|Çekim alanı büyür.||0|9-54|1
kazan|Buhar Kazanı|hurda|ffb787|Buhar patlar, grubu ıslatır ve iter.|SPELL|1.62|2|Buhar daha uzağa iter.||0|9-54|1
bobin|Tesla Bobini|cip|51e3ff|Islatır ve zincirle çarpar.|SPELL|1.32|3|İki hedefe daha seker.||0|9-54|1
ark|Ark Ocağı|cip|ff9560|Yakar ve büyüyü keser.|SPELL|2.4|1|İkinci hedefi de yakar.||0|9-54|1
dolu|Dolu Topu|hurda|c6f8ff|Sürüyü yerinde dondurur.|SPELL|1.25|2|Dolu daha geniş alana yağar.||0|9-54|1
termit|Termit Fırını|hurda|ff533c|Zırhı eritir, tankı yakar.|SPELL|2.3|1|Yakındaki zırhı da eritir.||0|9-54|1
ray|Ray Topu|cip|a996ff|Tek kanadı boydan boya deler.|SPELL|1.64|2|İki hedef daha deler.||0|9-54|1
pas|Pas Öğütücü|hurda|c1cd51|Çeker, zırhları söker.|SPELL|1.42|2|Çekim alanı büyür.||0|9-54|1
azot|Azot Tüpü|cip|68e6ce|Zırhı çatlatır ve dondurur.|SPELL|1.95|1|Üç hedefi birden çatlatır.||0|9-54|1
sis|Zehirli Sis|hurda|95d975|Asit yağmuru grubu ıslatır.|SPELL|1.22|3|Sis daha geniş alana yayılır.||0|9-54|1
""".strip().splitlines()
FUSIONS = dict(kazan=("rezistans","damacana"), bobin=("damacana","aku"), ark=("rezistans","aku"),
               dolu=("dondurucu","damacana"), termit=("miknatis","rezistans"), ray=("miknatis","aku"),
               pas=("miknatis","asit"), azot=("dondurucu","asit"), sis=("asit","damacana"))

# ---------------------------------------------------------------- evrimler
# Seviye = evrim. Sv.2'de kat kendi elementini kazanir, Sv.3'te saldirinin kendisi degisir (isleyisi td_matter.gd ve TdGame._act).
# id | element | Sv.2 adi | Sv.2 ne yapar | Sv.3 adi | Sv.3 ne yapar
EVOS = """
dayi|rezistans|Közlü Dayı|Terliği alevli uçar, değdiği yanar.|Bumerang Dayı|Terlik kafaya çarpar, geri dönerken yoldakilere bir daha vurur.
fan|dondurucu|Buzluklu Fan|Üflediği üşür, yavaşlar.|Hortum Fan|İki yana hortum salar. Hortum yakaladığını sürükleyip döver.
stajyer|aku|Statik Stajyer|Klavyesi çarpar, hazırlanan atışı keser.|Deprem Stajyer|Klavye yeri yarar: sarsıntı iki yana koşar, sersemletir.
bot|aku|Voltajlı Bot|Mail elektrikle gider.|Herkese Cevap Botu|Mail kime değerse ondan iki yeni mail çıkar.
macun|asit|Kezzap Macun|Birikinti zırhı eritir.|Gayzer Macun|Birikinti fışkırır, omuza çıkanı da uçanı da haşlar.
yazici|damacana|Mürekkep Kusan|Fatura vurduğunu ıslatır.|Fatura Matkabı|Fatura durmaz, kanadı boydan boya deler.
cayci|damacana|Haşlayan Çaycı|Üstündeki silah ıslatır.|Semaver Ağa|Çayı koyulaşır. Her prompt'ta dibe kaynar su döker.
psu|asit|Aküsü Akan Kutu|Patlaması zırhı eritir.|Zincirleme Kontak|Patlama sersemletir, üç yere daha sıçrar.
gpu|rezistans|Kızaran RTX|Işını yakar.|Güneş Yutan RTX|Işın deler geçer, arkadakileri de yakar. Hedef değişse de soğumaz.
token|aku|Şarjlı Token|Üstündeki silaha elektrik verir.|Token Yağmuru|Her prompt'ta slopların kafasına token yağar.
parmak|asit|Asitli Parmak|Üstündeki silah zırh eritir.|Altmış Altı Parmak|Üstündeki iki kez daha çalışır. Kendisi de tokat atar.
halu|aku|Şimşek Halü|Uydurduğu iş elektrik çarpar.|Çift Gören Halü|Altındakinin de üstündekinin de işini yapar.
kopekbaligi|damacana|Islak Köpekbalığı|Isırığı ıslatır.|Torpido Köpekbalığı|Yerden dalar, kanadı yara yara gider ve döner.
yalaka|dondurucu|Buz Gibi Yalaka|Üstündeki silah buzlar.|Yağ Fıçısı Yalaka|Övgüsü iki silaha birden yeter. Utanan slop donakalır.
filtre|dondurucu|Buzlu Selfie|Kalkan kırılınca ısıran slop donar.|Ayna Ayna Selfie|Kalkan kırılınca ısırığı misliyle geri yansıtır.
kutuk|rezistans|Köz Kütük|Onu ya da komşusunu ısıran yanar.|Zelzele Kütük|Dört prompt'ta bir davul çalar: dipteki herkes sersemler, canlı kule sert vurur.
kamyon|asit|Egzozu Delik Kamyon|Üstündeki silah zırh eritir.|Slop Treni|İki prompt'ta bir kargo. Gelirken kanadı ezip geçer.
timsah|rezistans|Napalm Timsah|Bombaları yakar.|Halı Bombacısı|Bombalar en kalabalık kanada dizi dizi yağar.
""".strip().splitlines()

# Ikinci tur: Sv.2 olmus iki kat (soldaki tablo) ozel bir maddeye kaynasir. Son tur: kaynasmis HERHANGI iki kat bir daha kaynasir,
# ne cikacagini damarlari belirler (vuran / sacan / dayanan).
# id | ad | madde | renk | damar | a | b | elementler | hasar | guc | can kati | ne yapar | 3. seviye
VEINS = ["", "vuran", "sacan", "dayanan"]
MATTERS = """
karanlik|Karanlık Terlik|Karanlık Madde|8a5cff|vuran|dayi|halu|rezistans+aku|1.35|30|1|Kara terlik kanadı yutarak gider, herkesi çekerek döner.|İki terlik birden fırlatır.
kirkayak|Kırk Ayaklı Dayı|Parmak Eti|ff9a7a|vuran|dayi|parmak|rezistans+asit|0.62|6|1|Her parmağında bir terlik: altısını birden savurur.|Dokuz terlik savurur.
gunes|Taksitli Güneş|Plazma|ffd23a|vuran|gpu|yazici|rezistans+damacana|1.15|3|1|Borcu bitmeyen ışın: ısındıkça büyür, deldiğini buharlaştırır.|İki kanada birden bakar.
cuzdan|Patlayan Cüzdan|Kriptonit|7dff5a|vuran|psu|token|asit+aku|4.6|54|1|İki prompt'ta bir patlar. Patlama prompt'u da şişirir.|Patlama üç yere daha sıçrar.
haciz|Haciz Kamyonu|Haciz Betonu|c9b08a|vuran|yazici|kamyon|damacana+asit|1.9|0|1|Kanadı ezip geçer, ağır slopa iki kat vurur.|Bir kamyon da öbür kanada gider.
kopeknado|Köpeknado|Fırtına Eti|66c8ff|sacan|fan|kopekbaligi|dondurucu+damacana|0.55|34|1|İçinde köpekbalığı dönen iki hortum. Islatır, dondurur.|Hortumlar büyür.
toplanti|Bitmeyen Toplantı|Yüksek Gerilim|fff04a|sacan|stajyer|bot|aku|0.85|14|1|Ekrandaki herkesi toplantıya çağırır, çarpar.|Çağrılan sersemler.
recel|Timsah Reçeli|Napalm Reçeli|ff6a2a|sacan|macun|timsah|asit+rezistans|0.95|3|1|Yapışkan bombalar yağdırır, düştüğü yer yanmaya devam eder.|Beş bomba yağdırır.
ruya|Rüya Gören Ekran|Uydurmanyum|ff7ae0|sacan|halu|gpu|aku+rezistans|1.05|3|1|Üç slopu aynı anda rüyasında yakar.|Beş slopu birden yakar.
nukleer|Nükleer Timsah|Çekirdeksiz Uranyum|b6ff3a|sacan|timsah|psu|rezistans+asit|7.0|105|1|Üç prompt'ta bir gökten kocaman bir bomba indirir.|Bombanın yanında üç yavrusu iner.
kutukguzeli|Kütük Güzeli|Aynalı Meşe|ffb48a|dayanan|kutuk|filtre|rezistans+dondurucu|1.0|84|3.5|Kuleyi onarır, kalkan takar, ısıranı yansıtıp yakar. Dibi döver.|Kalkanı iki kata birden takar.
demlik|Yağlı Demlik|Şekerli Yalan|ffcf7a|dayanan|cayci|yalaka|damacana+dondurucu|0.9|82|2|Prompt'u demler, üstünü över, kuleyi onarır, dibi haşlar.|Demi ve övgüsü koyulaşır.
kale|Zift Kalesi|Sıcak Zift|b06a3a|dayanan|kutuk|macun|rezistans+asit|0.8|3.4|4|Dibi zifte boğar. Komşularını onarır, ısıranı yakar.|Zift fışkırır.
surat|Donmuş Surat|Donmuş Makyaj|b8f0ff|dayanan|filtre|fan|dondurucu|1.0|104|2|Buz üfler, kalkan takar. Kırılan kalkan ısıranı dondurur.|Kalkanı iki kata birden takar.
kiyamet|Ağzı Olan Delik|Kara Delik|5a2aff|vuran|@vuran|@vuran|rezistans+dondurucu|1.5|92|1.5|En iri slopun üstüne kara delik açar: yutar, ezer, tankı canının payıyla eritir.|Delik daha uzun açık kalır.
kusan|Lazer Kusan Surat|Gama Kusmuğu|9cff2a|vuran|@vuran|@sacan|rezistans+aku|2.6|3|1.5|İki kanada birden kusar. Kustukça ısınır, hiçbir şey durduramaz.|Kusmuk zırhı da eritir.
yumruk|Kolu Çıkan Buzdolabı|Canlı Çelik|c8d4ff|vuran|@vuran|@dayanan|asit+aku|5.6|64|3.5|Gökten yumruk iner: ezer, sersemletir. Kendi de zor yıkılır.|Yumruk yeri de yarar.
bulamac|Evrenin Çorbası|Hiçlik Çorbası|ff5ac8|sacan|@sacan|@sacan|damacana+aku|2.7|20|1.5|Kepçeyi ekrana boca eder: herkes ıslanır, herkes çarpılır.|Çorba iki kez dökülür.
yosun|Nefes Alan Apartman|Et Beton|ff8a9a|dayanan|@sacan|@dayanan|damacana+dondurucu|2.1|190|4|Bütün sahayı yavaşlatır, kuleyi onarır, yaklaşanı sıkar.|Onarımı ikiye katlanır.
muteahhit|Yıkılmayan Müteahhit|Kaçak Elmas|7affea|dayanan|@dayanan|@dayanan|rezistans+asit|2.4|170|7|Bütün kuleye kalkan takar, her ısırığı yansıtır, yeri sarsar.|Kalkanlar iki kat sık gelir.
""".strip().splitlines()
# Element kaynasmalarinin damari ve tasidiklari: son kaynasmaya onlar da girer.
BREWS = dict(kazan=("dayanan", "damacana"), bobin=("sacan", "damacana+aku"), ark=("vuran", "rezistans+aku"), dolu=("dayanan", "damacana+dondurucu"),
             termit=("vuran", "rezistans+asit"), ray=("vuran", "aku"), pas=("sacan", "asit"), azot=("vuran", "asit+dondurucu"), sis=("sacan", "damacana+asit"))

# ---------------------------------------------------------------- denk katlar
# alt | ust | ad | laf       Prompt ikiliden gecerken COMBO_POWER kadar buyur.
COMBO_POWER = 0.2
COMBOS = """
dayi|fan|Terlik Fırtınası|Terlik havada kaldı, hâlâ dönüyor.
token|parmak|Parmak Hesabı|Altıya kadar sayıyor, sonrası uydurma.
kopekbaligi|dayi|Terlik Kardeşliği|Üç ayak, bir terlik, sonsuz saygı.
halu|token|Uydurma Fatura|Toplam doğru, kalemler hayal ürünü.
fan|stajyer|Klimalı Ofis|Sigorta yok ama serin.
cayci|dayi|Çay Molası|Molaya çıktı, kolu açıldı.
bot|yazici|Çıktısını Al|Maili bastı, imzaladı, taradı, mail attı.
macun|fan|Kuruyan Boya|Seyretmesi oyundan heyecanlı.
yalaka|stajyer|Ayın Elemanı|Plaket verdiler, maaş yok.
filtre|yalaka|Övgü Partisi|Herkes herkese on üzerinden on bir verdi.
kutuk|kopekbaligi|Uykusuz Çocuk Kanalı|Aynı video, dokuz saat.
psu|gpu|Sigorta Attı|Mahalle karanlık, kare hızı güzel.
kamyon|bot|Kargonuz Yolda|Üç yıldır yolda.
kopekbaligi|timsah|Eski Dostlar|İkisi de aynı prompt'tan doğdu.
rezistans|cayci|Demli Tost|Kahvaltı hazır, masa yok.
damacana|fan|Bedava Klima|Islak bez, dönen pervane, beş yıldızlı otel.
aku|bot|Şarjlı Spam|Artık fişsiz de mail atıyor.
asit|macun|Kireç Çözücü|Lavaboyu da çözdü, lavabo yok.
dondurucu|stajyer|Buzlukta Staj|Sigorta yok ama taze kalıyor.
miknatis|dayi|Geri Dönen Terlik|Attığın gibi geri geliyor, kafana dikkat.
rezistans|yazici|Sıcak Baskı|Fatura fırından yeni çıktı.
kazan|cayci|Çay Ocağı|Ocak var, bardak zimmetli.
bobin|psu|Kesintisiz Güç|Kesildi.
sis|filtre|Doğal Güzellik|Sisin arkasında herkes yakışıklı.
""".strip().splitlines()

# ---------------------------------------------------------------- sloplar
# id | ad | can | hiz | isirik | hurda | yaricap | boy | agirlik | huy | guc | ipucu        sayfasi hep w2_<id>
TRAITS = "NONE HEAL SPLIT ARMOR SHIELD CARRIER FLY BOSS".split()
PACE = 0.95  # butun sloplarin hiz carpani
ENEMIES = """
parmak|Altı Parmak|16|40|7|1|12|1|0|NONE|0|Altı Parmak geldi. Dibe varınca birbirinin omzuna çıkarlar.
token|Token|6|50|3|0.35|8|1|0|NONE|0|Tokenlar sürüyle gelir. Alan hasarı şart.
kopekbaligi|Terlikli Köpekbalığı|13|82|6|1.1|13|0.95|0.1|NONE|0|Üç ayağı, üç spor ayakkabısı var. Çok hızlı. Yavaşlat ya da üfle.
yalaka|Yalaka Asistan|46|30|8|3|14|1|0.3|HEAL|0.05|Yalaka Asistan herkesi över, övülen iyileşir. Üstüne tıkla, önce o sussun.
halu|Halüsinasyon|26|36|6|1.4|13|1|0|SPLIT|3|Halüsinasyonu vurunca üç uydurma kaynağa bölünür.
kaynak|Uydurma Kaynak|7|52|2|0.3|7|1|0|NONE|0|
kutuk|Davulcu Kütük|85|25|15|4|15|1|0.75|ARMOR|0.09|Davulcu Kütük küçük vuruşu yutar. Prompt'u tek katta büyüt, ağır vur.
filtre|Filtreli Selfie|24|44|7|2|11|1|0.1|SHIELD|5|Güzellik filtresi ilk 5 vuruşu saymaz. Çok ve sık vur.
kamyon|Slop Kamyonu|130|31|16|5|17|1|0.6|CARRIER|6|Bu kamyonu tanıyorsun. Patlayınca içinden tokenlar saçılır.
timsah|Bombacı Timsah|20|40|7|1.8|11|1|0|FLY|0|Timsah kanatlı! Kuleye tırmanmaz, dümdüz tepedeki Disket'e dalar.
makarna|Makarna Yiyen Adam|210|24|13|45|24|0.8|1|BOSS|0|
karides|Karides Guru|330|24|13|45|24|0.8|1|BOSS|0|
kup|Unutan Küp|330|24|13|45|24|0.8|1|BOSS|0|
vayb|Vayb Kodcu|360|22|13|45|24|0.8|1|BOSS|0|
ana_model|Ana Model|520|20|15|60|26|0.9|1|BOSS|0|
havan|Teneke Havan|23|39|6|2|15|1|0.2|NONE|0|Havan uzaktan ateş eder. Mermiyi tıklayıp düşür veya Akü ile atışı kes.
buyucu|Tüplü Büyücü|25|37|6|2|14|1|0.1|NONE|0|Üst katını susturur. Önceliği Büyücü yap ya da atışını tıkla.
kaynakci|Seyyar Kaynakçı|23|41|5|2|14|1|0.2|NONE|0|Zırhlıları korur. Önce Kaynakçı'yı indir.
ayna|Ayna Kalkan|19|43|6|1.6|13|1|0.25|NONE|0|Kalkana vuran atışı geri yollar. Dönen atışı tıklayıp söndür.
varil|Kızgın Varil|13|42|6|1.3|12|1|0.15|NONE|0|Kalabalıkta vur. Patlayınca çevresini de yakar.
termos|Çelik Termos|74|28|13|4|18|1|0.72|ARMOR|0.078|Soğuğa dirençli tank. Ateş veya asit zırhını açar.
""".strip().splitlines()

# ---------------------------------------------------------------- diyarlar
# Kule cop kutusunun icinde bir asansorun ustunde KAPAGA tirmanir; her diyar bir kat yuksektedir.
# favors: bu diyarda guclu olan kat sinifi. Dalga: "slop*adet@saniye araligi", gruplar sirayla, sloplar bir soldan bir sagdan gelir.
BOARDS = [
    dict(id="hurdalik", title="Hurdalık Kapısı", subtitle="Kutunun dibi. Atılan her şey burada uyanır.", ground="7a5a44", trace="d8a066", favors="hurda",
         boss="makarna", chips=2, hp=2.8, growth=1.5, scrap=0.5, waves="""
parmak*6@1.2
parmak*9@.9
token*6@.4 varil*1@.45 token*6@.4
parmak*4@.8 havan*1@1 kopekbaligi*4@.8
halu*4@1.4 buyucu*1@1 parmak*8@.7
kopekbaligi*6@.6 ayna*1@.8 token*14@.3
kutuk*2@2.4 varil*2@.55 parmak*8@.6
halu*6@1 buyucu*1@.6 kopekbaligi*8@.5
kutuk*2@1.5 termos*2@1.4 kaynakci*1@.8 token*19@.22
parmak*8@.6 makarna*1@4 parmak*10@1.4"""),
    dict(id="bataklik", title="Lehim Bataklığı", subtitle="Rakım 404. Asansörden sarkma, çamur maaş istiyor.", ground="2f5a52", trace="8ed46a", favors="hurda",
         boss="karides", chips=3, hp=60, growth=1.65, scrap=1.1, waves="""
parmak*10@.8
kopekbaligi*8@.6 token*10@.35
yalaka*2@2 havan*1@.8 parmak*8@.7
halu*8@.9 kopekbaligi*6@.6
filtre*6@1 parmak*8@.6
token*24@.2 varil*2@.55 yalaka*2@2
kutuk*4@2 filtre*6@.8
kopekbaligi*18@.35
yalaka*4@1.5 halu*8@.8 kutuk*3@1.6
token*12@.3 karides*1@4 parmak*8@1 filtre*8@1.2"""),
    dict(id="sehir", title="Çip Şehri", subtitle="Rakım 1.024. Kira transistör başına alınıyor.", ground="24505a", trace="f0b45a", favors="cip",
         boss="kup", chips=4, hp=620, growth=1.8, scrap=1.1, waves="""
parmak*12@.6
timsah*6@1.2 token*14@.3
filtre*7@.7 ayna*3@.7
kopekbaligi*12@.4 timsah*6@.8
kamyon*2@4 parmak*10@.5
kutuk*3@1.5 termos*3@1.5 kaynakci*2@1 yalaka*2@1.5
timsah*14@.5 halu*8@.7
kamyon*4@2.5 kopekbaligi*10@.4
filtre*14@.5 kutuk*5@1.2 yalaka*3@1
timsah*8@.6 kup*1@4 kopekbaligi*12@.8 kamyon*2@2"""),
    dict(id="col", title="GPU Çölü", subtitle="Rakım 4.090. Kum değil o, satılmayan ekran kartı.", ground="c98a56", trace="ff7a4a", favors="cip",
         boss="vayb", chips=5, hp=9000, growth=1.9, scrap=1.1, waves="""
kopekbaligi*14@.45 parmak*8@.5
halu*14@.6
yalaka*4@1.2 buyucu*2@1 filtre*8@.6
timsah*18@.4
kamyon*5@2 varil*2@.55 token*15@.2
kutuk*10@1 kopekbaligi*10@.4
filtre*20@.4 yalaka*4@1
timsah*14@.4 kamyon*5@1.6
kutuk*10@.9 halu*14@.5 yalaka*4@1
filtre*10@.5 vayb*1@4 timsah*10@.7 kopekbaligi*16@.6"""),
    dict(id="tapinak", title="Ana Model'in Tapınağı", subtitle="Rakım: kapağın hemen altı. Çizimlerin duvarda.", ground="3a2f5e", trace="5fe0f0", favors="ikisi",
         boss="ana_model", chips=6, hp=95000, growth=1.95, scrap=1.4, waves="""
parmak*18@.4 kopekbaligi*10@.4
filtre*16@.45 timsah*8@.6
kamyon*3@2.6 yalaka*4@1 parmak*10@.5
kutuk*7@.9 termos*5@.9 havan*2@.8 token*14@.2
timsah*18@.4 kopekbaligi*8@.4
halu*17@.4 buyucu*2@1 yalaka*5@.8 ayna*3@.6 kopekbaligi*12@.3
kamyon*9@1.2 filtre*14@.4
kutuk*16@.7 timsah*14@.4
yalaka*8@.7 kamyon*8@1 filtre*20@.3 kutuk*8@.7
kopekbaligi*20@.3 ana_model*1@6 timsah*12@.8 kutuk*10@1.2 kamyon*6@2"""),
]

# ---------------------------------------------------------------- diyar olaylari
# kimlik | diyar (-1: her yerde) | ad | ne yapmali | saniye | hava rengi | simge sayfasi:kare       Isleyisi scripts/td/events/ altindadir.
# Her diyarin ilk satiri kendi olayidir: o diyara ilk giriste once o gelir.
EVENTS = """
yagmur|0|HURDA YAĞIYOR|İmleçle topla, kaçırmadıkça katlanır. Küflü tosta değme!|15|d8a066|hurda:4
kamyon|0|ÇÖP KAMYONU DÖKTÜ|Torbalara tıkla, yırt. Birinde altın var, birinde slop.|15|e8a23a|torba:1
miknatis|0|MIKNATIS ÇILDIRDI|Tıkla, arabayı bıraksın. Slopların tepesine, kulenin değil!|15|5fb8d8|miknatis:1
zemin|0|ZEMİN KAYIYOR|Kule eğildikçe prompt coşar. Devrilmesin: öbür yana tıkla!|14|c98a5a|terazi:0
camur|1|ÇAMUR KABARDI|Baloncukları patlat, çamur insin. Azı slopu yavaşlatır, çoğu katını yer.|15|8ed46a|baloncuk:2
lehim|1|LEHİM DAMLIYOR|Kovayla yakala. Dolunca tıkla: slopa dök donsun, kuleye dök onarsın.|16|bcd0ff|kova:4
davul|1|KÜTÜK KONSERİ|Halka davula oturunca tıkla. Ritim tutarsa sloplar oynamaya başlar.|14|f7a34a|davul:1
olta|1|KARİDES AVI|Tıkla, kanca çamura insin. Altın karidesi çek, altı parmağa dokunma!|16|ff8f6a|av:2
kesinti|2|ELEKTRİK KESİLDİ|Elle prompt 3 kat güçlü. Fenerle 3 sigortayı bul, ışık gelsin.|16|3a4a9a|sigorta:0
revizyon|2|MÜŞTERİ REVİZYON İSTİYOR|Katı söküp müşterinin istediği yere tak. Süre dolmadan!|17|6a8ae8|musteri:2
bardak|2|BUL ÇİPİ AL PARAYI|Altın çip hangi bardakta? Gözünü ayırma, durunca tıkla.|15|e8584a|bardak:1
zincir|2|ZİNCİR MESAJ|Halka yeşilken tıkla, üst kata ilet. Tepeye varırsa slopların başına düşer.|15|b48aff|mesaj:1
kum|3|KUM FIRTINASI|Kumlanan katın üstünü imleçle sil. Temiz kule rüzgarla uçar!|15|e0a050|kum:0
slopcoin|3|SLOPCOIN FIRLADI|Çıktıkça para artar. Çakılmadan SAT'a bas!|15|f4bf3a|coin:1
kabul|3|HEPSİNİ KABUL ET|Her basış prompt'u katlar, bir de hata getirir. Nerede duracaksın?|15|8ed454|dugme:0
bomba|3|TİMSAH HAVA YOLLARI|Düşen bombaya tıkla, sektir. Kulenin yerine sloplar yesin.|15|ff8a5a|bomba:1
guncelleme|4|GÜNCELLEME YÜKLENİYOR|ERTELE'ye yetiş, prompt güçlensin. Yetişemezsen katların yeri karışır!|16|4a86d8|cip:0
goz|4|ANA MODEL BAKIYOR|Göz kapalıyken tıkla: 4 kat güçlü. Göz açıkken sakın kıpırdama!|15|ff5a7a|goz:2
turing|4|HANGİSİ İNSAN?|İkisi de "insanım" diyor. İnsan olanı tıkla.|17|b48aff|kisi:0
cizim|4|ÇİZİMLERİN ÇALINIYOR|Ana Model eğitim verisi topluyor. Pençelere tıkla, çizimlerini bıraksın!|15|c77dff|cizim:0
bosalt|-1|KUTUYU BOŞALT!|Ana Model kapağı indiriyor. Sayaç bitmeden düğmeyi tıkla, kır!|12|e2483d|bosalt:2
hirsiz|-1|ALTI PARMAKLI HIRSIZ|Katını kaptı, kaçıyor! Eline vur, bıraksın.|13|f0b090|el:1
reklam|-1|REKLAM ARASI|Açık kaldıkça para akar ama kule durur. Bıkınca kaçan X'i yakala!|14|b06adf|carpi:0
indirim|-1|EFSANE CUMA|Kutulardan birini tıkla, al. Adı bozuk yazılan SAHTE!|13|e2483d|etiket:0
captcha|-1|BEN ROBOT DEĞİLİM|İçinde karides olan kareleri tıkla. Olmayana değme!|15|5fa8d8|karo:3
mahkeme|-1|YAPAY MAHKEME|Haklı bulduğun kata tıkla: iki kat güçlenir. Öbürü küser.|14|c98f3a|hakim:1
""".strip().splitlines()
# ---------------------------------------------------------------- yetenek agaci
# id | baslik | aciklama | para (h=Hurda, c=Cip) | fiyat | carpan | seviye | ebeveyn | etki | deger | diyar | (bos)
CARDS = """
tornavida|Dededen Kalma Tornavida|Yıldız uçlu. Hiçbir vidaya uymuyor. (+%15 prompt gücü)|h|5|1.5|10||hasar|0.15|0|

dayi_hasar|Ortopedik Terlik Pro|Tabanında anahtarlık var, acıtan o. (Dayı +%30 hasar)|h|8|1.55|7|tornavida|hasar_dayi|0.30|0|
dayi_hiz|Çift Vardiya|Eve gitmedi. Evi zaten hurdalık. (Dayı %8 şansla iki kez çalışır)|h|11|1.6|5|dayi_hasar|tekrar_dayi|0.08|0|
dayi_cift|Sağ-Sol Kombinasyon|Ayağı üşüyor ama değdi. (Dayı +1 terlik)|h|20|1|1|dayi_hiz|ek_dayi|1|1|
dayi_hop|Hop Hemşerim!|Her 5. terlikte bağırır, duyan herkes donar.|h|22|1|1|dayi_cift|hop|1|1|
fan_hasar|Kanatçık Bileme|Parmak sokma. Sokan oldu. (Fan +%35 hasar)|h|10|1.55|7|tornavida|hasar_fan|0.35|0|
fan_itme|Ters Takılmış Fan|Üç yıl böyle çalışmış. (Fan +%25 itme)|h|14|1.7|4|fan_hasar|itme|0.25|0|
fan_toz|Uçak Motoru Sesi|Komşular belediyeyi aradı. (Fan +%15 alan)|h|9|1.6|4|fan_itme|alan_fan|0.15|1|
k_stajyer|Stajyer|Sigortası yok, klavyesi var. Vinçte yeni kat.|h|26|1|1|tornavida|kule|1|0|
stajyer_hasar|Junior Aranıyor (10 Yıl)|Deneyimi yok. Vuruyor. (Stajyer +%30 hasar)|h|13|1.55|7|k_stajyer|hasar_stajyer|0.30|0|
stajyer_alan|Yerine AI Aldılar|O da stajyeri işe aldı. (Stajyer +%20 alan)|h|10|1.7|4|stajyer_hasar|alan_stajyer|0.20|1|
stajyer_kosu|Kahve Getir Götür|Koşmayı orada öğrendi. (Stajyer %8 şansla iki kez çalışır)|h|11|1.6|5|stajyer_hasar|tekrar_stajyer|0.08|1|
k_bot|Reply-All Botu|Hurdalıkta da internet varmış. Vinçte yeni kat.|h|55|1|1|k_stajyer|kule|1|0|
bot_hasar|Tabii, İşte E-postanız:|[İSMİNİZİ BURAYA YAZIN] kısmı duruyor. (Bot +%30 hasar)|h|26|1.55|7|k_bot|hasar_bot|0.30|0|
bot_zincir|CC: Bütün Evren|Ana Model bile cevap yazdı. (Mail +1 kişi)|h|13|2.0|3|bot_hasar|ek_bot|1|1|
bot_kritik|KONU: ÇOK ACİL|Değilmiş. (Bot %8 şansla iki kez çalışır)|h|10|1.6|5|bot_hasar|tekrar_bot|0.08|1|
k_macun|Termal Macun|Pirinç tanesi kadar sürülür. Kovayla geldi. Vinçte yeni kat.|h|40|1|1|fan_hasar|kule|1|0|
macun_hasar|Pizzaya Yapıştırıcı|Arama motorunun özeti önerdi. (Macun +%40 hasar)|h|18|1.55|7|k_macun|hasar_macun|0.40|0|
macun_sure|Kurumayan Macun|Son kullanma tarihi 2011. (Birikinti +%25 kalır)|h|9|1.65|4|macun_hasar|sure_macun|0.25|1|
macun_yavas|Halıya Bulaştı|Çıkmaz artık. (Yavaşlatma +%6)|h|12|1.8|3|macun_sure|yavas|0.06|1|
k_yazici|Yazıcı|Siyah beyaz basmak için sarı istiyor. Vinçte yeni kat.|h|12|1|1|dayi_hiz|kule|1|1|
yazici_hasar|Avukatın Dilekçesi|İçindeki altı davanın hiçbiri yok. (Yazıcı +%35 hasar)|h|8|1.55|7|k_yazici|hasar_yazici|0.35|1|
yazici_sikisma|Kağıt Sıkışmaz|Yandan hafifçe vurdun. (Yazıcı %25 şansla iki kez çalışır)|h|16|1|1|yazici_hasar|tekrar_yazici|0.25|1|
yazici_hiz|Taslak Modu|Okunmuyor ama hızlı. (Yazıcı %8 şansla iki kez çalışır)|h|7|1.6|5|yazici_hasar|tekrar_yazici|0.08|2|
k_cayci|Çaycı|Sipariş vermedin, geldi. Vinçte yeni kat.|h|15|1|1|k_bot|kule|1|1|
cay_guc|Tavşan Kanı|İçen gözünü kırpmıyor. (Çay gücü +%12)|h|9|1.6|6|k_cayci|cay|0.12|1|
cay_alan|Askılı Tepsi|Dökmeden üç kat çıkar. (Çay gücü +%15)|h|7|1.7|4|cay_guc|cay|0.15|2|
k_psu|Güç Kaynağı|Üstünde 750W yazıyor. Yazıyor. Vinçte yeni kat.|h|13|1|1|k_macun|kule|1|2|
psu_hasar|Sigorta Yerine Folyo|Çikolatanın folyosu. (PSU +%35 hasar)|h|8|1.55|7|k_psu|hasar_psu|0.35|2|
psu_hiz|Uzatmaya Uzatma|Uzatmanın ucunda uzatma. (PSU %10 şansla iki kez çalışır)|h|9|1.6|5|psu_hasar|tekrar_psu|0.10|2|
psu_alan|Çok Güzel Kokuyor|Yanık değil, kestane. (PSU +%15 alan)|h|6|1.7|4|psu_hiz|alan_psu|0.15|3|
k_gpu|RTX (36 Taksit)|Son taksit torununda. Vinçte yeni kat.|h|14|1|1|k_yazici|kule|1|3|
gpu_hasar|Az Kullanılmış|Madenden çıkma ama beyefendiden. (RTX +%35 hasar)|h|8|1.55|7|k_gpu|hasar_gpu|0.35|3|
gpu_isi|Sahte Kare Üretimi|Üç kareden ikisi uydurma. (RTX ısınma tavanı +%25)|h|9|1.7|4|gpu_hasar|rampa|0.25|3|
gpu_menzil|Altına Kalem Koy|Çöküyordu. Artık çökmüyor. (RTX %8 şansla iki kez çalışır)|h|7|1.6|4|gpu_hasar|tekrar_gpu|0.08|3|

hiz_1|Kapağı Açık Kullan|İçine kedi girdi ama serin. (Prompt +%7 sık gelir)|h|16|1.65|6|tornavida|hiz|0.07|0|
menzil_1|Anten Yerine Askı|Çamaşır teli daha iyi çekiyor. (Prompt her katta +%1 daha büyür)|h|18|1.75|5|hiz_1|tirman|0.01|0|
hasar_1|BIOS'tan Overclock|Yazılar mavi, demek ki doğru yer. (+%20 prompt gücü)|h|7|1.55|8|hiz_1|hasar|0.20|1|
kritik|Çilekte Kaç R Var?|'İki' dedi. Emin. (+%4 kritik)|h|9|1.6|6|hasar_1|kritik|0.04|1|
kritik_guc|RGB Daha Parlak|Uçaklar iniyor. (Kritik +%35 vurur)|h|11|1.65|5|kritik|kritik_guc|0.35|1|
zirh_del|Yıldız Uç Buldum|Çekmecenin dibindeymiş. (Zırhın %15'i sayılmaz)|h|8|1.7|4|kritik|zirh_del|0.15|1|
pin|Altın Kaplama Pin|Annenin yüzüğünden. (Disket'in cevabı +%35 vurur)|h|10|1.6|6|menzil_1|cevap|0.35|0|
cevap_alan|Kısa Yazar mısın?|Yazmadı. 14 paragraf. (Cevap patlar: +14 px alan)|h|8|1.7|3|pin|cevap_alan|14|1|
cevap_ek|Devamını Yaz|Cümlenin ortasında kalmıştı. (Cevap +1 slopa daha gider)|h|14|3.0|2|cevap_alan|cevap_ek|1|2|
usta|Prompt Mühendisi|'Lütfen' yazınca daha iyi oluyor. (Prompt her katta +%2 daha büyür)|h|10|1.8|4|pin|tirman|0.02|1|
kablo|Uzatma Kablosu|Kendi kendine takılı, çalışıyor. (İki katı bağla: prompt döner, büyür, ısıtır. Sigortadan önce fişi çek)|h|12|1|1|hiz_1|dongu|1|1|
hasar_2|Sıvı Azot|Gözlük tak dediler, taktın mı? (+%35 prompt gücü)|h|7|1.55|8|hasar_1|hasar|0.35|2|
hiz_2|Termal Limit Kaldırıldı|Uyarıyı kapattık, sorun çözüldü. (Prompt +%9 sık gelir)|h|10|1.65|5|hasar_2|hiz|0.09|2|
boss_hasar|'Bu AI' Yorumu|İlk yorumu sen attın, çöktü. (Büyük slopa +%25 hasar)|h|8|1.6|6|hasar_1|boss|0.25|1|
hasar_3|Kuantum Tornavida|Hem sıkıyor hem gevşetiyor. (+%55 prompt gücü)|h|7|1.55|8|hasar_2|hasar|0.55|3|
hasar_4|Mahalle GPT'si|Kahvede eğitildi, her şeyi biliyor. (+%90 prompt gücü)|h|7|1.55|7|hasar_3|hasar|0.90|4|

vinc_kalite|Az Kullanılmış Vinç|Sahibi bayanmış, sadece pazara gitmiş. (%6 şansla 2. seviye kat)|h|15|1.7|5|tornavida|vinc_kalite|0.06|0|
vinc_sec|Dördüncü Kanca|Yanlışlıkla iki kişi sipariş etti. (Vinç 4 kat getirir)|h|45|1|1|vinc_kalite|vinc_secenek|1|0|
faiz|Beğenmedim, Geri Götür|İade süresi 14 gün, sen 14 saniye. (Turda +1 kez vinci yenile)|h|14|1.9|4|vinc_sec|vinc_yenile|1|0|
toptan|Toptan Alana İndirim|Koliyle geldi. (Tura +1 fazla katla başla)|h|34|3.0|2|vinc_kalite|baslangic|1|0|
mesai|Mesai Ücreti Yok|Pizza söyledik ya. (Mesai çubuğu +%12 hızlı dolar)|h|13|1.65|6|vinc_kalite|mesai|0.12|0|
yakala|Kelebek Ağı|Kelebek görmedi hiç. (Sloplar +%3 şansla bayılır, yakala)|h|16|1.65|5|mesai|yakala|0.03|0|
slop_guc|Stockholm Sendromu|Bizi sevmeye başladılar. (Slop katlar +%12 güçlü)|h|9|1.65|6|yakala|slop_guc|0.12|1|
kidem|Eğitim Verisi|Bu sefer izin aldılar. (İlk Dayı bir seviye yukarı başlar)|h|40|4.0|2|toptan|kidem|1|1|
tekrar|İleri > İleri > Son|Okumadan geçtin. (OTO düğmesi: katları kendi seçer, dizer)|h|24|1|1|toptan|oto|1|0|
turbo|Turbo Düğmesi|Bu sefer işe yarıyor. (x3 hız açılır)|h|10|1|1|tekrar|turbo|1|1|

lehim_1|Lehim Teli|Kokusu kafa yapar, aç pencereyi. (Katlar +%25 canlı)|h|7|1.5|8|tornavida|kule_can|0.25|0|
kat_1|Kat Karşılığı Müteahhit|Üç daire onun, biri senin. O da bodrum. (Kule +1 kat)|h|18|2.4|3|lehim_1|kat|1|0|
lehim_2|Babanın Havyası|Ucu eğri, kalbi temiz. (Dalga arasında +%8 onarır)|h|12|1.65|5|kat_1|onar|0.08|0|
kat_2|Kaçak Kat|Belediye gelirse çatı katı deriz. (Kule +1 kat)|h|16|2.6|2|kat_1|kat|1|2|
bodrum|Zemin Etüdü: Aşağısı Boş|Mühendis düştü, bodrumdan el salladı. (Isırıkla yıkılan eski kat bodruma iner, prompt oradan büyüyerek girer)|h|20|1|1|lehim_1|bodrum|1|0|
strafor|Strafor Kolon|Mühendis onayladı. Mühendis de AI. (Katlar +%50 canlı)|h|8|1.55|8|lehim_2|kule_can|0.50|1|
demir|Nervürlü Demir|İçinden pipet çıkmadı bu sefer. (Katlar +%100 canlı)|h|8|1.55|8|strafor|kule_can|1.0|3|
can_1|Pamukla Alkol|Disketi sildin, biraz da sen kokladın. (+12 dayanma)|h|7|1.45|10|lehim_1|can|12|0|
sogut_1|Vantilatörü Dayadım|Ayaklı olan. Başını da sallıyor. (Saniyede 0.25 soğur)|h|12|1.65|6|can_1|sogutma|0.25|0|
filtre|Çoraptan Filtre|Tek teki. (Isırıklar -%6)|h|11|1.6|6|can_1|filtre|0.06|0|
pencere|Pencereyi Aç|Cereyan yapar dediler. (Dalga bitince 6 soğur)|h|7|1.65|5|sogut_1|dalga_sogut|6|1|
can_2|Yazma Koruması|Disketin köşesindeki küçük tırnak. Kaydırdın. (+45 dayanma)|h|7|1.5|8|can_1|can|45|1|
kilit|Ben Robot Değilim|Robotlar geçemedi. Sen de geçemedin. (Disket'e ilk 2 ısırık sayılmaz)|h|12|2.0|3|filtre|kilit|2|1|
kapi|Çerezleri Kabul Et|342 ortakla tek tek tanışıyorlar. (Slop -%4 hız)|h|10|1.75|5|filtre|agir|0.04|1|
sogut_2|Buz Kalıbı|Poşete koydun değil mi? Koydun değil mi? (Saniyede 1.5 soğur)|h|8|1.6|6|pencere|sogutma|1.5|2|
kirmizi|Sunucular Yoğun|'Lütfen sonra deneyin.' Denemiyoruz. (Sıcakken prompt +%12 sık)|h|9|1.7|4|can_2|sicak|0.12|2|
can_3|yeni_SON_son_v3|Yedeğin yedeğinin yedeği. (+220 dayanma)|h|7|1.5|8|can_2|can|220|3|

hurda_1|Hurdacı Geldi Hanım|Megafonu da biz aldık. (+%18 Hurda)|h|9|1.55|8|tornavida|hurda|0.18|0|
erken|Demo Sürümü|Oyun bitmedi ama fragmanı 4K. (Erken çağırma ödülü +%50)|h|12|1.7|4|hurda_1|erken|0.50|0|
harclik|Reklam Geliri|Karides videosuna üç reklam girdi. (Biten dalga +%35 Hurda)|h|13|1.6|6|hurda_1|dalga|0.35|0|
hurda_2|Eskiciyle Pazarlık|'Abla bunun bakırı var.' (+%25 Hurda)|h|7|1.55|8|hurda_1|hurda|0.25|1|
taki|31 Milyon Beğeni|Hepsi aynı teyzeden. (Büyük slop +%60 Hurda)|h|9|1.65|5|harclik|taki|0.60|1|
kasadan|Çöpten Çıkanlar|Düğme, pil, altıncı parmak. (Düşman %2 şansla 10 kat Hurda)|h|8|1.7|5|hurda_2|sansli|0.02|2|
hurda_3|Bakır Kablo Soyma|Televizyon izlerken yapılır. (+%35 Hurda)|h|7|1.55|7|hurda_2|hurda|0.35|2|
hurda_4|Pin Eritme|Bir çipten bir diş dolusu altın. (+%50 Hurda)|h|7|1.55|7|hurda_3|hurda|0.50|3|
hurda_5|Verilerini Sattık|Kimse almadı, geri verdiler, onu da sattık. (+%75 Hurda)|h|7|1.55|6|hurda_4|hurda|0.75|4|

imlec_1|Islak Mendil|Ekranı da siler, altıncı parmağı da. (Elle prompt +%40 güç)|h|6|1.5|8|tornavida|imlec|0.40|0|
imlec_alan|Süpürge Ucu|İnce olan. Hep kaybolan. (Elle cevap patlar: +8 px alan)|h|13|1.75|4|imlec_1|imlec_alan|8|0|
imlec_hiz|Çift Tık Hastalığı|Bir basıyorsun, iki basıyor. (Elle prompt +%12 sık)|h|12|1.65|5|imlec_1|imlec_hiz|0.12|0|
islak|Islak El|Prize değmesin. (Elle cevap yavaşlatır)|h|12|1|1|imlec_alan|islak|1|1|
imlec_2|Usta Çekici|Hassas elektronik için. (Elle prompt +%50 güç)|h|7|1.6|6|imlec_hiz|imlec|0.50|1|
imlec_3|Balyoz|Garanti dışı. (Elle prompt +%80 güç)|h|8|1.7|5|imlec_2|imlec|0.80|3|
overclock|OVERCLOCK|Üstünde yumurta pişer, kule coşar. Tuşa bas: 6 sn +%60 hız.|h|30|1|1|imlec_1|oc|1|0|
oc_sure|Sucuklu Olsun|Biraz daha dursun ocakta. (Overclock +1 sn)|h|9|1.65|5|overclock|oc_sure|1|1|
oc_guc|Kırmızı Bölge|İbre orada yaşamaya alıştı. (Overclock +%15 güç)|h|9|1.65|5|oc_sure|oc_guc|0.15|1|
oc_bekle|Fişi Çek Tak|Yirmi yıllık teknik servis sırrı. (Overclock -%9 bekleme)|h|7|1.65|4|oc_guc|oc_bekle|0.09|2|
devril|KERESTE!|Yapı denetimi geçti: DEVRİL. Tuşa bas: kule yana yatar, altındakini ezer.|h|48|1|1|imlec_alan|devril|1|0|
devril_guc|Zemin Etüdü Yapılmadı|Yapan da AI'ymış. (Devrilme +%25 ezer)|h|9|1.6|6|devril|devril_guc|0.25|1|
devril_sersem|Avize Sallandı|'Deprem mi oluyo?' (Ezilen +0.4 sn sersem kalır)|h|8|1.65|4|devril_guc|devril_sersem|0.4|1|
devril_bekle|Hacıyatmaz|Dibi ağır, kafası boş. (Devrilme -%9 bekleme)|h|7|1.65|4|devril_guc|devril_bekle|0.09|2|

c_windows|Kaçak Windows|Sağ altta yazı var, görmezden gel. (Prompt gücü x1.5)|c|2||1|hiz_1|hasar|0.5|1|
c_kat|İmar Affı|Affettiler. Sen de kendini affet. (Kule +1 kat)|c|3||1|kat_1|kat|1|1|
c_sahibinden|Sahibinden Temiz|Doktor kullanmış. Sadece Solitaire. (Hurda x1.5)|c|3||1|hurda_2|hurda|0.5|1|
c_ekip|Aile Değil, Ekibiz|Takım çalışması posteri asıldı. (Farklı her kat +%6 hasar)|c|3||1|usta|ekip|0.06|2|
c_format|Format At|Turda bir kez: mavi ekranda herkes silinir, sıcaklık düşer.|c|4||1|can_2|format|1|2|
c_cay|Sınırsız Çay|Bardak hiç boşalmıyor. (Çay gücü x1.5)|c|3||1|cay_alan|cay|0.5|2|
c_cekirdek|Çift Çekirdek|Biri çalışıyor, öbürü izliyor. (Prompt x1.35 sık gelir)|c|5||1|hiz_2|hiz|0.35|3|
c_agi|AGI (Bu Hafta Geldi)|Geldi, çay istedi. (Cevapların %20'si 3.5 kat vurur)|c|6||1|hasar_3|agi|1|4|
""".strip().splitlines()

# Diyara gore Hurda fiyat carpani: denge ayari icin tek kol budur.
PRICE = [1.18, 13.7, 104.0, 625.0, 3200.0]


def esc(text):
    return text.replace("\\", "\\\\").replace('"', '\\"')


def write(folder, name, script, fields):
    lines = [f'[gd_resource type="Resource" script_class="{script[1]}" format=3]', "",
             f'[ext_resource type="Script" path="res://{script[0] if script[0].startswith("scripts/") else "resources/" + script[0]}" id="1"]', "", "[resource]", 'script = ExtResource("1")']
    lines += [f"{key} = {value}" for key, value in fields]
    with open(os.path.join(ROOT, folder, name + ".tres"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")


def text(value):
    return f'"{esc(value)}"'


def color(code):
    return "Color(%s, 1)" % ", ".join("%.5f" % (int(code[i:i + 2], 16) / 255) for i in (0, 2, 4))


for folder in ("floors", "enemies", "boards", "cards", "combos", "events"):
    os.makedirs(os.path.join(ROOT, folder), exist_ok=True)
    for old in glob.glob(os.path.join(ROOT, folder, "*.tres")):
        os.remove(old)

card_ids = [row.split("|")[0] for row in CARDS if row.strip()]
evos = {row.split("|")[0]: row.split("|") for row in EVOS}
base_ids = [row.split("|")[0] for row in FLOORS]
assert all(len(v) == 6 and v[0] in base_ids and v[1] in base_ids for v in evos.values())


def strings(items):
    return "PackedStringArray(%s)" % ", ".join(map(text, items))


for order, row in enumerate(MATTERS):
    v = row.split("|")
    assert len(v) == 13 and all(x in evos or x[1:] in VEINS for x in v[5:7]) and all(x in base_ids for x in v[7].split("+")), row
    write("floors", "%02d_%s" % (len(FLOORS) + order, v[0]), ("td/td_floor_data.gd", "TdFloorData"), [("id", text(v[0])), ("title", text(v[1])), ("sheet", text("w2_" + v[0])), ("kind", KINDS.index("cip")), ("tint", color(v[3])),
        ("role", text(v[11])), ("act", ACTS.index("MATTER")), ("damage", float(v[8])), ("power", float(v[9])), ("master_text", text(v[12])), ("cut", "Vector2(22, 60)"), ("zoom", 1.0 if v[5][0] != "@" else 1.15),
        ("ingredients", strings(v[5:7])), ("matter", text(v[2])), ("vein", VEINS.index(v[4])), ("element", text(v[7])), ("sturdy", float(v[10]))])

for order, row in enumerate(FLOORS):
    v = row.split("|")
    assert len(v) == 13 and (not v[9] or v[9] in card_ids), row
    top, bottom = v[11].split("-")
    write("floors", "%02d_%s" % (order, v[0]), ("td/td_floor_data.gd", "TdFloorData"), [("id", text(v[0])), ("title", text(v[1])), ("sheet", text(("k2_" if v[2] == "slop" else "w2_") + v[0])), ("kind", KINDS.index(v[2])), ("tint", color(v[3])), ("role", text(v[4])),
        ("act", ACTS.index(v[5])), ("damage", float(v[6])), ("power", float(v[7])), ("master_text", text(v[8])), ("unlock_card", text(v[9])), ("from_board", int(v[10])),
        ("cut", f"Vector2({top}, {bottom})"), ("zoom", float(v[12]))] +
        ([("ingredients", strings(FUSIONS[v[0]])), ("vein", VEINS.index(BREWS[v[0]][0])), ("element", text(BREWS[v[0]][1]))] if v[0] in FUSIONS else []) +
        ([("element", text(evos[v[0]][1])), ("evo_titles", strings(evos[v[0]][2::2])), ("evo_texts", strings(evos[v[0]][3::2]))] if v[0] in evos else []) +
        ([("sturdy", dict(kutuk=4.0, filtre=2.0)[v[0]])] if v[0] in ("kutuk", "filtre") else []))

floor_ids = [row.split("|")[0] for row in FLOORS]
for order, row in enumerate(COMBOS):
    v = row.split("|")
    assert len(v) == 4 and v[0] in floor_ids and v[1] in floor_ids, row
    write("combos", "%02d_%s_%s" % (order, v[0], v[1]), ("td/td_combo_data.gd", "TdComboData"), [("below", text(v[0])), ("above", text(v[1])), ("title", text(v[2])), ("joke", text(v[3])), ("power", COMBO_POWER)])

enemy_ids = []
for row in ENEMIES:
    v = row.split("|")
    enemy_ids.append(v[0])
    write("enemies", v[0], ("td/td_enemy_data.gd", "TdEnemyData"), [("id", text(v[0])), ("title", text(v[1])), ("sheet", text("w2_" + v[0]))] +
        list(zip("hp speed heat scrap radius zoom weight".split(), [float(x) * (PACE if k == 1 else 1) for k, x in enumerate(v[2:9])])) + [("quirk", TRAITS.index(v[9])), ("power", float(v[10])), ("tip", text(v[11]))])

for order, b in enumerate(BOARDS):
    waves = b["waves"].strip().splitlines()
    assert len(waves) == 10
    for wave in waves:
        for group in wave.split():
            assert re.fullmatch(r"(\w+)\*\d+@[\d.]+", group) and group.split("*")[0] in enemy_ids, group
    write("boards", "%d_%s" % (order, b["id"]), ("td/td_board_data.gd", "TdBoardData"), [("id", text(b["id"])), ("title", text(b["title"])), ("subtitle", text(b["subtitle"])),
        ("ground", color(b["ground"])), ("trace", color(b["trace"])), ("favors", ["hurda", "cip", "ikisi"].index(b["favors"])), ("waves", "PackedStringArray(%s)" % ", ".join(map(text, waves))),
        ("hp_scale", float(b["hp"])), ("growth", b["growth"]), ("scrap_scale", float(b["scrap"])), ("boss", text(b["boss"])), ("chips", b["chips"]),
        ("event", text(next(row for row in EVENTS if row.split("|")[1] == str(order)).split("|")[0]))])

for order, row in enumerate(EVENTS):
    v = row.split("|")
    assert len(v) == 7 and len(v[3]) <= 80 and -1 <= int(v[1]) < len(BOARDS), row
    icon, frame = v[6].split(":")
    write("events", "%02d_%s" % (order, v[0]), ("scripts/td/td_event_data.gd", "TdEventData"), [("id", text(v[0])), ("title", text(v[2])), ("hint", text(v[3])), ("board", int(v[1])), ("seconds", float(v[4])),
        ("tint", color(v[5])), ("icon", text(icon)), ("icon_frame", int(frame))])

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
