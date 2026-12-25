class_name MelezDesk
extends Node2D
## KES-YAPIŞTIR masası. Kırılan orb (ve kartı alınınca ezilen böcek) ikiye ayrılır, bir yarısı masaya düşer.
## İmleç üstünden geçince yarım ele yapışır; öbür türden bir yarıma değince ŞLAK! diye bir Melez doğar.
## Yarımlar düğüm değil kayıttır: {uid, id, top, at, vel, age, left, turn, mate}.

const Art := preload("res://scripts/pixel_art.gd")
const Targets := preload("res://scripts/chain_targets.gd")
const GROUP := &"melez_desk"
const AREA := Rect2(26, 74, 588, 226)
const MAX_HALVES := 10
const HALF_LIFE := 9.0
const BASE_CHANCE := 0.30
const BASE_MELEZ := 4
const MAX_HEADS := 3
const GRAB := 19.0
const SNAP := 24.0
## Yeni düşen yarım hemen yapışmaz, önce fırlar.
const FRESH := 0.32
const SLAK_RADIUS := 46.0
## Kırılan şeyin yarısı yerine başka bir şeyin yarısı düşer: model yine yanlış üretti.
const WRONG_CHANCE := 0.55
const FIRST_TOP := "orb_disket"
const FIRST_LOW := "roach_normal"
## Bu süre içindeki ŞLAK'lar seri sayılır.
const STREAK_TIME := 4.5
## Orijinal eserin ödülü: güncel orb parasının katı.
const ORIGINAL_PAY := 10.0
const TINT_TOP := RetroUI.SHIELD_BLUE
const TINT_LOW := RetroUI.ACCENT_AMBER

var halves: Array[Dictionary] = []
var held := {}
var melezler: Array[Melez] = []
var streak := 0
var hand := Vector2.ZERO
## Denetim aracı farenin yerine bunu yazar.
var scripted_hand := Vector2.INF
var _uid := 0
var _streak_left := 0.0
var _glue := 0.0
var _clock := 0.0
var _stuck_at := Vector2.ZERO
var _tags: Array[Dictionary] = []
var _spits: Array[Dictionary] = []
var _low := Node2D.new()
var _high := Node2D.new()


func _ready() -> void:
	add_to_group(GROUP)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_low.z_index = 2
	_low.draw.connect(_draw_low)
	add_child(_low)
	_high.z_index = 9
	_high.draw.connect(_draw_high)
	add_child(_high)
	GameManager.run_started.connect(clear)
	GameManager.run_ended.connect(clear.unbind(1))
	GameManager.progress_restored.connect(clear)


func clear() -> void:
	halves.clear()
	held = {}
	_tags.clear()
	_spits.clear()
	streak = 0
	_glue = 0.0
	for melez in melezler:
		if is_instance_valid(melez):
			melez.queue_free()
	melezler.clear()
	_low.queue_redraw()
	_high.queue_redraw()


## Oyuncu daha hiç yapıştırmadıysa ilk kırıklar mutlaka yarım bırakır.
func learning() -> bool:
	return GameManager.melez_found.is_empty()


# ---------------------------------------------------------------- yarımlar

## Orb kırılınca ve böcek ezilince çağrılır.
func drop_half(id: String, at: Vector2, insect := false) -> void:
	if not GameManager.is_gameplay_active() or not MelezCatalog.knows(id) or halves.size() >= MAX_HALVES:
		return
	var chance := GameManager.stat("roach_half") if insect else BASE_CHANCE + GameManager.stat("half_chance")
	if learning() and not insect:
		chance = 1.0 if halves.size() < 2 else 0.0
	if randf() >= chance:
		return
	var top := _missing_side()
	if learning():
		# İlk ucube herkeste aynıdır: Diskböceği.
		add_half(FIRST_TOP if top else FIRST_LOW, top, at)
		return
	# "Tek Kalan Çorap": eldekinin gerçek eşi düşer.
	if not held.is_empty() and randf() < GameManager.stat("match_luck"):
		add_half(held.id, not held.top, at)
		return
	var pool := MelezCatalog.pool(GameManager.get_orb_tier())
	if randf() < WRONG_CHANCE:
		id = pool.pick_random()
	# Orijinal nadir kalsın: masada eşi duran parça bir kez daha çekilir.
	if _has_twin(id, top):
		id = pool.pick_random()
	add_half(id, top, at)


func _has_twin(id: String, top: bool) -> bool:
	if not held.is_empty() and held.id == id and held.top != top:
		return true
	return halves.any(func(half: Dictionary) -> bool: return half.id == id and half.top != top)


# Masada hangi yarı azsa o düşer, yoksa eş bulmak şansa kalırdı.
func _missing_side() -> bool:
	var tops := 0
	for half in halves:
		tops += 1 if half.top else -1
	if not held.is_empty():
		tops += 2 if held.top else -2
	return randf() < 0.5 if tops == 0 else tops < 0


func add_half(id: String, top: bool, at: Vector2) -> void:
	_uid += 1
	var away := Vector2.from_angle(randf() * TAU)
	# Masanın ortasına doğru fırlar, kenarda sıkışmaz.
	if away.dot(AREA.get_center() - at) < 0.0:
		away = -away
	halves.append({"uid": _uid, "id": id, "top": top, "at": at, "vel": away * randf_range(190.0, 270.0), "age": 0.0,
		"left": HALF_LIFE + GameManager.stat("half_life"), "turn": randf_range(-0.3, 0.3), "mate": 0})


func _process(delta: float) -> void:
	_clock += delta
	if not GameManager.is_gameplay_active():
		return
	hand = scripted_hand if scripted_hand.is_finite() else get_global_mouse_position()
	_streak_left = maxf(0.0, _streak_left - delta)
	if _streak_left <= 0.0:
		streak = 0
	for i in range(halves.size() - 1, -1, -1):
		var half := halves[i]
		half.age += delta
		half.vel *= exp(-6.0 * delta)
		half.at = (half.at + half.vel * delta).clamp(AREA.position, AREA.end)
		if half.mate == 0:
			half.left -= delta
		if half.left <= 0.0:
			halves.remove_at(i)
	_tick_glue(delta)
	_tick_hand(delta)
	for list: Array in [_tags, _spits]:
		for item: Dictionary in list:
			item.age += delta
	_tags = _tags.filter(func(tag: Dictionary) -> bool: return tag.age < tag.life)
	_land_spits()
	_low.queue_redraw()
	_high.queue_redraw()


func _tick_hand(delta: float) -> void:
	if GameManager.is_admin_open or GameManager.cursor_hijacked:
		return
	var reach := GRAB + GameManager.stat("grab")
	if held.is_empty():
		var near := _nearest_half(hand, reach, 0)
		if not near.is_empty():
			halves.erase(near)
			near.mate = 0
			held = near
			_stuck_at = near.at
			AudioManager.play_kes("grab", 1.0 if near.top else 0.86)
		return
	_stuck_at = _stuck_at.lerp(hand + Vector2(0, -8), 1.0 - exp(-22.0 * delta))
	if held.top and GameManager.stat("extra_heads") > 0.0:
		for melez in melezler:
			if melez.heads.size() <= int(GameManager.stat("extra_heads")) and melez.heads.size() < MAX_HEADS and melez.global_position.distance_to(hand) < reach:
				var top: String = held.id
				held = {}
				_crown(melez, top)
				return
	var other := _nearest_half(hand, SNAP + GameManager.stat("grab"), -1 if held.top else 1)
	if not other.is_empty():
		halves.erase(other)
		var mine := held
		held = {}
		snap(mine, other, (hand + other.at) * 0.5)


## Eldekini bırakır (sağ tık): orijinal avlayan oyuncu yanlış yarımdan kurtulur.
func let_go() -> void:
	if held.is_empty():
		return
	held.at = _stuck_at
	held.vel = Vector2.from_angle(randf() * TAU) * 260.0
	held.age = -0.5
	held.left = maxf(held.left, 4.0)
	halves.append(held)
	held = {}
	AudioManager.play_kes("grab", 0.7)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT and GameManager.is_gameplay_active() and not held.is_empty():
		let_go()
		get_viewport().set_input_as_handled()


# side: 0 hepsi, 1 yalnız üst, -1 yalnız alt yarılar.
func _nearest_half(point: Vector2, radius: float, side: int) -> Dictionary:
	var best := radius
	var found := {}
	for half in halves:
		if half.age < FRESH or (side != 0 and half.top != (side > 0)):
			continue
		var distance: float = half.at.distance_to(point)
		if distance <= best:
			best = distance
			found = half
	return found


# "Yapıştırıcı Stajyer": belli aralıklarla iki yarım birbirine sürünür.
func _tick_glue(delta: float) -> void:
	for half in halves:
		if half.mate == 0:
			continue
		var other := _by_uid(half.mate)
		if other.is_empty():
			half.mate = 0
			continue
		half.at = half.at.move_toward(other.at, 150.0 * delta)
		if half.at.distance_to(other.at) < 6.0:
			halves.erase(half)
			halves.erase(other)
			snap(half, other, half.at)
			return
	var rate := GameManager.stat("auto_glue")
	if rate <= 0.0:
		return
	_glue += delta * rate
	if _glue < 10.0:
		return
	var top := {}
	var low := {}
	for half in halves:
		if half.mate != 0 or half.age < 0.8:
			continue
		if half.top and top.is_empty():
			top = half
		elif not half.top and low.is_empty():
			low = half
	if not top.is_empty() and not low.is_empty():
		_glue = 0.0
		top.mate = low.uid
		low.mate = top.uid


func _by_uid(uid: int) -> Dictionary:
	for half in halves:
		if half.uid == uid:
			return half
	return {}


# ---------------------------------------------------------------- ŞLAK

func snap(a: Dictionary, b: Dictionary, at: Vector2) -> void:
	var top: String = a.id if a.top else b.id
	var low: String = b.id if a.top else a.id
	at = at.clamp(AREA.position, AREA.end)
	streak += 1
	get_tree().call_group(NightRaid.GROUP, "spark", at)
	_streak_left = STREAK_TIME
	var fresh := GameManager.record_melez(top, low)
	var original := MelezCatalog.is_original(top, low)
	for i in 2 if randf() < GameManager.stat("twin_melez") else 1:
		_birth(top, low, at + Vector2(i * 22.0, 0))
	var base := GameManager.get_current_orb_base_byte() * GameManager.byte_multiplier
	var pay := base * 0.5 * (1.0 + 0.2 * mini(streak - 1, 8))
	if original:
		pay += base * (ORIGINAL_PAY + GameManager.stat("original_pay"))
		GameManager.add_rage(30.0)
	if fresh:
		pay += base * 2.0
	GameManager.add_bytes(pay)
	_blast(at, SLAK_RADIUS + GameManager.stat("slak_area"), GameManager.click_damage * (0.8 + GameManager.stat("slak_dmg")))
	_note(at, MelezCatalog.title(top, low), MelezCatalog.habit(top, low), fresh, original, pay)
	var gift := MelezCatalog.gift_at(GameManager.melez_found.size()) if fresh else []
	if not gift.is_empty():
		_note(Vector2(320, 120), "ALBÜM ÖDÜLÜ: %d UCUBE" % gift[0], gift[3], true, true, 0.0)
		AudioManager.play_level_up()
	AudioManager.play_kes("snap", 1.0 + 0.07 * mini(streak - 1, 8))
	if original:
		AudioManager.play_kes("original")
	elif fresh:
		AudioManager.play_kes("new", 1.0 + 0.03 * mini(streak - 1, 6))
	GameManager.request_screen_shake.emit(7.0 if original else 3.5, 0.2)
	get_tree().call_group(CockroachSpawner.GROUP, "hitstop", 0.09 if original else 0.045)
	Art.burst(self, at, RetroUI.ACCENT_AMBER if original else Color.WHITE, original, 12)


func _birth(top: String, low: String, at: Vector2) -> void:
	while melezler.size() >= BASE_MELEZ + int(GameManager.stat("melez_max")):
		expire(melezler[0])
	var melez := Melez.new()
	melez.setup(top, low, self)
	add_child(melez)
	melez.global_position = at
	melezler.append(melez)
	GameManager.run_melez += 1


func _crown(melez: Melez, top: String) -> void:
	melez.add_head(top)
	_blast(melez.global_position, SLAK_RADIUS, GameManager.click_damage)
	_note(melez.global_position, "%d KAFALI %s" % [melez.heads.size(), MelezCatalog.title(top, melez.bottom)], "HIZI x%d" % melez.heads.size(), false, false, 0.0)
	AudioManager.play_kes("snap", 1.25)
	GameManager.request_screen_shake.emit(3.5, 0.15)


## Ömrü dolan ya da yeri dolan melezin dikişi patlar.
func expire(melez: Melez) -> void:
	melezler.erase(melez)
	var at := melez.global_position
	if GameManager.stat("melez_boom") > 0.0:
		_blast(at, 52.0, GameManager.click_damage * GameManager.stat("melez_boom") * melez.heads.size())
		AudioManager.play_kes("pop", 0.8)
	else:
		AudioManager.play_kes("pop")
	Art.burst(self, at, RetroUI.STICKER, false, 8)
	if randf() < GameManager.stat("melez_recycle"):
		add_half(melez.heads[-1], true, at)
		add_half(melez.bottom, false, at)
	melez.queue_free()


func _blast(at: Vector2, radius: float, amount: float) -> void:
	get_tree().call_group(CockroachSpawner.GROUP, "shockwave", at, radius, RetroUI.STICKER, 0.18)
	for target in _prey_list():
		if target.global_position.distance_to(at) <= radius + (target.body_radius() * 0.5 if target is Cockroach else 6.0):
			if target is Cockroach:
				target.shove(at, 190.0)
			_hurt(target, amount, at)


# ---------------------------------------------------------------- melezin işi

func _prey_list() -> Array[Node2D]:
	var found: Array[Node2D] = []
	for group: StringName in [Cockroach.GROUP, &"boss_targets", SlopObject.GROUP, CodeBlock.GROUP]:
		for item: Node2D in get_tree().get_nodes_in_group(group):
			if item.can_take_damage():
				found.append(item)
	return found


## En yakın av; prize yaklaşan böcek ve Boss önce gelir.
func prey(from: Vector2) -> Node2D:
	var best := INF
	var found: Node2D
	for item in _prey_list():
		var distance := from.distance_squared_to(item.global_position)
		if item is Cockroach:
			distance *= 0.25 if item.global_position.distance_to(BaseZone.CENTER) < 120.0 else 0.55
		elif item.is_in_group(&"boss_targets"):
			distance *= 0.12
		if distance < best:
			best = distance
			found = item
	return found


func _hurt(target: Node2D, amount: float, from: Vector2) -> void:
	if not is_instance_valid(target) or not target.can_take_damage():
		return
	if target is SlopObject:
		target.take_damage(amount, true, false, false, "", 1.0, from)
	else:
		target.take_damage(amount, true)


func bite(melez: Melez, target: Node2D, kind: int, amount: float, area: float) -> void:
	var from := melez.global_position
	if target.is_in_group(&"boss_targets"):
		amount *= 1.0 + GameManager.stat("boss_dmg")
	match kind:
		MelezCatalog.Bite.STOMP:
			_blast(target.global_position, area, amount)
			return
		MelezCatalog.Bite.SPIT:
			_spits.append({"from": from + Vector2(0, -12), "target": target, "to": target.global_position, "amount": amount, "age": 0.0})
			return
		MelezCatalog.Bite.ZAP:
			var path := Targets.build(target, _prey_list(), 2, 92.0)
			var points: Array[Vector2] = [from]
			for stop in path:
				points.append(stop.global_position)
				_hurt(stop, amount, from)
			var bolt := MailChainVFX.new()
			add_child(bolt)
			bolt.setup(points)
			return
		MelezCatalog.Bite.PUSH:
			for item in _prey_list():
				if item is Cockroach and item.global_position.distance_to(target.global_position) <= area:
					item.shove(from, 260.0)
		MelezCatalog.Bite.TAX:
			GameManager.add_bytes(GameManager.get_current_orb_base_byte() * GameManager.byte_multiplier * 0.12)
	Art.burst(self, target.global_position + Vector2(0, -4), RetroUI.ACCENT_AMBER, false, 4)
	_hurt(target, amount, from)


func _land_spits() -> void:
	for i in range(_spits.size() - 1, -1, -1):
		var spit := _spits[i]
		# Ölen hedef silinmiş olabilir, önce geçerli mi diye bakılır.
		if is_instance_valid(spit.target):
			spit.to = spit.target.global_position
		if spit.age < 0.22:
			continue
		if is_instance_valid(spit.target):
			_hurt(spit.target, spit.amount, spit.from)
		_spits.remove_at(i)


# ---------------------------------------------------------------- çizim

func _note(at: Vector2, title: String, habit: String, fresh: bool, original: bool, pay: float) -> void:
	_tags.append({"at": Vector2(clampf(at.x, 90.0, 550.0), clampf(at.y - 34.0, 96.0, 270.0)), "title": title, "habit": habit, "fresh": fresh,
		"original": original, "pay": pay, "age": 0.0, "life": 2.2 if original else 1.5, "streak": streak})
	if _tags.size() > 3:
		_tags.pop_front()


func _draw_half(canvas: CanvasItem, half: Dictionary, at: Vector2, zoom := CastArt.PX, tint := Color.WHITE) -> void:
	var halo: Color = TINT_TOP if half.top else TINT_LOW
	var extent := MelezCatalog.region(half.id, 0, true).size * zoom
	canvas.draw_set_transform(at, half.turn)
	var box := Rect2(-extent.x * 0.5, -extent.y if half.top else 0.0, extent.x, extent.y).grow(2.0)
	canvas.draw_rect(box, Color(halo, 0.20 * tint.a))
	MelezCatalog.stamp(canvas, half.id, 2 if CastArt.grid(half.id).x == 4 else 0, half.top, zoom, tint)
	MelezCatalog.seam(canvas, extent.x * 0.92, Color(halo.lightened(0.35), tint.a))
	canvas.draw_set_transform(Vector2.ZERO)


func _draw_low() -> void:
	for half in halves:
		if half.left < 2.0 and fmod(half.left, 0.3) < 0.12:
			continue
		var wanted: bool = not held.is_empty() and half.top != held.top
		var bob := sin(_clock * 5.0 + half.uid) * 1.5
		var at: Vector2 = half.at + Vector2(0, bob)
		_low.draw_set_transform(half.at + Vector2(0, 14), 0.0, Vector2(1, 0.3))
		_low.draw_circle(Vector2.ZERO, 15.0, Color(0.08, 0.05, 0.11, 0.35))
		_low.draw_set_transform(Vector2.ZERO)
		if wanted:
			var beat := 0.5 + 0.5 * sin(_clock * 9.0)
			_low.draw_arc(half.at, 21.0 + 3.0 * beat, 0, TAU, 28, Color(RetroUI.ACCENT_GREEN, 0.55 + 0.4 * beat), 2.0)
			# Aynı şeyin öbür yarısı: orijinal eser.
			if half.id == held.id:
				for i in 8:
					var ray := Vector2.from_angle(i * TAU / 8 + _clock * 2.0)
					_low.draw_line(half.at + ray * 24.0, half.at + ray * (30.0 + 4.0 * beat), RetroUI.ACCENT_AMBER, 2.0)
		_draw_half(_low, half, at)
	if learning() and not halves.is_empty() and held.is_empty():
		RetroUI.draw_bubble(_low, halves[0].at + Vector2(0, -20), "Yarısı düştü! Üstünden geç.")


func _draw_high() -> void:
	for spit in _spits:
		var t: float = spit.age / 0.22
		var at: Vector2 = (spit.from as Vector2).lerp(spit.to, t) + Vector2(0, -16.0 * sin(PI * t))
		_high.draw_circle(at, 4.5, RetroUI.INK_BLACK)
		_high.draw_circle(at, 3.0, Color("a5d64c"))
	if not held.is_empty() and GameManager.is_gameplay_active():
		var at := _stuck_at + Vector2(0, -6)
		_high.draw_line(hand, at, Color(RetroUI.STICKER, 0.7), 3.0)
		_draw_ghost(at)
		_draw_half(_high, held, at)
		if learning():
			RetroUI.draw_bubble(_high, at + Vector2(0, -20), "Öbür yarıya değdir!")
	var font := RetroUI.TITLE_FONT
	for tag in _tags:
		var pop := minf(1.0, tag.age * 7.0)
		var fade := clampf((tag.life - tag.age) / 0.35, 0.0, 1.0)
		var size := 15 if tag.original else 12
		var width := maxf(font.get_string_size(tag.title, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x, font.get_string_size(tag.habit, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x) + 14.0
		var at: Vector2 = tag.at - Vector2(0, 10.0 * tag.age)
		_high.draw_set_transform(at, -0.05, Vector2.ONE * (1.35 - 0.35 * pop))
		var card := Rect2(-width * 0.5, -13, width, 27)
		_high.draw_rect(card.grow(2), Color(RetroUI.INK_BLACK, fade))
		_high.draw_rect(card, Color(RetroUI.ACCENT_AMBER if tag.original else RetroUI.PANEL_BEIGE, fade))
		_high.draw_string(font, Vector2(card.position.x, 1), tag.title, HORIZONTAL_ALIGNMENT_CENTER, width, size, Color(RetroUI.INK_BLACK, fade))
		_high.draw_string(font, Vector2(card.position.x, 11), tag.habit, HORIZONTAL_ALIGNMENT_CENTER, width, 8, Color(RetroUI.PEN_BLUE, fade))
		var stamp := ""
		if tag.fresh:
			stamp = "YENİ!"
		elif tag.streak > 1:
			stamp = "SERİ x%d" % tag.streak
		if not stamp.is_empty():
			_high.draw_set_transform(at + Vector2(width * 0.5 - 4.0, -15), 0.16)
			_high.draw_string_outline(font, Vector2(-20, 4), stamp, HORIZONTAL_ALIGNMENT_CENTER, 44, 10, 5, Color(RetroUI.STICKER, fade))
			_high.draw_string(font, Vector2(-20, 4), stamp, HORIZONTAL_ALIGNMENT_CENTER, 44, 10, Color(RetroUI.PEN_RED, fade))
		_high.draw_set_transform(Vector2.ZERO)


# Eldeki yarımın eksik parçası kesik çizgiyle görünür.
func _draw_ghost(at: Vector2) -> void:
	var extent := MelezCatalog.region(held.id, 0, true).size * CastArt.PX
	var y := 1.0 if held.top else -extent.y
	var frame := Rect2(at + Vector2(-extent.x * 0.42, y), Vector2(extent.x * 0.84, extent.y - 3.0))
	var corners := [frame.position, Vector2(frame.end.x, frame.position.y), frame.end, Vector2(frame.position.x, frame.end.y)]
	for i in 4:
		_high.draw_dashed_line(corners[i], corners[(i + 1) % 4], Color(RetroUI.STICKER, 0.85), 1.4, 4.0)
	_high.draw_string(RetroUI.TITLE_FONT, Vector2(frame.position.x, frame.get_center().y + 4.0), "?", HORIZONTAL_ALIGNMENT_CENTER, frame.size.x, 11, Color(RetroUI.STICKER, 0.9))
