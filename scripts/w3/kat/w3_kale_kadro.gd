extends RefCounted
## BİZİM KALE KAÇTI'nın altındaki sistem: HUYLAR ve KADRO. Katın kendisi w3_kat_kale.gd.
## Zincir: 4 futbolcu huyu -> fileye SON giren iki kişi şutun ne yapacağını belirler: altı KARIŞIM, aynısından ikisi ÇİFT
## -> yutulan ve gol olan oyuncu huyunu büyütür -> Sv.3 + geliştirme EVRİM -> ikisi Sv.2 iken aynı karışım 6 kez daha yapılınca o ikisi TRANSFER olur, kendi başına oynar
## -> dört huyu tamamlayan iki transferi kulübede üst üste bırak: SON. Tek tarif yeri burasıdır: KATALOG ve denetim buradan okur.

const HUY: Array[String] = ["KAFACI", "ÇALIMCI", "YATAN", "HAKEM"]
const TINT: Array[Color] = [Color("ffb84a"), Color("5fd0ff"), Color("ff8fc8"), Color("c8e84a")]
const PAIRS := [[0, 1], [0, 2], [0, 3], [1, 2], [1, 3], [2, 3]]
## Evrim için gereken geliştirme (huyun sırasıyla).
const NEED: Array[String] = ["sut", "hiz", "kalaba", "islik"]
const XP: Array[int] = [0, 60, 260]
## Huylar gol attıkça sahaya çıkar.
const OPEN_AT: Array[int] = [0, 2, 6, 14]
const GLUE := 6
const MOST_SAVED := 3

const DEX: Array[Dictionary] = [
	{"id": "kar_0", "name": "SEKEN KAFA", "text": "Birinden ötekine sekti. Hepsi kafa topunu ona attı.", "rare": 2, "sheet": "kl_simge", "frame": 4},
	{"id": "kar_1", "name": "KAFA GÖZ YARILDI", "text": "Çarpıştılar. Dalgası kaleye kadar gitti.", "rare": 2, "sheet": "kl_simge", "frame": 5},
	{"id": "kar_2", "name": "İTİRAZ KORUSU", "text": "Bütün takım hakeme koştu. Hakem havada.", "rare": 2, "sheet": "kl_simge", "frame": 6},
	{"id": "kar_3", "name": "KAYARAK MÜDAHALE", "text": "Üç yöne kaydı. Çim özür bekliyor.", "rare": 2, "sheet": "kl_simge", "frame": 7},
	{"id": "kar_4", "name": "KART DESTESİ", "text": "Cebinden elli iki kart çıktı, hepsi kırmızı.", "rare": 2, "sheet": "kl_simge", "frame": 8},
	{"id": "kar_5", "name": "SEDYE GELDİ", "text": "Yaralıyı almaya geldi, sekiz sağlamla gitti.", "rare": 2, "sheet": "kl_simge", "frame": 9},
	{"id": "cift_0", "name": "DEV KAFA", "text": "Kafa büyüdü. Kaleci kenara çekildi.", "rare": 3, "sheet": "kl_simge", "frame": 10},
	{"id": "cift_1", "name": "VARDI YOKTU", "text": "Bir çalım attı, iki tane oldu.", "rare": 3, "sheet": "kl_simge", "frame": 11},
	{"id": "cift_2", "name": "TOPLU BAYILMA", "text": "Rüzgâr esti. Yirmi iki kişi yerde.", "rare": 3, "sheet": "kl_simge", "frame": 12},
	{"id": "cift_3", "name": "KART YAĞMURU", "text": "Hakem sinirlendi, hava durumu değişti.", "rare": 3, "sheet": "kl_simge", "frame": 13},
	{"id": "evrim_0", "name": "BALON KAFA", "text": "İçi hava dolu. Doktor şaşırmadı.", "rare": 3, "sheet": "kl_simge", "frame": 14},
	{"id": "evrim_1", "name": "DÖRT BACAK ÇALIM", "text": "İki bacağı kendi kendini çalımlıyor.", "rare": 3, "sheet": "kl_simge", "frame": 15},
	{"id": "evrim_2", "name": "OSCARLIK YATIŞ", "text": "Ödülü yerden aldı.", "rare": 3, "sheet": "kl_simge", "frame": 16},
	{"id": "evrim_3", "name": "ÇİFT KARTLI HAKEM", "text": "Sayması uzun sürüyor. Sayarken de kart veriyor.", "rare": 3, "sheet": "kl_simge", "frame": 17},
	{"id": "kay_0", "name": "ZİKZAK KAFA", "text": "Kafası sağa, kendisi sola gitti.", "rare": 4, "sheet": "kl_simge", "frame": 18},
	{"id": "kay_1", "name": "BAYGIN GOLCÜ", "text": "Uyurken üç gol attı. Uyandırmayın.", "rare": 4, "sheet": "kl_simge", "frame": 19},
	{"id": "kay_2", "name": "KAFADAN KARAR", "text": "Kural kitabını kafasında taşıyor. Kitap kalın.", "rare": 4, "sheet": "kl_simge", "frame": 20},
	{"id": "kay_3", "name": "KAYAN YILDIZ", "text": "Dilek tutma, hâlâ kayıyor.", "rare": 4, "sheet": "kl_simge", "frame": 21},
	{"id": "kay_4", "name": "TARAFLI HAKEM", "text": "Bizim taraf. Sonunda.", "rare": 4, "sheet": "kl_simge", "frame": 22},
	{"id": "kay_5", "name": "SAKAT DÜDÜK", "text": "Yerde yatıp düdük çalıyor. Faul kendisine.", "rare": 4, "sheet": "kl_simge", "frame": 23},
	{"id": "son_0", "name": "AÇ KALAN KALE", "text": "Kahvaltı etmemişti. Artık iki takımı da etti.", "rare": 5, "sheet": "kl_simge", "frame": 24},
	{"id": "son_1", "name": "MEKSİKA DALGASI", "text": "Tribün kalktı, saha da kalktı.", "rare": 5, "sheet": "kl_simge", "frame": 25},
	{"id": "son_2", "name": "TEK KALE MAÇ", "text": "İki kale el sıkıştı. Arada kalanlar gol.", "rare": 5, "sheet": "kl_simge", "frame": 26},
]
const RECIPES: Array[Dictionary] = [
	{"group": "HUY", "id": "huy_0", "how": "Baştan açık.", "name": "KAFACI", "does": "Topağı sektirir. Kafası file için ağır gelir.", "sheet": "kl_simge", "frame": 0},
	{"group": "HUY", "id": "huy_1", "how": "2 gol at.", "name": "ÇALIMCI", "does": "Hızlıdır, direkten kaçar. Topağı ikiye böler.", "sheet": "kl_simge", "frame": 1},
	{"group": "HUY", "id": "huy_2", "how": "6 gol at.", "name": "YATAN", "does": "Kale yaklaşınca kendi kendine düşer. Yerdekini toplamak kolaydır.", "sheet": "kl_simge", "frame": 2},
	{"group": "HUY", "id": "huy_3", "how": "14 gol at.", "name": "HAKEM", "does": "Kart gösterir, kartlı oyuncu iki kat öder.", "sheet": "kl_simge", "frame": 3},
	{"group": "KARIŞIM", "id": "kar_0", "how": "Fileye son giren ikisi KAFACI ile ÇALIMCI olsun, bırak."},
	{"group": "KARIŞIM", "id": "kar_1", "how": "Fileye son giren ikisi KAFACI ile YATAN olsun, bırak."},
	{"group": "KARIŞIM", "id": "kar_2", "how": "Fileye son giren ikisi KAFACI ile HAKEM olsun, bırak."},
	{"group": "KARIŞIM", "id": "kar_3", "how": "Fileye son giren ikisi ÇALIMCI ile YATAN olsun, bırak."},
	{"group": "KARIŞIM", "id": "kar_4", "how": "Fileye son giren ikisi ÇALIMCI ile HAKEM olsun, bırak."},
	{"group": "KARIŞIM", "id": "kar_5", "how": "Fileye son giren ikisi YATAN ile HAKEM olsun, bırak."},
	{"group": "ÇİFT", "id": "cift_0", "how": "Fileye son giren ikisi de KAFACI olsun, bırak."},
	{"group": "ÇİFT", "id": "cift_1", "how": "Fileye son giren ikisi de ÇALIMCI olsun, bırak."},
	{"group": "ÇİFT", "id": "cift_2", "how": "Fileye son giren ikisi de YATAN olsun, bırak."},
	{"group": "ÇİFT", "id": "cift_3", "how": "Fileye son giren ikisi de HAKEM olsun, bırak."},
	{"group": "EVRİM", "id": "evrim_0", "how": "KAFACI Sv.3 + YAYLI FİLE"},
	{"group": "EVRİM", "id": "evrim_1", "how": "ÇALIMCI Sv.3 + YAĞLI KRAMPON"},
	{"group": "EVRİM", "id": "evrim_2", "how": "YATAN Sv.3 + ŞİŞKİN KADRO"},
	{"group": "EVRİM", "id": "evrim_3", "how": "HAKEM Sv.3 + CİĞERLİ DÜDÜK"},
	{"group": "KAYNAŞMA", "id": "kay_0", "how": "KAFACI ve ÇALIMCI Sv.2 iken karışımlarını 6 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_1", "how": "KAFACI ve YATAN Sv.2 iken karışımlarını 6 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_2", "how": "KAFACI ve HAKEM Sv.2 iken karışımlarını 6 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_3", "how": "ÇALIMCI ve YATAN Sv.2 iken karışımlarını 6 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_4", "how": "ÇALIMCI ve HAKEM Sv.2 iken karışımlarını 6 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_5", "how": "YATAN ve HAKEM Sv.2 iken karışımlarını 6 kez daha yap."},
	{"group": "SON", "id": "son_0", "how": "Kulübede ZİKZAK KAFA kartını tut, SAKAT DÜDÜK kartının üstüne bırak."},
	{"group": "SON", "id": "son_1", "how": "Kulübede BAYGIN GOLCÜ kartını tut, TARAFLI HAKEM kartının üstüne bırak."},
	{"group": "SON", "id": "son_2", "how": "Kulübede KAFADAN KARAR kartını tut, KAYAN YILDIZ kartının üstüne bırak."},
]

var xp: Array[int] = [0, 0, 0, 0]
## Karışım başına dikiş: ikisi Sv.2 olduktan sonra kaç kez yapıldı.
var glue: Array[int] = [0, 0, 0, 0, 0, 0]
var evolved: Array[bool] = [false, false, false, false]
## Kadrodaki transferler (karışım numarası), en çok üç; yenisi en eskisini gönderir.
var saved: Array[int] = []
## Atılan gol: huyları açar, ilk dersi bitirir.
var runs := 0
## Kazanılan maç: rakibi, sahayı ve kaleciyi belirler.
var wins := 0


func rank(i: int) -> int:
	return 3 if xp[i] >= XP[2] else (2 if xp[i] >= XP[1] else 1)


## Sıradaki seviyeye ne kadar kaldı (0-1).
func share(i: int) -> float:
	var at := rank(i)
	return 1.0 if at >= 3 else float(xp[i] - XP[at - 1]) / float(XP[at] - XP[at - 1])


func opened() -> int:
	return OPEN_AT.filter(func(n: int) -> bool: return runs >= n).size()


## Fileye son giren iki huy ne olur: 0-5 karışım, 6-9 çift.
static func pair(a: int, b: int) -> int:
	return 6 + a if a == b else PAIRS.find([mini(a, b), maxi(a, b)])


static func entry_of(kind: int) -> String:
	return "kar_%d" % kind if kind < 6 else "cift_%d" % (kind - 6)


static func name_of(entry: String) -> String:
	for item in DEX:
		if item.id == entry:
			return item.name
	return ""


func mature(k: W3Kat) -> void:
	for i in 4:
		if not evolved[i] and rank(i) == 3 and k.has_up(NEED[i]):
			evolved[i] = true
			k.note("evrim_%d" % i)
			k.shout(HUY[i] + " > " + name_of("evrim_%d" % i), TINT[i])


## Yutulan ve gol olan oyuncu huyunu büyütür.
func gain(k: W3Kat, what: int, amount: int) -> void:
	var before := rank(what)
	xp[what] = mini(XP[2], xp[what] + amount)
	if rank(what) != before:
		k.shout("%s SV.%d" % [HUY[what], rank(what)], TINT[what])
		mature(k)


## Karışım yapıldı. Transfer çıkarsa true.
func sewn(k: W3Kat, kind: int) -> bool:
	if kind > 5 or kind in saved or rank(PAIRS[kind][0]) < 2 or rank(PAIRS[kind][1]) < 2:
		return false
	glue[kind] += 1
	if glue[kind] < GLUE:
		return false
	glue[kind] = 0
	saved.append(kind)
	if saved.size() > MOST_SAVED:
		saved.pop_front()
	k.note("kay_%d" % kind)
	return true


func pack() -> Dictionary:
	return {"xp": xp.duplicate(), "glue": glue.duplicate(), "saved": saved.duplicate(), "runs": runs, "wins": wins, "evolved": evolved.duplicate()}


static func _count(value: Variant, high: float) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value >= 0 and value <= high


## Bozuk kayıt kabul edilmez; katın sahibi o zaman sıfırdan başlar.
func unpack(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	for key: String in ["xp", "glue", "saved"]:
		if not data.get(key) is Array:
			return false
	if data.xp.size() != 4 or data.glue.size() != 6 or data.saved.size() > MOST_SAVED or not _count(data.get("runs"), 1e9) or not _count(data.get("wins"), 1e9):
		return false
	if not data.xp.all(func(n: Variant) -> bool: return _count(n, XP[2])) or not data.glue.all(func(n: Variant) -> bool: return _count(n, GLUE)) or not data.saved.all(func(n: Variant) -> bool: return _count(n, 5)):
		return false
	if data.has("evolved") and (not data.evolved is Array or data.evolved.size() != 4 or not data.evolved.all(func(n: Variant) -> bool: return n is bool)):
		return false
	saved.clear()
	for n: Variant in data.saved:
		if int(n) in saved:
			return false
		saved.append(int(n))
	for i in 4:
		xp[i] = int(data.xp[i])
		evolved[i] = data.evolved[i] if data.has("evolved") else false
	for i in 6:
		glue[i] = int(data.glue[i])
	runs = int(data.runs)
	wins = int(data.wins)
	return true
