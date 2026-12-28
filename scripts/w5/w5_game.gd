class_name W5Game
extends BolumSahne
## WORLD 5: ZEMİN KAT penceresi. Kurallar W5Oda'dadır; burası girdi, çizim, ses ve anlatıcıdır.
## Anlatıcı BOŞLUK: zeminin altındaki karanlık. Kibardır, seni yemek ister, acelesi yoktur. Ciddileşince (_serious) gözleri kızarır, sesi kalınlaşır.
## Resimler tools/build_w5.py, sesler tools/build_sfx5.py.

const CELL := 34.0
const LEFT := Vector2(28, 60)
const LINES := {
	"ilk": "Merhaba. Ben BOŞLUK. Altındaki. Bu odada can yok, ZEMİN var. Vurulursan bir parçasını yerim. Afiyet olsun bana.",
	"yuru": "[w3_up][w3_left][w3_down][w3_right] ile bir kare yürü. Sen kıpırdamadan kimse kıpırdamaz. Ben hariç. Ben hep buradayım.",
	"vur": "Düşmanın üstüne yürü: vurursun, bir kare de İTERSİN. Kenardaysa bana düşer. Lütfen kenara it.",
	"isaret": "Kırmızı kareler birazdan vurulacak yer. Çekil. Ya da oraya BAŞKASINI it, onu da vurur. Ben ayırt etmem.",
	"kopar": "Üçü karşıda, arada TEK köprü. Köprüye SAĞ TIKLA: kare silinir, ada kopar, hepsi bana gelir. Ellerim titriyor.",
	"kopardi": "Üç kişilik menü. Üç düşman götüren koparma BEDAVA, kareler sana döner. Boş ada koparırsan masraf senden.",
	"kumanya": "Bu odadan yama çıkmadı. Kumanya var, birini al. Kapıda da KİRA kesiyorum. Fiş ister misin?",
	"ozel": "Renkli kareler huyludur. Fareyi üstüne götür, sağda yazar. Düşmanı da üstüne itebilirsin.",
	"kup": "VERİ KÜPÜ! Zamanında basarsan zemin ve SİL verir. Bir de düşman uyandırır. Küçük harflerle yazıyordu.",
	"sunak": "SUNAK. Üstüne çık ve [w3_jump] ile bekle: üç kare bana, bir yama sana. Pazarlık yok, ağzım dolu.",
	"sofra": "SOFRA KURULDU! Üç ada, bir sürü misafir. Her tur bir SİL benden. Köprüleri kes, tabağı doldur!",
	"geri": "Pişman mısın? [w3_out] turu geri alır. Oda başına bir kez. Ben görmemiş gibi yaparım.",
	"catlak": "ÇATLAK karedesin. Üstünden inince düşer, köprüyse arkası da. Turuncu yanan yerler gidecek olan.",
	"tezgah": "TEZGÂH. Zemin kumaş. Sarı yanan oka TIKLA: sıra kayar, düşman yerinde kalır, altı boşalan bana gelir. Kendi sıranı [w3_dash] + yön de çeker.",
	"makas": "MAKAS TEZGÂHI. Birini çek, karşısı ters gitsin. Kim dokuduysa elleri de tersti.",
	"kacik": "KAÇIK TEZGÂH. Sağa sola iki kare birden atlıyor. İpin ucu bende. Yani kimsede değil.",
	"cekti": "Halıyı altlarından çektin. Klasik ama lezzetli. Okun üstünde beklersen kimin düşeceğini de söylüyorum. Dürüst bir uçurumum.",
	"aciktim": "Çok oyalandınız. ACIKTIM. İki turda bir kare yiyorum. Hediye de yok artık. Kişisel bir şey değil.",
	"yama": "Oda bitti. Bir YAMA seç. İki uygun yama yan yana gelirse KAYNAŞIR. Kalan zeminin de seninle geliyor.",
	"kaynas": "İki yaman birbirine kaynadı. Kokusunu alıyorum. İki kaynaşma da kaynaşırsa haber ver, sandalye getireyim.",
	"defrag": "BİRLEŞTİRİCİ. İtemezsin. Altını sil, adasını kopar ya da üstüne DÜŞMAN İT: saldırısı yarıda kalır.",
	"format": "FORMAT geldi. Beni de sildi bir kere. Hiçbir şey hatırlamıyorum. Zaten hiçbir şeyim.",
	"hal": "Kızdı. Artık başka türlü vuruyor. Kırmızıya bak, yüzüne değil.",
	"sifirlama": "SIFIRLAMA. Şaka bitti. Her yer kırmızı olacak. Kırmızı olmayan kareyi bul ve orada ol.",
	"az": "Beş kareden az. Gülmüyorum. Şu an bütün gürültü sustu, sadece sen, ben ve kenar.",
	"disk": "Yeni bir DİSK düştü önüme. Yutmadım, sana sakladım. Girişte seçersin.",
	"gunluk": "GÜNLÜK KOŞU açıldı, sağ üstte. Bugün herkese aynı odalar, aynı yama. En çok puanı kim toplarsa onu en son yerim.",
	"rekor": "Yeni REKOR. Duvara yazardım ama duvar yok. Aklımda tutarım, zaten aklımda bir tek sen varsın.",
	"oldu": "Hoş geldin. Burası benim. Sandalye yok. Yer de yok. Tekrar çıkmak istersen küsmem.",
	"kazandi": "Hâlâ üstünde duracak bir şeyin var. Tebrik ederim. Aç uyuyacağım. Yarın yine gelir misin?",
}
## Bunlar gelince eski söz kesilir.
const URGENT: Array[String] = ["defrag", "format", "hal", "sifirlama", "aciktim", "kopar", "kopardi", "tezgah", "makas", "kacik", "cekti", "sofra", "az", "kaynas"]
const GRAVE: Array[String] = ["sifirlama", "az", "hal"]
## Kat kat zemin: açık kare, koyu kare, yan yüz, kenar ışığı, boşluk rengi.
const LAYERS: Array[Array] = [
	["MASAÜSTÜ", Color("7c6bc4"), Color("6958ad"), Color("382b66"), Color("b4a6f2"), Color("0f0c1e")],
	["KAYIT DEFTERİ", Color("b87a46"), Color("9e6439"), Color("553021"), Color("f0ba7a"), Color("170f12")],
	["SIFIRINCI SEKTÖR", Color("a03a58"), Color("842c48"), Color("45162a"), Color("ff8ca8"), Color("190812")],
]
const GONE := Color("ff9a3a")

var oda := W5Oda.new()
var _hot: Array[Dictionary] = []
## Çizimde duran yerler, hedefe kayar: id -> Vector2
var _spots: Dictionary[int, Vector2] = {}
var _me := Vector2.ZERO
var _bump := Vector2.ZERO
var _hurt := 0.0
var _punching := 0.0
var _flip := false
var _born: Dictionary[Vector2i, float] = {}
## Düşen kareler ve yaratıklar: {at, vel, sheet, frame, age, life, turn, wait}
var _drops: Array[Dictionary] = []
var _marks: Array[Dictionary] = []
## Genişleyen halkalar: {at, age, life, reach, tint}
var _rings: Array[Dictionary] = []
var _wait := 0.0
var _erase := false
## Vuruş anında donan kare ve BOŞLUK'un yutkunması.
var _freeze := 0.0
var _gulp := 0.0
var _serious := 0.0
var _white := 0.0
## Büyük haber: {title, words, icon, age}
var _news: Array[Dictionary] = []
# Önizleme: durum değişince yeniden hesaplanır.
var _key := []
var _hits: Dictionary[Vector2i, Dictionary] = {}
var _cut := {}
var _cracks: Array[Vector2i] = []
## Farenin gösterdiği (ya da Shift'e basılınca) tezgâh hamlesi, sonucu ve dersin önerdiği hamle.
var _drag := Vector3i.ZERO
var _dragged := {}
var _advice := Vector3i.ZERO
## Çekilen kareler eski yerinden kayarak gelir: kare -> kalan uzaklık
var _slides: Dictionary[Vector2i, Vector2] = {}


func _ready() -> void:
	super()
	oda.happened.connect(_on_event)
	oda.restore()
	oda.store()
	if oda.best == 0:
		say(LINES.ilk)


func _cheats() -> Array[Array]:
	var leap := func(room: int, count := 34, patches := ["yay", "kol", "sadaka", "bant"]) -> void:
		oda.teach = false
		oda.start()
		oda.patches.clear()
		oda.fused.clear()
		oda.room = room
		for id: String in patches:
			oda.gain(id)
		_news.clear()
		oda._open(count)
	return [["BOSS: BİRLEŞTİRİCİ", leap.bind(5)], ["BOSS: FORMAT", leap.bind(11)], ["KALABALIK ODA", leap.bind(9)],
		["ODAYI BİTİR", func() -> void:
			oda.clean = false
			if oda.state == "oda":
				oda.foes.clear()
				oda._check()],
		["+10 KARE", func() -> void:
			oda.clean = false
			if oda.state == "oda":
				oda.grow(10)],
		["BOŞLUK ACIKSIN", func() -> void:
			oda.clean = false
			oda.here = oda.hunger() - 1],
		["WORLD 4'E GEÇ", GameManager.open_chapter.bind(GameManager.CHAPTER_4)],
		["WORLD 3'E DÖN", GameManager.open_chapter.bind(GameManager.CHAPTER_3)],
		["KOPARMA DERSİ", func() -> void:
			oda.seen.erase("_kopar")
			oda.seen.erase("_kopardi")
			oda.start()
			oda.room = 1
			oda.teach = true
			oda._open(28)],
		["SOFRA (kaos)", leap.bind(8, 46, [])],
		["KAYNAŞMA YAMASI", func() -> void:
			leap.call(3, 30, ["yay", "kol"])
			oda.foes.clear()
			oda._check()
			oda.offer.assign(["domino", "genis", "sadaka"])],
		["SON KAYNAŞMALAR", leap.bind(9, 40, ["kol", "genis", "sadaka", "sarj", "yay", "domino", "atla", "kenar", "bant", "kopya"])],
		["ÖZEL KARELER", func() -> void:
			leap.call(7, 40, [])
			var free: Array = oda.cells.keys().filter(func(at: Vector2i) -> bool: return at != oda.me and oda.foe_at(at).is_empty())
			free.shuffle()
			oda.kinds.clear()
			for id in W5Oda.TILES:
				oda.kinds[free.pop_back()] = id
				oda.kinds[free.pop_back()] = id
			oda.cube = {"at": free.pop_back(), "left": W5Oda.CUBE_TURNS}
			oda.altar = {"at": free.pop_back()}],
		["BOSS'UN SON HÂLİ", func() -> void:
			leap.call(11, 44)
			for foe: Dictionary in oda.foes.duplicate():
				if foe.boss:
					oda._harm(foe, foe.hp - 8)],
		["DİSKLERİ AÇ", func() -> void:
			oda.state = "giris"
			oda.disks.assign(W5Oda.DISK_ORDER)],
		["TEZGÂH (zemini çek)", func() -> void:
			oda.seen.erase("_tezgah")
			oda.seen.erase("_cekti")
			leap.call(2, 28, [])],
		["MAKAS TEZGÂHI", leap.bind(6, 32, [])],
		["KAÇIK TEZGÂH", leap.bind(10, 40, [])],
		["GÜNLÜK KOŞU", func() -> void: _daily("")],
		["GÜNLÜK: BAŞKA GÜN", func() -> void:
			_daily("%d-%02d-%02d" % [randi_range(2027, 2099), randi_range(1, 12), randi_range(1, 28)])
			oda.clean = false]]


func _daily(date: String) -> void:
	hush()
	_news.clear()
	oda.calendar = date
	oda.start(true)
	oda.calendar = ""


func _voice() -> void:
	audio.play("buldok_0", randf_range(0.24, 0.3) if _serious > 0.0 else randf_range(0.42, 0.5), 60, -4.0)


func _once(id: String) -> void:
	if "_" + id in oda.seen:
		return
	oda.seen.append("_" + id)
	if id in URGENT:
		hush()
	if id in GRAVE:
		_serious = 7.0
	var words: String = LINES[id]
	for action: String in ["w3_up", "w3_left", "w3_down", "w3_right", "w3_jump", "w3_out", "w3_dash"]:
		words = words.replace("[%s]" % action, "[%s]" % W3Lines.key_name(action))
	say(words)


func _tick(delta: float) -> void:
	_serious = maxf(0.0, _serious - delta)
	_white = maxf(0.0, _white - delta * 3.0)
	if _freeze > 0.0:
		_freeze -= delta
		return
	_wait = maxf(0.0, _wait - delta)
	_hurt = maxf(0.0, _hurt - delta * 2.5)
	_punching = maxf(0.0, _punching - delta * 4.0)
	_gulp = maxf(0.0, _gulp - delta)
	_bump = _bump.lerp(Vector2.ZERO, minf(1.0, delta * 14.0))
	_me = _me.lerp(_mid(oda.me), minf(1.0, delta * 18.0))
	for foe in oda.foes:
		_spots[foe.id] = _spots.get(foe.id, _mid(foe.at) + Vector2(0, -120)).lerp(_mid(foe.at), minf(1.0, delta * 14.0))
	for at: Vector2i in _slides.keys():
		_slides[at] = _slides[at].lerp(Vector2.ZERO, minf(1.0, delta * 13.0))
		if _slides[at].length() < 0.5:
			_slides.erase(at)
	for at: Vector2i in _born.keys():
		_born[at] += delta * 3.5
		if _born[at] >= 1.0:
			_born.erase(at)
	for item in _drops:
		item.wait -= delta
		if item.wait <= 0.0:
			item.vel.y += 700.0 * delta
			item.at += item.vel * delta
		else:
			item.age -= delta
	for list: Array[Dictionary] in [_drops, _marks, _rings]:
		for i in range(list.size() - 1, -1, -1):
			list[i].age += delta
			if list[i].age > float(list[i].life):
				list.remove_at(i)
	if not _news.is_empty():
		_news[0].age += delta
		if _news[0].age > 2.2:
			_news.pop_front()
	AudioManager.music.order = ("boss_2_1" if oda.is_boss() else ["run_1", "run_3"][int(oda.room >= 6)]) if oda.state in ["oda", "yama"] else "tree"
	oda.teach = oda.day == "" and "_kopardi" not in oda.seen
	if oda.state == "giris" and oda.daily_open():
		_once("gunluk")
	_look_ahead()
	if oda.state == "oda":
		_teach()


func _teach() -> void:
	if oda.room == 0:
		_once("yuru")
		if oda.turn > 3:
			_once("vur")
	if oda.foes.any(func(foe: Dictionary) -> bool: return not foe.aim.is_empty()):
		_once("isaret")
	if oda.room == 1 and oda.teach:
		_once("kopar")
	if oda.loom.has_area():
		_once(["tezgah", "makas", "kacik"][oda.loom_kind()])
	elif oda.room > 1 and not oda.kinds.is_empty():
		_once("ozel")
	if oda.room > 1 and not oda.cube.is_empty():
		_once("kup")
	if oda.room > 1 and not oda.altar.is_empty():
		_once("sunak")
	if _cracks.size() > 0:
		_once("catlak")
	if oda.floor_left() < 5:
		_once("az")


# Önizleme pahalı değildir ama her karede de gerekmez.
func _look_ahead() -> void:
	var over := _cell(mouse)
	_drag = _drag_at(mouse)
	var key := [_drag, oda.state, oda.room, oda.turn, oda.charge, oda.me, over, oda._wiped, oda.undos, oda.cells.size()]
	if key == _key:
		return
	_key = key
	_hits.clear()
	_cut = {}
	_cracks.clear()
	_dragged = {}
	_advice = Vector3i.ZERO
	if oda.state != "oda":
		return
	for way in W5Oda.WAYS:
		if not oda.foe_at(oda.me + way).is_empty():
			_hits[way] = oda.preview(way)
		for at in oda.cracks(oda.me + way):
			if at not in _cracks:
				_cracks.append(at)
	if oda.can_wipe(over):
		_cut = oda.preview(Vector2i.ZERO, over)
	if _drag.z != 0:
		_dragged = oda.preview(Vector2i.ZERO, Vector2i(-1, -1), _drag)
	elif oda.loom.has_area() and "_cekti" not in oda.seen:
		var top := 0
		for move in oda.pulls():
			var row := oda.preview(Vector2i.ZERO, Vector2i(-1, -1), move)
			var count: int = row.foes.values().filter(func(foe: Dictionary) -> bool: return foe.gone).size() * 3 - row.lost.size()
			if count > top:
				top = count
				_advice = move


# Çerçevedeki okun yeri.
func _pull_area(move: Vector3i) -> Rect2:
	var frame := Rect2(LEFT + Vector2(oda.loom.position) * CELL, Vector2(oda.loom.size) * CELL)
	var along := (move.y + 0.5) * CELL
	var spot := Vector2(frame.position.x - 10 if move.z < 0 else frame.end.x + 10, frame.position.y + along)
	if move.x == 1:
		spot = Vector2(frame.position.x + along, frame.position.y - 10 if move.z < 0 else frame.end.y + 13)
	return Rect2(spot - Vector2(8, 11), Vector2(16, 22)) if move.x == 0 else Rect2(spot - Vector2(11, 7), Vector2(22, 14))


func _drag_at(at: Vector2) -> Vector3i:
	for move in oda.pulls():
		if _pull_area(move).has_point(at):
			return move
	return Vector3i.ZERO


func _try_pull(move: Vector3i) -> void:
	if oda.state != "oda" or _wait > 0.0:
		return
	if oda.pull(move):
		_wait = 0.2
	else:
		audio.play("ret", 1.0, 200)


func _mid(at: Vector2i) -> Vector2:
	return LEFT + Vector2(at) * CELL + Vector2(CELL, CELL) * 0.5


func _cell(at: Vector2) -> Vector2i:
	return Vector2i(((at - LEFT) / CELL).floor())


func _ring(at: Vector2, reach: float, tint: Color, life := 0.4) -> void:
	_rings.append({"at": at, "age": 0.0, "life": life, "reach": reach, "tint": tint})


func _tell(title: String, words: String, icon := -1) -> void:
	_news.append({"title": title, "words": words, "icon": icon, "age": 0.0})
	_white = 0.5


func _on_event(event: StringName, detail: Dictionary) -> void:
	match event:
		&"room":
			_me = _mid(oda.me)
			_spots.clear()
			_born.clear()
			_slides.clear()
			_drops.clear()
			_erase = false
			for at in oda.cells:
				_born[at] = -0.02 * (at.x + at.y)
			audio.play("kapi")
			if oda.loom.has_area():
				var row: Dictionary = W5Oda.LOOMS[oda.loom_kind()]
				_tell(row.name, row.text)
				audio.play("w5_cek", 0.7)
			elif oda.is_feast():
				_once("sofra")
				_tell("SOFRA KURULDU", "Her tur bir SİL hakkı. Köprüleri kes!")
				audio.play("w5_sofra")
			elif oda.room > 0 and oda.room % 4 == 0:
				_tell(LAYERS[oda.layer()][0], "Kapıdaki kira artık %d kare" % W5Oda.RENT[oda.layer()])
			if oda.day != "" and oda.room == 0:
				_tell("GÜNLÜK KOŞU " + _date(oda.day), "Günün yaması: %s. Herkes aynı odalarda." % W5Oda.row(W5Oda.day_patch(oda.day)).name, _icon(W5Oda.day_patch(oda.day)))
			for foe in oda.foes:
				if foe.boss:
					_once(foe.kind)
					_tell(W5Oda.FORMS[foe.kind][0][0], W5Oda.FOES[foe.kind].text)
					audio.play("boss_ciglik")
		&"move":
			_flip = detail.to.x < detail.from.x or detail.to.x == detail.from.x and _flip
			if detail.slide:
				audio.play("w5_kay", 1.0, 90)
			else:
				audio.play("w5_adim", randf_range(0.92, 1.1))
		&"pull":
			_slides.clear()
			for at: Vector2i in detail.slides:
				if detail.slides[at] != Vector2i.ZERO:
					_slides[at] = -Vector2(detail.slides[at]) * CELL
			_me = _mid(oda.me) + _slides.get(oda.me, Vector2.ZERO)
			jolt(3.0)
			audio.play("w5_cek", randf_range(0.94, 1.06))
		&"jump":
			audio.play("zipla")
		&"roll":
			burst(_mid(detail.to), LAYERS[oda.layer()][4], 8)
			audio.play("w5_biter", 0.7)
		&"punch":
			_bump = Vector2(detail.way) * 16.0
			_punching = 1.0
			_flip = detail.way.x < 0 or detail.way.x == 0 and _flip
			pop(_mid(detail.at) + Vector2(0, -14), str(detail.amount), RetroUI.STICKER, 18 if detail.heavy else 14)
			burst(_mid(detail.at), RetroUI.ACCENT_AMBER, 8)
			audio.play("w5_it", 0.8 if detail.heavy else randf_range(0.95, 1.1))
			jolt(4.0 if detail.heavy else 2.5)
			_freeze = 0.06 if detail.heavy else 0.03
		&"quake":
			_ring(_mid(detail.at), 60.0, RetroUI.ACCENT_AMBER)
			jolt(5.0)
			audio.play("w5_ez", 0.8)
		&"crash":
			burst(_mid(detail.at), RetroUI.STICKER, 12, 160.0)
			audio.play("w5_it", 1.3)
		&"spike":
			pop(_mid(detail.at), "ÇİVİ -1", Color("c0c8dc"), 11)
			audio.play("w5_catlak", 1.4)
		&"dead":
			burst(_mid(detail.at), RetroUI.STICKER, 20, 150.0)
			audio.play("ol")
			if W5Oda.FOES[detail.kind].has("boss"):
				for i in 5:
					_ring(_mid(detail.at), 40.0 + i * 34.0, [RetroUI.STICKER, RetroUI.ACCENT_AMBER][i % 2], 0.4 + i * 0.14)
				_white = 1.0
				_freeze = 0.25
				jolt(14.0)
				audio.play("w5_ada", 0.8)
		&"drop":
			_drops.append({"at": _mid(detail.at), "vel": Vector2(randf_range(-14, 14), -40), "sheet": "", "frame": 0, "age": 0.0, "life": 0.9, "turn": randf_range(-3, 3), "wait": 0.0})
			audio.play("w5_catlak", randf_range(0.7, 1.0), 60)
		&"fall":
			var look := _look(detail.kind)
			_drops.append({"at": _mid(detail.at), "vel": Vector2(0, -90), "sheet": look[0], "frame": look[1] + 3, "age": 0.0, "life": 1.1, "turn": randf_range(-6.0, 6.0), "wait": 0.0})
			if not detail.get("cut", false):
				pop(_mid(detail.at) + Vector2(0, -10), "DÜŞTÜ", RetroUI.ACCENT_GREEN, 12)
			audio.play("w5_dus", randf_range(0.9, 1.15), 70)
			jolt(3.0)
			_gulp = 0.6
			if not _slides.is_empty():
				_once("cekti")
		&"double":
			pop(_mid(oda.me) + Vector2(0, -26), "+1 SİL", RetroUI.ACCENT_AMBER, 12)
		&"cling":
			pop(_mid(detail.at), "TUTUNDU  -%d" % detail.bite, RetroUI.ACCENT_RED, 13)
			audio.play("basyapit_darbe")
			jolt(5.0)
		&"broke":
			pop(_mid(detail.at) + Vector2(0, -24), "SALDIRISI BOZULDU", RetroUI.ACCENT_GREEN, 13)
			_ring(_mid(detail.at), 50.0, RetroUI.ACCENT_GREEN)
			audio.play("w5_boz")
		&"form":
			_tell(W5Oda.FORMS[detail.kind][detail.form][0], "Artık başka türlü vuruyor")
			_once("sifirlama" if detail.form == 2 else "hal")
			_serious = maxf(_serious, 4.0)
			_ring(_mid(detail.at), 120.0, RetroUI.ACCENT_RED, 0.6)
			_freeze = 0.15
			jolt(9.0)
			audio.play("w5_hal")
		&"grow":
			_born[detail.at] = 0.0
			audio.play("w5_biter", randf_range(0.95, 1.2), 45)
		&"crack":
			audio.play("w5_catlak", 1.1, 60)
		&"wipe":
			audio.play("w5_sil")
			for at: Vector2i in detail.cells:
				_marks.append({"at": at, "age": 0.0, "life": 0.3})
		&"suck":
			for i in 3:
				_ring(_mid(detail.at), (150.0 if detail.all else 50.0) - i * 14.0, Color("b06aff"), 0.3 + i * 0.1)
		&"cut":
			_cut_away(detail)
		&"ouch":
			_hurt = 1.0
			jolt(3.0 + 2.0 * detail.count)
			audio.play("vur")
			pop(_mid(detail.at) + Vector2(0, -20), "-%d KARE" % detail.count, RetroUI.ACCENT_RED, 14)
			if oda.undos > 0:
				_once("geri")
		&"strike":
			var boss: bool = W5Oda.FOES[detail.kind].has("boss")
			for at: Vector2i in detail.cells:
				_marks.append({"at": at, "age": 0.0, "life": 0.3 if boss else 0.25})
			if boss:
				audio.play("w5_ez")
				jolt(6.0)
			elif not detail.hit:
				audio.play("kes_0", 0.8)
		&"charge":
			pop(_mid(detail.at) + Vector2(0, -18), "+1 SİL", RetroUI.ACCENT_AMBER, 12)
			audio.play("w5_pil")
		&"cube":
			pop(_mid(detail.at) + Vector2(0, -18), "+3 KARE  +1 SİL", Color("5affe8"), 13)
			burst(_mid(detail.at), Color("5affe8"), 20, 160.0)
			audio.play("w5_kup")
		&"altar":
			_ring(_mid(detail.at), 70.0, Color("b06aff"))
			_gulp = 0.8
			audio.play("w5_adak")
		&"lost":
			pop(_mid(detail.at), "KAÇTI", RetroUI.TEXT_DIM, 10)
		&"undo":
			_white = 0.6
			_slides.clear()
			_drops.clear()
			_born.clear()
			audio.play("w5_geri")
			pop(_mid(oda.me) + Vector2(0, -20), "GERİ ALINDI", RetroUI.STICKER, 12)
		&"fuse":
			var row := W5Oda.row(detail.id)
			_tell(("SON KAYNAŞMA: " if detail.final else "KAYNAŞTI: ") + row.name, row.text, _icon(detail.id))
			_once("kaynas")
			audio.play("w5_kaynas", 0.75 if detail.final else 1.0)
			jolt(8.0 if detail.final else 4.0)
		&"disk":
			_tell("YENİ DİSK: " + W5Oda.DISKS[detail.id].name, "Girişte seçilir")
			_once("disk")
			audio.play("karisim")
		&"hungry":
			if detail.first:
				_once("aciktim")
				pop(Vector2(215, 50), "BOŞLUK ACIKTI", RetroUI.ACCENT_RED, 15)
			_gulp = 0.4
			audio.play("gol_yut", 0.8, 45, -6.0)
		&"copy":
			pop(_mid(oda.me), "GÖLGE KOPYA!", RetroUI.ACCENT_AMBER, 15)
			audio.play("karisim")
		&"clear":
			_news.assign(_news.filter(func(row: Dictionary) -> bool: return row.title.begins_with("YENİ DİSK")))
			_once("yama" if oda.room in W5Oda.PATCH_ROOMS else "kumanya")
			audio.play("basamak")
		&"over":
			hush()
			_news.assign(_news.filter(func(row: Dictionary) -> bool: return row.title.begins_with("YENİ DİSK")))
			say(LINES.rekor if oda.record else LINES.kazandi if detail.won else LINES.oldu)
			audio.play("karisim" if detail.won else "ofke")


# Kopan ada: parçalar uzaktan yakına sırayla iner, kalabalıksa BOŞLUK ağzını açar.
func _cut_away(detail: Dictionary) -> void:
	var middle := Vector2.ZERO
	for at: Vector2i in detail.cells:
		middle += _mid(at) / detail.cells.size()
	for item in _drops:
		if item.age == 0.0:
			item.vel = Vector2((item.at.x - middle.x) * 0.4, -26.0)
			item.wait = 0.1 + 0.0016 * item.at.distance_to(_me)
			item.life = 1.2
	var count: int = detail.count
	if count == 0 and not detail.boss:
		pop(middle, "BOŞ KOPTU  -%d" % detail.cells.size(), GONE, 12)
		audio.play("w5_kopar", 1.2)
		return
	_gulp = 1.2
	_ring(middle, 50.0 + 24.0 * count, GONE, 0.5)
	pop(middle + Vector2(0, -20), "KOPTU! %s" % ("%d DÜŞMAN" % count if count > 0 else "BOSS -4"), RetroUI.STICKER, 14 + mini(6, count * 2))
	if detail.gift > 0:
		pop(middle + Vector2(0, 4), "+%d KARE" % detail.gift, RetroUI.ACCENT_GREEN, 13)
	if count >= 3:
		_once("kopardi")
		_white = 0.7
		_freeze = 0.14
		jolt(12.0)
		audio.play("w5_ada")
	else:
		_freeze = 0.07
		jolt(7.0)
		audio.play("w5_kopar")


# ---------------------------------------------------------------- girdi

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		var at := view.get_local_mouse_position()
		if event.button_index == MOUSE_BUTTON_RIGHT:
			_try_wipe(_cell(at))
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if _drag_at(at).z != 0:
				_try_pull(_drag_at(at))
				return
			for item in _hot:
				if (item.area as Rect2).has_point(at):
					(item.act as Callable).call()
					return
			var gap := _cell(at) - oda.me
			if _erase:
				_try_wipe(_cell(at))
			elif oda.state == "oda" and oda.inside(_cell(at)):
				_go(Vector2i(signi(gap.x), 0) if absi(gap.x) >= absi(gap.y) else Vector2i(0, signi(gap.y)))
		return
	if not event is InputEventKey or not event.pressed:
		return
	for i in 4:
		if event.is_action([&"w3_right", &"w3_down", &"w3_left", &"w3_up"][i]):
			if event.shift_pressed and oda.loom.has_area():
				_try_pull(oda.own_pull(W5Oda.WAYS[i]))
			else:
				_go(W5Oda.WAYS[i])
			return
	if event.is_action(&"w3_jump") and not event.echo:
		_go(Vector2i.ZERO)
	elif event.is_action(&"w3_out") and not event.echo:
		_undo()
	elif event.is_action(&"w3_fill") and not event.echo and oda.state == "oda":
		_erase = not _erase and oda.charge > 0


func _go(way: Vector2i) -> void:
	if oda.state != "oda" or _wait > 0.0:
		return
	if oda.act(way):
		_wait = 0.13
	else:
		audio.play("ret", 1.0, 200)


func _undo() -> void:
	if oda.state == "oda" and not oda.undo():
		audio.play("ret", 1.0, 200)


func _try_wipe(at: Vector2i) -> void:
	_erase = false
	if oda.state == "oda" and not oda.wipe(at):
		audio.play("ret", 1.0, 200)


func _button(area: Rect2, words: String, tint: Color, act: Callable, size := 11) -> void:
	plate(area, words, tint, size)
	_hot.append({"area": area, "act": act})


# ---------------------------------------------------------------- çizim

## [sayfa, ilk kare]
func _look(kind: String, form := 0) -> Array:
	if W5Oda.FOES[kind].has("boss"):
		return ["w5_boss", (form + (2 if kind == "format" else 0)) * 4]
	return ["w5_dusman", W5Oda.FOES.keys().find(kind) * 4]


func _icon(id: String) -> int:
	return (W5Oda.PATCHES.keys() + W5Oda.FUSED.keys() + W5Oda.FINALS.keys() + W5Oda.SUPPLIES.keys()).find(id)


func _draw_world() -> void:
	_hot.clear()
	view.draw_set_transform(shaken())
	view.draw_rect(Rect2(-10, -10, 660, 380), LAYERS[oda.layer() if oda.state != "giris" else 0][5])
	_draw_void()
	if oda.state == "giris":
		_draw_start()
	else:
		_draw_room()
		_draw_side()
		if oda.state == "yama":
			_draw_offer()
		elif oda.state == "son":
			_draw_over()
	_draw_news()
	bubble(Vector2(62, 336), 330.0)
	if _white > 0.0:
		view.draw_rect(Rect2(0, 0, 640, 360), Color(1, 1, 1, _white * 0.35))


# Boşluk: dipte iki göz. Oyuncuya bakar, yutunca ağzı kocaman açılır, ciddileşince kızarır.
func _draw_void() -> void:
	var glow: Color = LAYERS[oda.layer() if oda.state != "giris" else 0][4]
	for i in 40:
		var deep := 0.3 + 0.7 * fmod(i * 0.37, 1.0)
		view.draw_rect(Rect2(fmod(i * 83.0, 640.0), fposmod(i * 47.0 - clock * 14.0 * deep, 372.0) - 6.0, 2, 2), Color(glow, 0.3 * deep))
	var grave := _serious > 0.0
	var skin := Color("ff8a9a") if grave else Color("d8d0ff")
	var look := (mouse - Vector2(30, 334)).limit_length(3.0)
	for eye: float in [18.0, 42.0]:
		var shut := 0.45 if grave else 0.15 if fmod(clock, 4.1) < 0.14 else 1.0
		view.draw_set_transform(Vector2(eye, 326), 0.0, Vector2(1.0, shut))
		view.draw_circle(Vector2.ZERO, 10.0, skin)
		view.draw_circle(look, 4.5, Color("d0203a") if grave else Color("0b0a16"))
		view.draw_set_transform(Vector2.ZERO)
	var gape := 5.0 + (4.0 * absf(sin(clock * 14.0)) if talking() else 0.0) + 14.0 * sin(clampf(_gulp * 2.6, 0.0, 1.0) * PI * 0.5)
	view.draw_rect(Rect2(17, 344 - gape * 0.3, 26, gape), skin)
	view.draw_rect(Rect2(19, 345 - gape * 0.3, 22, maxf(1.0, gape - 3.0)), Color("5a1a3a"))
	for i in 4:
		view.draw_rect(Rect2(20 + i * 5.5, 345 - gape * 0.3, 4, minf(4.0, gape * 0.4)), RetroUI.STICKER)


func _draw_tile(at: Vector2, size: float, tint: Color, side: Color, rim: Color, turn := 0.0) -> void:
	view.draw_set_transform(at, turn, Vector2(size, size))
	var half := CELL * 0.5 - 1.0
	view.draw_rect(Rect2(-half, -half + 8, half * 2, half * 2), RetroUI.INK_BLACK)
	view.draw_rect(Rect2(-half + 1, -half + 8, half * 2 - 2, half * 2 - 1), side)
	view.draw_rect(Rect2(-half, -half, half * 2, half * 2), RetroUI.INK_BLACK)
	view.draw_rect(Rect2(-half + 1, -half + 1, half * 2 - 2, half * 2 - 2), tint)
	view.draw_rect(Rect2(-half + 1, -half + 1, half * 2 - 2, 2), rim)
	view.draw_rect(Rect2(-half + 1, -half + 1, 2, half * 2 - 2), Color(rim, 0.45))
	view.draw_rect(Rect2(-half + 1, half - 3, half * 2 - 2, 2), Color(side, 0.6))
	view.draw_set_transform(Vector2.ZERO)


func _draw_room() -> void:
	var skin := LAYERS[oda.layer()]
	var over := _cell(mouse)
	for item in _drops:
		_draw_drop(item, skin)
	if oda.loom.has_area():
		_draw_loom(skin)
	var order := oda.cells.keys()
	order.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y)
	for at: Vector2i in order:
		var grow := clampf(_born.get(at, 1.0), 0.0, 1.0)
		if grow <= 0.0:
			continue
		var tint: Color = skin[1] if (at.x + at.y) % 2 == 0 else skin[2]
		var kind := oda.kind(at)
		var size := 1.0 - pow(1.0 - grow, 3.0)
		var spot: Vector2 = _mid(at) + _slides.get(at, Vector2.ZERO)
		if _drag.z != 0 and oda.state == "oda":
			spot += Vector2(oda.slip(at, _drag)) * (4.0 + 3.0 * sin(clock * 9.0))
		_draw_tile(spot, size, tint, skin[3], skin[4])
		if kind != "":
			W3Art.stamp(view, "w5_kare", W5Oda.TILES.keys().find(kind), spot, W3Art.PX * size * (1.12 if kind == "buz" else 1.0), Color(1, 1, 1, 0.75 if kind == "buz" else 1.0))
	for at in oda.back:
		view.draw_rect(Rect2(_mid(at) - Vector2(14, 14), Vector2(28, 28)), Color(skin[4], 0.3), false, 1.0)
		text(_mid(at) + Vector2(0, 4), str(oda.back[at]), Color(skin[4], 0.7), 9, true, 0)
	# Birazdan vurulacak kareler.
	var beat := 0.35 + 0.2 * sin(clock * 8.0)
	var red := {}
	for foe in oda.foes:
		for at: Vector2i in foe.aim:
			red[at] = true
	for at: Vector2i in red:
		if oda.cells.has(at):
			view.draw_rect(Rect2(_mid(at) - Vector2(15, 15), Vector2(30, 30)), Color(RetroUI.ACCENT_RED, beat))
			view.draw_rect(Rect2(_mid(at) - Vector2(15, 15), Vector2(30, 30)), RetroUI.ACCENT_RED, false, 2.0)
	for mark in _marks:
		view.draw_rect(Rect2(_mid(mark.at) - Vector2(16, 16), Vector2(32, 32)), Color(1, 1, 1, clampf(0.8 - mark.age * 3.0, 0.0, 1.0)))
	if oda.state == "oda":
		if _erase:
			for at in oda.cells:
				if oda.can_wipe(at):
					view.draw_rect(Rect2(_mid(at) - Vector2(15, 15), Vector2(30, 30)), Color(RetroUI.ACCENT_AMBER, 0.25))
		for at in _cracks + (_cut.get("lost", []) as Array):
			var wobble := Vector2(sin(clock * 30.0 + at.x * 2.0), cos(clock * 26.0 + at.y)) * 0.8
			view.draw_rect(Rect2(_mid(at) - Vector2(15, 15) + wobble, Vector2(30, 30)), Color(GONE, 0.3))
			view.draw_rect(Rect2(_mid(at) - Vector2(15, 15) + wobble, Vector2(30, 30)), GONE, false, 2.0)
	_draw_things()
	order = oda.foes.duplicate()
	order.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at.y < b.at.y)
	var drawn := oda.state == "son" and not oda.won
	for foe: Dictionary in order:
		if foe.at.y > oda.me.y and not drawn:
			_draw_me()
			drawn = true
		_draw_foe(foe)
	if not drawn:
		_draw_me()
	for ring in _rings:
		var part: float = ring.age / ring.life
		view.draw_arc(ring.at, maxf(1.0, ring.reach * sqrt(part)), 0.0, TAU, 32, Color(ring.tint, 1.0 - part), 4.0 * (1.0 - part) + 1.0)
	if oda.state == "oda":
		# Tuş, kare başındaki önizlemeden sonra gelmiş olabilir: Boss'un yeni çağırdığı düşman eski önizlemede yoktur.
		_look_ahead()
		_draw_ahead(over)
	draw_bits()


# Tezgâh: tahta çerçeve, deliklerden görünen ipler, sıra başlarında oklar.
func _draw_loom(skin: Array) -> void:
	var frame := Rect2(LEFT + Vector2(oda.loom.position) * CELL, Vector2(oda.loom.size) * CELL).grow_individual(1, 1, 1, 6)
	view.draw_rect(frame.grow(4), RetroUI.INK_BLACK)
	view.draw_rect(frame.grow(3), skin[4])
	view.draw_rect(frame.grow(1), skin[3])
	view.draw_rect(frame, skin[5])
	for i in int(frame.size.x / 8.5):
		var x := frame.position.x + 4 + i * 8.5
		view.draw_line(Vector2(x, frame.position.y), Vector2(x, frame.end.y), Color(skin[4], 0.22 + 0.08 * sin(clock * 3.0 + i)), 1.0)
	if oda.state != "oda":
		return
	for move in oda.pulls():
		var area := _pull_area(move)
		var on := move == _drag
		var tip := move == _advice and fmod(clock, 0.6) < 0.4
		view.draw_rect(area.grow(1), RetroUI.INK_BLACK)
		view.draw_rect(area, RetroUI.ACCENT_AMBER if on or tip else skin[3])
		var way := Vector2(move.z, 0) if move.x == 0 else Vector2(0, move.z)
		var side := Vector2(way.y, way.x)
		var at := area.get_center()
		view.draw_colored_polygon(PackedVector2Array([at + way * 4, at - way * 3 + side * 5, at - way * 3 - side * 5]), RetroUI.INK_BLACK if on or tip else skin[4])


func _draw_drop(item: Dictionary, skin: Array) -> void:
	var away := clampf(1.0 - maxf(0.0, item.age) / item.life, 0.0, 1.0)
	var shake := Vector2(randf_range(-1.5, 1.5), 0) if item.wait > 0.0 else Vector2.ZERO
	var turn: float = item.turn * maxf(0.0, item.age)
	if item.sheet == "":
		_draw_tile(item.at + shake, away, (skin[2] as Color).darkened(0.35 * (1.0 - away)), skin[3], skin[4], turn)
	else:
		view.draw_set_transform(item.at + shake, turn, Vector2(away, away))
		W3Art.stamp(view, item.sheet, item.frame, Vector2.ZERO)
		view.draw_set_transform(Vector2.ZERO)


func _draw_things() -> void:
	var hop := 2.0 * absf(sin(clock * 3.0))
	if oda.cube.has("at"):
		var at := _mid(oda.cube.at)
		stamp("w5_sey", 0, at + Vector2(0, 13 - hop))
		text(at + Vector2(12, -8), str(oda.cube.left), RetroUI.ACCENT_RED if oda.cube.left < 3 else Color("5affe8"), 11, true)
	if oda.altar.has("at"):
		stamp("w5_sey", 1, _mid(oda.altar.at) + Vector2(0, 14))
		if oda.me == oda.altar.at:
			text(_mid(oda.me) + Vector2(0, -26), "[%s] ADAK" % W3Lines.key_name("w3_jump"), Color("d8a0ff"), 11, true)


# Vurursam ne olur, silersem ne kopar: sonuç hamleden önce tahtada durur.
func _draw_ahead(over: Vector2i) -> void:
	for way in _hits:
		var foe := oda.foe_at(oda.me + way)
		if foe.is_empty():
			continue
		var fate: Dictionary = _hits[way].foes.get(foe.id, {})
		if fate.get("gone", false):
			_arrow_down(_mid(foe.at) + Vector2(0, -27), RetroUI.ACCENT_GREEN)
		if over != foe.at:
			continue
		for other in oda.foes:
			var row: Dictionary = _hits[way].foes.get(other.id, {"gone": false, "at": other.at})
			var from := _mid(other.at)
			if row.gone:
				text(from + Vector2(0, -30), "GİDER", RetroUI.ACCENT_GREEN, 12, true)
			elif row.at != other.at:
				var to := _mid(row.at)
				view.draw_line(from, to, RetroUI.INK_BLACK, 5.0)
				view.draw_line(from, to, RetroUI.STICKER, 2.5)
				view.draw_circle(to, 4.0, RetroUI.STICKER)
	if oda.can_wipe(over):
		view.draw_rect(Rect2(_mid(over) - Vector2(16, 16), Vector2(32, 32)), RetroUI.ACCENT_AMBER, false, 3.0 if _erase else 2.0)
		if _cut.has("lost"):
			var count := 0
			for foe in oda.foes:
				if _cut.foes.has(foe.id) and _cut.foes[foe.id].gone:
					count += 1
					_arrow_down(_mid(foe.at) + Vector2(0, -27), RetroUI.ACCENT_GREEN)
			var words := "-%d kare" % _cut.lost.size() + ("  +%d" % _cut.gain if _cut.gain > 0 else "") + ("  %d DÜŞER" % count if count > 0 else "")
			var spot := Vector2(clampf(_mid(over).x, 64.0, 350.0), _mid(over).y + 31)
			var half := words.length() * 3.6 + 6.0
			view.draw_rect(Rect2(spot.x - half, spot.y - 11, half * 2, 15), Color(RetroUI.INK_BLACK, 0.85))
			text(spot, words, RetroUI.ACCENT_GREEN if count > 0 else GONE, 11, true, 4)
	if not _dragged.is_empty():
		var falls := 0
		for foe in oda.foes:
			if _dragged.foes.has(foe.id) and _dragged.foes[foe.id].gone:
				falls += 1
				_arrow_down(_mid(foe.at) + Vector2(0, -27), RetroUI.ACCENT_GREEN)
		for at: Vector2i in _dragged.lost:
			view.draw_rect(Rect2(_mid(at) - Vector2(15, 15), Vector2(30, 30)), GONE, false, 2.0)
		if _dragged.me != oda.me:
			view.draw_rect(Rect2(_mid(_dragged.me) - Vector2(16, 16), Vector2(32, 32)), RetroUI.STICKER, false, 2.0)
			text(_mid(_dragged.me) + Vector2(0, -19), "SEN", RetroUI.STICKER, 10, true)
		var note := ("%d DÜŞER" % falls if falls > 0 else "kimse düşmez") + ("  -%d kare" % _dragged.lost.size() if _dragged.lost.size() > 0 else "")
		text(Vector2(LEFT.x + 187, 40), note, RetroUI.ACCENT_GREEN if falls > 0 else RetroUI.TEXT_DIM, 13, true, 4)
	elif _advice.z != 0 and _news.is_empty():
		var area := _pull_area(_advice)
		_arrow_down(Vector2(area.get_center().x, area.position.y - 2), RetroUI.ACCENT_AMBER)
		text(Vector2(area.get_center().x, area.position.y - 14), "ÇEK", RetroUI.ACCENT_AMBER, 12, true, 4)
	if oda.room == 1 and oda.teach and oda.can_wipe(Vector2i(5, 3)) and oda.foes.size() > 2:
		var tip := _mid(Vector2i(5, 3)) + Vector2(0, -18 + 3.0 * sin(clock * 9.0))
		_arrow_down(tip, RetroUI.ACCENT_AMBER)
		text(tip + Vector2(0, -12), "SAĞ TIKLA", RetroUI.ACCENT_AMBER, 12, true, 4)


func _arrow_down(tip: Vector2, tint: Color) -> void:
	tip.y += 2.0 * sin(clock * 8.0)
	view.draw_colored_polygon(PackedVector2Array([tip + Vector2(-8, -9), tip + Vector2(8, -9), tip + Vector2(0, 2)]), RetroUI.INK_BLACK)
	view.draw_colored_polygon(PackedVector2Array([tip + Vector2(-5, -7), tip + Vector2(5, -7), tip + Vector2(0, -1)]), tint)


func _draw_me() -> void:
	var frame := 3 if _hurt > 0.4 else 2 if _punching > 0.4 else 1 if fmod(clock, 3.3) < 0.12 else 0
	var hop := 5.0 * sin(clampf(_me.distance_to(_mid(oda.me)) / CELL, 0.0, 1.0) * PI)
	view.draw_set_transform(_me + Vector2(0, 13), 0.0, Vector2(1.0, 0.35))
	view.draw_circle(Vector2.ZERO, 11.0, Color(0, 0, 0, 0.35))
	view.draw_set_transform(Vector2.ZERO)
	stamp("w5_disket", W5Oda.DISK_ORDER.find(oda.drive()) * 4 + frame, _me + _bump + Vector2(0, 14 - hop - absf(sin(clock * 3.0))), 1.0, _flip, Color(1, 1 - _hurt * 0.7, 1 - _hurt * 0.7))
	if oda._leapt:
		text(_me + Vector2(0, -22), "+2", RetroUI.ACCENT_AMBER, 12, true)


func _draw_foe(foe: Dictionary) -> void:
	var look := _look(foe.kind, foe.form)
	var at: Vector2 = _spots.get(foe.id, _mid(foe.at))
	var ready: bool = not foe.aim.is_empty()
	var lift := absf(sin(clock * (9.0 if ready else 3.0) + foe.id)) * 2.0
	view.draw_set_transform(at + Vector2(0, 13), 0.0, Vector2(1.0, 0.35))
	view.draw_circle(Vector2.ZERO, 24.0 if foe.boss else 11.0, Color(0, 0, 0, 0.35))
	view.draw_set_transform(Vector2.ZERO)
	var frame := 3 if foe.stun > 0 else 2 if ready else int(clock * 4.0 + foe.id) % 2
	var tint := Color(1, 1, 1) if not (foe.boss and ready) else Color(1.0 + 0.3 * absf(sin(clock * 10.0)), 1, 1)
	stamp(look[0], look[1] + frame, at + Vector2(randf_range(-1, 1) if ready and foe.boss else 0.0, 14 - lift), 1.0, oda.me.x > foe.at.x, tint)
	for i in int(foe.hp) if not foe.boss else 0:
		view.draw_rect(Rect2(at + Vector2(-foe.hp * 2.5 + i * 5, 14), Vector2(4, 4)).grow(1.0), RetroUI.INK_BLACK)
		view.draw_rect(Rect2(at + Vector2(-foe.hp * 2.5 + i * 5, 14), Vector2(4, 4)), RetroUI.ACCENT_RED)
	if foe.boss:
		text(Vector2(215, 38), W5Oda.FORMS[foe.kind][foe.form][0], RetroUI.ACCENT_RED, 12, true, 4)
		bar(Rect2(115, 44, 200, 7), float(foe.hp) / foe.max, RetroUI.ACCENT_RED)
		for row: Array in W5Oda.FORMS[foe.kind].slice(1):
			view.draw_rect(Rect2(115 + 200 * float(row[1]), 43, 1, 9), RetroUI.STICKER)


func _draw_side() -> void:
	view.draw_rect(Rect2(0, 0, 640, 22), RetroUI.HEADER_DARK)
	text(Vector2(10, 15), "%s   ODA %d/%d" % [LAYERS[oda.layer()][0], oda.room + 1, W5Oda.ROOMS], RetroUI.TEXT_LIGHT, 11)
	var hungry := oda.hunger() - oda.here
	text(Vector2(250, 15), "BOŞLUK ACIKTI" if hungry <= 0 else "boşluk %d tur sonra acıkır" % hungry, RetroUI.ACCENT_RED if hungry <= 4 else RetroUI.TEXT_DIM, 9)
	if oda.day != "":
		var high := int(oda.days.get(oda.day, 0))
		text(Vector2(430, 15), "PUAN %d" % oda.points(), RetroUI.ACCENT_AMBER, 11)
		text(Vector2(528, 15), "rekor %d" % high if high > 0 else "günün ilk koşusu", RetroUI.ACCENT_GREEN if oda.points() > high and high > 0 else RetroUI.TEXT_DIM, 9)
	var side := Rect2(424, 30, 206, 262)
	view.draw_rect(side.grow(1.5), RetroUI.INK_BLACK)
	view.draw_rect(side, RetroUI.HEADER_DARK)
	var left := oda.floor_left()
	var skin := LAYERS[oda.layer()]
	text(Vector2(434, 52), "ZEMİN %d" % left, RetroUI.ACCENT_RED if left < 10 else RetroUI.TEXT_LIGHT, 17)
	text(Vector2(544, 52), "kare = canın", RetroUI.TEXT_DIM, 8)
	for i in mini(left, 72):
		view.draw_rect(Rect2(434 + (i % 24) * 8, 58 + (i / 24) * 8, 6, 6), skin[1] if left >= 10 else RetroUI.ACCENT_RED)
	text(Vector2(434, 98), "SİL", RetroUI.ACCENT_AMBER, 12)
	for i in oda.most_charge():
		view.draw_rect(Rect2(462 + i * 14, 88, 11, 11), RetroUI.INK_BLACK)
		view.draw_rect(Rect2(464 + i * 14, 90, 7, 7), RetroUI.ACCENT_AMBER if i < oda.charge else RetroUI.CHIP)
	text(Vector2(552, 98), "sağ tık / [%s]" % W3Lines.key_name("w3_fill"), RetroUI.TEXT_DIM, 8)
	_draw_hint(Vector2(434, 118))
	if oda.state != "oda":
		return
	text(Vector2(434, 284), "[%s] bekle" % W3Lines.key_name("w3_jump"), RetroUI.TEXT_DIM, 9)
	if oda.loom.has_area():
		text(Vector2(434, 262), "[%s] + yön: sırayı çek" % W3Lines.key_name("w3_dash"), RetroUI.ACCENT_AMBER, 10)
	var can := oda.undos > 0 and not oda._past.is_empty()
	_button(Rect2(534, 272, 90, 16), ("[%s] GERİ AL" + (" -50" if oda.day != "" else "")) % W3Lines.key_name("w3_out"), RetroUI.ACCENT_AMBER if can else RetroUI.CHIP, _undo, 9)


# Farenin altındaki düşman, kare ya da yama; yoksa eldeki yamalar.
func _draw_hint(at: Vector2) -> void:
	var over := _cell(mouse)
	var foe := oda.foe_at(over)
	var title := ""
	var words := ""
	var tint := RetroUI.ACCENT_RED
	if not foe.is_empty():
		title = "%s   can %d" % [W5Oda.FORMS[foe.kind][foe.form][0] if foe.boss else W5Oda.FOES[foe.kind].name, foe.hp]
		words = W5Oda.FOES[foe.kind].text
	elif oda.cube.get("at") == over:
		title = "VERİ KÜPÜ   %d tur" % oda.cube.left
		words = "Bas: 3 kare ve 1 SİL. Bir düşman uyanır."
		tint = Color("5affe8")
	elif oda.altar.get("at") == over:
		title = "SUNAK"
		words = "Üstünde bekle: 3 kare gider, bir yama gelir."
		tint = Color("d8a0ff")
	elif oda.kind(over) != "" and oda.cells.has(over):
		title = W5Oda.TILES[oda.kind(over)].name
		words = W5Oda.TILES[oda.kind(over)].text
		tint = RetroUI.ACCENT_GREEN
	var own := oda.fused.duplicate()
	own.reverse()
	own.append_array(oda.patches)
	var spot := at + Vector2(0, 46)
	for i in own.size():
		var row := 6 if own.size() <= 18 else 7
		var step := 31.0 if row == 6 else 26.5
		var area := Rect2(spot + Vector2((i % row) * step, (i / row) * step), Vector2(step - 2.0, step - 2.0))
		var hot := area.has_point(mouse)
		view.draw_rect(area.grow(1.0), RetroUI.ACCENT_AMBER if hot else Color("b06aff") if W5Oda.FINALS.has(own[i]) else Color("5affe8") if W5Oda.FUSED.has(own[i]) else RetroUI.INK_BLACK)
		view.draw_rect(area, RetroUI.CHIP)
		W3Art.stamp(view, "w5_yama", _icon(own[i]), area.get_center(), W3Art.PX * step / 31.0)
		if hot:
			title = W5Oda.row(own[i]).name
			words = W5Oda.row(own[i]).text
			tint = RetroUI.ACCENT_AMBER
	if title == "":
		body(at, "Fareyi bir şeyin üstüne götür, ne olduğu burada yazar.", 188, RetroUI.TEXT_DIM, 9, 2)
	else:
		text(at, title, tint, 11)
		body(at + Vector2(0, 13), words, 188, RetroUI.TEXT_LIGHT, 9, 3)


func _card_area(i: int) -> Rect2:
	return Rect2(320 - oda.offer.size() * 75 + 5 + i * 150, 96, 140, 136)


func _draw_offer() -> void:
	view.draw_rect(Rect2(0, 22, 640, 278), Color(0.04, 0.03, 0.09, 0.82))
	text(Vector2(320, 62), "BİR YAMA SEÇ" if oda.room in W5Oda.PATCH_ROOMS else "KUMANYA: BİRİNİ AL", RetroUI.ACCENT_AMBER, 18, true, 5)
	text(Vector2(320, 80), "%d karen var, kapıda %d kare kira" % [oda.floor_left(), W5Oda.RENT[oda.layer()]], RetroUI.TEXT_LIGHT, 10, true)
	for i in oda.offer.size():
		var id := oda.offer[i]
		var row := W5Oda.row(id)
		var area := _card_area(i)
		var on := area.has_point(mouse)
		if on:
			area.position.y -= 4.0
		var joins := oda.fuses(id) if W5Oda.PATCHES.has(id) else ""
		view.draw_rect(area.grow(3.0 if on else 1.5), RetroUI.ACCENT_AMBER if on else Color("5affe8") if joins != "" else RetroUI.INK_BLACK)
		view.draw_rect(area, RetroUI.STICKER)
		view.draw_rect(Rect2(area.position, Vector2(140, 48)), Color("5a4a92"))
		W3Art.stamp(view, "w5_yama", _icon(id), area.position + Vector2(70, 24 - (2.0 * absf(sin(clock * 6.0)) if on else 0.0)), W3Art.PX * 1.5)
		text(area.position + Vector2(70, 63), row.name, RetroUI.TEXT_DARK, 11, true, 0)
		body(area.position + Vector2(8, 79), row.text, 126, RetroUI.TEXT_DARK, 10, 3)
		if joins != "":
			view.draw_rect(Rect2(area.position + Vector2(0, 118), Vector2(140, 18)), Color("0f8a80"))
			text(area.position + Vector2(70, 131), "KAYNAŞIR: " + W5Oda.FUSED[joins].name if joins in oda.found else "ELİNDEKİYLE KAYNAŞIR!", RetroUI.TEXT_LIGHT, 9, true, 0)
		elif W5Oda.PATCHES.has(id) and id not in oda.found:
			text(area.position + Vector2(70, 130), "YENİ", RetroUI.PEN_RED, 9, true, 0)
		_hot.append({"area": _card_area(i), "act": func() -> void:
			audio.play("al")
			oda.pick(id)})


static func _date(day: String) -> String:
	return day.substr(8, 2) + "." + day.substr(5, 2)


# Günlük koşunun hesabı: solda neyden kaç puan, sağda toplam ve rekor.
func _draw_bill() -> void:
	view.draw_rect(Rect2(0, 22, 640, 278), Color(0.04, 0.03, 0.09, 0.86))
	text(Vector2(320, 52), "GÜNLÜK KOŞU " + _date(oda.day), RetroUI.TEXT_LIGHT, 12, true)
	text(Vector2(320, 82), "BİTİRDİN" if oda.won else "%d. ODADA DÜŞTÜN" % (oda.room + 1), RetroUI.ACCENT_GREEN if oda.won else RetroUI.ACCENT_RED, 24, true, 6)
	var counts := oda.score_counts()
	var y := 112
	for i in counts.size():
		if counts[i] == 0:
			continue
		var each := int(W5Oda.SCORES[i][1])
		var tint := RetroUI.TEXT_LIGHT if each > 0 else RetroUI.ACCENT_RED
		text(Vector2(70, y), W5Oda.SCORES[i][0], tint, 11)
		text(Vector2(196, y), "%d x %d" % [counts[i], absi(each)], RetroUI.TEXT_DIM, 10)
		text(Vector2(274, y), "%+d" % (counts[i] * each), tint, 11)
		y += 18
	text(Vector2(450, 128), "%d PUAN" % oda.points(), RetroUI.ACCENT_AMBER, 26, true, 6)
	var note := "YENİ REKOR!" if oda.record else "Bugünkü rekor %d" % int(oda.days.get(oda.day, 0))
	if not oda.clean:
		note = "Deneme koşusu: rekor yazılmaz"
	text(Vector2(450, 150), note, RetroUI.ACCENT_GREEN if oda.record else RetroUI.TEXT_LIGHT, 12, true)
	text(Vector2(450, 168), "En iyi günün %d    üst üste %d gün" % [oda.top, oda.streak()], RetroUI.TEXT_DIM, 10, true)
	_button(Rect2(370, 186, 160, 32), "TEKRAR DENE", RetroUI.ACCENT_GREEN, func() -> void:
		var honest := oda.clean
		_daily(oda.day if oda.day != oda.today() else "")
		oda.clean = honest, 13)
	_button(Rect2(370, 226, 160, 24), "GİRİŞE DÖN", RetroUI.CHIP, func() -> void:
		hush()
		_news.clear()
		oda.state = "giris", 11)


# Girişte sağ üstteki günlük koşu kartı.
func _draw_daily() -> void:
	var date := oda.today()
	var gift := W5Oda.day_patch(date)
	var area := Rect2(472, 18, 152, 118)
	view.draw_rect(area.grow(1.5), RetroUI.ACCENT_AMBER)
	view.draw_rect(area, RetroUI.HEADER_DARK)
	text(Vector2(548, 34), "GÜNLÜK KOŞU " + _date(date), RetroUI.ACCENT_AMBER, 10, true)
	W3Art.stamp(view, "w5_yama", _icon(gift), Vector2(492, 56))
	text(Vector2(512, 53), "Günün yaması", RetroUI.TEXT_DIM, 8)
	text(Vector2(512, 65), W5Oda.row(gift).name, RetroUI.TEXT_LIGHT, 9)
	var high := int(oda.days.get(date, 0))
	text(Vector2(548, 86), "bugünkü rekor %d" % high if high > 0 else "bugün daha oynamadın", RetroUI.ACCENT_GREEN if high > 0 else RetroUI.TEXT_LIGHT, 9, true)
	if oda.top > 0:
		text(Vector2(548, 99), "en iyi %d   seri %d gün" % [oda.top, oda.streak()], RetroUI.TEXT_DIM, 8, true)
	_button(Rect2(480, 107, 136, 22), "BUGÜNÜ OYNA", RetroUI.ACCENT_AMBER, _daily.bind(""), 11)


func _draw_over() -> void:
	if oda.day != "":
		_draw_bill()
		return
	view.draw_rect(Rect2(0, 22, 640, 278), Color(0.04, 0.03, 0.09, 0.82))
	text(Vector2(320, 96), "YERE BASIYORSUN" if oda.won else "DÜŞTÜN", RetroUI.ACCENT_GREEN if oda.won else RetroUI.ACCENT_RED, 28, true, 6)
	text(Vector2(320, 124), "%d. oda   %d tur   %d düşman, %d tanesi boşluğa   %d ada kopardın" % [oda.room + 1, oda.turn, oda.kills, oda.falls, oda.cuts], RetroUI.TEXT_LIGHT, 11, true)
	_button(Rect2(240, 150, 160, 32), "TEKRAR", RetroUI.ACCENT_GREEN, func() -> void:
		hush()
		_news.clear()
		oda.state = "giris", 14)


func _draw_news() -> void:
	if _news.is_empty():
		return
	var row := _news[0]
	var fade := clampf(minf(row.age * 6.0, (2.2 - row.age) * 4.0), 0.0, 1.0)
	# Tahtanın üstündeki boşlukta durur: aşağıda olunca oyuncuyu örtüyordu.
	var y := 46.0 if oda.state == "oda" else 262.0
	view.draw_rect(Rect2(0, y - 24, 424, 42), Color(RetroUI.INK_BLACK, 0.8 * fade))
	view.draw_rect(Rect2(0, y - 24, 424, 2), Color(RetroUI.ACCENT_AMBER, fade))
	view.draw_rect(Rect2(0, y + 16, 424, 2), Color(RetroUI.ACCENT_AMBER, fade))
	var shift := 0.0
	if row.icon >= 0:
		shift = 18.0
		W3Art.stamp(view, "w5_yama", row.icon, Vector2(30, y - 3), W3Art.PX * 1.4, Color(1, 1, 1, fade))
	var size := 17 if row.title.length() < 24 else 14
	text(Vector2(212 + shift, y - 4), row.title, Color(RetroUI.ACCENT_AMBER, fade), size, true, 5)
	text(Vector2(212 + shift, y + 10), row.words, Color(RetroUI.TEXT_LIGHT, fade), 9, true)


func _draw_start() -> void:
	var skin := LAYERS[0]
	for i in 5:
		_draw_tile(Vector2(240 + i * 40, 122 + 5 * sin(clock * 1.6 + i)), 1.05, skin[1 + i % 2], skin[3], skin[4])
	stamp("w5_disket", W5Oda.DISK_ORDER.find(oda.disk) * 4 + (1 if fmod(clock, 3.0) < 0.12 else 0), Vector2(320, 118 + 5 * sin(clock * 1.6 + 2)), 1.5)
	text(Vector2(320, 42), "ZEMİN KAT", RetroUI.STICKER, 28, true, 6)
	text(Vector2(320, 60), "en derin oda %d/%d    bitiriş %d" % [oda.best, W5Oda.ROOMS, oda.wins], Color("b8aaf0"), 10, true)
	if oda.daily_open():
		_draw_daily()
	var tip := ""
	if oda.disks.size() > 1:
		tip = W5Oda.DISKS[oda.disk].text
		for i in oda.disks.size():
			var id := oda.disks[i]
			var area := Rect2(320 - oda.disks.size() * 62 + 2 + i * 124, 150, 120, 20)
			if area.has_point(mouse):
				tip = W5Oda.DISKS[id].text
			_button(area, W5Oda.DISKS[id].name, RetroUI.ACCENT_AMBER if oda.disk == id else RetroUI.CHIP, func() -> void:
				oda.disk = id
				oda.store()
				audio.play("al"), 10)
	var own: Array = W5Oda.PATCHES.keys().filter(func(id: String) -> bool: return id in oda.found)
	var made: Array = (W5Oda.FUSED.keys() + W5Oda.FINALS.keys()).filter(func(id: String) -> bool: return id in oda.found)
	if not own.is_empty():
		text(Vector2(40, 200), "Biriyle başla:", RetroUI.TEXT_LIGHT, 10)
	if not made.is_empty():
		text(Vector2(40, 238), "Kaynaşmalar:", RetroUI.TEXT_LIGHT, 10)
	for list: Array in [own, made]:
		for i in list.size():
			var id: String = list[i]
			var area := Rect2(132 + i * 37, 180 if list == own else 218, 33, 33)
			var on := area.has_point(mouse)
			view.draw_rect(area.grow(2.0), RetroUI.ACCENT_AMBER if oda.starter == id else RetroUI.STICKER if on else RetroUI.INK_BLACK)
			view.draw_rect(area, RetroUI.CHIP)
			W3Art.stamp(view, "w5_yama", _icon(id), area.get_center())
			if on:
				tip = W5Oda.row(id).name + ": " + W5Oda.row(id).text
				if list == made:
					tip += "  (%s + %s)" % W5Oda.row(id).of.map(func(part: String) -> String: return W5Oda.row(part).name)
			if list == own:
				_hot.append({"area": area, "act": func() -> void:
					oda.starter = "" if oda.starter == id else id
					audio.play("al")})
	text(Vector2(320, 272), tip, RetroUI.ACCENT_AMBER, 10, true)
	_button(Rect2(440, 296, 170, 40), "İÇERİ GİR", RetroUI.ACCENT_GREEN, func() -> void:
		hush()
		oda.start(), 17)
