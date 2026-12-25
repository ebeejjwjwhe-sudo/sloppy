class_name Melez
extends Node2D
## İki yarımdan yapıştırılmış ucube. Alt yarısı nasıl yürüdüğünü, üst yarısı nasıl vurduğunu belirler.
## Kafası kapak gibi açılır ve hedefini ısırır. Ömrü dolunca dikişi patlar.

const Bite := MelezCatalog.Bite
const Legs := MelezCatalog.Legs
const SPEED := 118.0
const LIFE := 11.0
const WINDUP := 0.15
const RECOVER := 0.12
const ORIGINAL_POWER := 2.5
enum State { RUN, WINDUP, RECOVER }

## Üst üste kafalar, ilki alttaki. "Kafa Üstüne Kafa" kartı yenilerini ekletir.
var heads: Array[String] = []
var bottom := ""
var original := false
var life := LIFE
var max_life := LIFE
## Koluna saat takılı: ömrü akmaz (hud_cut.gd).
var timeless := false
var desk: Node2D

var _state := State.RUN
var _timer := 0.0
var _cooldown := 0.3
var _phase := randf() * TAU
var _birth := 0.0
var _facing := 1.0
var _open := 0.0
var _turn := 0
var _target: Node2D
var _side := Vector2.from_angle(randf() * TAU)
var _roll := 0.0


func setup(top: String, low: String, on: Node2D) -> void:
	desk = on
	heads = [top]
	bottom = low
	original = MelezCatalog.is_original(top, low)
	max_life = LIFE * float(_walk()[1]) * (1.0 + GameManager.stat("melez_life")) * (2.0 if original else 1.0)
	life = max_life
	z_index = 4


func _walk() -> Array:
	return MelezCatalog.WALKS[MelezCatalog.PARTS[bottom][3]]


func _legs() -> int:
	return MelezCatalog.PARTS[bottom][3]


## Sıradaki kafa vurur; çok kafalı melez kafa sayısı kadar hızlı ısırır.
func _head() -> String:
	return heads[_turn % heads.size()]


func _bite() -> Array:
	return MelezCatalog.BITES[MelezCatalog.PARTS[_head()][2]]


func power() -> float:
	var tier: int = MelezCatalog.PARTS[_head()][4]
	return GameManager.click_damage * float(_bite()[0]) * (1.0 + 0.12 * (tier - 1)) * (1.0 + GameManager.stat("melez_dmg")) * (ORIGINAL_POWER if original else 1.0)


## Üstüne bir kafa daha yapıştırılır.
func add_head(top: String) -> void:
	heads.append(top)
	max_life += LIFE * 0.5
	life = minf(max_life, life + LIFE * 0.7)
	_birth = 0.0


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active():
		return
	queue_redraw()
	_birth = minf(1.0, _birth + delta * 3.4)
	if not timeless:
		life -= delta
	if life <= 0.0:
		desk.expire(self)
		return
	var pace := 1.0 + GameManager.stat("melez_speed")
	_cooldown = maxf(0.0, _cooldown - delta * pace * heads.size())
	_open = maxf(0.0, _open - delta * 7.0)
	if _state != State.RUN:
		_timer -= delta * pace
		if _state == State.WINDUP:
			_open = 1.0
		if _timer <= 0.0:
			if _state == State.WINDUP:
				_strike()
				_state = State.RECOVER
				_timer = RECOVER
			else:
				_state = State.RUN
		return
	if not is_instance_valid(_target) or not _target.can_take_damage():
		_target = desk.prey(global_position)
	if _target == null:
		return
	var reach: float = _bite()[2]
	var gap := _target.global_position - global_position
	_facing = signf(gap.x + 0.01)
	# Her melez hedefe kendi yanından sokulur, üst üste binmezler.
	var spot := _target.global_position + Vector2(signf(_side.x + 0.01) * 25.0, _side.y * 10.0)
	if gap.length() > reach + 4.0 or reach <= 0.0:
		var step := SPEED * float(_walk()[0]) * pace * delta
		global_position = global_position.move_toward(spot, step)
		_phase += delta * 13.0 * float(_walk()[0])
		_roll += delta * 9.0 * _facing
	if _cooldown <= 0.0 and (global_position.distance_to(spot) < 4.0 or (reach > 0.0 and gap.length() <= reach + 4.0)):
		_state = State.WINDUP
		_timer = WINDUP


func _strike() -> void:
	_cooldown = _bite()[1]
	if is_instance_valid(_target) and _target.can_take_damage():
		desk.bite(self, _target, MelezCatalog.PARTS[_head()][2], power(), _bite()[3])
	_turn += 1


func _draw() -> void:
	if heads.is_empty():
		return
	var running := _state == State.RUN and is_instance_valid(_target)
	var legs := _legs()
	var hop := 0.0
	if running and legs == Legs.HOP:
		hop = absf(sin(_phase * 0.6)) * 7.0
	elif running:
		hop = absf(sin(_phase)) * 2.0
	if _state == State.WINDUP and MelezCatalog.PARTS[_head()][2] == Bite.STOMP:
		hop += 14.0 * sin((1.0 - _timer / WINDUP) * PI * 0.5)
	# Doğarken yay gibi esner; ömrünün sonunda titrer.
	var pop := 1.0 + 0.55 * sin(_birth * PI) * (1.0 - _birth)
	var zoom := CastArt.PX * (1.5 if original else 1.0)
	var shake := roundf(sin(life * 60.0)) if life < 1.6 else 0.0
	CastArt.shadow(self, 17.0 * zoom / CastArt.PX, 26.0 * zoom / CastArt.PX)
	var base := Vector2(shake, -hop + 2.0)
	var lean := 0.07 * sin(_phase * 0.8) if running else 0.03 * sin(_phase + life * 4.0)
	draw_set_transform(base, lean, Vector2(_facing, 1.0) * Vector2(2.0 - pop, pop))
	var insect := bottom.begins_with("roach_")
	if not insect and legs != Legs.ROLL:
		_draw_feet(running, zoom)
	if original:
		for i in 8:
			var ray := Vector2.from_angle(i * TAU / 8 + life * 1.4)
			draw_line(ray * 22.0, ray * (34.0 + 3.0 * sin(life * 9.0 + i)), Color(RetroUI.ACCENT_AMBER, 0.8), 3.0)
	var step := int(_phase * 0.7) % 4 if running and insect else 0
	MelezCatalog.stamp(self, bottom, step, false, zoom)
	var y := 0.0
	for i in heads.size():
		var extent := MelezCatalog.region(heads[i], 0, true).size * zoom
		var jaw := _open * (0.95 if i == _turn % heads.size() else 0.25) + 0.05 * absf(sin(life * 5.0 + i))
		# Çenenin içi: kapak kalkınca görünen kırmızılık.
		if jaw > 0.12:
			var back := Vector2(-extent.x * 0.36, y)
			draw_colored_polygon(PackedVector2Array([back, back + Vector2(extent.x * 0.78, 0), back + Vector2(extent.x * 0.72, 0).rotated(-jaw)]), Color("8c1f2b"))
		draw_set_transform(base + Vector2(-extent.x * 0.4 * _facing, y).rotated(lean) * pop, lean - jaw * _facing, Vector2(_facing, 1.0) * Vector2(2.0 - pop, pop))
		_draw_lid(heads[i], extent, zoom)
		draw_set_transform(base, lean, Vector2(_facing, 1.0) * Vector2(2.0 - pop, pop))
		y -= extent.y - 5.0
	draw_set_transform(Vector2.ZERO)
	var share := clampf(life / max_life, 0.0, 1.0)
	draw_rect(Rect2(-11, 21, 22, 4), RetroUI.INK_BLACK)
	draw_rect(Rect2(-10, 22, 20.0 * share, 2), RetroUI.ACCENT_AMBER if original else (RetroUI.ACCENT_GREEN if share > 0.3 else RetroUI.ACCENT_RED))


# Üst yarı, arka köşesindeki menteşeden döner: köşe (0,0) kalsın diye yana kaydırılır.
func _draw_lid(id: String, extent: Vector2, zoom: float) -> void:
	var part := MelezCatalog.region(id, 3 if _state == State.WINDUP and CastArt.grid(id).x >= 4 else 0, true)
	draw_texture_rect_region(CastArt.sheet(id), Rect2(Vector2(-extent.x * 0.1, -extent.y), part.size * zoom), part)
	var line := PackedVector2Array()
	for i in 9:
		line.append(Vector2(-extent.x * 0.1 + extent.x * i / 8.0, 1.2 if i % 2 == 0 else -1.2))
	draw_polyline(line, RetroUI.INK_BLACK, 3.4)
	draw_polyline(line, RetroUI.STICKER, 1.8)


# Ayağı olmayan alt yarılara çöp bacak ve kocaman ayakkabı takılır.
func _draw_feet(running: bool, zoom: float) -> void:
	var low := MelezCatalog.region(bottom, 0, false).size.y * zoom
	for side: float in [-1.0, 1.0]:
		var swing := sin(_phase + (PI if side > 0.0 else 0.0)) * 5.0 if running else 0.0
		var hip := Vector2(side * 6.0, low - 5.0)
		var foot := Vector2(side * 7.0 + swing, low + 5.0 - maxf(0.0, swing) * 0.5)
		draw_line(hip, foot, RetroUI.INK_BLACK, 4.0)
		draw_line(hip, foot, Color("ffc59a"), 2.0)
		draw_rect(Rect2(foot + Vector2(-3, -2), Vector2(9, 5)), RetroUI.INK_BLACK)
		draw_rect(Rect2(foot + Vector2(-2, -1), Vector2(7, 3)), RetroUI.ACCENT_RED)
