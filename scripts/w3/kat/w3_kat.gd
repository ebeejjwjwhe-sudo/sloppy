class_name W3Kat
extends Node2D
## Bir katın oyunu: bütün ekranı kaplar (640x360), kendi kuralı ve kendi görünüşü vardır. Odadaki makinede [E] ile başlar, [Q] ile çıkılır, [E] tezgâhı açar.
## Alt sınıf dosyası: scripts/w3/kat/w3_kat_<id>.gd. Üstteki 22 piksel ortak şeridindir (W3HudUI), oraya çizme.
##
## Alt sınıfın sabitleri:
##   NAME: String, HOW: Array[String] (nasıl oynanır, en çok 4 kısa satır), COUNT: String (feat() sayacının adı; ucubelerin "need"i buna bakar)
##   JOBS: [{id, text, need, most?, how, did, sec?, event?}]    geçiş fişi: yedi iş, beşi altındaki yolu açar; kod job("...") ile sayar, "most" işte en iyi sayı yazılır.
##         Vardiyası olan katta bu sırayla TEK TEK oynanır (w3_vardiya.gd zincir). how: [[tuş, "kısa söz"]] iş kartındaki adımlar, did: sonuçta sayının adı,
##         sec: süresi, event: iş başlayınca çağrılan olay. Tuşlar: W3GosterUI.KEYS.
##   SHOW: {verb, steps: [[tuş, "kısa söz"]], pay, time, warm, goal}    ilk giriş (w3_goster_ui.gd): fiil, ana döngünün adımları, paranın nereden geldiği,
##         robotun kaç saniye göstereceği, ısınmada istenen COUNT ve hedefin yazısı. Sözlerde şaka yok, ne yapılacağı yazar.
##   BOARD: [{id, name, text, cost, grow, most, value, unit, sheet, frame, base?, kind?: "u" (ucube: oyunu değiştirir), bad?: bedeli, need?: feat bu sayıya gelmeden görünmez}]
##   DEX: [{id, name, text, rare: 0-5, sheet, frame}]    bulunan şeyler (note() ile yazılır)
##   RULES: {kural: {name, text}}    yedi kural kartının bu kattaki gerçek etkisi; kod rule("...") ile sorar
##   COMBOS: [{id, a, b, name, text}]    iki geliştirme birlikte; b "kat:geliştirme" olabilir; kod combo("...") ile sorar
##   BAKI: {form: {need, name, text}}    form giyiliyken ve geliştirme alınmışken; kod baki("...") ile sorar
##
##   WILD: {name, text, wait?}, PEEK: {sheet, frame, frames, line}    coşku ve üst kata uzanan yaratık (w3_cosku.gd, w3_kaos.gd)
##
## Alt sınıfın işlevleri: begin(), step(delta), bot(delta), _draw(). step() quiet iken de tam çalışır, yalnız gösteri yapmaz.

const SCREEN := Vector2(640, 360)
const TOP := 22.0
const BOLD := preload("res://assets/fonts/sloppy_kalin.ttf")
const THIN := preload("res://assets/fonts/sloppy.ttf")
const ECHO_WAIT := 0.4
const SORE_TIME := 1.5

var game: W3Game
var room: W3Room
var id := ""
var index := 0
var quiet := false
var pad := W3Pad.new()
var fx := W3Fx.new()
var clock := 0.0
## Bu girişte kazanılan para, turun tek seferdeki en büyük kazancı.
var gained := 0.0
var best := 0.0
## Ekrana yazılmayı bekleyen kuruşlar: "+0.2" yerine birikince "+1" yazar.
var _dust := 0.0
var _count := 0
var _sore := 0.0
var _echoes: Array[Dictionary] = []


func setup(to_game: W3Game, to_room: W3Room) -> void:
	game = to_game
	room = to_room
	id = room.data.id
	index = room.index
	quiet = game.quiet
	name = "Kat_" + id
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fx.game = game
	# Paralar ortak şeritteki cüzdana uçar.
	fx.goal = Vector2(18, 11)
	add_child(fx)
	begin()


## Kat kurulurken bir kez.
func begin() -> void:
	pass


func step(_delta: float) -> void:
	pass


## Deneme robotu: pad'i doldurur. Orta karar bir oyuncu gibi oynamalı.
func bot(_delta: float) -> void:
	pass


## Ekranda seçim ya da gösteri var, kat durdu: üst köşedeki YENİ bildirimleri bekler (w3_hud_ui.gd).
func paused() -> bool:
	return false


## Kattan çıkılırken.
func finish() -> void:
	pass


# ---------------------------------------------------------------- coşku (w3_cosku.gd)

## Kat şu an coşuyor mu?
func wild() -> bool:
	return game.cosku.on(index)


## Coşku şimdi işleyebilir mi? false iken saati durur.
func wild_ready() -> bool:
	return true


func wild_start() -> void:
	pass


func wild_step(_delta: float) -> void:
	pass


## Coşku yaratıklarını patlatan yerler (kat ekranında): fare, varsa katın kendi karakteri de.
func hands() -> PackedVector2Array:
	return PackedVector2Array([pad.aim])


## Kat coşku ya da olay için hazır değilse kısa yoldan hazırlar (F2 paneli).
func wild_skip() -> void:
	pass


## Dört saniyede bir yeni bela; n 0-5, sonuncusu en büyüğü.
func wild_beat(_n: int) -> void:
	pass


func wild_end() -> void:
	pass


## Olay seçimi: bu oturumda en az görülenlerden biri. Oyuncu inmeden katın çeşidini görsün.
func fresh(ids: Array) -> String:
	var shown := game.progress.shown
	var least: int = ids.map(func(what: String) -> int: return shown.get(id + ":" + what, 0)).min()
	var pick: String = ids.filter(func(what: String) -> bool: return shown.get(id + ":" + what, 0) == least).pick_random()
	shown[id + ":" + pick] = least + 1
	return pick


## Olay arası çarpanı: yol açılana kadar olaylar daha sık gelir. Zincirde iş işi öğretir, olay araya sıkışmaz.
func rush() -> float:
	return (1.0 if game.progress.cleared(index) or game.vardiya.chain else 0.6) * game.vardiya.rush()


## Olay sayacının hızı: Buldok gösterirken ve ilk işlerde durur. Kat sayacını bununla çarpar.
func event_pace() -> float:
	return 0.0 if game.vardiya.calm() else 1.0


## Zincirde sıradaki iş bu mu? Kat, işin istediği şeyi o sırada bolca getirir.
func asks(name_id: String) -> bool:
	return game.vardiya.chain and game.vardiya.phase == "tur" and game.vardiya.goal.get("job", "") == name_id


## Adımları ekranın üstündeki şerit mi söylüyor (gösteri ve iş zinciri)? O zaman katın kendi ders yazısı susar.
func guided() -> bool:
	return game.showing or game.vardiya.chain


## Zincirde bu iş yeni başladı: kat onun malzemesini hemen hazırlar.
func asked(_name_id: String) -> void:
	pass


## Bir işin malzemesini getiren sayacın hızı: iş oyken hızlı, zincirde başka iş varken yavaş (ilk işlerde hiç), zincir yoksa olağan.
func push(name_id: String, fast := 4.0) -> float:
	if not game.vardiya.chain:
		return 1.0
	return fast if asks(name_id) else 0.6 * event_pace()


## "3 AYRI karışım yap" işi: iş başladığından beri kaç değişik şey çıktı?
var _kinds := {}


func job_kind(name_id: String, what: Variant) -> void:
	if game.vardiya.asleep():
		return
	_kinds[what] = true
	job(name_id, _kinds.size())


## Vardiya yeni işi verdi. again: aynı işin yeni denemesi, bulunanlar durur.
func begin_job(name_id: String, again: bool) -> void:
	if not again:
		_kinds.clear()
	asked(name_id)


## W3Game çağırır.
func tick(delta: float) -> void:
	clock += delta
	_sore = maxf(0.0, _sore - delta)
	for i in range(_echoes.size() - 1, -1, -1):
		_echoes[i].left -= delta
		if _echoes[i].left <= 0.0:
			var echo := _echoes[i]
			_echoes.remove_at(i)
			_give(echo.at, echo.value, false, RetroUI.SHIELD_BLUE)
	step(delta)
	pad.settle()
	if not quiet:
		fx.tick(delta)
		queue_redraw()


# ---------------------------------------------------------------- kazanç

## Bütün kazanç buradan geçer: kritik, "Kes, Kes, Kes", "Hayalet Katman" ve "Hızlı Geri Al" kartları her katta işler.
func pay(at: Vector2, value: float, big := false) -> float:
	var p := game.progress
	_count += 1
	var worth := value
	var loud := big
	if p.has("ucuncu") and _count % 3 == 0:
		worth *= 2.0
		loud = true
	if _sore > 0.0 and p.has("karsivurus"):
		worth *= 2.0
		_sore = 0.0
	if randf() < p.total("kritik") + p.form_power("kritik"):
		worth *= 2.0
		loud = true
	if p.has("katmaniz"):
		_echoes.append({"left": ECHO_WAIT, "at": at + Vector2(0, -14), "value": worth * p.total("katmaniz")})
	return _give(at, worth, loud, room.data.coin_tint)


func _give(at: Vector2, value: float, loud: bool, tint: Color) -> float:
	# Buldok yeniden gösterirken para basmaz; ilk gösteride kazandığı oyuncunundur.
	if game.showing and "izle_" + id in game.progress.seen:
		value = 0.0
	var amount := game.earn(index, value)
	gained += amount
	best = maxf(best, amount)
	if not quiet:
		_dust += amount
		if _dust >= 1.0:
			fx.word(at - Vector2(0, 10), "+" + W3Progress.short(floorf(_dust)), tint, 15 if loud else 11)
			_dust -= floorf(_dust)
		fx.pay(at, room.data.coin_sheet, clampi(int(1.0 + value), 1, 8))
	return amount


## Katın iş sayacı (COUNT); ucubeler buna göre görünür.
func feat(amount := 1.0) -> void:
	game.progress.feats[id] = game.progress.feat(id) + amount
	game.vardiya.count("", amount)


## Geçiş fişindeki işe sayar (JOBS).
func job(name_id: String, amount := 1.0) -> void:
	if game.vardiya.takes(name_id):
		game.work(id, name_id, amount)
	game.vardiya.count(name_id, amount)


## DEX'e yazar; ilk buluşta true döner, ödülünü verir.
func note(entry: String, at := Vector2(320, 180)) -> bool:
	var p := game.progress
	var key := id + ":" + entry
	p.dex[key] = int(p.dex.get(key, 0)) + 1
	if p.dex[key] > 1:
		return false
	for item: Dictionary in W3Kats.fact(id, "DEX"):
		if item.id == entry:
			game.vardiya.windfall += _give(at, 3.0 + 4.0 * float(item.rare), true, RetroUI.ACCENT_AMBER)
			game.tell(&"found", {"id": id, "name": item.name, "text": item.text, "rare": item.rare})
	return true


## Oyuncu darbe yedi: cepten para düşer (Yedek Al kartı yoksa).
func ouch(at: Vector2, share := 0.03) -> void:
	game.vardiya.hurt()
	if wild():
		play("vur")
		return
	_sore = SORE_TIME
	var p := game.progress
	var lost := p.wallet[index] * share
	if lost >= 1.0 and not p.has("yedek"):
		p.wallet[index] -= lost
		fx.word(at, "-" + W3Progress.short(lost), RetroUI.ACCENT_RED, 11)
	play("vur")


# ---------------------------------------------------------------- geliştirme, kural, kombo

## Bu katın geliştirme seviyesi.
func lv(up: String) -> int:
	return game.progress.kat_level(id, up)


## Seviye x değer.
func up(name_id: String) -> float:
	return lv(name_id) * float(W3Kats.row(id, name_id).get("value", 1.0))


func has_up(name_id: String) -> bool:
	return lv(name_id) > 0


## Kural bu katta işliyor mu (kendi kuralı ya da yapıştırılmış)?
func rule(name_id: String) -> bool:
	return room.has_rule(name_id)


func rule_power() -> float:
	return game.progress.rule_power()


func combo(name_id: String) -> bool:
	return game.progress.has_combo(id, name_id)


func baki(form: String) -> bool:
	return game.progress.has_baki(id, form)


## Kartlardan ve formdan gelen genel güçler: vuruş, hız, şans, menzil.
func strength() -> float:
	return game.progress.strength()


func swift() -> float:
	return maxf(0.4, 1.0 + game.progress.total("hiz") + game.progress.form_power("hiz"))


func luck() -> float:
	return 1.0 + game.progress.total("nadir")


func reach() -> float:
	return maxf(0.5, 1.0 + game.progress.total("menzil") + game.progress.form_power("menzil"))


## Parkurdan kazanılan hareket (duvar, cift, atil, turbo...).
func can_move(move: String) -> bool:
	return game.progress.can_move(move)


## OBUR formunu doyurur; öldürme, tutma, servis gibi her başarıda çağır.
func score(kind := "") -> void:
	game.progress.kills += 1
	game.tell(&"kill", {"kind": kind})


# ---------------------------------------------------------------- gösteri

func play(cue: String, pitch := 1.0, gap := 45, db := 0.0) -> void:
	game.audio.play(cue, pitch, gap, db)


## Ekranı sallar (ayara uyar). _draw içinde shift() eklenir ya da draw_set_transform ile kullanılır.
func jolt(strong: float, seconds := 0.15) -> void:
	game.jolt(strong, seconds)


func shift() -> Vector2:
	return game.shake_now()


## Ekranın ortasında kısa haber.
func shout(words: String, tint := RetroUI.ACCENT_AMBER) -> void:
	if not quiet:
		game.tell(&"shout", {"text": words, "tint": tint})


func text(at: Vector2, words: String, size := 10, tint := RetroUI.TEXT_LIGHT, centered := true, outline := 3) -> void:
	if centered:
		at.x -= BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 0.5
	at = at.round()
	if outline > 0:
		draw_string_outline(BOLD, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, Color(RetroUI.INK_BLACK, tint.a))
	draw_string(BOLD, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)


## Mürekkep çerçeveli kutu.
func box(area: Rect2, tint: Color, line := 1.5) -> void:
	draw_rect(area.grow(line), RetroUI.INK_BLACK)
	draw_rect(area, tint)


func gauge(area: Rect2, share: float, tint: Color) -> void:
	draw_rect(area.grow(1.5), RetroUI.INK_BLACK)
	draw_rect(area, RetroUI.HEADER_DARK)
	draw_rect(Rect2(area.position, Vector2(area.size.x * clampf(share, 0.0, 1.0), area.size.y)), tint)
	draw_rect(Rect2(area.position, Vector2(area.size.x * clampf(share, 0.0, 1.0), minf(2.0, area.size.y))), tint.lightened(0.45))


## W3Art sayfasından bir kare; turn radyan, flip aynalar.
func stamp(sheet: String, frame: int, at: Vector2, size := 1.0, tint := Color.WHITE, turn := 0.0, flip := false) -> void:
	if sheet in ["disket", "disket_el", "disket_bicak"]:
		draw_set_transform(at, turn, Vector2(-1.0 if flip else 1.0, 1.0) * W3Art.PX * size)
		draw_hunter(sheet, frame, tint)
		draw_set_transform(Vector2.ZERO)
		return
	var page := W3Art.texture(sheet)
	if page == null:
		return
	var from := W3Art.cell(sheet, frame)
	draw_set_transform(at, turn, Vector2(-1.0 if flip else 1.0, 1.0) * W3Art.PX * size)
	draw_texture_rect_region(page, Rect2(-from.size * 0.5, from.size), from, tint)
	draw_set_transform(Vector2.ZERO)


func draw_hunter(sheet: String, frame: int, tint: Color) -> void:
	var p := game.progress
	W3Skins.draw_part(self, W3Skins.resolve(p.skin, p.form), sheet, frame, clock, tint)
