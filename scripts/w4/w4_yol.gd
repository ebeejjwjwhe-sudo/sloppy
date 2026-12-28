class_name W4Yol
extends RefCounted
## WORLD 4: YÜRÜ BAKALIM (UCUBE YOLU). Oyunun kuralı (çizimsiz). Döngü Walk Hero'nunkidir: kahraman kendi yürür, kendi dövüşür,
## seviye atlayınca üç karttan biri, düşen eşya rafa çıkar, yolda insanlar, yolun sonunda Boss, ölünce köy kalır.
## Bizimki: güçlenme UCUBELİKTİR. Her kart bedende bir ORGAN çıkarır; üçüncü seviyede huy değiştirir, iki olgun organ kaynaşır.
## Yoldaki olayların gizli seçenekleri organlarla açılır. Tek hamle BAĞIR'dır: Boss'un vuruşunu son anda ağzına tıkar.
## Derinlik w4_bilgi.gd'dedir: yolun huyları ve havası, hamilerin hediyeleri, komşuluklu mahalle, kahramanlar, yokuşlar.
## Tek başına hasar yetmesin diye: SİLAH, ORGAN ve DERT gücü ayrıdır; Boss KABUĞU düz vuruşla değil tepkime, iade ve zayıf dertle kırılır.

const ORGANS: Dictionary[String, Dictionary] = {
	"goz": {"name": "ÜÇÜNCÜ GÖZ", "text": "En uzaktakine lazer bakar, yakar.", "part": "ALIN", "every": 2.2, "tint": Color("ff7a4a")},
	"agiz": {"name": "KARIN AĞZI", "text": "Önündekini ısırır, sana can verir.", "part": "GÖBEK", "every": 1.7, "tint": Color("ff5a7a")},
	"kuyruk": {"name": "KUYRUK", "text": "İki yanını kırbaçlar, iter.", "part": "KUYRUK SOKUMU", "every": 1.9, "tint": Color("c88af0")},
	"kol": {"name": "FAZLA KOL", "text": "Silahınla bir vuruş da o vurur.", "part": "KABURGA", "every": 0.0, "tint": Color("ffc08a")},
	"kirpi": {"name": "KİRPİ SIRTI", "text": "Diken saçar. Vuran olursa daha çok saçar.", "part": "SIRT", "every": 2.8, "tint": Color("e8d08a")},
	"burun": {"name": "HORTUM BURUN", "text": "Hapşırır, önündeki herkesi çamurlar.", "part": "YÜZ", "every": 2.4, "tint": Color("b8845a")},
	"mide": {"name": "KAYNAR MİDE", "text": "Geğirir, yakındakiler tutuşur.", "part": "BOĞAZ", "every": 2.3, "tint": Color("ff9a3a")},
	"anten": {"name": "ANTEN", "text": "Cereyan düşmandan düşmana atlar.", "part": "TEPE", "every": 1.9, "tint": Color("ffe23a")},
	"koltuk": {"name": "İKİNCİ KOLTUK ALTI", "text": "Yanına gelen kokudan erir.", "part": "KOLTUK", "every": 0.9, "tint": Color("9ad83a")},
	"yumurta": {"name": "YUMURTA KESESİ", "text": "Yavru çıkar, koşup patlar.", "part": "BEL", "every": 3.6, "tint": Color("f4f0c8")},
	"kulak": {"name": "KANAT KULAK", "text": "Hızlı vurursun. Çırpınca rüzgâr iter.", "part": "KULAK", "every": 4.0, "tint": Color("ffb0c0")},
	"kafa": {"name": "İKİNCİ KAFA", "text": "Arada bir organı iki kez çalıştırır.", "part": "OMUZ", "every": 0.0, "tint": Color("8ac8ff")},
	"deri": {"name": "KALIN DERİ", "text": "En çok can +16, zırh +1.", "part": "DERİ", "every": 0.0, "tint": Color("a8b8c8")},
	"dil": {"name": "UZUN DİL", "text": "En arkadakini kapar, dibine çeker.", "part": "AĞIZ", "every": 2.6, "tint": Color("ff6a9a")},
	"dis": {"name": "FAZLA DİŞ", "text": "Şanslı vuruş ihtimali +%10.", "part": "ÇENE", "every": 0.0, "tint": Color("fff8e0")},
	"kalp": {"name": "DIŞ KALP", "text": "Can kendi kendine dolar.", "part": "GÖĞÜS", "every": 1.0, "tint": Color("ff4a5a")},
}
const ORDER: Array[String] = ["goz", "agiz", "kuyruk", "kol", "kirpi", "burun", "mide", "anten", "koltuk", "yumurta", "kulak", "kafa", "deri", "dil", "dis", "kalp"]
## Üçüncü seviyede organın huyu değişir.
const EVOLVED: Dictionary[String, Dictionary] = {
	"goz": {"name": "GÖZ SALKIMI", "text": "Üç göz üç ayrı yere bakar."},
	"agiz": {"name": "OBUR GÖBEK", "text": "Yarı canlıyı bütün yutar, kemiğini tükürür."},
	"kuyruk": {"name": "AKREP KUYRUĞU", "text": "Her kırbaç üç kat KOKU batırır."},
	"kol": {"name": "KOL ORMANI", "text": "Üç kol birden vurur."},
	"kirpi": {"name": "KAKTÜS SIRT", "text": "Dikenler delip geçer, iki kat çok."},
	"burun": {"name": "AĞIR NEZLE", "text": "Hapşırığın ardından göl kalır."},
	"mide": {"name": "YANARDAĞ", "text": "Üç ateş topu püskürtür."},
	"anten": {"name": "BAZ İSTASYONU", "text": "Cereyan iki yana birden yayılır."},
	"koltuk": {"name": "BİYOLOJİK SİLAH", "text": "Koku iki kat geniş, koklayan zayıf vurur."},
	"yumurta": {"name": "KULUÇKA", "text": "Yavrular ikişer çıkar, tabanlık huyu taşır."},
	"kulak": {"name": "FİL KULAĞI", "text": "Çırpınca herkes havalanıp düşer."},
	"kafa": {"name": "KAVGACI KAFA", "text": "Her iki organdan biri iki kez çalışır."},
	"deri": {"name": "KABUK", "text": "Altı saniyede bir darbeyi yutar."},
	"dil": {"name": "BUKALEMUN", "text": "Üç kişiyi birden çeker, sersemletir."},
	"dis": {"name": "TESTERE ÇENE", "text": "Şanslı vuruş üç kat olur."},
	"kalp": {"name": "YEDEK KALP", "text": "Bir kez ölünce yarı canla kalkarsın."},
}
## İki olgun organ kaynaşır, bedende bir yer boşalır.
const FUSED: Dictionary[String, Dictionary] = {
	"uydu": {"name": "UYDU GÖZ", "text": "Gökten kalabalığa ışın indirir.", "from": ["goz", "anten"], "part": "YÖRÜNGE", "every": 1.25, "tint": Color("ffb03a")},
	"ejder": {"name": "EJDER KARNI", "text": "Herkesi içine çeker, ateşle geri kusar.", "from": ["agiz", "mide"], "part": "GÖBEK", "every": 2.6, "tint": Color("ff5a2a")},
	"topuz": {"name": "TOPUZ KUYRUK", "text": "Dikenli gülle döner, iki yanı ezer.", "from": ["kuyruk", "kirpi"], "part": "KUYRUK SOKUMU", "every": 1.6, "tint": Color("d89aff")},
	"bataklik": {"name": "YÜRÜYEN BATAKLIK", "text": "Bastığın yer kokan göl olur.", "from": ["burun", "koltuk"], "part": "HER YER", "every": 1.5, "tint": Color("8aa83a")},
	"kres": {"name": "KREŞ", "text": "İki kafalı yavrular üçer çıkar.", "from": ["yumurta", "kafa"], "part": "BEL", "every": 2.9, "tint": Color("ffe8a0")},
	"pervane": {"name": "ET HELİKOPTER", "text": "Kollar döner, silahın herkese değer.", "from": ["kol", "kulak"], "part": "KABURGA", "every": 1.7, "tint": Color("ffb890")},
}
const FUSE_ORDER: Array[String] = ["uydu", "ejder", "topuz", "bataklik", "kres", "pervane"]
const SOLES: Dictionary[String, Dictionary] = {
	"kor": {"name": "KOR", "text": "Vurduğunu yakar.", "tint": Color("ff6b2c")},
	"camur": {"name": "ÇAMUR", "text": "Vurduğunu yavaşlatır.", "tint": Color("b07a4a")},
	"cereyan": {"name": "CEREYAN", "text": "Üç vuruşta bir çarpar.", "tint": Color("ffe23a")},
	"koku": {"name": "KOKU", "text": "Birikir, ölünce yanına bulaşır.", "tint": Color("9ad83a")},
}
const SOLE_ORDER: Array[String] = ["kor", "camur", "cereyan", "koku"]
## İki ayrı dert aynı düşmanda buluşunca. Anahtar SOLE_ORDER sırasıyladır.
const REACTIONS: Dictionary[String, Dictionary] = {
	"kor+camur": {"name": "TUĞLA", "text": "Pişer, donar. Sonraki vuruş iki kat."},
	"kor+cereyan": {"name": "SİGORTA", "text": "Atar, yanındakileri de götürür."},
	"kor+koku": {"name": "GAZ", "text": "Koku birikmişse büyük patlar."},
	"camur+cereyan": {"name": "ÇARPILMA", "text": "Çamurlu herkes aynı anda çarpılır."},
	"camur+koku": {"name": "BATAKLIK", "text": "Altında kokan bir göl açılır."},
	"cereyan+koku": {"name": "FENALIK", "text": "Fenalaşır, geri kaçar, yolundakine çarpar."},
}
const SLOTS: Array[String] = ["el", "kafa", "sirt", "ayak", "cep"]
const SLOT_NAME: Dictionary[String, String] = {"el": "EL", "kafa": "KAFA", "sirt": "SIRT", "ayak": "AYAK", "cep": "CEP"}
## Silahın vuruş biçimi (mode) ve olgunlaşınca (+3) kazandığı huy. Öbür eşyanın ana gücü "stat"tır; UCUBE olanı "spell" huyunu da taşır.
const ITEMS: Dictionary[String, Dictionary] = {
	"terlik": {"slot": "el", "name": "ANNE TERLİĞİ", "text": "Uçar, döner, iki kez vurur.", "dmg": 1.15, "every": 1.0, "evo": "GÜDÜMLÜ TERLİK", "evo_text": "Üç terlik birden uçar."},
	"tava": {"slot": "el", "name": "TAVA", "text": "Önündekileri ezer, sersemletir.", "dmg": 1.9, "every": 1.45, "evo": "ÇİFT KATLI TAVA", "evo_text": "Yer dalga dalga sarsılır."},
	"hortum": {"slot": "el", "name": "ÇAMUR HORTUMU", "text": "Durmadan fışkırtır, çamurlar.", "dmg": 0.55, "every": 0.42, "evo": "İTFAİYECİ", "evo_text": "İki yana birden fışkırır."},
	"semsiye": {"slot": "el", "name": "ŞEMSİYE", "text": "Sıradaki herkesi şişler.", "dmg": 1.35, "every": 1.1, "evo": "TERS DÖNMÜŞ ŞEMSİYE", "evo_text": "Şişlediğini geri iter, bir darbe tutar."},
	"pompa": {"slot": "el", "name": "LAVABO POMPASI", "text": "Uzaktakini çeker, dibinde patlatır.", "dmg": 1.7, "every": 1.3, "evo": "VANTUZ KRALI", "evo_text": "Üç kişiyi birden çeker."},
	"priz": {"slot": "el", "name": "KAÇAK PRİZ", "text": "Üç kişiyi birden çarpar.", "dmg": 0.95, "every": 1.05, "evo": "TRAFO", "evo_text": "Altı kişiye atlar."},
	"tencere": {"slot": "kafa", "name": "TENCERE", "stat": "zirh", "spell": ["ÇINLAR", "Darbe yiyince çınlar, çevreni sersemletir."]},
	"huni": {"slot": "kafa", "name": "HUNİ", "stat": "sans", "spell": ["MEGAFON", "BAĞIR iki kat uzağa gider, çabuk dolar."]},
	"peruk": {"slot": "kafa", "name": "CANLI PERUK", "stat": "organ", "spell": ["BİT YUVASI", "Üç saniyede bir bit çıkar, koşup patlar."]},
	"battaniye": {"slot": "sirt", "name": "BATTANİYE", "stat": "can", "spell": ["YORGAN DÖŞEK", "Canın azken darbeler yarım işler."]},
	"vantilator": {"slot": "sirt", "name": "VANTİLATÖR", "stat": "hiz", "spell": ["SOĞUK HAVA", "Dibine gelen yavaşlar."]},
	"kapak": {"slot": "sirt", "name": "RÖGAR KAPAĞI", "stat": "zirh", "spell": ["DÖNER KAPAK", "İki saniyede bir çevreni biçer."]},
	"bot": {"slot": "ayak", "name": "SAHİPSİZ BOT", "stat": "vurus", "spell": ["TEKME", "Her dördüncü vuruşta öndekini uçurur."]},
	"paten": {"slot": "ayak", "name": "PATEN", "stat": "hiz", "spell": ["KAYAR", "Yürüdükçe seviye dolar."]},
	"takunya": {"slot": "ayak", "name": "TAKUNYA", "stat": "dert", "spell": ["TAK TAK", "Her adımı yeri sarsar."]},
	"misket": {"slot": "cep", "name": "BAKAN MİSKET", "stat": "sans", "spell": ["KEM GÖZ", "Şanslı vuruş rastgele dert bulaştırır."]},
	"sarimsak": {"slot": "cep", "name": "SARIMSAK", "stat": "emme", "spell": ["NEFES", "Dibine gelen saniyede iki kat kokar."]},
	"pil": {"slot": "cep", "name": "ŞİŞMİŞ PİL", "stat": "dert", "spell": ["KAÇAK", "Dört saniyede bir üç kişiyi çarpar."]},
}
const ITEM_ORDER: Array[String] = ["terlik", "tava", "hortum", "semsiye", "pompa", "priz", "tencere", "huni", "peruk", "battaniye", "vantilator", "kapak", "misket", "sarimsak", "pil", "bot", "paten", "takunya"]
const WEAPONS: Array[String] = ["terlik", "tava", "hortum", "semsiye", "pompa", "priz"]
const RARITY: Array[Dictionary] = [
	{"name": "ÇÖP", "tint": Color("b8b4c8")}, {"name": "İDARE EDER", "tint": Color("6ac86a")}, {"name": "HAVALI", "tint": Color("5aa8ff")}, {"name": "UCUBE", "tint": Color("ff6ad8")},
]
## Güçlerin adı, birimi, bir eşyadaki tabanı ve puan ağırlığı. SİLAH, ORGAN ve DERT ayrı güçlerdir: neyle vuruyorsan o büyür.
const STATS: Dictionary[String, Dictionary] = {
	"vurus": {"name": "SİLAH", "unit": "%", "base": 10.0, "worth": 0.95},
	"organ": {"name": "ORGAN", "unit": "%", "base": 11.0, "worth": 0.95},
	"dert": {"name": "DERT", "unit": "%", "base": 16.0, "worth": 0.65},
	"hiz": {"name": "HIZ", "unit": "%", "base": 7.0, "worth": 1.2},
	"can": {"name": "CAN", "unit": "", "base": 11.0, "worth": 0.8},
	"zirh": {"name": "ZIRH", "unit": "", "base": 0.8, "worth": 11.0},
	"sans": {"name": "ŞANS", "unit": "%", "base": 5.0, "worth": 1.6},
	"emme": {"name": "EMME", "unit": "", "base": 2.0, "worth": 4.0},
}
## Boss devrilince üçünden biri yenir, koşu boyunca bir kuralı bozar.
const RELICS: Dictionary[String, Dictionary] = {
	"yayli": {"name": "YAYLI TABAN", "text": "BAĞIR iki kat çabuk hazır olur."},
	"iz": {"name": "ÇİFT İZ", "text": "Her beş organ vuruşundan biri iki kez olur."},
	"volan": {"name": "VOLAN", "text": "UCUBE ANI dört saniye uzun sürer."},
	"ayna": {"name": "AYNA TABAN", "text": "Sana vuran kendi canından olur."},
	"dikis": {"name": "ÇİFT DİKİŞ", "text": "Bedende yedinci organ yeri açılır."},
	"sicak": {"name": "SICAK ÇORAP", "text": "Her on ezikte 1 can."},
}
const RELIC_ORDER: Array[String] = ["yayli", "iz", "volan", "ayna", "dikis", "sicak"]
## Beden dolunca ve organlar olgunlaşınca çıkan sıradan kartlar.
const TALENTS: Dictionary[String, Dictionary] = {
	"et": {"name": "ETLENDİM", "text": "En çok can +18, can da dolar."},
	"kas": {"name": "KASLANDIM", "text": "Yalnız silahın +%13."},
	"bez": {"name": "BEZLENDİM", "text": "Organların +%16."},
	"mikrop": {"name": "MİKROPLANDIM", "text": "Dertler ve tepkimeler +%22."},
	"sinir": {"name": "SİNİRLENDİM", "text": "Her şey %8 hızlı vurur."},
}
const TALENT_GIVES: Dictionary[String, Array] = {"et": ["can", 18.0], "kas": ["vurus", 13.0], "bez": ["organ", 16.0], "mikrop": ["dert", 22.0], "sinir": ["hiz", 8.0]}
## Silahı sallayanlar: "yalnız silah" diyen her şey bunlara bakar.
const HANDS: Array[String] = ["el", "kol", "tek"]
## Deftere ilk kez yazılan şeyin bağcık ödülü.
const FOUND_PAY: Dictionary[String, int] = {"org": 2, "evo": 4, "fuse": 10, "wpn": 2, "wevo": 6, "react": 4, "relic": 3, "olay": 2, "hed": 2, "duo": 8, "huy": 1, "spell": 3, "boss": 5}
const FOES: Dictionary[String, Dictionary] = {
	"corap": {"hp": 7.0, "hit": 2.0, "every": 1.3, "speed": 40.0, "xp": 1, "row": 0},
	"guvercin": {"hp": 5.0, "hit": 1.5, "every": 1.0, "speed": 74.0, "xp": 1, "row": 1, "fly": true},
	"duba": {"hp": 30.0, "hit": 5.0, "every": 2.2, "speed": 25.0, "xp": 4, "row": 2},
	"solucan": {"hp": 8.0, "hit": 2.0, "every": 1.2, "speed": 38.0, "xp": 1, "row": 3},
	"kurbaga": {"hp": 7.0, "hit": 3.0, "every": 1.5, "speed": 62.0, "xp": 1, "row": 4},
	"camur": {"hp": 38.0, "hit": 6.0, "every": 2.3, "speed": 22.0, "xp": 5, "row": 5},
	"toz": {"hp": 8.0, "hit": 2.0, "every": 1.0, "speed": 46.0, "xp": 1, "row": 6},
	"fare": {"hp": 7.0, "hit": 3.0, "every": 1.1, "speed": 82.0, "xp": 1, "row": 7},
	"dolap": {"hp": 46.0, "hit": 7.0, "every": 2.4, "speed": 23.0, "xp": 6, "row": 8},
	"kutu": {"hp": 20.0, "hit": 0.0, "every": 9.0, "speed": 46.0, "xp": 3, "row": 9},
	"hirsiz": {"hp": 16.0, "hit": 0.0, "every": 9.0, "speed": 96.0, "xp": 3, "row": 10},
	"bomba": {"hp": 14.0, "hit": 5.0, "every": 0.9, "speed": 34.0, "xp": 2, "row": 11},
	"kapak": {"hp": 26.0, "hit": 5.0, "every": 2.0, "speed": 28.0, "xp": 5, "row": 12, "lid": 9},
	"dugum": {"hp": 14000.0, "hit": 4.0, "every": 2.2, "speed": 26.0, "xp": 0, "row": 0, "boss": "DÜĞÜM", "weak": "kor", "hard": "cereyan", "tricks": [["kirbac", "bagla"], ["ucleme", "bagla", "cek"], ["ucleme", "cek", "ucleme", "bagla"]]},
	"sakiz": {"hp": 95000.0, "hit": 5.0, "every": 2.2, "speed": 24.0, "xp": 0, "row": 1, "boss": "SAKIZ", "weak": "camur", "hard": "kor", "tricks": [["balon", "yapis"], ["cal", "balon", "yapis"], ["yut", "balon", "cal"]]},
	"soltek": {"hp": 305000.0, "hit": 5.0, "every": 2.0, "speed": 30.0, "xp": 0, "row": 2, "boss": "SOL TEK", "weak": "koku", "hard": "camur", "tricks": [["taklit", "dus"], ["taklit", "suru", "dus"], ["delir", "dus", "taklit", "suru"]]},
	"cekecek": {"hp": 14000.0, "hit": 4.0, "every": 2.2, "speed": 28.0, "xp": 0, "row": 3, "boss": "ÇEKECEK", "weak": "koku", "hard": "camur", "tricks": [["uzat", "siyir"], ["uzat", "kasik", "siyir"], ["cifte", "kasik", "uzat", "siyir"]]},
	"makine": {"hp": 90000.0, "hit": 5.0, "every": 2.2, "speed": 20.0, "xp": 0, "row": 4, "boss": "ÇAMAŞIR ANA", "weak": "cereyan", "hard": "kor", "tricks": [["sikma", "kopuk"], ["coraplar", "sikma", "kopuk"], ["zipla", "coraplar", "sikma", "kopuk"]]},
	"supurge": {"hp": 275000.0, "hit": 5.0, "every": 2.0, "speed": 26.0, "xp": 0, "row": 5, "boss": "SÜPÜRGE", "weak": "kor", "hard": "koku", "tricks": [["hortum", "vakum"], ["torba", "hortum", "vakum"], ["turbo", "torba", "vakum", "hortum"]]},
}
## Her yerin iki Boss'u var; yol ayrımında hangisine gidileceği seçilir. İlk yürüyüşte baştaki gelir.
const BOSSES: Array[Array] = [["dugum", "cekecek"], ["sakiz", "makine"], ["soltek", "supurge"]]
const BOSS_ORDER: Array[String] = ["dugum", "cekecek", "sakiz", "makine", "soltek", "supurge"]
const PLACES: Array[String] = ["KALDIRIM", "ÇAMUR", "MERDİVEN ALTI"]
const CROWD: Array[Array] = [["corap", "corap", "corap", "guvercin", "guvercin", "duba"], ["solucan", "solucan", "solucan", "kurbaga", "kurbaga", "camur"], ["toz", "toz", "toz", "fare", "fare", "dolap"]]
## Huylu düşmanlar, geldikleri yere göre.
const ODD: Array[String] = ["hirsiz", "bomba", "kapak"]
## AZMAN: yolun ara patronu. Üç huydan biri vardır.
const ELITES: Dictionary[String, String] = {"bagirgan": "BAĞIRGAN", "dogurgan": "DOĞURGAN", "dikenli": "DİKENLİ"}
## Boss'un hazırladığı vuruşlar: süre ve temel hasar. Bitmesine PERFECT kala BAĞIR gelirse iade edilir.
const CASTS: Dictionary[String, Dictionary] = {
	"kirbac": {"name": "KIRBAÇ", "time": 1.7, "hit": 9.0},
	"bagla": {"name": "ORGANINI BAĞLIYOR", "time": 1.9, "hit": 2.0},
	"ucleme": {"name": "ÜÇ KIRBAÇ", "time": 1.05, "hit": 7.0, "times": 3},
	"cek": {"name": "ÇEKİP SIKIYOR", "time": 2.1, "hit": 14.0},
	"balon": {"name": "BALON ŞİŞİRİYOR", "time": 3.4, "hit": 17.0},
	"yapis": {"name": "YAPIŞIYOR", "time": 1.8, "hit": 5.0},
	"cal": {"name": "SİLAHINI EMİYOR", "time": 2.0, "hit": 3.0},
	"yut": {"name": "YUTUYOR", "time": 1.9, "hit": 3.0},
	"taklit": {"name": "ORGANINI TAKLİT EDİYOR", "time": 1.7, "hit": 9.0},
	"dus": {"name": "GÖKTEN TEK YAĞIYOR", "time": 1.0, "hit": 8.0, "times": 3},
	"suru": {"name": "SÜRÜ ÇAĞIRIYOR", "time": 1.6, "hit": 0.0},
	"delir": {"name": "O DA UCUBE OLUYOR", "time": 2.4, "hit": 7.0},
	"uzat": {"name": "UZANIYOR", "time": 1.5, "hit": 11.0},
	"siyir": {"name": "EŞYANI SIYIRIYOR", "time": 1.9, "hit": 3.0},
	"kasik": {"name": "SÜRÜYÜ KAŞIKLIYOR", "time": 1.7, "hit": 4.0},
	"cifte": {"name": "ÇİFTE KAŞIK", "time": 1.0, "hit": 8.0, "times": 2},
	"sikma": {"name": "SIKMAYA GEÇTİ", "time": 1.0, "hit": 6.0, "times": 3},
	"kopuk": {"name": "KÖPÜRTÜYOR", "time": 1.8, "hit": 3.0},
	"coraplar": {"name": "SÜRÜYÜ YUTUYOR", "time": 2.3, "hit": 4.0},
	"zipla": {"name": "TEPENE ATLIYOR", "time": 1.7, "hit": 15.0},
	"hortum": {"name": "HORTUMLA DÖVÜYOR", "time": 1.1, "hit": 8.0, "times": 2},
	"vakum": {"name": "HEDİYELERİNİ ÇEKİYOR", "time": 1.9, "hit": 3.0},
	"torba": {"name": "TORBASI PATLIYOR", "time": 2.0, "hit": 5.0},
	"turbo": {"name": "TURBOYA TAKIYOR", "time": 2.4, "hit": 7.0},
}
const PERFECT := 0.6
## Yerde bir kez olan büyük karışıklıklar.
const CHAOS: Dictionary[String, Dictionary] = {
	"dugun": {"name": "DÜĞÜN KONVOYU", "text": "Halay üstümüze geliyor. Ezilen takı düşürür!", "time": 12.0},
	"karanlik": {"name": "ELEKTRİK KESİK", "text": "Görünen tek şey gözler.", "time": 11.0},
	"izin": {"name": "YERÇEKİMİ İZİNDE", "text": "Herkes havada, kimse sana uzanamaz. Dönünce düşecekler!", "time": 9.0},
	"kargo": {"name": "KARGO YAĞMURU", "text": "Gökten koli iniyor. Kimin siparişi bu?", "time": 11.0},
	"grev": {"name": "ORGANLAR GREVDE", "text": "Organlar pankart açtı. Kollar çift mesaide!", "time": 10.0},
}
## Yol olayları. Seçenek: [yazı, ne olur, şart]. Şart bir organ adı ya da "u2" gibi ucubelik basamağıdır; tutmuyorsa hiç görünmez.
const EVENTS: Dictionary[String, Dictionary] = {
	"kamyon": {"name": "SLOP KAMYONU", "say": "Seni bir yerden çıkaracağım. Dur... SANA BİR KERE ÇARPMIŞTIM!", "pick": [["BİR DAHA ÇARP", "Bir organ büyür, canın yarısı gider"], ["BENİ DE BIRAK", "Yolun bir parçasını kamyonla geç"], ["ASIL BEN ÇARPARIM", "Kamyondan geriye eşya kalır", "deri"]]},
	"berber": {"name": "BİTTEKİN", "say": "Kırk yıldır uyuyordum. Saç mı, sakal mı, organ mı?", "pick": [["ORGAN ALDIR", "En küçük organ gider, en büyük iki seviye alır"], ["ENSE TIRAŞI", "Canın yarısı dolar"], ["DİKENLERİMİ TARA", "Her şey %15 hızlı vurur", "kirpi"]]},
	"halis": {"name": "HALİS NASYON", "say": "%100 eminim: hazine SOLDAKİ kutuda. Kaynağım kendim.", "pick": [["SOLDAKİNİ AÇ", "Halis öyle diyor"], ["SAĞDAKİNİ AÇ", "Halis sakın dedi"], ["GÖZÜMLE BAKARIM", "Kutunun içini görürsün", "goz"]]},
	"buldok": {"name": "BULDOK", "say": "Kokunu aldım. Aradığın şeyi getirdim. Aradığın şey bu değilse de bu.", "pick": [["GETİRDİĞİNİ VER", "Rastgele bir eşya, umarım"], ["BENİMLE YÜRÜ", "Bu yerin sonuna kadar yanında ısırır"], ["KOKLA BENİ", "Bayılır, üç eşya düşürür", "koltuk"]]},
	"baki": {"name": "BAKİ.BAK", "say": "Seni yedekleyeyim mi? Üç tane sen gömdüm, hepsi iyi çocuktu.", "pick": [["YEDEKLE", "Ölürsen bir kez geri gelirsin, bir organ eksik"], ["ESKİ HALİMİ YÜKLE", "Bütün organlar değişir, hepsi bir seviye büyür"], ["İKİ KAFAMI DA YEDEKLE", "Geri gelirsin, organ da eksilmez", "kafa"]]},
	"besik": {"name": "YOLDA BİR BEŞİK", "say": "Agu. (Sesi kalın.)", "pick": [["KUCAKLA", "Ağır, yavaş yürürsün. Annesi vardır herhalde"], ["GÖRMEDİM SAY", "Arkandan bakıyor"], ["BENİMKİLERE KAT", "Yumurta kesesi büyür", "yumurta"]]},
	"tefeci": {"name": "TEFECİ SALYANGOZ", "say": "Para mı lazım? Acele etme. Ben hiç etmem.", "pick": [["45 BAĞCIK AL", "Sonra gelir, 80 ister"], ["ORGAN REHİN VER", "Bir organ küçülür, 60 bağcık alırsın"], ["SENİ YERİM", "Can tamam dolar. Arkadaşı çok, sürü gelir", "agiz"]]},
	"ayna": {"name": "BOY AYNASI", "say": "Ayna senden önce bakışını kaçırdı.", "pick": [["UZUN UZUN BAK", "Ucubeysen ayna dayanamaz"], ["KIR GİTSİN", "Lanetli ama UCUBE bir eşya"], ["AYNAYI YALA", "Canın dolar, ayna utanır", "dil"]]},
	"lokanta": {"name": "ESNAF LOKANTASI", "say": "Günün çorbası var. Hangi günün, sorma.", "pick": [["ÇORBA İÇ", "Canın hepsi dolar"], ["NE ÇIKARSA YERİM", "Tanımadığın bir organ çıkar"], ["TENCEREYE GEĞİR", "Mutfak patlar, eşya saçılır", "mide"]]},
	"falci": {"name": "TABAN FALCISI", "say": "Tabanında uzun bir yol görüyorum. Bir de çok kızgın biri.", "pick": [["FALIMA BAK", "Sıradaki Boss %20 eksik canla gelir"], ["KADERİMİ DEĞİŞTİR", "İki seviye atlarsın, canın yarısı gider"], ["YAYININI ÇEK", "Anten geleceği yakalar: Boss %35 eksik gelir", "anten"]]},
	"eskici": {"name": "ESKİCİ", "say": "Eskiyi alırım, yeniyi satarım. Hangisi hangisi, sorma.", "pick": [["HEPSİNİ DEĞİŞ", "Giydiğin her şey başka bir şey olur, bir gömlek üstü"], ["BİR ŞEY VER GEÇ", "Havalı bir eşya"], ["ÜÇ ELLE PAZARLIK", "İki havalı eşya", "kol"]]},
	"kunduraci": {"name": "KUNDURACI", "say": "Bırak şu silahı, çivisi gevşemiş.", "pick": [["SAĞLAMLAŞTIR", "Silahın +1"], ["ÇİVİYİ BANA ÇAK", "Silahın +2, canın üçte biri gider"], ["DİŞİMLE SÖKERİM", "Silahın +2, bedava", "dis"]]},
	"kokucu": {"name": "KOKUCU", "say": "Bu koku ayaktan gelmiyor canım, ruhtan.", "pick": [["BİR FIS SIK", "Silahına rastgele bir dert bulaşır"], ["ŞİŞEYİ DEVİR", "Dert iki kat bulaşır, sürü de duyar"], ["BURNUMLA SEÇERİM", "Sıradaki Boss'un korktuğu dert", "burun"]]},
	"turist": {"name": "TURİST KAFİLESİ", "say": "Hello! Very ucube! Photo? PHOTO!", "need": "u2", "pick": [["POZ VER", "Organ başına 8 bağcık"], ["KORKUT", "Kaçarken eşya düşürürler"], ["KALBİNİ GÖSTER", "Ağlarlar, iki katını verirler", "kalp"]]},
	"mezar": {"name": "GEÇEN SEFERKİ SEN", "say": "Burada düşmüştün. Hâlâ yürüyor gibi yatıyor.", "need": "-", "pick": [["CEBİNİ KARIŞTIR", "Geçen seferki silahını alırsın"], ["GÖM", "En çok can +20. Teşekkür eder gibi oldu"], ["KULAĞINA FISILDA", "Kalkar, SOL TEK gibi bu yerin sonuna kadar yürür", "kulak"]]},
	"anne": {"name": "BEŞİĞİN ANNESİ", "say": "ÇOCUĞUM NEREDE?", "need": "-", "pick": [["AL ABLA", "Beşiği verirsin"]]},
	"tahsilat": {"name": "TAHSİLAT GÜNÜ", "say": "Üç gündür arkandayım. İki metre kaldı.", "need": "-", "pick": [["80 BAĞCIK ÖDE", "Borç kapanır"], ["VERMİYORUM", "En iyi eşyanı alır"], ["KUYRUĞUMLA KONUŞ", "Borç da salyangoz da uçar", "kuyruk"]]},
}
const EVENT_ORDER: Array[String] = ["kunduraci", "eskici", "kokucu", "falci", "kamyon", "berber", "halis", "buldok", "baki", "besik", "anne", "tefeci", "tahsilat", "ayna", "lokanta", "turist", "mezar"]
const FREAK: Array[String] = ["SAĞLAM AYAKKABI", "TUHAF", "UCUBE", "ANILMAZ ŞEY"]
const FREAK_AT: Array[int] = [0, 4, 9, 15]
const GOAL := 3300.0
const WALK := 24.0
const CAP := 58
const HP := 62.0
const BODY := 6
const SHELF := 4
const PLUS := 3
const YELL := 7.0
const MAD := 6.0
## Sürünün canı: yerin başındaki kat ve sonuna kadar kaça katlandığı. Vuruşu da yere göre sertleşir. Boss canı ayrıdır.
const FORCE: Array[Vector2] = [Vector2(1.6, 6.8), Vector2(14.0, 4.0), Vector2(68.0, 3.0)]
const SHARP: Array[float] = [1.5, 2.9, 4.6]
## Boss KABUĞU: kaç parça, kapalıyken vuruşun ne kadarı işler, açık kalınca kaç saniye ve kaç kat işler.
const SHELL: Array[int] = [5, 6, 8]
const SHUT := 0.12
const OPEN := 8.0
const BARE := 1.3
## Yolda bir düşmanın huylu olma ihtimali.
const HUY_RATE := 0.34
const SAVE := "user://sloppy_world4.json"

signal happened(event: StringName, detail: Dictionary)

var on_disk := true
## koy, catal, yol, sec, olay, son
var state := "koy"
var laces := 0
## MAHALLE: her arsa boş {} ya da {id, lv}. land: kaç arsa açık.
var lots: Array[Dictionary] = []
var land := 4
var hero := "tek"
## Seçili yokuş, açılmış en yüksek yokuş, her kahramanın bitirdiği en dik yol (+1).
var climb := 0
var climb_best := 0
var crowns := {}
## F2: kayda dokunmadan bütün kahramanlar ve yokuşlar açık.
var all_open := false
var best := 0
var wins := 0
var seen: Array[String] = []
var speed := 1
## Son düşülen yer: {place, item}. Sonraki koşuda orada kendini bulursun.
var grave := {}

var place := 0
var x := 0.0
var clock := 0.0
var hp := HP
var most_hp := HP
var level := 0
var xp := 0.0
var kills := 0
## Bedendeki organlar: {id, lv, wait, tied, pulse}
var organs: Array[Dictionary] = []
var worn := {}
var shelf: Array[Dictionary] = []
var stat := {}
var bonus := {}
var relics: Array[String] = []
var offer: Array[Dictionary] = []
var rerolls := 0
var foes: Array[Dictionary] = []
var shots: Array[Dictionary] = []
var pools: Array[Dictionary] = []
var babies: Array[Dictionary] = []
var rush := 0.0
var chaos := ""
var chaos_left := 0.0
var rage := 0.0
## UCUBE ANI'nın kalan süresi ve BAĞIR'ın bekleyişi.
var mad := 0.0
var yell := 0.0
var event := ""
var picks: Array[Array] = []
## Silaha bulaşan dert ve kaç kat bulaştığı.
var scent := ""
var scent_force := 1
var pet := false
var ghost := false
var baby := false
var debt := false
var backup := 0
var spare := false
## Boss yuttuysa kalan süre; yapıştıysa yavaşlık.
var gulp := 0.0
var glue := 0.0
## SÜPÜRGE'nin çektiği haminin hediyeleri bir süre çalışmaz; torbanın tozunda silah yarım vurur.
var sucked := ""
var sucked_in := 0.0
var dust := 0.0
var tally := {}
var pain: Array[float] = [0.0, 0.0, 0.0]
var _weapon := 0.0
var _echo: Array[Dictionary] = []
var _side := 0.0
var _pet := 0.0
var _shell := 0.0
var _guard := 0.0
var _count := 0
var _leech := 0.0
var _spawn_in := 0.0
var _loot_in := 6
var _pending := 0
var _marks: Array[String] = []
var _met: Array[String] = []
var _parties: Array[String] = []
var _omen := 1.0
var _freak_was := 0
## Yürünen yol: {huys, hava, prize, weak, hard}. Yol ayrımında seçenekler roads'tadır.
var road := {}
var roads: Array[Dictionary] = []
## Yoldaki duraklar: [ad, yolun neresi]. Sırası her koşuda değişir.
var stops: Array[Array] = []
## Hediyeler (ad: kademe), ortak işler ve karşındaki hami.
var gifts := {}
var duos: Array[String] = []
var guest := ""
var _last_guest := ""
var tour: Array[String] = []
## Dolaptan yeni çıkan kahramanlar; köyde gösterilince silinir.
var news: Array[String] = []
## FAZLA KAN'ın kalkanı, DEMİR KAPI'nın hazır oluşu; ÇIĞLIK, DRİFT ve TEPİN'in kalan süresi.
var shield := 0.0
var gate := false
var scream := 0.0
var drift := 0.0
var stomp := 0.0
var _town := {}
var _due_in := {}
var _since := 0
var _lit := 0
var _seri := 0.0
var _swings := 0
var _reacts := 0
var _coffin := false
var _twice := false


func _init() -> void:
	for i in W4Bilgi.GRID.x * W4Bilgi.GRID.y:
		lots.append({})
	road = _plain_road()


# ---------------------------------------------------------------- mahalle

## Dükkânların toplam gücü: kat ve komşu keyfi içindedir.
func house(id: String) -> float:
	return _town.get(id, 0.0)


func count_town() -> void:
	_town = {}
	for i in lots.size():
		if not lots[i].is_empty():
			_town[lots[i].id] = house(lots[i].id) + W4Bilgi.SHOP_POWER[lots[i].lv] * mood(i, lots[i].id, -1, lots[i].lv)


static func beside(at: int) -> Array[int]:
	var list: Array[int] = []
	var spot := Vector2i(at % W4Bilgi.GRID.x, at / W4Bilgi.GRID.x)
	for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var next := spot + step
		if next.x >= 0 and next.y >= 0 and next.x < W4Bilgi.GRID.x and next.y < W4Bilgi.GRID.y:
			list.append(next.y * W4Bilgi.GRID.x + next.x)
	return list


## Dükkânın verimi. Komşu keyfi: seven komşu +%50, sevmeyen −%50. Aynı işin ikinci dükkânı yarım, üçüncüsü çeyrek çalışır: mahalle tek iş yığmasın.
## skip: taşınırken yerinden kalkan arsa.
func mood(at: int, id: String, skip := -1, floors := 1) -> float:
	var sum := 1.0
	for near in beside(at):
		var other: String = lots[near].get("id", "") if near != skip else ""
		if other in W4Bilgi.SHOPS[id].likes:
			sum += 0.5
		elif other in W4Bilgi.SHOPS[id].hates:
			sum -= 0.5
	return clampf(sum, 0.25, 2.0) * pow(0.5, bigger(at, id, skip, floors))


## Aynı işi yapan, bundan büyük (ya da önce gelen) kaç dükkân var.
func bigger(at: int, id: String, skip := -1, floors := 1) -> int:
	var count := 0
	for i in lots.size():
		if i != at and i != skip and lots[i].get("id", "") == id and (int(lots[i].lv) > floors or (int(lots[i].lv) == floors and i < at)):
			count += 1
	return count


func open_lot(at: int) -> bool:
	return at >= 0 and at < lots.size() and W4Bilgi.LAND.find(at) < land


## Satılan dükkânlar; henüz açılmayanın izi yoktur.
func open_shops() -> Array[String]:
	return W4Bilgi.SHOP_ORDER.filter(func(id: String) -> bool: return int(W4Bilgi.SHOPS[id].from) <= best + int(wins > 0))


## Aynı dükkânın her yeni kopyası pahalanır.
func shop_cost(id: String) -> int:
	var copies := 0.0
	for lot in lots:
		if lot.get("id", "") == id:
			copies += pow(2.0, lot.lv - 1.0)
	return roundi(W4Bilgi.SHOPS[id].cost * pow(1.4, copies))


func land_cost() -> int:
	return roundi(30.0 * pow(1.45, land - 4))


## Boş arsaya sığar; aynı işi aynı katta yapanın üstüne konunca büyür.
func fits(id: String, lv_of: int, at: int) -> bool:
	return open_lot(at) and (lots[at].is_empty() or (lots[at].id == id and lots[at].lv == lv_of and lv_of < 3))


func build(id: String, at: int) -> bool:
	var cost := shop_cost(id)
	if laces < cost or not fits(id, 1, at):
		return false
	laces -= cost
	lots[at] = {"id": id, "lv": 1 if lots[at].is_empty() else 2}
	count_town()
	store()
	return true


## Taşır (bedava), yer değiştirir ya da aynısıyla birleştirir. Ne olduğunu söyler, olmadıysa "".
func move_shop(from: int, to: int) -> String:
	if from == to or not open_lot(to) or lots[from].is_empty():
		return ""
	var how := "tasindi"
	if fits(lots[from].id, lots[from].lv, to):
		if not lots[to].is_empty():
			how = "buyudu"
		lots[to] = {"id": lots[from].id, "lv": lots[from].lv + int(how == "buyudu")}
		lots[from] = {}
	else:
		var other := lots[to]
		lots[to] = lots[from]
		lots[from] = other
		how = "yer"
	count_town()
	store()
	return how


func sell_price(at: int) -> int:
	return roundi(W4Bilgi.SHOPS[lots[at].id].cost * pow(2.0, lots[at].lv - 1.0) * 0.5)


func sell(at: int) -> bool:
	if lots[at].is_empty():
		return false
	laces += sell_price(at)
	lots[at] = {}
	count_town()
	store()
	return true


func buy_land() -> bool:
	if land >= lots.size() or laces < land_cost():
		return false
	laces -= land_cost()
	land += 1
	store()
	return true


## Dükkânın o güçteki yazısı.
func shop_text(id: String, power: float) -> String:
	var row := W4Bilgi.SHOPS[id]
	var value: float = row.unit * power
	return (row.text as String).replace("{v}", str(2 + floori(power)) if id == "taban" else str(floori(power)) if id == "can" else str(roundi(value)))


# ---------------------------------------------------------------- kahraman ve yokuş

func heroes() -> Array[String]:
	return W4Bilgi.HERO_ORDER.filter(func(id: String) -> bool:
		if all_open:
			return true
		var rule: Array = W4Bilgi.HEROES[id].get("open", ["best", 0])
		var have: int = best if rule[0] == "best" else wins if rule[0] == "wins" else seen.filter(func(one: String) -> bool: return one.begins_with("fuse:")).size()
		return have >= int(rule[1]))


func me(key: String, plain: float) -> float:
	return W4Bilgi.HEROES[hero].get(key, plain)


func climb_top() -> int:
	return W4Bilgi.CLIMBS.size() - 1 if all_open else climb_best


## Yokuş çıktıkça sürü ve Boss sağlamlaşır.
func slope() -> float:
	return 1.0 + 0.22 * climb


# ---------------------------------------------------------------- yol ayrımı

func _plain_road() -> Dictionary:
	var kind: String = BOSSES[place][0]
	return {"boss": kind, "huys": [] as Array[String], "hava": "acik", "prize": "", "weak": FOES[kind].weak, "hard": FOES[kind].hard}


## Üç yol: Boss, sürünün huyu, hava, Boss'un zayıflığı ve vaat başkadır.
func _fork() -> void:
	roads.clear()
	foes.clear()
	shots.clear()
	pools.clear()
	babies.clear()
	var huys := W4Bilgi.HUY_ORDER.duplicate()
	var havas := W4Bilgi.HAVA_ORDER.duplicate()
	var prizes := W4Bilgi.PRIZES.keys()
	var soles := SOLE_ORDER.duplicate()
	var bosses: Array = BOSSES[place] + [BOSSES[place].pick_random()]
	for list: Array in [huys, havas, prizes, soles, bosses]:
		list.shuffle()
	var count := mini(2, 1 + place) + int(climb >= 3)
	for i in 3:
		var mine: Array[String] = []
		for k in count:
			mine.append(huys[(i * count + k) % huys.size()])
		roads.append({"boss": bosses[i], "huys": mine, "hava": havas[i], "prize": prizes[i], "weak": soles[i], "hard": soles[(i + 1 + randi() % 3) % 4]})
	state = "catal"
	happened.emit(&"fork", {"place": place})


func pick_road(at: int) -> void:
	if state != "catal" or at < 0 or at >= roads.size():
		return
	road = roads[at]
	roads.clear()
	_sum()
	_enter()
	for huy: String in road.huys:
		note("huy:" + huy)
	if road.prize == "organ":
		_bump()
	if place == 0:
		_birth()


## DOĞUMEVİ: yola çıkarken ilk organ seçilir; gücü dörde varınca iki kez.
func _birth(again := false) -> void:
	var power := house("taban")
	if power <= 0.0:
		return
	offer = []
	var pool := ORDER.filter(func(id: String) -> bool: return lv(id) == 0)
	pool.shuffle()
	for i in mini(4, 2 + floori(power)):
		offer.append({"type": "organ", "id": pool[i], "lv": 1})
	if power >= 4.0 and not again:
		_pending += 1
	state = "sec"
	happened.emit(&"offer", {"birth": true})


## Durakların sırası her koşuda karışır; ilk yolun başı ve sonu bellidir.
func _plan() -> void:
	var middle := ["azman1", "olay2", "kaos", "olay3", "azman2"]
	if road.prize == "azman":
		middle.append("azman3")
	if climb >= 4:
		middle.append("azman4")
	if road.prize == "olay":
		middle.append("olay4")
	if best > 0:
		middle.shuffle()
	stops = [["kutu1", 0.1], ["olay1", 0.18]]
	for i in middle.size():
		stops.append([middle[i], lerpf(0.29, 0.79, i / (middle.size() - 1.0))])
	stops.append_array([["izdiham", 0.88], ["boss", 1.0]])


## Durakları atlayıp Boss'un kapısına (F2 ve denetim).
func to_the_boss() -> void:
	_marks.clear()
	for stop in stops:
		if stop[0] != "boss":
			_marks.append(stop[0])
	x = GOAL - 40.0


# ---------------------------------------------------------------- hami ve hediye

## Hediyenin alınmış kademesi.
func rank(id: String) -> int:
	return gifts.get(id, 0)


## Şu an çalışan kademe: SÜPÜRGE o haminin hediyelerini çektiyse 0.
func gift(id: String) -> int:
	return 0 if sucked != "" and W4Bilgi.GIFTS[id].of == sucked else rank(id)


## Hediyenin bu kademedeki değeri; yoksa 0.
func by(id: String) -> float:
	var now := gift(id)
	return W4Bilgi.GIFTS[id].v[now - 1] if now > 0 else 0.0


func _unsuck() -> void:
	if sucked == "":
		return
	sucked = ""
	sucked_in = 0.0
	_sum()
	happened.emit(&"unsucked", {})


## UCUBE eşyanın kendi huyu.
func spell(id: String) -> bool:
	var item: Dictionary = worn.get(ITEMS[id].slot, {})
	return not item.is_empty() and item.id == id and int(item.rar) >= 3


## O hamiden kaç hediye alındı.
func trust(id: String) -> int:
	var sum := 0
	for one: String in gifts:
		if W4Bilgi.GIFTS[one].of == id:
			sum += 1
	return sum


## Bu koşuda yolda gezen hamiler: dükkânı mahallede olanlar, dördü bulana kadar da rastgele başkaları. Koşular birbirine benzemesin.
func patrons() -> Array[String]:
	return tour


func _tour() -> void:
	tour.assign(W4Bilgi.PATRON_ORDER.filter(func(id: String) -> bool: return house(W4Bilgi.PATRONS[id].shop) > 0.0))
	var rest := W4Bilgi.PATRON_ORDER.filter(func(id: String) -> bool: return id not in tour)
	rest.shuffle()
	while tour.size() < 4:
		tour.append(rest.pop_back())
	_last_guest = ""


func _left_of(id: String) -> Array[String]:
	return W4Bilgi.GIFT_ORDER.filter(func(one: String) -> bool: return W4Bilgi.GIFTS[one].of == id and rank(one) < W4Bilgi.most(one))


## Sıradaki hami. İlk ikisi dükkânı olanlardır, katı yüksek olan önce gelir. Sonra daha çok tanıdıklar uğrar, dördü tanıyınca başkası gelmez:
## hediyeler sekiz kişiye dağılıp cılız kalmasın, kademe atlasın ve ortak iş çıksın. Aynı kişi arka arkaya gelmez.
func _who_comes() -> String:
	var here := tour.filter(func(one: String) -> bool: return one != _last_guest and not _left_of(one).is_empty())
	var met := here.filter(func(one: String) -> bool: return trust(one) > 0)
	var known := tour.filter(func(one: String) -> bool: return trust(one) > 0).size()
	var owners := here.filter(func(one: String) -> bool: return trust(one) == 0 and house(W4Bilgi.PATRONS[one].shop) > 0.0)
	if known < 2 and not owners.is_empty():
		owners.shuffle()
		owners.sort_custom(func(a: String, b: String) -> bool: return house(W4Bilgi.PATRONS[a].shop) > house(W4Bilgi.PATRONS[b].shop))
		return owners[0]
	if not met.is_empty() and (known >= 4 or (known >= 2 and randf() < 0.65)):
		return met.pick_random()
	return here.pick_random() if not here.is_empty() else ""


func _visit(id := "") -> bool:
	if id == "":
		id = _who_comes()
		if id == "":
			return false
	offer = []
	for duo in W4Bilgi.DUO_ORDER:
		var pair: Array = W4Bilgi.DUOS[duo].of
		if offer.is_empty() and id in pair and duo not in duos and trust(pair[0]) >= 2 and trust(pair[1]) >= 2:
			offer.append({"type": "duo", "id": duo, "lv": 1})
	var list := _left_of(id)
	list.shuffle()
	# Başlanmış hediye bir üst kademeyle geri gelsin.
	list.sort_custom(func(a: String, b: String) -> bool: return rank(a) > rank(b) and rank(b) == 0)
	for one: String in list.slice(0, 3 - offer.size()):
		offer.append({"type": "gift", "id": one, "lv": rank(one) + 1})
	if offer.is_empty():
		return false
	guest = id
	_last_guest = id
	state = "sec"
	happened.emit(&"offer", {"guest": id})
	return true


func _accept(id: String) -> void:
	# Dükkânı büyükse ilk hediyesi iki kademe gelir.
	var of: String = W4Bilgi.GIFTS[id].of
	var step := 2 if trust(of) == 0 and house(W4Bilgi.PATRONS[of].shop) >= 2.0 else 1
	gifts[id] = mini(W4Bilgi.most(id), rank(id) + step)
	note("hed:" + id)
	_sum()
	happened.emit(&"gift", {"id": id, "lv": gifts[id]})


## Süresi dolunca bir kez true der, kendini yeniden kurar.
func _due(key: String, every: float, delta: float) -> bool:
	if every <= 0.0:
		return false
	var left: float = minf(_due_in.get(key, every), every) - delta
	_due_in[key] = left if left > 0.0 else every
	return left <= 0.0


## Kendi kendine işleyen hediyeler, eşya huyları ve hava.
func _timers(delta: float) -> void:
	_seri = maxf(0.0, _seri - delta)
	scream = maxf(0.0, scream - delta)
	stomp = maxf(0.0, stomp - delta)
	_lit = 0
	if gift("petek") > 0:
		for foe in foes:
			_lit += int(foe.burn > 0.0)
	if gift("kapi") > 0 and not gate and _due("kapi", by("kapi"), delta):
		gate = true
		happened.emit(&"gate", {})
	if _due("paratoner", by("paratoner"), delta):
		_strike(_hit(3.4, "voltan", "cereyan"))
	if _due("rogar", by("rogar"), delta):
		_manhole()
	if _due("bulut", 1.0 if gift("bulut") > 0 or spell("sarimsak") else 0.0, delta):
		for foe in foes:
			if gap(foe) < 62.0:
				_stain(foe, "koku", might(), int(by("bulut")) + (2 if spell("sarimsak") else 0))
	if _due("torba", by("torba"), delta):
		var free := organs.filter(func(organ: Dictionary) -> bool: return organ.tied <= 0.0 and period(organ) > 0.0 and organ.id != "kalp")
		if not free.is_empty() and chaos != "grev":
			var organ: Dictionary = free.pick_random()
			happened.emit(&"bag", {"id": organ.id})
			for i in 3:
				work(organ)
	if _due("peruk", 3.0 if spell("peruk") else 0.0, delta) and babies.size() < 12:
		hatch(1.7, "", false, "peruk")
	if _due("kapak", 2.0 if spell("kapak") else 0.0, delta) and not _near(80.0).is_empty():
		_area(x, 88.0, _hit(1.3, "kapak"))
		happened.emit(&"saw", {})
	if _due("takunya", 1.1 if spell("takunya") else 0.0, delta) and not _near(64.0).is_empty():
		_area(x, 74.0, _hit(0.7, "takunya"))
		happened.emit(&"step", {})
	if _due("pil", 4.0 if spell("pil") else 0.0, delta):
		_chain(3, 150.0, _hit(1.6, "pil", "cereyan"))
	if road.hava == "firtina" and _due("firtina", 3.2, delta):
		if randf() < 0.14 and the_boss().is_empty():
			happened.emit(&"lightning", {"x": x, "own": true})
			struck(3.0 * SHARP[place])
		else:
			_strike(_hit(2.0, "hava", "cereyan"))
	if chaos == "kargo" and _due("kargo", 0.62, delta):
		var at := x + randf_range(-150.0, 260.0)
		happened.emit(&"crate", {"x": at})
		_area(at, 34.0, _hit(3.6, "kargo", "", 0.7))
		if randf() < 0.16:
			drop(0, at)


func _strike(hit: Dictionary) -> void:
	var at := _thick(320.0, 34.0)
	if is_nan(at):
		return
	happened.emit(&"lightning", {"x": at, "own": false})
	_area(at, 34.0, hit)


## AÇIK RÖGAR: kalabalığın altında kapak açılır, canı azalan düşer.
func _manhole() -> void:
	var at := _thick(260.0, 30.0)
	if is_nan(at):
		return
	happened.emit(&"hole", {"x": at})
	for foe in foes.duplicate():
		if absf(foe.x - at) < 36.0 and not foe.boss:
			if foe.elite == "" and foe.hp < foe.max * 0.5:
				_wound(foe, foe.hp + 1.0, "riza")
			else:
				_stain(foe, "camur", might())
				_daze(foe, 0.7)


# ---------------------------------------------------------------- koşu

func start() -> void:
	place = 0
	clock = 0.0
	level = 0
	xp = 0.0
	kills = 0
	organs.clear()
	if hero not in heroes():
		hero = "tek"
	climb = clampi(climb, 0, climb_top())
	count_town()
	_tour()
	var first: String = W4Bilgi.HEROES[hero].el
	worn = {"el": {"id": first, "rar": 0, "tier": 0, "plus": 0, "stats": {}, "curse": false}}
	shelf.clear()
	bonus = {}
	gifts.clear()
	duos.clear()
	guest = ""
	sucked = ""
	dust = 0.0
	shield = 0.0
	gate = false
	scream = 0.0
	drift = 0.0
	stomp = 0.0
	_due_in.clear()
	_since = 0
	_swings = 0
	_reacts = 0
	_coffin = false
	road = _plain_road()
	relics.clear()
	rerolls = floori(house("can") + 0.01)
	rage = 0.0
	mad = 0.0
	yell = 0.0
	# Üç katlı dert dükkânı: silah onun derdiyle yola çıkar.
	var smears := SOLE_ORDER.filter(func(sole: String) -> bool: return house({"kor": "kombi", "camur": "rogar", "cereyan": "trafo", "koku": "parfum"}[sole]) >= 4.0)
	scent = smears.pick_random() if not smears.is_empty() else ""
	scent_force = 1
	pet = false
	ghost = false
	baby = false
	debt = false
	backup = 0
	spare = false
	tally = {}
	pain = [0.0, 0.0, 0.0]
	_echo.clear()
	_count = 0
	_leech = 0.0
	_loot_in = 6
	_pending = 0
	_met.clear()
	_parties.clear()
	_omen = 1.0
	_freak_was = 0
	note("wpn:" + first)
	_sum()
	hp = most_hp
	# İlk yürüyüş düzdür; yol ayrımı bir Boss yenince açılır.
	if best > 0:
		_fork()
	else:
		_enter()
		_birth()


func _enter() -> void:
	x = 0.0
	foes.clear()
	shots.clear()
	pools.clear()
	babies.clear()
	_marks.clear()
	_plan()
	rush = 0.0
	chaos = ""
	chaos_left = 0.0
	gulp = 0.0
	glue = 0.0
	pet = false
	ghost = false
	_spawn_in = 0.6
	state = "yol"
	happened.emit(&"walk", {"place": place})


func share() -> float:
	return clampf(x / GOAL, 0.0, 1.0)


func gap(foe: Dictionary) -> float:
	return absf(foe.x - x) - 16.0


func the_boss() -> Dictionary:
	for foe in foes:
		if foe.boss:
			return foe
	return {}


## Organ seviyelerinin toplamı; kaynaşma sekiz sayılır.
func freak_points() -> int:
	var sum := 0
	for organ in organs:
		sum += 8 if FUSED.has(organ.id) else int(organ.lv)
	return sum


func freak() -> int:
	var at := 0
	for i in FREAK_AT.size():
		if freak_points() >= FREAK_AT[i]:
			at = i
	return at


func room() -> int:
	return BODY + int("dikis" in relics) + int(me("body", 0.0))


func lv(id: String) -> int:
	for organ in organs:
		if organ.id == id:
			return organ.lv
	return 0


## Organ ya da kaynaşmanın içinde o parça var mı (olay seçenekleri buna bakar).
func has_part(id: String) -> bool:
	return organs.any(func(organ: Dictionary) -> bool: return organ.id == id or (FUSED.has(organ.id) and id in FUSED[organ.id].from))


## Her vuruşun ortak gücü. Silah, organ ve dert kendi güçlerini boost() ile ekler.
func might() -> float:
	return 6.0 * (1.0 + 0.055 * level) * (1.0 + 0.08 * freak()) * (1.6 if mad > 0.0 else 1.0) * (1.4 if chaos == "izin" else 1.0)


## Tek şeyi yığmak azalan getiri verir: +%50'den sonrası yarım işler. Organ ve dert, silahtan geç açıldığı için sert başlar.
func boost(src: String) -> float:
	if src in HANDS:
		return maxf(0.2, 0.93 * (1.0 + _piled(stat.vurus) / 100.0))
	if ORGANS.has(src) or FUSED.has(src):
		return 2.0 * (1.0 + _piled(stat.organ) / 100.0)
	return 1.55 * (1.0 + _piled(stat.dert) / 100.0)


func _piled(amount: float) -> float:
	return amount if amount <= 50.0 else 50.0 + (amount - 50.0) * 0.5


func tempo() -> float:
	var haste: float = stat.hiz + by("petek") * mini(12, _lit) + (by("ackarin") if hp < most_hp * 0.5 else 0.0)
	return (1.0 + haste / 100.0) * (2.6 if mad > 0.0 else 1.0) * (0.45 if glue > 0.0 else 1.0)


func need() -> float:
	return 6.0 + 5.0 * level + 0.5 * level * level


## Eşya, organ ve olaylardan gelen bütün güçleri toplar.
func _sum() -> void:
	stat = {"vurus": 5.0 * house("demirci"), "organ": 0.0, "dert": 0.0, "hiz": 0.0, "can": 0.0, "zirh": 0.0, "sans": 4.0, "emme": 0.0}
	for key: String in stat:
		stat[key] += bonus.get(key, 0.0) + (me(key, 0.0) if key != "can" else 0.0)
	for slot: String in worn:
		var given := gives(worn[slot])
		for key: String in given:
			stat[key] += given[key]
	stat.hiz += 12.0 * (3 if lv("pervane") > 0 else lv("kulak"))
	stat.zirh += lv("deri")
	stat.sans += 10.0 * lv("dis") + (15.0 if road.hava == "sis" else 0.0)
	stat.vurus += by("deste") * stat.zirh
	var before := most_hp
	most_hp = (HP + 10.0 * house("firin") + stat.can + 16.0 * lv("deri") + 4.0 * level + 10.0 * freak()) * me("can", 1.0)
	hp = clampf(hp + maxf(0.0, most_hp - before), 0.0, most_hp)


func tick(delta: float) -> void:
	if state != "yol":
		return
	clock += delta
	yell = maxf(0.0, yell - delta * (1.0 + 0.1 * house("nefes")) * (2.0 if "yayli" in relics else 1.0) * (1.35 if spell("huni") else 1.0))
	glue = maxf(0.0, glue - delta)
	dust = maxf(0.0, dust - delta)
	if sucked != "":
		sucked_in -= delta
		if sucked_in <= 0.0:
			_unsuck()
	_shell = maxf(0.0, _shell - delta)
	_guard = maxf(0.0, _guard - delta)
	if mad > 0.0:
		mad -= delta
		if mad <= 0.0:
			mad = 0.0
			happened.emit(&"calm", {})
	if chaos != "":
		chaos_left -= delta
		if chaos_left <= 0.0:
			_chaos_ends()
	var boss := the_boss()
	if boss.is_empty() and gulp <= 0.0:
		var crowd := foes.filter(func(foe: Dictionary) -> bool: return foe.x > x and gap(foe) < 14.0).size()
		var step := WALK * delta * (0.55 if crowd > 2 else 1.0) * (0.85 if baby else 1.0) * me("walk", 1.0) * (1.35 if road.hava == "ruzgar" else 1.0) * (1.15 if spell("paten") else 1.0)
		if drift > 0.0:
			step += 260.0 * delta
		x = minf(GOAL, x + step)
		# Yol da öğretir: yürüdükçe seviye dolar.
		xp += step * 0.012 * (1.0 + place) * (4.0 if spell("paten") else 1.0)
	if drift > 0.0:
		drift -= delta
		if _due("drift", 0.1, delta):
			_area(x + 14.0, 30.0, _hit(1.1, "bagir", "", 0.5, 34.0))
	_road(delta)
	if state != "yol":
		return
	if gulp > 0.0:
		_inside(delta)
	else:
		_weapons(delta)
		_organs(delta)
	_timers(delta)
	if state != "yol":
		return
	_shots(delta)
	_pools(delta)
	_babies(delta)
	for foe in foes.duplicate():
		if foe.hp > 0.0:
			_foe(foe, delta)
		if state != "yol":
			return
	while xp >= need() and state == "yol":
		xp -= need()
		level += 1
		_pending += 1
		_sum()
		heal(4.0)
		happened.emit(&"level", {"level": level})
	if _pending > 0 and state == "yol":
		_pending -= 1
		_since += 1
		# Her üçüncü seviyede organ yerine bir hami gelir.
		if organs.size() >= 2 and _since >= (2 if road.prize == "hami" else 3) and _visit():
			_since = 0
		else:
			_offer()


# ---------------------------------------------------------------- yol: sürü, kutu, olay, karışıklık

func _road(delta: float) -> void:
	var boss := not the_boss().is_empty()
	rush = maxf(0.0, rush - delta)
	_spawn_in -= delta
	if _spawn_in <= 0.0 and foes.size() < CAP and "bitti" not in _marks:
		var rate := 10.0 if rush > 0.0 else 6.0 if chaos == "dugun" else 0.5 if boss else (1.9 + 0.5 * place) * (1.0 + 1.4 * share())
		_spawn_in = randf_range(0.7, 1.3) / rate
		var side := -1 if randf() < (0.35 if rush > 0.0 else 0.2 if share() > 0.2 or place > 0 else 0.0) else 1
		var kind: String = CROWD[place].pick_random()
		if place == 0 and share() < 0.12:
			kind = "corap"
		elif share() > 0.24 and randf() < (0.09 if road.hava != "cop" else 0.12):
			var odd := ODD[randi() % (place + 1)]
			if odd != "hirsiz" or not foes.any(func(foe: Dictionary) -> bool: return foe.kind == "hirsiz"):
				kind = odd
		spawn(kind, side)
	for mark in stops:
		if mark[0] in _marks or share() < mark[1]:
			continue
		_marks.append(mark[0])
		match str(mark[0]).rstrip("0123456789"):
			"kutu":
				spawn("kutu", 1)
			"olay":
				meet(_who())
				return
			"azman":
				elite()
			"kaos":
				party(_which())
			"izdiham":
				rush = 11.0
				happened.emit(&"rush", {"big": true})
			"boss":
				spawn(road.boss, 1)


func spawn(kind: String, side: int) -> Dictionary:
	var row := FOES[kind]
	var boss: bool = row.has("boss")
	var force := slope() * (_omen if boss else FORCE[place].x * lerpf(1.0, FORCE[place].y, share()))
	var foe := {
		"kind": kind, "x": x + (366.0 if side > 0 else -330.0) + randf_range(0.0, 30.0) * side, "lane": randf_range(0.0, 15.0), "seat": randf_range(0.0, 22.0),
		"hp": row.hp * force, "wait": randf_range(0.3, 1.0) * row.every, "stun": 0.0, "burn": 0.0, "wet": 0.0, "volt": 0, "smell": 0, "volt_age": 0.0, "smell_age": 0.0, "weak": false, "flee": 0.0,
		"hurt": 0.0, "act": 0.0, "again": 0.0, "slide": 0.0, "root": 0.0, "awake": 0.0, "boss": boss, "age": randf(), "over": randf_range(-30.0, 30.0), "lid": row.get("lid", 0), "loot": 0, "elite": "",
		"huy": "", "guard": false, "bleed": 0.0, "cut": 0.0, "kin": false, "slip": false, "care": 1.0, "weak_to": "", "hard_to": "", "shell": 0,
	}
	if boss:
		_omen = 1.0
		chaos = ""
		var shell := SHELL[place] + (3 if climb >= 2 else 0)
		foe.merge({"trick": 3.0, "turn": 0, "form": int(climb >= 8), "cast": {}, "bubble": 0.0, "copy": "", "mad": 0.0, "wild": "delir", "stolen": {}, "stolen_hp": 0.0, "lane": 4.0, "x": x + 400.0, "born": clock, "weak_to": road.weak, "hard_to": road.hard, "shell": shell, "shell_max": shell, "open": 0.0, "crack_in": 0.0, "gnaw": 0.0, "screw": 0.0}, true)
		happened.emit(&"boss", {"kind": kind})
	else:
		if kind not in ["kutu", "hirsiz", "bomba"] and not (road.huys as Array).is_empty() and randf() < HUY_RATE:
			_give_huy(foe, (road.huys as Array).pick_random())
		if road.hava == "yagmur":
			foe.wet = 5.0
		if randf() * 100.0 < by("dogus"):
			_stain(foe, SOLE_ORDER.pick_random(), might())
	foe.max = foe.hp
	foes.append(foe)
	return foe


func _give_huy(foe: Dictionary, huy: String) -> void:
	foe.huy = huy
	foe.guard = huy == "kalkanli"
	foe.hp *= {"hemsire": 0.75, "hayalet": 0.85, "bolunen": 0.75}.get(huy, 1.0)


func elite(sort := "") -> Dictionary:
	var foe := spawn(CROWD[place][5 if randf() < 0.5 else 0], 1)
	foe.elite = sort if sort != "" else ELITES.keys().pick_random()
	if not (road.huys as Array).is_empty():
		_give_huy(foe, (road.huys as Array).pick_random())
	foe.hp = FOES.corap.hp * FORCE[place].x * lerpf(1.0, FORCE[place].y, share()) * slope() * 14.0
	foe.max = foe.hp
	foe.step = 4
	happened.emit(&"elite", {"sort": foe.elite})
	return foe


func _which() -> String:
	var left := CHAOS.keys().filter(func(id: String) -> bool: return id not in _parties)
	return left.pick_random() if not left.is_empty() else CHAOS.keys().pick_random()


func party(id: String) -> void:
	chaos = id
	chaos_left = CHAOS[id].time
	_parties.append(id)
	if id == "izin":
		for i in 10:
			spawn(CROWD[place][i % 5], 1 if i % 3 > 0 else -1).x = x + randf_range(40.0, 280.0) * (1 if i % 3 > 0 else -1)
	happened.emit(&"chaos", {"id": id})


func _chaos_ends() -> void:
	var id := chaos
	chaos = ""
	happened.emit(&"chaos_end", {"id": id})
	match id:
		"izin":
			# Yerçekimi döndü: herkes çakılır.
			for foe in foes.duplicate():
				if not foe.boss:
					_daze(foe, 1.2)
					_wound(foe, foe.max * (0.55 if foe.elite == "" else 0.25), "izin")
		"karanlik":
			drop(1)
		"kargo", "grev":
			drop(1)
		"dugun":
			var bride := elite("dogurgan")
			bride.bride = true


# ---------------------------------------------------------------- silah

func _hit(dmg: float, src: String, sole := "", stun := 0.0, knock := 0.0) -> Dictionary:
	return {"dmg": dmg * might() * boost(src), "sole": sole, "src": src, "stun": stun, "knock": knock}


func _arm(item: Dictionary) -> float:
	return (1.0 + 0.15 * item.rar) * (1.0 + 0.2 * item.tier) * (1.0 + 0.15 * minf(item.plus, 3.0) + 0.05 * maxf(item.plus - 3.0, 0.0))


func _weapons(delta: float) -> void:
	_weapon -= delta * tempo() * (1.0 + by("seri") / 100.0 if _seri > 0.0 else 1.0) * (2.4 if chaos == "grev" else 1.0)
	if _weapon <= 0.0 and worn.has("el"):
		if swing(1.0, "el"):
			_weapon = ITEMS[worn.el.id].every
			_swings += 1
			if gift("hat") > 0 and _swings % int(by("hat")) == 0:
				_chain(3, 150.0, _hit(1.1, "voltan", "cereyan"))
			if spell("bot") and _swings % 4 == 0:
				var prey := _near(90.0)
				if not prey.is_empty():
					happened.emit(&"kick", {"x": prey.x})
					hurt(prey, _hit(2.6, "bot", "", 0.6, 70.0))
			for i in ([0, 1, 1, 2][lv("kol")] as int):
				_echo.append({"wait": 0.14 * (i + 1), "boost": [0.0, 0.25, 0.38, 0.3][lv("kol")]})
		else:
			_weapon = 0.1
	for i in range(_echo.size() - 1, -1, -1):
		_echo[i].wait -= delta * tempo()
		if _echo[i].wait <= 0.0:
			var boost: float = _echo[i].boost
			_echo.remove_at(i)
			swing(boost, "kol")
	if ghost or house("tek") > 0:
		_side -= delta
		if _side <= 0.0 and worn.has("el"):
			_side = ITEMS[worn.el.id].every * 1.15
			swing(maxf(0.4 if ghost else 0.0, 0.2 * house("tek")), "tek")
	if pet:
		_pet -= delta
		if _pet <= 0.0:
			var prey := _near(170.0)
			if not prey.is_empty():
				_pet = 1.6
				happened.emit(&"pet", {"x": prey.x})
				hurt(prey, _hit(3.2, "buldok", "", 0.5))


## Silah bir kez vurur. Menzilde kimse yoksa false.
func swing(boost: float, src: String) -> bool:
	if not worn.has("el"):
		return false
	var item: Dictionary = worn.el
	var ripe: bool = item.plus >= PLUS
	var row := ITEMS[item.id]
	var hit := _hit(row.dmg * _arm(item) * boost, src, scent)
	match item.id:
		"terlik":
			if _near(250.0).is_empty():
				return false
			for i in 3 if ripe else 1:
				var side := 1.0 if ahead() else -1.0
				_shoot("terlik", x + 8.0 * side, side * (250.0 + 40.0 * i), 200.0 - 45.0 * i, hit, 3, true)
		"tava":
			if _near(66.0).is_empty():
				return false
			hit.stun = 0.45
			hit.knock = 16.0
			var side := 1.0 if ahead(66.0) else -1.0
			_area(x + 34.0 * side, 42.0, hit)
			if ripe:
				_area(x + 100.0 * side, 40.0, hit, 0.6)
		"hortum":
			if _near(140.0).is_empty():
				return false
			if hit.sole == "":
				hit.sole = "camur"
			var side := 1.0 if ahead(140.0) else -1.0
			_area(x + 70.0 * side, 72.0, hit)
			if ripe:
				_area(x - 70.0 * side, 72.0, hit)
		"semsiye":
			if _near(118.0).is_empty():
				return false
			if ripe:
				hit.knock = 30.0
			_area(x + 60.0 * (1.0 if ahead(118.0) else -1.0), 62.0, hit)
		"pompa":
			var far := _far(210.0)
			if far.is_empty():
				return false
			var list: Array[Dictionary] = [far]
			if ripe:
				for foe in foes:
					if list.size() < 3 and not is_same(foe, far) and not foe.boss and gap(foe) > 60.0 and gap(foe) < 210.0:
						list.append(foe)
			for foe in list:
				_pull(foe)
				_area(foe.x, 30.0, hit)
			happened.emit(&"pull", {"list": list.map(func(foe: Dictionary) -> float: return foe.x), "tongue": false})
		"priz":
			if _near(150.0).is_empty():
				return false
			if hit.sole == "":
				hit.sole = "cereyan"
			_chain(6 if ripe else 3, 150.0, hit)
	happened.emit(&"swing", {"id": item.id, "src": src, "ripe": ripe})
	return true


## Yakındaki kalabalık önde mi, arkada mı.
func ahead(reach := 250.0) -> bool:
	var front := _near(reach, 1)
	var back := _near(reach, -1)
	return back.is_empty() or (not front.is_empty() and gap(front) <= gap(back) + 10.0)


func _near(reach: float, side := 0) -> Dictionary:
	var pick := {}
	for foe in foes:
		if gap(foe) < reach and (side == 0 or (foe.x - x) * side >= 0.0) and (pick.is_empty() or gap(foe) < gap(pick)):
			pick = foe
	return pick


func _far(reach: float) -> Dictionary:
	var pick := {}
	for foe in foes:
		if gap(foe) < reach and (pick.is_empty() or gap(foe) > gap(pick)):
			pick = foe
	return pick


## En kalabalık yer; kimse yoksa NAN.
func _thick(reach: float, wide: float) -> float:
	var top := 0
	var at := NAN
	for foe in foes:
		if gap(foe) > reach:
			continue
		var count := 6 if foe.boss else 0
		for other in foes:
			count += int(absf(other.x - foe.x) < wide)
		if count > top:
			top = count
			at = foe.x
	return at


func _area(at: float, reach: float, hit: Dictionary, share_of := 1.0) -> int:
	var count := 0
	for foe in foes.duplicate():
		if absf(foe.x - at) < reach + (30.0 if foe.boss else 0.0) and foe.hp > 0.0:
			hurt(foe, hit, share_of)
			count += 1
	return count


func _pull(foe: Dictionary) -> void:
	_unguard(foe)
	if not foe.boss:
		foe.x = x + (22.0 if foe.x > x else -22.0)


func _chain(count: int, reach: float, hit: Dictionary, side := 0) -> void:
	var path: Array[float] = [x]
	var done: Array[Dictionary] = []
	if mad <= 0.0:
		rage = minf(1.0, rage + by("sarj") / 100.0 * mini(count, foes.size()))
	var from := x
	for i in count:
		var pick := {}
		for foe in foes:
			if foe.hp > 0.0 and (side == 0 or i > 0 or (foe.x - x) * side > 0.0) and absf(foe.x - from) < reach and not done.any(func(one: Dictionary) -> bool: return is_same(one, foe)):
				if pick.is_empty() or absf(foe.x - from) < absf(pick.x - from):
					pick = foe
		if pick.is_empty():
			break
		done.append(pick)
		from = pick.x
		path.append(from)
	for foe in done:
		if foe.hp > 0.0:
			hurt(foe, hit)
	if path.size() > 1:
		happened.emit(&"zap", {"path": path})


func _shoot(id: String, from: float, vel: float, reach: float, hit: Dictionary, pierce: int, back := false) -> void:
	if shots.size() < 90:
		shots.append({"id": id, "x": from, "vel": vel, "left": reach, "hit": hit, "pierce": pierce, "back": back, "done": [], "age": 0.0, "to": 0.0, "lob": false})


func _lob(id: String, to: float, time: float, hit: Dictionary) -> void:
	if shots.size() < 90:
		shots.append({"id": id, "x": x, "from": x, "to": to, "left": time, "time": time, "hit": hit, "lob": true, "age": 0.0, "vel": 0.0})


func _shots(delta: float) -> void:
	for i in range(shots.size() - 1, -1, -1):
		var shot := shots[i]
		shot.age += delta
		if shot.lob:
			shot.left -= delta
			shot.x = lerpf(shot.to, shot.from, shot.left / shot.time)
			if shot.left <= 0.0:
				shots.remove_at(i)
				happened.emit(&"boom", {"x": shot.to, "reach": 34.0, "id": shot.id})
				_area(shot.to, 34.0, shot.hit)
			continue
		var move: float = shot.vel * delta
		shot.x += move
		shot.left -= absf(move)
		for foe in foes.duplicate():
			if absf(foe.x - shot.x) < 11.0 + absf(move) + (26.0 if foe.boss else 0.0) and foe.hp > 0.0 and not shot.done.any(func(one: Dictionary) -> bool: return is_same(one, foe)):
				shot.done.append(foe)
				hurt(foe, shot.hit)
				shot.pierce -= 1
				if shot.pierce <= 0:
					break
		if shot.left <= 0.0 or (shot.pierce <= 0 and not shot.back):
			if shot.back:
				shot.back = false
				shot.vel *= -1.0
				shot.left = absf(shot.x - x)
				shot.pierce = 3
				shot.done = []
			else:
				shots.remove_at(i)


func _pools(delta: float) -> void:
	for i in range(pools.size() - 1, -1, -1):
		var pool := pools[i]
		pool.life -= delta
		pool.tick -= delta
		if pool.tick <= 0.0:
			pool.tick = 0.5
			_area(pool.x, pool.reach, pool.hit)
		if pool.life <= 0.0:
			pools.remove_at(i)


func _pool(at: float, reach: float, life: float, hit: Dictionary) -> void:
	if pools.size() >= 8:
		pools.pop_front()
	pools.append({"x": at, "reach": reach, "life": life, "tick": 0.0, "hit": hit})


func _babies(delta: float) -> void:
	for i in range(babies.size() - 1, -1, -1):
		var kid := babies[i]
		kid.age += delta
		var prey := {}
		for foe in foes:
			if prey.is_empty() or absf(foe.x - kid.x) < absf(prey.x - kid.x):
				prey = foe
		if not prey.is_empty():
			kid.dir = 1.0 if prey.x > kid.x else -1.0
		kid.x += kid.dir * 105.0 * delta
		if (not prey.is_empty() and absf(prey.x - kid.x) < 12.0) or kid.age > 5.0:
			babies.remove_at(i)
			happened.emit(&"boom", {"x": kid.x, "reach": 34.0, "id": "yavru"})
			_area(kid.x, 34.0, kid.hit)


# ---------------------------------------------------------------- organlar

func _organs(delta: float) -> void:
	for organ in organs.duplicate():
		organ.pulse = maxf(0.0, organ.pulse - delta)
		if chaos == "grev":
			continue
		if organ.tied > 0.0:
			organ.tied = maxf(0.0, organ.tied - delta)
			if organ.tied <= 0.0:
				happened.emit(&"untied", {"id": organ.id})
			continue
		var every := period(organ)
		if every <= 0.0:
			continue
		organ.wait -= delta * tempo()
		if organ.wait > 0.0:
			continue
		if not work(organ):
			organ.wait = 0.15
			continue
		organ.wait = every
		_count += 1
		var twice: bool = lv("kafa") > 0 and _count % ([9, 5, 3, 2][lv("kafa")] as int) == 0
		if organ.id not in ["kalp", "koltuk"] and (twice or ("iz" in relics and randf() < 0.2)):
			happened.emit(&"twice", {"id": organ.id, "head": twice})
			work(organ)


static func period(organ: Dictionary) -> float:
	return FUSED[organ.id].every if FUSED.has(organ.id) else ORGANS[organ.id].every


static func info(id: String, ripe := false) -> Dictionary:
	if FUSED.has(id):
		return FUSED[id]
	var row := ORGANS[id].duplicate()
	if ripe:
		row.merge(EVOLVED[id], true)
	return row


## Organ bir kez çalışır; yapacak iş yoksa false.
func work(organ: Dictionary) -> bool:
	var id: String = organ.id
	var force: float = [1.1, 1.8, 2.8][clampi(organ.lv, 1, 3) - 1]
	var ripe: bool = organ.lv >= 3
	var spots: Array[float] = []
	match id:
		"goz":
			for i in 3 if ripe else 1:
				var prey: Dictionary = _far(300.0) if i == 0 else foes.pick_random() if not foes.is_empty() else {}
				if prey.is_empty() or gap(prey) > 300.0:
					break
				spots.append(prey.x)
				_area(prey.x, 16.0, _hit(1.35 * force, id, "kor"))
			if spots.is_empty():
				return false
		"agiz":
			var prey := _near(44.0)
			if prey.is_empty():
				return false
			spots.append(prey.x)
			heal(0.6 + 0.4 * organ.lv)
			if ripe and not prey.boss and prey.elite == "" and prey.hp < prey.max * 0.5:
				_wound(prey, prey.hp + 1.0, id)
				_shoot("kemik", x, 300.0 * (1.0 if ahead() else -1.0), 230.0, _hit(2.6, id), 4)
			else:
				hurt(prey, _hit(3.0 * force, id))
		"kuyruk":
			if _near(74.0).is_empty():
				return false
			var hit := _hit(1.05 * force, id, "koku" if ripe else "", 0.0, 22.0)
			hit.soak = 3 if ripe else 1
			_area(x, 88.0, hit)
		"kirpi":
			if _near(170.0).is_empty():
				return false
			quills(2 + organ.lv * (2 if ripe else 1), 0.75 * force, ripe)
		"burun":
			if _near(120.0).is_empty():
				return false
			var side := 1.0 if ahead(120.0) else -1.0
			spots.append(x + 66.0 * side)
			_area(x + 66.0 * side, 68.0, _hit(0.85 * force, id, "camur", 0.0, 18.0))
			if ripe:
				_pool(x + 80.0 * side, 34.0, 3.0, _hit(0.35 * force, id, "camur"))
		"mide":
			if _near(82.0 if not ripe else 200.0).is_empty():
				return false
			_area(x, 88.0, _hit(1.15 * force, id, "kor"))
			if ripe:
				for i in 3:
					var at: float = _thick(220.0, 30.0) if i == 0 else x + randf_range(40.0, 190.0) * (1 if ahead() else -1)
					_lob("ates", at, 0.55 + 0.15 * i, _hit(1.9, id, "kor"))
		"anten":
			if _near(170.0).is_empty():
				return false
			_chain(2 + organ.lv, 120.0, _hit(1.0 * force, id, "cereyan"), 1 if ripe else 0)
			if ripe:
				_chain(5, 120.0, _hit(1.0 * force, id, "cereyan"), -1)
		"koltuk":
			var reach: float = 96.0 if ripe else 46.0 + 8.0 * organ.lv
			if _near(reach - 16.0).is_empty():
				return false
			_area(x, reach, _hit(0.42 * force, id, "koku"))
			spots.append(reach)
		"yumurta":
			if foes.is_empty() or babies.size() > 12:
				return false
			for i in 2 if ripe else 1:
				hatch(2.0 * force, SOLE_ORDER.pick_random() if ripe else "", false)
		"kulak":
			if _near(110.0).is_empty():
				return false
			_area(x, 130.0, _hit(0.4 * force, id, "", 0.8 if ripe else 0.0, 40.0))
		"dil":
			var prey := _far(240.0)
			if prey.is_empty():
				return false
			var list: Array[Dictionary] = [prey]
			if ripe:
				for foe in foes:
					if list.size() < 3 and not is_same(foe, prey) and gap(foe) > 40.0 and gap(foe) < 240.0:
						list.append(foe)
			for foe in list:
				spots.append(foe.x)
				_pull(foe)
				hurt(foe, _hit(2.1 * force, id, "", 0.9 if ripe else 0.0))
			happened.emit(&"pull", {"list": spots, "tongue": true})
		"kalp":
			if hp >= most_hp:
				return false
			heal(most_hp * 0.006 * organ.lv)
			return true
		"uydu":
			var at := _thick(320.0, 34.0)
			if is_nan(at):
				return false
			spots.append(at)
			_area(at, 38.0, _hit(3.4, id, "kor" if _count % 2 == 0 else "cereyan"))
		"ejder":
			if _near(170.0).is_empty():
				return false
			for foe in foes:
				if gap(foe) < 170.0 and not foe.boss:
					foe.x = lerpf(foe.x, x, 0.6)
			heal(2.0)
			_area(x, 100.0, _hit(4.6, id, "kor", 0.3))
		"topuz":
			if _near(96.0).is_empty():
				return false
			_area(x, 112.0, _hit(3.3, id, "", 0.4, 26.0))
			quills(5, 1.2, true)
		"bataklik":
			if _near(130.0).is_empty():
				return false
			_pool(x + randf_range(-30.0, 60.0), 56.0, 3.2, _hit(0.55, id, "camur" if _count % 2 == 0 else "koku"))
			_area(x, 90.0, _hit(1.5, id, "koku"))
		"kres":
			if foes.is_empty() or babies.size() > 14:
				return false
			for i in 3:
				hatch(3.6, SOLE_ORDER.pick_random(), true)
		"pervane":
			if _near(100.0).is_empty():
				return false
			for i in 3:
				_echo.append({"wait": 0.1 * i, "boost": 0.6})
			_area(x, 116.0, _hit(2.2, id, scent, 0.0, 12.0))
		_:
			return false
	organ.pulse = 0.35
	happened.emit(&"organ", {"id": id, "ripe": ripe, "spots": spots})
	return true


func quills(count: int, dmg: float, ripe: bool) -> void:
	for i in count:
		var side := 1.0 if i % 3 > 0 else -1.0
		_shoot("diken", x, side * randf_range(230.0, 330.0), 170.0, _hit(dmg, "kirpi"), 3 if ripe else 1)


func hatch(dmg: float, sole: String, two: bool, src := "") -> void:
	babies.append({"x": x + randf_range(-8.0, 12.0), "age": randf() * 0.4, "dir": 1.0, "two": two, "sole": sole, "hit": _hit(dmg, src if src != "" else "kres" if two else "yumurta", sole)})


# ---------------------------------------------------------------- vuruş, dert, tepkime

func hurt(foe: Dictionary, hit: Dictionary, share_of := 1.0) -> void:
	if foe.hp <= 0.0:
		return
	var mine: bool = hit.src in HANDS
	var sole: String = hit.sole
	var amount: float = hit.dmg * share_of
	var lucky: bool = scream > 0.0 or randf() * 100.0 < stat.sans
	if lucky:
		amount *= maxf(3.0 if lv("dis") >= 3 else 2.0, by("bile") if mine else 0.0)
	# Dertsiz vuruş hediyelerle dert bulaştırır.
	if sole == "":
		if randf() * 100.0 < by("kundak") or (lucky and hero == "topuklu" and mine):
			sole = "kor"
		elif randf() * 100.0 < by("cinko") or (lucky and spell("misket")):
			sole = SOLE_ORDER.pick_random()
	# Tencere kapağı: hafif vuruş seker, şanslı vuruş bir kerede açar.
	if foe.lid > 0:
		foe.lid = 0 if lucky else foe.lid - 1
		if foe.lid <= 0:
			_daze(foe, 0.8)
			happened.emit(&"lid", {"x": foe.x})
		else:
			amount *= 0.2
	if hit.knock > 0.0 or hit.stun > 0.0:
		_unguard(foe)
	match foe.huy:
		"zirhli":
			amount = maxf(amount * 0.2, amount - might() * 1.3)
		"kalkanli":
			if foe.guard and mine:
				amount *= 0.15
				happened.emit(&"clank", {"x": foe.x, "huy": "kalkanli"})
		"hayalet":
			if sole == "" and not sick(foe):
				amount *= 0.12
				happened.emit(&"clank", {"x": foe.x, "huy": "hayalet"})
		"sabunlu":
			sole = ""
	if mine and dust > 0.0:
		amount *= 0.5
	if foe.weak:
		amount *= 2.0
		foe.weak = false
	if sole != "" and foe.boss:
		amount *= 1.6 if foe.weak_to == sole else 0.6 if foe.hard_to == sole else 1.0
		if foe.weak_to == sole and foe.crack_in <= 0.0:
			foe.crack_in = 1.3
			crack(foe, 1)
	# Olgun organ ve kaynaşma kabuğu kemirir: organ yolunun Boss'a cevabı budur.
	if foe.boss and foe.gnaw <= 0.0 and (FUSED.has(hit.src) or (ORGANS.has(hit.src) and lv(hit.src) >= 3)):
		foe.gnaw = 2.6
		crack(foe, 1)
	# Hediyelerin düşmana göre büyüttüğü yara.
	if foe.burn > 0.0:
		amount *= 1.0 + by("atesli") / 100.0
	if foe.wet > 0.0:
		amount *= 1.0 + by("batak") / 100.0
	if foe.smell > 0:
		amount *= 1.0 + by("curuk") * foe.smell / 100.0
	if mine:
		if foe.cut > 0.0 and "kasap" in duos:
			amount *= 1.5
		if gift("infaz") > 0 and not foe.boss and foe.elite == "" and foe.hp - amount < foe.max * by("infaz") / 100.0:
			amount = foe.hp + 1.0
	# İtilen iki buçuk saniye bir daha itilmez; yoksa sürü kahramana hiç değemez.
	if hit.knock > 0.0 and foe.root <= 0.0:
		foe.root = 2.5
		foe.slide = hit.knock * maxf(1.0, by("kaygan")) * (0.0 if foe.boss else 0.3 if foe.elite != "" else 1.0) * (1.0 if foe.x > x else -1.0)
		if gift("kaygan") > 0:
			_stain(foe, "camur", amount)
	if hit.stun > 0.0 and not foe.boss:
		_daze(foe, hit.stun)
	if foe.elite == "dikenli" and hit.src in ["el", "agiz"] and randf() < 0.25:
		struck(1.0)
	_wound(foe, amount, hit.src, lucky)
	if lucky:
		_lucky(foe, mine)
	if mine and hit.src == "el":
		if foe.hp > 0.0 and gift("kesik") > 0:
			foe.cut = 4.0
			foe.bleed = maxf(foe.bleed, amount * by("kesik") / 400.0)
		if gift("sek") > 0 and _due_in.get("sek", 0.0) < clock:
			_due_in["sek"] = clock + 0.12
			_ricochet(foe, amount * 0.3, int(by("sek")))
	if foe.hp > 0.0 and sole != "":
		for i in (scent_force if hit.src == "el" else int(hit.get("soak", 1))):
			if foe.hp > 0.0:
				_soak(foe, sole, amount, hit.src)


## Şanslı vuruşun yanında gelenler.
func _lucky(foe: Dictionary, mine: bool) -> void:
	if not mine:
		return
	_seri = 2.0
	if foe.boss and gift("tornavida") > 0 and foe.screw <= 0.0:
		foe.screw = by("tornavida")
		crack(foe, 1)
	if "ikramiye" in duos and _due_in.get("ikramiye", 0.0) < clock:
		_due_in["ikramiye"] = clock + 1.6
		pay(1.0 + place, foe.x)
		heal(1.0)


func _ricochet(from: Dictionary, amount: float, count: int) -> void:
	var path: Array[float] = [from.x]
	for other in foes.duplicate():
		if count > 0 and other.hp > 0.0 and not is_same(other, from) and absf(other.x - from.x) < 90.0:
			count -= 1
			path.append(other.x)
			_wound(other, amount, "ziya")
	if path.size() > 1:
		happened.emit(&"ricochet", {"path": path})


## Üstünde herhangi bir dert var mı.
func sick(foe: Dictionary) -> bool:
	return foe.burn > 0.0 or foe.wet > 0.0 or foe.volt > 0 or foe.smell > 0


func _unguard(foe: Dictionary) -> void:
	if foe.guard:
		foe.guard = false
		happened.emit(&"unguard", {"x": foe.x})


## Boss kabuğundan parça koparır; bitince yedi saniye açık kalır ve her şey fazlasıyla işler.
func crack(boss: Dictionary, count: int) -> void:
	if boss.is_empty() or not boss.boss or boss.shell <= 0 or boss.hp <= 0.0 or count <= 0:
		return
	boss.shell = maxi(0, boss.shell - count)
	happened.emit(&"crack", {"x": boss.x, "left": boss.shell})
	if boss.shell > 0:
		return
	boss.open = OPEN
	boss.cast = {}
	boss.bubble = 0.0
	boss.trick = maxf(boss.trick, 2.0)
	boss.stun = maxf(boss.stun, 1.4)
	happened.emit(&"cracked", {"x": boss.x})
	_unsuck()


## Sersemleyen, ayıldıktan sonra bir süre yeniden sersemlemez.
func _daze(foe: Dictionary, time: float) -> void:
	_unguard(foe)
	if foe.awake > 0.0:
		return
	foe.stun = maxf(foe.stun, time)
	foe.awake = time + 2.0


func _wound(foe: Dictionary, amount: float, src: String, lucky := false) -> void:
	if foe.hp <= 0.0:
		return
	if foe.boss and src != "iade":
		amount *= SHUT if foe.shell > 0 else BARE
	tally[src] = tally.get(src, 0.0) + minf(amount, foe.hp)
	foe.hp -= amount
	foe.hurt = 0.12
	happened.emit(&"hit", {"x": foe.x, "amount": amount, "boss": foe.boss, "lane": foe.lane, "lucky": lucky})
	if foe.boss:
		_boss_hit(foe, amount)
	elif foe.elite == "dogurgan" and foe.hp > 0.0 and foe.hp < foe.max * foe.step / 5.0:
		foe.step = floori(foe.hp / foe.max * 5.0)
		for i in 2:
			spawn(CROWD[place][0], 1).x = foe.x + randf_range(-20.0, 20.0)
		happened.emit(&"birth", {"x": foe.x})
	if foe.hp <= 0.0:
		_dead(foe)


## Dert bulaşır; üstünde başkası varsa tepkime olur ve ikisi de silinir.
func _soak(foe: Dictionary, sole: String, amount: float, src: String) -> void:
	if foe.huy == "sabunlu":
		return
	if foe.again <= 0.0:
		for other in SOLE_ORDER:
			if other != sole and _has(foe, other):
				_react(foe, other + "+" + sole if SOLE_ORDER.find(other) < SOLE_ORDER.find(sole) else sole + "+" + other, amount, src)
				return
	_stain(foe, sole, amount)
	if sole == "cereyan" and foe.volt >= (2 if gift("sigorta") > 0 else 3):
		foe.volt = 0
		_daze(foe, 0.15 if foe.boss else 0.7)
		_wound(foe, amount * 0.8 * (1.0 + stat.dert / 100.0) * (1.0 + by("sigorta") / 100.0), src)


## Derdi tepkimesiz sürer.
func _stain(foe: Dictionary, sole: String, amount: float, times := 1) -> void:
	if foe.huy == "sabunlu" or times <= 0:
		return
	var ill: float = 1.0 + stat.dert / 100.0
	match sole:
		"kor":
			foe.burn = 3.0 * (2.0 if road.hava == "sicak" else 0.6 if road.hava == "yagmur" else 1.0)
			foe.heat = maxf(foe.get("heat", 0.0), amount * 0.28 * ill * (1.0 + by("harli") / 100.0))
		"camur":
			foe.wet = 3.0
		"cereyan":
			foe.volt += 1
			foe.volt_age = 3.0
		"koku":
			foe.smell = mini(int(maxf(8.0, by("esans"))), foe.smell + times * (2 if road.hava == "cop" else 1))
			foe.smell_age = 5.0
			foe.reek = maxf(foe.get("reek", 0.0), amount * 0.07 * ill)
			if gift("bayilt") > 0 and foe.smell >= int(by("bayilt")) and not foe.boss:
				_daze(foe, 1.2)


func _has(foe: Dictionary, sole: String) -> bool:
	return {"kor": foe.burn > 0.0, "camur": foe.wet > 0.0, "cereyan": foe.volt > 0, "koku": foe.smell > 0}[sole]


func _react(foe: Dictionary, key: String, amount: float, src: String) -> void:
	var smell: int = foe.smell
	var at: float = foe.x
	amount *= (1.0 + stat.dert / 100.0) * (1.0 + 0.12 * house("simya"))
	foe.burn = 0.0
	foe.wet = 0.0
	foe.volt = 0
	foe.smell = 0
	foe.again = 0.8
	note("react:" + key)
	happened.emit(&"react", {"x": at, "key": key})
	if foe.boss:
		crack(foe, 1)
	var around := func(reach: float, dmg: float) -> Array[Dictionary]:
		var list: Array[Dictionary] = []
		for other in foes.duplicate():
			if absf(other.x - at) < reach:
				_wound(other, dmg, src)
				if other.hp > 0.0:
					list.append(other)
		return list
	match key:
		"kor+camur":
			_daze(foe, 0.3 if foe.boss else 1.6)
			foe.weak = true
			if "tugla" in duos:
				for other in foes:
					if absf(other.x - at) < 60.0:
						other.weak = true
						_daze(other, 0.2 if other.boss else 1.2)
		"kor+cereyan":
			for other: Dictionary in around.call(96.0 if "yangin" in duos else 48.0, amount * 1.3):
				if "yangin" in duos:
					_stain(other, "kor", amount)
		"kor+koku":
			for other: Dictionary in around.call(70.0, amount * (0.9 + 0.35 * smell)):
				if "gaz" in duos and not is_same(other, foe):
					_stain(other, "koku", amount, 2)
		"camur+cereyan":
			var wide := "islak" in duos
			for other in foes.duplicate():
				if is_same(other, foe) or wide or (other.wet > 0.0 and absf(other.x - at) < 180.0):
					_daze(other, 0.1 if other.boss else 0.8)
					_wound(other, amount * (2.1 if wide else 1.4), src)
		"camur+koku":
			var big := 2.0 if "fosep" in duos else 1.0
			_pool(at, 34.0 * big, 3.0 * big, {"dmg": amount * 0.4, "sole": "", "src": src, "stun": 0.0, "knock": 0.0})
		"cereyan+koku":
			if foe.boss:
				_wound(foe, amount * 1.5, src)
			else:
				foe.flee = 1.6
				for other: Dictionary in around.call(60.0 if "baygin" in duos else 26.0, amount * 0.8):
					if "baygin" in duos and not other.boss:
						other.flee = 1.4
	if gift("sayi") > 0:
		_reacts += 1
		if _reacts >= int(by("sayi")):
			_reacts = 0
			happened.emit(&"number", {"n": randi_range(1, 99)})
			for other in foes.duplicate():
				_wound(other, might() * 4.0 * boost("tombala"), "tombala")
	# ÇİFT KUPON: aynı tepkime bir kez daha.
	if not _twice and randf() * 100.0 < by("kupon") and foe.hp > 0.0:
		_twice = true
		foe.smell = smell
		_react(foe, key, amount, src)
		_twice = false


func _dead(foe: Dictionary) -> void:
	# İade hem balonu hem canı bitirebilir: kimse iki kez ölmez.
	if foe.has("dead"):
		return
	foe.dead = true
	kills += 1
	for i in foes.size():
		if is_same(foes[i], foe):
			foes.remove_at(i)
			break
	var row := FOES[foe.kind]
	xp += row.xp * (6 if foe.elite != "" else 1)
	if mad <= 0.0:
		rage = minf(1.0, rage + (0.018 if the_boss().is_empty() else 0.05))
	happened.emit(&"dead", {"x": foe.x, "kind": foe.kind, "lane": foe.lane, "elite": foe.elite})
	if foe.smell > 0:
		for other in foes:
			if absf(other.x - foe.x) < 46.0 * maxf(1.0, by("bulasik")) and other.huy != "sabunlu":
				other.smell = mini(int(maxf(8.0, by("esans"))), other.smell + foe.smell)
				other.smell_age = 4.0
				other.reek = maxf(other.get("reek", 0.0), foe.get("reek", 0.0))
	if foe.burn > 0.0 and gift("merdiven") > 0:
		var left := int(by("merdiven"))
		for other in foes:
			if left > 0 and other.burn <= 0.0 and other.huy != "sabunlu" and absf(other.x - foe.x) < 110.0:
				left -= 1
				other.burn = 3.0
				other.heat = maxf(other.get("heat", 0.0), foe.get("heat", 0.0))
	if foe.cut > 0.0 and gift("tahlil") > 0:
		heal(by("tahlil"))
	match foe.huy:
		"bolunen":
			if not foe.kin and foe.elite == "" and foes.size() < CAP:
				for side: float in [-1.0, 1.0]:
					var kid := spawn(foe.kind, 1)
					kid.merge({"x": foe.x + 14.0 * side, "kin": true, "huy": "", "guard": false, "hp": foe.max * 0.35, "max": foe.max * 0.35, "wait": 0.8}, true)
				happened.emit(&"split", {"x": foe.x})
		"gazli":
			happened.emit(&"fart", {"x": foe.x})
			for other in foes.duplicate():
				if absf(other.x - foe.x) < 40.0:
					_wound(other, foe.max * 0.4 * (0.05 if other.boss else 1.0), "gaz")
			if gap(foe) < 24.0:
				struck(maxf(2.0, row.hit) * SHARP[place] * 0.6)
	_leech += stat.emme / 10.0 + (0.1 if "sicak" in relics else 0.0)
	if _leech >= 1.0:
		heal(floorf(_leech))
		_leech -= floorf(_leech)
	if foe.kind == "bomba":
		happened.emit(&"blast", {"x": foe.x})
		if gap(foe) < 16.0:
			struck(FOES.bomba.hit * SHARP[place])
		for other in foes.duplicate():
			if absf(other.x - foe.x) < 58.0:
				_wound(other, foe.max * (1.6 if not other.boss else 4.0), "bomba")
	if foe.boss:
		_fallen(foe)
		return
	if foe.elite != "":
		drop(2)
		pay(5.0 + 3.0 * place, foe.x)
	elif foe.kind == "hirsiz":
		pay(3.0 + 2.0 * place + foe.loot * 2.0, foe.x)
	elif foe.kind == "kutu":
		pay(4.0 + 3.0 * place, foe.x)
		drop(1)
	elif randf() < 0.025 + 0.012 * row.xp + (0.12 if chaos == "dugun" else 0.0):
		pay(1.0 + 0.5 * place, foe.x)
	_loot_in -= 1
	if _loot_in <= 0:
		_loot_in = randi_range(48, 70)
		drop(0, foe.x)


func pay(amount: float, at: float) -> void:
	var got := maxi(1, roundi(amount * (1.0 + 0.15 * house("ip")) * (1.0 + 0.15 * climb) * (2.0 if road.prize == "bagcik" else 1.0)))
	laces += got
	happened.emit(&"pay", {"amount": got, "x": at})


func heal(amount: float) -> void:
	if state == "son":
		return
	var before := hp
	hp = minf(most_hp, hp + amount)
	if gift("fazla") > 0:
		shield = minf(most_hp * by("fazla") / 100.0, shield + (before + amount - hp) * 0.6)
	if hp > before:
		happened.emit(&"heal", {"amount": hp - before})


## Kahraman darbe yer. true: darbe değdi.
func struck(amount: float) -> bool:
	if mad > 0.0 or drift > 0.0 or state != "yol":
		return false
	var held := ""
	if gate:
		gate = false
		held = "KAPI"
	elif stomp > 0.0:
		held = "TEPİN"
	elif lv("deri") >= 3 and _shell <= 0.0:
		_shell = 6.0
		held = "KABUK"
	elif worn.has("el") and worn.el.id == "semsiye" and worn.el.plus >= PLUS and _guard <= 0.0:
		_guard = 5.0
		held = "ŞEMSİYE"
	if held != "":
		happened.emit(&"blocked", {"how": held})
		_held()
		return false
	var loss := maxf(amount * 0.3, amount - stat.zirh)
	if spell("battaniye") and hp < most_hp * 0.4:
		loss *= 0.5
	var soaked := minf(shield, loss)
	shield -= soaked
	loss -= soaked
	hp -= loss
	pain[place] += loss
	happened.emit(&"struck", {"amount": loss})
	if gift("kisa") > 0 and _due_in.get("kisa", 0.0) < clock:
		_due_in["kisa"] = clock + 0.7
		_chain(4, 80.0, _hit(by("kisa"), "voltan", "cereyan"))
	if spell("tencere") and _due_in.get("tencere", 0.0) < clock:
		_due_in["tencere"] = clock + 3.0
		happened.emit(&"gong", {})
		_area(x, 84.0, _hit(0.8, "tencere", "", 0.9))
	if lv("kirpi") > 0 and shots.size() < 50:
		quills(2 * lv("kirpi"), 0.5, lv("kirpi") >= 3)
	if hp > 0.0:
		return true
	if lv("kalp") >= 3 and not spare:
		spare = true
		_rise("kalp")
	elif gift("tabut") > 0 and not _coffin:
		_coffin = true
		_rise("tabut")
		for foe in foes:
			foe.cut = 4.0
			foe.bleed = maxf(foe.bleed, might())
	elif backup > 0:
		if backup == 1 and organs.size() > 1:
			organs.erase(organs.pick_random())
		backup = 0
		_rise("baki")
	else:
		_over(false)
	return true


## Tutulan darbenin ortak işleri.
func _held() -> void:
	if "kanbagi" in duos:
		heal(6.0)
		for foe in foes:
			if gap(foe) < 90.0:
				foe.cut = 4.0
				foe.bleed = maxf(foe.bleed, might() * 0.6)
	if "cit" in duos:
		_chain(12, 110.0, _hit(1.6, "voltan", "cereyan"))


func _rise(how: String) -> void:
	_sum()
	hp = most_hp * 0.5
	gulp = 0.0
	_area(x, 160.0, _hit(4.0, "kalp", "", 1.2, 60.0))
	happened.emit(&"rise", {"how": how})


# ---------------------------------------------------------------- düşman

func _foe(foe: Dictionary, delta: float) -> void:
	var row := FOES[foe.kind]
	foe.age += delta
	foe.hurt = maxf(0.0, foe.hurt - delta)
	foe.act = maxf(0.0, foe.act - delta)
	foe.again = maxf(0.0, foe.again - delta)
	foe.cut = maxf(0.0, foe.cut - delta)
	if foe.wet > 0.0:
		foe.wet -= delta
		if foe.wet <= 0.0:
			foe.wet = 0.0
			if gift("kuru") > 0 and not foe.boss:
				_daze(foe, by("kuru"))
	if foe.boss:
		foe.crack_in = maxf(0.0, foe.crack_in - delta)
		foe.gnaw -= delta
		foe.screw = maxf(0.0, foe.screw - delta)
		if foe.open > 0.0:
			foe.open -= delta
			if foe.open <= 0.0:
				foe.open = 0.0
				foe.shell = foe.shell_max
				happened.emit(&"shell", {"x": foe.x})
	foe.root = maxf(0.0, foe.root - delta)
	foe.awake = maxf(0.0, foe.awake - delta)
	foe.volt_age -= delta
	foe.smell_age -= delta
	if foe.volt_age <= 0.0:
		foe.volt = 0
	if foe.smell_age <= 0.0:
		foe.smell = 0
	foe.drip = foe.get("drip", 0.5) - delta
	if foe.drip <= 0.0 and (foe.burn > 0.0 or foe.smell > 0 or foe.cut > 0.0):
		foe.drip = 0.5
		if foe.burn > 0.0:
			_wound(foe, foe.get("heat", 0.0), "kor")
		if foe.smell > 0:
			_wound(foe, foe.smell * foe.get("reek", 0.0), "koku")
		if foe.cut > 0.0:
			_wound(foe, foe.bleed * 0.5, "vampir")
		if foe.hp <= 0.0 or state != "yol":
			return
	if foe.huy == "hemsire":
		foe.care -= delta
		if foe.care <= 0.0:
			foe.care = 1.2
			for other in foes:
				if not other.boss and not is_same(other, foe) and absf(other.x - foe.x) < 90.0 and other.hp < other.max:
					other.hp = minf(other.max, other.hp + other.max * (0.04 if other.elite != "" else 0.16))
					happened.emit(&"nurse", {"x": other.x, "from": foe.x})
	foe.burn = maxf(0.0, foe.burn - delta)
	if absf(foe.slide) > 0.5:
		var move: float = foe.slide * minf(1.0, delta * 7.0)
		foe.slide -= move
		foe.x += move
	if foe.stun > 0.0:
		foe.stun -= delta
		return
	if chaos == "izin" and not foe.boss:
		# Havada: yalnız sürüklenir.
		foe.x += 9.0 * sin(foe.age * 1.7 + foe.seat) * delta
		return
	var pace: float = row.speed * (0.5 if foe.wet > 0.0 else 1.0) * (1.25 if rush > 0.0 or chaos == "karanlik" else 0.8 if chaos == "dugun" else 1.0) * (1.15 if road.hava in ["sicak", "ruzgar"] else 1.0)
	var furious: bool = foe.huy == "ofkeli" and foe.hp < foe.max * 0.5
	if furious:
		pace *= 1.8
	if foe.burn > 0.0 and gift("atesli") > 0 and not foe.boss:
		pace *= 1.3
	if spell("vantilator") and gap(foe) < 90.0 and not foe.boss:
		pace *= 0.6
	if not foe.boss and foe.elite == "" and foes.any(func(other: Dictionary) -> bool: return other.elite == "bagirgan" and absf(other.x - foe.x) < 130.0):
		pace *= 1.6
	if foe.kind == "kutu" and foe.age > 8.0:
		foe.flee = 1.0
		if gap(foe) > 340.0:
			foes.erase(foe)
			return
	if foe.kind == "hirsiz" and foe.flee > 0.0 and gap(foe) > 330.0:
		foes.erase(foe)
		happened.emit(&"robbed", {"amount": foe.loot, "x": foe.x})
		return
	if foe.flee > 0.0:
		foe.flee -= delta
		foe.x += pace * 1.6 * delta * (1.0 if foe.x > x else -1.0)
		return
	if row.has("fly"):
		if absf(foe.x - x - foe.over) > 6.0:
			foe.x = move_toward(foe.x, x + foe.over, pace * delta)
			return
	else:
		var seat: float = 34.0 if foe.boss else 70.0 if foe.kind == "kutu" else 3.0 + foe.seat
		if gap(foe) > seat:
			foe.x += pace * delta * (-1.0 if foe.x > x else 1.0)
			if foe.boss and gap(foe) < 220.0:
				_tricks(foe, delta)
			return
		if foe.boss and gap(foe) < 20.0:
			foe.x += 60.0 * delta
	if gift("silindi") > 0 and not foe.slip and not foe.boss:
		foe.slip = true
		if randf() * 100.0 < by("silindi"):
			happened.emit(&"slip", {"x": foe.x})
			_daze(foe, 1.5)
			return
	if foe.kind == "hirsiz":
		# Bağcığı kapar kaçar; yakalayan iki katını alır.
		foe.loot = mini(laces, 4 + 3 * place)
		laces -= foe.loot
		foe.flee = 99.0
		happened.emit(&"theft", {"amount": foe.loot, "x": foe.x})
		return
	foe.wait -= delta
	if foe.wait <= 0.0 and row.hit > 0.0 and gulp <= 0.0:
		foe.wait = row.every
		foe.act = 0.3
		if foe.kind == "bomba":
			_wound(foe, foe.hp + 1.0, "bomba")
			return
		var amount: float = row.hit * SHARP[place] * (2.2 if foe.elite != "" else 1.0) * (0.7 if foe.smell > 0 and lv("koltuk") >= 3 else 1.0) * (1.8 if furious else 1.0) * (1.25 if climb >= 5 else 1.0)
		if foe.wet > 0.0:
			amount *= 1.0 - by("banyo") / 100.0
		if struck(amount):
			if "ayna" in relics:
				_wound(foe, foe.max * (0.004 if foe.boss else 0.5), "ayna")
			if gift("paspas") > 0:
				_wound(foe, might() * by("paspas") * boost("husnu"), "husnu")
			if foe.hp <= 0.0:
				return
	if foe.boss and state == "yol":
		_tricks(foe, delta)


# ---------------------------------------------------------------- Boss: hazırlar, vurur; son anda BAĞIR gelirse kendi ağzına yer

func _tricks(boss: Dictionary, delta: float) -> void:
	if boss.mad > 0.0:
		# SOL TEK de ucube oldu, SÜPÜRGE turboya taktı: süresi dolana ya da UCUBE ANI gelene kadar durmadan vurur.
		boss.mad -= delta
		boss.trick -= delta
		if boss.trick <= 0.0:
			boss.trick = 0.7
			boss.act = 0.3
			happened.emit(&"cast_done", {"kind": boss.wild})
			struck(CASTS[boss.wild].hit * SHARP[place])
		return
	if not boss.stolen.is_empty() and boss.stolen_hp <= 0.0:
		_spit(boss)
	if boss.cast.is_empty():
		boss.trick -= delta
		if boss.trick > 0.0 or gulp > 0.0:
			return
		var list: Array = FOES[boss.kind].tricks[boss.form]
		var kind: String = list[boss.turn % list.size()]
		boss.turn += 1
		if (kind == "cal" and (not worn.has("el") or not boss.stolen.is_empty())) or (kind in ["taklit", "bagla"] and organs.is_empty()) \
				or (kind == "siyir" and _loose().is_empty()) or (kind == "vakum" and (gifts.is_empty() or sucked != "")):
			kind = {"cal": "balon", "taklit": "dus", "bagla": "kirbac", "siyir": "uzat", "vakum": "hortum"}[kind]
		_cast(boss, kind, int(CASTS[kind].get("times", 1)))
		return
	boss.cast.wait -= delta
	if boss.cast.get("fake", false) and boss.cast.wait <= PERFECT + 0.1:
		# ÇEKECEK numara yapar: çubuk yeşile girecekken bir kez geri kaçar.
		boss.cast.fake = false
		boss.cast.wait = boss.cast.max * 0.8
		happened.emit(&"feint", {"x": boss.x})
	if boss.cast.wait > 0.0:
		return
	var kind: String = boss.cast.kind
	var left: int = boss.cast.left - 1
	boss.cast = {}
	# Beklettikçe sabrı taşar.
	boss.trick = [2.6, 2.0, 1.3][boss.form] * clampf(1.0 - (clock - boss.born - 60.0) / 80.0, 0.25, 1.0)
	boss.act = 0.35
	happened.emit(&"cast_done", {"kind": kind})
	_land(boss, kind)
	if left > 0 and state == "yol" and boss.hp > 0.0:
		_cast(boss, kind, left)


func _cast(boss: Dictionary, kind: String, left: int) -> void:
	var time: float = CASTS[kind].time * (0.85 if boss.form == 2 else 1.0) * (0.8 if climb >= 7 else 1.0)
	boss.cast = {"kind": kind, "wait": time, "max": time, "left": left}
	if kind == "uzat" and boss.form > 0:
		boss.cast.fake = true
	if kind == "balon":
		boss.bubble = boss.max * 0.03
	elif kind == "taklit":
		boss.copy = organs.pick_random().id
	happened.emit(&"cast", {"kind": kind, "x": boss.x})


func _land(boss: Dictionary, kind: String) -> void:
	var amount: float = CASTS[kind].hit * SHARP[place] * (1.25 if climb >= 5 else 1.0)
	match kind:
		"bagla":
			var free := organs.filter(func(organ: Dictionary) -> bool: return organ.tied <= 0.0)
			free.shuffle()
			for organ: Dictionary in free.slice(0, 1 + int(boss.form > 0)):
				organ.tied = 6.0
				happened.emit(&"tied", {"id": organ.id})
		"yapis":
			glue = 4.0
		"cal":
			boss.stolen = worn.el
			boss.stolen_hp = boss.max * 0.03
			worn.erase("el")
			_sum()
			happened.emit(&"stolen", {"id": boss.stolen.id})
		"yut":
			gulp = 3.0
			happened.emit(&"gulp", {})
		"suru":
			for i in 8:
				spawn(CROWD[place][i % 5], 1 if i % 2 == 0 else -1)
			return
		"delir", "turbo":
			boss.mad = 4.5
			boss.wild = kind
			boss.trick = 0.4
			return
		"siyir":
			var slot: String = _loose().pick_random() if not _loose().is_empty() else ""
			if slot != "":
				if shelf.size() >= SHELF:
					eat(0)
				var item: Dictionary = worn[slot]
				worn.erase(slot)
				shelf.append(item)
				_sum()
				happened.emit(&"peeled", {"id": item.id})
		"kasik":
			for foe in foes:
				if not foe.boss and gap(foe) < 320.0:
					foe.x = x + randf_range(14.0, 46.0) * (1.0 if foe.x > x else -1.0)
					foe.wait = minf(foe.wait, 0.4)
			happened.emit(&"scoop", {})
		"kopuk":
			for foe in foes:
				if foe.boss or foe.huy == "":
					foe.burn = 0.0
					foe.wet = 0.0
					foe.volt = 0
					foe.smell = 0
				if not foe.boss and foe.huy == "":
					_give_huy(foe, "sabunlu")
			happened.emit(&"foam", {"x": boss.x})
		"coraplar":
			var near := foes.filter(func(foe: Dictionary) -> bool: return not foe.boss and foe.elite == "" and foe.kind not in ["kutu", "hirsiz"] and foe.hp > 0.0 and absf(foe.x - boss.x) < 150.0)
			var bombs := near.filter(func(foe: Dictionary) -> bool: return foe.kind == "bomba")
			var eaten := near.slice(0, 6)
			for foe: Dictionary in eaten + bombs:
				foes.erase(foe)
			if eaten.is_empty() or not bombs.is_empty():
				# Yanında kimse yoksa aç kalır, kendi kabuğunu ısırır. Bombayı yuttuysa ağzında patlar.
				boss.stun = 1.4
				happened.emit(&"starved" if eaten.is_empty() else &"choked", {"x": boss.x})
				crack(boss, 2 if eaten.is_empty() else 3)
				return
			boss.hp = maxf(boss.hp, minf(boss.max * [1.0, 0.64, 0.28][boss.form], boss.hp + boss.max * 0.012 * eaten.size()))
			happened.emit(&"socks", {"count": eaten.size(), "x": boss.x})
		"zipla":
			boss.x = x + 30.0
		"vakum":
			var best_of := ""
			for id in W4Bilgi.PATRON_ORDER:
				if trust(id) > 0 and (best_of == "" or trust(id) > trust(best_of)):
					best_of = id
			if best_of != "":
				sucked = best_of
				sucked_in = 9.0
				gate = false
				_sum()
				happened.emit(&"sucked", {"id": best_of})
		"torba":
			dust = 4.5
			for i in 7:
				spawn(CROWD[place][i % 5], 1 if i % 2 == 0 else -1).x = x + randf_range(60.0, 150.0) * (1.0 if i % 2 == 0 else -1.0)
			happened.emit(&"dusty", {})
		"balon":
			boss.bubble = 0.0
	struck(amount)


## Üstünden sıyrılabilecek eşya yerleri; silahı kimse sıyıramaz.
func _loose() -> Array:
	return worn.keys().filter(func(slot: String) -> bool: return slot != "el")


## Midesindeyken: üç kez çiğner. BAĞIR hemen tükürtür.
func _inside(delta: float) -> void:
	var before := gulp
	gulp = maxf(0.0, gulp - delta)
	if ceilf(before) != ceilf(gulp):
		struck(6.0 * SHARP[place])
		happened.emit(&"chew", {})
	if gulp <= 0.0 and state == "yol":
		happened.emit(&"spat", {"own": false})


func _spit(boss: Dictionary) -> void:
	if not worn.has("el"):
		worn.el = boss.stolen
	else:
		shelf.append(boss.stolen)
	boss.stolen = {}
	_sum()
	happened.emit(&"spit", {})


func _boss_hit(boss: Dictionary, amount: float) -> void:
	if boss.hp <= 0.0:
		return
	if boss.bubble > 0.0:
		boss.bubble -= amount
		if boss.bubble <= 0.0:
			# Balon ağzında patladı.
			boss.cast = {}
			boss.bubble = 0.0
			boss.trick = 2.6
			boss.stun = 1.6
			happened.emit(&"returned", {"kind": "balon", "x": boss.x})
			crack(boss, 2)
			_wound(boss, boss.max * 0.02, "iade")
			return
	if not boss.stolen.is_empty():
		boss.stolen_hp -= amount
	var form := 2 if boss.hp < boss.max * 0.28 else 1 if boss.hp < boss.max * 0.64 else 0
	if form > boss.form:
		boss.form = form
		boss.turn = 0
		boss.cast = {}
		boss.bubble = 0.0
		boss.trick = 1.0
		happened.emit(&"form", {"kind": boss.kind, "form": form})


func _fallen(boss: Dictionary) -> void:
	_marks.append("bitti")
	if not boss.stolen.is_empty():
		_spit(boss)
	for organ in organs:
		organ.tied = 0.0
	glue = 0.0
	gulp = 0.0
	dust = 0.0
	_unsuck()
	note("boss:" + boss.kind)
	for foe in foes.duplicate():
		_wound(foe, foe.hp + 1.0, "iade")
	pay(22.0 + 20.0 * place, boss.x)
	best = maxi(best, place + 1)
	happened.emit(&"fallen", {"kind": boss.kind})
	if place == 2:
		_over(true)
		return
	var item := roll(2 + int(randf() < 0.3))
	item.tier = place + 1
	drop(0, boss.x, item)
	store()
	_offer_relics()


## Tek hamle. Ucubelik doluysa UCUBE ANI, değilse BAĞIR: iter, sersemletir, Boss'un vuruşunu son anda geri yollar.
func shout() -> bool:
	if state != "yol":
		return false
	var boss := the_boss()
	if rage >= 1.0:
		rage = 0.0
		mad = MAD + (4.0 if "volan" in relics else 0.0)
		glue = 0.0
		if gulp > 0.0:
			_burst_out(boss)
		for organ in organs:
			organ.tied = 0.0
			organ.wait = minf(organ.wait, 0.1)
		_area(x, 190.0, _hit(2.5, "bagir", "", 1.0, 70.0))
		happened.emit(&"mad", {"time": mad})
		if not boss.is_empty() and boss.hp > 0.0:
			if not boss.cast.is_empty() or boss.mad > 0.0:
				_give_back(boss)
			else:
				crack(boss, 2)
		return true
	if yell > 0.0:
		return false
	yell = YELL
	happened.emit(&"yell", {})
	if gulp > 0.0:
		_burst_out(boss)
		return true
	var reach := 130.0 * (1.9 if spell("huni") else 1.0)
	match hero:
		"bot":
			_area(x, reach, _hit(1.8, "bagir", "", 1.1, 20.0))
			stomp = 2.2
		"topuklu":
			_area(x, reach, _hit(0.8, "bagir", "", 0.4, 36.0))
			scream = 3.0
		"terlik":
			_area(x, reach, _hit(0.6, "bagir", "", 0.5, 30.0))
			for organ in organs:
				organ.tied = 0.0
				organ.wait = 0.0
		"paten":
			_area(x, 70.0, _hit(0.8, "bagir", "", 0.5, 40.0))
			drift = 0.55
		_:
			_area(x, reach, _hit(1.0, "bagir", "", 0.7, 46.0))
	if not boss.is_empty() and boss.hp > 0.0 and not boss.cast.is_empty():
		if boss.cast.wait <= PERFECT:
			_give_back(boss)
		else:
			happened.emit(&"early", {"x": boss.x})
			crack(boss, int(by("disari")))
	return true


func _burst_out(boss: Dictionary) -> void:
	gulp = 0.0
	happened.emit(&"spat", {"own": true})
	if not boss.is_empty():
		boss.stun = 1.4
		crack(boss, 2)
		_wound(boss, boss.max * 0.02, "iade")


func _give_back(boss: Dictionary) -> void:
	var kind: String = boss.cast.kind if not boss.cast.is_empty() else "delir"
	boss.cast = {}
	boss.bubble = 0.0
	boss.mad = 0.0
	boss.trick = 1.6
	boss.stun = 1.3
	_unsuck()
	yell = minf(yell, 3.0)
	happened.emit(&"returned", {"kind": kind, "x": boss.x})
	crack(boss, 2 if kind != "delir" else 4)
	_wound(boss, boss.max * (0.015 if kind != "delir" else 0.04), "iade")


# ---------------------------------------------------------------- eşya: düşer, rafa çıkar, giyilir ya da yenir

## Yeni eşya: tür, nadirlik ve güçler. Elindeki silahın eşi daha sık düşer.
func roll(least := 0, id := "") -> Dictionary:
	if id == "":
		var slot: String = "el" if randf() < 0.4 else SLOTS[randi_range(1, 4)]
		var kinds := ITEM_ORDER.filter(func(one: String) -> bool: return ITEMS[one].slot == slot)
		id = worn.el.id if slot == "el" and worn.has("el") and randf() < 0.3 else kinds.pick_random()
	var luck: float = randf() - 0.05 * house("vitrin") - (0.12 if road.prize == "esya" else 0.0)
	var rar := maxi(least, 3 if luck < 0.03 else 2 if luck < 0.14 else 1 if luck < 0.45 else 0)
	var item := {"id": id, "rar": mini(3, rar), "tier": place, "plus": 0, "stats": {}, "curse": false}
	var keys: Array = STATS.keys()
	keys.shuffle()
	var main: String = ITEMS[id].get("stat", "")
	if main != "":
		item.stats[main] = randf_range(0.9, 1.15) * (1.0 + 0.45 * item.rar)
	for key: String in keys.slice(0, item.rar):
		item.stats[key] = item.stats.get(key, 0.0) + randf_range(0.35, 0.6)
	return item


## Eşyanın verdiği güçler (yer ve + ile büyür).
static func gives(item: Dictionary) -> Dictionary:
	var out := {}
	for key: String in item.stats:
		out[key] = snappedf(item.stats[key] * STATS[key].base * (1.0 + 0.4 * item.tier) * (1.0 + 0.12 * item.plus), 0.1)
	return out


## Bu koşuda yarayı kim açıyor: silah, organ ve dert payları (toplamı 1).
func split() -> Dictionary:
	var sum := {"vurus": 1.0, "organ": 1.0, "dert": 1.0}
	for src: String in tally:
		sum["vurus" if src in HANDS else "organ" if ORGANS.has(src) or FUSED.has(src) else "dert"] += tally[src]
	var all: float = sum.vurus + sum.organ + sum.dert
	return {"vurus": sum.vurus / all, "organ": sum.organ / all, "dert": sum.dert / all}


## Eşyanın değeri paylara göre yazılır.
func taste() -> Dictionary:
	var mine := split()
	for key: String in mine:
		mine[key] = 0.4 + 1.8 * mine[key]
	return mine


## Bu dert bedeninde, silahında ya da taban kokusunda var mı.
func carries(sole: String) -> bool:
	return scent == sole or (worn.has("el") and sole in W4Bilgi.CARRIES.get(worn.el.id, [])) or organs.any(func(organ: Dictionary) -> bool: return sole in W4Bilgi.CARRIES.get(organ.id, []))


## Tek sayılık kıyas: rafta bu yazar. Sana göredir: organla vuran için silah eşyası az eder.
func worth(item: Dictionary) -> int:
	if item.is_empty():
		return 0
	var sum := 0.0
	var given := gives(item)
	var mine := taste()
	for key: String in given:
		sum += given[key] * STATS[key].worth * mine.get(key, 1.0)
	if ITEMS[item.id].slot == "el":
		sum += 30.0 * _arm(item) * (0.5 + 0.5 * mine.vurus)
	elif int(item.rar) >= 3:
		sum += 25.0
	return roundi(sum)


static func item_name(item: Dictionary) -> String:
	var row := ITEMS[item.id]
	return (row.evo if row.has("evo") and item.plus >= PLUS else row.name) + (" +%d" % item.plus if item.plus > 0 else "")


func same(item: Dictionary) -> bool:
	var slot: String = ITEMS[item.id].slot
	return worn.has(slot) and worn[slot].id == item.id


func drop(least: int, at := NAN, item := {}) -> void:
	if item.is_empty():
		item = roll(least)
	var slot: String = ITEMS[item.id].slot
	happened.emit(&"drop", {"item": item, "x": x if is_nan(at) else at})
	# Raf çöplüğe dönmesin: işe yaramayan hiç rafa çıkmaz, hemen yenir.
	if worn.has(slot) and not same(item) and worth(item) <= worth(worn[slot]) and item.rar < 3 and (slot != "el" or worth(item) < worth(worn[slot]) * 0.75):
		_eat(item)
		return
	shelf.append(item)
	if shelf.size() > SHELF:
		_eat(shelf.pop_front())


func _eat(item: Dictionary) -> void:
	xp += 1.0 + item.rar
	pay(1.0 + int(item.rar > 1), x)
	happened.emit(&"ate", {"item": item})


## Raftan giyer. Aynısını giyiyorsan ikisi yapışır, giydiğin +1 olur.
func wear(at: int) -> bool:
	if at < 0 or at >= shelf.size():
		return false
	var item := shelf[at]
	var slot: String = ITEMS[item.id].slot
	if same(item):
		shelf.remove_at(at)
		var mine: Dictionary = worn[slot]
		if item.rar > mine.rar or item.tier > mine.tier:
			# Yenisi daha iyiyse gövde odur, eskinin artıları ona geçer.
			item.plus = maxi(item.plus, mine.plus)
			item.curse = item.curse or mine.curse
			worn[slot] = item
			mine = item
		temper(slot, 1)
		return true
	if worn.has(slot) and worn[slot].curse:
		happened.emit(&"cursed", {"slot": slot})
		return false
	shelf.remove_at(at)
	if worn.has(slot):
		_eat(worn[slot])
	worn[slot] = item
	if WEAPONS.has(item.id):
		note("wpn:" + item.id)
	elif int(item.rar) >= 3:
		note("spell:" + item.id)
	_sum()
	happened.emit(&"worn", {"item": item, "slot": slot})
	return true


func temper(slot: String, count: int) -> void:
	if not worn.has(slot):
		return
	var item: Dictionary = worn[slot]
	var before: int = item.plus
	item.plus += count
	_sum()
	happened.emit(&"plus", {"item": item, "slot": slot})
	if WEAPONS.has(item.id) and before < PLUS and item.plus >= PLUS:
		note("wevo:" + item.id)
		happened.emit(&"weapon_evolved", {"item": item})


func eat(at: int) -> void:
	if at >= 0 and at < shelf.size():
		_eat(shelf.pop_at(at))


# ---------------------------------------------------------------- kart

func fusable(id: String) -> bool:
	return FUSED[id].from.all(func(one: String) -> bool: return lv(one) >= 3)


func _offer(count := 3) -> void:
	offer = []
	guest = ""
	for id in FUSE_ORDER:
		if fusable(id) and offer.size() < 2:
			offer.append({"type": "fuse", "id": id, "lv": 1})
	var grown: Array[Dictionary] = []
	var fresh: Array[Dictionary] = []
	var gone: Array[String] = []
	for organ in organs:
		if FUSED.has(organ.id):
			gone.append_array(FUSED[organ.id].from)
		elif organ.lv < 3:
			grown.append({"type": "organ", "id": organ.id, "lv": organ.lv + 1})
	if organs.size() < room():
		for id in ORDER:
			if lv(id) == 0 and id not in gone:
				fresh.append({"type": "organ", "id": id, "lv": 1})
	grown.shuffle()
	fresh.shuffle()
	# İlk kart her zaman saldıran bir organ getirsin.
	if organs.is_empty():
		fresh = fresh.filter(func(card: Dictionary) -> bool: return card.id in ["goz", "agiz", "kuyruk", "mide", "anten", "yumurta", "dil", "burun"])
	while offer.size() < count and grown.size() + fresh.size() > 0:
		var from: Array[Dictionary] = grown if fresh.is_empty() or (not grown.is_empty() and randf() < 0.55) else fresh
		offer.append(from.pop_back())
	var plain: Array = TALENTS.keys()
	plain.shuffle()
	while offer.size() < count:
		offer.append({"type": "yag", "id": plain.pop_back(), "lv": 1})
	state = "sec"
	happened.emit(&"offer", {"birth": false})


func _offer_relics() -> void:
	offer = []
	guest = ""
	var left := RELIC_ORDER.filter(func(id: String) -> bool: return id not in relics)
	left.shuffle()
	for id: String in left.slice(0, 3):
		offer.append({"type": "relic", "id": id, "lv": 1})
	state = "sec"
	happened.emit(&"offer", {"relic": true})


## Bu organ bedendekilerden biriyle kaynaşabiliyorsa öbürünün adı.
func partner(id: String) -> String:
	for key in FUSE_ORDER:
		var from: Array = FUSED[key].from
		if id in from:
			var other: String = from[1 - from.find(id)]
			if lv(other) > 0:
				return other
	return ""


func take(card: Dictionary) -> void:
	if state != "sec":
		return
	state = "yol"
	offer = []
	guest = ""
	match card.type:
		"organ":
			_raise(card.id)
		"fuse":
			var from: Array = FUSED[card.id].from
			organs = organs.filter(func(organ: Dictionary) -> bool: return organ.id not in from)
			organs.append({"id": card.id, "lv": 3, "wait": 0.5, "tied": 0.0, "pulse": 0.0})
			note("fuse:" + card.id)
			_grown()
			happened.emit(&"fuse", {"id": card.id})
		"yag":
			_plus(TALENT_GIVES[card.id][0], TALENT_GIVES[card.id][1])
			_sum()
			happened.emit(&"talent", {"id": card.id})
		"gift":
			_accept(card.id)
		"duo":
			duos.append(card.id)
			note("duo:" + card.id)
			happened.emit(&"duo", {"id": card.id})
		"relic":
			relics.append(card.id)
			note("relic:" + card.id)
			happened.emit(&"relic", {"id": card.id})
			place += 1
			_sum()
			heal(most_hp * (0.6 if climb < 6 else 0.25))
			_fork()


func _plus(key: String, amount: float) -> void:
	bonus[key] = bonus.get(key, 0.0) + amount


func reroll() -> bool:
	if state != "sec" or rerolls <= 0 or offer.any(func(card: Dictionary) -> bool: return card.type == "relic"):
		return false
	rerolls -= 1
	if guest != "":
		_visit(guest)
	else:
		_offer()
	return true


func skip() -> void:
	if state == "sec" and not offer.any(func(card: Dictionary) -> bool: return card.type == "relic"):
		state = "yol"
		offer = []
		pay(5.0 + 3.0 * place, x)


## Organ çıkarır ya da büyütür. Yer yoksa false.
func _raise(id: String) -> bool:
	for organ in organs:
		if organ.id == id:
			if organ.lv >= 3:
				return false
			organ.lv += 1
			_grown()
			if organ.lv == 3:
				note("evo:" + id)
				happened.emit(&"evolve", {"id": id})
			else:
				happened.emit(&"grew", {"id": id, "lv": organ.lv})
			return true
	if organs.size() >= room():
		return false
	organs.append({"id": id, "lv": 1, "wait": 0.6, "tied": 0.0, "pulse": 0.0})
	note("org:" + id)
	_grown()
	happened.emit(&"grew", {"id": id, "lv": 1})
	return true


func _grown() -> void:
	_sum()
	if freak() > _freak_was and freak() > 0:
		happened.emit(&"freak", {"at": freak()})
	_freak_was = freak()


## Rastgele bir organı büyütür; büyüyecek yoksa yenisini çıkarır.
func _bump(fresh := false) -> String:
	var list: Array = organs.filter(func(organ: Dictionary) -> bool: return organ.lv < 3).map(func(organ: Dictionary) -> String: return organ.id)
	if fresh or list.is_empty():
		var new := ORDER.filter(func(id: String) -> bool: return lv(id) == 0 and not has_part(id))
		if organs.size() < room() and not new.is_empty():
			list = new
	if list.is_empty():
		_plus("vurus", 12.0)
		_sum()
		return ""
	var id: String = list.pick_random()
	_raise(id)
	return id


func note(id: String) -> bool:
	if id in seen:
		return false
	seen.append(id)
	var gift: int = FOUND_PAY.get(id.get_slice(":", 0), 0)
	laces += gift
	happened.emit(&"found", {"id": id, "gift": gift})
	return true


# ---------------------------------------------------------------- yol olayları

## Sıradaki olay: önce hesabı kalanlar (beşiğin annesi, tefeci, geçen seferki sen), sonra görülmemişler.
func _who() -> String:
	if "besik" in _met and "anne" not in _met and _met.size() - _met.find("besik") >= 2:
		return "anne"
	if debt and _met.size() - _met.find("tefeci") >= 2:
		return "tahsilat"
	if not grave.is_empty() and int(grave.place) == place and "mezar" not in _met:
		return "mezar"
	var left := EVENT_ORDER.filter(func(id: String) -> bool: return id not in _met and _fits(EVENTS[id].get("need", "")))
	if left.is_empty():
		_met.clear()
		return "eskici"
	return left.pick_random()


func _fits(rule: String) -> bool:
	if rule == "":
		return true
	if rule == "-":
		return false
	if rule.length() == 2 and rule[0] == "u":
		return freak() >= int(rule[1])
	return has_part(rule)


func meet(id: String) -> void:
	event = id
	_met.append(id)
	picks = []
	for i in EVENTS[id].pick.size():
		var row: Array = EVENTS[id].pick[i]
		if _fits(row[2] if row.size() > 2 else ""):
			picks.append([row[0], row[1], row[2] if row.size() > 2 else "", i])
	if id == "anne" and not baby:
		picks = [["GÖRMEDİM ABLA", "Görmüş. Terliğini çıkarıyor", "", 1]]
	if id == "tahsilat" and laces < 80:
		picks.remove_at(0)
	state = "olay"
	note("olay:" + id)
	happened.emit(&"meet", {"id": id})


## Seçimin sonucu; anlatan cümleyi döndürür.
func choose(at: int) -> String:
	if state != "olay" or at < 0 or at >= picks.size():
		return ""
	state = "yol"
	var id := event
	event = ""
	var words := _outcome(id, picks[at][3])
	_sum()
	happened.emit(&"chosen", {"id": id, "words": words, "need": picks[at][2]})
	return words


func _lose(part: float) -> void:
	hp = maxf(1.0, hp * (1.0 - part))
	happened.emit(&"struck", {"amount": hp * part})


func _organ_name(id: String) -> String:
	return info(id, lv(id) >= 3).name if id != "" else "KASLAR"


func _outcome(id: String, at: int) -> String:
	match "%s%d" % [id, at]:
		"kamyon0":
			_lose(0.5)
			return "GÜM. İkinci çarpışta büyüyen: %s." % _organ_name(_bump())
		"kamyon1":
			x = minf(GOAL * 0.99, x + 420.0)
			foes.clear()
			return "Kasada yattın. Yolun bir parçası arkada kaldı."
		"kamyon2":
			drop(2)
			drop(1)
			pay(20.0, x)
			return "Kamyon sana çarpınca akordeon oldu. Şoför özür diledi."
		"berber0":
			if organs.size() < 2:
				return "Kesecek organ bulamadı. Uykusuna döndü. " + ("Canın doldu." if _full() else "")
			var list := organs.duplicate()
			list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return (8 if FUSED.has(a.id) else a.lv) < (8 if FUSED.has(b.id) else b.lv))
			var least: Dictionary = list[0]
			var gone := _organ_name(least.id)
			organs.erase(least)
			var grew := ""
			for i in range(list.size() - 1, 0, -1):
				if list[i].lv < 3 and not FUSED.has(list[i].id):
					grew = list[i].id
					_raise(grew)
					_raise(grew)
					break
			if grew == "":
				_plus("vurus", 24.0)
			return gone + " yere düştü, kaçtı. " + ("Gücü %s aldı." % _organ_name(grew) if grew != "" else "Gücü kollarına yürüdü, silah +%24.")
		"berber1":
			heal(most_hp * 0.5)
			return "Ense tertemiz. Ensen nerede, o da bilmiyor."
		"berber2":
			_plus("hiz", 15.0)
			return "Dikenler yana tarandı. Rüzgâr artık senden yana."
		"halis0":
			struck(9.0 * SHARP[place])
			if state == "yol":
				rush = 4.0
			return "Kutudan sürü çıktı. Halis: \"Çok haklısın, özür dilerim.\""
		"halis1", "halis2":
			drop(2)
			if at == 2:
				drop(1)
			return "Hazine buradaymış. Halis: \"Ben de onu dedim.\""
		"buldok0":
			drop(randi_range(1, 3))
			return "Ağzı biraz salyalı ama eşya eşyadır."
		"buldok1":
			pet = true
			return "Buldok yanına takıldı. Yanlış adamı ısırırsa kızma."
		"buldok2":
			for i in 3:
				drop(1)
			return "Kokladı. Gözleri kaydı. Bütün getirdiklerini bıraktı."
		"baki0", "baki2":
			backup = maxi(backup, 1 if at == 0 else 2)
			return "Yedeğin alındı. Kasette biraz şişman çıkmışsın."
		"baki1":
			var old := organs.duplicate()
			organs.clear()
			var pool := ORDER.duplicate()
			pool.shuffle()
			for organ: Dictionary in old:
				if FUSED.has(organ.id):
					organs.append(organ)
					for one: String in FUSED[organ.id].from:
						pool.erase(one)
			for organ: Dictionary in old:
				if not FUSED.has(organ.id):
					var new: String = pool.pop_back()
					organs.append({"id": new, "lv": mini(3, organ.lv + 1), "wait": 0.5, "tied": 0.0, "pulse": 0.0})
					note("org:" + new)
					if organ.lv >= 2:
						note("evo:" + new)
			_grown()
			return "Bu beden senin değil ama yakıştı."
		"besik0":
			baby = true
			return "Beşik sırtında. İçindeki sakallı galiba."
		"besik1":
			return "Yürüdün. Arkanda biri çok kalın sesle ağladı."
		"besik2":
			if not _raise("yumurta"):
				_plus("organ", 15.0)
			return "Yavrular onu da kabul etti. Artık şefleri o."
		"anne0":
			baby = false
			drop(3)
			heal(most_hp)
			return "Annesi yanağını ısırdı, bu sevgiymiş. UCUBE bir eşya bıraktı."
		"anne1":
			var mother := elite("bagirgan")
			mother.hp *= 1.6
			mother.max = mother.hp
			mother.mother = true
			return "ANNE KOŞUYOR. Eline terlik almış."
		"tefeci0":
			debt = true
			laces += 45
			return "45 bağcık cebinde. Salyangoz arkandan bakıyor. Yavaş yavaş."
		"tefeci1":
			var list := organs.filter(func(organ: Dictionary) -> bool: return not FUSED.has(organ.id))
			if list.is_empty():
				return "Rehin verecek organın yok. Salyangoz omuz silkti, omzu yoktu."
			var organ: Dictionary = list.pick_random()
			var name := _organ_name(organ.id)
			organ.lv -= 1
			if organ.lv <= 0:
				organs.erase(organ)
			laces += 60
			return "%s rehin kaldı. 60 bağcık aldın." % name
		"tefeci2":
			heal(most_hp)
			rush = 5.0
			return "Çıtır çıtırdı. Bütün salyangozlar bunu duydu."
		"tahsilat0":
			laces -= 80
			debt = false
			return "Borç bitti. Salyangoz dönüş yoluna çıktı, seneye varır."
		"tahsilat1":
			debt = false
			var top := ""
			for slot: String in worn:
				if slot != "el" and (top == "" or worth(worn[slot]) > worth(worn[top])):
					top = slot
			if top == "":
				_lose(0.4)
				return "Alacak eşya bulamadı, canından aldı."
			var name := item_name(worn[top])
			worn.erase(top)
			return "%s gitti. Üstünde salyangoz çok komik durdu." % name
		"tahsilat2":
			debt = false
			pay(30.0, x)
			return "Tek kırbaç. Salyangoz ilk kez bir yere hızlı gitti."
		"ayna0":
			if freak() >= 2:
				_plus("sans", 12.0)
				return "Ayna çatladı, sonra ağladı. Şans +%12."
			_pending += 1
			return "Ayna: \"Daha iyisini yapabilirsin.\" Bir kart daha seç."
		"ayna1":
			var item := roll(3)
			item.curse = true
			item.tier += 1
			shelf.append(item)
			if shelf.size() > SHELF:
				_eat(shelf.pop_front())
			happened.emit(&"drop", {"item": item, "x": x})
			return "Yedi yıl uğursuzluk, bir de çok güçlü LANETLİ eşya. Giyersen çıkmaz."
		"ayna2":
			heal(most_hp)
			return "Ayna buğulandı. İkiniz de bunu konuşmayacaksınız."
		"lokanta0":
			heal(most_hp)
			return "Çorbada bir göz vardı. Göz kırptı. Can tamam."
		"lokanta1":
			return "Hesap geldi: bir adet %s." % _organ_name(_bump(true))
		"lokanta2":
			drop(1)
			drop(2)
			return "Mutfak havalandı. Tencereler hâlâ iniyor."
		"falci0", "falci2":
			_omen = 0.8 if at == 0 else 0.65
			return "Falcı Boss'a da baktı, Boss'un tansiyonu düştü."
		"falci1":
			_lose(0.5)
			level += 2
			_pending += 2
			return "Kaderin değişti. Kemiklerin de. İki kart seç."
		"eskici0":
			for slot: String in worn.keys():
				var old: Dictionary = worn[slot]
				var kinds := ITEM_ORDER.filter(func(one: String) -> bool: return ITEMS[one].slot == slot and one != old.id)
				var item := roll(mini(3, old.rar + 1), kinds.pick_random())
				item.tier = maxi(item.tier, old.tier)
				item.plus = old.plus
				worn[slot] = item
				if WEAPONS.has(item.id):
					note("wpn:" + item.id)
					if item.plus >= PLUS:
						note("wevo:" + item.id)
			return "Üstündeki her şey başkasının. Başkası da seninkini giymiş."
		"eskici1":
			drop(2)
			return "\"Sıfır ayarında.\" Sıfırın altında ama iş görür."
		"eskici2":
			drop(2)
			drop(2)
			return "Üçüncü elini görünce fiyatı kendi indirdi."
		"kunduraci0":
			temper("el", 1)
			return "Çivi çakıldı. Silah şimdi daha sağlam, usta daha yorgun."
		"kunduraci1", "kunduraci2":
			if at == 1:
				_lose(0.33)
			temper("el", 2)
			return "Çivi sende, güç silahta. +2 oldu."
		"kokucu0", "kokucu1", "kokucu2":
			scent = SOLE_ORDER.pick_random() if at < 2 else road.weak
			if at == 1:
				scent_force += 1
				rush = 5.0
			return "Silahın artık %s bulaştırıyor.%s" % [SOLES[scent].name, " Kokuyu alan geliyor." if at == 1 else ""]
		"turist0", "turist2":
			pay(8.0 * organs.size() * (2 if at == 2 else 1), x)
			return "Poz verdin. Fotoğrafta sen çıkmamışsın, organların çıkmış."
		"turist1":
			drop(1)
			drop(1)
			return "Kaçtılar. Çantalar kaldı, bir de terlik."
		"mezar0":
			var item: Dictionary = grave.item.duplicate(true)
			item.tier = maxi(place, int(item.tier))
			grave = {}
			drop(0, x, item)
			return "Soğuk elinden aldın. \"Benim yerime de vur\" der gibiydi."
		"mezar1":
			_plus("can", 20.0)
			grave = {}
			return "Kendini gömdün. İçin ısındı, en çok can +20."
		"mezar2":
			ghost = true
			grave = {}
			return "Kulağı oynadı. Kalktı. Artık iki kişisiniz."
	return ""


func _full() -> bool:
	heal(most_hp)
	return true


func _over(won: bool) -> void:
	state = "son"
	var before := heroes()
	wins += int(won)
	if won:
		crowns[hero] = maxi(int(crowns.get(hero, 0)), climb + 1)
		if climb == climb_best and climb_best < W4Bilgi.CLIMBS.size() - 1:
			climb_best += 1
	for id in heroes():
		if id not in before:
			news.append(id)
	hp = maxf(hp, 1.0) if won else 0.0
	grave = {} if won or not worn.has("el") else {"place": place, "item": worn.el}
	happened.emit(&"over", {"won": won})
	store()


# ---------------------------------------------------------------- kayıt

func store() -> void:
	if not on_disk:
		return
	var file := FileAccess.open(SAVE, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({"version": 4, "laces": laces, "lots": lots, "land": land, "hero": hero, "climb": climb, "climb_best": climb_best, "crowns": crowns, "news": news, "best": best, "wins": wins, "seen": seen, "speed": speed, "grave": grave}))


func restore() -> void:
	if not on_disk or not FileAccess.file_exists(SAVE):
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	if not data is Dictionary:
		return
	laces = maxi(0, _whole(data.get("laces")))
	wins = maxi(0, _whole(data.get("wins")))
	speed = clampi(_whole(data.get("speed")), 1, 3)
	best = clampi(_whole(data.get("best")), 0, 3)
	for i in lots.size():
		lots[i] = {}
	land = clampi(_whole(data.get("land")), 4, lots.size())
	news.clear()
	crowns = {}
	hero = data.hero if data.get("hero") is String and W4Bilgi.HEROES.has(data.hero) else "tek"
	if _whole(data.get("version")) < 4:
		climb_best = mini(wins, W4Bilgi.CLIMBS.size() - 1)
		climb = 0
		if data.get("houses") is Dictionary:
			_old_town(data.houses)
	else:
		climb_best = clampi(_whole(data.get("climb_best")), 0, W4Bilgi.CLIMBS.size() - 1)
		climb = clampi(_whole(data.get("climb")), 0, climb_best)
		if data.get("lots") is Array:
			for i in mini(lots.size(), data.lots.size()):
				var lot: Variant = data.lots[i]
				if lot is Dictionary and W4Bilgi.SHOPS.has(lot.get("id")) and open_lot(i):
					lots[i] = {"id": lot.id, "lv": clampi(_whole(lot.get("lv")), 1, 3)}
		if data.get("crowns") is Dictionary:
			for id: Variant in data.crowns:
				if W4Bilgi.HEROES.has(id):
					crowns[id] = clampi(_whole(data.crowns[id]), 0, W4Bilgi.CLIMBS.size())
		if data.get("news") is Array:
			for id: Variant in data.news:
				if W4Bilgi.HEROES.has(id):
					news.append(id)
	count_town()
	seen.clear()
	grave = {}
	# KIRKAYAK defteri başka bir oyunu anlatır: bağcık, köy ve bitirişler taşınır, defter boş başlar.
	if _whole(data.get("version")) < 3:
		return
	if data.get("seen") is Array:
		for id: Variant in data.seen:
			if id is String and id not in seen:
				seen.append(id)
	# Defterde Boss sayfası yokken yenilenler de yazılsın.
	for i in best:
		if "boss:" + BOSSES[i][0] not in seen:
			seen.append("boss:" + BOSSES[i][0])
	var body: Variant = data.get("grave")
	if body is Dictionary and body.get("item") is Dictionary and ITEMS.has(body.item.get("id")) and WEAPONS.has(body.item.id):
		var stats := {}
		if body.item.get("stats") is Dictionary:
			for key: Variant in body.item.stats:
				if STATS.has(key) and (body.item.stats[key] is float or body.item.stats[key] is int):
					stats[key] = clampf(body.item.stats[key], 0.0, 4.0)
		grave = {"place": clampi(_whole(body.get("place")), 0, 2), "item": {"id": body.item.id, "rar": clampi(_whole(body.item.get("rar")), 0, 3), "tier": clampi(_whole(body.item.get("tier")), 0, 3), "plus": clampi(_whole(body.item.get("plus")), 0, 9), "stats": stats, "curse": false}}


## Eski köydeki dükkânlar yeni mahalleye taşınır: katları üçe iner, fazlasının parası geri verilir.
func _old_town(kept: Dictionary) -> void:
	const PRICE := {"firin": [20, 1.7], "demirci": [25, 1.7], "taban": [40, 2.4], "ip": [30, 2.0], "nefes": [25, 2.0], "vitrin": [60, 2.4], "kokucu": [45, 2.2], "can": [35, 2.0], "tek": [400, 2.5]}
	var back := 0.0
	var moved: Array[Dictionary] = []
	for id: String in PRICE:
		var floors := clampi(_whole(kept.get(id)), 0, 6)
		if floors == 0:
			continue
		for i in floors:
			back += PRICE[id][0] * pow(PRICE[id][1], i)
		var name: String = "parfum" if id == "kokucu" else id
		var level_of := 3 if floors >= 5 else 2 if floors >= 3 else 1
		back -= W4Bilgi.SHOPS[name].cost * [1.0, 2.4, 9.0][level_of - 1]
		moved.append({"id": name, "lv": level_of})
	if moved.is_empty():
		return
	land = clampi(moved.size() + 2, 4, lots.size())
	for i in moved.size():
		lots[W4Bilgi.LAND[i]] = moved[i]
	laces += clampi(roundi(back), 60, 260)
	news = heroes().slice(1)


static func _whole(value: Variant) -> int:
	return int(value) if (value is float or value is int) and is_finite(float(value)) else 0


# ---------------------------------------------------------------- robot

## Sıradan oyuncu: kaynaşmaya giden kartı sever, raftakini puanına göre giyer, Boss'un vuruşuna on seferde altı kez yetişir.
## style: "" karışık oynar, "hasar" yalnız silah ve hasar yığar, "dert", "organ" ve "can" kendi yolunu kovalar.
var skill := 0.6
var style := ""
const LEAN: Dictionary[String, Dictionary] = {
	"yalniz": {"shop": ["demirci"], "yag": "kas"},
	"hasar": {"shop": ["demirci", "bileyci"], "patron": ["ziya"], "yag": "kas", "organ": ["kol", "dis", "kulak"]},
	"dert": {"shop": ["trafo", "simya", "parfum", "kombi", "rogar"], "patron": ["sevket", "voltan", "riza", "kokarca", "tombala"], "yag": "mikrop", "organ": ["goz", "burun", "mide", "anten", "koltuk"]},
	"organ": {"shop": ["taban", "salon", "can"], "patron": ["tombala", "sevket"], "yag": "bez", "organ": ["yumurta", "kafa", "goz", "anten", "kuyruk", "kirpi"]},
	"can": {"shop": ["firin", "kapici", "kan"], "patron": ["husnu", "vampir"], "yag": "et", "organ": ["deri", "kalp", "agiz", "mide", "kirpi"]},
}


## Robotun bu vuruşa bağırmayı deneyip denemediği.
var _tried := {}
## Robotun köyü: birleşeni birleştirir, sevdiğini kurar, yer kalmayınca arsa açar.
func _bot_town() -> void:
	for turn in 40:
		for i in lots.size():
			for k in lots.size():
				if i != k and not lots[i].is_empty() and not lots[k].is_empty() and lots[i].id == lots[k].id and lots[i].lv == lots[k].lv and lots[i].lv < 3:
					move_shop(i, k)
		var free := range(lots.size()).filter(func(i: int) -> bool: return open_lot(i) and lots[i].is_empty())
		if free.is_empty():
			if not buy_land():
				return
			continue
		var list := open_shops()
		if style != "":
			list = list.filter(func(id: String) -> bool: return id in LEAN[style].shop)
		list.sort_custom(func(a: String, b: String) -> bool: return shop_cost(a) < shop_cost(b))
		if list.is_empty() or laces < shop_cost(list[0]):
			return
		free.sort_custom(func(a: int, b: int) -> bool: return mood(a, list[0]) > mood(b, list[0]))
		build(list[0], free[0])


func _bot_score(card: Dictionary) -> float:
	var lean: Dictionary = LEAN.get(style, {})
	var score := randf() * 2.0
	match card.type:
		"fuse", "duo":
			score += 20.0
		"organ":
			score += 1.0 + card.lv + (1.5 if partner(card.id) != "" else 0.0) + (4.0 if card.id in lean.get("organ", []) else 0.0)
		"gift":
			score += 1.0 + card.lv + 0.8 * trust(W4Bilgi.GIFTS[card.id].of)
		"yag":
			# "yalniz": çıktığı an hasar kartını alan, başka hiçbir şeye bakmayan oyuncu. En iyi yol o olmamalı.
			score += (60.0 if style == "yalniz" else 6.0) if card.id == lean.get("yag", "") else 0.0
	return score


func bot() -> void:
	match state:
		"koy", "son":
			_bot_town()
			start()
		"catal":
			pick_road(randi() % roads.size())
		"sec":
			var pick := offer[0]
			var top := -INF
			for card in offer:
				var score := _bot_score(card)
				if score > top:
					top = score
					pick = card
			take(pick)
		"olay":
			choose(picks.size() - 1 if picks.size() == 3 else 0 if hp < most_hp * 0.6 else randi() % picks.size())
		"yol":
			for i in range(shelf.size() - 1, -1, -1):
				if i < shelf.size():
					var item := shelf[i]
					var slot: String = ITEMS[item.id].slot
					if same(item) or not worn.has(slot) or worth(item) > worth(worn[slot]):
						if not wear(i):
							eat(i)
					else:
						eat(i)
			var boss := the_boss()
			if not boss.is_empty() and not boss.cast.is_empty():
				if boss.cast.wait < 0.35 and not is_same(_tried, boss.cast):
					_tried = boss.cast
					if randf() < skill:
						shout()
			elif gulp > 0.0 and gulp < 2.4:
				shout()
			elif boss.is_empty() and (rage >= 1.0 or hp < most_hp * 0.5) and foes.filter(func(foe: Dictionary) -> bool: return gap(foe) < 60.0).size() > 5:
				shout()
