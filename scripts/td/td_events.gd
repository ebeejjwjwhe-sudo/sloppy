class_name TdEvents
extends RefCounted
## Diyar olaylarının listesi ve seçimi. Yeni olay = build_world2.py EVENTS satırı + events/ altında sınıf + KINDS satırı.

const Hurdalik := preload("res://scripts/td/events/hurdalik.gd")
const Bataklik := preload("res://scripts/td/events/bataklik.gd")
const Sehir := preload("res://scripts/td/events/sehir.gd")
const Col := preload("res://scripts/td/events/col.gd")
const Tapinak := preload("res://scripts/td/events/tapinak.gd")
const Ortak := preload("res://scripts/td/events/ortak.gd")

const KINDS := {
	"yagmur": Hurdalik.Yagmur, "kamyon": Hurdalik.Kamyon, "miknatis": Hurdalik.Miknatis, "zemin": Hurdalik.Zemin,
	"camur": Bataklik.Camur, "lehim": Bataklik.Lehim, "davul": Bataklik.Davul, "olta": Bataklik.Olta,
	"kesinti": Sehir.Kesinti, "revizyon": Sehir.Revizyon, "bardak": Sehir.Bardak, "zincir": Sehir.Zincir,
	"kum": Col.Kum, "slopcoin": Col.Slopcoin, "kabul": Col.Kabul, "bomba": Col.Bomba,
	"guncelleme": Tapinak.Guncelleme, "goz": Tapinak.Goz, "turing": Tapinak.Turing, "cizim": Tapinak.Cizim,
	"bosalt": Ortak.Bosalt, "hirsiz": Ortak.Hirsiz, "reklam": Ortak.Reklam, "indirim": Ortak.Indirim, "captcha": Ortak.Captcha, "mahkeme": Ortak.Mahkeme,
}


static func about(id: String) -> TdEventData:
	for item: TdEventData in TdProgress.pool("events"):
		if item.id == id:
			return item
	return null


static func make(id: String) -> TdEvent:
	return KINDS[id].new()


## Turun sıradaki olayı. İlk giriş hep diyarın kendi olayıdır; turda bir ortak olay gelir; aynı turda tekrar yoktur
## ve en uzun süredir görülmeyenlerden biri seçilir (torba: TdProgress.events, son görülen sonda).
static func pick(game: TdGame) -> String:
	var seen: Array = game.run.events
	var progress := game.progress
	if game.data.event not in progress.events and not game.run.overtime:
		return game.data.event
	var open := TdProgress.pool("events").filter(func(item: TdEventData) -> bool:
		return item.id not in seen and (game.run.overtime or item.board in [-1, game.index]) and make(item.id).fits(game))
	if not game.run.overtime:
		var shared: bool = seen.size() == int(game.run.guest)
		var fitting := open.filter(func(item: TdEventData) -> bool: return (item.board < 0) == shared)
		if not fitting.is_empty():
			open = fitting
	if open.is_empty():
		return game.data.event
	# Bir önceki turun üçü, başka seçenek varken beklesin.
	var recent := progress.events.slice(-3 - seen.size())
	var rested := open.filter(func(item: TdEventData) -> bool: return item.id not in recent)
	if not rested.is_empty():
		open = rested
	var ids := open.map(func(item: TdEventData) -> String: return item.id)
	ids.shuffle()
	ids.sort_custom(func(a: String, b: String) -> bool: return progress.events.rfind(a) < progress.events.rfind(b))
	var fresh := ids.filter(func(id: String) -> bool: return id not in progress.events)
	return ids[randi() % maxi(1, fresh.size() if not fresh.is_empty() else mini(2, ids.size()))]
