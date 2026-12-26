extends "res://scripts/menu_ui.gd"
## World 2 turunun arayüzü: üstte para, dalga ve ısı; vincin kancaları; altta prompt'un yolu ve yetenekler; Slopgram akışı.

const Lines := preload("res://scripts/td/td_lines.gd")
const Icons := preload("res://scripts/upgrade_icons.gd")
const BAR_Y := 318.0
## Prompt şeridindeki bir kat.
const STEP := Vector2(39, 38)
const CHAT_TIME := 4.5
## Olayın ne yapılacağını söyleyen satırı bu kadar durur.
const HINT_TIME := 4.5
const GOLD := Color("ffb53a")

var game: TdGame

var _scrap: Label
var _wave: Button
var _speed: Button
var _auto: Button
var _quit: Button
var _roll: Button
var _oc: Button
var _drop: Button
var _aim: Button
var _lanes: Dictionary[int, Button] = {}
var _paint := Control.new()
## Olayın kendisi, afişi, fişi ve bildirimler: düğmelerin de üstünde ama çubukların arasında kalır.
var _stage := Control.new()
var _clock := 0.0
var _chat: Array[Dictionary] = []
## Prompt şeridi: her katın aldığı şarj, sonda cevap.
var _track: Array = []


func _ready() -> void:
	_paint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_paint.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_paint.draw.connect(_draw_live)
	_panel(Rect2(0, 0, 640, 21), RetroUI.make_inset_style()).mouse_filter = Control.MOUSE_FILTER_STOP
	_panel(Rect2(0, 314, 640, 46), RetroUI.make_inset_style()).mouse_filter = Control.MOUSE_FILTER_STOP
	_scrap = _label("", Rect2(8, 2, 110, 17), 10, GREEN, false)
	_wave = _slim("", Rect2(120, 2, 220, 17), game.call_early, 9)
	_speed = _slim("", Rect2(498, 2, 34, 17), game.cycle_speed, 9)
	_auto = _slim("OTO", Rect2(535, 2, 48, 17), game.toggle_auto, 9)
	_quit = _slim("ÇIK", Rect2(586, 2, 50, 17), game.give_up, 9)
	_roll = _slim("", Rect2(26, 184, 118, 17), game.reroll, 8)
	_oc = _slim("", Rect2(512, BAR_Y, 61, 38), game.overclock, 8)
	_drop = _slim("", Rect2(575, BAR_Y, 61, 38), func() -> void: game.topple_tower(), 8)
	_oc.draw.connect(_draw_power.bind(_oc, "w2_overclock", &"rage"))
	_drop.draw.connect(_draw_power.bind(_drop, "w2_devril", &"spray"))
	_aim = _slim("", Rect2(2, 294, 64, 19), game.spells.cycle, 7)
	for side: int in [-1, 1]:
		var x := TdGame.CENTER + side * 192.0
		_lanes[side] = _slim("", Rect2(x - 60, 294, 120, 19), game.rebound.fire.bind(side), 9)
	_place(_paint, Rect2(0, 0, 640, 360))
	var window := Control.new()
	window.clip_contents = true
	window.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(window, Rect2(0, 21, 640, 293))
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_stage.draw.connect(_draw_stage)
	window.add_child(_stage)
	_stage.position = Vector2(0, -21)
	_stage.size = Vector2(640, 360)
	game.changed.connect(_refresh)
	game.phase_changed.connect(_on_phase)
	game.said.connect(_on_said)
	_on_phase(game.phase)


# Dar düğme: kalın dudak yazıyı ezmesin.
func _slim(caption: String, bounds: Rect2, action: Callable, font: int) -> Button:
	var button := _button(caption, bounds, action, PLAIN, font)
	button.focus_mode = Control.FOCUS_NONE
	button.clip_text = true
	button.size = bounds.size
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return button


func _on_phase(phase: TdGame.Phase) -> void:
	visible = phase != TdGame.Phase.HUB
	for button: Button in _lanes.values():
		button.hide()
	_chat.clear()
	_refresh()


func _on_said(sender: String, text: String) -> void:
	if game.sandbox:
		return
	# Tek mesaj görünür, ötekiler sıra bekler. İpucu öne geçer, geveze hesap beklemez.
	var line := {"sender": sender, "text": text, "age": 0.0}
	if sender == "":
		_chat.insert(mini(1, _chat.size()), line)
	elif _chat.size() < 3:
		_chat.append(line)
	else:
		return
	game.cue("message")


# ---------------------------------------------------------------- yazılar

func _refresh() -> void:
	if not visible or game.run.is_empty():
		return
	_scrap.text = "HURDA +%s" % TdProgress.short(game.run.scrap)
	_speed.text = "x%d" % game.speed
	RetroUI.apply_button(_speed, [PLAIN, AMBER, GREEN][game.speed - 1])
	_auto.visible = game.progress.has("tekrar")
	RetroUI.apply_button(_auto, GREEN if game.auto_pick else PLAIN)
	_oc.visible = game.progress.has("overclock")
	_drop.visible = game.progress.has("devril")
	_scrap.visible = not game.sandbox
	_quit.visible = not game.sandbox
	_speed.visible = not game.sandbox
	_roll.text = "VİNCİ YENİLE  (%d)" % game.rolls
	_roll.visible = game.phase == TdGame.Phase.PLAY and game.rolls > 0 and not game.offers.is_empty()
	_track.clear()
	TdChain.power_of(game, TdChain.list_of(game), _track)


func _process(delta: float) -> void:
	if not visible:
		return
	_clock += delta
	# Olay duyurulurken bildirim bekler, afişi kapatmasın.
	if not _chat.is_empty() and not _announcing():
		_chat[0].age += delta
		if _chat[0].age >= CHAT_TIME:
			_chat.pop_front()
	_paint.queue_redraw()
	_stage.queue_redraw()
	if game.phase != TdGame.Phase.PLAY:
		return
	var total := "" if game.run.overtime else "/%d" % TdGame.WAVES
	if game.sandbox:
		_wave.text = get_node("../Lesson").status()
		_wave.disabled = true
	elif game.wait_left > 0.0:
		_wave.text = "ÖNCE BİR KAT YAPIŞTIR" if not is_finite(game.wait_left) else "DALGA %d%s  %d sn  [%s]%s" % [game.wave + 1, total, ceili(game.wait_left),
			SettingsManager.key_name(&"start"), "  +%s" % TdProgress.short(game.early_bonus()) if game.early_bonus() >= 1.0 else ""]
		_wave.disabled = not is_finite(game.wait_left)
	else:
		_wave.text = "DALGA %d%s  /  %d SLOP" % [game.wave + 1, total, game.enemies.size() + game._queue.size()]
		_wave.disabled = true
	if _wave.get_meta(&"lit", -1) != int(not _wave.disabled):
		_wave.set_meta(&"lit", int(not _wave.disabled))
		RetroUI.apply_button(_wave, GREEN)
	_oc.queue_redraw()
	_drop.queue_redraw()
	_aim.visible = not game.sandbox or get_node("../Lesson").shows("son")
	if _aim.get_meta(&"mode", -1) != game.spells.aim:
		_aim.set_meta(&"mode", game.spells.aim)
		_aim.text = "HEDEF %s" % TdSpells.AIM_WORDS[game.spells.aim]
		RetroUI.apply_button(_aim, [PLAIN, RetroUI.SHIELD_BLUE, RetroUI.ACCENT_RED, AMBER][game.spells.aim])
	_update_lanes()


func _update_lanes() -> void:
	for side: int in _lanes:
		var button := _lanes[side]
		button.visible = game.wait_left <= 0.0 and (not game.sandbox or get_node("../Lesson").shows("iade"))
		if not button.visible:
			continue
		var n := game.rebound.crowd(side)
		var hot := game.rebound.ready()
		var active := hot and n > 0
		var state := 0 if not active else (2 if n >= 3 else 1)
		if button.get_meta(&"glow", -1) != state:
			button.set_meta(&"glow", state)
			RetroUI.apply_button(button, [PLAIN, GREEN, AMBER][state])
		button.disabled = not active
		var label := "SOL" if side < 0 else "SAĞ"
		button.text = "%s   İADE   %d hedef" % [label, n] if hot else "%s   İADE   %d/%d" % [label, game.rebound.loaded, TdRebound.LOAD]
		if hot and game.rebound.counter(side):
			button.text = "%s   HAMLEYİ KES!" % label


# ---------------------------------------------------------------- çizim

func _write(at: Vector2, text: String, size: int, tint: Color, width := -1.0, align := HORIZONTAL_ALIGNMENT_LEFT, outline := 5, on := _paint) -> void:
	on.draw_string_outline(RetroUI.TITLE_FONT, at, text, align, width, size, outline, RetroUI.INK_BLACK)
	on.draw_string(RetroUI.TITLE_FONT, at, text, align, width, size, tint)


func _draw_power(button: Button, icon: String, action: StringName) -> void:
	var rest := game.oc_rest if button == _oc else game.topple_rest
	var share := rest / (TdGame.OC_REST if button == _oc else TdGame.TOPPLE_REST)
	button.draw_texture_rect(Icons.texture(icon), Rect2(20, 2, 22, 22), false, Color.WHITE if rest <= 0.0 else Color(0.5, 0.5, 0.5, 0.8))
	if rest > 0.0:
		button.draw_rect(Rect2(3, 2, (button.size.x - 6) * share, 32), Color(RetroUI.INK_BLACK, 0.45))
		button.draw_string(RetroUI.TITLE_FONT, Vector2(0, 19), str(ceili(rest)), HORIZONTAL_ALIGNMENT_CENTER, button.size.x, 13, Color.WHITE)
	var caption := "%s [%s]" % ["HIZ" if button == _oc else "DEVRİL", SettingsManager.key_name(action)]
	# Uzun tuş adı sığmazsa yalnız iş yazar.
	if ThemeDB.fallback_font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 7).x > button.size.x - 6:
		caption = "HIZ AŞIRTMA" if button == _oc else "DEVRİL"
	button.draw_string(ThemeDB.fallback_font, Vector2(0, 33), caption, HORIZONTAL_ALIGNMENT_CENTER, button.size.x, 7, RetroUI.TEXT_DARK)


func _draw_live() -> void:
	if game.phase == TdGame.Phase.HUB:
		return
	_draw_heat()
	if game.phase != TdGame.Phase.PLAY:
		return
	_draw_path()
	_draw_crane()
	if game.sandbox:
		return
	_draw_mesai()
	_draw_boss()
	if game.wait_left > 0.0 and game.boss == null and game.event == null and game.receipt.is_empty():
		_draw_next_wave()
	elif game.wait_left <= 0.0 and game.event == null:
		_draw_attack()
	if game.event == null:
		_draw_note()


# Afiş ya da ne yapılacağını söyleyen satır ekranda.
func _announcing() -> bool:
	return game.event != null and (game.event.stage == TdEvent.Stage.OMEN or (game.event.is_live() and game.event.age < HINT_TIME))


func _draw_stage() -> void:
	if game.phase != TdGame.Phase.PLAY:
		return
	if game.event != null:
		game.event.over(_stage)
		_draw_event()
	_draw_receipt()
	if not _announcing():
		_draw_chat()


# Disket'in ateşi.
func _draw_heat() -> void:
	var share := clampf(game.heat / game.heat_max, 0.0, 1.0)
	var bar := Rect2(362, 6, 92, 9)
	var tint := RetroUI.ACCENT_GREEN.lerp(RetroUI.ACCENT_AMBER, minf(1.0, share * 2.0)).lerp(RetroUI.ACCENT_RED, maxf(0.0, share * 2.0 - 1.0))
	_paint.draw_circle(Vector2(356, 11), 7, RetroUI.INK_BLACK)
	_paint.draw_rect(bar.grow(1), RetroUI.INK_BLACK)
	_paint.draw_rect(Rect2(bar.position, Vector2(bar.size.x * share, bar.size.y)), tint)
	_paint.draw_circle(Vector2(356, 11), 5.5, tint)
	_paint.draw_string(RetroUI.TITLE_FONT, Vector2(458, 15), "%d°C" % game.degrees(), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE if share < 0.6 or fmod(_clock, 0.4) < 0.2 else RetroUI.ACCENT_RED)


# Dolunca vinç dalga ortasında da gelir.
func _draw_mesai() -> void:
	var bar := Rect2(8, 33, 118, 6)
	_write(Vector2(8, 31), "MESAİ", 8, Color.WHITE)
	_paint.draw_rect(bar.grow(1.5), RetroUI.INK_BLACK)
	_paint.draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(game.mesai / game.mesai_need, 0.0, 1.0), bar.size.y)), RetroUI.ACCENT_GREEN)
	if game.picks > 1:
		_write(Vector2(60, 31), "+%d vinç sırada" % (game.picks - int(not game.offers.is_empty())), 8, RetroUI.ACCENT_AMBER, 66, HORIZONTAL_ALIGNMENT_RIGHT)


# Alttaki şerit: prompt soldan girer, her katta büyür, sağdan cevap olarak çıkar.
func _draw_path() -> void:
	var count := game.floors.size()
	var step := minf(STEP.x, 452.0 / maxf(1.0, count + 1.0))
	_paint.draw_string(RetroUI.TITLE_FONT, Vector2(6, 328), "PROMPT", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, GOLD)
	_paint.draw_string(ThemeDB.fallback_font, Vector2(6, 337), "alttan" if game.cellar.roots.is_empty() else "%d bodrum" % game.cellar.roots.size(), HORIZONTAL_ALIGNMENT_LEFT, -1, 7, RetroUI.TEXT_DIM)
	_paint.draw_string(ThemeDB.fallback_font, Vector2(6, 345), "üste >", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, RetroUI.TEXT_DIM)
	var carry := Color.TRANSPARENT
	for i in count:
		var floor_ := game.floors[i]
		var box := Rect2(46 + i * step, BAR_Y, step - 2, STEP.y)
		var lit := floor_.swing
		_paint.draw_rect(box, RetroUI.INK_BLACK)
		_paint.draw_rect(box.grow(-1), Color("3a3358").lerp(GOLD, lit * 0.8) if floor_.asleep <= 0.0 and floor_.mute <= 0.0 else Color("7a5a2a"))
		_paint.draw_rect(Rect2(box.position + Vector2(1, 1), Vector2(box.size.x - 2, 2)), floor_.data.tint)
		_paint.draw_set_transform(box.position + Vector2(box.size.x * 0.5, 27))
		TdFloor.stamp(_paint, floor_.data, floor_.level, 0, 0.72)
		_paint.draw_set_transform(Vector2.ZERO)
		if floor_.level > 1:
			_write(box.position + Vector2(2, 11), str(floor_.level), 9, RetroUI.ACCENT_AMBER, -1.0, HORIZONTAL_ALIGNMENT_LEFT, 4)
		# Denk ikili: iki kutuyu bağlayan altın halka.
		if game.combo_at(i) != null:
			_paint.draw_circle(Vector2(box.position.x - 1, BAR_Y + 14), 5.0, RetroUI.INK_BLACK)
			_paint.draw_circle(Vector2(box.position.x - 1, BAR_Y + 14), 3.5, RetroUI.ACCENT_AMBER)
		# Alttaki elementin ısıttığı silah: kutunun dibinde o elementin rengi.
		if floor_.data.act == TdFloorData.Act.SPELL:
			carry = floor_.data.tint if not floor_.data.is_fused() else Color.TRANSPARENT
		elif floor_.data.act in TdGame.GANG and carry.a <= 0.0 and not TdMatter.own(floor_.data, floor_.level).is_empty():
			carry = TdMatter.tint_of(floor_.data.element)
		elif carry.a > 0.0 and floor_.data.act not in TdGame.GANG:
			_paint.draw_rect(Rect2(box.position + Vector2(1, STEP.y - 4), Vector2(box.size.x - 2, 3)), carry)
			carry = Color.TRANSPARENT
		if i < _track.size():
			_write(box.position + Vector2(0, 36), TdProgress.short(_track[i]), 8, Color.WHITE, box.size.x, HORIZONTAL_ALIGNMENT_CENTER, 4)
	if _track.size() > count:
		var at := Vector2(48 + count * step, BAR_Y + 3)
		_paint.draw_string(RetroUI.TITLE_FONT, at + Vector2(0, 10), "CEVAP", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, GOLD)
		_paint.draw_string(RetroUI.TITLE_FONT, at + Vector2(0, 26), TdProgress.short(_track[count]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color.WHITE)
	_paint.draw_string(ThemeDB.fallback_font, Vector2(6, 354), "%d/%d kat" % [count, game.roof()], HORIZONTAL_ALIGNMENT_LEFT, -1, 7, RetroUI.TEXT_DIM)


func _draw_crane() -> void:
	var hook: Texture2D = preload("res://assets/sprites/kule/hook.png")
	var frame := hook.get_size() * Vector2(0.5, 1.0)
	var aim := game.offer_at(game.aim_point)
	for i in game.offers.size():
		var offer := game.offers[i]
		var item: TdFloorData = offer.data
		var at := game.hook_point(i)
		var lit := i == aim
		_paint.draw_line(Vector2(at.x, 20), Vector2(at.x, at.y - 40), RetroUI.INK_BLACK, 4.0)
		_paint.draw_line(Vector2(at.x, 20), Vector2(at.x, at.y - 40), Color("c9a24a"), 1.5)
		var extent := frame / 1.5 * 0.7
		_paint.draw_texture_rect_region(hook, Rect2(at + Vector2(-extent.x * 0.5, -46), extent), Rect2(Vector2(frame.x, 0), frame))
		var box := Rect2(at + Vector2(-TdGame.OFFER_SIZE.x * 0.5, 0), TdGame.OFFER_SIZE).grow(2.0 if lit else 0.0)
		_paint.draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
		_paint.draw_rect(box, Color("fff4d8") if lit else RetroUI.PANEL_BEIGE)
		_paint.draw_rect(Rect2(box.position, Vector2(box.size.x, 30)), item.tint.darkened(0.45))
		_paint.draw_set_transform(at + Vector2(0, 29), 0.05 * sin(_clock * 3.0 + i))
		TdFloor.stamp(_paint, item, offer.level, 0, 1.1)
		_paint.draw_set_transform(Vector2.ZERO)
		if offer.level > 1:
			TdFloor.stars(_paint, offer.level, at + Vector2(0, 30))
		_write(box.position + Vector2(3, 10), str(i + 1), 9, Color.WHITE, -1.0, HORIZONTAL_ALIGNMENT_LEFT, 4)
		var title := item.title_at(offer.level)
		_paint.draw_string(RetroUI.TITLE_FONT, Vector2(box.position.x + 2, at.y + 41), title, HORIZONTAL_ALIGNMENT_CENTER, box.size.x - 4, 8 if title.length() < 14 else 7, INK)
		_paint.draw_multiline_string(ThemeDB.fallback_font, Vector2(box.position.x + 3, at.y + 50), item.role, HORIZONTAL_ALIGNMENT_CENTER, box.size.x - 6, 7, 4, RetroUI.TEXT_DARK)
		var twin := game.floors.any(func(floor_: TdFloor) -> bool: return floor_.same(item.id, offer.level))
		var fits := game.floors.any(func(floor_: TdFloor) -> bool: return TdProgress.combo(floor_.data.id, item.id) != null or TdProgress.combo(item.id, floor_.data.id) != null)
		var brews := game.spells.fits(item)
		if twin or fits or brews or game.favor_share(item) > 0.0:
			var tag := "EŞİ VAR!" if twin else "KAYNAŞIR!" if brews else ("DENGİ VAR!" if fits else "DİYAR+")
			_write(Vector2(box.position.x, at.y + 89), tag, 8, RetroUI.ACCENT_AMBER if twin or fits or brews else RetroUI.ACCENT_GREEN, box.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	# Derste ne yapılacağını Halis'in görev kutusu söyler.
	if game.sandbox:
		return
	if not game.offers.is_empty() and game.hand.is_empty() and not game.auto_pick:
		var hint := _advice(game.offers[aim].data, game.offers[aim].level) if aim >= 0 else ""
		var text := "VİNÇ GELDİ   /   BİR KAT SEÇ" if hint.is_empty() else hint
		_advise(212 if _roll.visible else 199, text, RetroUI.ACCENT_AMBER if hint.is_empty() else RetroUI.ACCENT_GREEN)
	elif not game.hand.is_empty() and not game.near_tower(game.aim_point):
		var hint := _advice(game.hand.data, int(game.hand.level))
		_advise(142, hint if not hint.is_empty() else "Kuleye götür, araya yapıştır.", RetroUI.ACCENT_GREEN)
		var extra := "Her dalgada bir barikat kurabilirsin." if game.barricade.building() and game.barricade.walls.size() < 2 else "Sağ tıkla aşağı at."
		_write(Vector2(14, 166), extra, 9, RetroUI.STICKER)


# İpucu kulenin soluna sığar: uzun satır küçülür, element tarifleri iki satıra iner.
func _advise(top: float, text: String, tint: Color) -> void:
	for line in text.split("\n"):
		var size := 10
		while size > 7 and RetroUI.TITLE_FONT.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > 262.0:
			size -= 1
		_write(Vector2(14, top), line, size, tint)
		top += 11.0


# Vinçteki etiketin düz Türkçesi.
func _advice(item: TdFloorData, level: int) -> String:
	if game.floors.any(func(floor_: TdFloor) -> bool: return floor_.same(item.id, level)):
		return "EŞİ VAR: aynısı kulende. Yanına koy, %s" % ("%s olsun." % item.title_at(level + 1) if not item.evo_titles.is_empty() and level < 3 else "Sv.%d olsun." % (level + 1))
	var words := game.spells.hint(item)
	if words.is_empty():
		words = TdDraft.hint(game, item)
	if words.is_empty() and game.favor_share(item) > 0.0:
		words = "DİYAR+: bu diyarda %%%d sert vurur." % roundi(100.0 * game.favor_share(item))
	return words


func _draw_boss() -> void:
	var boss := game.boss
	if boss == null:
		return
	var talk: Dictionary = Lines.BOSSES[boss.data.id]
	var bar := Rect2(200, 36, 240, 8)
	_paint.draw_rect(bar.grow(3), RetroUI.INK_BLACK)
	_paint.draw_rect(bar.grow(2), RetroUI.STICKER)
	_paint.draw_rect(bar, RetroUI.BG_CRT)
	_paint.draw_rect(Rect2(bar.position, Vector2(bar.size.x * boss.hp / boss.max_hp, bar.size.y)), talk.tint if not boss.rage else RetroUI.ACCENT_RED)
	_paint.draw_line(bar.position + Vector2(120, 0), bar.position + Vector2(120, 8), RetroUI.INK_BLACK, 1.0)
	_write(Vector2(160, 33), talk.name + ("  -  GÖNDERİLER KORUYOR" if not game.cards.is_empty() else ""), 10, Color.WHITE, 320, HORIZONTAL_ALIGNMENT_CENTER)
	if game.rebound.ready() and boss.counter_window() > 0.0 and game.event == null and game.receipt.is_empty():
		var side := "SOL" if boss.side < 0 else "SAĞ"
		var hint := "%s    [%s]   HAMLEYİ KES!" % [side, SettingsManager.key_name(&"start")]
		_paint.draw_rect(Rect2(227, 47, 186, 19), RetroUI.INK_BLACK)
		_paint.draw_rect(Rect2(230, 61, boss.counter_window() * 180.0, 3), RetroUI.ACCENT_RED)
		_write(Vector2(228, 58), hint, 10, RetroUI.ACCENT_AMBER, 184, HORIZONTAL_ALIGNMENT_CENTER)


# Diyar olayı: duyuruda ekranı boydan boya kesen afiş, sonra üstte adı, sayacı ve kalan süresi.
func _draw_event() -> void:
	var event := game.event
	# Boss çubuğu üstteyken altına iner.
	var low := 22.0 if game.boss != null else 0.0
	match event.stage:
		TdEvent.Stage.OMEN:
			_draw_omen(event, low)
		TdEvent.Stage.LIVE:
			var bar := Rect2(220, 41 + low, 200, 6)
			var share := clampf(event.left / event.data.seconds, 0.0, 1.0)
			var hurry := event.left < 4.0 and fmod(_clock, 0.4) < 0.2
			var score := event.meter()
			_write(Vector2(170, 37 + low), event.data.title, 11, event.data.tint.lightened(0.4), 300, HORIZONTAL_ALIGNMENT_CENTER, 5, _stage)
			_stage.draw_rect(bar.grow(1.5), RetroUI.INK_BLACK)
			_stage.draw_rect(Rect2(bar.position, Vector2(bar.size.x * share, bar.size.y)), RetroUI.ACCENT_RED if hurry else event.data.tint)
			# Sayaç çubuğun solunda, kendi etiketinde.
			if not score.is_empty():
				var wide := RetroUI.TITLE_FONT.get_string_size(score, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 10.0
				var chip := Rect2(212.0 - wide, 35 + low, wide, 15)
				_stage.draw_rect(chip.grow(1.5), RetroUI.INK_BLACK)
				_stage.draw_rect(chip, event.data.tint.darkened(0.35))
				_stage.draw_string(RetroUI.TITLE_FONT, chip.position + Vector2(5, 11), score, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
			# Ne yapılacağı ilk saniyelerde durur, sonra çekilir.
			var fade := clampf(HINT_TIME - event.age, 0.0, 1.0)
			if fade > 0.0:
				var long := ThemeDB.fallback_font.get_string_size(event.data.hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 16.0
				_stage.draw_rect(Rect2(320.0 - long * 0.5, 50 + low, long, 12), Color(RetroUI.INK_BLACK, 0.72 * fade))
				_stage.draw_string_outline(ThemeDB.fallback_font, Vector2(100, 59 + low), event.data.hint, HORIZONTAL_ALIGNMENT_CENTER, 440, 9, 5, Color(RetroUI.INK_BLACK, fade))
				_stage.draw_string(ThemeDB.fallback_font, Vector2(100, 59 + low), event.data.hint, HORIZONTAL_ALIGNMENT_CENTER, 440, 9, Color(1, 1, 1, fade))


func _draw_omen(event: TdEvent, low: float) -> void:
	var enter := ease(clampf(event.clock / 0.22, 0.0, 1.0), 0.3) * ease(clampf(event.left / 0.25, 0.0, 1.0), 0.4)
	var tint := event.data.tint
	var y := 62.0 + low
	var tall := 52.0 * enter
	if event.clock < 0.18:
		_stage.draw_rect(Rect2(0, 21, 640, 293), Color(tint.lightened(0.5), 0.55 * (1.0 - event.clock / 0.18)))
	if tall < 4.0:
		return
	var box := Rect2(0, y - tall * 0.5, 640, tall)
	_stage.draw_rect(box, Color(RetroUI.INK_BLACK, 0.9))
	# Akan uyarı şeritleri.
	for edge: float in [box.position.y, box.end.y - 6.0]:
		_stage.draw_rect(Rect2(0, edge, 640, 6), tint)
		for i in 34:
			var x := fposmod(i * 20.0 + _clock * 46.0 * (1.0 if edge < y else -1.0), 680.0) - 24.0
			_stage.draw_colored_polygon(PackedVector2Array([Vector2(x, edge + 6), Vector2(x + 6, edge), Vector2(x + 15, edge), Vector2(x + 9, edge + 6)]), RetroUI.INK_BLACK)
	if enter < 0.9:
		return
	var width := RetroUI.TITLE_FONT.get_string_size(event.data.title, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
	for side: float in [-1.0, 1.0]:
		var page := TdEvent.sheet(event.data.icon)
		var cell := Vector2(page.get_width() / float(TdEvent.SHEETS[event.data.icon]), page.get_height()) * CastArt.PX
		var zoom := minf(1.3, minf(58.0 / cell.y, 84.0 / cell.x))
		event.pic(_stage, event.data.icon, event.data.icon_frame, Vector2(320.0 + side * (maxf(width, 380.0) * 0.5 + 52.0), y), Vector2(side * -1.0, 1.0) * zoom if event.data.icon not in ["dugme", "bosalt", "kisi", "sigorta", "musteri", "etiket"] else Vector2.ONE * zoom, 0.09 * sin(_clock * 7.0) * side)
	_write(Vector2(0, y + 2), event.data.title, 22, tint.lightened(0.4), 640, HORIZONTAL_ALIGNMENT_CENTER, 6, _stage)
	_stage.draw_string(ThemeDB.fallback_font, Vector2(0, y + 16), event.data.hint, HORIZONTAL_ALIGNMENT_CENTER, 640, 10, Color.WHITE)


# Biten olayın fişi: ne kazandın, nasıl oynadın.
func _draw_receipt() -> void:
	var slip := game.receipt
	if slip.is_empty():
		return
	var show := ease(clampf(slip.age / 0.25, 0.0, 1.0), 0.3) * ease(clampf((TdGame.RECEIPT - slip.age) / 0.3, 0.0, 1.0), 0.4)
	var great: bool = slip.grade == TdEvent.Grade.GREAT
	var bad: bool = slip.grade == TdEvent.Grade.BAD
	var low := 22.0 if game.boss != null else 0.0
	var box := Rect2(196, 26 + low - 70.0 * (1.0 - show), 248, 50)
	_stage.draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
	_stage.draw_rect(box, Color("fffbea"))
	# Yırtık alt kenar.
	for i in 25:
		_stage.draw_colored_polygon(PackedVector2Array([box.position + Vector2(i * 9.92, 50), box.position + Vector2(i * 9.92 + 9.92, 50), box.position + Vector2(i * 9.92 + 4.96, 55)]), Color("fffbea"))
	_stage.draw_string(RetroUI.TITLE_FONT, box.position + Vector2(8, 12), slip.title, HORIZONTAL_ALIGNMENT_LEFT, 236, 9, RetroUI.PENCIL)
	_stage.draw_multiline_string(ThemeDB.fallback_font, box.position + Vector2(8, 23), slip.words, HORIZONTAL_ALIGNMENT_LEFT, 158, 8, 3, INK)
	_stage.draw_string(RetroUI.TITLE_FONT, box.position + Vector2(160, 24), "+%s" % TdProgress.short(slip.scrap), HORIZONTAL_ALIGNMENT_RIGHT, 80, 13, Color("2f8a4a") if slip.scrap > 0.0 else RetroUI.PENCIL)
	# Damga geç iner.
	var hit := clampf((slip.age - 0.35) / 0.12, 0.0, 1.0)
	if hit > 0.0:
		var ink := RetroUI.PEN_RED if bad else (Color("2f8a4a") if great else Color("b8791c"))
		var text := "OLMADI" if bad else ("HARİKA" if great else "İDARE EDER")
		_stage.draw_set_transform(box.position + Vector2(205, 38), -0.12, Vector2.ONE * (2.2 - 1.2 * hit))
		_stage.draw_rect(Rect2(-36, -8, 72, 15), Color(ink, 0.9), false, 2.0)
		_stage.draw_string(RetroUI.TITLE_FONT, Vector2(-36, 4), text, HORIZONTAL_ALIGNMENT_CENTER, 72, 10, Color(ink, 0.95))
		_stage.draw_set_transform(Vector2.ZERO)

# Sıradaki dalgada kimler var.
func _draw_next_wave() -> void:
	var plan := game.forecast()
	if plan.is_empty():
		return
	var title := TdRaid.title(game, game.wave)
	if not title.is_empty():
		_write(Vector2(190, 39), title, 13, RetroUI.ACCENT_AMBER, 260, HORIZONTAL_ALIGNMENT_CENTER)
	for side: int in [-1, 1]:
		var troop := {}
		for entry in plan:
			if entry.side == side:
				troop[entry.data] = troop.get(entry.data, 0) + 1
		if troop.is_empty():
			continue
		var first: bool = plan[0].side == side
		var words := "SOL" if side < 0 else "SAĞ"
		if first:
			words = "İLK   /   " + words
		var x := 78.0 if side < 0 else 562.0
		_write(Vector2(x - 94, 233), words, 10, RetroUI.ACCENT_AMBER if first else RetroUI.STICKER, 188, HORIZONTAL_ALIGNMENT_CENTER)
		_draw_pack(troop, Vector2(x, 250))
		if not game.barricade.building() and not game.barricade.walls.has(side):
			_arrows(side, 251, first)


func _draw_pack(troop: Dictionary, at: Vector2) -> void:
	var step := minf(42.0, 138.0 / troop.size())
	var width := 10.0 + troop.size() * step
	var x := at.x - width * 0.5
	_paint.draw_style_box(RetroUI.make_window_style(), Rect2(x, at.y - 14, width, 27))
	x += 5.0
	for kind: TdEnemyData in troop:
		var face := CastArt.portrait(kind.sheet)
		var extent := face.get_size()
		extent *= minf(20.0 / extent.y, step * 0.5 / extent.x)
		_paint.draw_texture_rect(face, Rect2(Vector2(x + step * 0.25, at.y) - extent * 0.5, extent), false)
		_paint.draw_string(RetroUI.TITLE_FONT, Vector2(x + step * 0.5, at.y + 4), "x%d" % troop[kind], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, RetroUI.PEN_RED if kind.quirk == TdEnemyData.Trait.BOSS else INK)
		x += step


func _arrows(side: int, y: float, first: bool) -> void:
	for i in 3:
		var x := TdGame.CENTER + side * (117.0 - i * 10 - 4.0 * sin(_clock * 6))
		var pts := PackedVector2Array([Vector2(x, y - 5), Vector2(x - side * 5, y), Vector2(x, y + 5)])
		_paint.draw_polyline(pts, RetroUI.INK_BLACK, 5.0)
		_paint.draw_polyline(pts, RetroUI.ACCENT_AMBER if first else RetroUI.STICKER, 2.0)


func _draw_attack() -> void:
	if not game._queue.is_empty() and game._spawn_left < 2.3:
		var next := game._queue[0]
		var pack := {}
		var delay := game._spawn_left
		for entry in game._queue:
			if entry.side != next.side or delay > 2.4:
				break
			pack[entry.data] = pack.get(entry.data, 0) + 1
			delay += entry.wait
		_draw_pack(pack, Vector2(58 if next.side < 0 else 582, 238))
	if game.boss != null or not game.receipt.is_empty() or not game.hand.is_empty():
		return
	var key := SettingsManager.key_name(&"start")
	var aim := -1 if game.aim_point.x < TdGame.CENTER else 1
	var side := "SOL" if aim < 0 else "SAĞ"
	if game.rebound.ready():
		var teach: bool = game.run.returns == 0 and game.wave < 2
		var caption := "İADE   [%s]   %s" % [key, side]
		if teach:
			caption = "Fareyle yön seç, [%s] ile geri fırlat!" % key
		_write(Vector2(138, 39), caption, 10, RetroUI.ACCENT_AMBER, 336, HORIZONTAL_ALIGNMENT_CENTER)
	elif game.wave < 2 and game.rebound.side == 0:
		_write(Vector2(140, 39), "Otomatik CEVAP'lar İADE'yi doldurur.", 10, RetroUI.STICKER, 332, HORIZONTAL_ALIGNMENT_CENTER)


# Telefon bildirimi gibi: Slopgram, sağ üstte.
func _draw_chat() -> void:
	var font := ThemeDB.fallback_font
	for line: Dictionary in _chat.slice(0, 1):
		var enter := ease(clampf(line.age / 0.2, 0.0, 1.0), 0.3) * ease(clampf((CHAT_TIME - line.age) / 0.3, 0.0, 1.0), 0.3)
		var system: bool = line.sender == ""
		var text_size := font.get_multiline_string_size(line.text, HORIZONTAL_ALIGNMENT_LEFT, 146, 8)
		var box := Rect2(640 - 164 * enter, 25, 158, text_size.y + 17)
		_stage.draw_rect(box.grow(1), RetroUI.INK_BLACK)
		_stage.draw_rect(box, Color("ffe978") if system else Color("e7f7d8"))
		_stage.draw_string(RetroUI.TITLE_FONT, box.position + Vector2(6, 10), "İPUCU" if system else line.sender, HORIZONTAL_ALIGNMENT_LEFT, 90, 8, RetroUI.PEN_RED if system else Lines.SENDERS.get(line.sender, INK))
		if not system:
			_stage.draw_string(font, box.position + Vector2(92, 9), "Slopgram", HORIZONTAL_ALIGNMENT_RIGHT, 62, 7, RetroUI.PENCIL)
		_stage.draw_multiline_string(font, box.position + Vector2(6, 20), line.text, HORIZONTAL_ALIGNMENT_LEFT, 146, 8, -1, INK)


# Üstünde durulan kat: kuledeki ya da şeritteki.
func _draw_note() -> void:
	var at := game.floor_at(game.aim_point)
	if game.aim_point.y > BAR_Y and game.aim_point.x > 46:
		at = int((game.aim_point.x - 46) / minf(STEP.x, 452.0 / maxf(1.0, game.floors.size() + 1.0)))
	if at < 0 or at >= game.floors.size() or not game.hand.is_empty() or game.phase != TdGame.Phase.PLAY:
		return
	var floor_ := game.floors[at]
	var font := ThemeDB.fallback_font
	var words := floor_.data.role
	if not floor_.data.evo_titles.is_empty():
		# Şu anki evrimi ve sıradaki.
		for stage in range(2, mini(floor_.level, 3) + 1):
			words += "\n%s: %s" % [TdSpells.WORD[floor_.data.element] if stage == 2 else "YENİ SALDIRI", floor_.data.role_at(stage)]
		if floor_.level < 3:
			words += "\nSıradaki evrim (Sv.%d): %s" % [floor_.level + 1, floor_.data.title_at(floor_.level + 1)]
	else:
		words += ("\nSv.3: " if not floor_.is_master() else "\nUSTA: ") + floor_.data.master_text
		if floor_.data.is_final():
			words += "\nMadde: %s. Son kaynaşma." % floor_.data.matter
		elif floor_.data.is_fused():
			words += "\n%sDamarı %s: kaynaşmış başka bir katla yan yana gelince SON KAYNAŞMA olur." % ["Madde: %s. " % floor_.data.matter if not floor_.data.matter.is_empty() else "", TdSpells.VEIN_WORDS[floor_.data.vein]]
	if game.favor_share(floor_.data) > 0.0:
		words += "\nBu diyar onu seviyor: +%%%d hasar" % roundi(100 * game.favor_share(floor_.data))
	var pair := game.combo_at(at)
	if pair != null:
		words += "\nAltındakiyle DENK (%s): prompt +%%%d" % [pair.title, roundi(100 * pair.power)]
	words += "\nCan %s / %s     Tıkla: sök, taşı" % [TdProgress.short(floor_.hp), TdProgress.short(floor_.max_hp)] if floor_.asleep <= 0.0 else "\nDOLANMIŞ! Tıkla, kurtar."
	var tall := font.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, 172, 8).y
	var box := Rect2(372, clampf(296.0 - floor_.lift - tall, 60.0, 300.0 - tall), 184, tall + 20)
	if game.aim_point.y > BAR_Y:
		box.position = Vector2(clampf(game.aim_point.x - 60, 4, 450), 308 - box.size.y)
	_paint.draw_style_box(RetroUI.make_window_style(), box)
	_paint.draw_string(RetroUI.TITLE_FONT, box.position + Vector2(8, 13), "%d. kat: %s   Sv.%d" % [at + 1, floor_.title(), floor_.level], HORIZONTAL_ALIGNMENT_LEFT, 172, 9, INK)
	_paint.draw_multiline_string(font, box.position + Vector2(8, 24), words, HORIZONTAL_ALIGNMENT_LEFT, 172, 8, -1, RetroUI.TEXT_DARK)
