class_name W3Skins
extends Node2D
## Disket'in gardırobu. Oyuncu hazır olunca wear(oyuncu, "kedi", "pati") yeter.
## Kimlikler düz yazı. Boş kostüm eski Disket, boş iz kapalı demek.

const PHASES := 6
const CELL := Vector2i(112, 104)
const COUNT := 26
const PERIOD := 0.125
const STEP := 1.0 / 45.0
const LIMIT := 13


class Look extends Resource:
	var id: String
	var title: String
	var line: String
	var body: String
	var hand: String
	var knife: String
	var offset: Vector2

	func _init(key: String, label: String, joke: String, shift: Vector2 = Vector2.ZERO) -> void:
		id = key
		title = label
		line = joke
		body = "disket" if key.is_empty() else "avci/" + key
		hand = body + "_el"
		knife = body + "_bicak"
		offset = shift


static var original := Look.new("", "Avcı Disket", "Poşet yırtık. Hâlâ çöp kokuyorum.")
static var all: Array[Look] = [
	Look.new("geri", "Marketten Dönen", "Cipse çıktım. Döndüm, başka bilgisayardayım. Yine aynı basamak."),
	Look.new("fis", "Yazdırma Kuyruğu", "İptal ettim. İptal ettiğimin fişini bastı."),
	Look.new("kedi", "Telif Miyavı", "Kedimi geri aldım. Altı pati de imzayı tanıdı."),
	Look.new("modem", "Sümüklü Modem", "Çekiyor. Kabloyu arkasından çekiyor."),
	Look.new("cay", "Demlik Bellek", "Şekeri diske attım. Karıştırınca biçimlendi."),
	Look.new("zip", "Zipzilli Timsah", "Arşivi açarken iki parmağımı içeride unuttum."),
	Look.new("posta", "İstenmeyen Pelikan", "Gagasında 846 okunmamış ileti var. Biri kıpırdıyor."),
	Look.new("fare", "Çift Tık Tavşanı", "Fare diye aldım. Kabloyu kemirip kablosuz oldu."),
	Look.new("saksi", "Etobur Kısayol", "Bir kere gübreledim. Şimdi kök dizini istiyor."),
	Look.new("goz", "Gizlilik Ayarı", "Kamerayı bantladım. Bandın fotoğrafını yolladı."),
	Look.new("dosya", "Klasör Yengeci", "İki dosyayı tek kıskaçla tutunca birleştiriyor."),
	Look.new("balik", "İndirme Hamsisi", "Yüzde doksan dokuzda kılçığı takıldı."),
	Look.new("imza", "Islak İmza", "Ana Model imzamı kopyaladı. Mürekkep onu tanıyıp ısırdı."),
]
## Baki'nin formları (W3Forms) giyilince Disket'in hali. Gardıropta görünmez.
static var dals: Array[Look] = [
	Look.new("geri_istif", "İstif", ""), Look.new("geri_hinc", "Hınç", ""), Look.new("geri_uyku", "Uyku", ""),
	Look.new("geri_kibir", "Kibir", ""), Look.new("geri_obur", "Obur", ""),
]

var skin: Look
var trail_id := ""
var _player: W3Player
var _pen := W3Iz.new(self)
var _points := PackedVector2Array()
var _last := -1.0
var _clock := 0.0
var _row := -1


func _ready() -> void:
	z_index = -1
	material = W3Art.bright()
	process_priority = 10


static func by_id(id: String) -> Look:
	for look: Look in all + dals:
		if look.id == id:
			return look
	return original


## Oyuncunun o anki kılığı: form giyiliyse formun hali, yoksa gardıropta seçilen. Seçilmiş başka kostüme form dokunmaz.
static func refresh(game: W3Game) -> void:
	var p := game.progress
	var id := p.skin
	if not p.form.is_empty() and id in ["", "geri"]:
		id = "geri_" + p.form
	wear(game.player, id, p.trail)


## Bir pozun ve faz satırının sayfadaki dikdörtgeni (önizleme ve gardırop için).
static func frame_rect(look: Look, pose: int, phase := 0) -> Rect2:
	var col := clampi(pose, 0, COUNT - 1)
	var row := 0 if look.id.is_empty() else posmod(phase, PHASES)
	return Rect2(col * CELL.x, row * CELL.y, CELL.x, CELL.y)


## Aynı oyuncuya ikinci defa giydirince yeni düğüm veya sinyal birikmez.
static func wear(player: W3Player, id: String, trail: String = "") -> W3Skins:
	if not is_instance_valid(player) or player._body == null or player._blade == null or player._glove == null:
		return null
	var outfit: W3Skins
	for child: Node in player.get_children():
		if child is W3Skins:
			outfit = child as W3Skins
			break
	if outfit == null:
		outfit = W3Skins.new()
		outfit._player = player
		outfit.z_index = -1
		outfit.material = W3Art.bright()
		outfit.process_priority = 10
		player.add_child(outfit)
	outfit._change(by_id(id), trail)
	return outfit


func _change(look: Look, trail: String) -> void:
	skin = look
	trail_id = trail if W3Iz.NAMES.has(trail) else ""
	_points.clear()
	_last = -1.0
	_clock = _player._age if is_instance_valid(_player) else 0.0
	_row = -1
	_dress(_player._body, skin.body, COUNT, skin.offset)
	_dress(_player._blade, skin.knife, 3)
	_dress(_player._glove, skin.hand, 3)
	sync()
	queue_redraw()


## W3Art pozu sütundan seçer. Satır seçimini ayrı tut ki bekleyince de fiş uzasın.
func _dress(sprite: Sprite2D, page: String, count: int, shift: Vector2 = Vector2.ZERO) -> void:
	var frame := clampi(sprite.frame, 0, count - 1)
	var size := sprite.scale
	var flip_h := sprite.flip_h
	var flip_v := sprite.flip_v
	W3Art.dress(sprite, page)
	sprite.scale = size
	sprite.vframes = 1
	sprite.hframes = count
	sprite.region_enabled = false
	sprite.offset = shift
	sprite.flip_h = flip_h
	sprite.flip_v = flip_v
	sprite.frame = frame
	var lit := sprite.get_node_or_null("glow") as Sprite2D
	if lit != null:
		lit.vframes = 1
		lit.hframes = count
		lit.region_enabled = false
		lit.offset = shift
		lit.flip_h = flip_h
		lit.flip_v = flip_v
		lit.frame = frame


func _process(_delta: float) -> void:
	sync()


func sync() -> void:
	if skin == null or not is_instance_valid(_player):
		return
	var clock := _player._age
	var row := posmod(int(floorf(clock / PERIOD)), PHASES)
	var body := _player._body
	var glow := body.get_node_or_null("glow") as Sprite2D
	if not skin.id.is_empty() and row != _row:
		_row = row
		var region := Rect2(0, row * CELL.y, COUNT * CELL.x, CELL.y)
		body.region_rect = region
		body.region_enabled = true
		if glow != null:
			glow.region_rect = region
			glow.region_enabled = true
	if glow != null:
		glow.frame = body.frame
		glow.flip_h = body.flip_h
		glow.flip_v = body.flip_v
	for part: Sprite2D in [_player._blade, _player._glove]:
		var extra := part.get_node_or_null("glow") as Sprite2D
		if extra != null:
			extra.frame = part.frame
			extra.flip_h = part.flip_h
			extra.flip_v = part.flip_v
	if trail_id.is_empty():
		return
	if clock < _last:
		_points.clear()
		_last = -1.0
	_clock = clock
	if clock - _last >= STEP:
		_last = clock
		var point := _player.position - Vector2(0, 23)
		if not _points.is_empty() and point.distance_squared_to(_points[0]) > 32.0 * 32.0:
			_points.clear()
		_points.insert(0, point)
		if _points.size() > LIMIT:
			_points.resize(LIMIT)
		queue_redraw()
	elif _points.size() >= 2:
		queue_redraw()


func _draw() -> void:
	if trail_id.is_empty() or _points.size() < 2:
		return
	# Dururken üst üste ışık yığma. Dönüşte, aynı yere gelince ikinci izi de atla.
	var local := PackedVector2Array()
	for point: Vector2 in _points:
		var at := point - _player.position
		if local.is_empty() or at.distance_squared_to(local[-1]) >= 5.0:
			local.append(at)
	_pen.draw(trail_id, _clock, local)
