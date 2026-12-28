class_name W4Game
extends BolumSahne
## WORLD 4: YÜRÜ BAKALIM (KIRKAYAK) penceresi. Kurallar W4Yol'dadır; burası girdi, çizim, ses ve anlatıcıdır.
## Kahraman ile anlatıcı aynı kişidir: SAĞ TEK. Çorabından bacak çıkar, yolun sonunda SOL TEK bekler.
## Resimler tools/build_w4.py üretimidir (w3/w4_*.png), kare sıraları oradadır.

const GROUND := 262.0
const HERO := 290.0
const LINES := {
	"ilk": "Ben SAĞ TEK. Sol tekim kayıp. Çorabımın ucu yok, içinden de bacak çıkıyor. Normalmiş. Yürüyelim.",
	"yol": "Ben kendim yürürüm. Yere BASAN AYAK ATEŞ EDER. Terlik uçar, bot ezer. Çıplak ayak da ezer ama ayıp.",
	"kart": "Seviye atladım! Bir kart seç, sonra AYAĞIMA tıkla. Acelen varsa karta bir daha tıkla, ben giyerim.",
	"bacak": "Bir bacak daha çıktı. Bacak çoksa ateş sık. Çorabım doktora gitmek istemiyor.",
	"ustuste": "Aynı ayakkabıyı ÜST ÜSTE giydirirsen seviyesi artar. Üçte HUY DEĞİŞTİRİR. Yan yana giydirirsen ÇİFT olur, sert vurur.",
	"tepin": "[w3_jump] TEPİN! Bütün ayaklar aynı anda! Havadayken de kimse bana dokunamaz.",
	"surukle": "Ayakkabıları FAREYLE TUT, bacaktan bacağa taşı. Yürürken bile olur, gıdıklanırım ama olur.",
	"taban": "Tabanlık! Yan yana iki AYRI tabanlık aynı surata basarsa bir şeyler PATLAR. Dene, ben giyiyorum nasılsa.",
	"geri": "KIRMIZI YER basılacak yer! [w3_left] BASILI TUT, geri kaçalım. Ya da tam vaktinde TEPİN.",
	"kos": "[w3_right] BASILI TUT: koşarım, ayaklar da hızlanır. Nefesim biter, sonuçta ayakkabıyım.",
	"kutu": "KUTU! Kaçan kutu! İçinde benim numaram var! Yakala!",
	"suru": "SÜRÜ GELİYOR! İki yandan! Beni bağlayın! Yok, bağlamayın!",
	"izdiham": "İZDİHAM! Sokakta ayakkabı indirimi mi var?!",
	"dugum": "DÜĞÜM! Ayaklarımı birbirine bağlıyor. Geri geri basarsan çözülür. KOR'dan korkar, ip sonuçta.",
	"sakiz": "SAKIZ! Balonunu şişirirken DURMADAN VUR, ağzında patlasın! ÇAMUR'a bulanınca yapışamıyor.",
	"soltek": "SOL TEK. Şaka bitti. Bu kadar yolu tek ayak geldim. Bağcığını bağla. KOKU'dan kaçar, eski huyu.",
	"tut": "Bir ayağıma SAĞ TIKLA, havada tutayım. Basmadıkça BİRİKİR. Sonra [w3_jump] de, hepsi birden insin!",
	"iz": "Tabanlığım yere İZ bırakıyor! [w3_left] ile geri kaç, peşimizdekiler izin üstünde kalsın. Sonrası GÜM.",
	"hatira": "Boss'un cebinden HATIRA düştü. Birini al, yol boyunca bir kuralı bozar. Kural da neymiş.",
	"hirsiz": "HIRSIZ! Bağcıklarımı kaptı! Yakalarsan iki katını kusar!",
	"bomba": "Şu kırmızı tombul PATLIYOR. Kalabalığın ortasında vur, komşularını da götürsün.",
	"kapak": "Tencere kapağı takmış! Hafif vuruş sekiyor. BİRİKMİŞ basış ya da İZ açar onu.",
	"yanyana": "SOL TEK kuyruğa geçti! Ben baştan basarım, o sondan. Ortada buluşunca yer yarılıyor.",
	"caldi": "AYAKKABIMI ÇİĞNİYOR! Vur, geri tükürsün!",
	"oldu": "Tabanım yandı. Bağcıklar duruyor. Köye bir şey kur, tekrar çıkarız. Ben zaten oturamıyorum.",
	"kazandi": "Meğer küsmüş. Bir gün ters giymişler. Barıştık. Artık ÇİFTİZ. Yol dikleşti, bir daha?",
}
const SOUND := {"": "w4_ciplak", "terlik": "w4_terlik", "bot": "w4_bot", "topuklu": "w4_topuklu", "paten": "w4_paten", "cizme": "w4_cizme", "palet": "w4_palet", "isikli": "w4_isikli", "takunya": "w4_takunya", "natir": "w4_takunya", "buldozer": "w4_palet", "paratoner": "w4_isikli", "giyotin": "makas", "tost": "gol_isin", "pist": "w4_paten"}
const TYPE_NAME := {"shoe": "AYAKKABI", "sole": "TABANLIK", "talent": "TABAN HUYU", "fuse": "KAYNAŞMA", "relic": "HATIRA"}

var yol := W4Yol.new()
var _card := -1
var _drag := -1
var _held := false
var _house := 0
var _book := false
var _seen_x := 0.0
var _hot: Array[Dictionary] = []
## Kısa ömürlü çizimler: {kind, age, life, ...}
var _fx: Array[Dictionary] = []
var _corpses: Array[Dictionary] = []
var _flash: Array[float] = []
var _hurt := 0.0
var _mouth := 0.0
var _white := 0.0
var _banner := ""
var _banner_sub := ""
var _banner_age := 9.0
var _card_age := 0.0
var _news: Array[Dictionary] = []


func _ready() -> void:
	super()
	yol.happened.connect(_on_event)
	yol.restore()
	yol.store()
	if yol.best == 0:
		say(LINES.ilk)


func _cheats() -> Array[Array]:
	var ready := func(place: int) -> void:
		yol.start()
		yol.place = place
		yol.level = 6 + place * 9
		var wear: Array = [["terlik", 3, "kor"], ["terlik", 2, "camur"], ["topuklu", 3, "cereyan"], ["paten", 3, ""], ["cizme", 2, "koku"], ["isikli", 3, "kor"], ["bot", 3, "camur"], ["palet", 3, ""], ["takunya", 3, "koku"], ["isikli", 2, "cereyan"]]
		yol.legs.clear()
		for row: Array in wear.slice(0, 6 + place * 2):
			yol.legs.append({"id": row[0], "lv": mini(W4Yol.TOP, row[1] + place), "sole": row[2], "tied": 0.0})
		yol._enter()
		_seen_x = 0.0
	var boss := func(place: int) -> void:
		ready.call(place)
		yol._marks.assign(["kutu1", "durak1", "suru", "durak2", "kutu2", "izdiham"])
		yol.x = W4Yol.GOAL - 60.0
		_seen_x = yol.x
	return [["BOSS: DÜĞÜM", boss.bind(0)], ["BOSS: SAKIZ", boss.bind(1)], ["BOSS: SOL TEK", boss.bind(2)],
		["İZDİHAM (sürü)", func() -> void:
			ready.call(1)
			yol.rush = 14.0
			yol.rage = 1.0
			_on_event(&"rush", {"big": true})],
		["KAYNAŞMA KARTI", func() -> void:
			ready.call(2)
			yol._offer(1)],
		["YOL İNSANI", func() -> void:
			if yol.state != "yol":
				ready.call(0)
			yol._meet()],
		["TEPİN DOLSUN", func() -> void: yol.rage = 1.0],
		["+500 BAĞCIK", func() -> void: yol.laces += 500],
		["KÖYE DÖN", _home],
		["WORLD 5'E GEÇ", GameManager.open_chapter.bind(GameManager.CHAPTER_5)],
		["WORLD 3'E DÖN", GameManager.open_chapter.bind(GameManager.CHAPTER_3)],
		["AYAK TUT VE İZ", func() -> void:
			ready.call(0)
			# Zayıf ayaklar, sağlam sürü: düşman burnuna kadar gelsin ki iz işe yarasın.
			yol.legs.clear()
			for row: Array in [["terlik", 1, "kor"], ["bot", 1, "camur"], ["", 0, "koku"], ["topuklu", 1, "cereyan"], ["", 0, "kor"]]:
				yol.legs.append({"id": row[0], "lv": row[1], "sole": row[2], "tied": 0.0})
			for i in 8:
				yol.spawn("duba" if i % 3 == 0 else "corap", 1)
			for id: String in ["_tut", "_iz"]:
				yol.seen.erase(id)
			_once("tut", true)],
		["HATIRA SEÇ", func() -> void:
			ready.call(1)
			yol._pending.append(-1)
			yol.place = 0
			yol._offer_relics()],
		["HUYLU DÜŞMANLAR", func() -> void:
			ready.call(2)
			for i in 9:
				yol.spawn(W4Yol.ODD[i % 3], 1 if i < 6 else -1)],
		["SOL TEK YANIMDA", func() -> void:
			yol.houses["tek"] = 3
			yol.wins = maxi(1, yol.wins)
			ready.call(1)
			_once("yanyana", true)]]


func _voice() -> void:
	_mouth = 0.12
	audio.play("adim", randf_range(1.6, 2.2), 20, 8.0)


## Bir sözü yalnız bir kez söyler (kayıtta durur).
func _once(id: String, cut := false) -> void:
	if "_" + id in yol.seen:
		return
	if cut:
		hush()
	yol.seen.append("_" + id)
	var words: String = LINES[id]
	for action: String in ["w3_left", "w3_right", "w3_jump"]:
		words = words.replace("[%s]" % action, "[%s]" % W3Lines.key_name(action))
	say(words)


## Oyuncunun bir şeyi kendi eliyle yaptığını not eder; ipucu oku o zaman kaybolur.
func _know(id: String) -> void:
	if "_" + id not in yol.seen:
		yol.seen.append("_" + id)


## Dolu TEPİN önce gelir; değilse havadaki ayaklar basar.
func _space() -> void:
	if yol.stamp() or yol.release():
		_know("basti")


func _home() -> void:
	yol.state = "koy"
	_seen_x = 0.0
	hush()


# ---------------------------------------------------------------- akış

func _tick(delta: float) -> void:
	_hurt = maxf(0.0, _hurt - delta * 3.0)
	_mouth = maxf(0.0, _mouth - delta)
	_white = maxf(0.0, _white - delta * 2.5)
	_banner_age += delta
	_card_age += delta
	for i in _flash.size():
		_flash[i] = maxf(0.0, _flash[i] - delta * 5.0)
	for list: Array[Dictionary] in [_fx, _corpses, _news]:
		for i in range(list.size() - 1, -1, -1):
			list[i].age += delta
			if list[i].age > list[i].life:
				list.remove_at(i)
	var fight := yol.state in ["yol", "sec", "durak"]
	AudioManager.music.order = "tree" if not fight else "boss_2_0" if not yol.the_boss().is_empty() else ["run_0", "run_2", "run_4"][yol.place]
	if yol.state != "yol" or _book:
		return
	_flash.resize(yol.legs.size())
	yol.way = -1 if Input.is_action_pressed(&"w3_left") else 1
	yol.running = Input.is_action_pressed(&"w3_right") and yol.breath > 0.02
	# Ayakkabı tutarken yol ağırlaşır: dizmek acele işi değildir.
	for i in yol.speed:
		yol.tick(minf(delta, 0.05) * (0.25 if _held else 1.0))
	_seen_x = lerpf(_seen_x, yol.x, minf(1.0, delta * 12.0))
	_flash.resize(yol.legs.size())
	if yol.steps > 2:
		_once("yol")
	if yol.level >= 3:
		_once("ustuste")
	if yol.level >= 5:
		_once("surukle")
	if yol.level >= 4:
		_once("tut")
	if yol.house("tek") > 0:
		_once("yanyana")
	if yol.prints.size() >= 3 and yol.foes.filter(func(foe: Dictionary) -> bool: return foe.x > yol.x and yol.gap(foe) < 60.0).size() >= 3:
		_once("iz")
	for kind in W4Yol.ODD:
		if "_" + kind not in yol.seen and yol.foes.any(func(foe: Dictionary) -> bool: return foe.kind == kind and absf(foe.x - yol.x) < 260.0):
			_once(kind)
	if yol.level >= 7:
		_once("kos")
	if yol.rage >= 1.0:
		_once("tepin")
	if not yol.zones.is_empty():
		_once("geri")


func _show(title: String, sub := "") -> void:
	_banner = title
	_banner_sub = sub
	_banner_age = 0.0


func _on_event(event: StringName, detail: Dictionary) -> void:
	var hero := Vector2(HERO, GROUND)
	match event:
		&"walk":
			_seen_x = 0.0
			_held = false
			_fx.clear()
			_corpses.clear()
			var row := W4Yol.FOES[W4Yol.BOSSES[yol.place]]
			_show(W4Yol.PLACES[yol.place], "Yolun sonunda: %s   zayıfı %s, işlemeyeni %s" % [row.boss, W4Yol.SOLES[row.weak].name, W4Yol.SOLES[row.hard].name])
		&"step":
			if detail.leg < _flash.size():
				_flash[detail.leg] = 1.0
			var at := Vector2(_leg_x(detail.leg), GROUND + 3)
			if detail.id == "x":
				audio.play("ret", 1.4, 200, -6.0)
			else:
				audio.play(SOUND.get(detail.id, "adim"), randf_range(0.95, 1.1), 110, -5.0)
				_dust(at)
		&"hold":
			audio.play("w4_tut")
			_know("tuttu")
			pop(Vector2(_leg_x(detail.leg), GROUND - 48), "HAVADA", RetroUI.ACCENT_AMBER, 9)
		&"load":
			if detail.full:
				audio.play("w4_dolu", 1.0, 120)
				pop(Vector2(_leg_x(detail.leg), GROUND - 52), "DOLU!", RetroUI.ACCENT_AMBER, 11)
			else:
				audio.play("w4_tut", 1.0 + 0.2 * detail.load, 60, -4.0)
		&"slammed":
			audio.play("w4_bas", 1.25 - 0.09 * detail.load, 40)
			_flash[detail.leg] = 1.0
			jolt(2.0 + 1.6 * detail.load)
			_dust(Vector2(_leg_x(detail.leg), GROUND + 3), 8)
			_fx.append({"kind": "ring", "x": yol.leg_x(detail.leg), "reach": 30.0 + 22.0 * detail.load, "age": 0.0, "life": 0.35, "tint": RetroUI.ACCENT_AMBER})
			pop(Vector2(_leg_x(detail.leg), GROUND - 60), "x%.1f" % detail.boost, RetroUI.ACCENT_AMBER, 12 + 2 * int(detail.load))
		&"fuse":
			audio.play("w4_fitil", randf_range(0.9, 1.2), 70)
		&"track":
			var tint: Color = W4Yol.SOLES[detail.sole].tint
			audio.play("w4_iz", randf_range(0.9, 1.15), 50)
			jolt(3.0)
			_fx.append({"kind": "ring", "x": detail.x, "reach": 44.0, "age": 0.0, "life": 0.35, "tint": tint})
			burst(Vector2(_screen(detail.x), GROUND + 4), tint, 14, 210.0)
			if detail.hits > 0:
				_know("bastir")
			if detail.hits > 2:
				pop(Vector2(_screen(detail.x), GROUND - 70), "%d KİŞİ İZE BASTI" % detail.hits, tint, 11)
		&"lid":
			audio.play("w4_kapak", 1.0, 80)
			pop(Vector2(_screen(detail.x), GROUND - 56), "KAPAK AÇILDI", Color("c0c8dc"), 10)
		&"theft":
			audio.play("w4_calindi")
			if detail.amount > 0:
				pop(Vector2(_screen(detail.x), GROUND - 60), "-%d BAĞCIK" % detail.amount, RetroUI.ACCENT_RED, 13)
		&"robbed":
			if detail.amount > 0:
				pop(Vector2(clampf(_screen(detail.x), 60.0, 580.0), GROUND - 90), "KAÇIRDIN!", RetroUI.ACCENT_RED, 13)
		&"blast":
			audio.play("w4_sis", randf_range(0.9, 1.15), 60)
			jolt(4.0)
			_fx.append({"kind": "ring", "x": detail.x, "reach": 62.0, "age": 0.0, "life": 0.35, "tint": Color("ff8a4a")})
			burst(Vector2(_screen(detail.x), GROUND - 12), Color("ff8a4a"), 16, 230.0)
		&"partner":
			if detail.leg < _flash.size():
				_flash[detail.leg] = 0.8
			if detail.meet:
				audio.play("w4_bulus", 1.0, 200)
				_fx.append({"kind": "ring", "x": yol.leg_x(detail.leg), "reach": 60.0, "age": 0.0, "life": 0.3, "tint": Color("e08af0")})
			else:
				audio.play("w4_soltek", randf_range(0.95, 1.05), 140, -3.0)
		&"hit":
			var at := Vector2(_screen(detail.x), GROUND - 20 + detail.lane)
			var big: bool = detail.amount >= 18.0
			if _bits.size() < 90 or big:
				pop(at + Vector2(randf_range(-9, 9), -14), str(ceili(detail.amount)), RetroUI.ACCENT_AMBER if big else RetroUI.STICKER, 13 if big else 9)
			if _bits.size() < 160:
				burst(at, RetroUI.STICKER, 2, 90.0)
			audio.play("et_%d" % (randi() % 3), 1.0, 70, -5.0)
		&"dead":
			var row := W4Yol.FOES[detail.kind]
			if not row.has("boss"):
				_corpses.append({"row": row.row, "x": detail.x, "y": GROUND + detail.lane, "age": 0.0, "life": 0.6, "spin": randf_range(-9, 9), "push": randf_range(40, 170) * (1.0 if detail.x > yol.x - 60.0 else -1.0)})
			burst(Vector2(_screen(detail.x), GROUND - 14 + detail.lane), [Color("f0e8d8"), Color("8a5a34"), Color("b8b0c8")][yol.place], 7, 150.0)
			audio.play("ol", randf_range(0.9, 1.2), 60, -4.0)
		&"stomp":
			var ends: Array = [1, -1] if detail.both else [detail.side]
			for side: int in ends:
				_fx.append({"kind": "crack", "x": yol.front() if side > 0 else yol.tail(), "side": side, "reach": detail.reach, "age": 0.0, "life": 0.3, "big": detail.big})
			if detail.big:
				jolt(2.5)
		&"line":
			for side: int in ([1, -1] if detail.both else [detail.side]):
				_fx.append({"kind": "needle", "x": detail.x, "side": side, "reach": detail.reach, "age": 0.0, "life": 0.22, "tint": W4Yol.spec({"id": detail.id, "lv": 1}).tint})
		&"chain":
			var path: Array = detail.path
			_fx.append({"kind": "bolt", "path": path, "age": 0.0, "life": 0.2})
		&"drop":
			jolt(2.0)
			_fx.append({"kind": "ring", "x": detail.x, "reach": detail.reach, "age": 0.0, "life": 0.3, "tint": RetroUI.STICKER})
			audio.play("tas", randf_range(0.8, 1.1), 60)
		&"react":
			var row := W4Yol.REACTIONS[detail.key]
			var tint: Color = W4Yol.SOLES[str(detail.key).get_slice("+", 0)].tint
			_fx.append({"kind": "ring", "x": detail.x, "reach": 60.0, "age": 0.0, "life": 0.35, "tint": tint})
			burst(Vector2(_screen(detail.x), GROUND - 20), tint, 10, 170.0)
			if _bits.size() < 200:
				pop(Vector2(_screen(detail.x), GROUND - 62 - randf() * 24), row.name, tint, 11)
			audio.play("patla" if detail.key in ["kor+koku", "kor+cereyan"] else "zincir", randf_range(1.2, 1.6), 120, -8.0)
		&"pay":
			_fx.append({"kind": "coin", "x": detail.x, "age": 0.0, "life": 0.7})
			audio.play("para", 1.0, 60)
		&"heal":
			pop(hero + Vector2(0, -86), "+%d" % ceili(detail.amount), RetroUI.ACCENT_GREEN, 13)
		&"ouch":
			_hurt = 1.0
			jolt(3.5)
			audio.play("vur", 1.0, 90)
			pop(hero + Vector2(-10, -80), "-%d" % ceili(detail.amount), RetroUI.ACCENT_RED, 13)
		&"dodge":
			pop(hero + Vector2(0, -120), "ISKA!", RetroUI.ACCENT_GREEN, 13)
		&"rush":
			_show("İZDİHAM!" if detail.big else "SÜRÜ!", "iki yandan geliyorlar")
			_once("izdiham" if detail.big else "suru", true)
			audio.play("ofke")
			jolt(6.0)
		&"boss":
			var row := W4Yol.FOES[detail.kind]
			_show(row.boss, "zayıfı %s, işlemeyeni %s" % [W4Yol.SOLES[row.weak].name, W4Yol.SOLES[row.hard].name])
			_once(detail.kind, true)
			audio.play("boss_ciglik")
			jolt(8.0)
		&"form":
			_show(["", "KIZDI!", "ÇILDIRDI!"][detail.form])
			audio.play("ofke")
			_white = 0.6
			jolt(8.0)
		&"trick":
			var title: String = {"bagla": "BACAK BAĞLADI! Geri bas", "kirbac": "KIRBAÇ!", "cek": "ÇEKİYOR!", "balon": "BALON! Vur patlasın", "yapis": "YAPIŞTIN!", "cal": "", "dus": "TEPENE BAK!", "ayna": "", "suru": "", "dalga": "ADIMLARINI SAYIYOR!"}[detail.what]
			if title != "":
				pop(Vector2(440, 104), title, RetroUI.ACCENT_RED, 14)
			audio.play({"balon": "gol_buyu", "yapis": "bant", "bagla": "kapi"}.get(detail.what, "boss_laf"))
		&"mirror":
			pop(Vector2(440, 104), "SENİN %s'IN!" % W4Yol.spec({"id": detail.id, "lv": 1}).name, Color("e08af0"), 13)
			audio.play("kopya")
		&"slam":
			jolt(6.0)
			audio.play("patla" if detail.kind == "balon" else "gulle", 1.0, 60)
			_fx.append({"kind": "slam", "a": detail.a, "b": detail.b, "what": detail.kind, "age": 0.0, "life": 0.35})
		&"popped":
			pop(Vector2(_screen(detail.x), GROUND - 130), "AĞZINDA PATLADI!", Color("ff9ad4"), 16)
			burst(Vector2(_screen(detail.x) - 40, GROUND - 60), Color("ff9ad4"), 40, 260.0)
			audio.play("gol_koptu")
			_white = 0.5
			jolt(9.0)
		&"stolen":
			_once("caldi", true)
			audio.play("gol_ham")
			pop(Vector2(_leg_x(detail.leg), GROUND - 60), "ÇALDI!", RetroUI.ACCENT_RED, 14)
		&"returned":
			audio.play("gol_gurk")
			pop(hero + Vector2(-40, -90), "GERİ TÜKÜRDÜ", RetroUI.ACCENT_GREEN, 13)
		&"untied":
			audio.play("sok", 1.0, 80)
			pop(Vector2(_leg_x(detail.leg), GROUND - 40), "ÇÖZÜLDÜ", RetroUI.ACCENT_GREEN, 9)
		&"leap":
			audio.play("zipla")
			audio.play("boss_ses", 1.6)
		&"land":
			_white = 0.7
			jolt(12.0)
			audio.play("buyuk")
			audio.play("gulle")
			for i in yol.legs.size():
				_fx.append({"kind": "ring", "x": yol.leg_x(i), "reach": 40.0, "age": 0.0, "life": 0.35, "tint": RetroUI.ACCENT_AMBER})
				_dust(Vector2(_leg_x(i), GROUND + 3), 5)
			_fx.append({"kind": "ring", "x": yol.x - 40.0, "reach": 330.0, "age": 0.0, "life": 0.5, "tint": RetroUI.STICKER})
			pop(hero + Vector2(-50, -100), "TEPİN!", RetroUI.ACCENT_AMBER, 24)
		&"grew":
			audio.play("gol_buyu", 1.3)
			_once("bacak")
			pop(Vector2(_leg_x(detail.leg), GROUND - 56), "+1 BACAK", Color("e8a87c"), 13)
		&"offer":
			_card = -1
			_held = false
			_card_age = 0.0
			if not yol.offer.is_empty() and yol.offer[0].type == "relic":
				audio.play("w4_hatira")
				_once("hatira", true)
				return
			audio.play("basamak", 1.2)
			_once("kart", true)
			if yol.offer.any(func(card: Dictionary) -> bool: return card.type == "sole"):
				_once("taban")
		&"put":
			audio.play("yapis", 1.2)
			_card = -1
		&"evolved":
			_big_news(W4Yol.EVOLVED[detail.id].name, "HUY DEĞİŞTİ", W4Yol.EVOLVED[detail.id].text, W4Yol.picture(detail.id, 3))
		&"fused":
			_big_news(W4Yol.FUSED[detail.id].name, "KAYNAŞTI", W4Yol.FUSED[detail.id].text, W4Yol.picture(detail.id, 1))
		&"found":
			if detail.gift > 0 and yol.state != "koy":
				pop(Vector2(HERO - 110, GROUND - 112 - 12 * (yol.seen.size() % 3)), "DEFTERE YAZILDI  +%d BAĞCIK" % detail.gift, W4Yol.SOLES.cereyan.tint, 10)
			if str(detail.id).begins_with("react:"):
				var row := W4Yol.REACTIONS[str(detail.id).trim_prefix("react:")]
				_show("YENİ TEPKİME: " + str(row.name), row.text)
		&"meet":
			audio.play("kapi", 1.2)
		&"dealt":
			audio.play("karisim", 1.2)
		&"fallen":
			_show(str(W4Yol.FOES[detail.kind].boss) + " DEVRİLDİ")
			_white = 1.0
			jolt(14.0)
			burst(Vector2(500, GROUND - 50), RetroUI.ACCENT_AMBER, 60, 320.0)
			audio.play("karisim")
			_fx.append({"kind": "boss", "row": W4Yol.FOES[detail.kind].row, "age": 0.0, "life": 1.2, "x": yol.front() + 90.0})
		&"over":
			_held = false
			audio.play("karisim" if detail.won else "cokus")
			hush()
			say(LINES.kazandi if detail.won else LINES.oldu)


func _big_news(title: String, head: String, words: String, frame: int) -> void:
	_news.append({"title": title, "head": head, "words": words, "frame": frame, "age": 0.0, "life": 2.6})
	_white = 0.6
	audio.play("buyuk_surum")
	jolt(6.0)


func _dust(at: Vector2, count := 2) -> void:
	for i in count:
		if _bits.size() < 180:
			_bits.append({"at": at + Vector2(randf_range(-6, 6), 0), "vel": Vector2(randf_range(-40, 20), randf_range(-50, -10)), "text": "", "tint": [Color("d8d4e0"), Color("9a6a44"), Color("8a7ab0")][yol.place], "age": 0.0, "life": 0.3, "size": randi_range(1, 3)})


func _screen(world_x: float) -> float:
	return HERO + world_x - _seen_x


func _leg_x(at: int) -> float:
	return _screen(yol.leg_x(at))


# ---------------------------------------------------------------- girdi

func _leg_area(at: int) -> Rect2:
	return Rect2(_leg_x(at) - 11.0, GROUND - 34, 22, 62)


func _leg_under(at: Vector2) -> int:
	for i in yol.legs.size():
		if _leg_area(i).has_point(at):
			return i
	return -1


func _card_area(i: int) -> Rect2:
	var count := yol.offer.size()
	var wide := 122.0 if count < 5 else 116.0
	return Rect2(320.0 - (count * (wide + 6.0) - 6.0) * 0.5 + i * (wide + 6.0), 50, wide, 124)


func _pick(i: int) -> void:
	if i >= yol.offer.size():
		return
	var card := yol.offer[i]
	if _card == i or not W4Yol.aims(card):
		yol.take(card)
	else:
		_card = i
		audio.play("al")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if not event.pressed or event.echo:
			return
		if event.is_action_pressed(&"w3_jump"):
			if yol.state == "koy" and not _book:
				_go()
			else:
				_space()
		elif event.is_action_pressed(&"w3_act"):
			_faster()
		elif yol.state == "sec" and event.physical_keycode >= KEY_1 and event.physical_keycode <= KEY_5:
			_pick(event.physical_keycode - KEY_1)
		return
	if not event is InputEventMouseButton:
		return
	var at := view.get_local_mouse_position()
	if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed and yol.state == "yol":
		var leg := _leg_under(at)
		if leg >= 0 and not yol.hold(leg):
			audio.play("ret")
			if yol.held() >= W4Yol.HOLD:
				pop(Vector2(_leg_x(leg), GROUND - 48), "EN ÇOK %d AYAK" % W4Yol.HOLD, RetroUI.ACCENT_RED, 9)
	if event.button_index != MOUSE_BUTTON_LEFT:
		return
	var under := _leg_under(at) if yol.state in ["yol", "sec"] else -1
	if not event.pressed:
		if _held and under >= 0:
			yol.swap(_drag, under)
		_held = false
		return
	if yol.state == "sec" and _card >= 0 and under >= 0:
		if yol.fits(yol.offer[_card], under):
			yol.take(yol.offer[_card], under)
		else:
			audio.play("ret")
		return
	for i in range(_hot.size() - 1, -1, -1):
		if (_hot[i].area as Rect2).has_point(at):
			(_hot[i].act as Callable).call()
			return
	if under >= 0 and (yol.legs[under].id != "" or yol.legs[under].sole != ""):
		_drag = under
		_held = true
		audio.play("al", 1.2)


func _go() -> void:
	hush()
	audio.play("ileri")
	yol.start()


func _faster() -> void:
	yol.speed = yol.speed % 3 + 1
	audio.play("cit", 0.8 + 0.2 * yol.speed)


func _button(area: Rect2, words: String, tint: Color, act: Callable, size := 11) -> void:
	plate(area, words, tint, size)
	_hot.append({"area": area, "act": act})


# ---------------------------------------------------------------- çizim: dünya

func _draw_world() -> void:
	_hot.clear()
	view.draw_set_transform(shaken())
	if yol.state == "koy":
		_draw_land(0, 0.0)
		_draw_village()
		return
	_draw_land(yol.place, _seen_x)
	_draw_ground_marks()
	_draw_foes()
	_draw_creature(Vector2(HERO + yol.x - _seen_x, GROUND), yol.legs)
	_draw_shots()
	_draw_fx()
	draw_bits()
	if yol.state == "yol" or yol.state == "sec":
		_draw_leg_marks()
	if _white > 0.0:
		view.draw_rect(Rect2(-10, -10, 660, 380), Color(1, 0.97, 0.88, _white * 0.55))
	_draw_top()
	_draw_bottom()
	_draw_news()
	match yol.state:
		"sec":
			_draw_cards()
		"durak":
			_draw_traveler()
		"son":
			_draw_over()
	if yol.state == "yol":
		# Boss sağda durur: baloncuk onun önünü kapatmasın diye sola geçer.
		bubble(Vector2(HERO + 30, 142) if yol.the_boss().is_empty() else Vector2(8, 138), 230.0)
	elif yol.state == "sec" and _news.is_empty():
		bubble(Vector2(16, 330), 420.0)
	elif yol.state == "son":
		bubble(Vector2(60, 306), 340.0)
	_draw_held()


func _layer(name: String, y: float, scroll: float) -> void:
	var page := W3Art.texture(name)
	var wide := page.get_width() * W3Art.PX
	var at := -fposmod(scroll, wide)
	while at < 650.0:
		view.draw_texture_rect(page, Rect2(at, y, wide, page.get_height() * W3Art.PX), false)
		at += wide


func _draw_land(place: int, scroll: float) -> void:
	var sky := W3Art.texture("w4_gok_%d" % place)
	view.draw_texture_rect(sky, Rect2(-10, -4, 660, 276), false)
	_layer("w4_uzak_%d" % place, GROUND - 178, scroll * 0.18)
	_layer("w4_yakin_%d" % place, GROUND - 176, scroll * 0.45)
	_layer("w4_yer_%d" % place, GROUND - 3, scroll)


func _draw_ground_marks() -> void:
	for pool in yol.pools:
		var fade := clampf(pool.life * 2.0, 0.0, 1.0)
		var tint: Color = {"cizme": Color("3a9fe8"), "tost": Color("fff080"), "pist": Color("c8f4ff"), "bataklik": Color("8aa83a")}.get(pool.id, Color("3a9fe8"))
		var mid := Vector2(_screen(pool.x), GROUND + 10)
		view.draw_set_transform(mid, 0.0, Vector2(1.0, 0.2))
		view.draw_circle(Vector2.ZERO, pool.reach + 3.0, Color(RetroUI.INK_BLACK, 0.5 * fade))
		view.draw_circle(Vector2.ZERO, pool.reach, Color(tint, 0.75 * fade))
		view.draw_circle(Vector2(-pool.reach * 0.2, -8), pool.reach * (0.45 + 0.1 * sin(clock * 6.0)), Color(tint.lightened(0.45), 0.6 * fade))
		view.draw_set_transform(Vector2.ZERO)
		if pool.id == "pist":
			for i in 5:
				W3Art.stamp(view, "w4_sey", 8, mid + Vector2((i - 2) * pool.reach * 0.4, -10), W3Art.PX, Color(1, 1, 1, fade))
		elif pool.id == "tost" and int(clock * 14.0) % 2 == 0:
			_bolt(mid + Vector2(randf_range(-1, 1) * pool.reach, 0), mid + Vector2(randf_range(-1, 1) * pool.reach, -26))
	for mark in yol.prints:
		var at := Vector2(_screen(mark.x), GROUND + 9)
		if at.x < -20.0 or at.x > 660.0:
			continue
		var lit: bool = mark.lit >= 0.0
		var fade := clampf((18.0 - mark.age) * 0.5, 0.0, 1.0)
		var tint: Color = W4Yol.SOLES[mark.sole].tint
		if lit:
			tint = Color.WHITE if int(clock * 24.0) % 2 == 0 else RetroUI.ACCENT_RED
			view.draw_circle(at + Vector2(randf_range(-3, 3), -8 - randf() * 5), 2.0, RetroUI.ACCENT_AMBER)
		# Ayak izi: taban ve dört parmak.
		view.draw_set_transform(at, 0.0, Vector2(1.35, 0.62))
		view.draw_circle(Vector2.ZERO, 10.0 if lit else 8.0, Color(RetroUI.INK_BLACK, 0.55 * fade))
		view.draw_circle(Vector2(-1, 0), 6.0, Color(tint.lightened(0.15), fade))
		for i in 4:
			view.draw_circle(Vector2(9.0 - absf(i - 1.5), -7.5 + i * 5.0), 2.2, Color(tint, 0.9 * fade))
		view.draw_set_transform(Vector2.ZERO)
	for spot in yol.zones:
		var part: float = 1.0 - spot.wait / spot.max
		var area := Rect2(_screen(spot.a), GROUND - 2, spot.b - spot.a, 26)
		view.draw_rect(area, Color(RetroUI.ACCENT_RED, 0.25 + 0.2 * part))
		view.draw_rect(Rect2(area.get_center().x - area.size.x * part * 0.5, area.position.y, area.size.x * part, area.size.y), Color(RetroUI.ACCENT_RED, 0.55))
		view.draw_rect(area, RetroUI.STICKER if spot.wait < 0.3 else RetroUI.ACCENT_RED, false, 2.0)
		if spot.kind == "tek":
			# Gökten inen dev tek: gölge büyür, ayakkabı yaklaşır.
			var y := lerpf(-60.0, GROUND + 16.0, pow(part, 3.0))
			W3Art.stamp(view, "w4_ayakkabi", W4Yol.ORDER.size() * 0 + int(spot.a) % 8, Vector2(area.get_center().x, y - 26), W3Art.PX * 2.0)
	var goal := _screen(W4Yol.GOAL + 40.0)
	if goal < 700.0:
		W3Art.stamp(view, "w4_sey", 7, Vector2(goal, GROUND - 14))


func _draw_foes() -> void:
	for body in _corpses:
		var t: float = body.age
		var at := Vector2(_screen(body.x) + body.push * t, body.y - 18.0 - 190.0 * t + 420.0 * t * t)
		view.draw_set_transform(at, body.spin * t)
		W3Art.stamp(view, "w4_dusman", body.row * 4 + 3, Vector2.ZERO, W3Art.PX, Color(1, 1, 1, clampf((body.life - t) * 4.0, 0.0, 1.0)))
		view.draw_set_transform(Vector2.ZERO)
	var line := yol.foes.duplicate()
	line.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.lane < b.lane)
	for foe: Dictionary in line:
		if foe.boss:
			_draw_boss(foe)
			continue
		var at := _screen(foe.x)
		if at < -40.0 or at > 690.0:
			continue
		var row := W4Yol.FOES[foe.kind]
		var fly: bool = row.has("fly")
		var foot := Vector2(at, GROUND + foe.lane + 3.0)
		view.draw_set_transform(foot, 0.0, Vector2(1.0, 0.3))
		view.draw_circle(Vector2.ZERO, 11.0, Color(0, 0, 0, 0.28))
		view.draw_set_transform(Vector2.ZERO)
		if fly:
			foot.y -= 62.0 + 7.0 * sin(foe.age * 5.0) + foe.seat * 0.8 - (24.0 if foe.act > 0.0 else 0.0)
		elif foe.kind == "kurbaga":
			foot.y -= 10.0 * absf(sin(foe.age * 5.0))
		var tint := Color.WHITE
		if foe.hurt > 0.0:
			tint = Color(3, 3, 3)
		elif foe.weak:
			tint = Color("e08a5a")
		elif foe.burn > 0.0:
			tint = Color("ffb080")
		elif foe.smell > 0:
			tint = Color("c0f080")
		elif foe.wet > 0.0:
			tint = Color("b8a088")
		var tilt := 0.18 * sin(clock * 22.0) if foe.stun > 0.0 else 0.0
		var lean := -6.0 if foe.act > 0.0 else 0.0
		var left: bool = (foe.x > yol.x - 60.0) != (foe.flee > 0.0)
		var frame: int = row.row * 4 + (3 if foe.act > 0.0 else int(foe.age * 8.0) % 3)
		stamp("w4_dusman", frame, foot + Vector2(lean if left else -lean, 0), 1.0, not left, tint, tilt)
		if foe.stun > 0.0:
			for i in 2:
				view.draw_circle(foot + Vector2(cos(clock * 7.0 + i * PI) * 9.0, -36.0 + sin(clock * 7.0 + i * PI) * 3.0), 1.8, RetroUI.ACCENT_AMBER)
		if foe.lid > 0:
			bar(Rect2(foot.x - 12, foot.y - 47, 24, 3), foe.lid / 9.0, Color("c0c8dc"))
		if foe.kind in ["duba", "camur", "dolap", "kutu", "hirsiz", "kapak"] and foe.hp < foe.max:
			bar(Rect2(foot.x - 12, foot.y - 42, 24, 3), foe.hp / foe.max, RetroUI.ACCENT_RED)


func _draw_boss(foe: Dictionary) -> void:
	var row := W4Yol.FOES[foe.kind]
	var foot := Vector2(_screen(foe.x) + 14.0 - foe.act * 26.0, GROUND + 10)
	var frame: int = row.row * 4 + (1 if foe.bubble > 0.0 else 2 if foe.act > 0.0 else 3 if foe.form > 0 else int(foe.age * 1.5) % 2 * (0 if foe.kind == "sakiz" else 1))
	view.draw_set_transform(foot, 0.0, Vector2(1.0, 0.2))
	view.draw_circle(Vector2.ZERO, 58.0, Color(0, 0, 0, 0.35))
	view.draw_set_transform(Vector2.ZERO)
	var tint := Color(1.8, 1.7, 1.7) if foe.hurt > 0.0 and int(clock * 30.0) % 2 == 0 else Color("ffc8a8") if foe.burn > 0.0 else Color.WHITE
	stamp("w4_boss", frame, foot + Vector2(0, 2.0 * sin(clock * 5.0)), 1.0, false, tint, 0.05 * sin(clock * (18.0 if foe.stun > 0.0 else 2.5)))
	if foe.bubble > 0.0:
		var size: float = 14.0 + 44.0 * (1.0 - foe.bubble_age / 3.2)
		var mid := foot + Vector2(-52.0 - size * 0.5, -50.0)
		view.draw_circle(mid, size + 2.0, RetroUI.INK_BLACK)
		view.draw_circle(mid, size, Color("ff9ad4"))
		view.draw_circle(mid + Vector2(-size, -size) * 0.35, size * 0.2, Color("ffe8f8"))
		bar(Rect2(mid.x - 26, mid.y - size - 12, 52, 5), foe.bubble / (foe.max * 0.055), Color("ff9ad4"))
	if not foe.stolen.is_empty():
		W3Art.stamp(view, "w4_ayakkabi", W4Yol.picture(foe.stolen.id, foe.stolen.lv), foot + Vector2(-8, -42 + 3.0 * sin(clock * 16.0)), W3Art.PX)


## Kırkayak: kuyruktan başa dizilir. mid kafanın yere düşen noktasıdır.
func _draw_creature(mid: Vector2, legs: Array[Dictionary], zoom_beat := true) -> void:
	var count := legs.size()
	var lift := sin(clampf(1.0 - yol.air / 0.6, 0.0, 1.0) * PI) * 62.0 if yol.air > 0.0 and zoom_beat else 0.0
	var red := Color(1, 1.0 - _hurt * 0.55, 1.0 - _hurt * 0.55) if zoom_beat else Color.WHITE
	var hip := func(i: int) -> Vector2:
		return Vector2(mid.x - 4.0 - i * W4Yol.PITCH, mid.y - 40.0 - lift + 2.5 * sin(clock * 7.0 - i * 0.8))
	view.draw_set_transform(Vector2(mid.x - count * 11.0 + 6.0, mid.y + 4.0), 0.0, Vector2(1.0, 0.07))
	view.draw_circle(Vector2.ZERO, count * 11.0 + 30.0, Color(0, 0, 0, 0.35))
	view.draw_set_transform(Vector2.ZERO)
	for i in range(count - 1, -1, -1):
		var leg := legs[i]
		var up := 0.0
		if zoom_beat and yol.state == "yol":
			var turn := posmod((i - yol.cursor) * yol.way, count)
			if turn == 1 or count == 1:
				up = sin(yol.beat * PI) * 11.0
		elif not zoom_beat:
			up = maxf(0.0, sin(clock * 5.0 - i * 1.3)) * 5.0
		var full := int(leg.get("load", 0))
		if leg.get("up", false):
			up = 13.0 + 2.0 * full + randf_range(-0.7, 0.7) * full
		if lift > 0.0:
			up = 7.0
		var flash: float = _flash[i] if zoom_beat and i < _flash.size() else 0.0
		var foot := Vector2(mid.x - 4.0 - i * W4Yol.PITCH + (4.0 if up > 1.0 else 0.0), mid.y + 6.0 - up - lift)
		var skin := Color(0.6, 0.6, 0.75) if leg.tied > 0.0 else red
		W3Art.stamp(view, "w4_bacak", 1 if up > 2.0 else 0, Vector2(foot.x - 3.0, foot.y - 20.0), W3Art.PX, skin)
		if not (_held and _drag == i and zoom_beat):
			_shoe(foot, leg, 1.0 + flash * 0.22 + full * 0.09, Color(1.0 + flash + full * 0.18, 1.0 + flash + full * 0.1, 1.0 + flash) * skin)
			if full > 0:
				view.draw_set_transform(Vector2(foot.x, mid.y + 7.0), 0.0, Vector2(1.0, 0.3))
				view.draw_arc(Vector2.ZERO, 9.0 + 3.0 * full + 2.0 * sin(clock * 14.0), 0.0, TAU, 20, Color(RetroUI.ACCENT_AMBER, 0.9), 2.5)
				view.draw_set_transform(Vector2.ZERO)
		if leg.tied > 0.0:
			W3Art.stamp(view, "w4_sey", 6, foot + Vector2(0, -12), W3Art.PX * 0.9)
	var last: Vector2 = hip.call(count - 1)
	W3Art.stamp(view, "w4_sok", 2, last + Vector2(-15, 1), W3Art.PX, red)
	if yol.house("tek") > 0:
		# Barışan SOL TEK kuyruğu sırtlar, geri geri bakar.
		stamp("w4_boss", 10 if lift > 0.0 else 8, Vector2(last.x - 26.0, mid.y + 8.0 - lift + 1.5 * sin(clock * 9.0)), 0.56, false, red)
	for i in range(count - 1, -1, -1):
		W3Art.stamp(view, "w4_sok", 1 if i % 4 == 2 else 0, hip.call(i), W3Art.PX, red)
	var face := 4 if lift > 0.0 else 3 if _hurt > 0.45 and zoom_beat else 2 if _mouth > 0.05 else 1 if fposmod(clock, 3.4) < 0.12 else 0
	stamp("w4_tek", face, Vector2(mid.x + 4.0, mid.y - 20.0 - lift + 2.0 * sin(clock * 7.0)), 1.0, yol.way < 0 and zoom_beat, red, -0.08 if lift > 0.0 else 0.03 * sin(clock * 3.5))


func _shoe(foot: Vector2, leg: Dictionary, zoom := 1.0, tint := Color.WHITE) -> void:
	if leg.sole != "":
		var glow: Color = W4Yol.SOLES[leg.sole].tint
		view.draw_rect(Rect2(foot.x - 11, foot.y - 1, 23, 4), RetroUI.INK_BLACK)
		view.draw_rect(Rect2(foot.x - 10, foot.y, 21, 2), glow)
	stamp("w4_ayakkabi", W4Yol.picture(leg.id, leg.lv), foot, zoom, false, tint)


## Bacağın altındaki seviye, tabanlık ve ÇİFT bağı.
func _draw_leg_marks() -> void:
	var over := _leg_under(mouse)
	var card := yol.offer[_card] if yol.state == "sec" and _card >= 0 and _card < yol.offer.size() else {}
	var best := yol.best_leg(card) if not card.is_empty() else -1
	for i in yol.legs.size():
		var leg := yol.legs[i]
		var at := Vector2(_leg_x(i), GROUND + 16)
		if i > 0 and leg.id != "" and yol.legs[i - 1].id == leg.id:
			view.draw_line(at + Vector2(3, -4), at + Vector2(W4Yol.PITCH - 3, -4), RetroUI.INK_BLACK, 4.0)
			view.draw_line(at + Vector2(3, -4), at + Vector2(W4Yol.PITCH - 3, -4), RetroUI.ACCENT_AMBER, 2.0)
		if leg.id != "":
			view.draw_circle(at, 6.0, RetroUI.INK_BLACK)
			view.draw_circle(at, 5.0, RetroUI.ACCENT_AMBER if int(leg.lv) >= W4Yol.EVO or W4Yol.FUSED.has(leg.id) else RetroUI.STICKER)
			text(at + Vector2(0, 3), str(int(leg.lv)), RetroUI.INK_BLACK, 8, true, 0)
		if leg.sole != "":
			W3Art.stamp(view, "w4_taban", W4Yol.SOLE_ORDER.find(leg.sole), at + Vector2(0, 11), W3Art.PX * 0.66)
		if leg.get("up", false):
			var most := 5 if "yayli" in yol.relics else 3
			for k in most:
				var cell := Rect2(at.x - most * 2.5 + k * 5.0, GROUND - 58, 4, 5)
				view.draw_rect(cell.grow(1.0), RetroUI.INK_BLACK)
				view.draw_rect(cell, RetroUI.ACCENT_AMBER if k < int(leg.load) else RetroUI.CHIP)
		if not card.is_empty():
			var fits := yol.fits(card, i)
			var hot := i == over or (over < 0 and i == best)
			var area := _leg_area(i).grow(-1.0)
			view.draw_rect(area, Color(RetroUI.ACCENT_GREEN if fits else RetroUI.ACCENT_RED, 0.95 if hot else 0.35), false, 2.0)
			if i == best:
				var hop := 3.0 * sin(clock * 9.0)
				var tip := Vector2(at.x, GROUND - 40 + hop)
				view.draw_colored_polygon(PackedVector2Array([tip + Vector2(-8, -11), tip + Vector2(8, -11), tip + Vector2(0, 1)]), RetroUI.INK_BLACK)
				view.draw_colored_polygon(PackedVector2Array([tip + Vector2(-5, -9), tip + Vector2(5, -9), tip + Vector2(0, -2)]), RetroUI.ACCENT_AMBER)
	if over >= 0 and not _held and card.is_empty():
		_leg_tip(over)
	elif yol.state == "yol" and "_tut" in yol.seen and "_tuttu" not in yol.seen:
		_hint(Vector2(_leg_x(yol.legs.size() / 2), GROUND - 46), "SAĞ TIKLA")
	elif yol.held() > 0 and "_basti" not in yol.seen and yol.legs.any(func(leg: Dictionary) -> bool: return leg.get("load", 0) >= 2):
		_hint(Vector2(_leg_x(yol.legs.size() / 2), GROUND - 66), "[%s] BAS!" % W3Lines.key_name("w3_jump"))
	elif "_iz" in yol.seen and "_bastir" not in yol.seen and yol.prints.size() >= 3 and yol.foes.filter(func(foe: Dictionary) -> bool: return foe.x > yol.x and yol.gap(foe) < 45.0).size() >= 3:
		_hint(Vector2(_screen(yol.prints[-1].x), GROUND - 46), "[%s] GERİ KAÇ" % W3Lines.key_name("w3_left"))


## Yer gösteren, zıplayan ok: oyuncu işi bir kez yapınca bir daha çıkmaz.
func _hint(tip: Vector2, words: String) -> void:
	tip.y += 3.0 * sin(clock * 9.0)
	view.draw_colored_polygon(PackedVector2Array([tip + Vector2(-9, -12), tip + Vector2(9, -12), tip + Vector2(0, 2)]), RetroUI.INK_BLACK)
	view.draw_colored_polygon(PackedVector2Array([tip + Vector2(-6, -10), tip + Vector2(6, -10), tip + Vector2(0, -1)]), RetroUI.ACCENT_AMBER)
	text(tip + Vector2(0, -16), words, RetroUI.ACCENT_AMBER, 11, true, 4)


func _leg_tip(at: int) -> void:
	var leg := yol.legs[at]
	var row := W4Yol.spec(leg)
	var area := Rect2(clampf(_leg_x(at) - 84.0, 4.0, 468.0), GROUND - 100, 168, 50)
	view.draw_rect(area.grow(2.0), RetroUI.INK_BLACK)
	view.draw_rect(area, RetroUI.STICKER)
	view.draw_rect(Rect2(area.position, Vector2(area.size.x, 15)), (row.tint as Color).darkened(0.25))
	text(area.position + Vector2(6, 11), "%s%s%s" % [row.name, "  Sv.%d" % leg.lv if leg.lv > 0 else "", "  ÇİFT" if yol.paired(at) else ""], RetroUI.STICKER, 9)
	body(area.position + Vector2(6, 26), row.text, 156, RetroUI.TEXT_DARK, 9, 2)
	if leg.sole != "":
		text(area.position + Vector2(6, 46), "%s: %s" % [W4Yol.SOLES[leg.sole].name, W4Yol.SOLES[leg.sole].text], RetroUI.PEN_BLUE, 8, false, 0)
	elif leg.id != "" and not W4Yol.FUSED.has(leg.id) and leg.lv < W4Yol.EVO:
		text(area.position + Vector2(6, 46), "Sv.%d olunca huy değiştirir" % W4Yol.EVO, RetroUI.PEN_GOLD, 8, false, 0)


func _draw_held() -> void:
	if _held and _drag < yol.legs.size():
		_shoe(mouse + Vector2(0, 12), yol.legs[_drag], 1.25)
	elif yol.state == "sec" and _card >= 0 and _card < yol.offer.size() and mouse.y > _card_area(0).end.y:
		var card := yol.offer[_card]
		if card.type == "shoe":
			stamp("w4_ayakkabi", W4Yol.picture(card.id, card.lv), mouse + Vector2(16, 26), 1.0)
		else:
			W3Art.stamp(view, "w4_taban", W4Yol.SOLE_ORDER.find(card.id), mouse + Vector2(18, 16))


func _draw_shots() -> void:
	for shot in yol.shots:
		var at := _screen(shot.x)
		match shot.form:
			"throw":
				var arc := sin(minf(1.0, shot.age / maxf(0.01, shot.span)) * PI) * 34.0
				view.draw_set_transform(Vector2(at, GROUND - 16 - arc), clock * 22.0)
				W3Art.stamp(view, "w4_ayakkabi", W4Yol.picture("terlik", shot.lv), Vector2.ZERO, W3Art.PX)
				view.draw_set_transform(Vector2.ZERO)
			"disc":
				var big: bool = shot.stay > 0.0
				for i in 3:
					view.draw_arc(Vector2(at, GROUND - 8), 15.0 + i * 4.0 + (5.0 if big else 0.0), clock * 24.0 + i * 2.0, clock * 24.0 + i * 2.0 + 1.6, 8, Color(1, 1, 1, 0.7 - 0.2 * i), 2.0)
				view.draw_set_transform(Vector2(at, GROUND - 8), clock * 26.0)
				W3Art.stamp(view, "w4_ayakkabi", W4Yol.picture(shot.id, shot.lv), Vector2.ZERO, W3Art.PX * (1.35 if big else 1.0))
				view.draw_set_transform(Vector2.ZERO)
			"push":
				var tall := 1.0 + 0.7 * float(int(shot.lv) >= 3 or shot.id == "buldozer")
				var frame := 1 if shot.id != "buldozer" else 9
				stamp("w4_sey", frame, Vector2(at, GROUND + 10), 1.2 * tall, shot.side < 0, Color(1, 1, 1, clampf((0.62 - shot.age) * 6.0, 0.0, 1.0)))
			"drop":
				if shot.age > 0.0:
					var part := minf(1.0, shot.age / 0.38)
					view.draw_set_transform(Vector2(at, GROUND + 8), 0.0, Vector2(1.0, 0.25))
					view.draw_circle(Vector2.ZERO, shot.reach * part, Color(0, 0, 0, 0.35))
					view.draw_set_transform(Vector2.ZERO)
					stamp("w4_ayakkabi", W4Yol.picture(shot.id, shot.lv), Vector2(at, lerpf(-20.0, GROUND + 6, part * part)), 1.4)


func _bolt(from: Vector2, to: Vector2) -> void:
	var points := PackedVector2Array([from])
	for i in range(1, 5):
		points.append(from.lerp(to, i / 5.0) + Vector2(randf_range(-7, 7), randf_range(-9, 9)))
	points.append(to)
	view.draw_polyline(points, Color("6a5ae0"), 5.0)
	view.draw_polyline(points, Color("fff8c0"), 2.0)


func _draw_fx() -> void:
	for fx in _fx:
		var t: float = fx.age / fx.life
		var fade := 1.0 - t
		match fx.kind:
			"crack":
				var at := _screen(fx.x)
				var count := 3 if not fx.big else 8
				for i in count:
					var far: float = fx.reach * (i + 1.0) / count
					if far / fx.reach < t * 1.6 + 0.2:
						var tall := (16.0 if fx.big else 10.0) * fade
						var mid := Vector2(at + fx.side * far, GROUND + 8)
						view.draw_colored_polygon(PackedVector2Array([mid + Vector2(-6, 2), mid + Vector2(0, -tall - 2.0), mid + Vector2(6, 2)]), RetroUI.INK_BLACK)
						view.draw_colored_polygon(PackedVector2Array([mid + Vector2(-4, 1), mid + Vector2(0, -tall), mid + Vector2(4, 1)]), Color("e8c890"))
			"needle":
				var at := _screen(fx.x)
				var tip: float = at + fx.side * fx.reach * minf(1.0, t * 2.4)
				view.draw_line(Vector2(at, GROUND - 14), Vector2(tip, GROUND - 14), Color(fx.tint, fade * 0.8), 5.0 * fade + 1.0)
				view.draw_line(Vector2(at, GROUND - 14), Vector2(tip, GROUND - 14), Color(1, 1, 1, fade), 2.0)
				stamp("w4_sey", 0, Vector2(tip, GROUND + 2), 1.0, fx.side < 0, Color(1, 1, 1, fade))
			"bolt":
				var path: Array = fx.path
				for i in path.size() - 1:
					_bolt(Vector2(_screen(path[i]), GROUND - (8.0 if i == 0 else 20.0)), Vector2(_screen(path[i + 1]), GROUND - 20))
			"ring":
				view.draw_set_transform(Vector2(_screen(fx.x), GROUND + 6), 0.0, Vector2(1.0, 0.28))
				view.draw_arc(Vector2.ZERO, maxf(1.0, fx.reach * sqrt(t)), 0.0, TAU, 32, Color(fx.tint, fade), 6.0 * fade + 1.0)
				view.draw_set_transform(Vector2.ZERO)
			"coin":
				var from := Vector2(_screen(fx.x), GROUND - 16)
				var at := from.lerp(Vector2(560, 12), t * t) + Vector2(0, -50.0 * sin(t * PI))
				W3Art.stamp(view, "w4_sey", 3, at, W3Art.PX * 0.8)
			"slam":
				var area := Rect2(_screen(fx.a), GROUND - 60.0 * fade, fx.b - fx.a, 60.0 * fade + 20.0)
				view.draw_rect(area, Color(Color("ff9ad4") if fx.what in ["balon", "sakiz"] else Color("c84ad0") if fx.what in ["ayna", "tek"] else Color("f4e4b8"), fade * 0.8))
			"boss":
				stamp("w4_boss", fx.row * 4 + 2, Vector2(_screen(fx.x) + t * 60.0, GROUND + 10 + 60.0 * t * t), 1.0, false, Color(1, 1, 1, fade), t * 1.4)


# ---------------------------------------------------------------- çizim: göstergeler

func _draw_top() -> void:
	view.draw_rect(Rect2(0, 0, 640, 22), RetroUI.HEADER_DARK)
	bar(Rect2(8, 6, 118, 10), yol.hp / yol.most_hp, RetroUI.ACCENT_RED)
	text(Vector2(67, 15), "%d/%d" % [maxi(0, ceili(yol.hp)), int(yol.most_hp)], RetroUI.TEXT_LIGHT, 9, true)
	text(Vector2(136, 15), "Sv.%d" % (yol.level + 1), RetroUI.ACCENT_AMBER, 10)
	# Yol çizgisi: kutu, yol insanı, sürü ve Boss nerede bellidir.
	var road := Rect2(196, 9, 250, 5)
	bar(road, yol.share(), RetroUI.ACCENT_GREEN)
	for mark: Array in [["w4_sey", 4, 0.16], ["w4_yolcu", 1, 0.32], ["w4_dusman", yol.place * 12, 0.5], ["w4_yolcu", 0, 0.66], ["w4_sey", 4, 0.76], ["w4_dusman", yol.place * 12, 0.86], ["w4_boss", yol.place * 4, 1.0]]:
		var gone: bool = yol.share() >= mark[2]
		var size := 0.1 if mark[0] == "w4_boss" else 0.17 if mark[0] == "w4_yolcu" else 0.27
		W3Art.stamp(view, mark[0], mark[1], Vector2(road.position.x + road.size.x * mark[2], 11), size, Color(1, 1, 1, 0.35 if gone else 1.0))
	view.draw_circle(Vector2(road.position.x + road.size.x * yol.share(), 11), 4.0, RetroUI.INK_BLACK)
	view.draw_circle(Vector2(road.position.x + road.size.x * yol.share(), 11), 3.0, RetroUI.ACCENT_AMBER)
	W3Art.stamp(view, "w4_sey", 3, Vector2(474, 11), 0.42)
	text(Vector2(484, 15), str(yol.laces), W4Yol.SOLES.cereyan.tint, 10)
	_button(Rect2(566, 3, 68, 16), "[%s] HIZ x%d" % [W3Lines.key_name("w3_act"), yol.speed], RetroUI.CHIP, _faster, 8)
	bar(Rect2(0, 23, 640, 4), yol.xp / yol.need(), RetroUI.SHIELD_BLUE)
	for i in yol.relics.size():
		var spot := Vector2(16 + i * 22, 40)
		view.draw_circle(spot, 10.0, Color(RetroUI.INK_BLACK, 0.6))
		W3Art.stamp(view, "w4_hatira", W4Yol.RELIC_ORDER.find(yol.relics[i]), spot, W3Art.PX * 0.75)
		if Rect2(spot - Vector2(10, 10), Vector2(20, 20)).has_point(mouse):
			var row := W4Yol.RELICS[yol.relics[i]]
			text(Vector2(8, 62), "%s: %s" % [row.name, row.text], RetroUI.STICKER, 9)
	var boss := yol.the_boss()
	if not boss.is_empty() and yol.state == "yol":
		var row := W4Yol.FOES[boss.kind]
		text(Vector2(320, 43), row.boss, RetroUI.ACCENT_RED, 14, true, 5)
		bar(Rect2(170, 48, 300, 8), boss.hp / boss.max, RetroUI.ACCENT_RED)
		W3Art.stamp(view, "w4_taban", W4Yol.SOLE_ORDER.find(row.weak), Vector2(484, 52), W3Art.PX * 0.8)
		text(Vector2(494, 56), "x1.6", RetroUI.ACCENT_GREEN, 8)
		W3Art.stamp(view, "w4_taban", W4Yol.SOLE_ORDER.find(row.hard), Vector2(530, 52), W3Art.PX * 0.8, Color(0.5, 0.5, 0.5))
		text(Vector2(540, 56), "x0.5", RetroUI.ACCENT_RED, 8)


func _draw_bottom() -> void:
	if yol.state != "yol":
		return
	var full := yol.rage >= 1.0
	var area := Rect2(240, 318, 160, 16)
	if full:
		area = area.grow(2.0 + 1.5 * sin(clock * 12.0))
	bar(area, yol.rage, RetroUI.ACCENT_AMBER if full else Color("c87a2a"))
	var boost := 0.0
	for leg in yol.legs:
		if leg.get("up", false) and int(leg.load) > 0:
			boost = maxf(boost, W4Yol.charge(leg))
	var words := "[%s] TEPİN!" % W3Lines.key_name("w3_jump") if full else "[%s] BAS x%.1f" % [W3Lines.key_name("w3_jump"), boost] if boost > 0.0 else "TEPİN"
	text(Vector2(320, 330), words, RetroUI.STICKER if full or boost > 0.0 else RetroUI.TEXT_DIM, 12 if full or boost > 0.0 else 10, true)
	if "_tuttu" in yol.seen:
		text(Vector2(320, 354), "SAĞ TIK: ayağı tut", RetroUI.TEXT_DIM, 8, true)
	bar(Rect2(260, 340, 120, 4), yol.breath, RetroUI.SHIELD_BLUE)
	text(Vector2(120, 340), "[%s] GERİ" % W3Lines.key_name("w3_left"), RetroUI.TEXT_LIGHT if yol.way > 0 else RetroUI.ACCENT_AMBER, 10, true)
	text(Vector2(520, 340), "[%s] KOŞ" % W3Lines.key_name("w3_right"), RetroUI.TEXT_LIGHT if not yol.running else RetroUI.ACCENT_AMBER, 10, true)


func _draw_news() -> void:
	if _banner_age < 2.6 and yol.state == "yol" and _news.is_empty():
		var fade := clampf(minf(_banner_age * 6.0, (2.6 - _banner_age) * 3.0), 0.0, 1.0)
		var y := 82.0 if yol.the_boss().is_empty() else 86.0
		view.draw_rect(Rect2(0, y - 24, 640, 42), Color(RetroUI.INK_BLACK, 0.6 * fade))
		text(Vector2(320, y), _banner, Color(RetroUI.ACCENT_AMBER, fade), 22, true, 5)
		text(Vector2(320, y + 13), _banner_sub, Color(RetroUI.STICKER, fade), 9, true)
	if not _news.is_empty() and yol.state != "son":
		var row := _news[0]
		var grow := clampf(row.age * 5.0, 0.0, 1.0)
		var area := Rect2(320.0 - 130.0 * grow, 302, 260.0 * grow, 46)
		if yol.state == "yol":
			area.position.y = 60.0
		view.draw_rect(area.grow(3.0), RetroUI.ACCENT_AMBER)
		view.draw_rect(area, RetroUI.INK_BLACK)
		if grow >= 1.0:
			W3Art.stamp(view, "w4_ayakkabi", row.frame, area.position + Vector2(30, 22), W3Art.PX * (1.6 + 0.1 * sin(clock * 10.0)))
			text(area.position + Vector2(62, 13), row.head, RetroUI.TEXT_DIM, 8)
			text(area.position + Vector2(62, 28), row.title, RetroUI.ACCENT_AMBER, 14)
			text(area.position + Vector2(62, 40), row.words, RetroUI.STICKER, 8)


# ---------------------------------------------------------------- çizim: pencereler

func _draw_cards() -> void:
	view.draw_rect(Rect2(0, 27, 640, 154), Color(RetroUI.INK_BLACK, 0.72))
	text(Vector2(320, 41), "BOSS'UN CEBİNDEN DÜŞTÜ, BİRİNİ AL" if not yol.offer.is_empty() and yol.offer[0].type == "relic" else "SEVİYE ATLADIN, BİR KART SEÇ" if _card < 0 else "ŞİMDİ BİR AYAĞA TIKLA  (karta bir daha tıkla: kendim giyerim)", RetroUI.ACCENT_AMBER, 11, true, 4)
	for i in yol.offer.size():
		var card := yol.offer[i]
		var area := _card_area(i)
		var enter := clampf(_card_age * 5.0 - i * 0.5, 0.0, 1.0)
		area.position.y -= (1.0 - enter) * 150.0
		var on := area.has_point(mouse) or i == _card
		if on:
			area.position.y -= 3.0
		var row := _card_row(card)
		var tint: Color = row.tint
		view.draw_rect(area.grow(3.0 if on else 2.0), RetroUI.ACCENT_AMBER if i == _card or card.type == "fuse" else tint if on else RetroUI.INK_BLACK)
		view.draw_rect(area, RetroUI.STICKER)
		view.draw_rect(Rect2(area.position, Vector2(area.size.x, 50)), tint.darkened(0.45))
		view.draw_rect(Rect2(area.position + Vector2(0, 46), Vector2(area.size.x, 4)), tint)
		var mid := area.position + Vector2(area.size.x * 0.5, 25)
		var hop := 2.0 * sin(clock * 6.0) if on else 0.0
		match card.type:
			"sole":
				W3Art.stamp(view, "w4_taban", W4Yol.SOLE_ORDER.find(card.id), mid + Vector2(0, hop), W3Art.PX * 2.0)
			"relic":
				W3Art.stamp(view, "w4_hatira", W4Yol.RELIC_ORDER.find(card.id), mid + Vector2(0, hop), W3Art.PX * 1.6)
			"talent":
				W3Art.stamp(view, "w4_ayakkabi", 22, mid + Vector2(0, hop), W3Art.PX * 1.5)
			_:
				W3Art.stamp(view, "w4_ayakkabi", row.frame, mid + Vector2(0, hop), W3Art.PX * 1.6)
		text(area.position + Vector2(5, 10), str(i + 1), RetroUI.STICKER, 9)
		text(area.position + Vector2(area.size.x * 0.5, 63), row.name, RetroUI.TEXT_DARK, 10, true, 0)
		text(area.position + Vector2(area.size.x * 0.5, 73), row.kind, tint.darkened(0.35), 8, true, 0)
		body(area.position + Vector2(7, 85), row.text, area.size.x - 14, RetroUI.TEXT_DARK, 9, 3)
		if row.hint != "":
			text(area.position + Vector2(area.size.x * 0.5, 119), row.hint, RetroUI.PEN_GREEN, 8, true, 0)
		_hot.append({"area": _card_area(i), "act": _pick.bind(i)})
	_button(Rect2(560, 182, 74, 16), "ALMA, CAN +8", RetroUI.CHIP, func() -> void:
		yol.heal(8.0)
		yol.skip(), 8)


## Kartta ne yazacağını toplar; giyilince ne olacağını önceden söyler.
func _card_row(card: Dictionary) -> Dictionary:
	var result := {"name": "", "text": "", "tint": RetroUI.CHIP, "kind": TYPE_NAME[card.type], "hint": "", "frame": 22}
	match card.type:
		"shoe":
			var at := yol.best_leg(card)
			var same: bool = yol.legs[at].id == card.id
			var lv := mini(W4Yol.TOP, int(card.lv) + (int(yol.legs[at].lv) if same else 0))
			var row := W4Yol.spec({"id": card.id, "lv": lv})
			result.merge({"name": row.name, "text": row.text, "tint": row.tint, "frame": W4Yol.picture(card.id, lv)}, true)
			result.kind = "AYAKKABI  Sv.%d" % card.lv if not same else "Sv.%d > Sv.%d" % [yol.legs[at].lv, lv]
			if same and lv >= W4Yol.EVO and int(yol.legs[at].lv) < W4Yol.EVO:
				result.hint = "HUY DEĞİŞTİRİR!"
			elif same and lv >= W4Yol.TOP:
				result.hint = "en son hali"
			elif same:
				result.hint = "üst üste giyilir"
			elif not ("shoe:" + str(card.id)) in yol.seen:
				result.hint = "YENİ"
		"sole":
			result.merge(W4Yol.SOLES[card.id], true)
			var with := PackedStringArray()
			for key: String in W4Yol.REACTIONS:
				var other: String = key.get_slice("+", 1) if key.get_slice("+", 0) == card.id else key.get_slice("+", 0)
				if card.id in key.split("+") and yol.legs.any(func(leg: Dictionary) -> bool: return leg.sole == other):
					with.append(W4Yol.REACTIONS[key].name if "react:" + key in yol.seen else "%s ile ???" % W4Yol.SOLES[other].name)
			if not with.is_empty():
				result.hint = ", ".join(with.slice(0, 2))
		"talent":
			result.merge(W4Yol.TALENTS[card.id], true)
			result.tint = Color("e8a87c")
		"relic":
			result.merge(W4Yol.RELICS[card.id], true)
			result.tint = Color("c84ad0")
			result.hint = "yol boyunca sende"
		"fuse":
			var row := W4Yol.FUSED[card.id]
			result.merge({"name": row.name, "text": row.text, "tint": row.tint, "frame": W4Yol.picture(card.id, 1)}, true)
			result.hint = "%s + %s" % [W4Yol.SHOES[row.from[0]].name, W4Yol.SHOES[row.from[1]].name]
	return result


func _draw_traveler() -> void:
	if yol.traveler < 0:
		return
	var row := W4Yol.TRAVELERS[yol.traveler]
	view.draw_rect(Rect2(0, 27, 640, 118), Color(RetroUI.INK_BLACK, 0.72))
	stamp("w4_yolcu", yol.traveler, Vector2(462, GROUND + 14 + sin(clock * 3.0)), 1.5)
	text(Vector2(320, 48), row.name, RetroUI.ACCENT_AMBER, 18, true, 5)
	text(Vector2(320, 64), "\"%s\"" % row.say, RetroUI.STICKER, 10, true)
	for i in 2:
		var area := Rect2(70 + i * 254, 76, 246, 58)
		var on := area.has_point(mouse)
		view.draw_rect(area.grow(3.0 if on else 2.0), RetroUI.ACCENT_AMBER if on else RetroUI.INK_BLACK)
		view.draw_rect(area, RetroUI.STICKER)
		view.draw_rect(Rect2(area.position, Vector2(area.size.x, 16)), RetroUI.PEN_GREEN if i == 0 else RetroUI.PEN_RED)
		text(area.position + Vector2(8, 12), "UYSAL" if i == 0 else "DELİ", RetroUI.STICKER, 10)
		body(area.position + Vector2(8, 31), row.a if i == 0 else row.b, 230, RetroUI.TEXT_DARK, 11, 2)
		_hot.append({"area": area, "act": yol.deal.bind(i == 1)})


func _draw_over() -> void:
	var won := yol.hp > 0.0
	view.draw_rect(Rect2(0, 0, 640, 360), Color(RetroUI.INK_BLACK, 0.8))
	text(Vector2(320, 50), "ÇİFT TAMAMLANDI" if won else "TABAN YANDI", RetroUI.ACCENT_GREEN if won else RetroUI.ACCENT_RED, 26, true, 6)
	text(Vector2(320, 70), "%s, yol %%%d     %d adım     %d ezik     %d bacak" % [W4Yol.PLACES[yol.place], int(yol.share() * 100.0), yol.steps, yol.kills, yol.legs.size()], RetroUI.TEXT_LIGHT, 11, true)
	# Kim ne kadar vurdu: sonraki yolun dersi budur.
	var names: Array = yol.tally.keys()
	names.sort_custom(func(a: String, b: String) -> bool: return yol.tally[a] > yol.tally[b])
	var sum := 0.001
	for id: String in names:
		sum += yol.tally[id]
	text(Vector2(150, 94), "KİM NE KADAR EZDİ", RetroUI.ACCENT_AMBER, 10)
	for i in mini(6, names.size()):
		var id: String = names[i]
		var y := 112.0 + i * 24.0
		var part: float = yol.tally[id] / sum
		if W4Yol.SOLES.has(id):
			W3Art.stamp(view, "w4_taban", W4Yol.SOLE_ORDER.find(id), Vector2(136, y), W3Art.PX)
			text(Vector2(156, y + 1), W4Yol.SOLES[id].name, RetroUI.STICKER, 9)
		else:
			var lv := 1
			for leg in yol.legs:
				if leg.id == id:
					lv = maxi(lv, leg.lv)
			W3Art.stamp(view, "w4_ayakkabi", W4Yol.picture(id, lv), Vector2(136, y), W3Art.PX)
			text(Vector2(156, y + 1), W4Yol.spec({"id": id, "lv": lv}).name, RetroUI.STICKER, 9)
		bar(Rect2(156, y + 5, 270, 4), part, RetroUI.ACCENT_AMBER)
		text(Vector2(434, y + 9), "%%%d" % roundi(part * 100.0), RetroUI.TEXT_LIGHT, 9)
	text(Vector2(500, 124), "BAĞCIK", RetroUI.TEXT_DIM, 10)
	W3Art.stamp(view, "w4_sey", 3, Vector2(510, 142), W3Art.PX)
	text(Vector2(524, 148), str(yol.laces), W4Yol.SOLES.cereyan.tint, 18)
	_button(Rect2(480, 176, 126, 32), "KÖYE DÖN", RetroUI.ACCENT_GREEN, _home, 13)
	_button(Rect2(480, 216, 126, 22), "HEMEN BİR DAHA", RetroUI.CHIP, _go, 10)
	stamp("w4_tek", 2 if _mouth > 0.05 else 0, Vector2(36, 330), 1.0)


func _draw_village() -> void:
	view.draw_rect(Rect2(0, 0, 640, 52), Color(RetroUI.INK_BLACK, 0.45))
	text(Vector2(320, 28), "YÜRÜ BAKALIM", RetroUI.STICKER, 24, true, 6)
	W3Art.stamp(view, "w4_sey", 3, Vector2(548, 22), W3Art.PX)
	text(Vector2(562, 28), str(yol.laces), W4Yol.SOLES.cereyan.tint, 16)
	var note := "Yenilen: %d/3" % yol.best if yol.best > 0 else "Köyü kur, yola çık, sol teki bul"
	text(Vector2(320, 44), note + ("     yokuş x%.2f" % yol.slope() if yol.wins > 0 else ""), RetroUI.ACCENT_AMBER, 10, true)
	var homes := yol.homes()
	_house = mini(_house, homes.size() - 1)
	for i in homes.size():
		var item := homes[i]
		var lv := yol.house(item.id)
		var foot := _lot(i)
		var area := Rect2(foot.x - 38, foot.y - 92, 76, 96)
		var on := area.has_point(mouse) and not _book
		var can := lv < int(item.most) and yol.laces >= yol.house_cost(item)
		stamp("w4_ev", i * 2 + int(lv > 0), foot, 1.0 + (0.04 if on else 0.0), false, Color(1.12, 1.12, 1.12) if on or i == _house else Color.WHITE)
		text(foot + Vector2(0, 11), item.name, RetroUI.ACCENT_AMBER if i == _house else RetroUI.STICKER, 9, true)
		for star in int(item.most):
			view.draw_rect(Rect2(foot.x - int(item.most) * 4.0 + star * 8.0, foot.y + 15, 6, 4), RetroUI.INK_BLACK)
			view.draw_rect(Rect2(foot.x - int(item.most) * 4.0 + star * 8.0 + 1, foot.y + 16, 4, 2), RetroUI.ACCENT_AMBER if star < lv else RetroUI.CHIP)
		if can:
			var y := foot.y - 98 + 3.0 * sin(clock * 5.0 + i)
			view.draw_circle(Vector2(foot.x, y), 8.0, RetroUI.INK_BLACK)
			view.draw_circle(Vector2(foot.x, y), 6.5, RetroUI.ACCENT_GREEN)
			text(Vector2(foot.x, y + 4), "+", RetroUI.INK_BLACK, 12, true, 0)
		_hot.append({"area": area, "act": func() -> void:
			_house = i
			audio.play("al")})
	var item := homes[_house]
	var lv := yol.house(item.id)
	var panel := Rect2(292, 296, 190, 58)
	view.draw_rect(panel.grow(2.0), RetroUI.INK_BLACK)
	view.draw_rect(panel, RetroUI.PANEL_BEIGE)
	text(panel.position + Vector2(8, 14), "%s  %d/%d" % [item.name, lv, item.most], RetroUI.TEXT_DARK, 11, false, 0)
	text(panel.position + Vector2(8, 28), item.text, RetroUI.PEN_BLUE, 9, false, 0)
	if lv < int(item.most):
		var cost := yol.house_cost(item)
		_button(Rect2(panel.position + Vector2(8, 35), Vector2(174, 18)), "%s  %d BAĞCIK" % ["KUR" if lv == 0 else "BÜYÜT", cost], RetroUI.ACCENT_GREEN if yol.laces >= cost else RetroUI.CHIP, _build, 10)
	else:
		text(panel.position + Vector2(8, 48), "TAMAM, DAHA BÜYÜMEZ", RetroUI.PEN_GREEN, 9, false, 0)
	_button(Rect2(492, 296, 142, 36), "YOLA ÇIK", RetroUI.ACCENT_GREEN, _go, 17)
	if yol.seen.any(func(id: String) -> bool: return id.begins_with("shoe:")):
		_button(Rect2(492, 337, 142, 17), "DEFTER", RetroUI.ACCENT_AMBER, func() -> void: _book = true, 10)
	draw_bits()
	var stroll: Array[Dictionary] = [{"id": "terlik", "lv": 1, "sole": "", "tied": 0.0}, {"id": "", "lv": 0, "sole": "", "tied": 0.0}, {"id": "bot", "lv": 1, "sole": "", "tied": 0.0}, {"id": "", "lv": 0, "sole": "", "tied": 0.0}]
	_draw_creature(Vector2(104 if yol.house("tek") == 0 else 142, 340), stroll, false)
	if _line != "":
		stamp("w4_tek", 2 if _mouth > 0.05 else 0, Vector2(38, 112), 1.0)
		bubble(Vector2(72, 88), 380.0)
	if _book:
		_draw_book()


func _lot(i: int) -> Vector2:
	var count := yol.homes().size()
	return Vector2(42 + i * 79.5 if count < 9 else 36 + i * 71.0, GROUND + 5)


func _build() -> void:
	var foot := _lot(_house) - Vector2(0, 35)
	if yol.build(yol.homes()[_house]):
		audio.play("basamak")
		audio.play("tas")
		burst(foot, Color("e8c890"), 40, 200.0)
		pop(foot + Vector2(0, -60), yol.homes()[_house].text, RetroUI.ACCENT_GREEN, 12)
		jolt(5.0)
	else:
		audio.play("ret")


## DEFTER: yalnız bulunanlar yazar, bulunmayanın izi yoktur.
func _draw_book() -> void:
	_hot.clear()
	view.draw_rect(Rect2(0, 0, 640, 360), Color(RetroUI.INK_BLACK, 0.7))
	var page := Rect2(40, 20, 560, 320)
	view.draw_rect(page.grow(3.0), RetroUI.INK_BLACK)
	view.draw_rect(page, RetroUI.PANEL_BEIGE)
	text(Vector2(320, 40), "AYAK DEFTERİ", RetroUI.TEXT_DARK, 16, true, 0)
	var tip := "Üstüne gel, ne yaptığını oku."
	var y := 48.0
	for part: Array in [["AYAKKABILAR", "shoe:", W4Yol.ORDER], ["HUY DEĞİŞTİRENLER", "evo:", W4Yol.ORDER], ["KAYNAŞMALAR", "fuse:", W4Yol.FUSE_ORDER], ["TABANLIKLAR", "sole:", W4Yol.SOLE_ORDER], ["TEPKİMELER", "react:", W4Yol.REACTIONS.keys()], ["HATIRALAR", "relic:", W4Yol.RELIC_ORDER]]:
		var known: Array = (part[2] as Array).filter(func(id: String) -> bool: return str(part[1]) + id in yol.seen)
		if known.is_empty():
			continue
		text(Vector2(54, y + 12), part[0], RetroUI.PEN_GOLD, 9, false, 0)
		for i in known.size():
			var id: String = known[i]
			var cell := Rect2(54 + i * 66, y + 15, 62, 27)
			var on := cell.has_point(mouse)
			view.draw_rect(cell, RetroUI.STICKER if on else RetroUI.BEVEL_LIGHT)
			view.draw_rect(cell, RetroUI.INK_BLACK if on else RetroUI.BEVEL_DARK, false, 1.0)
			var row: Dictionary
			match part[1]:
				"shoe:":
					row = W4Yol.SHOES[id]
					W3Art.stamp(view, "w4_ayakkabi", W4Yol.picture(id, 1), cell.get_center(), W3Art.PX)
				"evo:":
					row = W4Yol.EVOLVED[id]
					W3Art.stamp(view, "w4_ayakkabi", W4Yol.picture(id, 3), cell.get_center(), W3Art.PX)
				"fuse:":
					row = W4Yol.FUSED[id]
					W3Art.stamp(view, "w4_ayakkabi", W4Yol.picture(id, 1), cell.get_center(), W3Art.PX)
				"relic:":
					row = W4Yol.RELICS[id]
					W3Art.stamp(view, "w4_hatira", W4Yol.RELIC_ORDER.find(id), cell.get_center(), W3Art.PX)
				"sole:":
					row = W4Yol.SOLES[id]
					W3Art.stamp(view, "w4_taban", W4Yol.SOLE_ORDER.find(id), cell.get_center(), W3Art.PX)
				_:
					row = W4Yol.REACTIONS[id]
					for k in 2:
						W3Art.stamp(view, "w4_taban", W4Yol.SOLE_ORDER.find(id.get_slice("+", k)), cell.get_center() + Vector2(k * 24 - 12, 0), W3Art.PX)
			if on:
				tip = "%s: %s" % [row.name, row.text]
		y += 45.0
	text(Vector2(300, 334), tip, RetroUI.TEXT_DARK, 10, true, 0)
	_button(Rect2(528, 26, 64, 18), "KAPAT", RetroUI.ACCENT_RED, func() -> void: _book = false, 9)
