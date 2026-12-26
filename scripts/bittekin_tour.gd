extends "res://scripts/bittekin_talk.gd"
## Yeni açılan her şeyi elle gösteren rehber: pencereyi kendi açar, tarağıyla düğmeyi gösterir, basılması gerekeni oyuncuya bastırır.
## Metin ve sıra bittekin_lines.gd'deki "tour" konularıdır; @hedef adları _target()'ta, !işler _on_line()'dadır.
## Kusturmatik'te önce kendi tarağını kaptırır (gag), sonra zamanı geri alır (rew); ikisi de tek bir _gag saatinden çizilir.

const Show := preload("res://scripts/case_hack_show.gd")
const LEFT := 74.0
const RIGHT := 566.0
const GROUND := 352.0
## Tarak kasaya, kasadan ele: [fırlatır, yutar, kusar, yakalar] saniyeleri.
const FEEDS := [[1.7, 2.0, 3.1, 3.45], [5.3, 5.55, 6.3, 6.6], [8.2, 8.45, 9.1, 9.4]]
const SPITS := ["lahmacun_ok", "hamsi_ok", "erimis_ok"]
const RAGE := 10.7
const GAG_END := 12.3
const REWIND := 5.0
const NUDGES := ["Oraya değil lan! OKUN gösterdiği yere!", "Yeşil düğme. YEŞİL. Çimen rengi. Çimen ne, onu da mı anlatıyım?", "Körebe mi oynuyoz? İmleci yeşilin üstüne getir, sonra tıkla. İkisi ayrı iş.", "Tık dediğin parmakla olur. Hangi parmak? En uzunu. Yok o değil."]

var topic := ""
## Kendiliğinden bitmedi, oyuncu geçti.
var cut_short := false
var _tree: CanvasLayer
var _dex: CanvasLayer
var _case: CanvasLayer
var watching := false
## Beklenen: "" yazı, press ve wear oyuncunun tıklaması, show kasanın gösterisi, gag ve rew kendi sahnesi.
var _waiting := ""
var _goal := Rect2()
var _spot := Rect2()
var _x := LEFT
var _feet := GROUND
var _enter := 0.0
var _gag := 0.0
var _rush := false
var _heard := 0
var _nudge := 0
var _card := ""


func attach(scene: Node) -> void:
	_tree = scene.get_node("SkillTreeUI")
	_dex = scene.get_node("SlopdexUI")
	_case = scene.get_node("CaseHackUI")


## again: yeniden izleme; anahtar harcatmaz.
func play(id: String, again := false) -> void:
	begin(Lines.TOPICS[id].lines)
	topic = id
	cut_short = true
	watching = again
	_waiting = ""
	_goal = Rect2()
	_spot = Rect2()
	_x = LEFT
	_feet = GROUND
	_enter = 0.0
	_nudge = 0
	AudioManager.play_case_knock(4)
	_step()


func _finale() -> void:
	_go_home()
	cut_short = false
	skip()


func _clean() -> void:
	_waiting = ""
	_view.show()
	if _case != null:
		_case._kasa.modulate.a = 1.0


func _go_home() -> void:
	if _case.visible:
		_case.close()
	GameManager.is_skill_tree_open = true


# ---------------------------------------------------------------- satırlar

func _step() -> void:
	if not active:
		return
	_waiting = ""
	while not _queue.is_empty() and _useless(Lines.cut(_queue[0]).act):
		_queue.pop_front()
	if not _queue.is_empty() and _queue[0] in ["gag|", "rew|"]:
		_start_gag(_queue.pop_front() == "gag|")
		return
	super()


# O anki duruma uymayan satır: anahtarı olmayana "bas" denmez.
func _useless(act: String) -> bool:
	var full := GameManager.is_case_finished()
	var broke := GameManager.boss_tokens < 1
	match act:
		"press":
			return watching or full or broke
		"nokey":
			return watching or full or not broke
		"full":
			return watching or not full
		"wear":
			return not _case._verdict.is_visible_in_tree() or _case._won == null
	return false


func _on_line() -> void:
	match _act:
		"case":
			if not _case.visible:
				GameManager.case_requested.emit()
			_case._show_case()
		"dex":
			GameManager.album_page = 0
			GameManager.is_slopdex_open = true
			_dex._refresh()
		"album":
			GameManager.album_page = 1
			GameManager.is_slopdex_open = true
			_dex._refresh()
		"home":
			_go_home()
		"press":
			_waiting = "press"
			_next.hide()
		"wear":
			_waiting = "wear"
			_next.text = "GİYMEM LAN"
	if not _card.is_empty():
		_center_card()
	if _aim in ["album_found", "album_own", "album_empty"]:
		_reveal_cell()
	_goal = _target(_aim)
	_place_hero()


func _fill(text: String) -> String:
	_card = ""
	if _aim.begins_with("card:"):
		_card = _aim.substr(5)
		var data: UpgradeData = _tree._by_id[_card]
		var wanted := data.title
		while not GameManager.is_upgrade_unlocked(data) and _tree._by_id.has(data.parent_id):
			data = _tree._by_id[data.parent_id]
		if data.id != _card:
			_card = data.id
			text = Lines.BEHIND.replace("{card}", wanted)
	if _case._won != null:
		text = text.replace("{won}", _case._won.display_name)
	return super(text)


func _center_card() -> void:
	_tree._zoom_at(2 - _tree._zoom, _tree._window.size * 0.5)
	var home: Vector2 = _tree._window.size * 0.5 - _tree._by_id[_card].tree_position * _tree._canvas.scale
	var tween := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(_tree._canvas, "position", home, 0.35)
	tween.parallel().tween_callback(_tree._window.queue_redraw)
	tween.tween_callback(_tree._window.queue_redraw)


# Anlatılan kare albümün görünen yerine kayar.
func _reveal_cell() -> void:
	var at := _album_cell(_aim)
	if at.x >= 0:
		_dex._album._scroll.scroll_horizontal = int(at.x * _dex._album.CELL) - 200
		_dex._album._scroll.scroll_vertical = int(at.y * _dex._album.CELL) - 80


# Hedefin üstüne basmasın: sol altta durur, orası doluysa sağa geçer, ikisi de doluysa yukarı çıkar.
func _place_hero() -> void:
	var foot := GROUND
	if _goal.position.y > 270.0 and _goal.size.x > 400.0:
		foot = _goal.position.y - 4.0
	_feet = foot
	var room := Rect2(LEFT - 74.0, foot - 160.0, 152.0, 160.0)
	_x = RIGHT if _goal.has_area() and _goal.intersects(room) else LEFT


func _layout() -> Vector2:
	var x := 156.0 if _x < 320.0 else 146.0
	if not _goal.has_area():
		return Vector2(x, 150)
	if _aim == "equip":
		return Vector2(x, 4)
	if _goal.get_center().y < 170.0:
		return Vector2(x, clampf(_goal.end.y + 40.0, 130.0, 246.0))
	return Vector2(x, clampf(_goal.position.y - 148.0, 6.0, 246.0))


# ---------------------------------------------------------------- hedefler

func _target(id: String) -> Rect2:
	var spot: Control = null
	match id:
		"bytes": spot = _tree._balance
		"count": spot = _tree._count
		"wardrobe": spot = _tree._wardrobe
		"start": spot = _tree._start_button
		"freaks": spot = _tree._freaks
		"dex_button": spot = _tree._dex
		"case_button": spot = _tree._case
		"case_tab": spot = _case._tab
		"keys": spot = _case._keys
		"kasa": spot = _case._kasa
		"hack": spot = _case._hack
		"equip": spot = _case._equip
		"dex_sum": spot = _dex._summary
		"dex_note": spot = _dex._flavor
		"dex_found": spot = _dex_card(false)
		"dex_locked": spot = _dex_card(true)
	if id.begins_with("card:"):
		spot = _tree._cards[_card]
	if id.begins_with("album_"):
		return _album_rect(id)
	if spot == null or not spot.is_visible_in_tree():
		return Rect2()
	return spot.get_global_rect().intersection(SCREEN)


func _dex_entry(hidden: bool) -> int:
	var total := GameManager.slopdex_entries.size()
	for i in total:
		var entry: SlopdexEntryData = GameManager.slopdex_entries[total - 1 - i]
		if (GameManager.discovered_slopdex.get(entry.id, 0) == 0) == hidden and entry.rarity_tier != "Secret":
			return i
	return -1


func _dex_card(hidden: bool) -> Control:
	var at := _dex_entry(hidden)
	return _dex._cards[at] if at >= 0 and at < _dex._cards.size() else null


# Kutucuktaki yazı fare olmadan da dolsun.
func _hover_dex(hidden: bool) -> void:
	var at := _dex_entry(hidden)
	if at >= 0 and _dex._flavor.text == _dex.HINT:
		_dex._inspect(GameManager.slopdex_entries[GameManager.slopdex_entries.size() - 1 - at], hidden)


func _album_cell(id: String) -> Vector2i:
	var parts: Array = _dex._album._parts
	for y in parts.size():
		for x in parts.size():
			var made: bool = _dex._album._count(Vector2i(x, y)) > 0
			if id == "album_own" and x == y or id == "album_found" and made or id == "album_empty" and not made and x != y:
				return Vector2i(x, y)
	return Vector2i(-1, -1)


func _album_rect(id: String) -> Rect2:
	var sheet: Control = _dex._album._sheet
	if not sheet.is_visible_in_tree():
		return Rect2()
	var from := sheet.global_position
	var head: float = _dex._album.HEAD
	var cell: float = _dex._album.CELL
	var wide: float = cell * _dex._album._parts.size()
	var room: Rect2 = _dex._album._scroll.get_global_rect()
	match id:
		"album_top":
			return Rect2(from + Vector2(head, 0), Vector2(wide, head)).intersection(room)
		"album_left":
			return Rect2(from + Vector2(0, head), Vector2(head, wide)).intersection(room)
	var at := _album_cell(id)
	return Rect2(from + Vector2(head, head) + Vector2(at) * cell, Vector2(cell, cell)).intersection(room) if at.x >= 0 else Rect2()


# ---------------------------------------------------------------- bekleme

func _may_advance() -> bool:
	match _waiting:
		"gag", "rew":
			_rush = true
			return false
		"show":
			_case._show.skip()
			return false
		"press":
			if _text.visible_characters >= 0:
				return true
			_scold()
			return false
	return true


# Yanlış yere basana.
func _scold() -> void:
	_text.text = NUDGES[_nudge % NUDGES.size()]
	_nudge += 1
	_text.visible_characters = 0
	_shown = 0.0
	_relapse = 0.35
	_voice("goof")
	RetroUI.pop_label(_panel, 1.05)


func _tick(delta: float) -> void:
	_enter = minf(1.0, _enter + delta * 3.2)
	match _waiting:
		"press":
			if _case._show.playing or _case._verdict.visible:
				_waiting = "show"
				_view.hide()
			elif _case._hack.disabled:
				_step()
				return
		"show":
			if not _case._show.playing:
				_view.show()
				_step()
				return
		"wear":
			if _case._equip.disabled:
				_step()
				return
		"gag", "rew":
			_tick_gag(delta)
			return
	if _act in ["found", "locked"]:
		_hover_dex(_act == "locked")
	var now := _target(_aim)
	if now != _goal:
		_goal = now
		_panel.position = _layout()
	_view.hole = _goal if _waiting in ["press", "wear"] else Rect2()
	var rest := Rect2(_goal.get_center(), Vector2.ZERO) if not _spot.has_area() else _spot
	var pull := 1.0 - exp(-11.0 * delta)
	_spot = Rect2(rest.position.lerp(_goal.position, pull), rest.size.lerp(_goal.size, pull)) if _goal.has_area() else Rect2()


# ---------------------------------------------------------------- çizim

func _paint() -> void:
	if _waiting in ["gag", "rew"]:
		_paint_gag()
		return
	_paint_shade()
	if _spot.has_area():
		_paint_marker(_spot.grow(5.0))
	var sway := sin(_clock * 1.9)
	var feet := Vector2(_x, _feet + 240.0 * pow(1.0 - _enter, 2.0))
	if _mood == "l":
		_paint_medal(Vector2(_x, _feet - 80.0), 64.0)
		return
	var mirror := -1.0 if _x > 320.0 else 1.0
	var swing := 0.16 * sin(_clock * 2.3)
	if _goal.has_area():
		# Tarağın ucu hedefe bakar, arada dürter.
		var way := _goal.get_center() - BittekinArt.hand(feet, 1.0, 0.0, Vector2(mirror, 1.0))
		swing = clampf(atan2(way.x * mirror, -way.y), -0.5, 2.2) - BittekinArt.LEAN + 0.1 * sin(_clock * 9.0) * maxf(0.0, sin(_clock * 2.0))
	var mug := _mug()
	var tilt := 0.03 * sway
	if _relapse > 0.0:
		mug = Mug.SHOUT
		tilt = 0.18 * sin(_relapse * 30.0) * _relapse * 2.0
	BittekinArt.draw(_view, mug as BittekinArt.Mug, feet, 1.0, swing, tilt, _breath() * Vector2(mirror, 1.0))


func _shade_tint() -> Color:
	return Color(Color("050a18") if _mood == "l" else RetroUI.BG_CRT, (0.74 if _mood == "l" else 0.6) * _enter)


# Hedef dışında her yer kararır.
func _paint_shade() -> void:
	var tint := _shade_tint()
	if not _spot.has_area():
		_view.draw_rect(SCREEN.grow(12), tint)
		return
	var hole := _spot.grow(5.0)
	_view.draw_rect(Rect2(-12, -12, 664, hole.position.y + 12), tint)
	_view.draw_rect(Rect2(-12, hole.end.y, 664, 372 - hole.end.y), tint)
	_view.draw_rect(Rect2(-12, hole.position.y, hole.position.x + 12, hole.size.y), tint)
	_view.draw_rect(Rect2(hole.end.x, hole.position.y, 652 - hole.end.x, hole.size.y), tint)


## Okun çıktığı kutu.
func _marker_box() -> Rect2:
	return _panel.get_rect()


# Kırmızı keçeli kalemle halka ve ok; çizgi saniyede altı kez yeniden çekilir.
func _paint_marker(hole: Rect2) -> void:
	var beat := floorf(_clock * 6.0)
	var loop := PackedVector2Array()
	var reach := hole.size * 0.5 * (1.12 if hole.size.x < 300.0 else 1.01) + Vector2(4, 5)
	for i in 40:
		var a := -2.2 + i / 39.0 * TAU * 1.12
		var corner := Vector2(signf(cos(a)) * pow(absf(cos(a)), 0.55), signf(sin(a)) * pow(absf(sin(a)), 0.55))
		loop.append(hole.get_center() + corner * (reach + Vector2.ONE * (1.4 * sin(i * 2.1 + beat * 1.7) + i * 0.09)))
	for pen: Array in [[RetroUI.STICKER, 5.5], [RetroUI.PEN_RED, 3.0]]:
		_view.draw_polyline(loop, pen[0], pen[1])
	if _locking > 0.35:
		return
	var box := _marker_box()
	var from := hole.get_center().clamp(box.position + Vector2(24, 0), box.end - Vector2(24, 0))
	var tip := from.clamp(hole.position, hole.end)
	var way := from.direction_to(tip)
	var gap := from.distance_to(tip)
	if gap < 22.0:
		return
	tip -= way * (9.0 + 3.0 * sin(_clock * 8.0))
	var side := way.orthogonal()
	var body := PackedVector2Array()
	for i in 13:
		var k := i / 12.0
		body.append(from.lerp(tip, k) + side * (minf(26.0, gap * 0.22) * sin(PI * k) + 0.8 * sin(i * 3.0 + beat)))
	var nose := body[-1].direction_to(tip) if body[-1] != tip else way
	nose = (tip - body[9]).normalized()
	for pen: Array in [[RetroUI.STICKER, 7.0], [RetroUI.PEN_RED, 4.0]]:
		_view.draw_polyline(body, pen[0], pen[1])
		for turn: float in [2.5, -2.5]:
			_view.draw_line(tip, tip + nose.rotated(turn) * 14.0, pen[0], pen[1])


# ---------------------------------------------------------------- tarağını kaptırması

func _start_gag(forward: bool) -> void:
	_panel.hide()
	_view.hole = Rect2()
	_age = 0.0
	_rush = false
	_heard = 0
	_waiting = "gag" if forward else "rew"
	_gag = 0.0 if forward else GAG_END
	_case._kasa.modulate.a = 0.0
	if not forward:
		_voice("rewind")


func _tick_gag(delta: float) -> void:
	if _waiting == "rew":
		_gag -= delta * REWIND * (3.0 if _rush else 1.0)
		if _gag <= 0.0:
			_case._kasa.modulate.a = 1.0
			_mood = "s"
			_spot = Rect2()
			_voice("lick")
			_step()
		return
	_gag += delta * (4.0 if _rush else 1.0)
	var cues: Array = []
	for feed: Array in FEEDS:
		cues.append([feed[0], AudioManager.play_kes.bind("grab")])
		cues.append([feed[1], AudioManager.play_case.bind("gulp")])
		cues.append([feed[2], AudioManager.play_case.bind("burp")])
		cues.append([feed[3], _voice.bind("splat")])
	cues.append([RAGE, _voice.bind("threat")])
	while _heard < cues.size() and cues[_heard][0] <= _gag:
		if not _rush:
			(cues[_heard][1] as Callable).call()
			_bump(3.0)
		_heard += 1
	if _gag >= RAGE and not _rush:
		_bump(2.5)
	if _gag >= GAG_END:
		# Sinirli duruş ciddi satırın arkasında da sürsün diye kasa gizli kalır.
		_gag = GAG_END
		_x = LEFT
		_feet = GROUND
		_step()


# Eldeki eşya: 0 tarak, sonra sırayla kusulanlar.
func _load(at: int) -> Texture2D:
	return null if at == 0 else SkinCatalog.icon(SkinCatalog.by_id(SPITS[at - 1]))


func _say(line: String, at: Vector2, size: int, tint: Color, turn := 0.0) -> void:
	_view.draw_set_transform(at, turn)
	_view.draw_string_outline(RetroUI.TITLE_FONT, Vector2(-300, 0), line, HORIZONTAL_ALIGNMENT_CENTER, 600, size, 8, RetroUI.INK_BLACK)
	_view.draw_string(RetroUI.TITLE_FONT, Vector2(-300, 0), line, HORIZONTAL_ALIGNMENT_CENTER, 600, size, tint)
	_view.draw_set_transform(Vector2.ZERO)


func _paint_gag() -> void:
	var t := _gag
	_view.draw_rect(SCREEN.grow(12), Color(RetroUI.BG_CRT, 0.93 * smoothstep(0.0, 0.5, t)))
	var kasa: Vector2 = _case._kasa.get_global_rect().get_center() + Vector2(0, 4)
	var mouth := kasa + Vector2(0, 26)
	var angry := t >= RAGE
	var feet := Vector2(lerpf(LEFT, 168.0, smoothstep(0.0, 0.9, t)), GROUND - 6.0 * absf(sin(t * 12.0)) * float(t < 0.9))
	if angry:
		feet += Vector2(randf_range(-2.5, 2.5), randf_range(-1.5, 1.5))
	var hand := BittekinArt.hand(feet, 1.0)
	# Kasanın ve elin hali, geçilen son olaya bağlıdır.
	var held := 0
	var full := false
	var gape := 0.0
	var flying := -1
	var from := hand
	var to := mouth
	var part := 0.0
	for i in FEEDS.size():
		var feed: Array = FEEDS[i]
		if t >= feed[0]:
			held = -1
		if t >= feed[0] and t < feed[1]:
			flying = i
			part = inverse_lerp(feed[0], feed[1], t)
		if t >= feed[0] - 0.35 and t < feed[1] or t >= feed[2] and t < feed[3]:
			gape = 1.0
		full = full or t >= feed[1] and t < feed[2]
		if t >= feed[2] and t < feed[3]:
			flying = i + 1
			from = mouth
			to = hand
			part = inverse_lerp(feed[2], feed[3], t)
		if t >= feed[3]:
			held = i + 1
	var mug := Show.Mug.OPEN if gape > 0.0 else (Show.Mug.STUFFED if full else (Show.Mug.SCARED if angry else Show.Mug.CALM))
	var churn := 0.05 * sin(t * 32.0) * float(full)
	Show.draw_kasa(_view, mug, kasa, 1.0, hand, 0.03 * sin(t * 50.0) * float(angry), Vector2(1.0 + churn, 1.0 - churn))
	var face := Mug.TALK if fmod(t, 0.24) > 0.12 else Mug.GOOF
	if full or gape > 0.0:
		face = Mug.GOOF_2
	elif angry:
		face = Mug.FURY_TALK if fmod(t, 0.2) > 0.1 else Mug.FURY
	elif held == 3:
		face = Mug.SIDE
	elif held > 0:
		face = Mug.SHOUT if fmod(t, 0.3) > 0.1 else Mug.POKED
	# Fırlatmadan önce kolunu gerer.
	var swing := 0.3 * smoothstep(0.9, 1.4, t)
	for feed: Array in FEEDS:
		swing -= 0.8 * smoothstep(feed[0] - 0.35, feed[0] - 0.1, t) * (1.0 - smoothstep(feed[0], feed[0] + 0.12, t))
	if held == 0:
		BittekinArt.draw(_view, face, feet, 1.0, swing)
	else:
		BittekinArt.draw_holding(_view, face, feet, 1.0, _load(held) if held > 0 else null, 2.4, swing, 0.0, Vector2.ONE, Vector2(0, 2.0 * sin(t * 9.0)))
	if flying >= 0:
		var spot := from.lerp(to, part) + Vector2(0, -46.0 * sin(PI * part))
		_view.draw_set_transform(spot, part * TAU, Vector2.ONE * (1.0 if flying == 0 else 2.4) * (lerpf(1.0, 0.35, part) if to == mouth else lerpf(0.35, 1.0, part)))
		if flying == 0:
			BittekinArt.stamp(_view, "bittekin_tarak", 0)
		else:
			var icon := _load(flying)
			_view.draw_texture(icon, -icon.get_size() * 0.5)
		_view.draw_set_transform(Vector2.ZERO)
	if held == 3 and not angry:
		for i in 3:
			var drip := fmod(t * 0.9 + i * 0.33, 1.0)
			_view.draw_rect(Rect2(hand + Vector2(-6 + i * 6, -14 + 50.0 * drip * drip), Vector2(2, 4)), Color("f08bb0"))
	_paint_gag_words(t, kasa, feet)
	if _waiting == "rew":
		_paint_rewind()


func _paint_gag_words(t: float, kasa: Vector2, feet: Vector2) -> void:
	var lips := feet + Vector2(16, -154)
	var burp := kasa + Vector2(54, -52)
	if t > 0.9 and t < 1.7:
		RetroUI.draw_bubble(_view, lips, "Al tarağımı. Ama geri ver ha.")
	elif t > 2.2 and t < 3.1:
		RetroUI.draw_bubble(_view, lips, "Eee? Tarağım?")
		RetroUI.draw_bubble(_view, burp, "mmhpf")
	elif t > 3.45 and t < 5.0:
		_say("LAHMACUN MU LAN BU?!", Vector2(330, 74), 26, RetroUI.ACCENT_AMBER, -0.04)
		if t > 4.2:
			RetroUI.draw_bubble(_view, lips, "Hüsnü lahmacunla taranır mı!")
	elif t > 6.6 and t < 8.0:
		_say("HAMSİ?!", Vector2(330, 74), 34, RetroUI.SHIELD_BLUE, 0.05)
		if t > 7.1:
			RetroUI.draw_bubble(_view, lips, "Saçım balık kokucak! Yine!")
	elif t > 9.6 and t < RAGE:
		RetroUI.draw_bubble(_view, lips, "...")
		RetroUI.draw_bubble(_view, burp, "pardon")
	elif t >= RAGE:
		var pop := 1.0 + 0.7 * pow(maxf(0.0, 1.0 - (t - RAGE) * 6.0), 2.0)
		_say("TARAĞIMI. VER.", Vector2(330, 78), int(34 * pop), RetroUI.ACCENT_RED, 0.02 * sin(t * 60.0))


# Kaset geri sarıyor: kayan karlı şeritler ve sayaç.
func _paint_rewind() -> void:
	_view.draw_rect(SCREEN.grow(12), Color(RetroUI.SHIELD_BLUE, 0.16))
	for i in 5:
		var y := fposmod(i * 83.0 - _age * 420.0, 400.0) - 20.0
		_view.draw_rect(Rect2(-12, y, 664, 7.0 + 5.0 * (i % 3)), Color(RetroUI.STICKER, 0.16))
		for k in 26:
			var x := fposmod(sin(k * 12.9 + i * 78.2 + floorf(_age * 30.0)) * 43758.5, 640.0)
			_view.draw_rect(Rect2(x, y + fmod(k * 3.7, 11.0), 6.0 + fmod(k * 5.0, 17.0), 1.5), Color(RetroUI.STICKER, 0.8))
	for i in 2:
		var x := 30.0 + i * 17.0
		_view.draw_colored_polygon(PackedVector2Array([Vector2(x, 38), Vector2(x + 16, 28), Vector2(x + 16, 48)]), RetroUI.STICKER)
	_view.draw_string(RetroUI.TITLE_FONT, Vector2(72, 45), "GERİ SARILIYOR", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, RetroUI.STICKER)
	_view.draw_string(RetroUI.TITLE_FONT, Vector2(470, 45), "-00:%05.2f" % maxf(0.0, _gag), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, RetroUI.STICKER)
	_paint_medal(Vector2(566, 282), 58.0)
