extends Control
## Tahta kendi sürükleme olaylarını alır. Yalnız düğme tıklamalarını tüketiriz.
signal action(kind: String, index: int)

const P = preload("res://palette.gd")
const Art = preload("res://actors.gd")
const PATCH_ART := ["spool", "key", "hero", "bug", "heavy", "bug", "hero", "hero", "key"]
const SOUND := Rect2(1116, 14, 138, 52)
const RESTART := Rect2(492, 458, 296, 62)

const Rules = preload("res://rules.gd")
var r: Rules
var hover := Vector3i(-1, -1, 0)
var muted := false
var resolving := false
var solved := 0
var confirm_until := 0.0
const HOME := Rect2(22,14,106,52)
const UNDO := Rect2(945,14,157,52)
var _time := 0.0
var _font := FontVariation.new()
var _night := P.BG.darkened(0.4)
var _sea := P.BLUE.lerp(P.MINT, 0.48).lerp(P.INK, 0.28)
var _rose := P.RED.lerp(P.INK, 0.38)
var _steel := P.PANEL.lerp(P.BLUE, 0.36)


func _ready() -> void:
	size = Vector2(1280, 720)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font.base_font = ThemeDB.fallback_font
	_font.variation_embolden = 0.65


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func offer(i: int) -> Rect2:
	return Rect2(130 + i * 350, 214, 320, 320)


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not event is InputEventMouseButton or r == null:
		return
	if event.button_index != MOUSE_BUTTON_LEFT or not event.pressed:
		return
	var pos: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
	if SOUND.has_point(pos):
		_fire("sound")
	elif resolving:
		return
	elif HOME.has_point(pos):
		if r.turns > 0 and r.state in ["pick","play"] and _time >= confirm_until:
			confirm_until = _time + 2.5
			get_viewport().set_input_as_handled()
		else:
			confirm_until = 0.0
			_fire("menu")
	elif UNDO.has_point(pos) and r.state in ["play","lost"]:
		_fire("undo")
	elif r.puzzle and r.state == "play":
		for i in r.LEVELS.size():
			if _tab(i).has_point(pos):
				_fire("level",i)
				return
	elif r.state == "pick":
		for i in r.offers.size():
			if offer(i).has_point(pos):
				_fire("pick", i)
				return
	elif r.state in ["lost", "won"] and RESTART.has_point(pos):
		_fire("restart")


func _fire(kind: String, i: int = -1) -> void:
	get_viewport().set_input_as_handled()
	action.emit(kind, i)


func _draw() -> void:
	if r == null:
		return
	_header()
	if r.puzzle:
		_pattern()
	else:
		_sidebar()
	_footer()
	if r.state != "play" and not resolving:
		draw_rect(Rect2(0, 0, 1280, 720), Color(_night, 0.89))
		if r.state == "pick":
			_choice()
		else:
			_end()
	_sound()
	_patch(HOME, P.GOLD if _time < confirm_until else _steel)
	_text("ÇIK?" if _time < confirm_until else "MENÜ",22,40,17,P.INK,106,true)
	if r.state in ["play","lost"]:
		var enabled: bool = not resolving and (not r.history.is_empty() if r.puzzle else not r.previous.is_empty())
		_patch(UNDO, P.GOLD if enabled else _steel)
		var caption := "GERİ AL" if r.puzzle else ("GERİ SAR  ×0" if r.rewound else "GERİ SAR  ×1")
		_text(caption,945,40,16,P.GOLD if enabled else P.MUTED,157,true)


func _header() -> void:
	draw_rect(Rect2(0, 0, 1280, 80), _night)
	_stitch(0, 76, 1280, _steel)
	if r.puzzle:
		_text("DESEN",157,39,25,P.INK,135)
		for i in r.LEVELS.size():
			var tab := _tab(i)
			var col := P.GOLD if i == r.level else (_sea if solved & (1 << i) else _steel)
			_patch(tab,col)
			_text(str(i+1),tab.position.x,40,18,col if col != _steel else P.INK,tab.size.x,true)
		return
	if r.daily:
		_text("GÜNLÜK",158,25,17,_sea,200)
		_text("%d PUAN" % r.points(),158,53,22,P.GOLD,210)
	else:
		_text("ZEMİN KAT", 155, 39, 28, P.INK, 215)
	_text("ODA", 395, 40, 16, P.MUTED, 55)
	for i in 5:
		var x := 471 + i * 66
		var active: bool = i == r.room
		var c: Color = P.GOLD if active else (_sea if i < r.room else _steel)
		if i > 0:
			draw_rect(Rect2(x - 46, 38, 26, 4), _sea if i <= r.room else _steel)
		var box := Rect2(x - 20, 20, 40, 40)
		if active:
			draw_rect(box.grow(5), P.GOLD, false, 2)
		draw_rect(box, c)
		_text(str(i + 1), x - 20, 40, 21, _night if i <= r.room else P.INK, 40, true)
	_text(r.NAMES[r.room], 775, 40, 22, P.GOLD, 160)

func _tab(i:int) -> Rect2:
	return Rect2(302+i*63,16,52,47)

func _pattern() -> void:
	_patch(Rect2(895,94,363,541),_steel,true)
	_text("HEDEF   /   %02d" % (r.level+1),920,135,16,_sea,310,true)
	_text(r.LEVELS[r.level].name,920,174,29,P.INK,310,true)
	for i in 28:
		var p := Vector2(932+42*(i%7),212+42*(i/7))
		var source := r.offset(i,hover.x,hover.y,-hover.z)
		var match_tile := r.tiles[source] == r.goal[i]
		draw_rect(Rect2(p,Vector2(37,37)),_sea if r.goal[i] else _night)
		if not match_tile:
			draw_rect(Rect2(p,Vector2(37,37)),P.GOLD,false,3)
	_stitch(921,401,311,_steel)
	_text("KALAN HAMLE",920,435,16,P.MUTED,310,true)
	_text("%d / %d" % [r.budget-r.turns,r.budget],920,478,32,P.GOLD,310,true)
	var left := 28-r.matches(hover.x,hover.y,hover.z)
	_text("Desen tamam!" if left == 0 else "%d kare farklı" % left,920,537,21,_sea,310,true)
	_text("Geri alma sınırı yok.",920,585,17,P.INK,310,true)


func _sound() -> void:
	var hot := SOUND.has_point(get_local_mouse_position())
	_patch(SOUND, _sea if hot else _steel)
	for i in 4:
		var h := 6 if muted else 7 + i * 5
		draw_rect(Rect2(1133 + i * 6, 51 - h, 4, h), _rose if muted else _sea)
	_text("SES KAPALI" if muted else "SES AÇIK", 1166, 40, 15, P.INK, 78, true)


func _sidebar() -> void:
	_patch(Rect2(895, 94, 363, 541), _steel, true)
	var remaining: int = r.tiles.count(true)
	var color := _rose if remaining <= 8 else _sea
	_text("ZEMİN", 921, 132, 22, color, 135)
	_text("%02d / 24" % remaining, 1103, 132, 22, P.INK, 129, true)
	for i in 24:
		var x := 922 + i * 13
		draw_rect(Rect2(x, 158, 10, 23), color if i < remaining else _night)
		if i < remaining:
			draw_rect(Rect2(x, 158, 10, 3), color.lerp(P.INK, 0.45))
	_text("Zemin biterse düşersin.", 921, 202, 16, P.MUTED, 310)
	_stitch(919, 225, 315, _steel)

	var waves: int = r.WAVES[r.room]
	var extra: bool = r.wave >= waves and (r.seal >= 0 or r.knots > 0)
	var phase := "EK DALGA" if extra else "DALGA %d / %d" % [mini(r.wave + 1, waves), waves]
	_text(phase, 921, 254, 18, _rose if extra else P.INK, 143)
	for i in waves:
		var c: Color = _sea if i < r.wave else _night
		draw_rect(Rect2(1231 - (waves - i) * 30, 243, 24, 21), c)
		if i == r.wave:
			draw_rect(Rect2(1231 - (waves - i) * 30, 243, 24, 21), P.GOLD, false, 2)
	Art.paint(self, "key", Vector2(944, 303), 41, _time)
	var goal := "Anahtarı al" if r.seal >= 0 else "Anahtar sende"
	_text(goal, 978, 292, 19, P.GOLD if r.seal >= 0 else _sea, 254)
	var note := "Anahtarsız dalgalar sürer." if extra else "Tüm dalgalardan sağ çık."
	if r.room == 4:
		note = "Sökücü'yü düşür  •  %d/2" % (2-r.knots) if r.knots else "İki düğüm de çözüldü."
	_text(note, 978, 317, 15, P.INK, 254)
	_stitch(919, 342, 315, _steel)
	_stitch(919, 474, 315, _steel)
	_text("HAREKET" if r.perks.is_empty() else "YAMALAR", 921, 501, 16, P.MUTED, 133)
	_text("%d düşman düştü" % r.score, 1051, 501, 15, _rose, 182, true)
	if r.perks.is_empty():
		Art.paint(self, "hero", Vector2(952, 564), 61, _time)
		_text("Sen kumaşla kayarsın.", 999, 550, 16, P.INK, 229)
		_text("Düşman ve anahtar sabit.", 999, 577, 16, P.MUTED, 229)
	var selected := -1
	for i in r.perks.size():
		var x := 921 + (i % 2) * 159
		var y := 522 + floori(i / 2.0) * 43
		var box := Rect2(x, y, 151, 36)
		var hot := box.has_point(get_local_mouse_position())
		if hot:
			selected = r.perks[i]
		draw_rect(box, _night)
		draw_rect(Rect2(x, y, 4, 36), P.GOLD if hot else _sea)
		_text(r.TITLES[r.perks[i]], x + 9, y + 18, 15, P.INK, 135, true)
	_prediction(selected)


func _prediction(selected: int) -> void:
	var box := Rect2(918, 358, 317, 100)
	draw_rect(box, _night)
	if selected >= 0:
		_text(r.TITLES[selected], 935, 381, 16, P.GOLD, 284)
		draw_multiline_string(ThemeDB.fallback_font, Vector2(935, 414),
			r.DESCS[selected], HORIZONTAL_ALIGNMENT_LEFT, 284, 16, 2, P.INK)
		return
	if hover.x < 0 or r.state != "play":
		var intro: bool = r.room == 0 and r.wave == 0 and not r.daily
		_text("İLK HAMLE" if intro else "HAMLEYİ GÖR", 935, 381, 16, _sea, 284)
		_text("2. satırı sağa kaydır." if intro else r.WEAVE[r.room], 935, 410, 18, P.INK, 284)
		var hint := "Düşmanın altına delik getir."
		if r.marks.has(r.hero) and not 2 in r.perks:
			hint = "Sana vurursa 2 kare daha gider."
		_text(hint, 935, 436, 16, _rose, 284)
		return
	var result: Vector3i = r.preview(hover.x, hover.y, hover.z)
	var loss := result.y
	_text("BU HAMLEDE", 935, 381, 16, _sea, 160)
	if result.z == 1:
		_text("+ ANAHTAR", 1100, 381, 15, P.GOLD, 120, true)
	var freed := r.unknots(hover.x,hover.y,hover.z)
	_text("%d düşüş   •   Düğüm çözülür" % result.x if freed else "%d düşman düşer" % result.x, 935, 411, 18, P.INK, 284)
	var change := "%+d zemin" % -loss if loss != 0 else "Zemin değişmez"
	if loss >= r.tiles.count(true):
		change = "Zemin biter!"
	_text(change, 935, 436, 17, _rose if loss > 0 else _sea, 284)


func _footer() -> void:
	draw_rect(Rect2(0, 650, 1280, 70), _night)
	_stitch(0, 653, 1280, _steel)
	_text("HAMLE", 29, 685, 15, P.GOLD, 92)
	var last: String = r.last
	if _time < confirm_until:
		last = "Bu denemeyi bırakmak için ÇIK düğmesine tekrar bas."
	if last.is_empty():
		last = "Kırmızıları deliğe düşür. Sana isabet ederse 2 kare daha sökülür."
	_text(last, 115, 685, 17, P.INK, 736)
	draw_rect(Rect2(879, 666, 2, 39), _steel)
	_text("Oka tıkla veya kumaşı sürükle.", 899, 685, 18, _sea, 351, true)


func _choice() -> void:
	_text("ODA TAMAMLANDI", 0, 95, 20, _sea, 1280, true)
	_text("Bir yama seç", 0, 145, 40, P.INK, 1280, true)
	for i in r.offers.size():
		var id: int = r.offers[i]
		var box := offer(i)
		var hot := box.has_point(get_local_mouse_position())
		var accent := P.GOLD if hot else _sea
		var x := int(box.position.x)
		_patch(box, accent, true)
		Art.paint(self, PATCH_ART[id], Vector2(x + 160, 285), 83 if hot else 72, _time + i)
		_text(r.TITLES[id], x + 22, 350, 25, accent, 276, true)
		draw_multiline_string(ThemeDB.fallback_font, Vector2(x + 27, 394),
			r.DESCS[id], HORIZONTAL_ALIGNMENT_CENTER, 266, 18, 3, P.INK)
		draw_rect(Rect2(x + 34, 465, 252, 41), accent if hot else _night)
		var label := "%d KARE ONAR" % mini(4, 24 - r.tiles.count(true)) if id == 0 else "SEÇ"
		_text(label, x + 34, 485, 18, _night if hot else P.INK, 252, true)


func _end() -> void:
	var won: bool = r.state == "won"
	var accent := P.GOLD if won else _rose
	_patch(Rect2(327, 125, 626, 457), accent, true)
	Art.paint(self, "hero" if won else "bug", Vector2(640, 215), 98, _time)
	var title := "Beş odayı geçtin!" if won else "Zemin tükendi"
	var result := "Oda %d / 5     •     %d düşman düştü" % [r.room + 1, r.score]
	var detail := "%d puan   •   %d hamle" % [r.points(),r.turns] if r.daily else r.last
	var caption := "TEKRAR OYNA"
	if r.puzzle:
		title = "Desen tamam!" if won else "Hamle bitti"
		result = "%s   •   %d hamle" % [r.LEVELS[r.level].name,r.turns]
		detail = "Çözüm kaydedildi." if won else "Geri alabilir veya baştan başlayabilirsin."
		if won:
			caption = "MENÜ" if r.level == r.LEVELS.size()-1 else "SONRAKİ DESEN"
	_text(title,352,302,37,accent,576,true)
	_text(result,352,361,21,P.INK,576,true)
	_text(detail,365,403,17,P.MUTED,550,true)
	var hot := RESTART.has_point(get_local_mouse_position())
	draw_rect(RESTART, P.INK if hot else _sea)
	_text(caption, 492, 489, 22, _night, 296, true)


func _patch(box: Rect2, edge: Color, stitched: bool = false) -> void:
	draw_rect(Rect2(box.position + Vector2(0, 5), box.size), _night)
	draw_rect(box, edge)
	draw_rect(box.grow(-3), P.PANEL)
	if stitched:
		var inner := box.grow(-10)
		var seam := edge.lerp(P.PANEL, 0.28)
		_stitch(inner.position.x, inner.position.y, inner.size.x, seam)
		_stitch(inner.position.x, inner.end.y, inner.size.x, seam)
		for y in range(int(inner.position.y), int(inner.end.y) - 5, 12):
			draw_rect(Rect2(inner.position.x, y, 2, 6), seam)
			draw_rect(Rect2(inner.end.x, y, 2, 6), seam)


func _stitch(x: float, y: float, width: float, color: Color) -> void:
	draw_dashed_line(Vector2(x, y), Vector2(x + width, y), color, 2, 7)


func _text(s: String, x: float, y: float, size_px: int, c: Color, width: float, centered := false) -> void:
	var face: Font = _font if size_px >= 18 else ThemeDB.fallback_font
	while size_px > 12 and face.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px).x > width:
		size_px -= 1
	var baseline := roundf(y + (face.get_ascent(size_px) - face.get_descent(size_px)) * 0.5)
	draw_string(face, Vector2(x, baseline), s,
		HORIZONTAL_ALIGNMENT_CENTER if centered else HORIZONTAL_ALIGNMENT_LEFT, width, size_px, c)
