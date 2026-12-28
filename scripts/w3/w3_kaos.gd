class_name W3Kaos
extends CanvasLayer
## Coşkunun bütün katlarda ortak görünen yüzü (w3_cosku.gd sürer): açılışta oyun donup ekran çatlar, sonra BAŞKA katların yaratıkları ekranı basar.
## Fare (ve katın kendi karakteri, W3Kat.hands) değdiği yaratığı patlatır; patlattıkça ve zaman geçtikçe KAOS basamağı çıkar:
## 1 ekran çividen çıkar, 2 kat hızlanır, 3 renkler kayar, 4 gelenler devleşir. Katın kendi olayları altta sürer, kimse yaralanmaz.

const INTRO := 2.1
const MOST := 56
## Bir yaratık, coşku başlarkenki gelirin bu kadar saniyesini öder. Büyürse kapılar dakikalarca erken açılır (w3_check denge).
const SHARE := 0.04
const BOLD := preload("res://assets/fonts/sloppy_kalin.ttf")
## Basamak: patlatılan sayı ya da geçen saniye, hangisi önce gelirse.
const CLIMB: Array[int] = [8, 24, 46, 74]
const CLIMB_TIME: Array[float] = [5.0, 12.0, 19.0, 25.0]
const RANKS: Array[String] = ["", "EKRAN ÇİVİDEN ÇIKTI", "HERKES HIZLANDI", "RENKLER KAYDI", "TAM SLOP"]
## Yeni gelenlerin arası (saniye), basamağa göre.
const FLOW: Array[float] = [0.55, 0.42, 0.32, 0.24, 0.17]

## tall ekrandaki boyu; dead ölü karesi (-1 yok); way: kos, yuz, dus, sek, pat.
const KIN: Dictionary[String, Dictionary] = {
	"koyun": {"sheet": "koyun", "first": 0, "frames": 6, "dead": 6, "tall": 46.0, "way": "kos", "cry": "me"},
	"pembe": {"sheet": "koyun_pembe", "first": 0, "frames": 6, "dead": 6, "tall": 46.0, "way": "kos", "cry": "me"},
	"inek": {"sheet": "inek", "first": 0, "frames": 6, "dead": 6, "tall": 62.0, "way": "kos", "cry": "mo"},
	"kopya": {"sheet": "disket", "first": 4, "frames": 8, "dead": -1, "tall": 72.0, "way": "kos", "cry": "top"},
	"kagit": {"sheet": "cikti", "first": 0, "frames": 4, "dead": 4, "tall": 34.0, "way": "dus", "cry": "pencere"},
	"tebrik": {"sheet": "tebrik", "first": 0, "frames": 3, "dead": 3, "tall": 62.0, "way": "pat", "cry": "carpi"},
	"yalniz": {"sheet": "yalniz", "first": 0, "frames": 3, "dead": 3, "tall": 62.0, "way": "pat", "cry": "carpi"},
	"virus": {"sheet": "virus", "first": 0, "frames": 3, "dead": 3, "tall": 62.0, "way": "sek", "cry": "carpi"},
	"mp3": {"sheet": "mp3", "first": 0, "frames": 6, "dead": 6, "tall": 48.0, "way": "yuz", "cry": "balik"},
	"film": {"sheet": "film", "first": 0, "frames": 6, "dead": 6, "tall": 54.0, "way": "yuz", "cry": "balik"},
	"mikrop": {"sheet": "maden_yaratik", "first": 0, "frames": 4, "dead": -1, "tall": 34.0, "way": "sek", "cry": "pit"},
	"esya": {"sheet": "maden_yutulan", "first": 0, "frames": 14, "dead": -1, "tall": 64.0, "way": "dus", "cry": "gulle", "still": true},
	"kafa": {"sheet": "boss_kafa", "first": 0, "frames": 5, "dead": 6, "tall": 60.0, "way": "sek", "cry": "boss_laf"},
	"balon": {"sheet": "gol_b7", "first": 0, "frames": 4, "dead": -1, "tall": 80.0, "way": "yuz", "cry": "gol_ham"},
}
const WAVES: Dictionary[String, Dictionary] = {
	"koyun": {"name": "KOYUN BASKINI", "kin": ["koyun", "pembe"], "count": 14},
	"inek": {"name": "İNEK TREN GİBİ", "kin": ["inek"], "count": 9},
	"reklam": {"name": "REKLAM DUVARI", "kin": ["tebrik", "yalniz", "virus"], "count": 10},
	"balik": {"name": "HAVADA BALIK VAR", "kin": ["mp3", "film"], "count": 14},
	"kopya": {"name": "KOPYALARIN GELDİ", "kin": ["kopya"], "count": 11},
	"kagit": {"name": "YAZICI KUSTU", "kin": ["kagit"], "count": 18},
	"mikrop": {"name": "MİKROP KAÇTI", "kin": ["mikrop"], "count": 14},
	"esya": {"name": "GÖKTEN EŞYA DÜŞÜYOR", "kin": ["esya"], "count": 12},
	"hepsi": {"name": "HEPSİ BİRDEN", "kin": [], "count": 24},
}
## Katın dalgaları ve devi. Kendi yaratığı gelmez; alttakinden bir tane gelir ki sıradaki merak edilsin.
const KATS: Dictionary[String, Dictionary] = {
	"gol": {"waves": ["kagit", "reklam", "kopya"], "dev": "kopya", "line": "DEV KOPYA"},
	"parkur": {"waves": ["balik", "reklam", "koyun"], "dev": "pembe", "line": "DEV KOYUN"},
	"poligon": {"waves": ["balik", "kopya", "mikrop"], "dev": "mikrop", "line": "DEV MİKROP"},
	"maden": {"waves": ["koyun", "reklam", "balik"], "dev": "kafa", "line": "BOSS KAFASINI UZATTI"},
	"kuzu": {"waves": ["balik", "esya", "reklam"], "dev": "balon", "line": "DEV BALIK"},
	"piyango": {"waves": ["koyun", "esya", "kopya"], "dev": "inek", "line": "DEV İNEK"},
	"bufe": {"waves": ["balik", "koyun", "esya"], "dev": "kafa", "line": "BOSS YEMEĞE GELDİ"},
	"etiket": {"waves": ["reklam", "kagit", "kopya"], "dev": "virus", "line": "REKLAMIN BABASI GELDİ"},
	"beyan": {"waves": ["koyun", "kopya", "esya"], "dev": "kafa", "line": "BOSS SIRAYA GİRDİ"},
	"asfalt": {"waves": ["koyun", "balik", "mikrop"], "dev": "inek", "line": "YOLA İNEK ÇIKTI"},
	"hece": {"waves": ["kagit", "reklam", "balik"], "dev": "kafa", "line": "SPİKERİN YEDEK KAFASI"},
	"gulle": {"waves": ["esya", "koyun", "kopya"], "dev": "inek", "line": "KEDİ SANDI, İNEK ÇIKTI"},
	"ust": {"waves": ["reklam", "balik", "koyun"], "dev": "virus", "line": "BU PENCERE KAPANMIYOR"},
	"ameliyat": {"waves": ["mikrop", "esya", "kopya"], "dev": "virus", "line": "HASTANIN İÇİNDEN BU ÇIKTI"},
	"korku": {"waves": ["kopya", "koyun", "kagit"], "dev": "kafa", "line": "BOSS DA NÖBETE GELDİ"},
	"nakliyat": {"waves": ["kagit", "kopya", "koyun"], "dev": "kafa", "line": "BU KARGO KENDİ GELDİ"},
	"kale": {"waves": ["koyun", "kagit", "kopya"], "dev": "kafa", "line": "BOSS DA SAHAYA GİRDİ"},
	"gures": {"waves": ["koyun", "inek", "kopya"], "dev": "kafa", "line": "BU ADAM KADRODA YOKTU"},
	"muze": {"waves": ["kagit", "koyun", "kopya"], "dev": "kafa", "line": "BU ESER HAREKET EDİYOR"},
}
const DEV_TALL := 170.0
const DEV_HP := 9

var game: W3Game
var intro := 0.0
## 0-4; ekranın deliliği.
var rank := 0
var caught := 0
## {kin, at, vel, face, tall, frame, age, hp, sore, spin, turn, wait}
var mob: Array[Dictionary] = []
var _on := false
var _at := 0
var _age := 0.0
var _flow := 0.0
var _worth := 1.0
var _last := PackedVector2Array()
var _dead: Array[Dictionary] = []
var _bits: Array[Dictionary] = []
var _slam := ""
var _slam_age := 9.0
var _count_pop := 0.0
var _touch := Vector2(320, 180)
var _tilt := 0.0
var _clock := 0.0
var _cracks: Array[PackedVector2Array] = []
var _view := Node2D.new()
var _back := CanvasLayer.new()
var _stripes := Node2D.new()


func setup(to_game: W3Game) -> void:
	game = to_game
	# HUD ile aynı katmanda ama ondan önce kurulur: katın üstünde, şeridin altında çizilir.
	layer = 3
	_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_view.draw.connect(_draw_view)
	add_child(_view)
	_back.layer = 1
	_stripes.draw.connect(_draw_back)
	_back.add_child(_stripes)
	_back.hide()
	add_child(_back)


# ---------------------------------------------------------------- w3_cosku.gd çağırır

func start(index: int) -> void:
	_on = true
	_at = index
	_age = 0.0
	_flow = 1.0
	rank = 0
	caught = 0
	mob.clear()
	_last.clear()
	_worth = maxf(0.3, game.rate[index] * SHARE / maxf(0.001, game.progress.unit(index)))
	intro = 0.0 if game.quiet else INTRO
	_cracks.clear()
	for i in 13:
		var line := PackedVector2Array([Vector2(320, 176)])
		var turn := i * TAU / 13.0 + randf_range(-0.16, 0.16)
		for k in 7:
			line.append(line[-1] + Vector2.from_angle(turn + randf_range(-0.55, 0.55)) * randf_range(34.0, 74.0))
		_cracks.append(line)


## Açılış oynarken katın adımı durur.
func frozen() -> bool:
	return intro > 0.0


## Katın zamanı: ikinci basamaktan sonra herkes hızlanır.
func pace() -> float:
	return [1.0, 1.0, 1.15, 1.2, 1.3][rank] if _on else 1.0


## Coşkunun oynanan anı.
func step(delta: float) -> void:
	_age += delta
	_flow -= delta
	if _flow <= 0.0:
		_flow = FLOW[rank]
		var waves: Array = KATS[_id()].waves
		_join(_pick(waves[mini(int(_age / 9.0), waves.size() - 1)] if rank < 3 else "hepsi"))
	while rank < CLIMB.size() and (caught >= CLIMB[rank] or _age >= CLIMB_TIME[rank]):
		_climb()
	_move(delta)
	_catch()


## n: 0-7. Her dalga bir baskın, dördüncü dev, son ikisi hepsi birden.
func beat(n: int) -> void:
	var fact: Dictionary = KATS[_id()]
	if n == 3 or n == 6:
		_say(fact.line)
		_giant(fact.dev)
		return
	var wave: String = "hepsi" if n >= 5 else fact.waves[(n if n < 3 else n - 4) % 3]
	_say(WAVES[wave].name)
	var side := 1.0 if randf() < 0.5 else -1.0
	for i in int(WAVES[wave].count):
		_join(_pick(wave), side, i * 0.07)


func pause(hidden: bool) -> void:
	_view.visible = not hidden
	if hidden:
		_lean(0.0)


## Coşku bitti: kalan herkes sırayla patlar, parasını bırakır.
func finish() -> void:
	for item in mob:
		_burst(item, true)
	mob.clear()
	if not game.quiet:
		game.audio.play("boss_ciglik", 1.3)
		game.jolt(11.0, 0.7)
	_close()


## Oyuncu yarıda çıktı.
func stop() -> void:
	mob.clear()
	_dead.clear()
	_bits.clear()
	_slam_age = 9.0
	_close()
	_view.queue_redraw()


func _close() -> void:
	_on = false
	rank = 0
	intro = 0.0
	_lean(0.0)
	if game.kat != null:
		game.kat.modulate = Color.WHITE


## Coşku sürmese de çağrılır: son patlamalar sönsün.
func show_step(delta: float) -> void:
	if game.quiet:
		return
	_clock += delta
	if intro > 0.0:
		var before := intro
		intro -= delta
		if before > INTRO - 0.35 and intro <= INTRO - 0.35:
			game.audio.play("cokus", 0.8)
			game.jolt(12.0, 0.5)
		if before > INTRO - 0.8 and intro <= INTRO - 0.8:
			game.audio.play("patla", 0.7)
			game.jolt(14.0, 0.6)
		if intro <= 0.0:
			game.audio.play("kirildi", 0.7)
			game.jolt(12.0, 0.5)
			_shards()
	_slam_age += delta
	_count_pop = maxf(0.0, _count_pop - delta * 5.0)
	for i in range(_dead.size() - 1, -1, -1):
		var item := _dead[i]
		item.age += delta
		item.vel.y += 620.0 * delta
		item.at += item.vel * delta
		item.turn += item.spin * delta
		if item.age > 0.7:
			_dead.remove_at(i)
	for i in range(_bits.size() - 1, -1, -1):
		var bit := _bits[i]
		bit.left -= delta
		bit.vel.y += 420.0 * delta
		bit.at += bit.vel * delta
		if bit.left <= 0.0:
			_bits.remove_at(i)
	if _on and intro <= 0.0 and _view.visible:
		_lean((0.026 + 0.008 * rank) * sin(_age * 2.3) if rank > 0 and SettingsManager.get_value(&"shake") else 0.0)
		if game.kat != null:
			game.kat.modulate = Color.from_hsv(fposmod(_clock * 0.22, 1.0), 0.3, 1.0) if rank >= 3 and SettingsManager.get_value(&"flash") else Color.WHITE
	_view.queue_redraw()
	if _back.visible:
		_stripes.queue_redraw()


# ---------------------------------------------------------------- yaratıklar

func _id() -> String:
	return W3Progress.rooms()[_at].id


func _pick(wave: String) -> String:
	if wave == "hepsi":
		wave = KATS[_id()].waves.pick_random()
	return WAVES[wave].kin.pick_random()


func _join(kin: String, side := 0.0, wait := 0.0) -> void:
	if mob.size() >= MOST:
		return
	var look := KIN[kin]
	if side == 0.0:
		side = 1.0 if randf() < 0.5 else -1.0
	var tall: float = look.tall * randf_range(0.85, 1.2) * (1.55 if rank >= 4 and randf() < 0.4 else 1.0)
	var item := {"kin": kin, "at": Vector2.ZERO, "vel": Vector2.ZERO, "tall": tall, "frame": randi() % int(look.frames), "age": randf() * 3.0, "hp": 1, "sore": 0.0, "spin": 0.0, "turn": 0.0, "wait": wait, "home": 0.0}
	match str(look.way):
		"kos":
			item.at = Vector2(320.0 - side * 370.0, randf_range(70.0, 330.0))
			item.vel = Vector2(side * randf_range(170.0, 290.0), 0)
		"yuz":
			item.at = Vector2(320.0 - side * 380.0, randf_range(60.0, 320.0))
			item.vel = Vector2(side * randf_range(110.0, 210.0), 0)
		"dus":
			item.at = Vector2(randf_range(40.0, 600.0), -40.0)
			item.vel = Vector2(randf_range(-40.0, 40.0), randf_range(90.0, 180.0))
			item.spin = randf_range(-3.4, 3.4)
		"sek":
			item.at = Vector2(320.0 - side * 360.0, randf_range(60.0, 320.0))
			item.vel = Vector2(side * randf_range(120.0, 190.0), randf_range(80.0, 150.0) * (1.0 if randf() < 0.5 else -1.0))
		"pat":
			item.at = Vector2(randf_range(60.0, 580.0), randf_range(60.0, 320.0))
			item.age = 0.0
	item.home = item.at.y
	mob.append(item)


func _giant(kin: String) -> void:
	var side := 1.0 if randf() < 0.5 else -1.0
	mob.append({"kin": kin, "at": Vector2(320.0 - side * 420.0, 210.0), "vel": Vector2(side * 105.0, 0), "tall": DEV_TALL, "frame": 0, "age": 0.0, "hp": DEV_HP, "sore": 0.0, "spin": 0.0, "turn": 0.0, "wait": 0.0, "home": 210.0, "dev": true})
	game.audio.play("uyandi", 1.1)
	game.jolt(8.0, 0.6)


func _move(delta: float) -> void:
	for i in range(mob.size() - 1, -1, -1):
		var item := mob[i]
		item.wait -= delta
		if item.wait > 0.0:
			continue
		item.age += delta
		item.sore = maxf(0.0, item.sore - delta)
		item.at += item.vel * delta * (1.0 + 0.12 * rank)
		item.turn += item.spin * delta
		var way: String = "kos" if item.has("dev") else str(KIN[item.kin].way)
		match way:
			"kos":
				item.at.y = item.home - absf(sin(item.age * (4.0 if item.has("dev") else 9.0))) * 14.0
			"yuz":
				item.at.y = item.home + sin(item.age * 3.4) * 26.0
				item.turn = cos(item.age * 3.4) * 0.3 * signf(item.vel.x)
			"sek":
				if item.at.x < 24.0 and item.vel.x < 0.0 or item.at.x > 616.0 and item.vel.x > 0.0:
					item.vel.x *= -1.0
				if item.at.y < 44.0 and item.vel.y < 0.0 or item.at.y > 336.0 and item.vel.y > 0.0:
					item.vel.y *= -1.0
				item.turn = sin(item.age * 8.0) * 0.16
			"pat":
				item.turn = sin(item.age * 11.0) * 0.07
		if absf(item.at.x - 320.0) > 440.0 or item.at.y > 420.0 or way in ["sek", "pat"] and item.age > 8.0:
			mob.remove_at(i)


## Farenin ve karakterin geçtiği yol üstündeki herkes patlar.
func _catch() -> void:
	var now := _hands()
	if _last.size() != now.size():
		_last = now
	for i in range(mob.size() - 1, -1, -1):
		var item := mob[i]
		if item.wait > 0.0 or item.sore > 0.0 or item.age < 0.12 and item.hp == 1:
			continue
		for k in now.size():
			if Geometry2D.get_closest_point_to_segment(item.at, _last[k], now[k]).distance_to(item.at) > item.tall * 0.42 + 9.0:
				continue
			_touch = now[k]
			item.hp -= 1
			item.sore = 0.16
			if item.hp <= 0:
				mob.remove_at(i)
				_burst(item)
			else:
				_nudge(item)
			break
	_last = now


func _hands() -> PackedVector2Array:
	var list := PackedVector2Array()
	if game.kat != null:
		var lean: Transform2D = game._kat_layer.transform if game._kat_layer != null else Transform2D.IDENTITY
		for spot in game.kat.hands():
			list.append(lean * spot)
	elif game.lane != null:
		list.append(game.player.center() - game.view.position)
		if not game.quiet:
			list.append(_view.get_global_mouse_position())
	return list


## Dev bir kez dürtüldü: para saçar, küçülür, hızlanır.
func _nudge(item: Dictionary) -> void:
	item.tall *= 0.95
	item.vel.x *= 1.06
	game.earn(_at, _worth * 2.0)
	_count_pop = 1.0
	game.audio.play("vur", 0.8 + 0.09 * (DEV_HP - item.hp), 40)
	game.jolt(4.0, 0.12)
	_spill(item.at, 9)


func _burst(item: Dictionary, late := false) -> void:
	var giant: bool = item.has("dev")
	game.earn(_at, _worth * (12.0 if giant else 1.0) * (1.0 + 0.25 * rank) * (0.5 if late else 1.0))
	if not late:
		caught += 1
		_count_pop = 1.0
	if giant and not late:
		_say("DEV PATLADI")
		game.jolt(12.0, 0.5)
		game.freeze(0.1)
		game.audio.play("cokus", 1.1)
		for i in 9:
			_join(_pick("hepsi"), 0.0, i * 0.04)
	if game.quiet:
		return
	var look := KIN[item.kin]
	game.audio.play(look.cry, 0.85 + 0.03 * (caught % 20), 50, 3.0)
	game.audio.coin()
	if not giant:
		game.jolt(1.6 + 0.4 * rank, 0.08)
	_spill(item.at, 26 if giant else 6)
	_dead.append({"kin": item.kin, "at": item.at, "vel": Vector2(item.vel.x * 0.4 + randf_range(-90, 90), randf_range(-260, -150)), "tall": item.tall, "frame": look.dead if look.dead >= 0 else item.frame, "turn": item.turn, "spin": randf_range(-9.0, 9.0), "face": item.vel.x, "age": 0.0})
	if _dead.size() > 40:
		_dead.pop_front()


func _spill(at: Vector2, count: int) -> void:
	if game.quiet:
		return
	for i in count:
		if _bits.size() < 160:
			_bits.append({"at": at, "vel": Vector2.from_angle(randf() * TAU) * randf_range(60.0, 230.0) - Vector2(0, 90), "left": randf_range(0.35, 0.8), "coin": true})


func _shards() -> void:
	for i in 70:
		_bits.append({"at": Vector2(randf_range(40, 600), randf_range(40, 330)), "vel": Vector2(randf_range(-170, 170), randf_range(-190, 60)), "left": randf_range(0.5, 1.1), "coin": false})


func _climb() -> void:
	rank += 1
	_say(RANKS[rank])
	game.audio.play("ofke", 0.9 + 0.12 * rank)
	game.jolt(6.0 + 2.0 * rank, 0.45)
	if not game.quiet:
		_shards()


func _say(words: String) -> void:
	_slam = words
	_slam_age = 0.0


# ---------------------------------------------------------------- görünüş

## Kat çerçevesinden sarkan tablo gibi sallanır; açılan köşelerde arkadaki şeritler görünür. Fare hesabı katmanın dönüşünü zaten bilir.
func _lean(angle: float) -> void:
	if angle == _tilt:
		return
	_tilt = angle
	var mid := Vector2(320, 190)
	_back.visible = angle != 0.0 and game._kat_layer != null
	if game._kat_layer != null:
		var turn := Transform2D(angle, Vector2.ONE * (1.0 - absf(angle) * 0.5), 0.0, Vector2.ZERO)
		turn.origin = mid - turn.basis_xform(mid)
		game._kat_layer.transform = turn
	elif not game.quiet:
		game._camera.ignore_rotation = angle == 0.0
		game._camera.rotation = -angle * 0.7


func _draw_back() -> void:
	_stripes.draw_rect(Rect2(-20, -20, 680, 400), RetroUI.INK_BLACK)
	var slide := fposmod(_clock * 60.0, 48.0)
	for i in 24:
		var x := -200.0 + i * 48.0 + slide
		_stripes.draw_colored_polygon(PackedVector2Array([Vector2(x, 380), Vector2(x + 24, 380), Vector2(x + 184, -20), Vector2(x + 160, -20)]), RetroUI.ACCENT_AMBER.darkened(0.2))


func _draw_view() -> void:
	for item in _dead:
		_draw_kin(item, item.face, 1.0 - clampf((item.age - 0.4) / 0.3, 0.0, 1.0))
	for item in mob:
		if item.wait <= 0.0:
			_draw_kin(item, item.vel.x, 1.0)
	var coin := W3Progress.rooms()[_at].coin_sheet
	for bit in _bits:
		if bit.coin:
			W3Art.stamp(_view, coin, int(_clock * 14.0 + bit.at.x) % 4, bit.at, W3Art.PX)
		else:
			var size: float = 5.0 * bit.left + 2.0
			_view.draw_rect(Rect2(bit.at, Vector2(size, size * 0.7)), RetroUI.TEXT_LIGHT)
	if intro > 0.0:
		_draw_intro()
	elif _on:
		_draw_meter()
	if _slam_age < 1.1:
		var pop := 1.0 + 1.1 * pow(1.0 - clampf(_slam_age / 0.16, 0.0, 1.0), 2.0)
		_big(Vector2(320, 142), _slam, int(30.0 * pop), RetroUI.ACCENT_AMBER.lerp(Color.WHITE, 0.5 + 0.5 * sin(_clock * 30.0)), clampf((1.1 - _slam_age) * 4.0, 0.0, 1.0), -0.05)
	if _on and intro <= 0.0 and caught > 0:
		_big((_touch + Vector2(26, -20)).clamp(Vector2(40, 50), Vector2(600, 340)), "x%d" % caught, int(14.0 + 8.0 * _count_pop), RetroUI.TEXT_LIGHT.lerp(RetroUI.ACCENT_AMBER, _count_pop), 0.95, 0.0)


func _draw_kin(item: Dictionary, way: float, alpha: float) -> void:
	var look := KIN[item.kin]
	var page := W3Art.texture(look.sheet)
	if page == null:
		return
	var at: int = item.frame
	if item.has("hp") and not look.get("still", false):
		at = int(look.first) + int(item.age * 10.0 + item.frame) % int(look.frames)
	var from := W3Art.cell(look.sheet, at)
	var size: float = item.tall / from.size.y
	if look.way == "pat" and item.has("hp"):
		size *= minf(1.0, item.age * 7.0) * (1.0 + 0.06 * sin(item.age * 7.0))
	var tint := Color(1, 1, 1, alpha)
	if item.get("sore", 0.0) > 0.0:
		tint = Color(3, 3, 3, alpha)
		size *= 1.08
	var flip := -1.0 if way < 0.0 and look.way in ["kos", "yuz"] else 1.0
	_view.draw_set_transform(item.at, item.turn, Vector2(flip, 1.0) * size)
	_view.draw_texture_rect_region(page, Rect2(-from.size * 0.5, from.size), from, tint)
	_view.draw_set_transform(Vector2.ZERO)


## Sol kenarda dolan KAOS ölçeri.
func _draw_meter() -> void:
	var from := 0.0 if rank == 0 else float(CLIMB[rank - 1])
	var part := 1.0 if rank >= CLIMB.size() else clampf((caught - from) / (CLIMB[rank] - from), 0.0, 1.0)
	var hot := RetroUI.ACCENT_AMBER.lerp(RetroUI.ACCENT_RED, rank / 4.0)
	for i in CLIMB.size():
		var box := Rect2(6, 276 - i * 46, 9, 42)
		_view.draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
		_view.draw_rect(box, RetroUI.HEADER_DARK)
		var full := 1.0 if i < rank else part if i == rank else 0.0
		_view.draw_rect(Rect2(box.position + Vector2(0, box.size.y * (1.0 - full)), Vector2(box.size.x, box.size.y * full)), hot)
	_big(Vector2(22, 128), "KAOS", 10, hot, 1.0, 0.0)



## Donar, çatlar, kepenk iner, kat adını bağırır.
func _draw_intro() -> void:
	var t := INTRO - intro
	var fact: Dictionary = W3Kats.fact(_id(), "WILD")
	_view.draw_rect(Rect2(0, 0, 640, 360), Color(RetroUI.INK_BLACK, minf(0.5, t)))
	var grown := clampf((t - 0.3) * 2.2, 0.0, 1.0)
	if grown > 0.0:
		for line in _cracks:
			var part := line.slice(0, 2 + int(grown * (line.size() - 2)))
			_view.draw_polyline(part, RetroUI.INK_BLACK, 5.0)
			_view.draw_polyline(part, RetroUI.TEXT_LIGHT, 2.0)
	var shut := clampf(t * 5.0, 0.0, 1.0) * clampf(intro * 6.0, 0.0, 1.0)
	for high: float in [22.0 + 26.0 * shut - 26.0, 360.0 - 26.0 * shut]:
		_view.draw_rect(Rect2(0, high, 640, 26), RetroUI.INK_BLACK)
		for i in 18:
			var x := i * 40.0 - fposmod(_clock * 90.0, 40.0)
			_view.draw_colored_polygon(PackedVector2Array([Vector2(x, high + 23), Vector2(x + 18, high + 23), Vector2(x + 32, high + 3), Vector2(x + 14, high + 3)]), RetroUI.ACCENT_AMBER)
	if t > 0.35:
		_big(Vector2(320, 132) + _shiver(1.5), "5. İŞ DE BİTTİ, KAT ÇILDIRDI" if game.lane == null else "5. İŞ DE BİTTİ", int(18.0 + 30.0 * pow(1.0 - clampf((t - 0.35) * 6.0, 0.0, 1.0), 2.0)), RetroUI.ACCENT_RED, 1.0, 0.0)
	if t > 0.8:
		_big(Vector2(320, 184) + _shiver(3.0), str(fact.name), int(44.0 + 60.0 * pow(1.0 - clampf((t - 0.8) * 6.0, 0.0, 1.0), 2.0)), RetroUI.ACCENT_AMBER.lerp(Color.WHITE, 0.5 + 0.5 * sin(_clock * 24.0)), 1.0, -0.04)
		_big(Vector2(320, 222), str(fact.text), 11, RetroUI.TEXT_LIGHT, 1.0, 0.0)
		_big(Vector2(320, 244), "KARAKTERİNLE DEĞ, PATLASINLAR" if game.lane != null else "ÜSTLERİNDEN FAREYLE GEÇ, PATLASINLAR", 13, RetroUI.ACCENT_GREEN, 1.0, 0.0)


func _shiver(most: float) -> Vector2:
	return Vector2(sin(_clock * 71.0), cos(_clock * 57.0)) * most


func _big(at: Vector2, words: String, size: int, tint: Color, alpha: float, turn: float) -> void:
	# Uzun ad ekrandan taşmasın.
	var wide := BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var fit := minf(1.0, 600.0 / maxf(1.0, wide))
	_view.draw_set_transform(at, turn, Vector2.ONE * fit)
	_view.draw_string_outline(BOLD, Vector2(-wide * 0.5, size * 0.35), words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 10 if size > 24 else 5, Color(RetroUI.INK_BLACK, alpha))
	_view.draw_string(BOLD, Vector2(-wide * 0.5, size * 0.35), words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(tint, alpha))
	_view.draw_set_transform(Vector2.ZERO)
