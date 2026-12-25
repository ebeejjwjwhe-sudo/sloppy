extends Control
## Bittekin'in eski hayatı: her film art arda planlardan oluşur, tıklayınca sıradaki plana geçilir.
## Yeni film = FILMS kaydı. Yeni plan = `_draw_<ad>` fonksiyonu; hepsi planın kendi saati _t'den çizilir.
## Çizgi mürekkep: figürler bittekin_ink.gd, mekânlar bittekin_sets.gd. Işık, hava ve hareket buradadır.

signal finished

const BAR := 40.0
const DARK := Color("2a1712")
const GLOW := Color("f7dca0")
## title: ad kartı. shots: [plan, süre, altyazı, varyant].
const FILMS := {
	"byte": {"title": "BÖLÜM 1: SEKİZ", "shots": [
		["village", 3.8, "SEKTÖR SIFIR KÖYÜ. KİMSENİN BAŞI KAŞINMAZDI."],
		["shop", 4.2, "ADIM TEKİN'Dİ. KÖYÜN BERBERİYDİM."],
		["door", 4.6, "BİR GECE KAPI ÇALDI. SEKİZ MÜŞTERİ. HİÇBİRİNİN SAÇI YOKTU."],
		["byte", 4.4, "SEKİZİNİ DE TARADIM. SEKİZİ DE BİTTİ."],
		["dawn", 4.4, "SABAH KÖY BANA YENİ BİR AD VERDİ: BİT-TEKİN.", "crowd"],
	]},
	"war": {"title": "BÖLÜM 2: 4096", "shots": [
		["march", 4.4, "KARDEŞLERİ İNTİKAMA GELDİ. HEPSİ BİRDEN."],
		["stand", 4.0, "KÖY KAÇTI. BEN DÜKKÂNI KAPATMADIM."],
		["war", 4.2, "TARAK BİR KEZ İNDİ."],
		["dawn", 4.2, "AKŞAMA SAYACAK BİR ŞEY KALMAMIŞTI."],
		["village", 3.8, "KAZANDIM. AMA KÖYE KİMSE GERİ DÖNMEDİ.", "empty"],
	]},
	"duel": {"title": "BÖLÜM 3: USTAM", "shots": [
		["master", 4.4, "TARAK TUTMAYI BANA USTAM ÖĞRETTİ."],
		["turn", 4.2, "BİR SABAH ALTI BACAKLA UYANDI."],
		["eyes", 3.4, "AMA GÖZLERİ HÂLÂ BENİ TANIYORDU."],
		["duel", 4.4, "TEK BİR ŞEY İSTEDİ: YARIM BIRAKMA."],
		["kneel", 4.8, "YÜZÜMDEKİ YARA ONDAN HATIRA. KALBİMDEKİ DE."],
	]},
	"last": {"title": "BÖLÜM 4: SON BİT", "shots": [
		["last", 4.6, "DÜNYADA TEK BİR BİT KALMIŞTI. O GÜN DOĞUM GÜNÜYDÜ."],
		["raise", 3.8, "BU TARAK HİÇ YARIM İŞ BIRAKMAMIŞTI."],
		["eyes", 3.0, "GÖZÜNÜN İÇİNE BAKTIM. BAKMAYACAKTIM.", "bug"],
		["mercy", 5.4, "KESEMEDİM. SAÇIMA KOYDUM. HÂLÂ ORADA OTURUYOR."],
	]},
	"fall": {"title": "BÖLÜM 5: TERLİK", "shots": [
		["broken", 4.0, "YARIM KALAN İŞ TARAĞI ORTADAN KIRDI."],
		["tree", 7.0, "BİR AĞACIN DİBİNE OTURDUM. BEŞ DAKİKA DİYE."],
		["wake", 5.2, "UYANDIĞIMDA KİM OLDUĞUMU UNUTMUŞTUM. BİR DE TERLİĞİM YOKTU."],
	]},
	"jars": {"title": "ARA SAHNE: KAVANOZ", "shots": [
		["shelf", 4.8, "HER BİRİNDEN BİR HATIRA SAKLADIM. SEKİZ KAVANOZ."],
		["shelf", 3.8, "SONUNCUSU BOŞ. ONU BAŞKA YERDE SAKLIYORUM.", "empty"],
	]},
	"gift": {"title": "ARA SAHNE: HEDİYE", "shots": [
		["gift", 4.8, "KAPIMA BİR HEDİYE BIRAKTILAR. ÜSTÜNDE 'BİT YOK' YAZIYORDU."],
		["byte", 4.4, "VARDI."],
	]},
	"baby": {"title": "ARA SAHNE: YENİLGİ", "shots": [
		["baby", 4.8, "BEN DE BİR KEZ YENİLDİM. BİT DOKUZ AYLIKTI."],
		["village", 3.6, "ÜÇ GÜN DÜKKÂNDAN ÇIKMADIM.", "empty"],
	]},
	"rematch": {"title": "ARA SAHNE: RÖVANŞ", "shots": [
		["baby", 5.0, "ERTESİ GÜN AYNI BEBEK GELDİ. YİNE YENİLDİM.", "again"],
	]},
}
## World 2'nin filmleri (td_lines.gd TOPICS). F2 panelindeki liste yalnızca FILMS'i gösterir.
const FILMS_2 := {
	"found_1": {"title": "ARA SAHNE: KOKU", "shots": [
		["found", 5.0, "ŞEHRİN KANALINDA BİR ŞEY PARLADI. SONRA KAYBOLDU.", "far"],
	]},
	"found": {"title": "BÖLÜM 6: ÖBÜR TEK", "shots": [
		["wake", 3.2, "O DERE HER ŞEYİ BİR YERE GÖTÜRÜRDÜ."],
		["found", 5.4, "MEĞER BİR HURDALIĞIN DİBİNE. TOZUN İÇİNE."],
		["reunion", 5.2, "İKİ TEK. KIRK YIL SONRA. YAN YANA."],
	]},
}
const TITLE_TIME := 2.0
const Ink := preload("res://scripts/bittekin_ink.gd")
const Sets := preload("res://scripts/bittekin_sets.gd")
const LAMP := Color("f2b04c")
const BONE := Color("f1e4c6")
const BLOOD := Color("c22a20")
const INKED := Color("0b0910")
## Planların ses anları: [sn, ses]. "/" ile başlayan film sesidir (AudioManager.play_film).
const CUES := {
	"byte": [[0.8, "slash"], [1.12, "slash"], [1.44, "slash"], [1.76, "slash"], [2.3, "near"]],
	"door": [[0.15, "/slap"], [0.45, "/slap"], [0.9, "/loom"]], "war": [[1.9, "slash"], [2.0, "shatter"]], "duel": [[1.55, "near"], [2.05, "slash"]],
	"broken": [[1.5, "shatter"]], "raise": [[1.5, "/crash"]], "turn": [[1.2, "/loom"], [2.4, "threat"]], "march": [[0.2, "/loom"]],
	"kneel": [[0.1, "/rain"]], "last": [[0.1, "/rain"]], "mercy": [[0.7, "/box"], [2.9, "gift"]], "gift": [[2.6, "/snap"]], "baby": [[1.2, "/slap"]]}
## Köydeki pencereler (bittekin_sets.gd _s_evler): x, y, genişlik, yükseklik.
const WINDOWS := [[12, 252, 14, 18], [44, 250, 14, 18], [96, 228, 13, 17], [122, 256, 13, 17], [204, 258, 14, 16], [410, 262, 13, 15], [478, 230, 14, 18], [506, 254, 14, 18], [574, 248, 15, 18], [612, 250, 15, 18], [292, 264, 26, 20]]

var playing := false
var _film: Array = []
var _shot := -1
var _scene := ""
var _kind := ""
var _caption := ""
var _title := ""
var _t := 0.0
var _length := 1.0
var _cue := 0
var _blip := 0
var _camera := Transform2D.IDENTITY
## Kurulması süren parçalar: ad kartı ekrandayken kare kare hazırlanır, film takılmaz.
const PIECES := ["tarak:altin", "tekin:dur", "pelerin:dur", "tekin:kes", "pelerin:kes", "tekin:diz", "pelerin:diz", "tekin:bos", "bit:yuru0", "bit:yuru1", "bit:kork", "bit:kork#ust", "bit:kork#alt", "bit:yuru0#ust", "bit:yuru0#alt", "bit:yuru1#ust", "bit:yuru1#alt", "bit:bebek", "bit:agla", "sapka", "terlik", "usta:insan", "usta:bocek", "usta:bocek#ust", "usta:bocek#alt", "usta_kol", "tarak:altin#ust", "tarak:altin#alt",
	"s_ay", "s_dag", "s_evler", "s_ondam", "s_dukkan", "s_musteri", "s_kapi", "s_tepe", "s_ova", "s_agac", "s_yaprak", "s_goz:usta", "s_goz:tekin", "s_goz:bit", "s_yumruk", "s_kavanoz", "s_pasta", "s_hediye", "s_kapak"]
var _warm := 0
static var _halo: GradientTexture2D
static var _edge: GradientTexture2D


func _ready() -> void:
	hide()
	size = Vector2(640, 360)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	RenderingServer.canvas_item_set_custom_rect(get_canvas_item(), true, Rect2(-900, -900, 2600, 2300))
	if _halo == null:
		_halo = _round([Color.WHITE, Color(1, 1, 1, 0.38), Color(1, 1, 1, 0.0)], [0.0, 0.4, 1.0])
		_edge = _round([Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0.02, 0.0, 0.02, 0.78)], [0.0, 0.52, 1.0])


static func _round(tints: Array, spots: Array) -> GradientTexture2D:
	var ramp := Gradient.new()
	ramp.colors = PackedColorArray(tints)
	ramp.offsets = PackedFloat32Array(spots)
	var out := GradientTexture2D.new()
	out.gradient = ramp
	out.fill = GradientTexture2D.FILL_RADIAL
	out.fill_from = Vector2(0.5, 0.5)
	out.fill_to = Vector2(0.5, 0.0)
	out.width = 256
	out.height = 256
	return out


## World 2 kendi filmlerini ekler (td/td_flashback.gd).
func _film_data(id: String) -> Dictionary:
	return FILMS[id] if FILMS.has(id) else FILMS_2[id]


func _cue_list() -> Array:
	return CUES.get(_scene, []) if _kind != "again" else []


func play(id: String) -> void:
	var film := _film_data(id)
	_title = film.title
	_film = [["title", TITLE_TIME, ""]] + (film.shots as Array)
	_shot = -1
	playing = true
	show()
	AudioManager.play_guide("lock")
	AudioManager.play_mood("saga")
	_next()


func _next() -> void:
	_shot += 1
	if _shot >= _film.size():
		stop()
		finished.emit()
		return
	var shot: Array = _film[_shot]
	_scene = shot[0]
	_length = shot[1]
	_caption = shot[2]
	_kind = shot[3] if shot.size() > 3 else ""
	_t = 0.0
	_blip = 0
	_cue = 0
	queue_redraw()


func stop() -> void:
	if playing:
		AudioManager.stop_mood()
		# Müzik kutusu ve yağmur ayrı kanalda çalar: film kapanınca onlar da sussun.
		AudioManager.stop_film()
	playing = false
	hide()


## Sıradaki plana geçer. Yanlışlıkla çift tıklayan planı kaçırmasın.
func skip() -> void:
	if playing and _t > 0.4:
		AudioManager.stop_film()
		_next()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		skip()


func _process(delta: float) -> void:
	if not playing:
		return
	if _warm < PIECES.size() * 2:
		Ink.piece(PIECES[_warm / 2], _warm % 2)
		_warm += 1
	_t += delta
	var cues := _cue_list()
	while _cue < cues.size() and _t >= float(cues[_cue][0]):
		var sound: String = cues[_cue][1]
		_cue += 1
		if sound.begins_with("/"):
			AudioManager.play_film(sound.substr(1))
			if sound in ["/stamp", "/crash"]:
				GameManager.request_screen_shake.emit(4.0, 0.15)
		else:
			AudioManager.play_guide(sound)
			if sound in ["slash", "shatter"]:
				GameManager.request_screen_shake.emit(5.0, 0.2)
	var typed := int(maxf(0.0, _t - 0.25) * 30.0)
	if typed < _caption.length() and typed / 5 != _blip:
		_blip = typed / 5
		AudioManager.play_guide("serious")
	queue_redraw()
	if _t >= _length:
		_next()


# ---------------------------------------------------------------- yardımcılar

func _part(from: float, to: float) -> float:
	return clampf((_t - from) / (to - from), 0.0, 1.0)


func _ease(from: float, to: float) -> float:
	return smoothstep(from, to, _t)


func _pose(at: Vector2, zoom: Vector2, turn := 0.0) -> void:
	draw_set_transform_matrix(_camera * Transform2D(turn, zoom, 0.0, at))


func _rest() -> void:
	draw_set_transform_matrix(_camera)


## Kamera: a noktasından b noktasına, yakınlık za -> zb. depth < 1 uzak katman demektir (az kayar).
func _look(a: Vector2, za: float, b: Vector2, zb: float, on: float, depth := 1.0) -> void:
	var zoom := lerpf(za, zb, on)
	zoom = 1.0 + (zoom - 1.0) * (0.5 + 0.5 * depth)
	var spot := Vector2(320, 180).lerp(a.lerp(b, on), depth)
	_camera = Transform2D(0.0, Vector2.ONE * zoom, 0.0, Vector2(320, 180) - spot * zoom)
	_rest()


## Mürekkep parçası (bittekin_ink.gd, bittekin_sets.gd).
func _put(id: String, at := Vector2.ZERO, zoom := 1.0, turn := 0.0, flip := false, tint := Color.WHITE, squash := Vector2.ONE) -> void:
	draw_set_transform_matrix(_camera * Transform2D(turn, Vector2(-zoom if flip else zoom, zoom) * squash, 0.0, at))
	draw_mesh(Ink.piece(id, int(_t * 7.0) % 2), null, Transform2D.IDENTITY, tint)
	_rest()


## Gençliği: pelerin, altın tarak, gövde. swing INF: tarak elinde değil.
func _tekin(pose: String, feet: Vector2, zoom: float, swing: float, flip := false, tint := Color.WHITE, turn := 0.0) -> void:
	var stand := _camera * Transform2D(turn, Vector2(-zoom if flip else zoom, zoom), 0.0, feet)
	var beat := int(_t * 7.0) % 2
	if pose != "bos":
		var blow := Transform2D(0.03 * sin(_t * 3.1), Vector2(1.0 + 0.05 * sin(_t * 4.3), 1.0 + 0.03 * sin(_t * 5.7)), 0.06 * sin(_t * 3.7), Vector2.ZERO)
		draw_set_transform_matrix(stand * blow)
		draw_mesh(Ink.piece("pelerin:" + pose, beat), null, Transform2D.IDENTITY, tint)
	if swing != INF:
		draw_set_transform_matrix(stand * Transform2D(swing, Vector2.ONE * 0.5, 0.0, {"dur": Vector2(36, -70), "kes": Vector2(82, -72), "diz": Vector2(40, -41), "bos": Vector2(24, -30)}[pose]))
		draw_mesh(Ink.piece("tarak:altin", beat), null, Transform2D.IDENTITY, tint)
	draw_set_transform_matrix(stand)
	draw_mesh(Ink.piece("tekin:" + pose, beat), null, Transform2D.IDENTITY, tint)
	_rest()


## Bit. split > 0 ise ikiye ayrılır.
func _louse(mood: String, feet: Vector2, zoom: float, split := 0.0, tint := Color.WHITE) -> void:
	if split <= 0.0:
		_put("bit:" + mood, feet, zoom, 0.0, false, tint)
		return
	var gone := Color(tint, tint.a * (1.0 - split * split))
	_put("bit:%s#ust" % mood, feet + Vector2(34, -26 + 60 * split) * split * zoom, zoom, 0.9 * split, false, gone)
	_put("bit:%s#alt" % mood, feet + Vector2(-20, 8) * split * zoom, zoom, -0.35 * split, false, gone)


func _glow(at: Vector2, reach: float, tint: Color, flat := 1.0) -> void:
	draw_texture_rect(_halo, Rect2(at - Vector2(reach, reach * flat), Vector2(reach, reach * flat) * 2.0), false, tint)


func _sky(top: Color, low: Color) -> void:
	draw_polygon(PackedVector2Array([Vector2(-200, -160), Vector2(840, -160), Vector2(840, 400), Vector2(-200, 400)]), PackedColorArray([top, top, low, low]))


func _ground(y: float, tint := DARK) -> void:
	draw_rect(Rect2(-200, y, 1040, 500 - y), tint)


func _rain(tint := Color(0.75, 0.85, 1.0, 0.34)) -> void:
	for i in 90:
		var near := 0.5 + 0.5 * fmod(i * 0.618, 1.0)
		var y := fposmod(i * 53.0 + _t * 640.0 * near, 460.0) - 40.0
		var x := fposmod(i * 97.3 - y * 0.24, 760.0) - 60.0
		draw_line(Vector2(x, y), Vector2(x - 5 * near, y + 22 * near), Color(tint, tint.a * near), 1.4 * near)
	# Yerde sıçrayan damlalar.
	for i in 22:
		var age := fmod(_t * 2.2 + i * 0.37, 1.0)
		var at := Vector2(fmod(i * 131.7 + floorf(_t * 2.2 + i * 0.37) * 61.0, 660.0), 292 + (i * 29) % 50)
		draw_set_transform_matrix(_camera * Transform2D(0.0, Vector2(1.0, 0.35), 0.0, at))
		draw_arc(Vector2.ZERO, 2.0 + 9.0 * age, 0, TAU, 14, Color(tint, 0.5 * (1.0 - age)), 1.2)
	_rest()


func _wind(tint := Color(0.97, 0.86, 0.63, 0.3)) -> void:
	for i in 16:
		var gust := fposmod(i * 97.0 + _t * (340.0 + 30.0 * (i % 4)), 860.0) - 110.0
		var y := 60.0 + i * 15.0 + 5.0 * sin(_t * 2.0 + i)
		draw_polyline(PackedVector2Array([Vector2(gust, y), Vector2(gust + 26, y - 2), Vector2(gust + 62, y + 1)]), tint, 1.2)


func _motes(count: int, tint: Color, rise := 14.0) -> void:
	for i in count:
		var at := Vector2(fposmod(i * 83.0 + 16.0 * sin(_t * 0.8 + i), 660.0) - 10.0, fposmod(i * 47.0 - _t * rise * (0.6 + 0.5 * (i % 3)), 380.0) - 10.0)
		draw_circle(at, 1.0 + 0.5 * (i % 3), Color(tint, tint.a * (0.5 + 0.5 * sin(_t * 2.0 + i))))


func _speed(at: Vector2, hole: float, tint: Color, count := 40) -> void:
	Ink.rays(self, at, hole, tint, count, _t)


func _slash(from: Vector2, to: Vector2, width: float, on: float, tint := Color.WHITE, bend := 0.12) -> void:
	Ink.slash(self, from, to, width, on, tint, bend)


func _flash(at: float, long := 0.12, tint := Color.WHITE) -> void:
	var on := _part(at, at + long)
	if on > 0.0 and on < 1.0 and SettingsManager.get_value(&"flash"):
		draw_rect(Rect2(-200, -200, 1040, 800), Color(tint, tint.a * (1.0 - on)))


func _shout(text: String, at: Vector2, size_px: int, turn: float, tint := BONE) -> void:
	_pose(at, Vector2.ONE, turn)
	draw_string_outline(RetroUI.TITLE_FONT, Vector2(-200, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 400, size_px, 12, INKED)
	draw_string(RetroUI.TITLE_FONT, Vector2(-200, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 400, size_px, tint)
	_rest()


# ---------------------------------------------------------------- planlar

func _draw() -> void:
	if not playing:
		return
	_camera = Transform2D.IDENTITY
	_look(Vector2(320, 180), 1.0, Vector2(320, 180), 1.06, _t / _length)
	call("_draw_" + _scene)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	_draw_film()


func _draw_title() -> void:
	draw_rect(Rect2(-200, -200, 1040, 800), Color("0a0608"))
	_glow(Vector2(320, 130), 250.0, Color(LAMP, 0.22 * _part(0.0, 0.8)))
	_put("tarak:altin", Vector2(320, 178), 0.72, 0.05 * sin(_t * 1.6) - 0.5 * pow(1.0 - _part(0.0, 0.5), 3.0), false, Color(1, 1, 1, _part(0.0, 0.3)))
	_slash(Vector2(120, 214), Vector2(530, 60), 9.0, _part(0.35, 0.8))
	draw_string(RetroUI.TITLE_FONT, Vector2(0, 278), _title, HORIZONTAL_ALIGNMENT_CENTER, 640, 28, Color(BONE, _part(0.4, 0.8)))
	draw_string(RetroUI.TITLE_FONT, Vector2(0, 298), "BİTTEKİN'İN ESKİ HAYATI", HORIZONTAL_ALIGNMENT_CENTER, 640, 11, Color(BLOOD.lightened(0.2), _part(0.7, 1.2)))


# Ay'dan köye inen kamera.
func _draw_village() -> void:
	var empty := _kind == "empty"
	var on := _ease(0.0, _length * 0.85)
	var top := Color("14101f") if empty else Color("1c1430")
	var low := Color("3a3448") if empty else Color("8a4a3c")
	var a := Vector2(400, 96)
	var b := Vector2(322, 200)
	_look(a, 1.12, b, 1.16, on, 0.15)
	_sky(top, low)
	for i in 60:
		draw_circle(Vector2(fmod(i * 131.7, 700.0) - 20.0, fmod(i * 47.3, 190.0) - 30.0), 0.7 + 0.5 * (i % 3), Color(BONE, 0.35 + 0.35 * sin(_t * 3.0 + i * 2.0)))
	_glow(Vector2(470, 84), 210.0, Color(0.98, 0.86, 0.6, 0.30))
	_put("s_ay", Vector2(470, 84), 0.82, 0.0, false, Color(0.72, 0.76, 0.9) if empty else Color.WHITE)
	for i in 5:
		var x := fposmod(i * 170.0 + _t * (5.0 + i), 860.0) - 110.0
		_pose(Vector2(x, 78 + (i * 37) % 80), Vector2(1.0, 0.13))
		draw_circle(Vector2.ZERO, 90.0, Color(top.lerp(low, 0.35), 0.55))
	_rest()
	_look(a, 1.12, b, 1.16, on, 0.45)
	_put("s_dag")
	_look(a, 1.12, b, 1.16, on)
	_ground(298, Color("120b10"))
	_put("s_evler")
	for i in WINDOWS.size():
		var w: Array = WINDOWS[i]
		var box := Rect2(w[0], w[1], w[2], w[3])
		if empty:
			draw_rect(box, Color("0a070c"))
			draw_line(box.position + Vector2(-3, 3), box.end + Vector2(3, -4), Color("5a3a28"), 3.0)
			if i % 2:
				draw_line(box.position + Vector2(-3, box.size.y - 2), box.position + Vector2(box.size.x + 3, 2), Color("4a2e20"), 3.0)
			continue
		var lit := 0.85 + 0.15 * sin(_t * 9.0 + i * 3.0) * sin(_t * 5.3 + i)
		_glow(box.get_center(), 30.0, Color(LAMP, 0.42 * lit))
		draw_rect(box, Color(1.0, 0.82, 0.45, lit))
		draw_line(box.position + Vector2(box.size.x * 0.5, 0), box.position + Vector2(box.size.x * 0.5, box.size.y), INKED, 1.6)
		draw_line(box.position + Vector2(0, box.size.y * 0.45), box.position + Vector2(box.size.x, box.size.y * 0.45), INKED, 1.6)
	# Berber direği.
	draw_rect(Rect2(384, 246, 11, 40), INKED)
	draw_rect(Rect2(386, 248, 7, 36), BONE)
	for i in 5:
		var y := 248.0 + fposmod(i * 9.0 + (0.0 if empty else _t * 16.0), 36.0)
		draw_line(Vector2(386, minf(y + 3.0, 283.0)), Vector2(393, minf(y, 283.0)), BLOOD, 3.0)
	if empty:
		_wind(Color(0.8, 0.82, 0.95, 0.28))
		for i in 12:
			var leaf := Vector2(fposmod(i * 71.0 + _t * 150.0, 760.0) - 60.0, 250 + 40 * sin(_t * 2.0 + i * 1.7))
			_pose(leaf, Vector2.ONE, _t * 5.0 + i)
			draw_colored_polygon(PackedVector2Array([Vector2(-4, 0), Vector2(0, -2.5), Vector2(4, 0), Vector2(0, 2.5)]), Color("8a5a3a"))
		_rest()
	else:
		# Bacalardan duman.
		for i in 24:
			var age := fmod(_t * 0.28 + i * 0.083, 1.0)
			var from: Vector2 = [Vector2(136, 158), Vector2(588, 176), Vector2(236, 196)][i % 3]
			draw_circle(from + Vector2(24.0 * age + 6.0 * sin(age * 7.0 + i), -90.0 * age), 3.0 + 13.0 * age, Color(0.62, 0.5, 0.52, 0.3 * (1.0 - age)))
	_look(a, 1.12, b, 1.16, on, 1.5)
	_put("s_ondam", Vector2(0, 14))


# Aynadan bakış: müşterinin sırtı önde, Tekin aynada.
func _draw_shop() -> void:
	_look(Vector2(330, 196), 1.02, Vector2(318, 172), 1.22, _ease(0.0, _length))
	_put("s_dukkan")
	var sway := 18.0 * sin(_t * 1.5)
	# Yansıma: ayna çerçevesinin içinde kalır.
	_glow(Vector2(330 + sway * 0.5, 96), 120.0, Color(LAMP, 0.5))
	_tekin("dur", Vector2(292, 292), 1.42, 0.62 + 0.3 * sin(_t * 4.4), false, Color(0.8, 0.88, 0.95))
	draw_rect(Rect2(196, 245, 250, 14), Color("8a5a22"))
	draw_line(Vector2(196, 246), Vector2(446, 246), Color("e8b04a"), 2.0)
	draw_rect(Rect2(-60, 259, 760, 42), Color("4a2a1a"))
	draw_line(Vector2(-60, 259), Vector2(700, 259), INKED, 3.0)
	_put("s_musteri")
	for i in 9:
		var a := PI + PI * i / 8.0
		var wild := (1.0 - _part(0.6, 3.2)) * 20.0 * absf(sin(i * 4.1))
		var root := Vector2(320, 208) + Vector2.from_angle(a) * 22.0
		draw_line(root, Vector2(320, 208) + Vector2.from_angle(a + 0.1 * sin(_t * 4.0 + i)) * (32.0 + wild), INKED, 7.0)
	for i in 14:
		var fall := fmod(_t * 0.55 + i * 0.29, 1.0)
		_pose(Vector2(286 + i * 5 + 9.0 * sin(_t * 3.0 + i), 196 + 120 * fall), Vector2.ONE, _t * 4.0 + i)
		draw_line(Vector2(-4, 0), Vector2(4, 1), Color(INKED, 1.0 - fall), 1.8)
	_rest()
	# Sallanan lamba.
	var lamp := Vector2(320 + sway, 26)
	draw_colored_polygon(PackedVector2Array([lamp + Vector2(-16, 6), lamp + Vector2(16, 6), Vector2(560 + sway * 2, 400), Vector2(90 + sway * 2, 400)]), Color(LAMP, 0.10))
	draw_line(Vector2(320, -40), lamp, INKED, 3.0)
	draw_colored_polygon(PackedVector2Array([lamp + Vector2(-6, -10), lamp + Vector2(6, -10), lamp + Vector2(22, 6), lamp + Vector2(-22, 6)]), Color("5a1512"))
	draw_circle(lamp + Vector2(0, 7), 7, Color("ffe6a0"))
	_glow(lamp + Vector2(0, 8), 70.0, Color(LAMP, 0.55))
	_motes(20, Color(LAMP, 0.5))


# Kapı aralanır; ay ışığı içeri uzanır, sekiz gölge ayakta.
func _draw_door() -> void:
	var on := _ease(0.4, _length)
	_look(Vector2(320, 190), 1.0, Vector2(320, 176), 1.32, on)
	_sky(Color("16243a"), Color("7fa0c4"))
	_glow(Vector2(320, 150), 190.0, Color(0.85, 0.94, 1.0, 0.75))
	var open := _ease(0.7, 1.5)
	for i in 8:
		var come := _ease(1.0 + 0.12 * i, 1.7 + 0.12 * i)
		var back := i >= 4
		_louse("yuru%d" % (int(_t * 6.0 + i) % 2 if come < 1.0 else 0), Vector2(252 + (i % 4) * 46 + (12 if back else 0), (288 if not back else 262) - 26 * (1.0 - come)), 0.62 if not back else 0.52, 0.0, Color(0.05, 0.06, 0.1, come))
	# Yerde uzayan ışık ve gölgeler.
	_ground(300, Color("0b0708"))
	var spread := 70.0 * open
	draw_colored_polygon(PackedVector2Array([Vector2(320 - 88 * open - 1, 300), Vector2(320 + 88 * open + 1, 300), Vector2(320 + 150 + spread * 2, 440), Vector2(320 - 150 - spread * 2, 440)]), Color(0.55, 0.72, 0.9, 0.42 * open))
	for i in 4:
		var x := 252.0 + i * 46.0
		var lean := (x - 320.0) * 1.5
		draw_colored_polygon(PackedVector2Array([Vector2(x - 12, 300), Vector2(x + 12, 300), Vector2(x + 34 + lean, 440), Vector2(x - 34 + lean, 440)]), Color(0.03, 0.02, 0.04, 0.8 * _part(1.4, 2.0)))
	# İki kanat.
	var knock := 3.0 * sin(_t * 60.0) if _t < 0.6 and fmod(_t, 0.3) < 0.13 else 0.0
	for side: int in [-1, 1]:
		var hinge := 320.0 + side * 88.0
		var wide := 88.0 * (1.0 - 0.9 * open)
		draw_colored_polygon(PackedVector2Array([Vector2(hinge + knock, 80), Vector2(hinge - side * wide + knock, 80 - 10 * open), Vector2(hinge - side * wide + knock, 302 + 22 * open), Vector2(hinge + knock, 302)]), Color("2b1610"))
		draw_line(Vector2(hinge - side * wide + knock, 80 - 10 * open), Vector2(hinge - side * wide + knock, 302 + 22 * open), Color("9fc4e0", 0.8), 2.0)
	_put("s_kapi")
	# Gözler tek tek yanar.
	for i in 8:
		var wake := _part(2.0 + 0.2 * i, 2.1 + 0.2 * i)
		if wake > 0.0:
			var back := i >= 4
			var at := Vector2(252 + (i % 4) * 46 + (12 if back else 0), (288 if not back else 262) - 64 * (0.62 if not back else 0.52))
			_glow(at, 22.0 * wake, Color(1.0, 0.75, 0.2, 0.55))
			_eyes(at, 0.62, wake * (0.1 if fmod(_t + i * 0.61, 2.3) < 0.09 else 1.0), Color("ffc21e"))
	_look(Vector2(320, 190), 1.0, Vector2(320, 176), 1.32, on, 1.35)
	_tekin("dur", Vector2(104, 392), 2.1, 0.25 + 0.75 * _ease(3.4, 4.1), false, Color(0.09, 0.07, 0.1))
	if _t > 3.9:
		_glow(Vector2(330, 150), 70.0 * sin(PI * _part(3.9, 4.5)), Color(1, 1, 1, 0.9), 0.2)


func _eyes(at: Vector2, zoom: float, open: float, tint := Color("ffd84a")) -> void:
	for side: int in [-1, 1]:
		var spot := at + Vector2(side * 10, 0) * zoom
		var tall := 5.0 * open * zoom
		draw_colored_polygon(PackedVector2Array([spot + Vector2(-side * 6 * zoom, tall * 0.7), spot + Vector2(-side * 5 * zoom, -tall * 0.5), spot + Vector2(side * 8 * zoom, -tall * 1.3), spot + Vector2(side * 6 * zoom, tall * 0.8)]), tint)
		draw_line(spot - Vector2(0, tall), spot + Vector2(0, tall * 0.8), INKED, 1.8 * zoom)


# Sekiz çizgi roman karesi; tarak birinden ötekine geçer.
func _draw_byte() -> void:
	draw_rect(Rect2(-200, -200, 1040, 800), INKED)
	var fall := _ease(2.55, 3.35)
	for i in 8:
		var cut := 0.8 + 0.16 * i
		var dead := _t >= cut
		var age := _t - cut
		var x := 12.0 + i * 78.0
		var lean := 10.0
		var drop := 520.0 * pow(clampf(fall * 1.35 - 0.05 * i, 0.0, 1.0), 2.0) if dead else 0.0
		var jump := 5.0 * maxf(0.0, 1.0 - age * 7.0) if dead else 0.0
		var box := PackedVector2Array([Vector2(x + lean, 50 + drop - jump), Vector2(x + 70 + lean, 50 + drop - jump), Vector2(x + 70 - lean, 308 + drop - jump), Vector2(x - lean, 308 + drop - jump)])
		var paper := Color("b9482a") if not dead else (Color.WHITE if age < 0.07 else BLOOD)
		draw_polygon(box, PackedColorArray([paper.darkened(0.55), paper.darkened(0.4), paper, paper.darkened(0.15)]) if not dead else PackedColorArray([paper, paper, paper.darkened(0.25), paper.darkened(0.25)]))
		var feet := Vector2(x + 34, 262 + drop)
		var split := clampf(age / 1.1, 0.0, 0.92) if dead else 0.0
		_louse("kork" if _t > cut - 0.35 and not dead else "yuru%d" % (int(_t * 6.0 + i) % 2), feet, 0.72, split, Color(0.05, 0.03, 0.05) if dead and age < 0.07 else Color.WHITE)
		_slash(Vector2(x - 26, 232 + drop), Vector2(x + 96, 110 + drop), 12.0, clampf(age / 0.34, 0.0, 1.0) if dead else 0.0)
		draw_polyline(box + PackedVector2Array([box[0]]), INKED, 4.0)
		draw_string_outline(RetroUI.TITLE_FONT, Vector2(x + 8, 88 + drop), "0" if dead else "1", HORIZONTAL_ALIGNMENT_CENTER, 60, 30, 9, INKED)
		draw_string(RetroUI.TITLE_FONT, Vector2(x + 8, 88 + drop), "0" if dead else "1", HORIZONTAL_ALIGNMENT_CENTER, 60, 30, BONE if dead else LAMP)
	var run := _part(0.7, 2.1)
	if run > 0.0 and run < 1.0:
		_tekin("kes", Vector2(lerpf(-80, 700, run), 296), 1.15, 1.2 + 0.9 * sin(_t * 20.0))
	# Sonra karanlıkta tek başına.
	var alone := _ease(3.0, 3.5)
	if alone > 0.0:
		_glow(Vector2(320, 200), 300.0, Color(BLOOD, 0.75 * alone))
		_digits(Vector2(320, 230), Vector2(560, 160), _part(3.0, 4.4), 40, BONE)
		_tekin("dur", Vector2(304, 312), 1.45, 0.3, false, Color(Color(0.35, 0.2, 0.22).lerp(Color.WHITE, _part(3.3, 3.8)), alone))


# crowd: köy sevinir. Yoksa savaşın sabahı, külde tek başına.
func _draw_dawn() -> void:
	var crowd := _kind == "crowd"
	if crowd:
		_look(Vector2(320, 176), 1.3, Vector2(320, 172), 1.0, _ease(0.0, _length))
		_sky(Color("a8432a"), Color("ffd98a"))
		var sun := Vector2(320, 190)
		for i in 18:
			var a := i * TAU / 18.0 + _t * 0.12
			draw_colored_polygon(PackedVector2Array([sun, sun + Vector2.from_angle(a) * 700.0, sun + Vector2.from_angle(a + TAU / 36.0) * 700.0]), Color(1.0, 0.93, 0.66, 0.26))
		_glow(sun, 230.0, Color(1.0, 0.95, 0.75, 0.9))
		draw_circle(sun, 86, Color("fff3c8"))
		_put("s_tepe")
		_tekin("dur", Vector2(312, 268), 1.35, 0.12 + 0.05 * sin(_t * 2.0))
		for row in 2:
			for i in 12:
				var hop := 10.0 * absf(sin(_t * 5.0 + i * 1.9 + row))
				var head := Vector2(-6 + i * 58 + row * 26, 300 - hop + row * 34)
				var tone := Color("3a1712") if row == 0 else INKED
				draw_circle(head, 14, tone)
				draw_colored_polygon(PackedVector2Array([head + Vector2(-20, 70), head + Vector2(-16, 18), head + Vector2(16, 18), head + Vector2(20, 70)]), tone)
				for side: int in [-1, 1]:
					draw_line(head + Vector2(side * 13, 24), head + Vector2(side * 21, -18 + 6 * sin(_t * 9.0 + i)), tone, 7.0)
				if (i + row) % 3 == 0:
					_put("tarak:altin", head + Vector2(21, -18), 0.2, 0.2 * sin(_t * 9.0 + i), false, Color(0.25, 0.1, 0.08) if row == 0 else Color(0.12, 0.08, 0.1))
		for i in 26:
			_pose(Vector2(fposmod(i * 61.0 + 20 * sin(_t + i), 680.0) - 20.0, fposmod(i * 37.0 + _t * 46.0, 400.0) - 20.0), Vector2.ONE, _t * 3.0 + i)
			draw_rect(Rect2(-3, -1.5, 6, 3), [BLOOD, BONE, LAMP][i % 3])
		_rest()
		return
	_look(Vector2(300, 200), 1.3, Vector2(330, 180), 1.0, _ease(0.0, _length))
	_sky(Color("1a0c12"), Color("9a2f1e"))
	_glow(Vector2(410, 214), 240.0, Color(1.0, 0.36, 0.16, 0.6))
	draw_circle(Vector2(410, 214 + 4 * _t), 70, Color("e8482a"))
	for i in 6:
		_pose(Vector2(320, 176 + i * 13), Vector2(1.0, 0.05))
		draw_circle(Vector2(sin(i * 3.0) * 160, 0), 230, Color(0.12, 0.05, 0.08, 0.35))
	_rest()
	_put("s_ova")
	for i in 11:
		var spot := Vector2(16 + i * 62, 300 + (i * 23) % 40)
		_put("bit:kork", spot, 0.34 + 0.1 * (i % 3), PI + 0.4 * sin(i * 4.0), false, Color(0.09, 0.04, 0.05))
	_tekin("dur", Vector2(330, 304), 0.95, 0.35, false, Color(0.16, 0.08, 0.1))
	# Tepede dönen kargalar, yağan kül.
	for i in 5:
		var a := _t * 0.8 + i * 1.26
		var at := Vector2(410, 96) + Vector2(cos(a) * 120, sin(a) * 26)
		var flap := 6.0 * sin(_t * 9.0 + i)
		draw_polyline(PackedVector2Array([at + Vector2(-11, -flap), at, at + Vector2(11, -flap)]), INKED, 2.6)
	for i in 70:
		draw_circle(Vector2(fposmod(i * 83.0 + 14.0 * sin(_t + i), 680.0) - 20.0, fposmod(i * 41.0 + _t * 28.0, 400.0) - 20.0), 1.0 + 0.5 * (i % 3), Color(0.8, 0.66, 0.62, 0.6))

## Parçayı ikiye ayrılmış basar (split 0..1).
func _halve(id: String, feet: Vector2, zoom: float, split: float, tint := Color.WHITE, flip := false) -> void:
	var gone := Color(tint, tint.a * (1.0 - split * split))
	_put(id + "#ust", feet + Vector2(30, 40.0 * split) * split * zoom, zoom, 0.7 * split, flip, gone)
	_put(id + "#alt", feet + Vector2(-16, 6) * split * zoom, zoom, -0.18 * split, flip, gone)


## Biten her şey sıfırlara ve birlere dağılır.
func _digits(at: Vector2, spread: Vector2, gone: float, count: int, tint := GLOW) -> void:
	for i in count:
		var a := clampf((gone - fmod(i * 0.377, 0.55)) / 0.45, 0.0, 1.0)
		if a > 0.0 and a < 1.0:
			var spot := at + Vector2((fmod(i * 0.417, 1.0) - 0.5) * spread.x + 22.0 * sin(_t * 2.4 + i), (fmod(i * 0.239, 1.0) - 0.5) * spread.y - 150.0 * a)
			draw_string(RetroUI.TITLE_FONT, spot, str(i % 2), HORIZONTAL_ALIGNMENT_LEFT, -1, 11 + 5 * (i % 3), Color(tint, tint.a * sin(a * PI)))


## Darbe karesi: kâğıt beyazı, düz siyah, tek kırmızı iz.
func _impact(from: Vector2, to: Vector2, at: Vector2) -> void:
	_camera = Transform2D(0.0, Vector2(randf_range(-5, 5), randf_range(-4, 4)))
	_rest()
	var bright: bool = SettingsManager.get_value(&"flash")
	draw_rect(Rect2(-200, -200, 1040, 800), BONE if bright else BLOOD.darkened(0.45))
	_speed(at, 130.0, INKED, 52)
	_slash(from, to, 44.0, 0.3, BLOOD if bright else BONE, 0.07)


# Göz bebekleri; s_goz mekânının üstüne biner.
func _pupils(who: String, human := 1.0) -> void:
	for side: int in [-1, 1]:
		var at := Vector2(320 + side * 138, 184)
		if who == "bit":
			at += Vector2(-side * 10 + 1.5 * sin(_t * 9.0), 14)
			draw_circle(at, 50, Color("5a2a18"))
			draw_circle(at, 42, INKED)
			_put("tarak:altin", at + Vector2(4, 22), 0.24, 0.3)
			draw_circle(at + Vector2(-18, -20), 12, Color.WHITE)
			draw_circle(at + Vector2(16, 20), 5, Color(1, 1, 1, 0.8))
		else:
			at += Vector2(side * 6, -3)
			draw_circle(at, 31, Color("b5651d") if who == "usta" else Color("3a5a70"))
			_pose(at, Vector2(lerpf(0.2, 0.72, human), 1.0))
			draw_circle(Vector2.ZERO, 27, INKED)
			_rest()
			draw_circle(at + Vector2(10, -11), 6, Color(1, 1, 1, 0.35 + 0.6 * human))


# Perdeyi göze daraltan siyah şeritler.
func _squint(power: float) -> void:
	draw_set_transform_matrix(Transform2D.IDENTITY)
	draw_rect(Rect2(0, 0, 640, BAR + 62.0 * power), Color.BLACK)
	draw_rect(Rect2(0, 360 - BAR - 46.0 * power, 640, BAR + 46.0 * power), Color.BLACK)


# ---------------------------------------------------------------- 4096

# Arkadan öne bit sıraları. split: ikiye ayrılma, shade: siyaha çalma.
func _crowd(first: int, near: float, split: float, warm: Color) -> void:
	for row in range(first, 6):
		var depth := (row + near) / 6.0
		var y := 200.0 + 150.0 * depth * depth
		var zoom := 0.15 + 1.2 * depth * depth
		var tone := warm.lerp(Color(0.1, 0.05, 0.07), clampf(depth * 1.1, 0.0, 1.0))
		draw_rect(Rect2(-200, y - 3.0, 1040, 400), tone.darkened(0.35))
		var step := 60.0 * zoom + 7.0
		for i in int(760.0 / step) + 1:
			var fall := clampf(split * 1.7 - 0.7 * fmod(i * 0.618 + row * 0.3, 1.0), 0.0, 1.0)
			var hop := 7.0 * zoom * absf(sin(_t * 8.0 + i * 1.7 + row)) if split <= 0.0 else 0.0
			var feet := Vector2(-60.0 + (i + 0.5 * (row % 2)) * step, y + 8.0 * zoom - hop)
			if row < 2:
				if fall < 1.0:
					draw_circle(feet - Vector2(0, 40) * zoom, 30.0 * zoom, Color(tone.darkened(0.5), 1.0 - fall))
			elif fall < 1.0:
				_louse("yuru%d" % (int(_t * 8.0 + i) % 2), feet, zoom, fall, tone.lightened(0.25))
			if fall <= 0.0:
				_eyes(feet - Vector2(0, 64) * zoom, zoom * 1.1, 0.1 if fmod(_t + i * 0.37 + row * 0.7, 2.6) < 0.09 else 1.0, Color("ffc21e"))


func _draw_march() -> void:
	var near := _t / _length
	var stomp := pow(absf(sin(_t * 5.0)), 8.0)
	_look(Vector2(320, 176), 1.0, Vector2(320, 196), 1.16, _ease(0.0, _length))
	_camera.origin.y += 4.0 * stomp * near
	_rest()
	_sky(Color("14060a"), Color("b5321d"))
	_glow(Vector2(320, 200), 380.0, Color(1.0, 0.45, 0.18, 0.7), 0.55)
	draw_circle(Vector2(320, 196), 78, Color("ffb056"))
	_crowd(0, near, 0.0, Color(0.55, 0.18, 0.12))
	for i in 30:
		var age := fmod(_t * 0.9 + i * 0.37, 1.0)
		draw_circle(Vector2(fmod(i * 97.0, 700.0) - 30.0, 330.0 - 60.0 * age), 10.0 + 26.0 * age, Color(0.35, 0.12, 0.08, 0.16 * (1.0 - age)))
	var count := int(4096.0 * _ease(0.2, 2.9))
	var full := maxf(0.0, 1.0 - absf(_t - 3.0) * 4.0)
	draw_set_transform_matrix(Transform2D(0.0, Vector2.ONE * (1.0 + 0.25 * full), 0.0, Vector2(320, 108)))
	draw_string_outline(RetroUI.TITLE_FONT, Vector2(-200, 0), str(count), HORIZONTAL_ALIGNMENT_CENTER, 400, 58, 14, INKED)
	draw_string(RetroUI.TITLE_FONT, Vector2(-200, 0), str(count), HORIZONTAL_ALIGNMENT_CENTER, 400, 58, BONE)
	_rest()


# Dev toz dalgasının altında küçücük bir adam ve AÇIK tabelası.
func _draw_stand() -> void:
	var near := _t / _length
	_look(Vector2(170, 236), 1.7, Vector2(320, 180), 1.0, _ease(0.2, _length * 0.75))
	_sky(Color("5a2318"), Color("f0ad58"))
	_glow(Vector2(60, 250), 300.0, Color(1.0, 0.92, 0.65, 0.65))
	_put("s_ova")
	var wall := 600.0 - 150.0 * near
	for layer in 3:
		var tone: Color = [Color("a04a26"), Color("5c2217"), Color("1d0a0c")][layer]
		for i in 30:
			var y := -60.0 + i * 13.0
			var lean := 150.0 * pow(1.0 - clampf(y / 330.0, 0.0, 1.0), 1.5)
			draw_circle(Vector2(wall - lean + layer * 30.0 + 22.0 * sin(i * 2.3 + _t * 1.4 + layer), y), 40.0 + 14.0 * sin(i * 3.7 + layer), tone)
		draw_colored_polygon(PackedVector2Array([Vector2(wall - 120 + layer * 34, -80), Vector2(900, -80), Vector2(900, 330), Vector2(wall + 10 + layer * 34, 330)]), tone)
	for i in 22:
		var spot := Vector2(wall - 40 + (i % 5) * 50 + 40.0 * (i / 5) * 0.3, 20 + int(i / 5.0) * 58 + 18 * sin(i * 2.0))
		_eyes(spot, 0.7 + 0.25 * (i % 3), 0.1 if fmod(_t + i * 0.43, 2.4) < 0.1 else 1.0, Color("ffc21e"))
	# Tabela: dükkân açık.
	draw_line(Vector2(222, 252), Vector2(222, 296), INKED, 4.0)
	_pose(Vector2(222, 250), Vector2.ONE, 0.09 * sin(_t * 7.0))
	draw_rect(Rect2(-27, -13, 54, 24), INKED)
	draw_rect(Rect2(-24, -10, 48, 18), BONE)
	draw_string(RetroUI.TITLE_FONT, Vector2(-24, 5), "AÇIK", HORIZONTAL_ALIGNMENT_CENTER, 48, 13, BLOOD)
	_rest()
	_pose(Vector2(140, 296), Vector2(1.0, 0.2))
	draw_colored_polygon(PackedVector2Array([Vector2(-10, 0), Vector2(16, 0), Vector2(150, 90), Vector2(96, 100)]), Color(0.05, 0.02, 0.03, 0.6))
	_rest()
	_tekin("dur", Vector2(140, 297), 0.72, 0.3 + 0.4 * _ease(2.4, 3.0))
	_wind()


func _draw_war() -> void:
	if _t >= 1.9 and _t < 2.14:
		_impact(Vector2(-90, 330), Vector2(740, 70), Vector2(420, 190))
		for i in 7:
			_louse("kork", Vector2(250 + i * 66, 300 + 24 * (i % 2)), 0.95, 0.0, Color(0.03, 0.02, 0.03))
		_tekin("kes", Vector2(180, 372), 2.3, 1.6, false, Color(0.03, 0.02, 0.03))
		return
	var after := _t >= 2.14
	if after:
		_look(Vector2(420, 200), 1.3, Vector2(320, 180), 1.0, _ease(2.14, 3.6))
	else:
		_look(Vector2(320, 180), 1.0, Vector2(250, 190), 1.22, _ease(0.6, 1.9))
	_sky(Color("5c1a14"), Color("f2b25c"))
	_glow(Vector2(400, 200), 330.0, Color(1.0, 0.86, 0.5, 0.7))
	draw_circle(Vector2(400, 200), 96, Color("fff0c0"))
	_crowd(1, 0.3 + 0.08 * minf(_t, 1.9), _part(2.2, 3.6) if after else 0.0, Color(0.72, 0.3, 0.16))
	if after:
		_slash(Vector2(-60, 316), Vector2(700, 120), 26.0, _part(2.14, 2.6))
		_digits(Vector2(300, 260), Vector2(620, 130), _part(2.4, 4.4), 60)
		_tekin("kes", Vector2(404, 322), 1.3, 1.9)
	else:
		var dash := _part(1.72, 1.9)
		_tekin("kes" if dash > 0.0 else "dur", Vector2(108 + 200 * dash, 338), 1.75, 0.35 + 1.2 * dash)
		if dash > 0.0:
			_speed(Vector2(480, 200), 190.0, Color(BONE, 0.8), 34)


# ---------------------------------------------------------------- usta

func _master_at(kind: String, feet: Vector2, zoom: float, swing: float, tint := Color.WHITE) -> void:
	_put("usta:" + kind, feet, zoom, 0.0, false, tint)
	if swing != INF:
		_put("tarak:altin", feet + Vector2(-46, -76) * zoom, zoom * 0.5, swing, false, tint)
	_put("usta_kol", feet, zoom, 0.0, true, tint)


func _draw_master() -> void:
	_look(Vector2(320, 190), 1.0, Vector2(300, 178), 1.16, _ease(0.0, _length))
	_put("s_dukkan", Vector2.ZERO, 1.0, 0.0, false, Color(1.0, 0.9, 0.74))
	# Pencereden vuran sabah.
	for i in 3:
		var x := 470.0 + i * 62.0
		draw_colored_polygon(PackedVector2Array([Vector2(x, -40), Vector2(x + 40, -40), Vector2(x - 250, 400), Vector2(x - 320, 400)]), Color(1.0, 0.86, 0.55, 0.13))
	_ground(302, Color("2a160f"))
	draw_colored_polygon(PackedVector2Array([Vector2(180, 306), Vector2(420, 306), Vector2(360, 400), Vector2(60, 400)]), Color(1.0, 0.8, 0.45, 0.16))
	var beat := 0.32 * sin(_t * 2.4)
	_master_at("insan", Vector2(420, 336), 1.55, -0.55 + beat)
	# Çırak ustasını bir an geriden taklit eder.
	_tekin("dur", Vector2(206, 334), 1.02, 0.6 - 0.32 * sin(_t * 2.4 - 0.6))
	_motes(26, Color(1.0, 0.88, 0.6, 0.6), 7.0)
	RetroUI.draw_bubble(self, Vector2(396, 116), "bilek yumuşak, yürek sert evlat." if _t > 1.2 else "")


func _draw_turn() -> void:
	var grow := _ease(0.8, 3.0)
	_look(Vector2(320, 180), 1.0, Vector2(350, 172), 1.16, grow)
	_camera.origin += Vector2(randf_range(-2, 2), randf_range(-1.5, 1.5)) * grow
	_rest()
	_put("s_dukkan", Vector2.ZERO, 1.0, 0.0, false, Color(0.62, 0.42, 0.44).lerp(Color(0.6, 0.16, 0.14), grow))
	var sway := 60.0 * sin(_t * 2.6)
	# Duvardaki gölge ustaya benzemez.
	var shade := Vector2(262 - sway * 0.3, 312 + 40 * grow)
	_put("bit:yuru%d" % (int(_t * 5.0) % 2), shade, 1.4 + 2.3 * grow, 0.0, false, Color(0.02, 0.0, 0.02, 0.92 * grow))
	if grow > 0.3:
		_eyes(shade - Vector2(0, 64.0 * (1.4 + 2.3 * grow)), 1.4 + 2.3 * grow, _part(1.9, 2.1), Color(1.0, 0.3, 0.16, 0.95))
	_ground(302, Color("12080a"))
	var lamp := Vector2(330 + sway, 40)
	draw_colored_polygon(PackedVector2Array([lamp, lamp + Vector2(8, 0), Vector2(560 + sway * 2.0, 400), Vector2(110 + sway * 2.0, 400)]), Color(LAMP, 0.12))
	draw_line(Vector2(330, -40), lamp, INKED, 3.0)
	draw_circle(lamp, 8, Color("ffe6a0"))
	_glow(lamp, 80.0, Color(LAMP, 0.6))
	var changed := _t > 2.4 or (_t > 1.2 and fmod(_t, 0.34) < 0.12)
	_put("usta:bocek" if changed else "usta:insan", Vector2(452 + randf_range(-2, 2) * grow, 338), 1.45)
	_flash(2.4, 0.16, Color(1.0, 0.5, 0.4, 0.9))
	_look(Vector2(320, 180), 1.0, Vector2(350, 172), 1.16, grow, 1.4)
	_tekin("dur", Vector2(92 - 24 * _part(2.4, 2.6), 410), 1.9, 2.7, false, Color(0.12, 0.07, 0.09))


# Yakın plan gözler. bug: son bitin gözleri.
func _draw_eyes() -> void:
	var who := "bit" if _kind == "bug" else "usta"
	_look(Vector2(320, 184), 1.02, Vector2(320, 184), 1.18, _ease(0.0, _length))
	_put("s_goz:" + who)
	# Çizgi göz bebeği bir an insanınki gibi yuvarlaklaşır.
	_pupils(who, _ease(1.0, 1.6) * (1.0 - _ease(2.8, 3.2)))
	for side: int in [-1, 1]:
		var fall := fmod(_t * 0.7 + (0.45 if side > 0 else 0.0), 1.0)
		if who == "bit" or (side > 0 and _t > 1.7):
			var drop := Vector2(320 + side * 168, 236 + 90 * fall * fall)
			draw_line(Vector2(drop.x, 232), drop, Color(0.7, 0.92, 1.0, 0.5), 5.0)
			draw_circle(drop, 7.0, Color("bff0ff"))
			draw_circle(drop + Vector2(-2, -2), 2.0, Color.WHITE)
	_squint(_ease(0.0, 0.5))


func _draw_duel() -> void:
	# 1.5: göz göze. 2.05: tek darbe.
	if _t >= 1.5 and _t < 2.05:
		_look(Vector2(320, 184), 1.1, Vector2(320, 184), 1.3, _part(1.5, 2.05))
		_put("s_goz:tekin")
		_pupils("tekin", 0.8)
		_squint(1.0)
		return
	if _t >= 2.05 and _t < 2.3:
		_impact(Vector2(690, 60), Vector2(-60, 320), Vector2(320, 190))
		_tekin("kes", Vector2(360, 350), 1.9, 1.9, false, Color(0.03, 0.02, 0.03))
		_put("usta:bocek", Vector2(200, 350), 1.7, -0.12, false, Color(0.03, 0.02, 0.03))
		return
	var after := _t >= 2.3
	_look(Vector2(320, 200), 1.12, Vector2(320, 180), 1.0, _part(0.0, 1.5) if not after else 1.0 - 0.8 * _ease(2.3, _length))
	_sky(Color("2a0d16"), Color("f08a3c"))
	_glow(Vector2(320, 236), 330.0, Color(1.0, 0.6, 0.25, 0.8))
	draw_circle(Vector2(320, 236), 104, Color("ffd27a"))
	for i in 5:
		draw_rect(Rect2(200, 256 + i * 9, 240, 2.0 + i), Color("f08a3c"))
	_put("s_ova")
	var near := _ease(0.0, 1.5) * 16.0
	if not after:
		_tekin("dur", Vector2(128 + near, 306), 1.35, 0.5, false, Color(0.34, 0.2, 0.22))
		_put("usta:bocek", Vector2(516 - near, 308), 1.3, 0.0, false, Color(0.4, 0.26, 0.3))
		_eyes(Vector2(516 - near, 308 - 125 * 1.3), 0.8, 1.0, Color("ffd23c"))
		RetroUI.draw_bubble(self, Vector2(506 - near, 116), "yarım bırakma, evlat.")
	else:
		var split := _part(3.0, 4.2)
		if split <= 0.0:
			_put("usta:bocek", Vector2(166, 308), 1.3, 0.0, false, Color(0.4, 0.26, 0.3))
		else:
			_halve("usta:bocek", Vector2(166, 308), 1.3, split, Color(0.4, 0.26, 0.3))
			_digits(Vector2(166, 240), Vector2(110, 150), split, 40)
		_slash(Vector2(300, 170), Vector2(60, 290), 12.0, _part(2.95, 3.3))
		_tekin("kes" if _t < 3.0 else "diz", Vector2(470, 306), 1.35, 1.9 if _t < 3.0 else 2.6, false, Color(0.34, 0.2, 0.22))
	# Yanından geçen yapraklar.
	for i in 18:
		_pose(Vector2(fposmod(i * 67.0 - _t * 130.0, 740.0) - 50.0, fposmod(i * 41.0 + 34.0 * sin(_t * 1.6 + i), 270.0) + 40.0), Vector2.ONE, _t * 4.0 + i)
		draw_colored_polygon(PackedVector2Array([Vector2(-5, 0), Vector2(0, -3), Vector2(5, 0), Vector2(0, 3)]), BLOOD)
	_rest()


func _draw_kneel() -> void:
	_look(Vector2(230, 226), 1.5, Vector2(320, 184), 1.04, _ease(0.0, _length * 0.8))
	_sky(Color("11141f"), Color("46505f"))
	_glow(Vector2(430, 150), 230.0, Color(0.75, 0.86, 1.0, 0.3))
	_put("s_ova", Vector2.ZERO, 1.0, 0.0, false, Color(0.7, 0.9, 1.4))
	var gone := _part(1.8, 4.2)
	if gone < 1.0:
		_put("usta:insan", Vector2(432, 306 - 14 * gone), 1.3, 0.0, false, Color(0.8, 0.9, 1.0, 0.9 * (1.0 - gone)))
	_digits(Vector2(432, 230), Vector2(90, 150), gone, 56, Color("d8ecff"))
	_tekin("diz", Vector2(214, 308), 1.6, 2.62)
	# Taze yara.
	var face := Vector2(214, 308) + Vector2(29, -88) * 1.6
	_slash(face + Vector2(-5, -10), face + Vector2(5, 13), 2.4, 0.15, BLOOD, 0.0)
	for i in 3:
		var fall := fmod(_t * 0.8 + i * 0.33, 1.0)
		draw_circle(face + Vector2(6, 14 + 90 * fall * fall), 2.0, Color(BLOOD, 1.0 - fall))
	RetroUI.draw_bubble(self, Vector2(432, 122), "güzel taradın." if _t > 0.7 and _t < 2.4 else "")
	_rain()


# ---------------------------------------------------------------- son bit

func _party(mood: String, feet: Vector2, zoom: float, tint := Color.WHITE) -> void:
	_louse(mood, feet, zoom, 0.0, tint)
	_put("sapka", feet + Vector2(0, -78) * zoom, zoom, 0.08 * sin(_t * 3.0), false, tint)


# Omuz üstünden: koca karaltının önünde mumunu koruyan küçük bir şapkalı.
func _draw_last() -> void:
	_look(Vector2(320, 190), 1.0, Vector2(420, 210), 1.3, _ease(0.0, _length))
	_sky(Color("11141f"), Color("3c4656"))
	_put("s_ova", Vector2.ZERO, 1.0, 0.0, false, Color(0.7, 0.9, 1.4))
	var flick := 1.0 + 0.08 * sin(_t * 19.0) + 0.05 * sin(_t * 31.0)
	_glow(Vector2(486, 262), 170.0 * flick, Color(1.0, 0.62, 0.22, 0.6))
	_pose(Vector2(470, 304), Vector2(1.0, 0.16))
	draw_circle(Vector2.ZERO, 130.0 * flick, Color(1.0, 0.6, 0.25, 0.22))
	_rest()
	_party("kork", Vector2(436, 306), 1.0)
	_put("s_pasta", Vector2(500, 308), 1.0)
	draw_circle(Vector2(500, 258 + sin(_t * 20.0)), 6.0 * flick, Color("ff8a2a"))
	draw_circle(Vector2(500, 260 + sin(_t * 20.0)), 3.2 * flick, Color("fff0b0"))
	_rain()
	RetroUI.draw_bubble(self, Vector2(424, 196), "abi... mumu beraber üfleyelim mi?" if _t > 1.2 and _t < 4.2 else "")
	_look(Vector2(320, 190), 1.0, Vector2(420, 210), 1.3, _ease(0.0, _length), 1.3)
	_tekin("dur", Vector2(110, 470), 2.9, 2.75, false, Color(0.08, 0.08, 0.13))


# Kalkan tarak, titreyen yumruk, çakan şimşek.
func _draw_raise() -> void:
	var bolt := pow(maxf(0.0, 1.0 - absf(_t - 1.6) * 3.0), 2.0) if SettingsManager.get_value(&"flash") else 0.0
	_look(Vector2(320, 200), 1.0, Vector2(330, 160), 1.12, _ease(0.0, _length))
	_sky(Color("0c0f1a").lerp(Color("9fb0d8"), bolt), Color("343c4c").lerp(Color("e6eefc"), bolt))
	if _t > 1.5 and _t < 1.9:
		var way := PackedVector2Array([Vector2(520, -40), Vector2(486, 50), Vector2(520, 92), Vector2(474, 160), Vector2(500, 190), Vector2(456, 300)])
		draw_polyline(way, Color(0.7, 0.85, 1.0, 0.5), 12.0)
		draw_polyline(way, Color.WHITE, 4.0)
		draw_polyline(PackedVector2Array([Vector2(520, 92), Vector2(566, 140), Vector2(556, 180)]), Color.WHITE, 2.0)
	_rain()
	var rise := _ease(0.0, 1.5)
	var turn := 0.2 + randf_range(-0.025, 0.025) * _ease(1.8, 2.6)
	var hand := Vector2(296, 520 - 224 * rise)
	var lit := Color(0.62, 0.66, 0.8).lerp(Color.WHITE, bolt)
	_put("tarak:altin", hand, 1.36, turn, false, lit)
	_put("s_yumruk", hand, 0.82, turn, false, lit)
	_party("kork", Vector2(530, 306), 0.62, lit)
	_glow(Vector2(552, 280), 50.0, Color(1.0, 0.62, 0.22, 0.5))


func _draw_mercy() -> void:
	var calm := _ease(2.4, 4.2)
	_look(Vector2(320, 190), 1.0, Vector2(292, 172), 1.14, _ease(1.8, _length))
	_sky(Color("1a1e2c").lerp(Color("5a6a8c"), calm), Color("4a4f5c").lerp(Color("f0c48a"), calm))
	draw_colored_polygon(PackedVector2Array([Vector2(180, -60), Vector2(330, -60), Vector2(420, 340), Vector2(120, 340)]), Color(1.0, 0.9, 0.65, 0.2 * calm))
	_put("s_ova")
	# Tarak elinden düşer.
	var drop := _part(0.2, 0.7)
	_put("tarak:altin", Vector2(330, 262 + 44 * drop * drop), 0.75, 0.3 + 1.35 * drop)
	_tekin("bos", Vector2(262, 310), 1.75, INF)
	var walk := _part(0.9, 2.1)
	var leap := _part(2.3, 2.9)
	var head := Vector2(268, 136)
	var at := Vector2(lerpf(560, 396, walk), 312.0 - 7.0 * absf(sin(walk * 20.0)))
	at = at.lerp(head, leap) + Vector2(0, -80.0 * sin(PI * leap))
	_party("kork", at + Vector2(0, 1.5 * sin(_t * 4.0) * leap), lerpf(0.7, 0.36, leap))
	RetroUI.draw_bubble(self, head + Vector2(12, -42), "burası sıcakmış." if _t > 3.4 else "")
	_rain(Color(0.75, 0.85, 1.0, 0.34 * (1.0 - _part(2.4, 3.6))))
	_motes(18, Color(1.0, 0.9, 0.6, 0.7 * calm))


# ---------------------------------------------------------------- terlik

func _draw_broken() -> void:
	_look(Vector2(320, 180), 1.35, Vector2(320, 180), 1.0, _ease(1.5, 2.3))
	draw_rect(Rect2(-200, -200, 1040, 800), Color("121521"))
	_glow(Vector2(320, 190), 320.0, Color(0.4, 0.5, 0.7, 0.45), 0.6)
	for i in 9:
		var ring := fmod(_t * 0.6 + i * 0.31, 1.0)
		_pose(Vector2(60 + i * 66, 190 + 80 * sin(i * 2.7)), Vector2(1.0, 0.4))
		draw_arc(Vector2.ZERO, 66.0 * ring, 0, TAU, 30, Color(0.7, 0.85, 1.0, 0.4 * (1.0 - ring)), 2.0)
	_rest()
	var gap := 1.0 - pow(1.0 - _part(1.5, 2.3), 3.0)
	if gap <= 0.0:
		_put("tarak:altin", Vector2(282, 194) + Vector2(randf_range(-1, 1), 0) * _part(0.6, 1.5), 1.6, 1.2)
		# Çatlak yürür.
		var from := Vector2(330, 160)
		var way := PackedVector2Array([from])
		for i in int(7.0 * _part(0.5, 1.5)):
			way.append(from + Vector2(9.0 * (1 if i % 2 else -1), 8.0 * (i + 1)))
		if way.size() > 1:
			draw_polyline(way, Color.WHITE, 3.0)
	else:
		_put("tarak:altin#ust", Vector2(282 + 44 * gap, 194 - 14 * gap), 1.6, 1.2 + 0.2 * gap)
		_put("tarak:altin#alt", Vector2(282 - 40 * gap, 194 + 16 * gap), 1.6, 1.2 - 0.26 * gap)
		for i in 18:
			var a := i * 2.4
			var far := gap * (40.0 + 130.0 * fmod(i * 0.618, 1.0))
			_pose(Vector2(326, 184) + Vector2(cos(a) * far * 1.4, sin(a) * far * 0.8), Vector2.ONE * (1.4 - gap * 0.6), a + gap * 5.0)
			draw_colored_polygon(PackedVector2Array([Vector2(-6, 2), Vector2(1, -4), Vector2(6, 3)]), [Color("ffd98a"), Color("8a5a22"), Color("dff4ff")][i % 3])
		_rest()
	_flash(1.5, 0.14)
	_rain()


# Kırk yıl: mevsimler hızla döner, kahraman yavaşça bugünkü haline gelir.
func _draw_tree() -> void:
	var years := _ease(0.8, 6.2)
	var season := fmod(years * 16.0, 4.0)
	var leaves := [Color("86b84a"), Color("d8a53a"), Color("c2532a"), Color("e4ecf4")]
	var leaf: Color = leaves[int(season)].lerp(leaves[(int(season) + 1) % 4], smoothstep(0.6, 1.0, fmod(season, 1.0)))
	_look(Vector2(320, 176), 1.0, Vector2(310, 196), 1.2, _ease(0.0, _length))
	var orbit := years * 32.0 + PI
	var day := 0.5 + 0.5 * sin(orbit * 2.0)
	_sky(Color("1a1c34").lerp(Color("5c86b0"), day), Color("6a4a52").lerp(Color("f2c98a"), day))
	var disc := Vector2(320, 290) + Vector2(cos(orbit) * 300.0, -absf(sin(orbit)) * 230.0)
	_glow(disc, 120.0, Color(1.0, 0.9, 0.6, 0.5))
	draw_circle(disc, 22, Color("fff0c0"))
	_put("s_dag", Vector2(0, 40), 1.0, 0.0, false, Color(1.4, 1.3, 1.6))
	_put("s_agac", Vector2.ZERO, 1.0, 0.0, false, Color.WHITE)
	draw_colored_polygon(PackedVector2Array([Vector2(-60, 330), Vector2(120, 306), Vector2(330, 302), Vector2(520, 308), Vector2(700, 330), Vector2(700, 440), Vector2(-60, 440)]), leaf.darkened(0.55))
	var limbs := [Vector2(212, 118), Vector2(262, 84), Vector2(306, 40), Vector2(372, 58), Vector2(420, 30), Vector2(474, 36), Vector2(520, 78), Vector2(566, 92), Vector2(604, 116), Vector2(452, 92), Vector2(340, 96)]
	for i in limbs.size():
		_put("s_yaprak", limbs[i] + Vector2(2.0 * sin(_t * 1.7 + i), 0), 0.95 + 0.35 * years + 0.1 * (i % 3), 0.06 * sin(_t * 2.0 + i), i % 2 == 0, leaf.darkened(0.06 * (i % 3)))
	# Dalların ucundaki kartlar: yetenek ağacının ta kendisi.
	for i in 7:
		if years > i / 7.0:
			var hook := Vector2(232 + i * 56, 122 + 14 * sin(i * 2.2))
			_pose(hook, Vector2.ONE, 0.18 * sin(_t * 2.4 + i))
			draw_line(Vector2.ZERO, Vector2(0, 16), INKED, 1.6)
			draw_rect(Rect2(-9, 15, 18, 20), INKED)
			draw_rect(Rect2(-7, 17, 14, 16), Color("ffe08a"))
			draw_rect(Rect2(-3, 21, 6, 6), [BLOOD, Color("2f7a8a"), Color("5a8a34")][i % 3])
	_rest()
	for i in 16:
		var fall := fmod(_t * 0.4 + i * 0.137, 1.0)
		_pose(Vector2(fmod(i * 79.0, 460.0) + 170 + 26 * sin(_t * 2.0 + i), 90 + 220 * fall), Vector2.ONE, _t * 3.0 + i)
		draw_colored_polygon(PackedVector2Array([Vector2(-4, 0), Vector2(0, -2.5), Vector2(4, 0), Vector2(0, 2.5)]), leaf.darkened(0.1))
	_rest()
	var change := smoothstep(0.45, 0.72, years)
	if change < 1.0:
		_tekin("bos", Vector2(312, 312), 1.05, INF, false, Color(1, 1, 1, 1.0 - change))
	if change > 0.0:
		_pose(Vector2(306, 314), Vector2.ONE * (2.0 / 3.0))
		BittekinArt.stamp(self, "bittekin", BittekinArt.Mug.BLINK, -BittekinArt.FEET, Color(1, 1, 1, change))
		_rest()
		for i in 3:
			draw_string(RetroUI.TITLE_FONT, Vector2(262 - i * 14, 226 - i * 15 - 4 * sin(_t * 3.0)), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 12 + i * 5, Color(BONE, change))
	draw_set_transform_matrix(Transform2D.IDENTITY)
	var year := "YIL %d" % (1 + int(39.0 * years))
	draw_string_outline(RetroUI.TITLE_FONT, Vector2(28, 86), year, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, 10, INKED)
	draw_string(RetroUI.TITLE_FONT, Vector2(28, 86), year, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, BONE)


# Güneşli, salak bir sabah: destan burada biter.
func _draw_wake() -> void:
	_look(Vector2(320, 180), 1.0, Vector2(340, 188), 1.1, _ease(0.0, _length))
	_sky(Color("5fb4d6"), Color("fbeeb4"))
	_glow(Vector2(560, 92), 170.0, Color(1.0, 0.97, 0.7, 0.9))
	draw_circle(Vector2(560, 92), 32, Color("fff6b8"))
	for i in 4:
		var x := fposmod(i * 210.0 + _t * 9.0, 860.0) - 110.0
		for k in 4:
			draw_circle(Vector2(x + k * 22, 84 + 26 * (i % 2) - 7 * (k % 2)), 17, Color(1, 1, 1, 0.75))
	_put("s_dag", Vector2(0, 56), 1.0, 0.0, false, Color(2.6, 3.4, 2.0))
	_ground(270, Color("6f9a42"))
	_put("s_agac", Vector2(-330, -10), 1.0, 0.0, false, Color(1.3, 1.2, 1.1))
	for i in 8:
		_put("s_yaprak", Vector2(-20 + i * 32, 58 + 22 * sin(i * 2.4) + 2 * sin(_t * 2.0 + i)), 1.4, 0.0, i % 2 == 0, Color("8fc24e").darkened(0.08 * (i % 3)))
	# Derede uzaklaşan terlik.
	draw_rect(Rect2(-200, 294, 1040, 90), Color("3f8fc4"))
	draw_line(Vector2(-200, 294), Vector2(840, 294), INKED, 3.0)
	for i in 14:
		var x := fposmod(i * 83.0 + _t * 70.0, 760.0) - 60.0
		draw_line(Vector2(x, 302 + 7 * (i % 4)), Vector2(x + 26, 302 + 7 * (i % 4)), Color(1, 1, 1, 0.55), 2.0)
	_put("terlik", Vector2(330 + 74 * _t, 302 + 3 * sin(_t * 5.0)), 1.15, 0.12 * sin(_t * 3.0))
	var awake := _t > 1.5
	_pose(Vector2(236, 296), Vector2.ONE * (4.0 / 3.0) * Vector2(1.0, 1.0 + 0.12 * sin(PI * _part(1.5, 1.8))), 0.05 * sin(_t * 2.0))
	BittekinArt.stamp(self, "bittekin", BittekinArt.idle(_t) if awake else BittekinArt.Mug.BLINK, -BittekinArt.FEET, Color.WHITE)
	_rest()
	RetroUI.draw_bubble(self, Vector2(334, 130), "höööö... ben kimim?" if awake and _t < 3.4 else ("terliğiiiim!" if _t >= 3.4 else ""))


# Hurdalığın dibi: tozun içinden terlik çıkar. "far" ise yalnızca parıltısı görünür.
func _draw_found() -> void:
	var far := _kind == "far"
	_look(Vector2(320, 170), 1.0, Vector2(320, 214), 1.4 if not far else 1.15, _ease(0.0, _length))
	_sky(Color("07100f"), Color("1f3b36"))
	for i in 12:
		var x := -30.0 + i * 62.0
		var tall := 70.0 + 46.0 * absf(sin(i * 2.7))
		draw_colored_polygon(PackedVector2Array([Vector2(x, 280), Vector2(x + 8, 270 - tall), Vector2(x + 50, 262 - tall), Vector2(x + 58, 280)]), Color("0b1614"))
		draw_line(Vector2(x + 50, 262 - tall), Vector2(x + 58, 280), Color("3a6a5c", 0.7), 1.6)
		draw_rect(Rect2(x + 16, 280 - tall * 0.6, 4, 4), Color(0.4, 1.0, 0.5, 0.5 + 0.5 * sin(_t * 4.0 + i)))
		var cable := PackedVector2Array()
		for k in 9:
			cable.append(Vector2(x + k * 12.0, -30.0 + (60.0 + 50.0 * absf(sin(i * 1.3))) * sin(PI * k / 8.0)))
		draw_polyline(cable, [Color("5a1c1a"), Color("6a5420"), Color("1c3658")][i % 3], 4.0)
	_ground(272, Color("0e1d1a"))
	draw_colored_polygon(PackedVector2Array([Vector2(296, -40), Vector2(344, -40), Vector2(450, 330), Vector2(190, 330)]), Color(LAMP, 0.2))
	var rise := 0.0 if far else _ease(1.0, 2.6)
	var at := Vector2(320, 276 - 34.0 * rise)
	_glow(at, 60.0 + 70.0 * rise, Color(LAMP, 0.5))
	if far:
		var wink := absf(sin(_t * 1.8)) * (1.0 - _part(3.2, 3.8))
		for i in 4:
			var ray := Vector2.from_angle(i * PI * 0.5 + 0.2)
			draw_colored_polygon(PackedVector2Array([at + ray * 34.0 * wink, at + ray.orthogonal() * 3.0, at - ray.orthogonal() * 3.0]) if wink > 0.05 else PackedVector2Array([at, at + Vector2(1, 0), at + Vector2(0, 1)]), Color(1.0, 0.95, 0.75, wink))
	else:
		_put("terlik", at, 1.5 + 0.3 * rise, 0.25 * sin(_t * 1.4))
	for i in 26:
		var x := 214.0 + i * 8.6
		var drop := rise * (18.0 + 40.0 * absf(sin(i * 3.1)))
		draw_circle(Vector2(x + (x - 320.0) * rise * 0.5, 296 + drop + 6.0 * sin(i * 1.9)), 15.0 + 5.0 * sin(i * 2.7), Color("3c4440").lightened(0.07 * (i % 3)))
	_motes(28, Color(LAMP, 0.55))


# İki terlik yan yana, Bittekin bakıyor.
func _draw_reunion() -> void:
	_look(Vector2(320, 180), 1.0, Vector2(350, 206), 1.18, _ease(0.0, _length))
	_sky(Color("d8683a"), Color("ffe0a0"))
	_glow(Vector2(480, 200), 260.0, Color(1.0, 0.95, 0.75, 0.85))
	draw_circle(Vector2(480, 206), 50, Color("fff6d0"))
	_put("s_dag", Vector2(0, 40), 1.0, 0.0, false, Color(3.0, 1.7, 1.3))
	_put("s_ova", Vector2(0, -8), 1.0, 0.0, false, Color(2.6, 2.0, 1.7))
	var meet := _ease(0.6, 2.0)
	_put("terlik", Vector2(404, 296), 1.25, -0.06)
	_put("terlik", Vector2(404 + 74 + 150.0 * (1.0 - meet), 298 - 50.0 * sin(PI * meet)), 1.25, 3.0 * (1.0 - meet) + 0.06)
	if meet >= 1.0:
		for i in 5:
			var up := fmod(_t * 0.5 + i * 0.21, 1.0)
			draw_string(RetroUI.TITLE_FONT, Vector2(400 + i * 18 + 6.0 * sin(_t * 3.0 + i), 268 - 90 * up), "<3", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(BLOOD, 1.0 - up))
	_pose(Vector2(210, 312), Vector2.ONE * (4.0 / 3.0), 0.03 * sin(_t * 2.0))
	BittekinArt.stamp(self, "bittekin", BittekinArt.Mug.CALM if _t < 3.2 else BittekinArt.idle(_t), -BittekinArt.FEET, Color.WHITE)
	_rest()
	RetroUI.draw_bubble(self, Vector2(300, 140), "...küçülmüş." if _t > 3.2 else "")


# ---------------------------------------------------------------- ara sahneler

func _draw_shelf() -> void:
	var empty := _kind == "empty"
	var on := _ease(0.0, _length)
	_look(Vector2(240, 170), 1.25, Vector2(400, 200), 1.25, on) if not empty else _look(Vector2(420, 210), 1.2, Vector2(508, 226), 1.8, on)
	_put("s_dukkan", Vector2(0, -330), 1.0, 0.0, false, Color(0.4, 0.34, 0.4))
	draw_rect(Rect2(-200, -40, 1040, 420), Color("1f1213"))
	for i in 14:
		draw_line(Vector2(-20 + i * 52, -40), Vector2(-16 + i * 52, 400), Color("150b0c"), 3.0)
	var glow := Vector2(330, 220) if not empty else Vector2(530, 250)
	_glow(glow, 330.0, Color(LAMP, 0.42 + 0.03 * sin(_t * 11.0)))
	for row in 2:
		var y := 168.0 + row * 126.0
		draw_rect(Rect2(-200, y, 1040, 13), Color("6a3b22"))
		draw_line(Vector2(-200, y), Vector2(840, y), Color("c9854a"), 2.0)
		draw_rect(Rect2(-200, y + 13, 1040, 8), INKED)
		for i in 4:
			var n := row * 4 + i
			var at := Vector2(110 + i * 140, y)
			var tint := Color.WHITE if not empty or n == 7 else Color(0.35, 0.33, 0.4)
			if n < 7:
				_louse(["yuru0", "kork", "yuru1", "agla", "yuru0", "bebek", "kork"][n] if fmod(_t + n * 0.7, 2.2) > 0.3 else "yuru1", at + Vector2(0, -6 - 2.0 * absf(sin(_t * 2.0 + n))), 0.62, 0.0, tint)
			else:
				_glow(at + Vector2(0, -34), 60.0, Color(1.0, 0.9, 0.6, 0.3 if not empty else 0.6 + 0.1 * sin(_t * 3.0)))
			_put("s_kavanoz", at, 1.0, 0.0, false, tint)
			draw_string(RetroUI.TITLE_FONT, at + Vector2(-14, -10), str(n + 1), HORIZONTAL_ALIGNMENT_CENTER, 29, 13, Color(INKED, tint.a))
	_motes(18, Color(LAMP, 0.4))


func _draw_gift() -> void:
	var pop := _part(2.6, 3.4)
	_look(Vector2(320, 190), 1.0, Vector2(330, 206), 1.3, _ease(0.0, 2.6) * (1.0 - _part(2.6, 2.8)))
	_sky(Color("0d1322"), Color("2f3f5c"))
	_glow(Vector2(320, 120), 260.0, Color(0.7, 0.82, 1.0, 0.3))
	_put("s_kapi", Vector2(0, -4))
	_ground(298, Color("120a0c"))
	draw_colored_polygon(PackedVector2Array([Vector2(232, 298), Vector2(408, 298), Vector2(500, 420), Vector2(140, 420)]), Color(0.55, 0.7, 0.95, 0.2))
	var jolt := randf_range(-3, 3) * _part(1.0, 2.6) if pop <= 0.0 else 0.0
	var box := Vector2(322 + jolt, 316)
	if pop > 0.0:
		_glow(Vector2(322, 214), 260.0 * pop, Color(1.0, 0.6, 0.2, 0.7 * (1.0 - pop * 0.5)))
		for i in 24:
			var a := -PI + PI * (i + 0.5) / 24.0
			var far := pop * (150.0 + 130.0 * absf(sin(i * 5.3)))
			_put("bit:yuru%d" % (int(_t * 9.0 + i) % 2), Vector2(322, 250) + Vector2.from_angle(a) * far * Vector2(1.5, 1.0), 0.42 + 0.25 * fmod(i * 0.618, 1.0), 0.8 * sin(i * 4.0 + _t * 3.0))
	_put("s_hediye", box, 1.05 + 0.03 * _part(1.0, 2.6) * sin(_t * 26.0))
	_put("s_kapak", box + Vector2(190 * pop, -100 - 210 * sin(PI * 0.6 * pop)), 1.05, 2.8 * pop + 0.03 * sin(_t * 30.0) * _part(1.0, 2.6))
	_look(Vector2(320, 190), 1.0, Vector2(330, 206), 1.3, _ease(0.0, 2.6) * (1.0 - _part(2.6, 2.8)), 1.3)
	_tekin("dur", Vector2(96 - 20 * _part(2.6, 2.75), 408), 2.0, 0.4, false, Color(0.16, 0.13, 0.17))


# Emzikli bit; koca kahraman yerde. again: bu sefer üstünde zıplar.
func _draw_baby() -> void:
	var again := _kind == "again"
	var fall := _part(1.35, 1.7) if not again else 1.0
	var punch := sin(PI * _part(1.05, 1.4)) if not again else 0.0
	_look(Vector2(320, 200), 1.12, Vector2(300, 200), 1.12, _ease(0.0, 1.2))
	_sky(Color("5c1a14"), Color("f2b25c"))
	_glow(Vector2(330, 210), 300.0, Color(1.0, 0.9, 0.6, 0.6))
	if punch > 0.1:
		_speed(Vector2(300, 200), 120.0, Color(BONE, 0.85), 44)
	_put("s_ova")
	_tekin("dur", Vector2(226 - 6 * fall, 306 - 22 * fall), 1.4, INF, false, Color.WHITE, -1.45 * fall)
	var hop := absf(sin(_t * 6.0)) if again else 0.0
	var at := Vector2(424 - 130 * punch, 308 - 60 * punch) if not again else Vector2(128, 262 - 60 * hop)
	_put("bit:bebek", at, 0.72, -0.5 * punch, false, Color.WHITE, Vector2(1.0 + 0.2 * (1.0 - hop), 1.0 - 0.2 * (1.0 - hop)) if again else Vector2.ONE)
	if punch > 0.3 or (again and hop < 0.25):
		_shout("CIYK!" if again else "ŞAK!", Vector2(312, 150) if not again else Vector2(214, 206), 46, -0.12, Color("ffe05a"))
	if fall >= 1.0:
		for i in 5:
			var a := _t * 3.0 + i * TAU / 5.0
			draw_circle(Vector2(54, 236) + Vector2(cos(a) * 30, sin(a) * 9), 3.5, Color("ffe05a"))
	RetroUI.draw_bubble(self, at + Vector2(8, -66), "agu." if _t > 2.2 or again else "")


# ---------------------------------------------------------------- çerçeve

func _draw_film() -> void:
	draw_texture_rect(_edge, Rect2(-90, -60, 820, 480), false)
	var beat := int(_t * 12.0) + _shot * 31
	for i in 7:
		draw_rect(Rect2(fmod(i * 171.3 + beat * 97.7, 640.0), fmod(i * 67.1 + beat * 53.9, 360.0), 1.4, 1.4), Color(BONE, 0.22))
	var fade := maxf(1.0 - _t / 0.22, 1.0 - (_length - _t) / 0.25)
	if fade > 0.0:
		draw_rect(Rect2(0, 0, 640, 360), Color(0.02, 0.01, 0.02, fade))
	draw_rect(Rect2(0, 0, 640, BAR), Color.BLACK)
	draw_rect(Rect2(0, 360 - BAR, 640, BAR), Color.BLACK)
	if _scene != "title":
		draw_string(ThemeDB.fallback_font, Vector2(16, 25), _title, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(GLOW, 0.65))
	draw_string(ThemeDB.fallback_font, Vector2(424, 25), "[tıkla: sonraki sahne]", HORIZONTAL_ALIGNMENT_RIGHT, 200, 9, Color(GLOW, 0.45))
	var shown := _caption.left(int(maxf(0.0, _t - 0.25) * 30.0))
	draw_string(RetroUI.TITLE_FONT, Vector2(0, 345), shown, HORIZONTAL_ALIGNMENT_CENTER, 640, 13, GLOW)
