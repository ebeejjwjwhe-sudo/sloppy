class_name HudCut
extends Node2D
## ARAYÜZÜ KES: göstergenin üstünde 1 saniye basılı tutunca kesilir, masaya düşer ve gerçek eşya olur. Aynı anda bir tane.
## CAN duvar olur, ÇANTA açık çuval, SAAT bir melezin koluna takılır, BOSS çubuğunun ucu kopar. Yerine sürüklenince geri yapışır.
## "Makası Ekrana Sokma" kartı açar (etki: arayuz). Bedeli hep aynıdır: kesilen göstergeyi göremezsin.

const Art := preload("res://scripts/pixel_art.gd")
const GROUP := &"hud_cut"
const HOLD := 1.0
const FALL := 0.45
const REST := 8.0
const BROKEN_REST := 20.0
const WALL := Vector2(228, 16)
const SACK_REACH := 80.0
const SACK_LURE := 170.0
const SACK_PAY := 1.25
const SACK_HP := 42.0
const SPILL := 0.10
const BREAK_HIT := 0.12
const FIELD := Rect2(30, 74, 580, 226)
const LANDING := {"can": Vector2(320, 278), "canta": Vector2(170, 236), "saat": Vector2(440, 214)}
const SAY := {"can": "CAN BARI ARTIK DUVAR!", "canta": "ÇUVAL AÇIK: YANINDAKİ PARA x1.25", "saat": "SAATİ BİR MELEZ TAKACAK", "boss": "UCUNU KOPARDIN: BOSS ERKEN VE ZAYIF"}

static var one: HudCut

## Kesik gösterge: can, canta, saat ya da boş.
var part := ""
var at := Vector2.ZERO
var rest := 0.0
var wear := 0.0
var dragged := false
var _from := Vector2.ZERO
var _age := 0.0
var _hold := ""
var _held := 0.0
var _wearer: Melez
var _clock := 0.0
var _hurt := 0.0
var _chip := -1.0
var _beat := 0.0
var _screen := Control.new()


func _ready() -> void:
	one = self
	add_to_group(GROUP)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 3
	var layer := CanvasLayer.new()
	layer.layer = 4
	add_child(layer)
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.size = Vector2(640, 360)
	_screen.draw.connect(_draw_screen)
	layer.add_child(_screen)
	GameManager.run_started.connect(_reset)
	GameManager.run_ended.connect(_reset.unbind(1))
	GameManager.boss_ready.connect(_reset)
	GameManager.progress_restored.connect(_reset)


func _exit_tree() -> void:
	if one == self:
		one = null
	GameManager.clock_out = false


func _reset() -> void:
	if not part.is_empty():
		_give_back()
	rest = 0.0
	_hold = ""
	_chip = -1.0
	get_tree().call_group(&"hud", "tear", "", true)


static func is_unlocked() -> bool:
	return GameManager.stat("arayuz") > 0.0


func _ready_to_cut() -> bool:
	return is_unlocked() and part.is_empty() and rest <= 0.0 and GameManager.is_gameplay_active() and not GameManager.boss_active and not GameManager.run_intro


## Göstergenin ekrandaki yeri.
static func slot(id: String) -> Rect2:
	match id:
		"can": return Rect2(206, 6, 228, 14)
		"canta": return Rect2(7, 6, 144, 13)
		"saat": return Rect2(200, 30 if GameManager.max_shield > 0.0 else 21, 240, 10)
	return Rect2(110, 347, 420, 9)


func _slot_at(point: Vector2) -> String:
	for id: String in ["can", "canta", "saat", "boss"]:
		if not slot(id).grow(2.0).has_point(point):
			continue
		# Prizin önünde böcek ezen el yanlışlıkla çubuğu kesmesin.
		if id == "boss" and (GameManager.boss_cut or GameManager.boss_progress >= 0.75 or absf(point.x - 320.0) < 70.0):
			return ""
		return id
	return ""


## Göstergeyi keser. BOSS çubuğunun yalnız ucu kopar, elde kalan bir şey olmaz.
func slice(id: String) -> bool:
	if not _ready_to_cut() or (id == "boss" and (GameManager.boss_cut or GameManager.boss_progress >= 0.75)):
		return false
	_hold = ""
	if "arayuz" not in GameManager.guide_seen:
		GameManager.guide_seen.append("arayuz")
	AudioManager.play_kes("makas")
	GameManager.request_screen_shake.emit(3.0, 0.14)
	GameManager.boss_banner.emit("", SAY[id])
	if id == "boss":
		_chip = 0.0
		rest = REST
		GameManager.cut_boss_bar()
		return true
	part = id
	_from = slot(id).get_center()
	at = _from
	_age = 0.0
	wear = 0.0
	_wearer = null
	GameManager.clock_out = id == "saat"
	get_tree().call_group(&"hud", "tear", id, false)
	return true


## Yerine geri yapıştırır (hafif eğri durur).
func restore() -> void:
	if part.is_empty():
		return
	AudioManager.play_kes("snap", 0.8)
	_give_back()
	rest = REST


func _give_back() -> void:
	part = ""
	dragged = false
	GameManager.clock_out = false
	if is_instance_valid(_wearer):
		_wearer.timeless = false
	_wearer = null
	get_tree().call_group(&"hud", "tear", "", false)
	for bug: Cockroach in get_tree().get_nodes_in_group(Cockroach.GROUP):
		if bug.has_meta(&"cuval"):
			bug.remove_meta(&"cuval")
			bug.destination = BaseZone.contact_point(bug.position)


func _landed() -> bool:
	return not part.is_empty() and _age >= FALL and not dragged


func strength() -> float:
	# Duvar canınla birlikte incelir.
	return GameManager.current_hp * 0.5 if part == "can" else SACK_HP * GameManager.pressure


# ---------------------------------------------------------------- böcekler ve para

## Böcek adımını attıktan sonra çağrılır: duvar durdurur, çuval kendine çeker.
static func obstruct(bug: Cockroach, before: Vector2, delta: float) -> void:
	if one == null or not one._landed() or not bug.can_take_damage() or bug._flight > 0.0:
		return
	if one.part == "can":
		one._wall(bug, before, delta)
	elif one.part == "canta":
		one._sack(bug, before, delta)


func _wall(bug: Cockroach, before: Vector2, delta: float) -> void:
	var half := WALL * 0.5 + Vector2.ONE * bug.body_radius() * 0.6
	var off := bug.position - at
	if absf(off.x) >= half.x or absf(off.y) >= half.y:
		return
	bug.position.x = before.x
	bug.position.y = at.y + half.y * (-1.0 if before.y <= at.y else 1.0)
	_gnaw(maxf(bug.bite_damage, 4.0) * GameManager.pressure * delta)


func _sack(bug: Cockroach, before: Vector2, delta: float) -> void:
	if not bug.has_meta(&"cuval"):
		if bug.position.distance_to(at) > SACK_LURE or (bug is SpecialEnemy) or bug.kind == Cockroach.Type.SNIPER:
			return
		bug.set_meta(&"cuval", true)
	bug.destination = at
	if bug.position.distance_to(at) < 20.0:
		bug.position = before
		_gnaw(maxf(bug.bite_damage, 3.0) * GameManager.pressure * delta)


## Çuvala koşan böcek patladı: hasarı oyuncu değil çuval yer. true: bu patlama oyuncuya dokunmaz.
static func absorb(bug: Cockroach) -> bool:
	if not bug.has_meta(&"cuval"):
		return false
	if one != null and one.part == "canta" and one._landed() and bug.position.distance_to(one.at) <= SACK_REACH:
		one._gnaw(maxf(bug.bite_damage, 3.0) * GameManager.pressure)
	return true


func _gnaw(amount: float) -> void:
	wear += amount
	_hurt = 0.12


## Çuvalın yanında kazanılan para fazladan girer.
static func bag_pay(point: Vector2) -> float:
	return SACK_PAY if one != null and one.part == "canta" and one._landed() and point.distance_to(one.at) <= SACK_REACH else 1.0


func _break() -> void:
	var broken := part
	var spot := at
	Art.burst(get_parent(), spot, RetroUI.ACCENT_GREEN, true, 18)
	AudioManager.play_break(true)
	GameManager.request_screen_shake.emit(8.0, 0.3)
	_give_back()
	rest = BROKEN_REST
	if broken == "can":
		GameManager.boss_banner.emit("", "CAN BARIN KIRILDI!")
		GameManager.take_player_damage(GameManager.max_hp * BREAK_HIT, 0.0)
	else:
		GameManager.boss_banner.emit("", "ÇUVAL DELİNDİ, TOPLA!")
		GameManager.spill(SPILL, get_tree().get_first_node_in_group(CockroachSpawner.GROUP), spot)


func _process(delta: float) -> void:
	_screen.visible = is_unlocked() and GameManager.is_gameplay_active()
	visible = _screen.visible
	if not _screen.visible:
		_hold = ""
		dragged = false
		return
	_clock += delta
	_hurt = maxf(0.0, _hurt - delta)
	rest = maxf(0.0, rest - delta)
	if _chip >= 0.0:
		_chip += delta
		if _chip > 1.1:
			_chip = -1.0
	queue_redraw()
	_screen.queue_redraw()
	var hand := get_global_mouse_position()
	if not _hold.is_empty():
		if not Input.is_action_pressed(&"attack") or _slot_at(_screen.get_local_mouse_position()) != _hold:
			_hold = ""
		else:
			_held += delta
			if _held >= HOLD:
				slice(_hold)
	if part.is_empty():
		return
	if dragged:
		at = hand
		if not Input.is_action_pressed(&"attack"):
			release(hand)
		return
	if _age < FALL:
		_age += delta
		var t := clampf(_age / FALL, 0.0, 1.0)
		at = _from.lerp(LANDING[part], t * t)
		if _age >= FALL:
			AudioManager.play_end_task_slam()
			GameManager.request_screen_shake.emit(5.0, 0.18)
			Art.burst(get_parent(), at, Color("cdbb9a"), true)
		return
	match part:
		"can":
			# Canını göremezsin, yalnız kalbini duyarsın.
			_beat -= delta * lerpf(2.6, 0.9, clampf(GameManager.current_hp / GameManager.max_hp, 0.0, 1.0))
			if _beat <= 0.0:
				_beat += 1.0
				AudioManager.play_kes("kalp")
		"canta":
			for drop: ByteDrop in get_tree().get_nodes_in_group(ByteDrop.GROUP):
				if drop.global_position.distance_to(at) <= SACK_REACH and GameManager.can_collect_bytes():
					drop.byte_value *= SACK_PAY
					drop._collect()
		"saat":
			_strap()
	if part != "saat" and wear >= strength():
		_break()


# Saat en yakın melezin koluna geçer; o melez gidince yere düşer ve yenisini bekler.
func _strap() -> void:
	if is_instance_valid(_wearer) and not _wearer.is_queued_for_deletion():
		at = _wearer.global_position + Vector2(13, -2)
		return
	_wearer = null
	at = at.clamp(FIELD.position, FIELD.end)
	var desk: MelezDesk = get_tree().get_first_node_in_group(MelezDesk.GROUP)
	var best := 200.0
	for melez in desk.melezler:
		if melez.global_position.distance_to(at) < best:
			best = melez.global_position.distance_to(at)
			_wearer = melez
	if _wearer != null:
		_wearer.timeless = true
		AudioManager.play_kes("grab", 1.3)


## Bırakılan parça: yerine yakınsa yapışır, değilse masada kalır.
func release(point: Vector2) -> void:
	dragged = false
	if slot(part).grow(26.0).has_point(point):
		restore()
		return
	at = point.clamp(FIELD.position, FIELD.end)
	if part == "can":
		at.x = clampf(at.x, 134.0, 506.0)
	AudioManager.play_kes("grab", 0.7)


func _touches(point: Vector2) -> bool:
	var extent: Vector2 = {"can": WALL, "canta": Vector2(40, 40)}.get(part, Vector2(34, 18))
	return Rect2(at - extent * 0.5, extent).grow(4.0).has_point(point)


func _input(event: InputEvent) -> void:
	if not is_unlocked() or not event.is_action_pressed(&"attack") or event.is_echo() or GameManager.is_admin_open or not GameManager.is_gameplay_active():
		return
	if _landed() and _touches(get_global_mouse_position()):
		dragged = true
		if is_instance_valid(_wearer):
			_wearer.timeless = false
		_wearer = null
		AudioManager.play_kes("grab")
		get_viewport().set_input_as_handled()
	elif _ready_to_cut():
		_hold = _slot_at(_screen.get_local_mouse_position())
		_held = 0.0
		if not _hold.is_empty():
			get_viewport().set_input_as_handled()


# ---------------------------------------------------------------- çizim

func _draw() -> void:
	if part.is_empty():
		return
	var spin := 0.0
	if _age < FALL:
		spin = 0.5 * sin(_age * 16.0) * (1.0 - _age / FALL)
	elif dragged:
		spin = 0.05 * sin(_clock * 11.0)
	var shake := Vector2(randf_range(-1.5, 1.5), 0) if _hurt > 0.0 else Vector2.ZERO
	draw_set_transform(at + shake + Vector2(0, 5), spin)
	draw_rect(Rect2(-(WALL if part == "can" else Vector2(34, 30)) * 0.5, WALL if part == "can" else Vector2(34, 30)), Color(0, 0, 0, 0.28))
	draw_set_transform(at + shake, spin)
	match part:
		"can": _draw_wall()
		"canta": _draw_sack()
		"saat": _draw_watch()
	draw_set_transform(Vector2.ZERO)


# Kesik kâğıt kenarı ve bant: parçanın ekrandan geldiği belli olsun.
func _draw_wall() -> void:
	var box := Rect2(-WALL * 0.5, WALL)
	draw_rect(box.grow(4.0), RetroUI.INK_BLACK)
	draw_rect(box.grow(2.5), RetroUI.STICKER)
	draw_rect(box, RetroUI.BG_CRT)
	# Doluluk canı değil, duvarın kendi yıpranmasını gösterir.
	var hurt := clampf(wear / maxf(1.0, strength()), 0.0, 1.0)
	draw_rect(Rect2(box.position + Vector2(2, 2), box.size - Vector2(4, 4)), RetroUI.ACCENT_GREEN.lerp(RetroUI.ACCENT_RED, hurt))
	draw_rect(Rect2(box.position + Vector2(2, 2), Vector2(box.size.x - 4, 3)), Color(1, 1, 1, 0.35))
	for i in int(hurt * 9.0):
		var x := -96.0 + fmod(i * 71.0, 192.0)
		draw_polyline(PackedVector2Array([Vector2(x, -8), Vector2(x + 4, -2), Vector2(x - 2, 2), Vector2(x + 3, 8)]), RetroUI.INK_BLACK, 2.0)
	draw_string(RetroUI.TITLE_FONT, Vector2(-114, 4), "CAN ?? / ??", HORIZONTAL_ALIGNMENT_CENTER, 228, 10, RetroUI.INK_BLACK)


func _draw_sack() -> void:
	draw_arc(Vector2.ZERO, SACK_REACH + sin(_clock * 3.0), 0, TAU, 48, Color(RetroUI.ACCENT_AMBER, 0.35), 2.0)
	var hurt := clampf(wear / strength(), 0.0, 1.0)
	var bulge := 1.0 + 0.05 * sin(_clock * 5.0)
	var body := PackedVector2Array([Vector2(-15, -9), Vector2(15, -9), Vector2(20 * bulge, 8), Vector2(13, 18), Vector2(-13, 18), Vector2(-20 * bulge, 8)])
	var ink := PackedVector2Array()
	for point in body:
		ink.append(point * 1.14)
	draw_colored_polygon(ink, RetroUI.INK_BLACK)
	draw_colored_polygon(body, Color("b98a52").lerp(Color("8a4434"), hurt))
	draw_colored_polygon(PackedVector2Array([Vector2(-15, -9), Vector2(15, -9), Vector2(11, -14), Vector2(-11, -14)]), Color("3a2a1c"))
	for i in 5:
		draw_rect(Rect2(-9.0 + i * 4.0, -13.0 - absf(sin(_clock * 4.0 + i)) * 3.0, 3, 3), RetroUI.ACCENT_GREEN)
	draw_string(RetroUI.TITLE_FONT, Vector2(-20, 10), "ÇANTA", HORIZONTAL_ALIGNMENT_CENTER, 40, 8, RetroUI.INK_BLACK)
	if hurt > 0.0:
		draw_rect(Rect2(-17, 22, 34, 5), RetroUI.INK_BLACK)
		draw_rect(Rect2(-16, 23, 32.0 * (1.0 - hurt), 3), RetroUI.ACCENT_AMBER)


func _draw_watch() -> void:
	draw_rect(Rect2(-18, -3, 36, 6), RetroUI.INK_BLACK)
	draw_rect(Rect2(-17, -2, 34, 4), Color("8a5a3a"))
	draw_circle(Vector2.ZERO, 9.0, RetroUI.INK_BLACK)
	draw_circle(Vector2.ZERO, 7.5, RetroUI.STICKER)
	draw_line(Vector2.ZERO, Vector2.from_angle(_clock * 9.0) * 6.0, RetroUI.ACCENT_RED, 1.5)
	draw_line(Vector2.ZERO, Vector2.from_angle(_clock * 0.9) * 4.0, RetroUI.INK_BLACK, 1.5)


func _draw_screen() -> void:
	# Kesilen göstergeden kalan bant izi.
	if not part.is_empty():
		var bare := slot(part)
		_dashes(bare, Color(1, 1, 1, 0.45), 1.0)
		for side: float in [0.0, 1.0]:
			_screen.draw_rect(Rect2(bare.position + Vector2(bare.size.x * side - 9.0, -2), Vector2(18, 7)), Color("c9b98a"))
		if dragged:
			_dashes(bare.grow(3.0 + sin(_clock * 8.0)), RetroUI.ACCENT_AMBER, 1.0)
	if _chip >= 0.0:
		var fall := _chip / 1.1
		_screen.draw_set_transform(Vector2(478, 351) + Vector2(20.0 * fall, -46.0 * sin(fall * PI)), fall * 5.0)
		_screen.draw_rect(Rect2(-54, -6, 108, 12), Color(RetroUI.INK_BLACK, 1.0 - fall))
		_screen.draw_rect(Rect2(-52, -4, 104, 8), Color(RetroUI.ACCENT_AMBER, 1.0 - fall))
		_screen.draw_set_transform(Vector2.ZERO)
	if not _hold.is_empty() and _held > 0.12:
		var box := slot(_hold).grow(4.0)
		_dashes(box, RetroUI.INK_BLACK, 1.0, 4.0)
		_dashes(box, Color.WHITE, _held / HOLD, 2.0)
		var tip := _walk(box, _held / HOLD)
		for side: float in [-1.0, 1.0]:
			_screen.draw_line(tip, tip + Vector2(9, side * (3.0 + 3.0 * absf(sin(_clock * 18.0)))), RetroUI.INK_BLACK, 4.0)
			_screen.draw_line(tip, tip + Vector2(9, side * (3.0 + 3.0 * absf(sin(_clock * 18.0)))), Color("c9ccda"), 2.0)
	elif _ready_to_cut():
		var over := _slot_at(_screen.get_local_mouse_position())
		if not over.is_empty():
			_dashes(slot(over).grow(3.0), Color(1, 1, 1, 0.8), 1.0)
		elif "arayuz" not in GameManager.guide_seen and fmod(_clock, 1.0) < 0.7:
			_dashes(slot("can").grow(3.0), RetroUI.ACCENT_AMBER, 1.0)
			_hint("CAN BARINA 1 SN BASILI TUT: KES")


func _hint(text: String) -> void:
	_screen.draw_string_outline(RetroUI.TITLE_FONT, Vector2(170, 58), text, HORIZONTAL_ALIGNMENT_CENTER, 300, 10, 5, RetroUI.INK_BLACK)
	_screen.draw_string(RetroUI.TITLE_FONT, Vector2(170, 58), text, HORIZONTAL_ALIGNMENT_CENTER, 300, 10, RetroUI.ACCENT_AMBER)


# Kutunun çevresinde yolun share kadarındaki nokta.
func _walk(box: Rect2, share: float) -> Vector2:
	var along := 2.0 * (box.size.x + box.size.y) * clampf(share, 0.0, 1.0)
	if along < box.size.x:
		return box.position + Vector2(along, 0)
	along -= box.size.x
	if along < box.size.y:
		return box.position + Vector2(box.size.x, along)
	along -= box.size.y
	if along < box.size.x:
		return box.end - Vector2(along, 0)
	return Vector2(box.position.x, box.end.y - (along - box.size.x))


func _dashes(box: Rect2, tint: Color, share: float, width := 1.5) -> void:
	var around := 2.0 * (box.size.x + box.size.y)
	var count := int(around / 9.0)
	for i in count:
		var from := (i + 0.2) / count
		if from <= share:
			_screen.draw_line(_walk(box, from), _walk(box, minf(share, (i + 0.75) / count)), tint, width)
