extends RefCounted
## Resimlerim (3. kat) parkurlarının görünüşü: Altı Parmak Galerisi ve Boş Tuval.
## Fiziğe, ölçülere ve yola dokunmaz; W3TrackKat3._build() tarafından decorate(track) ile takılır.
## Tüm renkler RetroUI'dan, tüm hazır sprite kare sayıları tools/build_kat3.py düzeninden gelir.

## tools/build_kat3.py'deki kesin kare sayıları (hepsi tek sıra yatay şerit).
const FRAMES: Dictionary[String, int] = {
	"kapan_el": 8,
	"miknatis": 4,
	"tablo_raf": 1,
	"boya_damla": 6,
	"silgi_blok": 3,
	"firca_izi": 4,
	"leke": 4,
	"yaldiz": 4,
	"portre": 7,
	"taslak": 25,
	"alti_parmak": 7,
	"altin_kedi": 7,
}


static func decorate(track: W3Track) -> void:
	if track == null:
		return
	# Eski W3TrackView (_still -13, _live -12) varsa üstünde, tezgâh (-11) ve oyuncunun (+12) altında.
	track.z_index = -12
	var old := track.get_node_or_null("ResimlerGorunum")
	if old != null:
		old.queue_free()
	var view := Kat3View.new()
	view.name = "ResimlerGorunum"
	view.setup(track)
	track.add_child(view)


class Kat3View extends Node2D:
	const BOLD := preload("res://assets/fonts/sloppy_kalin.ttf")
	const THIN := preload("res://assets/fonts/sloppy.ttf")
	const SHEET_FRAMES: Dictionary[String, int] = {
		"kapan_el": 8,
		"miknatis": 4,
		"tablo_raf": 1,
		"boya_damla": 6,
		"silgi_blok": 3,
		"firca_izi": 4,
		"leke": 4,
		"yaldiz": 4,
		"portre": 7,
		"taslak": 25,
		"alti_parmak": 7,
		"altin_kedi": 7,
	}
	## Müze arka duvarında ukala sergi etiketleri (soluk, yalnızca ortam süsü).
	const MUSEUM_LABELS: Array[String] = [
		"ADSIZ (6)", "ORİJİNALDİR", "DOKUNMA!", "BAŞYAPIT?", "ESER #404", "YÜZDE YÜZ EL", "İMZALI KOPYA", "ÇALINTI DEĞİL",
	]
	## Boş Tuval arka kâğıdındaki kurşun kalem kenar notları (soluk).
	const SKETCH_NOTES: Array[String] = [
		"adsız_v2", "el çizemedim", "katman 1 (boş)", "buraya kedi?", "ctrl+z", "son_son.png", "yarın boyarım", "fırça nerde",
	]
	## Kopyaların renkleri (W3TrackView ile uyumlu, RetroUI tonlarından).
	const COPY_TINTS: Array[Color] = [
		RetroUI.SHIELD_BLUE, RetroUI.ACCENT_GREEN, RetroUI.ACCENT_AMBER, RetroUI.CARDBOARD,
		RetroUI.TEXT_DIM, RetroUI.BEVEL_LIGHT, RetroUI.PENCIL, RetroUI.ACCENT_RED,
	]
	const HAND_IDLE: Array[int] = [1, 2, 3, 2]

	var track: W3Track
	var kat3: W3TrackKat3
	var is_canvas: bool = false
	var _clock: float = 0.0
	var _blocks: Array[Rect2] = []
	var _crosses: Array[Rect2] = []
	var _nails: Array[Array] = []
	var _hands: Array[Array] = []
	var _erasers: Array[Rect2] = []
	var _stains: Array[Rect2] = []
	var _paper: Rect2 = Rect2()
	var _signs: Array[Dictionary] = []
	var _flick: PackedFloat32Array = PackedFloat32Array()
	var _was_grip: int = -1

	func setup(owner_track: W3Track) -> void:
		track = owner_track
		kat3 = owner_track as W3TrackKat3
		show_behind_parent = true
		material = W3Art.bright()
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_parse_parts()

	func _ready() -> void:
		if not SettingsManager.binds_changed.is_connected(queue_redraw):
			SettingsManager.binds_changed.connect(queue_redraw)

	func _exit_tree() -> void:
		if SettingsManager.binds_changed.is_connected(queue_redraw):
			SettingsManager.binds_changed.disconnect(queue_redraw)

	func _parse_parts() -> void:
		_blocks.clear()
		_crosses.clear()
		_nails.clear()
		_hands.clear()
		_erasers.clear()
		_stains.clear()
		_signs.clear()
		_paper = Rect2()
		is_canvas = track.room != null and track.room.data != null and track.room.data.id == "tuval"
		var parts: Array = track.info.get("parts", [])
		for part: Array in parts:
			var kind: String = str(part[0])
			var a: float = part[1]
			var v: float = part[2]
			match kind:
				"blok":
					_blocks.append(track.slab(a, v, float(part[3]), float(part[4])))
				"tirnak":
					_nails.append(part)
				"citlat":
					_hands.append(part)
				"tuval":
					is_canvas = true
					_paper = track.slab(a, v + float(part[4]), float(part[3]), float(part[4]))
				"silgi":
					_erasers.append(track.slab(a, v + float(part[4]), float(part[3]), float(part[4])))
				"leke":
					_stains.append(track.slab(a, v + float(part[4]), float(part[3]), float(part[4])))
				"x":
					_crosses.append(track.slab(a, v + 9.0, float(part[3]), 9.0))
				"yazi":
					_signs.append({"at": track.spot(a, v), "text": str(part[3])})
		_flick.resize(_hands.size())
		_flick.fill(0.0)

	func _process(delta: float) -> void:
		if track == null or track.game == null or track.game.quiet:
			return
		visible = track.room == null or (track.room.is_open() and track.area.grow(64.0).intersects(track.game.view))
		if not visible:
			return
		_clock += delta
		var cur_grip: int = kat3.grip if kat3 != null else -1
		if _was_grip >= 0 and cur_grip < 0 and _was_grip < _flick.size():
			_flick[_was_grip] = 0.42
		_was_grip = cur_grip
		for i in _flick.size():
			if _flick[i] > 0.0:
				_flick[i] = maxf(0.0, _flick[i] - delta)
		queue_redraw()

	func _near() -> Rect2:
		if track.game != null:
			return track.game.view.grow(140.0)
		return track.area.grow(140.0)

	func _clip_x(box: Rect2) -> Rect2:
		var left: float = maxf(box.position.x, track.area.position.x)
		var right: float = minf(box.end.x, track.area.end.x)
		if right <= left:
			return Rect2()
		return Rect2(left, box.position.y, right - left, box.size.y)

	func _draw() -> void:
		if track == null:
			return
		var near: Rect2 = _near()
		if is_canvas:
			_draw_canvas_bg(near)
		else:
			_draw_gallery_bg(near)
		_draw_frame_and_pit(near)
		if is_canvas and _paper.size.x > 0.0:
			_draw_paper_seam()
		for i in _nails.size():
			_draw_nail_field(_nails[i], i, near)
		for i in _erasers.size():
			if _erasers[i].intersects(near):
				_draw_eraser(_erasers[i], i)
		for i in _blocks.size():
			var clipped: Rect2 = _clip_x(_blocks[i])
			if clipped.size.x > 0.0 and clipped.intersects(near):
				_draw_block(clipped, i)
		for i in _nails.size():
			_draw_nail_rail(_nails[i], i, near)
		for i in _hands.size():
			_draw_hand(_hands[i], i, near)
		for box in _crosses:
			if box.intersects(near):
				_draw_crosses(box)
		for i in _stains.size():
			if _stains[i].intersects(near):
				_draw_stain(_stains[i], i)
		_draw_gate(near)
		_draw_stops(near)
		_draw_goal(near)
		_draw_gold(near)
		_draw_bits(near)
		_draw_copies(near)
		_draw_signs(near)

	# ---------------------------------------------------------------- ALTI PARMAK GALERİSİ: UKALA MÜZE

	func _draw_gallery_bg(near: Rect2) -> void:
		var area: Rect2 = track.area
		var deep: Color = RetroUI.BG_CRT.lerp(RetroUI.INK_BLACK, 0.22)
		var wall_a: Color = RetroUI.BG_CRT.lerp(RetroUI.PANEL_BIOS, 0.28)
		var wall_b: Color = RetroUI.BG_CRT.lerp(RetroUI.HEADER_DARK, 0.38)
		var wainscot: Color = RetroUI.HEADER_DARK.lerp(RetroUI.WOOD, 0.24)
		var gold_dim: Color = Color(RetroUI.PEN_GOLD, 0.45)
		draw_rect(area.grow(24.0), deep)
		draw_rect(area, wall_a)
		# Dikey müze duvar kâğıdı şeritleri
		var stripe_w: float = 28.0
		var x_start: float = maxf(area.position.x, floorf(near.position.x / stripe_w) * stripe_w)
		var x_end: float = minf(area.end.x, near.end.x + stripe_w)
		var x: float = x_start
		while x < x_end:
			var col_idx: int = int(floorf((x - area.position.x) / stripe_w))
			if col_idx % 2 == 0:
				var seg_w: float = minf(stripe_w, area.end.x - x)
				draw_rect(Rect2(x, area.position.y, seg_w, area.size.y), wall_b)
			x += stripe_w
		# Üst ve alt ahşap lambri şeridi (iki katlı galeri hissi)
		var mid_y: float = track.spot(0.0, 210.0).y
		var floor_y: float = track.spot(0.0, 0.0).y
		for band_y: float in [floor_y - 38.0, mid_y - 34.0]:
			if band_y + 42.0 >= near.position.y and band_y - 6.0 <= near.end.y:
				draw_rect(Rect2(area.position.x, band_y, area.size.x, 38.0), Color(wainscot, 0.55))
				draw_rect(Rect2(area.position.x, band_y, area.size.x, 2.0), gold_dim)
				draw_rect(Rect2(area.position.x, band_y + 36.0, area.size.x, 2.0), Color(RetroUI.INK_BLACK, 0.4))
		# Arka planda kemerli müze sütunları, spot ışıkları ve ukala sergiler (soluk, asla önü örtmez)
		var bay: float = 220.0
		var first_bay: int = maxi(0, int(floorf((near.position.x - area.position.x) / bay)) - 1)
		var last_bay: int = mini(int(ceilf(area.size.x / bay)), int(ceilf((near.end.x - area.position.x) / bay)) + 1)
		for b in range(first_bay, last_bay):
			var bx: float = area.position.x + 110.0 + float(b) * bay
			if bx - 90.0 > area.end.x or bx + 90.0 < area.position.x:
				continue
			# Arka duvar sütunu
			var pil_x: float = bx - bay * 0.5
			if pil_x >= area.position.x and pil_x <= area.end.x - 16.0:
				draw_rect(Rect2(pil_x, area.position.y, 16.0, area.size.y), Color(RetroUI.HEADER_DARK, 0.45))
				draw_rect(Rect2(pil_x + 2.0, area.position.y, 2.0, area.size.y), Color(RetroUI.BEVEL_DARK, 0.14))
				draw_rect(Rect2(pil_x + 14.0, area.position.y, 2.0, area.size.y), Color(RetroUI.INK_BLACK, 0.35))
			# Üst ve alt katta birer müze sergisi
			for tier in 2:
				var cy: float = (mid_y - 102.0) if tier == 1 else (floor_y - 98.0)
				if cy + 70.0 < near.position.y or cy - 70.0 > near.end.y:
					continue
				if cy - 50.0 < area.position.y + 8.0 or cy + 48.0 > area.end.y - 16.0:
					continue
				var roll: int = absi(hash(b * 37 + tier * 101))
				# Sıcak müze tavan spotu (çok yumuşak koni)
				var cone_top: float = maxf(area.position.y + 2.0, cy - 66.0)
				draw_colored_polygon(PackedVector2Array([
					Vector2(bx - 12.0, cone_top),
					Vector2(bx + 12.0, cone_top),
					Vector2(bx + 48.0, cy + 42.0),
					Vector2(bx - 48.0, cy + 42.0),
				]), Color(RetroUI.BEVEL_LIGHT, 0.04))
				# Spot lambası
				draw_rect(Rect2(bx - 7.0, cone_top, 14.0, 4.0), Color(RetroUI.INK_BLACK, 0.65))
				draw_rect(Rect2(bx - 5.0, cone_top + 1.0, 10.0, 2.0), Color(RetroUI.ACCENT_AMBER, 0.55))
				# Arka plan altın çerçevesi
				var fw: float = 56.0 if roll % 3 != 0 else 72.0
				var fh: float = 46.0 if roll % 2 == 0 else 54.0
				var fbox: Rect2 = Rect2(bx - fw * 0.5, cy - fh * 0.5, fw, fh)
				draw_rect(fbox.grow(3.0), Color(RetroUI.INK_BLACK, 0.45))
				draw_rect(fbox.grow(2.0), Color(RetroUI.PEN_GOLD, 0.42))
				draw_rect(fbox, Color(RetroUI.PANEL_BIOS.darkened(0.25), 0.7))
				draw_rect(Rect2(fbox.position + Vector2(3, 3), fbox.size - Vector2(6, 6)), Color(RetroUI.BG_CRT, 0.72))
				# Çerçevenin içindeki soluk müze eseri (portre / altı parmak / altın kedi)
				var ghost_tint: Color = Color(RetroUI.CARDBOARD, 0.34)
				var exhibit: int = roll % 3
				if exhibit == 0:
					_stamp("portre", int(_clock * 1.4 + float(b)) % 2, fbox.get_center(), W3Art.PX * 0.52, ghost_tint, (b + tier) % 2 == 1)
				elif exhibit == 1:
					_stamp("alti_parmak", int(_clock * 2.2 + float(b)) % 6, fbox.get_center() + Vector2(0.0, 2.0), W3Art.PX * 0.54, ghost_tint, b % 2 == 0)
				else:
					_stamp("altin_kedi", int(_clock * 2.0 + float(b)) % 6, fbox.get_center() + Vector2(0.0, 2.0), W3Art.PX * 0.48, ghost_tint, tier == 1)
				# Altında küçük ukala müze etiketi
				var caption: String = MUSEUM_LABELS[roll % MUSEUM_LABELS.size()]
				var cw: float = THIN.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 7).x + 8.0
				var plaque: Rect2 = Rect2((Vector2(bx - cw * 0.5, fbox.end.y + 5.0)).round(), Vector2(cw, 10.0))
				draw_rect(plaque, Color(RetroUI.HEADER_DARK, 0.65))
				draw_rect(Rect2(plaque.position, Vector2(cw, 1.0)), Color(RetroUI.PEN_GOLD, 0.45))
				draw_string(THIN, plaque.position + Vector2(4.0, 8.0), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(RetroUI.BEVEL_DARK, 0.65))

	# ---------------------------------------------------------------- BOŞ TUVAL: BOYANMAMIŞ KÂĞIT VE YARIM ESKİZLER

	func _draw_canvas_bg(near: Rect2) -> void:
		var area: Rect2 = track.area
		var studio: Color = RetroUI.BG_CRT.lerp(RetroUI.HEADER_DARK, 0.48)
		draw_rect(area.grow(24.0), studio.darkened(0.25))
		draw_rect(area, studio)
		# Tuval dışı başlangıç bölgesi: ahşap atölye şeritleri
		var desk_w: float = _paper.position.x - area.position.x if _paper.size.x > 0.0 and track.side > 0 else 0.0
		if desk_w > 4.0:
			var desk: Rect2 = Rect2(area.position.x, area.position.y, desk_w, area.size.y)
			if desk.intersects(near):
				var sy: float = area.position.y + 24.0
				while sy < area.end.y:
					draw_rect(Rect2(desk.position.x, sy, desk.size.x, 2.0), Color(RetroUI.WOOD, 0.22))
					sy += 28.0
				# Atölye duvarında soluk taslak notu
				var note_box: Rect2 = Rect2(desk.position.x + 28.0, area.position.y + 62.0, 124.0, 56.0)
				if note_box.intersects(near):
					draw_rect(note_box.grow(1.0), Color(RetroUI.INK_BLACK, 0.5))
					draw_rect(note_box, Color(RetroUI.CARDBOARD, 0.22))
					draw_string(THIN, note_box.position + Vector2(8.0, 18.0), "ADSIZ — TASLAK", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(RetroUI.BEVEL_LIGHT, 0.5))
					draw_string(THIN, note_box.position + Vector2(8.0, 32.0), "katman 1: boş", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(RetroUI.TEXT_DIM, 0.45))
					draw_string(THIN, note_box.position + Vector2(8.0, 46.0), "katman 2: yine boş", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(RetroUI.TEXT_DIM, 0.4))
		if _paper.size.x <= 0.0 or not _paper.intersects(near):
			return
		# Boyanmamış krem kâğıt yüzeyi
		draw_rect(_paper, RetroUI.PANEL_BEIGE)
		# Kâğıt iç kenar tonlaması (gerilmiş tuval dokusu)
		draw_rect(Rect2(_paper.position, Vector2(_paper.size.x, 6.0)), Color(RetroUI.CARDBOARD, 0.48))
		draw_rect(Rect2(_paper.position.x, _paper.end.y - 16.0, _paper.size.x, 16.0), Color(RetroUI.CARDBOARD, 0.35))
		draw_rect(Rect2(_paper.position, Vector2(8.0, _paper.size.y)), Color(RetroUI.BEVEL_LIGHT, 0.45))
		# İnce çizim kâğıdı ızgarası (yalnız görünen alanda)
		var grid_minor: float = 24.0
		var gx: float = maxf(_paper.position.x, floorf(near.position.x / grid_minor) * grid_minor)
		var gx_end: float = minf(_paper.end.x, near.end.x + grid_minor)
		while gx < gx_end:
			var col_i: int = int(roundf((gx - _paper.position.x) / grid_minor))
			var major: bool = col_i % 4 == 0
			draw_line(Vector2(gx, _paper.position.y), Vector2(gx, _paper.end.y), Color(RetroUI.GRID_BLUE, 0.62 if major else 0.36), 1.0)
			if major and _paper.position.y + 14.0 >= near.position.y:
				draw_string(THIN, Vector2(gx + 3.0, _paper.position.y + 11.0).round(), "%d" % (col_i * 24), HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(RetroUI.PENCIL, 0.45))
			gx += grid_minor
		var gy: float = maxf(_paper.position.y, floorf(near.position.y / grid_minor) * grid_minor)
		var gy_end: float = minf(_paper.end.y, near.end.y + grid_minor)
		while gy < gy_end:
			var row_i: int = int(roundf((gy - _paper.position.y) / grid_minor))
			var major: bool = row_i % 4 == 0
			draw_line(Vector2(_paper.position.x, gy), Vector2(_paper.end.x, gy), Color(RetroUI.GRID_BLUE, 0.58 if major else 0.34), 1.0)
			gy += grid_minor
		# Arka planda yarım kalmış kurşun kalem eskizler ve eksik uzuvlu taslak karakterler (soluk grafit!)
		var bay: float = 230.0
		var first_bay: int = maxi(0, int(floorf((near.position.x - _paper.position.x) / bay)) - 1)
		var last_bay: int = mini(int(ceilf(_paper.size.x / bay)), int(ceilf((near.end.x - _paper.position.x) / bay)) + 1)
		var pencil_faint: Color = Color(RetroUI.PENCIL, 0.30)
		var pencil_soft: Color = Color(RetroUI.PENCIL, 0.22)
		var mid_y: float = track.spot(0.0, 204.0).y
		var floor_y: float = track.spot(0.0, 0.0).y
		for b in range(first_bay, last_bay):
			var bx: float = _paper.position.x + 115.0 + float(b) * bay
			if bx < _paper.position.x + 36.0 or bx > _paper.end.x - 36.0:
				continue
			for tier in 2:
				var cy: float = (mid_y - 96.0) if tier == 1 else (floor_y - 86.0)
				if cy + 64.0 < near.position.y or cy - 64.0 > near.end.y:
					continue
				if cy - 42.0 < _paper.position.y + 12.0 or cy + 42.0 > _paper.end.y - 16.0:
					continue
				var roll: int = absi(hash(b * 53 + tier * 137))
				# Kurşun kalem kılavuz çemberi + artı çizgisi
				var r: float = 22.0 + float(roll % 12)
				draw_arc(Vector2(bx, cy), r, 0.0, TAU * 0.78, 18, pencil_soft, 1.0)
				draw_line(Vector2(bx - r - 8.0, cy), Vector2(bx + r + 8.0, cy), pencil_soft, 1.0)
				draw_line(Vector2(bx, cy - r - 6.0), Vector2(bx, cy + r + 6.0), pencil_soft, 1.0)
				# Yarım kalmış perspektif kutu veya silik taslak çöp adam (taslak: 25 kare, 0..23 canlı)
				if (b + tier) % 2 == 0:
					var frame: int = int(_clock * 4.5 + float(b * 5 + tier * 11)) % 24
					_stamp("taslak", frame, Vector2(bx, cy), W3Art.PX * 0.72, Color(RetroUI.PENCIL, 0.34), (roll % 2) == 1)
				else:
					var sk: Rect2 = Rect2(bx - 22.0, cy - 16.0, 44.0, 32.0)
					draw_rect(sk, pencil_soft, false, 1.0)
					draw_line(sk.position, sk.position + Vector2(12.0, -9.0), pencil_soft, 1.0)
					draw_line(Vector2(sk.end.x, sk.position.y), Vector2(sk.end.x + 12.0, sk.position.y - 9.0), pencil_soft, 1.0)
					draw_line(sk.position + Vector2(12.0, -9.0), Vector2(sk.end.x + 12.0, sk.position.y - 9.0), pencil_soft, 1.0)
					# Yarım bırakılmış tarama çizgileri
					for h in 4:
						var hx: float = sk.position.x + 6.0 + float(h) * 8.0
						draw_line(Vector2(hx, sk.end.y - 2.0), Vector2(hx + 7.0, sk.end.y - 11.0), pencil_soft, 1.0)
				# Küçük kurşun kalem notu
				var note: String = SKETCH_NOTES[roll % SKETCH_NOTES.size()]
				draw_string(THIN, Vector2(bx - 24.0, cy + r + 12.0).round(), note, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, pencil_faint)

	func _draw_frame_and_pit(near: Rect2) -> void:
		var area: Rect2 = track.area
		var frame_col: Color = RetroUI.PEN_GOLD.lerp(RetroUI.WOOD, 0.35) if not is_canvas else RetroUI.WOOD
		var rim_col: Color = RetroUI.ACCENT_AMBER if not is_canvas else RetroUI.CARDBOARD
		var bars: Array[Rect2] = [
			Rect2(area.position.x - 8.0, area.position.y - 12.0, area.size.x + 16.0, 12.0),
			Rect2(area.position.x - 8.0, area.end.y, area.size.x + 16.0, 8.0),
			track.slab(float(track.info.far), float(track.info.top), 8.0, float(track.info.top) - float(track.info.pit)),
		]
		for bar in bars:
			if bar.intersects(near):
				draw_rect(bar.grow(1.0), RetroUI.INK_BLACK)
				draw_rect(bar, frame_col)
		var top_bar: Rect2 = bars[0]
		if top_bar.intersects(near):
			draw_rect(Rect2(top_bar.position, Vector2(top_bar.size.x, 2.0)), rim_col)
			draw_rect(Rect2(top_bar.position + Vector2(0.0, top_bar.size.y - 2.0), Vector2(top_bar.size.x, 2.0)), RetroUI.INK_BLACK)
			var title_x: float = clampf(near.position.x + 150.0, area.position.x + 12.0, area.end.x - 260.0)
			var suffix: String = "  •  KATMAN 1 (BOŞ)" if is_canvas else "  •  DOKUNMAK YASAK"
			draw_string(THIN, Vector2(title_x, area.position.y - 3.0).round(), "C:\\Resimlerim\\" + str(track.info.file) + suffix, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.BEVEL_LIGHT)
		# Ölüm çukuru: keskin kırmızı tehlike bandı
		var pit: Rect2 = Rect2(area.position.x, area.end.y - 10.0, area.size.x, 10.0)
		if pit.intersects(near):
			draw_rect(pit, RetroUI.INK_BLACK if is_canvas else RetroUI.PEN_RED.darkened(0.42))
			draw_rect(Rect2(pit.position, Vector2(pit.size.x, 2.5)), RetroUI.ACCENT_RED)
			if is_canvas:
				# Yırtık kâğıt tırtıkları (kırmızı şeridin üstünde)
				var tx: float = maxf(area.position.x, floorf(near.position.x / 16.0) * 16.0)
				var tx_end: float = minf(area.end.x - 16.0, near.end.x + 16.0)
				while tx < tx_end:
					draw_colored_polygon(PackedVector2Array([
						Vector2(tx, pit.position.y),
						Vector2(tx + 8.0, pit.position.y - 3.0),
						Vector2(tx + 16.0, pit.position.y),
					]), RetroUI.ACCENT_RED)
					tx += 16.0
			var step_x: float = 156.0
			var pit_text: String = "X  SAYFA SONU • DÜŞME" if is_canvas else "X  MÜZE DIŞI • DÜŞME"
			var px: float = maxf(area.position.x + 12.0, floorf(near.position.x / step_x) * step_x)
			while px < minf(area.end.x - 100.0, near.end.x + step_x):
				draw_string(BOLD, Vector2(px, area.end.y - 1.5).round(), pit_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.BEVEL_LIGHT)
				px += step_x

	func _draw_paper_seam() -> void:
		var seam_x: float = _paper.position.x if track.side > 0 else _paper.end.x
		# Gerilmiş tuval şasesi (ahşap direk + pirinç raptiyeler)
		var bar: Rect2 = Rect2(seam_x - 4.0, _paper.position.y, 8.0, _paper.size.y)
		draw_rect(bar.grow(1.0), RetroUI.INK_BLACK)
		draw_rect(bar, RetroUI.WOOD)
		draw_rect(Rect2(bar.position, Vector2(2.0, bar.size.y)), RetroUI.CARDBOARD)
		var ty: float = _paper.position.y + 18.0
		while ty < _paper.end.y - 16.0:
			draw_circle(Vector2(seam_x, ty), 2.0, RetroUI.INK_BLACK)
			draw_circle(Vector2(seam_x, ty), 1.2, RetroUI.ACCENT_AMBER)
			ty += 26.0
		# Tuvale giriş ipucu (üstte fırça izi + küçük etiket)
		var tag_y: float = track.spot(0.0, 92.0).y
		_stamp("firca_izi", int(_clock * 6.0) % 4, Vector2(seam_x + 28.0 * float(track.side), tag_y + 18.0), W3Art.PX * 0.55, Color(RetroUI.SHIELD_BLUE, 0.85))
		var tag: Rect2 = Rect2(seam_x - 36.0, tag_y - 8.0, 72.0, 14.0)
		draw_rect(tag.grow(1.0), RetroUI.INK_BLACK)
		draw_rect(tag, RetroUI.CARDBOARD)
		draw_string(BOLD, tag.position + Vector2(6.0, 10.0), "TUVAL BAŞI", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.INK_BLACK)

	func _draw_block(box: Rect2, index: int) -> void:
		draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
		if is_canvas:
			# Boş Tuval bloğu: sağlam ahşap şase + tepede parlak mavi fırça izi (krem kâğıtta anında seçilir)
			var wood_body: Color = RetroUI.WOOD.lerp(RetroUI.CARDBOARD, 0.14)
			var cap_h: float = minf(6.0, box.size.y)
			draw_rect(box, wood_body)
			draw_rect(Rect2(box.position, Vector2(2.5, box.size.y)), RetroUI.CARDBOARD)
			draw_rect(Rect2(box.end.x - 2.5, box.position.y, 2.5, box.size.y), RetroUI.WOOD.darkened(0.32))
			# Uzun şase bloklarında ahşap çapraz destek çıtaları
			if box.size.y >= 34.0 and box.size.x >= 32.0:
				var inset: Rect2 = Rect2(box.position.x + 5.0, box.position.y + cap_h + 5.0, box.size.x - 10.0, box.size.y - cap_h - 10.0)
				if inset.size.x > 8.0 and inset.size.y > 8.0:
					draw_rect(inset.grow(1.0), RetroUI.INK_BLACK)
					draw_rect(inset, RetroUI.WOOD.darkened(0.24))
					# Ahşap çıta çizgisi
					var step_w: float = 54.0
					var sx: float = inset.position.x
					while sx < inset.end.x - 6.0:
						var seg: float = minf(step_w, inset.end.x - sx)
						draw_line(Vector2(sx, inset.position.y), Vector2(sx + seg, inset.end.y), Color(RetroUI.CARDBOARD, 0.35), 2.0)
						draw_line(Vector2(sx + seg, inset.position.y), Vector2(sx, inset.end.y), Color(RetroUI.CARDBOARD, 0.25), 1.5)
						sx += step_w
			# İnce tavan bloklarının alt yüzünde CIRT tutunma tırtıkları (mavi-beyaz)
			if box.size.y <= 24.0:
				draw_rect(Rect2(box.position.x, box.end.y - 3.0, box.size.x, 3.0), RetroUI.PEN_BLUE)
				var cx: float = box.position.x + 6.0
				while cx < box.end.x - 8.0:
					draw_rect(Rect2(cx, box.end.y - 2.5, 4.0, 2.0), RetroUI.STICKER)
					cx += 12.0
			# ÜST YÜRÜME ŞERİDİ: Mavi boya kaplaması + firca_izi sprite dokusu
			draw_rect(Rect2(box.position, Vector2(box.size.x, cap_h)), RetroUI.SHIELD_BLUE)
			draw_rect(Rect2(box.position, Vector2(box.size.x, 2.0)), RetroUI.STICKER)
			draw_rect(Rect2(box.position + Vector2(0.0, cap_h), Vector2(box.size.x, 1.5)), RetroUI.INK_BLACK)
			# Geniş blok üstlerine canlı firca_izi fırça darbeleri
			if box.size.x >= 72.0:
				var count: int = mini(5, int(box.size.x / 90.0))
				for k in count:
					var fx: float = box.position.x + box.size.x * (float(k) + 0.5) / float(count)
					var brush_frame: int = int(_clock * 5.0 + float(index + k)) % 4
					_stamp_scaled("firca_izi", brush_frame, Vector2(fx, box.position.y + 3.0), Vector2(0.58, 0.32), Color.WHITE, 0.0)
			# Köşe pirinç çiviler
			if box.size.x >= 26.0 and box.size.y >= 16.0:
				for px: float in [box.position.x + 5.0, box.end.x - 7.0]:
					draw_rect(Rect2(px, box.position.y + cap_h + 3.0, 2.0, 2.0), RetroUI.ACCENT_AMBER)
			return
		# Galeri bloğu: mermer + yaldızlı müze kaidesi (ASLA kırmızı yok, üstü bir bakışta durulur)
		var body: Color = RetroUI.HEADER_DARK.lerp(RetroUI.CHIP, 0.34)
		var trim_h: float = minf(7.0, box.size.y)
		draw_rect(box, body)
		# Sağ ve sol gölge / ışık pahı
		draw_rect(Rect2(box.position, Vector2(2.0, box.size.y)), body.lightened(0.2))
		draw_rect(Rect2(box.end.x - 2.0, box.position.y, 2.0, box.size.y), body.darkened(0.35))
		# Kalın kaidelerde müze pano oyuğu
		if box.size.y >= 34.0 and box.size.x >= 36.0:
			var inset: Rect2 = Rect2(box.position.x + 6.0, box.position.y + trim_h + 6.0, box.size.x - 12.0, box.size.y - trim_h - 12.0)
			if inset.size.x > 8.0 and inset.size.y > 8.0:
				draw_rect(inset.grow(1.0), RetroUI.INK_BLACK)
				draw_rect(inset, RetroUI.PANEL_BIOS.lerp(RetroUI.BG_CRT, 0.45))
				draw_rect(Rect2(inset.position, Vector2(inset.size.x, 1.5)), Color(RetroUI.PEN_GOLD, 0.55))
				draw_rect(Rect2(inset.position.x, inset.end.y - 1.5, inset.size.x, 1.5), Color(RetroUI.PEN_GOLD, 0.35))
				# İç süsleme çizgileri (mermer damar / sütun oluğu)
				var sx: float = inset.position.x + 14.0
				while sx < inset.end.x - 10.0:
					draw_rect(Rect2(sx, inset.position.y + 4.0, 2.0, inset.size.y - 8.0), Color(RetroUI.HEADER_DARK, 0.55))
					sx += 22.0
		# İnce havada duran platformlarda alt kenarda belirgin altın çıta (cirt ile yapışılabilir tavan)
		if box.size.y <= 26.0:
			draw_rect(Rect2(box.position.x, box.end.y - 2.5, box.size.x, 2.5), RetroUI.PEN_GOLD)
			var tx: float = box.position.x + 8.0
			while tx < box.end.x - 8.0:
				draw_rect(Rect2(tx, box.end.y - 2.0, 3.0, 1.5), RetroUI.ACCENT_AMBER)
				tx += 14.0
		# ÜST YÜRÜME ŞERİDİ: Parlak fildişi + altın şerit (bir bakışta "burada durulur")
		draw_rect(Rect2(box.position, Vector2(box.size.x, trim_h)), RetroUI.PEN_GOLD.lerp(RetroUI.ACCENT_AMBER, 0.55))
		draw_rect(Rect2(box.position, Vector2(box.size.x, 2.5)), RetroUI.BEVEL_LIGHT)
		draw_rect(Rect2(box.position + Vector2(0.0, trim_h), Vector2(box.size.x, 1.5)), RetroUI.INK_BLACK)
		# Köşe altın çivileri (müze çıtası)
		if box.size.x >= 26.0 and trim_h >= 5.0:
			for cx: float in [box.position.x + 5.0, box.end.x - 7.0]:
				draw_rect(Rect2(cx, box.position.y + 3.0, 2.0, 2.0), RetroUI.INK_BLACK)
		# Başlangıç blok üstünde kısa müze künyesi
		if index == 0 and box.size.x > 160.0 and box.size.y > 30.0:
			var label_x: float = track.spot(24.0, 0.0).x - (90.0 if track.side < 0 else 0.0)
			if label_x > box.position.x + 10.0 and label_x < box.end.x - 100.0:
				draw_string(THIN, Vector2(label_x, box.position.y + 20.0).round(), "SALON III • ALTI PARMAK", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.BEVEL_DARK)

	func _draw_nail_field(bar: Array, index: int, near: Rect2) -> void:
		var a0: float = bar[1]
		var v0: float = bar[2]
		var w: float = bar[3]
		var dv: float = bar[4]
		var reach: float = bar[5]
		var p0: Vector2 = track.spot(a0, v0 + 38.0)
		var p1: Vector2 = track.spot(a0 + w, v0 + dv + 38.0)
		var b0: Vector2 = track.spot(a0, v0 - reach)
		var b1: Vector2 = track.spot(a0 + w, v0 + dv - reach)
		var top_l: Vector2 = p0 if p0.x <= p1.x else p1
		var top_r: Vector2 = p1 if p0.x <= p1.x else p0
		var bot_l: Vector2 = b0 if p0.x <= p1.x else b1
		var bot_r: Vector2 = b1 if p0.x <= p1.x else b0
		var bounds: Rect2 = Rect2(top_l.x - 8.0, minf(top_l.y, top_r.y) - 8.0, top_r.x - top_l.x + 16.0, maxf(bot_l.y, bot_r.y) - minf(top_l.y, top_r.y) + 16.0)
		if not bounds.intersects(near):
			return
		var active: bool = kat3 != null and kat3.nail == index
		# Manyetik çekim perdesi (mavi-turkuaz: tutunulan bölge bir bakışta seçilir)
		var veil_alpha: float = 0.22 if active else 0.13
		draw_colored_polygon(PackedVector2Array([top_l, top_r, bot_r, bot_l]), Color(RetroUI.SHIELD_BLUE, veil_alpha))
		# Yan kenar ince çekim sınırları
		var edge_col: Color = Color(RetroUI.SHIELD_BLUE, 0.55 if active else 0.32)
		draw_line(top_l, bot_l, edge_col, 1.0)
		draw_line(top_r, bot_r, edge_col, 1.0)
		# Alt erişim sınırı kesikli çizgi
		var dashes: int = maxi(4, int(w / 18.0))
		for d in dashes:
			var t0: float = float(d) / float(dashes)
			var t1: float = minf(1.0, (float(d) + 0.52) / float(dashes))
			draw_line(bot_l.lerp(bot_r, t0), bot_l.lerp(bot_r, t1), edge_col, 1.5)
		# Yukarı doğru akan manyetik çekim okları (tutunmak için YUKARIYI TUT hissi)
		var cols: int = maxi(3, int(w / 54.0))
		for c in cols:
			var u: float = (float(c) + 0.5) / float(cols)
			var top_pt: Vector2 = top_l.lerp(top_r, u)
			var bot_pt: Vector2 = bot_l.lerp(bot_r, u)
			for k in 2:
				var phase: float = fposmod(_clock * (1.15 if active else 0.72) + u * 1.7 + float(k) * 0.5, 1.0)
				var tip: Vector2 = bot_pt.lerp(top_pt, phase)
				var fade: float = sin(phase * PI) * (0.85 if active else 0.52)
				var chevron_col: Color = Color(RetroUI.STICKER if active else RetroUI.SHIELD_BLUE, fade)
				draw_line(tip, tip + Vector2(-5.0, 5.0), chevron_col, 1.5)
				draw_line(tip, tip + Vector2(5.0, 5.0), chevron_col, 1.5)

	func _draw_nail_rail(bar: Array, index: int, near: Rect2) -> void:
		var a0: float = bar[1]
		var v0: float = bar[2]
		var w: float = bar[3]
		var dv: float = bar[4]
		var p0: Vector2 = track.spot(a0, v0 + 38.0)
		var p1: Vector2 = track.spot(a0 + w, v0 + dv + 38.0)
		var left_pt: Vector2 = p0 if p0.x <= p1.x else p1
		var right_pt: Vector2 = p1 if p0.x <= p1.x else p0
		var bounds: Rect2 = Rect2(left_pt.x - 56.0, minf(left_pt.y, right_pt.y) - 64.0, right_pt.x - left_pt.x + 112.0, absf(right_pt.y - left_pt.y) + 112.0)
		if not bounds.intersects(near):
			return
		var span_vec: Vector2 = right_pt - left_pt
		var length: float = span_vec.length()
		var angle: float = span_vec.angle()
		# Rayın üstünde müze askı telleri ve portre (yazı tabelaları ve üst bloklardan uzak nokta)
		var portrait_t: float = 0.68 if index == 0 else (0.62 if index == 1 else (0.50 if index == 2 else 0.72))
		var port_base: Vector2 = p0.lerp(p1, portrait_t)
		var wire_top_y: float = maxf(track.area.position.y + 4.0, port_base.y - 52.0)
		draw_line(port_base + Vector2(-12.0, -4.0), Vector2(port_base.x, wire_top_y), Color(RetroUI.BEVEL_DARK, 0.7), 1.0)
		draw_line(port_base + Vector2(12.0, -4.0), Vector2(port_base.x, wire_top_y), Color(RetroUI.BEVEL_DARK, 0.7), 1.0)
		_draw_gilded_nail(Vector2(port_base.x, wire_top_y))
		# Portre eseri (ilk 2 kare poz verir, arada çerçeveden taşar)
		var port_frame: int = int(_clock * 1.8 + float(index)) % 6
		_stamp("portre", port_frame, port_base + Vector2(0.0, -24.0), W3Art.PX * 0.66, Color.WHITE, track.side < 0)
		# Altın çerçeve rayı: tablo_raf sprite'ı soldan sağa eğime uygun dizilir (ışık hep üstte!)
		var seg_step: float = 64.0
		var segs: int = maxi(1, int(roundf(length / seg_step)))
		var seg_scale: float = (length / float(segs)) / 100.0
		for s in segs:
			var u: float = (float(s) + 0.5) / float(segs)
			var pos: Vector2 = left_pt.lerp(right_pt, u)
			_stamp_scaled("tablo_raf", 0, pos, Vector2(seg_scale, W3Art.PX * 0.58), Color.WHITE, angle)
		# Manyetik ray hattı (mavi parıltılı alt şerit)
		var active: bool = kat3 != null and kat3.nail == index
		draw_line(left_pt + Vector2(0.0, 5.0), right_pt + Vector2(0.0, 5.0), RetroUI.STICKER if active else RetroUI.SHIELD_BLUE, 2.0)
		# Ray boyunca aşağı bakan at nalı mıknatıslar (angle + PI: kutuplar hep aşağı bakar!)
		var mag_count: int = maxi(2, int(length / 135.0))
		for m in mag_count:
			var u: float = (float(m) + 0.5) / float(mag_count)
			var m_pos: Vector2 = left_pt.lerp(right_pt, u) + Vector2(0.0, 9.0)
			var m_frame: int = int(_clock * (12.0 if active else 7.0) + float(m + index)) % 4
			_stamp("miknatis", m_frame, m_pos, W3Art.PX * 0.52, Color.WHITE, false, angle + PI)
		# İki uçta parlak yaldızlı çiviler ("ÇERÇEVEDE BIRAK" / "ÇİVİYİ GEÇİNCE BIRAK")
		_draw_gilded_nail(p0)
		_draw_gilded_nail(p1)
		if index == 3:
			# 4. rayda "ÇİVİYİ GEÇİNCE BIRAK" işaretinin tam altında büyük yaldızlı bırakma çivisi
			var cue_t: float = clampf((450.0 - a0) / w, 0.1, 0.9)
			var cue_pt: Vector2 = p0.lerp(p1, cue_t)
			draw_line(cue_pt, Vector2(cue_pt.x, cue_pt.y - 24.0), RetroUI.ACCENT_AMBER, 1.5)
			_draw_gilded_nail(cue_pt + Vector2(0.0, -24.0), 5.0)
			_draw_gilded_nail(cue_pt, 5.0)

	func _draw_gilded_nail(at: Vector2, radius: float = 3.8) -> void:
		draw_circle(at, radius + 1.4, RetroUI.INK_BLACK)
		draw_circle(at, radius, RetroUI.ACCENT_AMBER)
		draw_circle(at + Vector2(-1.0, -1.0), radius * 0.42, RetroUI.BEVEL_LIGHT)

	func _draw_hand(hand: Array, index: int, near: Rect2) -> void:
		var a: float = hand[1]
		var v: float = hand[2]
		var width: float = hand[3]
		var lift: float = hand[4]
		var center: Vector2 = track.spot(a, v)
		var bounds: Rect2 = Rect2(center.x - width, center.y - lift - 40.0, width * 2.0, lift + 120.0)
		if not bounds.intersects(near):
			return
		var holding: bool = kat3 != null and kat3.grip == index
		var ready: bool = holding and kat3.charged
		var snapping: bool = _flick[index] > 0.0
		# Fırlatma yönü okları (avucun ne kadar yukarı attığını bir bakışta gösterir)
		var guide_h: float = clampf(lift * 0.65, 56.0, 185.0)
		var chevrons: int = maxi(3, int(guide_h / 34.0))
		for k in chevrons:
			var t: float = fposmod(_clock * (1.8 if holding else 0.95) + float(k) / float(chevrons), 1.0)
			var cy: float = center.y - 24.0 - guide_h * t
			var fade: float = sin(t * PI) * (0.9 if ready else (0.72 if holding else 0.45))
			var col: Color = Color(RetroUI.ACCENT_GREEN if ready else RetroUI.ACCENT_AMBER, fade)
			draw_line(Vector2(center.x, cy), Vector2(center.x - 7.0, cy + 6.0), col, 2.0)
			draw_line(Vector2(center.x, cy), Vector2(center.x + 7.0, cy + 6.0), col, 2.0)
		# Tutma menzili halkası (kesikli altın/yeşil çember)
		var halo_r: float = minf(width * 0.44, 38.0)
		var ring_col: Color = RetroUI.ACCENT_GREEN if ready else (RetroUI.STICKER if snapping else RetroUI.ACCENT_AMBER)
		var seg_count: int = 12
		for s in seg_count:
			var a_from: float = _clock * (1.8 if holding else 0.6) + float(s) * TAU / float(seg_count)
			draw_arc(center + Vector2(0.0, -10.0), halo_r, a_from, a_from + TAU / float(seg_count) * 0.55, 4, Color(ring_col, 0.72 if holding else 0.32), 1.5)
		# 6 parmaklı kapan_el (8 kare: 0-3 açılır/davet, 4 yakalar, 5 dolu/hazır, 6 ÇIT!, 7 gevşer)
		var frame: int = HAND_IDLE[int(_clock * 3.0 + float(index)) % HAND_IDLE.size()]
		var jitter: Vector2 = Vector2.ZERO
		if ready:
			frame = 5
			jitter = Vector2(sin(_clock * 48.0) * 1.2, 0.0)
		elif holding:
			frame = 4
		elif snapping:
			frame = 6 if _flick[index] > 0.22 else 7
		_stamp("kapan_el", frame, center + Vector2(0.0, -3.0) + jitter, W3Art.PX, Color.WHITE, track.side < 0)
		# Çıtlatma anında kısa parlak patlama çizgileri
		if snapping and _flick[index] > 0.2:
			for s in 5:
				var ang: float = -PI * 0.85 + float(s) * PI * 0.175
				var p_in: Vector2 = center + Vector2(0.0, -14.0) + Vector2.from_angle(ang) * 18.0
				var p_out: Vector2 = center + Vector2(0.0, -14.0) + Vector2.from_angle(ang) * 34.0
				draw_line(p_in, p_out, RetroUI.BEVEL_LIGHT, 2.0)

	func _draw_eraser(box: Rect2, index: int) -> void:
		# Silgi güvenli geçiş alanıdır: duvar değil, ölüm değil, eğriyi düzleyen yardımcı bölge!
		var active: bool = kat3 != null and kat3.erasing and track.game != null and box.has_point(track.game.player.center())
		draw_rect(box, Color(RetroUI.SHIELD_BLUE, 0.28 if active else 0.14))
		# Kesikli mavi sınır (duvar olmadığını bir bakışta anlatır)
		var border_col: Color = RetroUI.STICKER if active else RetroUI.PEN_BLUE
		_draw_dashed_rect(box, Color(border_col, 0.78 if active else 0.58), 6.0, 4.0)
		# Ortada yatay düzleme kılavuzu ("eğriyi sıfırlar")
		var mid_y: float = box.get_center().y
		draw_line(Vector2(box.position.x + 3.0, mid_y), Vector2(box.end.x - 3.0, mid_y), Color(RetroUI.PEN_BLUE, 0.42), 1.5)
		# Uçuşan silgi kırıntıları
		for k in 5:
			var phase: float = fposmod(_clock * 0.55 + float(k) * 0.23 + float(index) * 0.37, 1.0)
			var cx: float = lerpf(box.position.x + 4.0, box.end.x - 4.0, fposmod(float(k) * 0.31 + float(index) * 0.19, 1.0))
			var cy: float = lerpf(box.position.y + 5.0, box.end.y - 5.0, phase)
			draw_rect(Rect2(cx - 1.0, cy - 1.0, 2.0, 2.0), Color(RetroUI.STICKER, 0.75 * sin(phase * PI)))
		# silgi_blok sprite'ı (3 kare: "SİL", "Sİ", "S")
		var horiz: bool = box.size.x > box.size.y
		var frame: int = int(_clock * 3.0 + float(index)) % 3
		var tint: Color = Color.WHITE if not active else Color(RetroUI.STICKER, 1.0)
		if horiz:
			var scrub: float = 3.0 * sin(_clock * 4.5 + float(index))
			for off_x: float in [-34.0, 34.0]:
				_stamp("silgi_blok", frame, box.get_center() + Vector2(off_x + scrub, 0.0), W3Art.PX * 0.78, tint)
		else:
			var scrub_y: float = 3.0 * sin(_clock * 4.0 + float(index))
			_stamp("silgi_blok", frame, box.get_center() + Vector2(0.0, scrub_y), W3Art.PX * 0.70, tint, false, -PI * 0.5)

	func _draw_dashed_rect(box: Rect2, col: Color, dash: float, gap: float) -> void:
		var step: float = dash + gap
		var x: float = box.position.x
		while x < box.end.x:
			var x2: float = minf(x + dash, box.end.x)
			draw_line(Vector2(x, box.position.y), Vector2(x2, box.position.y), col, 1.5)
			draw_line(Vector2(x, box.end.y), Vector2(x2, box.end.y), col, 1.5)
			x += step
		var y: float = box.position.y
		while y < box.end.y:
			var y2: float = minf(y + dash, box.end.y)
			draw_line(Vector2(box.position.x, y), Vector2(box.position.x, y2), col, 1.5)
			draw_line(Vector2(box.end.x, y), Vector2(box.end.x, y2), col, 1.5)
			y += step

	func _draw_stain(box: Rect2, index: int) -> void:
		# ÖLDÜRÜCÜ ISLAK KIRMIZI BOYA: göbek hitbox'a (box.grow(-2)) tam oturur, süs kenarı aşmaz!
		var core: Rect2 = box.grow(-2.0)
		if core.size.x <= 2.0 or core.size.y <= 2.0:
			return
		# Yumuşak tehlike halesi (çok dar, keskin sınırı bulanıklaştırmaz)
		draw_rect(core.grow(2.5), Color(RetroUI.ACCENT_RED, 0.22 + 0.08 * sin(_clock * 6.0 + float(index))))
		draw_rect(core.grow(1.5), RetroUI.INK_BLACK)
		draw_rect(core, RetroUI.ACCENT_RED)
		# Islak derinlik gölgesi (koyu kırmızı göbek)
		var inner: Rect2 = core.grow(-3.0)
		if inner.size.x > 4.0 and inner.size.y > 4.0:
			draw_rect(inner, RetroUI.PEN_RED.lerp(RetroUI.ACCENT_RED, 0.52))
		# Parlak ıslak yansıma şeritleri ("KIRMIZI HÂLÂ ISLAK!")
		var sheen_y: float = core.position.y + 5.0
		draw_rect(Rect2(core.position.x + 4.0, sheen_y, maxf(4.0, core.size.x - 10.0), 2.5), Color(RetroUI.STICKER, 0.72))
		if core.size.y > 24.0:
			draw_rect(Rect2(core.position.x + 5.0, core.position.y + 11.0, 2.5, minf(26.0, core.size.y * 0.35)), Color(RetroUI.STICKER, 0.58))
		# Hareketli ıslak boya dalgası (içinde kayan parlak çizgiler)
		var bands: int = maxi(1, int(core.size.y / 34.0))
		for b in bands:
			var t: float = fposmod(_clock * 0.38 + float(b) / float(bands) + float(index) * 0.21, 1.0)
			var wy: float = lerpf(core.position.y + 6.0, core.end.y - 6.0, t)
			var ww: float = maxf(6.0, core.size.x * 0.45)
			var wx: float = core.position.x + (core.size.x - ww) * (0.25 + 0.5 * fposmod(float(b) * 0.43 + float(index) * 0.3, 1.0))
			draw_rect(Rect2(wx, wy, ww, 2.0), Color(RetroUI.BEVEL_LIGHT, 0.38 * sin(t * PI)))
		# boya_damla (6 kare): tavandan sarkanlarda alt kenarda damlar, zeminden yükselenlerde üst yüzeyden sıçrar
		var hanging: bool = core.position.y <= track.area.position.y + 12.0 or index == 1
		var drop_count: int = clampi(int(core.size.x / 52.0), 1, 4)
		for d in drop_count:
			var dx: float = core.position.x + core.size.x * (float(d) + 0.5) / float(drop_count)
			var drop_frame: int = int(_clock * 7.0 + float(index * 3 + d * 2)) % 6
			var dy: float = (core.end.y - 6.0 + 2.5 * sin(_clock * 3.5 + float(d))) if hanging else (core.position.y + 10.0 - 2.0 * sin(_clock * 3.5 + float(d)))
			_stamp("boya_damla", drop_frame, Vector2(dx, dy), W3Art.PX * 0.56, Color.WHITE)

	func _draw_crosses(box: Rect2) -> void:
		# Müze güvenlik bariyeri / kırmızı yasak X dişleri: bir bakışta öldürücü
		draw_rect(Rect2(box.position.x, box.position.y - 3.0, box.size.x, 3.0), Color(RetroUI.ACCENT_RED, 0.22 + 0.1 * sin(_clock * 7.0)))
		var count: int = maxi(1, int(box.size.x / 12.0))
		var cell_w: float = box.size.x / float(count)
		for i in count:
			var cell: Rect2 = Rect2(box.position.x + float(i) * cell_w, box.position.y, cell_w - 1.0, box.size.y)
			draw_rect(cell.grow(1.0), RetroUI.INK_BLACK)
			draw_rect(cell, RetroUI.ACCENT_RED)
			draw_rect(Rect2(cell.position, Vector2(cell.size.x, 1.5)), RetroUI.ACCENT_RED.lightened(0.45))
			# Üstte keskin tehlike dişi
			var mid_x: float = cell.get_center().x
			draw_colored_polygon(PackedVector2Array([
				Vector2(mid_x - 3.0, cell.position.y),
				Vector2(mid_x + 3.0, cell.position.y),
				Vector2(mid_x, cell.position.y - 3.0),
			]), RetroUI.ACCENT_RED)
			var mid: Vector2 = cell.get_center()
			draw_line(mid - Vector2(2.4, 2.4), mid + Vector2(2.4, 2.4), RetroUI.STICKER, 1.6)
			draw_line(mid - Vector2(2.4, -2.4), mid + Vector2(2.4, -2.4), RetroUI.STICKER, 1.6)

	func _draw_gate(near: Rect2) -> void:
		var foot: Vector2 = track.spot(4.0, 0.0)
		if not Rect2(foot - Vector2(110, 110), Vector2(220, 130)).intersects(near):
			return
		var open_gate: bool = track.game != null and track.is_unlocked()
		if not open_gate:
			var shut: Rect2 = track.slab(0.0, 96.0, 8.0, 96.0)
			draw_rect(shut.grow(1.0), RetroUI.INK_BLACK)
			for i in 8:
				draw_rect(Rect2(shut.position + Vector2(0.0, float(i) * 12.0), Vector2(8.0, 12.0)), RetroUI.ACCENT_AMBER if i % 2 == 0 else RetroUI.INK_BLACK)
			var need_id: String = str(track.info.get("need", ""))
			var move_name: String = str(W3Tracks.MOVES.get(need_id, {}).get("name", need_id))
			var giver: int = W3Tracks.giver(need_id)
			var back_x: float = foot.x - float(track.side) * 74.0
			_sign_plate(Vector2(back_x, foot.y - 92.0), "KİLİTLİ: " + move_name)
			if giver >= 0:
				_sign_plate(Vector2(back_x, foot.y - 74.0), "önce " + str(W3Tracks.data(giver).name))
			return
		for x_off: float in [-26.0, 26.0]:
			draw_rect(Rect2(foot + Vector2(x_off - 2.0, -66.0), Vector2(4.0, 66.0)), RetroUI.INK_BLACK)
			draw_rect(Rect2(foot + Vector2(x_off - 1.0, -65.0), Vector2(2.0, 65.0)), RetroUI.ACCENT_AMBER if not is_canvas else RetroUI.WOOD)
			draw_circle(foot + Vector2(x_off, -67.0), 3.2, RetroUI.INK_BLACK)
			draw_circle(foot + Vector2(x_off, -67.0), 2.0, RetroUI.ACCENT_AMBER if not is_canvas else RetroUI.SHIELD_BLUE)
		_banner(foot + Vector2(0.0, -66.0), "BAŞLA", RetroUI.ACCENT_GREEN)

	func _draw_stops(near: Rect2) -> void:
		for i in track.stops.size():
			var at: Vector2 = track.stops[i]
			if not Rect2(at - Vector2(30, 50), Vector2(60, 60)).intersects(near):
				continue
			var on: bool = track.running and i < track.stop
			var tint: Color = RetroUI.ACCENT_GREEN if on else RetroUI.TEXT_DIM
			var pole_col: Color = RetroUI.ACCENT_AMBER if not is_canvas else RetroUI.WOOD
			# Direk + tepelik
			draw_rect(Rect2(at + Vector2(-2.0, -36.0), Vector2(4.0, 36.0)), RetroUI.INK_BLACK)
			draw_rect(Rect2(at + Vector2(-1.0, -35.0), Vector2(2.0, 35.0)), pole_col)
			draw_circle(at + Vector2(0.0, -37.0), 3.0, RetroUI.INK_BLACK)
			draw_circle(at + Vector2(0.0, -37.0), 1.8, RetroUI.ACCENT_GREEN if on else pole_col)
			# Disket bayrağı
			var wave: float = 1.5 * sin(_clock * 5.0 + at.x) if on else 0.0
			var disk: Rect2 = Rect2(at + Vector2(2.0, -35.0 + wave), Vector2(16.0, 15.0))
			draw_rect(disk.grow(1.0), RetroUI.INK_BLACK)
			draw_rect(disk, tint)
			draw_rect(Rect2(disk.position + Vector2(4.0, 0.0), Vector2(8.0, 5.0)), RetroUI.TEXT_LIGHT)
			draw_rect(Rect2(disk.position + Vector2(3.0, 8.0), Vector2(10.0, 7.0)), RetroUI.STICKER)
			if on:
				draw_rect(Rect2(disk.position + Vector2(5.0, 10.0), Vector2(6.0, 1.5)), RetroUI.PEN_GREEN)
				draw_rect(Rect2(disk.position + Vector2(5.0, 12.5), Vector2(4.0, 1.0)), RetroUI.PEN_GREEN)

	func _draw_goal(near: Rect2) -> void:
		var foot: Vector2 = track.goal
		if not Rect2(foot - Vector2(70, 96), Vector2(140, 110)).intersects(near):
			return
		var post_col: Color = RetroUI.ACCENT_AMBER if not is_canvas else RetroUI.SHIELD_BLUE
		for x_off: float in [-24.0, 24.0]:
			draw_rect(Rect2(foot + Vector2(x_off - 2.0, -64.0), Vector2(4.0, 64.0)), RetroUI.INK_BLACK)
			draw_rect(Rect2(foot + Vector2(x_off - 1.0, -63.0), Vector2(2.0, 63.0)), post_col)
			draw_circle(foot + Vector2(x_off, -65.0), 3.4, RetroUI.INK_BLACK)
			draw_circle(foot + Vector2(x_off, -65.0), 2.2, RetroUI.BEVEL_LIGHT)
		# Dalgalanan damalı şerit
		if is_canvas:
			_stamp("firca_izi", int(_clock * 6.0) % 4, foot + Vector2(0.0, -48.0), W3Art.PX * 0.62, Color.WHITE)
		else:
			_stamp("tablo_raf", 0, foot + Vector2(0.0, -68.0), W3Art.PX * 0.55, Color.WHITE)
		for row in 2:
			for i in 9:
				var wy: float = -62.0 + float(row) * 6.0 + 1.5 * sin(_clock * 4.0 + float(i) * 0.7)
				var cell_col: Color = RetroUI.STICKER if (row + i) % 2 == 0 else RetroUI.INK_BLACK
				draw_rect(Rect2(foot + Vector2(-27.0 + float(i) * 6.0, wy), Vector2(6.0, 6.0)), cell_col)
		var ready: bool = track.running and track.stop == track.stops.size()
		var early: bool = track.running and not ready and track.game != null and track.game.player.position.distance_to(foot) < 90.0
		var word: String = "KAYIT NOKTASI EKSİK" if early else "BİTİR"
		_outlined_word(foot + Vector2(0.0, -76.0 if not is_canvas else -70.0), word, 10, RetroUI.ACCENT_GREEN if ready else RetroUI.ACCENT_AMBER if not early else RetroUI.ACCENT_RED)

	func _draw_gold(near: Rect2) -> void:
		var at: Vector2 = track.gold
		if at == Vector2.INF or not Rect2(at - Vector2(46, 46), Vector2(92, 220)).intersects(near):
			return
		var taken: bool = track.game != null and track.index < track.game.progress.golds.size() and track.game.progress.golds[track.index]
		if taken:
			draw_arc(at, 8.0, 0.0, TAU, 16, Color(RetroUI.ACCENT_AMBER, 0.3), 1.5)
			return
		# Kestirmeyi ele veren incecik altın yaldız ışıltıları (altın kestirmeye doğru ince dikey iz)
		for k in 6:
			var phase: float = fposmod(_clock * 0.55 + float(k) / 6.0, 1.0)
			var dust_at: Vector2 = at + Vector2(sin(_clock * 2.2 + float(k) * 1.9) * 7.0, 130.0 * (1.0 - phase) + 12.0)
			draw_rect(Rect2(dust_at - Vector2.ONE, Vector2(2.0, 2.0)), Color(RetroUI.ACCENT_AMBER, 0.58 * sin(phase * PI)))
		var bob: Vector2 = at + Vector2(0.0, 2.0 * sin(_clock * 2.6))
		for i in 8:
			var way: Vector2 = Vector2.from_angle(_clock * 0.8 + float(i) * TAU / 8.0)
			draw_line(bob + way * 11.0, bob + way * (16.0 + 3.0 * sin(_clock * 4.0 + float(i))), Color(RetroUI.ACCENT_AMBER, 0.75), 1.5)
		var box: Rect2 = Rect2(bob - Vector2(8.0, 8.0), Vector2(16.0, 16.0))
		draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
		draw_rect(box, RetroUI.ACCENT_AMBER)
		draw_rect(Rect2(box.position, Vector2(16.0, 2.0)), RetroUI.BEVEL_LIGHT)
		draw_line(bob + Vector2(-4.0, 4.0), bob + Vector2(3.0, -3.0), RetroUI.INK_BLACK, 2.0)
		draw_colored_polygon(PackedVector2Array([bob + Vector2(5.0, -5.0), bob + Vector2(-1.0, -5.0), bob + Vector2(5.0, 1.0)]), RetroUI.INK_BLACK)

	func _draw_bits(near: Rect2) -> void:
		var sheet: String = "leke" if is_canvas else "yaldiz"
		for i in track.bits.size():
			var bit: Dictionary = track.bits[i]
			var at: Vector2 = bit.at
			if not bit.taken and near.has_point(at):
				var pos: Vector2 = at + Vector2(0.0, 1.5 * sin(_clock * 3.0 + float(i)))
				_stamp(sheet, int(_clock * 8.0 + float(i)) % 4, pos, W3Art.PX, Color.WHITE)
				# Hafif parıltı tiki
				if int(_clock * 4.0 + float(i) * 1.7) % 5 == 0:
					var sp: Vector2 = pos + Vector2(-5.0, -5.0)
					draw_line(sp - Vector2(2.0, 0.0), sp + Vector2(2.0, 0.0), RetroUI.BEVEL_LIGHT, 1.0)
					draw_line(sp - Vector2(0.0, 2.0), sp + Vector2(0.0, 2.0), RetroUI.BEVEL_LIGHT, 1.0)

	func _draw_copies(near: Rect2) -> void:
		if track.game == null or track.index >= track.game.progress.tapes.size() or track.index >= track.game.progress.laps.size():
			return
		var page: Texture2D = W3Art.texture("disket")
		if page == null:
			return
		for copy: Dictionary in track.copies():
			var at: Vector2 = copy.at
			if not near.has_point(at):
				continue
			var kind: int = int(copy.kind)
			var pose: int = int(copy.pose)
			var face: float = float(copy.face)
			var squash: float = float(copy.squash)
			var from: Rect2 = W3Art.cell("disket", pose)
			var sc: Vector2 = Vector2(face, 1.0 - 0.35 * squash) * W3Art.PX
			var tint: Color = Color(COPY_TINTS[kind % COPY_TINTS.size()], 0.85)
			var mid: Vector2 = at - Vector2(0.0, 44.0 * absf(sc.y))
			draw_set_transform(mid, 0.0, sc)
			draw_texture_rect_region(page, Rect2(-from.size * 0.5, from.size), from, tint)
			draw_set_transform(Vector2.ZERO)

	func _draw_signs(near: Rect2) -> void:
		for item in _signs:
			var at: Vector2 = item.at
			if not Rect2(at - Vector2(140, 30), Vector2(280, 60)).intersects(near):
				continue
			var words: String = W3Lines.fill(str(item.text))
			_sign_plate(at, words)

	func _sign_plate(at: Vector2, words: String) -> void:
		var wide: float = BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 16.0
		var box: Rect2 = Rect2((at - Vector2(wide * 0.5, 8.0)).round(), Vector2(wide, 16.0))
		draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
		if is_canvas:
			draw_rect(box, RetroUI.HEADER_DARK)
			draw_rect(Rect2(box.position, Vector2(wide, 1.5)), RetroUI.SHIELD_BLUE)
			# Üstte iki küçük koli bandı kulağı (tavan çizgisine taşmayacak kadar alçak)
			for tx: float in [box.position.x + 6.0, box.end.x - 16.0]:
				draw_rect(Rect2(tx, box.position.y - 2.0, 10.0, 3.0), RetroUI.CARDBOARD)
		else:
			# Ukala müze künyesi: koyu plaka + pirinç üst çizgi + köşe vidaları
			draw_rect(box, RetroUI.HEADER_DARK)
			draw_rect(Rect2(box.position, Vector2(wide, 1.5)), RetroUI.ACCENT_AMBER)
			draw_rect(Rect2(box.position.x, box.end.y - 1.0, wide, 1.0), RetroUI.PEN_GOLD)
			for rx: float in [box.position.x + 2.5, box.end.x - 4.0]:
				draw_rect(Rect2(rx, box.position.y + 3.0, 1.5, 1.5), RetroUI.ACCENT_AMBER)
				draw_rect(Rect2(rx, box.end.y - 4.5, 1.5, 1.5), RetroUI.ACCENT_AMBER)
		draw_string(BOLD, box.position + Vector2(8.0, 12.0), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, RetroUI.TEXT_LIGHT)

	func _banner(at: Vector2, words: String, tint: Color) -> void:
		var box: Rect2 = Rect2((at - Vector2(30.0, 9.0)).round(), Vector2(60.0, 17.0))
		draw_rect(box.grow(1.5), RetroUI.INK_BLACK)
		draw_rect(box, tint)
		draw_rect(Rect2(box.position, Vector2(60.0, 2.0)), tint.lightened(0.45))
		var wide: float = BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
		draw_string(BOLD, (at + Vector2(-wide * 0.5, 4.0)).round(), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, RetroUI.INK_BLACK)

	func _outlined_word(at: Vector2, words: String, size: int, tint: Color) -> void:
		var wide: float = BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var spot: Vector2 = (at - Vector2(wide * 0.5, 0.0)).round()
		draw_string_outline(BOLD, spot, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 3, RetroUI.INK_BLACK)
		draw_string(BOLD, spot, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)

	func _stamp(sheet_name: String, frame: int, where: Vector2, scale_px: float = W3Art.PX, tint: Color = Color.WHITE, flip_h: bool = false, rot: float = 0.0) -> void:
		var page: Texture2D = W3Art.texture(sheet_name)
		if page == null:
			return
		var total: int = SHEET_FRAMES.get(sheet_name, 1)
		var idx: int = posmod(frame, total)
		var cell_w: float = page.get_width() / float(total)
		var cell_h: float = page.get_height()
		var src: Rect2 = Rect2(cell_w * idx, 0.0, cell_w, cell_h)
		var dst_size: Vector2 = Vector2(cell_w, cell_h) * scale_px
		if rot != 0.0 or flip_h:
			draw_set_transform(where, rot, Vector2(-1.0 if flip_h else 1.0, 1.0))
			draw_texture_rect_region(page, Rect2(-dst_size * 0.5, dst_size), src, tint)
			draw_set_transform(Vector2.ZERO)
		else:
			draw_texture_rect_region(page, Rect2(where - dst_size * 0.5, dst_size), src, tint)

	func _stamp_scaled(sheet_name: String, frame: int, where: Vector2, scale_xy: Vector2, tint: Color = Color.WHITE, rot: float = 0.0) -> void:
		var page: Texture2D = W3Art.texture(sheet_name)
		if page == null:
			return
		var total: int = SHEET_FRAMES.get(sheet_name, 1)
		var idx: int = posmod(frame, total)
		var cell_w: float = page.get_width() / float(total)
		var cell_h: float = page.get_height()
		var src: Rect2 = Rect2(cell_w * idx, 0.0, cell_w, cell_h)
		var dst_size: Vector2 = Vector2(cell_w * scale_xy.x, cell_h * scale_xy.y)
		draw_set_transform(where, rot, Vector2.ONE)
		draw_texture_rect_region(page, Rect2(-dst_size * 0.5, dst_size), src, tint)
		draw_set_transform(Vector2.ZERO)
