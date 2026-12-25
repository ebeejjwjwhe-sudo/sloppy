class_name BittekinArt
extends RefCounted
## Bittekin'in ve geçmişinin çizimi. Sayfaları tools/build_bittekin.py üretir.

const Art := preload("res://scripts/pixel_art.gd")
const DIR := "res://assets/sprites/bittekin/%s.png"
## Kare sırası build_bittekin.py ile aynıdır.
enum Mug { GOOF, GOOF_2, BLINK, TALK, SHOUT, LOCK, LOCK_TALK, SIDE, CALM, CALM_TALK, POKED, SNORT, FURY, FURY_TALK, DREAD, LICK }
const FRAMES: Dictionary[String, int] = {"bittekin": 16, "bittekin_el": 1, "bittekin_tarak": 2, "bittekin_kahraman": 3, "dev_bit": 4, "bittekin_yakin": 2, "usta": 2, "terlik": 1}
## Sayfa merkezine göre ayak tabanı ve tarağı tutan el.
const FEET := Vector2(0, 80)
const HAND := Vector2(47, 7)
## Tarağın avuca gelen noktası.
const GRIP := Vector2(0, 26)
## Tarak hep biraz dışa yatık durur, gözünü kapatmaz.
const LEAN := 0.42


static func page(id: String) -> Texture2D:
	return Art.texture(DIR % id)


static func cell(id: String) -> Vector2:
	var extent := page(id).get_size()
	return Vector2(extent.x / FRAMES[id], extent.y)


## part: karenin yalnızca bu oranı basılır (ikiye bölünen bitler için), x..y dikey aralık.
static func stamp(canvas: CanvasItem, id: String, frame: int, at := Vector2.ZERO, tint := Color.WHITE, part := Vector2(0, 1)) -> void:
	var extent := cell(id)
	var slice := Rect2(Vector2(0, extent.y * part.x), Vector2(extent.x, extent.y * (part.y - part.x)))
	canvas.draw_texture_rect_region(page(id), Rect2(at - extent * 0.5 + slice.position, slice.size), Rect2(Vector2(frame * extent.x, 0) + slice.position, slice.size), tint)


## feet: ayaklarının bastığı yer. swing: tarağın açısı. squash: ezilme.
static func draw(canvas: CanvasItem, mug: Mug, feet: Vector2, zoom: float, swing := 0.0, tilt := 0.0, squash := Vector2.ONE, tint := Color.WHITE) -> void:
	var stand := Transform2D(tilt, squash * zoom, 0.0, feet) * Transform2D(0.0, -FEET)
	canvas.draw_set_transform_matrix(stand)
	stamp(canvas, "bittekin", mug, Vector2.ZERO, tint)
	canvas.draw_set_transform_matrix(stand * Transform2D(swing + LEAN, HAND))
	stamp(canvas, "bittekin_tarak", 0, -GRIP, tint)
	stamp(canvas, "bittekin_el", 0, Vector2.ZERO, tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## Tarak yerine elinde başka bir şey tutan hali; item boşsa eli boştur. shift: eşyanın çekiştirilmesi.
static func draw_holding(canvas: CanvasItem, mug: Mug, feet: Vector2, zoom: float, item: Texture2D, item_zoom := 2.0, swing := 0.0, tilt := 0.0, squash := Vector2.ONE, shift := Vector2.ZERO) -> void:
	var stand := Transform2D(tilt, squash * zoom, 0.0, feet) * Transform2D(0.0, -FEET)
	canvas.draw_set_transform_matrix(stand)
	stamp(canvas, "bittekin", mug)
	var arm := stand * Transform2D(swing + LEAN, HAND)
	if item != null:
		canvas.draw_set_transform_matrix(arm * Transform2D(-LEAN, Vector2.ONE * item_zoom, 0.0, Vector2(0, -12.0 * item_zoom) + shift))
		canvas.draw_texture(item, -item.get_size() * 0.5)
	canvas.draw_set_transform_matrix(arm)
	stamp(canvas, "bittekin_el", 0)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## Tarağı tutan elin ekrandaki yeri.
static func hand(feet: Vector2, zoom: float, tilt := 0.0, squash := Vector2.ONE) -> Vector2:
	return Transform2D(tilt, squash * zoom, 0.0, feet) * (HAND - FEET)


## Bekleyen salak yüzü: arada göz kırpar, dili sallanır.
static func idle(clock: float) -> Mug:
	if fmod(clock, 3.1) > 2.95:
		return Mug.BLINK
	return Mug.GOOF_2 if fmod(clock, 1.4) > 0.8 else Mug.GOOF


## Konuşurken ağzı oynayan yüz.
static func chatter(mood: String, clock: float) -> Mug:
	var open := fmod(clock, 0.24) > 0.12
	match mood:
		"l":
			return Mug.LOCK_TALK if open else Mug.LOCK
		"c":
			return Mug.CALM_TALK if open else Mug.CALM
	return [Mug.TALK, Mug.SHOUT, Mug.GOOF][int(clock / 0.13) % 3]
