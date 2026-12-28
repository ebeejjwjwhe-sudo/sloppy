class_name W4Game
extends BolumSahne
## WORLD 4: YÜRÜ BAKALIM (UCUBE YOLU) penceresi. Kurallar W4Yol'dadır; burası girdi, çizim, ses ve anlatıcıdır.
## Kahraman ile anlatıcı aynı kişidir: SAĞ TEK. Her organ bedende gerçekten çıkar (w4_ucube, hepsi gövdeyle aynı tuvalde).
## Resimler tools/build_w4.py, build_w4_ucube.py ve build_w4_hami.py üretimidir, kare sıraları oradadır. Köy ekranı w4_mahalle.gd'dedir.

const GROUND := 262.0
const HERO := 268.0
const LINES := {
	"ilk": "Ben SAĞ TEK. Sol tekim kayıp. Yürüdükçe üstümden bir şeyler çıkıyor. Doktor maşallah dedi.",
	"yol": "Ben kendim yürürüm, kendim vururum. Sen aklım ol. Bende yokmuş, röntgende çıktı.",
	"kart": "Kaşınıyorum, bir şey çıkacak! ÜÇÜNDEN BİRİNİ seç, hangisi üstümden fırlasın?",
	"raf": "Eşya düştü, sağ alttaki RAFTA! YEŞİL sayı iyidir. TIKLA giyeyim, SAĞ TIKLA yiyeyim.",
	"ayni": "Elimdekinin AYNISI! Tıkla, ikisi yapışsın. ÜÇ KEZ yapışan silah huy değiştirir.",
	"bagir": "Sıkıştım! [w3_jump] de, BAĞIRAYIM! Ağzım zaten açık, ayakkabıyım.",
	"gizli": "PEMBE seçenek organım sayesinde çıktı. Ucubeliğin faydası, buyur.",
	"hazir": "Hazırlanıyor! Çubuk YEŞİLE gelince [w3_jump] de, vuruşunu AĞZINA TIKAYALIM!",
	"ani": "Ucubeliğim TAŞTI! [w3_jump] de, BÜYÜYEYİM!",
	"olgun": "Organım OLGUNLAŞTI. İki olgun organ anlaşırsa KAYNAŞIR. Kartlarda kim kimle, yazıyor.",
	"izdiham": "İZDİHAM! Sokakta ayakkabı indirimi mi var?!",
	"azman": "Taçlı bir şey geliyor! Yenersek kesin eşya düşürür. Yenmezsek kesin biz düşeriz.",
	"dugum": "DÜĞÜM! Organlarımı bağlıyor. Üstündeki KABUĞA bak, resmen kışlık giymiş.",
	"sakiz": "SAKIZ! Balonunu şişirirken vur, ağzında patlasın. Silahımı da çiğner, haberin olsun.",
	"soltek": "SOL TEK! Bensiz ucubeleşmiş. Bende ne varsa onda da çıkıyor!",
	"cekecek": "ÇEKECEK! Kibar durduğuna bakma, eşyamı üstümden SIYIRIP rafa atıyor.",
	"makine": "ÇAMAŞIR ANA! Beni yıkamak istiyor. Yanındaki sürüyü bitir, yutup iyileşmesin.",
	"supurge": "SÜPÜRGE! Çocukluk korkum. Hamilerin hediyesini ÇEKİYOR, kabuğunu kırınca geri kusar.",
	"siyrildi": "Eşyam RAFA uçtu! Tıkla, geri giyeyim. Üşüdüm.",
	"kandirdi": "NUMARA YAPTI! Çubuk geri kaçtı. Acele etme, yeşile girince BAĞIR.",
	"kopurdu": "Hepsini sabunladı, dert tutmuyorlar! Silah ve organla dövelim.",
	"corap": "Sürüyü yutup iyileşti! Yanında kimse kalmazsa aç kalır, kendi kabuğunu yer.",
	"afiyet": "Çorap sandı, BOMBAYI yuttu! Kabuğu içerden çatladı. Afiyet olsun.",
	"cekti": "Hediyelerimi çekti! Kabuğunu kır ya da vuruşunu ağzına tıka, geri versin.",
	"tozlu": "Torba patladı! Göz gözü görmüyor, silahım yarım vuruyor. Organlar iş başına.",
	"kazandi2": "Torbasından SOL TEK çıktı! Bir gün ters giymişler, küsmüş. Barıştık. İçerde beş çorap daha varmış.",
	"dugun": "DÜĞÜN! Beni kimse çağırmamıştı. Takıları topla, halayı ez.",
	"karanlik": "Işık gitti. Gördüğüm tek şey gözler. Birkaçı benim.",
	"izin": "Yerçekimi izne çıktı. Kimse bana uzanamıyor. Dönünce hepsi ÇAKILACAK!",
	"hirsiz": "HIRSIZ! Bağcıklarımı kaptı! Yakalarsak iki katını kusar!",
	"bomba": "Şu kırmızı tombul PATLIYOR. Kalabalığın ortasında olsun da izleyelim.",
	"kapak": "Tencere kapağı takmış! Vuruşlar sekiyor, biraz döv, düşer.",
	"caldi": "SİLAHIMI ÇİĞNİYOR! Vur, geri tükürsün!",
	"yuttu": "İÇERİDEYİM! Karanlık ve naneli! [w3_jump] de, BAĞIRAYIM!",
	"lanet": "Bu LANETLİ. Giyersem çıkmaz. Güçlü ama. Annem duymasın.",
	"oldu": "Tabanım yandı. Bağcıklar duruyor, mahalleye dükkân kur. Bu arada ben hâlâ ORADA yatıyorum.",
	"kazandi": "Meğer küsmüş. Bir gün ters giymişler. Barıştık. Şimdi daha DİK bir yol var diyor, inanma.",
	"catal": "Yol üçe ayrıldı. Tabelada sürünün HUYU, hava ve yolun sonundaki BOSS yazıyor. Birine TIKLA, oradan gidelim.",
	"hami": "Bu bizim mahalleden! İşinden hediye getirmiş. BİRİNİ AL, aynısı üç kademeye kadar büyür.",
	"kabuk": "Boss KABUKLU, düz vuruş işlemiyor! İki derdi buluştur, korktuğuyla vur ya da vuruşunu ağzına tıka.",
	"kirik": "KABUĞU KIRILDI! Kapanmadan ne varsa boşalt!",
	"ortak": "İki hami ortak iş yapmış! Altın gibi parlıyor, bence bu.",
	"mahalle": "Burası bizim mahalle. Dükkânı TUT, boş arsaya BIRAK. Aynısını üstüne koyarsan BÜYÜR.",
	"komsu": "Komşular konuşuyor! Sevdiğinin yanında çok, kavgalısının yanında az çalışır. Sürükle, yerini değiştir.",
	"kahraman": "Dolaptan biri daha çıktı! Okla değiştir, yola o gitsin. Ben evde kalırım, alınmam.",
	"yokus": "Yokuşu dikleştirdin. Daha zor, daha çok bağcık. Ben olsam yapmazdım ama ben ayakkabıyım.",
	"zirhli": "Bunlar ZIRHLI. Hafif vuruş gıdıklıyor. Sert vur ya da yak.",
	"kalkanli": "KALKANLI bunlar, silahım sekiyor. BAĞIR, itelim, kalkan düşsün.",
	"hayalet": "HAYALET! Vuruyorum, içinden geçiyor. Dert bulaşınca elle tutuluyorlar.",
	"sabunlu": "SABUNLU! Yanmıyor, kokmuyor, kayıyor. Bunlara bildiğin dayak lazım.",
	"hemsire": "Arkada HEMŞİRE var, dövdüğümü iyileştiriyor! Önce ona uzanalım.",
	"bolunen": "Öldü sandım, İKİ OLDU. Matematik böyle miydi?",
	"ofkeli": "Bunlar yarı canda KUDURUYOR. Başladıysan bitir.",
	"gazli": "Bu GAZLI, dibimde ölünce patlıyor. Uzakta öldür, kokusu onlara kalsın.",
	"kargo": "Gökten koli yağıyor! Benim siparişim hangisiydi?",
	"grev": "Organlarım GREVE çıktı, pankart bile yapmışlar! Kollar idare etsin.",
	"huylu": "UCUBE eşya bu! Kendi HUYU var, üstünde yazıyor. Böylesi az bulunur.",
}
const SWING := {"terlik": "w4_terlik", "tava": "w4_kapak", "hortum": "w4_cizme", "semsiye": "makas", "pompa": "w4_paten", "priz": "w4_isikli"}
const CUE := {"goz": "gol_isin", "agiz": "gol_ham", "kuyruk": "atil", "kirpi": "firlat", "burun": "w4_palet", "mide": "gol_gurk", "anten": "w4_isikli", "yumurta": "gol_hop", "kulak": "w4_palet", "dil": "gol_cek", "uydu": "gol_isin", "ejder": "gol_gurk", "topuz": "w4_bas", "bataklik": "w4_cizme", "kres": "gol_hop", "pervane": "w4_paten"}
## Gövdenin arkasında duran organlar.
const BEHIND: Array[String] = ["kuyruk", "kol", "kirpi", "yumurta", "kulak", "kafa", "topuz", "kres"]
const ON_HEAD: Array[String] = ["goz", "burun", "mide", "anten", "dil", "dis", "uydu", "pervane", "koltuk"]
## Olayın resmi: [sayfa, kare].
const FACES := {"kunduraci": ["w4_yolcu", 0], "eskici": ["w4_yolcu", 1], "kokucu": ["w4_yolcu", 2], "falci": ["w4_yolcu", 3], "kamyon": ["w4_olay", 0], "berber": ["w4_olay", 1], "halis": ["w4_olay", 2], "buldok": ["w4_olay", 3], "baki": ["w4_olay", 4], "besik": ["w4_olay", 5], "tefeci": ["w4_olay", 6], "tahsilat": ["w4_olay", 6], "ayna": ["w4_olay", 7], "lokanta": ["w4_olay", 8], "turist": ["w4_olay", 9], "mezar": ["w4_olay", 10], "anne": ["w4_olay", 11]}
const FREAK_TINT := Color("ff6ad8")

var yol := W4Yol.new()
var town: W4Mahalle
var _book := false
## Defterin sayfası: 0 beden, 1 yol.
var _leaf := 0
var _seen_x := 0.0
var _hot: Array[Dictionary] = []
## Kısa ömürlü çizimler: {kind, age, life, ...}
var _fx: Array[Dictionary] = []
var _corpses: Array[Dictionary] = []
var _news: Array[Dictionary] = []
var _hurt := 0.0
var _mouth := 0.0
var _white := 0.0
var _hit_age := 0.0
var _react_age := 0.0
var _swing := 9.0
var _step := 0.0
var _size := 1.0
var _roar := 0.0
var _pet_x := -40.0
var _banner := ""
var _banner_sub := ""
var _banner_age := 9.0
var _card_age := 0.0
var _tale := ""
var _tale_age := 99.0
var _clank_age := 9.0
var _said := 0


func _ready() -> void:
	super()
	yol.happened.connect(_on_event)
	yol.restore()
	yol.store()
	yol._sum()
	town = W4Mahalle.new(self)
	if yol.best == 0:
		say(LINES.ilk)


## Bir organ listesini ve eşyayı koşuya giydirir (F2 ve denetim için).
func dress(place: int, organs: Array, weapon := "terlik", plus := 0) -> void:
	yol.start()
	yol.place = place
	yol.road = yol._plain_road()
	yol.roads.clear()
	yol.offer.clear()
	yol._pending = 0
	yol.level = 3 + place * 7
	yol.organs.clear()
	for row: Array in organs:
		yol.organs.append({"id": row[0], "lv": row[1], "wait": 0.4, "tied": 0.0, "pulse": 0.0})
	yol.worn = {"el": {"id": weapon, "rar": 1 + mini(2, place), "tier": place, "plus": plus, "stats": {}, "curse": false}}
	for slot in W4Yol.SLOTS.slice(1, 3 + place):
		var kinds := W4Yol.ITEM_ORDER.filter(func(id: String) -> bool: return W4Yol.ITEMS[id].slot == slot)
		yol.worn[slot] = yol.roll(1, kinds.pick_random())
	yol._enter()
	yol._grown()
	yol.hp = yol.most_hp
	_seen_x = 0.0


func _cheats() -> Array[Array]:
	var kits: Array[Array] = [
		[["goz", 2], ["agiz", 2], ["dil", 1]],
		[["kuyruk", 3], ["mide", 3], ["yumurta", 2], ["anten", 2], ["deri", 2]],
		[["uydu", 3], ["ejder", 3], ["topuz", 3], ["burun", 3], ["kol", 3], ["dis", 2]],
	]
	var boss := func(kind: String) -> void:
		var place := W4Yol.BOSS_ORDER.find(kind) / 2
		dress(place, kits[place], ["terlik", "tava", "priz"][place], place + 1)
		yol.road.boss = kind
		yol.road.weak = W4Yol.FOES[kind].weak
		yol.road.hard = W4Yol.FOES[kind].hard
		yol._plan()
		yol.to_the_boss()
		_seen_x = yol.x
	var meet := func(list: Array) -> void:
		if yol.state != "yol":
			dress(1, kits[1])
		var next := (W4Yol.EVENT_ORDER.find(_last_met) + 1) % W4Yol.EVENT_ORDER.size()
		yol.meet(list[0] if not list.is_empty() else W4Yol.EVENT_ORDER[next])
	var party := func(id: String) -> void:
		if yol.state != "yol":
			dress(1, kits[1], "tava")
		yol.party(id)
	var walk := func() -> void:
		if yol.state != "yol":
			dress(1, kits[1], "tava", 2)
	var bosses: Array[Array] = []
	for kind in W4Yol.BOSS_ORDER:
		bosses.append(["BOSS: " + W4Yol.FOES[kind].boss, boss.bind(kind)])
	return bosses + ([
		["KABUK SON PARÇADA", func() -> void:
			if yol.the_boss().is_empty():
				boss.call("sakiz")
				yol.spawn("sakiz", 1).x = yol.x + 150.0
				yol._marks.append("boss")
			yol.the_boss().shell = 1],
		["YOL AYRIMI", func() -> void:
			walk.call()
			yol._fork()],
		["SIRADAKİ HAMİ", func() -> void:
			walk.call()
			_next_guest = (_next_guest + 1) % W4Bilgi.PATRON_ORDER.size()
			yol._visit(W4Bilgi.PATRON_ORDER[_next_guest])],
		["10 HEDİYE BİRDEN", func() -> void:
			walk.call()
			for i in 10:
				yol._accept(W4Bilgi.GIFT_ORDER.pick_random())],
		["ORTAK İŞ KARTI", func() -> void:
			walk.call()
			var duo: String = W4Bilgi.DUO_ORDER.filter(func(id: String) -> bool: return id not in yol.duos).pick_random()
			for id: String in W4Bilgi.GIFT_ORDER:
				if W4Bilgi.GIFTS[id].of in W4Bilgi.DUOS[duo].of and yol.trust(W4Bilgi.GIFTS[id].of) < 2:
					yol._accept(id)
			yol.duos.assign(W4Bilgi.DUO_ORDER.filter(func(id: String) -> bool: return id != duo and id in yol.duos))
			yol._visit(W4Bilgi.DUOS[duo].of[0])],
		["HUYLU SÜRÜ (SIRADAKİ)", func() -> void:
			walk.call()
			_next_huy = (_next_huy + 1) % W4Bilgi.HUY_ORDER.size()
			var huy := W4Bilgi.HUY_ORDER[_next_huy]
			yol.road.huys = [huy] as Array[String]
			_show("SÜRÜ: " + W4Bilgi.HUYS[huy].name, W4Bilgi.HUYS[huy].tip)
			for i in 14:
				yol._give_huy(yol.spawn(W4Yol.CROWD[yol.place].pick_random(), 1), huy)],
		["HAVA DEĞİŞTİR", func() -> void:
			walk.call()
			yol.road.hava = W4Bilgi.HAVA_ORDER[(W4Bilgi.HAVA_ORDER.find(yol.road.hava) + 1) % W4Bilgi.HAVA_ORDER.size()]
			yol._sum()
			_show(W4Bilgi.HAVA[yol.road.hava].name, W4Bilgi.HAVA[yol.road.hava].text)],
		["SIRADAKİ YOL OLAYI", meet.bind([])],
		["KART SEÇ", func() -> void:
			if yol.state != "yol":
				dress(0, kits[0])
			yol._offer()],
		["KAYNAŞMA KARTI", func() -> void:
			dress(1, [["goz", 3], ["anten", 3], ["kuyruk", 3], ["kirpi", 3], ["kol", 2]])
			yol._offer()],
		["TAM UCUBE OL", func() -> void: dress(2, kits[2], "hortum", 3)],
		["UCUBE ANI DOLSUN", func() -> void:
			if yol.state != "yol":
				dress(1, kits[1])
			yol.rage = 1.0],
		["RAFA 3 EŞYA", func() -> void:
			if yol.state != "yol":
				dress(0, kits[0])
			yol.shelf.clear()
			yol.shelf.append(yol.roll(2, yol.worn.el.id))
			yol.shelf.append(yol.roll(3, W4Yol.ITEM_ORDER.slice(6).pick_random()))
			yol.drop(2)],
		["DÜĞÜN KONVOYU", party.bind("dugun")], ["ELEKTRİK KESİK", party.bind("karanlik")], ["YERÇEKİMİ İZİNDE", party.bind("izin")],
		["KARGO YAĞMURU", party.bind("kargo")], ["ORGANLAR GREVDE", party.bind("grev")],
		["AZMAN GELSİN", func() -> void:
			if yol.state != "yol":
				dress(1, kits[1])
			yol.elite()],
		["İZDİHAM", func() -> void:
			dress(1, kits[1], "tava", 3)
			yol.rush = 12.0
			_on_event(&"rush", {"big": true})],
		["+500 BAĞCIK", func() -> void: yol.laces += 500],
		["MAHALLE DOLSUN", func() -> void:
			_home()
			yol.best = 3
			yol.wins = maxi(1, yol.wins)
			yol.land = yol.lots.size()
			for i in yol.lots.size():
				if yol.lots[i].is_empty():
					yol.lots[i] = {"id": W4Bilgi.SHOP_ORDER.pick_random(), "lv": randi_range(1, 3)}
			yol.count_town()],
		["KAHRAMAN VE YOKUŞ AÇ", func() -> void:
			_home()
			yol.all_open = true],
		["KÖYE DÖN", _home],
		["WORLD 5'E GEÇ", GameManager.open_chapter.bind(GameManager.CHAPTER_5)],
		["WORLD 3'E DÖN", GameManager.open_chapter.bind(GameManager.CHAPTER_3)]] as Array[Array])


var _last_met := ""
var _next_guest := -1
var _next_huy := -1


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
	say((LINES[id] as String).replace("[w3_jump]", "[%s]" % W3Lines.key_name("w3_jump")))


func _home() -> void:
	yol.state = "koy"
	yol.chaos = ""
	town.cancel()
	_seen_x = 0.0
	hush()


# ---------------------------------------------------------------- akış

func _tick(delta: float) -> void:
	_hurt = maxf(0.0, _hurt - delta * 3.0)
	_mouth = maxf(0.0, _mouth - delta)
	_white = maxf(0.0, _white - delta * 2.5)
	_hit_age += delta
	_react_age += delta
	_roar = maxf(0.0, _roar - delta)
	_banner_age += delta
	_card_age += delta
	_swing += delta
	_tale_age += delta
	_clank_age += delta
	for list: Array[Dictionary] in [_fx, _corpses, _news]:
		for i in range(list.size() - 1, -1, -1):
			list[i].age += delta
			if list[i].age > list[i].life:
				list.remove_at(i)
	var fight := yol.state in ["yol", "sec", "olay", "catal"]
	AudioManager.music.order = "tree" if not fight else "boss_2_0" if not yol.the_boss().is_empty() else ["run_0", "run_2", "run_4"][yol.place]
	var goal: float = [1.0, 1.08, 1.18, 1.28][yol.freak()] * (1.55 if yol.mad > 0.0 else 1.0)
	_size = lerpf(_size, goal, minf(1.0, delta * 7.0))
	if yol.state != "yol" or _book:
		return
	var before := yol.x
	# Rafa bakarken yol ağırlaşır: seçmek acele işi değildir.
	var slow := 0.25 if not yol.shelf.is_empty() and Rect2(470, 296, 170, 64).has_point(mouse) else 1.0
	for i in yol.speed:
		yol.tick(minf(delta, 0.05) * slow)
	_seen_x = lerpf(_seen_x, yol.x, minf(1.0, delta * 12.0))
	_step += (yol.x - before) * 0.2 if yol.x > before else delta * 2.0
	if yol.clock > 1.5:
		_once("yol")
	if yol.place == 0 and yol.yell <= 0.0 and yol.foes.filter(func(foe: Dictionary) -> bool: return yol.gap(foe) < 40.0).size() >= 4:
		_once("bagir")
	if yol.rage >= 1.0:
		_once("ani")
	if yol.shelf.any(func(item: Dictionary) -> bool: return yol.same(item)):
		_once("ayni")
	if yol.shelf.any(func(item: Dictionary) -> bool: return item.curse):
		_once("lanet")
	for huy: String in yol.road.huys:
		if "_" + huy not in yol.seen and yol.foes.any(func(foe: Dictionary) -> bool: return foe.huy == huy and absf(foe.x - yol.x) < 150.0):
			_once(huy, true)
	if yol.shelf.any(func(item: Dictionary) -> bool: return int(item.rar) >= 3 and W4Yol.ITEMS[item.id].has("spell")):
		_once("huylu")
	for kind in W4Yol.ODD:
		if "_" + kind not in yol.seen and yol.foes.any(func(foe: Dictionary) -> bool: return foe.kind == kind and absf(foe.x - yol.x) < 260.0):
			_once(kind)


func _show(title: String, sub := "") -> void:
	_banner = title
	_banner_sub = sub
	_banner_age = 0.0


func _over_head(words: String, tint: Color, size := 11) -> void:
	pop(Vector2(HERO + randf_range(-20, 20), GROUND - 100.0 * _size), words, tint, size)


func _on_event(event: StringName, detail: Dictionary) -> void:
	var hero := Vector2(HERO, GROUND - 60.0)
	match event:
		&"walk":
			_seen_x = 0.0
			_fx.clear()
			_corpses.clear()
			var words := PackedStringArray()
			if yol.road.hava != "acik":
				words.append("%s: %s" % [W4Bilgi.HAVA[yol.road.hava].name, W4Bilgi.HAVA[yol.road.hava].text])
			for huy: String in yol.road.huys:
				words.append(W4Bilgi.HUYS[huy].name)
			_show(W4Yol.PLACES[yol.place], "Yolun sonunda %s bekliyor" % W4Yol.FOES[yol.road.boss].boss if words.is_empty() else "   ".join(words))
		&"fork":
			_card_age = 0.0
			_seen_x = 0.0
			_fx.clear()
			_corpses.clear()
			audio.play("w4_paten")
			_once("catal", true)
		&"gift":
			audio.play("w4_buyu", 1.2)
			var gift: String = detail.id
			_over_head(W4Bilgi.GIFTS[gift].name, W4Bilgi.PATRONS[W4Bilgi.GIFTS[gift].of].tint, 13)
			burst(hero, W4Bilgi.PATRONS[W4Bilgi.GIFTS[gift].of].tint, 24, 180.0)
		&"duo":
			_big_news("ORTAK İŞ", W4Bilgi.DUOS[detail.id].name, W4Bilgi.DUOS[detail.id].text, "w4_hediye", 40 + W4Bilgi.DUO_ORDER.find(detail.id))
		&"crack":
			audio.play("w4_catla", randf_range(0.9, 1.15), 60)
			jolt(3.0)
			burst(Vector2(_screen(detail.x), GROUND - 60), Color("a87ae0"), 10, 170.0)
			if detail.left > 0:
				pop(Vector2(_screen(detail.x) - 20.0, GROUND - 120), "ÇATLADI", Color("d0b0ff"), 11)
		&"cracked":
			audio.play("w4_kir")
			jolt(12.0)
			_white = 0.7
			burst(Vector2(_screen(detail.x), GROUND - 60), Color("a87ae0"), 60, 300.0)
			_show("KABUK KIRILDI", "Her şey işliyor, yüklen!")
			_once("kirik", true)
		&"shell":
			audio.play("w4_kapak", 0.7)
			pop(Vector2(_screen(detail.x) - 20.0, GROUND - 120), "KABUK KAPANDI", RetroUI.TEXT_LIGHT, 12)
		&"clank":
			if _clank_age > 0.5:
				_clank_age = 0.0
				audio.play("w4_kapak", 1.6, 200, -8.0)
				pop(Vector2(_screen(detail.x), GROUND - 46), "SEKTİ" if detail.huy == "kalkanli" else "İÇİNDEN GEÇTİ", W4Bilgi.HUYS[detail.huy].tint, 9)
		&"unguard":
			if _clank_age > 0.25:
				_clank_age = 0.0
				pop(Vector2(_screen(detail.x), GROUND - 46), "KALKAN DÜŞTÜ", W4Bilgi.HUYS.kalkanli.tint, 9)
				burst(Vector2(_screen(detail.x), GROUND - 24), W4Bilgi.HUYS.kalkanli.tint, 5, 100.0)
		&"split":
			audio.play("gol_hop", 1.2, 120, -6.0)
			if _clank_age > 0.4:
				_clank_age = 0.0
				pop(Vector2(_screen(detail.x), GROUND - 50), "İKİ OLDU", W4Bilgi.HUYS.bolunen.tint, 9)
		&"fart":
			audio.play("w4_sis", 1.3, 160, -8.0)
			_fx.append({"kind": "puff", "x": detail.x, "reach": 40.0, "age": 0.0, "life": 0.5, "tint": W4Bilgi.HUYS.gazli.tint})
		&"nurse":
			if _clank_age > 0.2:
				_clank_age = 0.0
				pop(Vector2(_screen(detail.x), GROUND - 44), "+", RetroUI.ACCENT_GREEN, 12)
		&"slip":
			audio.play("kay", 1.2, 120, -6.0)
			pop(Vector2(_screen(detail.x), GROUND - 48), "KAYDI!", W4Bilgi.PATRONS.husnu.tint, 9)
		&"gate":
			_over_head("KAPI HAZIR", W4Bilgi.PATRONS.husnu.tint, 9)
		&"gong":
			audio.play("w4_kapak", 0.6)
			_over_head("ÇINNN", RetroUI.STICKER, 12)
			_fx.append({"kind": "ring", "x": yol.x, "reach": 84.0, "age": 0.0, "life": 0.35, "tint": Color("d8dcf0")})
		&"saw":
			audio.play("w4_paten", 1.3, 200, -10.0)
			_fx.append({"kind": "sweep", "reach": 88.0, "age": 0.0, "life": 0.24, "tint": Color("a8b0c8")})
		&"step":
			audio.play("w4_takunya", 1.0, 200, -8.0)
			_fx.append({"kind": "ring", "x": yol.x, "reach": 74.0, "age": 0.0, "life": 0.2, "tint": Color("c89a5a")})
		&"kick":
			audio.play("w4_bot", 0.9)
			pop(Vector2(_screen(detail.x), GROUND - 52), "TEKME", RetroUI.ACCENT_AMBER, 11)
		&"ricochet":
			_fx.append({"kind": "skip", "path": detail.path, "age": 0.0, "life": 0.16})
		&"lightning":
			audio.play("sok", 0.8, 120, -4.0)
			_white = maxf(_white, 0.25)
			_fx.append({"kind": "bolt", "x": detail.x, "age": 0.0, "life": 0.22})
			jolt(3.0)
			if detail.own:
				_over_head("BANA MI?!", RetroUI.ACCENT_RED, 12)
		&"hole":
			audio.play("w4_kapak", 0.8)
			_fx.append({"kind": "hole", "x": detail.x, "age": 0.0, "life": 1.0})
		&"bag":
			audio.play("w4_dolu")
			_over_head("TORBADAN: %s x3" % W4Yol.info(detail.id).name, W4Bilgi.PATRONS.tombala.tint, 11)
		&"crate":
			_fx.append({"kind": "crate", "x": detail.x, "age": 0.0, "life": 0.35})
			audio.play("w4_dustu", 0.7, 120, -4.0)
		&"number":
			audio.play("w4_hami", 1.3)
			_fx.append({"kind": "number", "n": detail.n, "age": 0.0, "life": 1.0})
			jolt(6.0)
		&"swing":
			if detail.src == "el":
				_swing = 0.0
			audio.play(SWING[detail.id], randf_range(0.95, 1.1) * (0.85 if detail.ripe else 1.0), 90, -5.0 if detail.src == "el" else -10.0)
			var side := 1.0 if yol.ahead() else -1.0
			match detail.id:
				"tava":
					_fx.append({"kind": "ring", "x": yol.x + 34.0 * side, "reach": 42.0, "age": 0.0, "life": 0.25, "tint": Color("d8dcf0")})
					_dust(Vector2(HERO + 34.0 * side, GROUND + 4), 5)
				"hortum":
					_fx.append({"kind": "spray", "side": side, "reach": 140.0, "age": 0.0, "life": 0.35, "tint": Color("9a6a3a")})
					if detail.ripe:
						_fx.append({"kind": "spray", "side": -side, "reach": 140.0, "age": 0.0, "life": 0.35, "tint": Color("9a6a3a")})
				"semsiye":
					_fx.append({"kind": "stab", "side": side, "reach": 122.0, "age": 0.0, "life": 0.18, "tint": Color("b0b8ff")})
		&"organ":
			var row := W4Yol.info(detail.id)
			if CUE.has(detail.id):
				audio.play(CUE[detail.id], randf_range(0.95, 1.12), 160, -7.0)
			var side := 1.0 if yol.ahead() else -1.0
			match detail.id:
				"goz":
					for at: float in detail.spots:
						_fx.append({"kind": "ray", "x": at, "age": 0.0, "life": 0.2, "tint": row.tint})
				"uydu":
					_fx.append({"kind": "sky", "x": detail.spots[0], "age": 0.0, "life": 0.4, "tint": row.tint})
					jolt(2.5)
				"agiz":
					_fx.append({"kind": "bite", "x": detail.spots[0], "age": 0.0, "life": 0.25, "tint": row.tint})
				"kuyruk", "topuz", "pervane":
					_fx.append({"kind": "sweep", "reach": 90.0 if detail.id == "kuyruk" else 114.0, "age": 0.0, "life": 0.28, "tint": row.tint})
				"burun":
					_fx.append({"kind": "spray", "side": side, "reach": 125.0, "age": 0.0, "life": 0.35, "tint": Color("a8d860")})
				"mide", "ejder":
					_fx.append({"kind": "fire", "reach": 90.0 if detail.id == "mide" else 112.0, "age": 0.0, "life": 0.4, "tint": row.tint})
					if detail.id == "ejder":
						jolt(3.0)
				"koltuk", "bataklik":
					_fx.append({"kind": "gas", "reach": detail.spots[0] if not (detail.spots as Array).is_empty() else 90.0, "age": 0.0, "life": 0.8, "tint": row.tint})
				"kulak":
					_fx.append({"kind": "ring", "x": yol.x, "reach": 130.0, "age": 0.0, "life": 0.35, "tint": Color("e8f4ff")})
		&"twice":
			if detail.head:
				_over_head("BİR DAHA!", W4Yol.ORGANS.kafa.tint, 9)
		&"zap":
			_fx.append({"kind": "zap", "path": detail.path, "age": 0.0, "life": 0.18})
		&"pull":
			for at: float in detail.list:
				_fx.append({"kind": "tongue" if detail.tongue else "rope", "x": at, "age": 0.0, "life": 0.25})
		&"boom":
			_fx.append({"kind": "ring", "x": detail.x, "reach": detail.reach, "age": 0.0, "life": 0.3, "tint": Color("ffb03a") if detail.id == "ates" else Color("f4f0c8")})
			burst(Vector2(_screen(detail.x), GROUND - 10), Color("ffb03a") if detail.id == "ates" else Color("ffb0a0"), 6, 90.0)
			audio.play("w4_iz", 1.3, 120, -10.0)
		&"pet":
			_pet_x = _screen(detail.x) - 16.0
			audio.play("buldok_1", 1.2, 200, -6.0)
		&"hit":
			# Sayılar okunsun: aynı anda en çok birkaç tane, büyükler önce.
			if _hit_age > (0.16 if detail.lucky else 0.24):
				_hit_age = 0.0
				pop(Vector2(_screen(detail.x) + randf_range(-10, 10), GROUND - (78.0 if detail.boss else 38.0) + randf_range(-10, 6)), str(roundi(detail.amount)), Color("ffe066") if detail.lucky else RetroUI.STICKER, 12 if detail.lucky else 9)
		&"dead":
			var row := W4Yol.FOES[detail.kind]
			audio.play("kes_%d" % (randi() % 3), randf_range(0.9, 1.3), 70, -6.0)
			if _corpses.size() < 26 and not row.has("boss"):
				_corpses.append({"row": row.row, "x": detail.x, "y": GROUND + detail.lane, "push": randf_range(-30, 90), "spin": randf_range(-9, 9), "age": 0.0, "life": 0.9})
			if detail.elite != "":
				audio.play("nakavt")
				jolt(5.0)
				burst(Vector2(_screen(detail.x), GROUND - 30), RetroUI.ACCENT_AMBER, 30, 200.0)
		&"react":
			var row := W4Yol.REACTIONS[detail.key]
			if _react_age > 0.45:
				_react_age = 0.0
				pop(Vector2(_screen(detail.x), GROUND - 54), row.name, W4Yol.SOLES[str(detail.key).get_slice("+", 0)].tint, 11)
			audio.play("sok", randf_range(0.9, 1.2), 260, -9.0)
			burst(Vector2(_screen(detail.x), GROUND - 14), W4Yol.SOLES[str(detail.key).get_slice("+", 1)].tint, 6, 110.0)
		&"lid":
			audio.play("w4_kapak")
			pop(Vector2(_screen(detail.x), GROUND - 50), "KAPAK DÜŞTÜ", RetroUI.STICKER, 9)
		&"blast":
			audio.play("w4_sis")
			jolt(4.0)
			_fx.append({"kind": "ring", "x": detail.x, "reach": 58.0, "age": 0.0, "life": 0.35, "tint": Color("ff6b2c")})
			burst(Vector2(_screen(detail.x), GROUND - 14), Color("ff8a3a"), 18, 190.0)
		&"birth":
			audio.play("gol_hop", 0.7)
			pop(Vector2(_screen(detail.x), GROUND - 70), "İKİZ!", FREAK_TINT, 11)
		&"theft":
			audio.play("w4_calindi")
			pop(Vector2(_screen(detail.x), GROUND - 50), "-%d" % detail.amount, RetroUI.ACCENT_RED, 13)
		&"robbed":
			pop(Vector2(600, GROUND - 60), "KAÇTI", RetroUI.ACCENT_RED, 11)
		&"pay":
			audio.play("para", randf_range(0.95, 1.1), 60)
			_fx.append({"kind": "lace", "from": Vector2(_screen(detail.x), GROUND - 16), "age": 0.0, "life": 0.55, "amount": detail.amount})
		&"heal":
			if detail.amount >= 1.5:
				_over_head("+%d" % roundi(detail.amount), RetroUI.ACCENT_GREEN, 10)
		&"struck":
			_hurt = 1.0
			if detail.amount >= 1.0:
				audio.play("vur", randf_range(0.9, 1.1), 160, -4.0)
				jolt(minf(6.0, 1.0 + detail.amount / yol.most_hp * 40.0))
				_over_head("-%d" % roundi(detail.amount), RetroUI.ACCENT_RED, 11)
		&"blocked":
			audio.play("siper")
			_over_head(detail.how, RetroUI.SHIELD_BLUE, 11)
		&"level":
			audio.play("basamak")
			burst(hero, RetroUI.ACCENT_AMBER, 16, 150.0)
		&"offer":
			_card_age = 0.0
			if detail.has("guest"):
				audio.play("w4_hami")
				_said = randi() % 2
				hush()
				_once("ortak" if yol.offer[0].type == "duo" else "hami")
			else:
				audio.play("gorev")
				_once("kart", true)
		&"grew":
			_sprout(detail.id)
			_over_head("%s%s" % [W4Yol.info(detail.id).name, "" if detail.lv == 1 else "  Sv.%d" % detail.lv], W4Yol.info(detail.id).tint, 13)
		&"evolve":
			_sprout(detail.id)
			_big_news("HUY DEĞİŞTİRDİ", W4Yol.EVOLVED[detail.id].name, W4Yol.EVOLVED[detail.id].text, "w4_ikon", 16 + W4Yol.ORDER.find(detail.id))
			_once("olgun")
		&"fuse":
			_sprout(detail.id)
			audio.play("karisim")
			_big_news("KAYNAŞTI", W4Yol.FUSED[detail.id].name, W4Yol.FUSED[detail.id].text, "w4_ikon", 32 + W4Yol.FUSE_ORDER.find(detail.id))
		&"talent":
			audio.play("w4_buyu", 0.8)
			_over_head(W4Yol.TALENTS[detail.id].name, RetroUI.ACCENT_AMBER, 13)
		&"freak":
			_show("ARTIK: " + W4Yol.FREAK[detail.at], "Büyüdün, sert vuruyorsun. Yoldakiler de fark etti.")
			audio.play("w4_ani", 1.2, 100, -4.0)
			jolt(5.0)
		&"drop":
			audio.play("w4_dustu")
			_fx.append({"kind": "loot", "item": detail.item, "from": Vector2(_screen(detail.x), GROUND - 12), "age": 0.0, "life": 0.7})
			_once("raf")
		&"ate":
			audio.play("gol_ham", 1.2, 120, -4.0)
			_mouth = 0.3
		&"worn":
			audio.play("w4_giy")
			burst(hero, W4Yol.RARITY[detail.item.rar].tint, 14, 130.0)
			_over_head(W4Yol.item_name(detail.item), W4Yol.RARITY[detail.item.rar].tint, 11)
		&"plus":
			audio.play("w4_giy", 1.0 + 0.1 * mini(5, detail.item.plus))
			burst(hero, RetroUI.ACCENT_AMBER, 14, 130.0)
			_over_head(W4Yol.item_name(detail.item), Color("ffe066"), 12)
		&"weapon_evolved":
			_big_news("SİLAH HUY DEĞİŞTİRDİ", W4Yol.ITEMS[detail.item.id].evo, W4Yol.ITEMS[detail.item.id].evo_text, "w4_esya", W4Yol.ITEM_ORDER.find(detail.item.id))
		&"cursed":
			audio.play("ret")
			_over_head("LANETLİ, ÇIKMIYOR", RetroUI.ACCENT_RED, 11)
		&"meet":
			_last_met = detail.id
			_card_age = 0.0
			hush()
			audio.play("gol_olay")
			if yol.picks.any(func(row: Array) -> bool: return row[2] != ""):
				_once("gizli")
		&"chosen":
			_tale = detail.words
			_tale_age = 0.0
			audio.play("w4_hatira" if detail.need != "" else "al")
		&"chaos":
			_show(W4Yol.CHAOS[detail.id].name, W4Yol.CHAOS[detail.id].text)
			_once(detail.id, true)
			audio.play("gol_olay", 0.8)
			_white = 0.5
			jolt(6.0)
		&"chaos_end":
			if detail.id == "izin":
				jolt(10.0)
				audio.play("w4_bas", 0.7)
				_white = 0.5
				for i in 12:
					_dust(Vector2(randf_range(20, 620), GROUND + 6), 3)
		&"rush":
			_show("İZDİHAM", "Hepsi aynı anda sana bakmak istiyor, Boss kapının arkasında")
			_once("izdiham", true)
			audio.play("boss_ciglik", 1.2)
			jolt(6.0)
		&"elite":
			_show("AZMAN: " + W4Yol.ELITES[detail.sort], {"bagirgan": "Yanındakiler hızlanır", "dogurgan": "Vurdukça doğurur", "dikenli": "Dokunan batar"}[detail.sort])
			_once("azman")
			audio.play("boss_ses", 1.3)
		&"boss":
			_show(W4Yol.FOES[detail.kind].boss, "KABUĞUNU KIR: tepkime yap, %s bulaştır ya da vuruşunu ağzına tıka" % W4Yol.SOLES[yol.road.weak].name)
			_once(detail.kind, true)
			_once("kabuk")
			audio.play("boss_ciglik")
			jolt(8.0)
		&"cast":
			_once("hazir")
			audio.play("cakis_uyari", 0.9, 100)
		&"cast_done":
			audio.play("w4_bas", 0.85, 80, -3.0)
			jolt(4.0)
			_fx.append({"kind": "strike", "what": detail.kind, "age": 0.0, "life": 0.3})
		&"early":
			pop(Vector2(_screen(detail.x) - 30.0, GROUND - 130), "ERKEN!", RetroUI.TEXT_LIGHT, 12)
		&"returned":
			audio.play("w4_iade")
			jolt(9.0)
			_white = 0.6
			pop(Vector2(_screen(detail.x) - 20.0, GROUND - 136), "AĞZINA TIKADIN!", RetroUI.ACCENT_GREEN, 16)
			burst(Vector2(_screen(detail.x), GROUND - 60), Color("ff9ad4") if detail.kind == "balon" else RetroUI.ACCENT_AMBER, 36, 240.0)
		&"form":
			_show(W4Yol.FOES[detail.kind].boss, FORMS[detail.kind][detail.form - 1])
			audio.play("ofke")
			jolt(8.0)
			_white = 0.4
		&"tied":
			audio.play("zincir")
			_over_head("%s BAĞLANDI" % W4Yol.info(detail.id).name, RetroUI.ACCENT_RED, 10)
		&"untied":
			audio.play("zincir_kop", 1.1, 60, -4.0)
		&"stolen":
			audio.play("gol_yut")
			_once("caldi", true)
		&"spit":
			audio.play("gol_firla")
			_over_head("SİLAHIN GERİ", RetroUI.ACCENT_GREEN, 11)
		&"gulp":
			audio.play("w4_yut")
			_once("yuttu", true)
		&"chew":
			audio.play("gol_ham", 0.7)
		&"spat":
			audio.play("gol_firla", 0.9)
			burst(hero, Color("ff9ad4"), 24, 200.0)
		&"yell":
			_roar = 0.5
			audio.play("w4_bagir", randf_range(0.95, 1.08))
			jolt(4.0)
			_fx.append({"kind": "shout", "age": 0.0, "life": 0.45})
		&"mad":
			_roar = 1.0
			_white = 0.8
			audio.play("w4_ani")
			audio.play("w4_bagir", 0.7)
			jolt(12.0)
			_show("UCUBE ANI", "Bütün organlar birden!")
			_fx.append({"kind": "shout", "age": 0.0, "life": 0.6})
		&"calm":
			audio.play("don_biter")
		&"rise":
			_white = 1.0
			audio.play("kalp")
			_show("KALKTIN", {"kalp": "Yedek kalbin çalıştı", "tabut": "Tabuttan kalktın, çevren kanıyor"}.get(detail.how, "BAKİ kasetten geri yükledi"))
		&"fallen":
			audio.play("boss_atil")
			jolt(12.0)
			_white = 1.0
			_fx.append({"kind": "boss", "row": W4Yol.FOES[detail.kind].row, "age": 0.0, "life": 1.2, "x": yol.x + 110.0})
		&"relic":
			audio.play("w4_hatira")
		&"over":
			audio.play("karisim" if detail.won else "cokus")
			hush()
			say(LINES.oldu if not detail.won else LINES.kazandi2 if yol.road.boss == "supurge" else LINES.kazandi)
		&"feint":
			audio.play("w4_kapak", 1.5)
			pop(Vector2(_screen(detail.x) - 30.0, GROUND - 130), "KANDIRDIM!", RetroUI.ACCENT_AMBER, 14)
			_once("kandirdi", true)
		&"peeled":
			audio.play("w4_siyir")
			_over_head("%s RAFA UÇTU" % W4Yol.ITEMS[detail.id].name, RetroUI.ACCENT_RED, 11)
			_fx.append({"kind": "loot", "from": hero, "item": yol.shelf[-1], "age": 0.0, "life": 0.5})
			_once("siyrildi", true)
		&"scoop":
			audio.play("w4_siyir", 0.8)
			jolt(6.0)
			_fx.append({"kind": "sweep", "reach": 150.0, "age": 0.0, "life": 0.3, "tint": Color("e8f0ff")})
		&"foam":
			audio.play("w4_sis", 0.8)
			for i in 7:
				_fx.append({"kind": "puff", "x": yol.x - 150.0 + i * 70.0, "reach": 46.0, "age": 0.0, "life": 0.7 + 0.05 * i, "tint": Color("f4faff")})
			_once("kopurdu", true)
		&"socks":
			audio.play("w4_yut", 0.8)
			pop(Vector2(_screen(detail.x) - 20.0, GROUND - 130), "GLUK! +%d" % detail.count, RetroUI.ACCENT_RED, 15)
			_once("corap", true)
		&"starved":
			audio.play("w4_iade", 0.8)
			pop(Vector2(_screen(detail.x) - 20.0, GROUND - 130), "AÇ KALDI", RetroUI.ACCENT_GREEN, 16)
		&"choked":
			audio.play("w4_kir", 1.2)
			jolt(9.0)
			burst(Vector2(_screen(detail.x), GROUND - 60), RetroUI.ACCENT_AMBER, 40, 260.0)
			pop(Vector2(_screen(detail.x) - 20.0, GROUND - 130), "BOMBAYI YUTTU!", RetroUI.ACCENT_GREEN, 16)
			_once("afiyet", true)
		&"sucked":
			audio.play("w4_supur")
			_over_head("%s HEDİYELERİ ÇEKİLDİ" % W4Bilgi.PATRONS[detail.id].theme, RetroUI.ACCENT_RED, 11)
			_once("cekti", true)
		&"unsucked":
			audio.play("gol_firla", 1.1)
			_over_head("HEDİYELER GERİ GELDİ", RetroUI.ACCENT_GREEN, 11)
		&"dusty":
			audio.play("w4_supur", 0.6)
			jolt(9.0)
			burst(Vector2(320, 200), Color("b8b0a8"), 60, 260.0)
			_once("tozlu", true)


const FORMS := {
	"cekecek": ["CEKETİNİ ÇIKARDI: artık numara yapıyor", "MONOKLÜ ÇATLADI: iki elle kaşıklıyor"],
	"makine": ["ANA YIKAMA, 90 DERECE: sürüyü yutuyor", "SIKMA 1400 DEVİR: yerinde duramıyor"],
	"supurge": ["TORBA DOLDU: her an patlar", "TURBO: fişi kim taktı?"],
	"dugum": ["DÜĞÜM KIZDI: üç kırbaç, iki düğüm", "ÇÖZÜLDÜ: artık durduramıyor kendini"], "sakiz": ["SAKIZ ACIKTI: silahına bakıyor", "SAKIZ KENDİNİ KAYBETTİ: sıradaki lokma sensin"], "soltek": ["KISKANDI: sende ne varsa istiyor", "O DA UCUBE OLDU"]}


func _sprout(id: String) -> void:
	audio.play("w4_buyu", randf_range(0.95, 1.1))
	burst(Vector2(HERO, GROUND - 60), W4Yol.info(id).tint, 26, 180.0)
	jolt(4.0)
	for organ in yol.organs:
		if organ.id == id:
			organ.pulse = 0.5


func _big_news(title: String, head: String, words: String, sheet: String, frame: int) -> void:
	_news.append({"title": title, "head": head, "words": words, "sheet": sheet, "frame": frame, "age": 0.0, "life": 2.6})
	_white = 0.6
	audio.play("buyuk_surum")
	jolt(6.0)


func _dust(at: Vector2, count := 2) -> void:
	for i in count:
		if _bits.size() < 180:
			_bits.append({"at": at + Vector2(randf_range(-6, 6), 0), "vel": Vector2(randf_range(-40, 20), randf_range(-50, -10)), "text": "", "tint": [Color("d8d4e0"), Color("9a6a44"), Color("8a7ab0")][yol.place], "age": 0.0, "life": 0.3, "size": randi_range(1, 3)})


func _screen(world_x: float) -> float:
	return HERO + world_x - _seen_x


# ---------------------------------------------------------------- girdi

func _road_area(i: int) -> Rect2:
	return Rect2(12.0 + i * 208.0, 70, 200, 232)


## Organ ve hatıra kartı yan yana, haminin hediyesi alt alta dizilir.
func _card_area(i: int) -> Rect2:
	var count := yol.offer.size()
	if yol.guest != "":
		return Rect2(204, 124 + i * 58, 424, 50)
	return Rect2(320.0 - (count * 142.0 - 8.0) * 0.5 + i * 142.0, 48, 134, 128)


func _pick_area(i: int) -> Rect2:
	return Rect2(206, 136 + i * 42, 392, 36)


func _shelf_area(i: int) -> Rect2:
	return Rect2(474 + i * 41, 316, 37, 37)


func _shout_area() -> Rect2:
	return Rect2(380, 318, 86, 32)


func _pick(i: int) -> void:
	if i < yol.offer.size() and _card_age > 0.25:
		yol.take(yol.offer[i])


func _turn_to(i: int) -> void:
	if i < yol.roads.size() and _card_age > 0.25:
		audio.play("ileri")
		hush()
		yol.pick_road(i)


func _choose(i: int) -> void:
	if i < yol.picks.size() and _card_age > 0.25:
		yol.choose(i)


func _shout() -> void:
	if not yol.shout() and yol.state == "yol":
		audio.play("ret", 1.2, 200)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if not event.pressed or event.echo:
			return
		var number: int = event.physical_keycode - KEY_1
		if event.is_action_pressed(&"w3_jump"):
			if yol.state == "koy" and not _book:
				_go()
			else:
				_shout()
		elif event.is_action_pressed(&"w3_act"):
			_faster()
		elif number >= 0 and number < 5:
			match yol.state:
				"catal":
					_turn_to(number)
				"sec":
					_pick(number)
				"olay":
					_choose(number)
				"yol":
					yol.wear(number)
		return
	if not event is InputEventMouseButton:
		return
	var at := view.get_local_mouse_position()
	var home := yol.state == "koy" and not _book
	if home and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		town.release(at)
	if not event.pressed:
		return
	if home and event.button_index == MOUSE_BUTTON_RIGHT:
		town.cancel()
	if event.button_index == MOUSE_BUTTON_RIGHT and yol.state == "yol":
		for i in yol.shelf.size():
			if _shelf_area(i).has_point(at):
				yol.eat(i)
				return
	if event.button_index != MOUSE_BUTTON_LEFT:
		return
	for i in range(_hot.size() - 1, -1, -1):
		if (_hot[i].area as Rect2).has_point(at):
			(_hot[i].act as Callable).call()
			return
	if home:
		town.press(at)


func _go() -> void:
	hush()
	town.cancel()
	audio.play("ileri")
	_tale_age = 99.0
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
		town.draw()
		if _book:
			_draw_book()
		return
	_draw_land(yol.place, _seen_x)
	_draw_pools()
	_draw_foes()
	_draw_air()
	if yol.chaos == "karanlik":
		_draw_dark()
	var look := {}
	if yol.state == "sec":
		for i in yol.offer.size():
			if _card_area(i).has_point(mouse) and yol.offer[i].type in ["organ", "fuse"]:
				look = yol.offer[i]
	if yol.ghost or yol.house("tek") > 0.0:
		var tint := Color(0.75, 0.6, 1.0) if yol.house("tek") > 0.0 else Color(0.7, 0.75, 0.8, 0.8)
		draw_hero(Vector2(HERO - 62.0, GROUND + 2), 0.85, [], {"el": yol.worn.el} if yol.worn.has("el") else {}, tint, _step + 1.4, _swing - 0.1, {}, "tek")
	if yol.pet:
		_pet_x = move_toward(_pet_x, HERO - 40.0, 3.0)
		stamp("w4_olay", 3, Vector2(_pet_x, GROUND + 8 - 3.0 * absf(sin(clock * 9.0))), 0.62, true)
	if yol.gulp <= 0.0 and yol.state != "sec":
		_draw_me()
	_draw_shots()
	_draw_fx()
	draw_bits()
	if _white > 0.0:
		view.draw_rect(Rect2(-10, -10, 660, 380), Color(1, 0.97, 0.88, _white * 0.55))
	_draw_top()
	_draw_gifts()
	if yol.state != "son":
		_draw_bottom()
	_draw_news()
	var boss := yol.the_boss()
	if yol.state == "yol" and not boss.is_empty() and not boss.cast.is_empty():
		_draw_cast(boss.cast)
	match yol.state:
		"catal":
			_draw_fork()
		"sec" when yol.guest != "":
			_draw_visit()
		"sec":
			_draw_cards(look)
		"olay":
			_draw_event()
		"son":
			_draw_over()
	if yol.state == "yol" and _news.is_empty() and yol.mad <= 0.0:
		# Boss sağda durur: baloncuk onun önünü kapatmasın diye sola geçer.
		bubble(Vector2(HERO + 34, 142) if yol.the_boss().is_empty() else Vector2(26, 152), 190.0)
	elif yol.state == "catal":
		stamp("w4_tek", 2 if _mouth > 0.05 else 0, Vector2(34, 356), 0.85)
		bubble(Vector2(64, 336), 400.0)
	elif yol.state == "sec" and _news.is_empty():
		bubble(Vector2(8, 196) if yol.guest == "" else Vector2(120, 336), 210.0 if yol.guest == "" else 340.0)
	elif yol.state == "son":
		bubble(Vector2(60, 306), 340.0)
	_draw_tip()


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


func _draw_pools() -> void:
	for pool in yol.pools:
		var fade := clampf(pool.life * 2.0, 0.0, 1.0)
		var tint := Color("8a5a34") if pool.hit.sole == "camur" else Color("8aa83a")
		var mid := Vector2(_screen(pool.x), GROUND + 10)
		view.draw_set_transform(mid, 0.0, Vector2(1.0, 0.2))
		view.draw_circle(Vector2.ZERO, pool.reach + 3.0, Color(RetroUI.INK_BLACK, 0.5 * fade))
		view.draw_circle(Vector2.ZERO, pool.reach, Color(tint, 0.75 * fade))
		view.draw_circle(Vector2(-pool.reach * 0.2, -8), pool.reach * (0.45 + 0.1 * sin(clock * 6.0)), Color(tint.lightened(0.4), 0.6 * fade))
		view.draw_set_transform(Vector2.ZERO)
	for kid in yol.babies:
		var hop := absf(sin(kid.age * 13.0)) * 7.0
		stamp("w4_yavru", (2 if kid.two else 0) + int(kid.age * 10.0) % 2, Vector2(_screen(kid.x), GROUND + 9 - hop), 1.0, kid.dir < 0.0, Color.WHITE if kid.sole == "" else W4Yol.SOLES[kid.sole].tint.lightened(0.5))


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
		var foot := Vector2(at, GROUND + foe.lane + 3.0)
		var big := 1.9 if foe.elite != "" else 1.0
		if foe.has("mother"):
			stamp("w4_olay", 11, foot + Vector2(0, -4.0 * absf(sin(foe.age * 8.0))), 1.15, false, Color(3, 3, 3) if foe.hurt > 0.0 else Color.WHITE)
			bar(Rect2(foot.x - 26, foot.y - 84, 52, 5), foe.hp / foe.max, RetroUI.ACCENT_RED)
			continue
		view.draw_set_transform(foot, 0.0, Vector2(1.0, 0.3))
		view.draw_circle(Vector2.ZERO, 11.0 * big, Color(0, 0, 0, 0.28))
		view.draw_set_transform(Vector2.ZERO)
		var tilt := 0.18 * sin(clock * 22.0) if foe.stun > 0.0 else 0.0
		if yol.chaos == "izin":
			var up := clampf((W4Yol.CHAOS.izin.time - yol.chaos_left) * 2.0, 0.0, 1.0)
			foot.y -= up * (46.0 + 42.0 * sin(foe.age * 1.3 + foe.seat) + foe.seat)
			tilt = foe.age * (0.9 if foe.seat > 11.0 else -0.9)
		elif row.has("fly"):
			foot.y -= 62.0 + 7.0 * sin(foe.age * 5.0) + foe.seat * 0.8 - (24.0 if foe.act > 0.0 else 0.0)
		elif foe.kind == "kurbaga" or yol.chaos == "dugun":
			foot.y -= 10.0 * absf(sin(foe.age * 5.0))
			tilt = 0.25 * sin(foe.age * 5.0) if yol.chaos == "dugun" else tilt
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
		match foe.huy:
			"hayalet":
				tint.a = 0.95 if yol.sick(foe) else 0.42 + 0.1 * sin(clock * 5.0 + foe.seat)
			"ofkeli":
				if foe.hp < foe.max * 0.5 and foe.hurt <= 0.0:
					tint = Color(1.5, 0.55, 0.45)
					foot.x += randf_range(-1.0, 1.0)
			"zirhli":
				if foe.hurt <= 0.0:
					tint = tint * Color(0.78, 0.86, 1.05)
			"gazli":
				view.draw_circle(foot + Vector2(0, -16.0 * big), (17.0 + 2.0 * sin(foe.age * 6.0)) * big, Color(W4Bilgi.HUYS.gazli.tint, 0.22))
		var lean := -6.0 if foe.act > 0.0 else 0.0
		var left: bool = (foe.x > yol.x) != (foe.flee > 0.0)
		var frame: int = row.row * 4 + (3 if foe.act > 0.0 else int(foe.age * 8.0) % 3)
		stamp("w4_dusman", frame, foot + Vector2(lean if left else -lean, 0), big, not left, tint, tilt)
		if foe.stun > 0.0 and yol.chaos != "izin":
			for i in 2:
				view.draw_circle(foot + Vector2(cos(clock * 7.0 + i * PI) * 9.0, -36.0 * big + sin(clock * 7.0 + i * PI) * 3.0), 1.8, RetroUI.ACCENT_AMBER)
		if foe.lid > 0:
			bar(Rect2(foot.x - 12, foot.y - 47, 24, 3), foe.lid / 9.0, Color("c0c8dc"))
		if foe.cut > 0.0:
			view.draw_rect(Rect2(foot + Vector2(-1.0 + 4.0 * sin(foe.age * 9.0), -14.0 + fmod(foe.age * 30.0, 14.0)), Vector2(2, 3)), W4Bilgi.PATRONS.vampir.tint)
		if foe.huy != "":
			_draw_huy(foe, foot, big, left)
		if foe.elite != "":
			var crown := foot + Vector2(0, -74)
			view.draw_colored_polygon(PackedVector2Array([crown + Vector2(-11, 7), crown + Vector2(-13, -6), crown + Vector2(-5, 0), crown + Vector2(0, -9), crown + Vector2(5, 0), crown + Vector2(13, -6), crown + Vector2(11, 7)]), RetroUI.INK_BLACK)
			view.draw_colored_polygon(PackedVector2Array([crown + Vector2(-9, 5), crown + Vector2(-10, -3), crown + Vector2(-4, 2), crown + Vector2(0, -5), crown + Vector2(4, 2), crown + Vector2(10, -3), crown + Vector2(9, 5)]), RetroUI.ACCENT_AMBER)
			text(foot + Vector2(0, -86), "GELİN" if foe.has("bride") else W4Yol.ELITES[foe.elite], FREAK_TINT, 9, true)
			bar(Rect2(foot.x - 26, foot.y + 6, 52, 4), foe.hp / foe.max, RetroUI.ACCENT_RED)
		elif foe.kind in ["duba", "camur", "dolap", "kutu", "hirsiz", "kapak"] and foe.hp < foe.max:
			bar(Rect2(foot.x - 12, foot.y - 42, 24, 3), foe.hp / foe.max, RetroUI.ACCENT_RED)


## Huyun işareti tepede durur; kalkan önde, sabun köpüğü çevrededir.
func _draw_huy(foe: Dictionary, foot: Vector2, big: float, left: bool) -> void:
	var i := W4Bilgi.HUY_ORDER.find(foe.huy)
	var top := foot + Vector2(0, -40.0 * big - (12.0 if foe.elite != "" else 0.0))
	match foe.huy:
		"kalkanli":
			if foe.guard:
				W3Art.stamp(view, "w4_huy", i, foot + Vector2(-13.0 if left else 13.0, -16.0) * big, W3Art.PX * 1.05 * big)
			return
		"sabunlu":
			for k in 3:
				view.draw_arc(foot + Vector2(sin(foe.age * 2.0 + k * 2.1) * 13.0, -8.0 - fmod(foe.age * 14.0 + k * 11.0, 34.0)) * big, 3.0 + k, 0.0, TAU, 10, Color(1, 0.85, 1, 0.8), 1.0)
		"hemsire":
			view.draw_arc(foot + Vector2(0, -2), 26.0 + 8.0 * fmod(foe.age, 1.0), PI, TAU, 14, Color(RetroUI.ACCENT_GREEN, 1.0 - fmod(foe.age, 1.0)), 1.0)
	W3Art.stamp(view, "w4_huy", i, top, W3Art.PX * (0.62 if foe.elite == "" else 0.9))


## Havanın perdesi: yağmur çizgisi, sis bandı, sıcak titremesi. Oyuncunun önünü tamamen kapatmaz.
func _draw_air() -> void:
	match yol.road.hava:
		"yagmur", "firtina":
			view.draw_rect(Rect2(-10, -10, 660, 330), Color(0.1, 0.16, 0.4, 0.2 if yol.road.hava == "yagmur" else 0.34))
			for i in 46:
				var fall := fposmod(i * 71.0 + clock * (430.0 + i % 7 * 26.0), 300.0)
				var at := Vector2(fposmod(i * 137.0 - fall * 0.35 - _seen_x * 0.5, 680.0) - 20.0, fall)
				view.draw_line(at, at + Vector2(-4, 12), Color(0.7, 0.85, 1.0, 0.5), 1.0)
				if fall > 262.0:
					view.draw_arc(Vector2(at.x, 266.0 + i % 9 * 4.0), 3.0, PI, TAU, 5, Color(0.8, 0.9, 1.0, 0.5), 1.0)
		"sicak":
			view.draw_rect(Rect2(-10, -10, 660, 330), Color(1.0, 0.5, 0.1, 0.13 + 0.03 * sin(clock * 2.0)))
			for i in 7:
				var last := Vector2(fposmod(i * 97.0 - _seen_x, 700.0) - 30.0, 250.0)
				for k in 6:
					var next := Vector2(last.x + sin(clock * 5.0 + k * 1.3 + i) * 5.0, last.y - 11.0)
					view.draw_line(last, next, Color(1.0, 0.85, 0.5, 0.32 - k * 0.05), 2.0)
					last = next
		"sis":
			for i in 5:
				var wave := 18.0 * sin(clock * 0.5 + i * 1.7)
				view.draw_rect(Rect2(-10, 90.0 + i * 36.0 + wave, 660, 30), Color(0.85, 0.88, 0.95, 0.13))
			for i in 10:
				view.draw_rect(Rect2(410.0 + i * 24.0, -10, 260, 330), Color(0.8, 0.84, 0.92, 0.1))
				view.draw_rect(Rect2(-10, -10, 150.0 - i * 15.0, 330), Color(0.8, 0.84, 0.92, 0.08))
		"ruzgar":
			for i in 12:
				var run := fposmod(i * 113.0 + clock * (520.0 + i % 4 * 90.0), 820.0) - 90.0
				var y := 70.0 + i * 16.0 + 6.0 * sin(clock * 3.0 + i)
				view.draw_line(Vector2(run, y), Vector2(run + 44.0, y - 2.0), Color(1, 1, 1, 0.35), 1.5)
				if i % 4 == 0:
					view.draw_rect(Rect2(run + 60.0, y + 10.0 * sin(clock * 6.0 + i), 5, 3), Color("8ac84a"))
		"cop":
			for i in 5:
				stamp("w4_hava", 6, Vector2(fposmod(i * 173.0 - _seen_x, 760.0) - 60.0, GROUND + 2.0), 1.0 + 0.2 * (i % 2))
				for k in 2:
					view.draw_circle(Vector2(fposmod(i * 173.0 - _seen_x, 760.0) - 60.0 + 8.0 * sin(clock * 3.0 + k * 2.0), GROUND - 34.0 - fmod(clock * 14.0 + k * 13.0, 26.0)), 3.0, Color(0.7, 0.9, 0.3, 0.4))


## Elektrik kesik: yalnız gözler görünür.
func _draw_dark() -> void:
	var fade := clampf((W4Yol.CHAOS.karanlik.time - yol.chaos_left) * 2.0, 0.0, 1.0) * clampf(yol.chaos_left * 2.0, 0.0, 1.0)
	view.draw_rect(Rect2(-10, -10, 660, 380), Color(0.02, 0.01, 0.06, 0.9 * fade))
	for i in 4:
		view.draw_circle(Vector2(HERO, GROUND - 50), 92.0 - i * 20.0, Color(1.0, 0.85, 0.5, 0.05 * fade))
	for foe in yol.foes:
		var fly: bool = W4Yol.FOES[foe.kind].has("fly")
		var at := Vector2(_screen(foe.x), GROUND + foe.lane - (88.0 if fly else 26.0) - (26.0 if foe.elite != "" else 0.0))
		if fmod(foe.age, 2.3) > 0.12:
			for d: float in [-4.0, 4.0]:
				view.draw_circle(at + Vector2(d, 0), 3.0, Color("ffe066") if foe.hurt <= 0.0 else RetroUI.ACCENT_RED)
				view.draw_circle(at + Vector2(d - 1.0, 0), 1.2, RetroUI.INK_BLACK)


func _draw_boss(foe: Dictionary) -> void:
	var row := W4Yol.FOES[foe.kind]
	var cast: Dictionary = foe.cast
	var part: float = 1.0 - cast.wait / cast.max if not cast.is_empty() else 0.0
	var foot := Vector2(_screen(foe.x) + 26.0 - foe.act * 46.0 + part * 14.0, GROUND + 10)
	var frame: int = row.row * 4 + (1 if not cast.is_empty() else 2 if foe.act > 0.0 or yol.gulp > 0.0 else 3 if foe.form > 0 else 0)
	var big: float = 1.0 + 0.08 * foe.form + (0.35 if foe.mad > 0.0 else 0.0)
	view.draw_set_transform(foot, 0.0, Vector2(1.0, 0.2))
	view.draw_circle(Vector2.ZERO, 58.0 * big, Color(0, 0, 0, 0.35))
	view.draw_set_transform(Vector2.ZERO)
	var tint := Color(1.8, 1.7, 1.7) if foe.hurt > 0.0 and int(clock * 30.0) % 2 == 0 else Color("ffc8a8") if foe.burn > 0.0 else Color.WHITE
	# ÇAMAŞIR ANA tepene atlar; sıkmada ve son hâlinde yerinde duramaz.
	if cast.get("kind", "") == "zipla":
		foot.y -= 100.0 * sin(clampf((part - 0.55) / 0.45, 0.0, 1.0) * PI)
	elif foe.kind == "makine" and (cast.get("kind", "") == "sikma" or foe.form == 2):
		foot.x += 3.0 * sin(clock * 47.0)
	var tilt := 0.05 * sin(clock * (18.0 if foe.stun > 0.0 else 2.5 + 2.0 * foe.form)) + part * 0.12
	var bob := Vector2(randf_range(-1, 1) * part * 2.0, 2.0 * sin(clock * 5.0))
	# SOL TEK sende ne varsa onda da çıkarır.
	var copies: Array[Dictionary] = []
	if foe.kind == "soltek":
		if foe.mad > 0.0 or foe.form == 2:
			copies.assign(yol.organs)
		elif foe.copy != "":
			copies.assign(yol.organs.filter(func(organ: Dictionary) -> bool: return organ.id == foe.copy))
	var head := foot + Vector2(0, -58.0 * big)
	for behind: bool in [true, false]:
		for organ in copies:
			if (organ.id in BEHIND) == behind:
				view.draw_set_transform(head + bob, tilt, Vector2(-1.35, 1.35) * big)
				W3Art.stamp(view, "w4_ucube", organ_frame(organ.id, organ.lv), Vector2(0, 6.0 * sin(clock * 9.0) * float(foe.act > 0.0)), W3Art.PX, Color(0.85, 0.7, 1.0))
				view.draw_set_transform(Vector2.ZERO)
		if behind:
			stamp(_boss_sheet(row.row), frame % 12, foot + bob, big, false, tint, tilt)
	# Kabuk: kalan her parça gövdenin bir yerinde durur, kırıldıkça altı görünür.
	for i in int(foe.shell):
		var turn := i * 2.4 + 0.5
		var far := 0.45 + 0.55 * float(i % 3) * 0.5
		# SÜPÜRGE'nin gövdesi sağdadır, boynu boşta kalmasın.
		var mid := Vector2(18.0, -42.0) if foe.kind == "supurge" else Vector2(-4.0, -52.0)
		var spot := foot + bob + (mid + Vector2(cos(turn), sin(turn)) * 40.0 * far) * big
		view.draw_set_transform(spot, turn, Vector2.ONE)
		W3Art.stamp(view, "w4_kabuk", 2 + i % 3, Vector2.ZERO, W3Art.PX * 0.92 * big, tint)
		view.draw_set_transform(Vector2.ZERO)
	if foe.open > 0.0:
		view.draw_arc(foot + Vector2(0, -52.0 * big), 58.0 * big + 3.0 * sin(clock * 16.0), -PI * 0.5, -PI * 0.5 + TAU * foe.open / W4Yol.OPEN, 30, Color("ffe066", 0.8), 3.0)
	if yol.gulp > 0.0:
		var belly := foot + Vector2(-6, -34)
		view.draw_circle(belly, 27.0 + 5.0 * sin(clock * 16.0), Color("ff9ad4"))
		view.draw_set_transform(belly, sin(clock * 11.0) * 0.6, Vector2.ONE * 0.6)
		W3Art.stamp(view, "w4_tek", 4, Vector2.ZERO, W3Art.PX)
		view.draw_set_transform(Vector2.ZERO)
	if foe.bubble > 0.0:
		var size := 14.0 + 40.0 * part
		var mid := foot + Vector2(-52.0 - size * 0.5, -50.0)
		view.draw_circle(mid, size + 2.0, RetroUI.INK_BLACK)
		view.draw_circle(mid, size, Color("ff9ad4"))
		view.draw_circle(mid + Vector2(-size, -size) * 0.35, size * 0.2, Color("ffe8f8"))
		bar(Rect2(mid.x - 26, mid.y - 3, 52, 5), foe.bubble / (foe.max * 0.03), RetroUI.STICKER)
	if not foe.stolen.is_empty():
		_item(foe.stolen.id, foot + Vector2(-10, -42 + 3.0 * sin(clock * 16.0)), 1.0)
	# Emme: her şey ağza doğru akar.
	if cast.get("kind", "") in ["vakum", "coraplar"] or (foe.mad > 0.0 and foe.wild == "turbo"):
		var mouth := foot + (Vector2(-48, -22) if foe.kind == "supurge" else Vector2(-6, -38))
		for i in 12:
			var t := fposmod(clock * 1.9 + i * 0.37, 1.0)
			var from := Vector2(mouth.x - 190.0 - i % 3 * 26.0, GROUND - 6.0 - i * 9.0)
			var at := from.lerp(mouth, t * t)
			view.draw_line(at, from.lerp(mouth, minf(1.0, t * t + 0.07)), Color(1, 1, 1, 0.65 * t), 2.0)
	# Gökten dev bir sol tek iner.
	if cast.get("kind", "") == "dus":
		stamp("w4_boss", 8, Vector2(HERO, lerpf(-40.0, GROUND - 60.0, pow(part, 3.0))), 0.8)


## İlk üç Boss w4_boss, sonraki üçü w4_boss2 sayfasındadır (her birinin dört karesi).
static func _boss_sheet(row: int) -> String:
	return "w4_boss" if row < 3 else "w4_boss2"


## Boss'un hazırladığı vuruş: çubuk dolar, sonundaki yeşil pay BAĞIR'ın vaktidir.
func _draw_cast(cast: Dictionary) -> void:
	var part: float = 1.0 - cast.wait / cast.max
	var now: bool = cast.wait <= W4Yol.PERFECT
	var area := Rect2(504, 72, 124, 12)
	var green: float = area.size.x * W4Yol.PERFECT / cast.max
	text(Vector2(area.get_center().x, area.position.y - 5), W4Yol.CASTS[cast.kind].name, RetroUI.ACCENT_RED if not now else RetroUI.ACCENT_GREEN, 11, true)
	view.draw_rect(area.grow(2.0), RetroUI.INK_BLACK)
	view.draw_rect(area, RetroUI.HEADER_DARK)
	view.draw_rect(Rect2(area.end.x - green, area.position.y, green, area.size.y), RetroUI.PEN_GREEN)
	view.draw_rect(Rect2(area.position, Vector2(area.size.x * part, area.size.y)), RetroUI.ACCENT_GREEN if now else RetroUI.ACCENT_RED)
	view.draw_rect(Rect2(area.position.x + area.size.x * part - 1.0, area.position.y - 2, 3, area.size.y + 4), RetroUI.STICKER)
	if now and (yol.yell <= 0.0 or yol.rage >= 1.0):
		text(Vector2(area.get_center().x, 104), "[%s] ŞİMDİ!" % W3Lines.key_name("w3_jump"), RetroUI.STICKER if int(clock * 14.0) % 2 == 0 else RetroUI.ACCENT_GREEN, 15, true, 5)


# ---------------------------------------------------------------- çizim: kahraman

static func organ_frame(id: String, lv: int) -> int:
	if W4Yol.FUSED.has(id):
		return 32 + W4Yol.FUSE_ORDER.find(id)
	return W4Yol.ORDER.find(id) + (16 if lv >= 3 else 0)


func _item(id: String, at: Vector2, zoom := 1.0, tint := Color.WHITE) -> void:
	var i := W4Yol.ITEM_ORDER.find(id)
	if i < 15:
		W3Art.stamp(view, "w4_esya", i, at, W3Art.PX * zoom, tint)
	else:
		W3Art.stamp(view, "w4_ayakkabi", [1, 3, 7][i - 15], at, W3Art.PX * zoom, tint)


func _draw_me(look := {}) -> void:
	var foot := Vector2(HERO + yol.x - _seen_x, GROUND + 5)
	var tint := Color.WHITE
	if yol.mad > 0.0:
		var hue := fposmod(clock * 1.4, 1.0)
		for i in 3:
			view.draw_circle(foot - Vector2(0, 58.0 * _size), (46.0 + i * 13.0 + 5.0 * sin(clock * 14.0)) * _size, Color(Color.from_hsv(hue, 0.7, 1.0), 0.13))
		tint = Color.from_hsv(hue, 0.25, 1.15)
	elif _hurt > 0.6:
		tint = Color(1.6, 0.7, 0.7)
	elif yol.glue > 0.0:
		tint = Color("ffb0e0")
	if yol.chaos == "izin":
		foot.y -= 8.0 + 6.0 * sin(clock * 2.0)
	draw_hero(foot, _size, yol.organs, yol.worn, tint, _step, _swing, look)
	if yol.shield > 0.5:
		view.draw_arc(foot - Vector2(0, 58.0 * _size), 52.0 * _size, 0.0, TAU, 26, Color(W4Bilgi.PATRONS.vampir.tint, 0.55), 2.0)
	if yol.gate or yol.stomp > 0.0:
		view.draw_arc(foot - Vector2(0, 58.0 * _size), 57.0 * _size, 0.0, TAU, 26, Color(RetroUI.SHIELD_BLUE, 0.75), 2.0 if yol.stomp <= 0.0 else 4.0)
	if yol.scream > 0.0:
		text(foot + Vector2(0, -128.0 * _size), "ŞANSLI!", RetroUI.ACCENT_AMBER, 10, true)
	if yol.baby:
		W3Art.stamp(view, "w4_olay", 5, foot + Vector2(-34, -62) * _size, W3Art.PX * 0.55 * _size)
	if yol.mad > 0.0:
		bar(Rect2(foot.x - 30, foot.y + 8, 60, 4), yol.mad / (W4Yol.MAD + (4.0 if "volan" in yol.relics else 0.0)), FREAK_TINT)


## Ayakları foot'ta duran ucube. Organlar gövdeyle aynı tuvalde olduğu için üst üste konur. look: kartın önizlemesi.
func draw_hero(foot: Vector2, zoom: float, organs: Array, worn: Dictionary, tint := Color.WHITE, step := 0.0, swing := 9.0, look := {}, who := "") -> void:
	var px := W3Art.PX
	var self_at := W4Bilgi.HERO_ORDER.find(who if who != "" else yol.hero)
	var bob := absf(sin(step)) * 3.0
	view.draw_set_transform(foot, 0.0, Vector2(1.0, 0.25))
	view.draw_circle(Vector2.ZERO, 24.0 * zoom, Color(0, 0, 0, 0.3))
	view.draw_set_transform(foot, 0.0, Vector2.ONE * zoom)
	for d: int in [-1, 1]:
		var turn := step + (PI if d > 0 else 0.0)
		var at := Vector2(d * 6.0 + cos(turn) * 7.0, -maxf(0.0, sin(turn)) * 7.0)
		W3Art.stamp(view, "w4_bacak", 1 if sin(turn) > 0.5 else 0, Vector2(d * 5.0 + cos(turn) * 3.0, -16.0 + at.y * 0.6), px, tint)
		if worn.has("ayak"):
			_item(worn.ayak.id, at + Vector2(4, -11), 0.85, tint)
		else:
			W3Art.stamp(view, "w4_ayakkabi", 22, at + Vector2(3, -10), px * 0.8, tint)
	var mid := foot + Vector2(0, (-60.0 - bob) * zoom)
	var lean := 0.04 * sin(step)
	var mine := organs.duplicate()
	if not look.is_empty():
		mine = mine.filter(func(organ: Dictionary) -> bool: return organ.id != look.id and (look.type != "fuse" or organ.id not in W4Yol.FUSED[look.id].from))
		mine.append({"id": look.id, "lv": look.lv if look.type != "fuse" else 3, "pulse": 0.0, "tied": 0.0, "look": true})
	var place := func(shift: Vector2, turn: float, size: Vector2) -> void: view.draw_set_transform(mid + shift.rotated(lean) * zoom, lean + turn, size * zoom)
	var mood := 4 if _roar > 0.0 or yol.mad > 0.0 else 3 if _hurt > 0.4 else 2 if _mouth > 0.05 else 1 if fmod(clock, 3.1) < 0.12 else 0
	# Sıra: arkadakiler, gövde, gövdedekiler, kafa, kafadakiler.
	for layer in 3:
		match layer:
			0:
				if worn.has("sirt"):
					place.call(Vector2(-15, 18), 0.0, Vector2.ONE)
					_item(worn.sirt.id, Vector2.ZERO, 1.15, tint)
			1:
				place.call(Vector2.ZERO, 0.0, Vector2(1.0, 1.0 + 0.03 * sin(step * 2.0)))
				W3Art.stamp(view, "w4_govde", 0, Vector2.ZERO, px, tint)
			2:
				place.call(Vector2.ZERO, 0.0, Vector2.ONE * (1.0 + 0.25 * clampf(_roar, 0.0, 0.5)))
				if self_at > 0:
					W3Art.stamp(view, "w4_kafa", self_at * 5 - 5 + mood, Vector2(2, -18), px, tint)
				else:
					W3Art.stamp(view, "w4_tek", mood, Vector2(2, -18), px, tint)
		for organ: Dictionary in mine:
			if (0 if organ.id in BEHIND else 2 if organ.id in ON_HEAD else 1) != layer:
				continue
			var wild := sin(clock * 4.0 + organ.id.length() * 1.7)
			var beat: float = organ.get("pulse", 0.0)
			var tied: bool = organ.get("tied", 0.0) > 0.0
			var size := Vector2.ONE * (1.0 + beat * 0.7)
			if organ.id == "pervane":
				size.x *= cos(clock * (30.0 if beat > 0.0 else 9.0))
			place.call(Vector2(0, wild * 1.2), wild * 0.03 + beat * 0.25 * sin(clock * 40.0), size)
			var paint := Color(1.25, 1.25, 1.25, 0.65 + 0.35 * sin(clock * 9.0)) if organ.has("look") else Color(0.45, 0.45, 0.5) if tied else tint
			W3Art.stamp(view, "w4_ucube", organ_frame(organ.id, organ.lv), Vector2.ZERO, px, paint)
			if tied:
				W3Art.stamp(view, "w4_sey", 6, Vector2(-14 + 28 * (organ.id.length() % 2), 14), px)
	if worn.has("kafa"):
		var tall: bool = mine.any(func(organ: Dictionary) -> bool: return organ.id in ["goz", "anten", "uydu", "pervane"])
		place.call(Vector2(-9, -47 if tall else -33), -0.12, Vector2.ONE)
		_item(worn.kafa.id, Vector2.ZERO, 0.95, tint)
	# Silah tutan kol.
	var cut := clampf(swing / 0.22, 0.0, 1.0)
	var turn := lerpf(-1.5, 0.35, cut) if cut < 1.0 else 0.35 - 0.2 * sin(step)
	place.call(Vector2(11, 13), turn, Vector2.ONE)
	if worn.has("el"):
		view.draw_set_transform(mid + (Vector2(11, 13) + Vector2(24, 2).rotated(turn)).rotated(lean) * zoom, turn - 0.35 + lean, Vector2.ONE * zoom)
		_item(worn.el.id, Vector2(6, -2), 1.0 + (0.25 if worn.el.plus >= W4Yol.PLUS else 0.0), tint)
		place.call(Vector2(11, 13), turn, Vector2.ONE)
	W3Art.stamp(view, "w4_kol", 0, Vector2.ZERO, px, tint)
	view.draw_set_transform(Vector2.ZERO)


# ---------------------------------------------------------------- çizim: mermi ve gösteri

func _draw_shots() -> void:
	for shot in yol.shots:
		var at := Vector2(_screen(shot.x), GROUND - 34)
		var spin: float = shot.age * 16.0
		if shot.lob:
			at.y -= sin(shot.left / shot.time * PI) * 90.0 - 24.0
		match shot.id:
			"terlik":
				at.y -= 10.0
				view.draw_set_transform(at, spin)
				_item("terlik", Vector2.ZERO, 0.9)
			"diken":
				view.draw_set_transform(at, 0.0 if shot.vel > 0.0 else PI)
				W3Art.stamp(view, "w4_sey", 0, Vector2.ZERO, W3Art.PX * 0.7, Color("f4e8c0"))
			"kemik":
				view.draw_set_transform(at, spin)
				W3Art.stamp(view, "w4_sey", 6, Vector2.ZERO, W3Art.PX * 0.8)
			"ates":
				view.draw_circle(at, 9.0, Color("ff6b2c", 0.5))
				view.draw_circle(at, 6.0, Color("ff9a3a"))
				view.draw_circle(at, 3.0, Color("fff0a0"))
		view.draw_set_transform(Vector2.ZERO)


func _bolt(from: Vector2, to: Vector2) -> void:
	var last := from
	for i in range(1, 6):
		var next := from.lerp(to, i / 5.0) + (Vector2(randf_range(-6, 6), randf_range(-8, 8)) if i < 5 else Vector2.ZERO)
		view.draw_line(last, next, Color("fff080"), 3.0)
		view.draw_line(last, next, Color.WHITE, 1.0)
		last = next


func _draw_fx() -> void:
	var chest := Vector2(HERO, GROUND - 52.0 * _size)
	for one in _fx:
		var t: float = one.age / one.life
		var fade := 1.0 - t
		match one.kind:
			"ring":
				view.draw_set_transform(Vector2(_screen(one.x), GROUND - 4), 0.0, Vector2(1.0, 0.45))
				view.draw_arc(Vector2.ZERO, one.reach * (0.4 + 0.6 * t), 0, TAU, 28, Color(one.tint, fade), 5.0)
				view.draw_set_transform(Vector2.ZERO)
			"ray":
				var eye := Vector2(HERO - 9.0 * _size, GROUND - 92.0 * _size)
				var to := Vector2(_screen(one.x), GROUND - 12)
				view.draw_line(eye, to, Color(one.tint, fade * 0.6), 7.0)
				view.draw_line(eye, to, Color(1, 1, 0.9, fade), 2.5)
				view.draw_circle(to, 10.0 * fade, Color(one.tint, fade))
			"sky":
				var x := _screen(one.x)
				view.draw_rect(Rect2(x - 20.0 * fade, 24, 40.0 * fade, GROUND - 18), Color(one.tint, 0.55 * fade))
				view.draw_rect(Rect2(x - 7.0 * fade, 24, 14.0 * fade, GROUND - 18), Color(1, 1, 0.9, fade))
			"bite":
				var at := Vector2(_screen(one.x), GROUND - 18)
				for d: float in [-1.0, 1.0]:
					var y := at.y + d * (16.0 * fade)
					for i in 5:
						var x := at.x - 16.0 + i * 8.0
						view.draw_colored_polygon(PackedVector2Array([Vector2(x - 4, y), Vector2(x + 4, y), Vector2(x, y - d * 9.0)]), Color(1, 0.97, 0.9, minf(1.0, fade * 2.0)))
			"sweep":
				view.draw_set_transform(Vector2(HERO, GROUND - 18), 0.0, Vector2(1.0, 0.36))
				var turn := t * TAU
				for i in 5:
					view.draw_arc(Vector2.ZERO, one.reach - i * 7.0, turn - 2.0, turn, 16, Color(one.tint, fade * (1.0 - i * 0.18)), 5.0)
				view.draw_set_transform(Vector2.ZERO)
			"spray":
				for i in 9:
					var far: float = one.reach * fposmod(i * 0.37 + t * 1.3, 1.0)
					var at: Vector2 = chest + Vector2(one.side * (22.0 + far), sin(i * 2.3) * far * 0.22 + 14.0)
					view.draw_circle(at, 3.0 + far * 0.05, Color(one.tint, fade))
					view.draw_circle(at - Vector2(1, 1), 1.0 + far * 0.02, Color(1, 1, 1, fade * 0.6))
			"stab":
				var to: Vector2 = chest + Vector2(one.side * one.reach * (0.4 + 0.6 * t), 16)
				view.draw_line(chest + Vector2(one.side * 24.0, 16), to, Color(one.tint, fade), 6.0)
				view.draw_line(chest + Vector2(one.side * 24.0, 16), to, Color(1, 1, 1, fade), 2.0)
			"fire":
				for i in 16:
					var turn := i * TAU / 16.0 + sin(i * 5.0)
					var at: Vector2 = Vector2(HERO, GROUND - 14) + Vector2(cos(turn), sin(turn) * 0.45) * one.reach * (0.3 + 0.7 * t)
					view.draw_circle(at - Vector2(0, 14.0 * t), 9.0 * fade, Color(one.tint, 0.8 * fade))
					view.draw_circle(at - Vector2(0, 18.0 * t), 5.0 * fade, Color("ffe27a", fade))
			"gas":
				for i in 8:
					var turn := i * TAU / 8.0 + t * 1.5
					view.draw_circle(Vector2(HERO, GROUND - 20) + Vector2(cos(turn), sin(turn) * 0.5) * one.reach * 0.8, 13.0, Color(one.tint, 0.22 * fade))
			"puff":
				for i in 6:
					var turn := i * TAU / 6.0
					view.draw_circle(Vector2(_screen(one.x), GROUND - 14) + Vector2(cos(turn), sin(turn) * 0.6) * one.reach * t, 11.0 * fade + 3.0, Color(one.tint, 0.6 * fade))
			"skip":
				for i in range(1, one.path.size()):
					view.draw_line(Vector2(_screen(one.path[i - 1]), GROUND - 18), Vector2(_screen(one.path[i]), GROUND - 18 - 8 * (i % 2)), Color(1, 1, 1, fade), 2.0)
			"bolt":
				var from := Vector2(_screen(one.x) + 30.0, -6)
				for i in 3:
					var to := Vector2(_screen(one.x) + (30.0 - i * 15.0) * (0.0 if i == 2 else 1.0), GROUND * (i + 1) / 3.0)
					_bolt(from, to)
					from = to
				view.draw_circle(from, 26.0 * fade, Color(1, 1, 0.8, 0.6 * fade))
			"hole":
				view.draw_set_transform(Vector2(_screen(one.x), GROUND + 9), 0.0, Vector2(1.0, 0.28))
				view.draw_circle(Vector2.ZERO, 38.0 * minf(1.0, sin(t * PI) * 2.0), Color("6a7088"))
				view.draw_circle(Vector2.ZERO, 33.0 * minf(1.0, sin(t * PI) * 2.0), RetroUI.INK_BLACK)
				view.draw_set_transform(Vector2.ZERO)
				W3Art.stamp(view, "w4_hediye", 12, Vector2(_screen(one.x) + 34.0, GROUND - 16.0 - 24.0 * sin(t * PI)), W3Art.PX)
			"crate":
				W3Art.stamp(view, "w4_sey", 4, Vector2(_screen(one.x), lerpf(-20.0, GROUND - 8.0, minf(1.0, t * 1.6))), W3Art.PX * 1.2)
				if t > 0.6:
					view.draw_arc(Vector2(_screen(one.x), GROUND), 34.0 * t, PI, TAU, 14, Color(1, 0.9, 0.6, fade * 2.0), 3.0)
			"number":
				text(Vector2(320, 150 - 20.0 * t), str(one.n), Color(W4Bilgi.PATRONS.tombala.tint, minf(1.0, fade * 2.0)), 54, true, 8)
			"zap":
				for i in range(1, one.path.size()):
					_bolt(Vector2(_screen(one.path[i - 1]), GROUND - (70.0 if i == 1 else 18.0)), Vector2(_screen(one.path[i]), GROUND - 18))
			"tongue", "rope":
				var tint := Color("ff5a86") if one.kind == "tongue" else Color("c8d0e0")
				var from := chest + Vector2(18, -8)
				var to := from.lerp(Vector2(_screen(one.x), GROUND - 16), fade)
				view.draw_line(from, to, RetroUI.INK_BLACK, 9.0)
				view.draw_line(from, to, tint, 6.0)
				view.draw_circle(to, 6.0, tint)
			"shout":
				for i in 4:
					var reach := 30.0 + 130.0 * fposmod(t + i * 0.2, 1.0)
					view.draw_arc(chest + Vector2(16, -8), reach, -0.7, 0.7, 14, Color(1, 1, 0.9, fade), 4.0)
					view.draw_arc(chest + Vector2(-10, -8), reach, PI - 0.7, PI + 0.7, 14, Color(1, 1, 0.9, fade * 0.7), 4.0)
			"strike":
				for i in 5:
					var y := GROUND - 90.0 + i * 20.0
					view.draw_line(Vector2(HERO + 90.0, y - 20.0), Vector2(HERO - 60.0, y + 24.0), Color(1, 0.9, 0.9, fade), 5.0 - i * 0.6)
			"lace":
				var at: Vector2 = (one.from as Vector2).lerp(Vector2(474, 11), t * t)
				W3Art.stamp(view, "w4_sey", 3, at - Vector2(0, sin(t * PI) * 40.0), W3Art.PX * 0.7)
			"loot":
				var at: Vector2 = (one.from as Vector2).lerp(Vector2(550, 330), t * t)
				at.y -= sin(t * PI) * 70.0
				view.draw_circle(at, 17.0, Color(W4Yol.RARITY[one.item.rar].tint, 0.45))
				_item(one.item.id, at, 1.0)
			"boss":
				view.draw_set_transform(Vector2(_screen(one.x) + 90.0 * t, GROUND - 60.0 - 220.0 * t + 420.0 * t * t), t * 7.0)
				W3Art.stamp(view, _boss_sheet(one.row), one.row % 3 * 4 + 2, Vector2.ZERO, W3Art.PX, Color(1, 1, 1, fade))
				view.draw_set_transform(Vector2.ZERO)
	if yol.dust > 0.0:
		var thick := minf(1.0, yol.dust)
		for i in 26:
			var at := Vector2(fposmod(i * 71.0 + clock * (90.0 + i % 5 * 22.0), 760.0) - 60.0, 80.0 + fposmod(i * 47.0, 220.0) + 9.0 * sin(clock * 2.0 + i))
			view.draw_circle(at, 26.0 + i % 4 * 7.0, Color(0.68, 0.64, 0.6, 0.17 * thick))
	if yol.chaos == "dugun":
		for i in 26:
			var at := Vector2(fposmod(i * 97.0 + clock * 20.0, 640.0), fposmod(i * 53.0 + clock * (50.0 + i % 5 * 9.0), 250.0) + 20.0)
			view.draw_rect(Rect2(at, Vector2(4, 3)), Color.from_hsv(fposmod(i * 0.17, 1.0), 0.7, 1.0))


# ---------------------------------------------------------------- çizim: üst ve alt bant

var _tip := {}


## Üstüne gelinen şeyin kutusu; en son çizilir.
func _hover(area: Rect2, title: String, tint: Color, lines: Array) -> bool:
	if not area.has_point(mouse):
		return false
	_tip = {"area": area, "title": title, "tint": tint, "lines": lines}
	return true


func _draw_tip() -> void:
	if _tip.is_empty():
		return
	var wide := BOLD.get_string_size(_tip.title, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
	for row: Array in _tip.lines:
		wide = maxf(wide, BOLD.get_string_size(row[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x)
	var size := Vector2(wide + 16.0, 22.0 + _tip.lines.size() * 12.0)
	var from: Rect2 = _tip.area
	var at := Vector2(clampf(from.get_center().x - size.x * 0.5, 4.0, 636.0 - size.x), from.position.y - size.y - 6.0)
	if at.y < 4.0:
		at.y = from.end.y + 6.0
	view.draw_rect(Rect2(at, size).grow(2.0), RetroUI.INK_BLACK)
	view.draw_rect(Rect2(at, size), RetroUI.HEADER_DARK)
	view.draw_rect(Rect2(at, Vector2(size.x, 2)), _tip.tint)
	text(at + Vector2(8, 14), _tip.title, _tip.tint, 11, false, 0)
	for i: int in _tip.lines.size():
		text(at + Vector2(8, 27 + i * 12), _tip.lines[i][0], _tip.lines[i][1], 9, false, 0)
	_tip = {}


func _draw_top() -> void:
	view.draw_rect(Rect2(0, 0, 640, 22), RetroUI.HEADER_DARK)
	bar(Rect2(8, 6, 118, 10), yol.hp / yol.most_hp, RetroUI.ACCENT_RED)
	text(Vector2(67, 15), "%d/%d" % [maxi(0, ceili(yol.hp)), ceili(yol.most_hp)], RetroUI.TEXT_LIGHT, 9, true)
	if yol.shield > 0.0:
		view.draw_rect(Rect2(8, 6, 118.0 * clampf(yol.shield / yol.most_hp, 0.0, 1.0), 3), W4Bilgi.PATRONS.vampir.tint.lightened(0.4))
	text(Vector2(136, 15), "Sv.%d" % (yol.level + 1), RetroUI.ACCENT_AMBER, 10)
	var power: Array = []
	for key: String in W4Yol.STATS:
		var amount: float = yol.stat.get(key, 0.0)
		if absf(amount) >= 0.1:
			power.append(["%s %s%s%s" % [W4Yol.STATS[key].name, "+" if amount > 0.0 else "", W4Bilgi.plain(amount), W4Yol.STATS[key].unit], RetroUI.TEXT_LIGHT])
	_hover(Rect2(130, 2, 50, 18), "GÜÇLERİN", RetroUI.ACCENT_AMBER, power)
	# Yol çizgisi: kutu, olay, azman ve Boss nerede bellidir.
	var road := Rect2(196, 9, 250, 5)
	bar(road, yol.share(), RetroUI.ACCENT_GREEN)
	for stop: Array in yol.stops:
		var gone: bool = yol.share() >= stop[1]
		var at := Vector2(road.position.x + road.size.x * float(stop[1]), 11)
		var faded := Color(1, 1, 1, 0.35 if gone else 1.0)
		match str(stop[0]).rstrip("0123456789"):
			"kutu":
				W3Art.stamp(view, "w4_sey", 4, at, 0.27, faded)
			"boss":
				W3Art.stamp(view, _boss_sheet(W4Yol.FOES[yol.road.boss].row), W4Yol.FOES[yol.road.boss].row % 3 * 4, at, 0.1, faded)
			"azman":
				W3Art.stamp(view, "w4_dusman", yol.place * 12 + 8, at, 0.27, faded)
			"izdiham":
				W3Art.stamp(view, "w4_dusman", yol.place * 12, at, 0.27, faded)
			var kind:
				view.draw_circle(at, 6.0, RetroUI.INK_BLACK)
				view.draw_circle(at, 5.0, RetroUI.CHIP if gone else FREAK_TINT if kind == "olay" else RetroUI.ACCENT_RED)
				text(at + Vector2(0, 4), "?" if kind == "olay" else "!", RetroUI.TEXT_LIGHT, 9, true, 0)
	view.draw_circle(Vector2(road.position.x + road.size.x * yol.share(), 11), 4.0, RetroUI.INK_BLACK)
	view.draw_circle(Vector2(road.position.x + road.size.x * yol.share(), 11), 3.0, RetroUI.ACCENT_AMBER)
	W3Art.stamp(view, "w4_sey", 3, Vector2(474, 11), 0.42)
	text(Vector2(484, 15), str(yol.laces), W4Yol.SOLES.cereyan.tint, 10)
	_button(Rect2(566, 3, 68, 16), "[%s] HIZ x%d" % [W3Lines.key_name("w3_act"), yol.speed], RetroUI.CHIP, _faster, 8)
	bar(Rect2(0, 23, 640, 4), yol.xp / yol.need(), RetroUI.SHIELD_BLUE)
	var icons: Array[Array] = []
	for id in yol.relics:
		icons.append(["w4_hatira", W4Yol.RELIC_ORDER.find(id), W4Yol.RELICS[id].name, W4Yol.RELICS[id].text, 0.75])
	if yol.scent != "":
		icons.append(["w4_taban", W4Yol.SOLE_ORDER.find(yol.scent), "SİLAH " + W4Yol.SOLES[yol.scent].name, W4Yol.SOLES[yol.scent].text, 0.9])
	if yol.backup > 0:
		icons.append(["w4_olay", 4, "YEDEK", "Ölürsen bir kez geri gelirsin.", 0.3])
	if yol.debt:
		icons.append(["w4_olay", 6, "BORÇ", "Salyangoz 80 bağcık için geliyor.", 0.3])
	for i in icons.size():
		var spot := Vector2(16 + i * 23, 41)
		view.draw_circle(spot, 10.0, Color(RetroUI.INK_BLACK, 0.6))
		W3Art.stamp(view, icons[i][0], icons[i][1], spot, W3Art.PX * icons[i][4])
		_hover(Rect2(spot - Vector2(10, 10), Vector2(20, 20)), icons[i][2], RetroUI.ACCENT_AMBER, [[icons[i][3], RetroUI.TEXT_LIGHT]])
	var boss := yol.the_boss()
	if not boss.is_empty() and yol.state == "yol":
		var row := W4Yol.FOES[boss.kind]
		var bare: bool = boss.shell <= 0
		text(Vector2(250, 42), row.boss, RetroUI.ACCENT_RED, 13, true, 5)
		bar(Rect2(120, 47, 260, 8), boss.hp / boss.max, RetroUI.ACCENT_RED if bare else Color("7a5a9a"))
		for cut: float in [0.64, 0.28]:
			view.draw_rect(Rect2(120 + 260 * cut, 46, 2, 10), RetroUI.INK_BLACK)
		W3Art.stamp(view, "w4_taban", W4Yol.SOLE_ORDER.find(boss.weak_to), Vector2(394, 44), W3Art.PX * 0.8)
		text(Vector2(404, 48), "KORKAR", RetroUI.ACCENT_GREEN, 8)
		W3Art.stamp(view, "w4_taban", W4Yol.SOLE_ORDER.find(boss.hard_to), Vector2(394, 62), W3Art.PX * 0.65, Color(0.6, 0.6, 0.65))
		text(Vector2(404, 66), "TAKMAZ", RetroUI.TEXT_DIM, 8)
		if bare:
			text(Vector2(250, 69), "KABUK AÇIK, YÜKLEN! %d" % ceili(boss.open), Color("ffe066") if int(clock * 8.0) % 2 == 0 else RetroUI.STICKER, 12, true, 5)
		else:
			var from := 250.0 - (int(boss.shell_max) - 1) * 7.5
			for i in int(boss.shell_max):
				W3Art.stamp(view, "w4_kabuk", 0 if i < int(boss.shell) else 1, Vector2(from + i * 15.0, 65), 0.36)
			_hover(Rect2(from - 8.0, 57, int(boss.shell_max) * 15.0, 16), "BOSS KABUĞU", Color("d0b0ff"), [["Kapalıyken vuruşların çok az işler.", RetroUI.TEXT_LIGHT], ["TEPKİME, KORKTUĞU DERT ya da OLGUN ORGAN 1 parça,", RetroUI.ACCENT_GREEN], ["vuruşunu AĞZINA TIKAMAK 2 parça koparır.", RetroUI.ACCENT_GREEN]])


## Yolun havası ve huyları sağ üstte, hamilerin hediyeleri sol kenarda durur.
func _draw_gifts() -> void:
	if yol.state == "son":
		return
	var x := 624.0
	if yol.state != "catal":
		if yol.road.hava != "acik":
			view.draw_circle(Vector2(x, 41), 11.0, Color(RetroUI.INK_BLACK, 0.6))
			W3Art.stamp(view, "w4_hava", W4Bilgi.HAVA_ORDER.find(yol.road.hava), Vector2(x, 41), W3Art.PX * 0.75)
			_hover(Rect2(x - 11, 30, 22, 22), W4Bilgi.HAVA[yol.road.hava].name, RetroUI.SHIELD_BLUE, [[W4Bilgi.HAVA[yol.road.hava].text, RetroUI.TEXT_LIGHT]])
			x -= 24.0
		for huy: String in yol.road.huys:
			var row := W4Bilgi.HUYS[huy]
			view.draw_circle(Vector2(x, 41), 11.0, Color(RetroUI.INK_BLACK, 0.6))
			W3Art.stamp(view, "w4_huy", W4Bilgi.HUY_ORDER.find(huy), Vector2(x, 41), W3Art.PX)
			_hover(Rect2(x - 11, 30, 22, 22), "SÜRÜNÜN HUYU: " + row.name, row.tint, [[row.text, RetroUI.TEXT_LIGHT], [row.tip, RetroUI.ACCENT_GREEN]])
			x -= 24.0
	var i := 0
	for id: String in yol.gifts:
		var row := W4Bilgi.GIFTS[id]
		var tint: Color = W4Bilgi.PATRONS[row.of].tint
		var spot := Vector2(15.0 + i / 9 * 25.0, 66.0 + i % 9 * 26.0)
		_cell(Rect2(spot - Vector2(11, 11), Vector2(22, 22)), tint)
		W3Art.stamp(view, "w4_hediye", W4Bilgi.GIFT_ORDER.find(id), spot, W3Art.PX * 0.75)
		for star in yol.rank(id):
			view.draw_rect(Rect2(spot.x - 9 + star * 6, spot.y + 9, 5, 3), RetroUI.INK_BLACK)
			view.draw_rect(Rect2(spot.x - 8 + star * 6, spot.y + 9, 4, 2), RetroUI.ACCENT_AMBER)
		_hover(Rect2(spot - Vector2(11, 11), Vector2(22, 22)), "%s, %s" % [row.name, W4Bilgi.PATRONS[row.of].name], tint, [[W4Bilgi.gift_text(id, yol.rank(id)), RetroUI.TEXT_LIGHT]])
		if yol.sucked == row.of:
			view.draw_rect(Rect2(spot - Vector2(11, 11), Vector2(22, 22)), Color(RetroUI.INK_BLACK, 0.65))
			view.draw_line(spot - Vector2(8, 8), spot + Vector2(8, 8), RetroUI.ACCENT_RED, 3.0)
			view.draw_line(spot + Vector2(-8, 8), spot + Vector2(8, -8), RetroUI.ACCENT_RED, 3.0)
		i += 1
	for id in yol.duos:
		var spot := Vector2(15.0 + i / 9 * 25.0, 66.0 + i % 9 * 26.0)
		_cell(Rect2(spot - Vector2(12, 12), Vector2(24, 24)), FREAK_TINT)
		W3Art.stamp(view, "w4_hediye", 40 + W4Bilgi.DUO_ORDER.find(id), spot, W3Art.PX * 0.8)
		_hover(Rect2(spot - Vector2(12, 12), Vector2(24, 24)), "ORTAK İŞ: " + W4Bilgi.DUOS[id].name, FREAK_TINT, [[W4Bilgi.DUOS[id].text, RetroUI.TEXT_LIGHT]])
		i += 1


func _draw_bottom() -> void:
	view.draw_rect(Rect2(0, 310, 640, 50), Color(RetroUI.INK_BLACK, 0.72))
	view.draw_rect(Rect2(0, 310, 640, 1), RetroUI.CHIP)
	# Giyilenler: boş yerin izi yoktur.
	var at := 8.0
	for slot in W4Yol.SLOTS:
		if not yol.worn.has(slot):
			continue
		var item: Dictionary = yol.worn[slot]
		var area := Rect2(at, 316, 32, 32)
		_cell(area, W4Yol.RARITY[item.rar].tint)
		_item(item.id, area.get_center(), 0.85)
		if item.plus > 0:
			text(area.end + Vector2(-14, -2), "+%d" % item.plus, Color("ffe066"), 9)
		if item.curse:
			text(area.position + Vector2(3, 10), "x", RetroUI.ACCENT_RED, 10)
		_hover(area, W4Yol.item_name(item), W4Yol.RARITY[item.rar].tint, _about(item))
		at += 35.0
	if not yol.worn.has("el") and yol.state == "yol":
		text(Vector2(at, 336), "SİLAH ÇİĞNENİYOR", RetroUI.ACCENT_RED, 8)
	# Organlar.
	var from := 186.0
	for i in yol.organs.size():
		var organ := yol.organs[i]
		var row := W4Yol.info(organ.id, organ.lv >= 3)
		var area := Rect2(from + i * 27.0, 319, 25, 25).grow(organ.pulse * 5.0)
		_cell(area, row.tint)
		W3Art.stamp(view, "w4_ikon", organ_frame(organ.id, organ.lv), area.get_center(), W3Art.PX * 0.5, Color.WHITE if organ.tied <= 0.0 else Color(0.4, 0.4, 0.45))
		if organ.tied > 0.0:
			W3Art.stamp(view, "w4_sey", 6, area.get_center(), W3Art.PX * 0.7)
		if W4Yol.FUSED.has(organ.id):
			view.draw_rect(area, FREAK_TINT, false, 1.0)
		else:
			for star in 3:
				view.draw_rect(Rect2(area.position.x + 4 + star * 6, 346, 5, 3), RetroUI.ACCENT_AMBER if star < organ.lv else RetroUI.CHIP)
		var lines: Array = [[row.text, RetroUI.TEXT_LIGHT]]
		var other := yol.partner(organ.id) if W4Yol.ORGANS.has(organ.id) else ""
		if other != "":
			lines.append(["İkisi de Sv.3 olunca %s ile KAYNAŞIR" % W4Yol.ORGANS[other].name, FREAK_TINT])
		_hover(area, row.name, row.tint, lines)
	# BAĞIR ya da UCUBE ANI.
	var full := yol.rage >= 1.0
	var area := _shout_area()
	if full:
		area = area.grow(1.5 + 1.5 * sin(clock * 12.0))
	var ready := yol.yell <= 0.0
	view.draw_rect(area.grow(2.0), RetroUI.INK_BLACK)
	view.draw_rect(area, FREAK_TINT if full else RetroUI.ACCENT_AMBER if ready else RetroUI.CHIP)
	if not ready and not full:
		view.draw_rect(Rect2(area.position, Vector2(area.size.x * (1.0 - yol.yell / W4Yol.YELL), area.size.y)), Color("8a6a2a"))
	text(area.get_center() + Vector2(0, -1), "[%s]" % W3Lines.key_name("w3_jump"), RetroUI.INK_BLACK if ready or full else RetroUI.TEXT_DIM, 9, true, 0)
	text(area.get_center() + Vector2(0, 11), "UCUBE ANI!" if full else W4Bilgi.HEROES[yol.hero].yell, RetroUI.INK_BLACK if ready or full else RetroUI.TEXT_DIM, 12, true, 0)
	bar(Rect2(380, 353, 86, 3), yol.rage, FREAK_TINT)
	_hot.append({"area": area, "act": _shout})
	# Raf.
	for i in yol.shelf.size():
		var item := yol.shelf[i]
		var spot := _shelf_area(i)
		var slot: String = W4Yol.ITEMS[item.id].slot
		var same := yol.same(item)
		var gain := yol.worth(item) - yol.worth(yol.worn.get(slot, {}))
		_cell(spot.grow(1.0 + sin(clock * 6.0) * 0.8) if same or gain > 0 else spot, W4Yol.RARITY[item.rar].tint)
		_item(item.id, spot.get_center() + Vector2(0, -3), 0.9)
		text(Vector2(spot.get_center().x, spot.end.y - 1), "YAPIŞIR" if same else "%+d" % gain, Color("ffe066") if same else RetroUI.ACCENT_GREEN if gain > 0 else RetroUI.ACCENT_RED, 8 if same else 10, true)
		if item.curse:
			text(spot.position + Vector2(3, 10), "LANET", RetroUI.ACCENT_RED, 7)
		var lines := _about(item)
		if same:
			lines.append(["Sendekiyle yapışır: +1", Color("ffe066")])
		elif yol.worn.has(slot):
			lines.append_array(_versus(item, yol.worn[slot]))
		lines.append(["TIKLA giy   SAĞ TIKLA ye", RetroUI.TEXT_DIM])
		_hover(spot, W4Yol.item_name(item), W4Yol.RARITY[item.rar].tint, lines)
		_hot.append({"area": spot, "act": yol.wear.bind(i)})


func _cell(area: Rect2, tint: Color) -> void:
	view.draw_rect(area.grow(1.0), RetroUI.INK_BLACK)
	view.draw_rect(area, tint.darkened(0.55))
	view.draw_rect(area, tint, false, 1.0)


func _about(item: Dictionary) -> Array:
	var row := W4Yol.ITEMS[item.id]
	var lines: Array = [[W4Yol.RARITY[item.rar].name + ("  LANETLİ, çıkmaz" if item.curse else ""), W4Yol.RARITY[item.rar].tint]]
	if row.has("text"):
		lines.append([row.evo_text if item.plus >= W4Yol.PLUS else row.text, RetroUI.TEXT_LIGHT])
	elif int(item.rar) >= 3:
		lines.append(["HUYU: %s. %s" % row.spell, FREAK_TINT])
	var given := W4Yol.gives(item)
	for key: String in given:
		lines.append(["%s +%s%s" % [W4Yol.STATS[key].name, str(snappedf(given[key], 0.1)).trim_suffix(".0"), W4Yol.STATS[key].unit], RetroUI.TEXT_LIGHT])
	return lines


## Giyersen ne kazanıp ne kaybedersin.
func _versus(new: Dictionary, old: Dictionary) -> Array:
	var lines: Array = []
	var a := W4Yol.gives(new)
	var b := W4Yol.gives(old)
	if W4Yol.WEAPONS.has(new.id):
		var part := yol._arm(new) / yol._arm(old) - 1.0
		lines.append(["SİLAH GÜCÜ %+d%%" % roundi(part * 100.0), RetroUI.ACCENT_GREEN if part >= 0.0 else RetroUI.ACCENT_RED])
	for key: String in W4Yol.STATS:
		var gap: float = a.get(key, 0.0) - b.get(key, 0.0)
		if absf(gap) >= 0.1:
			lines.append(["%s %s%s%s" % [W4Yol.STATS[key].name, "+" if gap > 0.0 else "", str(snappedf(gap, 0.1)).trim_suffix(".0"), W4Yol.STATS[key].unit], RetroUI.ACCENT_GREEN if gap > 0.0 else RetroUI.ACCENT_RED])
	return lines


func _draw_news() -> void:
	if _banner_age < 3.0 and _news.is_empty() and yol.state in ["yol", "sec"]:
		var fade := clampf(minf(_banner_age * 5.0, (3.0 - _banner_age) * 2.5), 0.0, 1.0)
		var y := 78.0 if yol.the_boss().is_empty() else 96.0
		view.draw_rect(Rect2(0, y - 24, 640, 42 if _banner_sub != "" else 32), Color(RetroUI.INK_BLACK, 0.55 * fade))
		text(Vector2(320, y), _banner, Color(RetroUI.STICKER, fade), 20, true, 5)
		if _banner_sub != "":
			text(Vector2(320, y + 13), _banner_sub, Color(RetroUI.ACCENT_AMBER, fade), 10, true)
	if _tale_age < 5.0 and yol.state in ["yol", "sec"] and _news.is_empty():
		var fade := clampf(minf(_tale_age * 5.0, (5.0 - _tale_age) * 2.0), 0.0, 1.0)
		var wide := BOLD.get_string_size(_tale, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
		var area := Rect2(320.0 - wide * 0.5 - 12.0, 284, wide + 24.0, 20)
		view.draw_rect(area.grow(2.0), Color(RetroUI.INK_BLACK, fade))
		view.draw_rect(area, Color(RetroUI.STICKER, fade))
		text(Vector2(320, 298), _tale, Color(RetroUI.TEXT_DARK, fade), 11, true, 0)
	if _news.is_empty():
		return
	var one := _news[0]
	var t: float = one.age
	var open := clampf(minf(t * 6.0, (one.life - t) * 6.0), 0.0, 1.0)
	var area := Rect2(130, 92 + 30.0 * (1.0 - open), 380, 72 * open)
	view.draw_rect(area.grow(3.0), RetroUI.INK_BLACK)
	view.draw_rect(area, RetroUI.HEADER_DARK)
	if open < 0.95:
		return
	for i in 12:
		view.draw_line(Vector2(172, 128), Vector2(172, 128) + Vector2.from_angle(i * TAU / 12.0 + clock) * 34.0, Color(FREAK_TINT, 0.35), 5.0)
	W3Art.stamp(view, one.sheet, one.frame, Vector2(172, 128), W3Art.PX * (1.3 + 0.1 * sin(clock * 10.0)))
	text(Vector2(222, 110), one.title, FREAK_TINT, 10)
	text(Vector2(222, 131), one.head, RetroUI.STICKER, 18)
	var long := BOLD.get_string_size(one.words, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x > 280.0
	view.draw_multiline_string(BOLD, Vector2(222, 146 if long else 150), one.words, HORIZONTAL_ALIGNMENT_LEFT, 284, 9 if long else 10, 2, RetroUI.ACCENT_AMBER)


func _draw_cards(look: Dictionary) -> void:
	view.draw_rect(Rect2(0, 27, 640, 283), Color(RetroUI.INK_BLACK, 0.45))
	_draw_me(look)
	var relic := yol.offer.any(func(card: Dictionary) -> bool: return card.type == "relic")
	text(Vector2(320, 43), "BOSS'TAN BİR PARÇA YE" if relic else "DOĞUMEVİ: HANGİ ORGANLA DOĞDUN?" if yol.level == 0 else "ÜSTÜNDEN NE FIRLASIN?", RetroUI.STICKER, 12, true, 4)
	for i in yol.offer.size():
		var card := yol.offer[i]
		var area := _card_area(i)
		area.position.y += 14.0 * pow(1.0 - clampf(_card_age * 5.0 - i * 0.4, 0.0, 1.0), 2.0)
		var on := area.has_point(mouse)
		var row := {}
		var head := ""
		var sheet := "w4_ikon"
		var frame := 0
		var tint := RetroUI.ACCENT_AMBER
		match card.type:
			"organ":
				row = W4Yol.info(card.id, card.lv >= 3)
				head = "YENİ ORGAN: " + str(W4Yol.ORGANS[card.id].part) if card.lv == 1 else "HUY DEĞİŞTİRİR!" if card.lv == 3 else "BÜYÜR  2/3"
				frame = organ_frame(card.id, card.lv)
				tint = row.tint
			"fuse":
				row = W4Yol.FUSED[card.id]
				head = "KAYNAŞMA!"
				frame = organ_frame(card.id, 3)
				tint = FREAK_TINT
			"relic":
				row = W4Yol.RELICS[card.id]
				head = "HATIRA"
				sheet = "w4_hatira"
				frame = W4Yol.RELIC_ORDER.find(card.id)
			"yag":
				row = W4Yol.TALENTS[card.id]
				head = "BEDEN"
				sheet = "w4_kol"
		view.draw_rect(area.grow(4.0 if on else 2.0), RetroUI.INK_BLACK if not on else RetroUI.STICKER)
		view.draw_rect(area, RetroUI.PANEL_BEIGE)
		view.draw_rect(Rect2(area.position, Vector2(area.size.x, 15)), tint)
		text(area.position + Vector2(area.size.x * 0.5, 11), head, RetroUI.INK_BLACK, 8, true, 0)
		if card.type == "fuse" or card.lv == 3:
			for k in 10:
				view.draw_line(area.position + Vector2(67, 45), area.position + Vector2(67, 45) + Vector2.from_angle(k * TAU / 10.0 + clock) * 26.0, Color(tint, 0.5), 4.0)
		W3Art.stamp(view, sheet, frame, area.position + Vector2(67, 45), W3Art.PX * (1.12 if on else 1.0) * (1.25 if card.type == "relic" else 1.0))
		text(area.position + Vector2(67, 82), row.name, RetroUI.TEXT_DARK, 11, true, 0)
		view.draw_multiline_string(BOLD, area.position + Vector2(6, 95), row.text, HORIZONTAL_ALIGNMENT_CENTER, area.size.x - 12, 9, 2, RetroUI.PEN_BLUE)
		var other := yol.partner(card.id) if card.type == "organ" else ""
		if other != "":
			view.draw_rect(Rect2(area.position + Vector2(0, 114), Vector2(area.size.x, 14)), FREAK_TINT)
			text(area.position + Vector2(67, 124), "KAYNAŞIR: " + W4Yol.ORGANS[other].name, RetroUI.INK_BLACK, 8, true, 0)
		elif card.type == "organ" and card.lv > 1:
			text(area.position + Vector2(67, 124), "SENDE VAR", RetroUI.PEN_GREEN, 8, true, 0)
		_hot.append({"area": _card_area(i), "act": _pick.bind(i)})
	if not relic:
		_button(Rect2(486, 184, 122, 18), "HİÇBİRİ (+%d bağcık)" % (5 + 3 * yol.place), RetroUI.CHIP, yol.skip, 9)
		if yol.rerolls > 0:
			_button(Rect2(486, 206, 122, 18), "YENİDEN KAR (%d)" % yol.rerolls, RetroUI.ACCENT_AMBER, func() -> void:
				_card_age = 0.0
				yol.reroll(), 9)


## YOL AYRIMI: üç tabela. Huy ve çaresi, hava, Boss'un korktuğu ve yolun vaadi.
func _draw_fork() -> void:
	view.draw_rect(Rect2(0, 27, 640, 333), Color(RetroUI.INK_BLACK, 0.62))
	text(Vector2(320, 48), "HANGİ YOLDAN?", RetroUI.STICKER, 18, true, 6)
	text(Vector2(320, 62), "%s: sonunda kiminle dövüşeceğini de sen seçiyorsun" % W4Yol.PLACES[yol.place], RetroUI.ACCENT_AMBER, 10, true)
	for i in yol.roads.size():
		var road := yol.roads[i]
		var area := _road_area(i)
		area.position.y += 30.0 * pow(1.0 - clampf(_card_age * 4.0 - i * 0.4, 0.0, 1.0), 2.0)
		var on := area.has_point(mouse)
		for d: float in [36.0, 164.0]:
			view.draw_rect(Rect2(area.position.x + d - 1.0, area.end.y, 9, 40), RetroUI.INK_BLACK)
			view.draw_rect(Rect2(area.position.x + d, area.end.y, 7, 40), Color("8a5a34"))
		view.draw_rect(area.grow(4.0 if on else 2.0), RetroUI.STICKER if on else RetroUI.INK_BLACK)
		view.draw_rect(area, RetroUI.PANEL_BEIGE)
		view.draw_rect(Rect2(area.position, Vector2(area.size.x, 32)), Color("5a7ab0") if not on else Color("7aa0e0"))
		var at := area.position
		W3Art.stamp(view, "w4_hava", W4Bilgi.HAVA_ORDER.find(road.hava), at + Vector2(17, 16), W3Art.PX * 1.1)
		text(at + Vector2(34, 14), "%d. %s" % [i + 1, W4Bilgi.HAVA[road.hava].name], RetroUI.STICKER, 11, false, 3)
		text(at + Vector2(34, 26), W4Bilgi.HAVA[road.hava].text, RetroUI.STICKER, 7, false, 2)
		var y := at.y + 38.0
		for huy: String in road.huys:
			var row := W4Bilgi.HUYS[huy]
			view.draw_rect(Rect2(at.x + 5, y, 190, 42), RetroUI.BEVEL_LIGHT)
			W3Art.stamp(view, "w4_huy", W4Bilgi.HUY_ORDER.find(huy), Vector2(at.x + 20, y + 21), W3Art.PX * 1.25)
			text(Vector2(at.x + 37, y + 12), row.name, RetroUI.TEXT_DARK, 10, false, 0)
			text(Vector2(at.x + 37, y + 23), row.text, RetroUI.PEN_BLUE, 8, false, 0)
			text(Vector2(at.x + 37, y + 34), row.tip, RetroUI.PEN_GREEN, 7, false, 0)
			y += 45.0
		var row: int = W4Yol.FOES[road.boss].row
		y = at.y + 178.0
		view.draw_rect(Rect2(at.x + 5, y - 48, 190, 44), RetroUI.HEADER_DARK)
		W3Art.stamp(view, _boss_sheet(row), row % 3 * 4 + (1 if on else 0), Vector2(at.x + 34, y - 28), 0.27 + 0.015 * sin(clock * 5.0) * float(on))
		text(Vector2(at.x + 66, y - 32), "YOLUN SONUNDA", RetroUI.TEXT_LIGHT, 8, false, 2)
		text(Vector2(at.x + 66, y - 16), W4Yol.FOES[road.boss].boss, RetroUI.ACCENT_RED, 14, false, 3)
		text(Vector2(at.x + 8, y + 8), "BOSS KORKAR", RetroUI.TEXT_DARK, 8, false, 0)
		W3Art.stamp(view, "w4_taban", W4Yol.SOLE_ORDER.find(road.weak), Vector2(at.x + 82, y + 4), W3Art.PX * 0.9)
		text(Vector2(at.x + 93, y + 8), W4Yol.SOLES[road.weak].name, RetroUI.PEN_GREEN, 9, false, 0)
		if yol.carries(road.weak):
			view.draw_rect(Rect2(at.x + 142, y - 2, 52, 13), RetroUI.PEN_GREEN)
			text(Vector2(at.x + 168, y + 8), "SENDE VAR", RetroUI.STICKER, 7, true, 0)
		text(Vector2(at.x + 8, y + 23), "BOSS TAKMAZ", RetroUI.TEXT_DARK, 8, false, 0)
		W3Art.stamp(view, "w4_taban", W4Yol.SOLE_ORDER.find(road.hard), Vector2(at.x + 82, y + 19), W3Art.PX * 0.9)
		text(Vector2(at.x + 93, y + 23), W4Yol.SOLES[road.hard].name, RetroUI.ACCENT_RED, 9, false, 0)
		view.draw_rect(Rect2(at.x, area.end.y - 22, area.size.x, 22), RetroUI.ACCENT_AMBER)
		var mid := Vector2(at.x + 15, area.end.y - 11)
		match road.prize:
			"bagcik":
				W3Art.stamp(view, "w4_sey", 3, mid, W3Art.PX * 0.6)
			"azman":
				W3Art.stamp(view, "w4_dusman", yol.place * 12 + 8, mid, 0.4)
			"hami":
				W3Art.stamp(view, "w4_hami", i, mid, 0.24)
			"esya":
				W3Art.stamp(view, "w4_sey", 4, mid, W3Art.PX * 0.6)
			"organ":
				W3Art.stamp(view, "w4_ikon", i, mid, W3Art.PX * 0.45)
			_:
				view.draw_circle(mid, 8.0, RetroUI.INK_BLACK)
				view.draw_circle(mid, 7.0, FREAK_TINT)
				text(mid + Vector2(0, 4), "?", RetroUI.TEXT_LIGHT, 11, true, 0)
		text(Vector2(at.x + 30, area.end.y - 7), W4Bilgi.PRIZES[road.prize], RetroUI.INK_BLACK, 10, false, 0)
		_hot.append({"area": _road_area(i), "act": _turn_to.bind(i)})


## HAMİ: solda kendisi, sağda uzattıkları. Hediyenin kademesi noktayla görünür.
func _draw_visit() -> void:
	var row := W4Bilgi.PATRONS[yol.guest]
	view.draw_rect(Rect2(0, 27, 640, 333), Color(RetroUI.INK_BLACK, 0.68))
	var open := 1.0 - pow(1.0 - clampf(_card_age * 3.0, 0.0, 1.0), 3.0)
	for i in 14:
		view.draw_line(Vector2(102, 190), Vector2(102, 190) + Vector2.from_angle(i * TAU / 14.0 + clock * 0.4) * 150.0 * open, Color(row.tint, 0.12), 16.0)
	view.draw_set_transform(Vector2(102, 268), 0.0, Vector2(1.0, 0.25))
	view.draw_circle(Vector2.ZERO, 70.0, Color(0, 0, 0, 0.5))
	view.draw_set_transform(Vector2.ZERO)
	stamp("w4_hami", W4Bilgi.PATRON_ORDER.find(yol.guest), Vector2(lerpf(-140.0, 102.0, open), 270.0 + 3.0 * absf(sin(clock * 4.0)) * float(_card_age < 1.6)), 2.4, false, Color.WHITE, 0.025 * sin(clock * 2.0))
	text(Vector2(206, 54), row.name, row.tint, 18, false, 5)
	text(Vector2(206 + BOLD.get_string_size(row.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 10, 54), "%s İŞİ" % row.theme, RetroUI.TEXT_LIGHT, 10)
	var say_at := Rect2(206, 64, 422, 42)
	view.draw_rect(say_at.grow(2.0), RetroUI.INK_BLACK)
	view.draw_colored_polygon(PackedVector2Array([Vector2(206, 78), Vector2(188, 92), Vector2(206, 94)]), RetroUI.INK_BLACK)
	view.draw_rect(say_at, RetroUI.STICKER)
	text(Vector2(216, 89), (row.say[_said] as String).left(int(_card_age / 0.018)), RetroUI.TEXT_DARK, 12, false, 0)
	for i in yol.offer.size():
		var card := yol.offer[i]
		var area := _card_area(i)
		area.position.x += 60.0 * pow(1.0 - clampf(_card_age * 5.0 - i * 0.5, 0.0, 1.0), 2.0)
		var on := area.has_point(mouse)
		var duo: bool = card.type == "duo"
		var tint: Color = FREAK_TINT if duo else row.tint
		view.draw_rect(area.grow(4.0 if on else 2.0), RetroUI.STICKER if on else RetroUI.INK_BLACK)
		view.draw_rect(area, RetroUI.PANEL_BEIGE)
		view.draw_rect(Rect2(area.position, Vector2(50, 50)), tint.darkened(0.45))
		if duo:
			for k in 10:
				view.draw_line(area.position + Vector2(25, 25), area.position + Vector2(25, 25) + Vector2.from_angle(k * TAU / 10.0 + clock * 2.0) * 23.0, Color(tint, 0.6), 4.0)
		W3Art.stamp(view, "w4_hediye", 40 + W4Bilgi.DUO_ORDER.find(card.id) if duo else W4Bilgi.GIFT_ORDER.find(card.id), area.position + Vector2(25, 25), W3Art.PX * (1.55 if on else 1.4))
		var name: String = W4Bilgi.DUOS[card.id].name if duo else W4Bilgi.GIFTS[card.id].name
		text(area.position + Vector2(60, 18), "%d. %s" % [i + 1, name], RetroUI.TEXT_DARK, 13, false, 0)
		text(area.position + Vector2(60, 34), W4Bilgi.DUOS[card.id].text if duo else W4Bilgi.gift_text(card.id, card.lv), RetroUI.PEN_BLUE, 10, false, 0)
		if duo:
			var pair: Array = W4Bilgi.DUOS[card.id].of
			text(area.position + Vector2(60, 46), "ORTAK İŞ: %s + %s" % [W4Bilgi.PATRONS[pair[0]].name, W4Bilgi.PATRONS[pair[1]].name], RetroUI.PEN_GOLD, 8, false, 0)
		else:
			for star in W4Bilgi.most(card.id):
				view.draw_rect(Rect2(area.end.x - 46 + star * 13, area.position.y + 7, 11, 9), RetroUI.INK_BLACK)
				view.draw_rect(Rect2(area.end.x - 45 + star * 13, area.position.y + 8, 9, 7), tint if star < card.lv else RetroUI.CHIP)
			if yol.rank(card.id) > 0:
				text(area.position + Vector2(60, 46), "SENDE VAR, BÜYÜR. Şimdiki değeri: %s" % W4Bilgi.plain(yol.by(card.id)), RetroUI.PEN_GREEN, 8, false, 0)
		_hot.append({"area": _card_area(i), "act": _pick.bind(i)})
	_button(Rect2(506, 334, 122, 18), "HİÇBİRİ (+%d bağcık)" % (5 + 3 * yol.place), RetroUI.CHIP, yol.skip, 9)
	if yol.rerolls > 0:
		_button(Rect2(506, 310, 122, 18), "YENİDEN KAR (%d)" % yol.rerolls, RetroUI.ACCENT_AMBER, func() -> void:
			_card_age = 0.0
			yol.reroll(), 9)


func _draw_event() -> void:
	var row := W4Yol.EVENTS[yol.event]
	view.draw_rect(Rect2(0, 27, 640, 333), Color(RetroUI.INK_BLACK, 0.66))
	var open := 1.0 - pow(1.0 - clampf(_card_age * 3.0, 0.0, 1.0), 3.0)
	var face: Array = FACES[yol.event]
	view.draw_set_transform(Vector2(104, 268), 0.0, Vector2(1.0, 0.25))
	view.draw_circle(Vector2.ZERO, 70.0, Color(0, 0, 0, 0.5))
	view.draw_set_transform(Vector2.ZERO)
	stamp(face[0], face[1], Vector2(lerpf(-120.0, 104.0, open), 270.0 + 2.0 * sin(clock * 3.0)), 2.3, false, Color.WHITE, 0.02 * sin(clock * 2.0))
	text(Vector2(206, 62), row.name, FREAK_TINT, 18, false, 5)
	var area := Rect2(206, 72, 392, 48)
	view.draw_rect(area.grow(2.0), RetroUI.INK_BLACK)
	view.draw_colored_polygon(PackedVector2Array([Vector2(206, 88), Vector2(188, 100), Vector2(206, 104)]), RetroUI.INK_BLACK)
	view.draw_rect(area, RetroUI.STICKER)
	view.draw_multiline_string(BOLD, area.position + Vector2(10, 18), (row.say as String).left(int(_card_age / 0.018)), HORIZONTAL_ALIGNMENT_LEFT, 372, 12, 2, RetroUI.TEXT_DARK)
	for i in yol.picks.size():
		var pick := yol.picks[i]
		var spot := _pick_area(i)
		var on := spot.has_point(mouse)
		var secret: bool = pick[2] != ""
		var tint := FREAK_TINT if secret else RetroUI.PANEL_BEIGE
		view.draw_rect(spot.grow(3.5 if on else 2.0), RetroUI.STICKER if on else RetroUI.INK_BLACK)
		view.draw_rect(spot, tint)
		text(spot.position + Vector2(12, 15), "%d. %s" % [i + 1, pick[0]], RetroUI.INK_BLACK, 12, false, 0)
		text(spot.position + Vector2(12, 29), pick[1], RetroUI.TEXT_DARK if secret else RetroUI.PEN_BLUE, 9, false, 0)
		if secret:
			var part: String = pick[2]
			for organ in yol.organs:
				if W4Yol.FUSED.has(organ.id) and part in W4Yol.FUSED[organ.id].from:
					part = organ.id
			W3Art.stamp(view, "w4_ikon", organ_frame(part, yol.lv(part)), spot.position + Vector2(370, 18), W3Art.PX * 0.8)
		_hot.append({"area": spot, "act": _choose.bind(i)})


func _draw_over() -> void:
	var won := yol.hp > 0.0
	view.draw_rect(Rect2(0, 0, 640, 360), Color(RetroUI.INK_BLACK, 0.8))
	text(Vector2(320, 46), "ÇİFT TAMAMLANDI" if won else "TABAN YANDI", RetroUI.ACCENT_GREEN if won else RetroUI.ACCENT_RED, 26, true, 6)
	text(Vector2(320, 66), "%s, yol %%%d     Sv.%d     %d ezik     %s" % [W4Yol.PLACES[yol.place], int(yol.share() * 100.0), yol.level + 1, yol.kills, W4Yol.FREAK[yol.freak()]], RetroUI.TEXT_LIGHT, 11, true)
	# Kim ne kadar vurdu: sonraki yolun dersi budur.
	var names: Array = yol.tally.keys()
	names.sort_custom(func(a: String, b: String) -> bool: return yol.tally[a] > yol.tally[b])
	var sum := 0.001
	for id: String in names:
		sum += yol.tally[id]
	text(Vector2(46, 90), "KİM NE KADAR EZDİ", RetroUI.ACCENT_AMBER, 10)
	var parts := yol.split()
	var from := 160.0
	for key: String in parts:
		var wide: float = 130.0 * float(parts[key])
		var tint: Color = {"vurus": Color("d8dcf0"), "organ": Color("ff7a9a"), "dert": Color("9ad83a")}[key]
		view.draw_rect(Rect2(from, 82, wide, 10), tint)
		if wide > 34.0:
			text(Vector2(from + wide * 0.5, 90), W4Yol.STATS[key].name, RetroUI.INK_BLACK, 7, true, 0)
		from += wide
	for i in mini(6, names.size()):
		var id: String = names[i]
		var y := 108.0 + i * 26.0
		var part: float = yol.tally[id] / sum
		var title := ""
		if W4Yol.SOLES.has(id):
			W3Art.stamp(view, "w4_taban", W4Yol.SOLE_ORDER.find(id), Vector2(52, y), W3Art.PX)
			title = W4Yol.SOLES[id].name
		elif W4Yol.ORGANS.has(id) or W4Yol.FUSED.has(id):
			W3Art.stamp(view, "w4_ikon", organ_frame(id, yol.lv(id)), Vector2(52, y), W3Art.PX * 0.55)
			title = W4Yol.info(id, yol.lv(id) >= 3).name
		else:
			title = {"el": "SİLAHIN", "tek": "YANINDAKİ", "iade": "AĞZINA TIKANAN VURUŞLAR", "bagir": "BAĞIRMAN", "bomba": "PATLAYAN TOMBULLAR", "izin": "YERÇEKİMİ", "buldok": "BULDOK", "ayna": "AYNA TABAN", "hava": "HAVA DURUMU", "kargo": "KARGO", "gaz": "GAZLILARIN GAZI"}.get(id, id.to_upper())
			if W4Bilgi.PATRONS.has(id):
				title = "%s HEDİYELERİ" % W4Bilgi.PATRONS[id].theme
				W3Art.stamp(view, "w4_hami", W4Bilgi.PATRON_ORDER.find(id), Vector2(52, y), W3Art.PX * 0.4)
			elif W4Yol.ITEMS.has(id):
				title = W4Yol.ITEMS[id].name
				_item(id, Vector2(52, y), 0.8)
			elif id == "el" and yol.worn.has("el"):
				_item(yol.worn.el.id, Vector2(52, y), 0.8)
			else:
				W3Art.stamp(view, "w4_tek", 4, Vector2(52, y), W3Art.PX * 0.4)
		text(Vector2(70, y + 1), title, RetroUI.STICKER, 9)
		bar(Rect2(70, y + 5, 210, 4), part, RetroUI.ACCENT_AMBER)
		text(Vector2(288, y + 9), "%%%d" % roundi(part * 100.0), RetroUI.TEXT_LIGHT, 9)
	view.draw_circle(Vector2(410, 180), 62.0, Color(FREAK_TINT, 0.16))
	draw_hero(Vector2(410, 236), 1.25, yol.organs, yol.worn, Color.WHITE if won else Color(0.75, 0.7, 0.8), clock * 3.0 if won else 0.0, 9.0)
	W3Art.stamp(view, "w4_sey", 3, Vector2(516, 134), W3Art.PX)
	text(Vector2(530, 140), str(yol.laces), W4Yol.SOLES.cereyan.tint, 18)
	if not yol.news.is_empty():
		text(Vector2(486, 264), "DOLAPTAN BİRİ ÇIKTI: %s" % W4Bilgi.HEROES[yol.news[-1]].name, FREAK_TINT if int(clock * 4.0) % 2 == 0 else RetroUI.STICKER, 12, true, 4)
	elif won and yol.climb < yol.climb_top():
		text(Vector2(486, 264), "YENİ YOKUŞ: %s" % W4Bilgi.CLIMBS[yol.climb + 1][0], RetroUI.ACCENT_AMBER, 12, true, 4)
	_button(Rect2(490, 176, 126, 32), "MAHALLEYE DÖN", RetroUI.ACCENT_GREEN, _home, 13)
	_button(Rect2(490, 216, 126, 22), "HEMEN BİR DAHA", RetroUI.CHIP, _go, 10)
	stamp("w4_tek", 2 if _mouth > 0.05 else 0, Vector2(36, 330), 1.0)


# ---------------------------------------------------------------- çizim: defter

## DEFTER: yalnız bulunanlar yazar, bulunmayanın izi yoktur.
func _draw_book() -> void:
	_hot.clear()
	view.draw_rect(Rect2(0, 0, 640, 360), Color(RetroUI.INK_BLACK, 0.7))
	var page := Rect2(30, 14, 580, 332)
	view.draw_rect(page.grow(3.0), RetroUI.INK_BLACK)
	view.draw_rect(page, RetroUI.PANEL_BEIGE)
	text(Vector2(320, 33), "UCUBE DEFTERİ", RetroUI.TEXT_DARK, 16, true, 0)
	var tip := "Üstüne gel, ne yaptığını oku."
	var y := 34.0
	var leaves: Array[Array] = [
		[["ORGANLAR", "org:", W4Yol.ORDER], ["OLGUN HALLERİ", "evo:", W4Yol.ORDER], ["KAYNAŞMALAR", "fuse:", W4Yol.FUSE_ORDER], ["SİLAHLAR", "wpn:", W4Yol.WEAPONS], ["HUY DEĞİŞTİREN SİLAHLAR", "wevo:", W4Yol.WEAPONS], ["UCUBE EŞYALAR", "spell:", W4Yol.ITEM_ORDER.slice(6)], ["TEPKİMELER", "react:", W4Yol.REACTIONS.keys()], ["HATIRALAR", "relic:", W4Yol.RELIC_ORDER]],
		[["HEDİYELER", "hed:", W4Bilgi.GIFT_ORDER.slice(0, 20)], ["", "hed:", W4Bilgi.GIFT_ORDER.slice(20)], ["ORTAK İŞLER", "duo:", W4Bilgi.DUO_ORDER], ["YENİLEN BOSS'LAR", "boss:", W4Yol.BOSS_ORDER], ["SÜRÜNÜN HUYLARI", "huy:", W4Bilgi.HUY_ORDER], ["YOLDA GÖRÜLENLER", "olay:", W4Yol.EVENT_ORDER]],
	]
	var found := func(list: Array) -> bool: return list.any(func(part: Array) -> bool: return (part[2] as Array).any(func(id: String) -> bool: return str(part[1]) + id in yol.seen))
	if found.call(leaves[1]):
		for i in 2:
			_button(Rect2(40 + i * 62, 19, 56, 16), ["BEDEN", "YOL"][i], RetroUI.ACCENT_AMBER if _leaf == i else RetroUI.BEVEL_DARK, func() -> void:
				_leaf = i
				audio.play("ileri"), 9)
	for part: Array in leaves[_leaf]:
		var known: Array = (part[2] as Array).filter(func(id: String) -> bool: return str(part[1]) + id in yol.seen)
		if known.is_empty():
			continue
		text(Vector2(40, y + 10), part[0], RetroUI.PEN_GOLD, 8, false, 0)
		for i in known.size():
			var id: String = known[i]
			var cell := Rect2(40 + i * (33.0 if part[1] != "hed:" else 28.0), y + 13, 31 if part[1] != "hed:" else 27, 23)
			var on := cell.has_point(mouse)
			view.draw_rect(cell, RetroUI.STICKER if on else RetroUI.BEVEL_LIGHT)
			view.draw_rect(cell, RetroUI.INK_BLACK if on else RetroUI.BEVEL_DARK, false, 1.0)
			var mid := cell.get_center()
			var name := ""
			var words := ""
			match part[1]:
				"org:", "evo:", "fuse:":
					var ripe: bool = part[1] != "org:"
					var row := W4Yol.info(id, ripe)
					name = row.name
					words = row.text
					W3Art.stamp(view, "w4_ikon", organ_frame(id, 3 if ripe else 1), mid, W3Art.PX * 0.5)
				"wpn:", "wevo:":
					var row := W4Yol.ITEMS[id]
					name = row.name if part[1] == "wpn:" else row.evo
					words = row.text if part[1] == "wpn:" else row.evo_text
					_item(id, mid, 0.65)
				"react:":
					name = W4Yol.REACTIONS[id].name
					words = W4Yol.REACTIONS[id].text
					for k in 2:
						W3Art.stamp(view, "w4_taban", W4Yol.SOLE_ORDER.find(id.get_slice("+", k)), mid + Vector2(k * 14 - 7, 0), W3Art.PX * 0.75)
				"relic:":
					name = W4Yol.RELICS[id].name
					words = W4Yol.RELICS[id].text
					W3Art.stamp(view, "w4_hatira", W4Yol.RELIC_ORDER.find(id), mid, W3Art.PX * 0.65)
				"spell:":
					name = "%s, %s" % [W4Yol.ITEMS[id].name, W4Yol.ITEMS[id].spell[0]]
					words = W4Yol.ITEMS[id].spell[1]
					_item(id, mid, 0.65)
				"hed:":
					name = "%s, %s" % [W4Bilgi.GIFTS[id].name, W4Bilgi.PATRONS[W4Bilgi.GIFTS[id].of].name]
					words = W4Bilgi.gift_text(id, 3)
					W3Art.stamp(view, "w4_hediye", W4Bilgi.GIFT_ORDER.find(id), mid, W3Art.PX * 0.75)
				"duo:":
					name = W4Bilgi.DUOS[id].name
					words = W4Bilgi.DUOS[id].text
					W3Art.stamp(view, "w4_hediye", 40 + W4Bilgi.DUO_ORDER.find(id), mid, W3Art.PX * 0.75)
				"boss:":
					name = W4Yol.FOES[id].boss
					words = "Son hâli: " + (FORMS[id][1] as String).get_slice(": ", 1)
					W3Art.stamp(view, _boss_sheet(W4Yol.FOES[id].row), W4Yol.FOES[id].row % 3 * 4, mid, 0.13)
				"huy:":
					name = W4Bilgi.HUYS[id].name
					words = "%s. %s." % [W4Bilgi.HUYS[id].text, W4Bilgi.HUYS[id].tip]
					W3Art.stamp(view, "w4_huy", W4Bilgi.HUY_ORDER.find(id), mid, W3Art.PX)
				"olay:":
					name = W4Yol.EVENTS[id].name
					words = W4Yol.EVENTS[id].say
					W3Art.stamp(view, FACES[id][0], FACES[id][1], mid, 0.24)
			if on:
				tip = "%s: %s" % [name, words]
		y += 36.0
	text(Vector2(320, 338), tip, RetroUI.TEXT_DARK, 10, true, 0)
	_button(Rect2(538, 20, 64, 16), "KAPAT", RetroUI.ACCENT_RED, func() -> void: _book = false, 9)
