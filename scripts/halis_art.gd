class_name HalisArt
extends RefCounted
## Halis Nasyon'un (Ana Model v0.1) çizimi. Sayfaları tools/build_halis.py üretir.
## Dışarıya BittekinArt ile aynı kapıları açar; birinin yerine öbürü konabilir.

const Art := preload("res://scripts/pixel_art.gd")
const DIR := "res://assets/sprites/halis/%s.png"
## Kare sırası build_halis.py ile aynıdır. Alnındaki sıcaklık düğmesi ruh halini söyler.
enum Mug { GOOF, GOOF_2, BLINK, TALK, SHOUT, LOCK, LOCK_TALK, SIDE, CALM, CALM_TALK, POKED, SNORT, FURY, FURY_TALK, DREAD, LICK }
const FRAMES: Dictionary[String, int] = {"halis": 16, "halis_el": 1, "halis_cubuk": 2, "halis_yakin": 2}
## Sayfa merkezine göre ayak tabanı ve çubuğu tutan el.
const FEET := Vector2(0, 80)
const HAND := Vector2(47, 7)
## Çubuğun avuca gelen noktası.
const GRIP := Vector2(0, 26)
## Çubuk hep biraz dışa yatık durur, ekranını kapatmaz.
const LEAN := 0.42


static func page(id: String) -> Texture2D:
	return Art.texture(DIR % id)


static func cell(id: String) -> Vector2:
	var extent := page(id).get_size()
	return Vector2(extent.x / FRAMES[id], extent.y)


## part: karenin yalnızca bu oranı basılır, x..y dikey aralık.
static func stamp(canvas: CanvasItem, id: String, frame: int, at := Vector2.ZERO, tint := Color.WHITE, part := Vector2(0, 1)) -> void:
	var extent := cell(id)
	var slice := Rect2(Vector2(0, extent.y * part.x), Vector2(extent.x, extent.y * (part.y - part.x)))
	canvas.draw_texture_rect_region(page(id), Rect2(at - extent * 0.5 + slice.position, slice.size), Rect2(Vector2(frame * extent.x, 0) + slice.position, slice.size), tint)


## feet: ayaklarının bastığı yer. swing: diplomalı çubuğun açısı. squash: ezilme.
static func draw(canvas: CanvasItem, mug: Mug, feet: Vector2, zoom: float, swing := 0.0, tilt := 0.0, squash := Vector2.ONE, tint := Color.WHITE) -> void:
	var stand := Transform2D(tilt, squash * zoom, 0.0, feet) * Transform2D(0.0, -FEET)
	canvas.draw_set_transform_matrix(stand)
	stamp(canvas, "halis", mug, Vector2.ZERO, tint)
	canvas.draw_set_transform_matrix(stand * Transform2D(swing + LEAN, HAND))
	stamp(canvas, "halis_cubuk", 0, -GRIP, tint)
	stamp(canvas, "halis_el", 0, Vector2.ZERO, tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## Beklerken el sallar, arada göz kırpar.
static func idle(clock: float) -> Mug:
	if fmod(clock, 3.1) > 2.95:
		return Mug.BLINK
	return Mug.GOOF_2 if fmod(clock, 1.4) > 0.8 else Mug.GOOF


## Konuşurken ağzı oynayan yüz. "l": düğme sıfırda, "c": ılık, ötekiler: kızgın ve emin.
static func chatter(mood: String, clock: float) -> Mug:
	var open := fmod(clock, 0.24) > 0.12
	match mood:
		"l":
			return Mug.LOCK_TALK if open else Mug.LOCK
		"c":
			return Mug.CALM_TALK if open else Mug.CALM
	return [Mug.TALK, Mug.SHOUT, Mug.GOOF][int(clock / 0.13) % 3]
