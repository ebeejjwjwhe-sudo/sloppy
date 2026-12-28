class_name W3KatBoss
extends W3Kat
## Tam ekran Boss dövüşünün tabanı (2. Boss ve sonrası; ilk Boss MAKAS kuyunun içindedir, W3Boss). Can, formlar, kalpler, konuşma, kazanma ve kaybetme buradadır.
## Yeni Boss: scripts/w3/kat/w3_kat_<id>.gd + W3Progress.DEEP satırı + W3Lines ("boss_<id>"). Dövüşün kuralı alt sınıfın işidir, ortak dosyalara dokunmaz.
##
## Alt sınıfın sabitleri: NAME, HOW (odadaki [E] kartı), FORMS (form adları), SHARES (canın formlara payı, toplamı 1), GIFT (ilk yeniş ödülünün yazısı).
## Alt sınıfın işlevleri: opened(), fight(delta), bot(delta), form_done(), dead(). hurt() form dibinde form_done()'ı, son formda dead()'i çağırır.

const BASE_HEARTS := 6
const SAFE_TIME := 1.5
const LOST_TIME := 1.8

var hp := 1.0
var max_hp := 1.0
var page := 0
var hearts := 0
var most_hearts := 0
var safe := 0.0
var speech := {}
## Yenilgi ekranı (süre geçince odaya dönülür).
var lost := -1.0
var tally := {"hits": 0, "by": {}}
var _restored := false
var _voice := 0.0


func boss_id() -> String:
	return ""


## Dövüş kurulurken bir kez; page hazırdır.
func opened() -> void:
	pass


func fight(_delta: float) -> void:
	pass


## Son form dışında bir formun canı bitti.
func form_done() -> void:
	pass


## Son formun canı bitti.
func dead() -> void:
	pass


## AudioManager müzik sırası.
func music() -> String:
	return "boss_2_%d" % int(last_page())


func full_hp() -> float:
	return 1000.0


func fact(key: String) -> Variant:
	return W3Kats.fact(id, key)


func begin() -> void:
	id = boss_id()
	name = "Boss_" + id
	page = clampi(game.deep_page_of(id), 0, (fact("FORMS") as Array).size() - 1)
	max_hp = full_hp() * (1.0 + 0.5 * minf(6.0, game.progress.deep_wins.get(id, 0)))
	hp = max_hp * page_top()
	most_hearts = BASE_HEARTS + int(game.progress.total("can"))
	hearts = most_hearts
	opened()


func step(delta: float) -> void:
	safe = maxf(0.0, safe - delta)
	if not speech.is_empty():
		speech.age += delta
		speech.left -= delta
		_voice -= delta
		if _voice <= 0.0 and speech.age * 34.0 < str(speech.text).length():
			_voice = 0.075
			play("boss_ses_deli" if page == 2 else "boss_ses", randf_range(0.75, 0.95) + 0.12 * page, 50)
		if speech.left <= 0.0:
			speech = {}
	if lost >= 0.0:
		lost += delta
		if lost > LOST_TIME and game.kat == self:
			game.leave_kat.call_deferred()
			lost = -100.0
		return
	if lost < -1.0:
		return
	fight(delta)


## Bu formun başındaki ve sonundaki can payı.
func page_top() -> float:
	var sum := 1.0
	for i in page:
		sum -= float(fact("SHARES")[i])
	return sum


func page_floor() -> float:
	return maxf(0.0, max_hp * (page_top() - float(fact("SHARES")[page])))


func last_page() -> bool:
	return page == (fact("SHARES") as Array).size() - 1


## Bu formun ne kadarı eridi (0-1).
func heat() -> float:
	return clampf((max_hp * page_top() - hp) / (max_hp * float(fact("SHARES")[page])), 0.0, 1.0)


## Deliliğin tamamı (0 .. form sayısı).
func fury() -> float:
	return page + heat()


## Hasar formun dibini aşmaz: her form ayrı biter.
func hurt(amount: float) -> void:
	hp = maxf(0.0 if last_page() else page_floor(), hp - amount)
	if last_page() and hp <= 0.01:
		hp = 0.0
		dead()
	elif not last_page() and hp <= page_floor() + 0.01:
		form_done()


## Oyuncuya değdi. Olduysa true.
func bite(who: String) -> bool:
	if safe > 0.0 or lost != -1.0:
		return false
	safe = SAFE_TIME
	hearts -= 1
	tally.hits += 1
	tally.by[who] = tally.by.get(who, 0) + 1
	jolt(5.0, 0.25)
	play("vur")
	if hearts <= 0 and not _restored and game.progress.has("son_yedek"):
		_restored = true
		hearts = 1
		safe = 2.5
		shout("SON YEDEK: GERİ YÜKLENDİN", RetroUI.ACCENT_GREEN)
	if hearts <= 0:
		lost = 0.0
		# Yenilen, vardığı formun başından devam eder.
		game.set_deep_page(id, page)
		play("ofke", 0.7)
		game.tell(&"lost", {"left": hp / maxf(1.0, max_hp), "id": id})
	return true


func heal(amount: int) -> void:
	hearts = mini(most_hearts, hearts + amount)
	play("al", 1.2)


func say(words: String, loud := false) -> void:
	speech = {"text": words, "left": 1.6 + 0.05 * words.length(), "age": 0.0, "loud": loud}
	_voice = 0.0


## Dövüş bitti: ödül, kayıt, odaya dönüş.
func won() -> void:
	game.beat_deep(self)


# Boss katı coşmaz, tezgâhı yoktur.
func wild() -> bool:
	return false


func wild_ready() -> bool:
	return false


## Oyuncunun giydiği kostümü verilen tuvale çizer (yeri ve boyu önceden draw_set_transform ile kurulur).
func draw_disket_on(canvas: CanvasItem, frame: int, tint: Color) -> void:
	W3Skins.draw_part(canvas, W3Skins.resolve(game.progress.skin, game.progress.form), "disket", frame, clock, tint)
