class_name W4Bilgi
## WORLD 4'ün derinlik listeleri: düşman huyları, hava, yol ödülleri, hamiler ve hediyeleri, mahalle dükkânları, kahramanlar, yokuşlar.
## Burada kural yoktur: hepsini w4_yol.gd uygular, w4_game.gd ve w4_mahalle.gd çizer. Sıralar tools/build_w4_hami.py ile aynıdır.

## Sürünün huyu. Her yolda birkaçı bulunur, tabelada yazar; hangi silah ve organın işe yaradığını bunlar değiştirir.
const HUYS: Dictionary[String, Dictionary] = {
	"zirhli": {"name": "ZIRHLI", "text": "Hafif vuruş işlemez", "tip": "Tek ve sert vur, ya da yak, kokut", "tint": Color("b8c4d8")},
	"kalkanli": {"name": "KALKANLI", "text": "Silahın sekiyor", "tip": "İt, çek ya da sersemlet, kalkanı düşsün", "tint": Color("5aa8ff")},
	"hayalet": {"name": "HAYALET", "text": "Vuruş içinden geçer", "tip": "Dert bulaştır, elle tutulur olur", "tint": Color("d8c8ff")},
	"sabunlu": {"name": "SABUNLU", "text": "Dert tutmaz, kayar", "tip": "Silah ve organ işi, dertle uğraşma", "tint": Color("ffb0e0")},
	"hemsire": {"name": "HEMŞİRE", "text": "Yanındakileri iyileştirir", "tip": "Arkaya uzan: GÖZ, DİL, POMPA", "tint": Color("ff7a8a")},
	"bolunen": {"name": "BÖLÜNEN", "text": "Ölünce ikiye ayrılır", "tip": "Geniş vuran ve bulaşan iyi gelir", "tint": Color("8ae0b8")},
	"ofkeli": {"name": "ÖFKELİ", "text": "Yarı canda koşar, sert vurur", "tip": "Uzakta tut ya da çabuk bitir", "tint": Color("ff5a3a")},
	"gazli": {"name": "GAZLI", "text": "Dibinde ölürse canın yanar", "tip": "Uzakta öldür, patlaması onlara da değer", "tint": Color("b8d83a")},
}
const HUY_ORDER: Array[String] = ["zirhli", "kalkanli", "hayalet", "sabunlu", "hemsire", "bolunen", "ofkeli", "gazli"]

const HAVA: Dictionary[String, Dictionary] = {
	"acik": {"name": "AÇIK HAVA", "text": "Hava güzel. Şüpheli."},
	"yagmur": {"name": "YAĞMUR", "text": "Herkes ÇAMURLU gelir. Yangın çabuk söner."},
	"sicak": {"name": "KAVURUCU SICAK", "text": "Yangın iki kat uzun sürer. Herkes hızlı."},
	"firtina": {"name": "FIRTINA", "text": "Yıldırım düşer. Çoğu onlara, arada sana."},
	"sis": {"name": "SİS", "text": "Uzağı göremezsin. ŞANS +%15."},
	"ruzgar": {"name": "ARKADAN RÜZGÂR", "text": "Hızlı yürürsün. Onlar da hızlı."},
	"cop": {"name": "ÇÖP GÜNÜ", "text": "KOKU iki kat birikir. Çöpten eşya çıkar."},
}
const HAVA_ORDER: Array[String] = ["acik", "yagmur", "sicak", "firtina", "sis", "ruzgar", "cop"]

## Yolun vaadi: üç yoldan birini seçtiren şey.
const PRIZES: Dictionary[String, String] = {
	"bagcik": "BAĞCIK İKİ KAT", "azman": "BİR AZMAN FAZLA", "hami": "HAMİLER SIK GELİR",
	"esya": "EŞYA BİR GÖMLEK ÜSTÜN", "organ": "BİR ORGAN HEMEN BÜYÜR", "olay": "BİR OLAY FAZLA",
}

## HAMİLER: her üçüncü seviyede organ yerine biri gelir, kendi işinden üç hediye uzatır. Hediye üç kademedir.
const PATRONS: Dictionary[String, Dictionary] = {
	"sevket": {"name": "KOMBİCİ ŞEVKET", "theme": "KOR", "shop": "kombi", "tint": Color("ff6b2c"), "say": ["Üşümüşsün. Kombiyi sonuna kadar açtım.", "Duman normal. Alev de normal. Kaçmam da normal."]},
	"voltan": {"name": "ELEKTRİKÇİ VOLTAN", "theme": "CEREYAN", "shop": "trafo", "tint": Color("ffe23a"), "say": ["Sayaç mı? Ben sayaç göremiyorum.", "Şu iki kabloyu tut. Tuttun mu? Demek doğru kabloymuş."]},
	"riza": {"name": "LAĞIMCI RIZA", "theme": "ÇAMUR", "shop": "rogar", "tint": Color("b07a4a"), "say": ["Tıkanıklık boruda değil kardeşim, hayatta.", "Aşağısı sıcak. Arada sen de in."]},
	"kokarca": {"name": "KOKARCA HANIM", "theme": "KOKU", "shop": "parfum", "tint": Color("9ad83a"), "say": ["Buna koku deme. İmza de.", "Üç fıs yeter. Ben otuz sıkarım."]},
	"vampir": {"name": "NÖBETÇİ VAMPİR", "theme": "KAN", "shop": "kan", "tint": Color("ff4a5a"), "say": ["Kan tahliline mi geldin? Ben de acıkmıştım.", "Kan grubun ne? Fark etmez, ayırmam."]},
	"tombala": {"name": "TOMBALACI", "theme": "KAOS", "shop": "salon", "tint": Color("c88af0"), "say": ["Torbada ne varsa o! İtiraz yok!", "Doksan dokuz! Yok öyle sayı ama çıktı!"]},
	"husnu": {"name": "KAPICI HÜSNÜ", "theme": "KALKAN", "shop": "kapici", "tint": Color("5aa8ff"), "say": ["Ayakkabıyla girilmez. Sen... neyse, geç.", "Bu kapıdan yirmi yıldır sinek geçmedi. Sinekler şikâyetçi."]},
	"ziya": {"name": "BİLEYCİ ZİYA", "theme": "SİLAH", "shop": "bileyci", "tint": Color("d8dcf0"), "say": ["Kör bu. Ben de körüm ama anlaşırız.", "Kıpırdama dedim. Kıpırdadın. Neyse, kulağın çoktu."]},
}
const PATRON_ORDER: Array[String] = ["sevket", "voltan", "riza", "kokarca", "vampir", "tombala", "husnu", "ziya"]

## {v} kademenin değeridir. Hepsi bir kural değiştirir; düz "hasar +" yoktur.
const GIFTS: Dictionary[String, Dictionary] = {
	"kundak": {"of": "sevket", "name": "KUNDAKÇI", "text": "Dertsiz vuruşların %{v} ihtimalle yakar.", "v": [15, 25, 36]},
	"petek": {"of": "sevket", "name": "PETEK", "text": "Yanan her düşman seni %{v} hızlandırır.", "v": [2, 3, 4.5]},
	"merdiven": {"of": "sevket", "name": "YANGIN MERDİVENİ", "text": "Yanan ölünce ateşi {v} kişiye geçer.", "v": [1, 2, 3]},
	"harli": {"of": "sevket", "name": "HARLI ATEŞ", "text": "Yangın %{v} sert yakar.", "v": [60, 120, 200]},
	"atesli": {"of": "sevket", "name": "ATEŞ BASTI", "text": "Yananlar koşar ama her şeyden %{v} fazla yara alır.", "v": [30, 50, 75]},
	"hat": {"of": "voltan", "name": "KAÇAK HAT", "text": "Silahının her {v}. vuruşu üç kişiye cereyan atlatır.", "v": [4, 3, 2]},
	"sigorta": {"of": "voltan", "name": "GEVŞEK SİGORTA", "text": "Cereyan üç değil İKİ vuruşta çarpar, %{v} sert.", "v": [20, 60, 110]},
	"kisa": {"of": "voltan", "name": "KISA DEVRE", "text": "Sana vuran çarpılır, yanındakiler de. Güç {v}.", "v": [1.2, 2, 3]},
	"paratoner": {"of": "voltan", "name": "PARATONER", "text": "Her {v} saniyede en kalabalığa yıldırım iner.", "v": [7, 5, 3]},
	"sarj": {"of": "voltan", "name": "ŞARJ", "text": "Cereyan kime değerse UCUBE ANI %{v} dolar.", "v": [0.6, 1, 1.5]},
	"banyo": {"of": "riza", "name": "ÇAMUR BANYOSU", "text": "Çamurlular %{v} zayıf vurur.", "v": [25, 40, 55]},
	"kaygan": {"of": "riza", "name": "KAYGAN ZEMİN", "text": "İttiğin {v} kat uzağa kayar ve çamurlanır.", "v": [1.5, 2, 2.6]},
	"rogar": {"of": "riza", "name": "AÇIK RÖGAR", "text": "Her {v} saniyede kapak açılır, canı azalanı yutar.", "v": [11, 8, 5]},
	"kuru": {"of": "riza", "name": "KURUYAN ÇAMUR", "text": "Çamuru kuruyan {v} saniye taş kesilir.", "v": [0.8, 1.2, 1.7]},
	"batak": {"of": "riza", "name": "DİZ BOYU", "text": "Çamurlular her şeyden %{v} fazla yara alır.", "v": [20, 32, 46]},
	"esans": {"of": "kokarca", "name": "KALICI ESANS", "text": "Koku 8 değil {v} kat birikir.", "v": [12, 16, 22]},
	"bulasik": {"of": "kokarca", "name": "BULAŞICI", "text": "Kokan ölünce kokusu {v} kat uzağa bulaşır.", "v": [1.8, 2.6, 3.6]},
	"curuk": {"of": "kokarca", "name": "ÇÜRÜK", "text": "Kokunun her katı aldığı yarayı %{v} büyütür.", "v": [3, 4.5, 6]},
	"bulut": {"of": "kokarca", "name": "PARFÜM SİSİ", "text": "Dibine gelen her saniye {v} kat kokar.", "v": [1, 2, 3]},
	"bayilt": {"of": "kokarca", "name": "BAYILTAN", "text": "{v} kat kokan bayılır.", "v": [8, 6, 4]},
	"kesik": {"of": "vampir", "name": "İNCE KESİK", "text": "Silahın kanatır: vuruşun %{v} kadarı dört saniyede akar.", "v": [50, 85, 130]},
	"tahlil": {"of": "vampir", "name": "KAN TAHLİLİ", "text": "Kanayan ölünce {v} can dolar.", "v": [0.5, 0.9, 1.4]},
	"fazla": {"of": "vampir", "name": "FAZLA KAN", "text": "Taşan can KALKAN olur, canının %{v} kadarı birikir.", "v": [20, 35, 55]},
	"ackarin": {"of": "vampir", "name": "AÇ KARNINA", "text": "Canın yarının altındayken %{v} hızlısın.", "v": [25, 45, 70]},
	"tabut": {"of": "vampir", "name": "YEDEK TABUT", "text": "Bir kez ölünce yarı canla kalkarsın, çevren kanar.", "v": [1]},
	"dogus": {"of": "tombala", "name": "DERTLİ DOĞMUŞLAR", "text": "Gelenlerin %{v} kadarı bir dertle doğar.", "v": [25, 45, 70]},
	"kupon": {"of": "tombala", "name": "ÇİFT KUPON", "text": "Tepkime %{v} ihtimalle iki kez olur.", "v": [25, 45, 70]},
	"cinko": {"of": "tombala", "name": "ÇİNKO", "text": "Dertsiz vuruşların %{v} ihtimalle rastgele dert bulaştırır.", "v": [8, 13, 19]},
	"sayi": {"of": "tombala", "name": "TOMBALA", "text": "Her {v} tepkimede bir sayı okunur, HERKES yara alır.", "v": [10, 7, 4]},
	"torba": {"of": "tombala", "name": "TORBA KARIŞTI", "text": "Her {v} saniyede rastgele bir organ üç kez çalışır.", "v": [8, 6, 4]},
	"kapi": {"of": "husnu", "name": "DEMİR KAPI", "text": "Her {v} saniyede bir darbeyi tutar.", "v": [12, 8, 5]},
	"paspas": {"of": "husnu", "name": "DİKENLİ PASPAS", "text": "Sana vuranın ayağına batar. Güç {v}.", "v": [1.5, 3, 5]},
	"deste": {"of": "husnu", "name": "ANAHTAR DESTESİ", "text": "Her zırh silahını %{v} güçlendirir.", "v": [3, 5, 8]},
	"silindi": {"of": "husnu", "name": "MERDİVEN SİLİNDİ", "text": "Dibine gelen %{v} ihtimalle kayıp düşer.", "v": [20, 32, 45]},
	"disari": {"of": "husnu", "name": "HERKES DIŞARI", "text": "ERKEN bağırsan da Boss kabuğundan {v} parça kopar.", "v": [1, 2, 3]},
	"bile": {"of": "ziya", "name": "KESKİN AĞIZ", "text": "Silahının şanslı vuruşu {v} kat olur.", "v": [2.6, 3, 3.6]},
	"seri": {"of": "ziya", "name": "SERİ EL", "text": "Şanslı vuruştan sonra silahın iki saniye %{v} hızlanır.", "v": [20, 35, 50]},
	"sek": {"of": "ziya", "name": "SEKTİRME", "text": "Silahın değdiği yerden {v} kişiye daha seker.", "v": [1, 2, 3]},
	"infaz": {"of": "ziya", "name": "İNFAZ", "text": "Canı %{v} altına düşeni silahın bitirir.", "v": [8, 12, 17]},
	"tornavida": {"of": "ziya", "name": "TORNAVİDA", "text": "Şanslı vuruş Boss kabuğunu {v} saniyede bir çatlatır.", "v": [4, 3, 2]},
}
const GIFT_ORDER: Array[String] = [
	"kundak", "petek", "merdiven", "harli", "atesli", "hat", "sigorta", "kisa", "paratoner", "sarj",
	"banyo", "kaygan", "rogar", "kuru", "batak", "esans", "bulasik", "curuk", "bulut", "bayilt",
	"kesik", "tahlil", "fazla", "ackarin", "tabut", "dogus", "kupon", "cinko", "sayi", "torba",
	"kapi", "paspas", "deste", "silindi", "disari", "bile", "seri", "sek", "infaz", "tornavida",
]

## ORTAK İŞ: iki hamiden de ikişer hediyen varsa ikisi bir olup getirir.
const DUOS: Dictionary[String, Dictionary] = {
	"yangin": {"of": ["sevket", "voltan"], "name": "TRAFO YANGINI", "text": "SİGORTA iki kat uzağa sıçrar, değdiğini yakar."},
	"tugla": {"of": ["sevket", "riza"], "name": "TUĞLA FABRİKASI", "text": "TUĞLA olanın yanındakiler de pişer, donar."},
	"gaz": {"of": ["sevket", "kokarca"], "name": "DOĞALGAZ", "text": "GAZ patlaması değdiğini yeniden kokutur. Zincir olur."},
	"islak": {"of": ["voltan", "riza"], "name": "ISLAK ZEMİN", "text": "ÇARPILMA bütün ekrana yayılır, bir buçuk kat sert."},
	"fosep": {"of": ["riza", "kokarca"], "name": "FOSEPTİK", "text": "BATAKLIK iki kat geniş, iki kat uzun."},
	"baygin": {"of": ["voltan", "kokarca"], "name": "TOPLU BAYGINLIK", "text": "FENALIK bulaşıcı: yanındakiler de kaçar, çarpışır."},
	"kasap": {"of": ["vampir", "ziya"], "name": "KASAP HAVASI", "text": "Kanayana silahın %50 sert vurur."},
	"kanbagi": {"of": ["vampir", "husnu"], "name": "KAN BAĞI", "text": "Tutulan her darbe 6 can doldurur, çevreni kanatır."},
	"cit": {"of": ["voltan", "husnu"], "name": "ELEKTRİKLİ ÇİT", "text": "Tutulan her darbe çevrendeki herkesi çarpar."},
	"ikramiye": {"of": ["tombala", "ziya"], "name": "BÜYÜK İKRAMİYE", "text": "Şanslı vuruş arada bağcık düşürür, seni 1 can doldurur."},
}
const DUO_ORDER: Array[String] = ["yangin", "tugla", "gaz", "islak", "fosep", "baygin", "kasap", "kanbagi", "cit", "ikramiye"]

## MAHALLE: dükkânlar arsaya konur, sürüklenir. Aynısının üstüne konan BÜYÜR. Komşusunu seven bir buçuk, sevmeyen yarım çalışır.
## unit: bir güç başına ne verdiği ({v}). from: kaçıncı Boss yenilince satılmaya başlar (öncesinde izi yoktur). patron: gelen hami.
const SHOPS: Dictionary[String, Dictionary] = {
	"firin": {"name": "FIRIN", "text": "Canın +{v}", "unit": 10.0, "cost": 20, "from": 0, "likes": ["kombi", "taban"], "hates": ["rogar"]},
	"demirci": {"name": "DEMİRCİ", "text": "Yalnız SİLAHIN +%{v}", "unit": 5.0, "cost": 25, "from": 0, "likes": ["bileyci", "kombi"], "hates": ["taban"]},
	"nefes": {"name": "FISKİYE", "text": "BAĞIR %{v} çabuk hazır", "unit": 10.0, "cost": 20, "from": 0, "likes": ["rogar", "kapici"], "hates": ["trafo"]},
	"ip": {"name": "İPLİKÇİ", "text": "Bağcık +%{v}", "unit": 15.0, "cost": 25, "from": 0, "likes": ["parfum", "vitrin"], "hates": ["kombi"]},
	"taban": {"name": "DOĞUMEVİ", "text": "Yola bir organla çıkarsın, {v} seçenek", "unit": 1.0, "cost": 40, "from": 1, "likes": ["kan", "firin"], "hates": ["demirci"]},
	"vitrin": {"name": "KUTUCU", "text": "Eşya %{v} daha havalı düşer", "unit": 5.0, "cost": 45, "from": 1, "likes": ["ip", "salon"], "hates": ["nefes"]},
	"can": {"name": "ÇANCI", "text": "Kartları {v} kez yeniden kararsın", "unit": 1.0, "cost": 30, "from": 1, "likes": ["kapici", "salon"], "hates": ["kan"]},
	"simya": {"name": "SİMYACI", "text": "Tepkimeler %{v} sert", "unit": 12.0, "cost": 40, "from": 2, "likes": ["trafo", "parfum"], "hates": ["firin"]},
	"tek": {"name": "SOL TEK", "text": "Yanında yürür, silahını %{v} güçle sallar", "unit": 9.0, "cost": 220, "from": 4, "likes": ["taban", "demirci"], "hates": ["bileyci"]},
	"kombi": {"name": "KOMBİ SERVİSİ", "text": "ŞEVKET'i yola çağırır", "unit": 1.0, "cost": 35, "from": 1, "likes": ["firin", "trafo"], "hates": ["nefes"], "patron": "sevket"},
	"trafo": {"name": "KAÇAK TRAFO", "text": "VOLTAN'ı yola çağırır", "unit": 1.0, "cost": 30, "from": 0, "likes": ["simya", "kombi"], "hates": ["nefes"], "patron": "voltan"},
	"rogar": {"name": "RÖGAR", "text": "RIZA'yı yola çağırır", "unit": 1.0, "cost": 35, "from": 1, "likes": ["nefes", "kapici"], "hates": ["parfum"], "patron": "riza"},
	"parfum": {"name": "PARFÜMERİ", "text": "KOKARCA'yı yola çağırır", "unit": 1.0, "cost": 35, "from": 1, "likes": ["simya", "ip"], "hates": ["rogar"], "patron": "kokarca"},
	"kan": {"name": "KAN MERKEZİ", "text": "VAMPİR'i yola çağırır", "unit": 1.0, "cost": 45, "from": 2, "likes": ["taban", "bileyci"], "hates": ["can"], "patron": "vampir"},
	"salon": {"name": "TOMBALA SALONU", "text": "TOMBALACI'yı yola çağırır", "unit": 1.0, "cost": 45, "from": 2, "likes": ["vitrin", "can"], "hates": ["kapici"], "patron": "tombala"},
	"kapici": {"name": "KAPICI DAİRESİ", "text": "HÜSNÜ'yü yola çağırır", "unit": 1.0, "cost": 40, "from": 1, "likes": ["nefes", "can"], "hates": ["salon"], "patron": "husnu"},
	"bileyci": {"name": "BİLEYCİ", "text": "ZİYA'yı yola çağırır", "unit": 1.0, "cost": 35, "from": 1, "likes": ["demirci", "kan"], "hates": ["ip"], "patron": "ziya"},
}
const SHOP_ORDER: Array[String] = ["firin", "demirci", "nefes", "ip", "taban", "vitrin", "can", "simya", "tek", "kombi", "trafo", "rogar", "parfum", "kan", "salon", "kapici", "bileyci"]
## Bir, iki ve üç katlı dükkânın gücü.
const SHOP_POWER: Array[float] = [0.0, 1.0, 2.2, 4.0]
const GRID := Vector2i(5, 3)
## Arsaların açılma sırası: ilk dördü baştan açıktır.
const LAND: Array[int] = [6, 7, 11, 12, 8, 13, 5, 10, 1, 2, 3, 0, 9, 14, 4]

## KAHRAMANLAR. can çarpandır, öbürleri eklenir. open: hangi şartla dolaptan çıkar (öncesinde izi yoktur).
const HEROES: Dictionary[String, Dictionary] = {
	"tek": {"name": "SAĞ TEK", "text": "Dengeli. Her şeyden biraz.", "yell": "BAĞIR", "yell_text": "İter, sersemletir", "el": "terlik", "tint": Color("f0a030")},
	"bot": {"name": "BOT KEMAL", "text": "Can +%40, zırh +2. Ağır yürür, bir organ yeri eksik.", "yell": "TEPİN", "yell_text": "Yeri çatlatır, sana kalkan olur", "el": "tava", "can": 1.4, "zirh": 2.0, "walk": 0.85, "body": -1, "tint": Color("8a6a4a"), "open": ["best", 1]},
	"topuklu": {"name": "TOPUKLU NERMİN", "text": "Şans +%18, şanslı vuruşu yakar. Canı az.", "yell": "ÇIĞLIK", "yell_text": "Üç saniye her vuruş şanslı", "el": "semsiye", "can": 0.75, "sans": 18.0, "tint": Color("e02a5a"), "open": ["wins", 1]},
	"terlik": {"name": "HAMAM TERLİĞİ", "text": "Bir organ yeri fazla, organlar +%30. Silahı yarım vurur.", "yell": "ŞAP!", "yell_text": "Bütün organların hemen çalışır", "el": "hortum", "can": 0.9, "organ": 30.0, "vurus": -50.0, "body": 1, "tint": Color("4ac0d8"), "open": ["fuse", 3]},
	"paten": {"name": "PATENCİ CEM", "text": "Hızlı yürür, her şeyi %15 hızlı yapar. Canı az.", "yell": "DRİFT", "yell_text": "İleri kayar, yoldakini ezer, dokunulmaz", "el": "priz", "can": 0.8, "hiz": 15.0, "walk": 1.35, "tint": Color("38c8b8"), "open": ["wins", 2]},
}
const HERO_ORDER: Array[String] = ["tek", "bot", "topuklu", "terlik", "paten"]

## Hangi organ ve silah hangi derdi bulaştırır: tabeladaki "SENDE VAR" buna bakar.
const CARRIES: Dictionary[String, Array] = {
	"goz": ["kor"], "mide": ["kor"], "ejder": ["kor"], "uydu": ["kor", "cereyan"], "anten": ["cereyan"], "priz": ["cereyan"],
	"burun": ["camur"], "hortum": ["camur"], "bataklik": ["camur", "koku"], "koltuk": ["koku"],
}

## YOKUŞ: her kazanış bir sonrakini açar, kurallar üst üste biner.
const CLIMBS: Array[Array] = [
	["DÜZ YOL", "Bildiğin yol."],
	["KALABALIK", "Sürünün canı artar."],
	["KALIN KABUK", "Boss kabuğu üç parça kalın."],
	["HUYSUZ YOL", "Her yolda bir huy fazla."],
	["AZMAN MEVSİMİ", "Bir azman fazla gelir."],
	["SERT TOKAT", "Düşman %25 sert vurur."],
	["KURU ÇEŞME", "Boss'tan sonra canın az dolar."],
	["SABIRSIZ", "Boss vuruşunu %20 çabuk hazırlar."],
	["SON YOKUŞ", "Boss ikinci hâlinden başlar."],
]


## Hediye yazısı, o kademenin sayısıyla.
static func gift_text(id: String, rank: int) -> String:
	var row := GIFTS[id]
	return (row.text as String).replace("{v}", plain(row.v[clampi(rank, 1, row.v.size()) - 1]))


static func plain(value: float) -> String:
	return str(snappedf(value, 0.1)).trim_suffix(".0")


static func most(id: String) -> int:
	return (GIFTS[id].v as Array).size()
