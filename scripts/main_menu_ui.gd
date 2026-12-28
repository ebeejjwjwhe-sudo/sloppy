extends "res://scripts/menu_ui.gd"
## Ana menü: masa örtüsünün üstünde bir defter sayfası, çevresinde canlanan çıkartmalar.

signal settings_requested

const SPLASHES := [
	"Artık WinRAR değil, hamamböceği sıkıştırıyor!",
	"Lütfen bekleyin... sonsuza kadar.",
	"Bu build'de fazla parmak var.",
	"Dayı onayladı, gerisi önemli değil.",
	"Kira bu ay da yok hocam.",
	"3 saatte kodlanmadı. Maalesef.",
	"Bu karidesi elimle yaptım.",
	"Arkanı dönünce menü değişmiyor!",
	"Önceki hayatında çizerdin, şimdi disketsin.",
]
const WORD := "SLOPPY"
## Açılış filmi izlenince guide_seen'e yazılan ad.
const OPENING := "acilis"
const TINTS := [Color("e2483d"), Color("f7c331"), Color("4a9be0"), Color("8ed454"), Color("f08bb0"), Color("ef8432")]
## Masadaki çıkartmalar: sayfa, konum, büyütme, kare hızı, kare sayısı.
const CAST := [
	["roach_normal", Vector2(352, 322), 1.0, 8.0, 4], ["roach_baby", Vector2(400, 334), 1.0, 11.0, 4],
	["intern", Vector2(588, 60), 1.0, 9.0, 4], ["popup", Vector2(596, 194), 1.0, 7.0, 4],
	["clippy", Vector2(366, 58), 1.0, 5.0, 4],
]
var _board := ColorRect.new()
var _splash: Label
var _elapsed := 0.0
var _was_paused := false
var _buttons: Array[Button] = []
var _chapter: Button
var _hunt: Button
var _walk: Button
var _pit: Button
var _replay: Button


func _ready() -> void:
	_board.color = RetroUI.BG_CRT
	_place(_board, Rect2(0, 0, 640, 360))
	_board.draw.connect(_draw_board)
	_splash = _label("", Rect2(40, 128, 260, 30), 10, RetroUI.PEN_BLUE)
	_splash.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_splash.pivot_offset = _splash.size / 2
	_splash.rotation = -0.03
	_buttons.append(_button("OYNA / DEVAM ET", Rect2(58, 168, 224, 44), _play, GREEN, 17))
	_chapter = _button("BÖLÜM 2: ÇÖP KUTUSU", Rect2(58, 210, 224, 30), GameManager.open_chapter.bind(GameManager.CHAPTER_2), AMBER, 11)
	_hunt = _button("BÖLÜM 3: MASAÜSTÜ AVI", Rect2(58, 236, 224, 24), GameManager.open_chapter.bind(GameManager.CHAPTER_3), Color("e2684a"), 11)
	_walk = _button("4: YÜRÜ BAKALIM", Rect2(58, 252, 109, 20), GameManager.open_chapter.bind(GameManager.CHAPTER_4), Color("8fd0e8"), 9)
	_pit = _button("5: ZEMİN KAT", Rect2(173, 252, 109, 20), GameManager.open_chapter.bind(GameManager.CHAPTER_5), Color("a898e0"), 9)
	_buttons.append(_button("AYARLAR", Rect2(58, 222, 224, 32), settings_requested.emit, PLAIN, 13))
	_buttons.append(_button("ÇIKIŞ", Rect2(58, 264, 224, 32), get_tree().quit, PLAIN, 13))
	GameManager.progress_restored.connect(_arrange)
	_label("v0.29 - Bölüm 1: " + GameManager.current_world.world_name, Rect2(40, 306, 260, 16), 8, RetroUI.PENCIL)
	_replay = _button("AÇILIŞI İZLE", Rect2(116, 323, 108, 17), _watch, PLAIN, 8)
	open()


func open() -> void:
	AudioManager.stop_game_sounds()
	AudioManager.music.menu_open = true
	_was_paused = get_tree().paused
	get_tree().paused = true
	_splash.text = SPLASHES.pick_random()
	_arrange()
	show()


# Bölüm düğmeleri bir önceki dünya bitince görünür, ötekiler onlara yer açar.
func _arrange() -> void:
	_chapter.visible = GameManager.chapter2_unlocked
	_hunt.visible = GameManager.is_chapter3_open()
	_replay.visible = OPENING in GameManager.guide_seen
	var rows := [Vector2(168, 36), Vector2(246, 26), Vector2(278, 26)] if _chapter.visible else [Vector2(168, 44), Vector2(222, 32), Vector2(264, 32)]
	if _hunt.visible:
		rows = [Vector2(166, 34), Vector2(258, 22), Vector2(283, 22)]
	_chapter.position.y = 203.0 if _hunt.visible else 210.0
	_chapter.size.y = 24.0 if _hunt.visible else 30.0
	_hunt.position.y = 230.0
	# Prototipler yalnız bir kez girildiyse görünür.
	_walk.visible = FileAccess.file_exists(GameManager.CHAPTER_4_SAVE)
	_pit.visible = FileAccess.file_exists(GameManager.CHAPTER_5_SAVE)
	if _walk.visible or _pit.visible:
		rows = [Vector2(162, 32), Vector2(267, 19), Vector2(287, 19)]
		_chapter.position.y = 197.0
		_chapter.size.y = 21.0
		_hunt.position.y = 220.0
		_walk.position.y = 245.0 if _hunt.visible else 221.0
		_pit.position.y = _walk.position.y
	_hunt.size.y = 23.0 if _walk.visible or _pit.visible else 24.0
	for i in _buttons.size():
		_buttons[i].position.y = rows[i].x
		_buttons[i].size.y = rows[i].y


func _play() -> void:
	hide()
	var film := get_parent().get_node_or_null("OpeningFilm")
	if film != null and OPENING not in GameManager.guide_seen:
		# İlk oyun: önce film. Oyun arkada duraklamış bekler, göz kapakları onun üstüne açılır.
		film.finished.connect(_opened, CONNECT_ONE_SHOT)
		film.play()
		return
	AudioManager.music.menu_open = false
	get_tree().paused = _was_paused


func _opened() -> void:
	GameManager.guide_seen.append(OPENING)
	GameManager.save_game()
	_play()


# Filmi yeniden izletir; sonunda gözler menüye açılır.
func _watch() -> void:
	get_parent().get_node("OpeningFilm").play()


func _process(delta: float) -> void:
	if visible:
		_elapsed += delta
		_splash.scale = Vector2.ONE * (1.0 + 0.024 * sin(_elapsed * 3.0))
		_board.queue_redraw()


func _draw_board() -> void:
	RetroUI.draw_cloth(_board, Rect2(0, 0, 640, 360))
	_draw_page()
	_draw_logo()
	for item: Array in CAST:
		var beat: float = _elapsed * item[3]
		_board.draw_set_transform(item[1] + Vector2(0, -absf(sin(beat * PI * 0.5)) * 2.0), 0.08 * sin(beat * PI * 0.25))
		CastArt.stamp(_board, item[0], int(beat) % int(item[4]), 0, item[2])
	# Sahnenin yıldızı: ara sıra kahkaha atan Boss, yanında çaycı Dayı.
	var laugh := fmod(_elapsed, 6.0) > 4.8
	var breath := 0.02 * sin(_elapsed * (30.0 if laugh else 3.0))
	_board.draw_set_transform(Vector2(478, 164), 0.03 * sin(_elapsed * 1.3), Vector2(1.0 + breath, 1.0 - breath))
	var face := BossCockroach.Face.LAUGH if laugh else (BossCockroach.Face.BLINK if fmod(_elapsed, 2.7) < 0.12 else BossCockroach.Face.GRIN)
	CastArt.stamp(_board, "boss", face, int(_elapsed / 6.0) % CastArt.GRID["boss"].y, 1.8)
	_board.draw_set_transform(Vector2(528, 300))
	CastArt.stamp(_board, "guard", 2 + int(_elapsed * 3.0) % 2 if fmod(_elapsed, 5.0) > 3.9 else int(_elapsed * 1.6) % 2, 0, 1.0)
	_board.draw_set_transform(Vector2.ZERO)
	RetroUI.draw_bubble(_board, Vector2(478, 40), "hehehe" if laugh else "")
	RetroUI.draw_bubble(_board, Vector2(536, 258), "Kimi aradın?" if fmod(_elapsed, 9.0) < 2.2 else "")


# Spiralli, kareli defter sayfası.
func _draw_page() -> void:
	_board.draw_set_transform(Vector2(170, 180), -0.012)
	_board.draw_rect(Rect2(-144, -158, 296, 326), Color(RetroUI.INK_BLACK, 0.45))
	_board.draw_rect(Rect2(-149, -163, 298, 328), RetroUI.INK_BLACK)
	_board.draw_rect(Rect2(-148, -162, 296, 326), RetroUI.PANEL_BEIGE)
	for x in range(-140, 148, 12):
		_board.draw_rect(Rect2(x, -162, 1, 326), RetroUI.GRID_BLUE)
	for y in range(-152, 164, 12):
		_board.draw_rect(Rect2(-148, y, 296, 1), RetroUI.GRID_BLUE)
	_board.draw_rect(Rect2(-126, -162, 1, 326), Color(RetroUI.PEN_RED, 0.45))
	for i in 13:
		var y := -148 + i * 25
		_board.draw_circle(Vector2(-138, y), 4, RetroUI.INK_BLACK)
		_board.draw_arc(Vector2(-145, y), 7, 0.4, PI + 1.2, 12, Color("a9adb8"), 3)
	_board.draw_set_transform(Vector2.ZERO)


# Gazeteden kesilmiş harfler: her biri ayrı kâğıt, ayrı açı.
func _draw_logo() -> void:
	for i in WORD.length():
		var drop := clampf(_elapsed * 3.0 - i * 0.25, 0.0, 1.0)
		if drop <= 0.0:
			continue
		var sway := 0.05 * sin(_elapsed * 1.7 + i * 1.3)
		_board.draw_set_transform(Vector2(62 + i * 43, 76 + (i % 2) * 9), [-0.12, 0.09, -0.05, 0.13, -0.1, 0.07][i] + sway, Vector2.ONE * (1.0 + 1.2 * (1.0 - drop)))
		var card := Rect2(-21, -30, 42, 58)
		_board.draw_rect(Rect2(card.position + Vector2(3, 4), card.size), Color(RetroUI.INK_BLACK, 0.4 * drop))
		_board.draw_rect(card.grow(1), Color(RetroUI.INK_BLACK, drop))
		_board.draw_rect(card, Color(TINTS[i], drop))
		_board.draw_string(RetroUI.TITLE_FONT, Vector2(-21, 18), WORD[i], HORIZONTAL_ALIGNMENT_CENTER, 45, 54, Color(RetroUI.STICKER if i % 2 == 0 else RetroUI.INK_BLACK, drop))
	_board.draw_set_transform(Vector2.ZERO)
