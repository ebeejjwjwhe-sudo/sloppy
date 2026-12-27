class_name W3Tracks
extends RefCounted
## Parkurların verisi. LIST sırası kayıttaki sıradır (değişmez, yeni parkur sona eklenir); oynanış sırası ORDER, bölümler SECTIONS.
## Koordinat: a = başlangıç kapısından dışarı uzaklık, v = taban üstünde yükseklik. Sol odalarda kendiliğinden aynalanır.
## Yol dışa doğru alttan gider, uçta yukarı çıkar, üstten geri döner ve tezgâhın üstünde biter: bitiren yine başlangıca düşer.
##
## Parçalar (parts): [tür, a, v, ...]
##   blok w h            dolu pencere (v üst kenarı)          raf w                tek yönlü raf
##   kay w da dv sn      gidip gelen pencere                  yuk w sn             dolan yükleme çubuğu (w eksi: ters yöne dolar)
##   don w               basınca yanıt vermeyen pencere       yay h                h kadar fırlatan bildirim
##   bant w hız          akan şerit                           akinti w h           yukarı taşıyan yükleme akıntısı
##   cember r da dv sn   dönen yükleniyor çemberi (öldürür)   x w                  kırmızı çarpılar (öldürür)
##   pres w h sn faz     inip kalkan sıkıştırıcı (öldürür)    ates w h             güvenlik duvarı (yalnız atılırken geçilir)
##   balon               üstüne basınca ya da kesince zıplatır
##   kayit               kayıt noktası                        altin                gizli altın kısayol
##   bit n da dv         para dizisi                          yazi "metin"         duvar yazısı
##   kovala, ters, tugla, dll, ray: W3TrackEk ve W3TracksKat4 başlarında yazar.
## Her parkurun oynanabildiğini tools/w3_track_bot.gd gerçek fizikle dener; ölçü değişince o çalıştırılır.

## Odanın uzak duvarı ile başlangıç kapısı arası: tezgâhlar burada durur.
const PLAZA := 410.0
const DOOR := 58.0
## Bir kopyanın turu, senin turunun bu kadarını öder.
const COPY_SHARE := 0.06
const MOST_COPIES := 8
const MOST_PRIZE := 15
const PRIZE_GAIN := 0.35
const GOLD_GAIN := 0.05
## Madalya: bronz, gümüş, altın
const MEDAL_PAY: Array[float] = [1.0, 1.5, 2.0]
const MEDALS: Array[String] = ["BRONZ", "GÜMÜŞ", "ALTIN"]
const MEDAL_TINTS: Array[Color] = [Color("e08a4a"), Color("d5dfe8"), Color("f7c331")]

## 3. ve 4. katın parkurları kendi dosyalarındadır; tuzakları W3TrackKat3 ve W3TrackKat4 kurar.
const KAT3 := preload("res://scripts/w3/w3_tracks_kat3.gd")
const KAT4 := preload("res://scripts/w3/w3_tracks_kat4.gd")
const EK := preload("res://scripts/w3/w3_tracks_ek.gd")

## Tur bitirince kazanılan hareketler.
const MOVES: Dictionary[String, Dictionary] = {
	"duvar": {"name": "DUVAR ZIPLAMASI", "text": "Duvara yaslan, bir daha zıpla."},
	"cift": {"name": "ÇİFT ZIPLAMA", "text": "Havada bir kez daha zıpla."},
	"atil": {"name": "ATILMA  [Shift]", "text": "İleri fırlarsın. Ateşten bile geçersin."},
	"turbo": {"name": "TURBO TUŞU", "text": "Bacaklar %15 hızlandı. Fan sesi normal."},
	"cirt": KAT3.MOVES.cirt, "cetvel": KAT3.MOVES.cetvel,
	"kaydir": KAT4.MOVES.kaydir, "gorev": KAT4.MOVES.gorev,
	"cep_zipla": EK.MOVES.cep_zipla, "panik": EK.MOVES.panik, "cep_roket": EK.MOVES.cep_roket, "sans": EK.MOVES.sans,
	"kafa": EK.MOVES.kafa, "cep_dev": EK.MOVES.cep_dev, "cep_don": EK.MOVES.cep_don, "cift_cep": EK.MOVES.cift_cep,
}

## Oynanış sırası: her parkur bir öncekinin bitmesini ister, tek yeni şey öğretir.
const ORDER: Array[int] = [0, 8, 1, 9, 2, 10, 3, 11, 4, 12, 5, 13, 14, 6, 7, 15]
## Haritada durağın altında yazan: o parkurun öğrettiği (LIST sırasıyla).
const TEACH: Array[String] = [
	"KOŞ, ZIPLA", "DUVAR", "İKİ KEZ ZIPLA", "ATIL", "TABLO VE EL", "FIRÇA", "BANT KARMASI", "KAVGA",
	"DOSYA SİL", "KAÇ", "RAYA BİN", "TERS EKRAN", "BEKÇİDEN KAÇ", "DEV OL", "ZAMANI DONDUR", "HER ŞEY",
]
const SECTIONS: Array[Dictionary] = [
	{"name": "MASAÜSTÜM"}, {"name": "İNDİRİLENLER"},
	{"name": "RESİMLERİM"}, {"name": "SYSTEM32"},
]

## Yapıştırılan kuralın kopyalara ettiği: ad, gelir payı.
const COPY_RULES: Dictionary[String, Dictionary] = {
	"yuvarla": {"text": "Kopyalar yuvarlanır", "auto": 0.35}, "buyume": {"text": "Kopyalar şişer", "auto": 0.5},
	"tekrar": {"text": "Kopyaların hayaleti de koşar", "auto": 0.6}, "bulasma": {"text": "Kopyalar birbirine bulaşır", "auto": 0.7},
	"kavga": {"text": "Kopyalar birbirini iter", "auto": 0.7}, "miknatis": {"text": "Kopyalar biti kendine çeker", "auto": 0.5},
}

## need: girmek için gereken hareket. gift: ilk turda kazanılan. worth: turun ödülü (av değeri cinsinden).
## times: gümüş ve altın süreleri. top/pit: tavan ve ölüm çukuru.
const LIST: Array[Dictionary] = [
	{"name": "KISAYOL PARKURU", "file": "kisayol_parkuru.lnk", "need": "", "gift": "duvar", "look": "masa", "worth": 44.0, "times": [38.0, 26.0], "top": 214.0, "pit": -112.0, "far": 1200.0,
	"copy": [30.0, 1.85], "prize": [22.0, 1.55], "parts": [
		["blok", -480, 0, 580, 150], ["yazi", 76, 74, "[w3_jump] ZIPLA"], ["bit", 112, 46, 3, 20, 0],
		["blok", 165, 0, 90, 150], ["bit", 268, 40, 3, 20, 0],
		["blok", 325, -22, 80, 128], ["yazi", 384, 40, "BASILI TUT: YÜKSEK"],
		["blok", 470, -30, 190, 120], ["kayit", 490, -30], ["x", 556, -30, 30], ["bit", 551, 34, 3, 20, 0],
		["kay", 690, -30, 56, 90, 0, 3.4], ["bit", 740, 14, 3, 24, 0],
		["blok", 885, -40, 150, 110], ["cember", 968, -20, 13, 0, 50, 2.4],
		["blok", 1085, -40, 115, 110], ["yay", 1122, -40, 190], ["yazi", 1052, 22, "YUKARI KAYDIR"], ["bit", 1122, 20, 4, 0, 26],
		["blok", 960, 120, 110, 12], ["kayit", 1030, 120], ["altin", 1182, 176],
		["blok", 830, 120, 80, 12], ["bit", 850, 142, 3, 20, 0],
		["don", 720, 126, 50], ["don", 620, 120, 50], ["yazi", 700, 180, "YANIT VERMİYORSA DURMA"],
		["blok", 470, 120, 100, 12], ["x", 508, 120, 22],
		["kay", 366, 88, 58, 0, 48, 3.0],
		["blok", 40, 110, 282, 12], ["bit", 180, 132, 5, 22, 0], ["son", 92, 110],
	], "way": [[80, 0], [210, 0], [365, -22], [510, -30], [630, -30], [745, -30], [910, -40], [1015, -40], [1122, -40], [1030, 120], [870, 120], [745, 126], [645, 120], [550, 120], [490, 120], [395, 110], [290, 110], [92, 110]]},

	{"name": "PENCERE TIRMANIŞI", "file": "tirmanis(2).exe", "need": "cep_zipla", "gift": "cift", "look": "pencere", "worth": 90.0, "times": [32.0, 20.0], "top": 396.0, "pit": -76.0, "far": 860.0,
	"copy": [55.0, 1.85], "prize": [40.0, 1.55], "parts": [
		["blok", -480, 0, 650, 90], ["blok", 85, 190, 24, 126], ["blok", 170, 110, 90, 186], ["yazi", 82, 38, "DUVAR + [w3_jump]"], ["bit", 140, 40, 3, 0, 26],
		["kayit", 232, 110],
		["don", 298, 118, 48], ["don", 386, 128, 48], ["cember", 460, 200, 12, 0, -70, 2.6],
		["blok", 486, 130, 154, 12], ["bit", 510, 152, 3, 22, 0],
		["blok", 560, 330, 22, 146], ["blok", 640, 300, 90, 182], ["bit", 611, 180, 4, 0, 32],
		["kayit", 658, 300], ["yazi", 690, 356, "MANZARA: REKLAM"],
		["blok", 806, 352, 54, 12], ["altin", 836, 374],
		["kay", 430, 312, 60, -90, 0, 3.4], ["bit", 400, 340, 3, 24, 0],
		["don", 262, 300, 48],
		["blok", 170, 250, 66, 12], ["x", 184, 250, 22],
		["blok", -60, 196, 140, 12], ["bit", -10, 218, 4, 22, 0], ["son", -24, 196],
	], "way": [[80, 0], [140, 0], [200, 110], [322, 118], [410, 128], [530, 130], [612, 130], [668, 300], [571, 330], [430, 312], [286, 300], [222, 250], [97, 190], [50, 196], [-24, 196]]},

	{"name": "YÜKLENİYOR...", "file": "yukleniyor.part", "need": "panik", "gift": "atil", "look": "yukle", "worth": 120.0, "times": [42.0, 29.0], "top": 290.0, "pit": -150.0, "far": 1210.0,
	"copy": [70.0, 1.85], "prize": [52.0, 1.55], "parts": [
		["blok", -480, 0, 560, 160], ["yazi", 96, 54, "ÇUBUK DOLUNCA GEÇ"],
		["yuk", 118, 0, 132, 3.0], ["bit", 140, 24, 4, 26, 0],
		["blok", 318, 6, 74, 12], ["yazi", 356, 64, "AKINTIYA ATLA"],
		["akinti", 436, -150, 62, 340], ["bit", 467, 30, 5, 0, 30],
		["blok", 528, 150, 84, 12], ["kayit", 570, 150],
		["raf", 640, 38, 40], ["altin", 660, 58],
		["blok", 742, 150, 62, 12], ["bit", 640, 214, 3, 24, 0],
		["bant", 862, 130, 136, -58], ["x", 926, 130, 20],
		["blok", 1052, 40, 84, 12], ["kayit", 1090, 40],
		["akinti", 1148, -60, 50, 262], ["bit", 1173, 60, 5, 0, 30],
		["blok", 1010, 204, 112, 12], ["kayit", 1050, 204],
		["yuk", 978, 204, -130, 3.0], ["cember", 820, 270, 13, 0, -74, 2.2],
		["blok", 716, 200, 72, 12], ["bit", 740, 222, 3, 20, 0],
		["don", 628, 208, 48], ["don", 540, 200, 48],
		["kay", 402, 186, 60, -84, 0, 3.2],
		["blok", -40, 150, 262, 12], ["bit", 110, 172, 5, 22, 0], ["son", 14, 150],
	], "way": [[70, 0], [180, 0], [352, 6], [467, 60], [560, 150], [770, 150], [885, 130], [980, 130], [1090, 40], [1173, 120], [1070, 204], [900, 204], [752, 200], [652, 208], [564, 200], [400, 186], [200, 150], [14, 150]]},

	{"name": "SIKIŞTIRILMIŞ.ZIP", "file": "sikistirilmis(son).zip", "need": "cep_roket", "gift": "turbo", "look": "zip", "worth": 130.0, "times": [38.0, 26.0], "top": 300.0, "pit": -78.0, "far": 1180.0,
	"copy": [80.0, 1.85], "prize": [60.0, 1.55], "parts": [
		["blok", -480, 0, 560, 90], ["yazi", 94, 32, "[w3_dash] İLE UZAĞA"], ["bit", 130, 60, 4, 30, 0],
		["blok", 280, 0, 90, 90],
		["blok", 440, 0, 310, 90], ["blok", 440, 146, 310, 22], ["kayit", 462, 0],
		["pres", 500, 124, 36, 124, 2.6, 0.0], ["pres", 592, 124, 36, 124, 2.6, 0.35], ["pres", 684, 124, 36, 124, 2.6, 0.7], ["bit", 566, 20, 2, 92, 0],
		["balon", 826, 8], ["balon", 912, 22], ["yazi", 800, 84, "BALONA BAS YA DA KES"],
		["blok", 978, 20, 202, 100], ["kayit", 1010, 20],
		["blok", 1062, 250, 20, 146], ["blok", 1142, 300, 38, 280], ["bit", 1112, 70, 5, 0, 36],
		["blok", 896, 232, 118, 12], ["kayit", 980, 232],
		["blok", 696, 232, 154, 12], ["ates", 764, 232, 16, 68], ["yazi", 864, 274, "ATILIRKEN YANMAZSIN"],
		["don", 606, 240, 48], ["altin", 566, 168],
		["kay", 500, 232, 60, -74, 0, 2.8],
		["blok", 318, 226, 76, 12], ["cember", 356, 244, 11, 0, 44, 2.0],
		["blok", -60, 180, 310, 12], ["bit", 60, 202, 6, 22, 0], ["son", -10, 180],
	], "way": [[70, 0], [310, 0], [462, 0], [550, 0], [640, 0], [735, 0], [826, 8], [912, 22], [1010, 20], [1112, 20], [1072, 250], [980, 232], [830, 232], [720, 232], [630, 240], [500, 232], [380, 226], [220, 180], [-10, 180]]},
	KAT3.LIST[0], KAT3.LIST[1],
	KAT4.LIST[0], KAT4.LIST[1],
	EK.LIST[0], EK.LIST[1], EK.LIST[2], EK.LIST[3], EK.LIST[4], EK.LIST[5], EK.LIST[6], EK.LIST[7],
]


static func data(at: int) -> Dictionary:
	return LIST[at]


## Oynanış sırasındaki yeri (0 baştır).
static func turn(at: int) -> int:
	return ORDER.find(at)


## Bundan önce bitmiş olması gereken parkur, yoksa -1.
static func before(at: int) -> int:
	return ORDER[turn(at) - 1] if turn(at) > 0 else -1


## Bu hareketi hangi parkur kazandırır.
static func giver(move: String) -> int:
	for i in LIST.size():
		if LIST[i].gift == move:
			return i
	return -1


## Süreye göre madalya: 0 bronz, 1 gümüş, 2 altın.
static func medal(at: int, seconds: float) -> int:
	var times: Array = LIST[at].times
	return 2 if seconds <= times[1] else (1 if seconds <= times[0] else 0)


static func parts(at: int, kind: String) -> Array:
	return LIST[at].parts.filter(func(part: Array) -> bool: return part[0] == kind)
