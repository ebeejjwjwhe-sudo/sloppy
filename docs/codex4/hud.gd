extends Control
## Sahne ortasını açık tutar. Oyun durumunu yalnızca okur.
signal action(kind: String, index: int)

const P = preload("res://palette.gd")
const R = preload("res://rules.gd")
const Art = preload("res://icons.gd")
const TOOLS := ["sword", "bread", "shield"]
const HOMES := ["smith", "bakery", "armory"]
const EFFECT := ["hasar", "can", "kalkan"]
const RUN := Rect2(1044, 626, 216, 76)
const BURST := Rect2(800, 626, 232, 76)
const SOUND := Rect2(1128, 21, 60, 54)
const SPEED := Rect2(1196, 21, 60, 54)

var r: R
var muted := false
var speed := 1
var fraction := 0.0
var _t := 0.0
var _hot := ""
var _index := -1
var _flash := 0.0
var _pressed := ""
var _slot := -1
var _bold := FontVariation.new()
var _dark := P.BG.darkened(0.48)
var _steel := P.PANEL.lerp(P.BLUE, 0.33)
var _sky := P.BLUE.lerp(P.INK, 0.47)
var _coral := P.RED.lerp(P.INK, 0.36)

func _ready() -> void:
	size = Vector2(1280, 720)
	_bold.base_font = ThemeDB.fallback_font
	_bold.variation_embolden = 0.65

func tile(i: int) -> Rect2:
	return Rect2(20 + 208 * i, 459, 198, 150)

func upgrade(i: int) -> Rect2:
	return Rect2(174 + 207 * i, 626, 197, 76)

func offer(i: int) -> Rect2:
	return Rect2(486 + 324 * (i - (r.offers.size() - 1) * 0.5), 245, 308, 240)

func _locate(pos: Vector2) -> String:
	_index = -1
	if r.picking:
		for i in r.offers.size():
			if offer(i).has_point(pos):
				_index = i
				return "pick"
		return ""
	if RUN.has_point(pos):
		return "run"
	if r.done():
		return ""
	if SOUND.has_point(pos):
		return "sound"
	if SPEED.has_point(pos):
		return "speed"
	if BURST.has_point(pos):
		return "burst"
	for i in 6:
		if tile(i).has_point(pos):
			_index = i
			return "flip"
	for i in 3:
		if upgrade(i).has_point(pos):
			_index = i
			return "build"
	return ""

func _can_press() -> bool:
	match _hot:
		"burst": return r.energy >= 100 and not r.burst_ready
		"build": return r.coins >= 4 and r.town[_index] < 3
	return not _hot.is_empty()

func _process(delta: float) -> void:
	if r == null:
		return
	_t += delta
	_flash = maxf(0, _flash - delta * 4)
	_hot = _locate(get_local_mouse_position())
	mouse_default_cursor_shape = CURSOR_POINTING_HAND if _can_press() else CURSOR_ARROW
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if r == null or not event is InputEventMouseButton:
		return
	if event.pressed and event.button_index == MOUSE_BUTTON_RIGHT and _locate(event.position) == "flip":
		accept_event()
		_hot = "flip"
		_pressed = "flip"
		_slot = _index
		_flash = 1.0
		action.emit("clip", _index)
		return
	if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_hot = _locate(event.position)
		if _hot != "":
			accept_event()
			_flash = 1.0
			_pressed = _hot
			_slot = _index
			if _can_press():
				action.emit(_hot, _index)

func _bar(x: float, y: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(roundf(x), roundf(y), roundf(w), h), c)

func _cut(b: Rect2, c: Color) -> void:
	_bar(b.position.x + 5, b.position.y, b.size.x - 10, b.size.y, c)
	_bar(b.position.x + 2, b.position.y + 2, b.size.x - 4, b.size.y - 4, c)
	_bar(b.position.x, b.position.y + 5, b.size.x, b.size.y - 10, c)

func _frame(b: Rect2, edge: Color, fill: Color, hot := false) -> void:
	_cut(Rect2(b.position + Vector2(0, 5), b.size), _dark)
	_cut(b, P.INK if hot else edge)
	_cut(b.grow(-2), fill.lightened(0.08) if hot else fill)
	_bar(b.position.x + 7, b.position.y + 2, b.size.x - 14, 2, Color(P.INK, 0.15))
	_bar(b.position.x + 6, b.end.y - 5, b.size.x - 12, 3, Color(_dark, 0.26))

func _txt(s: String, x: float, y: float, w: float, n: int, c: Color, strong := false) -> void:
	var font: Font = _bold if strong else ThemeDB.fallback_font
	while n > 11 and font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, n).x > w:
		n -= 1
	draw_string(font, Vector2(roundf(x), roundf(y)), s, HORIZONTAL_ALIGNMENT_CENTER, w, n, c)

func _meter(x: float, y: float, w: float, value: float, c: Color, ticks: int) -> void:
	_bar(x - 2, y - 2, w + 4, 16, _dark)
	_bar(x, y, w, 12, _steel.darkened(0.3))
	var fill := clampf(value, 0, 1) * w
	_bar(x, y, fill, 12, c)
	_bar(x, y, fill, 3, c.lerp(P.INK, 0.45))
	for i in range(1, ticks):
		_bar(x + i * w / ticks - 1, y, 2, 12, _dark)

func _gem(x: float, y: float, radius: float, c: Color) -> void:
	for i in range(-4, 5):
		var w := (5 - absi(i)) * radius / 5.0
		_bar(x - w, y + (i - 0.5) * radius / 4, w * 2, ceilf(radius / 4), c)

func _header() -> void:
	_bar(0, 0, 1280, 92, P.PANEL)
	_bar(0, 0, 1280, 4, _steel)
	_bar(0, 92, 1280, 4, _dark)
	_bar(0, 96, 1280, 2, _steel)
	for i in 2:
		var y := 29 + 38 * i
		var hp := int(r.hp if i == 0 else r.shield)
		var cap := int(R.MAX_HP if i == 0 else R.SHIELD_CAP)
		Art.paint(self, "heart" if i == 0 else "shield", Vector2(36, y), 32)
		_meter(64, y - 6, 184, float(hp) / cap, P.MINT if i == 0 else P.BLUE, 8)
		_txt("%d / %d" % [hp, cap], 256, y + 7, 88, 19, P.INK, true)
	for x in [361, 702, 1106]:
		_bar(x, 18, 2, 60, _dark)
		_bar(x + 2, 18, 2, 60, _steel)
	_txt("YÜRÜ BAKALIM", 376, 38, 311, 24, P.GOLD, true)
	_bar(402, 64, 260, 4, _steel)
	_bar(402, 64, 52 * r.stage, 4, P.GOLD)
	for i in R.FOES.size():
		var x := 402 + 52 * i
		var active: bool = r.stage == i
		_gem(x, 66, 14 if active else 10, P.GOLD if i <= r.stage else _steel)
		_txt(str(i + 1), x - 12, 71, 24, 13, _dark if i <= r.stage else P.INK, true)
	_txt(R.FOES[r.stage], 720, 32, 177, 21, P.INK, true)
	_txt("%d / %d" % [r.target, R.LIFE[r.stage]], 922, 32, 157, 20, _coral, true)
	_meter(727, 42, 354, float(r.target) / R.LIFE[r.stage], P.RED, 12)
	_txt(r.intent(), 721, 80, 366, 17, _coral, true)
	_frame(SPEED, _steel, _dark, _hot == "speed")
	_txt("%d×" % speed, 1196, 56, 60, 21, _sky, true)
	_frame(SOUND, _steel, _dark, _hot == "sound")
	var tint := _coral if muted else _sky
	for i in 4:
		_bar(1142 + i * 4, 43 - i * 2, 4, 10 + i * 4, tint)
	if muted:
		for i in 5:
			_bar(1162 + i * 3, 40 + i * 3, 4, 4, tint)
			_bar(1162 + i * 3, 52 - i * 3, 4, 4, tint)
	else:
		for i in 2:
			draw_arc(Vector2(1154, 48), 10 + i * 7, -0.81, 0.81, 9, tint, 3)

func _card(i: int) -> void:
	var b := tile(i)
	var active: bool = i == r.steps % 6
	var hot := _hot == "flip" and _index == i
	var kind: int = R.TYPE[i]
	var home: bool = r.up[i]
	var c := P.GOLD if home else _sky
	var tint := P.PANEL.lerp(c, 0.09)
	if _pressed == "flip" and _slot == i:
		tint = tint.lerp(c, _flash * 0.38)
	if hot:
		b.position.y -= 4
	var x := b.position.x
	var y := b.position.y
	if active:
		_cut(b.grow(4), Color(P.MINT, 0.32 + sin(_t * 6) * 0.16))
	_frame(b, P.MINT if active else c.darkened(0.42), tint, hot)
	_cut(Rect2(x + 5, y + 5, 188, 27), _dark)
	_cut(Rect2(x + 6, y + 6, 29, 25), P.MINT if active else _steel)
	_txt(str(i+1), x + 6, y + 24, 29, 16, _dark if active else P.INK, true)
	if r.clips.has(i):
		_txt("OTO", x + 39, y + 24, 49, 15, P.MINT, true)
	else:
		_txt("EV" if home else "TAŞ", x + 39, y + 24, 49, 15, c, true)
	if r.attack(i):
		_cut(Rect2(x + 90, y + 5, 103, 27), P.RED.darkened(0.32))
		_txt("DARBE −%d" % r.hit_at(i), x + 94, y + 24, 95, 14, P.INK, true)
	elif active:
		_txt("SIRADA", x + 90, y + 24, 103, 14, P.MINT, true)
	_gem(x + 42, y + 73, 33, Color(c, 0.11))
	Art.paint(self, HOMES[kind] if home else TOOLS[kind], Vector2(x + 42, y + 73), 64)
	_txt(R.NAMES[kind] if home else R.ROAD[kind], x + 77, y + 67, 115, 19, c, true)
	_txt("+1 bağcık" if home else "+%d %s" % [r.power(i), EFFECT[kind]], x + 76, y + 92, 116, 17, P.INK)
	_cut(Rect2(x + 7, y + 110, 184, 31), _dark)
	Art.paint(self, TOOLS[kind] if home else HOMES[kind], Vector2(x + 26, y + 125), 32)
	var reverse := "+%d %s" % [r.power(i), EFFECT[kind]] if home else "+1 bağcık"
	_txt(reverse, x + 44, y + 131, 101, 16, _sky if home else P.GOLD)
	var charge: int = r.stock[i]
	if active and r.burst_ready:
		charge = mini(2, charge + 1)
	_txt("×%d" % (1 + 2 * charge), x + 144, y + 131, 45, 17, P.MINT if charge else P.MUTED, true)
	if active:
		_bar(x + 6, y + 145, 186 * (1.0 - fraction), 5, P.MINT)

func _footer() -> void:
	Art.paint(self, "coin", Vector2(52, 658), 48)
	_txt(str(r.coins), 76, 668, 82, 28, P.GOLD, true)
	_txt("BAĞCIK", 20, 695, 137, 16, P.GOLD, true)
	for i in 3:
		var b := upgrade(i)
		var x := b.position.x
		var level: int = r.town[i]
		var ready: bool = r.coins >= 4 and level < 3
		var fill := P.PANEL
		if _pressed == "build" and _slot == i:
			fill = fill.lerp(P.MINT if _can_press() or level == 3 else P.GOLD, _flash * 0.45)
		_frame(b, P.MINT if ready else _steel, fill, _hot == "build" and _index == i)
		Art.paint(self, HOMES[i], Vector2(x + 34, 663), 48)
		_txt(R.NAMES[i], x + 60, 651, 129, 16, P.INK, true)
		for j in 3:
			_bar(x + 74 + 35*j, 658, 31, 6, P.MINT if j < level else _dark)
		_txt("TAM SEVİYE" if level == 3 else "4 bağcık", x + 61, 688, 126, 16, P.MINT if ready or level == 3 else P.MUTED)
	var full: bool = r.energy >= 100 or r.burst_ready
	_frame(BURST, P.GOLD if full else _steel, P.PANEL.lerp(P.GOLD, 0.2 if full else 0.0), _hot == "burst")
	Art.paint(self, "bolt", Vector2(832, 663), 48)
	_txt("ÇİFT ADIM", 856, 656, 161, 20, P.GOLD if full else P.INK, true)
	if full:
		_txt("KURULDU" if r.burst_ready else "KULLAN", 856, 684, 161, 18, P.GOLD, true)
	else:
		_meter(865, 671, 105, r.energy / 100.0, P.GOLD, 5)
		_txt("%d" % r.energy, 974, 683, 49, 16, P.INK, true)
	_start_button()

func _start_button() -> void:
	var c := P.GOLD if r.running else P.MINT
	_frame(RUN, c.lerp(P.INK, 0.5), c, _hot == "run")
	var caption := "DURAKLAT" if r.running else ("DEVAM" if r.steps else "YÜRÜ")
	if r.done():
		caption = "YENİ KOŞU"
	if r.running:
		_bar(1066, 652, 7, 24, _dark)
		_bar(1078, 652, 7, 24, _dark)
	else:
		for j in 5:
			_bar(1065 + 4*j, 650 + 3*j, 4, 28 - 6*j, _dark)
	_txt(caption, 1090, 673, 158, 24, _dark, true)

func _hint() -> String:
	if r.steps == 0 and not r.running and not r.coins and r.town.max() == 0:
		return "YÜRÜ ile başla. Sol tık kartı çevirir. Sağ tık her geçişte çeviren bir mandal takar."
	if r.running and (_hot == "run" or _hot == ""):
		if r.steps < 6 and r.stock[0] and r.up[0]:
			return "Şimdi ilk karta tıkla. Demirciyi kılıca çevir, sonraki turda biriken gücü kullan."
		if r.stage == 3 and not r.burst_ready:
			return "Sakız peş peşe vurur. Çift Adım'ı kırmızı karta sakla, diğer darbeyi kalkanla karşıla."
		if r.energy == 100:
			return "ÇİFT ADIM doldu! Kırmızı adım sırası gelince kullan, darbeyi engelle."
	match _hot:
		"flip":
			var k: int = R.TYPE[_index]
			if r.clips.has(_index):
				return "Mandal her geçişten sonra kartı çevirir. Sol tıkla şimdi çevir, sağ tıkla mandalı çıkar."
			var tail := "Sağ tıkla mandal tak (%d/2)." % r.clips.size() if r.clips.size() < 2 else "Sağ tık ilk mandalı buraya taşır."
			if r.up[_index]:
				var result: String = ["%d hasar verirsin", "%d can kazanırsın", "%d kalkan kazanırsın"][k] % r.power(_index)
				return "Sol tıkla taşa çevir. Sonraki geçişte %s. " % result + tail
			return "Sol tıkla ev kur. Ev bağcık üretir, taşı önce 3 sonra 5 kat güçlendirir. " + tail
		"build":
			if r.town[_index] == 3:
				return "Bu bina en yüksek seviyede. Yenilsen de köyün kalır."
			return "4 bağcıkla iki %s taşını da bu oturumda güçlendir. Taban gücü 1 artar." % ["kılıç", "ekmek", "kalkan"][_index]
		"burst":
			return "Ev +15, taş +5 enerji verir. 100 olunca tıkla. " + R.BURST_TEXT
		"sound": return "Sesi aç" if muted else "Sesi kapat"
		"speed": return "Yürüme hızını değiştir."
		"run":
			if r.running:
				return "Duraklat ve istediğin kadar kart çevir."
			return "Soldan sağa yürü. Her adımda 2 vurursun. Kırmızı adımlarda düşman da vurur."
	if not r.running:
		return "YÜRÜ ile başla. İlk evi geçince ona tıkla. Sonraki turda güçlü bir kılıcın olacak." if not r.steps else "Duraklatıldı. Kartları çevirebilir, köyünü geliştirebilirsin."
	return r.message

func _choices() -> void:
	_bar(0, 0, 1280, 720, Color(_dark, 0.87))
	_txt("BİR EŞYA SEÇ", 0, 162, 1280, 38, P.GOLD, true)
	_txt("Seçince yürümeye devam edersin. Eşyan bu koşu boyunca sende kalır.", 0, 201, 1280, 20, P.INK)
	for i in r.offers.size():
		var id: int = r.offers[i]
		var b := offer(i)
		var hot: bool = _index == i
		if hot:
			b.position.y -= 7
		var x := b.position.x
		var y := b.position.y
		var c: Color = [_sky, P.GOLD, P.MINT][i]
		_frame(b, c, P.PANEL.lerp(c, 0.09), hot)
		_gem(x + 154, y + 66, 48, Color(c, 0.18))
		Art.paint(self, ["sword", "bread", "shield", "shield", "bakery", "bolt"][id], Vector2(x + 154, y + 66), 80)
		_txt(R.TITLES[id], x + 8, y + 137, 292, 23, c, true)
		_txt(R.DESCS[id], x + 12, y + 169, 284, 17, P.INK)
		_cut(Rect2(x + 19, y + 188, 270, 36), c if hot else _dark)
		_txt("SEÇ", x, y + 212, 308, 17, _dark if hot else c, true)

func _draw() -> void:
	if r == null:
		return
	_header()
	_bar(0, 414, 1280, 306, P.BG)
	_bar(0, 414, 1280, 36, _dark)
	_bar(0, 414, 1280, 2, _steel)
	_txt("ADIM  %02d" % (r.steps + 1), 17, 439, 125, 17, P.MINT, true)
	_txt(_hint(), 146, 439, 968, 18, P.INK)
	for i in r.relics.size():
		_txt(R.TITLES[r.relics[i]], 1121, 430 + i * 16, 139, 13, P.GOLD, true)
	for i in 6:
		_card(i)
	_footer()
	if r.picking:
		_choices()
	elif r.done():
		_bar(0, 0, 1280, 720, Color(_dark, 0.72))
		var edge := P.GOLD if r.won else _coral
		_frame(Rect2(282, 211, 716, 234), edge, P.PANEL)
		_txt("SOL TEK YENİLDİ!" if r.won else "YOL BİTTİ", 282, 282, 716, 40, edge, true)
		_txt("%d adım    •    %d düşman yenildi    •    %d bağcık" % [r.steps, r.stage + int(r.won), r.coins], 282, 335, 716, 22, P.INK)
		_txt("Köyün ve bağcıkların sende kaldı. Yeni koşu için sağ alttaki düğmeye bas.", 306, 394, 668, 18, P.MUTED)
		_start_button()
