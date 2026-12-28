extends BolumSahne
## WORLD 5: ZEMİN KAT v2 — Cilalı pencere, taktiksel önizleme (Into the Breach) ve görsel geri bildirim.
## Kurallar w5_oda_v2.gd içindedir; burası girdi, çizim, ses ve anlatıcıdır.
## NOT: Canlı W5Game ile çakışmaması için class_name tanımlanmaz.

const OdaV2 := preload("res://docs/bekleyen_w45/w5/w5_oda_v2.gd")
const CELL := 34.0
const LEFT := Vector2(28, 60)
const LINES := {
	"ilk": "Merhaba. Ben BOŞLUK. Altındaki. Bu odada can yok, ZEMİN var. Vurulursan bir parçasını yerim. Afiyet olsun bana.",
	"yuru": "[w3_up][w3_left][w3_down][w3_right] ile bir kare yürü. Sen kıpırdamadan kimse kıpırdamaz. Ben hariç. Ben hep buradayım.",
	"vur": "Düşmanın üstüne yürü: vurursun, bir kare de İTERSİN. Kenardaysa bana düşer. Lütfen kenara it.",
	"isaret": "Kırmızı kareler birazdan vurulacak yer. Çekil. Ya da çekilme, ben de aç kalmayayım.",
	"sil": "SAĞ TIK: bir kareyi SİL. İnce köprüyü kesersen kopan ada üstündekilerle birlikte bana düşer. Bayılırım.",
	"cleave": "BOĞAZ KESTİN! Koca bir ada üstündekilerle kucağıma düştü. Şefin spesiyali gibi.",
	"synergy": "İki yama kaynaştı. Artık daha gürültülü düşüyorlar. Güzel.",
	"cube": "Parlayan bir VERİ KÜPÜ var. Dört turda alırsan zemin büyür, yama yenilersin. Almazsan ben yerim.",
	"aciktim": "Çok oyalandınız. ACIKTIM. İki turda bir kare yiyorum. Kişisel bir şey değil.",
	"yama": "Oda bitti. Bir YAMA seç. Kalan zeminin seninle geliyor. Azalmış. Fark ettin mi?",
	"defrag": "BİRLEŞTİRİCİ. Bütün sırayı ezer. İtemezsin. Altını silersen tutunur ama canı yanar. Çığlığı güzeldir.",
	"format": "FORMAT geldi. Beni de sildi bir kere. Hiçbir şey hatırlamıyorum. Zaten hiçbir şeyim.",
	"oldu": "Hoş geldin. Burası benim. Sandalye yok. Yer de yok. Tekrar çıkmak istersen küsmem.",
	"kazandi": "Hâlâ üstünde duracak bir şeyin var. Tebrik ederim. Aç uyuyacağım. Yarın yine gelir misin?",
}

var oda: RefCounted = OdaV2.new()
var _hot: Array[Dictionary] = []
var _spots: Dictionary[int, Vector2] = {}
var _me := Vector2.ZERO
var _bump := Vector2.ZERO
var _hurt := 0.0
var _flash := 0.0
var _flash_tint := RetroUI.ACCENT_AMBER
var _born: Dictionary[Vector2i, float] = {}
var _drops: Array[Dictionary] = []
var _marks: Array[Dictionary] = []
var _banner := ""
var _banner_age := 0.0
var _banner_tint := RetroUI.ACCENT_AMBER
var _wait := 0.0
var _erase := false


func _ready() -> void:
	super()
	oda.happened.connect(_on_event)
	oda.restore()
	oda.store()
	if oda.best == 0:
		say(LINES.ilk)


func _cheats() -> Array[Array]:
	var leap := func(target_room: int) -> void:
		oda.start()
		oda.patches.assign(["yay", "kol", "sadaka", "bant"])
		oda.room = target_room
		oda._open(36)
	return [
		["BOĞAZ KESME ODASI", _cheat_cleave_room],
		["ÖZEL KARELER + KÜP", _cheat_special_tiles],
		["SİNERJİ AÇ (BİLARDO+MAKAS)", _cheat_synergies],
		["BOSS: BİRLEŞTİRİCİ", leap.bind(5)],
		["BOSS: FORMAT", leap.bind(11)],
		["ODAYI BİTİR", func() -> void:
			if oda.state == "oda":
				oda.foes.clear()
				oda._check()],
		["+10 KARE", func() -> void:
			if oda.state == "oda":
				oda.grow(10)],
		["BOŞLUK ACIKSIN", func() -> void: oda.here = OdaV2.HUNGER - 1],
	]


func _cheat_cleave_room() -> void:
	oda.start()
	oda.cells.clear()
	oda.tile_kinds.clear()
	oda.back.clear()
	oda.foes.clear()
	oda.cube.clear()
	# Sol ana ada (4x4 = 16 kare)
	for x in range(1, 5):
		for y in range(1, 5):
			oda.cells[Vector2i(x, y)] = true
	# İnce köprü (5, 2)
	oda.cells[Vector2i(5, 2)] = true
	# Sağ küçük ada (4 kare: (6,2), (7,2), (6,3), (7,3))
	for at: Vector2i in [Vector2i(6, 2), Vector2i(7, 2), Vector2i(6, 3), Vector2i(7, 3)]:
		oda.cells[at] = true
	oda.me = Vector2i(3, 2)
	oda.charge = 3
	oda._wiped = false
	oda.tile_kinds[Vector2i(6, 3)] = "geri"
	for at: Vector2i in [Vector2i(6, 2), Vector2i(7, 2), Vector2i(7, 3)]:
		var kind := "sisko" if at == Vector2i(7, 2) else "tik"
		oda.foes.append({"id": oda._next, "kind": kind, "at": at, "hp": int(OdaV2.FOES[kind].hp), "max": int(OdaV2.FOES[kind].hp), "aim": [] as Array[Vector2i], "wait": 0, "boss": false})
		oda._next += 1
	oda._plan()
	oda.happened.emit(&"room", {"room": oda.room})
	_show_banner("KÖPRÜYÜ SAĞ TIKLA KES!", RetroUI.ACCENT_AMBER)


func _cheat_special_tiles() -> void:
	if oda.state != "oda":
		oda.start()
	var free: Array = oda.cells.keys().filter(func(at: Vector2i) -> bool: return at != oda.me and oda.foe_at(at).is_empty())
	free.shuffle()
	var kinds := ["yay", "catlak", "geri", "sarj", "yay", "catlak"]
	for i in mini(kinds.size(), free.size()):
		oda.tile_kinds[free[i]] = kinds[i]
	if free.size() > kinds.size():
		oda.cube = {"at": free[kinds.size()], "ttl": 4}
	_show_banner("ÖZEL KARELER + VERİ KÜPÜ", RetroUI.ACCENT_GREEN)


func _cheat_synergies() -> void:
	if oda.state != "oda":
		oda.start()
	for id: String in ["yay", "domino", "kol", "genis", "sadaka", "sarj"]:
		if id not in oda.patches:
			oda.patches.append(id)
	oda.charge = oda.most_charge()
	_show_banner("SİNERJİLER AÇILDI!", RetroUI.ACCENT_AMBER)
	audio.play("karisim")


func _voice() -> void:
	audio.play("buldok_0", randf_range(0.42, 0.5), 60, -4.0)


func _once(id: String) -> void:
	if "_" + id in oda.seen or not LINES.has(id):
		return
	if id in ["yama", "defrag", "format", "aciktim", "cleave"]:
		hush()
	oda.seen.append("_" + id)
	var words: String = LINES[id]
	for action: String in ["w3_up", "w3_left", "w3_down", "w3_right"]:
		words = words.replace("[%s]" % action, "[%s]" % W3Lines.key_name(action))
	say(words)


func _show_banner(words: String, tint: Color) -> void:
	_banner = words
	_banner_age = 1.6
	_banner_tint = tint


func _tick(delta: float) -> void:
	_wait = maxf(0.0, _wait - delta)
	_hurt = maxf(0.0, _hurt - delta * 2.5)
	_flash = maxf(0.0, _flash - delta * 3.0)
	_banner_age = maxf(0.0, _banner_age - delta)
	_bump = _bump.lerp(Vector2.ZERO, minf(1.0, delta * 14.0))
	_me = _me.lerp(_mid(oda.me), minf(1.0, delta * 18.0))
	for foe in oda.foes:
		_spots[foe.id] = _spots.get(foe.id, _mid(foe.at) + Vector2(0, -120)).lerp(_mid(foe.at), minf(1.0, delta * 14.0))
	for at: Vector2i in _born.keys():
		_born[at] += delta * 3.5
		if _born[at] >= 1.0:
			_born.erase(at)
	for list: Array[Dictionary] in [_drops, _marks]:
		for i in range(list.size() - 1, -1, -1):
			list[i].age += delta
			if list[i].age > float(list[i].life):
				list.remove_at(i)
	for item in _drops:
		item.vel.y += 700.0 * delta
		item.at += item.vel * delta
	var am := get_node_or_null("/root/AudioManager")
	if am != null and am.get("music") != null:
		am.music.order = ("boss_2_1" if oda.is_boss() else ["run_1", "run_3"][int(oda.room >= 6)]) if oda.state in ["oda", "yama"] else "tree"
	if oda.state == "oda" and oda.room == 0:
		_once("yuru")
		if oda.turn > 3:
			_once("vur")
	if oda.state == "oda" and oda.foes.any(func(foe: Dictionary) -> bool: return not foe.aim.is_empty()):
		_once("isaret")
	if oda.state == "oda" and oda.room == 1:
		_once("sil")


func _mid(at: Vector2i) -> Vector2:
	return LEFT + Vector2(at) * CELL + Vector2(CELL, CELL) * 0.5


func _cell(at: Vector2) -> Vector2i:
	return Vector2i(((at - LEFT) / CELL).floor())


func _on_event(event: StringName, detail: Dictionary) -> void:
	match event:
		&"room":
			_me = _mid(oda.me)
			_spots.clear()
			_born.clear()
			for at in oda.cells:
				_born[at] = -0.02 * (at.x + at.y)
			audio.play("kapi")
			for foe in oda.foes:
				if foe.boss:
					_once(foe.kind)
					audio.play("boss_ciglik")
		&"move":
			audio.play("kay" if detail.get("slide", false) else "adim", 1.2)
		&"jump":
			audio.play("zipla")
		&"punch":
			_bump = Vector2(detail.way) * 16.0
			pop(_mid(detail.at) + Vector2(0, -14), str(detail.amount), RetroUI.ACCENT_AMBER if detail.get("heavy", false) else RetroUI.STICKER, 16 if detail.get("heavy", false) else 14)
			burst(_mid(detail.at), RetroUI.ACCENT_AMBER, 12 if detail.get("heavy", false) else 8)
			audio.play("tokat", 0.85 if detail.get("heavy", false) else 1.0)
			jolt(4.0 if detail.get("heavy", false) else 2.5)
		&"dead":
			burst(_mid(detail.at), RetroUI.STICKER, 20, 150.0)
			audio.play("ol")
		&"drop":
			_drops.append({"at": _mid(detail.at), "vel": Vector2(randf_range(-18, 18), -55 if detail.get("cleave", false) else -40), "sheet": "", "frame": 0, "age": 0.0, "life": 0.95, "turn": randf_range(-4, 4)})
			audio.play("kirildi", randf_range(0.8, 1.2))
		&"fall":
			var look := _look(detail.kind)
			_drops.append({"at": _mid(detail.at), "vel": Vector2(0, -95), "sheet": look[0], "frame": look[2], "age": 0.0, "life": 1.1, "turn": 6.0})
			pop(_mid(detail.at) + Vector2(0, -10), "KOPTU!" if detail.get("cleave", false) else "DÜŞTÜ", RetroUI.ACCENT_GREEN, 12)
			audio.play("dovus_ol", 0.7)
			jolt(3.0)
		&"cleave":
			var f_cnt: int = detail.get("foes", 0)
			var b_cnt: int = detail.get("bosses", 0)
			var msg := "BOĞAZ KESME!" if (f_cnt + b_cnt) > 0 else "ADA KOPTU!"
			if f_cnt > 0:
				msg += "  %d DÜŞTÜ" % f_cnt
			_show_banner(msg, RetroUI.ACCENT_AMBER if (f_cnt + b_cnt) > 0 else RetroUI.ACCENT_RED)
			_flash = 0.7
			_flash_tint = RetroUI.ACCENT_AMBER
			jolt(6.0 if (f_cnt + b_cnt) > 0 else 3.5)
			audio.play("cokus")
			if f_cnt > 0:
				_once("cleave")
		&"cling":
			var dmg: int = detail.get("damage", 3)
			pop(_mid(detail.at), "TUTUNDU  -%d" % dmg, RetroUI.ACCENT_RED, 13)
			audio.play("basyapit_darbe")
		&"grow":
			_born[detail.at] = 0.0
			audio.play("yapis", 1.6, 45, -6.0)
		&"wipe":
			audio.play("silgi")
		&"tile_fx":
			var tint := RetroUI.ACCENT_GREEN if detail.kind == "geri" else (RetroUI.ACCENT_AMBER if detail.kind in ["sarj", "ucurum"] else RetroUI.SHIELD_BLUE)
			pop(_mid(detail.at) + Vector2(0, -16), str(detail.get("text", "")), tint, 11)
			audio.play("cit" if detail.kind == "yay" else "al", 1.1)
		&"cube_spawn":
			_once("cube")
		&"cube_save":
			_show_banner("VERİ KURTARILDI! +3 KARE +1 SİL", RetroUI.ACCENT_GREEN)
			burst(_mid(detail.at), RetroUI.ACCENT_GREEN, 18, 130.0)
			audio.play("sandik")
		&"cube_lost":
			pop(_mid(detail.at) + Vector2(0, -10), "KÜP KAYBOLDU", RetroUI.ACCENT_RED, 10)
			audio.play("kirildi", 0.7)
		&"synergy":
			_show_banner("SİNERJİ: %s!" % detail.name, RetroUI.ACCENT_AMBER)
			_flash = 0.8
			_flash_tint = RetroUI.ACCENT_AMBER
			_once("synergy")
			audio.play("karisim")
		&"reroll":
			audio.play("sihir")
		&"ouch":
			_hurt = 1.0
			jolt(3.0 + 2.0 * detail.count)
			audio.play("vur")
			pop(_mid(detail.at) + Vector2(0, -20), "-%d KARE" % detail.count, RetroUI.ACCENT_RED, 14)
		&"strike":
			for at: Vector2i in detail.cells:
				_marks.append({"at": at, "age": 0.0, "life": 0.25})
			if not detail.hit:
				audio.play("kes_0", 0.8)
		&"hungry":
			if detail.first:
				_once("aciktim")
				_show_banner("BOŞLUK ACIKTI!", RetroUI.ACCENT_RED)
			audio.play("gol_yut", 0.8, 45, -6.0)
		&"copy":
			pop(_mid(oda.me), "GÖLGE KOPYA! +%d" % detail.get("amount", 10), RetroUI.ACCENT_AMBER, 15)
			audio.play("karisim")
		&"clear":
			_once("yama")
			audio.play("basamak")
		&"over":
			hush()
			say(LINES.kazandi if detail.won else LINES.oldu)
			audio.play("karisim" if detail.won else "ofke")


# ---------------------------------------------------------------- girdi

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		var at := view.get_local_mouse_position()
		if event.button_index == MOUSE_BUTTON_RIGHT:
			_try_wipe(_cell(at))
		elif event.button_index == MOUSE_BUTTON_LEFT:
			for item in _hot:
				if (item.area as Rect2).has_point(at):
					(item.act as Callable).call()
					return
			var gap: Vector2i = _cell(at) - (oda.me as Vector2i)
			if _erase:
				_try_wipe(_cell(at))
			elif oda.state == "oda" and oda.inside(_cell(at)):
				_go(Vector2i(signi(gap.x), 0) if absi(gap.x) >= absi(gap.y) else Vector2i(0, signi(gap.y)))
		return
	if not event is InputEventKey or not event.pressed:
		return
	for i in 4:
		if event.is_action([&"w3_right", &"w3_down", &"w3_left", &"w3_up"][i]):
			_go(OdaV2.WAYS[i])
			return
	if event.is_action(&"w3_jump") and not event.echo:
		_go(Vector2i.ZERO)
	elif event.is_action(&"w3_fill") and not event.echo and oda.state == "oda":
		_erase = not _erase and oda.charge > 0
	elif event.keycode == KEY_R and not event.echo and oda.state == "yama":
		oda.reroll_offer()


func _go(way: Vector2i) -> void:
	if oda.state != "oda" or _wait > 0.0:
		return
	if oda.act(way):
		_wait = 0.13
	else:
		audio.play("ret", 1.0, 200)


func _try_wipe(at: Vector2i) -> void:
	_erase = false
	if oda.state == "oda" and not oda.wipe(at):
		audio.play("ret", 1.0, 200)


func _button(area: Rect2, words: String, tint: Color, act: Callable, size := 11) -> void:
	plate(area, words, tint, size)
	_hot.append({"area": area, "act": act})


# ---------------------------------------------------------------- çizim yardımcıları

func _safe_poly(pts: PackedVector2Array, tint: Color) -> void:
	if pts.size() < 3:
		return
	var area := 0.0
	for i in pts.size():
		var a := pts[i]
		var b := pts[(i + 1) % pts.size()]
		area += a.x * b.y - b.x * a.y
	if absf(area) > 0.5:
		view.draw_colored_polygon(pts, tint)


func _draw_arrow(from: Vector2, to: Vector2, tint: Color, width := 2.5, head := 6.0) -> void:
	var diff := to - from
	if diff.length() < 4.0:
		return
	var dir := diff.normalized()
	var perp := Vector2(-dir.y, dir.x)
	var tip := to - dir * 2.0
	var base := tip - dir * head
	view.draw_line(from, base, tint, width)
	_safe_poly(PackedVector2Array([tip, base + perp * (head * 0.65), base - perp * (head * 0.65)]), tint)


## [sayfa, bekleme karesi, düşme karesi, boy, sola baksın mı]
func _look(kind: String) -> Array:
	return {
		"tik": ["paket", 0, 6, 0.62, true],
		"okcu": ["tebrik", 0, 3, 0.45, false],
		"sisko": ["inek", 0, 6, 0.6, true],
		"kurt": ["mp3", 0, 6, 0.55, true],
		"zip": ["beta_paket", 1, 6, 0.62, true],
		"itici": ["paket", 1, 6, 0.66, false],
		"defrag": ["antivirus", 0, 7, 0.9, true],
		"format": ["sihirbaz", 0, 5, 0.42, false],
	}[kind]


func _draw_world() -> void:
	_hot.clear()
	view.draw_set_transform(shaken())
	view.draw_rect(Rect2(-10, -10, 660, 380), Color("0b0a16"))
	_draw_void()
	if oda.state == "giris":
		_draw_start()
	else:
		_draw_room()
		_draw_side()
		if oda.state == "yama":
			_draw_offer()
		elif oda.state == "son":
			_draw_over()
	if _flash > 0.0:
		view.draw_rect(Rect2(0, 22, 420, 338), Color(_flash_tint, _flash * 0.16))
	if _banner_age > 0.0:
		var a := clampf(_banner_age * 2.5, 0.0, 1.0)
		var rect := Rect2(84, 30, 260, 22)
		view.draw_rect(rect.grow(1.5), Color(RetroUI.INK_BLACK, a))
		view.draw_rect(rect, Color(RetroUI.HEADER_DARK, a * 0.92))
		text(Vector2(214, 45), _banner, Color(_banner_tint, a), 11, true, 3)
	bubble(Vector2(58, 336), 300.0)


func _draw_void() -> void:
	for i in 40:
		var deep := 0.3 + 0.7 * fmod(i * 0.37, 1.0)
		view.draw_rect(Rect2(fmod(i * 83.0, 640.0), fposmod(i * 47.0 - clock * 14.0 * deep, 372.0) - 6.0, 2, 2), Color(0.5, 0.45, 0.9, 0.35 * deep))
	var look := (mouse - Vector2(30, 334)).limit_length(3.0)
	for eye: float in [18.0, 40.0]:
		var shut := 0.15 if fmod(clock, 4.1) < 0.14 else 1.0
		view.draw_set_transform(Vector2(eye, 330), 0.0, Vector2(1.0, shut))
		view.draw_circle(Vector2.ZERO, 9.0, Color("d8d0ff"))
		view.draw_circle(look, 4.0, Color("0b0a16"))
		view.draw_set_transform(Vector2.ZERO)
	var gape := 5.0 + (4.0 * absf(sin(clock * 14.0)) if talking() else 0.0)
	view.draw_rect(Rect2(20, 346 - gape * 0.3, 19, gape), Color("d8d0ff"))
	view.draw_rect(Rect2(22, 347 - gape * 0.3, 15, maxf(1.0, gape - 3.0)), Color("5a2a5a"))


func _draw_tile(at: Vector2, size: float, tint: Color, turn := 0.0) -> void:
	view.draw_set_transform(at, turn, Vector2(size, size))
	var half := CELL * 0.5 - 1.0
	view.draw_rect(Rect2(-half, -half + 6, half * 2, half * 2), Color("241c44"))
	view.draw_rect(Rect2(-half, -half, half * 2, half * 2), RetroUI.INK_BLACK)
	view.draw_rect(Rect2(-half + 1, -half + 1, half * 2 - 2, half * 2 - 2), tint)
	view.draw_rect(Rect2(-half + 1, -half + 1, half * 2 - 2, 2), tint.lightened(0.3))
	view.draw_set_transform(Vector2.ZERO)


func _draw_tile_icon(cell: Vector2i, kind: String) -> void:
	var c := _mid(cell)
	match kind:
		"yay":
			# Yaylı kare: çift zıplama oku
			view.draw_rect(Rect2(c - Vector2(12, 12), Vector2(24, 24)), Color(RetroUI.SHIELD_BLUE, 0.25))
			for dy: float in [-3.0, 2.0]:
				view.draw_line(c + Vector2(-6, dy + 3), c + Vector2(0, dy - 3), RetroUI.BEVEL_LIGHT, 2.0)
				view.draw_line(c + Vector2(0, dy - 3), c + Vector2(6, dy + 3), RetroUI.BEVEL_LIGHT, 2.0)
		"catlak":
			# Çatlak kare: koyu kırık hatlar
			view.draw_line(c + Vector2(-11, -8), c + Vector2(-2, -1), RetroUI.INK_BLACK, 2.0)
			view.draw_line(c + Vector2(-2, -1), c + Vector2(4, 3), RetroUI.INK_BLACK, 2.0)
			view.draw_line(c + Vector2(4, 3), c + Vector2(10, 10), RetroUI.INK_BLACK, 2.0)
			view.draw_line(c + Vector2(-2, -1), c + Vector2(-8, 8), RetroUI.INK_BLACK, 1.5)
			view.draw_line(c + Vector2(4, 3), c + Vector2(10, -6), RetroUI.INK_BLACK, 1.5)
		"geri":
			# Geri dönüşüm: yeşil + / yaprak çerçeve
			view.draw_rect(Rect2(c - Vector2(12, 12), Vector2(24, 24)), Color(RetroUI.ACCENT_GREEN, 0.24))
			view.draw_rect(Rect2(c + Vector2(-2, -7), Vector2(4, 14)), RetroUI.ACCENT_GREEN)
			view.draw_rect(Rect2(c + Vector2(-7, -2), Vector2(14, 4)), RetroUI.ACCENT_GREEN)
		"sarj":
			# Silgi pili: parlayan amber pil/şimşek
			var pulse := 0.75 + 0.25 * sin(clock * 6.0)
			view.draw_rect(Rect2(c - Vector2(12, 12), Vector2(24, 24)), Color(RetroUI.ACCENT_AMBER, 0.22 * pulse))
			view.draw_rect(Rect2(c + Vector2(-5, -6), Vector2(10, 13)), RetroUI.INK_BLACK)
			view.draw_rect(Rect2(c + Vector2(-4, -5), Vector2(8, 11)), RetroUI.ACCENT_AMBER)
			view.draw_rect(Rect2(c + Vector2(-2, -8), Vector2(4, 2)), RetroUI.BEVEL_LIGHT)


func _draw_cube() -> void:
	if oda.cube.is_empty():
		return
	var c := _mid(oda.cube.at) + Vector2(0, -4.0 + 2.5 * sin(clock * 5.0))
	var poly := PackedVector2Array([
		c + Vector2(0, -9),
		c + Vector2(9, 0),
		c + Vector2(0, 9),
		c + Vector2(-9, 0),
	])
	_safe_poly(poly, RetroUI.INK_BLACK)
	var inner := PackedVector2Array([
		c + Vector2(0, -7),
		c + Vector2(7, 0),
		c + Vector2(0, 7),
		c + Vector2(-7, 0),
	])
	_safe_poly(inner, RetroUI.SHIELD_BLUE)
	view.draw_rect(Rect2(c - Vector2(2, 2), Vector2(4, 4)), RetroUI.STICKER)
	var ttl: int = int(oda.cube.ttl)
	for i in ttl:
		view.draw_rect(Rect2(c + Vector2(-ttl * 3.0 + i * 6.0, -14), Vector2(4, 3)), RetroUI.ACCENT_AMBER)


func _draw_room() -> void:
	var over := _cell(mouse)
	# 1) Zemin kareleri
	for at in oda.cells:
		var grow := clampf(_born.get(at, 1.0), 0.0, 1.0)
		if grow <= 0.0:
			continue
		var kind: String = oda.tile_kind(at)
		var tint := Color("7a6ab8") if (at.x + at.y) % 2 == 0 else Color("6a5aa6")
		if kind == "catlak":
			tint = Color("6b5d7a")
		elif kind == "geri":
			tint = Color("5a7a6a")
		elif kind == "yay":
			tint = Color("5a6ea8")
		elif kind == "sarj":
			tint = Color("857054")
		_draw_tile(_mid(at), 1.0 - pow(1.0 - grow, 3.0), tint)
		if kind != "" and grow > 0.85:
			_draw_tile_icon(at, kind)
	# 2) Geri dönecek kareler
	for at in oda.back:
		view.draw_rect(Rect2(_mid(at) - Vector2(14, 14), Vector2(28, 28)), Color(0.48, 0.42, 0.72, 0.3), false, 1.0)
		text(_mid(at) + Vector2(0, 4), str(oda.back[at]), Color(0.7, 0.65, 1.0, 0.6), 9, true, 0)
	# 3) Düşman niyet kareleri + kaynak bağlantı çizgileri
	var beat := 0.32 + 0.18 * sin(clock * 8.0)
	var hover_foe: Dictionary = oda.foe_at(over)
	for foe in oda.foes:
		if foe.aim.is_empty():
			continue
		var f_pos: Vector2 = _spots.get(foe.id, _mid(foe.at))
		var focus: bool = (not hover_foe.is_empty() and hover_foe.id == foe.id) or (oda.me in foe.aim)
		for at: Vector2i in foe.aim:
			if oda.cells.has(at):
				view.draw_rect(Rect2(_mid(at) - Vector2(15, 15), Vector2(30, 30)), Color(RetroUI.ACCENT_RED, beat * (1.25 if focus else 0.85)))
				view.draw_rect(Rect2(_mid(at) - Vector2(15, 15), Vector2(30, 30)), RetroUI.ACCENT_RED, false, 2.0 if focus else 1.5)
		# Niyet bağlantı çizgisi: hangi düşmandan geldiğini belli eder
		var anchor: Vector2i = foe.aim[0] if not (oda.me in foe.aim) else oda.me
		if oda.cells.has(anchor):
			var line_col := Color(RetroUI.ACCENT_RED, 0.75 if focus else 0.32)
			view.draw_line(f_pos, _mid(anchor), line_col, 2.0 if focus else 1.0)
	# 4) Vuruş flaşları
	for mark in _marks:
		view.draw_rect(Rect2(_mid(mark.at) - Vector2(16, 16), Vector2(32, 32)), Color(1, 1, 1, maxf(0.0, 0.8 - mark.age * 3.0)))
	# 5) SİL menzili + BOĞAZ KESME önizlemesi
	if _erase:
		for at in oda.cells:
			if oda.can_wipe(at):
				view.draw_rect(Rect2(_mid(at) - Vector2(15, 15), Vector2(30, 30)), Color(RetroUI.ACCENT_AMBER, 0.2))
	var showing_wipe := _draw_wipe_preview(over)
	# 6) İtme / Vurma / Zıplama taktiksel önizlemesi
	if not showing_wipe and oda.state == "oda":
		_draw_action_preview(over)
	# 7) Veri Küpü
	_draw_cube()
	# 8) Düşen kareler & düşmanlar
	for item in _drops:
		var away := clampf(1.0 - item.age / item.life, 0.0, 1.0)
		if item.sheet == "":
			_draw_tile(item.at, away, Color("5a4a92"), item.turn * item.age)
		else:
			view.draw_set_transform(item.at, item.turn * item.age, Vector2(away, away))
			W3Art.stamp(view, item.sheet, item.frame, Vector2.ZERO, W3Art.PX * 0.6)
			view.draw_set_transform(Vector2.ZERO)
	# 9) Karakterler (Y sırasıyla)
	var order: Array = oda.foes.duplicate()
	order.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at.y < b.at.y)
	var drawn: bool = oda.state == "son" and oda.cells.size() <= 1
	for foe: Dictionary in order:
		if foe.at.y > oda.me.y and not drawn:
			_draw_me()
			drawn = true
		_draw_foe(foe)
	if not drawn:
		_draw_me()
	draw_bits()


func _draw_wipe_preview(over: Vector2i) -> bool:
	if oda.state != "oda" or not oda.can_wipe(over):
		return false
	var pw: Dictionary = oda.preview_wipe(over)
	if not pw.get("ok", false):
		return false
	var cleave_cells: Array = pw.cleave
	var has_cleave := not cleave_cells.is_empty()
	var strong := _erase or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.is_key_pressed(KEY_SHIFT)
	if not strong and not has_cleave:
		view.draw_rect(Rect2(_mid(over) - Vector2(16, 16), Vector2(32, 32)), Color(RetroUI.ACCENT_AMBER, 0.55), false, 1.5)
		return false
	var pulse := 0.55 + 0.3 * sin(clock * 10.0)
	for c: Vector2i in pw.direct:
		view.draw_rect(Rect2(_mid(c) - Vector2(16, 16), Vector2(32, 32)), Color(RetroUI.ACCENT_AMBER, 0.35 if strong else 0.18))
		view.draw_rect(Rect2(_mid(c) - Vector2(16, 16), Vector2(32, 32)), RetroUI.ACCENT_AMBER, false, 3.0 if strong else 2.0)
	for c: Vector2i in cleave_cells:
		view.draw_rect(Rect2(_mid(c) - Vector2(15, 15), Vector2(30, 30)), Color(RetroUI.ACCENT_RED, 0.38 * pulse if strong else 0.22 * pulse))
		view.draw_rect(Rect2(_mid(c) - Vector2(15, 15), Vector2(30, 30)), RetroUI.ACCENT_AMBER, false, 2.0)
	for c: Vector2i in pw.falls:
		text(_mid(c) + Vector2(0, -14), "DÜŞER!", RetroUI.ACCENT_GREEN, 9, true, 3)
	for c: Vector2i in pw.boss_hits:
		text(_mid(c) + Vector2(0, -14), "-5 KOPMA", RetroUI.ACCENT_AMBER, 9, true, 3)
	if has_cleave:
		var lbl := "KOPAR! %d KARE" % cleave_cells.size()
		if not pw.falls.is_empty():
			lbl += " · %d DÜŞER" % pw.falls.size()
		text(_mid(over) + Vector2(0, -20), lbl, RetroUI.ACCENT_AMBER, 9, true, 3)
	return strong


func _draw_action_preview(over: Vector2i) -> void:
	if not oda.inside(over) or over == oda.me:
		return
	var gap: Vector2i = over - (oda.me as Vector2i)
	var way := Vector2i.ZERO
	if gap in OdaV2.WAYS:
		way = gap
	elif oda.has("atla") and (absi(gap.x) == 2 and gap.y == 0 or absi(gap.y) == 2 and gap.x == 0):
		way = Vector2i(signi(gap.x), signi(gap.y))
	else:
		return
	var pv: Dictionary = oda.preview_action(way)
	match pv.get("kind", "none"):
		"punch":
			var target: Vector2i = pv.target
			var p_from := _mid(target)
			view.draw_rect(Rect2(p_from - Vector2(16, 16), Vector2(32, 32)), RetroUI.STICKER, false, 2.0)
			if pv.kill:
				text(p_from + Vector2(0, -18), "ÖLÜR (-%d)" % pv.damage, RetroUI.ACCENT_GREEN, 10, true, 3)
			else:
				var path: Array = pv.path
				if not path.is_empty():
					var p_to := _mid(path[-1])
					_draw_arrow(p_from, p_to, RetroUI.ACCENT_GREEN if pv.fall else RetroUI.ACCENT_AMBER, 3.0, 7.0)
					if pv.fall:
						view.draw_circle(p_to, 10.0, Color(RetroUI.ACCENT_GREEN, 0.3))
						text(p_to + Vector2(0, -12), "DÜŞER!", RetroUI.ACCENT_GREEN, 10, true, 3)
				text(p_from + Vector2(0, -18), "-%d" % pv.damage, RetroUI.ACCENT_AMBER, 10, true, 3)
				for dom: Dictionary in pv.domino:
					var d_from := _mid(dom.at)
					var d_to := _mid(dom.to)
					_draw_arrow(d_from, d_to, RetroUI.ACCENT_AMBER, 2.5, 6.0)
					text(d_to + Vector2(0, -12), "DÜŞER!" if dom.fall else ("ÖLÜR!" if dom.kill else "ÇARPAR"), RetroUI.ACCENT_GREEN if (dom.fall or dom.kill) else RetroUI.ACCENT_AMBER, 9, true, 3)
		"move":
			var dest: Vector2i = pv.to
			var col := RetroUI.ACCENT_RED if int(pv.danger) > 0 else RetroUI.ACCENT_GREEN
			view.draw_rect(Rect2(_mid(dest) - Vector2(14, 14), Vector2(28, 28)), Color(col, 0.25))
			if pv.slide:
				_draw_arrow(_mid(oda.me), _mid(dest), RetroUI.SHIELD_BLUE, 2.5, 6.0)
				text(_mid(dest) + Vector2(0, -14), "ZING!", RetroUI.SHIELD_BLUE, 9, true, 3)
			elif pv.slide_foe:
				text(_mid(over) + Vector2(0, -14), "YAYLI VURUŞ!", RetroUI.ACCENT_AMBER, 9, true, 3)
		"jump":
			var dest: Vector2i = pv.to
			_draw_arrow(_mid(oda.me), _mid(dest), RetroUI.ACCENT_AMBER, 2.5, 6.0)
			text(_mid(dest) + Vector2(0, -14), "ATLA +2" if pv.buff else "ATLA", RetroUI.ACCENT_AMBER, 9, true, 3)


func _draw_me() -> void:
	if oda._jump_buff:
		view.draw_circle(_me + Vector2(0, 6), 14.0, Color(RetroUI.ACCENT_AMBER, 0.28))
	if oda._shield_turns > 0:
		view.draw_arc(_me + Vector2(0, 4), 16.0, 0.0, TAU, 16, RetroUI.SHIELD_BLUE, 2.0)
	stamp("disket", int(clock * 3.0) % 4, _me + _bump + Vector2(0, 14), 0.68, _bump.x < 0.0, Color(1, 1 - _hurt * 0.7, 1 - _hurt * 0.7))


func _draw_foe(foe: Dictionary) -> void:
	var look := _look(foe.kind)
	var at: Vector2 = _spots.get(foe.id, _mid(foe.at))
	var ready: bool = not foe.aim.is_empty()
	var lift := absf(sin(clock * (9.0 if ready else 3.0) + foe.id)) * 2.0
	var tint := RetroUI.ACCENT_AMBER if foe.kind == "itici" else Color.WHITE
	stamp(look[0], look[1] + int(clock * 4.0) % 2, at + Vector2(0, 14 - lift), look[3], look[4], tint)
	for i in int(foe.hp) if not foe.boss else 0:
		view.draw_rect(Rect2(at + Vector2(-foe.hp * 2.5 + i * 5, 14), Vector2(4, 4)).grow(1.0), RetroUI.INK_BLACK)
		view.draw_rect(Rect2(at + Vector2(-foe.hp * 2.5 + i * 5, 14), Vector2(4, 4)), RetroUI.ACCENT_RED)
	if foe.boss:
		text(Vector2(215, 38), OdaV2.FOES[foe.kind].name, RetroUI.ACCENT_RED, 12, true, 4)
		bar(Rect2(115, 44, 200, 7), float(foe.hp) / foe.max, RetroUI.ACCENT_RED)


func _draw_side() -> void:
	view.draw_rect(Rect2(0, 0, 640, 22), RetroUI.HEADER_DARK)
	text(Vector2(10, 15), "ZEMİN KAT   ODA %d/%d" % [oda.room + 1, OdaV2.ROOMS], RetroUI.TEXT_LIGHT, 11)
	var hungry: int = OdaV2.HUNGER - int(oda.here)
	text(Vector2(246, 15), "BOŞLUK ACIKTI" if hungry <= 0 else "boşluk %d tur sonra acıkır" % hungry, RetroUI.ACCENT_RED if hungry <= 4 else RetroUI.TEXT_DIM, 9)
	var side := Rect2(424, 28, 206, 294)
	view.draw_rect(side.grow(1.5), RetroUI.INK_BLACK)
	view.draw_rect(side, RetroUI.HEADER_DARK)
	var left: int = oda.floor_left()
	text(Vector2(434, 49), "ZEMİN %d" % left, RetroUI.ACCENT_RED if left < 10 else RetroUI.TEXT_LIGHT, 17)
	text(Vector2(544, 49), "kare = canın", RetroUI.TEXT_DIM, 8)
	for i in mini(left, 72):
		view.draw_rect(Rect2(434 + (i % 24) * 8, 55 + (i / 24) * 8, 6, 6), Color("7a6ab8") if left >= 10 else RetroUI.ACCENT_RED)
	text(Vector2(434, 94), "SİL", RetroUI.ACCENT_AMBER, 12)
	for i in oda.most_charge():
		view.draw_rect(Rect2(462 + i * 14, 84, 11, 11), RetroUI.INK_BLACK)
		view.draw_rect(Rect2(464 + i * 14, 86, 7, 7), RetroUI.ACCENT_AMBER if i < oda.charge else RetroUI.CHIP)
	text(Vector2(540, 94), "sağ tık / [%s]" % W3Lines.key_name("w3_fill"), RetroUI.TEXT_DIM, 8)
	var over_cell := _cell(mouse)
	var over: Dictionary = oda.foe_at(over_cell)
	var y := 114.0
	if not over.is_empty():
		var row: Dictionary = OdaV2.FOES[over.kind]
		text(Vector2(434, y), "%s   can %d" % [row.name, over.hp], RetroUI.ACCENT_RED, 10)
		body(Vector2(434, y + 13), row.text, 188, RetroUI.TEXT_LIGHT, 9, 3)
	elif not oda.cube.is_empty() and oda.cube.at == over_cell:
		text(Vector2(434, y), "VERİ KÜPÜ   %d tur" % int(oda.cube.ttl), RetroUI.SHIELD_BLUE, 10)
		body(Vector2(434, y + 13), "Üstüne yürü: +3 zemin, +1 SİL ve +1 Yama Yenileme.", 188, RetroUI.TEXT_LIGHT, 9, 3)
	elif oda.tile_kind(over_cell) != "":
		var tk: Dictionary = OdaV2.TILE_KINDS[oda.tile_kind(over_cell)]
		text(Vector2(434, y), tk.name, RetroUI.ACCENT_AMBER, 10)
		body(Vector2(434, y + 13), tk.text, 188, RetroUI.TEXT_LIGHT, 9, 3)
	else:
		# Aktif Sinerji rozetleri
		var syns: Array[String] = oda.active_synergies()
		if not syns.is_empty():
			text(Vector2(434, y), "SİNERJİLER", RetroUI.ACCENT_AMBER, 9)
			y += 12.0
			for syn_id in syns:
				var s_rect := Rect2(434, y - 8, 186, 15)
				var s_on := s_rect.has_point(mouse)
				view.draw_rect(s_rect, Color(RetroUI.ACCENT_AMBER, 0.25 if s_on else 0.14))
				view.draw_rect(s_rect, RetroUI.ACCENT_AMBER, false, 1.0)
				text(Vector2(439, y + 3), "★ " + OdaV2.SYNERGIES[syn_id].name, RetroUI.ACCENT_AMBER, 9, false, 0)
				if s_on:
					body(Vector2(434, 256), OdaV2.SYNERGIES[syn_id].text, 188, RetroUI.STICKER, 8, 3)
				y += 18.0
			y += 4.0
		text(Vector2(434, y), "YAMALAR" if not oda.patches.is_empty() else "Fareyi düşmana veya kareye götür.", RetroUI.TEXT_DIM, 9)
		for i in oda.patches.size():
			if y + 14 + i * 13 > 286:
				break
			text(Vector2(434, y + 14 + i * 13), OdaV2.PATCHES[oda.patches[i]].name, RetroUI.TEXT_LIGHT, 9)
	if oda.state == "oda":
		text(Vector2(434, 314), "[%s] bekle   Kopma <= %d kare" % [W3Lines.key_name("w3_jump"), oda.cleave_limit()], RetroUI.TEXT_DIM, 8)


func _draw_offer() -> void:
	view.draw_rect(Rect2(0, 22, 640, 300), Color(0.04, 0.03, 0.09, 0.84))
	text(Vector2(320, 56), "BİR YAMA SEÇ", RetroUI.ACCENT_AMBER, 18, true, 5)
	text(Vector2(320, 74), "Kalan %d kare sonraki odaya geliyor" % oda.floor_left(), RetroUI.TEXT_LIGHT, 10, true)
	for i in oda.offer.size():
		var id: String = oda.offer[i]
		var row: Dictionary = OdaV2.PATCHES[id]
		var syns: Array[String] = oda.synergy_for_offer(id)
		var has_s := not syns.is_empty()
		var area := Rect2(95 + i * 155, 96, 144, 122)
		var on := area.has_point(mouse)
		if on:
			area.position.y -= 4.0
		view.draw_rect(area.grow(3.0 if (on or has_s) else 1.5), RetroUI.ACCENT_AMBER if (on or has_s) else RetroUI.INK_BLACK)
		view.draw_rect(area, RetroUI.STICKER)
		view.draw_rect(Rect2(area.position, Vector2(144, 30)), Color("5a4a92"))
		text(area.position + Vector2(72, 20), row.name, RetroUI.TEXT_LIGHT, 10, true, 0)
		body(area.position + Vector2(10, 44), row.text, 126, RetroUI.TEXT_DARK, 10, 4)
		if has_s:
			var band := Rect2(area.position + Vector2(4, 92), Vector2(136, 22))
			view.draw_rect(band, RetroUI.HEADER_DARK)
			text(band.get_center() + Vector2(0, 4), "★ " + OdaV2.SYNERGIES[syns[0]].name, RetroUI.ACCENT_AMBER, 9, true, 0)
		elif id not in oda.found:
			text(area.position + Vector2(72, 110), "YENİ", RetroUI.PEN_RED, 9, true, 0)
		_hot.append({"area": area, "act": func() -> void:
			audio.play("al")
			oda.pick(id)})
	if oda.rerolls > 0:
		_button(Rect2(245, 236, 150, 28), "YENİLE (%d) [R]" % oda.rerolls, RetroUI.SHIELD_BLUE, func() -> void:
			oda.reroll_offer(), 11)


func _draw_over() -> void:
	var won: bool = oda.cells.size() > 1
	view.draw_rect(Rect2(0, 22, 640, 300), Color(0.04, 0.03, 0.09, 0.84))
	text(Vector2(320, 92), "YERE BASIYORSUN" if won else "DÜŞTÜN", RetroUI.ACCENT_GREEN if won else RetroUI.ACCENT_RED, 28, true, 6)
	text(Vector2(320, 122), "%d. oda · %d tur · %d düşman (%d boşluğa, %d boğaz kesme)" % [oda.room + 1, oda.turn, oda.kills, oda.falls, oda.cleaves], RetroUI.TEXT_LIGHT, 10, true)
	_button(Rect2(240, 150, 160, 32), "TEKRAR", RetroUI.ACCENT_GREEN, func() -> void:
		hush()
		oda.state = "giris", 14)


func _draw_start() -> void:
	for i in 5:
		_draw_tile(Vector2(240 + i * 40, 128 + 5 * sin(clock * 1.6 + i)), 1.05, Color("7a6ab8") if i % 2 == 0 else Color("6a5aa6"))
	stamp("disket", int(clock * 3.0) % 4, Vector2(320, 122 + 5 * sin(clock * 1.6 + 2)), 1.0)
	text(Vector2(320, 44), "ZEMİN KAT", RetroUI.STICKER, 28, true, 6)
	text(Vector2(320, 64), "WORLD 5 v2 · en derin oda %d/%d · bitiriş %d · sinerji %d/%d" % [oda.best, OdaV2.ROOMS, oda.wins, oda.found_syn.size(), OdaV2.SYNERGIES.size()], Color("b8aaf0"), 9, true)
	if not oda.found.is_empty():
		text(Vector2(320, 172), "Bulduğun yamalardan biriyle başla", RetroUI.TEXT_LIGHT, 10, true)
		for i in oda.found.size():
			var id: String = oda.found[i]
			_button(Rect2(74 + (i % 4) * 125, 182 + (i / 4) * 22, 119, 18), OdaV2.PATCHES[id].name, RetroUI.ACCENT_AMBER if oda.starter == id else RetroUI.CHIP, func() -> void:
				oda.starter = "" if oda.starter == id else id
				audio.play("al"), 8)
	_button(Rect2(440, 296, 170, 40), "İÇERİ GİR", RetroUI.ACCENT_GREEN, func() -> void:
		hush()
		oda.start(), 17)
