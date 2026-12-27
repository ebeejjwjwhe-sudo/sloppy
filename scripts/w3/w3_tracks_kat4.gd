extends RefCounted
## 4. Kat "Program Dosyaları". Solda Güncelleme Bandı (RAY), sağda Çakışma Arenası (KAVGA).
## Ölçüler W3Tracks ile aynı: a = başlangıç kapısından dışarı uzaklık, v = taban üstünde yükseklik.
## Katın ortak parçası KIRIK .DLL DESTESİ:
##   dll a v tur                  elde en çok 2 ayrı kart tutulur; havada silinir, yerde sırası değişir.
##   ray a v w dv hız [firlat]    yükleme çubuğu rayı; w eksi ise dönüş yönünde akar. firlat > 0: uçta %100! fırlatması.
##   kavga a v w h da dv sn faz takim   birbirine giren iki programın itişen penceresi (0 Antivirüs, 1 Hızlandırıcı).
##   odak a v w sn faz takim      Alt+Tab ile ön plana çıkan tek yönlü pencere; iki takım kısa süre üst üste biner.
##   darbe a v w h da dv sn faz   iki programın fırlattığı kırmızı çakışma darbesi (atılırken ya da roketle geçilir).
## Her yol ayrımında elde iki kartla "hangisini sileyim" kararı vardır; yanlış kart da işe yarar ama daha az kazandırır.
## .dll silmeden gidilen alt yollar anlamlı engellerle uzatılmıştır ve yine bitirilebilir.

const OFFSET := 6

const MOVES: Dictionary[String, Dictionary] = {
	"kaydir": {
		"name": "KAYDIRMA",
		"text": "Atılırken zıpla: hızını kesmeden fırla. Kaydırma çubuğu takılı kaldı.",
	},
	"gorev": {
		"name": "GÖREV YÖNETİCİSİ",
		"text": "Duvardan zıplamak ve tavana yapışmak atılmanı anında yeniler.",
	},
}

const DLLS: Dictionary[String, Dictionary] = {
	"roket": {
		"label": "ROKET.DLL",
		"tag": "ROK",
		"file": "hiz_asirtma.dll",
		"say": "hiz_asirtma.dll SİLİNDİ! FREN YOK!",
		"tint": RetroUI.ACCENT_AMBER,
	},
	"zipla": {
		"label": "ZIPLA.DLL",
		"tag": "ZPL",
		"file": "yercekimi_yok.dll",
		"say": "yercekimi.dll EKSİK! YUKARI!",
		"tint": RetroUI.ACCENT_GREEN,
	},
	"dondur": {
		"label": "DON.DLL",
		"tag": "DON",
		"file": "yanit_vermiyor.dll",
		"say": "YANIT VERMİYOR! HAVADA DONDU!",
		"tint": RetroUI.SHIELD_BLUE,
	},
	"dev": {
		"label": "BOYUT.DLL",
		"tag": "DEV",
		"file": "boyut_siniri.dll",
		"say": "boyut_siniri.dll SİLİNDİ! 72 PUNTO!",
		"tint": RetroUI.CARDBOARD,
	},
}

const LIST: Array[Dictionary] = [
	{
		"name": "GÜNCELLEME BANDI",
		"file": "guncelleme_bandi.exe",
		"need": "cep_don",
		"gift": "kaydir", "look": "bant",
		"worth": 225.0,
		"times": [28.0, 18.0],
		"top": 476.0,
		"pit": -130.0,
		"far": 1780.0,
		"copy": [1120.0, 1.85],
		"prize": [830.0, 1.55],
		"parts": [
			# Giriş: ilk yükleme rayı. %0'dan %99'a doğru hızlan.
			["blok", -480, 0, 580, 130],
			["yazi", 56, 76, "RAYA ATLA, YÜKLEN!"],
			["ray", 118, 22, 232, 46, 250],
			["bit", 148, 52, 5, 42, 9],
			# 1. Kayıt ve 1. Yol Ayrımı: elde [DON, ROKET] var.
			# ROKET.DLL kalın güvenlik duvarını delip üst hızlı raya oturur; DON.DLL alttan orta raya çıkarır; .dll'siz hat fabrika çukurundan dolaşır.
			["blok", 376, 68, 174, 198],
			["kayit", 418, 68],
			["dll", 468, 94, "dondur"],
			["dll", 514, 94, "roket"],
			["yazi", 522, 126, "HAVADA [w3_down] SİL • YERDE DEĞİŞTİR"],
			["ates", 612, 48, 82, 172],
			["ray", 712, 126, 402, 12, 340],
			["bit", 748, 156, 5, 76, 2],
			["yazi", 870, 194, "ÜST RAY: ROKET.DLL İLE DEL"],
			# Orta ray: DON.DLL seçilince alttan tırmanıp yakalanır (yavaş hattan hızlı, üst raydan yavaş).
			["ray", 746, 90, 326, 28, 235],
			# Alt yavaş hat (.dll gerekmez): ters bant + çarpı -> .ZIP presi -> yay -> donan pencere.
			["bant", 560, -24, 112, -55],
			["x", 604, -24, 22],
			["blok", 714, -76, 180, 54],
			["blok", 772, 42, 72, 16],
			["x", 772, 42, 72],
			["pres", 790, 26, 36, 102, 2.2, 0.0],
			["blok", 930, -54, 92, 76],
			["yay", 978, -54, 130],
			["don", 1038, 52, 56],
			# 2. Kayıt ve 2. Yol Ayrımı: ZIPLA.DLL doğrudan üst rafa (veya sol üst gizli altın tavanına) fırlatır.
			# DON.DLL da üst rafa çıkarır (daha yavaş); ROKET.DLL dış hattaki engelleri keser; .dll'siz hat %100! fırlatmasından dolaşır.
			["blok", 1138, 118, 166, 248],
			["kayit", 1184, 118],
			["dll", 1236, 144, "zipla"],
			["dll", 1280, 174, "roket"],
			["yazi", 1232, 202, "ZIPLA.DLL: ÜST RAYA FIRLA"],
			# Gizli altın tavanı (2. kayıttan ZIPLA.DLL ile doğrudan yukarı-sola, 3. kaydı atlar).
			["raf", 1086, 356, 126],
			["altin", 1148, 384],
			# 2. ayrım üst kestirme rayı.
			["ray", 1356, 266, 100, 10, 275],
			# 2. ayrım dış yavaş hattı (.dll gerekmez): yavaş ray + çember -> ateşli balkon -> %100! fırlatma rayı.
			["ray", 1334, 104, 158, 18, 210],
			["cember", 1414, 134, 11, 0, 52, 2.2],
			["blok", 1514, 124, 98, 254],
			["ates", 1554, 124, 16, 68],
			["ray", 1626, 138, 100, 34, 215, 148],
			["yazi", 1648, 218, "GÜNCELLEME %99 — SAKIN KAPATMA"],
			["bit", 1712, 206, 4, -8, 26],
			# 3. Kayıt (tek yönlü raf: alttan tavan/duvar hilesi yok) ve üst dönüş hattı.
			["raf", 1456, 276, 240],
			["x", 1568, 276, 22],
			["kayit", 1522, 276],
			["ray", 1432, 274, -310, 0, 275],
			["bit", 1396, 300, 5, -56, 0],
			["blok", 996, 270, 108, 16],
			["dll", 1046, 296, "roket"],
			["ray", 974, 274, -206, -4, 255],
			["ates", 870, 270, 16, 68],
			["yazi", 878, 360, "[w3_dash] İLE ATEŞTEN GEÇ"],
			# 4. Kayıt ve 3. Yol Ayrımı: ROKET.DLL duvarı deler, ZIPLA üstünden aşar, DON alttan üst raya taşır; .dll'siz hat alttan dolaşır.
			["blok", 614, 268, 134, 16],
			["kayit", 688, 268],
			["dll", 662, 294, "dondur"],
			["dll", 626, 294, "zipla"],
			["yazi", 648, 344, "ÜST RAY: ROKET / ZIPLA / DON"],
			["ates", 488, 250, 82, 142],
			["ray", 464, 304, -236, -34, 335],
			["bit", 428, 326, 4, -52, -8],
			# 3. ayrım alt yavaş hattı (.dll gerekmez): donan pencere -> ters bant + çember -> yay.
			["don", 516, 186, 56],
			["bant", 384, 142, 104, 58],
			["cember", 436, 174, 11, 0, 38, 2.2],
			["blok", 252, 134, 96, 16],
			["yay", 276, 134, 154],
			# Başlangıcın üstünde bitiş.
			["blok", -40, 264, 256, 16],
			["bit", 174, 288, 5, -34, 0],
			["son", 10, 264],
		],
		"way": [
			[84, 0], [200, 38], [330, 64], [418, 68], [514, 68],
			[740, 126], [920, 132], [1080, 137], [1184, 118], [1236, 118],
			[1300, 118], [1396, 270], [1522, 276],
			[1340, 274], [1170, 274], [1046, 270], [920, 272], [790, 270],
			[688, 268], [626, 268], [590, 420], [520, 420], [430, 299], [280, 278], [180, 264], [10, 264],
		],
	},
	{
		"name": "ÇAKIŞMA ARENASI",
		"file": "cakisma_arenasi.exe",
		"need": "kaydir",
		"gift": "gorev", "look": "kavga",
		"worth": 265.0,
		"times": [30.0, 18.0],
		"top": 520.0,
		"pit": -120.0,
		"far": 1600.0,
		"copy": [1330.0, 1.85],
		"prize": [980.0, 1.55],
		"parts": [
			# Giriş: Antivirüs ile Hızlandırıcı birbirine giriyor; kavga eden pencerelerin kendisi yol.
			["blok", -480, 0, 586, 120],
			["yazi", 56, 76, "KAVGA EDEN PENCERELER YOLUN KENDİSİ!"],
			["kavga", 136, 14, 90, 22, 48, 0, 2.8, 0.0, 0],
			["kavga", 322, 14, 90, 22, -48, 0, 2.8, 0.0, 1],
			["bit", 198, 52, 4, 42, 0],
			# 1. Kayıt ve 1. Yol Ayrımı: elde [DON, ZIPLA] var.
			# ZIPLA.DLL üst kavga otobanına fırlatır; DON.DLL dondurup tırmandırır (daha yavaş); .dll'siz hat alt kavga ringinden dolaşır.
			["blok", 436, 18, 152, 138],
			["kayit", 476, 18],
			["dll", 522, 44, "dondur"],
			["dll", 564, 44, "zipla"],
			["yazi", 516, 100, "ÜST KAVGA: ZIPLA.DLL • YERDE DEĞİŞTİR"],
			# Orta kırmızı darbe duvarı: .dll'siz geçişi alt ringe iter.
			["darbe", 748, 32, 82, 116, 0, 14, 2.4, 0.0],
			# Üst kavga otobanı.
			["kavga", 648, 172, 98, 22, 54, 0, 2.6, 0.0, 0],
			["darbe", 794, 182, 26, 16, 0, 52, 2.0, 0.0],
			["kavga", 864, 172, 98, 22, -54, 0, 2.6, 0.0, 1],
			["bit", 694, 206, 4, 62, 0],
			# Alt kavga ringi (.dll gerekmez): Alt+Tab pencere -> çarpışan iki pencere + darbe -> kavga asansörü -> Alt+Tab geri dönüşü.
			["yazi", 760, -96, "ALT RİNG: KAVGA PENCERELERİNDEN TIRMAN"],
			["odak", 602, -36, 94, 2.8, 0.0, 0],
			["kavga", 714, -62, 86, 22, 34, 0, 2.6, 0.0, 1],
			["darbe", 826, -50, 24, 16, 0, 48, 2.0, 0.2],
			["kavga", 868, -46, 86, 22, -34, 0, 2.6, 0.0, 0],
			["kavga", 968, -20, 68, 22, 0, 64, 2.4, 0.0, 1],
			["odak", 884, 88, 78, 2.8, 0.5, 0],
			# 2. Kayıt ve 2. Yol Ayrımı (Kavga Kulesi): DON.DLL (veya ZIPLA.DLL) asansörden 3. kayda çıkarır;
			# ROKET.DLL darbe duvarını delip dış asansöre geçer; .dll'siz hat kulenin altından tırmanır.
			["blok", 1042, 136, 162, 256],
			["kayit", 1084, 136],
			["dll", 1126, 162, "roket"],
			["dll", 1170, 162, "dondur"],
			["yazi", 1126, 212, "KAVGA KULESİ: DON.DLL YÜKSELTİR, ROKET DELER"],
			# Gizli altın gök halkası (2. kayıttan DON.DLL/ZIPLA.DLL ile doğrudan yukarı-sola, 3. kaydı atlar).
			["raf", 1106, 292, 62],
			["raf", 974, 394, 108],
			["altin", 1028, 422],
			# İç kavga asansörü ve darbe kalkanı.
			["kavga", 1230, 140, 86, 22, 0, 54, 2.4, 0.0, 0],
			["darbe", 1330, 164, 82, 154, 0, 6, 2.2, 0.0],
			# Dış kavga kulesi (.dll gerekmez): alt kavga -> Alt+Tab -> dış kavga asansörü -> üst Alt+Tab.
			["kavga", 1354, 102, 86, 22, 34, 0, 2.6, 0.0, 1],
			["odak", 1478, 128, 92, 2.8, 0.0, 0],
			["kavga", 1476, 186, 88, 22, 0, 78, 2.4, 0.5, 1],
			["odak", 1426, 314, 88, 2.8, 0.5, 0],
			["bit", 1516, 214, 4, 0, 28],
			# 3. Kayıt ve üst kat kavga otobanı (pencereler yolun kendisi).
			["raf", 1216, 348, 172],
			["kayit", 1296, 348],
			["yazi", 1296, 410, "ÜST KAVGA OTOBANI!"],
			["kavga", 1106, 346, 88, 22, -42, 0, 2.6, 0.0, 1],
			["darbe", 1044, 368, 26, 16, 0, 52, 2.0, 0.25],
			["kavga", 928, 346, 88, 22, 42, 0, 2.6, 0.0, 0],
			["blok", 808, 344, 98, 16],
			["dll", 856, 370, "dondur"],
			["yazi", 872, 438, "BİRİ ANTİVİRÜS, ÖBÜRÜ KENDİNİ VİRÜS SANIYOR"],
			["odak", 700, 342, 88, 2.6, 0.0, 1],
			# 4. Kayıt ve 3. Yol Ayrımı: ROKET.DLL kırmızı darbe duvarını delip son kavgaya çıkar;
			# DON.DLL alttan dondurup üst kavgaya tırmandırır; .dll'siz hat alttaki kavga asansöründen dolaşır.
			["blok", 548, 340, 132, 16],
			["kayit", 624, 340],
			["dll", 594, 366, "dondur"],
			["dll", 560, 366, "roket"],
			["yazi", 592, 420, "ROKET DELER, DON ALTTAN ÇIKARIR"],
			["darbe", 434, 294, 82, 180, 0, 14, 2.4, 0.0],
			["kavga", 290, 336, 104, 22, -46, 0, 2.4, 0.0, 0],
			# 3. ayrım alt yavaş hattı (.dll gerekmez): Alt+Tab -> kavga + darbe -> kavga asansörü.
			["odak", 456, 218, 86, 2.6, 0.0, 0],
			["kavga", 342, 190, 86, 22, -32, 0, 2.6, 0.0, 1],
			["darbe", 336, 214, 24, 16, 0, 46, 2.0, 0.0],
			["kavga", 220, 218, 72, 22, 0, 68, 2.4, 0.0, 0],
			# Başlangıcın üstünde bitiş.
			["blok", -40, 334, 248, 16],
			["bit", 168, 358, 5, -34, 0],
			["son", 10, 334],
		],
		"way": [
			[84, 0], [200, 14], [340, 14], [476, 18], [564, 18],
			[720, 172], [886, 172], [1084, 136], [1126, 136],
			[1272, 166], [1296, 348],
			[1128, 346], [992, 346], [856, 344], [744, 342],
			[624, 340], [560, 340], [322, 336], [180, 334], [10, 334],
		],
	},
]


static func data(at: int) -> Dictionary:
	return LIST[at - OFFSET]


static func giver(move: String) -> int:
	for i in LIST.size():
		if str(LIST[i].gift) == move:
			return OFFSET + i
	return -1


static func medal(at: int, seconds: float) -> int:
	var times: Array = data(at).times
	return 2 if seconds <= float(times[1]) else (1 if seconds <= float(times[0]) else 0)


## Yalnızca arama aracına yol tarifi. Gizli yola ışınlama yok.
static func route(at: int, gold: bool, slow: bool = false) -> Array:
	var base: Array = LIST[at - OFFSET].way
	if at == 6:
		if gold:
			return [
				[84, 0], [200, 38], [330, 64], [418, 68], [514, 68],
				[740, 126], [920, 132], [1080, 137], [1184, 118], [1236, 118],
				[1150, 364], [1046, 270], [920, 272], [790, 270],
				[688, 268], [626, 268], [590, 420], [520, 420], [430, 299], [280, 278], [180, 264], [10, 264],
			]
		if slow:
			return [
				[84, 0], [200, 38], [330, 64], [418, 68],
				[648, -24], [744, -76], [870, -76], [978, -54], [1066, 52],
				[1184, 118], [1300, 118], [1468, 120], [1590, 124], [1680, 156],
				[1725, 300], [1650, 312], [1522, 302], [1480, 312], [1340, 274], [1170, 274], [1046, 270],
				[920, 272], [790, 270], [688, 268], [544, 186], [404, 142],
				[276, 134], [180, 264], [10, 264],
			]
		return base
	if gold:
		return [
			[84, 0], [200, 14], [340, 14], [476, 18], [564, 18],
			[720, 172], [886, 172], [1084, 136], [1126, 136],
			[1136, 292], [1028, 404], [992, 346], [856, 344], [744, 342],
			[624, 340], [560, 340], [322, 336], [180, 334], [10, 334],
		]
	if slow:
		return [
			[84, 0], [200, 14], [340, 14], [476, 18],
			[648, -36], [774, -62], [894, -46], [1002, -16], [1002, 44],
			[924, 88], [1084, 136], [1200, 136], [1412, 102], [1522, 128],
			[1518, 200], [1518, 260], [1466, 314], [1296, 348],
			[1128, 346], [992, 346], [856, 344], [744, 342], [624, 340],
			[498, 218], [368, 190], [256, 226], [256, 284], [180, 334], [10, 334],
		]
	return base
