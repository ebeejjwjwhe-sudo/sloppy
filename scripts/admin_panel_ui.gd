extends CanvasLayer

const AdminLock := preload("res://scripts/admin_lock_ui.gd")
const RED := RetroUI.ACCENT_RED
const GREEN := RetroUI.ACCENT_GREEN

var _panel := Panel.new()
var _free: Button
var _reveal: Button
var _storage: Button
var _freeze: Button
var _god: Button
var _guards: Button
var _reset: Button
var _confirm := Timer.new()


func _ready() -> void:
	hide()
	_panel.position = Vector2(378, 1)
	_panel.size = Vector2(254, 358)
	var bar := RetroUI.dress_window(_panel, "DEBUG_BIOS.SYS  [F1]", true, RetroUI.HEADER_DARK, true)
	RetroUI.close_button(bar).pressed.connect(close)
	add_child(_panel)
	_button("+100 XP", 10, 0, 66, GameManager.add_xp.bind(100.0))
	_button("+5 JP", 80, 0, 46, GameManager.debug_add_jp)
	_button("Altin Orb Dogur", 130, 0, 114, GameManager.debug_golden_requested.emit)
	_button("SURUM +1", 10, 1, 50, GameManager.debug_set_prestige.bind(1))
	_button("+1 KB", 64, 1, 46, GameManager.add_bytes.bind(1024.0))
	_button("+10 KB", 114, 1, 50, GameManager.add_bytes.bind(10240.0))
	_button("Depo Doldur", 168, 1, 76, _fill)
	for travel: Button in [_button("W2", 10, 2, 29, _travel.bind(GameManager.CHAPTER_2)), _button("W3", 42, 2, 29, _travel.bind(GameManager.CHAPTER_3)), _button("W4", 74, 2, 29, _travel.bind(GameManager.CHAPTER_4)), _button("W5", 106, 2, 29, _travel.bind(GameManager.CHAPTER_5))]:
		travel.add_theme_color_override("font_color", RetroUI.ACCENT_AMBER)
	_guards = _button("Gardiyan Oldur", 139, 2, 105, _kill_guards)
	_free = _button("", 10, 3, 234, _toggle_free)
	_storage = _button("", 10, 4, 115, _toggle_storage)
	_reveal = _button("", 129, 4, 115, _toggle_reveal)
	_freeze = _button("", 10, 5, 115, _toggle_freeze)
	_god = _button("", 129, 5, 115, _toggle_god)
	_button("Raid Sniper Cagir", 10, 6, 112, _sniper)
	_button("Rage Fullle", 126, 6, 118, GameManager.add_rage.bind(100.0))
	_button("Boss Bari %96", 10, 7, 112, _short_timer)
	_button("Can %10'a In", 10, 9, 112, GameManager.debug_low_hp)
	_button("Can Fullle", 126, 9, 118, _heal)
	_button("Skinleri Ac", 126, 7, 68, GameManager.debug_unlock_skins)
	_button("Giydir", 198, 7, 46, GameManager.debug_wear_random)
	_button("Rastgele Slopdex", 10, 8, 112, GameManager.debug_discover)
	_button("Turu Bitir (HUB)", 126, 8, 118, GameManager.end_run.bind("manual"))
	_button("4 Bocek", 10, 10, 50, _roaches.bind(true))
	_button("Yenil +1", 64, 10, 58, _lose)
	_button("Bocek Temizle", 126, 10, 118, _roaches.bind(false))
	_button("Boss Baslat", 10, 11, 76, _start_boss)
	_button("-%1 HP", 90, 11, 46, _damage_boss.bind(0.01))
	_button("-%10 HP", 140, 11, 50, _damage_boss.bind(0.1))
	_button("-%35 HP", 194, 11, 50, _damage_boss.bind(0.35))
	_button("+3 Anahtar", 10, 12, 70, _token)
	_button("+100", 84, 12, 38, _token.bind(100))
	_reset = _button("Save Sifirla", 126, 12, 118, _request_reset)
	_button("Kaos", 10, 13, 42, _chaos)
	_button("Bittekin", 56, 13, 66, GameManager.debug_replay_guide)
	_button("Tum Skinleri Sifirla", 126, 13, 118, GameManager.debug_clear_skins)
	_button("0101 Seridi Cagir", 10, 14, 112, _block.bind(CodeBlock.Kind.BITS))
	_button("Bozuk RAM Cagir", 126, 14, 118, _block.bind(CodeBlock.Kind.RAM))
	_button("ZIP Bombasi Cagir", 10, 15, 112, _block.bind(CodeBlock.Kind.ZIP))
	_button("Kapasitor Cagir", 126, 15, 118, _special.bind(SpecialEnemy.Species.CAPACITOR))
	_button("Null Pointer Cagir", 10, 16, 112, _special.bind(SpecialEnemy.Species.NULL_POINTER))
	_button("Firewall Cagir", 126, 16, 118, _special.bind(SpecialEnemy.Species.FIREWALL))
	GameManager.boss_victory.connect(close.unbind(1))
	_reset.add_theme_color_override("font_color", RED.lightened(0.25))
	add_child(_confirm)
	_confirm.one_shot = true
	_confirm.timeout.connect(_cancel_reset)
	GameManager.progress_restored.connect(_refresh)
	_refresh()


func _button(caption: String, x: int, row: int, width: int, action: Callable) -> Button:
	var button := Button.new()
	RetroUI.apply_button(button, Color.TRANSPARENT, true)
	button.add_theme_font_size_override("font_size", 10)
	button.text = caption
	button.position = Vector2(x, roundf(22 + row * 19.5))
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.pressed.connect(action)
	_panel.add_child(button)
	button.size = Vector2(width, 18)
	return button


func _input(event: InputEvent) -> void:
	if AdminLock.unlocked and event is InputEventKey and event.keycode == KEY_F1 and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		visible = not visible
		GameManager.is_admin_open = visible
		_cancel_reset()
		if visible:
			_refresh()


func _exit_tree() -> void:
	if GameManager.is_admin_open:
		GameManager.is_admin_open = false


func close() -> void:
	hide()
	GameManager.is_admin_open = false


func _special(which: SpecialEnemy.Species) -> void:
	if GameManager.boss_active:
		return
	close()
	GameManager.start_run()
	get_tree().call_group(CockroachSpawner.GROUP, "debug_special", which)


func _block(kind: CodeBlock.Kind) -> void:
	if GameManager.boss_active:
		return
	close()
	GameManager.start_run()
	get_tree().call_group(&"code_block_spawners", "debug_spawn", kind)


func _chaos() -> void:
	if GameManager.boss_active:
		return
	close()
	GameManager.start_run()
	if GameManager.is_gameplay_active():
		GameManager.chaos_wave_requested.emit()


func _short_timer() -> void:
	close()
	GameManager.start_run()
	if GameManager.is_gameplay_active() and not GameManager.boss_active:
		GameManager.add_boss_progress(0.96 - GameManager.boss_progress)


func _start_boss() -> void:
	GameManager.start_run()
	GameManager.start_boss_fight()
	close()


func _damage_boss(ratio: float) -> void:
	var king := get_tree().get_first_node_in_group(&"boss") as BossCockroach
	if king != null:
		king.take_damage(king.max_hp * ratio, true, false, false, true)


# Boss'un %10'da çağırdığı iki korumayı öldürür; kalkan iner.
func _kill_guards() -> void:
	var king := get_tree().get_first_node_in_group(&"boss") as BossCockroach
	var killed := king.debug_kill_guards() if king != null else 0
	_guards.text = "%d gardiyan oldu!" % killed if killed > 0 else "Gardiyan yok"
	var note := create_tween()
	note.tween_interval(1.2)
	note.tween_callback(_guards.set_text.bind("Gardiyanlari Oldur"))


# Bölüm 2'yi kalıcı açar (ana menüdeki düğme de gelir) ve hemen geçer.
func _travel(chapter: String) -> void:
	GameManager.chapter2_unlocked = true
	GameManager.open_chapter(chapter)


func _token(count := 3) -> void:
	GameManager.boss_tokens += count
	GameManager.keys_changed.emit(GameManager.boss_tokens)
	GameManager.save_game()


# Boss'a yenilmis sayar: zorluk ayarlarini oynamadan acmak icin.
func _lose() -> void:
	GameManager.count_boss_loss()
	GameManager.save_game()


func _sniper() -> void:
	var spawner := get_tree().get_first_node_in_group(CockroachSpawner.GROUP) as CockroachSpawner
	if spawner != null:
		spawner.request_sniper()


func _roaches(spawn: bool) -> void:
	var spawner := get_tree().get_first_node_in_group(CockroachSpawner.GROUP) as CockroachSpawner
	if spawner != null:
		if spawn:
			spawner.debug_spawn()
		else:
			spawner.clear_roaches()


func _heal() -> void:
	GameManager.heal_player(GameManager.max_hp)


func _fill() -> void:
	GameManager.add_bytes(GameManager.max_storage - GameManager.current_bytes)


func _toggle_free() -> void:
	GameManager.debug_free_upgrades = not GameManager.debug_free_upgrades
	GameManager.upgrades_changed.emit()
	_refresh()


func _toggle_reveal() -> void:
	GameManager.debug_reveal_all_upgrades = not GameManager.debug_reveal_all_upgrades
	GameManager.upgrades_changed.emit()
	_refresh()


func _toggle_storage() -> void:
	GameManager.debug_infinite_storage = not GameManager.debug_infinite_storage
	if not GameManager.debug_infinite_storage:
		GameManager.current_bytes = minf(GameManager.current_bytes, GameManager.max_storage)
		GameManager.save_game()
	GameManager.storage_changed.emit(GameManager.current_bytes, GameManager.max_storage)
	_refresh()


func _toggle_freeze() -> void:
	GameManager.debug_freeze_timer = not GameManager.debug_freeze_timer
	_refresh()


func _toggle_god() -> void:
	GameManager.debug_god_mode = not GameManager.debug_god_mode
	if GameManager.debug_god_mode:
		_heal()
	_refresh()


func _refresh() -> void:
	_state(_free, "Ucretsiz Upgrade", GameManager.debug_free_upgrades)
	_state(_reveal, "Tum Agac", GameManager.debug_reveal_all_upgrades)
	_state(_storage, "Sinirsiz Depo", GameManager.debug_infinite_storage)
	_state(_freeze, "Can Akmasin", GameManager.debug_freeze_timer)
	_state(_god, "Sinirsiz Can", GameManager.debug_god_mode)


func _state(button: Button, caption: String, enabled: bool) -> void:
	button.text = caption + (": ON" if enabled else ": OFF")
	button.add_theme_color_override("font_color", GREEN if enabled else RetroUI.TEXT_LIGHT)


func _request_reset() -> void:
	if _confirm.is_stopped():
		_reset.text = "Onayla?"
		_confirm.start(3.0)
	else:
		_cancel_reset()
		GameManager.reset_save()


func _cancel_reset() -> void:
	_confirm.stop()
	_reset.text = "Save Sifirla"
