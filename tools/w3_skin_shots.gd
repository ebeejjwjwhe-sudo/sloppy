extends Node
## World 3 kostüm ve iz denetim tablosu. Kendi APPDATA kopyasında çalışır (yolu "sloppy_sim" içermeli).
## Kullanım: Godot --path . res://tools/w3_skin_shots.tscn [-- <klasör>]
## Çıktılar (teslim/): kostum_otlak.png, kostum_zip.png, izler.png, gardirop_kostum.png, gardirop_iz.png

const THIN := preload("res://assets/fonts/sloppy.ttf")
## 1.5x ölçek = W3Art.PX (2/3) ile tam 1:1 sprite ve oda pikseli.
const POSE_VIEW := Vector2i(186, 150)
const POSE_LOGIC := Vector2i(124, 100)
const TRAIL_VIEW := Vector2i(330, 135)
const TRAIL_LOGIC := Vector2i(220, 90)
const POSES: Array[String] = ["bekleme", "kosu", "ziplama", "kesme", "merdiven"]
const POSE_TITLES: Array[String] = ["BEKLEME", "KOŞU", "ZIPLAMA", "KESME", "MERDİVEN"]

var _view := SubViewport.new()
var _folder := ""
var _game: W3Game
var _checks := 0
var _fails := 0


func _ready() -> void:
	if not OS.get_environment("APPDATA").contains("sloppy_sim"):
		push_error("Bu araç yalnız deneme klasöründe çalışır.")
		get_tree().quit(1)
		return
	var started := Time.get_ticks_msec()
	var args := OS.get_cmdline_user_args()
	_folder = args[0] if not args.is_empty() else ProjectSettings.globalize_path("res://teslim")
	DirAccess.make_dir_recursive_absolute(_folder)
	_view.size = POSE_VIEW
	_view.size_2d_override = POSE_LOGIC
	_view.size_2d_override_stretch = true
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(_view)
	await _setup_game()
	# İki oda arkaplanı: aydınlık Kısayol Otlağı (sağa bakar) ve karanlık Zip Mağarası (sola bakar, _e ışıltısı + bıçak çevirme).
	await _shoot_costumes(0, 1, 260.0, "kostum_otlak.png", "KOSTÜMLER  /  KISAYOL OTLAĞI (aydınlık, sağa)")
	await _shoot_costumes(3, -1, 250.0, "kostum_zip.png", "KOSTÜMLER  /  ZİP MAĞARASI (karanlık, sola)")
	await _shoot_trails()
	await _shoot_wardrobe()
	var elapsed := (Time.get_ticks_msec() - started) / 1000.0
	print("TAMAM: %.2f sn  /  %d denetim, %d hata  /  %s" % [elapsed, _checks, _fails, _folder])
	if _game != null:
		_game.free()
		_game = null
	get_tree().quit(0 if _fails == 0 else 1)


func _setup_game() -> void:
	var packed := load("res://scenes/world3.tscn") as PackedScene
	_game = packed.instantiate() as W3Game
	var p := W3Progress.new()
	p.on_disk = false
	p.opened = 4
	p.seconds = 10.0
	for id: String in W3Lines.TALKS.keys() + W3Lines.LESSONS.keys():
		p.seen.append(id)
	for i in W3Progress.COINS:
		p.wallet[i] = 100.0
		p.earned[i] = 200.0
	_game.progress = p
	_view.add_child(_game)
	for _i in 4:
		await get_tree().process_frame
	_game.set_process(false)
	_game.held = true
	for child: Node in _game.get_children():
		if child is CanvasLayer:
			(child as CanvasLayer).visible = false
	for room: W3Room in _game.rooms:
		for item: W3Prey in room.prey.duplicate():
			room.lose(item)


func _check(label: String, ok: bool) -> void:
	_checks += 1
	if not ok:
		_fails += 1
		push_error("HATA: " + label)


func _enter_room(room_idx: int) -> W3Room:
	var room := _game.rooms[room_idx]
	_game.here = room
	_game.lane = null
	_game.stage._dark.color = room.data.ambient
	return room


func _aim(cam: Vector2) -> void:
	_game._camera.position = cam.round()
	_game.view = Rect2(cam - Vector2(320.0, 180.0), Vector2(640.0, 360.0))
	_game.stage._process(0.016)


func _snap() -> Image:
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return _view.get_texture().get_image()


# ---------------------------------------------------------------- kostüm tablosu

func _shoot_costumes(room_idx: int, face_dir: int, dist: float, filename: String, heading: String) -> void:
	_view.size = POSE_VIEW
	_view.size_2d_override = POSE_LOGIC
	var room := _enter_room(room_idx)
	var list: Array[W3Skins.Look] = [W3Skins.original]
	list.append_array(W3Skins.all)
	var rows: Array[Array] = []
	var grid: Array = []
	for idx in list.size():
		var look := list[idx]
		rows.append([look.title, "varsayılan" if look.id.is_empty() else look.id])
		var outfit := W3Skins.wear(_game.player, look.id, "")
		_check("wear(%s)" % look.id, outfit != null)
		var row_imgs: Array[Image] = []
		for p_idx in POSES.size():
			var pose_name := POSES[p_idx]
			var cam := _pose_player(room, dist, pose_name, face_dir, float((idx + p_idx) % W3Skins.PHASES) * W3Skins.PERIOD + 0.02)
			outfit.sync()
			_verify_outfit(look, pose_name)
			_game.fx.clear()
			_aim(cam)
			row_imgs.append(await _snap())
		grid.append(row_imgs)
	await _save_sheet(filename, heading, POSE_TITLES, rows, grid, POSE_VIEW, 156)


func _pose_player(room: W3Room, dist: float, pose_name: String, face_dir: int, phase_clock: float) -> Vector2:
	var me := _game.player
	var base := Vector2(room.data.inward(dist), room.data.floor_y())
	me.position = base
	me.face = face_dir
	me.vel = Vector2.ZERO
	me.grounded = true
	me.climbing = false
	me.wall = 0
	me.stun = 0.0
	me.safe = 0.0
	me._pose = 0.0
	me._land = 0.0
	me._dash = 0.0
	me._swing = -1.0
	me._stretch = Vector2.ONE
	me._age = phase_clock
	me._trail.clear()
	_game.progress.carried = ""
	match pose_name:
		"bekleme":
			me._age = phase_clock
		"kosu":
			me.vel = Vector2(float(face_dir) * W3Player.RUN, 0.0)
			# Koşu adım ortası karesi (6-7 civarı) seçilsin.
			me._age = phase_clock + 0.25
		"ziplama":
			me.grounded = false
			me.vel = Vector2(float(face_dir) * 85.0, -180.0)
			me.position.y = base.y - 20.0
		"kesme":
			me._swing = W3Player.SWING * 0.25
			me.swing_angle = 0.0 if face_dir > 0 else PI
			me._side = 1.0
			me.aim = Vector2(float(face_dir), 0.0)
		"merdiven":
			me.climbing = true
			me.grounded = false
			me.vel = Vector2(0.0, -60.0)
			me.position.y = base.y - 16.0
	# El ve bıçak konumunun hemen oturması için _dress birkaç kez işletilir.
	for _i in 12:
		me._dress(0.08)
	me._body.rotation = clampf(me.vel.x * 0.0007, -0.11, 0.11) if not me.climbing else 0.0
	return me.position + Vector2(0.0, -28.0)


func _verify_outfit(look: W3Skins.Look, pose_name: String) -> void:
	var me := _game.player
	var tag := "%s/%s" % [look.id if not look.id.is_empty() else "disket", pose_name]
	_check(tag + " dokular", me._body.texture != null and me._blade.texture != null and me._glove.texture != null)
	_check(tag + " kare sayıları", me._body.hframes == W3Skins.COUNT and me._blade.hframes == 3 and me._glove.hframes == 3)
	var body_glow := me._body.get_node_or_null("glow") as Sprite2D
	_check(tag + " gövde glow", body_glow != null and body_glow.frame == me._body.frame and body_glow.region_enabled == (not look.id.is_empty()))
	var blade_glow := me._blade.get_node_or_null("glow") as Sprite2D
	if not look.id.is_empty():
		_check(tag + " bıçak glow", blade_glow != null and blade_glow.frame == me._blade.frame and blade_glow.flip_v == me._blade.flip_v)
	else:
		_check(tag + " varsayılan bıçak glow yok", blade_glow == null)


# ---------------------------------------------------------------- iz tablosu

func _shoot_trails() -> void:
	_view.size = TRAIL_VIEW
	_view.size_2d_override = TRAIL_LOGIC
	var cols: Array[String] = ["KISAYOL OTLAĞI (sağa koşu)", "ZİP MAĞARASI (sola koşu)"]
	var rows: Array[Array] = []
	var grid: Array = []
	for id: String in W3Iz.NAMES.keys():
		rows.append([str(W3Iz.NAMES[id]), id])
		var left_img := await _shoot_one_trail(0, id, 1, 340.0)
		var right_img := await _shoot_one_trail(3, id, -1, 360.0)
		grid.append([left_img, right_img])
	await _save_sheet("izler.png", "İZLER  /  HAREKET HÂLİNDE", cols, rows, grid, TRAIL_VIEW, 176)


func _shoot_one_trail(room_idx: int, trail_id: String, way: int, start_dist: float) -> Image:
	var room := _enter_room(room_idx)
	var me := _game.player
	var outfit := W3Skins.wear(me, "", trail_id)
	me.position = Vector2(room.data.inward(start_dist), room.data.floor_y())
	me.face = way
	me.vel = Vector2(float(way) * W3Player.RUN, 0.0)
	me.grounded = true
	me.climbing = false
	me.wall = 0
	me.stun = 0.0
	me.safe = 0.0
	me._pose = 0.0
	me._land = 0.0
	me._dash = 0.0
	me._swing = -1.0
	me._stretch = Vector2.ONE
	me._age = 0.0
	me._trail.clear()
	me.move = float(way)
	me.climb = 0.0
	me.jump_pressed = false
	me.jump_held = false
	me.attacking = false
	me.dash_pressed = false
	_game.progress.carried = ""
	for _step in 28:
		me.tick(1.0 / 60.0)
		outfit.sync()
	_check("iz %s nokta sayısı" % trail_id, outfit._points.size() >= 10)
	_game.fx.clear()
	_aim(me.position + Vector2(-float(way) * 42.0, -28.0))
	return await _snap()


# ---------------------------------------------------------------- gardırop arayüzü provası

func _shoot_wardrobe() -> void:
	var ui_view := SubViewport.new()
	ui_view.size = Vector2i(1280, 720)
	ui_view.size_2d_override = Vector2i(640, 360)
	ui_view.size_2d_override_stretch = true
	ui_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	ui_view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(ui_view)
	var ui := W3GardiropUI.new()
	ui.game = _game
	_game.held = false
	var got: Array[String] = ["", ""]
	ui.changed.connect(func(s: String, t: String) -> void:
		got[0] = s
		got[1] = t
	)
	ui_view.add_child(ui)
	ui.open()
	_check("gardırop açıldı ve oyunu durdurdu", ui.visible and _game.held)
	ui._pick_skin("kedi")
	ui._pick_trail("pati")
	_check("gardırop changed sinyali", got[0] == "kedi" and got[1] == "pati")
	for _i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var err1 := ui_view.get_texture().get_image().save_png(_folder.path_join("gardirop_kostum.png"))
	print("KAYDET %s: %s" % ["OK" if err1 == OK else "HATA", _folder.path_join("gardirop_kostum.png")])
	_check("kaydet gardirop_kostum.png", err1 == OK)
	ui._set_tab(1)
	for _i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var err2 := ui_view.get_texture().get_image().save_png(_folder.path_join("gardirop_iz.png"))
	print("KAYDET %s: %s" % ["OK" if err2 == OK else "HATA", _folder.path_join("gardirop_iz.png")])
	_check("kaydet gardirop_iz.png", err2 == OK)
	ui.close()
	_check("gardırop kapandı ve kilidi açtı", not ui.visible and not _game.held)
	ui_view.queue_free()


# ---------------------------------------------------------------- tablo birleştirici

func _save_sheet(filename: String, heading: String, cols: Array[String], rows: Array[Array], grid: Array, cell_size: Vector2i, label_w: int) -> void:
	const PAD := 4
	const TOP := 44
	var width := label_w + cols.size() * (cell_size.x + PAD) + PAD
	var height := TOP + rows.size() * (cell_size.y + PAD) + PAD
	var board := SubViewport.new()
	board.size = Vector2i(width, height)
	board.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	board.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	var canvas := Control.new()
	canvas.size = Vector2(float(width), float(height))
	var textures: Array = []
	for row_imgs: Array in grid:
		var row_tex: Array[ImageTexture] = []
		for img: Image in row_imgs:
			row_tex.append(ImageTexture.create_from_image(img))
		textures.append(row_tex)
	canvas.draw.connect(func() -> void:
		var bold := RetroUI.TITLE_FONT
		canvas.draw_rect(Rect2(0, 0, width, height), RetroUI.BG_CRT)
		canvas.draw_rect(Rect2(0, 0, width, TOP - 2), RetroUI.HEADER_DARK)
		canvas.draw_string(bold, Vector2(10, 18), heading, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, RetroUI.ACCENT_AMBER)
		for c in cols.size():
			var cx := label_w + PAD + c * (cell_size.x + PAD)
			canvas.draw_string(bold, Vector2(cx + 4, TOP - 9), cols[c], HORIZONTAL_ALIGNMENT_CENTER, cell_size.x - 8, 11, RetroUI.TEXT_LIGHT)
		for r in rows.size():
			var ry := TOP + PAD + r * (cell_size.y + PAD)
			canvas.draw_rect(Rect2(PAD, ry, label_w - PAD, cell_size.y), RetroUI.PANEL_BIOS)
			canvas.draw_rect(Rect2(PAD, ry, label_w - PAD, cell_size.y), RetroUI.INK_BLACK, false, 1.0)
			var info: Array = rows[r]
			canvas.draw_string(bold, Vector2(12, ry + cell_size.y * 0.5 - 4), str(info[0]), HORIZONTAL_ALIGNMENT_LEFT, label_w - 20, 11, RetroUI.ACCENT_AMBER)
			canvas.draw_string(THIN, Vector2(12, ry + cell_size.y * 0.5 + 14), str(info[1]), HORIZONTAL_ALIGNMENT_LEFT, label_w - 20, 10, RetroUI.TEXT_DIM)
			var row_tex: Array = textures[r]
			for c in cols.size():
				var cx := label_w + PAD + c * (cell_size.x + PAD)
				var box := Rect2(cx, ry, cell_size.x, cell_size.y)
				canvas.draw_texture_rect(row_tex[c] as Texture2D, box, false)
				canvas.draw_rect(box, RetroUI.INK_BLACK, false, 1.0)
	)
	board.add_child(canvas)
	add_child(board)
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var out := _folder.path_join(filename)
	var err := board.get_texture().get_image().save_png(out)
	print("KAYDET %s: %s (%dx%d)" % ["OK" if err == OK else "HATA", out, width, height])
	_check("kaydet " + filename, err == OK)
	board.queue_free()
