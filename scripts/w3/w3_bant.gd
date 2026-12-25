class_name W3Bant
extends W3Room
## Güncelleme Bandı: numaralı paketler kapıya doğru akar. Hep en küçük numarayı kesersen zincir uzar, para katlanır.
## Sırayı bozarsan ya da paket kaçarsa zincir kopar. Uzun zincir bandı da hızlandırır.
## Tezgâhlar: 0 on beş dakika ertele (kaçan geri seker), 1 beta kanalı (üç kat eden dengesiz paket), 2 fiber yama (gelir; dolunca her 15 zincirde büyük sürüm).

const LEDGES := [[214.0, 62.0, 66.0], [326.0, 78.0, 122.0], [434.0, 64.0, 66.0]]
## Paketlerin çıktığı ve düştüğü yer (içeri uzaklık).
const EXIT := 158.0
const CHAIN_MOST := 15

var chain := 0
var reverse := 0.0
var _made := 0
var _major := false
var _belt := 0.0


func ledges() -> Array[Rect2]:
	var result: Array[Rect2] = []
	for shelf: Array in LEDGES:
		result.append(Rect2(data.inward(shelf[0]) - shelf[1] * 0.5, data.floor_y() - shelf[2], shelf[1], 6.0))
	return result


func coin_voice() -> String:
	return data.id


func pace() -> float:
	return (34.0 + 2.4 * mini(chain, CHAIN_MOST)) * (-1.0 if reverse > 0.0 else 1.0)


func _spawn(_delta: float) -> void:
	if _spawn_left > 0.0 or count(["paket", "beta_paket"]) >= 8:
		return
	_spawn_left = 1.5 - 0.04 * mini(chain, CHAIN_MOST)
	var beta := randf() < 0.08 * game.progress.board_level("bant", 1)
	add_prey("beta_paket" if beta else "paket", Vector2(data.inward(data.area.size.x - 26.0), data.floor_y()))
	if has_player():
		game.audio.play("paket_dogdu", randf_range(0.94, 1.06))


func next_number() -> int:
	_made += 1
	return _made


## Sıradaki paket: yaşayanların en eskisi.
func front() -> int:
	var least := 1 << 40
	for item in prey:
		if item is W3Paket and not item.gone:
			least = mini(least, (item as W3Paket).number)
	return least


## Paket kesildi: sıradaysa zincir büyür.
func cut(item: W3Paket) -> void:
	if item.number > front():
		snap(item.center(), "SIRA BOZULDU")
		return
	var before := chain
	chain += 2 if item.kind == "beta_paket" else 1
	var major := chain / CHAIN_MOST > before / CHAIN_MOST and game.progress.board_level("bant", 2) >= int(data.board_row(2)[4])
	if chain / 5 > before / 5 and has_player():
		game.fx.word(item.center() - Vector2(0, 34), "ZİNCİR x%d" % chain, RetroUI.ACCENT_AMBER, 12)
		if not major:
			game.audio.play("zincir", 1.0 + minf(chain, 30) * 0.02, 120)
	if major:
		_major = true


func snap(at: Vector2, why: String) -> void:
	if chain >= 3 and has_player():
		game.fx.word(at - Vector2(0, 30), why, RetroUI.ACCENT_RED, 10)
		game.audio.play("zincir_kop")
	chain = 0


func bonus() -> float:
	return 1.0 + 0.12 * mini(chain, CHAIN_MOST)


## Paket bandın ucuna vardı.
func arrived(item: W3Paket) -> void:
	if item.bounces < game.progress.board_level("bant", 0):
		item.bounces += 1
		item.delay()
		if has_player():
			game.fx.word(item.center() - Vector2(0, 26), "15 DK SONRA", RetroUI.SHIELD_BLUE, 9)
			game.audio.play("ertele")
		return
	if item.kind == "beta_paket":
		reverse = 2.5
		if has_player():
			game.audio.play("beta_ters")
	snap(item.center(), "KAÇTI")
	game.fx.dust(item.position, -data.side(), 5)
	lose(item)


func tick(delta: float) -> void:
	reverse = maxf(0.0, reverse - delta)
	super(delta)
	_belt = fposmod(_belt + pace() * delta, 24.0)
	if _major:
		_major = false
		game.fx.word(data.area.get_center(), "BÜYÜK SÜRÜM!", RetroUI.ACCENT_AMBER, 18)
		game.jolt(4.0, 0.25)
		if has_player():
			game.audio.play("buyuk_surum")
		for item: W3Prey in prey.duplicate():
			if not item.gone:
				game.fx.ring(item.center(), RetroUI.ACCENT_AMBER, 40.0, 0.3)
				item.hurt(game.blade(self) * 3.0, Vector2.UP, 1.0)
	if not game.quiet:
		queue_redraw()


# Akan bant ve zincir sayacı.
func _draw() -> void:
	var top := data.floor_y()
	var from := minf(data.inward(EXIT), data.inward(data.area.size.x))
	var wide := data.area.size.x - EXIT
	draw_rect(Rect2(from, top - 1.0, wide, 7.0), RetroUI.INK_BLACK)
	draw_rect(Rect2(from, top, wide, 5.0), RetroUI.PENCIL)
	var way := -data.side()
	var x := fposmod(_belt * way, 24.0)
	while x < wide - 8.0:
		draw_line(Vector2(from + x, top + 4.0), Vector2(from + x + 6.0 * way, top + 1.0), RetroUI.ACCENT_AMBER, 2.0)
		x += 24.0
	if chain >= 3:
		var at := Vector2(data.inward(326.0), top - 142.0)
		var size := Vector2(84, 14)
		draw_rect(Rect2(at - size * 0.5, size).grow(1.0), RetroUI.INK_BLACK)
		draw_rect(Rect2(at - size * 0.5, size), RetroUI.HEADER_DARK)
		draw_rect(Rect2(at - size * 0.5, Vector2(size.x * minf(1.0, float(chain) / CHAIN_MOST), size.y)), Color(RetroUI.ACCENT_AMBER, 0.75))
		draw_string(W3Paket.FONT, at + Vector2(-42, 4), "ZİNCİR %d" % chain, HORIZONTAL_ALIGNMENT_CENTER, 84, 9, RetroUI.STICKER)
