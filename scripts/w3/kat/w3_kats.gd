class_name W3Kats
extends RefCounted
## Katların kütüğü. Her kat kendi dosyasındadır ve şu sabitleri taşır (biçimi W3Kat'ın başında yazar):
## NAME, HOW, COUNT, JOBS, BOARD, DEX, RULES, COMBOS, BAKI.

const PATH := "res://scripts/w3/kat/w3_kat_%s.gd"
## Her katta bulunan ortak geliştirme.
const PUP := {"id": "yavru", "name": "YAVRU", "text": "Bir yavru Buldok. Sen başka kattayken de burada çalışır.", "cost": 40.0, "grow": 2.1, "most": 8, "value": 1.0, "unit": "+", "sheet": "yavru", "frame": 0}

static var _scripts: Dictionary[String, GDScript] = {}
static var _facts: Dictionary[String, Dictionary] = {}


static func script_of(id: String) -> GDScript:
	if not _scripts.has(id):
		_scripts[id] = load(PATH % id) as GDScript
	return _scripts[id]


static func fact(id: String, key: String) -> Variant:
	if not _facts.has(id):
		_facts[id] = script_of(id).get_script_constant_map()
	return _facts[id].get(key)


## Satılan her şey; ortak yavru sondadır.
static func board(id: String) -> Array:
	return (fact(id, "BOARD") as Array) + [PUP]


static func row(id: String, up: String) -> Dictionary:
	for item: Dictionary in board(id):
		if item.id == up:
			return item
	return {}


## "kat:geliştirme" -> görünen adı.
static func name_of(key: String) -> String:
	return str(row(key.get_slice(":", 0), key.get_slice(":", 1)).get("name", "?"))


## Seviyenin okunur sayısı: "x" çarpan, "+" adet, "%" yüzde, "-%" azalma, "sn" saniye, "-sn" azalan saniye.
static func show(item: Dictionary, level: int) -> String:
	var gain := float(item.get("value", 1.0)) * level
	match str(item.get("unit", "+")):
		"x":
			return "x%.2f" % (1.0 + gain)
		"%":
			return "%%%d" % roundi(gain * 100.0)
		"-%":
			return "-%%%d" % roundi(gain * 100.0)
		"sn":
			return "%.1f sn" % (float(item.get("base", 0.0)) + gain)
		"-sn":
			return "%.1f sn" % maxf(0.1, float(item.get("base", 0.0)) - gain)
	return W3Progress.short(float(item.get("base", 0.0)) + gain) if gain >= 1000.0 else str(snappedf(float(item.get("base", 0.0)) + gain, 0.1)).trim_suffix(".0")
