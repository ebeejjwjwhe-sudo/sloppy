extends BolumSahne
## WORLD 4: YÜRÜ BAKALIM (v2 — Bağımsız Cilalı Görünüm, El Hissi ve UI)
## Kurallar w4_yol_v2.gd içindedir; burası girdi, çizim, ses, önizleme ve anlatıcıdır.
## NOT: class_name tanımlanmaz; docs/bekleyen_w45/.gdignore altında güvenle durur.

const YolV2 := preload("res://docs/bekleyen_w45/w4/w4_yol_v2.gd")

const GROUND := 236.0
const HERO := 190.0
const BELT_Y := 292.0
const CELL := 42.0
const SKIES: Array[Array] = [
	[Color("7ec8e8"), Color("f6e7b8"), Color("8a9a6a")],
	[Color("6a5a7a"), Color("c79a7a"), Color("6e4f3a")],
	[Color("1f1830"), Color("55406a"), Color("3a3350")],
]
const LINES := {
	"ilk": "Ben SAĞ TEK. Sol tekim kayıp. Yolun sonundaymış. Sen beni giydir, ben yürürüm. Zaten durmayı bilmiyorum.",
	"taban": "Alttaki kutular TABANIN. Her basışta sıradaki taş çalışır. ZIPLA'dan hemen sonra KILIÇ: TEPEDEN İNİŞ, üç kat vurur!",
	"dizme": "Taşları FAREYLE TUT, yerini değiştir. Sürüklerken hangi ÇİFT ve KAYNAŞMA doğacağını oklarla göreceksin.",
	"geri": "[w3_left] BASILI TUT: geri geri yürürüm. Yön değiştirince MAKAS ADIM açılır, sıradaki taş güçlenir!",
	"kos": "[w3_right] BASILI TUT: koşarım. Nefesim bitince patlama dalgası çıkar!",
	"kamp": "KAMP! Taş seç, tabana koy. Aynı taş Sv.3 olunca EVRİM açılır. ÖRS varsa yan yana iki Sv.2 taşı KAYNAŞTIR!",
	"olay": "Yol üstünde bir şey çıktı! Durup bakalım, fırsat kaçmaz.",
	"evrim": "EVRİM AÇILDI! Bu taş artık bambaşka basıyor!",
	"kaynasma": "KAYNAŞMA! İki taş tek yuvada birleşti, bir yuva da boşa çıktı!",
	"dugum": "DÜĞÜM! Yuvalarımı bağlıyor! Geri üç adım at, ip kopunca kendisi sersemler!",
	"sakiz": "SAKIZ! Uyarıyı görünce geri yürü, sakız kendi suratına geri teper!",
	"soltek": "SOL TEK! Her 3. taşımı aynalıyor. 3. adıma KALKAN ya da ZIPLA denk getir, tökezlesin!",
	"oldu": "Tabanım yandı. Bağcıklar duruyor. Köye yeni yapılar kur, tekrar çıkarız. Ben hiç oturmam zaten.",
	"kazandi": "Sol tek küsmüş. Ters giymişler bir gün. Barıştık. Artık ÇİFTİZ. Yol dikleşti, bir daha yürüyelim mi?",
}

var yol := YolV2.new()
var _drag := -1
var _card := -1
var _flash: Array[float] = []
var _pair_age := 9.0
var _pair := ""
var _lunge := 0.0
var _hurt := 0.0
var _squash := 0.0
var _seen_x := 0.0
var _hot: Array[Dictionary] = []
var _arrow := {}
var _footprints: Array[Dictionary] = []
var _codex_open := false
var _combo_pop := 0.0
var _lock_in := 0.0


func _ready() -> void:
	super()
	yol.happened.connect(_on_event)
	yol.restore()
	yol.store()
	if yol.best == 0:
		say(LINES.ilk)


func _cheats() -> Array[Array]:
	var leap := func(leg: int) -> void:
		yol.start()
		for i in yol.slots.size():
			yol.slots[i] = {"id": ["zipla", "kilic", "kalkan", "tekme", "kilic", "ates", "ok", "ok", "corap"][i], "lv": 1 + leg / 2}
		yol.leg = leg - 1
		yol.go_on()
		yol._due = yol._due.slice(yol._due.size() - 1)
		yol._due[0].at = 260.0
	return [
		["BOSS: DÜĞÜM", leap.bind(3)],
		["BOSS: SAKIZ", leap.bind(7)],
		["BOSS: SOL TEK", leap.bind(11)],
		["OLAY: TAŞ ÖRSÜ", func() -> void: yol.trigger_event_now("tas_orsu")],
		["OLAY: OTOMAT", func() -> void: yol.trigger_event_now("bozuk_otomat")],
		["KAYNAŞMA HAZIRLA", func() -> void:
			if yol.state != "yol" and yol.state != "kamp":
				yol.start()
			yol.houses["ors"] = maxi(1, yol.house("ors"))
			yol.slots[0] = {"id": "kilic", "lv": 2}
			yol.slots[1] = {"id": "ates", "lv": 2}
			yol._arrive()],
		["SV.3 EVRİM VER", func() -> void:
			if yol.state != "yol":
				yol.start()
			yol.put({"id": "kilic", "lv": 3}, 0)],
		["KAMPA VAR", func() -> void:
			if yol.state != "yol":
				yol.start()
			yol._arrive()],
		["+300 BAĞCIK", func() -> void: yol.laces += 300],
		["KÖYE DÖN", func() -> void:
			_codex_open = false
			yol.state = "koy"],
		["WORLD 5'E GEÇ", GameManager.open_chapter.bind(GameManager.CHAPTER_5)],
		["WORLD 3'E DÖN", GameManager.open_chapter.bind(GameManager.CHAPTER_3)],
	]


func _voice() -> void:
	audio.play("adim", randf_range(1.6, 2.2), 20, 8.0)


func _once(id: String) -> void:
	if "_" + id in yol.seen or not LINES.has(id):
		return
	if id in ["kamp", "dugum", "sakiz", "soltek", "olay", "kaynasma"]:
		hush()
	yol.seen.append("_" + id)
	var words: String = LINES[id]
	for action: String in ["w3_left", "w3_right"]:
		words = words.replace("[%s]" % action, "[%s]" % W3Lines.key_name(action))
	say(words)


func _tick(delta: float) -> void:
	_pair_age += delta
	_lunge = maxf(0.0, _lunge - delta * 5.0)
	_hurt = maxf(0.0, _hurt - delta * 3.0)
	_squash = maxf(0.0, _squash - delta * 6.5)
	_combo_pop = maxf(0.0, _combo_pop - delta * 4.0)
	_lock_in = maxf(0.0, _lock_in - delta * 1.2)
	for i in _flash.size():
		_flash[i] = maxf(0.0, _flash[i] - delta * 3.0)
	for i in range(_footprints.size() - 1, -1, -1):
		_footprints[i].age += delta
		if float(_footprints[i].age) > 2.4:
			_footprints.remove_at(i)
	if not _arrow.is_empty():
		_arrow.t += delta * 5.0
		if _arrow.t > 1.0:
			_arrow = {}
	var has_boss := yol.foes.any(func(foe: Dictionary) -> bool: return foe.boss)
	AudioManager.music.order = ["run_0", "run_2", "run_4"][yol.place()] if yol.state in ["yol", "kamp", "olay"] and not has_boss else ("boss_2_0" if yol.state == "yol" else "tree")
	if yol.state != "yol":
		return
	yol.way = -1 if Input.is_action_pressed(&"w3_left") else 1
	yol.running = Input.is_action_pressed(&"w3_right") and yol.breath > 0.02
	yol.tick(delta * (0.35 if _drag >= 0 else 1.0))
	_seen_x = lerpf(_seen_x, yol.x, minf(1.0, delta * 12.0))
	if yol.leg == 0:
		if yol.steps > 3:
			_once("taban")
		if yol.steps > 16:
			_once("dizme")
	elif yol.leg == 1 and yol.steps > 4:
		_once("geri")
	elif yol.leg == 2:
		_once("kos")


func _on_event(event: StringName, detail: Dictionary) -> void:
	var hero := Vector2(HERO, GROUND)
	match event:
		&"walk":
			_seen_x = 0.0
			_drag = -1
			_footprints.clear()
			_flash.resize(yol.slots.size())
			_flash.fill(0.0)
		&"step":
			var s_idx := int(detail.slot)
			if s_idx >= 0 and s_idx < _flash.size():
				_flash[s_idx] = 1.0
			_squash = 1.0
			audio.play("adim", 1.0 + 0.05 * s_idx)
			# Toz bulutu ve renkli ayak izi
			var step_id: String = str(detail.id)
			var step_tint: Color = YolV2.tile_info(step_id).tint if step_id != "" else RetroUI.BEVEL_DARK
			_footprints.append({"x": yol.x, "tint": step_tint, "age": 0.0, "id": step_id, "fusion": bool(detail.get("fusion", false))})
			if _footprints.size() > 28:
				_footprints.pop_front()
			burst(hero + Vector2(-4 * yol.way, 0), step_tint.lightened(0.2), 4, 55.0)
			if step_id != "":
				_play_tile(step_id)
			if detail.pair != "":
				_pair = detail.pair
				_pair_age = 0.0
				_combo_pop = 1.0
				audio.play("zincir", 1.0 + 0.04 * s_idx)
				jolt(2.0)
			elif bool(detail.get("fusion", false)):
				_combo_pop = 1.0
				audio.play("sihir", 1.1)
				jolt(2.5)
		&"found":
			pop(hero + Vector2(0, -96), "YENİ ÇİFT!", RetroUI.ACCENT_AMBER, 12)
		&"evolve":
			_once("evrim")
			_lock_in = 1.0
			pop(hero + Vector2(0, -104), "EVRİM: " + str(detail.name), RetroUI.ACCENT_AMBER, 13)
			burst(hero + Vector2(0, -30), RetroUI.ACCENT_AMBER, 20, 140.0)
			audio.play("uyandi")
			jolt(4.0)
		&"fuse":
			_once("kaynasma")
			_lock_in = 1.0
			pop(Vector2(320, 260), "KAYNAŞMA: " + str(detail.name), RetroUI.ACCENT_AMBER, 14)
			burst(Vector2(320, 290), RetroUI.ACCENT_AMBER, 26, 160.0)
			audio.play("karisim")
			jolt(4.5)
		&"scissor":
			pop(hero + Vector2(0, -82), "MAKAS ADIM!", RetroUI.ACCENT_AMBER, 10)
			audio.play("atil", 1.2)
		&"sprint_burst":
			pop(hero + Vector2(12, -74), "NEFES PATLAMASI!", RetroUI.SHIELD_BLUE, 11)
			burst(hero + Vector2(18, -24), RetroUI.SHIELD_BLUE, 14, 150.0)
			audio.play("roket", 1.2)
			jolt(3.0)
		&"echo":
			pop(hero + Vector2(0, -88), "YANKI!", RetroUI.ACCENT_GREEN, 10)
			burst(hero + Vector2(0, -28), RetroUI.ACCENT_GREEN, 10, 120.0)
			audio.play("cit", 1.1)
		&"crit":
			pop(Vector2(_screen(detail.x), GROUND - 56), "KRİTİK!", RetroUI.ACCENT_AMBER, 12)
		&"armor_hit":
			pop(Vector2(_screen(detail.x), GROUND - 52), "ZIRH", RetroUI.SHIELD_BLUE, 10)
			audio.play("siper", 1.3)
		&"shatter":
			pop(Vector2(_screen(detail.x), GROUND - 64), "ZIRH KIRILDI!", RetroUI.ACCENT_AMBER, 11)
			audio.play("kirildi")
			jolt(3.0)
		&"blast":
			burst(Vector2(_screen(detail.x), GROUND - 24), RetroUI.ACCENT_RED, 22, 180.0)
			audio.play("patla")
			jolt(5.0)
		&"pushed":
			pop(hero + Vector2(-14, -76), "İTİLDİN!", RetroUI.ACCENT_RED, 10)
		&"stolen":
			pop(hero + Vector2(-10, -84), "ADIM ÇALINDI!", RetroUI.ACCENT_RED, 10)
		&"counter":
			_lock_in = 1.0
			pop(hero + Vector2(40, -104), str(detail.text), RetroUI.ACCENT_GREEN, 14)
			burst(hero + Vector2(40, -40), RetroUI.ACCENT_GREEN, 18, 160.0)
			audio.play("karisim", 1.15)
			jolt(5.5)
		&"road_event":
			_once("olay")
			audio.play("sandik")
		&"event_done":
			pop(hero + Vector2(0, -88), str(detail.outcome), RetroUI.ACCENT_AMBER, 11)
			audio.play("basamak")
		&"reroll":
			audio.play("al", 1.25)
		&"hit":
			var at := Vector2(_screen(detail.x), GROUND - 34)
			pop(at + Vector2(randf_range(-8, 8), -14), str(ceili(detail.amount)), RetroUI.STICKER if detail.amount < 15.0 else RetroUI.ACCENT_AMBER, 10 if detail.amount < 15.0 else 15)
			burst(at, RetroUI.ACCENT_RED, 5)
			audio.play("et_%d" % (randi() % 3))
			if detail.amount >= 15.0:
				jolt(3.0)
		&"dead":
			burst(Vector2(_screen(detail.x), GROUND - 26), RetroUI.STICKER, 22, 170.0)
			audio.play("ol")
			jolt(2.5)
		&"pay":
			pop(Vector2(_screen(detail.x), GROUND - 60), "+%d" % detail.amount, YolV2.TILES.para.tint, 9)
			audio.play("para")
		&"heal":
			pop(hero + Vector2(0, -70), "+%d" % ceili(detail.amount), RetroUI.ACCENT_GREEN, 11)
		&"ouch":
			_hurt = 1.0
			jolt(5.0)
			audio.play("vur")
			pop(hero + Vector2(-10, -66), "-%d" % ceili(detail.amount), RetroUI.ACCENT_RED, 13)
		&"block":
			pop(hero + Vector2(8, -66), "TIN", RetroUI.SHIELD_BLUE, 11)
			audio.play("siper")
		&"dodge":
			pop(hero + Vector2(8, -80), "ISKA", RetroUI.TEXT_DIM, 9)
		&"boss":
			_once(detail.kind)
			_lock_in = 1.0
			audio.play("boss_ciglik")
			jolt(8.0)
		&"tied":
			audio.play("kapi", 1.4)
		&"untied":
			audio.play("sok")
			pop(hero + Vector2(0, -90), "DÜĞÜM ÇÖZÜLDÜ", RetroUI.ACCENT_GREEN, 11)
		&"gum":
			audio.play("bant")
			pop(hero + Vector2(0, -14), "YAPIŞTI! GERİ YÜRÜ", Color("ff8fc0"), 11)
		&"mirror":
			var tname: String = str(YolV2.tile_info(str(detail.id)).name)
			pop(hero + Vector2(110, -100), "AYNA: " + tname, Color("ff8fc0"), 9)
		&"camp":
			_card = -1
			audio.play("basamak")
			_once("kamp")
		&"put":
			audio.play("yapis", 1.2)
		&"over":
			audio.play("karisim" if detail.won else "ofke")
			hush()
			say(LINES.kazandi if detail.won else LINES.oldu)


func _play_tile(id: String) -> void:
	match id:
		"kilic", "tekme", "ates_kilic", "soygun_bicagi":
			_lunge = 1.0
			audio.play("kes_%d" % (randi() % 3))
		"zipla", "roket_tekme":
			audio.play("zipla")
		"ok", "ates_yagmuru":
			audio.play("firlat")
			if not yol.foes.is_empty():
				_arrow = {"t": 0.0, "to": _screen(yol.foes[-1].x)}
		"ates":
			audio.play("patla", 1.5, 45, -8.0)
			for foe in yol.foes:
				if foe.x - yol.x < 120.0:
					burst(Vector2(_screen(foe.x), GROUND - 16), YolV2.TILES.ates.tint, 8, 90.0)
		"can", "yanki_cani":
			audio.play("cit", 1.4)
		"kale_corap":
			audio.play("siper", 1.1)


func _screen(world_x: float) -> float:
	return HERO + (world_x - _seen_x) * 1.0


## 0 alanlı çokgen yasağına tam uyum: dejenere çokgenleri asla çizmez.
func _safe_poly(pts: PackedVector2Array, tint: Color) -> void:
	if pts.size() < 3:
		return
	var area2 := 0.0
	for i in pts.size():
		var p1 := pts[i]
		var p2 := pts[(i + 1) % pts.size()]
		area2 += p1.x * p2.y - p2.x * p1.y
	if absf(area2) > 0.5:
		view.draw_colored_polygon(pts, tint)


# ---------------------------------------------------------------- girdi

func _belt(at: int) -> Rect2:
	var whole := yol.slots.size() * (CELL + 4.0) - 4.0
	return Rect2(320.0 - whole * 0.5 + at * (CELL + 4.0), BELT_Y, CELL, CELL)


func _slot_under(at: Vector2) -> int:
	for i in yol.slots.size():
		if _belt(i).grow(2.0).has_point(at):
			return i
	return -1


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton or event.button_index != MOUSE_BUTTON_LEFT:
		return
	var at := view.get_local_mouse_position()
	var under := _slot_under(at) if yol.state in ["yol", "kamp"] else -1
	if not event.pressed:
		if _drag >= 0 and under >= 0:
			yol.swap(_drag, under)
		_drag = -1
		return
	if yol.state == "kamp" and _card >= 0 and under >= 0:
		yol.put(yol.offer[_card], under)
		_card = -1
		yol.go_on()
		return
	for item in _hot:
		if (item.area as Rect2).has_point(at):
			(item.act as Callable).call()
			return
	if under >= 0 and not yol.slots[under].is_empty() and not yol.slots[under].has("tied"):
		_drag = under
		return


func _button(area: Rect2, words: String, tint: Color, act: Callable, size := 11) -> void:
	plate(area, words, tint, size)
	_hot.append({"area": area, "act": act})


# ---------------------------------------------------------------- çizim

func _draw_world() -> void:
	_hot.clear()
	var shift := shaken()
	view.draw_set_transform(shift)
	_draw_land()
	if yol.state == "koy":
		_draw_village()
		if _codex_open:
			_draw_codex()
	else:
		_draw_walk()
		draw_bits()
		_draw_top()
		_draw_belt()
		if yol.state == "kamp":
			_draw_camp()
		elif yol.state == "olay":
			_draw_event()
		elif yol.state == "son":
			_draw_over()
	var seat: float = {"yol": 62.0, "kamp": 256.0, "olay": 256.0}.get(yol.state, 338.0)
	_draw_shoe(Vector2(30, seat), talking(), 1.0, RetroUI.ACCENT_AMBER if _lock_in > 0.0 else Color("e8a33a"), false, _lock_in > 0.0)
	bubble(Vector2(56, seat - 8.0), 250.0)


func _draw_land() -> void:
	var sky: Array = SKIES[yol.place() if yol.state != "koy" else 0]
	for i in 12:
		view.draw_rect(Rect2(-8, -8 + i * 22, 656, 23), (sky[0] as Color).lerp(sky[1], i / 11.0))
	for layer in 3:
		var pace: float = [0.1, 0.25, 0.5][layer]
		var tint := (sky[1] as Color).lerp(sky[2], 0.35 + 0.3 * layer)
		for i in 9:
			var at := fposmod(i * 97.0 - _seen_x * pace, 873.0) - 110.0
			var tall := 34.0 + 23.0 * ((i * 7 + layer * 5) % 5) - layer * 8.0
			match yol.place():
				0:
					view.draw_rect(Rect2(at, GROUND - tall, 74, tall), tint)
					for w in 6:
						view.draw_rect(Rect2(at + 10 + 22 * (w % 3), GROUND - tall + 9 + 18 * (w / 3), 9, 9), tint.lightened(0.18))
				1:
					view.draw_circle(Vector2(at + 40, GROUND + 14), tall * 0.95, tint)
				_:
					for s in 5:
						view.draw_rect(Rect2(at + s * 16, GROUND - tall * (s + 1) / 5.0, 17, tall), tint)
	# Rüzgâr çizgileri (yol olayı aktifse)
	if yol.wind_timer > 0.0:
		for i in 8:
			var wy := 44.0 + i * 24.0
			var wx := fposmod(640.0 - clock * 420.0 - i * 87.0, 720.0) - 40.0
			view.draw_line(Vector2(wx, wy), Vector2(wx + 36.0, wy), Color(RetroUI.STICKER, 0.35), 2.0)
	view.draw_rect(Rect2(-8, GROUND, 656, 140), (sky[2] as Color).darkened(0.25))
	view.draw_rect(Rect2(-8, GROUND, 656, 4), (sky[2] as Color).lightened(0.25))
	for i in 24:
		var at := fposmod(i * 31.0 - _seen_x, 744.0) - 40.0
		view.draw_rect(Rect2(at, GROUND + 12 + 9 * (i % 3), 12, 2), (sky[2] as Color).darkened(0.42))


func _draw_walk() -> void:
	# Yolda geride kalan renkli ayak / taş izleri
	for fp in _footprints:
		var sx := _screen(float(fp.x))
		if sx < -20.0 or sx > 660.0:
			continue
		var fade := clampf(1.0 - float(fp.age) / 2.4, 0.0, 1.0)
		var col := Color(fp.tint as Color, fade * 0.75)
		view.draw_rect(Rect2(sx - 6.0, GROUND + 2.0, 12.0, 4.0), col)
		if bool(fp.get("fusion", false)):
			view.draw_rect(Rect2(sx - 8.0, GROUND + 1.0, 16.0, 6.0), Color(RetroUI.ACCENT_AMBER, fade * 0.5))

	# Yaklaşan yol olayı tabelası
	if not yol._events_due.is_empty():
		var ev_x := _screen(float(yol._events_due[0].at))
		if ev_x < 680.0 and ev_x > -40.0:
			view.draw_rect(Rect2(ev_x - 2, GROUND - 44, 4, 44), RetroUI.INK_BLACK)
			view.draw_rect(Rect2(ev_x - 16, GROUND - 58, 32, 16), RetroUI.ACCENT_AMBER)
			text(Vector2(ev_x, GROUND - 46), "?", RetroUI.INK_BLACK, 11, true, 0)

	# Kamp bayrağı
	var goal := _screen(yol.goal)
	if goal < 700.0:
		view.draw_rect(Rect2(goal + 24, GROUND - 70, 4, 70), RetroUI.INK_BLACK)
		view.draw_rect(Rect2(goal + 28, GROUND - 70, 34, 18), RetroUI.ACCENT_GREEN if not yol.is_boss_leg() else RetroUI.ACCENT_RED)
		text(Vector2(goal + 45, GROUND - 57), "KAMP", RetroUI.INK_BLACK, 9, true, 0)

	for foe in yol.foes:
		_draw_foe(foe)

	# Kahraman (squash & stretch + makas adım aurası)
	var jump := sin(clampf(yol.air / 0.62, 0.0, 1.0) * PI) * 46.0
	var frame := 4 + int(yol.steps * 4 + yol.beat * 4.0) % 8
	if yol.state != "yol":
		frame = int(clock * 3.0) % 4
	view.draw_set_transform(Vector2(HERO, GROUND + 1), 0.0, Vector2(1.0 + _squash * 0.14, 0.3))
	view.draw_circle(Vector2.ZERO, maxf(4.0, 17.0 - jump * 0.15), Color(0, 0, 0, 0.3))
	view.draw_set_transform(Vector2.ZERO)
	if yol.scissor_ready:
		view.draw_arc(Vector2(HERO, GROUND - 26 - jump), 28.0 + sin(clock * 14.0) * 3.0, 0.0, TAU, 16, RetroUI.ACCENT_AMBER, 2.5)
	var sq_x := 1.0 + _squash * 0.16
	var sq_y := 1.0 - _squash * 0.12
	var hero_foot := Vector2(HERO + _lunge * 14.0, GROUND + 4 - jump)
	var tall := W3Art.cell("disket", frame).size.y * W3Art.PX
	view.draw_set_transform(hero_foot, _lunge * 0.25, Vector2((-1.0 if yol.way < 0 else 1.0) * sq_x, sq_y))
	W3Art.stamp(view, "disket", frame, Vector2(0, -tall * 0.5), W3Art.PX, Color(1, 1 - _hurt * 0.6, 1 - _hurt * 0.6))
	view.draw_set_transform(Vector2.ZERO)

	for i in yol.shield:
		view.draw_arc(Vector2(HERO, GROUND - 28 - jump), 32.0 + i * 5.0, -1.2, 1.2, 12, RetroUI.SHIELD_BLUE, 3.0)
	if _lunge > 0.3:
		view.draw_arc(Vector2(HERO + 12, GROUND - 28 - jump), 36.0, -1.3 + (1.0 - _lunge) * 2.0, 0.2 + (1.0 - _lunge) * 2.0, 14, Color(1, 1, 1, _lunge), 5.0)
	if not _arrow.is_empty():
		var tip := Vector2(lerpf(HERO + 20, _arrow.to, _arrow.t), GROUND - 30 - 20 * sin(_arrow.t * PI))
		view.draw_line(tip - Vector2(16, 0), tip, RetroUI.INK_BLACK, 4.0)
		view.draw_line(tip - Vector2(15, 0), tip, YolV2.TILES.ok.tint, 2.0)

	# Kombo zinciri sayacı
	if yol.combo >= 2 and yol.state == "yol":
		var csize := 11 + int(_combo_pop * 4.0)
		text(Vector2(HERO - 6, GROUND - 78 - _combo_pop * 6.0), "ZİNCİR x%d" % yol.combo, RetroUI.ACCENT_AMBER, csize, true, 3)

	# Çift bannerı
	if _pair_age < 1.1 and YolV2.PAIRS.has(_pair):
		var row := YolV2.PAIRS[_pair]
		text(Vector2(HERO + 10, GROUND - 102 - 10 * minf(1.0, _pair_age * 4.0)), row.name, Color(RetroUI.ACCENT_AMBER, clampf((1.1 - _pair_age) * 4.0, 0.0, 1.0)), 15, true, 5)

	# Boss telgraf uyarısı
	if yol.boss_warn != "" and yol.boss_warn_t > 0.0:
		var pulse := 0.7 + 0.3 * sin(clock * 22.0)
		var warn_rect := Rect2(200, 34, 240, 22)
		view.draw_rect(warn_rect.grow(2.0), RetroUI.INK_BLACK)
		view.draw_rect(warn_rect, Color(RetroUI.ACCENT_RED, pulse))
		text(Vector2(320, 49), yol.boss_warn, RetroUI.TEXT_LIGHT, 11, true, 2)


func _draw_foe(foe: Dictionary) -> void:
	var row := YolV2.FOES[foe.kind]
	var foot := Vector2(_screen(foe.x) - foe.act * 34.0 + (46.0 if foe.kind == "soltek" else 30.0 if foe.boss else 12.0), GROUND + 3)
	var glow := Color(3, 3, 3) if foe.hurt > 0.0 else (Color("ffb070") if foe.burn > 0.0 else Color.WHITE)
	var tilt := 0.12 * sin(clock * 20.0) if foe.stun > 0.0 else 0.0
	var pace := int(foe.age * 7.0)
	match foe.kind:
		"yarasa":
			stamp("yarasa", 1 + pace % 4, foot + Vector2(0, -26 + 6 * sin(foe.age * 5.0)), 0.8, true, glow, tilt)
		"virus":
			stamp("virus", 2 if foe.act > 0.0 else pace % 2, foot + Vector2(0, -8 + 3 * sin(foe.age * 3.0)), 0.75, false, glow, tilt)
			if foe.act > 0.0:
				view.draw_line(foot + Vector2(-30, -36), Vector2(HERO + 14, GROUND - 26), RetroUI.ACCENT_RED, 2.0)
		"soltek":
			_draw_shoe(foot + Vector2(0, -34), foe.act > 0.0, 2.6, Color("ff8fc0") if foe.hurt <= 0.0 else Color.WHITE, true, false)
		"antivirus", "dugum":
			stamp(row.sheet, 6 if foe.act > 0.0 else pace % 6, foot, 2.0 if foe.boss else 1.0, true, glow, tilt)
		"kalkanli":
			stamp(row.sheet, pace % 4, foot, 1.0, true, glow, tilt)
		"itici":
			stamp(row.sheet, pace % 4, foot + Vector2(0, -6), 1.0, true, glow, tilt)
		"hirsiz":
			stamp(row.sheet, pace % 6, foot, 0.95, true, glow, tilt)
		"bomba":
			var swell := 1.0 + 0.12 * sin(clock * 18.0) if foe.hp < foe.max * 0.5 else 1.0
			stamp(row.sheet, pace % 6, foot, swell, true, Color("ff7060") if foe.hp < foe.max * 0.5 else glow, tilt)
		_:
			stamp(row.sheet, pace % 6, foot, 2.0 if foe.boss else 1.0, true, glow, tilt)

	# Düşman saldırı telgraf halkası + niyet simgesi
	var in_reach: bool = float(foe.x) - float(yol.x) <= float(row.reach) + 8.0
	if in_reach and foe.stun <= 0.0 and float(row.every) > 0.0:
		var prog := clampf(1.0 - float(foe.wait) / float(row.every), 0.0, 1.0)
		if prog > 0.45:
			var t_col := RetroUI.ACCENT_RED if prog > 0.80 else RetroUI.ACCENT_AMBER
			var t_at := foot + Vector2(-10, -56 if not foe.boss else -88)
			view.draw_arc(t_at, 9.0, -PI * 0.5, -PI * 0.5 + TAU * prog, 16, t_col, 2.5)
			var sym := "!"
			if foe.kind == "itici":
				sym = "<<"
			elif foe.kind == "hirsiz":
				sym = "~"
			elif foe.kind == "bomba":
				sym = "*"
			text(t_at + Vector2(0, 4), sym, t_col, 8, true, 1)
			if foe.kind in ["virus", "itici"] and prog > 0.72:
				view.draw_line(foot + Vector2(-18, -30), Vector2(HERO + 16, GROUND - 26), Color(t_col, 0.45), 1.5)

	# Zırh göstergesi (kalkanli)
	var armor := int(foe.get("armor", 0))
	if armor > 0:
		for a in armor:
			view.draw_rect(Rect2(foot.x - 14 + a * 10, foot.y - 72, 7, 7), RetroUI.SHIELD_BLUE)

	if foe.boss:
		text(Vector2(510, 42), row.boss, RetroUI.ACCENT_RED, 13, true, 4)
		bar(Rect2(400, 48, 220, 7), foe.hp / foe.max, RetroUI.ACCENT_RED)
		if foe.kind == "soltek":
			text(Vector2(510, 68), "AYNA SAYACI: %d/3" % (yol.steps % 3), RetroUI.ACCENT_AMBER, 9, true, 2)
	elif foe.hp < foe.max:
		bar(Rect2(foot.x - 16, foot.y - 62, 32, 4), foe.hp / foe.max, RetroUI.ACCENT_RED)


func _draw_shoe(at: Vector2, open: bool, zoom := 1.0, tint := Color("e8a33a"), flip := false, fierce := false) -> void:
	var bob := sin(clock * 3.0) * 1.5
	view.draw_set_transform(at + Vector2(0, bob), 0.05 * sin(clock * 2.0), Vector2(-zoom if flip else zoom, zoom))
	var gap := 5.0 if open and int(clock * 9.0) % 2 == 0 else 1.0
	var top := PackedVector2Array([Vector2(-20, -18), Vector2(-4, -18), Vector2(2, -8), Vector2(20, -3), Vector2(22, 6), Vector2(-20, 6)])
	_safe_poly(PackedVector2Array([Vector2(-22, -20), Vector2(-3, -20), Vector2(4, -10), Vector2(22, -5), Vector2(25, 8), Vector2(-22, 8)]), RetroUI.INK_BLACK)
	_safe_poly(top, tint)
	view.draw_rect(Rect2(-22, 6 + gap, 47, 7), RetroUI.INK_BLACK)
	view.draw_rect(Rect2(-20, 7 + gap, 43, 4), RetroUI.STICKER)
	for i in 3:
		view.draw_line(Vector2(-3 + i * 5, -15 + i * 4), Vector2(3 + i * 5, -10 + i * 3), RetroUI.STICKER, 2.0)
	for eye: float in [-14.0, -6.0]:
		view.draw_circle(Vector2(eye, -8), 4.0, RetroUI.INK_BLACK)
		view.draw_circle(Vector2(eye, -8), 3.0, Color.WHITE)
		view.draw_circle(Vector2(eye + 1.0, -8), 1.4, RetroUI.INK_BLACK)
		if fierce:
			view.draw_line(Vector2(eye - 4.0, -13.0), Vector2(eye + 4.0, -10.0), RetroUI.INK_BLACK, 2.0)
	view.draw_set_transform(Vector2.ZERO)


func _draw_top() -> void:
	view.draw_rect(Rect2(0, 0, 640, 22), RetroUI.HEADER_DARK)
	bar(Rect2(8, 7, 118, 8), yol.hp / yol.most_hp, RetroUI.ACCENT_RED)
	text(Vector2(67, 15), "%d/%d" % [maxi(0, ceili(yol.hp)), int(yol.most_hp)], RetroUI.TEXT_LIGHT, 8, true)
	bar(Rect2(132, 9, 48, 5), yol.breath, RetroUI.SHIELD_BLUE)
	text(Vector2(186, 15), "NEFES", RetroUI.TEXT_DIM, 8)
	text(Vector2(320, 15), "%s   %d/%d" % [YolV2.PLACES[yol.place()], yol.leg + 1, YolV2.LEGS], RetroUI.TEXT_LIGHT, 11, true)
	bar(Rect2(420, 9, 108, 5), yol.x / maxf(1.0, yol.goal), RetroUI.ACCENT_GREEN)
	text(Vector2(552, 15), "BAĞCIK %d" % yol.laces, YolV2.TILES.para.tint, 9)


func _draw_belt() -> void:
	var count := yol.slots.size()
	view.draw_rect(Rect2(0, 278, 640, 82), RetroUI.INK_BLACK)
	view.draw_rect(Rect2(0, 280, 640, 80), RetroUI.WOOD.darkened(0.45))
	var hover := _slot_under(mouse)
	var next_i := yol.next_slot()
	var preview := yol.preview_swap(_drag, hover) if (_drag >= 0 and hover >= 0 and hover != _drag) else {}

	for i in count:
		var area := _belt(i)
		var slot := yol.slots[i]
		var on := i == yol.cursor and yol.state == "yol"
		if on:
			area.position.y += 3.0
		var frame_col := RetroUI.STICKER if on else (RetroUI.ACCENT_AMBER if i == hover and _drag >= 0 else RetroUI.INK_BLACK)
		view.draw_rect(area.grow(3.0 if on or hover == i else 1.5), frame_col)
		view.draw_rect(area, RetroUI.HEADER_DARK)
		if not slot.is_empty() and i != _drag:
			_draw_tile(area, slot, _flash[i] if i < _flash.size() else 0.0)
		if slot.has("tied"):
			view.draw_line(area.position, area.end, YolV2.TILES.para.tint, 5.0)
			view.draw_line(Vector2(area.end.x, area.position.y), Vector2(area.position.x, area.end.y), YolV2.TILES.para.tint, 5.0)
		# Aktif yuva ritim çubuğu
		if on:
			bar(Rect2(area.position.x + 2, area.end.y + 2, area.size.x - 4, 3), yol.beat, RetroUI.ACCENT_AMBER)
		# Yaklaşan yuva önizleme oku
		if i == next_i and yol.state == "yol":
			var bob := sin(clock * 12.0) * 2.0
			var ny := area.position.y - 9.0 + bob
			var nx := area.get_center().x
			if yol.way > 0:
				_safe_poly(PackedVector2Array([Vector2(nx - 5, ny - 4), Vector2(nx + 5, ny), Vector2(nx - 5, ny + 4)]), RetroUI.ACCENT_GREEN)
			else:
				_safe_poly(PackedVector2Array([Vector2(nx + 5, ny - 4), Vector2(nx - 5, ny), Vector2(nx + 5, ny + 4)]), YolV2.TILES.corap.tint)

		# Komşu çift okları (sürükleme önizlemesi yoksa mevcutları çiz)
		var both := yol.pair_at(i)
		var seam := Vector2(area.end.x + 2.0, area.position.y)
		if both[0] != "":
			_safe_poly(PackedVector2Array([seam + Vector2(-5, -7), seam + Vector2(5, -3), seam + Vector2(-5, 1)]), RetroUI.ACCENT_AMBER)
		if both[1] != "":
			_safe_poly(PackedVector2Array([seam + Vector2(5, CELL), seam + Vector2(-5, CELL + 4), seam + Vector2(5, CELL + 8)]), YolV2.TILES.corap.tint)

	# Sürükleme canlı önizleme okları & bilgi şeridi
	if not preview.is_empty():
		var tags := PackedStringArray()
		for f_item in preview.forward:
			var seam := Vector2(_belt(int(f_item.slot)).end.x + 2.0, BELT_Y - 2.0)
			_safe_poly(PackedVector2Array([seam + Vector2(-7, -10), seam + Vector2(7, -4), seam + Vector2(-7, 2)]), RetroUI.ACCENT_GREEN)
			tags.append("İLERİ: " + str(f_item.name))
		for b_item in preview.backward:
			var seam := Vector2(_belt(int(b_item.slot)).end.x + 2.0, BELT_Y + CELL + 2.0)
			_safe_poly(PackedVector2Array([seam + Vector2(7, -2), seam + Vector2(-7, 4), seam + Vector2(7, 10)]), Color("ff8fc0"))
			tags.append("GERİ: " + str(b_item.name))
		for fu in preview.fusions:
			var mid := _belt(int(fu.a)).get_center().lerp(_belt(int(fu.b)).get_center(), 0.5)
			view.draw_circle(Vector2(mid.x, BELT_Y - 8.0), 6.0, RetroUI.ACCENT_AMBER)
			tags.append("KAYNAŞIR: " + str(fu.name))
		if not tags.is_empty():
			var banner := "  |  ".join(tags.slice(0, 3))
			var br := Rect2(120, BELT_Y - 26, 400, 18)
			view.draw_rect(br.grow(1.5), RetroUI.INK_BLACK)
			view.draw_rect(br, RetroUI.PANEL_BIOS)
			text(Vector2(320, BELT_Y - 14), banner, RetroUI.ACCENT_AMBER, 9, true, 0)

	# Alt yardım / ipucu satırı
	var words := "[%s] GERİ (MAKAS)   [%s] KOŞ   Taşı sürükle: çift & kaynaşma önizle" % [W3Lines.key_name("w3_left"), W3Lines.key_name("w3_right")]
	if hover >= 0 and not yol.slots[hover].is_empty():
		var s := yol.slots[hover]
		var info := YolV2.tile_info(str(s.id))
		words = "%s%s: %s" % [info.name, " [EVRİM]" if YolV2.is_evolved(s) else (" [KAYNAŞMA]" if YolV2.is_fusion(str(s.id)) else ""), info.text]
		var both := yol.pair_at(hover)
		if both[0] != "":
			words += "   İLERİ %s" % YolV2.PAIRS[both[0]].name
		elif both[1] != "":
			words += "   GERİ %s" % YolV2.PAIRS[both[1]].name
	text(Vector2(320, 353), words, RetroUI.TEXT_LIGHT, 9, true)
	if _drag >= 0 and _drag < yol.slots.size():
		_draw_tile(Rect2(mouse - Vector2(CELL, CELL) * 0.5, Vector2(CELL, CELL)), yol.slots[_drag], 0.6)


func _draw_tile(area: Rect2, slot: Dictionary, flash := 0.0) -> void:
	var id := str(slot.id)
	var row := YolV2.tile_info(id)
	var tint: Color = row.tint
	var fused := YolV2.is_fusion(id)
	var evo := YolV2.is_evolved(slot)
	if fused:
		view.draw_rect(area.grow(-1.0), RetroUI.ACCENT_AMBER)
	view.draw_rect(area.grow(-2.0 if not fused else -3.0), tint.lerp(Color.WHITE, flash * 0.7))
	view.draw_rect(Rect2(area.position + Vector2(2, area.size.y - 12), Vector2(area.size.x - 4, 10)), tint.darkened(0.45))
	_icon(id, area.position + Vector2(area.size.x * 0.5, 17), area.size.x / CELL)
	text(area.position + Vector2(area.size.x * 0.5, area.size.y - 4), str(row.name).left(8), RetroUI.TEXT_LIGHT, 7, true, 0)
	if int(slot.lv) > 1:
		text(area.position + Vector2(area.size.x - 11, 11), str(slot.lv), RetroUI.ACCENT_AMBER if evo else RetroUI.TEXT_LIGHT, 9)
	if evo:
		text(area.position + Vector2(7, 11), "*", RetroUI.ACCENT_AMBER, 10, true, 1)
	elif fused:
		text(area.position + Vector2(7, 11), "+", RetroUI.STICKER, 10, true, 1)


func _icon(id: String, at: Vector2, zoom := 1.0) -> void:
	view.draw_set_transform(at, 0.0, Vector2(zoom, zoom))
	var ink := RetroUI.INK_BLACK
	var pale := RetroUI.STICKER
	match id:
		"kilic", "ates_kilic", "soygun_bicagi":
			view.draw_line(Vector2(-8, 8), Vector2(9, -9), ink, 7.0)
			view.draw_line(Vector2(-5, 5), Vector2(8, -8), RetroUI.ACCENT_AMBER if id != "kilic" else pale, 3.0)
			view.draw_line(Vector2(-9, 1), Vector2(-1, 9), ink, 4.0)
		"ok", "ates_yagmuru":
			view.draw_line(Vector2(-10, 0), Vector2(6, 0), ink, 4.0)
			_safe_poly(PackedVector2Array([Vector2(3, -8), Vector2(12, 0), Vector2(3, 8)]), ink)
			_safe_poly(PackedVector2Array([Vector2(5, -4), Vector2(9, 0), Vector2(5, 4)]), RetroUI.ACCENT_AMBER if id == "ates_yagmuru" else pale)
		"kalkan", "kale_corap":
			_safe_poly(PackedVector2Array([Vector2(-9, -9), Vector2(9, -9), Vector2(8, 3), Vector2(0, 11), Vector2(-8, 3)]), ink)
			_safe_poly(PackedVector2Array([Vector2(-6, -6), Vector2(6, -6), Vector2(5, 2), Vector2(0, 7), Vector2(-5, 2)]), Color("ff8fc0") if id == "kale_corap" else pale)
		"zipla":
			_safe_poly(PackedVector2Array([Vector2(-10, 1), Vector2(0, -11), Vector2(10, 1)]), ink)
			_safe_poly(PackedVector2Array([Vector2(-5, -1), Vector2(0, -7), Vector2(5, -1)]), pale)
			view.draw_rect(Rect2(-4, 1, 8, 9), ink)
		"tekme", "roket_tekme":
			view.draw_rect(Rect2(-8, -10, 9, 14), ink)
			view.draw_rect(Rect2(-8, 2, 19, 8), ink)
			view.draw_rect(Rect2(-5, 4, 13, 3), RetroUI.ACCENT_AMBER if id == "roket_tekme" else pale)
		"corap":
			view.draw_rect(Rect2(-6, -11, 10, 16), ink)
			view.draw_rect(Rect2(-6, 2, 16, 9), ink)
			view.draw_rect(Rect2(-4, -9, 6, 4), pale)
			view.draw_rect(Rect2(-4, -2, 6, 3), pale)
		"para":
			view.draw_arc(Vector2(-5, -1), 5.0, 0.0, TAU, 12, ink, 3.0)
			view.draw_arc(Vector2(5, -1), 5.0, 0.0, TAU, 12, ink, 3.0)
			view.draw_line(Vector2.ZERO, Vector2(-5, 10), ink, 3.0)
			view.draw_line(Vector2.ZERO, Vector2(5, 10), ink, 3.0)
		"ates":
			_safe_poly(PackedVector2Array([Vector2(-8, 6), Vector2(-7, -3), Vector2(-3, 0), Vector2(1, -12), Vector2(8, 0), Vector2(7, 8), Vector2(0, 11)]), ink)
			_safe_poly(PackedVector2Array([Vector2(-3, 6), Vector2(1, -3), Vector2(4, 5), Vector2(1, 8)]), Color("ffe066"))
		"can", "yanki_cani":
			_safe_poly(PackedVector2Array([Vector2(-5, -9), Vector2(5, -9), Vector2(10, 6), Vector2(-10, 6)]), ink)
			view.draw_rect(Rect2(-4, -6, 5, 9), RetroUI.ACCENT_AMBER if id == "yanki_cani" else pale)
			view.draw_circle(Vector2(0, 9), 3.0, ink)
	view.draw_set_transform(Vector2.ZERO)


func _draw_camp() -> void:
	view.draw_rect(Rect2(0, 22, 640, 256), Color(RetroUI.BG_CRT, 0.72))
	text(Vector2(320, 46), "BİR TAŞ SEÇ" if _card < 0 else "ŞİMDİ TABANDA BİR YUVAYA TIKLA", RetroUI.ACCENT_AMBER, 15, true, 4)
	for i in yol.offer.size():
		var card := yol.offer[i]
		var row := YolV2.TILES[card.id]
		var area := Rect2(118 + i * 138, 60, 128, 136)
		var on := area.has_point(mouse) or i == _card
		if on:
			area.position.y -= 4.0
		view.draw_rect(area.grow(3.0 if on else 1.5), row.tint if on else RetroUI.INK_BLACK)
		view.draw_rect(area, RetroUI.STICKER)
		view.draw_rect(Rect2(area.position, Vector2(area.size.x, 44)), (row.tint as Color).darkened(0.35))
		_icon(card.id, area.position + Vector2(64, 22), 1.5)
		text(area.position + Vector2(64, 58), "%s%s" % [row.name, "  Sv.%d" % card.lv if card.lv > 1 else ""], RetroUI.TEXT_DARK, 11, true, 0)
		body(area.position + Vector2(8, 68), row.text, 114, RetroUI.TEXT_DARK, 8, 2)
		# Evrim / Kaynaşma / Çift ipucu
		var evo_ready := yol.slots.any(func(sl: Dictionary) -> bool: return sl.get("id", "") == card.id and int(sl.lv) + int(card.lv) >= 3)
		if evo_ready:
			text(area.position + Vector2(64, 96), "SV.3 EVRİM AÇAR!", RetroUI.PEN_RED, 8, true, 0)
		var with := PackedStringArray()
		for key: String in YolV2.PAIRS:
			var a := key.get_slice("+", 0)
			var b := key.get_slice("+", 1)
			if card.id in [a, b] and yol.slots.any(func(slot: Dictionary) -> bool: return slot.get("id", "") == (b if a == card.id else a)):
				with.append("%s>%s" % [YolV2.TILES[a].name, YolV2.TILES[b].name])
		if not with.is_empty():
			body(area.position + Vector2(8, 104), "ÇİFT: " + ", ".join(with.slice(0, 2)), 114, RetroUI.PEN_BLUE, 8, 2)
		_hot.append({"area": area, "act": func() -> void:
			_card = i
			audio.play("al")})

	# Kampta uygun KAYNAŞMA düğmeleri (ÖRS varsa)
	var fList := yol.available_fusions(false)
	for idx in mini(fList.size(), 2):
		var f := fList[idx]
		var fx := 140.0 + idx * 190.0
		_button(Rect2(fx, 204, 176, 20), "KAYNAŞTIR: " + str(f.name), RetroUI.ACCENT_AMBER, func() -> void:
			yol.fuse(int(f.a), int(f.b), false), 9)

	if yol.rerolls > 0:
		_button(Rect2(246, 232, 134, 22), "YENİLE (%d)" % yol.rerolls, RetroUI.SHIELD_BLUE, func() -> void:
			_card = -1
			yol.reroll_camp(), 10)
	_button(Rect2(392, 232, 130, 22), "ALMADAN YÜRÜ", RetroUI.CHIP, yol.go_on, 10)


func _draw_event() -> void:
	if yol.active_event.is_empty():
		return
	var ev: Dictionary = yol.active_event.data
	view.draw_rect(Rect2(0, 22, 640, 256), Color(RetroUI.BG_CRT, 0.78))
	var panel := Rect2(110, 44, 420, 196)
	view.draw_rect(panel.grow(3.0), RetroUI.INK_BLACK)
	view.draw_rect(panel, RetroUI.PANEL_BEIGE)
	view.draw_rect(Rect2(panel.position, Vector2(panel.size.x, 32)), (ev.tint as Color).darkened(0.25))
	text(Vector2(320, 65), "YOL OLAYI: " + str(ev.name), RetroUI.TEXT_LIGHT, 13, true, 2)
	body(Vector2(130, 88), str(ev.desc), 380, RetroUI.TEXT_DARK, 10, 2)
	var choices: Array = ev.choices
	for i in choices.size():
		var ch: Dictionary = choices[i]
		var ca := Rect2(130, 128 + i * 48, 380, 40)
		var on := ca.has_point(mouse)
		view.draw_rect(ca.grow(2.0 if on else 1.5), RetroUI.ACCENT_AMBER if on else RetroUI.INK_BLACK)
		view.draw_rect(ca, RetroUI.STICKER if on else RetroUI.CARDBOARD)
		text(ca.position + Vector2(12, 17), str(ch.label), RetroUI.TEXT_DARK, 11, false, 0)
		text(ca.position + Vector2(12, 32), str(ch.hint), RetroUI.PEN_BLUE, 8, false, 0)
		_hot.append({"area": ca, "act": func() -> void: yol.choose_event(i)})


func _draw_over() -> void:
	var won := yol.hp > 0.0
	view.draw_rect(Rect2(0, 22, 640, 338), Color(RetroUI.BG_CRT, 0.8))
	text(Vector2(320, 86), "ÇİFT TAMAMLANDI" if won else "TABAN YANDI", RetroUI.ACCENT_GREEN if won else RetroUI.ACCENT_RED, 26, true, 6)
	text(Vector2(320, 116), "%d. yürüyüş   %d adım   %d düşman   en iyi zincir x%d" % [yol.leg + 1, yol.steps, yol.kills, yol.best_combo], RetroUI.TEXT_LIGHT, 11, true)
	text(Vector2(320, 136), "Evrim: %d   Kaynaşma: %d   Olay: %d   Bağcık: %d" % [yol.run_evolutions, yol.run_fusions, yol.run_events, yol.laces], YolV2.TILES.para.tint, 10, true)
	_button(Rect2(240, 168, 160, 30), "KÖYE DÖN", RetroUI.ACCENT_GREEN, func() -> void: yol.state = "koy", 13)


func _draw_village() -> void:
	text(Vector2(320, 28), "YÜRÜ BAKALIM", RetroUI.STICKER, 22, true, 6)
	var counts := yol.discovered_counts()
	text(Vector2(320, 44), "en uzak %d/%d  ·  bağcık %d  ·  çift %d/%d  ·  evrim %d/%d  ·  kaynaşma %d/%d" % [
		yol.best, YolV2.LEGS, yol.laces, counts.pairs, counts.pairs_total, counts.evos, counts.evos_total, counts.fusions, counts.fusions_total
	], RetroUI.INK_BLACK, 8, true, 0)

	var tints := [Color("d9774a"), Color("8a8fa8"), Color("b98a4a"), Color("d9b04a"), Color("5aa8c8"), Color("c77dff"), Color("ff6b2c"), Color("7ed957"), Color("ff8fc0")]
	for i in YolV2.HOUSES.size():
		var item := YolV2.HOUSES[i]
		var lv := yol.house(item.id)
		var mid := 44.0 + i * 69.0
		var tall := 30.0 + lv * 8.0
		var tint: Color = tints[i % tints.size()]
		if lv == 0:
			view.draw_rect(Rect2(mid - 24, GROUND - 22, 48, 22), Color(RetroUI.INK_BLACK, 0.25))
		else:
			view.draw_rect(Rect2(mid - 26, GROUND - tall - 2, 52, tall + 2), RetroUI.INK_BLACK)
			view.draw_rect(Rect2(mid - 24, GROUND - tall, 48, tall), tint)
			_safe_poly(PackedVector2Array([Vector2(mid - 31, GROUND - tall), Vector2(mid, GROUND - tall - 18), Vector2(mid + 31, GROUND - tall)]), RetroUI.INK_BLACK)
			_safe_poly(PackedVector2Array([Vector2(mid - 26, GROUND - tall - 2), Vector2(mid, GROUND - tall - 15), Vector2(mid + 26, GROUND - tall - 2)]), tint.darkened(0.35))
			view.draw_rect(Rect2(mid - 5, GROUND - 15, 10, 15), RetroUI.INK_BLACK)
			for w in mini(lv, 6):
				view.draw_rect(Rect2(mid - 18 + 15 * (w % 3), GROUND - 26 - 10 * (w / 3), 6, 6), Color("ffe9a0"))
			# Canlı bina animasyonları
			if item.id == "firin":
				var sy := fposmod(clock * 16.0, 20.0)
				view.draw_circle(Vector2(mid + 12, GROUND - tall - 14 - sy), 3.0 + sy * 0.1, Color(RetroUI.STICKER, 0.6 - sy * 0.025))
			elif item.id == "ors":
				var sp := sin(clock * 10.0)
				if sp > 0.4:
					view.draw_circle(Vector2(mid + 10 * sp, GROUND - tall - 18), 2.5, RetroUI.ACCENT_AMBER)
			elif item.id == "yanki":
				var r := 6.0 + fposmod(clock * 18.0, 16.0)
				view.draw_arc(Vector2(mid, GROUND - tall - 16), r, -PI, 0.0, 10, Color(RetroUI.ACCENT_GREEN, 1.0 - r / 24.0), 1.5)
		text(Vector2(mid, 64), "%s" % str(item.name).left(8), RetroUI.STICKER, 8, true)
		text(Vector2(mid, 75), "%d/%d" % [lv, item.most], RetroUI.ACCENT_AMBER, 8, true)
		var cost := yol.house_cost(item)
		if lv < int(item.most):
			_button(Rect2(mid - 29, 242, 58, 18), "%d" % cost, RetroUI.ACCENT_GREEN if yol.laces >= cost else RetroUI.CHIP, func() -> void:
				if yol.build(item):
					audio.play("basamak")
					burst(Vector2(mid, GROUND - 20), tint, 16)
				else:
					audio.play("ret"), 9)
		else:
			text(Vector2(mid, 255), "TAM", RetroUI.ACCENT_AMBER, 8, true, 1)

	# DOLAP varsa başlangıç taşı seçici
	if yol.house("dolap") >= 1:
		text(Vector2(16, 278), "BAŞLANGIÇ:", RetroUI.STICKER, 8, false, 1)
		for idx in YolV2.STARTER_CHOICES.size():
			var tid := YolV2.STARTER_CHOICES[idx]
			var active := yol.starter_tile == tid
			_button(Rect2(88 + idx * 54, 267, 50, 17), YolV2.TILES[tid].name, RetroUI.ACCENT_AMBER if active else RetroUI.CHIP, func() -> void:
				yol.set_starter(tid)
				audio.play("al"), 7)

	draw_bits()
	_button(Rect2(170, 298, 170, 32), "TARİF DEFTERİ", RetroUI.SHIELD_BLUE, func() -> void:
		_codex_open = not _codex_open
		audio.play("al"), 11)
	_button(Rect2(400, 292, 180, 40), "YOLA ÇIK", RetroUI.ACCENT_GREEN, func() -> void:
		_codex_open = false
		hush()
		yol.start(), 17)


func _draw_codex() -> void:
	view.draw_rect(Rect2(0, 0, 640, 360), Color(RetroUI.BG_CRT, 0.85))
	var panel := Rect2(44, 24, 552, 312)
	view.draw_rect(panel.grow(3.0), RetroUI.INK_BLACK)
	view.draw_rect(panel, RetroUI.PANEL_BEIGE)
	text(Vector2(320, 44), "TARİF DEFTERİ (ÇİFT · EVRİM · KAYNAŞMA)", RetroUI.TEXT_DARK, 12, true, 0)
	# Sol sütun: 12 Çift
	text(Vector2(62, 66), "ÇİFTLER (%d/12)" % yol.discovered_counts().pairs, RetroUI.PEN_BLUE, 9, false, 0)
	var py := 80.0
	for k: String in YolV2.PAIRS:
		var known := k in yol.seen
		var row := YolV2.PAIRS[k]
		text(Vector2(62, py), ("%s: %s" % [k.replace("+", ">").to_upper(), row.name]) if known else "??? + ???", RetroUI.TEXT_DARK if known else RetroUI.PENCIL, 7, false, 0)
		py += 19.0
	# Orta sütun: 9 Evrim
	text(Vector2(252, 66), "EVRİMLER (Sv.3, %d/9)" % yol.evolved_seen.size(), RetroUI.PEN_RED, 9, false, 0)
	var ey := 80.0
	for k: String in YolV2.EVOLUTIONS:
		var known := k in yol.evolved_seen
		text(Vector2(252, ey), ("%s -> %s" % [YolV2.TILES[k].name, YolV2.EVOLUTIONS[k].name]) if known else (YolV2.TILES[k].name + " -> ???"), RetroUI.TEXT_DARK if known else RetroUI.PENCIL, 7, false, 0)
		ey += 22.0
	# Sağ sütun: 6 Kaynaşma
	text(Vector2(424, 66), "KAYNAŞMALAR (%d/6)" % yol.fusions_seen.size(), RetroUI.PEN_GOLD, 9, false, 0)
	var fy := 80.0
	for k: String in YolV2.FUSIONS:
		var known := k in yol.fusions_seen
		var f := YolV2.FUSIONS[k]
		text(Vector2(424, fy), ("%s+%s = %s" % [YolV2.TILES[f.a].name, YolV2.TILES[f.b].name, f.name]) if known else "??? + ???", RetroUI.TEXT_DARK if known else RetroUI.PENCIL, 7, false, 0)
		fy += 28.0
	_button(Rect2(260, 304, 120, 22), "KAPAT", RetroUI.ACCENT_RED, func() -> void:
		_codex_open = false
		audio.play("al"), 10)
