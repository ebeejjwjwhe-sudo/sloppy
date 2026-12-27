extends "res://scripts/menu_ui.gd"
## World 3'ün F2 HIZLI DENEME paneli: kapı, basamak ve Boss derdi olmadan istenen kata, olaya, çıldırmaya ya da Boss formuna gider.
## İlk basışta kaydın kopyası alınır ve diske yazma durur: burada ne olursa olsun oyuncunun kaydı değişmez. KAYDIMA DÖN kopyayı geri koyar.
## Oyuna yeni bir şey eklenince NEWS'in BAŞINA bir satır yaz: {title, text, kat, run: "oyna" | "cildir" | "son" | "olay:<id>" | "tarif:<id>" | "form:<0-2>"}.

const Lock := preload("res://scripts/admin_lock_ui.gd")
const NEWS: Array[Dictionary] = [
	{"title": "POLİGON: NUMARA VE ŞARJÖR", "text": "Nasıl vurduğun önemli: kafadan, havada, takladan. Her numara şarjöre bir mermi koyar, iki mermi dolunca sıradaki tık ÖZEL ATIŞ olur.", "kat": "poligon", "run": "tarif:numara"},
	{"title": "POLİGON: KOLİ BANDI", "text": "Üç balon iner. Mor balonu vur: Zımba ile Tost Makinesi bantlanır, tek silah olur, bir kılıf boşalır.", "kat": "poligon", "run": "tarif:bant"},
	{"title": "POLİGON: ON ÖZEL ATIŞ", "text": "Şarjör kendi kendine dolar, sen yalnız ateş et: karpuz, havai fişek, pinpon, çay molası... Onu da sırayla gelir.", "kat": "poligon", "run": "tarif:ozel"},
	{"title": "POLİGON: ÜÇ SON SİLAH", "text": "Projeksiyon cihazı, elektrik süpürgesi, bütün ofis. [F] ya da 1-3 ile değiştir.", "kat": "poligon", "run": "tarif:son"},
	{"title": "BÜFE: KARGO VE MUTFAK HATTI", "text": "Alet seç, mor yere koy: ikisi kaynaşır. Tabak giderken aletlerden soldan sağa geçer, yan yana iki ayrı tat LEZZET olur.", "kat": "bufe", "run": "tarif:kart"},
	{"title": "BÜFE: SIRA ÖNEMLİ", "text": "Beş alet hazır ama ikişer ikişer aynı tat. Bir alete tıkla, başka yere tıkla: yer değiştirirler. Daha çok lezzet çıkar.", "kat": "bufe", "run": "tarif:sira"},
	{"title": "BÜFE: HER ŞEY DAHİL", "text": "Altı lezzet tek tabakta. Müşteri alev üfler, patlar, turşu olur. Bütün kuyruk öder.", "kat": "bufe", "run": "tarif:hepsi"},
	{"title": "BÜFE: YAPAY ŞEF", "text": "Son alet: tabağı kendi yapar, hattan geçirir. YANARDAĞ ile KARA BUZDOLABI sağdaki listede.", "kat": "bufe", "run": "tarif:sef"},
	{"title": "PİYANGO: ÇİVİLER KAYNAŞIR", "text": "Bir çivi seç, mor halkalı çivinin üstüne çak: ikisi tek çivi olur. Yeşil halka seviye atlatır. [F] seçenekleri yeniler.", "kat": "piyango", "run": "tarif:kart"},
	{"title": "PİYANGO: TOP EL KURAR", "text": "Özel çivi topa kâğıt takar, beş kâğıt el açar: PER, KARE, FLOŞ. Aynı takım yan yana durunca BAĞ kurar, bir çarpış iki kâğıt verir.", "kat": "piyango", "run": "tarif:el"},
	{"title": "PİYANGO: EVRİMLEŞMİŞ ÇİVİLER", "text": "On iki çivinin evrimi aynı tahtada. Oyunda Sv.3 çivi ve kartta yazan geliştirme ister.", "kat": "piyango", "run": "tarif:evrim"},
	{"title": "PİYANGO: SON ÇİVİ", "text": "MAKİNENİN KALBİ: iki kaynaşmış çividen çıkar, attıkça bütün tahta çalar. JOKER ile KARA DELİK sağdaki listede.", "kat": "piyango", "run": "tarif:kalp"},
	{"title": "KUZU: KAYNAŞMA KARTI HAZIR", "text": "Bıçak ile Makas Sv.3: mor kartı seç, ikisi tek silah olur, bir yuva boşalır. Alttaki şerit sıradaki tarifleri gösterir, [F] kartları yeniler.", "kat": "kuzu", "run": "tarif:kart"},
	{"title": "KUZU: DÖRT HUY, ALTI TEPKİME", "text": "Ateş, buz, cereyan, virüs uyanık. Aynı koyunda iki huy buluşunca tepkime olur, zincirleme yayılır. Bulduğun [I] KATALOG'un TARİFLER sekmesine yazılır.", "kat": "kuzu", "run": "tarif:tepki"},
	{"title": "KUZU: SON KAYNAŞMA", "text": "KIYAMET YUMAĞI: iki kaynaşmış silah bir kez daha kaynaşınca çıkar. Öbür ikisi sağdaki listede.", "kat": "kuzu", "run": "tarif:son_dort"},
	{"title": "KATLAR KARIŞTI (çıldırma baştan)", "text": "Ekran çatlar, başka katların yaratıkları basar. Fareyi üstlerinden geçir, patlat: KAOS çıktıkça ekran sallanır, oyun hızlanır, renk kayar.", "kat": "maden", "run": "cildir"},
	{"title": "ALTTAKİ KAFASINI UZATIYOR", "text": "Çıldırma bitince zemin çatlar, bir alt katın yaratığı laf atar.", "kat": "poligon", "run": "son"},
]
const BOSS := "boss"
const ROW := 24
const EVENT_SLOTS := 16
## Hazır sayılan oynatarak öğreten dersler.
const LESSONS: Array[String] = ["gol_ders", "maden_ders3", "boss_makas", "koku"]
const GEAR: Array[String] = ["YOK", "YARI", "DOLU"]

var game: W3Game
## Denemeden önceki kayıt (JSON); boşsa deneme yok.
var _kept := ""
var _disk := false
var _pick := "gol"
var _gear := 1
var _new := 0
var _gear_buttons: Array[Button] = []
var _event_buttons: Array[Button] = []
var _names: Dictionary[String, Button] = {}
var _events: Array[Dictionary] = []
var _event_title: Label
var _news_title: Label
var _news_text: Label
var _state: Label
var _back: Button
var _badge := CanvasLayer.new()
## Kat hazır olunca başlayacak olay ya da çıldırmanın sonu.
var _due := ""


func _ready() -> void:
	layer = 101
	hide()
	var shade := ColorRect.new()
	shade.color = Color(RetroUI.BG_CRT, 0.75)
	_place(shade, Rect2(0, 0, 640, 360))
	var bar := RetroUI.dress_window(_panel(Rect2(14, 10, 612, 340), RetroUI.make_window_style()), "HIZLI DENEME  [F2]", true)
	RetroUI.close_button(bar).pressed.connect(close)
	_panel(Rect2(24, 36, 592, 46), RetroUI.make_inset_style())
	_news_title = _label("", Rect2(32, 38, 420, 16), 11, AMBER, false)
	_news_text = _label("", Rect2(32, 53, 424, 27), 9, PAPER, false)
	_news_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_small("GÖSTER", Rect2(462, 42, 92, 34), func() -> void: run(NEWS[_new].kat, NEWS[_new].run), GREEN, 12)
	_small(">", Rect2(560, 42, 48, 34), func() -> void:
		_new = (_new + 1) % NEWS.size()
		_sync(), PLAIN, 12)
	_label("KAT (adına bas: olayları sağda)", Rect2(26, 84, 306, 14), 9, INK, false)
	var order: Array[String] = []
	for data in W3Progress.rooms():
		order.append(data.id)
	order.insert(W3Progress.HATCH_ROOMS, BOSS)
	for i in order.size():
		var id := order[i]
		var y := 100 + i * ROW
		_names[id] = _small("BOSS" if id == BOSS else str(W3Kats.fact(id, "NAME")), Rect2(24, y, 138, 22), _select.bind(id), PLAIN, 9)
		var acts: Array = [["FORM 1", "form:0"], ["FORM 2", "form:1"], ["FORM 3", "form:2"]] if id == BOSS else [["OYNA", "oyna"], ["ÇILDIRT", "cildir"], ["SONU", "son"]]
		for k in acts.size():
			_small(acts[k][0], Rect2(166 + k * 58, y, 55, 22), run.bind(id, acts[k][1]), [GREEN, RED, PLAIN][k] if id != BOSS else RED, 9)
	_event_title = _label("", Rect2(350, 84, 266, 14), 9, INK, false)
	for i in EVENT_SLOTS:
		var button := _small("", Rect2(350 + (i % 2) * 134, 100 + (i / 2) * ROW, 131, 22), _run_event.bind(i), PLAIN, 8)
		_event_buttons.append(button)
	_label("GELİŞTİRME", Rect2(24, 298, 76, 22), 9, INK, false)
	for i in GEAR.size():
		_gear_buttons.append(_small(GEAR[i], Rect2(102 + i * 54, 298, 51, 22), func() -> void:
			_gear = i
			if trying():
				_equip()
			_sync(), PLAIN, 9))
	_back = _small("KAYDIMA DÖN", Rect2(484, 298, 132, 22), restore, AMBER, 10)
	_state = _label("", Rect2(24, 323, 592, 20), 9, INK)
	_badge.layer = 20
	var tag := Label.new()
	tag.text = "DENEME: KAYIT DURDU  [F2]"
	tag.add_theme_font_size_override("font_size", 8)
	tag.add_theme_color_override("font_outline_color", RetroUI.INK_BLACK)
	tag.add_theme_constant_override("outline_size", 4)
	tag.modulate = AMBER
	tag.position = Vector2(250, 346)
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge.add_child(tag)
	_badge.hide()
	add_child(_badge)
	_sync()


func _small(caption: String, bounds: Rect2, action: Callable, accent := PLAIN, font := 9) -> Button:
	var button := _button(caption, bounds, action, accent, font)
	button.focus_mode = Control.FOCUS_NONE
	button.clip_text = true
	return button


func _input(event: InputEvent) -> void:
	if not Lock.unlocked or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_F2:
		get_viewport().set_input_as_handled()
		if visible:
			close()
		elif not GameManager.is_admin_open and not get_tree().paused:
			open()
	elif visible and event.is_action(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func _exit_tree() -> void:
	if visible:
		GameManager.is_admin_open = false


func open() -> void:
	if game.kat != null:
		_pick = game.kat.id
	show()
	GameManager.is_admin_open = true
	_sync()


func close() -> void:
	hide()
	GameManager.is_admin_open = false


func trying() -> bool:
	return not _kept.is_empty()


func _select(id: String) -> void:
	_pick = id
	_sync()


func _sync() -> void:
	_news_title.text = "SON EKLENEN %d/%d:  %s" % [_new + 1, NEWS.size(), NEWS[_new].title]
	_news_text.text = NEWS[_new].text
	_events = events_of(_pick) + demos_of(_pick)
	_event_title.text = {"parkur": "PARKURLAR", BOSS: "BOSS: FORMU SOLDAN SEÇ"}.get(_pick, ("OLAYLAR ve + HAZIR ELLER: " if not demos_of(_pick).is_empty() else "OLAYLAR: ") + (_names[_pick].text))
	for i in EVENT_SLOTS:
		_event_buttons[i].visible = i < _events.size()
		if i < _events.size():
			_event_buttons[i].text = _events[i].name
	for id: String in _names:
		RetroUI.apply_button(_names[id], AMBER if id == _pick else PLAIN)
	for i in GEAR.size():
		RetroUI.apply_button(_gear_buttons[i], AMBER if i == _gear else PLAIN)
	_back.disabled = not trying()
	_state.text = "Deneme açık: kaydın güvende, burada olan yazılmıyor. KAYDIMA DÖN seni eski haline götürür." if trying() else "Bir düğmeye basınca kaydının kopyası saklanır. Deneme bitince KAYDIMA DÖN."
	_badge.visible = trying()


# ---------------------------------------------------------------- olaylar

## {id, name}: katın olayları, parkurda parkurların kendisi.
static func events_of(id: String) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	if id == "parkur":
		for i in W3Tracks.ORDER:
			list.append({"id": str(i), "name": W3Tracks.TEACH[i]})
	elif id != BOSS:
		var all: Variant = W3Kats.fact(id, "EVENTS")
		if all is Dictionary:
			for key: String in all:
				list.append({"id": key, "name": all[key].name})
		else:
			for item: Dictionary in all:
				list.append({"id": item.id, "name": item.name})
	return list


## Katın hazır elleri (DEMOS): F2'de olayların altında durur.
static func demos_of(id: String) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	var all: Variant = W3Kats.fact(id, "DEMOS") if W3Progress.room_index(id) >= 0 else null
	if all != null:
		for item: Dictionary in all:
			list.append({"id": item.id, "name": "+ " + str(item.name), "run": "tarif:" + str(item.id)})
	return list


func _run_event(at: int) -> void:
	run(_pick, _events[at].get("run", "olay:" + str(_events[at].id)))


# Her katın _start_event'i kendi türünü ister: sıra numarası, satırın kendisi ya da ad.
func _fire(which: String) -> void:
	var all: Variant = W3Kats.fact(game.kat.id, "EVENTS")
	if all is Dictionary:
		game.kat.call("_start_event", which)
		return
	for i in all.size():
		if all[i].id == which:
			if game.kat.id in ["poligon", "kuzu"]:
				game.kat.set("event_last", -1)
				game.kat.call("_start_event", i)
			else:
				game.kat.call("_start_event", all[i])


# ---------------------------------------------------------------- gidiş

## Panelin bütün düğmeleri buradan geçer (w3_check de bunu dener).
func run(id: String, what: String) -> void:
	if game.held or GameManager.guide_open:
		_state.text = "Önce konuşma ya da film bitsin (ESC geçer), sonra tekrar bas."
		return
	close()
	_leave()
	if not trying():
		game.progress.save()
		_kept = JSON.stringify(game.progress.state())
		_disk = game.progress.on_disk
		game.progress.on_disk = false
	_due = ""
	if id == BOSS:
		_to_boss(int(what.trim_prefix("form:")))
	else:
		_to_kat(id, what)
	_sync()


## Ne oynanıyorsa sessizce kapatır.
func _leave() -> void:
	game.cosku.stop()
	game.leave_kat()
	if game.lane != null:
		game.lane.running = false
		game.lane = null
	if game.boss != null:
		game.boss.queue_free()
		game.boss = null
		game.arena._clear()


func _stand(spot: Vector2) -> void:
	game.shaft.depth = game.shaft.target()
	game.rebuild()
	game.player.arrive(spot)
	game.player.climbing = false
	game._find_room()
	game._look = game._aim_camera()
	game.changed.emit()


func _to_boss(form: int) -> void:
	var p := game.progress
	p.boss_wins = 0
	p.opened = W3Progress.HATCH_ROOMS
	p.steps = W3Progress.steps_above(W3Progress.HATCH_ROOMS)
	p.hatch_open = true
	_equip()
	_stand(Vector2(-160, W3Arena.info().floor_y()))
	# Arena bir gerisinden başlatır.
	game.arena.reached = form + 1
	game.arena.start()


func _to_kat(id: String, what: String) -> void:
	var p := game.progress
	var at := W3Progress.room_index(id)
	p.hatch_open = true
	p.boss_wins = maxi(1, p.boss_wins)
	p.opened = W3Progress.COINS
	p.steps = W3Progress.all_steps()
	_equip()
	# Fiş baştan: kat kendi yoluyla da yeniden çıldırabilir.
	p.wild.erase(id)
	for item: Dictionary in W3Progress.job_list(id):
		p.jobs.erase(id + ":" + item.id)
	var room := game.rooms[at]
	_stand(Vector2(room.data.inward(W3Room.PLAY_AT), room.data.floor_y()))
	var mad := what in ["cildir", "son"]
	if mad:
		for item: Dictionary in W3Progress.job_list(id).slice(0, W3Progress.NEED):
			p.jobs[id + ":" + item.id] = float(item.need)
	if id == "parkur" and what != "oyna":
		game.enter_lane(int(what.trim_prefix("olay:")) if what.begins_with("olay:") else 0)
	else:
		game.enter_kat(room)
		if what != "oyna":
			game.kat.wild_skip()
	if what == "son" or what.begins_with("tarif:") or what.begins_with("olay:") and id != "parkur":
		_due = what


func _process(_delta: float) -> void:
	if _due.is_empty():
		return
	if _due == "son":
		if game.cosku.left > 0.0 and not game.kaos.frozen():
			game.cosku.left = minf(game.cosku.left, 5.0)
			_due = ""
		elif game.kat == null and game.lane == null:
			_due = ""
	elif game.kat == null:
		_due = ""
	elif game.kat.wild_ready() and _due.begins_with("tarif:"):
		game.kat.call("demo", _due.trim_prefix("tarif:"))
		_due = ""
	elif game.kat.wild_ready():
		_fire(_due.trim_prefix("olay:"))
		_due = ""


## Deneme kaydını seçilen geliştirme kadar donatır: konuşma ve ders araya girmez, bütün parkurlar açıktır.
func _equip() -> void:
	var p := game.progress
	for id: String in W3Lines.ids() + LESSONS:
		if id not in p.seen:
			p.seen.append(id)
	p.met_baki = true
	var share: float = [0.0, 0.5, 1.0][_gear]
	for data in W3Progress.rooms():
		p.feats[data.id] = maxf(p.feat(data.id), 999.0)
		for item: Dictionary in W3Kats.fact(data.id, "BOARD"):
			if item.id != "yavru":
				p.boards[data.id + ":" + item.id] = int(ceilf(int(item.most) * share))
	for i in W3Progress.COINS:
		p.wallet[i] = maxf(p.wallet[i], 500.0)
	for i in p.laps.size():
		if p.laps[i] == 0:
			p.laps[i] = 1
			p.best[i] = W3Tracks.data(i).times[0]
	p.fresh_combos()
	game.changed.emit()


## Denemeden önceki kayda döner, diske yazma yeniden açılır.
func restore() -> void:
	if not trying():
		return
	close()
	_leave()
	_due = ""
	var p := game.progress
	p.restore(JSON.parse_string(_kept))
	p.on_disk = _disk
	_kept = ""
	game.arena.reached = 0
	for room in game.rooms:
		room.refresh_rules()
	_stand(Vector2.ZERO)
	_sync()
