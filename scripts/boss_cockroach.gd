class_name BossCockroach
extends Node2D

const Art := preload("res://scripts/pixel_art.gd")
## Her sürümde aynı böcek yeni bir unvanla döner.
const TITLES := ["THE COCKROACH NOBODY INVITED", "BOCEK CEO: SINERJI SEZONU", "TROYA BOCEGI (IMZALI SURUCU)", "PROMPT KRALI IV. HAMAM", "AGI: ARTIK GERCEKTEN BOCEK"]
const TINTS := [Color("ffffff"), Color("b8d4ff"), Color("9dffb0"), Color("ffb3f2"), Color("ffd77a")]
const BODY := 1.75
const HIT_RADIUS := 42.0
const NAMES := [
	["Cop Toplayici", "Terlik Travmasi", "Mavi Ekran Panigi"],
	["Pazartesi Toplantisi", "KPI Baskisi", "Toplu Isten Cikarma"],
	["Kurulum Sihirbazi", "Yonetici Izni", "Fidye Yazilimi"],
	["Prompt Yazimi", "Halusinasyon", "Baglam Penceresi Doldu"],
	["Hizalama Testi", "Tekillik", "Haftaya Degil BUGUN"],
]
## Her Boss'un her fazdaki saldirilari. Torba gibi karisik cekilir, ayni saldiri ust uste gelmez.
const KITS := [
	[["volley", "stomp"], ["charge", "stomp", "shell", "volley"], ["volley_fast", "stomp", "heat", "charge"]],
	[["columns", "fan"], ["columns", "meeting", "volley_fast"], ["columns", "fan", "heat", "meeting"]],
	[["files", "volley"], ["dash", "files", "barrier", "fan"], ["files", "dash", "volley_fast"]],
	[["beam", "volley"], ["clones", "beam", "fan"], ["beam", "clones", "volley_fast", "rain"]],
	[["safe", "fan", "beam"], ["safe", "cross", "columns", "volley_fast"], ["cross", "safe", "rain", "files", "volley_fast"]],
]
const CAPTIONS := {
	"stomp": "UCAN TERLIK!", "columns": "KPI SUTUNLARI! ARADAN KAC", "meeting": "ACIL TOPLANTI!", "files": "DOSYALARI SIL, KURULMASINLAR!",
	"dash": "SURUCU YUKLENIYOR...", "beam": "PROMPT ISINI!", "clones": "HANGISI GERCEK?", "safe": "YESIL CEMBERE GIR!",
	"cross": "PARALEL DUSUNME!", "rain": "TOKEN YAGMURU!", "heat": "KIRMIZI ORBLARI KIR!", "charge": "HEDEFI KIR!",
}
const PACE := [3.7, 3.4, 3.1]
const WINDUP := 0.45
const Hazard := preload("res://scripts/boss_hazard.gd")
const CENTER := Vector2(320, 180)
const CYAN := Color("5dfaff")
const RED := Color("ff3749")
enum Role { INTRO, THROW, SHELL, CHARGE, BARRIER, HEAT }

class MaterialSlot:
	var item: Node2D
	var home: Vector2
	var role: Role
	var age := 0.0
	var index: int
	var count: int
	var delay: float
	var block := false
	var temporary := false

var max_hp := GameManager.boss_max_hp
var hp := max_hp
var _hat := Node2D.new()
var _squash := 0.0
var _lean := 0.0
var _last_x := 320.0
var _stride := 0.0
var _dying := -1.0
var _boom := 0.0
var _trail: Array[Vector2] = []
var phase := 0
var stun := 0.0
var _crack := 0.0
var _flash := 0.0
var _clock := 0.0
var _intro := 0.0
var _next := 1.6
var _bag: Array = []
var _last_attack := ""
var _moves: Array[Dictionary] = []
var _move := {}
var _shots: Array[Dictionary] = []
var _kick := Vector2.ZERO
var _number_wait := 0.0
var _penalty := 3.2
var _sprite := Sprite2D.new()
var _slots: Array[MaterialSlot] = []
var _wave := -1.0
var _origin := Vector2.ZERO
var _wave_hit := false
var _dash_from := Vector2.ZERO
var _last_state := ""


func _ready() -> void:
	add_to_group(&"cursor_boss")
	add_to_group(&"boss")
	position = Vector2(320, -48)
	z_index = 6
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)
	_sprite.add_child(_hat)
	_hat.draw.connect(_draw_hat)
	GameManager.boss_banner.emit("", title())
	_wings(false)
	for group in [SlopObject.GROUP, CodeBlock.GROUP]:
		for item: Node2D in get_tree().get_nodes_in_group(group):
			if not item.is_queued_for_deletion():
				_hold(item, Role.INTRO)


static func title() -> String:
	return TITLES[mini(GameManager.prestige, TITLES.size() - 1)]


func _tint() -> Color:
	return TINTS[mini(GameManager.prestige, TINTS.size() - 1)]


func hp_ratio() -> float:
	return hp / max_hp


func _exit_tree() -> void:
	_release_all()
	Engine.time_scale = 1.0


func _wings(open: bool) -> void:
	_sprite.texture = Art.texture("res://assets/sprites/roaches/boss_roach%s.png" % ("_wings" if open else ""))
	_sprite.scale = Vector2.ONE * BODY


func _entrance(delta: float) -> void:
	var before := _intro
	_intro = minf(1.8, _intro + delta / maxf(0.01, Engine.time_scale))
	if _intro < 0.5:
		for slot in _slots:
			if is_instance_valid(slot.item):
				slot.item.global_position = slot.home + Vector2(roundf(sin(_intro * 96 + slot.home.x)), -5 * minf(1, _intro * 8))
		return
	if before < 0.5:
		_release_all()
		AudioManager.play_boss_intro()
	position.y = lerpf(-48, CENTER.y, pow(clampf((_intro - 0.66) / 0.54, 0, 1), 2))
	if before < 1.2 and _intro >= 1.2:
		(get_parent() as CockroachSpawner).hitstop(0.08)
		GameManager.request_screen_shake.emit(9, 0.32)
		GameManager.boss_landed.emit()
		_wings(true)
		_squash = 0.55
		for i in 6:
			Art.burst(get_parent(), global_position + Vector2((i - 2.5) * 22, 30), Color("cdbb9a"), true)
		AudioManager.play_boss_cry()
		Art.burst(get_parent(), get_global_mouse_position(), CYAN, true)
		_report()
	_animate(delta)
	if _intro >= 1.8 and GameManager.no_parry_taunt_mode:
		GameManager.boss_banner.emit("", "PARRY ALMADAN MI GELDIN?! CLUELESS!")


func can_take_damage() -> bool:
	return GameManager.boss_active and hp > 0 and _intro >= 1.8 and not is_queued_for_deletion()


func _active(slot: MaterialSlot) -> bool:
	return is_instance_valid(slot.item) and not slot.item.is_queued_for_deletion() and (slot.temporary or slot.item.can_take_damage())


func _has(role: Role) -> bool:
	for slot in _slots:
		if slot.role == role and _active(slot):
			return true
	return false


func _state() -> String:
	if stun > 0:
		return "SERSEMLEDI: VUR! x2.2"
	if _crack > 0:
		return "ZIRH CATLAK: VUR! x1.8"
	if _has(Role.SHELL):
		return "KALKAN"
	if _has(Role.CHARGE):
		return "HEDEFI KIR!"
	return ""


func _kit() -> int:
	return mini(GameManager.prestige, KITS.size() - 1)


func _report() -> void:
	_last_state = _state()
	GameManager.boss_vitals.emit(hp / max_hp, "Faz %d / %s   %s" % [phase + 1, NAMES[_kit()][phase], _last_state], -1)


func take_damage(amount: float, bot := false, electric := false, parry := false, debug := false) -> void:
	if not can_take_damage():
		return
	var factor := 2.2 if stun > 0 else (1.8 if _crack > 0 else 1.0)
	var by_hand := not bot and not parry and not electric
	if by_hand:
		_kick = get_global_mouse_position().direction_to(global_position) * 9.0
		if _has(Role.SHELL):
			factor *= 0.35
			Art.burst(get_parent(), position, CYAN)
			AudioManager.play_electric_zap()
		else:
			AudioManager.play_hit()
	var dealt := amount * (1.0 if debug else factor)
	hp = maxf(0, hp - dealt)
	_squash = maxf(_squash, 0.17 if by_hand else 0.05)
	_number(dealt, by_hand, parry, factor > 1.0)
	if SettingsManager.get_value(&"flash"):
		_flash = 0.075
	if hp <= 0:
		_begin_death()
		return
	var next := 2 if hp <= max_hp * 0.30 else (1 if hp <= max_hp * 0.65 else 0)
	if next != phase:
		_release_all()
		phase = next
		_next = 1.5
		_bag.clear()
		_halt()
		_wings(phase == 2)
		_squash = 0.4
		_popup("FAZ %d: %s" % [phase + 1, NAMES[_kit()][phase]])
		(get_parent() as CockroachSpawner).summon(2 + GameManager.prestige)
		AudioManager.play_boss_phase()
	_report()


func reflected(finisher: bool) -> void:
	if not can_take_damage():
		return
	for slot in _slots.duplicate():
		if slot.role == Role.SHELL:
			_release(slot)
	# Parry artik asil hasar degil, elle vurmak icin pencere acar.
	take_damage(max_hp * (0.04 if finisher else 0.022) * (1.0 + GameManager.stat("parry_power")), false, false, true)
	if hp <= 0:
		return
	if finisher:
		_stagger(3.0)
	else:
		_crack = 3.5
	_report()


func _stagger(seconds: float) -> void:
	stun = seconds
	_halt()
	AudioManager.play_boss_stun()
	GameManager.request_screen_shake.emit(5, 0.22)
	Art.burst(get_parent(), position, Color.GOLD, true)


func _hold(item: Node2D, role: Role, index := 0, count := 1) -> MaterialSlot:
	var slot := MaterialSlot.new()
	slot.item = item
	slot.role = role
	slot.index = index
	slot.count = count
	slot.home = item.global_position
	slot.temporary = not (item is CodeBlock or item is SlopObject)
	if item is SlopObject or item is CodeBlock:
		item.boss_held = true
	_slots.append(slot)
	return slot


func _release(slot: MaterialSlot, consume := false) -> void:
	_slots.erase(slot)
	var item := slot.item
	if not is_instance_valid(item) or item.is_queued_for_deletion():
		return
	if slot.temporary:
		item.queue_free()
		return
	item.boss_held = false
	item.modulate = Color.WHITE
	item.global_position = slot.home
	if consume:
		item.consume_material()


func _release_all() -> void:
	for slot in _slots.duplicate():
		_release(slot)
	GameManager.barrier_slow = false


func _pool(group: StringName, fresh := false) -> Array[Node2D]:
	var pool: Array[Node2D] = []
	for item: Node2D in get_tree().get_nodes_in_group(group):
		if item.boss_held or not item.can_take_damage():
			continue
		if fresh and ((item is CodeBlock and item.hp < item.max_hp) or (item is SlopObject and item.current_hp < item.max_hp)):
			continue
		pool.append(item)
	pool.sort_custom(func(a: Node2D, b: Node2D) -> bool:
		return global_position.distance_squared_to(a.global_position) < global_position.distance_squared_to(b.global_position))
	return pool


func _formation(role: Role) -> void:
	var pool := _pool(CodeBlock.GROUP, role == Role.HEAT)
	pool.append_array(_pool(SlopObject.GROUP, role == Role.HEAT))
	var count := mini(pool.size(), 2 if role == Role.SHELL else (4 if role == Role.BARRIER else 3))
	for i in count:
		_hold(pool[i], role, i, count)


func _volley(dual: bool) -> void:
	var pool := _pool(SlopObject.GROUP)
	var count := 3 if dual else clampi(pool.size(), 2, 3)
	var block: Node2D
	if dual:
		var blocks := _pool(CodeBlock.GROUP)
		if not blocks.is_empty():
			block = blocks.pop_front()
		pool.append_array(blocks)
		pool.sort_custom(func(a: Node2D, b: Node2D) -> bool: return a.global_position.x < b.global_position.x)
	for i in count:
		var item: Node2D
		if dual and i == 2 and block != null:
			item = block
		elif not pool.is_empty():
			item = pool.pop_back() if dual and i == 1 else pool.pop_front()
		else:
			item = Node2D.new()
			add_child(item)
			item.global_position = global_position + Vector2.from_angle(PI * (i + 0.1)) * 76
		var slot := _hold(item, Role.THROW, i, count)
		slot.block = dual and i == 2
		slot.delay = 0.62 + ([0.0, 0.35, 1.0][i] if dual else i * 0.28)


func _charge() -> void:
	var orbs := _pool(SlopObject.GROUP)
	var best := -1
	var target: Node2D
	for candidate in orbs:
		var density := 0
		for other in orbs:
			if candidate.global_position.distance_squared_to(other.global_position) < 90 * 90:
				density += 1
		if density > best:
			best = density
			target = candidate
	if target != null:
		_dash_from = global_position
		_hold(target, Role.CHARGE)


func near_barrier(point: Vector2) -> bool:
	for slot in _slots:
		if slot.role == Role.BARRIER and _active(slot):
			var d := (point - slot.item.global_position).abs()
			if d.x <= 24 and d.y <= 28:
				return true
	return false


func strike_material(point: Vector2) -> bool:
	for slot in _slots:
		if slot.role != Role.INTRO and not slot.temporary and _active(slot) and slot.item.try_strike(point):
			return true
	return false


func parry_wave(point: Vector2, radius: float) -> bool:
	if _wave < 0 or _wave_hit or absf(point.distance_to(_origin) - _wave) > radius:
		return false
	_wave = -1
	Art.burst(get_parent(), point, CYAN, true)
	return true


func _fire(start: Vector2, fast: bool, block: bool) -> void:
	var shot := RaidProjectile.new()
	get_parent().add_child(shot)
	shot.launch_boss(self, start, fast, block)
	_squash = maxf(_squash, 0.22)
	AudioManager.play_electric_zap()


func _tick_slot(slot: MaterialSlot, delta: float) -> void:
	if not _active(slot):
		if slot.role == Role.CHARGE:
			_stagger(2.5)
		_release(slot)
		return
	slot.age += delta
	var item := slot.item
	var t := slot.age
	var offset := slot.index - (slot.count - 1) * 0.5
	match slot.role:
		Role.THROW:
			var side: float = [-1.0, 1.0, 0.0][slot.index]
			var muzzle := global_position + Vector2(side * (82 if phase == 2 else 62), 20)
			item.global_position = slot.home.lerp(muzzle, smoothstep(0, 0.6, t))
			item.modulate = Color("cd69ff") if slot.index % 2 == 0 else Color("afff46")
			if t >= slot.delay:
				_fire(muzzle, phase == 2, slot.block)
				_release(slot, true)
		Role.SHELL:
			var orbit := Vector2.from_angle(_clock * 2.2 + PI * slot.index) * 76
			item.global_position = slot.home.lerp(global_position + orbit, smoothstep(0, 0.35, t))
			if t >= 6.5:
				_release(slot)
		Role.CHARGE:
			global_position = _dash_from.lerp(slot.home + Vector2.UP * 22, smoothstep(0, 0.22, t))
			if t >= 1.52:
				_origin = slot.home
				_wave = 0.0
				_wave_hit = false
				_release(slot)
				AudioManager.play_boss_phase()
		Role.BARRIER:
			item.global_position = slot.home.lerp(CENTER + Vector2(offset * 48, 0), smoothstep(0, 0.35, t))
			if t >= 6.5:
				_release(slot)
		Role.HEAT:
			item.modulate = Color(2, 0.25, 0.25)
			if t >= 3:
				Art.burst(get_parent(), item.global_position, RED, true)
				_release(slot, true)
				GameManager.screen_bitten.emit()
				GameManager.take_player_damage(GameManager.max_hp * 0.15)


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active() or not GameManager.boss_active:
		return
	queue_redraw()
	if _dying >= 0.0:
		_die(delta)
		return
	if _intro < 1.8:
		_entrance(delta)
		return
	_clock += delta
	_flash = maxf(0, _flash - delta)
	_crack = maxf(0, _crack - delta)
	_number_wait = maxf(0, _number_wait - delta)
	stun = maxf(0, stun - delta)
	_animate(delta)
	for slot in _slots.duplicate():
		_tick_slot(slot, delta)
		if not GameManager.boss_active:
			return
	GameManager.barrier_slow = near_barrier(get_global_mouse_position())
	if _wave >= 0:
		_wave += 190 * delta
		if not _wave_hit and _wave >= _origin.distance_to(BaseZone.CONTACT.get_center()):
			_wave_hit = true
			GameManager.screen_bitten.emit()
			GameManager.take_player_damage(GameManager.max_hp * 0.12)
			if not GameManager.boss_active:
				return
		if _wave > 740:
			_wave = -1
	if stun <= 0:
		_tick_attacks(delta)
	if _last_state != _state():
		_report()


# Hareketli saldirilari yarida keser.
func _halt() -> void:
	_moves.clear()
	_move = {}
	_shots.clear()


# Hasar sayisi: elle vurus buyuk, bot vuruslari kucuk ve seyrek.
func _number(amount: float, by_hand: bool, parry: bool, hot: bool) -> void:
	if not by_hand and not parry:
		if _number_wait > 0.0:
			return
		_number_wait = 0.18
	var label := Label.new()
	label.text = "-%d" % ceili(amount)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", 26 if parry else ((22 if hot else 17) if by_hand else 10))
	label.add_theme_constant_override("outline_size", 5)
	label.modulate = CYAN if parry else ((Color("ffd43b") if hot else Color.WHITE) if by_hand else Color("8fd8ff"))
	label.z_index = 9
	get_parent().add_child(label)
	label.position = position + Vector2(randf_range(-46, 26), randf_range(-66, -40))
	var tween := label.create_tween()
	tween.tween_property(label, "position:y", label.position.y - (30 if by_hand else 16), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.2).set_delay(0.35)
	tween.tween_callback(label.queue_free)
	if by_hand:
		GameManager.request_screen_shake.emit(3.4 if hot else 2.0, 0.1)
		Art.burst(get_parent(), get_global_mouse_position(), Color("ffd43b") if hot else Color("d08a55"), hot, 7)


func _popup(message: String) -> void:
	GameManager.boss_banner.emit("", message)


## Nefes alma, yürürken yana yatma, her darbede yaylanma ve şarjda iz.
func _animate(delta: float) -> void:
	var speed := (position.x - _last_x) / maxf(delta, 0.001)
	_last_x = position.x
	_lean = lerpf(_lean, clampf(speed / 420.0, -0.3, 0.3), minf(1.0, delta * 7.0))
	_stride += delta * (4.0 + minf(absf(speed), 300.0) * 0.07)
	_squash = move_toward(_squash, 0.0, delta * 1.5)
	var bounce := _squash * cos(_squash * 26.0)
	# Saldiridan hemen once geriler: ne geldigini goremesen de geldigini gorursun.
	var gather := clampf(1.0 - _next / WINDUP, 0.0, 1.0) if stun <= 0 and _move.is_empty() else 0.0
	_kick = _kick.lerp(Vector2.ZERO, minf(1.0, delta * 14.0))
	var breath := 0.035 * sin(_clock * 4.2) + 0.2 * gather
	_sprite.scale = Vector2(1.0 + bounce + breath, 1.0 - bounce - breath) * BODY
	_sprite.position = _kick + Vector2(randf_range(-2, 2) if _flash > 0 or gather > 0.0 else 0.0, -absf(sin(_stride)) * 3.0)
	if stun > 0:
		_sprite.rotation = lerp_angle(_sprite.rotation, PI + 0.12 * sin(_clock * 22), minf(1.0, delta * 12))
	else:
		_sprite.rotation = lerp_angle(_sprite.rotation, _lean + 0.04 * sin(_clock * 5), minf(1.0, delta * 14))
	var rage := 1.0 + (0.35 * (0.5 + 0.5 * sin(_clock * 11)) if phase == 2 else 0.0)
	_sprite.modulate = Color(4, 4, 4) if _flash > 0 else (Color("ffba63") if _crack > 0 else _tint() * Color(rage + 0.8 * gather, 1.0 + 0.3 * gather, 1))
	_hat.queue_redraw()
	if _has(Role.CHARGE) and stun <= 0:
		_trail.append(global_position)
	if _trail.size() > 6 or (not _has(Role.CHARGE) and not _trail.is_empty()):
		_trail.pop_front()


func _begin_death() -> void:
	_release_all()
	_dying = 0.0
	_wave = -1.0
	GameManager.boss_dying = true
	AudioManager.play_boss_stun()
	GameManager.boss_vitals.emit(0.0, "YANIT VERMIYOR", -1)
	_popup("BU PROGRAM YANIT VERMIYOR...")
	for shot in get_tree().get_nodes_in_group(&"raid_bullets"):
		shot.queue_free()


func _die(delta: float) -> void:
	_dying += delta
	_boom -= delta
	_stride += delta * 26.0
	var t := clampf(_dying / 1.7, 0.0, 1.0)
	_sprite.position = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * (2.0 + 9.0 * t)
	_sprite.rotation += delta * (1.0 + 14.0 * t * t)
	_sprite.scale = Vector2.ONE * BODY * (1.0 + 0.5 * t * absf(sin(_dying * 18)))
	_sprite.modulate = _tint().lerp(Color(5, 5, 5), t)
	if _boom <= 0.0:
		_boom = 0.2 - 0.12 * t
		Art.burst(get_parent(), global_position + Vector2(randf_range(-52, 52), randf_range(-40, 40)), [Color.GOLD, RED, CYAN].pick_random(), true)
		GameManager.request_screen_shake.emit(3.0 + 6.0 * t, 0.14)
	if t < 1.0:
		return
	for i in 14:
		Art.burst(get_parent().get_parent(), global_position + Vector2.from_angle(i * TAU / 14) * (24 + 14 * (i % 3)), [Color.GOLD, Color.WHITE, RED][i % 3], true)
	(get_parent() as CockroachSpawner).shockwave(position, 330, Color.WHITE, 0.6)
	GameManager.request_screen_shake.emit(16, 0.7)
	GameManager.defeat_boss()


func _draw_legs() -> void:
	var ink := Color("0e0e14")
	var shell := Color("8a4a2a") * _tint()
	for side: int in [-1, 1]:
		for i in 3:
			var swing := sin(_stride * 2.0 + i * 2.1 + (PI if side > 0 else 0.0))
			var hip := Vector2(side * 20, -12 + i * 14).rotated(_sprite.rotation) + _sprite.position
			var foot := Vector2(side * (52 + 5 * swing), -20 + i * 26 + 7 * swing)
			if stun > 0 or _dying >= 0.0:
				foot = hip + Vector2(side * 28, -20 + 14 * swing)
			var knee := hip.lerp(foot, 0.5) + Vector2(side * 4, -13 - 4 * swing)
			var leg := PackedVector2Array([hip, knee, foot])
			draw_polyline(leg, ink, 8)
			draw_polyline(leg, shell, 4)
		var tip := Vector2(side * (24 + 6 * sin(_clock * 3 + side)), -66 + 4 * cos(_clock * 4)).rotated(_sprite.rotation * 0.5)
		var feeler := PackedVector2Array([Vector2(side * 7, -32), Vector2(side * 14, -54), tip])
		draw_polyline(feeler, ink, 5)
		draw_polyline(feeler, shell, 2)


# Unvana göre aksesuar. Sprite'ın çocuğu olduğu için onunla birlikte döner.
func _draw_hat() -> void:
	var ink := Color("0e0e14")
	match mini(GameManager.prestige, 4):
		0:
			_hat.draw_rect(Rect2(-10, -27, 20, 7), ink)
			for i in 3:
				_hat.draw_colored_polygon(PackedVector2Array([Vector2(-9 + i * 6, -22), Vector2(-6 + i * 6, -30), Vector2(-3 + i * 6, -22)]), Color("f4b41b"))
		1:
			_hat.draw_rect(Rect2(-11, -15, 9, 5), ink)
			_hat.draw_rect(Rect2(2, -15, 9, 5), ink)
			_hat.draw_line(Vector2(-2, -13), Vector2(2, -13), ink, 2)
			_hat.draw_colored_polygon(PackedVector2Array([Vector2(-3, -5), Vector2(3, -5), Vector2(5, 12), Vector2(0, 17), Vector2(-5, 12)]), Color("e63946"))
		2:
			_hat.draw_rect(Rect2(-9, -4, 18, 14), ink)
			_hat.draw_rect(Rect2(-8, -3, 16, 12), Color("efece2"))
			_hat.draw_string(ThemeDB.fallback_font, Vector2(-8, 3), "GUVENLI", HORIZONTAL_ALIGNMENT_CENTER, 16, 4, Color("1c7a2c"))
			_hat.draw_polyline(PackedVector2Array([Vector2(-3, 5), Vector2(0, 8), Vector2(5, 3)]), Color("1c7a2c"), 1.5)
		3:
			_hat.draw_colored_polygon(PackedVector2Array([Vector2(-15, -19), Vector2(15, -19), Vector2(3, -42), Vector2(-4, -36)]), Color("5b2fb8"))
			for i in 4:
				_hat.draw_circle(Vector2(-7 + i * 5, -22 - (i % 2) * 7), 1.5, Color.GOLD)
		_:
			_hat.draw_arc(Vector2(0, -30), 11, 0, TAU, 24, Color.GOLD, 3)
			for i in 8:
				var ray := Vector2.from_angle(_clock * 1.5 + i * TAU / 8)
				_hat.draw_line(ray * 34, ray * (40 + 3 * sin(_clock * 8 + i)), Color("ffd77a"), 2)


func _tick_attacks(delta: float) -> void:
	for shot in _shots.duplicate():
		shot.wait -= delta
		if shot.wait <= 0.0:
			_shots.erase(shot)
			_fire(global_position + shot.offset, shot.fast, shot.block)
	if not _has(Role.CHARGE) and not _tick_moves(delta):
		var goal := Vector2(320 + sin(_clock * 0.85) * 116, 120 + cos(_clock * 1.6) * 24)
		position = position.move_toward(goal, 104 * delta)
	if GameManager.no_parry_taunt_mode:
		_penalty -= delta
		if _penalty <= 0:
			_penalty = 7.5
			for i in 3:
				_fire(global_position + Vector2((i - 1) * 54, -i * 24), false, false)
	if not _moves.is_empty() or not _move.is_empty() or _has(Role.CHARGE):
		return
	_next -= delta * (1.0 + 0.05 * GameManager.prestige)
	if _next > 0.0:
		return
	_next = PACE[phase]
	if _bag.is_empty():
		_bag = KITS[_kit()][phase].duplicate()
		_bag.shuffle()
		if _bag.back() == _last_attack:
			_bag.reverse()
	_last_attack = _bag.pop_back()
	if CAPTIONS.has(_last_attack):
		_popup(CAPTIONS[_last_attack])
	_attack(_last_attack)


## Sirayla oynatilan sicrama ve atilmalar. true: bu karede konumu bu belirledi.
func _tick_moves(delta: float) -> bool:
	if _move.is_empty():
		if _moves.is_empty():
			return false
		_move = _moves.pop_front()
		_move.from = position
		_move.age = 0.0
		if _move.has("slam"):
			_move.to = _cursor(Rect2(70, 84, 500, 176))
			_hazard(Hazard.Kind.BLAST, _move.to, 0.0).warn = _move.time
	_move.age += delta
	var t := clampf(_move.age / _move.time, 0.0, 1.0)
	position = (_move.from as Vector2).lerp(_move.to, smoothstep(0, 1, t)) + Vector2.UP * sin(PI * t) * float(_move.get("arc", 0.0))
	if t >= 1.0:
		if _move.has("slam"):
			_squash = 0.5
			(get_parent() as CockroachSpawner).shockwave(position, 80, Color("ffcf8a"), 0.3)
		_move = {}
	return true


func _cursor(bounds: Rect2) -> Vector2:
	return get_global_mouse_position().clamp(bounds.position, bounds.end)


func _hazard(kind: Hazard.Kind, point: Vector2, delay := 0.0) -> BossHazard:
	var hazard := BossHazard.new()
	hazard.setup(kind, self, point, delay)
	get_parent().add_child(hazard)
	return hazard


func _beam(offset: float, spin: float, seconds: float) -> void:
	var ray := _hazard(Hazard.Kind.BEAM, position)
	ray.angle = global_position.angle_to_point(get_global_mouse_position()) + offset
	ray.spin = spin
	ray.warn = 1.05
	ray.live = seconds
	ray.hurt = 0.07


func _attack(id: String) -> void:
	var aim := _cursor(Rect2(50, 80, 540, 220))
	match id:
		"volley":
			_volley(false)
		"volley_fast":
			_volley(true)
		"charge":
			_charge()
		"shell":
			_formation(Role.SHELL)
		"barrier":
			_formation(Role.BARRIER)
		"heat":
			_formation(Role.HEAT)
		"stomp":
			for i in 2 + phase:
				_moves.append({"slam": true, "time": 0.95 - 0.1 * phase, "arc": 74.0})
		"fan":
			for i in 5:
				_shots.append({"wait": 0.16 * i, "offset": Vector2((i - 2) * 46, 6 + 12 * absf(i - 2)), "fast": phase == 2, "block": i == 4 and phase > 0})
		"columns":
			var step := 128.0 * (-1.0 if randf() < 0.5 else 1.0)
			for i in 4 + phase:
				_hazard(Hazard.Kind.COLUMN, Vector2(aim.x if i == 0 else wrapf(aim.x + step * i, 40.0, 600.0), 200), 0.3 * i)
		"meeting":
			(get_parent() as CockroachSpawner).summon(3 + phase)
			_formation(Role.SHELL)
		"files":
			var lane := randf_range(0, 90)
			for i in 4 + phase:
				_hazard(Hazard.Kind.FILE, Vector2(70 + fmod(lane + i * 187.0, 500.0), 70), 0.38 * i)
		"dash":
			var side := -1.0 if randf() < 0.5 else 1.0
			_moves.append({"to": Vector2(320 - side * 250, 110), "time": 0.5})
			_moves.append({"to": Vector2(320 + side * 250, 110), "time": 0.95})
			for i in 5:
				var bomb := _hazard(Hazard.Kind.BLAST, Vector2(320 + side * (i - 2) * 112, clampf(aim.y + (24 if i % 2 else -24), 100, 270)), 0.55 + 0.17 * i)
				bomb.radius = 50
				bomb.warn = 0.85
		"beam":
			var turn := -1.0 if randf() < 0.5 else 1.0
			_beam(-turn * 1.0, turn * (0.85 + 0.15 * phase), 2.3)
		"cross":
			var way := -1.0 if randf() < 0.5 else 1.0
			for i in 3 + mini(phase, 1):
				_beam(PI / 4 + i * TAU / (3 + mini(phase, 1)), way * 0.5, 2.6)
		"clones":
			var spots := [Vector2(150, 150), Vector2(320, 120), Vector2(490, 150)]
			spots.shuffle()
			Art.burst(get_parent(), global_position, Color("ff8bd8"), true)
			position = spots[0]
			_last_x = position.x
			for i in 2:
				_hazard(Hazard.Kind.CLONE, spots[i + 1])
			AudioManager.play_sniper_evade()
		"safe":
			var ring := _hazard(Hazard.Kind.SAFE, Vector2(randf_range(130, 510), randf_range(120, 240)))
			ring.radius = 64 - 6 * phase
			ring.warn = 1.7
			ring.live = 0.45
			ring.hurt = 0.16
		"rain":
			for i in 8:
				var drop := _hazard(Hazard.Kind.BLAST, aim if i % 4 == 0 else Vector2(randf_range(60, 580), randf_range(90, 280)), 0.22 * i)
				drop.radius = 44
				drop.tint = Color("c45dff")


func _draw() -> void:
	if _intro >= 0.5 and _intro < 1.2:
		var reach := 125 * smoothstep(0.5, 0.92, _intro)
		for side in [-1, 1]:
			var tip := Vector2(side * 47, reach - position.y)
			draw_polyline(PackedVector2Array([Vector2(side * 14, -position.y), tip - Vector2(side * 16, 30), tip]), Color("120d21"), 5)
			draw_rect(Rect2(tip - Vector2.ONE * 3, Vector2(6,6)), RED)
	if _intro < 0.5:
		return
	var shadow := Vector2(0, 48 + maxf(0, 180 - position.y) * (1.0 if _intro < 1.2 else 0.0))
	draw_set_transform(shadow, 0, Vector2(1, 0.22))
	draw_circle(Vector2.ZERO, 62, Color("030314aa"))
	draw_set_transform(Vector2.ZERO)
	for i in _trail.size():
		var texture := _sprite.texture
		var ghost := to_local(_trail[i])
		draw_texture_rect(texture, Rect2(ghost - texture.get_size() * BODY * 0.5, texture.get_size() * BODY), false, Color(1, 0.3, 0.3, 0.08 + 0.06 * i))
	_draw_legs()
	if _wave >= 0:
		draw_arc(to_local(_origin), _wave, 0, TAU, 120, RED, 4)
		draw_arc(to_local(_origin), _wave + 3, 0, TAU, 120, Color("ffe1a6"), 1)
	if _has(Role.SHELL):
		draw_arc(Vector2.ZERO, 62, 0, TAU, 32, Color("7bdeff99"), 2)
	if stun > 0 or _crack > 0:
		for i in 5:
			var star := Vector2.from_angle(_clock * 4 + i * TAU / 5) * Vector2(38, 10)
			draw_rect(Rect2(star + Vector2.UP * 56, Vector2(5,5)), Color.GOLD)
	for slot in _slots:
		if not _active(slot):
			continue
		var p := to_local(slot.item.global_position)
		match slot.role:
			Role.THROW:
				draw_line(Vector2(signf(p.x) * 12,-16), p, Color("e28aff"), 1.5)
				if slot.block:
					draw_rect(Rect2(p - Vector2(10,10), Vector2(20,20)), Color("a939df"))
					draw_rect(Rect2(p - Vector2(10,10), Vector2(20,20)), Color.GOLD, false, 2)
					draw_string(ThemeDB.fallback_font, p + Vector2(-6,4), "01", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
				elif slot.temporary:
					draw_circle(p, 9, Color("913cff"))
				draw_arc(p, 12, 0, TAU, 16, Color("acff49"), 2)
			Role.SHELL:
				draw_arc(p, 16, 0, TAU, 16, CYAN, 2)
			Role.CHARGE:
				var f := clampf((slot.age - 0.22) / 1.3, 0, 1)
				draw_arc(p, 16 + 54 * f, 0, TAU, 48, Color.YELLOW.lerp(RED, f), 3)
				draw_arc(p, 14, 0, TAU, 16, Color.YELLOW, 2)
			Role.BARRIER:
				draw_rect(Rect2(p - Vector2(24,28), Vector2(48,56)), Color("54ddff21"))
				for side in [-1, 1]:
					var a := p + Vector2(side * 10, 0)
					draw_polyline(PackedVector2Array([a, a + Vector2(side * 6, sin(_clock * 43) * 6), a + Vector2(side * 14,0)]), CYAN, 2)
			Role.HEAT:
				draw_arc(p, 17, -PI / 2, TAU * (1 - slot.age / 3) - PI / 2, 36, RED, 3)
				draw_string(ThemeDB.fallback_font, p + Vector2(-4,-20), str(ceili(3 - slot.age)), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)
