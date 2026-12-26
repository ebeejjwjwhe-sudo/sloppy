extends "res://scripts/bittekin_tour.gd"
## Halis'in elle göstererek anlatması: kutu, ok ve karartma Bittekin'in rehberidir (bittekin_tour.gd), kılık, ses ve laf Halis'indir.
## Bariyerdeki oyun (td_lesson.gd) ve defter turu (td_tour.gd) bundan türer. Pencere açan kasa ve albüm işleri burada yoktur.

const Talk := preload("res://scripts/td/td_lines.gd")

var game: TdGame


func _ready() -> void:
	super()
	RetroUI.set_title(_bar, "HALİS NASYON  /  SÜRÜM 0.1")


func attach(_scene: Node) -> void:
	pass


func _clean() -> void:
	_waiting = ""


func _useless(_act_id: String) -> bool:
	return false


func _voice(kind: String) -> void:
	AudioManager.play_halis(kind)


func _mug() -> int:
	return HalisArt.chatter(_mood, _clock) if _text.visible_characters >= 0 and _panel.visible else (HalisArt.Mug.LOCK if _mood == "l" else HalisArt.idle(_clock))


func _fill(text: String) -> String:
	return text.replace("{start}", SettingsManager.key_name(&"start"))


func _on_line() -> void:
	_next.text = "HAKLISIN HALİS" if _queue.is_empty() else ("DEVAM ET" if _mood == "l" else "TABİİ, DEVAM")
	super()


func _target(_id: String) -> Rect2:
	return Rect2()


# Yanlış yere basana.
func _scold() -> void:
	_text.text = Talk.MISSES[_nudge % Talk.MISSES.size()]
	_nudge += 1
	_text.visible_characters = 0
	_shown = 0.0
	_relapse = 0.35
	_voice("goof")
	RetroUI.pop_label(_panel, 1.05)


## Halka ve karartma hedefe yumuşak kayar.
func _follow(delta: float) -> void:
	_enter = minf(1.0, _enter + delta * 3.2)
	var pull := 1.0 - exp(-11.0 * delta)
	if not _goal.has_area():
		_spot = Rect2()
	elif not _spot.has_area():
		_spot = Rect2(_goal.get_center() - Vector2.ONE, Vector2.ONE * 2.0)
	else:
		_spot = Rect2(_spot.position.lerp(_goal.position, pull), _spot.size.lerp(_goal.size, pull))


func _paint() -> void:
	_paint_shade()
	if _spot.has_area():
		_paint_marker(_spot.grow(5.0))
	_paint_halis(Vector2(_x, _feet + 240.0 * pow(1.0 - _enter, 2.0)), 1.0)


## Diplomalı çubuğunun ucu hedefe bakar, arada dürter.
func _paint_halis(feet: Vector2, zoom: float, flip := false) -> void:
	var mirror := -1.0 if flip or _x > 320.0 else 1.0
	var swing := 0.16 * sin(_clock * 2.3)
	if _goal.has_area():
		var way := _goal.get_center() - (feet + (HalisArt.HAND - HalisArt.FEET) * Vector2(mirror, 1.0) * zoom)
		swing = clampf(atan2(way.x * mirror, -way.y), -0.5, 2.2) - HalisArt.LEAN + 0.1 * sin(_clock * 9.0) * maxf(0.0, sin(_clock * 2.0))
	var mug := _mug()
	var tilt := 0.03 * sin(_clock * 1.9)
	if _relapse > 0.0:
		mug = HalisArt.Mug.SHOUT
		tilt = 0.18 * sin(_relapse * 30.0) * _relapse * 2.0
	HalisArt.draw(_view, mug as HalisArt.Mug, feet, zoom, swing, tilt, _breath() * Vector2(mirror, 1.0))
