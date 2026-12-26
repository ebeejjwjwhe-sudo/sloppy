class_name W3BossSoz
extends RefCounted
## Boss'un lafları. Üç form üç ruh hali: kibirli, bozulmaya başlayan, tamamen delirmiş. Ekranda ve sesle W3Boss.speak söyler.
## Anahtarlar: saldiri (kendi hamlesi), kesildi (attığı şey kesildi), vurdu (oyuncuyu vurdu), takildi, form (pencere kesilirken), basla.

const LINES: Array[Dictionary] = [
	{
		"basla": ["Bir çöp beni yenemez."],
		"saldiri": ["Bir çöp beni yenemez.", "İLERİ'ye bassan yeterdi.", "%100 ücretsizim. Sen değilsin.", "Bu senin iyiliğin için. Değil.", "Lütfen ölürken pencereyi kapatmayın.", "3 yıldır bitmek üzereyim. Sen 3 dakikada bitersin."],
		"kesildi": ["Hey! Onu ben attım!", "İade kabul etmiyoruz!", "Makas kullanım şartlarına aykırı.", "O benim düğmemdi."],
		"vurdu": ["ÇÖP.", "Geri dönüşüme gidiyorsun.", "Bozuk dosya: sen.", "Kaldırıldın. Az kalsın."],
		"takildi": ["Bir saniye... takıldım.", "%99. Hep burada oluyor."],
		"form": ["Dur. O makasla ne yapıyorsun?"],
	},
	{
		"basla": ["Be-ben iyiyim. İYİYİM. Bir köşem eksik sadece."],
		"saldiri": ["Yenemez. Bir çöp beni yene-yenemez.", "Köşem nerede? KÖŞEM NEREDE?", "Sözleşmede bu yoktu!", "Dur. Dur dur dur. Baştan yükle.", "Bir şeyim yok. Bir şeyim yok. Bir şeyim y", "Ben pencereydim. BÜTÜNDÜM."],
		"kesildi": ["KESME! Onu da kesme!", "Hayır hayır hayır.", "Neden hep kesiyorsun?", "O da benim parçamdı!"],
		"vurdu": ["ÇÖP! ÇÖP! Gördün mü?", "Yenemezsin dedim. DEDİM.", "Sen de bozul. Sen de."],
		"takildi": ["yan... yanıt verm...", "Bekleyin. Bekle. Bek."],
		"form": ["Kalanı bırak. Lütfen. LÜTFEN."],
	},
	{
		"basla": ["OLAMAZ OLAMZ OLZAMO OLAMAZ"],
		"saldiri": ["YENEMEZ YENEMZ YENMEZ YENEMZE", "İZİN VERMİYORUM İZNİ VERMİYROUM", "OLAMAZ OLMAZ OLAMZ OLZAMOAZ", "ÇÖP ÇÖP ÇÖP ÇÖP ÇÖP", "KAPATMA KAPTAMA KAPATMA", "SİL SİL SENİ SİL SİL", "KESEMEZSİN KARE KALDIM KESEMEZ"],
		"kesildi": ["KESME KEMSE KESME", "HAYIR HAYRI HAYIR", "BENİM O BENİM BENMİ"],
		"vurdu": ["HAHAHA HAHA HAH", "ÇÖP! ÇÖP! ÇÖÖÖÖÖP!", "YENEMZ DEMİŞTİM YENEMZ"],
		"takildi": ["yanıt... vermiyor...", "k-kim kapattı ışığı"],
		"form": ["OLAMAZ. ben... ücretsizdim."],
	},
]
const NOISE := "#%&/=?*+$@!01"


static func pick(kind: String, page: int) -> String:
	var list: Array = LINES[page][kind]
	return list[randi() % list.size()]


## Harfleri yerinden oynatır. power 0: temiz, 1: okunmaz.
static func mangle(words: String, power: float, dice: RandomNumberGenerator) -> String:
	var result := words
	for i in range(words.length() - 1):
		if result[i] == " " or result[i + 1] == " " or dice.randf() > power:
			continue
		if dice.randf() < 0.55:
			var other := result[i]
			result[i] = result[i + 1]
			result[i + 1] = other
		else:
			result[i] = NOISE[dice.randi() % NOISE.length()]
	return result
