extends Node2D
## Oyun alanı bir mahalle internet kafesinin masasıdır: örtü, çay izi, kırıntı ve bantlanmış not.
## Renkler ve notun yazısı WorldData'dan gelir.

const STAINS := [Vector2(118, 236), Vector2(512, 118), Vector2(470, 262)]
var _phase := 0.0
var _fade := 1.0
var _transition: Tween
var _backdrop := Backdrop.new()


func _ready() -> void:
	z_index = 0
	var back := Node2D.new()
	back.z_index = -10
	add_child(back)
	back.draw.connect(_draw_desk.bind(back))
	var fan := Node2D.new()
	fan.name = "Fan"
	fan.z_index = -9
	add_child(fan)
	fan.draw.connect(_draw_fan.bind(fan))
	GameManager.world_changed.connect(_change_desk.bind(back))
	_backdrop.z_index = -10
	add_child(_backdrop)
	SettingsManager.changed.connect(_change_backdrop.bind(back))
	_change_backdrop(Backdrop.key(1), null, back)
	# KES-YAPIŞTIR: yarımlar ve melezler.
	var glue := MelezDesk.new()
	glue.name = "MelezDesk"
	add_child(glue)
	# GECE BASKINI ve ARAYÜZÜ KES: kartları alınana kadar görünmezler.
	var night := NightRaid.new()
	night.name = "NightRaid"
	add_child(night)
	var scissors := HudCut.new()
	scissors.name = "HudCut"
	add_child(scissors)
	# En sona eklenir: tuşları diğer pencerelerden önce görür.
	var guide := preload("res://scripts/bittekin_ui.gd").new()
	guide.name = "BittekinUI"
	add_child(guide)
	# İlk run'da imleci yakalar; kepenk açılırken run_transition_ui.gd başlatır.
	var meet := preload("res://scripts/bittekin_meet.gd").new()
	meet.name = "BittekinMeet"
	add_child(meet)
	var visit := preload("res://scripts/bittekin_visit.gd").new()
	visit.name = "BittekinVisit"
	add_child(visit)
	var panel := preload("res://scripts/bittekin_panel_ui.gd").new()
	panel.name = "BittekinPanelUI"
	panel.guide = guide
	panel.visit = visit
	add_child(panel)
	# Açılış filmi; ana menü oynatır (main_menu_ui.gd).
	var film := preload("res://scripts/opening_film.gd").new()
	film.name = "OpeningFilm"
	add_child(film)
	# Görülen filmler ve anlatılanlar yeniden oynar.
	var cinema := preload("res://scripts/replay_ui.gd").new()
	cinema.opening = film
	cinema.talks = guide.heard
	cinema.replay = func(id: String) -> void:
		if id == meet.TOPIC:
			meet.play(true)
		else:
			guide.present(id, true)
	cinema.busy = func() -> bool: return GameManager.guide_open or GameManager.bit_show
	add_child(cinema)
	# En sonda kalmalı: kod yazılırken tuşlar başka hiçbir pencereye gitmez.
	var lock := preload("res://scripts/admin_lock_ui.gd").new()
	lock.name = "AdminLockUI"
	add_child(lock)


# Seçilen arkaplan masanın yerine geçer; pervane gölgesi yalnız masaya düşer.
func _change_backdrop(key: StringName, _value: Variant, back: Node2D) -> void:
	if key != Backdrop.key(1):
		return
	var id := Backdrop.picked(1)
	var desk := id == "masa"
	back.visible = desk
	(get_node("Fan") as Node2D).visible = desk
	_backdrop.visible = not desk
	_backdrop.show_id(id)


func _change_desk(_world: WorldData, back: Node2D) -> void:
	back.queue_redraw()
	if _transition != null:
		_transition.kill()
	back.modulate = Color(1.6, 1.6, 1.6)
	_transition = create_tween()
	_transition.tween_property(back, "modulate", Color.WHITE, 0.4).set_trans(Tween.TRANS_SINE)


func _process(delta: float) -> void:
	_phase = fmod(_phase + delta * 0.55, TAU)
	(get_node("Fan") as Node2D).queue_redraw()


# Tavandaki pervanenin örtüye düşen gölgesi.
func _draw_fan(fan: Node2D) -> void:
	var center := Vector2(320, 150)
	for i in 4:
		var a := _phase + i * TAU / 4
		fan.draw_colored_polygon(PackedVector2Array([
			center + Vector2.from_angle(a - 0.5) * 22, center + Vector2.from_angle(a - 0.13) * 330,
			center + Vector2.from_angle(a + 0.16) * 330, center + Vector2.from_angle(a + 0.5) * 22]), Color(0.05, 0.02, 0.08, 0.10))
	fan.draw_circle(center, 26, Color(0.05, 0.02, 0.08, 0.10))


func _draw_desk(desk: Node2D) -> void:
	var world := GameManager.current_world
	RetroUI.draw_cloth(desk, Rect2(-48, -48, 768, 480))
	var line := world.desk_stripe.lightened(0.10)
	for i in STAINS.size():
		var at: Vector2 = STAINS[i]
		desk.draw_arc(at, 17, 0.4 * i, 0.4 * i + 5.4, 40, Color(line, 0.75), 3)
		desk.draw_arc(at + Vector2(1, 1), 13, 2.0 + i, 5.6 + i, 30, Color(line, 0.4), 1)
	# Simit kırıntıları.
	for i in 46:
		var crumb := Vector2(fmod(i * 137.5, 620.0) + 10, fmod(i * 83.3 + 40.0, 250.0) + 60)
		desk.draw_rect(Rect2(crumb.round(), Vector2(1 + i % 2, 1)), Color(line, 0.9))
	if world.desk_note.is_empty():
		return
	# Bantlanmış not, sol altta.
	desk.draw_set_transform(Vector2(62, 300), -0.09)
	var paper := world.desk_stripe.lerp(RetroUI.PANEL_BEIGE, 0.24)
	desk.draw_rect(Rect2(-46, -20, 96, 44), Color(world.desk_color.darkened(0.35), 0.6))
	desk.draw_rect(Rect2(-48, -22, 96, 44), paper)
	desk.draw_rect(Rect2(-16, -28, 32, 10), Color(world.tape_color, 0.28))
	var lines := world.desk_note.split("\n")
	for i in lines.size():
		desk.draw_string(ThemeDB.fallback_font, Vector2(-46, -8 + i * 11), lines[i], HORIZONTAL_ALIGNMENT_CENTER, 92, 8, world.desk_color.darkened(0.2))
	desk.draw_set_transform(Vector2.ZERO)
