extends Control
## Bittekin'in (ve bir filmde oyuncunun) eski hayatı: her film art arda planlardan oluşur, tıklayınca sıradaki plana geçilir.
## Yeni film = FILMS kaydı. Yeni plan = `_draw_<ad>` fonksiyonu; hepsi planın kendi saati _t'den çizilir.

signal finished

const BAR := 40.0
const DARK := Color("2a1712")
const RUST := Color("8a4a2a")
const SAND := Color("d99a55")
const GLOW := Color("f7dca0")
const NIGHT := Color("191526")
## Eski film rengi.
const FILM := Color(1.0, 0.86, 0.68)
## Tarağın indiği an.
const CUTS := {"truck": 2.7, "war": 1.9, "byte": 0.8, "duel": 1.7, "broken": 1.5}
## title: ad kartı. shots: [plan, süre, altyazı, varyant].
const FILMS := {
	"dogus": {"title": "ÖNCEKİ HAYAT", "whose": "SENİN HİKÂYEN", "shots": [
		["desk", 5.0, "ÖNCEKİ HAYATINDA HER ŞEYİ ELLE ÇİZERDİN. BEĞENİ: 0."],
		["feed", 5.0, "ONLAR TEK TUŞA BASTI. BEĞENİ: 31 MİLYON."],
		["truck", 4.6, "BİR GECE ESERLERİNİ TAŞIYORDUN. SLOP KAMYONU FREN YAPMAZ."],
		["birth", 5.2, "GÖZÜNÜ SLOPLARIN DÜNYASINDA AÇTIN. BİR DİSKETTE. 1.44 MB."],
		["vow", 6.0, "MADEM ÖYLE: EN İYİ SLOP SEN OLACAKSIN. SONRA DA SONUNCUSU."],
	]},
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

var playing := false
var _film: Array = []
var _shot := -1
var _scene := ""
var _kind := ""
var _caption := ""
var _title := ""
var _whose := ""
var _t := 0.0
var _length := 1.0
var _slashed := false
var _blip := 0
## Her planda yavaşça yaklaşan kamera.
var _camera := Transform2D.IDENTITY


func _ready() -> void:
	hide()
	size = Vector2(640, 360)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func play(id: String) -> void:
	var film: Dictionary = FILMS[id] if FILMS.has(id) else FILMS_2[id]
	_title = film.title
	_whose = film.get("whose", "BİTTEKİN'İN ESKİ HAYATI")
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
	_slashed = false
	queue_redraw()


func stop() -> void:
	if playing:
		AudioManager.stop_mood()
	playing = false
	hide()


## Sıradaki plana geçer. Yanlışlıkla çift tıklayan planı kaçırmasın.
func skip() -> void:
	if playing and _t > 0.4:
		_next()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		skip()


func _process(delta: float) -> void:
	if not playing:
		return
	_t += delta
	if not _slashed and CUTS.has(_scene) and _t >= float(CUTS[_scene]):
		_slashed = true
		AudioManager.play_guide("slash")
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


func _pose(at: Vector2, zoom: Vector2, turn := 0.0) -> void:
	draw_set_transform_matrix(_camera * Transform2D(turn, zoom, 0.0, at))


func _rest() -> void:
	draw_set_transform_matrix(_camera)


# split > 0 ise ortadan ikiye ayrılır, üstü kayar.
func _split(sheet: String, frame: int, at: Vector2, zoom: float, split: float, tint: Color) -> void:
	var fade := Color(tint, tint.a * (1.0 - split * split))
	_pose(at + Vector2(26, -14) * split * zoom, Vector2.ONE * zoom, 0.5 * split)
	BittekinArt.stamp(self, sheet, frame, Vector2.ZERO, fade, Vector2(0, 0.5))
	_pose(at + Vector2(-16, 10) * split * zoom, Vector2.ONE * zoom, -0.25 * split)
	BittekinArt.stamp(self, sheet, frame, Vector2.ZERO, fade, Vector2(0.5, 1))
	_rest()


func _bug(at: Vector2, zoom: float, frame: int, split := 0.0, tint := FILM) -> void:
	if split > 0.0:
		_split("dev_bit", 2, at, zoom, split, tint)
		return
	_pose(at, Vector2.ONE * zoom)
	BittekinArt.stamp(self, "dev_bit", frame, Vector2.ZERO, tint)
	_rest()


# Tarağın o günkü hali: altından, tertemiz. swing INF ise elinde tarak yoktur.
func _hero(at: Vector2, zoom: float, frame: int, swing: float, flip := false, tint := FILM, turn := 0.0) -> void:
	var stand := _camera * Transform2D(turn, Vector2(-zoom if flip else zoom, zoom), 0.0, at)
	draw_set_transform_matrix(stand)
	BittekinArt.stamp(self, "bittekin_kahraman", frame, Vector2.ZERO, tint)
	if swing != INF:
		var hand: Vector2 = [Vector2(40, -14), Vector2(46, -28), Vector2(34, 6)][frame]
		draw_set_transform_matrix(stand * Transform2D(swing, hand))
		BittekinArt.stamp(self, "bittekin_tarak", 1, -BittekinArt.GRIP, tint)
	_rest()


func _sky(top: Color, low: Color) -> void:
	for i in 17:
		draw_rect(Rect2(-20, i * 24 - 20, 680, 25), top.lerp(low, i / 16.0))


func _ground(y: float, tint := DARK) -> void:
	draw_rect(Rect2(-20, y, 680, 400 - y), tint)


func _cut_line(from: Vector2, to: Vector2) -> void:
	var a := _part(CUTS[_scene], CUTS[_scene] + 0.35)
	if a <= 0.0 or a >= 1.0:
		return
	var side := from.direction_to(to).orthogonal() * 9.0 * (1.0 - a)
	var tip := from.lerp(to, minf(1.0, a * 3.0))
	draw_colored_polygon(PackedVector2Array([from, from.lerp(tip, 0.5) + side, tip, from.lerp(tip, 0.5) - side]), Color.WHITE)


func _eyes(at: Vector2, zoom: float, open: float, tint := Color("ffd84a")) -> void:
	for side: int in [-1, 1]:
		var spot := at + Vector2(side * 7, 0) * zoom
		draw_rect(Rect2(spot - Vector2(4, 4 * open) * zoom, Vector2(8, 8 * open) * zoom), tint)
		draw_rect(Rect2(spot - Vector2(1, 4 * open) * zoom, Vector2(2, 8 * open) * zoom), DARK)


func _rain(tint := Color(0.8, 0.85, 1.0, 0.3)) -> void:
	for i in 70:
		var y := fposmod(i * 53.0 + _t * 520.0, 400.0) - 20.0
		var x := fposmod(i * 97.3 - y * 0.2, 660.0) - 10.0
		draw_line(Vector2(x, y), Vector2(x - 3, y + 14), tint, 1.0)


func _wind() -> void:
	for i in 14:
		var gust := fposmod(i * 97.0 + _t * (260.0 + 20.0 * (i % 4)), 760.0) - 60.0
		draw_line(Vector2(gust, 70 + i * 14), Vector2(gust + 34, 70 + i * 14), Color(GLOW, 0.22), 1.0)


# Kağıt şapkalı bit.
func _party_bug(at: Vector2, zoom: float, frame: int) -> void:
	_bug(at, zoom, frame)
	_pose(at, Vector2.ONE * zoom)
	draw_colored_polygon(PackedVector2Array([Vector2(-10, -27), Vector2(10, -27), Vector2(1, -48)]), Color("e2483d"))
	draw_line(Vector2(-7, -32), Vector2(6, -35), GLOW, 2.0)
	draw_circle(Vector2(1, -48), 3, GLOW)
	_rest()


# ---------------------------------------------------------------- planlar

func _draw() -> void:
	if not playing:
		return
	var push := 1.0 + 0.05 * _t / _length
	_camera = Transform2D(0.0, Vector2.ONE * push, 0.0, Vector2(320, 180) * (1.0 - push))
	_rest()
	call("_draw_" + _scene)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	_draw_film()


func _draw_title() -> void:
	draw_rect(Rect2(-20, -20, 680, 400), Color("0d0809"))
	_pose(Vector2(320, 128), Vector2.ONE, 0.04 * sin(_t * 2.0))
	if _whose.begins_with("SENİN"):
		CastArt.stamp(self, "w2_disket", 4, 0, 1.0, Color(FILM, _part(0.0, 0.5)))
	else:
		BittekinArt.stamp(self, "bittekin_tarak", 1, Vector2.ZERO, Color(FILM, _part(0.0, 0.5)))
	_rest()
	draw_string(RetroUI.TITLE_FONT, Vector2(0, 236), _title, HORIZONTAL_ALIGNMENT_CENTER, 640, 30, Color(GLOW, _part(0.3, 0.8)))
	draw_string(RetroUI.TITLE_FONT, Vector2(0, 262), _whose, HORIZONTAL_ALIGNMENT_CENTER, 640, 12, Color(SAND, _part(0.7, 1.2)))


# Gece, masa lambası, elle çizilen resim. Kimse bakmıyor.
func _draw_desk() -> void:
	_sky(Color("141225"), Color("2a2440"))
	draw_rect(Rect2(60, 60, 130, 120), Color("0c0a18"))
	draw_rect(Rect2(66, 66, 118, 108), Color("26305a"))
	draw_circle(Vector2(150, 96), 13, Color("e8e6ff"))
	draw_rect(Rect2(122, 66, 5, 108), Color("0c0a18"))
	for i in 9:
		draw_rect(Rect2(70 + fmod(i * 47.0, 108.0), 72 + fmod(i * 31.0, 60.0), 2, 2), Color(1, 1, 1, 0.4 + 0.3 * sin(_t * 3.0 + i)))
	# Duvardaki eski çizimler, hepsi sıfır beğeni.
	for i in 3:
		var pin := Vector2(420 + i * 62, 74 + 10 * (i % 2))
		_pose(pin, Vector2.ONE, 0.06 * (i - 1))
		draw_rect(Rect2(-22, 0, 46, 54), Color("f4ead2"))
		_doodle(Vector2(1, 24), 0.8, i)
		draw_string(RetroUI.TITLE_FONT, Vector2(-22, 50), "<3 0", HORIZONTAL_ALIGNMENT_CENTER, 46, 8, Color("8a7a7a"))
		_rest()
	_ground(262, Color("3a2622"))
	draw_rect(Rect2(-20, 262, 680, 5), Color("6a4636"))
	var lamp := Vector2(250, 150)
	draw_colored_polygon(PackedVector2Array([lamp + Vector2(-12, 10), lamp + Vector2(20, 4), Vector2(430, 300), Vector2(190, 300)]), Color(GLOW, 0.15 + 0.01 * sin(_t * 30.0)))
	draw_line(Vector2(214, 262), Vector2(206, 190), Color("8a2f28"), 5.0)
	draw_line(Vector2(206, 190), lamp, Color("8a2f28"), 5.0)
	draw_colored_polygon(PackedVector2Array([lamp + Vector2(-14, -10), lamp + Vector2(8, -16), lamp + Vector2(24, 6), lamp + Vector2(-14, 14)]), Color("c9382c"))
	# Kağıt ve sırtı dönük çizer.
	draw_colored_polygon(PackedVector2Array([Vector2(276, 270), Vector2(392, 270), Vector2(410, 302), Vector2(262, 302)]), Color("f4ead2"))
	_pose(Vector2(334, 284), Vector2(1.2, 0.6))
	_doodle(Vector2.ZERO, 1.2 * _part(0.4, 3.6), 0)
	_rest()
	var bob := sin(_t * 9.0) * 3.0
	draw_colored_polygon(PackedVector2Array([Vector2(420, 340), Vector2(436, 236), Vector2(470, 214), Vector2(520, 214), Vector2(556, 240), Vector2(570, 340)]), Color("c9382c"))
	draw_circle(Vector2(494, 190), 30, Color("4a2c24"))
	draw_circle(Vector2(476, 200), 17, Color("e0a87c"))
	draw_rect(Rect2(462, 166, 62, 12), Color("e2483d"))
	draw_line(Vector2(446, 250), Vector2(376 + bob, 284), Color("c9382c"), 17.0)
	draw_circle(Vector2(374 + bob, 286), 9, Color("e0a87c"))
	draw_line(Vector2(372 + bob, 288), Vector2(350 + bob, 268), Color("f0c040"), 4.0)
	if _t > 3.4:
		RetroUI.draw_bubble(self, Vector2(300, 118), "belki bu sefer...")


# Kahramanın tarzı: çöp adam, ev, güneş. Kusurlu ama elle.
func _doodle(at: Vector2, zoom: float, kind: int) -> void:
	var pen := Color("3a5ad0")
	match kind:
		0:
			draw_arc(at + Vector2(0, -12) * zoom, 5.0 * zoom, 0, TAU, 14, pen, 1.6)
			for limb: Array in [[Vector2(0, -7), Vector2(0, 5)], [Vector2(-8, -3), Vector2(8, -4)], [Vector2(0, 5), Vector2(-6, 14)], [Vector2(0, 5), Vector2(6, 14)]]:
				draw_line(at + limb[0] * zoom, at + limb[1] * zoom, pen, 1.6)
		1:
			draw_rect(Rect2(at + Vector2(-10, -4) * zoom, Vector2(20, 15) * zoom), pen, false, 1.6)
			draw_polyline(PackedVector2Array([at + Vector2(-13, -4) * zoom, at + Vector2(0, -16) * zoom, at + Vector2(13, -4) * zoom]), Color("d8483a"), 1.8)
		_:
			draw_circle(at + Vector2(0, -4) * zoom, 8.0 * zoom, Color("f0b830"))
			for i in 8:
				draw_line(at + Vector2(0, -4) * zoom + Vector2.from_angle(i * TAU / 8) * 10.0 * zoom, at + Vector2(0, -4) * zoom + Vector2.from_angle(i * TAU / 8) * 15.0 * zoom, Color("f0b830"), 1.6)


# Telefonda akan slop gönderileri; beğeni sayacı çıldırır.
func _draw_feed() -> void:
	_sky(Color("1c1030"), Color("4a1f4a"))
	for i in 8:
		draw_circle(Vector2(80 + i * 72, 190 + 90 * sin(i * 2.0 + _t)), 34 + 8 * sin(_t * 2.0 + i), Color("ff7ac0", 0.06))
	draw_rect(Rect2(226, 44, 188, 280), Color("0c0a14"))
	draw_rect(Rect2(234, 52, 172, 264), Color("f3eefc"))
	for i in 5:
		var y := 90.0 + fposmod(i * 92.0 - _t * 74.0, 460.0) - 92.0
		if y < 78.0 or y > 290.0:
			continue
		CastArt.stamp(self, "w2_gonderi", i, 0, 1.25, FILM, Vector2(320, y))
	draw_rect(Rect2(226, 44, 188, 14), Color("0c0a14"))
	draw_rect(Rect2(226, 310, 188, 14), Color("0c0a14"))
	var likes := int(31000000.0 * pow(_part(0.2, 4.0), 3.0))
	_pose(Vector2(522, 150), Vector2.ONE * (1.0 + 0.05 * sin(_t * 22.0)), 0.08)
	draw_string_outline(RetroUI.TITLE_FONT, Vector2(-100, 0), TdProgress.short(likes), HORIZONTAL_ALIGNMENT_CENTER, 200, 34, 10, Color("2a0c20"))
	draw_string(RetroUI.TITLE_FONT, Vector2(-100, 0), TdProgress.short(likes), HORIZONTAL_ALIGNMENT_CENTER, 200, 34, Color("ff5a7a"))
	draw_string(RetroUI.TITLE_FONT, Vector2(-100, 22), "BEĞENİ", HORIZONTAL_ALIGNMENT_CENTER, 200, 12, Color("ffb0c8"))
	_pose(Vector2(118, 170), Vector2.ONE, -0.06)
	draw_string(RetroUI.TITLE_FONT, Vector2(-90, 0), "SENİNKİ", HORIZONTAL_ALIGNMENT_CENTER, 180, 12, Color("a8a0c0"))
	draw_string(RetroUI.TITLE_FONT, Vector2(-90, 34), "0", HORIZONTAL_ALIGNMENT_CENTER, 180, 34, Color("a8a0c0"))
	_rest()
	for i in 16:
		var up := fposmod(_t * (0.3 + 0.05 * (i % 4)) + i * 0.17, 1.0)
		draw_string(RetroUI.TITLE_FONT, Vector2(420 + fmod(i * 37.0, 190.0), 320 - 260 * up), "<3", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("ff5a7a", 0.8 * (1.0 - up)))


# Kamyon yaklaşır; çarpma anı beyaz ekran, uçuşan çizimler.
func _draw_truck() -> void:
	var hit := _t >= 2.7
	var after := _part(2.7, 4.4)
	_sky(Color("0e0f22"), Color("2a2740"))
	_ground(238, Color("22202e"))
	draw_colored_polygon(PackedVector2Array([Vector2(300, 238), Vector2(340, 238), Vector2(700, 400), Vector2(-60, 400)]), Color("33313f"))
	for i in 6:
		var near := pow(fposmod(i / 6.0 + (0.0 if hit else _t * 0.5), 1.0), 2.0)
		draw_rect(Rect2(320 - 2 - 5 * near, 240 + 130 * near, 4 + 10 * near, 4 + 14 * near), Color("e8c860", 0.8))
	_rain(Color(0.7, 0.75, 1.0, 0.22))
	var close := pow(_part(0.0, 2.7), 2.2)
	var zoom := 0.5 + 5.2 * close
	if not hit:
		for side: int in [-1, 1]:
			var light := Vector2(320 + side * 17.0 * zoom, 236 + 16.0 * zoom)
			draw_circle(light, 10.0 + 34.0 * close, Color(1.0, 0.95, 0.7, 0.18))
		_pose(Vector2(320 + randf_range(-2, 2) * close, 226 + 6.0 * zoom), Vector2.ONE)
		CastArt.stamp(self, "w2_kamyon", int(_t * 12.0) % 6, 0, zoom, FILM)
		_rest()
		draw_circle(Vector2(320, 262), 9, Color("4a2c24"))
		draw_rect(Rect2(309, 255, 22, 5), Color("e2483d"))
		draw_rect(Rect2(310, 268, 20, 30), Color("c9382c"))
		draw_rect(Rect2(304, 276, 32, 18), Color("f4ead2"))
		if _t > 1.2:
			_pose(Vector2(470, 120), Vector2.ONE * (1.0 + 0.1 * sin(_t * 40.0)), 0.1)
			draw_string_outline(RetroUI.TITLE_FONT, Vector2(-80, 0), "DAAAT!", HORIZONTAL_ALIGNMENT_CENTER, 160, 28, 8, DARK)
			draw_string(RetroUI.TITLE_FONT, Vector2(-80, 0), "DAAAT!", HORIZONTAL_ALIGNMENT_CENTER, 160, 28, GLOW)
			_rest()
		return
	for i in 14:
		var fly := Vector2(320, 210) + Vector2.from_angle(i * 2.4) * (60.0 + 230.0 * after) * Vector2(1.2, 0.7) + Vector2(0, 60.0 * after * after)
		_pose(fly, Vector2.ONE, i + after * 4.0)
		draw_rect(Rect2(-14, -17, 28, 34), Color("f4ead2"))
		_doodle(Vector2(0, 2), 0.7, i % 3)
		_rest()
	draw_rect(Rect2(-20, -20, 680, 400), Color(1, 1, 1, 1.0 - after))


# Karanlık boşlukta bir disket belirir, gözünü açar.
func _draw_birth() -> void:
	draw_rect(Rect2(-20, -20, 680, 400), Color("08060f"))
	for i in 40:
		var y := fposmod(i * 37.0 + _t * (30.0 + i % 5 * 14.0), 400.0) - 20.0
		draw_string(ThemeDB.fallback_font, Vector2(fmod(i * 83.0, 640.0), y), str(i % 2), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color("4ae0a0", 0.28))
	var rise := smoothstep(0.2, 2.2, _t)
	var open := _t > 2.8
	for i in 5:
		draw_circle(Vector2(320, 184), (150.0 - i * 24.0) * rise, Color("7ab0ff", 0.05 + 0.01 * sin(_t * 4.0 + i)))
	for i in 12:
		var ray := Vector2.from_angle(i * TAU / 12.0 + _t * 0.3)
		draw_line(Vector2(320, 184) + ray * 96.0, Vector2(320, 184) + ray * (120.0 + 40.0 * rise), Color(GLOW, 0.25 * rise), 3.0)
	_pose(Vector2(320, 300 - 116.0 * rise), Vector2(1.0 if open else cos(_t * 3.0 * (1.0 - rise)), 1.0), 0.05 * sin(_t * 2.0))
	CastArt.stamp(self, "w2_disket", (1 if _t < 3.6 else 0) if open else 4, 0, 1.7, Color(1, 1, 1, _part(0.1, 0.8)))
	_rest()
	if open:
		draw_rect(Rect2(-20, -20, 680, 400), Color(1, 1, 1, 0.7 * (1.0 - _part(2.8, 3.1))))
	RetroUI.draw_bubble(self, Vector2(384, 112), "ellerim nerede?" if _t > 3.3 else "")


# Hurda tepesinde yemin: arkada büyük slopların gölgesi.
func _draw_vow() -> void:
	_sky(Color("2a1440"), Color("ff8a4a"))
	draw_circle(Vector2(320, 214), 92, Color("ffd870"))
	draw_circle(Vector2(320, 214), 78, Color("fff0b0"))
	for i in 5:
		var who: String = ["w2_makarna", "w2_karides", "w2_ana_model", "w2_kup", "w2_vayb"][i]
		var loom := _part(0.6 + i * 0.35, 1.8 + i * 0.35)
		CastArt.stamp(self, who, 4, 0, 1.15 if i == 2 else 0.85, Color(0.17, 0.06, 0.2, 0.92 * loom), Vector2(66 + i * 127, 250 - 44 * loom - (26 if i == 2 else 0)))
	draw_colored_polygon(PackedVector2Array([Vector2(-20, 400), Vector2(-20, 300), Vector2(120, 286), Vector2(230, 268), Vector2(320, 258), Vector2(410, 268), Vector2(520, 288), Vector2(660, 300), Vector2(660, 400)]), Color("1c0f22"))
	for i in 22:
		var x := 30.0 + i * 27.5
		draw_rect(Rect2(x, 290 - 22.0 * (1.0 - absf(x - 320.0) / 320.0) + 5.0 * sin(i * 3.3), 14 + i % 3 * 6, 10), Color("2e1a30"))
	_pose(Vector2(320, 218), Vector2.ONE * (1.0 + 0.03 * sin(_t * 5.0)), 0.03 * sin(_t * 3.0))
	CastArt.stamp(self, "w2_disket", 0, 0, 1.15)
	_rest()
	for i in 20:
		var up := fposmod(_t * 0.35 + i * 0.13, 1.0)
		draw_rect(Rect2(fmod(i * 71.0, 640.0) + 10.0 * sin(_t + i), 320 - 270 * up, 3, 3), Color("ffd870", 0.7 * (1.0 - up)))


func _draw_village() -> void:
	var empty := _kind == "empty"
	_sky(NIGHT, Color("6a3d3a") if not empty else Color("2f2a3a"))
	draw_circle(Vector2(500, 104), 30, Color(GLOW, 0.9))
	draw_circle(Vector2(512, 96), 27, NIGHT.lerp(Color("6a3d3a"), 0.25))
	for i in 40:
		draw_rect(Rect2(fmod(i * 131.7, 640.0), 44.0 + fmod(i * 47.3, 110.0), 2, 2), Color(GLOW, 0.3 + 0.3 * sin(_t * 3.0 + i)))
	draw_colored_polygon(PackedVector2Array([Vector2(-20, 240), Vector2(150, 196), Vector2(330, 232), Vector2(520, 188), Vector2(660, 230), Vector2(660, 400), Vector2(-20, 400)]), Color("241a26"))
	_ground(276)
	for i in 6:
		var x := 20.0 + i * 106.0
		var tall := 58.0 + 14.0 * (i * 7 % 3)
		draw_rect(Rect2(x, 278 - tall, 74, tall), DARK)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 8, 279 - tall), Vector2(x + 82, 279 - tall), Vector2(x + 37, 250 - tall)]), DARK.darkened(0.25))
		for j in 2:
			var lit := not empty and sin(i * 5.0 + j * 3.0) > -0.6
			draw_rect(Rect2(x + 14 + j * 30, 294 - tall, 14, 16), Color(GLOW, 0.75 + 0.1 * sin(_t * 7.0 + i)) if lit else Color("120d14"))
			if empty and (i + j) % 2 == 0:
				draw_line(Vector2(x + 14 + j * 30, 294 - tall), Vector2(x + 28 + j * 30, 310 - tall), RUST, 2.0)
	# Berber dükkânı ve dönen direği.
	draw_rect(Rect2(238, 236, 82, 14), RUST)
	draw_string(RetroUI.TITLE_FONT, Vector2(238, 247), "BERBER", HORIZONTAL_ALIGNMENT_CENTER, 82, 10, GLOW)
	draw_rect(Rect2(324, 238, 9, 34), Color("f4ead2"))
	for i in 4:
		var y := 238.0 + fposmod(i * 9.0 + (0.0 if empty else _t * 14.0), 34.0)
		draw_rect(Rect2(324, minf(y, 268.0), 9, 4), Color("c9382c"))
	if empty:
		_wind()


func _draw_shop() -> void:
	draw_rect(Rect2(-20, -20, 680, 400), Color("6a4230"))
	for i in 17:
		draw_rect(Rect2(i * 40, -20, 2, 400), Color("5a3728"))
	_ground(284, Color("3a2219"))
	draw_rect(Rect2(400, 82, 130, 110), DARK)
	draw_rect(Rect2(406, 88, 118, 98), Color("a8b8b0"))
	draw_line(Vector2(420, 170), Vector2(500, 96), Color(1, 1, 1, 0.4), 8.0)
	# Sallanan lamba.
	var lamp := Vector2(320 + 26.0 * sin(_t * 1.6), 92)
	draw_line(Vector2(320, 30), lamp, DARK, 2.0)
	draw_colored_polygon(PackedVector2Array([lamp + Vector2(-16, 6), lamp + Vector2(16, 6), Vector2(560, 380), Vector2(80, 380)]), Color(GLOW, 0.13))
	draw_circle(lamp, 9, GLOW)
	# Koltuktaki müşteri: tarak indikçe saçı düzelir.
	draw_rect(Rect2(352, 208, 66, 60), Color("a8322c"))
	draw_rect(Rect2(376, 268, 16, 22), DARK)
	draw_colored_polygon(PackedVector2Array([Vector2(384, 196), Vector2(424, 270), Vector2(344, 270)]), Color("f4ead2"))
	draw_circle(Vector2(384, 182), 18, Color("d9a57c"))
	for i in 9:
		var a := PI + PI * i / 8.0
		var wild := (1.0 - _part(0.6, 3.0)) * 13.0 * absf(sin(i * 4.1))
		draw_line(Vector2(384, 180) + Vector2.from_angle(a) * 13.0, Vector2(384, 180) + Vector2.from_angle(a) * (20.0 + wild), DARK, 5.0)
	_hero(Vector2(284, 222), 1.15, 0, 1.0 + 0.35 * sin(_t * 5.0))
	for i in 8:
		var fall := fmod(_t * 0.7 + i * 0.29, 1.0)
		draw_rect(Rect2(362 + i * 6 + 5.0 * sin(_t * 3.0 + i), 190 + 88 * fall, 4, 2), Color(DARK, 1.0 - fall))


func _draw_door() -> void:
	draw_rect(Rect2(-20, -20, 680, 400), Color("150d10"))
	_ground(286, Color("0c0709"))
	var open := smoothstep(0.7, 1.5, _t)
	draw_rect(Rect2(196, 66, 248, 222), RUST.darkened(0.4))
	draw_rect(Rect2(204, 74, 232, 214), Color("060406"))
	# İki kanat aralanır; kapı çalarken titrer.
	var knock := 2.0 * sin(_t * 60.0) if _t < 0.6 and fmod(_t, 0.3) < 0.12 else 0.0
	for side: int in [-1, 1]:
		var wide := 116.0 * (1.0 - 0.86 * open)
		draw_rect(Rect2(204 + knock if side < 0 else 436 - wide + knock, 74, wide, 214), RUST.darkened(0.15))
		draw_circle(Vector2(320 + side * (116.0 - wide) - side * -10.0 + knock, 184), 3, GLOW)
	for i in 8:
		var wake := _part(1.5 + 0.27 * i, 1.62 + 0.27 * i)
		if wake > 0.0:
			var blink := 0.15 if fmod(_t + i * 0.61, 2.3) < 0.1 else 1.0
			_eyes(Vector2(236 + (i % 4) * 56, 142 + int(i / 4.0) * 62 + 8 * sin(i * 3.0)), 1.6, wake * blink)
	# Ön planda berberin karaltısı.
	_hero(Vector2(116, 262), 1.9, 0, 0.1 + 0.9 * _part(3.6, 4.2), false, Color(0.05, 0.03, 0.05))


func _draw_byte() -> void:
	_sky(DARK, RUST)
	_ground(262)
	draw_rect(Rect2(-20, 262, 680, 2), SAND)
	var run := _part(0.8, 2.2)
	var x := lerpf(20, 610, run)
	for i in 8:
		var spot := 78.0 + i * 68.0
		var dead := x > spot
		var split := clampf((x - spot) / 150.0, 0.0, 1.0) if dead else 0.0
		if run >= 1.0:
			split = minf(1.0, split + _part(2.2, 2.6))
		if split < 1.0:
			_bug(Vector2(spot, 226), 0.8, 2 if absf(x - spot) < 90.0 else int(_t * 7.0 + i) % 2, split)
		_pose(Vector2(spot, 152), Vector2.ONE * (1.0 + (0.6 * (1.0 - split) if dead else 0.0)))
		draw_string(RetroUI.TITLE_FONT, Vector2(-30, 12), "0" if dead else "1", HORIZONTAL_ALIGNMENT_CENTER, 60, 34, RUST.lightened(0.1) if dead else GLOW)
		_rest()
	var dashing := run > 0.0 and run < 1.0
	if dashing:
		draw_colored_polygon(PackedVector2Array([Vector2(x - 190, 214), Vector2(x, 200), Vector2(x, 236)]), Color(GLOW, 0.45))
	_hero(Vector2(x, 208), 0.9, 1 if dashing else 0, 0.6 * sin(_t * 26.0) + 0.9 if dashing else 0.1)


# Tepede tek başına. crowd: köylüler alkışlar, yoksa kül yağar.
func _draw_dawn() -> void:
	var crowd := _kind == "crowd"
	_sky(Color("5a3038") if crowd else Color("33202a"), GLOW if crowd else RUST)
	var sun := Vector2(330, 236.0 - 40.0 * _t / _length if crowd else 210.0 + 30.0 * _t / _length)
	draw_circle(sun, 78, Color(GLOW, 0.35))
	draw_circle(sun, 62, Color("fff0c0") if crowd else Color("d8562e"))
	draw_colored_polygon(PackedVector2Array([Vector2(-20, 330), Vector2(180, 276), Vector2(330, 248), Vector2(480, 278), Vector2(660, 326), Vector2(660, 400), Vector2(-20, 400)]), DARK)
	_hero(Vector2(330, 198), 1.0, 0, 0.08 * sin(_t * 1.5), false, Color(0.32, 0.2, 0.2) if not crowd else FILM)
	if crowd:
		for i in 13:
			var hop := 9.0 * absf(sin(_t * 5.0 + i * 1.9))
			var head := Vector2(18 + i * 51, 306 - hop + 7 * (i % 3))
			draw_circle(head, 15, DARK.darkened(0.35))
			draw_rect(Rect2(head + Vector2(-17, 13), Vector2(34, 60)), DARK.darkened(0.35))
			for side: int in [-1, 1]:
				draw_line(head + Vector2(side * 15, 20), head + Vector2(side * 24, -20 + 5 * sin(_t * 9.0 + i)), DARK.darkened(0.35), 6.0)
		return
	for i in 9:
		_pose(Vector2(40 + i * 70, 300 - 22 * sin(PI * (i + 0.5) / 9.0)), Vector2(0.45, -0.45), 0.3 * sin(i * 4.0))
		BittekinArt.stamp(self, "dev_bit", 2, Vector2.ZERO, Color(0.12, 0.07, 0.07))
	_rest()
	for i in 50:
		var y := fposmod(i * 41.0 + _t * 26.0, 380.0) - 10.0
		draw_rect(Rect2(fposmod(i * 83.0 + 12.0 * sin(_t + i), 640.0), y, 2, 2), Color(0.8, 0.7, 0.65, 0.5))


# Karanlıkta yaklaşan binlerce göz ve artan sayaç.
func _draw_march() -> void:
	_sky(Color("08060c"), Color("3a1712"))
	var near := _t / _length
	for row in 8:
		var depth := (row + near * 2.0) / 9.0
		var y := 150.0 + 170.0 * depth * depth
		var zoom := 0.18 + 1.3 * depth * depth
		draw_rect(Rect2(-20, y - 10.0 * zoom, 680, 200), Color(0.05, 0.03, 0.05, 0.5))
		var step := 34.0 * zoom + 9.0
		for i in int(700.0 / step):
			var spot := Vector2(-20.0 + (i + 0.5 * (row % 2)) * step, y - 5.0 * zoom * absf(sin(_t * 8.0 + i * 1.7 + row)))
			_eyes(spot, zoom, 0.1 if fmod(_t + i * 0.37 + row * 0.7, 2.6) < 0.1 else 1.0, Color(1.0, 0.85, 0.3, clampf(0.35 + depth, 0.0, 1.0)))
	var count := int(4096.0 * smoothstep(0.3, 3.0, _t))
	draw_string_outline(RetroUI.TITLE_FONT, Vector2(0, 120), str(count), HORIZONTAL_ALIGNMENT_CENTER, 640, 54, 12, Color("12080a"))
	draw_string(RetroUI.TITLE_FONT, Vector2(0, 120), str(count), HORIZONTAL_ALIGNMENT_CENTER, 640, 54, GLOW)


# Dev toz duvarının önünde küçücük bir adam.
func _draw_stand() -> void:
	_sky(RUST.darkened(0.3), SAND)
	_ground(278)
	var wall := 640.0 - 210.0 * _t / _length
	for i in 26:
		var y := 40.0 + i * 10.0
		var x := wall + 34.0 * sin(i * 2.3 + _t * 1.3) + 0.3 * absf(y - 200.0)
		draw_circle(Vector2(x + 60, y), 62, Color(DARK, 0.7))
	draw_rect(Rect2(wall + 70, -20, 640, 400), DARK)
	for i in 16:
		_eyes(Vector2(wall + 76 + (i % 4) * 42, 84 + int(i / 4.0) * 50 + 14 * sin(i * 2.0)), 1.0, 1.0)
	_hero(Vector2(150, 246), 0.62, 0, 0.1 + 0.5 * _part(2.6, 3.2))
	_wind()


func _draw_war() -> void:
	_sky(RUST, SAND)
	draw_circle(Vector2(420, 190), 92, GLOW)
	draw_circle(Vector2(420, 190), 104, Color(GLOW, 0.3))
	var split := _part(2.0, 3.0)
	# Arkadan öne sıralar, tepeden tırnağa bit.
	for row in 5:
		var zoom := 0.26 + 0.13 * row
		var y := 216.0 + 22.0 * row
		draw_rect(Rect2(-20, y, 680, 180), SAND.lerp(DARK, 0.25 + 0.15 * row))
		for i in 16 - row * 2:
			var step := 24.0 + 20.0 * row
			var x := 236.0 + i * step - minf(_t, 1.9) * (10.0 + 6.0 * row) + (row % 2) * step * 0.5
			var hop := 2.0 * absf(sin(_t * 9.0 + i * 1.7)) if split <= 0.0 else 0.0
			var shade := FILM.lerp(DARK, 0.75 - 0.16 * row)
			_bug(Vector2(x, y - hop), zoom, int(_t * 8.0 + i) % 2, clampf(split * 1.5 - i * 0.03, 0.0, 1.0), shade)
	draw_colored_polygon(PackedVector2Array([Vector2(-20, 236), Vector2(120, 226), Vector2(214, 268), Vector2(280, 400), Vector2(-20, 400)]), DARK)
	var dash := _part(1.7, 1.95)
	if dash < 1.0:
		_hero(Vector2(112 + 560 * dash * dash, 178), 1.0, 1 if dash > 0.0 else 0, 0.12 * sin(_t * 2.0) + 1.3 * dash)
	else:
		_hero(Vector2(560, 268), 1.0, 1, 2.0)
	_cut_line(Vector2(120, 250), Vector2(640, 236))


func _lamp_room(sway: float) -> void:
	draw_rect(Rect2(-20, -20, 680, 400), Color("2c1b1a"))
	_ground(286, Color("1a0f10"))
	var lamp := Vector2(330 + sway * sin(_t * 2.2), 80)
	draw_colored_polygon(PackedVector2Array([lamp + Vector2(-10, 4), lamp + Vector2(10, 4), Vector2(570 + sway, 390), Vector2(90 + sway, 390)]), Color(GLOW, 0.16))
	draw_line(Vector2(330, 20), lamp, DARK, 2.0)
	draw_circle(lamp, 8, GLOW)


func _stamp_usta(frame: int, at: Vector2, zoom: float, tint := FILM) -> void:
	_pose(at, Vector2(-zoom, zoom))
	BittekinArt.stamp(self, "usta", frame, Vector2.ZERO, tint)
	_rest()


func _draw_master() -> void:
	_lamp_room(14.0)
	_stamp_usta(0, Vector2(410, 214), 1.4)
	# Çırak ustasını bir an geriden taklit eder.
	_hero(Vector2(236, 248), 0.72, 0, 0.5 + 0.5 * sin(_t * 2.4 - 0.6))
	RetroUI.draw_bubble(self, Vector2(396, 146), "bilek yumuşak, yürek sert evlat." if _t > 1.2 else "")


func _draw_turn() -> void:
	_lamp_room(60.0)
	var grow := smoothstep(0.8, 3.2, _t)
	# Duvardaki gölge ustaya benzemez.
	_pose(Vector2(400, 170), Vector2.ONE * (1.5 + 3.4 * grow))
	BittekinArt.stamp(self, "dev_bit", 0, Vector2.ZERO, Color(0.04, 0.02, 0.03, 0.75 * grow))
	_rest()
	var changed := _t > 2.4 or (_t > 1.2 and fmod(_t, 0.34) < 0.12)
	var jolt := Vector2(randf_range(-2, 2), 0) * grow
	_stamp_usta(1 if changed else 0, Vector2(410, 214) + jolt, 1.4)
	_hero(Vector2(190 - 20 * _part(2.4, 2.8), 226), 1.0, 0, 0.0)
	draw_rect(Rect2(-20, -20, 680, 400), Color(0.6, 0.08, 0.05, 0.22 * grow))


# Yakın plan gözler. bug: son bitin yaşlı gözleri.
func _draw_eyes() -> void:
	var bug := _kind == "bug"
	draw_rect(Rect2(-20, -20, 680, 400), Color("b98a4a").darkened(0.35) if bug else Color("e0b08a").darkened(0.45))
	for side: int in [-1, 1]:
		var at := Vector2(320 + side * 124, 180)
		if bug:
			draw_circle(at, 84, DARK)
			draw_circle(at, 78, Color("fffaf0"))
			draw_circle(at + Vector2(-side * 10, 16), 30, DARK)
			draw_circle(at + Vector2(-side * 10 - 10, 6), 9, Color.WHITE)
			# Ağzında tarağın yansıması titrer.
			draw_line(at + Vector2(12, 34), at + Vector2(22, -4), Color(GLOW, 0.8), 4.0)
			var drop := fmod(_t * 0.8 + (0.4 if side > 0 else 0.0), 1.0)
			draw_circle(at + Vector2(side * 30, 74 + 90 * drop), 9.0, Color("8fe3ff"))
		else:
			draw_circle(at, 72, DARK)
			draw_circle(at, 66, Color("ffe05a"))
			# Çizgi göz bebeği bir an insanınki gibi yuvarlaklaşır.
			var human := smoothstep(1.0, 1.7, _t) * (1.0 - smoothstep(2.8, 3.2, _t))
			_pose(at, Vector2(lerpf(0.16, 0.62, human), 1.0))
			draw_circle(Vector2.ZERO, 46.0, DARK)
			_rest()
			draw_circle(at + Vector2(-14, -16), 8, Color(1, 1, 1, 0.8 * human))
			draw_line(at + Vector2(-70, -76 + side * 10), at + Vector2(70, -76 - side * 10), Color("f4ead2"), 16.0)


func _draw_duel() -> void:
	_sky(Color("3a1d22"), SAND)
	draw_circle(Vector2(320, 214), 60, Color("e8653a"))
	_ground(270)
	_wind()
	var cross := _part(1.6, 1.75)
	var split := _part(2.6, 3.9)
	var near := smoothstep(0.0, 1.6, _t) * 14.0
	_hero(Vector2(lerpf(118 + near, 520, cross), 216), 1.1, 0 if cross <= 0.0 else (1 if _t < 2.8 else 2), 0.05 * sin(_t * 3.0) if cross <= 0.0 else (1.9 if _t < 2.8 else 2.6))
	var at := Vector2(lerpf(520 - near, 130, cross), 204)
	if split > 0.0:
		_split("usta", 1, at, 1.3, split, FILM)
	else:
		_stamp_usta(1, at, 1.3)
	RetroUI.draw_bubble(self, at + Vector2(0, -84), "yarım bırakma, evlat." if _t < 1.5 else "")
	_cut_line(Vector2(60, 250), Vector2(600, 150))


func _draw_kneel() -> void:
	_sky(Color("1f1a22"), Color("5a4038"))
	_ground(266)
	var gone := _part(1.8, 4.2)
	_stamp_usta(0, Vector2(420, 196 - 16 * gone), 1.3, Color(FILM, 0.85 * (1.0 - gone)))
	RetroUI.draw_bubble(self, Vector2(420, 118), "güzel taradın." if _t > 0.7 and _t < 2.4 else "")
	# Geriye yalnızca sıfırlar ve birler kalır.
	for i in 46:
		var a := clampf((gone - fmod(i * 0.377, 0.5)) / 0.5, 0.0, 1.0)
		if a > 0.0:
			var spot := Vector2(420, 196) + Vector2(fmod(i * 41.7, 90.0) - 45, fmod(i * 23.9, 130.0) - 64) + Vector2(18 * sin(_t * 3.0 + i), -130 * a)
			draw_string(ThemeDB.fallback_font, spot, str(i % 2), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(GLOW, sin(a * PI)))
	_hero(Vector2(228, 226), 1.1, 2, 2.7)
	_rain()


func _draw_last() -> void:
	_sky(Color("1f1a22"), Color("5a4038"))
	_ground(266)
	draw_circle(Vector2(430, 268), 90, Color(RUST, 0.25))
	_party_bug(Vector2(430, 214 + 2.0 * sin(_t * 3.0)), 1.5, 3)
	# Tek mumlu pastası.
	draw_rect(Rect2(500, 250, 40, 17), Color("f4c8d4"))
	draw_rect(Rect2(500, 250, 40, 5), Color("fffaf0"))
	draw_rect(Rect2(518, 238, 4, 12), Color("8fd0ff"))
	draw_circle(Vector2(520, 234 + sin(_t * 20.0)), 3.5, Color("ffb52e"))
	RetroUI.draw_bubble(self, Vector2(416, 142), "abi... mumu beraber üfleyelim mi?" if _t > 1.2 and _t < 4.2 else "")
	_hero(Vector2(176, 212), 1.1, 0, 0.0)
	_rain()


# Kalkan tarak, titreyen el, uzaktan çakan şimşek.
func _draw_raise() -> void:
	var bolt := pow(maxf(0.0, 1.0 - absf(_t - 1.6) * 3.0), 2.0) if SettingsManager.get_value(&"flash") else 0.0
	_sky(Color("14101c").lerp(Color("8fa0c8"), bolt), Color("3a2c34").lerp(Color("d8e0f0"), bolt))
	if bolt > 0.1:
		draw_polyline(PackedVector2Array([Vector2(500, 0), Vector2(470, 80), Vector2(506, 120), Vector2(462, 230)]), Color.WHITE, 4.0)
	var rise := smoothstep(0.0, 1.5, _t)
	var tremble := randf_range(-0.02, 0.02) * smoothstep(1.8, 2.6, _t)
	_pose(Vector2(300, 400 - 170 * rise), Vector2.ONE * 2.6, 0.25 + tremble)
	BittekinArt.stamp(self, "bittekin_tarak", 1, Vector2.ZERO, FILM.lerp(Color.WHITE, bolt))
	draw_circle(Vector2(0, 30), 11, DARK)
	draw_circle(Vector2(0, 30), 9, Color("e8b184"))
	for i in 3:
		draw_line(Vector2(-7, 25 + i * 5), Vector2(6, 25 + i * 5), Color("b9835c"), 1.0)
	_rest()
	# Köşede bekleyen küçük şapkalı.
	_party_bug(Vector2(540, 286), 0.7, 3)
	_rain()


func _draw_mercy() -> void:
	_sky(Color("2a2430"), Color("8a6a58"))
	_ground(270)
	_hero(Vector2(270, 214), 1.4, 2, INF)
	# Tarak yere düşmüştür.
	_pose(Vector2(420, 282), Vector2.ONE * 0.9, 1.45)
	BittekinArt.stamp(self, "bittekin_tarak", 1, Vector2.ZERO, FILM)
	_rest()
	var walk := _part(0.6, 2.0)
	var leap := _part(2.2, 2.9)
	var head := Vector2(260, 172)
	var at := Vector2(lerpf(540, 372, walk), 256.0 - 5.0 * absf(sin(walk * 22.0)))
	at = at.lerp(head, leap) + Vector2(0, -80.0 * sin(PI * leap))
	_party_bug(at, lerpf(0.7, 0.42, leap), 3 if leap < 1.0 else 0)
	RetroUI.draw_bubble(self, head + Vector2(6, -26), "burası sıcakmış." if _t > 3.4 else "")
	_rain(Color(0.8, 0.85, 1.0, 0.3 * (1.0 - _part(2.6, 3.8))))
	draw_circle(Vector2(320, 40), 220, Color(GLOW, 0.13 * _part(3.0, 4.4)))


func _draw_broken() -> void:
	draw_rect(Rect2(-20, -20, 680, 400), Color("1c1a26"))
	for i in 7:
		var ring := fmod(_t * 0.6 + i * 0.31, 1.0)
		_pose(Vector2(90 + i * 78, 190 + 70 * sin(i * 2.7)), Vector2(1.0, 0.4))
		draw_arc(Vector2.ZERO, 60.0 * ring, 0, TAU, 30, Color(0.7, 0.8, 1.0, 0.35 * (1.0 - ring)), 2.0)
	var gap := _part(1.5, 2.2)
	_pose(Vector2(320 + 34 * gap, 186 - 12 * gap), Vector2.ONE * 2.2, 1.2 + 0.18 * gap)
	BittekinArt.stamp(self, "bittekin_tarak", 1, Vector2.ZERO, FILM, Vector2(0, 0.5))
	_pose(Vector2(320 - 40 * gap, 186 + 12 * gap), Vector2.ONE * 2.2, 1.2 - 0.22 * gap)
	BittekinArt.stamp(self, "bittekin_tarak", 1, Vector2.ZERO, FILM, Vector2(0.5, 1))
	_rest()
	if gap <= 0.0:
		draw_line(Vector2(314, 150), Vector2(330, 152 + 70 * _part(0.6, 1.5)), Color("fffaf0"), 2.0)
	_rain()


# Kırk yıl: mevsimler hızla döner, kahraman yavaşça bugünkü haline gelir.
func _draw_tree() -> void:
	var years := smoothstep(0.8, 6.2, _t)
	var season := fmod(years * 20.0, 4.0)
	var leaf: Color = [Color("7fb04a"), Color("c9a23a"), Color("b8562e"), Color("dfe6ee")][int(season)]
	_sky(Color("3a4a6a").lerp(NIGHT, 0.5 + 0.5 * sin(years * 60.0)), Color("c98a5a").lerp(leaf, 0.25))
	var orbit := years * 60.0 + PI
	draw_circle(Vector2(320, 260) + Vector2(cos(orbit) * 270.0, -absf(sin(orbit)) * 190.0), 22, GLOW)
	draw_colored_polygon(PackedVector2Array([Vector2(-20, 290), Vector2(320, 262), Vector2(660, 290), Vector2(660, 400), Vector2(-20, 400)]), DARK.lerp(leaf, 0.3))
	draw_colored_polygon(PackedVector2Array([Vector2(360, 280), Vector2(384, 170), Vector2(376, 80), Vector2(430, 80), Vector2(424, 170), Vector2(452, 282)]), DARK)
	for i in 9:
		var limb := Vector2(402, 120) + Vector2.from_angle(PI + PI * i / 8.0) * Vector2(170, 90)
		draw_line(Vector2(402, 140), limb, DARK, 8.0)
		draw_circle(limb, 40.0 + 6.0 * sin(i * 3.0) + 8.0 * years, leaf.darkened(0.1 * (i % 3)))
	# Dalların ucundaki kartlar: yetenek ağacının ta kendisi.
	for i in 7:
		var card := Vector2(250 + i * 50, 92 + 34 * sin(i * 2.2))
		if years > i / 7.0:
			draw_rect(Rect2(card - Vector2(9, 9), Vector2(18, 18)), DARK)
			draw_rect(Rect2(card - Vector2(7, 7), Vector2(14, 14)), Color("ffe98a"))
	var change := smoothstep(0.45, 0.75, years)
	if change < 1.0:
		_hero(Vector2(306, 246), 0.9, 2, INF, false, Color(FILM, 1.0 - change))
	if change > 0.0:
		draw_set_transform_matrix(_camera)
		_pose(Vector2(300, 294), Vector2.ONE * (2.0 / 3.0))
		BittekinArt.stamp(self, "bittekin", BittekinArt.Mug.BLINK, -BittekinArt.FEET, Color(FILM, change))
		_rest()
		for i in 3:
			draw_string(RetroUI.TITLE_FONT, Vector2(338 + i * 14, 210 - i * 14 - 4 * sin(_t * 3.0)), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 12 + i * 4, Color(STICKY, change))
	draw_string_outline(RetroUI.TITLE_FONT, Vector2(30, 92), "YIL %d" % (1 + int(39.0 * years)), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, 8, DARK)
	draw_string(RetroUI.TITLE_FONT, Vector2(30, 92), "YIL %d" % (1 + int(39.0 * years)), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, GLOW)


const STICKY := Color("fffaf0")


func _draw_wake() -> void:
	_sky(Color("7fc0d8"), Color("e8e0a8"))
	draw_circle(Vector2(560, 96), 34, Color("fff0a0"))
	_ground(272, Color("7a9a4a"))
	draw_rect(Rect2(60, -20, 90, 300), Color("5a3a28"))
	draw_circle(Vector2(100, 40), 110, Color("6a9a3a"))
	# Derede uzaklaşan terlik.
	draw_rect(Rect2(-20, 292, 680, 24), Color("5aa8d8"))
	for i in 9:
		draw_rect(Rect2(fposmod(i * 83.0 + _t * 60.0, 700.0) - 30.0, 297 + 6 * (i % 3), 22, 2), Color(1, 1, 1, 0.5))
	_pose(Vector2(330 + 74 * _t, 294 + 2 * sin(_t * 5.0)), Vector2.ONE * 1.4, 0.12 * sin(_t * 3.0))
	BittekinArt.stamp(self, "terlik", 0, Vector2.ZERO, Color.WHITE)
	var awake := _t > 1.5
	_pose(Vector2(236, 290), Vector2.ONE * (4.0 / 3.0) * Vector2(1.0, 1.0 + 0.12 * sin(PI * _part(1.5, 1.8))), 0.05 * sin(_t * 2.0))
	BittekinArt.stamp(self, "bittekin", BittekinArt.idle(_t) if awake else BittekinArt.Mug.BLINK, -BittekinArt.FEET, Color.WHITE)
	_rest()
	RetroUI.draw_bubble(self, Vector2(334, 130), "höööö... ben kimim?" if awake and _t < 3.4 else ("terliğiiiim!" if _t >= 3.4 else ""))


# Hurdalığın dibi: tozun içinden terlik çıkar. "far" ise yalnızca parıltısı görünür.
func _draw_found() -> void:
	var far := _kind == "far"
	_sky(Color("0d1a18"), Color("24423c"))
	_ground(262, Color("16302a"))
	# Karanlıkta duran devre kartı ve kablolar.
	for i in 9:
		var x := 20.0 + i * 74.0
		draw_line(Vector2(x, -20), Vector2(x + 24.0 * sin(i * 2.0), 120 + 30.0 * sin(i * 1.3)), [Color("8a2f28"), Color("a8862c"), Color("28508a")][i % 3], 5.0)
		draw_rect(Rect2(x, 226 - 10 * (i % 3), 46, 40 + 10 * (i % 3)), Color("0c1614"))
		draw_rect(Rect2(x + 6, 238, 4, 4), Color(0.4, 1.0, 0.5, 0.5 + 0.5 * sin(_t * 4.0 + i)))
	var beam := PackedVector2Array([Vector2(290, -20), Vector2(350, -20), Vector2(450, 300), Vector2(190, 300)])
	draw_colored_polygon(beam, Color(GLOW, 0.16))
	var rise := 0.0 if far else _part(1.0, 2.6)
	var at := Vector2(320, 268 - 26.0 * rise)
	draw_circle(at, 34.0 + 30.0 * rise, Color(GLOW, 0.12 + 0.05 * sin(_t * 4.0)))
	if far:
		var wink := absf(sin(_t * 1.8)) * (1.0 - _part(3.2, 3.8))
		for i in 4:
			var ray := Vector2.from_angle(i * PI * 0.5 + 0.2) * 22.0 * wink
			draw_line(at - ray, at + ray, Color(GLOW, wink), 2.0)
	else:
		_pose(at, Vector2.ONE * (2.0 + 0.4 * rise), 0.25 * sin(_t * 1.4))
		BittekinArt.stamp(self, "terlik", 0, Vector2.ZERO, FILM)
		_rest()
	# Toz yığını önünde durur, parça parça dökülür.
	for i in 26:
		var x := 214.0 + i * 8.6
		var drop := rise * (18.0 + 40.0 * absf(sin(i * 3.1)))
		draw_circle(Vector2(x + (x - 320.0) * rise * 0.5, 286 + drop + 6.0 * sin(i * 1.9)), 15.0 + 5.0 * sin(i * 2.7), Color("5a5f5a").lightened(0.06 * (i % 3)))
	for i in 24:
		var y := fposmod(i * 41.0 - _t * 14.0, 300.0)
		draw_rect(Rect2(230 + fmod(i * 67.0, 180.0) + 8.0 * sin(_t + i), y, 2, 2), Color(GLOW, 0.4))


# İki terlik yan yana, Bittekin bakıyor.
func _draw_reunion() -> void:
	_sky(Color("e8a860"), Color("f4dca0"))
	draw_circle(Vector2(480, 210), 46, Color("fff0c0"))
	_ground(276, Color("6a4a34"))
	var meet := smoothstep(0.6, 2.0, _t)
	_pose(Vector2(404, 286), Vector2.ONE * 1.9, -0.06)
	BittekinArt.stamp(self, "terlik", 0, Vector2.ZERO, Color.WHITE)
	_pose(Vector2(404 + 58 + 150.0 * (1.0 - meet), 288 - 40.0 * sin(PI * meet)), Vector2.ONE * 1.9, 3.0 * (1.0 - meet) + 0.06)
	BittekinArt.stamp(self, "terlik", 0, Vector2.ZERO, Color.WHITE)
	_rest()
	if meet >= 1.0:
		for i in 5:
			var up := fmod(_t * 0.5 + i * 0.21, 1.0)
			draw_string(RetroUI.TITLE_FONT, Vector2(400 + i * 16 + 6.0 * sin(_t * 3.0 + i), 262 - 90 * up), "<3", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.88, 0.28, 0.24, 1.0 - up))
	_pose(Vector2(210, 306), Vector2.ONE * (4.0 / 3.0), 0.03 * sin(_t * 2.0))
	BittekinArt.stamp(self, "bittekin", BittekinArt.Mug.CALM if _t < 3.2 else BittekinArt.idle(_t), -BittekinArt.FEET, Color.WHITE)
	_rest()
	RetroUI.draw_bubble(self, Vector2(300, 140), "...küçülmüş." if _t > 3.2 else "")


func _draw_shelf() -> void:
	draw_rect(Rect2(-20, -20, 680, 400), Color("2c1d1c"))
	var empty := _kind == "empty"
	var pan := 0.0 if empty else 14.0 - 28.0 * _t / _length
	for row in 2:
		var y := 170.0 + row * 122.0
		draw_rect(Rect2(-20, y, 680, 12), RUST)
		draw_rect(Rect2(-20, y + 12, 680, 5), DARK)
		for i in 4:
			var n := row * 4 + i
			var at := Vector2(110 + i * 140 + pan, y)
			var focus := not empty or n == 7
			var tint := Color(1, 1, 1, 1.0 if focus else 0.35)
			if n < 7:
				_pose(at + Vector2(0, -32), Vector2.ONE * 0.62, 0.06 * sin(_t * 2.0 + n))
				BittekinArt.stamp(self, "dev_bit", 3 if int(_t * 1.5 + n) % 5 else 2, Vector2.ZERO, FILM * tint)
				_rest()
			else:
				draw_circle(at + Vector2(0, -30), 46.0, Color(GLOW, 0.1 if not empty else 0.16 + 0.05 * sin(_t * 3.0)))
			draw_rect(Rect2(at + Vector2(-34, -66), Vector2(68, 66)), Color(0.8, 0.95, 1.0, 0.13 * tint.a))
			draw_rect(Rect2(at + Vector2(-34, -66), Vector2(68, 66)), Color(0.85, 0.97, 1.0, 0.6 * tint.a), false, 2.0)
			draw_line(at + Vector2(-26, -56), at + Vector2(-26, -14), Color(1, 1, 1, 0.5 * tint.a), 3.0)
			draw_rect(Rect2(at + Vector2(-30, -76), Vector2(60, 11)), Color(SAND, tint.a))
			draw_rect(Rect2(at + Vector2(-13, -20), Vector2(26, 14)), Color(GLOW, tint.a))
			draw_string(RetroUI.TITLE_FONT, at + Vector2(-13, -9), str(n + 1), HORIZONTAL_ALIGNMENT_CENTER, 26, 11, Color(DARK, tint.a))


func _draw_gift() -> void:
	_sky(DARK, RUST.darkened(0.3))
	_ground(272)
	var pop := _part(2.6, 3.4)
	var jolt := randf_range(-3, 3) * _part(1.0, 2.6) if pop <= 0.0 else 0.0
	var box := Rect2(230 + jolt, 168, 180, 108)
	if pop > 0.0:
		for i in 22:
			var a := -PI + PI * (i + 0.5) / 22.0
			var far := pop * (150.0 + 90.0 * absf(sin(i * 5.3)))
			_bug(Vector2(320, 190) + Vector2.from_angle(a) * far * Vector2(1.4, 1.0), 0.5, int(_t * 9.0 + i) % 2)
	draw_rect(box, Color("c9382c"))
	draw_rect(Rect2(box.position + Vector2(78, 0), Vector2(24, 108)), GLOW)
	_pose(Vector2(320 + jolt + 150 * pop, 160 - 130 * pop), Vector2.ONE, 2.4 * pop)
	draw_rect(Rect2(-100, -14, 200, 26), Color("a82c22"))
	draw_rect(Rect2(-12, -14, 24, 26), GLOW)
	for side: int in [-1, 1]:
		draw_circle(Vector2(side * 18, -24), 14, GLOW)
		draw_circle(Vector2(side * 18, -24), 7, Color("a82c22"))
	_rest()
	draw_rect(Rect2(box.position + Vector2(8, 60), Vector2(62, 26)), STICKY)
	draw_string(RetroUI.TITLE_FONT, box.position + Vector2(8, 78), "BİT YOK", HORIZONTAL_ALIGNMENT_CENTER, 62, 11, DARK)
	_hero(Vector2(104, 218), 1.0, 0, 0.1)


# Emzikli bit; koca kahraman yerde. again: bu sefer üstünde zıplar.
func _draw_baby() -> void:
	var again := _kind == "again"
	_sky(Color("4a5a7a"), SAND)
	_ground(268)
	var fall := _part(1.4, 1.8) if not again else 1.0
	_hero(Vector2(236, 214 + 34 * fall), 1.1, 0, INF, false, FILM, -1.5 * fall)
	var hop := absf(sin(_t * 6.0)) if again else 0.0
	var punch := sin(PI * _part(1.2, 1.5)) if not again else 0.0
	var at := Vector2(400 - 90 * punch, 246) if not again else Vector2(236, 218 - 46 * hop)
	_bug(at, 0.7, 0)
	draw_circle(at + Vector2(0, -3), 5, Color("ff9ab8"))
	draw_arc(at + Vector2(0, 2), 4, 0, TAU, 12, Color("ff9ab8"), 1.5)
	if punch > 0.3 or (again and hop < 0.2):
		_pose(Vector2(300, 170) if not again else Vector2(300, 190), Vector2.ONE * 1.2, -0.12)
		draw_string_outline(RetroUI.TITLE_FONT, Vector2(-60, 0), "CIYK!" if again else "ŞAK!", HORIZONTAL_ALIGNMENT_CENTER, 120, 26, 8, DARK)
		draw_string(RetroUI.TITLE_FONT, Vector2(-60, 0), "CIYK!" if again else "ŞAK!", HORIZONTAL_ALIGNMENT_CENTER, 120, 26, GLOW)
		_rest()
	if fall >= 1.0:
		for i in 5:
			var a := _t * 3.0 + i * TAU / 5.0
			draw_circle(Vector2(190, 212) + Vector2(cos(a) * 26, sin(a) * 8), 3, Color("ffe05a"))
	RetroUI.draw_bubble(self, at + Vector2(0, -30), "agu." if _t > 2.2 or again else "")


# Eski film: sinema şeritleri, tozlar, çizikler, planlar arası kararma.
func _draw_film() -> void:
	var beat := int(_t * 14.0) + _shot * 31
	for i in 10:
		draw_rect(Rect2(fmod(i * 171.3 + beat * 97.7, 640.0), fmod(i * 67.1 + beat * 53.9, 360.0), 2 + i % 2, 2), Color(DARK, 0.55))
	var scratch := fmod(beat * 211.0, 640.0)
	draw_line(Vector2(scratch, 0), Vector2(scratch + 2, 360), Color(GLOW, 0.22), 1.0)
	var fade := maxf(1.0 - _t / 0.3, 1.0 - (_length - _t) / 0.3)
	if fade > 0.0:
		draw_rect(Rect2(0, 0, 640, 360), Color(0.03, 0.015, 0.015, fade))
	draw_rect(Rect2(0, 0, 640, BAR), Color.BLACK)
	draw_rect(Rect2(0, 360 - BAR, 640, BAR), Color.BLACK)
	if _scene != "title":
		draw_string(ThemeDB.fallback_font, Vector2(16, 25), _title, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(GLOW, 0.65))
	draw_string(ThemeDB.fallback_font, Vector2(424, 25), "[tıkla: sonraki sahne]", HORIZONTAL_ALIGNMENT_RIGHT, 200, 9, Color(GLOW, 0.45))
	var shown := _caption.left(int(maxf(0.0, _t - 0.25) * 30.0))
	draw_string(RetroUI.TITLE_FONT, Vector2(0, 345), shown, HORIZONTAL_ALIGNMENT_CENTER, 640, 13, GLOW)
