extends Node
## 4. Kat önizleme çekicisi: iki parkuru baştan sona 640x360 ekran ekran teslim/ klasörüne PNG kaydeder ve çıkar.
## Kullanım: Godot --path . res://tools/w3_kat4_onizleme.tscn [-- <çıkış_klasörü>]

const STUDIO := preload("res://tools/w3_kat4_prova.gd")
const VIEW_SIZE := Vector2i(640, 360)

var _view: SubViewport
var _cam: Camera2D
var _game: STUDIO
var _backdrop: _TrackBackdrop
var _out_dir: String = ""
var _saved: int = 0
var _started: int = 0


func _ready() -> void:
	_started = Time.get_ticks_msec()
	var args: PackedStringArray = OS.get_cmdline_user_args()
	_out_dir = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://teslim")
	DirAccess.make_dir_recursive_absolute(_out_dir)

	_view = SubViewport.new()
	_view.size = VIEW_SIZE
	_view.transparent_bg = false
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(_view)

	_game = STUDIO.new()
	_view.add_child(_game)
	_game.set_process(false)
	_game.audio.quiet = true
	_game.quiet = false
	if _game.player._lamp != null:
		_game.player._lamp.enabled = false

	_cam = Camera2D.new()
	_cam.anchor_mode = Camera2D.ANCHOR_MODE_DRAG_CENTER
	_view.add_child(_cam)
	_cam.make_current()

	_backdrop = _TrackBackdrop.new()
	_backdrop.z_index = 4
	_backdrop.material = W3Art.bright()
	_view.add_child(_backdrop)

	for at: int in [6, 7]:
		await _shoot_track(at)

	var elapsed: float = (Time.get_ticks_msec() - _started) / 1000.0
	print("Kat 4 önizleme tamamlandı: %d PNG, %.2f sn -> %s" % [_saved, elapsed, _out_dir])
	get_tree().quit(0)


func _shoot_track(at: int) -> void:
	var track: W3TrackKat4 = _game.start(at)
	track.z_index = 9
	track.material = W3Art.bright()
	track.begin()
	track.clock = 0.35
	track.fight_clock = 1.25
	track._move_all()
	track.sync_pieces()
	if at == 6:
		track.hand.assign(["roket", "dondur"])
		if track.rails.size() > 0:
			track.rails[0].fill = 0.48
	else:
		track.hand.assign(["zipla", "dondur"])
	_backdrop.track = track
	_backdrop.game = _game

	var far_a: float = float(track.info.far)
	var cols: Array[float] = []
	var cur_a: float = 200.0
	while cur_a + 320.0 < far_a - 40.0:
		cols.append(cur_a)
		cur_a += 540.0
	var tail_a: float = maxf(200.0, far_a - 280.0)
	if cols.is_empty() or tail_a - cols[cols.size() - 1] > 120.0:
		cols.append(tail_a)
	else:
		cols[cols.size() - 1] = tail_a

	var pit_v: float = float(track.info.pit)
	var top_v: float = float(track.info.top)
	var rows: Array[Array] = [
		["alt", pit_v + 175.0],
		["ust", top_v - 165.0],
	]

	var me: W3PlayerKat4 = _game.player as W3PlayerKat4
	for row: Array in rows:
		var row_name: String = str(row[0])
		var v_center: float = float(row[1])
		for col_idx in cols.size():
			var a_center: float = cols[col_idx]
			# İlk alt karede yerde (1. DEĞİŞ), ikinci üst karede havada (1. SİL) Disket'i göster.
			if row_name == "alt" and col_idx == 0:
				me.position = track.spot(418.0 if at == 6 else 476.0, 68.0 if at == 6 else 18.0)
				me.grounded = true
				me.face = track.side
				me.vel = Vector2.ZERO
			elif row_name == "ust" and col_idx == 1:
				me.position = track.spot(626.0 if at == 6 else 560.0, 316.0 if at == 6 else 388.0)
				me.grounded = false
				me.face = -track.side
				me.vel = Vector2(-float(track.side) * 140.0, -40.0)
			else:
				me.position = track.spot(-340.0, 0.0)
				me.grounded = true
				me.vel = Vector2.ZERO
			me._dress(1.0 / 60.0)
			me.queue_redraw()

			var center: Vector2 = track.spot(a_center, v_center).round()
			_cam.position = center
			_game.view = Rect2(center - Vector2(320.0, 180.0), Vector2(640.0, 360.0))
			_backdrop.queue_redraw()
			track.queue_redraw()

			for _frame in 3:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw

			var img: Image = _view.get_texture().get_image()
			if img != null and not img.is_empty():
				var file_name: String = "kat4_%d_%s_%d.png" % [at, row_name, col_idx]
				var full_path: String = _out_dir.path_join(file_name)
				var err: Error = img.save_png(full_path)
				if err == OK:
					_saved += 1
					print("Kaydedildi: %s" % file_name)
				else:
					push_error("PNG kaydedilemedi (%d): %s" % [err, full_path])


class _TrackBackdrop extends Node2D:
	const B_FONT := preload("res://assets/fonts/sloppy_kalin.ttf")
	const T_FONT := preload("res://assets/fonts/sloppy.ttf")
	const NAMES: Array[String] = ["guncelle.tmp", "kurulum.log", "sistem32", "yedek_son", "gorev.exe", "kilit.sys", "hata.dmp", "tampon"]

	var game: W3Game
	var track: W3TrackKat4

	func _draw() -> void:
		if game == null or track == null:
			return
		var near: Rect2 = game.view.grow(96.0)
		var area: Rect2 = track.area
		var tint: Color = track.room.data.coin_tint
		# Koyu CRT arka plan ve hafif uzak pencere siluetleri (yalnız RetroUI renkleri).
		draw_rect(near.grow(40.0), RetroUI.BG_CRT)
		draw_rect(area, RetroUI.BG_CRT)
		var band_h: float = area.size.y / 6.0
		for b in 6:
			var tone: Color = RetroUI.BG_CRT.lerp(RetroUI.HEADER_DARK, 0.08 * float(b))
			draw_rect(Rect2(area.position.x, area.position.y + band_h * float(b), area.size.x, band_h + 1.0), tone)
		# Uzak pencere süsleri.
		var bg_x: float = area.position.x + 24.0
		var idx: int = 0
		while bg_x < area.end.x - 40.0:
			var roll: int = absi(hash(idx * 97 + track.index * 53))
			var rw: float = float(84 + roll % 72)
			var rh: float = float(58 + (roll / 7) % 64)
			var ry: float = area.position.y + 24.0 + float((roll / 17) % maxi(30, int(area.size.y - rh - 52.0)))
			var rbox := Rect2(bg_x, ry, rw, rh)
			if rbox.intersects(near):
				draw_rect(rbox, Color(RetroUI.HEADER_DARK, 0.55))
				draw_rect(Rect2(rbox.position, Vector2(rw, 8.0)), Color(RetroUI.CHIP, 0.45))
			bg_x += 170.0
			idx += 1

		# Parkur pencere çerçevesi ve alt mavi ekran çukuru.
		var top_bar := Rect2(area.position - Vector2(8.0, 12.0), Vector2(area.size.x + 16.0, 12.0))
		var bot_bar := Rect2(area.position.x - 8.0, area.end.y, area.size.x + 16.0, 8.0)
		var far_bar: Rect2 = track.slab(float(track.info.far), float(track.info.top), 8.0, float(track.info.top) - float(track.info.pit))
		for bar: Rect2 in [top_bar, bot_bar, far_bar]:
			if bar.intersects(near):
				draw_rect(bar.grow(1.0), RetroUI.INK_BLACK)
				draw_rect(bar, RetroUI.CHIP)
		draw_rect(Rect2(top_bar.position, Vector2(top_bar.size.x, 2.0)), tint)
		var pit := Rect2(area.position.x, area.end.y - 10.0, area.size.x, 10.0)
		if pit.intersects(near):
			draw_rect(pit, RetroUI.PEN_BLUE)
			var px: float = area.position.x + 14.0
			while px < area.end.x - 20.0:
				if px + 110.0 >= near.position.x and px <= near.end.x:
					draw_string(T_FONT, Vector2(px, area.end.y - 2.0), ":(  BURAYA DÜŞME", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.GRID_BLUE)
				px += 130.0

		# Durağan parçalar: bloklar, raflar, tabelalar.
		var blk_i: int = 0
		for part: Array in track.info.parts:
			var kind: String = str(part[0])
			if kind == "blok":
				var box: Rect2 = track.slab(float(part[1]), float(part[2]), float(part[3]), float(part[4]))
				if box.intersects(near):
					_draw_block(box, "baslangic" if blk_i == 0 else NAMES[(blk_i * 3 + track.index) % NAMES.size()], tint)
				blk_i += 1
			elif kind == "raf":
				var plank: Rect2 = track.slab(float(part[1]), float(part[2]), float(part[3]), 6.0)
				if plank.intersects(near):
					draw_rect(plank.grow(1.5), RetroUI.INK_BLACK)
					draw_rect(plank, RetroUI.WOOD)
					draw_rect(Rect2(plank.position, Vector2(plank.size.x, 2.5)), RetroUI.STICKER)
			elif kind == "yazi":
				var at_sign: Vector2 = track.spot(float(part[1]), float(part[2]))
				if near.grow(90.0).has_point(at_sign):
					_draw_sign(at_sign, W3Lines.fill(str(part[3])), tint)

		# Başlangıç kapısı.
		var start_foot: Vector2 = track.spot(4.0, 0.0)
		if near.grow(70.0).has_point(start_foot):
			for dx: float in [-26.0, 26.0]:
				draw_rect(Rect2(start_foot + Vector2(dx - 2.0, -66.0), Vector2(4.0, 66.0)), RetroUI.INK_BLACK)
				draw_rect(Rect2(start_foot + Vector2(dx - 1.0, -65.0), Vector2(2.0, 65.0)), RetroUI.TEXT_LIGHT)
			var ban := Rect2(start_foot + Vector2(-30.0, -75.0), Vector2(60.0, 17.0))
			draw_rect(ban.grow(1.5), RetroUI.INK_BLACK)
			draw_rect(ban, RetroUI.ACCENT_GREEN)
			draw_rect(Rect2(ban.position, Vector2(60.0, 2.5)), RetroUI.STICKER)
			_word(start_foot + Vector2(0.0, -62.0), "BAŞLA", 10, RetroUI.INK_BLACK, false)

		# W3Track hareketlileri: bant, don, yay, cember, x, pres, ates.
		for item: Dictionary in track.movers:
			var mkind: String = str(item.kind)
			var mbox: Rect2 = item.get("box", Rect2())
			if item.has("at"):
				mbox = Rect2(item.at as Vector2, Vector2.ZERO).grow(24.0)
			if not mbox.grow(24.0).intersects(near):
				continue
			match mkind:
				"bant":
					_draw_belt(item)
				"don":
					_draw_don(item)
				"yay":
					_draw_spring(item)
				"cember":
					_draw_spinner(item)
				"x":
					_draw_crosses(mbox)
				"pres":
					_draw_press(item)
				"ates":
					_draw_fire(mbox)

		# Paralar, kayıt noktaları, bitiş, altın.
		for bit: Dictionary in track.bits:
			var bat: Vector2 = bit.at
			if not bool(bit.taken) and near.has_point(bat):
				W3Art.stamp(self, track.room.data.coin_sheet, 0, bat, W3Art.PX)
		for stop_at: Vector2 in track.stops:
			if near.grow(40.0).has_point(stop_at):
				_draw_stop(stop_at)
		if near.grow(70.0).has_point(track.goal):
			_draw_goal(track.goal)
		if track.gold != Vector2.INF and near.grow(30.0).has_point(track.gold):
			_draw_gold(track.gold)

	func _draw_block(box: Rect2, title: String, tint: Color) -> void:
		draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
		draw_rect(box, RetroUI.HEADER_DARK)
		var bar_h: float = minf(12.0, box.size.y)
		draw_rect(Rect2(box.position, Vector2(box.size.x, bar_h)), RetroUI.HEADER_DARK.lerp(tint, 0.38))
		draw_rect(Rect2(box.position, Vector2(box.size.x, 3.0)), RetroUI.STICKER)
		if box.size.x > 58.0 and bar_h >= 10.0:
			draw_string(T_FONT, box.position + Vector2(5.0, 10.5), title, HORIZONTAL_ALIGNMENT_LEFT, box.size.x - 18.0, 8, RetroUI.INK_BLACK)
			draw_rect(Rect2(box.position + Vector2(box.size.x - 9.0, 4.0), Vector2(5.0, 5.0)), RetroUI.PANEL_BIOS)

	func _draw_sign(at: Vector2, words: String, tint: Color) -> void:
		var wide: float = B_FONT.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 12.0
		var box := Rect2((at - Vector2(wide * 0.5, 8.0)).round(), Vector2(wide, 15.0))
		draw_rect(box.grow(1.0), RetroUI.INK_BLACK)
		draw_rect(box, RetroUI.HEADER_DARK)
		draw_rect(Rect2(box.position, Vector2(wide, 1.5)), tint)
		draw_string(B_FONT, box.position + Vector2(6.0, 11.0), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, RetroUI.TEXT_LIGHT)

	func _draw_belt(item: Dictionary) -> void:
		var box: Rect2 = item.box
		draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
		draw_rect(box, RetroUI.CHIP)
		draw_rect(Rect2(box.position, Vector2(box.size.x, 2.5)), RetroUI.STICKER)
		var way: float = signf(float(item.speed))
		var count: int = maxi(2, int(box.size.x / 16.0))
		for i in count:
			var x: float = box.position.x + 8.0 + float(i) * (box.size.x - 16.0) / float(maxi(1, count - 1))
			draw_colored_polygon(PackedVector2Array([
				Vector2(x + way * 4.0, box.position.y + 7.0),
				Vector2(x - way * 2.0, box.position.y + 4.0),
				Vector2(x - way * 2.0, box.position.y + 10.0),
			]), RetroUI.ACCENT_AMBER)

	func _draw_don(item: Dictionary) -> void:
		var raw: Rect2 = item.box
		var box := Rect2(raw.position, Vector2(raw.size.x, 14.0))
		draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
		draw_rect(box, RetroUI.PANEL_BEIGE)
		draw_rect(Rect2(box.position, Vector2(box.size.x, 6.0)), RetroUI.PENCIL)
		draw_rect(Rect2(box.position, Vector2(box.size.x, 2.5)), RetroUI.STICKER)

	func _draw_spring(item: Dictionary) -> void:
		var box: Rect2 = item.box
		draw_rect(Rect2(box.position + Vector2(9.0, 2.0), Vector2(8.0, 5.0)), RetroUI.INK_BLACK)
		var top := Rect2(box.position + Vector2(0.0, -2.0), Vector2(box.size.x, 6.0))
		draw_rect(top.grow(1.0), RetroUI.INK_BLACK)
		draw_rect(top, RetroUI.ACCENT_AMBER)
		draw_rect(Rect2(top.position, Vector2(top.size.x, 2.0)), RetroUI.STICKER)
		var tip: Vector2 = box.get_center() - Vector2(0.0, 20.0)
		draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(6.0, 6.0), tip + Vector2(-6.0, 6.0)]), RetroUI.ACCENT_AMBER)

	func _draw_spinner(item: Dictionary) -> void:
		var at: Vector2 = item.at
		var r: float = float(item.r)
		var home: Vector2 = item.home
		var way: Vector2 = item.way
		for i in 7:
			draw_rect(Rect2(home + way * (float(i) / 6.0) - Vector2.ONE, Vector2(2.0, 2.0)), Color(RetroUI.ACCENT_RED, 0.38))
		draw_circle(at, r + 2.5, RetroUI.INK_BLACK)
		draw_circle(at, r, RetroUI.ACCENT_RED)
		draw_circle(at, maxf(2.0, r - 4.0), RetroUI.INK_BLACK)
		for k in 6:
			var ang: float = float(k) * TAU / 6.0
			draw_circle(at + Vector2(cos(ang), sin(ang)) * (r - 2.2), 1.5, RetroUI.STICKER)

	func _draw_crosses(box: Rect2) -> void:
		var count: int = maxi(1, int(box.size.x / 11.0))
		var wide: float = box.size.x / float(count)
		for i in count:
			var cell := Rect2(box.position + Vector2(float(i) * wide, 0.0), Vector2(wide - 1.0, box.size.y))
			draw_rect(cell.grow(1.0), RetroUI.INK_BLACK)
			draw_rect(cell, RetroUI.ACCENT_RED)
			var mid: Vector2 = cell.get_center()
			draw_line(mid - Vector2(2.5, 2.5), mid + Vector2(2.5, 2.5), RetroUI.STICKER, 1.6)
			draw_line(mid - Vector2(2.5, -2.5), mid + Vector2(2.5, -2.5), RetroUI.STICKER, 1.6)

	func _draw_press(item: Dictionary) -> void:
		var box: Rect2 = item.box
		var shaft := Rect2(box.position + Vector2(box.size.x * 0.5 - 6.0, 0.0), Vector2(12.0, box.size.y))
		draw_rect(shaft.grow(1.0), RetroUI.INK_BLACK)
		draw_rect(shaft, RetroUI.PENCIL)
		var head := Rect2(box.position.x, box.end.y - 20.0, box.size.x, 20.0)
		draw_rect(head.grow(1.5), RetroUI.INK_BLACK)
		draw_rect(head, RetroUI.ACCENT_RED)
		draw_rect(Rect2(head.position.x, head.end.y - 6.0, head.size.x, 6.0), RetroUI.ACCENT_AMBER)
		_word(head.position + Vector2(head.size.x * 0.5, 11.0), ".ZIP", 8, RetroUI.STICKER, true)
		var home: Rect2 = item.home
		var floor_y: float = home.position.y + float(item.drop) + 20.0
		draw_rect(Rect2(box.position.x, floor_y - 2.0, box.size.x, 2.0), Color(RetroUI.ACCENT_RED, 0.55))

	func _draw_fire(box: Rect2) -> void:
		draw_rect(box.grow(2.0), Color(RetroUI.ACCENT_RED, 0.25))
		draw_rect(box.grow(1.0), RetroUI.INK_BLACK)
		draw_rect(box, RetroUI.PEN_RED)
		var cols: int = maxi(3, int(box.size.x / 10.0))
		for i in cols:
			var fx: float = box.position.x + box.size.x * (float(i) + 0.5) / float(cols)
			var w: float = maxf(4.0, box.size.x / float(cols) * 0.65)
			var flame_h: float = box.size.y * (0.86 if i % 2 == 0 else 0.72)
			draw_colored_polygon(PackedVector2Array([
				Vector2(fx - w, box.end.y),
				Vector2(fx, box.end.y - flame_h),
				Vector2(fx + w, box.end.y),
			]), RetroUI.ACCENT_RED if i % 2 == 0 else RetroUI.ACCENT_AMBER)
		_word(box.get_center() + Vector2(0.0, 3.0), "ROKET!" if box.size.x >= 72.0 else "FIREWALL", 8, RetroUI.STICKER, true)

	func _draw_stop(at: Vector2) -> void:
		draw_rect(Rect2(at + Vector2(-2.0, -34.0), Vector2(4.0, 34.0)), RetroUI.INK_BLACK)
		draw_rect(Rect2(at + Vector2(-1.0, -33.0), Vector2(2.0, 33.0)), RetroUI.TEXT_LIGHT)
		var disk := Rect2(at + Vector2(2.0, -34.0), Vector2(16.0, 15.0))
		draw_rect(disk.grow(1.0), RetroUI.INK_BLACK)
		draw_rect(disk, RetroUI.ACCENT_GREEN)
		draw_rect(Rect2(disk.position + Vector2(4.0, 0.0), Vector2(8.0, 5.0)), RetroUI.TEXT_LIGHT)
		draw_rect(Rect2(disk.position + Vector2(3.0, 8.0), Vector2(10.0, 7.0)), RetroUI.STICKER)

	func _draw_goal(foot: Vector2) -> void:
		for dx: float in [-24.0, 24.0]:
			draw_rect(Rect2(foot + Vector2(dx - 2.0, -62.0), Vector2(4.0, 62.0)), RetroUI.INK_BLACK)
			draw_rect(Rect2(foot + Vector2(dx - 1.0, -61.0), Vector2(2.0, 61.0)), RetroUI.TEXT_LIGHT)
		for row in 2:
			for i in 9:
				draw_rect(Rect2(foot + Vector2(-27.0 + float(i) * 6.0, -62.0 + float(row) * 6.0), Vector2(6.0, 6.0)), RetroUI.STICKER if (row + i) % 2 == 0 else RetroUI.INK_BLACK)
		_word(foot + Vector2(0.0, -68.0), "BİTİR", 10, RetroUI.ACCENT_GREEN, true)

	func _draw_gold(at: Vector2) -> void:
		for i in 8:
			var ang: float = float(i) * TAU / 8.0
			var dir := Vector2(cos(ang), sin(ang))
			draw_line(at + dir * 11.0, at + dir * 17.0, RetroUI.ACCENT_AMBER, 1.5)
		var box := Rect2(at - Vector2(8.0, 8.0), Vector2(16.0, 16.0))
		draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
		draw_rect(box, RetroUI.ACCENT_AMBER)
		draw_rect(Rect2(box.position, Vector2(16.0, 2.5)), RetroUI.STICKER)
		draw_line(at + Vector2(-4.0, 4.0), at + Vector2(3.0, -3.0), RetroUI.INK_BLACK, 2.0)

	func _word(at: Vector2, words: String, size: int, tint: Color, outline: bool) -> void:
		var wide: float = B_FONT.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var spot_pos: Vector2 = (at - Vector2(wide * 0.5, 0.0)).round()
		if outline:
			draw_string_outline(B_FONT, spot_pos, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 3, RetroUI.INK_BLACK)
		draw_string(B_FONT, spot_pos, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)
