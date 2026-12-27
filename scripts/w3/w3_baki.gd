class_name W3Baki
extends Node2D
## BAKİ.BAK: merdiven boşluğunda yaşayan yedek kaseti. Her yeni kapıda "silinir", bir kat aşağıda geri yüklenir.
## Form kuralları W3Forms'ta, hesabı W3Progress'te, penceresi w3_baki_ui.gd'dedir. Burada yeri, hatıra sayımı ve omuzdaki küçük kopya var.

const NEAR := Vector2(44, 46)
const BESIDE := 30.0
const ABOVE := 62.0
const BAND := 14
const IDLE: Array[String] = [
	"Bu konuşmayı kırk bir kere yaptık.", "Düştün mü? Ben hatırlıyorum.", "Sol basamağa dikkat. Geçen sefer öldün.", "Yedeğini aldın mı? Ben oyum.",
	"Bir önceki sen daha kibardı.", "Beni silersen aşağıda beklerim.", "%d hatıran var. Üçüncüsü favorim.",
	"Bir kere marketten çıktım. Dönünce kaset olmuştum.", "Ölmek kolay. Aynı şakayı yedi yüz kere dinlemek zor.",
]
## Giyilen forma söyledikleri; öbür sözlerle dönüşümlü çıkar.
const WORN: Dictionary[String, String] = {
	"istif": "Cebindeki benim. Cebin de benim.", "hinc": "Sakin ol. Ben olamadım.", "uyku": "Şşş. Kopyaların çalışıyor.",
	"kibir": "Aynaya bakma, ayna sana bakıyor.", "obur": "Bana öyle bakma. Ben plastiğim.",
}

var game: W3Game
var _clock := 0.0
var _born := 0.0
var _floor := -1
var _fed := 99.0
var _line := 0
var _was_near := false
var _shelf := Node2D.new()
var _body: Sprite2D
var _lamp: PointLight2D
var _pet: Sprite2D
var _band: Array[Vector2] = []
## Geri sarma gösterisi: {at, left}
var _rewind := {}


func setup(to_game: W3Game) -> void:
	game = to_game
	game.happened.connect(_on_event)
	if game.quiet:
		return
	z_index = 11
	_body = W3Art.sprite("baki")
	add_child(_shelf)
	_shelf.add_child(_body)
	_shelf.draw.connect(_draw_shelf)
	_lamp = W3Art.lamp(W3Forms.tint(""), 74.0, 0.8)
	_shelf.add_child(_lamp)
	_pet = W3Art.sprite("baki")
	_pet.material = W3Art.bright()
	_pet.scale *= 0.42
	add_child(_pet)


func is_here() -> bool:
	return game.progress.opened >= W3Forms.SHOWS_AT


## Ayaklarının yeri: en son açılan kapının biraz üstü, karşı duvar.
func spot() -> Vector2:
	var data := game.rooms[clampi(game.progress.opened, 1, game.rooms.size()) - 1].data
	return Vector2(-data.side() * BESIDE, data.floor_y() - ABOVE)


func is_near() -> bool:
	var gap := (game.player.position - spot()).abs()
	return is_here() and game.boss == null and gap.x < NEAR.x and gap.y < NEAR.y


func tick(delta: float) -> void:
	var p := game.progress
	_clock += delta
	_fed += delta
	if _fed > W3Forms.FULL_FOR or p.form != "obur":
		p.gorge = maxf(0.0, p.gorge - W3Forms.HUNGER * delta)
	if is_near() and not p.met_baki:
		p.met_baki = true
		game.tell(&"baki_met")
		game.changed.emit()
		p.save()
	if not game.quiet:
		_dress(delta)


func _on_event(event: StringName, _detail: Dictionary) -> void:
	var p := game.progress
	match event:
		&"kill":
			_fed = 0.0
			if p.form == "obur":
				p.gorge = minf(1.0, p.gorge + W3Forms.BITE)
		&"fell":
			if game.lane != null and game.lane.running:
				_remember(W3Forms.PER_FALL)
		&"lap":
			_remember(W3Forms.PER_LAP)
		&"lost":
			_remember(W3Forms.PER_LOSS)


func _remember(amount: float) -> void:
	var p := game.progress
	var before := p.memories
	p.remember(amount)
	if not p.met_baki:
		return
	for id: String in W3Forms.LIST:
		var need: float = W3Forms.LIST[id].need
		if before < need and p.memories >= need:
			game.tell(&"form_ready", {"id": id})


## [R]: Baki'nin yanında ya da Taşınabilir Yedek kartıyla her yerde pencereyi açar.
func ask() -> void:
	var p := game.progress
	if not p.met_baki:
		return
	if game.boss != null or game.kat is W3KatBoss:
		game._deny("Dövüşün ortasında dal değişmez.")
	elif game.kat == null and is_near() or p.has("tasinir"):
		game.tell(&"baki_open")
	else:
		game._deny("Form değiştirmek için merdivendeki Baki'ye git.")


## Formu giydirir. Olduysa true.
func wear(id: String) -> bool:
	var p := game.progress
	if not p.form_open(id) or p.form == id or game.boss != null:
		return false
	p.form = id
	p.gorge = 0.0
	_band.clear()
	W3Skins.refresh(game)
	var tint := W3Forms.tint(id)
	game.audio.play("yapis" if not id.is_empty() else "sok")
	game.fx.ring(game.player.center(), tint, 90.0, 0.5)
	game.fx.burst(game.player.center(), tint, 40, 220.0)
	game.jolt(4.0, 0.25)
	if not id.is_empty():
		game.tell(&"form", {"id": id})
	game.check_combos()
	game.changed.emit()
	p.save()
	return true


## Kaset geri sarar: halkalar içe kapanır, üstünde söz.
func rewind_show(at: Vector2, words: String) -> void:
	if game.quiet:
		return
	_rewind = {"at": at, "left": 0.6}
	game.audio.play("sok", 0.7)
	game.audio.play("hayalet", 1.3)
	game.fx.word(at - Vector2(0, 30), "<< " + words, W3Forms.tint(game.progress.form), 13, 1.1)


# ---------------------------------------------------------------- görünüş

func _dress(delta: float) -> void:
	var p := game.progress
	var home := spot()
	_shelf.visible = is_here()
	if _floor != p.opened:
		_floor = p.opened
		_born = 0.0
	_born += delta
	_shelf.position = home
	var close := is_near()
	if close and not _was_near:
		_line = (_line + 1) % IDLE.size()
	_was_near = close
	# Geri yüklenirken şerit şerit belirir.
	var on := clampf(_born / 0.8, 0.0, 1.0)
	_shelf.modulate.a = 1.0 if on >= 1.0 or int(_clock * 26.0) % 2 == 0 else on
	var talk := close and int(_clock * 7.0) % 2 == 0
	W3Art.show_frame(_body, 2 if talk else (1 if fmod(_clock, 3.4) < 0.13 else 0))
	_body.position = Vector2(0, -26.0 + 0.8 * sin(_clock * 2.4))
	_body.scale.x = W3Art.PX * (1.0 if home.x < 0.0 else -1.0)
	_lamp.position = Vector2(0, -30)
	_lamp.energy = 0.7 + 0.12 * sin(_clock * 3.0)
	_shelf.queue_redraw()
	_dress_pet(delta)
	if not _rewind.is_empty():
		_rewind.left -= delta
		if _rewind.left <= 0.0:
			_rewind = {}
	queue_redraw()


# Giyilen form: omuzda küçük kaset, arkada bant.
func _dress_pet(delta: float) -> void:
	var id := game.progress.form
	_pet.visible = not id.is_empty()
	if id.is_empty():
		_band.clear()
		return
	var me := game.player
	var goal := me.position + Vector2(-me.face * 19.0, -46.0 + 2.5 * sin(_clock * 2.7))
	if _band.is_empty() or _pet.position.distance_to(goal) > 140.0:
		_pet.position = goal
		_band.clear()
		_band.append(me.position)
	_pet.position = _pet.position.lerp(goal, 1.0 - exp(-10.0 * delta))
	W3Art.show_frame(_pet, W3Forms.index(id) * 3 + (1 if fmod(_clock, 2.9) < 0.12 else 0))
	var full := 1.0 + 0.5 * game.progress.gorge
	_pet.scale = Vector2(me.face, 1.0) * W3Art.PX * 0.42 * full
	# Bant: boyundan geriye, her halka bir öncekini izler.
	var neck := me.position + Vector2(-me.face * 3.0, -20.0)
	while _band.size() < BAND:
		_band.append(neck)
	_band[0] = neck
	for i in range(1, BAND):
		var drift := Vector2(-me.face * 0.5, 0.35 + 0.8 * sin(_clock * 6.0 - i * 0.7))
		var pull := _band[i] + drift - _band[i - 1]
		_band[i] = _band[i - 1] + pull.limit_length(2.7)


func _draw() -> void:
	if _band.size() == BAND:
		var tint := W3Forms.tint(game.progress.form)
		var line := PackedVector2Array(_band)
		draw_polyline(line, RetroUI.INK_BLACK, 4.6)
		draw_polyline(line, tint.darkened(0.25), 3.0)
		draw_polyline(line, tint.lightened(0.25), 1.0)
	if not _rewind.is_empty():
		var t: float = _rewind.left / 0.6
		var tint := W3Forms.tint(game.progress.form)
		for i in 3:
			draw_arc(_rewind.at, 8.0 + (70.0 - i * 16.0) * t, -t * 9.0 + i, -t * 9.0 + i + 4.6, 28, Color(tint, 1.0 - t * 0.6), 3.0)


# Duvara çakılı raf, üstünden sarkan bant, yanına gelince söz ve tuş.
func _draw_shelf() -> void:
	var out := signf(spot().x)
	var wall := out * 14.0
	_shelf.draw_rect(Rect2(-15, 0, 30, 5), RetroUI.INK_BLACK)
	_shelf.draw_rect(Rect2(-14, 1, 28, 3), RetroUI.WOOD)
	_shelf.draw_line(Vector2(wall, 14), Vector2(wall - out * 13.0, 4), RetroUI.INK_BLACK, 3.0)
	var hang := PackedVector2Array()
	for i in 9:
		hang.append(Vector2(-out * 9.0 + 2.2 * sin(_clock * 1.8 + i * 0.6) * i * 0.18, 4.0 + i * 4.5))
	_shelf.draw_polyline(hang, RetroUI.INK_BLACK, 4.0)
	_shelf.draw_polyline(hang, Color("7a4a3a"), 2.2)
	if not is_near():
		return
	var key := "[%s] FORMLAR" % W3Lines.key_name("w3_form")
	var wide := RetroUI.TITLE_FONT.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
	# Boşluğun ortasında durur: yana taşarsa toprağın arkasında kalır.
	var mark := Vector2(-spot().x - wide * 0.5, -72)
	_shelf.draw_string_outline(RetroUI.TITLE_FONT, mark, key, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, 5, RetroUI.INK_BLACK)
	_shelf.draw_string(RetroUI.TITLE_FONT, mark, key, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, W3Forms.tint(""))
	var form := game.progress.form
	var talk: String = WORN[form] if _line % 2 == 1 and not form.is_empty() else IDLE[_line].replace("%d", str(int(game.progress.memories)))
	RetroUI.draw_bubble(_shelf, Vector2(0, -50), talk)
