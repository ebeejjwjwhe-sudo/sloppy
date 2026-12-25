class_name W3Master
extends W3Boss
## BAŞYAPIT: Disket'in eski çizimlerini imzalayan ressam. Zayıf anını kendi vermez, sen kazanırsın. Hamleleri:
## İMZA (kurşun kalem çizer, boya aynı yoldan geçer), HAYRANLIK (kendi işine bakar: yumuşar), PALET (bıçakla geri yolla: sersemler),
## KOPYALAR (üç ressam; yalnız SON(3) gerçek), SEÇ VE SİL (seçilen sütun silinir), ÇERÇEVE (içinde kalan tablo olur).
## Yarı canda KARALAR: imza ve palet ikişer olur, silgi iki kez geçer. Yenilince tuvaline geri çekilir.

const MASTER_HEALTH := 24000.0
const WORDS := {
	Move.SIGN: "İMZA ATIYOR", Move.ADMIRE: "KENDİNE HAYRAN KALDI", Move.PALETTE: "PALETİ GERİ YOLLA!", Move.DRAFTS: "GERÇEĞİ SON(3)",
	Move.ERASE: "SEÇ VE SİL", Move.FRAME: "SENİ DE ÇERÇEVELEYELİM", Move.STUCK: "SERSEMLEDİ", Move.RAGE: "ELEŞTİRİYE KAPALI",
}
## İmza: boyu, kaç nokta, uyarı, boyanın akışı, kuruması.
const SIGN_WIDE := 230.0
const SIGN_DOTS := 64
const SIGN_WARN := 0.85
const SIGN_FLOW := 0.8
const SIGN_WET := 1.3
const PAINT_FAT := 6.0
## Sahte ressamların göğsündeki yazı.
const FAKES := ["SON(2)", "SON(4)"]
const SLOTS := [130.0, 290.0, 440.0]
const COLUMNS := 4
const ERASE_WARN := 1.15
const ERASE_HOLD := 0.5
const FRAME_CHASE := 0.75
const FRAME_LOCK := 0.5
const FRAME_WIDE := 62.0

## İmzalar: {dots, age}; paletler: {at, way, home, back, age}; sahteler: {x, word}; damlalar: {at, vel}; çerçeve: {at, age}
var signs: Array[Dictionary] = []
var palettes: Array[Dictionary] = []
var fakes: Array[Dictionary] = []
var drops: Array[Dictionary] = []
var frames: Array[Dictionary] = []
## Silinecek sütunlar (0 kapıdan en uzak soldaki).
var chosen: Array[int] = []
var _daze := 2.4
var _wave := 0
var _fired := 0
var _start := Vector2.ZERO


func _health() -> float:
	return MASTER_HEALTH


func _sheet() -> String:
	return "basyapit"


func title() -> String:
	return "BAŞYAPIT_SON(3).PSD"


func move_name() -> String:
	return WORDS.get(move, "")


func tint() -> Color:
	return Color("3fc4b4")


func setup(to_game: W3Game, to_den: W3Arena, at: Vector2) -> void:
	super(to_game, to_den, at)
	_glow.color = tint()
	game.audio.play("basyapit_giris")


func center() -> Vector2:
	return position - Vector2(0, 56)


func box() -> Rect2:
	return Rect2(position.x - 32, position.y - 104, 64, 104)


func bite_box() -> Rect2:
	return Rect2(position.x - 20, position.y - 70, 40, 70)


func softness() -> float:
	match move:
		Move.STUCK:
			return 2.2
		Move.ADMIRE:
			return 1.5
	return 1.0


func _left() -> float:
	return den.data.area.position.x


## Sütunun x aralığı.
func column(at: int) -> Vector2:
	var wide := den.data.area.size.x / COLUMNS
	return Vector2(_left() + wide * at, _left() + wide * (at + 1))


func _drop_all() -> void:
	signs.clear()
	palettes.clear()
	fakes.clear()
	drops.clear()
	frames.clear()
	chosen.clear()


func _cry(dying: bool) -> void:
	game.audio.play("basyapit_olum" if dying else "basyapit_ofke")
	_start = position


func hurt(amount: float, way: Vector2, word := "") -> void:
	if move == Move.DYING or move == Move.RAGE:
		return
	super(amount, way, word)
	game.audio.play("basyapit_darbe", randf_range(0.94, 1.08), 90)
	# Kopyaların arasında gerçeği bulundu.
	if move == Move.DRAFTS and clock > 0.35:
		game.fx.word(center() - Vector2(0, 62), "BULDUN!", RetroUI.ACCENT_GREEN, 13)
		_stun()


# ---------------------------------------------------------------- kesilen şeyler

func cut(from: Vector2, angle: float, far: float, spread: float, struck: Array) -> int:
	var landed := 0
	for plate in palettes:
		if not plate.back and plate not in struck and W3Game._in_arc(Rect2(plate.at - Vector2(16, 14), Vector2(32, 28)), from, angle, far, spread):
			plate.back = true
			struck.append(plate)
			landed += 1
			game.fx.ring(plate.at, RetroUI.SHIELD_BLUE, 44.0, 0.25)
			game.fx.word(plate.at - Vector2(0, 20), "İADE!", RetroUI.SHIELD_BLUE, 13)
			game.audio.play("siper", 1.1)
			game.freeze(0.08)
	for i in range(fakes.size() - 1, -1, -1):
		var fake := fakes[i]
		if W3Game._in_arc(Rect2(fake.x - 26.0, ground() - 100.0, 52, 100), from, angle, far, spread):
			fakes.remove_at(i)
			landed += 1
			# Yanlış kopya boya olup patlar.
			game.fx.burst(Vector2(fake.x, ground() - 54.0), Color("ff4f8f"), 34, 220.0)
			game.fx.word(Vector2(fake.x, ground() - 108.0), "SAHTE: " + str(fake.word), RetroUI.ACCENT_RED, 11)
			game.audio.play("taslak_ol")
			for way: float in [-1.0, 1.0]:
				_spit(Vector2(fake.x, ground() - 70.0), Vector2(way * 90.0, -210.0))
	return landed


func _stun() -> void:
	_drop_all()
	_enter(Move.STUCK)
	_daze = 2.4 if not rage else 1.9
	game.jolt(4.0, 0.2)
	game.tell(&"stuck", {"id": den.data.id})


# ---------------------------------------------------------------- hamleler

func _enter(to: Move) -> void:
	move = to
	clock = 0.0
	_wave = 0
	_fired = 0


# Her turda beş hamle de bir kez gelir; dövüş hep imzayla açılır.
func _pick() -> Move:
	if _order.is_empty():
		_order = [Move.PALETTE, Move.DRAFTS, Move.ERASE, Move.FRAME]
		_order.shuffle()
		_order.push_front(Move.SIGN)
	return _order.pop_front()


func pace() -> float:
	return 1.2 if rage else 1.0


func tick(delta: float) -> void:
	_age += delta
	_flash = maxf(0.0, _flash - delta)
	_touch -= delta
	var before := clock
	clock += delta * pace()
	var hunter := game.player
	face = 1 if hunter.position.x > position.x else -1
	match move:
		Move.REST:
			# Kasıla kasıla gezer, oyuncuya mesafe bırakır.
			var goal := clampf(hunter.position.x - face * 105.0, _left() + 60.0, _left() + den.data.area.size.x - 90.0)
			vel.x = move_toward(vel.x, clampf(goal - position.x, -78.0, 78.0), 260.0 * delta)
			if clock > (0.9 if not rage else 0.6):
				_enter(_pick())
		Move.SIGN:
			_tick_sign()
		Move.ADMIRE:
			_brake(delta)
			if clock > 1.8:
				_enter(Move.REST)
		Move.PALETTE:
			_tick_palette()
		Move.DRAFTS:
			_tick_drafts()
		Move.ERASE:
			_tick_erase(before)
		Move.FRAME:
			_tick_frame()
		Move.STUCK:
			_brake(delta)
			if clock > _daze:
				_enter(Move.REST)
		Move.RAGE:
			_brake(delta)
			if clock > 1.9:
				_enter(Move.REST)
		Move.DYING:
			_tick_dying(delta)
			if clock > 2.2:
				_die()
				return
	if move != Move.DYING:
		position.x = clampf(position.x + vel.x * delta, _left() + 40.0, _left() + den.data.area.size.x - 40.0)
	_move_signs(delta)
	_move_palettes(delta)
	_move_drops(delta)
	_move_frames(delta)
	_tick_echoes(delta)
	if move in [Move.REST, Move.SIGN, Move.PALETTE, Move.ERASE, Move.FRAME] and _touch <= 0.0 and bite_box().intersects(hunter.box()):
		_touch = 0.5
		game.shove(center(), 1.1)
	if not game.quiet:
		_dress(delta)


func _brake(delta: float) -> void:
	vel.x = move_toward(vel.x, 0.0, 300.0 * delta)


# İmza oyuncunun boyunda, onu ortalayarak atılır; ilmekleri raflara da uzanır.
func _tick_sign() -> void:
	vel.x = 0.0
	var many := 2 if rage else 1
	if _fired < many and clock >= _fired * 0.75:
		_fired += 1
		var area := den.data.area
		var way := float(face)
		var middle := Vector2(clampf(game.player.position.x, area.position.x + SIGN_WIDE * 0.5 + 12.0, area.end.x - SIGN_WIDE * 0.5 - 12.0), clampf(game.player.center().y, area.position.y + 60.0, ground() - 24.0))
		var dots := PackedVector2Array()
		for i in SIGN_DOTS:
			var t := i / float(SIGN_DOTS - 1)
			var loop := t * TAU * 3.0
			var tall := 26.0 * (1.0 - 0.45 * t)
			dots.append(Vector2(middle.x + way * (SIGN_WIDE * (t - 0.5) + 27.0 * sin(loop)), minf(ground() - 4.0, middle.y - tall * cos(loop) + 6.0)))
		signs.append({"dots": dots, "age": 0.0})
		game.audio.play("cetvel", 1.3, 60, -4.0)
	if clock > SIGN_WARN + SIGN_FLOW + (many - 1) * 0.75 + 0.5:
		_enter(Move.ADMIRE)


## Boyanın yolda kapladığı yer: [ilk, son) nokta.
func wet(item: Dictionary) -> Vector2i:
	var head := clampf((item.age - SIGN_WARN) / SIGN_FLOW, 0.0, 1.0)
	var tail := clampf((item.age - SIGN_WARN - SIGN_WET) / SIGN_FLOW, 0.0, 1.0)
	return Vector2i(int(tail * SIGN_DOTS), int(head * SIGN_DOTS))


func _move_signs(delta: float) -> void:
	for i in range(signs.size() - 1, -1, -1):
		var item := signs[i]
		var dry: bool = item.age < SIGN_WARN
		item.age += delta * pace()
		if dry and item.age >= SIGN_WARN:
			game.audio.play("basyapit_firca", randf_range(0.95, 1.08))
		if item.age > SIGN_WARN + SIGN_WET + SIGN_FLOW:
			signs.remove_at(i)
			continue
		var span := wet(item)
		var body := game.player.box().grow(PAINT_FAT - 2.0)
		for at in range(span.x, span.y):
			if body.has_point(item.dots[at]):
				game.shove(item.dots[at], 0.9)
				break


# Palet yerden gider, duvarda döner; kesilirse sahibine uçar.
func _tick_palette() -> void:
	vel.x = 0.0
	var many := 2 if rage else 1
	if _fired < many and clock > 0.6 + _fired * 0.8:
		palettes.append({"at": Vector2(position.x, ground() - (20.0 if _fired == 0 else 52.0)), "way": float(face), "back": false, "turned": false, "age": 0.0})
		_fired += 1
		game.audio.play("ileri", 0.8)
	if _fired >= many and palettes.is_empty():
		_enter(Move.REST)


func _move_palettes(delta: float) -> void:
	for i in range(palettes.size() - 1, -1, -1):
		var plate := palettes[i]
		plate.age += delta
		if plate.back:
			plate.at += (center() - plate.at).normalized() * 520.0 * delta
			if plate.at.distance_to(center()) < 26.0:
				palettes.remove_at(i)
				game.fx.burst(center(), Color("ffb13c"), 34, 260.0)
				game.fx.word(center() - Vector2(0, 62), "KENDİ PALETİ!", RetroUI.ACCENT_AMBER, 13)
				game.audio.play("patla", 1.2)
				hurt(game.progress.damage() * 6.0, Vector2(plate.way, 0))
				if move != Move.DYING and move != Move.RAGE:
					_stun()
				return
			continue
		plate.at.x += plate.way * 235.0 * pace() * delta
		if Rect2(plate.at - Vector2(12, 9), Vector2(24, 18)).intersects(game.player.box()):
			game.shove(plate.at, 1.0)
		var out: bool = plate.at.x < _left() + 18.0 or plate.at.x > _left() + den.data.area.size.x - 18.0
		if out and not plate.turned:
			plate.turned = true
			plate.way = -plate.way
			game.audio.play("cit", 0.9)
		elif plate.turned and (plate.at.x - position.x) * plate.way > 0.0 or out and plate.age > 1.0:
			palettes.remove_at(i)


# Üç ressam: yanlış olan patlar, gerçeği bulunursa sersemler. Bulunmazsa üçü de boya atar.
func _tick_drafts() -> void:
	vel.x = 0.0
	if fakes.is_empty() and _fired == 0 and clock < 0.1:
		var slots := SLOTS.map(func(at: float) -> float: return den.data.inward(at))
		slots.shuffle()
		position.x = slots[0]
		for i in 2:
			fakes.append({"x": slots[i + 1], "word": FAKES[i]})
		for x: float in slots:
			game.fx.burst(Vector2(x, ground() - 50.0), Color("9fe8e0"), 16, 150.0)
		game.audio.play("hayalet", 0.8)
		_fired = 1
	var volleys := 3 if rage else 2
	if _fired <= volleys and clock > 2.0 + (_fired - 1) * 0.7:
		_fired += 1
		game.audio.play("basyapit_firca", 1.15)
		_throw(position.x)
		for fake in fakes:
			_throw(fake.x)
	if clock > 2.6 + volleys * 0.7:
		for fake in fakes:
			game.fx.burst(Vector2(fake.x, ground() - 50.0), Color("9fe8e0"), 12, 120.0)
		fakes.clear()
		_enter(Move.REST)


func _throw(x: float) -> void:
	var from := Vector2(x + 26.0, ground() - 84.0)
	_spit(from, Vector2(clampf((game.player.position.x - from.x) * 1.05, -260.0, 260.0), -150.0))


func _spit(at: Vector2, speed: Vector2) -> void:
	drops.append({"at": at, "vel": speed})


func _move_drops(delta: float) -> void:
	for i in range(drops.size() - 1, -1, -1):
		var drop := drops[i]
		drop.vel.y += 480.0 * delta
		drop.at += drop.vel * delta
		if Rect2(drop.at - Vector2(6, 7), Vector2(12, 14)).intersects(game.player.box()):
			drops.remove_at(i)
			game.fx.burst(drop.at, Color("ff4f8f"), 12, 130.0)
			game.shove(drop.at, 0.8)
		elif drop.at.y > ground() - 5.0:
			drops.remove_at(i)
			game.fx.burst(Vector2(drop.at.x, ground()), Color("ff4f8f"), 8, 90.0, Vector2(0, -60))
			game.audio.play("islak_boya", 1.2, 120, -5.0)
			# Düşen boyadan altı parmaklı bir el çıkar.
			if den.count(["alti_parmak"]) < (2 if rage else 1):
				den.add_prey("alti_parmak", Vector2(clampf(drop.at.x, _left() + 30.0, _left() + den.data.area.size.x - 30.0), ground()))


# Seçilen iki sütun boydan boya silinir; öfkede ardından öbür ikisi.
func _tick_erase(before: float) -> void:
	vel.x = 0.0
	var turn := ERASE_WARN + ERASE_HOLD
	if chosen.is_empty() and _wave == 0:
		var mine := clampi(int((game.player.position.x - _left()) / (den.data.area.size.x / COLUMNS)), 0, COLUMNS - 1)
		var rest: Array[int] = []
		for i in COLUMNS:
			if i != mine:
				rest.append(i)
		chosen = [mine, rest.pick_random()]
		game.audio.play("kilit", 1.3, 60, -5.0)
	if before < ERASE_WARN and clock >= ERASE_WARN:
		game.audio.play("silgi", 0.8, 45, 3.0)
		game.jolt(3.0, 0.3)
	if clock >= ERASE_WARN and clock < turn:
		var foot := game.player.position.x
		for at in chosen:
			var span := column(at)
			if foot > span.x + 4.0 and foot < span.y - 4.0:
				game.shove(Vector2(foot - game.player.face, game.player.center().y), 1.1)
				break
	if clock < turn:
		return
	if rage and _wave == 0:
		_wave = 1
		clock = 0.0
		var other: Array[int] = []
		for i in COLUMNS:
			if i not in chosen:
				other.append(i)
		chosen = other
		game.audio.play("kilit", 1.5, 60, -5.0)
		return
	chosen.clear()
	_enter(Move.REST)


# Çerçeve peşinden gelir, durur, kapanır.
func _tick_frame() -> void:
	vel.x = 0.0
	var many := 4 if rage else 3
	if _fired < many and frames.is_empty() and clock > 0.3:
		_fired += 1
		frames.append({"at": center(), "age": 0.0})
		game.audio.play("ileri", 1.0 + 0.1 * _fired)
	if _fired >= many and frames.is_empty():
		_enter(Move.REST)


func _move_frames(delta: float) -> void:
	for i in range(frames.size() - 1, -1, -1):
		var item := frames[i]
		var locked: bool = item.age >= FRAME_CHASE
		item.age += delta * pace()
		if not locked:
			item.at = item.at.lerp(game.player.center(), 1.0 - exp(-11.0 * delta))
			if item.age >= FRAME_CHASE:
				game.audio.play("cit", 1.4)
		if item.age >= FRAME_CHASE + FRAME_LOCK:
			frames.remove_at(i)
			game.audio.play("cit", 0.7)
			game.jolt(2.0, 0.1)
			game.fx.ring(item.at, RetroUI.ACCENT_AMBER, 34.0, 0.2)
			var gap: Vector2 = (game.player.center() - item.at).abs()
			if gap.x < FRAME_WIDE * 0.42 and gap.y < FRAME_WIDE * 0.5:
				if game.player.safe <= 0.0:
					game.fx.word(item.at - Vector2(0, 40), "TABLO OLDUN", RetroUI.ACCENT_RED, 12)
				game.shove(item.at, 0.9)


# Tuval onu geri emer.
func _tick_dying(delta: float) -> void:
	var home := (den as W3Atolye).canvas()
	var k := smoothstep(0.7, 2.1, clock)
	position = _start.lerp(Vector2(home.get_center().x, home.end.y), k)
	if fmod(clock, 0.12) < delta:
		game.fx.spores(position - Vector2(randf_range(-30, 30), randf_range(10, 90)), home.get_center(), Color("ff4f8f"))


func _die() -> void:
	game.fx.burst(center(), RetroUI.ACCENT_AMBER, 70, 300.0)
	game.fx.ring((den as W3Atolye).canvas().get_center(), Color.WHITE, 170.0, 0.6)
	game.freeze(0.25)
	game.jolt(6.0, 0.4)
	game.audio.play("cit", 0.6, 45, 4.0)
	den.win()
	queue_free()


# ---------------------------------------------------------------- görünüş

func _dress(_delta: float) -> void:
	var idle := [0, 1, 0, 3][int(_age * 3.4) % 4] as int if fmod(_age, 3.0) < 2.8 else 2
	var pose := 9 + int(_age * 7.0) % 3 if rage else idle
	match move:
		Move.SIGN, Move.DRAFTS, Move.PALETTE:
			var swing := clampf((clock - 0.35) / 0.7, 0.0, 1.0) if move != Move.DRAFTS else clampf((clock - 1.6) / 0.6, 0.0, 1.0)
			if swing > 0.0 and swing < 1.0:
				pose = 4 + int(swing * 5.0)
		Move.ADMIRE:
			pose = idle
		Move.STUCK:
			pose = 12
		Move.RAGE:
			pose = 9 + int(_age * 12.0) % 3
		Move.DYING:
			pose = 12 if clock < 0.7 else 13
	W3Art.show_frame(_body, pose)
	var size := 1.0
	if move == Move.DYING:
		size = lerpf(1.0, 0.63, smoothstep(0.7, 2.1, clock))
	var tall := 202.0 * W3Art.PX * size
	_body.position = Vector2(randf_range(-2, 2) if move in [Move.RAGE, Move.DYING] else 0.0, -tall * 0.5 + 2.0 - 2.0 * absf(sin(_age * 3.4)))
	_body.scale = Vector2(1.0 + 0.015 * sin(_age * 5.0), 1.0) * W3Art.PX * size
	_body.rotation = vel.x * 0.0006 + (0.09 * sin(_age * 9.0) if move == Move.STUCK else 0.0)
	_body.modulate = Color(4, 4, 4) if _flash > 0.0 else (Color(1.2, 0.8, 0.85) if rage and pose < 9 else Color.WHITE)
	_glow.color = Color("ff6a5a") if rage else tint()
	_signs.queue_redraw()


func _draw_signs() -> void:
	_signs.draw_set_transform(-position)
	_draw_erase()
	for item in signs:
		_draw_sign(item)
	if move == Move.DRAFTS:
		_draw_label(position.x, "SON(3)")
		for fake in fakes:
			W3Art.stamp(_signs, "basyapit", _body.frame, Vector2(fake.x, ground() - 202.0 * W3Art.PX * 0.5 + 2.0), W3Art.PX, Color(0.82, 0.82, 0.9))
			_draw_label(fake.x, fake.word)
			# Göğsündeki levha da yanlıştır.
			var chest := Rect2(fake.x - 20.0, ground() - 47.0, 31, 11)
			_signs.draw_rect(chest.grow(1.0), RetroUI.INK_BLACK)
			_signs.draw_rect(chest, RetroUI.PANEL_BEIGE)
			_signs.draw_string(W3Fx.FONT, chest.position + Vector2(0, 9), fake.word, HORIZONTAL_ALIGNMENT_CENTER, chest.size.x, 8, RetroUI.INK_BLACK)
	for plate in palettes:
		_draw_palette(plate)
	if move == Move.PALETTE and _fired == 0:
		_signs.draw_rect(Rect2(position.x if face > 0 else _left(), ground() - 21.0, absf((_left() + (den.data.area.size.x if face > 0 else 0.0)) - position.x), 2), Color(RetroUI.ACCENT_RED, 0.3 + 0.3 * sin(_age * 24.0)))
	for drop in drops:
		W3Art.stamp(_signs, "boya_damla", int(_age * 10.0) % 6, drop.at, 0.42)
	for item in frames:
		_draw_frame(item)
	if move == Move.STUCK:
		for i in 4:
			var a := _age * 4.0 + i * TAU / 4.0
			_signs.draw_circle(position + Vector2(34.0 * cos(a), -122.0 + 7.0 * sin(a)), 3.5, RetroUI.INK_BLACK)
			_signs.draw_circle(position + Vector2(34.0 * cos(a), -122.0 + 7.0 * sin(a)), 2.5, RetroUI.ACCENT_AMBER)
	_signs.draw_set_transform(Vector2.ZERO)


# Başının üstündeki dosya adı: doğrusu SON(3).
func _draw_label(x: float, word: String) -> void:
	var tag := Rect2(x - 27.0, ground() - 126.0, 54, 14)
	_signs.draw_rect(tag.grow(1.5), RetroUI.INK_BLACK)
	_signs.draw_rect(tag, RetroUI.STICKER)
	_signs.draw_string(W3Fx.FONT, tag.position + Vector2(0, 11), word, HORIZONTAL_ALIGNMENT_CENTER, tag.size.x, 11, RetroUI.INK_BLACK)


func _draw_sign(item: Dictionary) -> void:
	var dots: PackedVector2Array = item.dots
	var span := wet(item)
	if span.y < SIGN_DOTS:
		var ahead := dots.slice(maxi(0, span.y - 1))
		if ahead.size() > 1:
			_signs.draw_polyline(ahead, Color(RetroUI.INK_BLACK, 0.8), 3.5)
			_signs.draw_polyline(ahead, Color(RetroUI.STICKER, 0.65 + 0.35 * sin(_age * 26.0)), 1.5)
	var paint := dots.slice(span.x, span.y)
	if paint.size() < 2:
		return
	_signs.draw_polyline(paint, RetroUI.INK_BLACK, PAINT_FAT * 2.0 + 3.0)
	_signs.draw_polyline(paint, Color("c81e5c") if not rage else Color("d83a1e"), PAINT_FAT * 2.0)
	_signs.draw_polyline(paint, Color("ff6fa6") if not rage else Color("ffa04a"), PAINT_FAT * 0.7)
	for tip: Vector2 in [paint[0], paint[-1]]:
		_signs.draw_circle(tip, PAINT_FAT, Color("c81e5c") if not rage else Color("d83a1e"))


func _draw_palette(plate: Dictionary) -> void:
	var at: Vector2 = plate.at
	var turn: float = plate.age * 13.0
	var wide := 15.0
	_signs.draw_circle(at, wide + 1.5, RetroUI.INK_BLACK)
	_signs.draw_circle(at, wide, RetroUI.SHIELD_BLUE if plate.back else Color("b9743a"))
	_signs.draw_circle(at - Vector2(2, 3), wide - 4.0, Color("d89a58"))
	for i in 5:
		var ink: Color = [RetroUI.ACCENT_RED, RetroUI.ACCENT_AMBER, RetroUI.ACCENT_GREEN, RetroUI.SHIELD_BLUE, RetroUI.INK_BLACK][i]
		_signs.draw_circle(at + Vector2.from_angle(turn + i * TAU / 5.0) * 9.0, 3.0, ink)


# Seçim kesik çizgileri yürür, sonra sütun saydam kareye döner.
func _draw_erase() -> void:
	if move != Move.ERASE:
		return
	var top := den.data.area.position.y + 14.0
	for at in chosen:
		var span := column(at)
		var area := Rect2(span.x + 2.0, top, span.y - span.x - 4.0, ground() - top)
		if clock < ERASE_WARN:
			_signs.draw_rect(area, Color(RetroUI.SHIELD_BLUE, 0.10 + 0.14 * clock / ERASE_WARN))
			var step := fmod(_age * 26.0, 12.0)
			for x in range(0, int(area.size.x), 12):
				for y: float in [area.position.y, area.end.y - 2.0]:
					_signs.draw_rect(Rect2(area.position.x + fmod(x + step, area.size.x - 7.0), y, 7, 2), RetroUI.STICKER)
			for y in range(0, int(area.size.y), 12):
				for x: float in [area.position.x, area.end.x - 2.0]:
					_signs.draw_rect(Rect2(x, area.position.y + fmod(y + step, area.size.y - 7.0), 2, 7), RetroUI.STICKER)
			_signs.draw_string_outline(W3Fx.FONT, area.get_center() - Vector2(40, 30), "SİLİNECEK", HORIZONTAL_ALIGNMENT_CENTER, 80, 11, 4, RetroUI.INK_BLACK)
			_signs.draw_string(W3Fx.FONT, area.get_center() - Vector2(40, 30), "SİLİNECEK", HORIZONTAL_ALIGNMENT_CENTER, 80, 11, RetroUI.ACCENT_RED)
			continue
		var share := clampf((clock - ERASE_WARN) / (ERASE_HOLD * 0.6), 0.0, 1.0)
		var gone := Rect2(area.position, Vector2(area.size.x, area.size.y * share))
		const CELL := 12.0
		for row in ceili(gone.size.y / CELL):
			for col in ceili(gone.size.x / CELL):
				var cell := Rect2(gone.position + Vector2(col, row) * CELL, Vector2.ONE * CELL).intersection(gone)
				_signs.draw_rect(cell, Color("e6e4ee") if (row + col) % 2 == 0 else Color("b8b6c8"))
		W3Art.stamp(_signs, "silgi_blok", 0, Vector2(area.get_center().x + 14.0 * sin(_age * 40.0), gone.end.y), W3Art.PX * 1.2)


func _draw_frame(item: Dictionary) -> void:
	var lock := clampf((item.age - FRAME_CHASE) / FRAME_LOCK, 0.0, 1.0)
	var size := Vector2.ONE * lerpf(FRAME_WIDE * 1.45, FRAME_WIDE, lock)
	var area := Rect2(item.at - size * 0.5, size)
	_signs.draw_rect(area, Color(RetroUI.ACCENT_RED, 0.28 * lock))
	_signs.draw_rect(area.grow(3.0), RetroUI.INK_BLACK, false, 9.0)
	_signs.draw_rect(area.grow(3.0), RetroUI.ACCENT_AMBER if lock <= 0.0 or fmod(_age, 0.1) < 0.05 else RetroUI.ACCENT_RED, false, 6.0)
	_signs.draw_rect(area.grow(4.5), Color("ffe9a8"), false, 1.5)
