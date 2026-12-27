extends RefCounted
## Resimlerim. Solda galeri, sağda bitmeyen bir "Adsız". Ölçüler W3Tracks ile aynı.
## tirnak  a v en yükseliş erişim   V, tırnağın taşıdığı Disket'in AYAK hizası.
## citlat  a v en boy               Avucun ortası, tutma genişliği, fırlatma yüksekliği.
## tuval / silgi / leke  a v en boy Sol alt köşeden yukarı ölçülür.
## Kestirmeyi ele veren incecik altın yaldız hariç altına giden para dizisi yok.

const MOVES: Dictionary[String, Dictionary] = {
	"cirt": {"name": "CIRT", "text": "[W] basılı tut. Artık düz tavana da yapışırsın."},
	"cetvel": {"name": "CETVEL", "text": "Havada atıl. Zıplamayı tutarsan biraz daha düz gidersin."},
}

const LIST: Array[Dictionary] = [
	{
		"name": "ALTI PARMAK GALERİSİ", "file": "el_duzeltildi(6).jpg", "need": "sans", "gift": "cirt", "look": "muze",
		"worth": 156.0, "times": [40.0, 27.0], "top": 406.0, "pit": -112.0, "far": 1650.0,
		"copy": [770.0, 1.85], "prize": [570.0, 1.55],
		"parts": [
			# Resme dokunmak yasak. Resim sana dokunabilir.
			["blok", -480, 0, 816, 116], ["yazi", 172, 146, "[w3_up] BASILI TUT, TABLO SENİ ÇEKSİN"],
			["tirnak", 108, 42, 268, 60, 86], ["bit", 164, 70, 5, 36, 8],
			["blok", 336, 64, 162, 180], ["kayit", 420, 64],
			# Çukurun ötesindeki çerçeveye kafa atanın cezası yalnızca alnında imza.
			["tirnak", 470, 122, 334, -54, 94], ["bit", 514, 130, 6, 43, -7],
			["yazi", 728, 16, "ÇERÇEVEDE BIRAK"], ["blok", 740, 0, 140, 116],
			["blok", 826, 220, 54, 164], ["bit", 796, 24, 3, 32, 0],
			# Paspartunun altında fazladan bir başparmak. Altına inip parmağı çıtlat.
			["blok", 880, -68, 122, 48], ["citlat", 941, -32, 80, 316], ["altin", 941, 174],
			["blok", 1002, 0, 230, 116], ["kayit", 1042, 0],
			["yazi", 1124, 164, "AVUÇTA [w3_up] TUT, BIRAKINCA ÇIT!"],
			["citlat", 1170, 34, 82, 102], ["bit", 1200, 82, 3, 24, 24],
			["blok", 1264, 108, 386, 224], ["kayit", 1362, 108],
			["yazi", 1450, 170, "BEŞİ POZ VERİYOR. BİRİ ÇALIŞIYOR."],
			# İkinci çıtlatmadan sonra yön değiştirip havada yeniden tut.
			["citlat", 1582, 144, 92, 168], ["bit", 1582, 206, 4, 0, 30],
			["blok", 1430, 248, 82, 18], ["yazi", 1518, 370, "ÇIT! SONRA YİNE TUT"],
			["tirnak", 1044, 284, 420, 24, 94], ["bit", 1124, 304, 6, 50, 3],
			["blok", 1002, 222, 136, 18],
			["blok", 684, 220, 142, 18], ["kayit", 752, 220],
			# Son portrenin altından kay. Yaldızlı çiviye kadar bekleme.
			["tirnak", 342, 288, 370, -14, 86], ["bit", 396, 302, 6, 46, -2],
			["blok", 362, 198, 288, 16], ["x", 390, 198, 228],
			["blok", 254, 406, 62, 146], ["yazi", 464, 382, "ÇİVİYİ GEÇİNCE BIRAK"],
			["blok", -36, 196, 420, 16], ["bit", 84, 216, 6, 36, 0], ["son", 4, 196],
		],
		"way": [[66, 0], [156, 53], [300, 85], [420, 64], [538, 111], [702, 84], [784, 32], [854, 0],
			[1042, 0], [1170, 34], [1240, 128], [1362, 108], [1582, 144], [1550, 266], [1460, 292],
			[1250, 296], [1060, 285], [1014, 222], [850, 220], [752, 220], [654, 276], [464, 284],
			[364, 280], [314, 216], [210, 196], [4, 196]],
	},
	{
		"name": "BOŞ TUVAL", "file": "adsiz_son_bu_sefer_cizicem.png", "need": "kafa", "gift": "cetvel", "look": "muze",
		"worth": 186.0, "times": [40.0, 27.0], "top": 410.0, "pit": -100.0, "far": 1660.0,
		"copy": [930.0, 1.85], "prize": [690.0, 1.55],
		"parts": [
			# Fırça sensin. İlk yanlış çizgiyi silgi toparlar. Kırmızıyı daha açmadık.
			["blok", -480, 0, 846, 110], ["tuval", 94, -100, 1566, 510],
			["yazi", 210, 150, "[w3_jump] BİR YUKARI, BİR AŞAĞI"],
			["bit", 202, 22, 5, 26, 21], ["silgi", 324, 74, 32, 114],
			["blok", 366, 74, 134, 184], ["kayit", 406, 74],
			["yazi", 490, 154, "[w3_dash] DÜMDÜZ ÇİZER"],
			["blok", 580, 202, 54, 136], ["silgi", 638, -8, 32, 84],
			["blok", 590, 0, 244, 110], ["kayit", 738, 0], ["bit", 546, 68, 4, 21, -16],
			["yazi", 746, 120, "SİLGİ EĞRİYİ ALIR"],
			# Boyanmamış dikişten yukarı saparsan imzanı önce sen atarsın.
			["altin", 934, 186], ["blok", 992, 204, 510, 16],
			["leke", 1040, -100, 78, 154], ["leke", 1230, 76, 72, 112],
			["yazi", 969, -54, "KIRMIZI HÂLÂ ISLAK!"], ["bit", 1034, 108, 4, 40, 0],
			["silgi", 1340, 0, 34, 92], ["blok", 1308, 0, 352, 110], ["kayit", 1426, 0],
			["yazi", 1498, 138, "TUVAL BİTTİ. KENARA ÇİZ."], ["bit", 1582, 74, 6, 0, 36],
			# Silgi yatay. Dönüşte tavanı cetvel yapıp boyanın üstünden geç.
			["silgi", 1504, 302, 154, 26], ["blok", 1038, 380, 366, 20],
			["yazi", 1270, 398, "[w3_up] TUT. CIRT!"], ["leke", 1118, 204, 192, 84],
			["bit", 1160, 344, 5, 44, 0],
			["blok", -38, 204, 912, 16], ["kayit", 788, 204], ["silgi", 814, 204, 34, 80],
			# İmza. Bir alttan, bir üstten, sonra tek çizgide bırak.
			["leke", 622, 288, 64, 122], ["leke", 388, 204, 84, 82], ["leke", 198, 292, 48, 118],
			["bit", 570, 262, 4, -32, 22], ["bit", 336, 316, 4, -30, -22],
			["silgi", 130, 204, 32, 78], ["bit", 56, 230, 3, 30, 0], ["son", 4, 204],
		],
		"way": [[82, 0], [204, 8], [326, 96], [406, 90], [514, 74], [604, 12], [738, 8], [860, 8],
			[1020, 94], [1100, 100], [1256, 22], [1426, 16], [1570, 44], [1580, 190], [1560, 298],
			[1430, 302], [1230, 328], [1070, 328], [954, 258], [788, 222], [648, 222],
			[498, 316], [402, 322], [244, 226], [128, 220], [4, 204]],
	},
]

## Yalnızca arama aracına yol tarifi. Gizli yola ışınlama yok.
static func route(at: int, gold: bool) -> Array:
	var path: Array = LIST[at - 4].way
	if not gold:
		return path
	if at == 4:
		return path.slice(0, 8) + [[941, -32], [941, 158], [900, 248]] + path.slice(18)
	return path.slice(0, 8) + [[934, 44], [934, 170], [906, 232]] + path.slice(19)
