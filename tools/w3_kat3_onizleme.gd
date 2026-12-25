extends Node
## Resimlerim (3. kat) parkur önizleme aracı.
## İki parkuru baştan sona 640x360 mantıksal ekran parçaları hâlinde teslim/ klasörüne PNG olarak kaydeder ve çıkar.
## Kullanım: Godot --path . res://tools/w3_kat3_onizleme.tscn [-- <çıktı_klasörü>]

const VIEW_LOGICAL := Vector2i(640, 360)
const VIEW_OUTPUT := Vector2i(1920, 1080)
const COLS := 4

var _view := SubViewport.new()
var _screen := TextureRect.new()
var _camera := Camera2D.new()
var _game: PreviewGame
var _out_dir := ""


func _ready() -> void:
	_out_dir = _pick_out_dir()
	var err: Error = DirAccess.make_dir_recursive_absolute(_out_dir)
	if err != OK:
		push_error("Çıktı klasörü açılamadı: %s (%d)" % [_out_dir, err])
		get_tree().quit(1)
		return
	_setup_viewport()
	_game = PreviewGame.new()
	_view.add_child(_game)
	_camera.enabled = true
	_view.add_child(_camera)
	_camera.make_current()
	_run.call_deferred()


func _pick_out_dir() -> String:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() > 0 and not args[0].is_empty():
		return ProjectSettings.globalize_path(args[0])
	return ProjectSettings.globalize_path("res://teslim")


func _setup_viewport() -> void:
	_view.size = VIEW_OUTPUT
	_view.size_2d_override = VIEW_LOGICAL
	_view.size_2d_override_stretch = true
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(_view)
	_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	_screen.texture = _view.get_texture()
	_screen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_screen.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_screen)


func _run() -> void:
	await _settle(4)
	var saved: int = 0
	for item: Array in [[4, "galeri"], [5, "tuval"]]:
		var idx: int = int(item[0])
		var prefix: String = str(item[1])
		saved += await _shoot_track(idx, prefix)
	print("Önizleme bitti: %d PNG -> %s" % [saved, _out_dir])
	_game.free()
	_game = null
	get_tree().quit(0)


func _shoot_track(idx: int, prefix: String) -> int:
	var track := _game.lanes[idx] as W3TrackKat3
	if track == null:
		push_error("Kat 3 parkuru bulunamadı: %d" % idx)
		return 0
	var area: Rect2 = track.area
	var half: Vector2 = Vector2(VIEW_LOGICAL) * 0.5
	var x_min: float = area.position.x + half.x - 8.0
	var x_max: float = area.end.x - half.x + 8.0
	var xs: Array[float] = []
	for col in COLS:
		var t: float = float(col) / float(COLS - 1)
		xs.append(lerpf(x_min, x_max, t))
	# Oynanış sırası: altta başlangıçtan uca, üstte uçtan bitişe.
	var low_xs: Array[float] = xs.duplicate()
	var high_xs: Array[float] = xs.duplicate()
	if track.side < 0:
		low_xs.reverse()
	else:
		high_xs.reverse()
	var y_low: float = area.end.y - half.y + 8.0
	var y_high: float = area.position.y + half.y - 12.0
	var shots: Array[Array] = []
	for i in low_xs.size():
		shots.append([Vector2(low_xs[i], y_low), "%s_%02d_alt" % [prefix, i + 1]])
	for i in high_xs.size():
		shots.append([Vector2(high_xs[i], y_high), "%s_%02d_ust" % [prefix, COLS + i + 1]])
	track.running = true
	track.stop = mini(2, track.stops.size())
	var count: int = 0
	for s_idx in shots.size():
		var cam_pos: Vector2 = (shots[s_idx][0] as Vector2).round()
		var label: String = str(shots[s_idx][1])
		_camera.position = cam_pos
		_game.view = Rect2(cam_pos - half, Vector2(VIEW_LOGICAL))
		_place_player_for_shot(track, _game.view)
		track.clock += 0.35
		var art: Node = track.get_node_or_null("ResimlerGorunum")
		if art != null:
			art.set("_clock", float(art.get("_clock")) + 0.35)
		track.queue_redraw()
		await _settle(4)
		var out_path: String = _out_dir.path_join(label + ".png")
		var img: Image = _view.get_texture().get_image()
		var err: Error = img.save_png(out_path)
		if err != OK:
			push_error("PNG kaydedilemedi: %s (%d)" % [out_path, err])
		else:
			count += 1
	track.running = false
	return count


func _place_player_for_shot(track: W3TrackKat3, frame_rect: Rect2) -> void:
	var way: Array = track.info.get("way", [])
	var center: Vector2 = frame_rect.get_center()
	var best_pt: Vector2 = track.spot(-20.0, 0.0)
	var best_dist: float = INF
	var best_idx: int = 0
	for i in way.size():
		var row: Array = way[i]
		var world_pt: Vector2 = track.spot(float(row[0]), float(row[1]))
		if not frame_rect.grow(-24.0).has_point(world_pt):
			continue
		var d: float = world_pt.distance_to(center)
		if d < best_dist:
			best_dist = d
			best_pt = world_pt
			best_idx = i
	var me: W3Player = _game.player
	if is_finite(best_dist):
		me.visible = true
		me.position = best_pt
		me.vel = Vector2.ZERO
		me.grounded = true
		if best_idx + 1 < way.size():
			var next_row: Array = way[best_idx + 1]
			var next_pt: Vector2 = track.spot(float(next_row[0]), float(next_row[1]))
			if absf(next_pt.x - best_pt.x) > 4.0:
				me.face = 1 if next_pt.x > best_pt.x else -1
			else:
				me.face = track.side
		else:
			me.face = -track.side
		me._dress(0.5)
		track.painting = track.paper.size.x > 0.0 and track.paper.has_point(me.center())
		track._trail.clear()
		if track.painting:
			for k in 10:
				var t: float = float(9 - k) / 9.0
				track._trail.append(me.center() + Vector2(-float(me.face) * t * 34.0, t * 18.0 * (1.0 if track.up_next else -1.0)))
	else:
		me.visible = false
		track.painting = false
		track._trail.clear()


func _settle(frames: int) -> void:
	for i in frames:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw


class PreviewGame extends W3Game:
	const TRACKS := preload("res://scripts/w3/w3_tracks_kat3.gd")
	var _added: int = 0

	func _ready() -> void:
		quiet = true
		progress = W3Progress.new()
		progress.on_disk = false
		progress.opened = 4
		player.free()
		player = W3PlayerKat3.new()
		super._ready()
		quiet = false
		audio.quiet = true
		set_process(false)
		for i in range(4, 6):
			if i >= W3Progress.rooms().size():
				var data := W3RoomData.new()
				data.id = "galeri" if i == 4 else "tuval"
				data.title = TRACKS.LIST[i - 4].name
				data.area = Rect2(-552 if i == 4 else 52, 1260, 500, 230)
				data.coin_tint = RetroUI.ACCENT_AMBER if i == 4 else RetroUI.SHIELD_BLUE
				data.coin_sheet = "yaldiz" if i == 4 else "leke"
				data.worth = 1.0
				data.steps = 1
				data.rule = "miknatis" if i == 4 else "yercekimi_yok"
				W3Progress.rooms().append(data)
				_added += 1
				_add_room(W3Room.new(), i, data)
			if i >= progress.laps.size():
				progress.laps.append(0)
				progress.best.append(0.0)
				progress.golds.append(false)
				progress.tapes.append([])
				progress.prizes.append(0)
				progress.clones.append(0)
				progress.wallet.append(0.0)
				progress.earned.append(0.0)
				progress.pups.append(0)
			var track := W3TrackKat3.new()
			track.setup(self, rooms[i])
			if lanes.size() > i:
				lanes[i].free()
				lanes[i] = track
			else:
				lanes.append(track)
			add_child(track)
		progress.opened = 6
		for i in progress.laps.size():
			progress.laps[i] = 1
			progress.best[i] = W3Tracks.data(i).times[0]
		# Gerçek sahnedeki W3Stage ışık dengesine yakın yumuşak ortam; unshaded parkur çizimini etkilemez.
		var mod := CanvasModulate.new()
		mod.color = RetroUI.TEXT_LIGHT.lerp(RetroUI.HEADER_DARK, 0.16)
		add_child(mod)

	func _exit_tree() -> void:
		quiet = true
		for i in _added:
			W3Progress.rooms().pop_back()
		super._exit_tree()
