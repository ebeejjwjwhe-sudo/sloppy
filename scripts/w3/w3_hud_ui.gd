extends CanvasLayer
## Av ekranı: paralar, adres çubuğu, derinlik ölçer, pano ve RAM, Boss canı, bildirimler, yeni karışım damgası.

const BOLD := preload("res://assets/fonts/sloppy_kalin.ttf")
const THIN := preload("res://assets/fonts/sloppy.ttf")
const STAMP := 3.4

var game: W3Game
var _view := Control.new()
var _shown: Array[float] = []
var _pop: Array[float] = []
var _note := ""
var _note_left := 0.0
var _stamp := {}
var _stamp_age := 99.0
var _clock := 0.0
var _boss_seen := 1.0


func _ready() -> void:
	add_child(_view)
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.draw.connect(_draw_view)
	for i in W3Progress.COINS:
		_shown.append(game.progress.wallet[i])
		_pop.append(0.0)
	game.happened.connect(_on_event)


func _on_event(event: StringName, detail: Dictionary) -> void:
	match event:
		&"denied":
			_note = detail.why
			_note_left = 2.2
		&"pasted":
			if detail.fresh:
				_stamp = {"name": W3Rules.MIXES[detail.id + "+" + detail.rule].name, "joke": W3Rules.MIXES[detail.id + "+" + detail.rule].joke, "tint": W3Rules.tint(detail.rule), "top": "YENİ KARIŞIM  %d/%d" % [game.progress.found.size(), W3Rules.MIXES.size()]}
				_stamp_age = 0.0
			elif detail.id in ["kurulum", "atolye"]:
				_stamp = {"name": (W3Rules.ARENA if detail.id == "kurulum" else W3Rules.ATELIER)[detail.rule], "joke": "Kural arenada da geçerli.", "tint": W3Rules.tint(detail.rule), "top": "ARENAYA YAPIŞTI"}
				_stamp_age = 1.2
		&"lap":
			var medal: String = "%.1f sn  %s" % [detail.time, W3Tracks.MEDALS[detail.medal]]
			if detail.first:
				var move: Dictionary = W3Tracks.MOVES[W3Tracks.data(detail.at).gift]
				_stamp = {"name": move.name, "joke": move.text, "tint": RetroUI.ACCENT_GREEN, "top": "TUR BİTTİ  %s  /  YENİ HAREKET" % medal}
				_stamp_age = 0.0
			elif detail.record:
				_stamp = {"name": medal, "joke": "Kopyaların da artık bu hızla koşuyor.", "tint": W3Tracks.MEDAL_TINTS[detail.medal], "top": "YENİ REKOR"}
				_stamp_age = 0.0
			else:
				_note = "%s   en iyi %.1f" % [medal, game.progress.best[detail.at]]
				_note_left = 2.6
		&"won":
			if detail.id == "atolye" and detail.first:
				_stamp = {"name": "GERÇEK İMZA", "joke": "Gelir +%25, bir kopya daha. Altındaki imza senin.", "tint": RetroUI.ACCENT_AMBER, "top": "BAŞYAPIT YENİLDİ"}
				_stamp_age = 0.0
		&"gold":
			_stamp = {"name": "GELİR +%10", "joke": "Kalıcı. Hem de gizli. Kimseye söyleme.", "tint": RetroUI.ACCENT_AMBER, "top": "GİZLİ ALTIN KISAYOL  %d/%d" % [detail.count, W3Progress.COINS]}
			_stamp_age = 0.0


func _process(delta: float) -> void:
	_clock += delta
	_note_left -= delta
	_stamp_age += delta
	for i in W3Progress.COINS:
		var goal := game.progress.wallet[i]
		if goal > _shown[i] + 0.5:
			_pop[i] = 1.0
		_pop[i] = maxf(0.0, _pop[i] - delta * 5.0)
		_shown[i] = goal if absf(goal - _shown[i]) < 1.0 else lerpf(_shown[i], goal, 1.0 - exp(-11.0 * delta))
	if game.boss != null:
		_boss_seen = lerpf(_boss_seen, game.boss.hp / game.boss.max_hp, 1.0 - exp(-4.0 * delta))
	else:
		_boss_seen = 1.0
	_view.visible = not game.held or _stamp_age < STAMP
	_view.queue_redraw()


func _draw_view() -> void:
	_draw_purses()
	_draw_path()
	_draw_depth()
	_draw_clipboard()
	_draw_keys()
	# Tezgâh kartı açıkken aynı yerde tur paneli durmaz.
	if game.lane != null and game.lane.room.near_pad < 0:
		_draw_lap()
	if game.boss != null:
		_draw_boss()
	if _note_left > 0.0:
		_say(Vector2(320, 262), _note, RetroUI.ACCENT_AMBER, 11, minf(1.0, _note_left * 3.0))
	if _stamp_age < STAMP:
		_draw_stamp()


func _plate(area: Rect2, alpha := 0.82) -> void:
	_view.draw_rect(area.grow(1.0), Color(RetroUI.INK_BLACK, alpha))
	_view.draw_rect(area, Color(RetroUI.HEADER_DARK, alpha))
	_view.draw_rect(Rect2(area.position, Vector2(area.size.x, 1)), Color(RetroUI.CHIP, alpha))


func _text(at: Vector2, words: String, tint: Color, size := 10, font: Font = BOLD) -> void:
	_view.draw_string(font, at.round(), words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)


func _say(at: Vector2, words: String, tint: Color, size: int, alpha := 1.0) -> void:
	var wide := BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var spot := (at - Vector2(wide * 0.5, 0)).round()
	_view.draw_string_outline(BOLD, spot, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 5, Color(RetroUI.INK_BLACK, alpha))
	_view.draw_string(BOLD, spot, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(tint, alpha))


func _draw_purses() -> void:
	var count := game.progress.opened
	_plate(Rect2(8, 8, 122, 6 + count * 17))
	for i in count:
		var data := W3Progress.rooms()[i]
		var y := 20.0 + i * 17.0
		W3Art.stamp(_view, data.coin_sheet, int(_clock * 7.0) % 4 if game.here != null and game.here.index == i else 0, Vector2(19, y), W3Art.PX * (1.0 + 0.25 * _pop[i]))
		_text(Vector2(30, y + 4), W3Progress.short(floorf(_shown[i])), data.coin_tint.lerp(Color.WHITE, _pop[i]), 12)
		var income := game.progress.passive(i)
		if income > 0.0:
			var words := "+%s/sn" % (W3Progress.short(income) if income >= 10.0 else "%.1f" % income)
			_text(Vector2(126 - THIN.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x, y + 3), words, RetroUI.TEXT_DIM, 8, THIN)


# Gezginin adres çubuğu.
func _draw_path() -> void:
	var path := "C:\\Masaüstü"
	if game.here != null:
		path = game.here.data.path
	elif game.lane != null:
		path = "C:\\Oyunlar\\" + str(game.lane.info.file)
	elif game.player.position.y > 40.0:
		path = "C:\\Merdiven Boşluğu\\%d KB derinde" % int(game.player.position.y)
	var wide := maxf(190.0, THIN.get_string_size(path, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 30.0)
	var area := Rect2(roundf(320.0 - wide * 0.5), 8, wide, 15)
	_view.draw_rect(area.grow(1.5), RetroUI.INK_BLACK)
	_view.draw_rect(area, RetroUI.PANEL_BEIGE)
	_view.draw_rect(Rect2(area.position + Vector2(5, 3), Vector2(10, 9)), Color("e0a92e"))
	_view.draw_rect(Rect2(area.position + Vector2(5, 5), Vector2(10, 7)), RetroUI.ACCENT_AMBER)
	_text(area.position + Vector2(20, 11), path, RetroUI.TEXT_DARK, 9, THIN)


func _draw_depth() -> void:
	const X := 626.0
	const TOP := 34.0
	const TALL := 236.0
	# İkinci kuyu açılana dek dipte Boss görünür.
	var below := game.progress.below_open()
	var pit := W3Arena.info().floor_y()
	var full := game.rooms[-1].data.floor_y() if below else pit
	_view.draw_rect(Rect2(X - 2, TOP - 2, 6, TALL + 4), Color(RetroUI.INK_BLACK, 0.7))
	_view.draw_rect(Rect2(X, TOP, 2, TALL), RetroUI.CHIP)
	_view.draw_rect(Rect2(X, TOP, 2, TALL * minf(1.0, game.ladder_bottom() / full)), RetroUI.ACCENT_GREEN)
	for room in game.rooms:
		if room.index >= W3Progress.HATCH_ROOMS and not below:
			continue
		var y := TOP + TALL * room.data.floor_y() / full
		var known := room.index <= game.progress.opened
		_view.draw_rect(Rect2(X - 3, y - 3, 8, 6), RetroUI.INK_BLACK)
		_view.draw_rect(Rect2(X - 2, y - 2, 6, 4), room.data.coin_tint if room.is_open() else (RetroUI.TEXT_DIM if known else RetroUI.CHIP))
		var glued := game.pasted(room)
		if glued != "":
			_view.draw_circle(Vector2(X + 9, y), 2.5, W3Rules.tint(glued))
	_view.draw_rect(Rect2(X - 3, TOP + TALL * pit / full - 4, 8, 8), RetroUI.ACCENT_RED if game.progress.boss_wins == 0 else RetroUI.ACCENT_GREEN)
	if below:
		var studio := TOP + TALL * game.atelier.data.floor_y() / full
		_view.draw_rect(Rect2(X - 3, studio - 4, 8, 8), RetroUI.INK_BLACK)
		_view.draw_rect(Rect2(X - 2, studio - 3, 6, 6), RetroUI.ACCENT_RED if game.progress.master_wins == 0 else RetroUI.ACCENT_GREEN)
	var me := TOP + TALL * clampf(game.player.position.y / full, 0.0, 1.0)
	_view.draw_colored_polygon(PackedVector2Array([Vector2(X - 5, me), Vector2(X - 12, me - 4), Vector2(X - 12, me + 4)]), RetroUI.ACCENT_AMBER)


# Pano: elde taşınan kural. Yanında RAM: her kutu bir kopya.
func _draw_clipboard() -> void:
	var p := game.progress
	if p.opened < 2 and p.carried == "" or game.lane != null:
		return
	var most := p.capacity()
	var area := Rect2(236, 326, 168, 26)
	_plate(area)
	if p.carried != "":
		var rule: Dictionary = W3Rules.LIST[p.carried]
		W3Art.stamp(_view, "dosya", rule.icon, area.position + Vector2(13, 12 + sin(_clock * 3.0)), 0.42)
		_text(area.position + Vector2(26, 11), "PANO", RetroUI.TEXT_DIM, 8)
		_text(area.position + Vector2(26, 21), rule.name, rule.tint, 10)
	else:
		_text(area.position + Vector2(8, 11), "PANO", RetroUI.TEXT_DIM, 8)
		_text(area.position + Vector2(8, 21), "boş  [C]", RetroUI.TEXT_LIGHT, 9)
	var glued := p.pastes.values()
	_text(area.position + Vector2(92, 11), "RAM %d/%d KB" % [glued.size() * W3Progress.COPY_KB, most * W3Progress.COPY_KB], RetroUI.TEXT_DIM, 8)
	for i in most:
		var box := Rect2(area.position + Vector2(92 + i * 17, 14), Vector2(14, 8))
		_view.draw_rect(box, RetroUI.INK_BLACK)
		_view.draw_rect(box.grow(-1), W3Rules.tint(glued[i]) if i < glued.size() else RetroUI.CHIP)


# Tur saati, madalya süreleri, kayıt noktaları. Tezgâhların önündeyken en iyi tur ve kopyalar.
func _draw_lap() -> void:
	var track := game.lane
	var p := game.progress
	var times: Array = track.info.times
	var area := Rect2(230, 27, 180, 30)
	_plate(area)
	if not track.running:
		if not track.is_unlocked():
			_say(area.get_center() + Vector2(0, 4), "PARKUR KİLİTLİ", RetroUI.ACCENT_RED, 11)
		elif p.laps[track.index] == 0:
			_say(area.get_center() + Vector2(0, -2), str(track.info.name), RetroUI.TEXT_LIGHT, 10)
			_say(area.get_center() + Vector2(0, 11), "BAŞLA kapısından geç", RetroUI.ACCENT_GREEN, 8)
		else:
			var medal := W3Tracks.medal(track.index, p.best[track.index])
			_text(area.position + Vector2(8, 12), "EN İYİ %.1f" % p.best[track.index], W3Tracks.MEDAL_TINTS[medal], 10)
			_text(area.position + Vector2(96, 12), W3Tracks.MEDALS[medal], W3Tracks.MEDAL_TINTS[medal], 10)
			_text(area.position + Vector2(8, 24), "%d kopya koşuyor  +%s/sn" % [p.copies(track.index), "%.1f" % p.copy_income(track.index) if p.copy_income(track.index) < 10.0 else W3Progress.short(p.copy_income(track.index))], RetroUI.TEXT_DIM, 8)
		return
	var now := W3Tracks.medal(track.index, track.time)
	_text(area.position + Vector2(8, 21), "%.1f" % track.time, W3Tracks.MEDAL_TINTS[now], 18)
	for i in 2:
		var goal: float = times[1 - i]
		var alive := track.time <= goal
		_text(area.position + Vector2(72, 11 + i * 12), "%s %d" % [W3Tracks.MEDALS[2 - i], int(goal)], W3Tracks.MEDAL_TINTS[2 - i] if alive else RetroUI.CHIP, 8)
	for i in track.stops.size():
		var box := Rect2(area.position + Vector2(138 + i * 12, 5), Vector2(9, 9))
		_view.draw_rect(box, RetroUI.INK_BLACK)
		_view.draw_rect(box.grow(-1), RetroUI.ACCENT_GREEN if i < track.stop else RetroUI.CHIP)
	if track.falls > 0:
		_text(area.position + Vector2(138, 25), "%d düşüş" % track.falls, RetroUI.ACCENT_RED, 8)
	if track.can_carry():
		_say(Vector2(320, 76), "[X] BULDOK TAŞISIN  +%d sn" % int(W3Track.CARRY_COST), RetroUI.ACCENT_AMBER, 11)


func _draw_keys() -> void:
	var ready := W3Progress.cards().filter(func(card: UpgradeData) -> bool: return game.progress.can_buy(card)).size()
	var words := "[%s] DEFTER" % SettingsManager.key_name(&"tree")
	var tint := RetroUI.TEXT_DIM
	if ready > 0:
		words += "  %d kart hazır" % ready
		tint = RetroUI.ACCENT_GREEN.lerp(Color.WHITE, 0.3 + 0.3 * sin(_clock * 5.0))
	_plate(Rect2(494, 318, 138, 34), 0.7)
	_text(Vector2(500, 331), words, tint, 8)
	_text(Vector2(500, 345), "[%s] KARIŞIM  %d/%d" % [SettingsManager.key_name(&"slopdex"), game.progress.found.size(), W3Rules.MIXES.size()], RetroUI.TEXT_DIM, 8)


func _draw_boss() -> void:
	var boss := game.boss
	var area := Rect2(150, 34, 340, 10)
	_view.draw_rect(area.grow(2.0), RetroUI.INK_BLACK)
	_view.draw_rect(area, Color("3a2030"))
	_view.draw_rect(Rect2(area.position, Vector2(area.size.x * _boss_seen, area.size.y)), Color.WHITE)
	_view.draw_rect(Rect2(area.position, Vector2(area.size.x * boss.hp / boss.max_hp, area.size.y)), RetroUI.ACCENT_RED if boss.rage else boss.tint())
	_view.draw_rect(Rect2(area.get_center().x, area.position.y, 1, area.size.y), RetroUI.INK_BLACK)
	_say(Vector2(320, 57), boss.title(), RetroUI.TEXT_LIGHT, 10)
	if boss.move_name() != "" and boss.clock < 1.6:
		_say(Vector2(320, 74), boss.move_name(), RetroUI.ACCENT_AMBER, 13, minf(1.0, (1.6 - boss.clock) * 3.0))
	var den := boss.den
	for i in den.most_hearts:
		var spot := Vector2(320 + (i - (den.most_hearts - 1) * 0.5) * 18.0, 312)
		var full := i < den.hearts
		_view.draw_rect(Rect2(spot - Vector2(7, 7), Vector2(14, 14)), RetroUI.INK_BLACK)
		_view.draw_rect(Rect2(spot - Vector2(6, 6), Vector2(12, 12)), Color("3f74d8") if full else Color("2b2638"))
		if full:
			_view.draw_rect(Rect2(spot - Vector2(3, 6), Vector2(6, 4)), Color("cfd6ea"))
			_view.draw_rect(Rect2(spot - Vector2(4, 0), Vector2(8, 5)), RetroUI.STICKER)


func _draw_stamp() -> void:
	var t := _stamp_age
	var slide := clampf(t / 0.16, 0.0, 1.0) * clampf((STAMP - t) / 0.25, 0.0, 1.0)
	var tint: Color = _stamp.tint
	var mid := 128.0
	_view.draw_rect(Rect2(0, mid - 34 * slide, 640, 68 * slide), Color(RetroUI.INK_BLACK, 0.86))
	_view.draw_rect(Rect2(0, mid - 34 * slide, 640, 2), tint)
	_view.draw_rect(Rect2(0, mid + 34 * slide - 2, 640, 2), tint)
	if slide < 0.9:
		return
	var hit := 1.0 + 1.6 * pow(1.0 - clampf((t - 0.1) / 0.22, 0.0, 1.0), 2.0)
	_say(Vector2(320, mid - 18), _stamp.top, RetroUI.TEXT_LIGHT, 9)
	var size := int(24.0 * hit)
	var wide := BOLD.get_string_size(_stamp.name, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	if wide > 610.0 and hit < 1.05:
		size = int(size * 610.0 / wide)
	_say(Vector2(320, mid + 8), _stamp.name, tint, size)
	_say(Vector2(320, mid + 26), _stamp.joke, RetroUI.TEXT_DIM, 10)