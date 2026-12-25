class_name W3Forms
extends RefCounted
## BAKİ.BAK'in dalları: "ya öyle olsaydı" sürümleri. Her formun bir iyi yanı, bir bedeli vardır.
## Yeni form = LIST satırı + tools/build_baki.py FORMS satırı (sıra aynı). Etkiler W3Progress.form_power() ile okunur.

## Baki bu kadar oda açılınca merdivende belirir.
const SHOWS_AT := 2
## Hatıra kazandıranlar.
const PER_FALL := 1.0
const PER_LAP := 2.0
const PER_LOSS := 3.0
## OBUR: av başına doyma, acıkmaya başlama süresi ve saniyede acıkma.
const BITE := 0.08
const FULL_FOR := 5.0
const HUNGER := 0.15
## Öldükçe Öğren kartının bir seviyede vereceği en çok gelir.
const LEARN_CAP := 0.10

const LIST: Dictionary[String, Dictionary] = {
	"": {"name": "ANA DAL", "file": "BAKİ.BAK", "tint": Color("7fe8ff"), "need": 0, "good": {}, "bad": {}, "plus": "Kendin gibi", "minus": "Bedeli yok",
		"line": "Asıl ben buyum. Galiba. Yedi yüzüncü kopyadan sonra saymayı bıraktım."},
	"istif": {"name": "İSTİF", "file": "BAKİ_benim.BAK", "tint": Color("ffc93a"), "need": 2, "good": {"gelir": 0.30}, "bad": {"pahali": 0.15}, "plus": "Bütün gelir\n+%d", "minus": "Basamak, tezgâh\n+%d pahalı",
		"line": "Hiçbir şeyi silmedim. Çöpü bile. O da benim, bu da benim. Sen de dur bakayım."},
	"hinc": {"name": "HINÇ", "file": "BAKİ_unutmadı.BAK", "tint": Color("ff5a3c"), "need": 8, "good": {"hasar": 0.55}, "bad": {"pasif": 0.20}, "plus": "Bıçak hasarı\n+%d", "minus": "Yavru, kopya\ngeliri -%d",
		"line": "Beni silen her parmağın izini sakladım. On tane. Biri iki kere basmış."},
	"uyku": {"name": "UYKU", "file": "BAKİ_beşdakka.BAK", "tint": Color("a99cff"), "need": 18, "good": {"pasif": 0.35}, "bad": {"hasar": 0.40}, "plus": "Yavru, kopya\ngeliri +%d", "minus": "Bıçak hasarı\n-%d",
		"line": "Uyku kipindeyim. Ben yatarım, kopyalar koşar. Uyandıran geri yükler."},
	"kibir": {"name": "KİBİR", "file": "BAKİ_son_SON.BAK", "tint": Color("ff8fd0"), "need": 32, "good": {"kritik": 0.22}, "bad": {"hiz": 0.15}, "plus": "Kritik ihtimali\n+%d", "minus": "Kesiş hızı\n-%d",
		"line": "Öbür sürümler taslaktı. Ben sonum. Sonun da sonuyum. Alkış bekliyorum."},
	"obur": {"name": "OBUR", "file": "BAKİ_doymadı.BAK", "tint": Color("a6f04a"), "need": 50, "good": {"doyma": 0.60}, "bad": {"menzil": 0.15}, "plus": "Kestikçe gelir\n+%d'a kadar", "minus": "Bıçak menzili\n-%d",
		"line": "Diski yedim. Yedeğini de yedim. Tadı aynıydı. Kes, kes, soğutma!"},
}


## Sayfadaki sıra (baki_kart, baki_buyuk).
static func index(id: String) -> int:
	return maxi(0, LIST.keys().find(id))


static func tint(id: String) -> Color:
	return LIST[id].tint if LIST.has(id) else Color.WHITE
