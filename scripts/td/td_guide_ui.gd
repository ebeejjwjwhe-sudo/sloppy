extends "res://scripts/bittekin_ui.gd"
## HALİS NASYON v0.1: World 2'nin anlatıcısı. Ana Model'in çöpe atılmış ilk sürümü; emin emin yanılır, sıcaklığı sıfıra inince doğruyu söyler.
## Pencere, balon ve dürtme düzeni Bittekin'inkidir (bittekin_ui.gd); kılığı, sesi, lafları ve siniri burada değişir.

const Talk := preload("res://scripts/td/td_lines.gd")
const Sorry := preload("res://scripts/td/td_sorry.gd")
const Films := preload("res://scripts/bridge_film.gd")
const LobbyTour := preload("res://scripts/td/td_tour.gd")

var game: TdGame
## Son konuda kapıyı kırıp giren Bittekin konuşuyor.
var _guest := false


func _init() -> void:
	# World 1 için oluşturulan ama bu sahneye hiç girmeyecek düğümler.
	var unused_view: Control = _shatter.get("_view")
	if is_instance_valid(unused_view) and unused_view.get_parent() == null:
		unused_view.free()
	_shatter.free()
	_film.free()
	_shatter = Sorry.new()
	_film = Films.new()


func _ready() -> void:
	super()
	game.finished.connect(_on_finished)


# ---------------------------------------------------------------- kim konuşuyor

# Defteri ve KATALOG'u oklarla gezdirir.
func _make_walk() -> Tour:
	var walk := LobbyTour.new()
	walk.game = game
	add_child(walk)
	walk.finished.connect(_on_walked)
	return walk


func _title() -> String:
	return "BİTTEKİN  /  KAPIYI KIRDI" if _guest else "HALİS NASYON  /  SÜRÜM 0.1"


func _stamp_text() -> String:
	return "SICAKLIK 0"


func _captions() -> PackedStringArray:
	return ["HAKLISIN HALİS", "DEVAM ET", "TABİİ, DEVAM"]


func _paint_hero(canvas: CanvasItem, mug: int, feet: Vector2, size: float, swing: float, tilt: float, squash: Vector2) -> void:
	if _guest:
		super(canvas, mug, feet, size, swing, tilt, squash)
	else:
		HalisArt.draw(canvas, mug as HalisArt.Mug, feet, size, swing, tilt, squash)


func _idle_mug() -> int:
	return super() if _guest else int(HalisArt.idle(_clock))


func _talk_mug(mood: String) -> int:
	return super(mood) if _guest else int(HalisArt.chatter(mood, _clock))


func _voice(kind: String) -> void:
	if _guest:
		super(kind)
	else:
		AudioManager.play_halis(kind)


func _words(pool: String) -> String:
	return Talk.HALIS[pool].pick_random()


# "b:" ile başlayan satırı Bittekin söyler.
func _step() -> void:
	if not _queue.is_empty():
		var line: String = _queue[0]
		var guest := line.begins_with("b:")
		if guest:
			_queue[0] = line.substr(2)
		if guest != _guest and not line.begins_with("f:"):
			_guest = guest
			_enter = 0.25
			RetroUI.set_title(_bar, _title())
			if guest:
				AudioManager.play_case_knock(6)
	super()


func _close() -> void:
	super()
	_guest = false
	RetroUI.set_title(_bar, _title())


# ---------------------------------------------------------------- ne zaman konuşur

func _topic_data(id: String) -> Dictionary:
	return Talk.TOPICS[id]


func _topic_ids() -> Array:
	return Talk.TOPICS.keys()


# Bariyerde tanışılmadan defterde görünmez.
func _known() -> bool:
	return "halis_ders" in GameManager.guide_seen or game.progress.cleared > 0


# Yalnız filmden oluşan konu SİNEMA'nın film rafındadır.
func heard() -> Array:
	return super().filter(func(item: Array) -> bool: return item[0] != "halis_giris")


# Bariyerdeki oyun okunmaz, defterden yeniden oynanır.
func present(topic: String, watching := false) -> void:
	if topic == "halis_ders" and _free():
		cancel()
		get_node("../Lesson").replay()
		return
	super(topic, watching)


func _free() -> bool:
	return game.phase == TdGame.Phase.HUB and not GameManager.is_admin_open and not get_tree().paused


# Atlanan konu kalmaz ama art arda da binmez: yalnızca son açılan anlatılır.
func _pending() -> String:
	if "halis_giris" not in GameManager.guide_seen:
		return "halis_giris"
	if not _known():
		return ""
	var topic: String = Talk.BOARD_TOPICS[game.progress.cleared]
	if topic not in GameManager.guide_seen:
		return topic
	# Oynayarak ya da kartla açılanlar.
	var p := game.progress
	for extra: Array in [["halis_lobi", p.runs > 0 and "halis_ders" in GameManager.guide_seen], ["halis_bodrum", p.has("bodrum")], ["halis_kablo", game.has_cable()]]:
		if extra[1] and extra[0] not in GameManager.guide_seen:
			return extra[0]
	return ""


func _on_finished(summary: Dictionary) -> void:
	_nag = randf_range(14.0, 22.0)
	_taunt = Talk.WIN.pick_random() if summary.won else Talk.pick_loss(summary.wave, summary.kills)


func _on_broke() -> void:
	if _broke_wait <= 0.0 and _grudge <= 0.0 and _known():
		_broke_wait = 14.0
		_say(Talk.BROKE.pick_random())
