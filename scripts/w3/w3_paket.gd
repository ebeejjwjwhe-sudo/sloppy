class_name W3Paket
extends W3Prey
## Bantta kapıya yürüyen numaralı güncelleme. Sırası gelen paket parlar. Beta üç kat eder, zinciri iki uzatır.

const FONT := preload("res://assets/fonts/sloppy_kalin.ttf")

## KAVGA: ağza bu kadar yakın yeni doğan, sırası gelmiş olsa da ikiziyle kapışır.
const GATE := 70.0

var number := 0
## Kaç kez ertelendi.
var bounces := 0
var _back := 0.0


func _born() -> void:
	number = belt().next_number() if belt() != null else 1


## Sırası gelen paket yoldayken kavgaya girmez.
func can_fight() -> bool:
	return belt() != null and _back <= 0.0 and (number != belt().front() or absf(position.x - room.data.inward(room.data.area.size.x - 26.0)) < GATE)


## Kazanan küçük numarayı alır, zincir şaşmaz.
func _won(loser: W3Prey) -> void:
	number = mini(number, (loser as W3Paket).number)


func belt() -> W3Bant:
	return room as W3Bant


func deed() -> float:
	return belt().bonus() if belt() != null else 1.0


## 15 dakika ertelendi: bant boyunca geri uçar.
func delay() -> void:
	_back = 1.1
	vel.y = -190.0


func _think(delta: float) -> void:
	_back -= delta
	var way := -float(room.data.side())
	var goal := (belt().pace() if belt() != null else 34.0) * way
	if kind == "beta_paket":
		goal *= 1.25 + 0.5 * sin(age * 5.0)
	if _back > 0.0:
		goal = -way * 130.0
	vel.x = move_toward(vel.x, goal, 420.0 * delta)
	if grow > 0.5:
		_bump(0.6 + grow)
	_walk(delta)
	if absf(vel.x) > 4.0:
		face = 1 if vel.x > 0.0 else -1
	W3Art.show_frame(body, 6 if _flash > 0.0 or _squash > 0.5 else int(age * 8.0) % 6)
	if belt() != null and _back <= 0.0 and way * (position.x - room.data.inward(W3Bant.EXIT)) >= 0.0:
		belt().arrived(self)


func die(way: Vector2) -> void:
	if not gone and belt() != null:
		belt().cut(self)
		game.audio.play("carpi", 1.0 + 0.03 * mini(belt().chain, 15), 60, -6.0)
	super(way)


func _draw() -> void:
	super()
	var first := belt() != null and number == belt().front()
	var at := Vector2(0, -extent().y - 11.0)
	var word := ("v%d-FINAL" if wins > 0 else "v%d") % number
	var wide := FONT.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 6.0
	draw_rect(Rect2(at - Vector2(wide * 0.5 + 1.0, 9), Vector2(wide + 2.0, 13)), RetroUI.INK_BLACK)
	draw_rect(Rect2(at - Vector2(wide * 0.5, 8), Vector2(wide, 11)), RetroUI.ACCENT_AMBER if first else RetroUI.HEADER_DARK)
	draw_string(FONT, at + Vector2(-wide * 0.5, 1), word, HORIZONTAL_ALIGNMENT_CENTER, wide, 9, RetroUI.INK_BLACK if first else RetroUI.STICKER)
