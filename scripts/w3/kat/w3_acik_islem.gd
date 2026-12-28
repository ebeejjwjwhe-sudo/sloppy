extends RefCounted
## HEP AÇIK'ın pencereleri ve BİRLEŞİK İŞLEM'leri (iki saklı pencere art arda açılınca). Resim sırası KINDS'tır (tools/build_acik.py aynı sırayı yazar).

const KINDS: Array[String] = ["yastik", "yumruk", "yalvar", "koruyucu", "esneme", "kapak", "horultu", "tarama", "kilit", "sonlandir", "oncelik", "cpu", "elektrik", "hortum", "kapat", "yeniden", "mini"]

const AILE: Dictionary[String, Dictionary] = {
	"agir": {"name": "AĞIR", "tint": Color("ffb13c")},
	"elek": {"name": "ELEKTRİK", "tint": Color("ffe85a")},
	"ruzgar": {"name": "RÜZGÂR", "tint": Color("6fffe8")},
	"ses": {"name": "SES", "tint": Color("ff8fd0")},
}

## aile, pencere boyu, senken vuruşu (birinci boyda), penceresinin başlığı.
const WINDOWS: Dictionary[String, Dictionary] = {
	"yastik": {"title": "yastik.exe", "aile": "agir", "size": Vector2(68, 62), "power": 27.0},
	"yumruk": {"title": "yumruk.exe", "aile": "agir", "size": Vector2(66, 66), "power": 30.0},
	"yalvar": {"title": "lutfen.exe", "aile": "ses", "size": Vector2(62, 64), "power": 28.0},
	"koruyucu": {"title": "ekran_koruyucu", "aile": "agir", "size": Vector2(88, 66), "power": 15.0},
	"esneme": {"title": "esneme.wav", "aile": "ruzgar", "size": Vector2(86, 84), "power": 9.0},
	"kapak": {"title": "goz_kapagi", "aile": "agir", "size": Vector2(96, 70), "power": 42.0},
	"horultu": {"title": "horultu.mp3", "aile": "ses", "size": Vector2(70, 72), "power": 18.0},
	"tarama": {"title": "tarama %47", "aile": "elek", "size": Vector2(78, 62), "power": 9.0},
	"kilit": {"title": "kilit.sys", "aile": "agir", "size": Vector2(56, 62), "power": 24.0},
	"sonlandir": {"title": "SONLANDIR", "aile": "agir", "size": Vector2(66, 68), "power": 44.0},
	"oncelik": {"title": "ÖNCELİK: YÜKSEK", "aile": "agir", "size": Vector2(92, 90), "power": 46.0},
	"cpu": {"title": "CPU %100", "aile": "elek", "size": Vector2(84, 66), "power": 20.0},
	"elektrik": {"title": "priz.sys", "aile": "elek", "size": Vector2(68, 70), "power": 38.0},
	"hortum": {"title": "sogutucu.sys", "aile": "ruzgar", "size": Vector2(72, 74), "power": 9.0},
	"kapat": {"title": "KAPATILIYOR", "aile": "elek", "size": Vector2(120, 90), "power": 44.0},
	"yeniden": {"title": "yeniden_baslat", "aile": "ses", "size": Vector2(66, 68), "power": 12.0},
	"mini": {"title": "ben (2)", "aile": "ses", "size": Vector2(40, 42), "power": 13.0},
}

## İki ailenin buluşması (anahtar alfabetik). act: sersem, supur, yildirim, halka, girdap, sacma.
const PAIRS: Dictionary[String, Dictionary] = {
	"agir+agir": {"name": "ÇİFT TIK", "act": "sersem"},
	"agir+elek": {"name": "PRİZ DÜŞTÜ", "act": "sersem"},
	"agir+ruzgar": {"name": "PENCERE FIRTINASI", "act": "supur"},
	"agir+ses": {"name": "ÜST KOMŞU", "act": "supur"},
	"elek+elek": {"name": "SİGORTA ATTI", "act": "yildirim"},
	"elek+ruzgar": {"name": "ŞİMŞEKLİ KLİMA", "act": "yildirim"},
	"elek+ses": {"name": "DEV HOPARLÖR", "act": "halka"},
	"ruzgar+ruzgar": {"name": "VANTİLATÖR KAVGASI", "act": "girdap"},
	"ruzgar+ses": {"name": "DEV HAPŞIRIK", "act": "sacma"},
	"ses+ses": {"name": "KOMŞULAR UYANDI", "act": "halka"},
}


static func frame(kind: String) -> int:
	return KINDS.find(kind)


static func family(kind: String) -> String:
	return WINDOWS[kind].aile if WINDOWS.has(kind) else ""


static func pair(a: String, b: String) -> String:
	return "%s+%s" % ([a, b] if a < b else [b, a])
