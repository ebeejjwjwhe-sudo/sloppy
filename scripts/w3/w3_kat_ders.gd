class_name W3KatDers
extends RefCounted
## Buldok'un kat dersleri: makineye ilk oturuşta adım adım oynatır, [H] ile yeniden açılır (gösterimi W3KatDersUI).
## Yalnız iş zinciri olmayan katlar buradadır; öbürlerini W3GosterUI oynayarak gösterir (katın SHOW'u).
## Satır: "koşul|söz". Oyuncu söyleneni yapınca adım geçer. Koşullar: tap, hold (basılı tut), alt (sağ tık), move, jump, dash, fill, digit, feat (katın sayacı artsın),
## is:<iş> (o iş bir kez olsun), oku (okuma süresi). Tezgâh ve fiş adımları bütün katlarda sona kendiliğinden eklenir.
## Göl ile Dev Madeni'nin kendi oynatan dersi vardır; onlara yalnız sondaki ortak adımlar gelir.

const LINES: Dictionary[String, Array] = {
	"gol": [],
	"maden": [],
	"parkur": [
		"oku|Bu haritadaki her nokta bir PARKUR. Bitirdiğin her parkur sana yeni bir hareket öğretir. Zıpla, atıl, uç, ben bakarım.",
		"tap|Yanıp sönen parkura TIKLA, içine gir. Yeşil kapıdan geçince süre başlar.",
	],
	"kuzu": [
		"move|[W][A][S][D] ile KAÇ. Silahların kendi vurur, sana düşen koşmak.",
		"is:seviye|Mavi KIRINTILARI topla. Seviye dolunca kart seçersin. İki silahı Sv.3 yaparsan kaynaşır.",
	],
}


static func has(id: String) -> bool:
	return LINES.has(id)


## Dersin tamamı: katın adımları, sonra ortaklar. first: oyuncunun ilk katı.
static func steps(id: String, again := false) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for line: String in LINES[id]:
		result.append({"when": line.get_slice("|", 0), "text": line.get_slice("|", 1)})
	if again and id in ["gol", "maden"]:
		for words: String in W3Kats.fact(id, "HOW"):
			result.append({"when": "oku", "text": words})
	result.append({"when": "oku", "aim": "fis", "text": "Yukarıdaki kutular GEÇİŞ FİŞİ: yedi iş var. Beşi alttaki katın yolunu açar. Biten her iş sana bir de KART seçtirir."})
	result.append({"when": "shop", "aim": "shop", "text": "Paran yetti! [w3_act] bas, TEZGÂHI aç. Parlayan kart alınır, sen basmadan hiçbir şey satılmaz."})
	return result
