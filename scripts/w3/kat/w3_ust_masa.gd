extends RefCounted
## ÜST ÜSTE'nin altındaki sistem: PENCERELER ve KESİŞİMLER. Katın kendisi w3_kat_ust.gd.
## Zincir: dört pencere, altı çift -> çiftin kesiştiği yer yaşar; ince binerse ŞERİT, çok binerse GENİŞ olur (12 kesişim) -> içindeki canlı sevindikçe iki pencere büyür
## -> Sv.3 + geliştirme EVRİM -> ikisi de Sv.2 iken o çiftte 12 canlı daha sevinirse iki pencere YAPIŞIR, yeni kalıcı bir pencere doğar
## -> dört dünyayı tamamlayan iki yapışık pencereyi üst üste sürükle: SON. Sağ tık kopyası aslının üstüne binince ÇİFT patlar.
## Tek tarif yeri burasıdır: KATALOG ve denetim buradan okur.

const WINDOW: Array[String] = ["YAĞMUR", "ÇÖL", "UZAY", "DİSKO"]
const TINT: Array[Color] = [Color("4f9ff0"), Color("ffb84a"), Color("9a6af0"), Color("ff5fb0")]
const PAIRS := [[0, 1], [0, 2], [0, 3], [1, 2], [1, 3], [2, 3]]
## Evrim için gereken geliştirme (pencerenin sırasıyla).
const NEED: Array[String] = ["kayar", "hizli", "boy", "ram"]
const XP: Array[int] = [0, 90, 380]
## Pencereler oynadıkça açılır: bu kadar canlı sevinince.
const OPEN_AT: Array[int] = [0, 0, 14, 45]
const GLUE := 18
const MOST_SAVED := 3

const DEX: Array[Dictionary] = [
	{"id": "kes_0", "name": "NEHİR", "text": "Çölün ortasından geçti. Kimseye sormadı.", "rare": 1, "sheet": "ust_simge", "frame": 4},
	{"id": "kes_1", "name": "VAHA", "text": "Şezlong beş bin. Gölgesi ayrı.", "rare": 1, "sheet": "ust_simge", "frame": 5},
	{"id": "kes_2", "name": "GEYZER", "text": "Yukarı çıkan su. Aşağısını beğenmemiş.", "rare": 1, "sheet": "ust_simge", "frame": 6},
	{"id": "kes_3", "name": "GELGİT", "text": "Ay çağırıyor, su gidiyor. İkisi de cevap vermiyor.", "rare": 1, "sheet": "ust_simge", "frame": 7},
	{"id": "kes_4", "name": "ÇARPILDI", "text": "Islak elle pisti açtı. Pist de onu açtı.", "rare": 1, "sheet": "ust_simge", "frame": 8},
	{"id": "kes_5", "name": "KÖPÜK PARTİSİ", "text": "Bulaşık deterjanıyla yapılmış. Tabaklar da davetli.", "rare": 1, "sheet": "ust_simge", "frame": 9},
	{"id": "kes_6", "name": "METEOR YAĞMURU", "text": "Şemsiye açanlar oldu. Bir kere açtılar.", "rare": 2, "sheet": "ust_simge", "frame": 10},
	{"id": "kes_7", "name": "KARA DELİK", "text": "Kum yiyor, saat yiyor. Çorap da yiyor.", "rare": 2, "sheet": "ust_simge", "frame": 11},
	{"id": "kes_8", "name": "LAZER", "text": "Güneş mercekten geçti, ritmi tuttu.", "rare": 2, "sheet": "ust_simge", "frame": 12},
	{"id": "kes_9", "name": "PLAJ PARTİSİ", "text": "Deniz yok. Kimse fark etmedi.", "rare": 2, "sheet": "ust_simge", "frame": 13},
	{"id": "kes_10", "name": "GÖKKUŞAĞI YOLU", "text": "Hız sınırı yok. Kenarı da yok.", "rare": 2, "sheet": "ust_simge", "frame": 14},
	{"id": "kes_11", "name": "AYNA TOPU", "text": "Her şeyi iki kere gösterir. Birini sen ödersin.", "rare": 2, "sheet": "ust_simge", "frame": 15},
	{"id": "cift_0", "name": "TUFAN", "text": "Yağmurun üstüne yağmur yağdı. Şemsiye yüzdü.", "rare": 2, "sheet": "ust_simge", "frame": 16},
	{"id": "cift_1", "name": "SERAP", "text": "Altın gördüler. Bu sefer gerçekten vardı.", "rare": 2, "sheet": "ust_simge", "frame": 17},
	{"id": "cift_2", "name": "BOŞLUK", "text": "Yer çekimi mola verdi. Dönüşü sert oldu.", "rare": 2, "sheet": "ust_simge", "frame": 18},
	{"id": "cift_3", "name": "DANS SALGINI", "text": "Duramıyorlar. Doktor da oynuyor.", "rare": 2, "sheet": "ust_simge", "frame": 19},
	{"id": "evrim_0", "name": "SAĞANAK.MP4", "text": "Önüne kattığını götürüyor. Koltuk bile.", "rare": 3, "sheet": "ust_simge", "frame": 20},
	{"id": "evrim_1", "name": "GÜNEŞ.JPG", "text": "Yakından çekilmiş. Fotoğrafçıdan haber yok.", "rare": 3, "sheet": "ust_simge", "frame": 21},
	{"id": "evrim_2", "name": "GALAKSİ.GIF", "text": "Durmadan dönüyor. Üç karelik.", "rare": 3, "sheet": "ust_simge", "frame": 22},
	{"id": "evrim_3", "name": "FESTİVAL.MOV", "text": "Dosya 40 gigabayt. Hepsi bas.", "rare": 3, "sheet": "ust_simge", "frame": 23},
	{"id": "kay_0", "name": "SU PARKI.EXE", "text": "Kaydırak var, çıkış yok.", "rare": 4, "sheet": "ust_simge", "frame": 24},
	{"id": "kay_1", "name": "UZAY AKVARYUMU.EXE", "text": "Cam yok. Zaten kimse camı sormadı.", "rare": 4, "sheet": "ust_simge", "frame": 25},
	{"id": "kay_2", "name": "ARABA YIKAMA.EXE", "text": "Araba getiren olmadı. Koyun yıkıyoruz.", "rare": 4, "sheet": "ust_simge", "frame": 26},
	{"id": "kay_3", "name": "KUMDAN GEZEGEN.EXE", "text": "Biri kürekle geldi, hacmi azaldı.", "rare": 4, "sheet": "ust_simge", "frame": 27},
	{"id": "kay_4", "name": "TOST MAKİNESİ.EXE", "text": "İçeri giren iki taraflı bronzlaşıyor.", "rare": 4, "sheet": "ust_simge", "frame": 28},
	{"id": "kay_5", "name": "LUNAPARK.EXE", "text": "Bütün bilet gişeleri de atlıkarınca.", "rare": 4, "sheet": "ust_simge", "frame": 29},
	{"id": "son_0", "name": "EKRAN KORUYUCU", "text": "Köşeye değecek mi diye herkes nefesini tuttu.", "rare": 5, "sheet": "ust_simge", "frame": 30},
	{"id": "son_1", "name": "MAVİ EKRAN", "text": "Bir sorun oluştu. Biz de çok sevindik.", "rare": 5, "sheet": "ust_simge", "frame": 31},
	{"id": "son_2", "name": "HEPSİNİ AÇ", "text": "Kırk yedi pencere. Biri müzik çalıyor, hangisi belli değil.", "rare": 5, "sheet": "ust_simge", "frame": 32},
]
const RECIPES: Array[Dictionary] = [
	{"group": "PENCERE", "id": "huy_0", "how": "Baştan açık.", "name": "YAĞMUR", "does": "Evrimi: sürüklerken önündekini de sevindirir.", "sheet": "ust_simge", "frame": 0},
	{"group": "PENCERE", "id": "huy_1", "how": "Baştan açık.", "name": "ÇÖL", "does": "Evrimi: kesişimi hiç donmaz.", "sheet": "ust_simge", "frame": 1},
	{"group": "PENCERE", "id": "huy_2", "how": "14 canlı sevindir.", "name": "UZAY", "does": "Evrimi: canlıları kesişime çeker.", "sheet": "ust_simge", "frame": 2},
	{"group": "PENCERE", "id": "huy_3", "how": "45 canlı sevindir.", "name": "DİSKO", "does": "Evrimi: kesişimindeki canlı bir buçuk kat öder.", "sheet": "ust_simge", "frame": 3},
	{"group": "ŞERİT", "id": "kes_0", "how": "YAĞMUR + ÇÖL, kenarı azıcık binsin."},
	{"group": "GENİŞ", "id": "kes_1", "how": "YAĞMUR + ÇÖL, iyice binsin."},
	{"group": "ŞERİT", "id": "kes_2", "how": "YAĞMUR + UZAY, kenarı azıcık binsin."},
	{"group": "GENİŞ", "id": "kes_3", "how": "YAĞMUR + UZAY, iyice binsin."},
	{"group": "ŞERİT", "id": "kes_4", "how": "YAĞMUR + DİSKO, kenarı azıcık binsin."},
	{"group": "GENİŞ", "id": "kes_5", "how": "YAĞMUR + DİSKO, iyice binsin."},
	{"group": "ŞERİT", "id": "kes_6", "how": "ÇÖL + UZAY, kenarı azıcık binsin."},
	{"group": "GENİŞ", "id": "kes_7", "how": "ÇÖL + UZAY, iyice binsin."},
	{"group": "ŞERİT", "id": "kes_8", "how": "ÇÖL + DİSKO, kenarı azıcık binsin."},
	{"group": "GENİŞ", "id": "kes_9", "how": "ÇÖL + DİSKO, iyice binsin."},
	{"group": "ŞERİT", "id": "kes_10", "how": "UZAY + DİSKO, kenarı azıcık binsin."},
	{"group": "GENİŞ", "id": "kes_11", "how": "UZAY + DİSKO, iyice binsin."},
	{"group": "ÇİFT", "id": "cift_0", "how": "YAĞMUR'u sağ tıkla kopyala, kopyayı aslının üstüne bırak."},
	{"group": "ÇİFT", "id": "cift_1", "how": "ÇÖL'ü sağ tıkla kopyala, kopyayı aslının üstüne bırak."},
	{"group": "ÇİFT", "id": "cift_2", "how": "UZAY'ı sağ tıkla kopyala, kopyayı aslının üstüne bırak."},
	{"group": "ÇİFT", "id": "cift_3", "how": "DİSKO'yu sağ tıkla kopyala, kopyayı aslının üstüne bırak."},
	{"group": "EVRİM", "id": "evrim_0", "how": "YAĞMUR Sv.3 + YAĞLI MASAÜSTÜ"},
	{"group": "EVRİM", "id": "evrim_1", "how": "ÇÖL Sv.3 + HIZLI İNTERNET"},
	{"group": "EVRİM", "id": "evrim_2", "how": "UZAY Sv.3 + BÜYÜK EKRAN"},
	{"group": "EVRİM", "id": "evrim_3", "how": "DİSKO Sv.3 + EK BELLEK"},
	{"group": "KAYNAŞMA", "id": "kay_0", "how": "YAĞMUR ve ÇÖL Sv.2 iken kesişiminde 18 canlı daha sevindir."},
	{"group": "KAYNAŞMA", "id": "kay_1", "how": "YAĞMUR ve UZAY Sv.2 iken kesişiminde 18 canlı daha sevindir."},
	{"group": "KAYNAŞMA", "id": "kay_2", "how": "YAĞMUR ve DİSKO Sv.2 iken kesişiminde 18 canlı daha sevindir."},
	{"group": "KAYNAŞMA", "id": "kay_3", "how": "ÇÖL ve UZAY Sv.2 iken kesişiminde 18 canlı daha sevindir."},
	{"group": "KAYNAŞMA", "id": "kay_4", "how": "ÇÖL ve DİSKO Sv.2 iken kesişiminde 18 canlı daha sevindir."},
	{"group": "KAYNAŞMA", "id": "kay_5", "how": "UZAY ve DİSKO Sv.2 iken kesişiminde 18 canlı daha sevindir."},
	{"group": "SON", "id": "son_0", "how": "SU PARKI'nı LUNAPARK'ın üstüne sürükle."},
	{"group": "SON", "id": "son_1", "how": "UZAY AKVARYUMU'nu TOST MAKİNESİ'nin üstüne sürükle."},
	{"group": "SON", "id": "son_2", "how": "ARABA YIKAMA'yı KUMDAN GEZEGEN'in üstüne sürükle."},
]

var xp: Array[int] = [0, 0, 0, 0]
## Çift başına yapışma: ikisi Sv.2 olduktan sonra sevinen canlı.
var glue: Array[int] = [0, 0, 0, 0, 0, 0]
var evolved: Array[bool] = [false, false, false, false]
## Masadaki yapışık pencereler (çift numarası), en çok üç; yenisi en eskisini kapatır.
var saved: Array[int] = []
## Sevinen canlı: pencereleri açar, ilk dersi bitirir.
var runs := 0


func rank(i: int) -> int:
	return 3 if xp[i] >= XP[2] else (2 if xp[i] >= XP[1] else 1)


## Sıradaki seviyeye ne kadar kaldı (0-1).
func share(i: int) -> float:
	var at := rank(i)
	return 1.0 if at >= 3 else float(xp[i] - XP[at - 1]) / float(XP[at] - XP[at - 1])


func opened() -> int:
	return OPEN_AT.filter(func(n: int) -> bool: return runs >= n).size()


static func pair(a: int, b: int) -> int:
	return PAIRS.find([mini(a, b), maxi(a, b)])


static func icon(entry: String) -> int:
	for item in DEX:
		if item.id == entry:
			return item.frame
	return 0


static func name_of(entry: String) -> String:
	for item in DEX:
		if item.id == entry:
			return item.name
	return ""


## Açık pencerelerle yapılabilen kesişimler.
func kinds() -> Array[int]:
	var result: Array[int] = []
	for i in PAIRS.size():
		if PAIRS[i][1] < opened():
			result.append_array([i * 2, i * 2 + 1])
	return result


func mature(k: W3Kat) -> void:
	for i in 4:
		if not evolved[i] and rank(i) == 3 and k.has_up(NEED[i]):
			evolved[i] = true
			k.note("evrim_%d" % i)
			k.shout(WINDOW[i] + " > " + name_of("evrim_%d" % i), TINT[i])


## Bu çiftin kesişiminde bir canlı sevindi. İki pencere yapışırsa true.
func cheer(k: W3Kat, which: int, amount: int) -> bool:
	runs += 1
	if which < 0:
		return false
	var both: Array = PAIRS[which]
	var ripe := rank(both[0]) >= 2 and rank(both[1]) >= 2
	for i: int in both:
		xp[i] = mini(XP[2], xp[i] + amount)
	mature(k)
	if not ripe or which in saved:
		return false
	glue[which] += 1
	if glue[which] < GLUE:
		return false
	glue[which] = 0
	saved.append(which)
	if saved.size() > MOST_SAVED:
		saved.pop_front()
	k.note("kay_%d" % which)
	return true


func pack() -> Dictionary:
	return {"xp": xp.duplicate(), "glue": glue.duplicate(), "saved": saved.duplicate(), "runs": runs, "evolved": evolved.duplicate()}


static func _count(value: Variant, high: float) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value >= 0 and value <= high


## Bozuk kayıt kabul edilmez; katın sahibi o zaman yeni masayla başlar.
func unpack(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	for key: String in ["xp", "glue", "saved"]:
		if not data.get(key) is Array:
			return false
	if data.xp.size() != 4 or data.glue.size() != 6 or data.saved.size() > MOST_SAVED or not _count(data.get("runs"), 1e9):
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
	return true
