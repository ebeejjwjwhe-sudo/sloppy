class_name W3Cilgin
extends Node2D
## Parkurun çılgınlıkları: tezgâhtan alınan ucubeler, yapıştırılan kurallar, kombolar ve Baki kombolarının koşudaki etkisi.
## W3Track tur olaylarını buraya bildirir (start, bit, fell, finish); parkurun kendisi değişmez, üstüne olay eklenir.

const CHASE_LAG := 2.6
const FUSE := 14.0
const MOST_SHEEP := 5
const RANKS: Array[String] = ["D", "C", "B", "A", "S", "SLOP"]
const RANK_TINTS: Array[Color] = [Color("a5bbaf"), Color("8ed454"), Color("4a9be0"), Color("c77dff"), Color("f7c331"), Color("ff7fb0")]
const BOLD := preload("res://assets/fonts/sloppy_kalin.ttf")

var game: W3Game
var track: W3Track
## Stil: 0-6; harf int(style).
var style := 0.0
var air := 0.0
var bonus := 0.0
var bomb := -1.0
## İSTİF kombosu: kafada taşınan bitler.
var pile := 0
var chain := 0
var trail: Array[Vector2] = []
var chaser := Vector2.INF
var sheep: Array[Dictionary] = []
var _chased := true
var _shield := false
var _drop := 0.0
var _trail_wait := 0.0
var _was_dashing := false
var _was_wall := 0
var _spread: Array[Dictionary] = []
var _echo := 0.0
var _echo_worth := 0.0
var _clock := 0.0
var _best_rank := 0
## Coşku yağmuru (w3_cosku.gd): {at, vel, what: "bit" | "koyun" | "altin" | "kopya", age}
var rain: Array[Dictionary] = []
var _pour := 0.0
var _mode := 0
var _took := 0


func setup(to_game: W3Game) -> void:
	game = to_game
	material = W3Art.bright()
	z_index = 5


func has(up: String) -> bool:
	return game.progress.kat_level("parkur", up) > 0


func up(name_id: String) -> float:
	return game.progress.kat_level("parkur", name_id) * float(W3Kats.row("parkur", name_id).get("value", 1.0))


func rule(name_id: String) -> bool:
	return name_id in game.progress.room_rules("parkur")


func combo(name_id: String) -> bool:
	return game.progress.has_combo("parkur", name_id)


func baki(form: String) -> bool:
	return game.progress.has_baki("parkur", form)


func pay(at: Vector2, value: float, tint := RetroUI.ACCENT_AMBER) -> void:
	var amount := game.earn(W3Progress.PARKUR, value)
	game.fx.word(at - Vector2(0, 12), "+" + (W3Progress.short(amount) if amount >= 10.0 else "%.1f" % amount), tint, 10)
	game.audio.coin()


# ---------------------------------------------------------------- tur olayları

func start(on: W3Track) -> void:
	track = on
	style = 0.0
	air = 0.0
	bonus = 0.0
	pile = 0
	chain = 0
	_best_rank = 0
	trail.clear()
	chaser = Vector2.INF
	sheep.clear()
	_spread.clear()
	_shield = combo("kurye")
	bomb = FUSE if has("bomba") else -1.0


func stop_all() -> void:
	bomb = -1.0
	chaser = Vector2.INF
	trail.clear()
	sheep.clear()


## Kayıt noktasına varıldı.
func reached() -> void:
	flair(0.5)
	if bomb >= 0.0:
		bomb = FUSE
		bonus += 0.25
		game.fx.word(game.player.center() - Vector2(0, 34), "FİTİL YENİLENDİ  +%25", RetroUI.ACCENT_RED, 10, 1.0)


func fell() -> void:
	style = maxf(0.0, style - 2.0)
	chain = 0
	if pile > 0:
		game.fx.word(game.player.center() - Vector2(0, 40), "İSTİF DAĞILDI (-%d)" % pile, RetroUI.ACCENT_RED, 11, 1.0)
		pile = 0
	trail.clear()
	chaser = Vector2.INF
	if bomb >= 0.0:
		bomb = maxf(bomb, 7.0)


## Bir bitin değeri; bekledikçe şişme, bulaşma ve kafada biriktirme burada.
func bit(at: Vector2) -> void:
	var value := 0.5 * (1.0 + up("bit"))
	if rule("buyume"):
		value *= 1.0 + minf(4.0, track.time * 0.12)
	if has("dogur"):
		value *= 2.0
	flair(0.06)
	if baki("istif"):
		pile += 1
	pay(at, value, track.room.data.coin_tint)
	game.fx.burst(at, track.room.data.coin_tint, 4, 70.0)
	if rule("bulasma"):
		for other in track.bits:
			if not other.taken and other.at.distance_to(at) < 60.0:
				other.taken = true
				_spread.append({"at": other.at, "left": 0.09})
	if has("dogur") and randf() < 0.35:
		game.fx.ring(at, RetroUI.ACCENT_AMBER, 18.0, 0.25)
		_spread.append({"at": at + Vector2(randf_range(-14, 14), -16), "left": 0.35})


func grab() -> float:
	return 5.0 + up("cekim") + (26.0 if rule("miknatis") else 0.0)


## Biten turun ödül çarpanı.
func finish(on: W3Track) -> float:
	var p := game.progress
	var extra := 1.0 + bonus + up("hava") * minf(air, 20.0) / 10.0
	if on.falls == 0:
		extra += up("temiz")
	if has("kovalayan"):
		extra += 1.0
	if has("stil"):
		extra += 0.3 * _best_rank
	var many := extra
	if combo("gosteri") and on.falls == 0 and _best_rank >= 4:
		many *= 2.0
	if baki("kibir") and _best_rank >= 4:
		many *= 2.0
		game.tell(&"shout", {"text": "ALKIŞ! ALKIŞ! (kendisi alkışlıyor)", "tint": W3Forms.tint("kibir")})
	if baki("istif") and pile > 0:
		pay(on.goal - Vector2(0, 40), pile * (1.0 + up("bit")), W3Forms.tint("istif"))
	if rule("tekrar"):
		_echo = 2.5
		_echo_worth = p.lap_worth(on.index, W3Tracks.medal(on.index, on.time)) * many * 0.4
	_note(on)
	stop_all()
	return many


func _note(on: W3Track) -> void:
	note("pist_%d" % on.index)
	if W3Tracks.medal(on.index, on.time) == 2:
		note("altin")
	if on.falls == 0:
		note("temiz")
	if _best_rank >= 4 and has("stil"):
		note("stil_s")
	if on.falls >= 10:
		note("inat")
	if bomb >= 0.0 and bomb < 1.5:
		note("son_saniye")


## Kat dışından DEX'e yazma (W3Kat.note'un parkurdaki hali).
func note(entry: String) -> void:
	var p := game.progress
	var key := "parkur:" + entry
	p.dex[key] = int(p.dex.get(key, 0)) + 1
	if p.dex[key] > 1:
		return
	for item: Dictionary in W3Kats.fact("parkur", "DEX"):
		if item.id == entry:
			game.earn(W3Progress.PARKUR, 3.0 + 4.0 * float(item.rare))
			game.tell(&"found", {"id": "parkur", "name": item.name, "text": item.text, "rare": item.rare})


## Kopyanın kafasına basıldı.
func stomped(at: Vector2) -> void:
	chain += 1
	flair(0.4)
	if has("kafa") or rule("kavga"):
		pay(at - Vector2(0, 30), (0.8 if has("kafa") else 0.0) * mini(chain, 10) + (1.2 if rule("kavga") else 0.0), RetroUI.SHIELD_BLUE)
	if combo("merdiven"):
		bonus += 0.08
	if chain >= 5:
		note("kafa_5")


func flair(amount: float) -> void:
	if not has("stil"):
		return
	var before := int(style)
	style = minf(5.99, style + amount * (2.0 if combo("sirk") and not game.player.grounded else 1.0))
	_best_rank = maxi(_best_rank, int(style))
	if int(style) > before:
		game.fx.word(game.player.center() - Vector2(0, 48), RANKS[int(style)] + "!", RANK_TINTS[int(style)], 14 + int(style) * 2, 0.9)
		game.audio.play("top", 0.9 + 0.12 * int(style))


# ---------------------------------------------------------------- coşku: salona gökten para, koyun ve kopya yağar

const WILD_WORDS: Array[String] = ["BİT YAĞMURU", "KOYUN YAĞMURU", "YAĞMUR TERS DÖNDÜ", "KOPYALARIN DÜŞÜYOR", "ALTIN SÜRÜ", "HEPSİ BİRDEN"]


func wild_ready() -> bool:
	return game.lane != null


func wild_start() -> void:
	rain.clear()
	_took = 0


func wild_beat(n: int) -> void:
	_mode = n % WILD_WORDS.size()
	game.tell(&"shout", {"text": WILD_WORDS[_mode], "tint": RetroUI.ACCENT_AMBER})


func wild_step(delta: float) -> void:
	_pour -= delta
	if _pour > 0.0 or rain.size() > 70:
		return
	_pour = 0.06 if _mode == 5 else 0.09
	var me := game.player.position
	var up_way := _mode == 2 or _mode == 5 and randf() < 0.4
	var what := "bit"
	var dice := randf()
	match _mode:
		1:
			what = "koyun" if dice < 0.3 else "bit"
		3:
			what = "kopya" if dice < 0.3 else "bit"
		4:
			what = "altin" if dice < 0.3 else "bit"
		5:
			what = "koyun" if dice < 0.1 else "kopya" if dice < 0.2 else "altin" if dice < 0.3 else "bit"
	rain.append({"at": me + Vector2(randf_range(-210, 210), 190.0 if up_way else -210.0), "vel": Vector2(randf_range(-24, 24), -randf_range(120, 190) if up_way else randf_range(90, 170)), "what": what, "age": randf()})


func wild_end() -> void:
	for item in rain:
		game.fx.burst(item.at, RetroUI.ACCENT_AMBER, 4, 90.0)
	rain.clear()


func _tick_rain(delta: float) -> void:
	var me := game.player
	for i in range(rain.size() - 1, -1, -1):
		var item := rain[i]
		item.age += delta
		var gap: Vector2 = item.at - me.center()
		if item.what == "bit":
			if gap.length() < 60.0:
				item.at = item.at.move_toward(me.center(), 260.0 * delta)
			if gap.length() < 16.0:
				rain.remove_at(i)
				_took += 1
				game.fx.burst(item.at, RetroUI.ACCENT_AMBER, 3, 60.0)
				# Her bit yazı yazmaz: onda biri toplu öder.
				if _took % 10 == 0:
					pay(me.center() - Vector2(0, 24), 3.0 * (1.0 + up("bit")))
				else:
					game.audio.coin()
				continue
		elif absf(gap.x) < 22.0 and item.at.y > me.position.y - 8.0 and item.at.y < me.position.y + 22.0 and me.vel.y > 20.0:
			rain.remove_at(i)
			me.bounce(104.0)
			game.audio.play("me" if item.what != "kopya" else "top", 1.2)
			game.fx.burst(item.at, Color.WHITE, 16, 160.0)
			pay(item.at, (6.0 if item.what == "altin" else 2.0) * (1.0 + up("bit")))
			continue
		item.at += item.vel * delta
		if absf(item.at.y - me.position.y) > 240.0:
			rain.remove_at(i)


# ---------------------------------------------------------------- adım

func tick(delta: float) -> void:
	_clock += delta
	if _echo > 0.0:
		_echo -= delta
		if _echo <= 0.0 and track != null:
			game.fx.ring(track.goal - Vector2(0, 24), W3Rules.tint("tekrar"), 60.0, 0.4)
			pay(track.goal - Vector2(0, 30), _echo_worth, W3Rules.tint("tekrar"))
	for i in range(_spread.size() - 1, -1, -1):
		_spread[i].left -= delta
		if _spread[i].left <= 0.0:
			var at: Vector2 = _spread[i].at
			_spread.remove_at(i)
			if track != null and _spread.size() < 40:
				pay(at, 0.5 * (1.0 + up("bit")), W3Rules.tint("bulasma"))
				game.fx.burst(at, W3Rules.tint("bulasma"), 3, 60.0)
	if game.lane == null:
		rain.clear()
	_tick_rain(delta)
	var me := game.player
	if game.lane == null or track != game.lane or not track.running:
		if not trail.is_empty() or not sheep.is_empty():
			stop_all()
		queue_redraw()
		return
	if me.grounded:
		chain = 0
		style = maxf(0.0, style - delta * (0.18 if absf(me.vel.x) > 60.0 else 0.7))
	else:
		air += delta
		flair(delta * 0.35)
	if me.is_dashing() and not _was_dashing:
		flair(0.35)
	if me.wall != _was_wall and me.wall != 0:
		flair(0.25)
	_was_dashing = me.is_dashing()
	_was_wall = me.wall
	_tick_bits(delta)
	_tick_chaser(delta)
	_tick_bomb(delta)
	_tick_sheep(delta)
	queue_redraw()


# MIKNATIS: yakındaki bitler sana uçar.
func _tick_bits(delta: float) -> void:
	if not rule("miknatis"):
		return
	var me := game.player.center()
	for item in track.bits:
		if not item.taken and item.at.distance_to(me) < 90.0:
			item.at = item.at.move_toward(me, 210.0 * delta)


func _tick_chaser(delta: float) -> void:
	if not has("kovalayan"):
		return
	var me := game.player
	_trail_wait -= delta
	if _trail_wait <= 0.0:
		_trail_wait = 0.05
		trail.append(me.position)
	if trail.size() < int(CHASE_LAG / 0.05):
		chaser = Vector2.INF
		return
	var goal: Vector2 = trail.pop_front() if _trail_wait == 0.05 else trail[0]
	chaser = goal if chaser == Vector2.INF else chaser.lerp(goal, 1.0 - exp(-18.0 * delta))
	if chaser.distance_to(me.position) > 13.0 or me.safe > 0.0:
		return
	if baki("hinc") and me.vel.y > 40.0 and not me.grounded:
		me.bounce(90.0)
		pay(chaser, 10.0, W3Forms.tint("hinc"))
		game.fx.word(chaser - Vector2(0, 40), "İNTİKAM!", W3Forms.tint("hinc"), 13)
		trail.clear()
		chaser = Vector2.INF
	elif _shield:
		_shield = false
		game.fx.ring(chaser, RetroUI.ACCENT_RED, 70.0, 0.4)
		game.fx.word(chaser - Vector2(0, 40), "PAKET PATLADI, KOPYA UÇTU", RetroUI.ACCENT_AMBER, 11, 1.0)
		game.audio.play("patla")
		trail.clear()
		chaser = Vector2.INF
	else:
		note("yakalandi")
		game.fx.word(chaser - Vector2(0, 40), "YAKALADIM. ŞİMDİ BEN SENİM.", RetroUI.ACCENT_RED, 11, 1.2)
		track.fail()


func _tick_bomb(delta: float) -> void:
	if bomb < 0.0:
		return
	var before := bomb
	bomb -= delta
	if bomb < 5.0 and int(before) != int(bomb):
		game.audio.play("ret", 1.6)
	if bomb <= 0.0:
		game.fx.ring(game.player.center(), RetroUI.ACCENT_RED, 90.0, 0.45)
		game.audio.play("patla")
		note("patladi")
		track.fail()
		bomb = FUSE


func _tick_sheep(delta: float) -> void:
	var me := game.player
	if has("koyun"):
		_drop -= delta
		if _drop <= 0.0 and sheep.size() < MOST_SHEEP:
			_drop = randf_range(1.1, 2.2)
			sheep.append({"at": me.position + Vector2(track.side * -signf(1.0) * 0.0 + randf_range(-60.0, 130.0) * me.face, -190.0), "vel": Vector2(randf_range(-20, 20), 40.0), "age": 0.0, "gold": randf() < 0.1})
	for i in range(sheep.size() - 1, -1, -1):
		var item := sheep[i]
		item.age += delta
		item.vel.y = minf(190.0, item.vel.y + 260.0 * delta)
		item.at += item.vel * delta
		if item.at.y > me.position.y + 240.0 or item.age > 6.0:
			sheep.remove_at(i)
			continue
		var gap: Vector2 = item.at - me.position
		var worth := (5.0 if item.gold else 1.0) * (1.0 + up("bit"))
		if baki("obur") and absf(gap.x) < 20.0 and absf(gap.y) < 34.0:
			sheep.remove_at(i)
			pay(item.at, worth * 2.0, W3Forms.tint("obur"))
			game.fx.word(item.at - Vector2(0, 24), "HAM", W3Forms.tint("obur"), 13)
			game.progress.kills += 1
			game.tell(&"kill", {"kind": "koyun"})
			note("koyun")
		elif absf(gap.x) < 19.0 and gap.y > -6.0 and gap.y < 20.0 and me.vel.y > 20.0:
			sheep.remove_at(i)
			me.bounce(96.0)
			flair(0.5)
			game.audio.play("me", 1.2)
			game.fx.burst(item.at, Color.WHITE, 16, 150.0)
			pay(item.at, worth, track.room.data.coin_tint)
			note("koyun")
			if item.gold:
				note("altin_koyun")
			if combo("yun"):
				for k in 5:
					_spread.append({"at": item.at + Vector2.from_angle(k * TAU / 5.0) * 24.0, "left": 0.1 + 0.06 * k})


# ---------------------------------------------------------------- çizim

func _draw() -> void:
	for item in rain:
		match item.what:
			"bit":
				W3Art.stamp(self, "tik", int(item.age * 9.0) % 4, item.at)
			"kopya":
				draw_set_transform(item.at - Vector2(0, 18), sin(item.age * 5.0) * 0.3, W3Art.PX * Vector2.ONE)
				W3Skins.draw_part(self, W3Skins.resolve(game.progress.skin, game.progress.form), "disket", 4 + int(item.age * 12.0) % 8, _clock, Color(0.5, 0.85, 1.0, 0.85))
				draw_set_transform(Vector2.ZERO)
			_:
				W3Art.stamp(self, "koyun_altin" if item.what == "altin" else "koyun", int(item.age * 10.0) % 6, item.at - Vector2(0, 14))
	if game.lane == null or track != game.lane or not track.running:
		return
	var me := game.player
	for item in sheep:
		W3Art.stamp(self, "koyun_altin" if item.gold else "koyun", int(item.age * 10.0) % 6, item.at - Vector2(0, 14))
		var low: Vector2 = item.at + Vector2(0, 2)
		draw_arc(low - Vector2(0, 44), 16.0, PI, TAU, 10, RetroUI.STICKER, 5.0)
		draw_line(low - Vector2(16, 44), low - Vector2(5, 26), RetroUI.INK_BLACK, 1.0)
		draw_line(low - Vector2(-16, 44), low - Vector2(-5, 26), RetroUI.INK_BLACK, 1.0)
	if chaser != Vector2.INF:
		var wobble := Vector2(sin(_clock * 31.0), cos(_clock * 27.0)) * 1.4
		var look := W3Skins.resolve(game.progress.skin, game.progress.form)
		draw_set_transform(chaser - Vector2(0, 22) + wobble, 0.0, Vector2(track.side, 1) * W3Art.PX)
		W3Skins.draw_part(self, look, "disket", 4 + int(_clock * 12.0) % 8, _clock, Color(1.0, 0.25, 0.3, 0.8))
		draw_set_transform(Vector2.ZERO)
		_say(chaser - Vector2(0, 52), "KOPYA(1)", RetroUI.ACCENT_RED, 8)
	if bomb >= 0.0:
		var at := me.center() + Vector2(-me.face * 13.0, -4.0)
		var hot := bomb < 5.0 and fmod(_clock, 0.24) < 0.12
		draw_circle(at, 8.5, RetroUI.INK_BLACK)
		draw_circle(at, 7.0, RetroUI.ACCENT_RED if hot else RetroUI.HEADER_DARK)
		draw_line(at + Vector2(3, -6), at + Vector2(7, -11), RetroUI.CARDBOARD, 1.5)
		draw_circle(at + Vector2(7, -11), 2.0 + sin(_clock * 40.0), RetroUI.ACCENT_AMBER)
		_say(at + Vector2(0, 3), str(ceili(bomb)), RetroUI.TEXT_LIGHT, 8)
	if pile > 0:
		for i in mini(pile, 16):
			W3Art.stamp(self, track.room.data.coin_sheet, i % 4, me.position + Vector2(sin(_clock * 3.0 + i * 0.4) * i * 0.35, -W3Player.TALL - 8.0 - i * 5.0))
	if has("stil"):
		var letter := int(style)
		var at := me.position + Vector2(24.0 * -me.face, -44)
		_say(at, RANKS[letter], RANK_TINTS[letter], 13 if letter < 5 else 11)
		draw_rect(Rect2(at + Vector2(-9, 3), Vector2(18, 3)), RetroUI.INK_BLACK)
		draw_rect(Rect2(at + Vector2(-8, 4), Vector2(16.0 * fmod(style, 1.0), 1)), RANK_TINTS[letter])


func _say(at: Vector2, words: String, tint: Color, size: int) -> void:
	at.x -= BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 0.5
	draw_string_outline(BOLD, at.round(), words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 3, RetroUI.INK_BLACK)
	draw_string(BOLD, at.round(), words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)
