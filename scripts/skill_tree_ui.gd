extends CanvasLayer

const PixelUI := preload("res://scripts/pixel_ui.gd")

const Art := preload("res://scripts/pixel_art.gd")
const CARD := Vector2(42, 32)
const SHORT := {
	"click_damage": "6. Prmk", "winrar": "WinRAR", "cdrom_surucu": "CD-ROM",
	"run_duration": "Wi-Fi", "orb_count": "Çiftlik", "orb_respawn": "F5",
	"turbo_tusu": "Turbo", "tts_spam": "TTS", "swarm_it": "Swarm",
	"korumasiz_hoparlor": "Ses", "helikopter_cocuk": "Heli", "deepfake": "Fake",
	"slop_luck": "Şans", "chat_gercek_mi": "Chat", "unreal_prompt": "4K",
	"crt_degauss": "CRT", "six_consoles": "6 Kons.", "halusinasyon_font": "AI Font",
}
const LOCKED := Color("485165")
const READY := Color("69f5ad")
const MAXED := Color("74bfff")
const WAITING := Color("c0c9db")
const GOLD := Color("ffd374")

var _window := Control.new()
var _canvas := Control.new()
var _map := Button.new()
var _root: UpgradeData

var _panel := Panel.new()
var _balance := Label.new()
var _title := Label.new()
var _status := Label.new()
var _description := Label.new()
var _hint := Label.new()
var _cards: Dictionary[String, Button] = {}
var _links: Dictionary[String, Line2D] = {}
var _by_id: Dictionary[String, UpgradeData] = {}
var _selected: UpgradeData


func _ready() -> void:
	_panel.add_theme_stylebox_override("panel", PixelUI.frame(Color("090f1bf5")))
	_panel.size = Vector2(640, 360)
	add_child(_panel)
	_rect(Vector2.ZERO, Vector2(640, 28), Color("171f31"))
	var heading := Label.new()
	_label(heading, Vector2(12, 2), Vector2(150, 24), 12)
	heading.text = "MEME SKILL TREE"
	_label(_balance, Vector2(170, 2), Vector2(176, 24), 12)
	_balance.modulate = READY
	_nav(_map, "DONANIM [M]", 368, 110, func() -> void: GameManager.is_hardware_map_open = true)
	_nav(Button.new(), "SLOPDEX [I]", 484, 100, func() -> void: GameManager.is_slopdex_open = true)
	_nav(Button.new(), "X", 590, 40, _close)
	_window.position = Vector2(10, 32)
	_window.size = Vector2(620, 272)
	_window.clip_contents = true
	_panel.add_child(_window)
	_canvas.name = "TreeCanvas"
	_canvas.size = _window.size
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_window.add_child(_canvas)

	_rect(Vector2(4, 306), Vector2(632, 52), Color("1b2439"))
	_label(_title, Vector2(14, 308), Vector2(286, 16), 11)
	_label(_status, Vector2(300, 308), Vector2(326, 16), 11)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_label(_description, Vector2(14, 324), Vector2(612, 16), 10)
	_description.modulate = Color("d0daef")
	_label(_hint, Vector2(14, 340), Vector2(612, 15), 10)
	_hint.modulate = Color("86b6cf")
	for data in GameManager.get_upgrades():
		_by_id[data.id] = data
		if data.required_upgrade_id.is_empty():
			_root = data
	for data: UpgradeData in _by_id.values():
		_add_card(data)
	GameManager.hardware_map_unlocked.connect(_show_unlock)
	GameManager.skill_tree_changed.connect(_set_open)
	GameManager.storage_changed.connect(_on_storage_changed)
	GameManager.upgrades_changed.connect(_refresh)
	GameManager.glove_changed.connect(_refresh.unbind(1))
	_set_open(GameManager.is_skill_tree_open)


func _nav(button: Button, caption: String, x: int, width: int, action: Callable) -> void:
	PixelUI.button(button)
	button.add_theme_font_size_override("font_size", 11)
	button.position = Vector2(x, 3)
	button.text = caption
	button.size = Vector2(width, 22)
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(action)
	_panel.add_child(button)


func _rect(pos: Vector2, extent: Vector2, color: Color) -> void:
	var rect := Panel.new()
	rect.position = pos
	rect.size = extent
	rect.add_theme_stylebox_override("panel", PixelUI.frame(color))
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(rect)


func _label(label: Label, pos: Vector2, extent: Vector2, font_size: int) -> void:
	label.add_theme_font_size_override("font_size", font_size)
	label.position = pos
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(label)
	label.size = extent


func _add_card(data: UpgradeData) -> void:
	var parent: UpgradeData = _by_id.get(data.required_upgrade_id)
	if parent != null:
		var line := Line2D.new()
		var start := parent.tree_position + CARD * 0.5
		var end := data.tree_position + CARD * 0.5
		var mid := roundf((start.x + end.x) * 0.5)
		line.points = PackedVector2Array([start, Vector2(mid, start.y), Vector2(mid, end.y), end])
		if parent.effect_type == "unlock_glove":
			var fork := roundf((start.y + end.y) * 0.5)
			line.points = PackedVector2Array([start, Vector2(start.x, fork), Vector2(end.x, fork), end])
		line.width = 2.0
		line.show_behind_parent = true
		_canvas.add_child(line)
		_links[data.id] = line

	var button := Button.new()
	button.position = data.tree_position
	button.size = CARD
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 9)
	button.add_theme_constant_override("line_spacing", 0)
	button.pressed.connect(_buy.bind(data))
	button.mouse_entered.connect(_inspect.bind(data))
	_canvas.add_child(button)
	_cards[data.id] = button
	var path := ""
	if data.effect_type == "unlock_glove":
		var glove := GameManager.get_glove(data.id.trim_prefix("glove_"))
		if glove != null:
			path = glove.sprite_path
	elif data.effect_type in ["companion_ps2", "companion_twitch_mod"]:
		path = "res://assets/sprites/gloves/%s.png" % data.id
	if not path.is_empty():
		var icon := TextureRect.new()
		icon.texture = Art.texture(path)
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.size = Vector2(16, 16)
		icon.position = Vector2(13, 2)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(icon)


func _close() -> void:
	GameManager.is_skill_tree_open = false


func _exit_tree() -> void:
	_close()


func _set_open(open: bool) -> void:
	visible = open
	if open:
		_selected = _root
		_refresh()


func _show_unlock() -> void:
	_status.text = "DONANIM [M] açıldı!"
	_status.modulate = READY


func _on_storage_changed(_current: float, _capacity: float) -> void:
	if visible:
		_refresh()


func _refresh() -> void:
	_balance.text = "%s / %s" % [GameManager.format_bytes(GameManager.current_bytes), GameManager.storage_limit_text()]
	_map.visible = GameManager.is_hardware_map_unlocked
	for data: UpgradeData in _by_id.values():
		var level := GameManager.get_upgrade_level(data.id)
		var locked := not GameManager.is_upgrade_unlocked(data)
		var hardware := data.effect_type == "unlock_hardware_map" and GameManager.is_hardware_map_unlocked
		var shown := GameManager.debug_reveal_all_upgrades or level > 0 or not locked or hardware
		var button := _cards[data.id]
		button.visible = shown
		var maxed := level >= data.max_level or hardware
		var available := GameManager.can_buy_upgrade(data)
		var color := LOCKED if locked else WAITING
		var state := "%d/%d" % [level, data.max_level]
		if maxed:
			color = MAXED
			state = "MAX"
		elif available:
			color = READY
		var wearable := data.effect_type == "unlock_glove" and level > 0
		var equipped := wearable and data.id == "glove_" + GameManager.equipped_glove_id
		if wearable:
			color = GOLD if equipped else MAXED
			state = "TAKILI" if equipped else "TAK"
		if _links.has(data.id):
			var line := _links[data.id]
			line.visible = shown and (not locked or GameManager.debug_reveal_all_upgrades)
			line.default_color = color
		button.text = "%s\n%s" % [SHORT.get(data.id, ""), state]
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if available or (wearable and not equipped) else Control.CURSOR_ARROW
		PixelUI.button(button, color, Color("121a2b").lerp(color, 0.11))
		button.add_theme_color_override("font_color", WAITING if color == LOCKED else color)
		button.add_theme_color_override("font_hover_color", Color.WHITE)
	if _selected != null:
		_inspect(_selected if _cards[_selected.id].visible else _root)


func _effect_text(data: UpgradeData, level: int) -> String:
	match data.effect_type:
		"orb_count":
			var count := GameManager.max_active_orbs
			var next := "  →  %d" % (count + int(data.effect_value)) if level < data.max_level else ""
			return "Maksimum Orb   %d%s" % [count, next]
		"orb_respawn":
			var delay := GameManager.orb_respawn_time
			var next := "  →  %.2f sn" % maxf(0.25, delay - data.effect_value) if level < data.max_level else ""
			return "Yeniden doğma   %.2f sn%s" % [delay, next]
		"max_storage":
			return "Depo kapasitesi   " + GameManager.storage_limit_text()
		"run_duration":
			return "Tur süresi   %.1f sn" % GameManager.max_run_duration
		"magnet_radius", "magnet_power":
			return "Mıknatıs yarıçapı   %d px" % GameManager.magnet_radius
		"crit_chance", "crit_damage", "ai_font_crit":
			return "Kritik şansı   %d%%     /     Kritik hasar   %.2fx     /     AI Font   %d" % [
				roundi(GameManager.crit_chance * 100), GameManager.crit_multiplier, GameManager.ai_font_crit_level]
		"slop_luck":
			return "Slop şansı   %.2fx" % GameManager.slop_luck
		"double_drop":
			return "Çift Byte şansı   %d%%" % roundi(GameManager.double_drop_chance * 100)
		"swarm_count":
			return "Bot sayısı   %d" % GameManager.swarm_count
		"unlock_hardware_map":
			return "Donanım Haritası [M] açık" if GameManager.is_hardware_map_unlocked else "Gereken seviye   WinRAR 2/6"
	return "Tokat hasarı   %.2f     /     Vuruş aralığı   %.2f sn" % [GameManager.click_damage, GameManager.hold_attack_interval]


func _inspect(data: UpgradeData) -> void:
	_selected = data
	var level: int = GameManager.get_upgrade_level(data.id)
	_title.text = "%s   %d/%d" % [data.title, level, data.max_level]
	_description.text = data.description
	_hint.text = _effect_text(data, level)
	if data.effect_type == "unlock_glove":
		var item := GameManager.get_glove(data.id.trim_prefix("glove_"))
		if item != null:
			_hint.text = "Eldivenler   /   Hasar +%s    Hız %+d%%    Kritik +%d%%    Kritik hasar +%.2fx    Byte +%d%%" % [
				String.num(item.damage_bonus, 1), roundi(item.attack_speed_bonus * 100.0),
				roundi(item.crit_chance_bonus * 100.0), item.crit_damage_bonus, roundi(item.byte_mult_bonus * 100.0)]
	elif data.effect_type == "companion_ps2":
		_hint.text = "Eldivenler   /   En yakın hedefe saldırır. Her seviyede daha hızlı ve güçlü vurur."
	elif data.effect_type == "companion_twitch_mod":
		_hint.text = "Eldivenler   /   Canı en yüksek hedefe saldırır. Her seviyede daha hızlı ve güçlü vurur."
	var cost: String = GameManager.format_bytes(GameManager.get_upgrade_cost(data))
	_status.modulate = GOLD
	if data.effect_type == "unlock_glove" and level > 0:
		var glove := GameManager.get_glove(data.id.trim_prefix("glove_"))
		if glove != null:
			_description.text = glove.description
			_status.text = "[Su an takili]" if glove.id == GameManager.equipped_glove_id else "[Tikla: Tak]"
			_status.modulate = glove.accent_color
	elif level >= data.max_level or (data.effect_type == "unlock_hardware_map" and GameManager.is_hardware_map_unlocked):
		_status.text = "Maksimum seviye"
	elif not GameManager.is_upgrade_unlocked(data):
		var parent: UpgradeData = _by_id.get(data.required_upgrade_id)
		var requirement := parent.title if parent != null else data.required_upgrade_id
		if data.effect_type == "unlock_hardware_map":
			requirement += " 2/6"
		_status.text = "Önce %s al   ·   %s" % [requirement, cost]
	elif not GameManager.debug_infinite_storage and GameManager.get_upgrade_cost(data) > GameManager.max_storage:
		_status.text = "Depoyu büyüt   ·   %s" % cost
	elif GameManager.can_buy_upgrade(data):
		_status.text = "Satın almak için tıkla   ·   %s" % cost
		_status.modulate = READY
	else:
		_status.text = "Yetersiz Byte   ·   %s" % cost


func _buy(data: UpgradeData) -> void:
	_inspect(data)
	if data.effect_type == "unlock_glove" and GameManager.get_upgrade_level(data.id) > 0:
		GameManager.equip_glove(data.id.trim_prefix("glove_"))
		return
	GameManager.buy_upgrade(data)
