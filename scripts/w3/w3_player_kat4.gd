class_name W3PlayerKat4
extends W3PlayerKat3
## 4. Kat "Program Dosyaları" oyuncu uzantısı.
## W3PlayerKat3'ün tavan tutunması (cirt) ve cetvel süzülmesini korur; üstüne:
##   - Havada öndeki .dll kartını silme, yerde iki kartın sırasını değiştirme ([S]/[Aşağı], [X] ya da [Del] / delete_pressed)
##   - ROKET.DLL yatay fırlatma
##   - Güncelleme Bandı ray kayması
##   - 6. parkur ödülü KAYDIRMA (atılırken zıplayıp hızı koruma)
##   - 7. parkur ödülü GÖREV YÖNETİCİSİ (duvardan zıplama / tavan tutunması atılmayı yeniler)

const TRACKS4 := preload("res://scripts/w3/w3_tracks_kat4.gd")
const BOLD4 := preload("res://assets/fonts/sloppy_kalin.ttf")

var delete_pressed: bool = false
var rocket: float = 0.0
var rocket_way: float = 1.0
var scroll_boost: float = 0.0
var scroll_way: float = 1.0
var _down_was: bool = false
var _del_key_was: bool = false


func arrive(at: Vector2) -> void:
	rocket = 0.0
	scroll_boost = 0.0
	delete_pressed = false
	_down_was = false
	_del_key_was = false
	super.arrive(at)


func is_dashing() -> bool:
	return super.is_dashing() or rocket > 0.0


func _earned(id: String) -> bool:
	var giver: int = W3Tracks.giver(id)
	if giver < 0:
		giver = TRACKS4.giver(id)
	return giver >= 0 and giver < game.progress.laps.size() and game.progress.laps[giver] > 0


func start_rocket() -> void:
	rocket = W3TrackKat4.ROCKET_TIME
	rocket_way = signf(move) if absf(move) > 0.1 else float(face)
	face = int(rocket_way)
	_dash = 0.0
	ruler = 0.0
	climbing = false
	grounded = false
	safe = maxf(safe, W3TrackKat4.ROCKET_TIME + 0.12)
	_spare = spares()
	_dash_rest = 0.0
	_coyote = 0.0
	_buffer = 0.0
	_stretch = Vector2(1.4, 0.72)


## Ray üstündeyken W3TrackKat4 tarafından çağrılır.
func move_on_rail(delta: float) -> void:
	_vertical = INF
	super._shift(delta)


func tick(delta: float) -> void:
	var down_now: bool = climb > 0.5
	if down_now and not _down_was:
		delete_pressed = true
	_down_was = down_now
	if not game.quiet:
		var del_now: bool = Input.is_physical_key_pressed(KEY_DELETE)
		if del_now and not _del_key_was:
			delete_pressed = true
		_del_key_was = del_now
	if delete_pressed and stun <= 0.0:
		var lane4 := game.lane as W3TrackKat4
		if lane4 != null:
			if grounded:
				lane4.swap_dll()
			elif not lane4.delete_dll(self) and lane4.rail >= 0:
				lane4.leave_rail(self, false, delta)
	super.tick(delta)
	delete_pressed = false


func _start_dash() -> void:
	var lane4 := game.lane as W3TrackKat4
	if lane4 != null and lane4.rail >= 0:
		lane4.rail = -1
		lane4.rail_cool = 0.16
	rocket = 0.0
	_buffer = 0.0
	super._start_dash()


func _tick_dash(delta: float) -> void:
	if (jump_pressed or _buffer > 0.0) and _earned("kaydir") and (grounded or _coyote > 0.0 or _spare > 0):
		if not grounded and _coyote <= 0.0:
			_spare -= 1
		_dash = 0.0
		vel = Vector2(_dash_way * 292.0, -JUMP * 0.96)
		scroll_boost = 0.34
		scroll_way = _dash_way
		_buffer = 0.0
		_coyote = 0.0
		grounded = false
		_boost = true
		_stretch = Vector2(1.22, 0.82)
		game.audio.play("kaydir")
		game.fx.ring(position, RetroUI.ACCENT_AMBER, 22.0, 0.22)
		_vertical = INF
		super._shift(delta)
		return
	super._tick_dash(delta)


func _tick_run(delta: float) -> void:
	if rocket > 0.0:
		rocket = maxf(0.0, rocket - delta)
		vel = Vector2(rocket_way * W3TrackKat4.ROCKET_SPEED, 0.0)
		_vertical = 0.0
		var before_x: float = position.x
		super._shift(delta)
		_vertical = INF
		if absf(position.x - before_x) < 0.2:
			rocket = 0.0
		if not game.quiet:
			_trail.append({"at": position, "frame": _body.frame, "face": face, "life": 0.24})
		if rocket <= 0.0:
			vel.x = rocket_way * RUN * swift()
			scroll_boost = 0.18
			scroll_way = rocket_way
			_spare = spares()
			_dash_rest = 0.0
			if jump_held and not grounded and _earned("cetvel"):
				ruler = RULER_TIME
		return
	if scroll_boost > 0.0:
		scroll_boost = maxf(0.0, scroll_boost - delta)
		if grounded or (absf(move) > 0.1 and signf(move) != scroll_way):
			scroll_boost = 0.0
	var lane4 := game.lane as W3TrackKat4
	if lane4 != null and lane4.ride(self, delta):
		return
	super._tick_run(delta)


func _leap_wall() -> void:
	super._leap_wall()
	if _earned("gorev"):
		_renew_dash()
		_spare = spares()
		safe = maxf(safe, 0.22)


func ceiling_speed(delta: float) -> float:
	var result: float = super.ceiling_speed(delta)
	if is_finite(result) and _earned("gorev") and absf(result) < 8.0:
		_renew_dash()
	return result


# GÖREV YÖNETİCİSİ: atılma beklemedeyse hemen yenilenir ve duyurulur.
func _renew_dash() -> void:
	if _dash_rest > 0.0:
		game.audio.play("gorev")
	_dash_rest = 0.0


func _shift(delta: float) -> void:
	if scroll_boost > 0.0 and move * scroll_way >= 0.0 and absf(vel.x) < 280.0:
		vel.x = scroll_way * maxf(absf(vel.x), 245.0)
	super._shift(delta)


func _draw() -> void:
	super._draw()
	if game == null or game.quiet:
		return
	var lane4 := game.lane as W3TrackKat4
	if lane4 == null or lane4.cards().is_empty() or not lane4.running:
		return
	var held := lane4.cards()
	# Elde tutulan en çok 2 .dll kartı Disket'in arkasında yüzer.
	# Öndeki kart (0) iri, beyaz çıkartma kenarlı, biçim simgeli ve okla işaretlidir; arkadaki (1) küçük ve sönüktür.
	var back_dir: float = -float(face)
	for i in range(held.size() - 1, -1, -1):
		var kind: String = held[i]
		var meta: Dictionary = TRACKS4.DLLS[kind]
		var tint: Color = meta.tint
		var front: bool = i == 0
		if not front:
			var bsize := Vector2(22.0, 12.0)
			var boff := Vector2(back_dir * 31.0, -56.0 - 13.0 * (i - 1) + 1.0 * sin(_age * 3.5 + 1.2))
			var bbox := Rect2(boff - bsize * 0.5, bsize)
			var muted: Color = tint.lerp(RetroUI.HEADER_DARK, 0.45)
			draw_rect(bbox.grow(1.0), Color(RetroUI.INK_BLACK, 0.82))
			draw_rect(bbox, Color(muted, 0.85))
			draw_rect(Rect2(bbox.position, Vector2(bsize.x, 1.5)), Color(RetroUI.PENCIL, 0.75))
			var btag: String = str(meta.tag)
			var bw: float = BOLD4.get_string_size(btag, HORIZONTAL_ALIGNMENT_LEFT, -1, 6).x
			draw_string(BOLD4, (bbox.get_center() + Vector2(-bw * 0.5, 2.5)).round(), btag, HORIZONTAL_ALIGNMENT_LEFT, -1, 6, Color(RetroUI.TEXT_LIGHT, 0.82))
			continue
		var fsize := Vector2(34.0, 18.0)
		var foff := Vector2(back_dir * 18.0, -45.0 + 1.6 * sin(_age * 4.5))
		var fbox := Rect2(foff - fsize * 0.5, fsize)
		draw_rect(fbox.grow(2.5), RetroUI.INK_BLACK)
		draw_rect(fbox.grow(1.2), RetroUI.STICKER)
		draw_rect(fbox, tint)
		draw_rect(Rect2(fbox.position, Vector2(fsize.x, 2.5)), RetroUI.BEVEL_LIGHT)
		draw_rect(Rect2(fbox.position + Vector2(0.0, fsize.y - 2.0), Vector2(fsize.x, 2.0)), tint.lerp(RetroUI.INK_BLACK, 0.35))
		_draw_card_shape(kind, fbox.position + Vector2(7.0, fsize.y * 0.5))
		var tag: String = str(meta.tag)
		draw_string(BOLD4, (fbox.position + Vector2(14.0, 13.0)).round(), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, RetroUI.INK_BLACK)
		# Sıradaki kartı gösteren üst ok ve kısa eylem etiketi.
		var ptr := Vector2(fbox.get_center().x, fbox.position.y - 3.0)
		draw_colored_polygon(PackedVector2Array([ptr + Vector2(0.0, 2.0), ptr + Vector2(-4.5, -3.5), ptr + Vector2(4.5, -3.5)]), RetroUI.INK_BLACK)
		draw_colored_polygon(PackedVector2Array([ptr + Vector2(0.0, 0.5), ptr + Vector2(-3.0, -2.5), ptr + Vector2(3.0, -2.5)]), RetroUI.STICKER)
		var badge: String = "1. SİL" if not grounded else ("1. DEĞİŞ" if lane4.hand.size() >= 2 else "1.")
		var badge_tint: Color = RetroUI.STICKER if not grounded else RetroUI.ACCENT_AMBER
		var hw: float = BOLD4.get_string_size(badge, HORIZONTAL_ALIGNMENT_LEFT, -1, 7).x
		var hpos := Vector2(fbox.get_center().x - hw * 0.5, fbox.position.y - 6.0).round()
		draw_string_outline(BOLD4, hpos, badge, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, 2, RetroUI.INK_BLACK)
		draw_string(BOLD4, hpos, badge, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, badge_tint)
		if lane4.swap_flash > 0.0:
			var pulse: float = lane4.swap_flash / 0.22
			draw_arc(fbox.get_center(), 15.0 + 8.0 * (1.0 - pulse), 0.0, TAU, 16, Color(RetroUI.STICKER, pulse), 1.8)


func _draw_card_shape(kind: String, at: Vector2) -> void:
	match kind:
		"roket":
			var dir: float = float(face)
			var pts := PackedVector2Array([
				at + Vector2(dir * 4.5, 0.0),
				at + Vector2(-dir * 3.5, -4.0),
				at + Vector2(-dir * 3.5, 4.0),
			])
			draw_colored_polygon(pts, RetroUI.INK_BLACK)
		"dev":
			draw_string(BOLD4, at + Vector2(-5.0, 5.0), "A", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, RetroUI.INK_BLACK)
		"zipla":
			var head := PackedVector2Array([
				at + Vector2(0.0, -5.0),
				at + Vector2(4.5, 0.5),
				at + Vector2(-4.5, 0.5),
			])
			draw_colored_polygon(head, RetroUI.INK_BLACK)
			draw_rect(Rect2(at + Vector2(-1.8, 0.0), Vector2(3.6, 4.5)), RetroUI.INK_BLACK)
		_:
			var hex := PackedVector2Array()
			for k in 6:
				var ang: float = float(k) * TAU / 6.0
				hex.append(at + Vector2(cos(ang) * 4.5, sin(ang) * 4.5))
			draw_colored_polygon(hex, RetroUI.INK_BLACK)
			draw_rect(Rect2(at + Vector2(-2.0, -2.2), Vector2(1.4, 4.4)), RetroUI.STICKER)
			draw_rect(Rect2(at + Vector2(0.6, -2.2), Vector2(1.4, 4.4)), RetroUI.STICKER)
