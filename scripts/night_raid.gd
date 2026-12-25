class_name NightRaid
extends Node2D
## GECE BASKINI: oyuncu ışığı kapatır, böcekler toplanıp orbları kemirir; ışık açılınca suçüstü donar, sonra kaçışırlar.
## Karanlık ne kadar sürdüyse kaçarken ezilen o kadar çok öder. "Lambayı Kim Kapattı" kartı açar (etki: gece).
## Böcekler yolunu herd() ile buraya sorar, ödül çarpanını GameManager pay() ile alır.

enum Phase { DAY, DARK, CAUGHT, FLEE }

const GROUP := &"night_raid"
## Işık en geç bu sürede kendiliğinden yanar ve ödül çarpanı silinir.
const LONGEST := 12.0
const FREEZE := 0.5
const ESCAPE := 2.2
const REST := 20.0
const SHARE := 0.12
const BEST := 2.4
## Bir karede (tek patlamada) en çok bu kadar böcek gece ödülü verir.
const PER_BLAST := 8
const GNAW := 0.04
const SPAWN_PACE := 3.0
const PACE := 82.0
const MOST_ESCAPED := 12
const MAX_SIZE := 3
const LAMP := Vector2(484, 0)
const LAMP_AREA := Rect2(458, 0, 52, 46)
const SPARKS := 6
const EXCUSES := ["BEN DE TAM ÇIKIYORDUM", "TERLİĞİ DENİYORDUM", "TOST BENİM DEĞİL", "KAPAT LAN IŞIĞI!", "BURASI MUTFAK MI?", "BEN HEYKELİM", "SAYIM MI VAR?", "GÖZÜM! GÖZÜM!"]

static var one: NightRaid

var phase := Phase.DAY
var age := 0.0
var rest := 0.0
var mult := 1.0
var kills := 0
## Kaçabilenlerin boyu: sonraki geceye bir boy büyük gelirler.
var escaped: Array[int] = []
var _crowd := {}
var _frame := -1
var _paid := 0
var _cover := ColorRect.new()
var _paper := ShaderMaterial.new()
var _eyes := Node2D.new()
var _screen := Control.new()
var _shade := 0.0
var _white := 0.0
var _clock := 0.0
var _swing := 0.0
var _lights: Array[Dictionary] = []
var _tags: Array[Dictionary] = []


func _ready() -> void:
	one = self
	add_to_group(GROUP)
	var shader := Shader.new()
	shader.code = """
shader_type canvas_item;
uniform float dark = 0.0;
uniform vec3 spots[7];
varying vec2 at;
void vertex(){ at = VERTEX; }
void fragment(){
	float seen = 0.0;
	for (int i = 0; i < 7; i++) {
		seen = max(seen, spots[i].z > 0.0 ? 1.0 - smoothstep(spots[i].z * 0.45, spots[i].z, distance(at, spots[i].xy)) : 0.0);
	}
	COLOR = vec4(0.027, 0.02, 0.06, dark * (1.0 - 0.8 * seen));
}"""
	_paper.shader = shader
	_cover.material = _paper
	_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Sarsıntıda kenar açılmasın.
	_cover.position = Vector2(-48, -48)
	_cover.size = Vector2(736, 456)
	_cover.z_index = 20
	add_child(_cover)
	_eyes.z_index = 21
	_eyes.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_eyes.draw.connect(_draw_eyes)
	add_child(_eyes)
	var layer := CanvasLayer.new()
	layer.layer = 4
	add_child(layer)
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.size = Vector2(640, 360)
	_screen.draw.connect(_draw_lamp)
	layer.add_child(_screen)
	GameManager.run_started.connect(_reset)
	GameManager.run_ended.connect(_reset.unbind(1))
	GameManager.boss_ready.connect(_reset)
	GameManager.progress_restored.connect(_reset)
	_reset()


func _exit_tree() -> void:
	if one == self:
		one = null
	GameManager.lights_out = false


func _reset() -> void:
	phase = Phase.DAY
	age = 0.0
	rest = 0.0
	mult = 1.0
	escaped.clear()
	_crowd.clear()
	_lights.clear()
	_tags.clear()
	_shade = 0.0
	_white = 0.0
	GameManager.lights_out = false
	_cover.hide()


static func is_unlocked() -> bool:
	return GameManager.stat("gece") > 0.0


func is_dark() -> bool:
	return phase == Phase.DARK


func can_toggle() -> bool:
	return is_unlocked() and GameManager.is_gameplay_active() and not GameManager.boss_active and not GameManager.run_intro and (phase == Phase.DARK or (phase == Phase.DAY and rest <= 0.0))


## Lamba düğmesi: kapalıysa açar, açıksa kapatır.
func toggle() -> bool:
	if not can_toggle():
		if is_unlocked() and GameManager.is_gameplay_active() and not GameManager.boss_active:
			_swing = 0.4
			AudioManager.play_ui(&"locked")
		return false
	if phase == Phase.DARK:
		_light(false)
	else:
		_darken()
	return true


func _darken() -> void:
	phase = Phase.DARK
	age = 0.0
	kills = 0
	_swing = 1.0
	GameManager.lights_out = true
	AudioManager.play_kes("gece")
	if "gece" not in GameManager.guide_seen:
		GameManager.guide_seen.append("gece")


# late: süre doldu, ampul kendi yandı; ödül çarpanı gider.
func _light(late: bool) -> void:
	mult = 1.0 if late else minf(BEST, 1.0 + SHARE * age)
	phase = Phase.CAUGHT
	age = 0.0
	rest = REST
	_swing = 1.0
	GameManager.lights_out = false
	_crowd.clear()
	var talkers := 0
	for bug: Cockroach in get_tree().get_nodes_in_group(Cockroach.GROUP):
		# Geçen gece kaçamayan böcek eski kapısına değil, şimdi en yakın olana koşsun.
		bug.remove_meta(&"kapi")
		if not bug.can_take_damage():
			continue
		_crowd[bug.get_instance_id()] = true
		if talkers < 4 and randf() < 0.4:
			talkers += 1
			_tag(bug.position + Vector2(0, -26), EXCUSES.pick_random(), Color.WHITE, 1.1)
	AudioManager.play_kes("isik")
	if SettingsManager.get_value(&"flash"):
		_white = 1.0
		_shade = 0.0
	GameManager.request_screen_shake.emit(5.0, 0.18)
	_tag(Vector2(320, 96), "AMPUL KENDİ YANDI: ÖDÜL YOK!" if late else "SUÇÜSTÜ!  x%.1f" % mult, RetroUI.ACCENT_RED if late else RetroUI.ACCENT_AMBER, 1.5, 20)


func _process(delta: float) -> void:
	_screen.visible = is_unlocked() and GameManager.is_gameplay_active() and not GameManager.boss_active
	_clock += delta
	_swing = maxf(0.0, _swing - delta * 1.6)
	_white = maxf(0.0, _white - delta * 4.0)
	# Flaş kapalıysa karanlık 0,3 saniyede yumuşakça çekilir.
	_shade = move_toward(_shade, 1.0 if phase == Phase.DARK else 0.0, delta * (5.0 if phase == Phase.DARK else 3.4))
	for list: Array in [_tags, _lights]:
		for item: Dictionary in list:
			item.age += delta
	_tags = _tags.filter(func(item: Dictionary) -> bool: return item.age < item.life)
	_lights = _lights.filter(func(item: Dictionary) -> bool: return item.age < 1.0)
	_paint_cover()
	_eyes.queue_redraw()
	if _screen.visible:
		_screen.queue_redraw()
	if not GameManager.is_gameplay_active():
		return
	rest = maxf(0.0, rest - delta)
	if phase == Phase.DAY:
		return
	age += delta
	match phase:
		Phase.DARK:
			_gnaw(delta)
			if age >= LONGEST:
				_light(true)
		Phase.CAUGHT:
			if age >= FREEZE:
				phase = Phase.FLEE
				age = 0.0
		Phase.FLEE:
			if age >= ESCAPE:
				phase = Phase.DAY
				if kills >= 3:
					_tag(Vector2(320, 120), "%d BÖCEK, x%.1f ÖDÜL" % [kills, mult], RetroUI.ACCENT_GREEN, 1.6, 15)
				_crowd.clear()


func _paint_cover() -> void:
	_cover.visible = _shade > 0.0
	if not _cover.visible:
		return
	var hand := get_local_mouse_position()
	var spots := PackedVector3Array([Vector3(hand.x + 48.0, hand.y + 48.0, 34.0)])
	for i in SPARKS:
		if i < _lights.size():
			var at: Vector2 = _lights[i].at
			spots.append(Vector3(at.x + 48.0, at.y + 48.0, 90.0 * (1.0 - _lights[i].age)))
		else:
			spots.append(Vector3.ZERO)
	_paper.set_shader_parameter("dark", 0.96 * _shade)
	_paper.set_shader_parameter("spots", spots)


## Karanlıkta ŞLAK bir saniyelik kıvılcım ışığı verir.
func spark(at: Vector2) -> void:
	if phase == Phase.DARK and _lights.size() < SPARKS:
		_lights.append({"at": at, "age": 0.0})


# Başında böcek olan orb kemirilir ama yutulmaz: son ısırık oyuncunundur.
func _gnaw(delta: float) -> void:
	for orb: SlopObject in get_tree().get_nodes_in_group(SlopObject.GROUP):
		if orb.can_take_damage() and get_tree().get_nodes_in_group(Cockroach.GROUP).any(func(bug: Cockroach) -> bool: return bug.position.distance_squared_to(orb.position) < 44.0 * 44.0):
			orb.gnaw(orb.max_hp * GNAW * delta)


# ---------------------------------------------------------------- böcekler

## Gece sürerken böceğin yolunu belirler; true dönerse böcek kendi yolunu yürümez.
static func herd(bug: Cockroach, delta: float) -> bool:
	if one == null or one.phase == Phase.DAY or GameManager.boss_active:
		return false
	return one._herd(bug, delta)


func _herd(bug: Cockroach, delta: float) -> bool:
	# Savrulan, ölü taklidi yapan ve fitili yanan kendi işini bitirir.
	if not bug._scatter.is_zero_approx() or bug._pause > 0.0 or bug._fuse >= 0.0:
		return false
	bug._flight = 0.0
	bug._charging = false
	bug._wave = Vector2.ZERO
	var id := bug.get_instance_id()
	match phase:
		Phase.DARK:
			bug.position = bug.position.move_toward(_hangout(id), PACE * delta)
		Phase.FLEE:
			if not _crowd.has(id):
				return false
			_run_away(bug, delta)
	return true


# Her böceğin karanlıkta oturduğu yer: bir orbun çevresi, orb yoksa masanın ortası.
func _hangout(id: int) -> Vector2:
	var way := Vector2.from_angle(fmod(id * 2.399, TAU))
	var orbs := get_tree().get_nodes_in_group(SlopObject.GROUP)
	if orbs.is_empty():
		return Vector2(320, 175) + way * Vector2(150, 70) * (0.4 + 0.6 * fmod(id * 0.37, 1.0))
	var orb: Node2D = orbs[id % orbs.size()]
	return (orb.position + way * (18.0 + id % 18)).clamp(Vector2(26, 74), Vector2(614, 300))


func _run_away(bug: Cockroach, delta: float) -> void:
	if not bug.has_meta(&"kapi"):
		var from := bug.position
		var door := Vector2(-22.0 if from.x < 320.0 else 662.0, from.y)
		if from.y < absf(door.x - from.x):
			door = Vector2(from.x, -22.0)
		bug.set_meta(&"kapi", door)
		bug.set_meta(&"hiz", clampf(from.distance_to(door) / (ESCAPE - 0.3), 80.0, 260.0))
	var goal: Vector2 = bug.get_meta(&"kapi")
	bug.position = bug.position.move_toward(goal, float(bug.get_meta(&"hiz")) * delta)
	if bug.position.distance_to(goal) < 2.0:
		if escaped.size() < MOST_ESCAPED:
			escaped.append(mini(MAX_SIZE, int(bug.get_meta(&"boy", 0)) + 1))
		bug.remove_from_group(Cockroach.GROUP)
		bug.queue_free()


## Yeni doğan böcek geçen gece kaçanlardansa bir boy büyük gelir.
static func raise(bug: Cockroach) -> void:
	if one != null and one.phase == Phase.DARK and not one.escaped.is_empty():
		bug.grow(one.escaped.pop_back())


## Ezilen böceğin gece ödülü çarpanı.
static func pay(bug: Node2D) -> float:
	if one == null or one.phase not in [Phase.CAUGHT, Phase.FLEE] or not one._crowd.has(bug.get_instance_id()):
		return 1.0
	one._crowd.erase(bug.get_instance_id())
	one.kills += 1
	if one.mult <= 1.0:
		return 1.0
	var now := Engine.get_process_frames()
	if now != one._frame:
		one._frame = now
		one._paid = 0
	one._paid += 1
	if one._paid > PER_BLAST:
		return 1.0
	one._tag(bug.position + Vector2(0, -30), "x%.1f" % one.mult, RetroUI.ACCENT_AMBER, 0.7, 14)
	return one.mult


## Düşman geliş hızı katı; kaçışırken yeni böcek gelmez.
static func spawn_pace() -> float:
	if one == null or one.phase == Phase.DAY:
		return 1.0
	return SPAWN_PACE if one.phase == Phase.DARK else 0.0


# ---------------------------------------------------------------- girdi ve çizim

func _input(event: InputEvent) -> void:
	if not is_unlocked() or not GameManager.is_gameplay_active() or GameManager.is_admin_open or GameManager.boss_active:
		return
	var pulled: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and LAMP_AREA.has_point(_screen.get_local_mouse_position())
	if pulled or event.is_action_pressed(&"isik"):
		toggle()
		get_viewport().set_input_as_handled()


func _tag(at: Vector2, text: String, tint: Color, life: float, size := 9) -> void:
	if _tags.size() < 24:
		_tags.append({"at": at, "text": text, "tint": tint, "life": life, "size": size, "age": 0.0})


func _draw_eyes() -> void:
	if _shade > 0.02:
		for orb: SlopObject in get_tree().get_nodes_in_group(SlopObject.GROUP):
			var pulse := 0.5 + 0.5 * sin(_clock * 3.0 + orb.position.x)
			_eyes.draw_circle(orb.position, orb.data.size.x * 0.62 + 2.0 * pulse, Color(orb.data.color, 0.10 * _shade))
			CastArt.stamp(_eyes, orb.data.art, 0, 0, CastArt.PX, Color(0.6, 0.7, 1.0, (0.26 + 0.10 * pulse) * _shade), orb.position)
		var desk: MelezDesk = get_tree().get_first_node_in_group(MelezDesk.GROUP)
		if desk != null:
			for half in desk.halves:
				_eyes.draw_circle(half.at, 9.0 + 2.0 * sin(_clock * 6.0), Color(MelezDesk.TINT_TOP if half.top else MelezDesk.TINT_LOW, 0.45 * _shade))
		for bug: Cockroach in get_tree().get_nodes_in_group(Cockroach.GROUP):
			_draw_stare(bug)
	if phase == Phase.CAUGHT:
		for bug: Cockroach in get_tree().get_nodes_in_group(Cockroach.GROUP):
			var id := bug.get_instance_id()
			var top := bug.position + Vector2(0, -bug.body_radius() - 8.0)
			if id % 3 == 0:
				CastArt.stamp(_eyes, "orb_tost", 0, 0, CastArt.PX * 0.42, Color.WHITE, bug.position + Vector2(9, -3))
			_eyes.draw_string_outline(RetroUI.TITLE_FONT, top + Vector2(-20, 0), "!", HORIZONTAL_ALIGNMENT_CENTER, 40, 16, 5, RetroUI.INK_BLACK)
			_eyes.draw_string(RetroUI.TITLE_FONT, top + Vector2(-20, 0), "!", HORIZONTAL_ALIGNMENT_CENTER, 40, 16, RetroUI.ACCENT_RED)
	if _white > 0.0:
		_eyes.draw_rect(Rect2(-48, -48, 736, 456), Color(1, 1, 1, _white))
	for item in _tags:
		var fade := clampf((item.life - item.age) / 0.25, 0.0, 1.0)
		var at: Vector2 = item.at + Vector2(-150, -12.0 * item.age / item.life)
		at.x = clampf(at.x, -100.0, 440.0)
		_eyes.draw_string_outline(RetroUI.TITLE_FONT, at, item.text, HORIZONTAL_ALIGNMENT_CENTER, 300, item.size, 5, Color(RetroUI.INK_BLACK, fade))
		_eyes.draw_string(RetroUI.TITLE_FONT, at, item.text, HORIZONTAL_ALIGNMENT_CENTER, 300, item.size, Color(item.tint, fade))


# Karanlıkta yalnız gözler: ara sıra kırpar, imlece bakar. Büyüyen böceğin gözü kırmızıdır.
func _draw_stare(bug: Cockroach) -> void:
	var beat := fmod(_clock * 0.7 + bug.get_instance_id() * 0.317, 2.3)
	if beat < 0.12:
		return
	var wide := clampf(bug.body_radius() * 0.34, 2.6, 8.0)
	var tint := Color("ff5a4a") if int(bug.get_meta(&"boy", 0)) > 0 else Color("f6f1c4")
	var look := bug.position.direction_to(_eyes.get_local_mouse_position())
	for side: float in [-1.0, 1.0]:
		var eye := bug.position + Vector2(side * wide, -bug.body_radius() * 0.25)
		_eyes.draw_circle(eye, wide * 0.72, Color(tint, _shade))
		_eyes.draw_circle(eye + look * wide * 0.3, wide * 0.32, Color(RetroUI.INK_BLACK, _shade))


# Tavandan sarkan ampul: zinciri çekince ışık kapanır. Altında tuşu, karanlıkta biriken çarpanı yazar.
func _draw_lamp() -> void:
	var dark := phase == Phase.DARK
	var ready := phase == Phase.DAY and rest <= 0.0
	var angle := 0.35 * _swing * sin(_clock * 13.0)
	_screen.draw_set_transform(LAMP, angle)
	_screen.draw_line(Vector2.ZERO, Vector2(0, 12), RetroUI.INK_BLACK, 4.0)
	_screen.draw_line(Vector2.ZERO, Vector2(0, 12), Color("8f8aa3"), 2.0)
	if not dark and ready:
		_screen.draw_circle(Vector2(0, 21), 15.0 + sin(_clock * 4.0), Color(1.0, 0.85, 0.35, 0.22))
	_screen.draw_circle(Vector2(0, 21), 8.5, RetroUI.INK_BLACK)
	_screen.draw_circle(Vector2(0, 21), 6.8, Color("3a3650") if dark else (Color("ffe27a") if ready else Color("a59a6e")))
	if not dark:
		_screen.draw_circle(Vector2(-2, 19), 2.0, Color.WHITE)
	_screen.draw_colored_polygon(PackedVector2Array([Vector2(-6, 9), Vector2(6, 9), Vector2(15, 18), Vector2(-15, 18)]), RetroUI.INK_BLACK)
	_screen.draw_colored_polygon(PackedVector2Array([Vector2(-5, 10), Vector2(5, 10), Vector2(12, 16.5), Vector2(-12, 16.5)]), RetroUI.ACCENT_RED)
	_screen.draw_line(Vector2(11, 17), Vector2(11, 30), Color("d8cfb8"), 1.0)
	_screen.draw_circle(Vector2(11, 31), 2.6, RetroUI.INK_BLACK)
	_screen.draw_circle(Vector2(11, 31), 1.6, RetroUI.ACCENT_AMBER)
	if rest > 0.0 and not dark:
		_screen.draw_arc(Vector2(0, 21), 11.0, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - rest / REST), 24, RetroUI.ACCENT_AMBER, 2.0)
	_screen.draw_set_transform(Vector2.ZERO)
	if dark:
		var left := LONGEST - age
		var hurry := left < 3.0 and fmod(_clock, 0.3) < 0.15
		_write(Vector2(434, 48), "x%.1f" % minf(BEST, 1.0 + SHARE * age), 17, RetroUI.ACCENT_RED if hurry else RetroUI.ACCENT_AMBER)
		_write(Vector2(434, 60), "%d sn sonra yanar" % ceili(left), 8, RetroUI.ACCENT_RED if left < 3.0 else Color.WHITE)
	else:
		_write(Vector2(434, 44), "[%s]" % SettingsManager.key_name(&"isik") if rest <= 0.0 else "%d" % ceili(rest), 8, Color.WHITE)
		if ready and "gece" not in GameManager.guide_seen and fmod(_clock, 0.9) < 0.65:
			_write(Vector2(434, 57), "IŞIĞI KAPAT", 10, RetroUI.ACCENT_AMBER)


func _write(at: Vector2, text: String, size: int, tint: Color) -> void:
	_screen.draw_string_outline(RetroUI.TITLE_FONT, at, text, HORIZONTAL_ALIGNMENT_CENTER, 100, size, 5, RetroUI.INK_BLACK)
	_screen.draw_string(RetroUI.TITLE_FONT, at, text, HORIZONTAL_ALIGNMENT_CENTER, 100, size, tint)
