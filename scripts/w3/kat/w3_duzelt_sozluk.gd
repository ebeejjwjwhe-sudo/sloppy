extends RefCounted
## OTOMATİK DÜZELTME'nin sözlüğü. Anahtar sırası duzelt_esya.png karelerinin sırasıdır (tools/build_duzelt.py WORDS); araya kelime girerse resim de yeniden üretilir.
## bad: Boss atınca ne yapar (at, kovala, dus, dalga, kur, tuzak, don). good: sen yapınca ne yapar (HELP). power: vuruşu.

const WORDS: Dictionary[String, Dictionary] = {
	"TAŞ": {"bad": "at", "good": "vur", "power": 12.0}, "KAŞ": {"bad": "kovala", "good": "vur", "power": 9.0}, "KUŞ": {"bad": "kovala", "good": "yavru", "power": 6.0},
	"BAŞ": {"bad": "at", "good": "vur", "power": 15.0}, "YAŞ": {"bad": "at", "good": "sil", "power": 7.0}, "TUŞ": {"bad": "tuzak", "good": "buyut", "power": 7.0},
	"DUŞ": {"bad": "kur", "good": "sil", "power": 8.0}, "DİŞ": {"bad": "kur", "good": "vur", "power": 13.0}, "DİL": {"bad": "don", "good": "vur", "power": 11.0},
	"BUZ": {"bad": "dus", "good": "dondur", "power": 8.0}, "MUZ": {"bad": "tuzak", "good": "sersem", "power": 10.0}, "TUZ": {"bad": "at", "good": "vur", "power": 10.0},
	"SEL": {"bad": "dalga", "good": "sil", "power": 9.0}, "SAL": {"bad": "dalga", "good": "siper", "power": 6.0}, "TEL": {"bad": "don", "good": "vur", "power": 12.0},
	"JEL": {"bad": "tuzak", "good": "buyut", "power": 6.0}, "ÇAN": {"bad": "dus", "good": "sersem", "power": 11.0}, "CAN": {"bad": "kovala", "good": "can", "power": 6.0},
	"ÇAM": {"bad": "dus", "good": "siper", "power": 7.0}, "FİL": {"bad": "dus", "good": "vur", "power": 20.0}, "PİL": {"bad": "kur", "good": "yavru", "power": 7.0},
	"ZİL": {"bad": "kur", "good": "sersem", "power": 9.0}, "ZAR": {"bad": "at", "good": "zar", "power": 5.0}, "NAR": {"bad": "at", "good": "vur", "power": 12.0},
	"KAR": {"bad": "dalga", "good": "dondur", "power": 7.0}, "ARI": {"bad": "kovala", "good": "yavru", "power": 6.0}, "AYI": {"bad": "kovala", "good": "vur", "power": 18.0},
	"KAYA": {"bad": "dus", "good": "vur", "power": 17.0}, "MAYA": {"bad": "tuzak", "good": "buyut", "power": 8.0}, "KAFA": {"bad": "kovala", "good": "vur", "power": 15.0},
	"YILAN": {"bad": "kovala", "good": "vur", "power": 14.0}, "YALAN": {"bad": "at", "good": "sersem", "power": 10.0}, "KAZIK": {"bad": "tuzak", "good": "vur", "power": 14.0},
	"KAZAK": {"bad": "at", "good": "siper", "power": 7.0}, "KAYIK": {"bad": "dalga", "good": "siper", "power": 7.0}, "KAPAN": {"bad": "tuzak", "good": "vur", "power": 16.0},
	"KAZAN": {"bad": "kur", "good": "cek", "power": 9.0}, "KABAN": {"bad": "at", "good": "siper", "power": 8.0}, "SOPA": {"bad": "don", "good": "vur", "power": 16.0},
	"SOBA": {"bad": "kur", "good": "yavru", "power": 8.0}, "SODA": {"bad": "at", "good": "sil", "power": 8.0},
}
## Senin kelimelerinin işi: önizlemede yazar.
const HELP: Dictionary[String, Dictionary] = {
	"vur": {"name": "VURUR", "tint": Color("ff8a5a")}, "yavru": {"name": "YANINDA ATEŞ EDER", "tint": Color("ffd84a")}, "sil": {"name": "MERMİLERİ GERİ YOLLAR", "tint": Color("58a8ff")},
	"buyut": {"name": "SONRAKİ KELİME x2", "tint": Color("ff9ad0")}, "dondur": {"name": "HER ŞEYİ DONDURUR", "tint": Color("a8ecff")}, "sersem": {"name": "SERSEMLETİR", "tint": Color("c79aff")},
	"siper": {"name": "SENİ KORUR", "tint": Color("6fe0a0")}, "can": {"name": "CAN VERİR", "tint": Color("ff6a7a")}, "zar": {"name": "NE ÇIKARSA", "tint": Color("ffffff")}, "cek": {"name": "YUTAR, KUSAR", "tint": Color("8ff05a")},
}
## Altı saniye içinde bu iki kelimeyi yapınca deyim olur.
const PAIRS: Array[Dictionary] = [
	{"a": "KUŞ", "b": "BAŞ", "name": "KUŞBAŞI", "act": "yavru"}, {"a": "KUŞ", "b": "DİL", "name": "KUŞ DİLİ", "act": "sersem"}, {"a": "TUZ", "b": "BUZ", "name": "TUZLA BUZ", "act": "dondur"},
	{"a": "ARI", "b": "KUŞ", "name": "ARI KUŞU", "act": "yavru"}, {"a": "AYI", "b": "KAPAN", "name": "AYI KAPANI", "act": "sersem"}, {"a": "DİŞ", "b": "TEL", "name": "DİŞ TELİ", "act": "siper"},
	{"a": "BUZ", "b": "DUŞ", "name": "SOĞUK DUŞ", "act": "dondur"}, {"a": "TAŞ", "b": "KAFA", "name": "TAŞ KAFA", "act": "sersem"}, {"a": "KAYA", "b": "TUZ", "name": "KAYA TUZU", "act": "sil"},
	{"a": "BAŞ", "b": "DİŞ", "name": "DİŞE DİŞ, BAŞA BAŞ", "act": "siper"},
]
const LETTERS := "KTBYDUZSLMÇAİRPF"

static var _order := {}


static func frame(word: String) -> int:
	if _order.is_empty():
		for key: String in WORDS:
			_order[key] = _order.size()
	return _order.get(word, 0)


static func swap(word: String, i: int, letter: String) -> String:
	return word.substr(0, i) + letter + word.substr(i + 1)


## Bu kelimenin tek harfle varabildiği kelimeler: [{i, letter, to}]
static func turns(word: String) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for to: String in WORDS:
		if to.length() != word.length():
			continue
		var at := -1
		var count := 0
		for i in word.length():
			if word[i] != to[i]:
				at = i
				count += 1
		if count == 1:
			list.append({"i": at, "letter": to[at], "to": to})
	return list


static func pair(a: String, b: String) -> Dictionary:
	for row in PAIRS:
		if row.a == a and row.b == b or row.a == b and row.b == a:
			return row
	return {}
