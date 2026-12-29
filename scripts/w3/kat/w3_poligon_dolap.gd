extends RefCounted
## SLOP POLİGONU'nun altındaki sistem: NUMARA, ŞARJÖR ve KOLİ BANDI. Katın kendisi w3_kat_poligon.gd, burada "k".
## Zincir: slop'u NASIL vurduğun numaradır (kafadan, havada, takladan...) -> her numara şarjöre kendi CİNSİNDEN bir mermi koyar
## -> iki mermi dolunca sıradaki tık ÖZEL ATIŞ olur (altı karışık, dört çift; elindeki silahın cinsi varsa BÜYÜK çıkar)
## -> silah vurdukça ustalaşır, Sv.3 + geliştirme EVRİM -> Sv.2 iki ayrı cins silah KOLİ BANDIYLA tek silah olur (kılıf boşalır) -> iki bantlı silah SON SİLAH.
## Silahlar balonla iner (SİLAH DOLABI alınca, patron devrilince), oyuncu istediğini vurur.
## Tek tarif yeri burasıdır: KATALOG'un TARİFLER sekmesi, kart ipuçları ve denetim buradan okur. Bulunanlar DEX'e (note) yazılır.

const ORDER: Array[String] = ["keskin", "seken", "sipsak", "patlak"]
const CINS: Dictionary = {
	"keskin": {"name": "KESKİN", "tint": Color("7fe3ff")},
	"seken": {"name": "SEKEN", "tint": Color("8ee05a")},
	"sipsak": {"name": "ŞİPŞAK", "tint": Color("ffd23f")},
	"patlak": {"name": "PATLAK", "tint": Color("ff6a3c")},
}
## Silah -> atış sayıları ve sözü. pierce: kaç slop deler, fade: her delişte vuruşun çarpanı, hops: kaç kere başka hedefe gider.
## up: evrim için gereken geliştirme. Sıra poligon_silah sayfasının sırasıdır.
const GUNS: Dictionary = {
	"zimba": {"cins": "keskin", "name": "ZIMBA", "text": "Vurduğunu olduğu yere zımbalar, bir an kıpırdayamaz.", "rate": 3.2, "dmg": 1.0, "cue": "tirnak", "up": "hasar", "evo": "TEL KRALI", "evo_text": "Tel herkesi deler, sıradakilerin hepsini yere zımbalar."},
	"delgec": {"cins": "keskin", "name": "DELGEÇ", "text": "Deler geçer, arkadakine de değer.", "rate": 3.0, "dmg": 0.65, "pellets": 2, "spread": 9.0, "pierce": 1, "fade": 0.8, "cue": "tirnak", "up": "seri", "evo": "MATBAA DELGECİ", "evo_text": "Durmadan deler. Her delişte daha çok acıtır."},
	"yazici": {"cins": "sipsak", "name": "YAZICI", "text": "Hiç susmaz. Kâğıdı da hiç bitmez.", "rate": 7.0, "dmg": 0.52, "spread": 5.0, "cue": "kay", "up": "hiz", "evo": "KÂĞIT SELİ", "evo_text": "Tetiği bırakmadıkça hızlanır, sonunda iki katına çıkar."},
	"disket": {"cins": "sipsak", "name": "DİSKET FIRTINASI", "text": "İkişer ikişer disket saçar. Yedeğin yedeği.", "rate": 8.0, "dmg": 0.25, "pellets": 2, "spread": 14.0, "cue": "kay", "up": "odul", "evo": "ALTIN YEDEK", "evo_text": "Sekizde bir disket altındır. Değdiği slop iki kat öder."},
	"faks": {"cins": "seken", "name": "FAKS", "text": "Boşa giden kâğıt geri döner, birine saplanır.", "rate": 3.2, "dmg": 0.45, "pellets": 3, "spread": 17.0, "hops": 1, "cue": "kay", "up": "can", "evo": "ZİNCİRLEME FAKS", "evo_text": "Vurulan slop'tan iki kâğıt daha çıkar, başkasına gider."},
	"modem": {"cins": "seken", "name": "MODEM", "text": "Cızırtısı yandaki iki slop'a da atlar.", "rate": 3.4, "dmg": 0.8, "chain": 2, "cue": "sok", "up": "sekti", "evo": "FİBER", "evo_text": "Altı slop'a atlar, yoldaki mermileri de çarpar."},
	"tost": {"cins": "patlak", "name": "TOST MAKİNESİ", "text": "İki dilim birden atar, dilimler patlar.", "rate": 2.4, "dmg": 0.75, "pellets": 2, "spread": 13.0, "blast": 120.0, "cue": "avuc", "up": "bomba", "evo": "YANIK TOST", "evo_text": "Her patlama az sonra aynı yerde bir daha patlar."},
	"koyun": {"cins": "patlak", "name": "KOYUN TOPU", "text": "Koyun atar. Koyun buna alışmış.", "rate": 1.7, "dmg": 1.9, "blast": 240.0, "cue": "me", "up": "silah", "evo": "SÜRÜ TOPU", "evo_text": "Koyun ikiye bölünür, iki slop'a daha toslar."},
}
const MIXES: Dictionary = {
	"keskin+seken": {"name": "LAZERLİ CETVEL", "text": "Işın vurduğundan kırılır, yanındakilere de değer.", "rate": 7.0, "dmg": 0.85, "pierce": 1, "fade": 0.8, "chain": 2, "cue": "sok", "tint": Color("8ff0c8")},
	"keskin+sipsak": {"name": "DİKİŞ MAKİNESİ", "text": "Slop'ları birbirine diker. Birine vurunca hepsinin canı yanar.", "rate": 8.5, "dmg": 0.75, "spread": 4.0, "cue": "tirnak", "tint": Color("c8e88a")},
	"keskin+patlak": {"name": "EVRAK TORPİLİ", "text": "Sıradaki herkesi deler, her birinde patlar, dipte koca patlar.", "rate": 2.5, "dmg": 2.2, "pierce": 99, "fade": 1.0, "cue": "roket", "tint": Color("ffa07a")},
	"seken+sipsak": {"name": "TENİS MAKİNESİ", "text": "Top slop'tan slop'a seker. Set, maç, slop.", "rate": 4.6, "dmg": 1.25, "spread": 6.0, "hops": 3, "cue": "avuc", "tint": Color("d6f04a")},
	"seken+patlak": {"name": "TUVALET POMPASI", "text": "Yapıştığı yere bütün slop'ları çeker, sonra hepsi birden patlar.", "rate": 1.7, "dmg": 2.4, "cue": "gulle", "tint": Color("ff8f6a")},
	"sipsak+patlak": {"name": "MISIR PATLATICI", "text": "Slop'a mısır saplar. Üçüncü mısırda patlar, komşusuna mısır saçar.", "rate": 7.5, "dmg": 0.7, "spread": 7.0, "cue": "pit", "tint": Color("ffe07a")},
}
## İki bantlı silahın ORTAK cinsi belirler; ortak yoksa dört cins birden BÜTÜN OFİS olur.
const LASTS: Dictionary = {
	"ofis": {"cins": ["keskin", "seken", "sipsak", "patlak"], "name": "BÜTÜN OFİS", "text": "Dolapta ne varsa hepsini birden atar. Zımba, koyun, tost, faks.", "rate": 5.0, "dmg": 0.95, "pellets": 4, "spread": 30.0, "cue": "buyuk", "tint": Color("ff9ad8")},
	"projektor": {"cins": ["keskin", "sipsak"], "name": "PROJEKSİYON CİHAZI", "text": "Işığı kimin üstündeyse o erir. Kimse sunumun sonunu göremez.", "rate": 9.0, "dmg": 1.15, "cue": "boss_mavi", "tint": Color("fff2b0")},
	"supurge": {"cins": ["seken", "patlak"], "name": "ELEKTRİK SÜPÜRGESİ", "text": "Slop'ları hortumla yutar. Beşincide hepsini geri tükürür.", "rate": 9.0, "dmg": 0.8, "cue": "matkap", "tint": Color("c79aff")},
}
## Her cinsin üç numarası. how: nasıl yapılır; short: ekrandaki kısa ipucu.
const TRICKS: Dictionary = {
	"kafa": {"cins": "keskin", "name": "ÇİFTE KAFA", "how": "Arka arkaya iki slop'u kafadan vur.", "short": "ARD ARDA İKİ KAFA VUR"},
	"uzak": {"cins": "keskin", "name": "DÜRBÜNSÜZ", "how": "Salonun en dibindeki slop'u vur.", "short": "EN DİPTEKİNİ VUR"},
	"siper": {"cins": "keskin", "name": "CE-E!", "how": "Siperde bekle, çıkar çıkmaz vur.", "short": "SİPERDEN ÇIKAR ÇIKMAZ VUR"},
	"iade": {"cins": "seken", "name": "TEŞEKKÜRLER, İADE", "how": "Gelen mermiyi havada vur, hemen ardından bir slop devir.", "short": "MERMİYİ SEKTİR, SONRA VUR"},
	"hava": {"cins": "seken", "name": "İNİŞ İZNİ YOK", "how": "Yarasayı, raydakini ya da kasayı havada vur.", "short": "HAVADAKİNİ VUR"},
	"kilpayi": {"cins": "seken", "name": "SAÇIMI YALADI", "how": "Mermi seni sıyırsın, hemen ardından vur.", "short": "MERMİ SIYIRSIN, SONRA VUR"},
	"cifte": {"cins": "sipsak", "name": "BİR TAŞLA İKİ", "how": "Göz açıp kapayana kadar iki slop vur.", "short": "İKİ SLOP'U PEŞ PEŞE VUR"},
	"takla": {"cins": "sipsak", "name": "TAKLA VE DAN", "how": "Takladan kalkar kalkmaz vur.", "short": "TAKLA AT, KALKINCA VUR"},
	"el": {"cins": "sipsak", "name": "EL ÇABUKLUĞU", "how": "Silah değiştirir değiştirmez vur. [F]", "short": "[F] SİLAH DEĞİŞTİR, HEMEN VUR"},
	"toplu": {"cins": "patlak", "name": "GRUP FOTOĞRAFI", "how": "Tek patlamada üç slop indir.", "short": "TEK PATLAMADA ÜÇ SLOP"},
	"varil": {"cins": "patlak", "name": "VURMA YAZIYORDU", "how": "Kırmızı varili slop'ların yanında patlat.", "short": "KIRMIZI VARİLİ PATLAT"},
	"kavga": {"cins": "patlak", "name": "ARABULUCU", "how": "Kavga eden slop'ları vur.", "short": "KAVGA EDENLERİ VUR"},
}
## Özel atışlar: şarjördeki iki merminin cinsi. Sıra poligon_atis sayfasının sırasıdır (cinslerden sonra).
const SPECIALS: Dictionary = {
	"keskin+seken": {"id": "bilardo", "name": "BİLARDO", "text": "Mermi yedi slop'un kafasını sırayla dolaşır."},
	"keskin+sipsak": {"id": "igne", "name": "İĞNE YAĞMURU", "text": "Tavandan iğne iner, salonu baştan başa diker."},
	"keskin+patlak": {"id": "koridor", "name": "KORİDOR TEMİZLİĞİ", "text": "Baktığın yönde yer önden arkaya sırayla patlar."},
	"seken+sipsak": {"id": "pinpon", "name": "PİNPON ZİYAFETİ", "text": "On iki pinpon topu salonda seker durur."},
	"seken+patlak": {"id": "fisek", "name": "HAVAİ FİŞEK", "text": "Tavana çarpar, oradan slop'ların başına yağar."},
	"sipsak+patlak": {"id": "catapat", "name": "ÇATAPAT", "text": "On iki çatapat saçılır, sırayla patlar."},
	"keskin+keskin": {"id": "sansur", "name": "SANSÜR", "text": "Baktığın yükseklikte siyah bir bant geçer. Değdiği kafa sayılır."},
	"seken+seken": {"id": "herkese", "name": "HERKESE İADE", "text": "Havadaki bütün mermiler sahibine döner, altı tane de senden."},
	"sipsak+sipsak": {"id": "mola", "name": "ÇAY MOLASI", "text": "Slop'lar dört saniye ağır çekime girer. Sen girmezsin."},
	"patlak+patlak": {"id": "karpuz", "name": "KARPUZ", "text": "Tavandan karpuz düşer. Çekirdekleri de patlar."},
}
## KATALOG satırları. "huy_" olanlar hep açıktır; how: nasıl bulunur; does: ne yapar.
const RECIPES: Array[Dictionary] = [
	{"group": "CİNS", "id": "huy_keskin", "name": "KESKİN", "how": "Zımba, Delgeç. Kafadan, en dipten ya da siperden vuruş.", "does": "İki numara şarjörü doldurur, sıradaki tık ÖZEL ATIŞ olur.", "sheet": "poligon_atis", "frame": 0},
	{"group": "CİNS", "id": "huy_seken", "name": "SEKEN", "how": "Faks, Modem. Sektirme, sıyırma ya da havada vuruş.", "does": "Elindeki silahın cinsi şarjörde de varsa özel atış BÜYÜK çıkar.", "sheet": "poligon_atis", "frame": 1},
	{"group": "CİNS", "id": "huy_sipsak", "name": "ŞİPŞAK", "how": "Yazıcı, Disket Fırtınası. Peş peşe, takladan ya da silah değiştirip vuruş.", "does": "Aynı numara üst üste sayılmaz. Araya başka numara koy.", "sheet": "poligon_atis", "frame": 2},
	{"group": "CİNS", "id": "huy_patlak", "name": "PATLAK", "how": "Tost Makinesi, Koyun Topu. Varil, toplu patlama ya da kavgaya karışmak.", "does": "Aynı cinsten iki mermi ÇİFT olur: kendi özel atışı vardır.", "sheet": "poligon_atis", "frame": 3},
	{"group": "NUMARA", "id": "num_kafa", "how": "Arka arkaya iki slop'u kafadan vur."},
	{"group": "NUMARA", "id": "num_uzak", "how": "Salonun en dibindeki slop'u vur."},
	{"group": "NUMARA", "id": "num_siper", "how": "Siperde bekle, çıkar çıkmaz vur."},
	{"group": "NUMARA", "id": "num_iade", "how": "Gelen mermiyi havada vur, hemen ardından bir slop devir."},
	{"group": "NUMARA", "id": "num_hava", "how": "Yarasayı, raydakini ya da kasayı havada vur."},
	{"group": "NUMARA", "id": "num_kilpayi", "how": "Mermi seni sıyırsın, hemen ardından vur."},
	{"group": "NUMARA", "id": "num_cifte", "how": "Göz açıp kapayana kadar iki slop vur."},
	{"group": "NUMARA", "id": "num_takla", "how": "Takladan kalkar kalkmaz vur."},
	{"group": "NUMARA", "id": "num_el", "how": "Silah değiştirir değiştirmez vur. [F]"},
	{"group": "NUMARA", "id": "num_toplu", "how": "Tek patlamada üç slop indir."},
	{"group": "NUMARA", "id": "num_varil", "how": "Kırmızı varili slop'ların yanında patlat."},
	{"group": "NUMARA", "id": "num_kavga", "how": "Kavga eden slop'ları vur."},
	{"group": "ÖZEL ATIŞ", "id": "atis_bilardo", "how": "Şarjörde KESKİN ile SEKEN buluşsun."},
	{"group": "ÖZEL ATIŞ", "id": "atis_igne", "how": "Şarjörde KESKİN ile ŞİPŞAK buluşsun."},
	{"group": "ÖZEL ATIŞ", "id": "atis_koridor", "how": "Şarjörde KESKİN ile PATLAK buluşsun."},
	{"group": "ÖZEL ATIŞ", "id": "atis_pinpon", "how": "Şarjörde SEKEN ile ŞİPŞAK buluşsun."},
	{"group": "ÖZEL ATIŞ", "id": "atis_fisek", "how": "Şarjörde SEKEN ile PATLAK buluşsun."},
	{"group": "ÖZEL ATIŞ", "id": "atis_catapat", "how": "Şarjörde ŞİPŞAK ile PATLAK buluşsun."},
	{"group": "ÇİFT", "id": "atis_sansur", "how": "İki ayrı KESKİN numara yap."},
	{"group": "ÇİFT", "id": "atis_herkese", "how": "İki ayrı SEKEN numara yap."},
	{"group": "ÇİFT", "id": "atis_mola", "how": "İki ayrı ŞİPŞAK numara yap."},
	{"group": "ÇİFT", "id": "atis_karpuz", "how": "İki ayrı PATLAK numara yap."},
	{"group": "EVRİM", "id": "evrim_zimba", "how": "Zımba Sv.3 + SİVRİ UÇ Sv.2."},
	{"group": "EVRİM", "id": "evrim_delgec", "how": "Delgeç Sv.3 + SERİ DEFTERİ Sv.2."},
	{"group": "EVRİM", "id": "evrim_yazici", "how": "Yazıcı Sv.3 + HIZLI TETİK Sv.2."},
	{"group": "EVRİM", "id": "evrim_disket", "how": "Disket Fırtınası Sv.3 + ÖDÜL AFİŞİ Sv.2."},
	{"group": "EVRİM", "id": "evrim_faks", "how": "Faks Sv.3 + YEDEK KALP Sv.2."},
	{"group": "EVRİM", "id": "evrim_modem", "how": "Modem Sv.3 + SEKTİRME DERSİ Sv.2."},
	{"group": "EVRİM", "id": "evrim_tost", "how": "Tost Makinesi Sv.3 + BOMBA SEPETİ Sv.2."},
	{"group": "EVRİM", "id": "evrim_koyun", "how": "Koyun Topu Sv.3 + SİLAH DOLABI Sv.2."},
	{"group": "KAYNAŞMA", "id": "kay_keskin+seken", "how": "Sv.2 KESKİN silah + Sv.2 SEKEN silah + KOLİ BANDI."},
	{"group": "KAYNAŞMA", "id": "kay_keskin+sipsak", "how": "Sv.2 KESKİN silah + Sv.2 ŞİPŞAK silah + KOLİ BANDI."},
	{"group": "KAYNAŞMA", "id": "kay_keskin+patlak", "how": "Sv.2 KESKİN silah + Sv.2 PATLAK silah + KOLİ BANDI."},
	{"group": "KAYNAŞMA", "id": "kay_seken+sipsak", "how": "Sv.2 SEKEN silah + Sv.2 ŞİPŞAK silah + KOLİ BANDI."},
	{"group": "KAYNAŞMA", "id": "kay_seken+patlak", "how": "Sv.2 SEKEN silah + Sv.2 PATLAK silah + KOLİ BANDI."},
	{"group": "KAYNAŞMA", "id": "kay_sipsak+patlak", "how": "Sv.2 ŞİPŞAK silah + Sv.2 PATLAK silah + KOLİ BANDI."},
	{"group": "SON KAYNAŞMA", "id": "son_ofis", "how": "Sv.2 bantlı iki silah, dört cins bir arada. Örnek: KESKİN+SEKEN ile ŞİPŞAK+PATLAK."},
	{"group": "SON KAYNAŞMA", "id": "son_projektor", "how": "Sv.2 bantlı iki silah, ortak cinsleri KESKİN ya da ŞİPŞAK."},
	{"group": "SON KAYNAŞMA", "id": "son_supurge", "how": "Sv.2 bantlı iki silah, ortak cinsleri SEKEN ya da PATLAK."},
]

const SLOTS := 3
const FUSE := 2
const EVOLVE := 3
## Evrim için geliştirmenin seviyesi.
const NEED := 2
const MOST := 5
## Sv.1 -> 2, 2 -> 3... için silahla devrilmesi gereken toplam slop.
const XP_AT: Array[int] = [0, 25, 80, 180, 340]
## SİLAH DOLABI seviyesinin bütün silahlara çarpanı.
const POWER: Array[float] = [1.0, 1.4, 1.75, 2.6, 3.5, 4.8, 6.8, 10.0]
const SHOW := 1.4
const MOST_BOXES := 3
## İlk balonlar bu kadar slop'tan sonra iner.
const FIRST_BOX := 8
## Dalga patronu, son balondan bu kadar sonra yenisini indirir (sn).
const BOX_GAP := 38.0
## Üst üste bekleyen balonların arası (sn).
const BOX_REST := 1.5
const TRICK_REST := 4.0
const TRICK_GAP := 1.1
const ROLL_AREA := Rect2(272, 254, 96, 14)

var k: Node2D
## Üç kılıf: {} ya da {kind, lv, xp, evo, flash}
var belt: Array[Dictionary] = [{}, {}, {}]
var held := 0
## Şarjördeki mermilerin cinsi (en çok iki).
var mag: Array[String] = []
## Bekleyen silah balonu, açık teklif: [{kind, slot?, a?, b?}]
var boxes := 0
var offer: Array[Dictionary] = []
var offer_age := 0.0
var rolls := 0
var show: Dictionary = {}
var show_left := 0.0
## Şu an işleyen vuruş doğrudan oyuncunun mermisi mi?
var direct := false
## Özel atışın devirdikleri numara sayılmaz; yoksa şarjör kendini doldurur.
var mute := 0
## Çay molası: slop'lar ağır çekimde.
var slow := 0.0
## Ölçüm: yapılan numara ve özel atış.
var tricks := 0
var specials := 0
var last_trick := ""
var last_special := ""
var last_big := false

var _rest: Dictionary[String, float] = {}
var _gap := 0.0
var _ready_in := 0.0
var dir_big := false
var _heads := 0
var _ducked := 0.0
var _since: Dictionary[String, float] = {"siper": 99.0, "iade": 99.0, "kilpayi": 99.0, "takla": 99.0, "el": 99.0, "cifte": 99.0}
var _seen_lv := 0
var _started := false
var _budget := 0
var _box_age := 0.0
var _sharing := false
var _shot_no := 0
var _swallowed := 0
var _spark_wait := 0.0
var _badge_at := -1.0
var _badges := 0
var _beam_on := 0.0
## Süren özel atışlar: {id, t, big, aim, ...}
var _acts: Array[Dictionary] = []
## Gecikmeli patlamalar: {x, z, wide, hit, left, sheep?}
var _booms: Array[Dictionary] = []
## Pompanın çektiği yerler: {x, z, left, hit}
var _pulls: Array[Dictionary] = []
## Kırık çizgiler: {points, left, full, tint}
var _zaps: Array[Dictionary] = []
var _bot_wait := 6.0
## F2 denemesi: şarjör kendi kendine sırayla bu özel atışlarla dolar.
var tour: Array[String] = []


# ---------------------------------------------------------------- tarifler

static func pair(a: String, b: String) -> String:
	return a + "+" + b if ORDER.find(a) <= ORDER.find(b) else b + "+" + a


static func cins_of(kind: String) -> Array:
	if GUNS.has(kind):
		return [GUNS[kind].cins]
	return LASTS[kind].cins if LASTS.has(kind) else Array(kind.split("+"))


static func last_of(a: String, b: String) -> String:
	for one: String in a.split("+"):
		if one in b.split("+"):
			return "projektor" if one in ["keskin", "sipsak"] else "supurge"
	return "ofis"


static func is_kind(kind: String) -> bool:
	return GUNS.has(kind) or MIXES.has(kind) or LASTS.has(kind)


static func info(kind: String) -> Dictionary:
	return GUNS[kind] if GUNS.has(kind) else MIXES[kind] if MIXES.has(kind) else LASTS[kind]


static func make(kind: String, level := 1, evo := false) -> Dictionary:
	return {"kind": kind, "lv": level, "xp": XP_AT[level - 1], "evo": evo, "flash": 0.0}


static func tint_of(kind: String) -> Color:
	return CINS[GUNS[kind].cins].tint if GUNS.has(kind) else info(kind).tint


func known(entry: String) -> bool:
	return k.game.progress.dex.has("poligon:" + entry)


func tool() -> Dictionary:
	return belt[held]


func title_of(what: Dictionary) -> String:
	return GUNS[what.kind].evo if bool(what.evo) else info(what.kind).name


func skill(what: Dictionary) -> float:
	return (1.0 + 0.28 * (int(what.lv) - 1)) * (1.15 if bool(what.evo) else 1.0)


func power() -> float:
	return POWER[clampi(k.lv("silah"), 0, POWER.size() - 1)]


## Eldeki silahın dakikadaki atışına çarpan.
func pace() -> float:
	var fast := 1.8 if slow > 0.0 else 1.0
	if tool().kind == "yazici" and bool(tool().evo):
		fast *= 1.0 + minf(1.0, k.heat_up * 0.25)
	return fast


# En zayıf silah: yer yoksa o gider.
func _weakest() -> int:
	var pick := 0
	var low := INF
	for i in SLOTS:
		if belt[i].is_empty():
			continue
		var rank := float(belt[i].lv) + (6.0 if bool(belt[i].evo) else 0.0) + (12.0 if MIXES.has(belt[i].kind) else 40.0 if LASTS.has(belt[i].kind) else 0.0)
		if rank < low:
			low = rank
			pick = i
	return pick


## Bu silah gelirse ne olur: {act, slot}. act: "ayni", "koy", "besle", "degis", "dolu".
func what_if(kind: String) -> Dictionary:
	for i in SLOTS:
		if not belt[i].is_empty() and belt[i].kind == kind:
			return {"act": "ayni" if int(belt[i].lv) < MOST else "dolu", "slot": i}
	for i in SLOTS:
		if belt[i].is_empty():
			return {"act": "koy", "slot": i}
	for i: int in [held, 0, 1, 2]:
		if not GUNS.has(belt[i].kind) and GUNS[kind].cins in cins_of(belt[i].kind) and int(belt[i].lv) < MOST:
			return {"act": "besle", "slot": i}
	return {"act": "degis", "slot": _weakest()}


## Bantlanmaya hazır ikililer: {kind: "bant", a, b, key}; son silah başta.
func plans() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for i in SLOTS:
		for j in range(i + 1, SLOTS):
			if belt[i].is_empty() or belt[j].is_empty():
				continue
			var a: String = belt[i].kind
			var b: String = belt[j].kind
			var key := ""
			if mini(belt[i].lv, belt[j].lv) < FUSE:
				continue
			if MIXES.has(a) and MIXES.has(b):
				key = last_of(a, b)
			elif GUNS.has(a) and GUNS.has(b) and GUNS[a].cins != GUNS[b].cins:
				key = pair(GUNS[a].cins, GUNS[b].cins)
			if key == "" or belt.any(func(one: Dictionary) -> bool: return not one.is_empty() and one.kind == key):
				continue
			if LASTS.has(key):
				list.push_front({"kind": "bant", "a": i, "b": j, "key": key})
			else:
				list.append({"kind": "bant", "a": i, "b": j, "key": key})
	return list


# ---------------------------------------------------------------- kayıt

func pack() -> void:
	var rows: Array = belt.map(func(one: Dictionary) -> Array: return [] if one.is_empty() else [one.kind, one.lv, one.xp, one.evo])
	rows.append([held, _seen_lv, boxes + (0 if offer.is_empty() else 1)])
	k.game.progress.silahlik = rows


## Kayıttan kurar; kayıt yoksa ya da bozuksa tek bir zımba. Eski kayıtta alınmış dolap seviyeleri balon olarak iner.
func unpack() -> void:
	var rows: Array = k.game.progress.silahlik
	var fresh: Array[Dictionary] = []
	for row: Variant in rows.slice(0, SLOTS):
		if row is Array and row.is_empty():
			fresh.append({})
		elif row is Array and row.size() == 4 and row[0] is String and is_kind(row[0]):
			var one := make(row[0], clampi(int(W3Progress._clean(row[1])), 1, MOST))
			one.xp = clampi(int(W3Progress._clean(row[2])), 0, 99999)
			one.evo = row[3] is bool and row[3] and GUNS.has(row[0])
			fresh.append(one)
	var tail: Variant = rows[-1] if rows.size() == SLOTS + 1 else null
	if fresh.size() != SLOTS or not tail is Array or tail.size() != 3 or fresh.all(func(one: Dictionary) -> bool: return one.is_empty()):
		belt = [make("zimba"), {}, {}]
		held = 0
		_seen_lv = 0
		boxes = 0
		return
	belt = fresh
	_started = true
	_seen_lv = clampi(int(W3Progress._clean(tail[1])), 0, 99)
	boxes = clampi(int(W3Progress._clean(tail[2])), 0, MOST_BOXES)
	held = clampi(int(W3Progress._clean(tail[0])), 0, SLOTS - 1)
	if belt[held].is_empty():
		_next_gun(false)


# ---------------------------------------------------------------- balonlar (silah seçimi)

## Oyun duruyor mu (seçim ya da gösteri)?
func busy() -> bool:
	return show_left > 0.0 or not offer.is_empty()


func can_open() -> bool:
	return boxes > 0 and _box_age > BOX_REST and not k.game.vardiya.calm() and not busy() and not k.wild() and not k.duel_on and not k.boss_on and k.down <= 0.0 and k.wave_rest <= 0.5 and _acts.is_empty() and tour.is_empty() and not k.yol.active


## Açık balonlar kapanır, sıraya geri döner (F2, çıldırma).
func put_off() -> void:
	if not offer.is_empty():
		boxes = mini(MOST_BOXES, boxes + 1)
	offer.clear()
	show_left = 0.0
	_box_age = 0.0
	k.fx.visible = true


## Patron devrildi: yeni balon, ama üst üste değil.
func boss_box() -> void:
	if _box_age >= BOX_GAP:
		drop_box()


func drop_box() -> void:
	boxes = mini(MOST_BOXES, boxes + 1)
	pack()


func open() -> void:
	boxes -= 1
	_box_age = 0.0
	rolls = 1
	deal()
	pack()
	k.play("duduk", 1.2)


## Üç balon: hazırsa KOLİ BANDI, büyüyecek bir silah, eksik cins, gerisi rastgele.
func deal() -> void:
	offer.clear()
	offer_age = 0.0
	for plan in plans().slice(0, 2):
		offer.append(plan)
	var able := GUNS.keys().filter(func(kind: String) -> bool: return what_if(kind).act != "dolu")
	able.shuffle()
	var had := []
	for one in belt:
		if not one.is_empty():
			had.append_array(cins_of(one.kind))
	var grows := able.filter(func(kind: String) -> bool: return what_if(kind).act in ["ayni", "besle"])
	var missing := able.filter(func(kind: String) -> bool: return GUNS[kind].cins not in had)
	for list: Array in [missing.slice(0, 1), grows.slice(0, 1), missing, able]:
		for kind: String in list:
			if offer.size() < 3 and not offer.any(func(card: Dictionary) -> bool: return card.kind == kind):
				offer.append({"kind": kind})


func card_area(n: int) -> Rect2:
	return Rect2(52 + n * 184, 62, 168, 184)


func step_busy(delta: float) -> void:
	if show_left > 0.0:
		k.fx.visible = true
		show_left -= delta
		if show.has("entry") and 1.0 - show_left / SHOW > 0.36:
			k.note(show.entry)
			show.erase("entry")
		return
	k.fx.visible = false
	offer_age += delta
	# Tetik zaten basılıdır: seçim için yeniden tıklamak gerekir.
	if offer_age < 0.6:
		return
	var pad: W3Pad = k.pad
	if rolls > 0 and (pad.fill or pad.tap and ROLL_AREA.has_point(pad.aim)):
		rolls -= 1
		deal()
		k.play("ret", 1.2)
		return
	if pad.alt:
		offer.clear()
		k.fx.visible = true
		k.pay(Vector2(320, 150), k._worth(6.0))
		return
	var pick := pad.digit - 1
	if pad.tap:
		for n in offer.size():
			if card_area(n).has_point(pad.aim):
				pick = n
	if pick >= 0 and pick < offer.size():
		take(offer[pick], card_area(pick).get_center() - Vector2(0, 50))


## Vurulan balondaki şey oyuncunun olur.
func take(card: Dictionary, at := Vector2(320, 130)) -> void:
	offer.clear()
	k.fx.visible = true
	k.fire_wait = 0.25
	k.play("patla", 1.8, 40, -6.0)
	if card.kind == "bant":
		tape(card)
		return
	var kind: String = card.kind
	var plan := what_if(kind)
	k.fx.burst(at, tint_of(kind), 20, 200.0)
	k.note(kind, at)
	match str(plan.act):
		"ayni", "besle":
			_grow(plan.slot)
		"koy", "degis":
			belt[plan.slot] = make(kind)
			k.fx.word(k._feet() + Vector2(0, -84), GUNS[kind].name, tint_of(kind), 14, 1.2)
	held = plan.slot
	belt[held].flash = 0.6
	k.play("dll_al", 0.9)
	evolve()
	pack()


## KOLİ BANDI: iki silah tek silah olur, bir kılıf boşalır.
func tape(plan: Dictionary) -> void:
	var a := belt[plan.a]
	var b := belt[plan.b]
	var last := LASTS.has(plan.key)
	var entry: String = ("son_" if last else "kay_") + str(plan.key)
	var strong: bool = int(a.lv) >= 3 and int(b.lv) >= 3 or bool(a.evo) or bool(b.evo)
	show = {"a": a.kind, "b": b.kind, "a_evo": a.evo, "b_evo": b.evo, "key": plan.key, "first": not known(entry), "entry": entry}
	belt[plan.a] = make(plan.key, 2 if strong else 1)
	belt[plan.b] = {}
	held = plan.a
	show_left = SHOW
	k.play("bant", 1.0)
	k.play("buyuk_surum", 1.1 if last else 1.35)
	k.jolt(9.0 if last else 5.0, 0.4)
	if k.quiet:
		show_left = 0.0
		k.note(entry)
	# Boş kılıfa koyacak silah gecikmesin.
	if last:
		boxes = mini(MOST_BOXES, boxes + 1)
	pack()


func _grow(i: int) -> void:
	var one := belt[i]
	one.lv = int(one.lv) + 1
	one.xp = maxi(int(one.xp), XP_AT[int(one.lv) - 1])
	one.flash = 0.6
	k.play("basamak", 1.3, 100, -5.0)
	k.fx.word(k._feet() + Vector2(0, -84), "%s Sv.%d" % [title_of(one), one.lv], RetroUI.ACCENT_GREEN, 12, 1.1)


func evolve() -> void:
	for one in belt:
		if one.is_empty() or bool(one.evo) or int(one.lv) < EVOLVE or not GUNS.has(one.kind) or k.lv(GUNS[one.kind].up) < NEED:
			continue
		one.evo = true
		one.flash = 1.0
		var at: Vector2 = k._feet() + Vector2(0, -40)
		k.note("evrim_" + str(one.kind), at)
		k.shout(GUNS[one.kind].evo, RetroUI.ACCENT_AMBER)
		k.play("buyuk_surum", 1.5)
		k.jolt(5.0, 0.3)
		k.fx.ring(at, RetroUI.ACCENT_AMBER, 80.0, 0.5)
		k.fx.burst(at, RetroUI.ACCENT_AMBER, 24, 210.0)
		pack()


## Sıradaki dolu kılıf.
func _next_gun(loud := true) -> void:
	for n in range(1, SLOTS):
		if not belt[(held + n) % SLOTS].is_empty():
			draw_gun((held + n) % SLOTS, loud)
			return


func draw_gun(i: int, loud := true) -> void:
	if i == held or i >= SLOTS or belt[i].is_empty():
		return
	held = i
	k.heat_up = 0.0
	if loud:
		_since["el"] = 0.0
		belt[i].flash = 0.3
		k.fire_wait = minf(k.fire_wait, 0.08)
		k.play("dll_takas", 1.4)
		k.fx.word(k._feet() + Vector2(0, -80), title_of(belt[i]), tint_of(belt[i].kind), 11, 0.7)


# ---------------------------------------------------------------- adım

func step(delta: float) -> void:
	k.fx.visible = true
	_budget = 6
	slow = maxf(0.0, slow - delta)
	_gap = maxf(0.0, _gap - delta)
	_ready_in = maxf(0.0, _ready_in - delta)
	_box_age += delta
	_spark_wait -= delta
	_beam_on = maxf(0.0, _beam_on - delta)
	for id: String in _rest:
		_rest[id] = maxf(0.0, _rest[id] - delta)
	for id: String in _since:
		_since[id] += delta
	if k.roll > 0.0:
		_since["takla"] = 0.0
	if k._ducked():
		_ducked += delta
		if _ducked > 0.4:
			_since["siper"] = 0.0
	else:
		_ducked = 0.0
	for one in belt:
		if not one.is_empty():
			one.flash = maxf(0.0, float(one.flash) - delta)
	if k.pad.fill:
		_next_gun()
	elif k.pad.digit > 0:
		draw_gun(k.pad.digit - 1)
	if k.lv("silah") > _seen_lv:
		boxes = mini(MOST_BOXES, boxes + k.lv("silah") - _seen_lv)
		_seen_lv = k.lv("silah")
		_started = true
		pack()
	if int(k.clock * 60.0) % 30 == 0:
		evolve()
	if can_open():
		open()
		return
	for i in range(_zaps.size() - 1, -1, -1):
		_zaps[i].left -= delta
		if _zaps[i].left <= 0.0:
			_zaps.remove_at(i)
	if not tour.is_empty() and mag.is_empty() and _acts.is_empty() and _gap <= 0.0:
		mag.assign((tour.pop_front() as String).split("+"))
		_ready_in = 0.8
	mute += 1
	_step_booms(delta)
	_step_pulls(delta)
	_step_acts(delta)
	mute -= 1


func _step_booms(delta: float) -> void:
	for i in range(_booms.size() - 1, -1, -1):
		var boom := _booms[i]
		boom.left -= delta
		if boom.left <= 0.0:
			_booms.remove_at(i)
			k._blast(boom.x, boom.z, boom.wide, boom.hit, "me" if boom.has("sheep") else "patla")


func _step_pulls(delta: float) -> void:
	for i in range(_pulls.size() - 1, -1, -1):
		var pull := _pulls[i]
		pull.left -= delta
		for foe: Object in k.foes:
			if _free(foe) and foe.boss < 0 and foe.kind != "varil" and foe.held.is_empty() and Vector2(foe.x - pull.x, (foe.z - pull.z) * 240.0).length() < 470.0:
				foe.x = move_toward(foe.x, pull.x, 900.0 * delta)
				foe.z = move_toward(foe.z, pull.z, 4.0 * delta)
				foe.pin = maxf(foe.pin, 0.1)
		if pull.left <= 0.0:
			_pulls.remove_at(i)
			k._blast(pull.x, pull.z, 260.0 * k.reach(), pull.hit, "patla")
			k.jolt(2.5, 0.12)


# Vurulabilir mi?
func _free(foe: Object) -> bool:
	return not foe.gone and foe.sunk < 0.7 and foe.kind != "duello" and (foe.held.is_empty() or foe.up)


func _targets() -> Array:
	return k.foes.filter(func(foe: Object) -> bool: return _free(foe) and foe.kind != "varil")


func _zap(points: Array, tint: Color, life := 0.16) -> void:
	if not k.quiet and _zaps.size() < 40:
		_zaps.append({"points": PackedVector2Array(points), "left": life, "full": life, "tint": tint})


# ---------------------------------------------------------------- silahların kendi işi

## Yeni merminin silahına özgü alanları.
func dress(shot: Dictionary, kind: String, evo: bool) -> void:
	# Işık ve hortum mermi atmaz: ikinci namluları kâğıt atar.
	if kind in ["projektor", "supurge"]:
		kind = "yazici"
	var gun := info(kind)
	shot.gun = kind
	shot.evo = evo
	shot.pierce = 99 if evo and kind in ["zimba", "delgec"] else int(gun.get("pierce", 0))
	shot.fade = 1.2 if evo and kind == "delgec" else 0.85 if evo and kind == "zimba" else float(gun.get("fade", 1.0))
	shot.hops = int(gun.get("hops", 0))
	if kind == "seken+sipsak":
		shot.hops += int(tool().lv) / 2
	_shot_no += 1
	shot.gold = kind == "disket" and evo and _shot_no % 8 == 0


## Bütün Ofis her tanede dolaptan başka silah çeker.
func pick_kind() -> String:
	return GUNS.keys().pick_random() if tool().kind == "ofis" else str(tool().kind)


## Mermi atmayan son silahlar; true: atış burada bitti.
func beam(at: Vector2, hit: float) -> bool:
	var kind: String = tool().kind
	if kind not in ["projektor", "supurge"]:
		return false
	_beam_on = 0.2
	var wide := beam_wide()
	var from: Vector2 = k.muzzle
	direct = true
	for foe: Object in _targets():
		var area: Rect2 = k._foe_rect(foe)
		var near: Vector2 = at.clamp(area.position, area.end)
		if near.distance_to(at) > wide:
			continue
		if not foe.held.is_empty() and at.y > area.position.y + area.size.y * 0.45:
			continue
		if kind == "projektor":
			foe.pin = maxf(foe.pin, 0.16)
			k._hurt(foe, hit, area.has_point(at) and at.y < area.position.y + area.size.y * 0.36)
			continue
		if foe.boss < 0 and foe.held.is_empty():
			foe.x = lerpf(foe.x, (at.x - 320.0) * foe.z + k.cam, 0.3)
			foe.z = maxf(1.8, foe.z - 0.42)
			foe.pin = maxf(foe.pin, 0.12)
			if foe.z <= 1.9:
				k.fx.spores(k._middle(foe), from, tint_of(kind))
				k.play("gol_ham", 1.2, 60)
				k._hurt(foe, foe.hp + 1.0, false)
				_swallowed += 1
				continue
		k._hurt(foe, hit, false)
	direct = false
	# Işık ve hortum gelen mermiyi de alır.
	for bullet: Dictionary in k.bullets:
		if not bullet.mine and bullet.z > 1.1 and k._at(bullet.x, bullet.y, bullet.z).distance_to(at) < wide * 0.6 and _spark_wait <= 0.0:
			_spark_wait = 0.3
			k._deflect(bullet)
	if kind == "supurge" and _swallowed >= 5:
		_swallowed = 0
		k.fx.word(k._feet() + Vector2(0, -92), "PÜFFF!", tint_of(kind), 16)
		k.play("gol_gurk", 0.9)
		k.jolt(6.0, 0.25)
		for i in 5:
			var shot := {"aim": at + Vector2((i - 2) * 60.0, randf_range(-20, 20)), "z": 1.0, "dmg": hit * 7.0, "sheep": false, "second": false, "from": from, "spin": randf() * TAU, "seen": []}
			dress(shot, "keskin+patlak", false)
			k.shots.append(shot)
	return true


func beam_wide() -> float:
	return (50.0 if tool().kind == "projektor" else 82.0) * minf(1.6, k.reach()) * (1.0 + 0.06 * int(tool().lv))


## Mermi bir slop'a değdi (vuruşu _land yaptı).
func hit(shot: Dictionary, foe: Object, at: Vector2, amount: float) -> void:
	var evo: bool = shot.evo
	match str(shot.gun):
		"zimba":
			_pin(foe, 1.8 if evo else 1.0)
		"disket":
			if shot.gold:
				foe.gold = true
				k.fx.burst(at, RetroUI.ACCENT_AMBER, 6, 110.0)
		"faks":
			if evo and not shot.has("child"):
				var others := _targets().filter(func(other: Object) -> bool: return other != foe)
				others.shuffle()
				for other: Object in others.slice(0, 2):
					var paper := {"aim": k._middle(other), "z": maxf(1.0, other.z - 1.4), "dmg": amount * 0.6, "sheep": false, "second": false, "from": at, "spin": 0.0, "seen": [foe], "child": true}
					dress(paper, "faks", true)
					paper.hops = 0
					k.shots.append(paper)
		"modem":
			if evo and _spark_wait <= 0.0:
				for bullet: Dictionary in k.bullets:
					if not bullet.mine and bullet.z > 1.1:
						_spark_wait = 0.5
						_zap([at, k._at(bullet.x, bullet.y, bullet.z)], CINS.seken.tint)
						k._deflect(bullet)
						break
		"tost":
			if evo and _booms.size() < 16:
				_booms.append({"x": foe.x, "z": foe.z, "wide": 130.0 * k.reach(), "hit": amount * 0.6, "left": 0.4})
		"koyun":
			if evo and _booms.size() < 16:
				var others := _targets().filter(func(other: Object) -> bool: return other != foe)
				others.shuffle()
				for other: Object in others.slice(0, 2):
					_booms.append({"x": other.x, "z": other.z, "wide": 170.0 * k.reach(), "hit": amount * 0.7, "left": 0.32, "full": 0.32, "from": at, "sheep": true})
		"keskin+sipsak":
			foe.thread = 5.0
			k.fx.burst(at, tint_of("keskin+sipsak"), 2, 60.0)
		"keskin+patlak":
			k._blast(foe.x, foe.z, 110.0 * k.reach(), amount * 0.4)
		"seken+patlak":
			if _pulls.size() < 5:
				_pulls.append({"x": foe.x, "z": foe.z, "left": 0.42, "hit": amount * 1.5})
				k.play("gol_hop", 0.7, 100)
		"sipsak+patlak":
			_corn(foe, amount)


## Mermi bitti (dibe vardı ya da delecek gücü kalmadı); true: mermi yeniden yola çıktı.
func over(shot: Dictionary) -> bool:
	match str(shot.gun):
		"faks":
			if shot.hops > 0 and shot.z > k.FAR:
				var next: Object = k._nearest_foe(shot.aim, 9999.0)
				if next != null and next not in shot.seen:
					shot.hops -= 1
					shot.from = shot.aim
					shot.aim = k._middle(next)
					shot.z = maxf(1.0, next.z - 1.4)
					return true
		"keskin+patlak":
			var z: float = minf(shot.z, 6.4)
			k._blast((shot.aim.x - 320.0) * z + k.cam, z, 300.0 * k.reach(), shot.dmg * 0.7, "patla")
	return false


func _pin(foe: Object, seconds: float) -> void:
	if foe.boss < 0 and foe.held.is_empty() and foe.fight <= 0.0:
		foe.pin = maxf(foe.pin, seconds)


func _corn(foe: Object, amount: float) -> void:
	foe.corn += 1
	if foe.corn < 3 or _budget <= 0:
		return
	_budget -= 1
	foe.corn = 0
	var at: Vector2 = k._middle(foe)
	k.fx.burst(at, Color("fff2c0"), 14, 200.0, Vector2(0, -60))
	k.play("pit", 1.1, 50)
	for other: Object in _targets():
		if other != foe and Vector2(other.x - foe.x, (other.z - foe.z) * 240.0).length() < 260.0:
			other.corn = mini(2, other.corn + 1)
	k._blast(foe.x, foe.z, 190.0 * k.reach(), amount * 1.6)


## Dikilmiş slop vurulunca hepsi pay alır.
func share(foe: Object, amount: float) -> void:
	if _sharing or foe.thread <= 0.0:
		return
	_sharing = true
	for other: Object in k.foes.duplicate():
		if other != foe and not other.gone and other.thread > 0.0:
			k._hurt(other, amount * 0.4, false)
	_sharing = false


# ---------------------------------------------------------------- numara ve şarjör

## Oyuncunun mermisi bir slop'u devirdi: hangi numara sayılır? Az bulunan önce.
func killed(foe: Object, head: bool, at: Vector2) -> void:
	var one := tool()
	if foe.kind == "varil":
		return
	if not _started:
		_kills_first()
	if direct or mute == 0:
		one.xp = int(one.xp) + 1
		if int(one.lv) < MOST and int(one.xp) >= XP_AT[int(one.lv)]:
			_grow(held)
			evolve()
			pack()
	if not direct or mute > 0:
		return
	_heads = _heads + 1 if head else 0
	var quick: bool = _since["cifte"] < 0.3
	_since["cifte"] = 0.0
	var list: Array[String] = []
	for id: String in ["el", "takla", "kilpayi", "siper", "iade"]:
		if _since[id] < {"el": 1.0, "takla": 0.8, "kilpayi": 1.0, "siper": 0.8, "iade": 1.0}[id]:
			list.append(id)
	if foe.fight > 0.0:
		list.append("kavga")
	if foe.mode == "uc" or foe.mode == "ray" and foe.y > 15.0:
		list.append("hava")
	if foe.z > 5.0:
		list.append("uzak")
	if quick:
		list.append("cifte")
	if _heads >= 2:
		list.append("kafa")
	if k._event_id() == "yonetmen" and k.dir_trick in list:
		list.push_front(k.dir_trick)
	if TRICKS.has(foe.give):
		list.push_front(foe.give)
	elif foe.give.begins_with("cins:"):
		load_one(foe.give.trim_prefix("cins:"), at)
		return
	for id in list:
		if trick(id, at):
			return


## HEDEF USTA'nın kenarından uzanan slop: cinsi şarjöre doğrudan girer.
func load_one(cins: String, at: Vector2) -> void:
	if mag.size() >= 2:
		return
	if mag.is_empty():
		dir_big = false
	mag.append(cins)
	k.fx.word(at - Vector2(0, 26), CINS[cins].name, CINS[cins].tint, 12, 0.9)
	k.fx.spores(at, _mag_at(mag.size() - 1), CINS[cins].tint)
	k.play("dll_al", 1.2 + 0.25 * mag.size(), 60, -3.0)
	if mag.size() == 2:
		_ready_in = 0.35
		k.play("kilit", 1.6, 60, -4.0)


## Bu slop şimdi vurulsa şarjöre hangi cinsten mermi koyar? Boşsa sıradan.
func promise(foe: Object) -> String:
	if mag.size() >= 2 or foe.gone or foe.sunk > 0.5 or foe.kind == "varil" or not foe.held.is_empty():
		return ""
	if foe.give.begins_with("cins:"):
		return foe.give.trim_prefix("cins:")
	var id := ""
	if TRICKS.has(foe.give):
		id = foe.give
	elif foe.fight > 0.0:
		id = "kavga"
	elif foe.mode == "uc" or foe.mode == "ray" and foe.y > 15.0:
		id = "hava"
	elif foe.z > 5.0:
		id = "uzak"
	if id.is_empty() or id == last_trick or _rest.get(id, 0.0) > 0.0:
		return ""
	return TRICKS[id].cins


func _kills_first() -> void:
	if k.game.progress.feat("poligon") >= FIRST_BOX:
		_started = true
		drop_box()


## Numara yapıldı: şarjöre kendi cinsinden mermi koyar. Aynısı üst üste sayılmaz.
func trick(id: String, at: Vector2) -> bool:
	if mute > 0 or mag.size() >= 2 or _gap > 0.0 or _rest.get(id, 0.0) > 0.0 or id == last_trick:
		return false
	var row: Dictionary = TRICKS[id]
	last_trick = id
	_rest[id] = TRICK_REST
	_gap = TRICK_GAP
	if id == "kafa":
		_heads = 0
	tricks += 1
	if mag.is_empty():
		dir_big = false
	mag.append(row.cins)
	k.chain += 2.0
	k.fx.word(at - Vector2(0, 26), row.name, CINS[row.cins].tint, 12, 1.0)
	k.fx.spores(at, _mag_at(mag.size() - 1), CINS[row.cins].tint)
	k.note("num_" + id, at)
	k.play("dll_al", 1.2 + 0.25 * mag.size(), 60, -3.0)
	if k._event_id() == "yonetmen" and id == k.dir_trick:
		if mag.size() < 2:
			mag.append(row.cins)
		dir_big = true
		k.fx.word(at - Vector2(0, 42), "SAHNE TAMAM! BÜYÜK", RetroUI.ACCENT_AMBER, 13, 1.0)
		k.play("yuzde", 1.3, 60)
		k.dir_trick = k.wish()
	if mag.size() == 2:
		_ready_in = 0.35
		k.play("kilit", 1.6, 60, -4.0)
	return true


func loaded() -> bool:
	return mag.size() >= 2 and _ready_in <= 0.0


## Şarjör doluyken basılan tetik: ÖZEL ATIŞ.
func release(at: Vector2) -> void:
	var key := pair(mag[0], mag[1])
	var big := dir_big or cins_of(tool().kind).any(func(cins: String) -> bool: return cins in mag)
	dir_big = false
	last_big = big
	mag.clear()
	_gap = 1.4
	fire_special(key, at, big)


func fire_special(key: String, at: Vector2, big: bool) -> void:
	var row: Dictionary = SPECIALS[key]
	specials += 1
	last_special = row.id
	var fresh := not known("atis_" + str(row.id))
	var act := {"id": row.id, "t": 0.0, "big": 1.5 if big else 1.0, "aim": at, "n": 0, "wait": 0.0, "from": k.muzzle}
	k.note("atis_" + str(row.id), at)
	if fresh:
		k.shout(row.name, CINS[key.get_slice("+", 0)].tint)
	else:
		k.fx.word(Vector2(clampf(at.x, 90, 550), clampf(at.y - 44.0, 70, 260)), ("BÜYÜK " if big else "") + str(row.name), CINS[key.get_slice("+", 1)].tint, 15, 1.1)
	k.jolt(4.0, 0.2)
	k.kick = 1.0
	k.play("buyuk", 1.3, 100, -2.0)
	k.fx.ring(k.muzzle, CINS[key.get_slice("+", 0)].tint, 60.0, 0.3)
	match str(row.id):
		"bilardo":
			act.spot = k.muzzle
			act.seen = []
		"pinpon":
			act.balls = []
			for i in int(12 * act.big):
				act.balls.append({"x": k.px + randf_range(-60, 60), "y": 90.0, "z": 1.5, "vx": randf_range(-420, 420), "vy": randf_range(120, 420), "vz": randf_range(1.6, 4.2), "rest": 0.0})
		"catapat", "karpuz":
			act.z = clampf(k._depth_under(at), 2.0, 5.6)
			act.x = (at.x - 320.0) * act.z + k.cam
			if row.id == "catapat":
				act.spots = []
				var count := int(12 * act.big)
				act.spots.append(Vector2(act.x, act.z))
				var goals := _targets()
				if not goals.is_empty() and count > 1:
					var near: Object = goals[0]
					var best := INF
					for foe: Object in goals:
						var gap: float = k._middle(foe).distance_squared_to(at)
						if gap < best:
							best = gap
							near = foe
					act.spots.append(Vector2(near.x, clampf(near.z, 1.9, 6.6)))
				while act.spots.size() < count:
					act.spots.append(Vector2(act.x + randf_range(-430, 430), clampf(act.z + randf_range(-1.3, 1.3), 1.9, 6.6)))
		"herkese":
			for bullet: Dictionary in k.bullets:
				if not bullet.mine and not bullet.has("sheep"):
					k._send_back(bullet, 6.0)
			var goals := _targets()
			goals.shuffle()
			for i in int(6 * act.big):
				if goals.is_empty() or k.bullets.size() > 40:
					break
				var bullet := {"x": k.px + (i - 2.5) * 40.0, "y": 60.0, "z": 1.2, "vx": 0.0, "vy": 0.0, "vz": 0.0, "owner": goals[i % goals.size()], "mine": false, "wool": false}
				k._send_back(bullet, 6.0)
				k.bullets.append(bullet)
			k.play("cit", 0.7)
		"mola":
			slow = 4.0 * act.big
			k.play("yavas")
	_acts.append(act)


# Özel atışın birim vuruşu.
func _force(act: Dictionary) -> float:
	return k._might() * float(act.big)


func _strike(foe: Object, amount: float, head := false) -> void:
	k.fx.burst(k._middle(foe), RetroUI.TEXT_LIGHT, 4, 120.0)
	k._hurt(foe, amount, head)


func _step_acts(delta: float) -> void:
	for i in range(_acts.size() - 1, -1, -1):
		var act := _acts[i]
		act.t += delta
		act.wait -= delta
		if _step_act(act, delta):
			_acts.remove_at(i)


## true: bitti.
func _step_act(act: Dictionary, delta: float) -> bool:
	var force := _force(act)
	match str(act.id):
		"bilardo":
			while act.wait <= 0.0:
				act.wait += 0.08
				act.n += 1
				var best: Object = null
				var far := INF
				for foe: Object in _targets():
					var gap: float = k._middle(foe).distance_to(act.spot)
					if foe not in act.seen and gap < far:
						far = gap
						best = foe
				if best == null or act.n > int(7 * act.big):
					return true
				act.seen.append(best)
				var at: Vector2 = k._middle(best) - Vector2(0, k._foe_rect(best).size.y * 0.25)
				_zap([act.spot, at], CINS.keskin.tint, 0.5)
				act.spot = at
				k.play("cit", 1.0 + 0.09 * act.n, 20)
				_strike(best, force * 5.0, true)
		"igne":
			var before: float = act.n
			act.n = 660.0 * act.t / 0.75
			for foe: Object in _targets():
				var x: float = k._middle(foe).x
				if x >= before - 10.0 and x < act.n - 10.0:
					_pin(foe, 1.2)
					_strike(foe, force * 4.0)
			k.play("tirnak", 1.5, 50)
			return act.t > 0.75
		"koridor":
			while act.wait <= 0.0:
				act.wait += 0.07
				var z: float = 1.8 + 0.62 * act.n
				act.n += 1
				if z > 6.8:
					return true
				k._blast((act.aim.x - 320.0) * z + k.cam, z, 260.0, force * 4.0, "patla")
				k.jolt(3.0, 0.1)
		"pinpon":
			for ball: Dictionary in act.balls:
				ball.x += ball.vx * delta
				ball.y += ball.vy * delta
				ball.z += ball.vz * delta
				ball.vy -= 900.0 * delta
				ball.rest -= delta
				if ball.y < 12.0:
					ball.y = 12.0
					ball.vy = randf_range(330, 470)
				if ball.z > 6.6 and ball.vz > 0.0 or ball.z < 1.6 and ball.vz < 0.0:
					ball.vz = -ball.vz
				if absf(ball.x) > 620.0:
					ball.vx = -signf(ball.x) * absf(ball.vx)
				if ball.rest > 0.0:
					continue
				for foe: Object in k.foes:
					if _free(foe) and absf(foe.z - ball.z) < 0.25 and absf(foe.x - ball.x) < 85.0 and ball.y < foe.y + foe.tall * foe.swell:
						ball.rest = 0.16
						ball.vx = -ball.vx + randf_range(-160, 160)
						ball.vz = -ball.vz if randf() < 0.5 else ball.vz
						k.play("kon", 1.6, 40)
						_strike(foe, force * 1.8)
						break
			return act.t > 3.2
		"fisek":
			if act.t < 0.35:
				return false
			while act.wait <= 0.0:
				act.wait = maxf(act.wait, -0.09) + 0.09
				act.n += 1
				if act.n > int(8 * act.big):
					return true
				var goals := _targets()
				if goals.is_empty():
					return true
				var foe: Object = goals.pick_random()
				var at: Vector2 = k._middle(foe)
				_zap([Vector2(320, 48), at], [CINS.seken.tint, CINS.patlak.tint, RetroUI.ACCENT_AMBER][act.n % 3], 0.3)
				k.fx.burst(at, Color.from_hsv(randf(), 0.7, 1.0), 16, 220.0)
				k._blast(foe.x, foe.z, 200.0, force * 3.4, "patla")
		"catapat":
			if act.t < 0.3:
				return false
			while act.wait <= 0.0:
				act.wait = maxf(act.wait, -0.07) + 0.07
				if act.n >= act.spots.size():
					return true
				var spot: Vector2 = act.spots[act.n]
				act.n += 1
				k._blast(spot.x, spot.y, 185.0, force * 2.6, "pit")
		"sansur":
			if act.n == 0 and act.t > 0.12:
				act.n = 1
				k.play("tokat", 0.7)
				for foe: Object in _targets():
					var area: Rect2 = k._foe_rect(foe)
					if act.aim.y + 9.0 * act.big > area.position.y and act.aim.y - 9.0 * act.big < area.end.y:
						_strike(foe, force * 8.0, true)
			return act.t > 0.8
		"mola":
			return slow <= 0.0
		"karpuz":
			if act.n == 0 and act.t > 0.5:
				act.n = 1
				var at: Vector2 = k._at(act.x, 40, act.z)
				k.fx.burst(at, Color("ff4a5a"), 40, 320.0, Vector2(0, -80))
				k.fx.burst(at, Color("3f9a3a"), 18, 260.0)
				k.jolt(10.0, 0.4)
				k._blast(act.x, act.z, 700.0 * minf(1.3, act.big), force * 9.0, "patla")
				for i in 7:
					_booms.append({"x": act.x + randf_range(-480, 480), "z": clampf(act.z + randf_range(-1.5, 1.5), 1.9, 6.6), "wide": 180.0, "hit": force * 2.4, "left": 0.25 + 0.09 * i})
			return act.t > 0.7
		_:
			return act.t > 0.5
	return false


# ---------------------------------------------------------------- robot

## Orta karar oyuncu: işine yarayan balonu vurur, arada silah değiştirir. true: bu karede başka iş yapmaz.
func bot(delta: float) -> bool:
	if show_left > 0.0:
		return true
	if not offer.is_empty():
		if offer_age > 1.4:
			var best := -1.0
			for n in offer.size():
				var worth := 9.0 + randf() if offer[n].kind == "bant" else float({"ayni": 3.0, "koy": 4.0, "besle": 2.5, "degis": 1.0}.get(what_if(offer[n].kind).act, 0.0)) + randf() * 2.5
				if offer[n].kind == "bant" and LASTS.has(offer[n].key):
					worth += 5.0
				if worth > best:
					best = worth
					k.pad.digit = n + 1
		return true
	_bot_wait -= delta
	if _bot_wait <= 0.0:
		_bot_wait = randf_range(5.0, 9.0)
		k.pad.fill = true
	return false


# ---------------------------------------------------------------- çizim: simgeler

func icon(kind: String, evo: bool, at: Vector2, size: float, tint := Color.WHITE, turn := 0.0) -> void:
	k.stamp("poligon_silah", frame_of(kind, evo), at, size / (30.0 * W3Art.PX), tint, turn)


static func frame_of(kind: String, evo: bool) -> int:
	if GUNS.has(kind):
		return GUNS.keys().find(kind) + (GUNS.size() if evo else 0)
	return 16 + MIXES.keys().find(kind) if MIXES.has(kind) else 22 + LASTS.keys().find(kind)


func cins_icon(cins: String, at: Vector2, size: float, tint := Color.WHITE) -> void:
	k.stamp("poligon_atis", ORDER.find(cins), at, size / (30.0 * W3Art.PX), tint)


## Eldeki silah; dönüşü ve aynalamayı _draw_gun ayarlamıştır.
func draw_held(red: bool) -> void:
	var page := W3Art.texture("poligon_silah")
	if page == null:
		return
	var from := W3Art.cell("poligon_silah", frame_of(tool().kind, tool().evo))
	var size := 44.0 + 14.0 * minf(0.4, tool().flash)
	k.draw_texture_rect_region(page, Rect2(Vector2(-14, -size * 0.55), Vector2(size, size)), from, Color(1.0, 0.55, 0.45) if red else Color.WHITE)


# ---------------------------------------------------------------- çizim: salon

## Slop'un üstünde kalanlar: zımba teli, ip, mısır, altın.
func draw_marks(foe: Object, area: Rect2) -> void:
	# Şarjörü dolduracak slop'un başında cinsinin simgesi durur; bir anda en çok üçü.
	if _badge_at != k.clock:
		_badge_at = k.clock
		_badges = 0
	var cins := promise(foe) if _started and not k.duel_on else ""
	if not cins.is_empty() and (_badges < 3 or foe.mode == "kenar"):
		_badges += 1
		var size := 20.0 if foe.mode == "kenar" else 13.0
		var top := Vector2(area.get_center().x, maxf(58.0, area.position.y - size * 0.6 - 2.0 - absf(sin(k.clock * 5.0)) * 2.0))
		k.draw_circle(top, size * 0.62 + 1.5, RetroUI.INK_BLACK)
		k.draw_circle(top, size * 0.62, CINS[cins].tint)
		k.draw_circle(top, size * 0.5, RetroUI.HEADER_DARK)
		cins_icon(cins, top, size)
	if foe.pin > 0.2 and foe.kind != "varil":
		var tall := maxf(2.0, area.size.y * 0.08)
		for side: float in [0.28, 0.72]:
			var spot := Vector2(area.position.x + area.size.x * side, area.end.y - tall)
			k.draw_rect(Rect2(spot - Vector2(tall, 0), Vector2(tall * 2.0, tall)).grow(1.0), RetroUI.INK_BLACK)
			k.draw_rect(Rect2(spot - Vector2(tall, 0), Vector2(tall * 2.0, tall)), RetroUI.TEXT_LIGHT)
	if foe.gold:
		k.draw_arc(area.get_center(), area.size.y * 0.55, k.clock * 4.0, k.clock * 4.0 + 4.6, 18, RetroUI.ACCENT_AMBER, 1.5)
	for i in foe.corn:
		var spot := area.position + area.size * Vector2(0.35 + 0.3 * i, 0.42 + 0.14 * (i % 2))
		k.draw_circle(spot, maxf(2.5, area.size.y * 0.1) + 1.0, RetroUI.INK_BLACK)
		k.draw_circle(spot, maxf(2.5, area.size.y * 0.1), Color("fff2c0"))


## Slop'ların ve mermilerin üstü.
func draw_high() -> void:
	# İpler.
	var sewn: Array = k.foes.filter(func(foe: Object) -> bool: return not foe.gone and foe.thread > 0.0)
	sewn.sort_custom(func(a: Object, b: Object) -> bool: return a.x / a.z < b.x / b.z)
	for i in range(1, sewn.size()):
		var a: Vector2 = k._middle(sewn[i - 1])
		var b: Vector2 = k._middle(sewn[i])
		var sag := (a + b) * 0.5 + Vector2(0, 7.0 + 3.0 * sin(k.clock * 7.0 + i))
		k.draw_polyline(PackedVector2Array([a, sag, b]), RetroUI.INK_BLACK, 4.0)
		k.draw_polyline(PackedVector2Array([a, sag, b]), RetroUI.ACCENT_RED, 2.0)
	for pull in _pulls:
		var at: Vector2 = k._at(pull.x, 60, pull.z)
		for i in 4:
			var r := fposmod(1.0 - k.clock * 2.6 + i * 0.25, 1.0)
			k.draw_arc(at, 12.0 + 300.0 * r / pull.z, 0, TAU, 26, Color(tint_of("seken+patlak"), 0.7 * (1.0 - r)), 2.0)
		icon("seken+patlak", false, at - Vector2(0, 8), 90.0 / pull.z)
	for boom in _booms:
		if boom.has("sheep"):
			var t: float = 1.0 - boom.left / boom.full
			var at: Vector2 = (boom.from as Vector2).lerp(k._at(boom.x, 60, boom.z), t) - Vector2(0, sin(t * PI) * 40.0)
			k.stamp("koyun", 0, at, 3.2 / boom.z, Color.WHITE, t * 12.0)
	if _beam_on > 0.0:
		_draw_beam()
	for act in _acts:
		_draw_act(act)
	for zap in _zaps:
		var fade: float = zap.left / zap.full
		k.draw_polyline(zap.points, Color(RetroUI.INK_BLACK, fade), 6.0)
		k.draw_polyline(zap.points, Color(zap.tint, fade), 4.0)
		k.draw_polyline(zap.points, Color(1, 1, 1, fade), 1.5)


func _draw_beam() -> void:
	var from: Vector2 = k.muzzle
	var at: Vector2 = k.pad.aim
	if at.distance_squared_to(from) < 0.001:
		return
	var wide := beam_wide()
	var side: Vector2 = (at - from).orthogonal().normalized()
	var tint := tint_of(tool().kind)
	if tool().kind == "projektor":
		var glow := minf(1.0, _beam_on * 8.0)
		k.draw_colored_polygon(PackedVector2Array([from + side * 3.0, at + side * wide, at - side * wide, from - side * 3.0]), Color(tint, 0.3 * glow))
		k.draw_circle(at, wide, Color(tint, 0.3 * glow))
		k.draw_arc(at, wide, 0, TAU, 30, Color(tint, 0.9 * glow), 2.0)
		# Sunumun kendisi.
		var page := Rect2(at - Vector2(wide * 0.62, wide * 0.44), Vector2(wide * 1.24, wide * 0.88))
		k.draw_rect(page, Color(1, 1, 1, 0.22 * glow))
		for i in 4:
			var tall := page.size.y * (0.25 + 0.6 * absf(sin(k.clock * 2.0 + i * 1.3)))
			k.draw_rect(Rect2(page.position.x + page.size.x * (0.12 + i * 0.2), page.end.y - tall, page.size.x * 0.13, tall), Color([RetroUI.ACCENT_RED, RetroUI.ACCENT_GREEN, RetroUI.ACCENT_AMBER, RetroUI.SHIELD_BLUE][i], 0.5 * glow))
		return
	for i in 7:
		var t := fposmod(1.0 - k.clock * 2.4 + i / 7.0, 1.0)
		var mid := from.lerp(at, t)
		k.draw_arc(mid, 4.0 + wide * t, 0, TAU, 24, Color(tint, 0.75 * (1.0 - t * 0.6)), 2.5)
	for i in 9:
		var t := fposmod(1.0 - k.clock * 3.1 + i * 0.137, 1.0)
		k.draw_rect(Rect2(from.lerp(at, t) + Vector2.from_angle(i * 2.0 + k.clock * 9.0) * wide * t * 0.8, Vector2(3, 3)), RetroUI.TEXT_LIGHT)


func _draw_act(act: Dictionary) -> void:
	match str(act.id):
		"igne":
			for i in 16:
				var x: float = act.n - i * 9.0
				var y := 40.0 + fposmod(i * 71.0 + k.clock * 900.0, 270.0)
				k.draw_line(Vector2(x, y - 34.0), Vector2(x, y), RetroUI.INK_BLACK, 4.0)
				k.draw_line(Vector2(x, y - 34.0), Vector2(x, y), CINS.keskin.tint, 2.0)
				k.draw_rect(Rect2(x - 2, y - 38, 4, 5), CINS.sipsak.tint)
			k.draw_rect(Rect2(act.n - 150.0, 22, 150, 320), Color(CINS.keskin.tint, 0.08))
		"koridor":
			var far: Vector2 = Vector2(act.aim.x, k._at(0, 0, k.FAR).y)
			k.draw_colored_polygon(PackedVector2Array([far + Vector2(-8, 0), far + Vector2(8, 0), Vector2(act.aim.x + 60.0, 345), Vector2(act.aim.x - 60.0, 345)]), Color(CINS.patlak.tint, 0.3))
		"pinpon":
			for ball: Dictionary in act.balls:
				var at: Vector2 = k._at(ball.x, ball.y, ball.z)
				var r: float = 17.0 / ball.z
				k._oval(k._at(ball.x, 0, ball.z), Vector2(r, r * 0.3), Color(0, 0, 0, 0.35))
				k.draw_circle(at, r + 1.5, RetroUI.INK_BLACK)
				k.draw_circle(at, r, Color("ffb44a"))
				k.draw_circle(at - Vector2(r, r) * 0.3, r * 0.35, Color.WHITE)
		"fisek":
			if act.t < 0.35:
				var at: Vector2 = (act.from as Vector2).lerp(Vector2(320, 48), act.t / 0.35)
				for i in 5:
					k.draw_circle(at + Vector2(randf_range(-4, 4), i * 7.0), 5.0 - i * 0.8, Color(CINS.patlak.tint, 0.8 - i * 0.14))
				k.draw_circle(at, 6.0, CINS.seken.tint)
			else:
				for i in 14:
					var way := Vector2.from_angle(i * TAU / 14.0 + k.clock * 3.0)
					k.draw_line(Vector2(320, 48) + way * 10.0, Vector2(320, 48) + way * (26.0 + 10.0 * sin(k.clock * 20.0 + i)), Color.from_hsv(i / 14.0, 0.7, 1.0), 2.5)
		"catapat":
			for i in range(act.n, act.spots.size()):
				var spot: Vector2 = act.spots[i]
				var drop := maxf(0.0, 1.0 - act.t / 0.3)
				var at: Vector2 = k._at(spot.x, 14.0 + 300.0 * drop, spot.y)
				var r := 13.0 / spot.y
				k.draw_circle(at, r + 1.5, RetroUI.INK_BLACK)
				k.draw_circle(at, r, CINS.patlak.tint)
				k.draw_rect(Rect2(at - Vector2(1, r + 4), Vector2(2, 4)), CINS.sipsak.tint if int(k.clock * 16.0 + i) % 2 == 0 else Color.WHITE)
		"sansur":
			var open := clampf(act.t * 9.0, 0.0, 1.0) * clampf((0.8 - act.t) * 6.0, 0.0, 1.0)
			var tall: float = 18.0 * act.big * open
			var bar := Rect2(-12, act.aim.y - tall * 0.5, 664, tall)
			if tall > 1.0:
				k.draw_rect(bar.grow(1.5), CINS.keskin.tint)
				k.draw_rect(bar, RetroUI.INK_BLACK)
				if open > 0.8:
					for i in 5:
						k.text(Vector2(60 + i * 132, act.aim.y + 4), "SANSÜR", 11, Color.WHITE, true, 0)
		"mola":
			k.draw_rect(Rect2(-12, 22, 664, 350), Color(1.0, 0.72, 0.3, 0.12 * minf(1.0, slow)))
			var at := Vector2(320, 86)
			# İnce belli bardak.
			k.draw_colored_polygon(PackedVector2Array([at + Vector2(-9, -12), at + Vector2(9, -12), at + Vector2(6, 0), at + Vector2(9, 12), at + Vector2(-9, 12), at + Vector2(-6, 0)]), RetroUI.INK_BLACK)
			k.draw_colored_polygon(PackedVector2Array([at + Vector2(-7, -8), at + Vector2(7, -8), at + Vector2(4, 0), at + Vector2(7, 10), at + Vector2(-7, 10), at + Vector2(-4, 0)]), Color("c8401c"))
			for i in 3:
				k.draw_circle(at + Vector2(-5 + i * 5 + sin(k.clock * 3.0 + i) * 2.0, -17.0 - fposmod(k.clock * 8.0 + i * 4.0, 12.0)), 1.6, Color(1, 1, 1, 0.5))
			k.gauge(Rect2(300, 104, 40, 3), slow / 6.0, CINS.sipsak.tint)
		"karpuz":
			if act.n == 0:
				var fall: float = pow(act.t / 0.5, 2.0)
				var at: Vector2 = k._at(act.x, 700.0 * (1.0 - fall) + 90.0, act.z)
				var r: float = 150.0 / act.z
				k._oval(k._at(act.x, 0, act.z), Vector2(r * 1.4 * fall + 2.0, r * 0.35 * fall + 1.0), Color(0, 0, 0, 0.5))
				k.draw_circle(at, r + 2.0, RetroUI.INK_BLACK)
				k.draw_circle(at, r, Color("3f9a3a"))
				for i in 4:
					k.draw_arc(at + Vector2((i - 1.5) * r * 0.45, 0), r * 0.75, -1.2, 1.2, 8, Color("1f5f2a"), maxf(1.5, r * 0.1))
				k.draw_circle(at - Vector2(r, r) * 0.4, r * 0.18, Color(1, 1, 1, 0.6))


## Merminin görünüşü; true: burada çizildi.
func draw_shot(shot: Dictionary, back: Vector2, at: Vector2, size: float) -> bool:
	match str(shot.gun):
		"keskin+seken":
			k.draw_line(shot.from, at, Color(tint_of(shot.gun), 0.35), 6.0)
			k.draw_line(shot.from, at, tint_of(shot.gun), 3.0)
			k.draw_line(shot.from, at, Color.WHITE, 1.0)
		"keskin+sipsak":
			k.draw_line(shot.from, at, Color(RetroUI.ACCENT_RED, 0.5), 1.5)
			k.draw_line(back, at, RetroUI.INK_BLACK, 4.0 * size + 1.0)
			k.draw_line(back, at, Color.WHITE, 2.0 * size + 0.5)
		"keskin+patlak":
			for i in 4:
				k.draw_circle(at.lerp(back, 0.4 + i * 0.4), (9.0 - i * 1.6) * size, Color(1.0, 0.6 - i * 0.1, 0.2, 0.7 - i * 0.14))
			k._chip(at, Vector2(20, 13) * size, Color("e8b84a"), (at - back).angle())
		"seken+sipsak":
			k.draw_circle(at, 8.0 * size + 1.5, RetroUI.INK_BLACK)
			k.draw_circle(at, 8.0 * size, tint_of(shot.gun))
			k.draw_arc(at, 6.0 * size, shot.spin, shot.spin + 2.4, 8, Color.WHITE, 1.5)
		"seken+patlak":
			k.draw_line(back, at, RetroUI.INK_BLACK, 5.0 * size + 1.0)
			k.draw_line(back, at, Color("d9a566"), 3.0 * size)
			k.draw_circle(at, 9.0 * size + 1.5, RetroUI.INK_BLACK)
			k.draw_circle(at, 9.0 * size, Color("e0492f"))
		"sipsak+patlak":
			k.draw_circle(at, 6.0 * size + 1.5, RetroUI.INK_BLACK)
			k.draw_circle(at, 6.0 * size, Color("ffd23f"))
		_:
			return false
	return true


# ---------------------------------------------------------------- çizim: gösterge

func _mag_at(n: int) -> Vector2:
	return Vector2(160 + n * 28, 338)


func draw_hud() -> void:
	draw_belt()
	# Şarjör: iki yuva, dolunca ne çıkacağı.
	var full := mag.size() >= 2
	var beat := 0.5 + 0.5 * sin(k.clock * 14.0)
	k.draw_rect(Rect2(143, 324, 62, 28), RetroUI.INK_BLACK)
	k.draw_rect(Rect2(145, 326, 58, 24), RetroUI.ACCENT_AMBER.lerp(RetroUI.HEADER_DARK, beat) if full else RetroUI.HEADER_DARK)
	for n in 2:
		var at := _mag_at(n)
		k.draw_circle(at, 11.0, RetroUI.INK_BLACK)
		if n < mag.size():
			cins_icon(mag[n], at, 21.0 + (2.0 * beat if full else 0.0))
		else:
			k.draw_circle(at, 9.0, Color("2c2440"))
	if full:
		var row: Dictionary = SPECIALS[pair(mag[0], mag[1])]
		k.text(Vector2(174, 320), row.name if known("atis_" + str(row.id)) else "ÖZEL ATIŞ: ???", 9, RetroUI.ACCENT_AMBER)
	elif mag.size() == 1:
		k.text(Vector2(174, 320), "BİR NUMARA DAHA", 8, RetroUI.TEXT_LIGHT)
	else:
		k.text(Vector2(174, 320), "ŞARJÖR", 8, RetroUI.TEXT_DIM)
	# Nişangâhın yanında da görünür: göz hep oradadır.
	for n in mag.size():
		var at: Vector2 = k.pad.aim + Vector2(16 + n * 9, 15)
		k.draw_circle(at, 4.5, RetroUI.INK_BLACK)
		k.draw_circle(at, 3.2 + (0.8 * beat if full else 0.0), CINS[mag[n]].tint)
	if k._event_id() != "yonetmen":
		_draw_tip()
	elif TRICKS.has(k.dir_trick):
		var want_row: Dictionary = TRICKS[k.dir_trick]
		var words := "ŞARJÖR DOLU: ÖNCE ATEŞ ET!" if full else "YÖNETMEN: " + str(want_row.short)
		var wide: float = k.BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 18.0
		# Olay şeridinin altında: ortada özel atış adları geçer.
		var box_area := Rect2(8, 61, wide, 17)
		k.draw_rect(box_area.grow(1.5), RetroUI.ACCENT_AMBER if int(k.clock * 8.0) % 2 == 0 else RetroUI.INK_BLACK)
		k.draw_rect(box_area, RetroUI.HEADER_DARK)
		k.text(Vector2(17, 73), words, 10, CINS[want_row.cins].tint, false, 0)


## Daha hiç özel atış yapmamış oyuncuya sıradaki kolay numara.
func _draw_tip() -> void:
	if not _started or k.duel_on or k.yol.active or SPECIALS.values().any(func(row: Dictionary) -> bool: return known("atis_" + str(row.id))):
		return
	var easy: Array = ["hava", "cifte", "uzak", "kavga"].filter(func(id: String) -> bool: return id != last_trick)
	var words := "NUMARA YAP: " + str(TRICKS[easy[int(k.clock / 4.0) % easy.size()]].short)
	if mag.size() == 1:
		words = "ŞARJÖRE BİR MERMİ DAHA: " + str(TRICKS[easy[int(k.clock / 4.0) % easy.size()]].short)
	elif mag.size() >= 2:
		words = "ŞARJÖR DOLU: ATEŞ ET!"
	var wide: float = k.BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 16.0
	var area := Rect2(roundf(320.0 - wide * 0.5), 68, wide, 16)
	k.draw_rect(area.grow(1.5), RetroUI.INK_BLACK)
	k.draw_rect(area, RetroUI.ACCENT_AMBER)
	k.text(Vector2(320, 80), words, 10, RetroUI.INK_BLACK, true, 0)


func slot_area(i: int) -> Rect2:
	return Rect2(7 + i * 33, 297, 30, 25)


func draw_belt() -> void:
	for i in SLOTS:
		var area := slot_area(i)
		var one := belt[i]
		var on := i == held
		k.draw_rect(area.grow(2.0 if on else 1.0), RetroUI.ACCENT_AMBER if on else RetroUI.INK_BLACK)
		k.draw_rect(area, Color("4a3a5e") if on else RetroUI.HEADER_DARK)
		if one.is_empty():
			k.text(area.get_center() + Vector2(0, 4), str(i + 1), 9, RetroUI.TEXT_DIM, true, 0)
			continue
		icon(one.kind, one.evo, area.get_center() - Vector2(0, 1), 26.0 + 10.0 * minf(0.4, one.flash))
		var list := cins_of(one.kind)
		for n in list.size():
			k.draw_rect(Rect2(area.position.x + n * 30.0 / list.size(), area.end.y - 2, 30.0 / list.size(), 2), CINS[list[n]].tint)
		for n in int(one.lv):
			k.draw_rect(Rect2(area.position.x + 1 + n * 5, area.position.y + 1, 4, 3), RetroUI.INK_BLACK)
			k.draw_rect(Rect2(area.position.x + 1.5 + n * 5, area.position.y + 1.5, 3, 2), RetroUI.ACCENT_AMBER)
		if int(one.lv) < MOST:
			var from := float(XP_AT[int(one.lv) - 1])
			var span := maxf(1.0, float(XP_AT[int(one.lv)]) - from)
			var share := clampf((float(one.xp) - from) / span, 0.0, 1.0)
			k.draw_rect(Rect2(area.position.x, area.end.y + 1, area.size.x, 3), RetroUI.INK_BLACK)
			if share > 0.0:
				k.draw_rect(Rect2(area.position.x + 1, area.end.y + 2, (area.size.x - 2) * share, 1.5), RetroUI.ACCENT_GREEN)
	if belt.filter(func(one: Dictionary) -> bool: return not one.is_empty()).size() > 1:
		k.text(Vector2(107, 313), "[F]", 8, RetroUI.TEXT_LIGHT, false)
	if tool().kind == "supurge":
		k.text(Vector2(107, 303), "%d/5" % _swallowed, 9, tint_of("supurge"), false)


## Balondaki silahın alt satırı: seçersen ne olur?
func hint(card: Dictionary) -> Array:
	if card.kind == "bant":
		return ["BİR KILIF BOŞALIR", Color("7a2fb0")]
	var plan := what_if(card.kind)
	match str(plan.act):
		"ayni":
			var next := int(belt[plan.slot].lv) + 1
			if next >= EVOLVE and not bool(belt[plan.slot].evo):
				var need: String = GUNS[card.kind].up
				return ["EVRİMLEŞİR!" if k.lv(need) >= NEED else "EVRİM: %s Sv.%d" % [W3Kats.row("poligon", need).name, NEED], RetroUI.PEN_RED]
			return ["SENDE VAR: Sv.%d OLUR" % next, Color("23704a")]
		"besle":
			return ["%s BÜYÜR" % title_of(belt[plan.slot]), Color("23704a")]
		"koy":
			return ["BOŞ KILIFA", Color("23704a")]
	return ["%s GİDER" % title_of(belt[plan.slot]), RetroUI.PEN_RED]


func _fit(at: Vector2, words: String, size: int, room: float, tint: Color, line := 0) -> void:
	while size > 6 and k.BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > room:
		size -= 1
	k.text(at, words, size, tint, true, line)


func draw_busy() -> void:
	if show_left > 0.0:
		_draw_show()
		return
	if offer.is_empty():
		return
	k.draw_rect(Rect2(-12, 22, 664, 350), Color(0.06, 0.03, 0.1, 0.8))
	k.text(Vector2(320, 46), "SİLAH BALONLARI: BİRİNİ VUR", 15, RetroUI.ACCENT_AMBER)
	for n in offer.size():
		_draw_card(n)
	if rolls > 0:
		k.box(ROLL_AREA, RetroUI.PANEL_BEIGE if not ROLL_AREA.has_point(k.pad.aim) else RetroUI.ACCENT_AMBER)
		k.text(ROLL_AREA.get_center() + Vector2(0, 4), "[F] YENİLE", 9, RetroUI.TEXT_DARK, true, 0)
	k.text(Vector2(320, 284), "Sv.%d olan iki ayrı cins silahın varsa KOLİ BANDI iner: ikisi tek silah olur." % FUSE, 9, RetroUI.TEXT_LIGHT)
	draw_belt()
	k.text(Vector2(320, 340), "TIKLA ya da 1-3   SAĞ TIK: hiçbirini istemem", 9, RetroUI.TEXT_DIM)
	k._draw_sight()


func _draw_card(n: int) -> void:
	var card := offer[n]
	var tape_card: bool = card.kind == "bant"
	var rise := 1.0 - pow(1.0 - clampf(offer_age * 2.6 - n * 0.2, 0.0, 1.0), 3.0)
	var area := card_area(n)
	area.position.y -= 210.0 * (1.0 - rise)
	area.position += Vector2(0, sin(k.clock * 2.0 + n * 1.7) * 3.0)
	var hot := card_area(n).has_point(k.pad.aim)
	var tint: Color = Color("d79bff") if tape_card else tint_of(card.kind)
	var mid := Vector2(area.get_center().x, area.position.y + 48)
	# Balon, ipi ve altındaki etiket.
	k.draw_line(mid + Vector2(0, 46), Vector2(mid.x, area.position.y + 108), RetroUI.INK_BLACK, 2.0)
	k.draw_circle(mid, 48.0 if hot else 46.0, RetroUI.TEXT_LIGHT if hot else RetroUI.INK_BLACK)
	k.draw_circle(mid, 44.0, tint.darkened(0.25))
	k.draw_circle(mid - Vector2(3, 3), 38.0, tint.lightened(0.1))
	k.draw_circle(mid - Vector2(20, 22), 7.0, Color(1, 1, 1, 0.7))
	var paper := Rect2(area.position + Vector2(0, 104), Vector2(area.size.x, 80))
	k.box(paper, RetroUI.PANEL_BEIGE, 2.5 if hot else 1.5)
	k.draw_rect(Rect2(paper.position, Vector2(paper.size.x, 15)), tint.darkened(0.5))
	var words: String
	var head: String
	if tape_card:
		var last := LASTS.has(card.key)
		var got := known(("son_" if last else "kay_") + str(card.key))
		icon(belt[card.a].kind, belt[card.a].evo, mid - Vector2(17, 8), 44.0)
		icon(belt[card.b].kind, belt[card.b].evo, mid + Vector2(17, 10), 44.0)
		k.draw_set_transform(mid, -0.5)
		k.draw_rect(Rect2(-40, -6, 80, 12), Color("d8b070", 0.92))
		k.draw_rect(Rect2(-40, -6, 80, 3), Color("f0d8a0", 0.9))
		k.draw_set_transform(Vector2.ZERO)
		head = "KOLİ BANDI" if not last else "SON KOLİ BANDI"
		words = "%s: %s" % [info(card.key).name, info(card.key).text] if got else "İki silahını birbirine bantlar. Ne çıkacağını bantlayınca görürsün."
	else:
		icon(card.kind, false, mid, 66.0 + 2.0 * sin(k.clock * 5.0 + n))
		cins_icon(GUNS[card.kind].cins, mid + Vector2(33, 28), 24.0)
		head = GUNS[card.kind].name
		words = GUNS[card.kind].text
	_fit(paper.position + Vector2(paper.size.x * 0.5, 11), head, 10, paper.size.x - 26.0, RetroUI.TEXT_LIGHT, 2)
	k.text(paper.position + Vector2(9, 12), str(n + 1), 11, RetroUI.ACCENT_AMBER, true, 2)
	k.draw_multiline_string(k.THIN, paper.position + Vector2(6, 28), words, HORIZONTAL_ALIGNMENT_CENTER, paper.size.x - 12, 9, 3, RetroUI.TEXT_DARK)
	var tip := hint(card)
	k.draw_rect(Rect2(paper.position + Vector2(0, 64), Vector2(paper.size.x, 16)), Color(tip[1], 0.18))
	_fit(paper.position + Vector2(paper.size.x * 0.5, 76), tip[0], 9, paper.size.x - 8.0, tip[1])


## Bantlama anı: iki silah çarpışır, bant sarılır, yenisi çıkar.
func _draw_show() -> void:
	var t := 1.0 - show_left / SHOW
	var mid := Vector2(320, 170)
	k.draw_rect(Rect2(-12, 22, 664, 350), Color(0.06, 0.02, 0.1, 0.8))
	var row := info(show.key)
	var join := 0.36
	if t < join:
		var pull := 1.0 - pow(t / join, 3.0)
		for n in 2:
			var kind: String = show.a if n == 0 else show.b
			var at := mid + Vector2((-1.0 if n == 0 else 1.0) * (190.0 * pull + 12.0), sin(t * 40.0) * 3.0)
			for cins: String in cins_of(kind):
				k.draw_circle(at, 38.0, Color(CINS[cins].tint, 0.25))
			icon(kind, show.a_evo if n == 0 else show.b_evo, at, 66.0)
		# Bant iki silahın çevresine sarılır.
		for i in int(8.0 * t / join):
			k.draw_set_transform(mid, -0.7 + i * 0.4)
			k.draw_rect(Rect2(-60, -5, 120, 10), Color("d8b070", 0.75))
			k.draw_set_transform(Vector2.ZERO)
		return
	var age := (t - join) / (1.0 - join)
	var tints: Array = cins_of(show.key).map(func(cins: String) -> Color: return CINS[cins].tint)
	for i in 16:
		var a := i * TAU / 16.0 + age * 0.8
		k.draw_colored_polygon(PackedVector2Array([mid, mid + Vector2.from_angle(a - 0.09) * 260.0, mid + Vector2.from_angle(a) * 270.0, mid + Vector2.from_angle(a + 0.09) * 260.0]), Color(tints[i % tints.size()], 0.3))
	var pop := 1.0 + 0.6 * pow(maxf(0.0, 1.0 - age * 3.0), 2.0)
	k.draw_circle(mid, 56.0 * pop, Color(tints[0], 0.35))
	icon(show.key, false, mid, 104.0 * pop)
	k.text(mid + Vector2(0, -70), "SON KAYNAŞMA" if LASTS.has(show.key) else "BANTLANDI", 12, RetroUI.TEXT_LIGHT)
	k.text(mid + Vector2(0, 74), row.name, 22, RetroUI.ACCENT_AMBER)
	k.text(mid + Vector2(0, 92), row.text, 9, RetroUI.TEXT_LIGHT)
	if show.first:
		k.text(mid + Vector2(0, 110), "İLK KEZ! KATALOG'a yazıldı.", 10, RetroUI.ACCENT_GREEN)
	if age < 0.2:
		k.draw_rect(Rect2(-12, 22, 664, 350), Color(1, 1, 1, 0.9 * (1.0 - age * 5.0)))
