extends RefCounted
## MÜZE HIRSIZI'nın altındaki sistem: ESER CİNSLERİ ve SERGİDE KALANLAR. Katın kendisi w3_kat_muze.gd.
## Zincir: 4 eser cinsi -> kulenin EN ÜSTÜNDEKİ iki eser bir karışımdır (altı KARIŞIM, aynısından ikisi ÇİFT), heykel olunca patlar
## -> çalınan ve kaçırılan eser cinsini büyütür -> Sv.3 + geliştirme EVRİM -> ikisi Sv.2 iken aynı karışım 7 kez daha yapılınca birleşip SERGİDE KALIR, kendi başına çalışır
## -> dört cinsi tamamlayan iki sergi kartını üst üste bırak: SON. Tek tarif yeri burasıdır: KATALOG ve denetim buradan okur.

const HUY: Array[String] = ["PORTRE", "BÜST", "VAZO", "KLOZET"]
const TINT: Array[Color] = [Color("ff8f6a"), Color("c8d4ee"), Color("4fb8ff"), Color("ffd84a")]
const PAIRS := [[0, 1], [0, 2], [0, 3], [1, 2], [1, 3], [2, 3]]
## Evrim için gereken geliştirme (cinsin sırasıyla).
const NEED: Array[String] = ["poz", "cila", "cep", "depo"]
const XP: Array[int] = [0, 60, 260]
## Cinsler eser kaçırdıkça müzeye gelir.
const OPEN_AT: Array[int] = [0, 3, 9, 18]
const GLUE := 7
const MOST_SAVED := 3

const DEX: Array[Dictionary] = [
	{"id": "kar_0", "name": "TAŞ BAKIŞ", "text": "Tabloya bakan taş oldu. Tablo da şaşırdı.", "rare": 2, "sheet": "mz_simge", "frame": 4},
	{"id": "kar_1", "name": "HAYALET PORTRE", "text": "Tablodakiler mesaiye kalmış.", "rare": 2, "sheet": "mz_simge", "frame": 5},
	{"id": "kar_2", "name": "SİFON ÇEKİLDİ", "text": "Yerde delik açıldı. Müze buna eser dedi.", "rare": 2, "sheet": "mz_simge", "frame": 6},
	{"id": "kar_3", "name": "KAFA BOVLİNGİ", "text": "Filozofun kafası yuvarlandı. Fikri değişmedi.", "rare": 2, "sheet": "mz_simge", "frame": 7},
	{"id": "kar_4", "name": "KAYAN KAİDE", "text": "Heykel yürümez. Bu kaydı.", "rare": 2, "sheet": "mz_simge", "frame": 8},
	{"id": "kar_5", "name": "SU BASKINI", "text": "Eserler suluboya oldu.", "rare": 2, "sheet": "mz_simge", "frame": 9},
	{"id": "cift_0", "name": "SEYİRCİ AKINI", "text": "Biletler bitti, insanlar bitmedi.", "rare": 3, "sheet": "mz_simge", "frame": 10},
	{"id": "cift_1", "name": "TAVAN ÇÖKTÜ", "text": "Üst kattaki heykeller de görmek istedi.", "rare": 3, "sheet": "mz_simge", "frame": 11},
	{"id": "cift_2", "name": "KIRK PARÇA", "text": "Vazo tek parçaydı. Şimdi sergi büyüdü.", "rare": 3, "sheet": "mz_simge", "frame": 12},
	{"id": "cift_3", "name": "FISKİYE", "text": "Bekçi yükseldi. Maaşı yükselmedi.", "rare": 3, "sheet": "mz_simge", "frame": 13},
	{"id": "evrim_0", "name": "YEDİ GÖZLÜ PORTRE", "text": "Nereye gitsen birisi bakıyor.", "rare": 3, "sheet": "mz_simge", "frame": 14},
	{"id": "evrim_1", "name": "HORLAYAN BÜST", "text": "Bin yıldır uyuyor, sesi yeni geldi.", "rare": 3, "sheet": "mz_simge", "frame": 15},
	{"id": "evrim_2", "name": "DİPSİZ VAZO", "text": "İçine bakan geri yazmadı.", "rare": 3, "sheet": "mz_simge", "frame": 16},
	{"id": "evrim_3", "name": "ALTIN KLOZET", "text": "Oturmak yasak. Bakmak ücretli.", "rare": 3, "sheet": "mz_simge", "frame": 17},
	{"id": "kay_0", "name": "ÇERÇEVELİ KAFA", "text": "Duvara sığmadı, duvarı değiştirdiler.", "rare": 4, "sheet": "mz_simge", "frame": 18},
	{"id": "kay_1", "name": "TABLOLU VAZO", "text": "İkisi de kırılacak diye birbirini tutuyor.", "rare": 4, "sheet": "mz_simge", "frame": 19},
	{"id": "kay_2", "name": "SİFONLU TABLO", "text": "Beğenmeyen çekebiliyor.", "rare": 4, "sheet": "mz_simge", "frame": 20},
	{"id": "kay_3", "name": "ŞAPKALI KAFA", "text": "Vazo dar geldi, moda dediler.", "rare": 4, "sheet": "mz_simge", "frame": 21},
	{"id": "kay_4", "name": "TAHTTA BÜST", "text": "Kral mı, yorgun mu, belli değil.", "rare": 4, "sheet": "mz_simge", "frame": 22},
	{"id": "kay_5", "name": "SAKSI KLOZET", "text": "Çiçek açtı. Kimse suladığını söylemiyor.", "rare": 4, "sheet": "mz_simge", "frame": 23},
	{"id": "tablo_0", "name": "KURU BOYA DÜNYASI", "text": "Ressam altı yaşında. Güneşin de yüzü var.", "rare": 3, "sheet": "mz_simge", "frame": 0},
	{"id": "tablo_1", "name": "MÜREKKEP DÜNYASI", "text": "Ressam tek renk almış, sabrı bol gelmiş.", "rare": 3, "sheet": "mz_simge", "frame": 1},
	{"id": "tablo_2", "name": "KIVRIM DÜNYASI", "text": "Gökyüzü dönüyor. Ressam da dönüyordu.", "rare": 3, "sheet": "mz_simge", "frame": 2},
	{"id": "tablo_3", "name": "KÜP DÜNYASI", "text": "İki göz de sağda. Ressam solu beğenmemiş.", "rare": 3, "sheet": "mz_simge", "frame": 3},
	{"id": "son_0", "name": "MÜZENİN SİFONU", "text": "Bütün müze gitti. Sesi hâlâ geliyor.", "rare": 5, "sheet": "mz_simge", "frame": 24},
	{"id": "son_1", "name": "ESERLER KAÇIYOR", "text": "Eserler çalınmayı beklemedi.", "rare": 5, "sheet": "mz_simge", "frame": 25},
	{"id": "son_2", "name": "DEV VİNÇ ELİ", "text": "Altı parmakla seçti, hepsini aldı.", "rare": 5, "sheet": "mz_simge", "frame": 26},
]
const RECIPES: Array[Dictionary] = [
	{"group": "HUY", "id": "huy_0", "how": "Baştan açık.", "name": "PORTRE", "does": "Bakanı oyalar: donunca izleyenler daha çok öder.", "sheet": "mz_simge", "frame": 0},
	{"group": "HUY", "id": "huy_1", "how": "3 eser kaçır.", "name": "BÜST", "does": "Ağırdır: sana çarpan bekçi daha uzağa uçar.", "sheet": "mz_simge", "frame": 1},
	{"group": "HUY", "id": "huy_2", "how": "9 eser kaçır.", "name": "VAZO", "does": "Hafiftir: kulede yarım yer tutar, fırlatınca uzun uzun seker.", "sheet": "mz_simge", "frame": 2},
	{"group": "HUY", "id": "huy_3", "how": "18 eser kaçır.", "name": "KLOZET", "does": "Akıtır: koşarken arkanda kaygan iz kalır, bekçi kayar.", "sheet": "mz_simge", "frame": 3},
	{"group": "KARIŞIM", "id": "kar_0", "how": "Kulenin en üstünde PORTRE ve BÜST olsun, HEYKEL ol."},
	{"group": "KARIŞIM", "id": "kar_1", "how": "Kulenin en üstünde PORTRE ve VAZO olsun, HEYKEL ol."},
	{"group": "KARIŞIM", "id": "kar_2", "how": "Kulenin en üstünde PORTRE ve KLOZET olsun, HEYKEL ol."},
	{"group": "KARIŞIM", "id": "kar_3", "how": "Kulenin en üstünde BÜST ve VAZO olsun, HEYKEL ol."},
	{"group": "KARIŞIM", "id": "kar_4", "how": "Kulenin en üstünde BÜST ve KLOZET olsun, HEYKEL ol."},
	{"group": "KARIŞIM", "id": "kar_5", "how": "Kulenin en üstünde VAZO ve KLOZET olsun, HEYKEL ol."},
	{"group": "ÇİFT", "id": "cift_0", "how": "Kulenin en üstünde iki PORTRE olsun, HEYKEL ol."},
	{"group": "ÇİFT", "id": "cift_1", "how": "Kulenin en üstünde iki BÜST olsun, HEYKEL ol."},
	{"group": "ÇİFT", "id": "cift_2", "how": "Kulenin en üstünde iki VAZO olsun, HEYKEL ol."},
	{"group": "ÇİFT", "id": "cift_3", "how": "Kulenin en üstünde iki KLOZET olsun, HEYKEL ol."},
	{"group": "EVRİM", "id": "evrim_0", "how": "PORTRE Sv.3 + DONUK SURAT"},
	{"group": "EVRİM", "id": "evrim_1", "how": "BÜST Sv.3 + CİLALI PARKE"},
	{"group": "EVRİM", "id": "evrim_2", "how": "VAZO Sv.3 + DERİN CEP"},
	{"group": "EVRİM", "id": "evrim_3", "how": "KLOZET Sv.3 + DEPO KAPISI"},
	{"group": "KAYNAŞMA", "id": "kay_0", "how": "PORTRE ve BÜST Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_1", "how": "PORTRE ve VAZO Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_2", "how": "PORTRE ve KLOZET Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_3", "how": "BÜST ve VAZO Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_4", "how": "BÜST ve KLOZET Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "KAYNAŞMA", "id": "kay_5", "how": "VAZO ve KLOZET Sv.2 iken karışımlarını 7 kez daha yap."},
	{"group": "TABLO", "id": "tablo_0", "how": "Kulenin en üstünde PORTRE varken canlanan tabloya atla."},
	{"group": "TABLO", "id": "tablo_1", "how": "Kulenin en üstünde BÜST varken canlanan tabloya atla."},
	{"group": "TABLO", "id": "tablo_2", "how": "Kulenin en üstünde VAZO varken canlanan tabloya atla."},
	{"group": "TABLO", "id": "tablo_3", "how": "Kulenin en üstünde KLOZET varken canlanan tabloya atla."},
	{"group": "SON", "id": "son_0", "how": "Üstteki ÇERÇEVELİ KAFA kartını tut, SAKSI KLOZET kartının üstüne bırak."},
	{"group": "SON", "id": "son_1", "how": "Üstteki TABLOLU VAZO kartını tut, TAHTTA BÜST kartının üstüne bırak."},
	{"group": "SON", "id": "son_2", "how": "Üstteki SİFONLU TABLO kartını tut, ŞAPKALI KAFA kartının üstüne bırak."},
]

var xp: Array[int] = [0, 0, 0, 0]
## Karışım başına dikiş: ikisi Sv.2 olduktan sonra kaç kez yapıldı.
var glue: Array[int] = [0, 0, 0, 0, 0, 0]
var evolved: Array[bool] = [false, false, false, false]
## Sergide kalanlar (karışım numarası), en çok üç; yenisi en eskisini gönderir.
var saved: Array[int] = []
## Kamyonete giden eser: cinsleri açar, ilk dersi bitirir.
var runs := 0
## Kaçırılan baş eser: sıradaki baş eseri ve salonu belirler.
var wins := 0


func rank(i: int) -> int:
	return 3 if xp[i] >= XP[2] else (2 if xp[i] >= XP[1] else 1)


## Sıradaki seviyeye ne kadar kaldı (0-1).
func share(i: int) -> float:
	var at := rank(i)
	return 1.0 if at >= 3 else float(xp[i] - XP[at - 1]) / float(XP[at] - XP[at - 1])


func opened() -> int:
	return OPEN_AT.filter(func(n: int) -> bool: return runs >= n).size()


## Üst üste iki cins ne olur: 0-5 karışım, 6-9 çift.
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


## Çalınan ve kaçırılan eser cinsini büyütür.
func gain(k: W3Kat, what: int, amount: int) -> void:
	var before := rank(what)
	xp[what] = mini(XP[2], xp[what] + amount)
	if rank(what) != before:
		k.shout("%s SV.%d" % [HUY[what], rank(what)], TINT[what])
		mature(k)


## Karışım yapıldı. Sergiye kalan çıkarsa true.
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
