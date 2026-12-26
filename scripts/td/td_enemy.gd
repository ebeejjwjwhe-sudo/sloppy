class_name TdEnemy
extends Node2D
## Kuleye yürüyen slop. Dibine varınca birbirinin omzuna çıkar ve hizasındaki katı kemirir. Hareketini TdGame.tick() sürer.

const Trait := TdEnemyData.Trait
enum Mode { WALK, PILE, THROWN, ROLL }
## Boss'un yapacağı şeyi haber verdiği süre.
const CAST := 0.9
## Sersemlik geçince bu kadar bağışık kalır, yoksa kule düşmanı sonsuza dek dondururdu.
const STUN_REST := 1.1
const BITE_WAIT := 0.85
const CLIMB_SPEED := 95.0
const POWERS := {"makarna": "sleep", "karides": "cards", "kup": "swap", "vayb": "call"}
## Öfkelenince her iki hamleden biri budur.
const TRICKS := {"makarna": "yut", "karides": "yayin", "kup": "ters", "vayb": "cokus"}
const RHYTHM := {"yut": 8.0, "yayin": 7.0, "ters": 7.0, "cokus": 8.0, "sleep": 7.0, "cards": 6.5, "swap": 6.0, "call": 7.5}

var data: TdEnemyData
var hp := 1.0
var max_hp := 1.0
var alive := true
var mode := Mode.WALK
var sent_back := false
## Hangi yandan geldi: -1 sol, 1 sağ.
var side := 1
var push := Vector2.ZERO
var slow_left := 0.0
var slow_share := 0.0
var stun_left := 0.0
## Element süreleri oyun saniyesi, nişan süresi gerçek saniyedir.
var soaked := 0.0
var burning := 0.0
var corroded := 0.0
var chilled := 0.0
var shocked := 0.0
var charging := 0.0
var ranged_rest := 0.0
var reflected := false
## Alevin saniyelik hasarı, sıradaki yanma vuruşu ve iki tepkime arası (TdSpells).
var burn_power := 0.0
var burn_beat := 0.5
var react_rest := 0.0
## Filtrenin kalan vuruş hakkı.
var shield := 0
var rage := false
## Ana Model'in çağırdığı küçük Boss: huyu yoktur, turu bitirmez.
var errand := false
## Omuzdaki sırası ve durması gereken yer (TdGame dağıtır).
var row := 0
var perch := Vector2.ZERO

var _grip := 1.0
var _clock := randf() * TAU
var _hurt := 0.0
var _timer := 4.0
var _bite := 0.4
var _lunge := 0.0
var _stun_rest := 0.0
## Övülen slop hemen yeniden övülmez.
var _praised := 0.0
var _casting := 0.0
var _guarded := false
var _turn := 0
var _summons := 0
var _lane := randf_range(-3.0, 3.0)


func setup(from: TdEnemyData, from_side: int, toughness: float, at: Vector2) -> void:
	data = from
	side = from_side
	max_hp = data.hp * toughness
	hp = max_hp
	shield = int(data.power) if data.quirk == Trait.SHIELD else 0
	if data.id == "ayna":
		shield = 1
	position = at
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 7 if is_flying() else (3 if is_boss() else 5)


func is_boss() -> bool:
	return data.quirk == Trait.BOSS


func is_flying() -> bool:
	return data.quirk == Trait.FLY


func is_ranged() -> bool:
	return data.id in ["havan", "buyucu", "ayna"]


## Ayak hizası: gövdenin yarısı.
func half() -> float:
	return CastArt.cell(data.sheet).y * CastArt.PX * zoom() * 0.5


func zoom() -> float:
	return data.zoom * (0.6 if errand else 1.0)


## Kuleye uzaklık; kat en yakınına vurur.
func remaining() -> float:
	return absf(position.x - TdGame.CENTER) + (0.0 if mode == Mode.PILE else 30.0)


func contact() -> float:
	return 27.0 + data.radius * zoom() * 0.8


func tick(delta: float, game: TdGame) -> void:
	_clock += delta
	_hurt = maxf(0.0, _hurt - delta)
	_lunge = maxf(0.0, _lunge - delta * 5.0)
	slow_left = maxf(0.0, slow_left - delta)
	stun_left = maxf(0.0, stun_left - delta)
	soaked = maxf(0.0, soaked - delta)
	burning = maxf(0.0, burning - delta)
	corroded = maxf(0.0, corroded - delta)
	chilled = maxf(0.0, chilled - delta)
	shocked = maxf(0.0, shocked - delta)
	_stun_rest = maxf(0.0, _stun_rest - delta)
	_praised = maxf(0.0, _praised - delta)
	_grip = minf(1.0, _grip + 0.13 * delta)
	if mode == Mode.ROLL:
		return
	var angry := game.is_late()
	if angry:
		stun_left = 0.0
		slow_left = 0.0
	if is_flying():
		_fly(delta, game, angry)
	else:
		_walk(delta, game, angry)
	if data.quirk == Trait.HEAL and not angry:
		_heal(delta, game)
	elif is_boss() and not errand:
		_scheme(delta, game)


func _pace(game: TdGame, angry: bool) -> float:
	var pace := data.speed * game.walk_pace() * (1.25 if rage else 1.0) * (1.5 if angry else 1.0)
	if slow_left > 0.0:
		pace *= 1.0 - slow_share * (0.5 if is_boss() or data.id == "termos" else 1.0)
	if charging > 0.0:
		pace *= 0.25
	return pace


func _walk(delta: float, game: TdGame, angry: bool) -> void:
	var floor_y := TdGame.GROUND - half() + _lane
	if mode == Mode.THROWN:
		position += push * delta
		push.x *= exp(-2.2 * delta)
		push.y += 900.0 * delta
		position.x = clampf(position.x, -30.0, 670.0)
		if position.y >= floor_y and push.y > 0.0:
			position.y = floor_y
			mode = Mode.WALK
		return
	if stun_left > 0.0 or _casting > 0.0:
		return
	if mode == Mode.PILE:
		position = position.move_toward(perch, CLIMB_SPEED * delta * (1.0 - (slow_share * 0.5 if slow_left > 0.0 else 0.0)))
		if position.distance_to(perch) > 3.0:
			return
		_bite -= delta * (0.5 if slow_left > 0.0 else 1.0)
		if _bite <= 0.0:
			_bite = BITE_WAIT
			_lunge = 1.0
			game.bite(self)
		return
	if game.barricade.stops(self, delta):
		return
	var goal := TdGame.CENTER + side * contact()
	position.x = move_toward(position.x, goal, _pace(game, angry) * delta)
	position.y = move_toward(position.y, floor_y, 160.0 * delta)
	if absf(position.x - goal) < 1.0:
		game.join_pile(self)


# Timsah tepedeki Disket'e dalar: tek ısırık, sonra patlar.
func _fly(delta: float, game: TdGame, angry: bool) -> void:
	if push != Vector2.ZERO:
		position += push * delta
		push = push.move_toward(Vector2.ZERO, 420.0 * delta)
		return
	if stun_left > 0.0:
		return
	var goal := game.top_point()
	position = position.move_toward(goal, _pace(game, angry) * delta)
	if position.distance_to(goal) < 10.0:
		game.crash(self)


# Yalaka Asistan yakındakileri över, övülen iyileşir.
func _heal(delta: float, game: TdGame) -> void:
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = 1.6
	for foe in game.enemies:
		if foe != self and foe.alive and foe._praised <= 0.0 and foe.hp < foe.max_hp and foe.position.distance_to(position) < 62.0:
			foe.hp = minf(foe.max_hp, foe.hp + foe.max_hp * data.power * (0.3 if foe.is_boss() else 2.0))
			foe._praised = 1.5
			game.puff(foe.position + Vector2(0, -14), "+", RetroUI.ACCENT_GREEN)


func _scheme(delta: float, game: TdGame) -> void:
	if not rage and hp < max_hp * 0.5:
		rage = true
		_timer = 1.0
		_turn = 0
		game.on_boss_rage(self)
	if data.id == "ana_model" and _summons < 3 and hp < max_hp * (0.75 - 0.25 * _summons):
		_summons += 1
		game.summon_ghost(self, _summons)
	if stun_left > 0.0:
		return
	if _casting > 0.0:
		# Hızlandırılmış turda da İADE için aynı tepki süresi.
		_casting -= delta / game.speed
		if _casting <= 0.0:
			game.boss_cast(self, _power())
			_turn += 1
			_guarded = false
		return
	_timer -= delta
	if _timer <= 0.0 and absf(position.x - TdGame.CENTER) < 290.0:
		_casting = CAST
		_timer = RHYTHM[_power()] * (0.65 if rage else 1.0)
		game.on_boss_cast(self)


## İade edilen hamleden sonra bir kez korunur. İki özel saldırı arka arkaya kesilemez.
func counter_window() -> float:
	return _casting / CAST if alive and is_boss() and not errand and not _guarded else 0.0


func interrupt() -> void:
	if counter_window() > 0.0:
		_casting = 0.0
		_guarded = true
		_turn += 1


func _power() -> String:
	if data.id == "ana_model":
		return ["cards", "yut", "sleep", "ters", "call", "yayin", "swap", "cokus"][_turn % 8] if rage else ["cards", "sleep", "call", "swap"][_turn % 4]
	return TRICKS[data.id] if rage and _turn % 2 == 0 else POWERS[data.id]


## Kuleden uzağa fırlatır. Art arda itilen düşman ayağını sağlam basar.
func shove(strength: float) -> void:
	if mode == Mode.ROLL:
		return
	var force := strength * (1.0 - data.weight) * _grip
	_grip = maxf(0.15, _grip * 0.8)
	if force < 6.0:
		return
	if is_flying():
		push = Vector2(signf(position.x - TdGame.CENTER + 0.01) * force * 4.0, -20.0)
		return
	mode = Mode.THROWN
	push = Vector2(side * force * 4.2, -110.0 - force * 1.2)


func stun(seconds: float) -> void:
	if _stun_rest > 0.0:
		return
	stun_left = seconds * (1.0 - data.weight)
	_stun_rest = stun_left + STUN_REST


func slow(share: float, seconds: float) -> void:
	slow_share = maxf(share, slow_share if slow_left > 0.0 else 0.0)
	slow_left = maxf(slow_left, seconds)


func hurt(amount: float) -> void:
	if amount == 0.0 and data.id == "ayna" and shield == 0:
		reflected = true
	hp = maxf(0.0, hp - amount)
	_hurt = 0.12


# ---------------------------------------------------------------- çizim

func _process(_delta: float) -> void:
	queue_redraw()


func _frame(beat: float) -> int:
	if is_boss():
		if stun_left > 0.0:
			return 3
		if _hurt > 0.05:
			return 2
		if _casting > 0.0:
			return 5
		return 4 if rage else (1 if fmod(_clock, 3.0) < 0.15 else 0)
	if _hurt > 0.04 or stun_left > 0.0 or mode == Mode.THROWN or mode == Mode.ROLL:
		return 6
	return 0 if mode == Mode.PILE and _lunge <= 0.0 else int(beat * 1.5) % 6


func _draw() -> void:
	var size := CastArt.PX * zoom()
	var extent := CastArt.cell(data.sheet) * size
	var beat := _clock * (4.0 + data.speed * 0.07)
	if mode == Mode.WALK and not is_flying():
		CastArt.shadow(self, extent.y * 0.5, extent.x * 0.6)
	var squash := Vector2(1.12, 0.88) if _hurt > 0.05 else Vector2.ONE
	if _casting > 0.0:
		squash = Vector2.ONE * (1.0 + 0.12 * sin(_casting * 30.0))
	elif is_boss():
		squash += Vector2(0.02, -0.03) * sin(_clock * 6.0)
	# Yandan görünenler kuleye bakar.
	if data.id in ["kopekbaligi", "kamyon", "timsah", "havan", "kaynakci"] and side > 0:
		squash.x = -squash.x
	var lean := Vector2(-side * 6.0 * sin(_lunge * PI), 0)
	var sway := 0.03 * sin(beat * PI * 0.5) if not is_boss() else 0.03 * sin(_clock * 4.0)
	if mode == Mode.THROWN:
		sway = _clock * 9.0 * side
	elif mode == Mode.ROLL:
		sway = _clock * 24.0 * side
	draw_set_transform(Vector2(0, 2.0 * sin(_clock * 5.0)) if is_flying() else lean, sway, squash)
	var tint := Color.WHITE
	if _hurt > 0.07:
		tint = Color(1.9, 1.9, 1.9)
	elif slow_left > 0.0:
		tint = Color("b5dcff")
	elif rage:
		tint = Color(1.15, 0.92, 0.9)
	CastArt.stamp(self, data.sheet, _frame(beat), 0, size, tint)
	draw_set_transform(Vector2.ZERO)
	if shield > 0:
		draw_arc(Vector2.ZERO, extent.y * 0.55, 0, TAU, 24, Color(0.45, 0.8, 1.0, 0.35 + 0.1 * shield), 2.0)
	if stun_left > 0.0:
		for i in 3:
			draw_circle(Vector2(0, -extent.y * 0.5 - 2) + Vector2.from_angle(_clock * 7.0 + i * TAU / 3) * Vector2(9, 3), 1.6, RetroUI.ACCENT_AMBER)
	if hp < max_hp and (not is_boss() or errand):
		var bar := Rect2(-9, -extent.y * 0.5 - 5, 18, 3)
		draw_rect(bar.grow(1), RetroUI.INK_BLACK)
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * hp / max_hp, 3)), RetroUI.ACCENT_RED)
	if soaked + burning + corroded + chilled + shocked > 0.0:
		_marks(-extent.y * 0.5 - 10.0)


## Küçük siluetler aynı anda etkili elementlerde de birbirini örtmez.
func _marks(y: float) -> void:
	var count := int(soaked > 0) + int(burning > 0) + int(corroded > 0) + int(chilled > 0) + int(shocked > 0)
	var at := Vector2((1 - count) * 3.5, y)
	for i in count:
		draw_circle(at + Vector2(i * 7, 0), 3.6, RetroUI.INK_BLACK)
	if soaked > 0:
		draw_circle(at + Vector2.DOWN, 2, RetroUI.SHIELD_BLUE)
		draw_line(at, at + Vector2(0, -2), RetroUI.SHIELD_BLUE, 2)
		at.x += 7.0
	if burning > 0:
		draw_circle(at, 2.5, RetroUI.ACCENT_RED)
		draw_line(at + Vector2.DOWN, at + Vector2(sin(_clock * 15.0), -2), RetroUI.ACCENT_AMBER, 2)
		at.x += 7.0
	if corroded > 0:
		draw_circle(at + Vector2(-1, 1), 1.6, RetroUI.ACCENT_GREEN)
		draw_circle(at + Vector2(1, -1), 1.1, RetroUI.ACCENT_GREEN)
		at.x += 7.0
	if chilled > 0:
		for i in 3:
			var ray := Vector2.from_angle(i * PI / 3.0) * 2.6
			draw_line(at - ray, at + ray, RetroUI.STICKER, 1.1)
		at.x += 7.0
	if shocked > 0:
		draw_polyline(PackedVector2Array([at + Vector2(1, -2.5), at + Vector2.LEFT, at + Vector2.RIGHT, at + Vector2(-1, 2.5)]), RetroUI.ACCENT_AMBER, 1.5)
