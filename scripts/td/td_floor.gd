class_name TdFloor
extends Node2D
## Kulenin bir katı: üst yarısı kesilip alttakinin kafasına yapıştırılmış bir ucube. Ne yaptığını TdGame.trigger() bilir;
## bu dosya canını, düşüşünü ve çizimini tutar.

## Her birleşme gücü bu kadar katlar.
const LEVEL_POWER := 2.1
## Çetecilerin (çay, token, övgü) seviye katı: çarpan zinciri patlamasın diye yumuşaktır.
const LEVEL_SOFT := 0.45
const GRAVITY := 1500.0

var data: TdFloorData
var level := 1
var hp := 1.0
var max_hp := 1.0
## Ayağının yerden yüksekliği.
var lift := 0.0
var speed := 0.0
## Üstüne oturulacak yükseklik.
var tall := 24.0
var asleep := 0.0
## Ayakta geçirdiği dalga (bodruma inebilmek için, td_cellar.gd).
var waves := 0
var shield := 0
## Kalkan yeni takıldı (parlar), kırıldı (kısa süre ısırılmaz) ve bir sonrakine kalan sayaç (TdMatter).
var shine := 0.0
var safe := 0.0
var knit := 0.0
## Küsen kat: prompt içinden geçer ama iş yapmaz. Diyar olayları verir, kendiliğinden geçer.
var mute := 0.0
var grudge := ""
## Mahkemede haklı çıkan kat bu süre iki kat vurur (TdChain'in tahminine girmez, geçicidir).
var bless := 0.0
var count := 0
## Alttaki elementin ısıttığı silahın rengi ve sönmesine kalan süre (TdSpells).
var charm_tint := Color.WHITE
var charm_left := 0.0
## Işının ısısı ve son baktığı düşman.
var heat := 0.0
var focus := 0
var swing := 0.0
var hurt := 0.0
## Ele alındı ya da yapıştırılacak yerde önizleniyor.
var ghost := false
var _clock := randf() * TAU


func setup(from: TdFloorData, at_level: int) -> void:
	data = from
	level = at_level
	tall = (data.cut.y - data.cut.x) * CastArt.PX * data.zoom
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


## why: katın yanında yazan söz.
func sulk(seconds: float, why: String) -> void:
	mute = maxf(mute, seconds)
	grudge = why


## Vuruş gücü katı.
func force() -> float:
	return pow(LEVEL_POWER, level - 1)


func title() -> String:
	return data.title_at(level)


func soft() -> float:
	return 1.0 + LEVEL_SOFT * (level - 1)


func is_master() -> bool:
	return level >= 3


func same(other_id: String, other_level: int) -> bool:
	return data.id == other_id and level == other_level


## Hedef yüksekliğe düşer ya da yumuşakça kalkar. Sert indiyse düştüğü hızı, yoksa 0 döner.
func settle(target: float, delta: float) -> float:
	if lift > target + 0.5:
		speed += GRAVITY * delta
		lift = maxf(target, lift - speed * delta)
		if lift <= target:
			var landed := speed
			speed = 0.0
			return landed
		return 0.0
	speed = 0.0
	lift = minf(target, lift + 260.0 * delta)
	return 0.0


func _process(delta: float) -> void:
	_clock += delta
	swing = maxf(0.0, swing - delta * 5.0)
	hurt = maxf(0.0, hurt - delta)
	charm_left = maxf(0.0, charm_left - delta)
	shine = maxf(0.0, shine - delta)
	queue_redraw()


# ---------------------------------------------------------------- çizim

## Yarımın sayfadaki yeri.
static func part(from: TdFloorData, at_level: int, frame: int) -> Rect2:
	var grid := CastArt.grid(from.sheet)
	var cell := CastArt.sheet(from.sheet).get_size() / Vector2(grid)
	return Rect2(Vector2(mini(frame, grid.x - 1) * cell.x, mini(at_level - 1, grid.y - 1) * cell.y), Vector2(cell.x, from.cut.y))


## Kesik kenarı (0,0) olacak biçimde yarımı basar: vinç, el ve kule aynı çizimi kullanır.
static func stamp(canvas: CanvasItem, from: TdFloorData, at_level: int, frame := 0, zoom := 1.0, tint := Color.WHITE) -> void:
	var piece := part(from, at_level, frame)
	var extent := piece.size * CastArt.PX * from.zoom * zoom
	canvas.draw_texture_rect_region(CastArt.sheet(from.sheet), Rect2(Vector2(-extent.x * 0.5, -extent.y), extent), piece, tint)
	# Bant: iki yarımı bir arada tutan tek şey.
	var width := minf(extent.x * 0.62, 34.0 * zoom)
	canvas.draw_rect(Rect2(-width * 0.5 - 1.0, -3.0, width + 2.0, 6.0), RetroUI.INK_BLACK)
	canvas.draw_rect(Rect2(-width * 0.5, -2.0, width, 4.0), Color("c9b98a") if tint.v > 0.6 else Color("8d8268"))
	for i in int(width / 6.0):
		canvas.draw_line(Vector2(-width * 0.5 + 3.0 + i * 6.0, -2.0), Vector2(-width * 0.5 + 1.0 + i * 6.0, 2.0), Color(1, 1, 1, 0.35), 1.0)


static func stars(canvas: CanvasItem, at_level: int, at: Vector2) -> void:
	if at_level > 5:
		canvas.draw_rect(Rect2(at - Vector2(12, 5), Vector2(24, 10)), RetroUI.INK_BLACK)
		canvas.draw_string(RetroUI.TITLE_FONT, at + Vector2(-12, 3.5), "Sv%d" % at_level, HORIZONTAL_ALIGNMENT_CENTER, 24, 8, RetroUI.ACCENT_AMBER)
		return
	for i in at_level:
		var spot := at + Vector2((i - (at_level - 1) * 0.5) * 7.0, 0)
		canvas.draw_rect(Rect2(spot - Vector2(3, 3), Vector2(6, 6)), RetroUI.INK_BLACK)
		canvas.draw_rect(Rect2(spot - Vector2(2, 2), Vector2(4, 4)), RetroUI.ACCENT_AMBER)


func _frame() -> int:
	var columns := CastArt.grid(data.sheet).x
	if data.is_slop():
		return columns - 1 if hurt > 0.05 or asleep > 0.0 or mute > 0.0 else int(_clock * 4.0) % 2
	if data.act == TdFloorData.Act.SMASH:
		return 6 if asleep > 0.0 or mute > 0.0 else (5 if swing > 0.4 else 4)
	return 3 if asleep > 0.0 or mute > 0.0 else (2 if swing > 0.4 else int(_clock * 2.4) % 2)


func _draw() -> void:
	if data == null:
		return
	var wounded := 1.0 - hp / max_hp
	var shake := Vector2(randf_range(-1, 1), 0) * (2.0 if hurt > 0.05 else (0.6 if wounded > 0.65 else 0.0))
	var squash := Vector2(1.0 + 0.10 * swing, 1.0 - 0.10 * swing)
	draw_set_transform(shake, 0.02 * sin(_clock * 2.0), squash)
	var tint := Color.WHITE
	if hurt > 0.06:
		tint = Color(1.7, 1.2, 1.2)
	elif asleep > 0.0 or mute > 0.0:
		tint = Color(0.72, 0.72, 0.82)
	elif bless > 0.0:
		tint = Color(1.25, 1.18, 0.9)
	elif swing > 0.55:
		tint = Color(1.25, 1.2, 1.1)
	if charm_left > 0.0:
		var glow := minf(1.0, charm_left * 1.6)
		draw_rect(Rect2(-30, -tall - 2, 60, tall + 3), Color(charm_tint, 0.28 * glow))
		draw_rect(Rect2(-30, -tall - 2, 60, tall + 3), Color(charm_tint, 0.9 * glow), false, 2.0)
	stamp(self, data, level, _frame(), 1.0, tint)
	# Çatlaklar canı anlatır.
	for i in int(wounded * 5.0):
		var from := Vector2(fposmod(sin(i * 91.7) * 47.0, 26.0) - 13.0, -4.0 - fposmod(i * 7.3, tall - 6.0))
		draw_polyline(PackedVector2Array([from, from + Vector2(3, -4), from + Vector2(0, -7), from + Vector2(4, -11)]), RetroUI.INK_BLACK, 1.6)
	draw_set_transform(Vector2.ZERO)
	if level > 1:
		stars(self, level, Vector2(-27, -tall * 0.5))
	if shield > 0:
		_draw_shields()
	elif safe > 0.0:
		_corners(Color(RetroUI.STICKER, safe / 0.6), 4.0)
	if wounded > 0.02:
		draw_rect(Rect2(24, -tall + 2, 4, tall - 6), RetroUI.INK_BLACK)
		var share := (tall - 8) * hp / max_hp
		draw_rect(Rect2(25, -5 - share, 2, share), RetroUI.ACCENT_GREEN if wounded < 0.55 else RetroUI.ACCENT_RED)
	if bless > 0.0 and (bless > 3.0 or fmod(bless, 0.4) < 0.25):
		draw_rect(Rect2(-28, -tall - 1, 56, tall + 1), Color(RetroUI.ACCENT_AMBER, 0.7 + 0.3 * sin(_clock * 7.0)), false, 2.0)
		draw_string_outline(RetroUI.TITLE_FONT, Vector2(-54, -tall * 0.5 + 4), "x2", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 5, RetroUI.INK_BLACK)
		draw_string(RetroUI.TITLE_FONT, Vector2(-54, -tall * 0.5 + 4), "x2", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, RetroUI.ACCENT_AMBER)
	if mute > 0.0 and not grudge.is_empty():
		var width := RetroUI.TITLE_FONT.get_string_size(grudge, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x + 8.0
		var tag := Rect2(-30.0 - width, -tall * 0.5 - 6.0 + sin(_clock * 3.0), width, 12)
		draw_rect(tag.grow(1.0), RetroUI.INK_BLACK)
		draw_rect(tag, Color("9aa0c8"))
		draw_string(RetroUI.TITLE_FONT, tag.position + Vector2(4, 9), grudge, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.INK_BLACK)
	if asleep > 0.0:
		_draw_noodles()
		var bob := 2.0 * sin(_clock * 5.0)
		draw_circle(Vector2(34, -tall * 0.5 + bob), 8, RetroUI.INK_BLACK)
		draw_circle(Vector2(34, -tall * 0.5 + bob), 7, RetroUI.ACCENT_AMBER)
		draw_string(RetroUI.TITLE_FONT, Vector2(26, -tall * 0.5 + 5 + bob), "!", HORIZONTAL_ALIGNMENT_CENTER, 16, 12, RetroUI.INK_BLACK)


# Kalkan katın üstünü boyamaz, canı görünsün: sağda sayısı kadar selfie rozeti, köşelerde pembe ataç.
func _draw_shields() -> void:
	_corners(RetroUI.STICKER.lerp(Color("ff7ac8"), 1.0 - shine / 0.4), 3.0 + 10.0 * shine)
	for i in shield:
		var at := Vector2(36.0 + 11.0 * i, -tall * 0.5)
		var shape := PackedVector2Array([at + Vector2(-5, -6), at + Vector2(5, -6), at + Vector2(5, 1), at + Vector2(0, 7), at + Vector2(-5, 1)])
		var rim := PackedVector2Array([at + Vector2(-6.5, -7.5), at + Vector2(6.5, -7.5), at + Vector2(6.5, 2), at + Vector2(0, 9), at + Vector2(-6.5, 2)])
		draw_colored_polygon(rim, RetroUI.INK_BLACK)
		draw_colored_polygon(shape, Color("ff9ad8").lerp(Color.WHITE, shine * 2.0))
		draw_rect(Rect2(at + Vector2(-3, -4), Vector2(2, 5)), Color(1, 1, 1, 0.85))


func _corners(tint: Color, far: float) -> void:
	for dx: int in [-1, 1]:
		for dy: int in [0, 1]:
			var at := Vector2(dx * (28.0 + far * 0.3), -tall - 1.0 - far * 0.3 if dy == 0 else 1.0)
			var into := Vector2(-dx * 7.0, 6.0 if dy == 0 else -6.0)
			for wide: float in [4.0, 2.0]:
				draw_polyline(PackedVector2Array([at + Vector2(into.x, 0), at, at + Vector2(0, into.y)]), Color(RetroUI.INK_BLACK, tint.a) if wide > 3.0 else tint, wide)


# Makarna Yiyen Adam'ın işi: katın üstüne dolanan spagetti.
func _draw_noodles() -> void:
	for i in 5:
		var line := PackedVector2Array()
		for j in 13:
			var a := j / 12.0 * PI
			line.append(Vector2(cos(a) * (24.0 - i % 2 * 4), -tall + 3 + i * (tall - 4) / 5.0 + sin(a) * 5.0 + 1.6 * sin(_clock * 5.0 + j + i * 2.0)))
		draw_polyline(line, Color("8a4a1c"), 4.0)
		draw_polyline(line, Color("f7d878") if i % 2 == 0 else Color("e8b850"), 2.4)
	for spot: Vector2 in [Vector2(-10, -tall * 0.7), Vector2(9, -tall * 0.3)]:
		draw_circle(spot, 4.6, Color("5a1c1c"))
		draw_circle(spot, 3.6, Color("c4402c"))
