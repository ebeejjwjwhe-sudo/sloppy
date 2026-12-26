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
	Look.new("subaru", "Eşofmanlı F5", "Az önce bir şey oldu sanki. Neyse, poşette cips hâlâ duruyor."),
	Look.new("ram", "Paspaslı Abla", "Masaüstünü sildim. Simgeler de çıktı, bir daha basma."),
	Look.new("rem", "Vileda Hanım", "Kovayı devirdim. Zincirli fırçayla toparladım."),
	Look.new("aldebaran", "Teneke Niyazi", "Miğferi çıkaramıyorum. Konserve açacağı olan?"),
	Look.new("reinhard", "Kızıl Fırça", "Çekince bütün klasörler hizaya geçiyor."),
	Look.new("kyouma", "Mikrodalga Meczubu", "Muhahaha! Muzu yine jele çevirdim. Örgüt bu kuyuyu da mı bastı?"),
	Look.new("daru", "Tostçu Haker", "Kodu iki dakikada kırarım ama önce iki boyutlu mola."),
	Look.new("braun", "Tüplü Kel", "Tüplü monitörü bozanın kirasını ikiye katlarım."),
	Look.new("kurisu", "Asabi Çatal", "Bana zombi deme! Ayrıca zaman makinesi mikrodalgadan yapılmaz."),
	Look.new("sunraku", "Kuş Kafalı", "Zırhı sattım, gaga bedava. Çöp oyunlardan antremanlıyım."),
	Look.new("light", "Cipsli Defter", "Bir elma, bir cips, bir de şu kara defter. Adın neydi senin?"),
	Look.new("elle", "Uykusuz Çömel", "Yüzde beş ihtimalle bu kuyuda suçlu sensin. Küp şeker var mı?"),
	Look.new("ryuk", "Elmacı Zargana", "İnsanların masaüstü çok ilginç. Bu elmalar sulu mu bari?"),
	Look.new("gojo", "Gözü Bağlı Artist", "Merak etme, en güçlü benim. Kuyu bile dokunamıyor."),
	Look.new("luffy", "Hasır Şapkalı", "Bu kuyunun kralı ben olacağım! Aşağıda et var mı?"),
	Look.new("zoro", "Yolunu Kaybeden", "Üçüncü kata inecektim, yanlışlıkla başka oyuna çıktım."),
	Look.new("naruto", "Turuncu Ninja", "Kage Bunshin açtım, kopyalarım bile parkurdan düştü!"),
	Look.new("goku", "Süper Savaşçı", "Bu Boss güçlü duruyor! Önce karnımı doyurayım."),
	Look.new("guts", "Kara Kılıççı", "Kılıç demek zor, daha çok koca bir demir kütlesi."),
	Look.new("frieren", "Bin Yıllık Elf", "Sandık kesin taklitçi değil, bu sefer içinde büyü var."),
	Look.new("saatci", "Saatçi", "Düştüğüm anı cebime koydum. Saniye kolu hâlâ ters dönüyor."),
	Look.new("gelgit", "Gelgit", "Dalgayı yakaladım. Şimdi de saçımı bırakmıyor."),
	Look.new("kor", "Kor Usta", "Anahtar her kilidi açıyor. Biraz ısıtınca."),
	Look.new("tunc", "Tunç Nöbetçi", "Miğferin gözü gece görüyor. Ben gündüz de zor görüyorum."),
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
	Look.new("subaru_istif", "Kupon Ağası", ""), Look.new("subaru_hinc", "Kin Kutusu", ""),
	Look.new("subaru_uyku", "Yorgan Bey", ""), Look.new("subaru_kibir", "Ego Paşa", ""),
	Look.new("subaru_obur", "Ak Mide", ""),
	Look.new("saatci_istif", "Altın Saat", ""), Look.new("saatci_hinc", "Kızıl Saat", ""),
	Look.new("saatci_uyku", "Gece Saati", ""), Look.new("saatci_kibir", "Taçlı Saat", ""),
	Look.new("saatci_obur", "Ak Saç", ""),
]

var skin: Look
var trail_id := ""
var _player: W3Player
var _pen := W3Iz.new(self)
var _points := PackedVector2Array()
var _last := -1.0
var _clock := 0.0
var _row := -1
var _rewind_left := 0.0


func _ready() -> void:
	z_index = -1
	material = W3Art.bright()
	process_priority = 10
	if _player != null and _player.game != null:
		_player.game.happened.connect(_on_event)


func _on_event(event: StringName, _detail: Dictionary) -> void:
	if event in [&"fell", &"lost", &"restored"] and skin != null and (skin.id.begins_with("saatci") or skin.id.begins_with("subaru") or skin.id == "kyouma"):
		_points.clear()
		_rewind_left = 0.65 if skin.id == "kyouma" else 0.55
		queue_redraw()


static func by_id(id: String) -> Look:
	for look: Look in all:
		if look.id == id:
			return look
	for look: Look in dals:
		if look.id == id:
			return look
	return original


## Gardıroba yalnız temel kılık yazılır. Kart, kopya ve oyuncu aynı dalı görür.
static func resolve(id: String, form: String) -> Look:
	if not form.is_empty() and W3Forms.LIST.has(form):
		if id in ["saatci", "subaru"]:
			return by_id(id + "_" + form)
		if id in ["", "geri"]:
			return by_id("geri_" + form)
	return by_id(id)


static func refresh(game: W3Game) -> void:
	var p := game.progress
	wear(game.player, resolve(p.skin, p.form).id, p.trail)


## Çağıran konum, açı ve ölçeği ayarlar. Mini oyunlar ayrı Sprite2D kullanmıyor.
static func draw_part(canvas: CanvasItem, look: Look, part: String, frame: int, time: float, tint := Color.WHITE) -> void:
	var page := look.body if part == "disket" else (look.hand if part == "disket_el" else look.knife)
	var texture := W3Art.texture(page)
	if texture == null:
		return
	var src := frame_rect(look, frame, int(time / PERIOD))
	if part != "disket":
		var size := Vector2(texture.get_width() / 3.0, texture.get_height())
		src = Rect2(Vector2(size.x * frame, 0), size)
	canvas.draw_texture_rect_region(texture, Rect2(-src.size * 0.5, src.size), src, tint)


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
	_rewind_left = 0.0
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


func _process(delta: float) -> void:
	if _rewind_left > 0.0:
		_rewind_left = maxf(0.0, _rewind_left - delta)
		queue_redraw()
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
		var count := 20 if trail_id == "nabiz" else LIMIT
		if _points.size() > count:
			_points.resize(count)
		queue_redraw()
	elif _points.size() >= 2:
		queue_redraw()


func _draw() -> void:
	if _rewind_left > 0.0:
		if skin != null and skin.id == "kyouma":
			# Reading Steiner: dünya çizgisi kayarken turuncu Nixie + yeşil CRT hayaletleri birleşir.
			var left := _rewind_left / 0.65
			for side: float in [-1.0, 1.0]:
				var offset := Vector2(side * 76.0 * left * left, -44.0 * W3Art.PX + sin(left * TAU) * 8.0)
				draw_set_transform(offset, side * 0.14 * left, Vector2(1.0, 1.0) * W3Art.PX)
				var hue := Color("ff9e32") if side < 0.0 else Color("5dff9e")
				draw_part(self, skin, "disket", 12 if left > 0.5 else 13, _rewind_left, Color(hue, sin(left * PI) * 0.72))
			draw_set_transform(Vector2.ZERO)
		else:
			# İki taraftaki hayaletler koşu pozlarını tersten oynayıp oyuncuda birleşir.
			var left := _rewind_left / 0.55
			for side: float in [-1.0, 1.0]:
				var offset := Vector2(side * 68.0 * left * left, -44.0 * W3Art.PX - sin(left * PI) * 12.0)
				draw_set_transform(offset, 0, Vector2(-side, 1.0) * W3Art.PX)
				var tint := Color(W3Forms.tint(_player.game.progress.form), sin(left * PI) * 0.6)
				draw_part(self, skin, "disket", 4 + int(left * 7), _rewind_left, tint)
			draw_set_transform(Vector2.ZERO)
	if trail_id.is_empty() or _points.size() < 2:
		return
	# Dururken üst üste ışık yığma. Dönüşte, aynı yere gelince ikinci izi de atla.
	var local := PackedVector2Array()
	for point: Vector2 in _points:
		var at := point - _player.position
		if local.is_empty() or at.distance_squared_to(local[-1]) >= 5.0:
			local.append(at)
	_pen.draw(trail_id, _clock, local, W3Forms.tint(_player.game.progress.form) if _player.game != null else Color.WHITE)
