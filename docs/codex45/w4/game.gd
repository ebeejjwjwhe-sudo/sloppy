extends Control

const P = preload("res://palette.gd")
const Rules = preload("res://w4/rules.gd")
const HERO := [
	"  rrrr    ",
	" rrrrrrr  ",
	" dddffdf  ",
	" ddfffff  ",
	"rrrgggg   ",
	"  bbbbf  w",
	"  bgbb  w ",
	"  dd dd   "]
const MONSTER := [
	" h     h ",
	" hh   hh ",
	" hhhhhh  ",
	"hhhhhhhhh",
	"hdwwhdwwh",
	"hhhdhdhhh",
	" hhhhhhh ",
	" hh   hh "]
const HOUSE := [
	"     wd  ",
	"    hhd  ",
	"   hhhhd ",
	"  hhhhhhh",
	" dggggggd",
	"  wwddww ",
	"  wgddgw ",
	"  wwddww "]
const ITEMS := [
	["      ww", "     wgw", "    wgw ", "   wgw  ", "g wgw   ", " ggw    ", " dg g   ", "g   g   "],
	["        ", "  gggg  ", " gfwfwg ", "gfggggfg", "gggggggg", " ffffff ", "        ", "        "],
	["   gg   ", " ggbbgg ", "gbbwwbbg", "gbwwwwbg", " g bdbg ", "  gbbg  ", "   gg   ", "        "]]
var r := Rules.new()
var time := 0.0
var beat := 0.0
var flash := 0.0
var walk := 0.0

func _process(delta: float) -> void:
	time += delta
	flash = maxf(0, flash - delta)
	if r.running:
		beat += delta
		walk += delta
		if beat >= Rules.BEAT:
			beat -= Rules.BEAT
			r.step()
			flash = 0.54
	queue_redraw()

func tile(i: int) -> Rect2:
	return Rect2(37 + 203 * i, 331, 191, 141)

func upgrade(i: int) -> Rect2:
	return Rect2(38 + 300 * i, 591, 286, 90)

const BUTTON := Rect2(956, 591, 286, 90)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var pos: Vector2 = event.position
		if BUTTON.has_point(pos):
			if r.done():
				r.restart()
				beat = 0
				flash = 0
			else:
				r.running = not r.running
		for i in 6:
			if tile(i).has_point(pos):
				r.flip(i)
		for i in 3:
			if upgrade(i).has_point(pos):
				r.build(i)
		if pos.y >= 60:
			accept_event()

func box(x: float, y: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(roundf(x), roundf(y), w, h), c)

func label(s: String, x: float, y: float, sz: int, c: Color, width := -1.0) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_CENTER if width > 0 else HORIZONTAL_ALIGNMENT_LEFT, width, sz, c)

func sprite(rows: Array, x: float, y: float, scale_px: int, tint: Color) -> void:
	var colors := {"g":P.GOLD, "w":P.INK, "d":P.BG, "r":P.RED, "h":tint, "f":Color("ffa575"), "b":P.BLUE}
	for j in rows.size():
		for i in rows[j].length():
			var k: String = rows[j][i]
			if k != " ":
				box(x + i * scale_px, y + j * scale_px, scale_px, scale_px, colors[k])

func landscape() -> void:
	box(0, 138, 1280, 193, Color("26345b"))
	for j in 8:
		box(0, 203 + j * 16, 1280, 16, Color("574a73").lerp(Color("ef9272"), j / 8.0))
	for j in 13:
		var half := roundf(sqrt(42 - pow(j - 6, 2)))*6
		box(961 - half, 172 + j * 6, half * 2, 6, Color("ffe09c"))
	for i in 45:
		box(posmod(i * 71,1280), 143 + posmod(i * 13, 61), 3, 3, Color(1,1,1,0.45 + sin(time * 2 + i)*0.4))
	for layer in 2:
		for i in 26:
			var x := i * 56 - int(walk * (12 + layer * 21)) % 56 - 56
			var h := int(55 + sin(i * 0.76 + int(walk * (12 + layer * 21) / 56) * 0.76)*28) - 28 * layer
			for j in 7:
				box(x - j * 10, 331 - h + j * 9, 24 + j * 20, maxi(0,h - j * 9), Color("403558") if layer == 0 else Color("242541"))
	for i in 64:
		box(i * 20, 320, 19, 10, Color("92606a"))
		box(i * 20, 320, 19, 3, Color("ffbe87"))

func actors() -> void:
	var i := r.steps % 6
	var x := 37.0 + 203 * i + 85 * beat / Rules.BEAT
	var y := 264 - absf(sin(walk * 9)) * 8
	box(x, 314, 60, 6, P.BG)
	sprite(HERO, x, y, 6, P.RED)
	for j in 2:
		box(x + 10 + 22 * j + 6 * sin(walk * 10 + j * PI), y + 48, 16, 7, P.GOLD)
	var s := 6 + r.stage * 2
	var ex := x + 109 + flash * 36
	if ex > 1175:
		ex = x - 132
	if not r.won:
		var ey := 310 - s * 8 + sin(time * 5) * 8
		sprite(MONSTER, ex, ey, s, P.INK if flash > 0.42 else [P.GOLD,P.MINT,P.RED][r.stage])
		if flash > 0:
			label("−%d" % r.damage, ex + 6, ey - 36 + flash * 58, 22, P.INK)
	if flash > 0 and r.hurt:
		label("−%d" % r.hurt, x, y - 45 + flash * 60, 24, P.RED)

func card(rect: Rect2, c: Color) -> void:
	draw_rect(rect, P.PANEL)
	draw_rect(rect, P.INK if rect.has_point(get_local_mouse_position()) else c, false, 3)

func _draw() -> void:
	box(0,60,1280,660,P.BG)
	landscape()
	actors()
	label("CAN   %d / 32" % r.hp, 38, 99, 21, P.MINT)
	label("KALKAN   %d" % r.shield, 246, 99, 21, P.BLUE)
	label("YÜRÜ BAKALIM   •   %d / 3" % (r.stage + 1), 400, 108, 22, P.GOLD, 480)
	label("%s     %d / %d" % [Rules.FOES[r.stage], r.target, Rules.LIFE[r.stage]], 880, 99, 21, P.RED, 355)
	for i in 2:
		var ratio: float = r.hp / 32.0 if i == 0 else float(r.target) / Rules.LIFE[r.stage]
		box(38 + 851*i,111,351,9,P.PANEL)
		box(38 + 851*i,111,351*ratio,9,P.MINT if i == 0 else P.RED)
	for i in 6:
		var rect := tile(i)
		var x := rect.position.x
		var k: int = Rules.TYPE[i]
		var col: Color = [P.RED, P.GOLD, P.BLUE][k]
		card(rect, P.GOLD if i == r.steps % 6 else P.MUTED)
		sprite(HOUSE if r.up[i] else ITEMS[k], x+71,342,5,col)
		label(Rules.NAMES[k] if r.up[i] else Rules.ROAD[k], x,408,19,col,191)
		label("%s  +%d" % [Rules.ROAD[k].capitalize(), r.power(i)] if r.up[i] else "+%d   •   Ev kur" % r.power(i),x,431,16,P.INK,191)
		if r.attack(i):
			label("DARBE   −%d" % Rules.HIT[r.stage],x,456,16,P.RED,191)
		if i == r.steps % 6:
			box(x,466,191 * (1 - beat / Rules.BEAT),6,P.GOLD)
	label(r.message,38,505,19,P.INK)
	label("BAĞCIK   %d" % r.coins,1030,505,21,P.GOLD)
	label("Ev her geçişte 1 bağcık verir ve taşı güçlendirir (×3, ×5). Eve tıkla, biriken gücü sonraki geçişte kullan.",38,540,18,P.MUTED)
	label("KÖY   /   Geliştirmeler bu oturumda kalır. Her seviye iki taşa da +1 verir.",38,575,16,P.MINT)
	for i in 3:
		var x := upgrade(i).position.x
		card(upgrade(i), P.MINT if r.coins >= 4 and r.town[i]<3 else P.MUTED)
		sprite(HOUSE,x+11,612,5,[P.RED,P.GOLD,P.BLUE][i])
		label("%s   %d/3" % [Rules.NAMES[i],r.town[i]],x+69,628,19,P.INK)
		label("Tamam" if r.town[i]==3 else "Geliştir   •   4 bağcık",x+69,653,16,P.GOLD)
	card(BUTTON,P.GOLD)
	label("TEKRAR OYNA" if r.done() else ("DURAKLAT" if r.running else "YÜRÜ"),956,645,24,P.GOLD,286)
	if r.done():
		box(322,177,636,113,P.BG)
		label("DÜĞÜM ÇÖZÜLDÜ!" if r.won else "YOL BİTTİ",322,226,30,P.GOLD,636)
		label("%d adım   •   Köyün ve bağcıkların sende kaldı." % r.steps,322,263,19,P.INK,636)
