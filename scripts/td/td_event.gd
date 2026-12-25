class_name TdEvent
extends RefCounted
## Diyar olayının ortak gövdesi. Olayların kendisi scripts/td/events/ altındadır, listesi TdEvents'tedir.
## Akış: OMEN (hava değişir, afiş iner) -> LIVE (oyuncu oynar) -> LEAVE (eşyalar çekilir, fiş yazılır) -> OVER.
## Kural: hiçbir olay kat yıkmaz ya da kalıcı silmez; Disket'i ısıtır ama mavi ekrana tek başına düşürmez (TdGame.warm).
## Saat oyunun hızından bağımsızdır: x3 hızda da oyuncunun tepki süresi aynı kalır.

enum Stage { OMEN, LIVE, LEAVE, OVER }
enum Grade { BAD, FAIR, GREAT }

const Act := TdFloorData.Act
const OMEN := 2.4
const LEAVE := 0.7
const CENTER := TdGame.CENTER
const GROUND := TdGame.GROUND
const PX := CastArt.PX
const FOLDER := "res://assets/sprites/td/ev_%s.png"
## Sayfa -> kare sayısı (tools/build_events2.py PAGES).
const SHEETS := {
	"hurda": 6, "kamyon": 2, "torba": 3, "miknatis": 2, "araba": 2, "terazi": 1, "baloncuk": 4, "kova": 5, "damla": 2, "havya": 2, "davul": 2, "nota": 3, "av": 7, "kanca": 1,
	"sigorta": 2, "musteri": 3, "bardak": 2, "cip": 1, "tezgah": 1, "mesaj": 3, "kum": 2, "coin": 3, "borsa": 1, "dugme": 3, "bomba": 2, "goz": 3, "kisi": 3, "cizim": 5, "pence": 2,
	"bosalt": 5, "kapak": 1, "el": 3, "reklam": 3, "carpi": 3, "kutu": 2, "etiket": 2, "tugla": 1, "karo": 8, "hakim": 3,
}
const GREEN := RetroUI.ACCENT_GREEN
const RED := RetroUI.ACCENT_RED
const AMBER := RetroUI.ACCENT_AMBER
const INK := RetroUI.INK_BLACK

var game: TdGame
var data: TdEventData
var stage := Stage.OMEN
## Bu evrenin kalan süresi, canlı geçen süre ve hiç durmayan çizim saati.
var left := 0.0
var age := 0.0
var clock := 0.0
## Olayın kazandırdığı Hurda, sonucu ve fişteki cümlesi.
var scrap := 0.0
var grade := Grade.BAD
var words := ""
## Boss'un numarası olarak başladıysa fiş basmaz.
var tame := false


func setup(from: TdGame, about: TdEventData, omen := OMEN) -> void:
	game = from
	data = about
	left = omen
	_prepare()


## Adım: TdGame.tick() sürer.
func advance(delta: float) -> void:
	clock += delta
	left -= delta
	match stage:
		Stage.OMEN:
			if left <= 0.0:
				stage = Stage.LIVE
				left = data.seconds
				_begin()
		Stage.LIVE:
			age += delta
			_tick(delta)
			if stage == Stage.LIVE and left <= 0.0:
				_timeout()
				if stage == Stage.LIVE:
					done(Grade.BAD, "Süre doldu.")
		Stage.LEAVE:
			if left <= 0.0:
				stage = Stage.OVER


## Olay biter: aldığını geri verir, fişi yazdırır.
func done(result: Grade, text: String) -> void:
	if stage != Stage.LIVE:
		return
	grade = result
	words = text
	stage = Stage.LEAVE
	left = LEAVE
	_clean()
	game.on_event_done(self)


## Yarıda kesilir (tur bitti, başka olay başladı): ödül yok, ama aldığı kat geri döner.
func close() -> void:
	if stage == Stage.LIVE:
		_clean()
	stage = Stage.OVER


# ---------------------------------------------------------------- olayın dolduracakları

## Bu kuleyle oynanabilir mi.
func fits(_game: TdGame) -> bool:
	return true


## Duyuru başlarken: yerler, içerikler seçilir.
func _prepare() -> void:
	pass


func _begin() -> void:
	pass


func _tick(_delta: float) -> void:
	pass


## Süre doldu; done() çağırmalı.
func _timeout() -> void:
	pass


## Her bitişte bir kez çalışır.
func _clean() -> void:
	pass


## true: tıklama olaya gitti, prompt ve öteki işler görmez.
func click(_point: Vector2) -> bool:
	return false


## Oyuncu elle prompt yolladı.
func on_prompt() -> void:
	pass


## Kule devrildi; o yandaki eşyayı da ezer.
func on_topple(_side: int, _reach: float) -> void:
	pass


## Prompt sıklığı, slop yürüyüşü ve prompt şarjı bu kadarla çarpılır.
func tempo() -> float:
	return 1.0


func walk() -> float:
	return 1.0


func charge(_by_hand: bool) -> float:
	return 1.0


## Prompt kendiliğinden gelmesin.
func holds_prompt() -> bool:
	return false


## Olayın elinde tuttuğu kat sayısı: kulede yeri ayrılır.
func holding() -> int:
	return 0


## Başlığın yanındaki sayaç: "3/5".
func meter() -> String:
	return ""


## Denetim oyuncusu (td_check) yarım saniyede bir çağırır: vasat bir insan gibi oynar.
func robot(_luck: RandomNumberGenerator) -> void:
	pass


## Çizim: back kulenin arkası, front önü, over vinç kartlarının da üstü (üst ve alt çubuğa taşmaz).
func back(canvas: CanvasItem) -> void:
	air(canvas, 0.2)


func front(_canvas: CanvasItem) -> void:
	pass


func over(_canvas: CanvasItem) -> void:
	pass


# ---------------------------------------------------------------- yardımcılar

func is_live() -> bool:
	return stage == Stage.LIVE


## Eşyaların sahnedeki payı: girişte 0'dan 1'e, çıkışta 0'a.
func presence() -> float:
	match stage:
		Stage.LIVE:
			return ease(clampf(age / 0.35, 0.0, 1.0), 0.3)
		Stage.LEAVE:
			return ease(clampf(left / LEAVE, 0.0, 1.0), 0.4)
	return 0.0


## Havanın payı: duyuruyla birlikte koyulaşır.
func mood() -> float:
	match stage:
		Stage.OMEN:
			return clampf(clock * 1.6, 0.0, 1.0)
		Stage.LIVE:
			return 1.0
		Stage.LEAVE:
			return clampf(left / LEAVE, 0.0, 1.0)
	return 0.0


## 1.0 = bir dalganın bitiş ödülü.
func pay(share: float, at: Vector2) -> void:
	var got := game.event_pay(share)
	scrap += got
	game.puff(at, "+%s Hurda" % TdProgress.short(maxf(1.0, got)), GREEN, 0.95)
	game.cue("collect")


## Alandaki sloplara canlarının payı kadar vurur; her diyarda aynı anlama gelir. Vurulan sayısını döner.
func smite(at: Vector2, radius: float, share: float, stuns := 0.0) -> int:
	var found := game.enemies_near(at, radius)
	for foe in found:
		if stuns > 0.0:
			foe.stun(stuns)
		game.hit(foe, foe.max_hp * share * (0.12 if foe.is_boss() else 1.0), "olay")
	return found.size()


func floor_spot(at: int) -> Vector2:
	var floor_ := game.floors[at]
	return Vector2(CENTER, GROUND - floor_.lift - floor_.tall * game.squeeze() * 0.5)


## Kata hasar verir ama yıkmaz.
func scratch(floor_: TdFloor, share: float) -> void:
	floor_.hp = maxf(minf(floor_.hp, floor_.max_hp * 0.2), floor_.hp - floor_.max_hp * share)
	floor_.hurt = 0.2


## Slopların en kalabalık yeri; slop yoksa kulenin yanı.
func crowd() -> Vector2:
	var best := Vector2(CENTER + 120.0, GROUND - 20.0)
	var most := 0
	for foe in game.enemies:
		if foe.alive and absf(foe.position.x - CENTER) < 300.0:
			var near := game.enemies_near(foe.position, 60.0).size()
			if near > most:
				most = near
				best = foe.position
	return best


## Kaçar slop fırlar: at noktasından, o yana doğru.
func hatch(id: String, count: int, at: Vector2) -> void:
	for i in count:
		var foe := game.add_enemy(TdProgress.enemy(id), -1 if at.x < CENTER else 1, at + Vector2(randf_range(-14, 14), randf_range(-8, 0)))
		foe.shove(18.0)
	game.puff(at + Vector2(0, -26), "SLOP ÇIKTI!", RED, 0.95)
	game.cue("squish")


func say(at: Vector2, text: String, tint := AMBER, life := 1.0) -> void:
	game.puff(at, text, tint, life)


func pop(at: Vector2, tint: Color, count := 10) -> void:
	if not game.quiet:
		TdGame.Art.burst(game._world, at, tint, false, count)


# ---------------------------------------------------------------- çizim yardımcıları

static func sheet(id: String) -> Texture2D:
	return TdGame.Art.texture(FOLDER % id)


## Sayfanın karesini ortası at olacak biçimde basar. tilt: radyan, scale eksi olursa çevrilir.
func pic(canvas: CanvasItem, id: String, frame: int, at: Vector2, scale := Vector2.ONE, tilt := 0.0, tint := Color.WHITE) -> void:
	var page := sheet(id)
	var cell := Vector2(page.get_width() / float(SHEETS[id]), page.get_height())
	canvas.draw_set_transform(at, tilt, scale)
	canvas.draw_texture_rect_region(page, Rect2(-cell * PX * 0.5, cell * PX), Rect2(Vector2(cell.x * frame, 0), cell), tint)
	canvas.draw_set_transform(Vector2.ZERO)


## Ortası at.x olan yazı.
static func write(canvas: CanvasItem, at: Vector2, text: String, size: int, tint := Color.WHITE, width := 240.0, outline := 5) -> void:
	canvas.draw_string_outline(RetroUI.TITLE_FONT, at - Vector2(width * 0.5, 0), text, HORIZONTAL_ALIGNMENT_CENTER, width, size, outline, Color(INK, tint.a))
	canvas.draw_string(RetroUI.TITLE_FONT, at - Vector2(width * 0.5, 0), text, HORIZONTAL_ALIGNMENT_CENTER, width, size, tint)


## Konuşma balonu: kutunun altı at.y'dedir, kuyruk oradan aşağı sarkar.
static func bubble(canvas: CanvasItem, at: Vector2, text: String, width := 150.0, size := 9, paper := RetroUI.STICKER, tail := 0.0) -> void:
	var font := ThemeDB.fallback_font
	var extent := font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, width, size)
	var box := Rect2(at - Vector2(extent.x * 0.5 + 7.0, extent.y + 10.0), extent + Vector2(14, 10))
	var tip := at + Vector2(tail, 8)
	canvas.draw_rect(box.grow(1.5), INK)
	canvas.draw_colored_polygon(PackedVector2Array([at + Vector2(tail * 0.5 - 7, -1), at + Vector2(tail * 0.5 + 7, -1), tip + Vector2(0, 3)]), INK)
	canvas.draw_rect(box, paper)
	canvas.draw_colored_polygon(PackedVector2Array([at + Vector2(tail * 0.5 - 5, -1), at + Vector2(tail * 0.5 + 5, -1), tip]), paper)
	canvas.draw_multiline_string(font, Vector2(at.x - width * 0.5, box.position.y + 4.0 + font.get_ascent(size)), text, HORIZONTAL_ALIGNMENT_CENTER, width, size, -1, INK)


## Basılabilir düğme: lit olunca parlar.
static func button(canvas: CanvasItem, box: Rect2, text: String, tint: Color, size := 12, lit := false) -> void:
	canvas.draw_rect(box.grow(2.0), INK)
	canvas.draw_rect(box, tint.lightened(0.25) if lit else tint)
	canvas.draw_rect(Rect2(box.position, Vector2(box.size.x, 2.5)), tint.lightened(0.5))
	canvas.draw_rect(Rect2(box.position + Vector2(0, box.size.y - 4.0), Vector2(box.size.x, 4.0)), tint.darkened(0.35))
	write(canvas, Vector2(box.get_center().x, box.get_center().y + size * 0.36 - 1.0), text, size, Color.WHITE, box.size.x + 20.0, 4)


## Göğün rengi: yalnız arkaya vurur, kule ve sloplar okunaklı kalır.
func air(canvas: CanvasItem, strength: float, tint := data.tint) -> void:
	canvas.draw_rect(Rect2(-12, -12, 664, 384), Color(tint, strength * mood()))


## Dolan ya da boşalan halka.
static func ring(canvas: CanvasItem, at: Vector2, radius: float, share: float, tint: Color, width := 4.0) -> void:
	canvas.draw_arc(at, radius, 0, TAU, 36, INK, width + 3.0)
	if share > 0.0:
		canvas.draw_arc(at, radius, -PI * 0.5, -PI * 0.5 + TAU * minf(1.0, share), 36, tint, width)


## Zıplayan ok: "buraya bak".
func arrow(canvas: CanvasItem, tip: Vector2, tint := AMBER, angle := PI * 0.5) -> void:
	var way := Vector2.from_angle(angle)
	var from := tip - way * (6.0 + 3.0 * sin(clock * 8.0))
	var wing := way.orthogonal()
	for part: Array in [[2.0, INK], [0.0, tint]]:
		var g: float = part[0]
		canvas.draw_colored_polygon(PackedVector2Array([from + way * g * 1.4, from - way * (9.0 + g) + wing * (8.0 + g), from - way * (9.0 + g) - wing * (8.0 + g)]), part[1])
		canvas.draw_line(from - way * 8.0, from - way * (17.0 + g), part[1], 6.0 + g * 2.0)
