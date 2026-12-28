class_name W4Mahalle
extends RefCounted
## WORLD 4'ün MAHALLE ekranı: arsalar, dükkân tezgâhı, kahraman dolabı ve yokuş. Burada yalnız çizim ve sürükleme vardır; kural W4Yol'dadır.
## Dükkân iki türlü taşınır: basılı tutup sürükle, ya da tezgâhta tıkla sonra arsaya tıkla. Zemin resmi (w4_mahalle) lot() ile aynı ölçüdedir.

const FIELD := Vector2(150, 50)
const PANEL := Rect2(150, 285, 340, 70)

var game: W4Game
var yol: W4Yol
## Eldeki dükkân: {id, from}. from arsa numarasıdır, tezgâhtan gelen yeni dükkânda -1.
var held := {}
## Seçili arsa ve son bakılan dükkân.
var pick := -1
var look := ""
var _press := Vector2.ZERO
## Yeni konan ya da büyüyen dükkân zıplar: {arsa: saniye}
var _hop := {}


func _init(with: W4Game) -> void:
	game = with
	yol = with.yol


static func lot(i: int) -> Vector2:
	return FIELD + Vector2(52.0 + i % W4Bilgi.GRID.x * 60.0, 65.0 + i / W4Bilgi.GRID.x * 62.0)


static func lot_area(i: int) -> Rect2:
	var foot := lot(i)
	return Rect2(foot.x - 28.0, foot.y - 46.0, 56, 54)


static func cell(i: int) -> Rect2:
	return Rect2(497.0 + i % 4 * 34.5, 64.0 + i / 4 * 42.0, 32, 39)


static func sell_area() -> Rect2:
	return Rect2(6, 285, 138, 70)


## İlk koşudan önce mahallenin izi yoktur: yalnız kahraman ve yol görünür.
func open() -> bool:
	return yol.best > 0 or yol.laces > 0 or yol.lots.any(func(one: Dictionary) -> bool: return not one.is_empty())


## Sıradaki satılık arsa; kalmadıysa -1.
func next_land() -> int:
	return W4Bilgi.LAND[yol.land] if yol.land < yol.lots.size() else -1


func _at(point: Vector2) -> int:
	for i in yol.lots.size():
		if lot_area(i).has_point(point):
			return i
	return -1


# ---------------------------------------------------------------- girdi

func press(at: Vector2) -> void:
	if not open():
		return
	_press = at
	if not held.is_empty():
		_drop(at)
		return
	var shops := yol.open_shops()
	for i in shops.size():
		if cell(i).has_point(at):
			look = shops[i]
			pick = -1
			if yol.laces < yol.shop_cost(shops[i]):
				game.audio.play("ret")
				game.pop(at, "BAĞCIK YETMİYOR", RetroUI.ACCENT_RED, 10)
				return
			held = {"id": shops[i], "from": -1}
			game.audio.play("al")
			return
	var spot := _at(at)
	pick = -1
	if spot < 0:
		return
	if spot == next_land():
		if yol.buy_land():
			game.audio.play("basamak")
			game.burst(lot(spot), Color("e8c890"), 30, 160.0)
			game.jolt(4.0)
		else:
			game.audio.play("ret")
	elif yol.open_lot(spot) and not yol.lots[spot].is_empty():
		held = {"id": yol.lots[spot].id, "from": spot}
		look = held.id
		pick = spot
		game.audio.play("al")


## Parmak kalktı: sürüklendiyse bırakılır, kıpırdamadıysa tezgâhtaki elde kalır, arsadaki yalnız seçilir.
func release(at: Vector2) -> void:
	if held.is_empty():
		return
	if _press.distance_to(at) >= 8.0:
		_drop(at)
	elif held.from >= 0:
		held = {}


func cancel() -> void:
	held = {}
	pick = -1


func _drop(at: Vector2) -> void:
	var one := held
	held = {}
	if one.from >= 0 and sell_area().has_point(at):
		_sell(one.from)
		return
	var spot := _at(at)
	if spot < 0 or not yol.open_lot(spot):
		game.audio.play("birak")
		return
	var how := ""
	if one.from < 0:
		how = ("kuruldu" if yol.lots[spot].is_empty() else "buyudu") if yol.fits(one.id, 1, spot) else ""
		if how == "" or not yol.build(one.id, spot):
			game.audio.play("ret")
			game.pop(at, "BOŞ ARSA YA DA AYNISI LAZIM", RetroUI.ACCENT_RED, 10)
			return
	else:
		how = yol.move_shop(one.from, spot)
		if how == "":
			return
	pick = spot
	_hop[spot] = 0.0
	var foot := lot(spot)
	match how:
		"buyudu":
			game.audio.play("buyuk_surum")
			game.burst(foot - Vector2(0, 30), RetroUI.ACCENT_AMBER, 40, 220.0)
			game.pop(foot - Vector2(0, 60), "%d KAT OLDU!" % yol.lots[spot].lv, RetroUI.ACCENT_AMBER, 13)
			game.jolt(6.0)
		"kuruldu":
			game.audio.play("tas")
			game.burst(foot, Color("e8c890"), 36, 180.0)
			game.jolt(4.0)
		_:
			game.audio.play("tas")
			game.burst(foot, Color("e8c890"), 12, 100.0)
	var good := yol.mood(spot, yol.lots[spot].id, -1, yol.lots[spot].lv)
	if good > 1.0:
		game.pop(foot - Vector2(0, 44), "KOMŞUSUNU SEVDİ", RetroUI.ACCENT_GREEN, 10)
		game._once("komsu")
	elif good < 1.0:
		var twin := yol.bigger(spot, yol.lots[spot].id, -1, yol.lots[spot].lv) > 0
		game.pop(foot - Vector2(0, 44), "BÜYÜĞÜ VAR, YARIM ÇALIŞIR" if twin else "KOMŞUSUYLA KAVGALI", RetroUI.ACCENT_RED, 10)
		game._once("komsu")


func _sell(at: int) -> void:
	var back := yol.sell_price(at)
	if yol.sell(at):
		game.audio.play("para")
		game.pop(lot(at) - Vector2(0, 40), "+%d" % back, W4Yol.SOLES.cereyan.tint, 13)
		game.burst(lot(at), Color("b8b0c8"), 20, 140.0)
		pick = -1


# ---------------------------------------------------------------- çizim

func draw() -> void:
	var view := game.view
	for spot: int in _hop.keys():
		_hop[spot] += 1.0 / 60.0
		if _hop[spot] > 0.5:
			_hop.erase(spot)
	view.draw_rect(Rect2(-10, -10, 660, 58), Color(RetroUI.INK_BLACK, 0.55))
	if game._line == "":
		game.text(Vector2(320, 24), "YÜRÜ BAKALIM", RetroUI.STICKER, 20, true, 6)
		game.text(Vector2(320, 40), _news_line(), RetroUI.ACCENT_AMBER, 10, true)
	else:
		game.stamp("w4_tek", 2 if game._mouth > 0.05 else 0, Vector2(34, 46), 0.85)
		game.bubble(Vector2(66, 24), 400.0)
	if open():
		W3Art.stamp(view, "w4_sey", 3, Vector2(560, 22), W3Art.PX)
		game.text(Vector2(574, 28), str(yol.laces), W4Yol.SOLES.cereyan.tint, 16)
		game._once("mahalle")
		_draw_field()
		_draw_stall()
		_draw_panel()
	_draw_closet()
	_draw_climb()
	game._button(Rect2(497, 286, 137, 40) if open() else Rect2(236, 296, 168, 46), "YOLA ÇIK", RetroUI.ACCENT_GREEN, game._go, 18)
	if yol.seen.any(func(id: String) -> bool: return id.begins_with("org:")):
		game._button(Rect2(497, 333, 137, 20), "DEFTER", RetroUI.ACCENT_AMBER, func() -> void: game._book = true, 10)
	game.draw_bits()
	_draw_held()


func _news_line() -> String:
	if not yol.grave.is_empty():
		return "Geçen seferki sen %s yolunda yatıyor" % W4Yol.PLACES[yol.grave.place]
	return "Yenilen Boss: %d/3" % yol.best if yol.best > 0 else "Yola çık, ucubeleş, sol teki bul"


func _building(id: String, lv: int, foot: Vector2, zoom := 1.0, tint := Color.WHITE) -> void:
	game.stamp("w4_dukkan", W4Bilgi.SHOP_ORDER.find(id) * 3 + lv - 1, foot, zoom, false, tint)


func _draw_field() -> void:
	var view := game.view
	var page := W3Art.texture("w4_mahalle")
	view.draw_texture_rect(page, Rect2(FIELD, page.get_size() * W3Art.PX), false)
	var over := _at(game.mouse) if not game._book else -1
	for i in yol.lots.size():
		var foot := lot(i)
		var area := lot_area(i)
		if not yol.open_lot(i):
			if i == next_land():
				var can := yol.laces >= yol.land_cost()
				game.stamp("w4_sey", 7, foot + Vector2(0, -2), 1.0 + 0.06 * float(over == i), false, Color.WHITE if can else Color(0.7, 0.7, 0.7))
			continue
		var mine := yol.lots[i]
		var gone: bool = held.get("from", -1) == i
		if mine.is_empty() or gone:
			var tint := Color(1, 1, 1, 0.22)
			if not held.is_empty():
				var mood := yol.mood(i, held.id, held.from, 1 if held.from < 0 else int(yol.lots[held.from].lv))
				tint = Color(RetroUI.ACCENT_GREEN if mood > 1.0 else RetroUI.ACCENT_RED if mood < 1.0 else RetroUI.STICKER, 0.75 if over == i else 0.45)
			view.draw_rect(Rect2(foot.x - 25, foot.y - 34, 50, 34), Color(tint, tint.a * 0.45))
			view.draw_rect(Rect2(foot.x - 25, foot.y - 34, 50, 34), tint, false, 2.0)
			continue
		var hop: float = _hop.get(i, 9.0)
		var size := 1.0 + (0.25 * sin(hop * TAU * 2.0) * (1.0 - hop * 2.0) if hop < 0.5 else 0.03 if over == i else 0.0)
		var match_it: bool = not held.is_empty() and yol.fits(held.id, 1 if held.from < 0 else int(yol.lots[held.from].lv), i)
		if match_it:
			view.draw_circle(foot - Vector2(0, 20), 30.0 + 2.0 * sin(game.clock * 8.0), Color(RetroUI.ACCENT_AMBER, 0.35))
		_building(mine.id, mine.lv, foot, size, Color(1.15, 1.15, 1.15) if i == pick or over == i else Color.WHITE)
	_draw_links()
	# Yazılar en üstte: alt sıranın çatısı örtmesin.
	if next_land() >= 0:
		game.text(lot(next_land()) + Vector2(0, 9), "ARSA %d" % yol.land_cost(), RetroUI.ACCENT_GREEN if yol.laces >= yol.land_cost() else RetroUI.TEXT_LIGHT, 9, true)
	for i in yol.lots.size():
		if yol.lots[i].is_empty() or held.get("from", -1) == i:
			continue
		var mood := yol.mood(i, yol.lots[i].id, -1, yol.lots[i].lv)
		if not is_equal_approx(mood, 1.0):
			var at := lot(i) + Vector2(0, 10)
			view.draw_rect(Rect2(at.x - 15, at.y - 9, 30, 11), Color(RetroUI.INK_BLACK, 0.7))
			game.text(at, "%%%d" % roundi(mood * 100.0), RetroUI.ACCENT_GREEN if mood > 1.0 else RetroUI.ACCENT_RED, 9, true, 2)


## Yan yana duranların arası: kalp ya da kavga.
func _draw_links() -> void:
	for i in yol.lots.size():
		for near in W4Yol.beside(i):
			if near < i or yol.lots[i].is_empty() or yol.lots[near].is_empty():
				continue
			var a: String = yol.lots[i].id
			var b: String = yol.lots[near].id
			var love: bool = b in W4Bilgi.SHOPS[a].likes or a in W4Bilgi.SHOPS[b].likes
			var hate: bool = b in W4Bilgi.SHOPS[a].hates or a in W4Bilgi.SHOPS[b].hates
			var mid := (lot(i) + lot(near)) * 0.5 - Vector2(0, 14 if near == i + 1 else 6)
			if love:
				_heart(mid, 1.0 + 0.12 * sin(game.clock * 5.0 + i))
			elif hate:
				_cross(mid)


func _heart(at: Vector2, size: float) -> void:
	for grow: float in [1.5, 0.0]:
		var tint := RetroUI.INK_BLACK if grow > 0.0 else Color("ff5a86")
		for d: float in [-3.0, 3.0]:
			game.view.draw_circle(at + Vector2(d, -2.0) * size, 3.6 * size + grow, tint)
		game.view.draw_colored_polygon(PackedVector2Array([at + Vector2(-6.4 - grow, -0.5) * size, at + Vector2(6.4 + grow, -0.5) * size, at + Vector2(0, 7.0 + grow) * size]), tint)


func _cross(at: Vector2) -> void:
	for wide: float in [5.0, 2.5]:
		var tint := RetroUI.INK_BLACK if wide > 3.0 else RetroUI.ACCENT_RED
		game.view.draw_line(at + Vector2(-4, -4), at + Vector2(4, 4), tint, wide)
		game.view.draw_line(at + Vector2(4, -4), at + Vector2(-4, 4), tint, wide)


func _draw_stall() -> void:
	var view := game.view
	var shops := yol.open_shops()
	var rows := ceili(shops.size() / 4.0)
	view.draw_rect(Rect2(493, 50, 145, 14.0 + rows * 42.0 + 3.0), Color(RetroUI.INK_BLACK, 0.62))
	game.text(Vector2(565, 60), "TUT, ARSAYA BIRAK", RetroUI.STICKER, 8, true)
	var none := yol.lots.all(func(one: Dictionary) -> bool: return one.is_empty())
	var shown := false
	for i in shops.size():
		var id := shops[i]
		var area := cell(i)
		var cost := yol.shop_cost(id)
		var can := yol.laces >= cost
		var on := area.has_point(game.mouse) and not game._book
		if on and held.is_empty():
			look = id
			pick = -1
		game._cell(area, RetroUI.ACCENT_AMBER if on or held.get("id", "") == id and held.from < 0 else RetroUI.CHIP)
		_building(id, 1, Vector2(area.get_center().x, area.position.y + 28), 0.5, Color.WHITE if can else Color(0.5, 0.5, 0.55))
		game.text(Vector2(area.get_center().x, area.end.y - 2), str(cost), W4Yol.SOLES.cereyan.tint if can else RetroUI.ACCENT_RED, 9, true)
		if can and none and held.is_empty() and not shown:
			shown = true
			_arrow(Vector2(area.position.x - 6.0, area.get_center().y), Vector2.RIGHT)
	if none and not held.is_empty():
		_arrow(lot(W4Bilgi.LAND[0]) - Vector2(0, 40), Vector2.DOWN)


func _arrow(tip: Vector2, way: Vector2) -> void:
	tip -= way * (5.0 + 5.0 * absf(sin(game.clock * 5.0)))
	var side := way.orthogonal()
	for grow: float in [2.0, 0.0]:
		var tint := RetroUI.INK_BLACK if grow > 0.0 else RetroUI.ACCENT_GREEN
		game.view.draw_colored_polygon(PackedVector2Array([tip + way * grow, tip - way * (12.0 + grow) + side * (9.0 + grow), tip - way * (12.0 + grow) - side * (9.0 + grow)]), tint)
		game.view.draw_line(tip - way * 10.0, tip - way * (24.0 + grow), tint, 7.0 + grow * 2.0)


## Dükkânın kartı: ne verir, burada ne kadar güçlü, kimi sever.
func _draw_panel() -> void:
	var view := game.view
	view.draw_rect(PANEL.grow(2.0), RetroUI.INK_BLACK)
	view.draw_rect(PANEL, RetroUI.PANEL_BEIGE)
	var at := PANEL.position
	var over := _at(game.mouse) if not game._book else -1
	var spot := pick
	if held.is_empty() and over >= 0 and yol.open_lot(over) and not yol.lots[over].is_empty():
		spot = over
	var id := look
	if spot >= 0 and not yol.lots[spot].is_empty():
		id = yol.lots[spot].id
	if not held.is_empty():
		id = held.id
	if id == "" or id not in yol.open_shops() and spot < 0:
		game.text(at + Vector2(10, 20), "Dükkânı TUT, boş arsaya BIRAK.", RetroUI.TEXT_DARK, 11, false, 0)
		game.text(at + Vector2(10, 37), "AYNISINI üstüne koyarsan BÜYÜR, üç kata kadar.", RetroUI.PEN_BLUE, 10, false, 0)
		game.text(at + Vector2(10, 54), "Sevdiği komşunun yanında daha çok çalışır.", RetroUI.PEN_GREEN, 10, false, 0)
		return
	var row := W4Bilgi.SHOPS[id]
	var lv := 1
	var mood := 1.0
	var twins := 0
	if not held.is_empty():
		lv = 1 if held.from < 0 else int(yol.lots[held.from].lv)
		if over >= 0 and yol.open_lot(over):
			if yol.fits(id, lv, over) and not yol.lots[over].is_empty():
				lv += 1
			mood = yol.mood(over, id, held.from, lv)
			twins = yol.bigger(over, id, held.from, lv)
	elif spot >= 0:
		lv = yol.lots[spot].lv
		mood = yol.mood(spot, id, -1, lv)
		twins = yol.bigger(spot, id, -1, lv)
	var power := W4Bilgi.SHOP_POWER[lv] * mood
	_building(id, lv, at + Vector2(28, 66), 0.72)
	game.text(at + Vector2(58, 15), "%s%s" % [row.name, "" if lv == 1 else ", %d KAT" % lv], RetroUI.TEXT_DARK, 12, false, 0)
	if mood != 1.0:
		game.text(at + Vector2(250, 15), "VERİM %%%d" % roundi(mood * 100.0), RetroUI.PEN_GREEN if mood > 1.0 else RetroUI.ACCENT_RED, 9, false, 0)
	var words := yol.shop_text(id, power)
	if row.has("patron"):
		words += ": %s HEDİYELERİ" % W4Bilgi.PATRONS[row.patron].theme
	game.text(at + Vector2(58, 30), words, RetroUI.PEN_BLUE, 10, false, 0)
	var more := ""
	if row.has("patron"):
		more = "Silahın %s ile başlar, ilk hediyesi iki kademe" % W4Bilgi.PATRONS[row.patron].theme if power >= 4.0 and row.patron in ["sevket", "voltan", "riza", "kokarca"] else "İlk hediyesi İKİ kademe. En katlısı ilk gelir." if power >= 2.0 else "En katlı dükkânın hamisi İLK gelir"
	elif lv < 3:
		more = "Bir kat daha: " + yol.shop_text(id, W4Bilgi.SHOP_POWER[lv + 1] * mood)
	if twins > 0:
		more = "Büyüğü var, bu %s çalışır. Üst üste koy." % ("YARIM" if twins == 1 else "az")
	game.text(at + Vector2(58, 43), more, RetroUI.PEN_GOLD if twins == 0 else RetroUI.ACCENT_RED, 9, false, 0)
	var x := at.x + 58.0
	var shops := yol.open_shops()
	for part: Array in [["SEVER", row.likes, RetroUI.PEN_GREEN], ["KAVGALI", row.hates, RetroUI.ACCENT_RED]]:
		var names: Array = (part[1] as Array).filter(func(one: String) -> bool: return one in shops).map(func(one: String) -> String: return W4Bilgi.SHOPS[one].name)
		if names.is_empty():
			continue
		var line := "%s: %s" % [part[0], ", ".join(names)]
		game.text(Vector2(x, at.y + 60), line, part[2], 8, false, 0)
		x += game.BOLD.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x + 10.0
	if held.is_empty() and spot >= 0 and spot == pick:
		game._button(Rect2(at.x + 268, at.y + 24, 66, 18), "SAT +%d" % yol.sell_price(spot), RetroUI.CHIP, _sell.bind(spot), 9)


# ---------------------------------------------------------------- dolap ve yokuş

func _draw_closet() -> void:
	var view := game.view
	var list := yol.heroes()
	var row := W4Bilgi.HEROES[yol.hero]
	var mid := Vector2(75, 178) if open() else Vector2(320, 214)
	var area := Rect2(mid.x - 69, 50, 138, 229)
	view.draw_rect(area, Color(RetroUI.INK_BLACK, 0.72 if open() else 0.5))
	view.draw_circle(mid - Vector2(0, 46), 46.0, Color(row.tint, 0.2))
	game.draw_hero(mid, 1.0, [], {"el": {"id": row.el, "plus": 0}}, Color.WHITE, game.clock * 4.0, 9.0)
	if yol.house("tek") > 0.0:
		game.draw_hero(mid + Vector2(-44, 4), 0.55, [], {}, Color(0.75, 0.6, 1.0), game.clock * 4.0 + 1.5, 9.0, {}, "tek")
	game.text(Vector2(mid.x, 66), row.name, row.tint.lightened(0.35), 12, true, 4)
	var done: int = yol.crowns.get(yol.hero, 0)
	if done > 0:
		game.text(Vector2(mid.x, 78), "BİTİRDİ" if done == 1 else "EN DİK: %s" % W4Bilgi.CLIMBS[done - 1][0], RetroUI.ACCENT_AMBER, 8, true)
	view.draw_multiline_string(game.BOLD, Vector2(area.position.x + 5, mid.y + 18), row.text, HORIZONTAL_ALIGNMENT_CENTER, area.size.x - 10, 9, 3, RetroUI.STICKER)
	view.draw_multiline_string(game.BOLD, Vector2(area.position.x + 5, mid.y + 53), "%s: %s" % [row.yell, row.yell_text], HORIZONTAL_ALIGNMENT_CENTER, area.size.x - 10, 8, 2, RetroUI.ACCENT_AMBER)
	if list.size() < 2:
		return
	if yol.news.is_empty():
		game.text(Vector2(mid.x, 271), "%d/%d" % [list.find(yol.hero) + 1, list.size()], RetroUI.TEXT_LIGHT, 9, true)
	else:
		game.text(Vector2(mid.x, 271), "YENİ!", W4Game.FREAK_TINT if int(game.clock * 4.0) % 2 == 0 else RetroUI.STICKER, 11, true, 4)
		game._once("kahraman")
	for d: int in [-1, 1]:
		_turn(Rect2(mid.x + d * 44 - 20, 257, 40, 19), d, func() -> void:
			yol.hero = list[posmod(list.find(yol.hero) + d, list.size())]
			yol.news.clear()
			yol.store()
			game.audio.play("w4_giy"))


func _draw_climb() -> void:
	if yol.climb_top() == 0 or held.get("from", -1) >= 0:
		if held.get("from", -1) >= 0:
			var area := sell_area()
			var on := area.has_point(game.mouse)
			game.view.draw_rect(area.grow(3.0 if on else 1.0), RetroUI.INK_BLACK)
			game.view.draw_rect(area, RetroUI.ACCENT_RED if on else RetroUI.CHIP)
			game.stamp("w4_yolcu", 1, Vector2(34, 354), 0.9)
			game.text(Vector2(98, 322), "SAT +%d" % yol.sell_price(held.from), RetroUI.STICKER, 13, true)
		return
	var area := sell_area()
	var row: Array = W4Bilgi.CLIMBS[yol.climb]
	game.view.draw_rect(area, Color(RetroUI.INK_BLACK, 0.62))
	game.text(Vector2(75, 298), "YOKUŞ %d/%d" % [yol.climb, yol.climb_top()], RetroUI.STICKER, 10, true)
	game.text(Vector2(75, 313), row[0], RetroUI.ACCENT_AMBER, 10, true)
	game.view.draw_multiline_string(game.BOLD, Vector2(30, 325), row[1], HORIZONTAL_ALIGNMENT_CENTER, 90, 8, 2, RetroUI.TEXT_LIGHT)
	if yol.climb > 0:
		game.text(Vector2(75, 350), "BAĞCIK +%%%d" % (15 * yol.climb), RetroUI.ACCENT_GREEN, 8, true)
	for d: int in [-1, 1]:
		if yol.climb + d >= 0 and yol.climb + d <= yol.climb_top():
			_turn(Rect2(75 + d * 56 - 10, 306, 20, 26), d, func() -> void:
				yol.climb += d
				yol.store()
				game._once("yokus")
				game.audio.play("basamak", 0.9 + 0.08 * yol.climb))


func _turn(area: Rect2, way: int, act: Callable) -> void:
	game._button(area, "", RetroUI.ACCENT_AMBER, act)
	var mid := area.get_center()
	game.view.draw_colored_polygon(PackedVector2Array([mid + Vector2(way * 5, 0), mid + Vector2(-way * 4, -7), mid + Vector2(-way * 4, 7)]), RetroUI.INK_BLACK)


func _draw_held() -> void:
	if held.is_empty():
		return
	var lv := 1 if held.from < 0 else int(yol.lots[held.from].lv)
	_building(held.id, lv, game.mouse + Vector2(0, 22), 0.95, Color(1, 1, 1, 0.85))
	if held.from >= 0 and sell_area().has_point(game.mouse):
		game.text(Vector2(75, 300), "BIRAKINCA +%d" % yol.sell_price(held.from), W4Yol.SOLES.cereyan.tint, 12, true, 5)
	var over := _at(game.mouse)
	if over < 0 or not yol.open_lot(over):
		return
	for near in W4Yol.beside(over):
		if near == held.from or yol.lots[near].is_empty():
			continue
		var other: String = yol.lots[near].id
		if other in W4Bilgi.SHOPS[held.id].likes:
			_heart((lot(over) + lot(near)) * 0.5 - Vector2(0, 14), 1.4)
		elif other == held.id or other in W4Bilgi.SHOPS[held.id].hates:
			_cross((lot(over) + lot(near)) * 0.5 - Vector2(0, 14))
