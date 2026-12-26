extends "res://scripts/w3/kat/w3_maden_cizim.gd"
## ZİP MADENİ: kaz, tırman, 3x3'lük dünya parçasını SIKIŞTIR, cebinde taşı, istediğin yere aç ya da yüzeyde sat.
## Zemin, odalar ve paket: w3_maden_zemin.gd. Görünüş ve ekranda duran durum: w3_maden_cizim.gd. Burada kurallar var.

const NAME := "ZİP MADENİ"
const ICON := ["yarasa", 1, 0.6, 5]
const HOW: Array[String] = [
	"SOL TIK kazar ve vurur. Duvara yaslanıp BOŞLUK: tırman.",
	"SAĞ TIK: 3x3'lük parçayı SIKIŞTIR, cebine at. Bir daha: aç.",
	"Cevher, tuzak, yaratık, dükkân: çerçeveye giren pakete girer.",
	"Asansörde W bedava çıkarır. [2] vinç çağırır, pay keser.",
]
const GOAL := 150.0
const GOAL_TEXT := "Yüzeye çıkan cevher"
const BOARD: Array[Dictionary] = [
	{"id": "matkap", "name": "KAZMA", "text": "Daha sert vurur. Alt katmanlar bunsuz açılmaz.", "cost": 5.0, "grow": 1.55, "most": 10, "value": 0.5, "unit": "x", "sheet": "disket_bicak", "frame": 0},
	{"id": "bagaj", "name": "SIRT ÇANTASI", "text": "Daha çok cevher sığar. Fermuarı kapanmıyor, bağladık.", "cost": 6.0, "grow": 1.6, "most": 10, "value": 2.0, "unit": "+", "base": 8.0, "sheet": "cop", "frame": 0},
	{"id": "pil", "name": "FENER PİLİ", "text": "Deneme süren uzar. Pil bitince pencere seni bulur.", "cost": 7.0, "grow": 1.5, "most": 10, "value": 7.0, "unit": "sn", "base": 60.0, "sheet": "hizlandirici", "frame": 0},
	{"id": "far", "name": "UZUN FAR", "text": "Işık ve sıkıştırma çerçevesi daha uzağa yetişir.", "cost": 9.0, "grow": 1.5, "most": 7, "value": 0.14, "unit": "%", "sheet": "miknatis", "frame": 0},
	{"id": "oran", "name": "SIKIŞTIRMA ORANI", "text": "Paketler çok daha pahalıya satılır, daha çabuk sıkışır.", "cost": 11.0, "grow": 1.65, "most": 8, "value": 0.25, "unit": "x", "sheet": "dosya", "frame": 5},
	{"id": "deger", "name": "TARTI HİLESİ", "text": "Her cevher daha pahalıya gider. Tartıya basan parmak bizim.", "cost": 12.0, "grow": 1.7, "most": 10, "value": 0.2, "unit": "x", "sheet": "dis", "frame": 0},
	{"id": "kask", "name": "KARTON KASK", "text": "Bir can daha. İçinde hâlâ pizza kokusu var.", "cost": 14.0, "grow": 2.2, "most": 4, "value": 1.0, "unit": "+", "base": 3.0, "sheet": "yama", "frame": 0},
	{"id": "vinc", "name": "VİNÇ ANLAŞMASI", "text": "Vinç daha çabuk gelir, senden daha az pay keser.", "cost": 15.0, "grow": 1.6, "most": 7, "value": 0.25, "unit": "x", "sheet": "kapan_el", "frame": 4},
	{"id": "dinamit", "name": "DİNAMİT", "text": "Her inişte daha çok dinamit. Fitili de kısalttık, hayırlısı.", "cost": 18.0, "grow": 1.7, "most": 6, "value": 1.0, "unit": "+", "base": 1.0, "sheet": "hata", "frame": 0},
	{"id": "damar", "name": "DAMAR KOKUSU", "text": "Yeni madenlerde daha çok cevher çıkar, altın ve kalıntı sıklaşır.", "cost": 24.0, "grow": 1.65, "most": 8, "value": 0.12, "unit": "%", "sheet": "yaldiz", "frame": 0},
	{"id": "yarasa", "name": "EVCİL YARASA", "text": "Işığındaki cevheri kendi kemirir, ayağına getirir. Öbür yarasalar sana dokunmaz.", "cost": 60.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "yarasa", "frame": 1, "kind": "u", "bad": "Her 7. cevheri yutar. Geğirir de.", "need": 20.0},
	{"id": "icice", "name": "İÇ İÇE ZİP", "text": "İkinci cep: iki paket birden taşırsın, ikisi birlikte satılırsa her biri 1.5 kat eder. [3] sonuncuyu açar.", "cost": 140.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "dosya", "frame": 0, "kind": "u", "bad": "İki cep de doluyken ağırlaşır, daha alçak zıplarsın.", "need": 45.0},
	{"id": "zipbomba", "name": "ZİP BOMBASI", "text": "Paketi toprağın içine açarsan patlar: içindeki cevherler iki kat değerle saçılır.", "cost": 260.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "hata", "frame": 1, "kind": "u", "bad": "Yakında durursan seni de açar.", "need": 75.0},
	{"id": "solucan", "name": "SOLUCAN EHLİYETİ", "text": "Solucanın sırtına atlayınca binersin: 8 saniye sen sürersin, önüne geleni yer.", "cost": 380.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "tohum", "frame": 0, "kind": "u", "bad": "Solucan her katmanda uyanır. Ağız tarafı hâlâ ağız.", "need": 105.0},
	{"id": "salgin", "name": "PATLAYAN SALGIN", "text": "Mavi ekrana dönen cevher sönerken patlar, yanındakine bulaşır, o da patlar.", "cost": 600.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "virus", "frame": 0, "kind": "u", "bad": "Gürültü iki kat artar.", "need": 140.0},
	{"id": "sendika", "name": "MADENCİ SENDİKASI", "text": "Üç kâğıt işçi peşinden iner, kendi kazar, cevheri doğrudan yüzeye yollar.", "cost": 900.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "cikti", "frame": 0, "kind": "u", "bad": "Arada grev yaparlar. Yanlarına gidip özür dilemen gerekir.", "need": 180.0},
]
const DEX: Array[Dictionary] = [
	{"id": "zip", "name": ".ZIP", "text": "İçinden bir .zip daha çıktı.", "rare": 0, "sheet": "dosya", "frame": 0},
	{"id": "rar", "name": ".RAR", "text": "Deneme süresi 9.000 gün önce bitti.", "rare": 0, "sheet": "dosya", "frame": 3},
	{"id": "yedi", "name": ".7Z", "text": "Küçük, yoğun, kendini beğenmiş.", "rare": 1, "sheet": "dosya", "frame": 5},
	{"id": "sifreli", "name": "ŞİFRELİ ARŞİV", "text": "Şifre 1234'müş. Boşuna uğraştın.", "rare": 2, "sheet": "carpi", "frame": 0},
	{"id": "bozuk", "name": "BOZUK DİSK", "text": "Bazen beş para etmez, bazen beş kat eder.", "rare": 1, "sheet": "hata", "frame": 0},
	{"id": "altin", "name": "ALTIN SEKTÖR", "text": "Disk de olsa altın altındır.", "rare": 3, "sheet": "yaldiz", "frame": 0},
	{"id": "ram", "name": "RAM KRİSTALİ", "text": "Yalayınca pil doluyor. Nedenini sorma.", "rare": 1, "sheet": "yama", "frame": 0},
	{"id": "odev", "name": "1998 ÖDEVİ", "text": "Teslim tarihi biraz geçmiş.", "rare": 2, "sheet": "cikti", "frame": 0},
	{"id": "sonson", "name": "SON_SON_GERÇEK.ZIP", "text": "Yanında SON_SON_GERÇEK_2 de vardı.", "rare": 2, "sheet": "dosya", "frame": 1},
	{"id": "kemik", "name": "BULDOK'UN KEMİĞİ", "text": "Üstünde 'kime ne' yazıyor.", "rare": 3, "sheet": "buldok_k", "frame": 0},
	{"id": "corap", "name": "TEK ÇORAP.JPG", "text": "Diğer teki hiç indirilmemiş.", "rare": 3, "sheet": "tablo_raf", "frame": 0},
	{"id": "readme", "name": "BENİOKU.TXT", "text": "Yirmi yıldır kimse okumadı. Sen de okuma.", "rare": 2, "sheet": "dosya", "frame": 4},
	{"id": "bosluk", "name": "BOŞ KLASÖR", "text": "4 GB. İçi boş. Ağırlığı duygusal.", "rare": 4, "sheet": "dosya", "frame": 4},
	{"id": "dis", "name": "AKIL DİŞİ", "text": "Solucanın değil. Kimin olduğu araştırılıyor.", "rare": 4, "sheet": "dis", "frame": 0},
	{"id": "paket", "name": "YENİ_ARŞİV (1).ZIP", "text": "İlk paketin. İçinde bir oda parçası var, hâlâ nefes alıyor.", "rare": 1, "sheet": "dosya", "frame": 5},
	{"id": "sandik", "name": "KİLİTLİ SANDIK", "text": "Anahtarı yan odadaymış. Hep öyledir.", "rare": 2, "sheet": "carpi", "frame": 1},
	{"id": "lisans", "name": "ALTIN LİSANS PUTU", "text": "Tarihte bir kişi satın almış. Heykelini dikmişler.", "rare": 4, "sheet": "yaldiz", "frame": 1},
	{"id": "gulle", "name": "CD YUMAĞI", "text": "On bin korsan CD birbirine yapışmış. Yuvarlanmayı seviyor.", "rare": 3, "sheet": "hata", "frame": 2},
	{"id": "korsan", "name": "KORSAN CD'Cİ", "text": "'Abi orijinalinden iyi bu.' Dükkânı cebe atılınca hiç gülmüyor.", "rare": 3, "sheet": "korsan", "frame": 0},
	{"id": "deneme", "name": "DENEME SÜRESİ", "text": "Kapat tuşu var ama kapatan yok. Değdiği cevheri lisanslar.", "rare": 3, "sheet": "carpi", "frame": 0},
	{"id": "uyuyan", "name": "ZİP YARASASI", "text": "Fermuarı açık unutulmuş.", "rare": 1, "sheet": "yarasa", "frame": 1},
	{"id": "virus", "name": "GEZGİN VİRÜS", "text": "Kenara gelince döner. Hayatta tek bildiği bu.", "rare": 1, "sheet": "virus", "frame": 0},
	{"id": "solucan", "name": "DİŞLİ SOLUCAN", "text": "Diskin tamamını okudu. Beğenmedi.", "rare": 4, "sheet": "tohum", "frame": 0},
	{"id": "gaz", "name": "SIKIŞMIŞ GAZ", "text": "Dosya fazla sıkıştırılınca böyle oluyor.", "rare": 1, "sheet": "tohum", "frame": 1},
	{"id": "islemci", "name": "KIZGIN İŞLEMCİ", "text": "Fanı 2011'de durmuş. O durmamış.", "rare": 2, "sheet": "yama", "frame": 1},
	{"id": "patron", "name": "SENDİKA TEMSİLCİSİ", "text": "Çay molası pazarlık konusu değil.", "rare": 3, "sheet": "cikti", "frame": 1},
	{"id": "dip", "name": "DEV FERMUAR", "text": "Açınca altından yeni bir maden çıktı. Mantıklı.", "rare": 5, "sheet": "tebrik", "frame": 0},
]
const RULES: Dictionary = {
	"yuvarla": {"name": "TOP CEVHER", "text": "Kırdığın cevher top olur, tünel açarak yuvarlanır, ezdiği toprağın cevherini de çıkarır."},
	"buyume": {"name": "HORMONLU DAMAR", "text": "Işığında bekleyen cevher şişer, üç katına kadar eder. İyice şişenin içinden virüs çıkabilir."},
	"tekrar": {"name": "HAYALET KAZI", "text": "Kırdığın cevher az sonra hayalet olup bir daha düşer. Hayalet çantada yer kaplamaz."},
	"bulasma": {"name": "MAVİ DAMAR", "text": "Cevher kırılınca yanındakiler mavi ekrana döner, zincirleme çözülür."},
	"kavga": {"name": "ARŞİV KAVGASI", "text": "Işıkta yan yana duran cevherler birbirine girer. Kazanan ötekini yutar, değeri toplanır."},
	"miknatis": {"name": "METAL HIRSI", "text": "Yakındaki cevherler topraktan kendileri sökülür, uzaktan sana uçar."},
	"yercekimsiz": {"name": "HAFİF YÜK", "text": "Kayalar düşmez, daha yükseğe zıplarsın, çantaya sığmayan cevher yüzeye süzülüp satılır."},
}
const COMBOS: Array[Dictionary] = [
	{"id": "halat", "a": "vinc", "b": "bagaj", "name": "SÜPÜREN HALAT", "text": "Yukarı çekilirken yolun kenarındaki cevherler de sökülüp gelir."},
	{"id": "damardan", "a": "dinamit", "b": "damar", "name": "DAMARDAN DİNAMİT", "text": "Patlamayla çıkan cevher 1.5 kat eder."},
	{"id": "vitrin", "a": "far", "b": "oran", "name": "GENİŞ EKRAN", "text": "Sıkıştırma çerçevesi 5x3 olur."},
	{"id": "kuduz", "a": "yarasa", "b": "salgin", "name": "KUDUZ YARASA", "text": "Yarasanın ısırdığı her yer mavi ekrana bulaşır."},
	{"id": "otobus", "a": "solucan", "b": "bagaj", "name": "SOLUCAN OTOBÜSÜ", "text": "Solucana 14 saniye binersin, topladığın cevher iki kat eder."},
	{"id": "matruska", "a": "icice", "b": "zipbomba", "name": "MATRUŞKA", "text": "Bomba iki kez patlar, ikincisi daha geniş."},
	{"id": "mesai", "a": "sendika", "b": "pil", "name": "FAZLA MESAİ", "text": "İşçiler her cevherde sana 1.5 saniyelik pil getirir."},
	{"id": "grizu", "a": "dinamit", "b": "piyango:usta", "name": "GRİZU İKRAMİYESİ", "text": "Gaz cebi patlayınca üç cevher fışkırır. Yedide biri altındır."},
]
const BAKI: Dictionary = {
	"istif": {"need": "bagaj", "name": "SIRTTA TAŞIR", "text": "Baki de yüklenir: çanta yarı yarıya büyür, vinç pay kesmez."},
	"hinc": {"need": "dinamit", "name": "KAN DAVASI", "text": "Sana dokunana Baki bedava dinamit fırlatır."},
	"uyku": {"need": "matkap", "name": "UYURGEZER KAZI", "text": "Elini çekince Baki en yakın cevheri senin yerine kazar."},
	"kibir": {"need": "far", "name": "TERTEMİZ ÇIKIŞ", "text": "Hiç darbe yemeden dolu çantayla çıkarsan yük 1.6 kat eder."},
	"obur": {"need": "matkap", "name": "TOPRAK YİYEN", "text": "Topladığın her cevher kazmayı %8 güçlendirir, iki katına kadar. Durunca acıkır."},
}

const RELICS: Array[String] = ["odev", "sonson", "readme", "kemik", "corap", "bosluk", "dis"]
const RUN := 104.0
const GRAVITY := 760.0
const JUMP := 248.0
const FALL_MOST := 340.0

## Yalnız kuralların gördüğü durum.
var _want := 0.0
var _coyote := 0.0
var _lock := 0.0
var _lock_way := 0.0
var _air := 0
var _dash_left := 0.0
var _dash_wait := 0.0
var _fall_from := 0.0
var _hold_up := 0.0
var _was_up := false
var _idle := 0.0
var _hunger := 0.0
var _swing_wait := 0.0
var _freeze := 0.0
var _kept_alt := false
var _kept_digit := 0
var _down := false
var _cut_share := 0.0
var _goal_y := 0.0
var _pulse_left := 0.0
var _slow_pulse := 0.0
var _next_event := 34.0
var _last_event := ""
var _event_beat := 0.0
var _vein: Array[int] = []
var _echo: Array[Dictionary] = []
var _belt_left := 0.0
var _bite := 0.0
var _swallowed := 0
var _band_seen := -1
var _bands_met: Array[int] = []
var _broken := 0
var _bot_way := Vector2.ZERO
var _bot_left := 0.0
var _bot_still := 0.0
var _bot_at := Vector2.ZERO
var _bot_col := 7
var _bot_goal := -1
var _bot_keep := 0.0
## Açılan maden, en derin satır ve durak; kattan çıkıp girince korunur.
static var _kept := Vector3i(1, 0, 0)
static var _kept_for := 0


func begin() -> void:
	if _kept_for == game.progress.get_instance_id():
		_archive = _kept.x
		_record = _kept.y
		_opened = _kept.z
	_new_mine()
	_refit()
	_lesson = 9 if "maden_ders" in game.progress.seen else 0
	if not quiet:
		_paint_sheet()


## Yarıda bırakılan yük boşa gitmesin: çıkarken de satılır.
func finish() -> void:
	_kept = Vector3i(_archive, _record, _opened)
	_kept_for = game.progress.get_instance_id()
	_pack_up(0.3)
	for item in _belt:
		game.earn(index, float(item.value) * (1.0 + up("deger")))
	_belt.clear()


# ---------------------------------------------------------------- güçler

func _cap() -> int:
	var cap := 8 + int(up("bagaj"))
	return int(cap * 1.5) if baki("istif") else cap


func _fuel_max() -> float:
	return 60.0 + up("pil")


func _hearts_max() -> int:
	return 3 + int(up("kask"))


func _pocket_max() -> int:
	return 2 if has_up("icice") else 1


func _frame_size() -> Vector2i:
	return Vector2i(5, 3) if combo("vitrin") else Vector2i(3, 3)


func _light() -> float:
	var tired := 0.5 + 0.5 * clampf(_fuel / 20.0, 0.0, 1.0)
	return 104.0 * (1.0 + up("far")) * reach() * tired * (0.55 if _is("kesinti") else 1.0)


func _zip_reach() -> float:
	return 92.0 * (1.0 + up("far")) * reach()


func _drill() -> float:
	return (1.0 + up("matkap")) * strength() * (1.0 + _hunger)


func _weight() -> int:
	var sum := 0
	for item in _load:
		sum += int(not item.free)
	return sum


func _rope_cut() -> float:
	return 0.0 if baki("istif") else 0.21 * (1.0 - lv("vinc") / 7.0)


## Şu an satılsa yükün çarpanı: derinlik, dolu çanta, temiz çıkış serisi, maden numarası.
func _mult() -> float:
	var fill := minf(float(_weight()) / _cap(), 1.5)
	var worth := (0.4 + 0.02 * _deep) * (1.0 + 0.4 * fill) * (1.0 + 0.08 * mini(_streak, 6)) * (1.0 + 0.3 * (_archive - 1))
	if baki("kibir") and _clean and fill >= 1.0:
		worth *= 1.6
	return worth


func _pack_value(pack: Dictionary) -> float:
	var info := _pack_info(pack)
	return float(info.worth) * float(info.ratio) * 1.3 * (1.0 + up("oran")) * (1.5 if _pockets.size() > 1 else 1.0)


func _refit() -> void:
	_fuel = _fuel_max()
	_hearts = _hearts_max()
	_bombs = 1 + int(up("dinamit"))


# ---------------------------------------------------------------- adım

func step(delta: float) -> void:
	if pad.hop:
		_want = 0.12
	# Vuruş donmasında basılan tuş kaybolmaz.
	if _freeze > 0.0 and not quiet:
		_freeze -= delta
		_kept_alt = _kept_alt or pad.alt
		_kept_digit = pad.digit if pad.digit > 0 else _kept_digit
		return
	pad.alt = pad.alt or _kept_alt
	pad.digit = pad.digit if pad.digit > 0 else _kept_digit
	_kept_alt = false
	_kept_digit = 0
	_safe = maxf(0.0, _safe - delta)
	_swing_wait -= delta
	_swing = maxf(0.0, _swing - delta)
	_zip_wait = maxf(0.0, _zip_wait - delta)
	_hunger = maxf(0.0, _hunger - delta * 0.04)
	_noise = maxf(0.0, _noise - delta * 1.1)
	_mood = maxf(0.0, _mood - delta)
	_pulse_left -= delta
	if _pulse_left <= 0.0:
		_pulse_left = 0.2
		_pulse()
	match _mode:
		WALK:
			_step_walk(delta)
			_step_hands(delta)
		LIFT, DROP:
			_step_lift(delta)
		RIDE:
			_step_ride(delta)
	_step_fuel(delta)
	_step_ground(delta)
	_step_loose(delta)
	_step_foes(delta)
	_step_shots(delta)
	_step_sticks(delta)
	_step_ghost(delta)
	_step_worm(delta)
	_step_event(delta)
	_step_crew(delta)
	_step_belt(delta)
	_step_lesson()
	for n in range(_anims.size() - 1, -1, -1):
		_anims[n].age += delta
		if _anims[n].age > 0.3:
			_anims.remove_at(n)
	if not _receipt.is_empty():
		_receipt.left -= delta
		if _receipt.left <= 0.0:
			_receipt = {}
	var look := clampf(_pos.y + clampf(_vel.y * 0.08, -10.0, 26.0) + 12.0, -40.0, ROWS * CELL - 160.0)
	_cam = lerpf(_cam, look, 1.0 - exp(-delta * 8.0))


func _step_walk(delta: float) -> void:
	_want -= delta
	_coyote -= delta
	_lock -= delta
	_dash_left -= delta
	_dash_wait -= delta
	var light := rule("yercekimsiz")
	var heavy := has_up("icice") and _pockets.size() > 1
	var go := pad.move.x if _lock <= 0.0 else _lock_way
	var fast := RUN * clampf(swift(), 0.8, 1.5) * (0.35 if not _press.is_empty() else 1.0)
	_vel.x = move_toward(_vel.x, go * fast, (1100.0 if _grounded else 700.0) * delta)
	if absf(pad.move.x) > 0.3 and _swing <= 0.0:
		_face = signf(pad.move.x)
	var side := 0
	for n: int in [1, -1]:
		var x := _pos.x + n * (HX + 3.0)
		if not _grounded and (_solid(Vector2(x, _pos.y - 4.0)) or _solid(Vector2(x, _pos.y + 6.0))) and _pos.y > 0.0:
			side = n
	_wall = side if side != 0 and pad.move.x * side > 0.3 else 0
	if _wall != 0 and _vel.y > 42.0:
		_vel.y = 42.0
		_fall_from = _pos.y
	if pad.dash and _dash_wait <= 0.0 and can_move("atil"):
		_dash_left = 0.15
		_dash_wait = 0.8
		_vel = Vector2(_face * 330.0, 0)
		play("atil")
	if _want > 0.0:
		var high := JUMP * (1.2 if light else 1.0) * (0.86 if heavy else 1.0)
		if _coyote > 0.0:
			_hop(high)
		elif side != 0:
			_hop(high * 0.95)
			_vel.x = -side * 92.0
			_lock_way = -side
			_lock = 0.09
			_puff(_pos + Vector2(side * HX, 6))
		elif _air > 0 and can_move("cift"):
			_air -= 1
			_hop(high * 0.92)
			_puff(_pos + Vector2(0, HY))
	if _jet > 0.0 and pad.jump and not _grounded and _vel.y > -150.0 and _lock <= 0.0:
		_vel.y = move_toward(_vel.y, -150.0, 1900.0 * delta)
		_jet -= delta
		_fall_from = _pos.y
		play("roket", 1.6, 220, -8.0)
	elif _dash_left > 0.0:
		_vel = Vector2(_face * 330.0, 0)
	else:
		var pull := GRAVITY * (0.6 if light else 1.0)
		if _vel.y < 0.0 and not pad.jump:
			pull *= 2.0
		_vel.y = minf(_vel.y + pull * delta, FALL_MOST)
	var speed := _vel.y
	var body := {"at": _pos, "vel": _vel}
	var hit := _slide(body, Vector2(HX, HY), delta)
	_pos = body.at
	_vel = body.vel
	_pos.y = maxf(_pos.y, -90.0)
	if _dash_left > 0.0 and hit.x != 0:
		var front := _cell(_pos + Vector2(hit.x * (HX + 6.0), 0))
		if front >= 0:
			_hit(front, _drill() * 3.0)
		_dash_left = 0.0
	var was := _grounded
	_grounded = hit.y > 0
	if _vel.y < 0.0:
		_fall_from = _pos.y
	if _grounded:
		_coyote = 0.1
		_air = 1
		if not was:
			_land = 0.12
			if speed > 160.0:
				play("kon", 1.1)
				_puff(_pos + Vector2(0, HY))
			if _pos.y - _fall_from > CELL * 10.0:
				_hurt(1, _pos)
		_fall_from = _pos.y
	_land = maxf(0.0, _land - delta)
	_stride += absf(_vel.x) * delta
	_touch_ground(speed)
	var deep := _row_now()
	_deep = maxi(_deep, deep)
	_record = maxi(_record, deep)
	if _pos.y > 30.0:
		_down = true
	elif _pos.y < -2.0 and _down:
		_arrive()
	_step_stops(delta)


func _hop(speed: float) -> void:
	_vel.y = -speed
	_want = 0.0
	_coyote = 0.0
	_grounded = false
	play("zipla", randf_range(0.95, 1.1))


## Ayağın altı: cam, sıcak işlemci.
func _touch_ground(speed: float) -> void:
	var foot := _cell(_pos + Vector2(0, HY - 3.0))
	if foot >= 0 and _kind[foot] == SPIKE and speed > 70.0:
		_hurt(1, _center(foot))
		_vel.y = -170.0
	var under := _cell(_pos + Vector2(0, HY + 3.0))
	if _grounded and under >= 0 and _kind[under] == HOT and _safe <= 0.0:
		_hurt(1, _center(under))
		_vel.y = -190.0


## Asansör durakları, vinç çağırma, dükkân.
func _step_stops(delta: float) -> void:
	var row := _row_now()
	var band := _band_of(row)
	var ask := pad.move.y < -0.5
	if _pos.y > 0.0 and band != _band_seen:
		_band_seen = band
		if not band in _bands_met and _lesson >= 2:
			_bands_met.append(band)
			_banner = {"name": BAND_NAMES[band], "text": BAND_WORDS[band], "left": 3.0, "tint": BAND_TINT[band].lightened(0.45)}
	_at_stop = band > 0 and row % BAND < 2 and absf(_pos.x - WIDE * 0.5) < 34.0
	if _at_stop and band > _opened:
		_opened = band
		_hearts = mini(_hearts + 1, _hearts_max())
		shout("DURAK AÇILDI: " + BAND_NAMES[band], RetroUI.ACCENT_GREEN)
		play("asansor")
	if _pos.y < 0.0 and pad.digit >= 2 and pad.digit <= _opened + 1:
		_mode = DROP
		_goal_y = (pad.digit - 1) * BAND * CELL + CELL * 2.0 - HY
		_pos.x = WIDE * 0.5
		_vel = Vector2.ZERO
		play("asansor", 0.8)
		return
	if _at_stop and _grounded and ask:
		_hold_up += delta
		if _hold_up > 0.25:
			_go_up(0.0)
	else:
		_hold_up = 0.0
	if _pos.y > 24.0 and pad.digit == 2 and _rope_wait <= 0.0:
		_rope_wait = 2.4 / (1.0 + up("vinc"))
		play("zincir")
	elif _rope_wait > 0.0:
		_rope_wait -= delta
		if _rope_wait <= 0.0:
			_go_up(_rope_cut())
	# Dükkân: malın önünde yukarı bas.
	_offer = {}
	for foe in _foes:
		if foe.kind == "mal" and foe.at.distance_to(_pos) < 17.0:
			_offer = foe
			if ask and not _was_up:
				_buy(foe)
			break
	_was_up = ask


func _price() -> float:
	return roundf(7.0 * (1.0 + _band_of(_row_now())) * (1.0 + 0.5 * (_archive - 1)))


func _buy(foe: Dictionary) -> void:
	var purse := game.progress.wallet
	if purse[index] < _price():
		play("ret")
		_word(_pos, "PARAN YETMİYOR", RetroUI.ACCENT_RED)
		return
	purse[index] -= _price()
	_foes.erase(foe)
	_gift(foe.ware)
	play("al")


func _gift(ware: int) -> void:
	match ware:
		HEART:
			_hearts = mini(_hearts + 1, _hearts_max() + 1)
			_word(_pos, "+1 CAN", Color("ff7a9a"))
		TNT:
			_bombs += 3
			_word(_pos, "+3 DİNAMİT", RetroUI.ACCENT_RED)
		RAM:
			_fuel += 25.0
			_word(_pos, "+25 SN PİL", RetroUI.ACCENT_GREEN)
		ROCKET:
			_jet += 6.0
			_word(_pos, "CRACK'Lİ ROKET: BOŞLUK BASILI", RetroUI.SHIELD_BLUE)
		PAPER:
			_paper = true
			_word(_pos, "SAHTE LİSANS: SÜRE DOLMAZ", RetroUI.ACCENT_AMBER)


func _go_up(share: float) -> void:
	_mode = LIFT
	_goal_y = -HY
	_cut_share = share
	_rope_wait = 0.0
	_press = {}
	_vel = Vector2.ZERO
	play("asansor")


func _step_lift(delta: float) -> void:
	var speed := maxf(280.0, absf(_goal_y - _pos.y) * 1.5) * (1.0 + up("vinc") * 0.5)
	_pos.y = move_toward(_pos.y, _goal_y, speed * delta)
	_fall_from = _pos.y
	if _mode == LIFT and combo("halat"):
		for x: float in [-CELL, 0.0, CELL]:
			var i := _cell(_pos + Vector2(x, 0))
			if i >= 0 and _ore[i] > 0 and _kind[i] == DIRT:
				_load.append({"ore": _ore[i], "worth": ORE_WORTH[_ore[i]] * _big[i], "free": true})
				_ore[i] = 0
	if is_equal_approx(_pos.y, _goal_y):
		if _mode == LIFT:
			_mode = WALK
			_arrive()
		else:
			_mode = WALK
			_down = true
			_deep = _row_now()


# ---------------------------------------------------------------- eller: kazma, sıkıştırma, dinamit

func _aim() -> Vector2:
	return Vector2(pad.aim.x - LEFT, pad.aim.y - MID + _cam)


func _step_hands(delta: float) -> void:
	var way := (_aim() - _pos).normalized()
	_target = -1
	for d in range(6, 40, 3):
		var at := _pos + way * d
		if _solid(at):
			_target = _cell(at)
			break
	if absf(pad.move.x) + absf(pad.move.y) > 0.2 or pad.fire:
		_idle = 0.0
	else:
		_idle += delta
	if pad.fire and _swing_wait <= 0.0 and _press.is_empty():
		_swing_wait = 0.19 / clampf(swift(), 0.7, 1.7)
		_swing = 0.16
		_swing_way = way
		if absf(way.x) > 0.25:
			_face = signf(way.x)
		_strike(way)
	elif baki("uyku") and _idle > 0.8 and _swing_wait <= 0.0:
		var pick := _nearest(_lit, 90.0)
		if pick >= 0:
			_swing_wait = 0.24
			_sleepy = _center(pick)
			_hit(pick, _drill())
	if pad.digit == 1 and _bombs > 0:
		_bombs -= 1
		_throw(way * 190.0 + Vector2(0, -50))
	# Paket
	_zip_cell = _aim_cell()
	if _press.is_empty():
		if (pad.alt and _pockets.size() >= _pocket_max() or pad.digit == 3) and not _pockets.is_empty():
			_unzip()
		elif pad.alt and _pockets.size() < _pocket_max():
			_squeeze()
	else:
		_press.left -= delta
		_vel.x *= 0.9
		if _press.left <= 0.0:
			_zip()


## İmlecin altındaki hücre, çerçeve menziline çekilmiş.
func _aim_cell() -> int:
	var at := _pos + (_aim() - _pos).limit_length(_zip_reach())
	return _cell(Vector2(clampf(at.x, 1.0, WIDE - 1.0), clampf(at.y, 1.0, ROWS * CELL - 1.0)))


func _strike(way: Vector2) -> void:
	var landed := false
	for foe: Dictionary in _foes.duplicate():
		var gap: Vector2 = foe.at - _pos
		if foe.kind != "mal" and gap.length() < 36.0 and (gap.normalized().dot(way) > 0.35 or gap.length() < 12.0):
			_smack(foe, _drill() * 1.4, way)
			landed = true
	if not _worm.is_empty():
		landed = _wound(_pos + way * 22.0, _drill()) or landed
	if landed:
		play("et_%d" % (randi() % 3), 1.1)
		_freeze = 0.03
	elif _target >= 0:
		_hit(_target, _drill())


func _hit(i: int, power: float) -> void:
	var at := _center(i)
	if _kind[i] == STEEL:
		play("tas")
		_spark(at.lerp(_pos, 0.4), STEEL_LIGHT, 4)
		return
	if not _is_solid(i):
		return
	if _kind[i] == CHEST and _key:
		_key = false
		_open_chest(i, true)
		return
	_hp[i] -= power
	game.audio.play("kazma_%d" % (randi() % 3), randf_range(0.9, 1.12) - 0.06 * _band_of(i / COLS), 30)
	_spark(at.lerp(_pos, 0.45), BAND_TINT[_band_of(i / COLS)].lightened(0.25), 3)
	if _hp[i] <= 0.0:
		_break(i, "kazma")


func _break(i: int, cause: String) -> void:
	var kind := _kind[i]
	var ore := _ore[i] if kind == DIRT else 0
	var big := _big[i]
	var at := _center(i)
	if kind == EMPTY or kind == STEEL:
		return
	if kind == CORE:
		_open_core(at)
		return
	if kind == CHEST:
		_open_chest(i, false)
		return
	_kind[i] = EMPTY
	_ore[i] = 0
	_big[i] = 1.0
	_shaky.erase(i)
	_broken += 1
	_noise += 0.8 * (2.0 if has_up("salgin") else 1.0)
	_unsettle(i)
	_spark(at, BAND_TINT[_band_of(i / COLS)], 7)
	if cause == "kazma":
		play("kirildi", randf_range(0.9, 1.15))
		if ore > 0:
			_freeze = 0.02
	match kind:
		DIRT:
			if _band_of(i / COLS) == 2 and i / COLS % BAND > 2:
				_regrow[i] = 13.0
		GAS:
			note("gaz", _to(at))
			_later.append({"left": 0.14, "cell": i})
			if combo("grizu"):
				for n in 3:
					_spill(at, GOLD if randi() % 7 == 0 else _pick_ore(i / COLS), 1.0, "patla")
		HOT:
			note("islemci", _to(at))
			_spill(at, RAM, 1.5, cause)
		TRAP:
			_spill(at, RAM, 1.0, cause)
			_tamed.erase(i)
	if ore > 0:
		_spill(at, ore, big, cause)
		if rule("bulasma"):
			_infect(i, 3 if has_up("salgin") else 1)
		if big > 2.7 and rule("buyume") and randf() < 0.3:
			_foe("virus", at, 4.0)


## Cevher yere düşer.
func _spill(at: Vector2, ore: int, big: float, cause: String) -> void:
	var worth := ORE_WORTH[ore] * big
	if ore == BROKEN:
		worth *= 5.0 if randf() < 0.3 else 0.4
	if cause == "patla" and combo("damardan"):
		worth *= 1.5
	if _is("kesinti"):
		worth *= 2.0
	var push := Vector2(randf_range(-50, 50), randf_range(-120, -50))
	_drop(at, ore, worth, push, false, 5 if rule("yuvarla") and cause != "top" else 0)
	if rule("tekrar"):
		_echo.append({"left": 0.9, "at": at, "ore": ore, "worth": worth * 0.45 * rule_power()})


func _unsettle(i: int) -> void:
	var above := i - COLS
	if above >= 0 and _kind[above] == ROCK and not rule("yercekimsiz"):
		_shaky[above] = 0.5


func _open_chest(i: int, with_key: bool) -> void:
	var at := _center(i)
	_kind[i] = EMPTY
	_unsettle(i)
	note("sandik", _to(at))
	play("sandik")
	_freeze = 0.06
	jolt(2.0)
	_spark(at, RetroUI.ACCENT_AMBER, 18)
	for n in 6 if with_key else 3:
		_spill(at, _pick_ore(mini(i / COLS + BAND, ROWS - 4)), 1.3, "sandik")
	if with_key:
		_spill(at, GOLD, 1.5, "sandik")
		_word(at, "ANAHTARLA: İKİ KAT", RetroUI.ACCENT_AMBER)


## Çerçeveyi sıkıştırmaya başlar; sert parça daha uzun sürer.
func _squeeze() -> void:
	var size := _frame_size()
	var hard := 0.0
	var any := false
	for i in _frame(_zip_cell, size):
		if i >= 0 and _kind[i] != EMPTY:
			hard += maxf(0.0, _hp[i])
			any = true
	var area := _frame_area(_zip_cell, size)
	any = any or _foes.any(func(foe: Dictionary) -> bool: return foe.kind != "solucan" and area.has_point(foe.at)) or _loose.any(func(item: Dictionary) -> bool: return area.has_point(item.at))
	if not any or _zip_wait > 0.0:
		play("ret", 1.2)
		return
	var time := (0.16 + clampf(hard / (_drill() * 34.0), 0.0, 1.5)) / (1.0 + up("oran") * 0.4)
	_press = {"cell": _zip_cell, "left": time, "full": time}
	play("pencere", 1.3)


func _zip() -> void:
	var cell: int = _press.cell
	_press = {}
	_zip_wait = 0.35
	var size := _frame_size()
	var mid := _frame_area(cell, size).get_center()
	var pack := _cut(cell, size)
	_pockets.append(pack)
	_zipped += 1
	_anims.append({"pack": pack, "at": mid, "age": 0.0, "out": false})
	play("sikistir")
	jolt(2.5)
	_freeze = 0.04
	note("paket", _to(mid))
	for i in _frame(cell, size):
		if i >= 0:
			_unsettle(i)
	var info := _pack_info(pack)
	if info.same >= 3:
		_word(mid, "ORAN %%%d" % roundi(info.ratio * 100.0), RetroUI.ACCENT_GREEN)
	# Dükkândan kes-yapıştır yapanı korsan affetmez.
	for foe: Dictionary in pack.foes:
		if foe.kind in ["mal", "korsan"]:
			_theft(mid)
		elif foe.kind == "gulle":
			foe.state = 0


func _theft(at: Vector2) -> void:
	for foe in _foes:
		if foe.kind == "korsan" and foe.state == 0 and foe.at.distance_to(at) < 260.0:
			foe.state = 1
			shout("KORSAN: HIRSIZ VAR!", RetroUI.ACCENT_RED)
			play("ofke")


func _unzip() -> void:
	var pack: Dictionary = _pockets.pop_back()
	var size: Vector2i = pack.size
	var cells := _frame(_zip_cell, size)
	var mid := _frame_area(_zip_cell, size).get_center()
	var stuffed := 0
	for i in cells:
		stuffed += int(i >= 0 and _is_solid(i))
	_zip_wait = 0.35
	_unzipped += 1
	_anims.append({"pack": pack, "at": mid, "age": 0.0, "out": true})
	play("acildi")
	jolt(3.0)
	if has_up("zipbomba") and stuffed >= 5:
		_burst_pack(pack, mid)
		return
	for n in cells.size():
		var i := cells[n]
		var kind: int = pack.kind[n]
		if kind == EMPTY:
			continue
		var spot := mid + (Vector2(n % size.x, n / size.x) - Vector2(size - Vector2i.ONE) * 0.5) * CELL
		if i < 0 or _over_player(i) and kind != SPIKE:
			if pack.ore[n] > 0:
				_drop(_pos, pack.ore[n], ORE_WORTH[pack.ore[n]] * float(pack.big[n]))
			continue
		if _kind[i] == CHEST or _ore[i] > 0:
			_break(i, "ezilme")
		_kind[i] = kind
		_ore[i] = pack.ore[n]
		_big[i] = pack.big[n]
		_regrow.erase(i)
		_harden(i)
		if kind == TRAP:
			_tamed[i] = true
		if kind == ROCK:
			if i + COLS < COLS * ROWS and not _is_solid(i + COLS):
				_unsettle(i + COLS)
		if kind != SPIKE:
			for foe: Dictionary in _foes.duplicate():
				if foe.kind != "mal" and _cell(foe.at) == i:
					_word(spot, "EZDİN", RetroUI.ACCENT_AMBER)
					_smack(foe, 30.0 + _drill() * 6.0, Vector2.DOWN)
	_let_out(pack, mid)


func _let_out(pack: Dictionary, mid: Vector2) -> void:
	for foe: Dictionary in pack.foes:
		foe.at += mid
		if foe.kind == "mal":
			_drop(foe.at, foe.ware, 0.0)
			continue
		if foe.kind == "korsan":
			foe.state = 1
		elif foe.kind == "gulle":
			foe.state = 1
			foe.face = _face
		foe.wait = 0.8
		_foes.append(foe)
	for item: Dictionary in pack.loose:
		item.at += mid
		item.vel = Vector2(randf_range(-60, 60), -90)
		_loose.append(item)


## ZİP BOMBASI: paket toprağın içinde açılınca patlar.
func _burst_pack(pack: Dictionary, mid: Vector2) -> void:
	for n in pack.ore.size():
		if pack.ore[n] > 0:
			_spill(mid, pack.ore[n], float(pack.big[n]) * 2.0, "patla")
	pack.kind.fill(EMPTY)
	pack.foes = pack.foes.filter(func(foe: Dictionary) -> bool: return foe.kind == "mal")
	_let_out(pack, mid)
	_boom(mid, 62.0)
	if combo("matruska"):
		_later.append({"left": 0.3, "at": mid, "wide": 86.0})


func _throw(vel: Vector2) -> void:
	_sticks.append({"at": _pos, "vel": vel, "left": 1.0})
	play("firlat", 0.8)


# ---------------------------------------------------------------- zemin

func _pulse() -> void:
	_lit.clear()
	var light := _light()
	var top := clampi(floori((_pos.y - light) / CELL), 0, ROWS - 1)
	var low := clampi(floori((_pos.y + light) / CELL) + 1, 0, ROWS)
	for i in range(top * COLS, low * COLS):
		if _ore[i] > 0 and _kind[i] == DIRT and _center(i).distance_to(_pos) < light:
			_lit.append(i)
			if rule("buyume"):
				_big[i] = minf(3.0, _big[i] + 0.05 * rule_power()) if _big[i] < 3.0 else _big[i]
	_slow_pulse += 0.2
	if _slow_pulse >= 0.8:
		_slow_pulse = 0.0
		if rule("miknatis"):
			var pick := _nearest(_lit, 58.0)
			if pick >= 0:
				_break(pick, "miknatis")
		if rule("kavga"):
			for i in _lit:
				var other := i + (1 if randf() < 0.5 else COLS)
				if other in _lit and absi(other % COLS - i % COLS) <= 1:
					_big[i] = minf(6.0, _big[i] + _big[other] * ORE_WORTH[_ore[other]] / ORE_WORTH[_ore[i]])
					_ore[other] = 0
					_spark(_center(other), Color.WHITE, 6)
					play("tokat")
					break


func _nearest(list: Array[int], far: float) -> int:
	var best := -1
	for i in list:
		var gap := _center(i).distance_to(_pos)
		if gap < far and _ore[i] > 0:
			far = gap
			best = i
	return best


func _step_ground(delta: float) -> void:
	for i: int in _regrow.keys():
		_regrow[i] -= delta
		if _regrow[i] <= 0.0:
			if _kind[i] != EMPTY:
				_regrow.erase(i)
			elif _over_player(i):
				_regrow[i] = 1.0
			else:
				_regrow.erase(i)
				_kind[i] = DIRT
				_harden(i)
	for i: int in _shaky.keys():
		_shaky[i] -= delta
		if _shaky[i] <= 0.0:
			_shaky.erase(i)
			if _kind[i] == ROCK and i + COLS < COLS * ROWS and not _is_solid(i + COLS):
				_kind[i] = EMPTY
				_foe("kaya", _center(i), 99.0)
				_unsettle(i)
	for n in range(_later.size() - 1, -1, -1):
		_later[n].left -= delta
		if _later[n].left <= 0.0:
			var item := _later[n]
			_later.remove_at(n)
			_boom(item.at if item.has("at") else _center(item.cell), item.get("wide", 46.0))
	for n in range(_blue.size() - 1, -1, -1):
		_blue[n].left -= delta
		if _blue[n].left <= 0.0:
			var item := _blue[n]
			_blue.remove_at(n)
			var ore := _ore[item.cell]
			if ore == 0 or _kind[item.cell] != DIRT:
				continue
			_kind[item.cell] = EMPTY
			_ore[item.cell] = 0
			_unsettle(item.cell)
			_spill(_center(item.cell), ore, _big[item.cell], "mavi")
			_spark(_center(item.cell), BLUE_SCREEN, 8)
			play("bulas", 1.2)
			if int(item.gen) > 1:
				_infect(item.cell, int(item.gen) - 1)
			if has_up("salgin"):
				_boom(_center(item.cell), 28.0, false)
	for n in range(_echo.size() - 1, -1, -1):
		_echo[n].left -= delta
		if _echo[n].left <= 0.0:
			_drop(_echo[n].at, _echo[n].ore, _echo[n].worth, Vector2(0, -60), true)
			_echo.remove_at(n)


func _infect(from: int, gen: int) -> void:
	for x in range(-1, 2):
		for y in range(-1, 2):
			var i := from + y * COLS + x
			if i >= 0 and i < COLS * ROWS and absi(i % COLS - from % COLS) <= 1 and _ore[i] > 0 and _kind[i] == DIRT and not _blue.any(func(item: Dictionary) -> bool: return item.cell == i):
				_blue.append({"cell": i, "left": 0.4, "gen": gen})


func _boom(at: Vector2, wide: float, hurts := true) -> void:
	_noise += 9.0
	if not quiet:
		fx.burst(_to(at), RetroUI.ACCENT_AMBER, 22, 210.0)
		fx.ring(_to(at), Color("fff2c4"), wide * 1.2, 0.3)
		jolt(5.0, 0.25)
	play("patla", 1.3 if wide < 40.0 else 1.0)
	var reach_to := ceili(wide / CELL)
	var mid := Vector2i(floori(at.x / CELL), floori(at.y / CELL))
	for y in range(-reach_to, reach_to + 1):
		for x in range(-reach_to, reach_to + 1):
			var spot := mid + Vector2i(x, y)
			if spot.x < 0 or spot.x >= COLS or spot.y < 0 or spot.y >= ROWS:
				continue
			var i := spot.y * COLS + spot.x
			if _center(i).distance_to(at) <= wide:
				if _kind[i] == CORE:
					_hp[i] -= _drill() * 5.0
				elif _kind[i] != EMPTY:
					_break(i, "patla")
	for foe: Dictionary in _foes.duplicate():
		if foe.at.distance_to(at) < wide + 6.0 and foe.kind != "mal":
			_smack(foe, 10.0 + _drill() * 4.0, (foe.at - at).normalized())
	if not _worm.is_empty():
		_wound(at, _drill() * 6.0, wide)
	if hurts and _pos.distance_to(at) < wide * 0.8:
		_hurt(1, at)


func _step_loose(delta: float) -> void:
	var pull := 105.0 if rule("miknatis") else 46.0
	var room_left := _cap() - _weight()
	for n in range(_loose.size() - 1, -1, -1):
		var item := _loose[n]
		item.age += delta
		var gap: Vector2 = _pos - item.at
		if absf(gap.y) > 420.0:
			continue
		var fits: bool = item.ore >= KEY or item.free or room_left > 0
		if not fits and rule("yercekimsiz") and gap.length() < 60.0:
			_belt.append({"ore": item.ore, "value": float(item.worth) * _mult() * 0.7, "count": 1})
			_loose.remove_at(n)
			continue
		if item.roll > 0:
			if item.vel.x == 0.0:
				item.vel.x = 150.0 * _face
			var front := _cell(item.at + Vector2(signf(item.vel.x) * 13.0, 0))
			if front < 0 or _kind[front] in [STEEL, ROCK, CORE, CHEST]:
				item.roll = 0
			elif _is_solid(front):
				item.roll -= 1
				_break(front, "top")
			item.vel.x = signf(item.vel.x) * 150.0
		if fits and item.age > 0.25 and gap.length() < pull and (item.ore != IDOL or gap.length() < 20.0) and _mode != LIFT:
			item.at += gap.normalized() * minf(gap.length(), (90.0 + (pull - gap.length()) * 5.0) * delta)
			if gap.length() < 14.0:
				_loose.remove_at(n)
				_take(item)
				room_left = _cap() - _weight()
			continue
		item.vel.y = minf(item.vel.y + 560.0 * delta, 260.0)
		var hit := _slide(item, Vector2(4, 5), delta)
		if hit.y > 0 and item.roll == 0:
			item.vel.x = move_toward(item.vel.x, 0.0, 420.0 * delta)
	while _loose.size() > 160:
		_loose.pop_front()


func _take(item: Dictionary) -> void:
	match int(item.ore):
		KEY:
			_key = true
			_word(_pos, "ANAHTAR", RetroUI.ACCENT_AMBER)
			play("sandik", 1.4)
			return
		HEART, TNT, ROCKET, PAPER:
			_gift(item.ore)
			play("cevher")
			return
		IDOL:
			note("lisans", _to(_pos))
			play("sandik")
			_load.append({"ore": IDOL, "worth": item.worth, "free": true})
			for foe in _foes:
				if foe.kind == "gulle" and foe.state == 0 and foe.at.distance_to(_pos) < 330.0:
					foe.state = 1
					shout("PUT YERİNDEN OYNADI. KAÇ!", RetroUI.ACCENT_RED)
					play("gulle")
					jolt(4.0, 0.5)
			return
		RAM:
			_fuel = minf(_fuel + 8.0, _fuel_max() * 1.5)
		RELIC:
			note(RELICS[randi() % RELICS.size()], _to(_pos))
	if ORE_IDS[item.ore] != "":
		note(ORE_IDS[item.ore], _to(_pos))
	_load.append({"ore": item.ore, "worth": item.worth, "free": item.free})
	if baki("obur"):
		_hunger = minf(1.0, _hunger + 0.08)
	_combo_pitch = _combo_pitch + 1 if clock - _took < 0.7 else 0
	_took = clock
	play("cevher", 0.9 + 0.05 * mini(_combo_pitch, 12), 20)
	if _weight() == _cap() and not item.free:
		_word(_pos, "ÇANTA DOLU", RetroUI.ACCENT_AMBER)


# ---------------------------------------------------------------- yüzey

## Çantadaki ve ceplerdeki her şey tartıya çıkar.
func _pack_up(cut: float) -> Dictionary:
	var many := _mult() * (1.0 - cut)
	var sum := 0.0
	var count := 0
	for item in _load:
		_belt.append({"ore": item.ore, "value": float(item.worth) * many, "count": 1})
		sum += float(item.worth) * many
		count += 1
	var zips := 0.0
	for pack in _pockets:
		var value := _pack_value(pack) * many
		_belt.append({"ore": 0, "value": value, "count": int(_pack_info(pack).ores)})
		zips += value
		count += int(_pack_info(pack).ores)
	_load.clear()
	_pockets.clear()
	return {"count": count, "many": many, "zip": zips * (1.0 + up("deger")), "sum": (sum + zips) * (1.0 + up("deger")), "clean": _clean, "deep": _deep, "left": 4.0}


func _arrive() -> void:
	_down = false
	if not _load.is_empty() or not _pockets.is_empty():
		_streak = _streak + 1 if _clean else 0
		_receipt = _pack_up(_cut_share)
		_receipt.cut = _cut_share
		_trips += 1
	_cut_share = 0.0
	_clean = true
	_deep = 0
	_band_seen = -1
	_ghost = {}
	_worm = {}
	_jet = 0.0
	_paper = false
	_rope_wait = 0.0
	_refit()
	if _ore_left() < _ore_first * 0.35:
		_new_mine()
		shout("ARŞİV YENİLENDİ", RetroUI.ACCENT_GREEN)


func _step_belt(delta: float) -> void:
	_belt_left -= delta
	if _belt.is_empty() or _belt_left > 0.0:
		return
	_belt_left = 0.09
	var item: Dictionary = _belt.pop_front()
	pay(_to(Vector2(390, -20)).clamp(Vector2(90, 40), Vector2(560, 340)), float(item.value) * (1.0 + up("deger")), item.ore == 0)
	feat(float(item.count))
	score("cevher")


func _step_fuel(delta: float) -> void:
	if _pos.y <= 0.0 or _mode != WALK or _is("kesinti"):
		return
	_fuel = maxf(0.0, _fuel - delta)
	if _fuel <= 0.0 and _ghost.is_empty() and not _paper:
		_ghost = {"at": _pos + Vector2(260.0 if _pos.x < WIDE * 0.5 else -260.0, -120), "age": 0.0}
		shout("DENEME SÜRENİZ DOLDU", RetroUI.ACCENT_RED)
		note("deneme")
		play("deneme")


func _hurt(amount: int, from: Vector2) -> void:
	if _safe > 0.0 or _mode != WALK or _pos.y < 0.0:
		return
	_hearts -= amount
	_clean = false
	_safe = 1.3
	_press = {}
	_rope_wait = 0.0
	_mood = 0.4
	_vel = Vector2(signf(_pos.x - from.x) * 130.0, -140.0)
	_freeze = 0.07
	jolt(5.0, 0.2)
	play("vur")
	_spark(_pos, RetroUI.ACCENT_RED, 12)
	if baki("hinc"):
		_throw((from - _pos).normalized() * 160.0 + Vector2(0, -60))
	if _hearts <= 0:
		_faint()


func _faint() -> void:
	ouch(_to(_pos))
	shout("BAYILDIN: ÇANTANIN ÇOĞU DÖKÜLDÜ", RetroUI.ACCENT_RED)
	_load.shuffle()
	_load = _load.slice(0, int(_load.size() * 0.4))
	_pockets.clear()
	_streak = 0
	_ghost = {}
	_go_up(0.0)


# ---------------------------------------------------------------- yaratıklar

func _smack(foe: Dictionary, power: float, way: Vector2) -> void:
	if foe.kind in ["kaya", "gulle", "mal"]:
		return
	foe.hp -= power
	foe.sting = 0.15
	foe.vel += way * 110.0
	if foe.kind == "yarasa":
		foe.state = 1
	elif foe.kind == "korsan" and foe.state == 0:
		_theft(foe.at)
	_spark(foe.at, Color.WHITE, 5)
	if foe.hp <= 0.0:
		_kill(foe)


func _kill(foe: Dictionary) -> void:
	if not foe in _foes:
		return
	_foes.erase(foe)
	var row := maxi(0, floori(foe.at.y / CELL))
	play("ol")
	_spark(foe.at, Color("ff7a9a"), 14)
	_freeze = 0.04
	score(foe.kind)
	match str(foe.kind):
		"yarasa":
			note("uyuyan", _to(foe.at))
			for n in int(foe.bag):
				_spill(foe.at, _pick_ore(row), 1.0, "av")
		"virus":
			note("virus", _to(foe.at))
			_spill(foe.at, _pick_ore(row), 1.3, "av")
		"korsan":
			note("korsan", _to(foe.at))
			for n in 6:
				_spill(foe.at, GOLD if n < 2 else _pick_ore(row), 1.0, "av")
			_drop(foe.at, [HEART, TNT, ROCKET][randi() % 3], 0.0, Vector2(0, -100))


func _step_foes(delta: float) -> void:
	for foe: Dictionary in _foes.duplicate():
		var gap: Vector2 = _pos - foe.at
		if absf(gap.y) > 300.0 or foe.kind == "mal":
			continue
		foe.age += delta
		foe.wait -= delta
		foe.sting = maxf(0.0, foe.sting - delta)
		var bite := false
		match str(foe.kind):
			"yarasa":
				if foe.state == 0:
					if gap.length() < 92.0 and foe.wait < 0.0 and not has_up("yarasa"):
						foe.state = 1
						play("yarasa")
				else:
					var to := gap.normalized() * (62.0 + 5.0 * _band_of(_row_now())) + Vector2(0, sin(foe.age * 7.0) * 45.0)
					if has_up("yarasa"):
						to = Vector2(foe.face * 60.0, sin(foe.age * 5.0) * 50.0)
					foe.vel = foe.vel.lerp(to, 1.0 - exp(-delta * 4.0))
					if _slide(foe, Vector2(6, 5), delta).x != 0:
						foe.face = -foe.face
					bite = gap.length() < 13.0 and not has_up("yarasa")
			"virus":
				foe.vel.y = minf(foe.vel.y + 620.0 * delta, 300.0)
				foe.vel.x = move_toward(foe.vel.x, foe.face * 34.0, 300.0 * delta)
				var hit := _slide(foe, Vector2(8, 9), delta)
				if hit.x != 0 or hit.y > 0 and not _solid(foe.at + Vector2(foe.face * 11.0, 14.0)):
					foe.face = -foe.face
					foe.vel.x = 0.0
				bite = absf(gap.x) < 13.0 and absf(gap.y) < 16.0
			"korsan":
				bite = _step_pirate(foe, gap, delta)
			"gulle":
				if foe.state == 1:
					bite = _step_ball(foe, gap, delta)
			"kaya":
				foe.vel.y = minf(foe.vel.y + 640.0 * delta, 380.0)
				if absf(gap.x) < 16.0 and gap.y > 0.0 and gap.y < 22.0:
					_hurt(1, foe.at)
				for other: Dictionary in _foes.duplicate():
					if other.kind != "kaya" and other.at.distance_to(foe.at) < 17.0:
						_smack(other, 30.0, Vector2.DOWN)
				if _slide(foe, Vector2(9, 12), delta).y > 0:
					_foes.erase(foe)
					var i := _cell(foe.at)
					play("kon", 0.6)
					jolt(2.0)
					_spark(foe.at + Vector2(0, 10), STEEL_LIGHT, 6)
					if i >= 0 and not _over_player(i):
						_kind[i] = ROCK
						_ore[i] = 0
						_harden(i)
		if not bite or _mode != WALK:
			continue
		# Tepesine basınca ezersin.
		if _vel.y > 50.0 and gap.y < -7.0 and foe.kind != "gulle":
			_vel.y = -210.0
			_air = 1
			_smack(foe, _drill() * 2.0, Vector2.DOWN)
		else:
			_hurt(1, foe.at)


func _step_pirate(foe: Dictionary, gap: Vector2, delta: float) -> bool:
	foe.vel.y = minf(foe.vel.y + 700.0 * delta, 320.0)
	var go := 0.0
	if foe.state == 1:
		foe.face = signf(gap.x) if gap.x != 0.0 else 1.0
		go = foe.face * 62.0 if absf(gap.x) > 40.0 else 0.0
		if foe.wait <= 0.0 and gap.length() < 220.0 and _clear(foe.at, _pos):
			foe.wait = 1.15
			_shots.append({"at": foe.at, "vel": gap.normalized() * 165.0, "left": 2.0, "mine": false, "disc": true})
			play("firlat", 1.4)
	foe.vel.x = move_toward(foe.vel.x, go, 400.0 * delta)
	var hit := _slide(foe, Vector2(8, 11), delta)
	if hit.x != 0 and foe.state == 1 and _solid(foe.at + Vector2(0, 14)):
		foe.vel.y = -245.0
	return foe.state == 1 and absf(gap.x) < 13.0 and absf(gap.y) < 18.0


func _step_ball(foe: Dictionary, gap: Vector2, delta: float) -> bool:
	foe.vel.y = minf(foe.vel.y + 700.0 * delta, 320.0)
	foe.vel.x = move_toward(foe.vel.x, foe.face * 135.0, 260.0 * delta)
	var fast: float = foe.vel.x
	var hit := _slide(foe, Vector2(10, 11), delta)
	if hit.x != 0:
		var front := _cell(foe.at + Vector2(hit.x * 15.0, 0))
		foe.hp -= 4.0
		jolt(2.5)
		if front < 0 or _kind[front] in [STEEL, CORE] or foe.hp <= 0.0:
			foe.face = -foe.face
			foe.hp -= 8.0
		else:
			_break(front, "top")
			foe.vel.x = fast * 0.6
	for other: Dictionary in _foes.duplicate():
		if other != foe and other.kind != "kaya" and other.at.distance_to(foe.at) < 20.0:
			_smack(other, 40.0, Vector2(foe.face, 0))
	if foe.hp <= 0.0:
		note("gulle", _to(foe.at))
		_foes.erase(foe)
		_spark(foe.at, STEEL_LIGHT, 20)
		play("patla", 1.5)
		for n in 3:
			_spill(foe.at, BROKEN, 1.0, "top")
	return gap.length() < 19.0


func _step_shots(delta: float) -> void:
	# Yazıcı tuzakları: aynı sırada görünce kâğıt fırlatır.
	var top := clampi(_row_now() - 7, 0, ROWS - 1)
	for i in range(top * COLS, mini(top + 14, ROWS) * COLS):
		if _kind[i] != TRAP:
			continue
		_cool[i] = _cool.get(i, 0.4) - delta
		if _cool[i] > 0.0:
			continue
		var at := _center(i)
		var mine := _tamed.has(i)
		var prey := Vector2.INF
		if not mine:
			prey = _pos
		else:
			for foe in _foes:
				if foe.kind in ["yarasa", "virus", "korsan"] and absf(foe.at.y - at.y) < 13.0 and absf(foe.at.x - at.x) < 210.0:
					prey = foe.at
		if prey != Vector2.INF and absf(prey.y - at.y) < 13.0 and absf(prey.x - at.x) < 210.0:
			var way := signf(prey.x - at.x)
			if _clear(at + Vector2(way * 15.0, 0), Vector2(prey.x, at.y)):
				_cool[i] = 1.7
				_shots.append({"at": at + Vector2(way * 15.0, 0), "vel": Vector2(way * 215.0, 0), "left": 1.6, "mine": mine, "disc": false})
				play("firlat")
	for n in range(_shots.size() - 1, -1, -1):
		var shot := _shots[n]
		shot.at += shot.vel * delta
		shot.left -= delta
		var dead: bool = shot.left <= 0.0 or _solid(shot.at)
		if shot.mine:
			for foe: Dictionary in _foes.duplicate():
				if foe.kind != "mal" and foe.at.distance_to(shot.at) < 12.0:
					_smack(foe, 6.0 + _drill() * 2.0, shot.vel.normalized())
					dead = true
		elif shot.at.distance_to(_pos) < 11.0:
			# Kazmayı tam vaktinde sallarsan geri döner.
			if _swing > 0.0 and _swing_way.dot(-shot.vel.normalized()) > 0.3:
				shot.vel = -shot.vel * 1.3
				shot.mine = true
				play("siper")
				_freeze = 0.05
			else:
				_hurt(1, shot.at - shot.vel * 0.1)
				dead = true
		if dead:
			_spark(shot.at, RetroUI.PANEL_BEIGE, 4)
			_shots.remove_at(n)


func _step_sticks(delta: float) -> void:
	for n in range(_sticks.size() - 1, -1, -1):
		var stick := _sticks[n]
		stick.left -= delta
		stick.vel.y += 520.0 * delta
		var before: Vector2 = stick.vel
		var hit := _slide(stick, Vector2(4, 4), delta)
		if hit.x != 0:
			stick.vel.x = -before.x * 0.4
		if hit.y > 0:
			stick.vel.x *= 0.7
		if stick.left <= 0.0:
			_sticks.remove_at(n)
			_boom(stick.at, 52.0)


## Süre dolunca gelen pencere. Duvardan geçer, üstünden geçtiği cevheri lisanslar (üç kat eder).
func _step_ghost(delta: float) -> void:
	if _ghost.is_empty():
		return
	_ghost.age += delta
	var gap: Vector2 = _pos - _ghost.at
	_ghost.at += gap.normalized() * minf(gap.length(), (32.0 + _ghost.age * 1.1) * delta)
	var i := _cell(_ghost.at)
	for x in range(-1, 2):
		if i > 0 and i + x < _ore.size() and _ore[i + x] > 0 and _big[i + x] < 3.0:
			_big[i + x] = 3.0
			_spark(_center(i + x), RetroUI.ACCENT_AMBER, 8)
			play("yuzde", 1.5)
	if gap.length() < 22.0 and _mode == WALK:
		_hearts = 0
		_faint()


# ---------------------------------------------------------------- solucan

func _part(n: int) -> Vector2:
	return _worm.trail[mini(n * 5, _worm.trail.size() - 1)]


func _wound(at: Vector2, power: float, wide := 16.0) -> bool:
	for n in 10:
		if _part(n).distance_to(at) < wide:
			_worm.hp -= power * (0.3 if n < 2 else 1.0)
			_worm.sting = 0.12
			if _worm.hp <= 0.0:
				note("solucan", _to(_part(0)))
				for k in 10:
					_spill(_part(k), _pick_ore(ROWS - 4), 1.4, "av")
					_spark(_part(k), Color("ff7a9a"), 6)
				shout("SOLUCAN SİLİNDİ", RetroUI.ACCENT_GREEN)
				play("zincir_kop")
				score("solucan")
				_worm = {}
				_noise = 0.0
			return true
	return false


func _step_worm(delta: float) -> void:
	var home := 0 if has_up("solucan") else BAND * 3
	if _worm.is_empty():
		if _noise >= 45.0 and _row_now() > maxi(4, home) and _mode == WALK:
			_noise = 0.0
			var from := Vector2(-40.0 if _pos.x > WIDE * 0.5 else WIDE + 40.0, _pos.y + 90.0)
			_worm = {"trail": [from] as Array[Vector2], "way": (_pos - from).angle(), "hp": 26.0 * (1.0 + _band_of(_row_now())), "left": 16.0, "sting": 0.0, "tick": 0.0}
			shout("GÜRÜLTÜ SOLUCANI UYANDIRDI", RetroUI.ACCENT_RED)
			play("hav", 0.6)
		return
	_worm.sting = maxf(0.0, _worm.sting - delta)
	_worm.left -= delta
	var head := _part(0)
	var riding := _mode == RIDE
	if riding:
		if pad.move.length() > 0.2:
			_worm.way = rotate_toward(_worm.way, pad.move.angle(), 6.0 * delta)
	elif _worm.left > 2.0:
		_worm.way = rotate_toward(_worm.way, (_pos - head).angle(), 1.5 * delta)
	head += Vector2.from_angle(_worm.way) * (150.0 if riding else 74.0) * delta
	if riding:
		head = head.clamp(Vector2(14, 14), Vector2(WIDE - 14.0, (ROWS - 3) * CELL))
	_worm.tick += delta
	if _worm.tick > 0.03:
		_worm.tick = 0.0
		_worm.trail.push_front(head)
		if _worm.trail.size() > 60:
			_worm.trail.pop_back()
	else:
		_worm.trail[0] = head
	for spot: Vector2 in [Vector2.ZERO, Vector2(10, 0), Vector2(-10, 0), Vector2(0, 10), Vector2(0, -10)]:
		var i := _cell(head + spot)
		if i < 0 or not _is_solid(i) or _kind[i] in [STEEL, CORE]:
			continue
		if riding and _ore[i] > 0:
			_load.append({"ore": _ore[i], "worth": ORE_WORTH[_ore[i]] * _big[i] * (2.0 if combo("otobus") else 1.0), "free": true})
			play("cevher", 1.3, 20)
		_kind[i] = EMPTY
		_ore[i] = 0
		_unsettle(i)
		_spark(_center(i), BAND_TINT[_band_of(i / COLS)], 3)
	if riding:
		return
	if _worm.left <= 0.0:
		_worm = {}
		return
	if _mode != WALK:
		return
	if _part(0).distance_to(_pos) < 17.0:
		_hurt(1, head)
	elif has_up("solucan"):
		for n in range(2, 10):
			if _part(n).distance_to(_pos) < 16.0:
				_mode = RIDE
				_ride_left = 14.0 if combo("otobus") else 8.0
				shout("SOLUCAN SÜRÜYORSUN: WASD", RetroUI.ACCENT_GREEN)
				play("ray_bin")
				return


func _step_ride(delta: float) -> void:
	_ride_left -= delta
	if not _worm.is_empty():
		_pos = _part(2)
		_deep = maxi(_deep, _row_now())
		_record = maxi(_record, _deep)
	_fall_from = _pos.y
	if _ride_left <= 0.0 or _worm.is_empty() or pad.hop:
		_mode = WALK
		_worm = {}
		_safe = 1.0
		_vel = Vector2(0, -160)
		# İndiğin yer kapalıysa aç.
		for x: float in [-HX, HX]:
			for y: float in [-HY, HY - 1.0]:
				var i := _cell(_pos + Vector2(x, y))
				if i >= 0 and _is_solid(i):
					_kind[i] = EMPTY
					_ore[i] = 0


# ---------------------------------------------------------------- yardımcılar: yarasa, sendika, dip

func _step_crew(delta: float) -> void:
	if _pos.y < 0.0 or _mode == LIFT:
		return
	if has_up("yarasa"):
		_bite -= delta
		if _bite <= 0.0:
			_bite = 1.7
			var pick := _nearest(_lit, 130.0)
			if pick >= 0:
				var ore := _ore[pick]
				var at := _center(pick)
				var worth := ORE_WORTH[ore] * _big[pick]
				_pet = {"at": at, "age": 0.0}
				_kind[pick] = EMPTY
				_ore[pick] = 0
				_unsettle(pick)
				_swallowed += 1
				if _swallowed % 7 == 0:
					_word(at, "GEĞRK", RetroUI.TEXT_DIM)
				else:
					_drop(at.lerp(_pos, 0.6), ore, worth)
				if combo("kuduz") and rule("bulasma"):
					_infect(pick, 3)
				play("yarasa", 1.4)
	if not has_up("sendika"):
		return
	while _crew.size() < 3:
		_crew.append({"at": _pos, "to": _pos, "left": 1.0 + _crew.size(), "strike": 0.0})
	for man in _crew:
		if absf(man.at.y - _pos.y) > 260.0:
			man.at = _pos
		man.at = man.at.lerp(man.to, 1.0 - exp(-delta * 5.0))
		if man.strike > 0.0:
			man.strike -= delta
			if man.at.distance_to(_pos) < 24.0:
				man.strike = 0.0
				note("patron", _to(_pos))
				_word(man.at, "PEKİ, AFFETTİK", RetroUI.ACCENT_GREEN)
			continue
		man.left -= delta
		if man.left > 0.0 or _lit.is_empty():
			continue
		man.left = 3.0
		if randi() % 9 == 0:
			man.strike = 12.0
			man.to = man.at
			continue
		var i: int = _lit[randi() % _lit.size()]
		if _ore[i] == 0 or _kind[i] != DIRT:
			continue
		man.to = _center(i)
		_belt.append({"ore": _ore[i], "value": ORE_WORTH[_ore[i]] * _big[i] * _mult() * 0.7, "count": 1})
		_kind[i] = EMPTY
		_ore[i] = 0
		_unsettle(i)
		if combo("mesai"):
			_fuel += 1.5


func _open_core(at: Vector2) -> void:
	note("dip", _to(at))
	pay(_to(at), 45.0 * _archive * (1.0 + up("deger")), true)
	_archive += 1
	_record = 0
	_opened = 0
	shout("%d. MADEN AÇILDI: daha sert, daha pahalı" % _archive, RetroUI.ACCENT_GREEN)
	play("buyuk_surum")
	jolt(8.0, 0.6)
	_go_up(0.0)
	_new_mine()


# ---------------------------------------------------------------- olaylar

func _step_event(delta: float) -> void:
	if _event.is_empty():
		if _pos.y > CELL * 4.0 and _mode == WALK and _ghost.is_empty() and _lesson >= 5:
			_next_event -= delta
			if _next_event <= 0.0:
				_start_event()
		return
	_event.left -= delta
	_event_beat -= delta
	if _event_beat <= 0.0:
		_event_beat = 0.35
		var spot := Vector2i(randi() % COLS, clampi(_row_now() + randi_range(-6, 6), 1, ROWS - 4))
		var i := spot.y * COLS + spot.x
		match str(_event.id):
			"deprem":
				jolt(2.0, 0.3)
				for n in COLS:
					var k := spot.y * COLS + n
					if _kind[k] == ROCK and randf() < 0.5:
						_shaky[k] = 0.4
				if _kind[i] == DIRT and _ore[i] == 0:
					_ore[i] = _pick_ore(spot.y)
			"sikisma":
				if _kind[i] == EMPTY and not _over_player(i) and spot.y % BAND > 2:
					_kind[i] = DIRT
					_ore[i] = _pick_ore(spot.y)
					_harden(i)
					_spark(_center(i), Color("d79bff"), 6)
	if _event.left <= 0.0 or _pos.y < 0.0:
		for i in _vein:
			if _ore[i] == GOLD:
				_ore[i] = 0
		_vein.clear()
		_event = {}
		_next_event = randf_range(26.0, 40.0)


func _start_event() -> void:
	var names := EVENTS.keys()
	names.erase(_last_event)
	_last_event = names[randi() % names.size()]
	var time: float = EVENTS[_last_event].time
	_event = {"id": _last_event, "left": time, "full": time}
	play("gorev")
	match _last_event:
		"damar":
			for n in 40:
				var spot := Vector2i(floori(_pos.x / CELL) + randi_range(-5, 5), _row_now() + randi_range(-3, 4))
				if _vein.size() < 9 and spot.x >= 0 and spot.x < COLS and spot.y > 0 and spot.y < ROWS - 3:
					var i := spot.y * COLS + spot.x
					if _kind[i] == DIRT and _ore[i] == 0:
						_ore[i] = GOLD
						_vein.append(i)
						_spark(_center(i), RetroUI.ACCENT_AMBER, 6)
		"goc":
			var added := 0
			for n in 80:
				var at := _pos + Vector2(randf_range(-200, 200), randf_range(-140, 140))
				if added < 7 and at.y > 0.0 and not _blocked(at, Vector2(7, 6)) and at.distance_to(_pos) > 50.0:
					var bat := _foe("yarasa", at, 2.0)
					bat.bag = 3
					bat.state = 1
					added += 1


## İlk iniş: her şey oynatılarak öğretilir; yapınca sıradakine geçer.
func _step_lesson() -> void:
	if _lesson >= 5:
		return
	var done := false
	match _lesson:
		0:
			done = _broken >= 3
		1:
			done = _load.size() >= 2 or _zipped > 0
		2:
			done = _zipped > 0
		3:
			done = _unzipped > 0 or _trips > 0
		4:
			done = _trips > 0
	if done:
		_lesson += 1
		play("basamak", 1.3)
		if _lesson == 5 and not "maden_ders" in game.progress.seen:
			game.progress.seen.append("maden_ders")


# ---------------------------------------------------------------- robot

func bot(delta: float) -> void:
	pad.move = Vector2.ZERO
	pad.fire = false
	pad.jump = true
	if _mode == RIDE:
		pad.move = Vector2(sin(clock), 0.4)
		return
	if _mode != WALK or _rope_wait > 0.0 or not _press.is_empty():
		return
	if _pos.y < 0.0:
		_bot_left = 0.0
		for n in range(_opened, 0, -1):
			if BAND_HARD[n] * (1.0 + 0.3 * (_archive - 1)) / _drill() <= 7.0:
				pad.digit = n + 1
				return
		var side := (_bot_col + 0.5) * CELL - _pos.x
		if absf(side) > 3.0:
			pad.move.x = signf(side)
		else:
			_bot_dig(Vector2.DOWN)
		return
	_bot_col = [3, 5, 7, 13, 15, 17][_trips % 6]
	if _weight() >= _cap() or _fuel < 6.0 or _hearts <= 1:
		if _pockets.size() < _pocket_max() and _fuel > 6.0 and _hearts > 1 and _bot_zip(2):
			return
		if _at_stop and _grounded:
			pad.move.y = -1.0
		else:
			pad.digit = 2
		return
	for foe in _foes:
		if foe.kind in ["yarasa", "virus"] and foe.at.distance_to(_pos) < 34.0:
			pad.aim = _to(foe.at)
			pad.fire = true
			return
	if _pockets.size() < _pocket_max() and _zip_wait <= 0.0 and _bot_zip(4):
		return
	# Takılırsa başka yöne.
	_bot_still = _bot_still + delta if _pos.distance_to(_bot_at) < 10.0 else 0.0
	if _bot_still == 0.0:
		_bot_at = _pos
	if _bot_still > 3.2:
		_bot_still = 0.0
		_bot_left = 1.6
		_bot_way = [Vector2.LEFT, Vector2.RIGHT][randi() % 2]
	_bot_left -= delta
	if _bot_left > 0.0:
		_bot_dig(_bot_way)
		return
	# Seçtiği cevhere altı saniye bağlı kalır, iki hedef arasında gidip gelmez.
	_bot_keep -= delta
	var best := _bot_goal if _bot_keep > 0.0 and _bot_goal in _lit and _ore[_bot_goal] > 0 and _center(_bot_goal).y > _pos.y - 14.0 else -1
	var least := 1e9 if best < 0 else 0.0
	for i in _lit:
		var gap := _center(i) - _pos
		var cost := absf(gap.x) + absf(gap.y) * 0.8
		if gap.y > -14.0 and cost < least and _ore[i] > 0:
			least = cost
			best = i
	if best < 0:
		# En dipte ortadaki DEV FERMUAR'a yürür.
		_bot_dig(Vector2.DOWN if _row_now() < ROWS - 2 else Vector2(signf(WIDE * 0.5 - _pos.x), 0))
		return
	if best != _bot_goal:
		_bot_goal = best
		_bot_keep = 6.0
	var gap := _center(best) - _pos
	if absf(gap.x) > 5.0:
		_bot_dig(Vector2(signf(gap.x), 0))
	else:
		_bot_dig(Vector2.DOWN)


func trace() -> String:
	return "sütun %d satır %d kip %d can %d pil %d çanta %d cep %d durak %d sefer %d hız %s" % [int(_pos.x / CELL), floori(_pos.y / CELL), _mode, _hearts, int(_fuel), _weight(), _pockets.size(), _opened, _trips, _vel.round()]


func _bot_dig(way: Vector2) -> void:
	var front := _cell(_pos + way * 21.0)
	if way.y > 0.0:
		if front >= 0 and _kind[front] in [STEEL, HOT, SPIKE]:
			_bot_left = 1.1
			_bot_way = Vector2.RIGHT if _pos.x > WIDE * 0.5 and _pos.x < WIDE - 40.0 or _pos.x < 40.0 else Vector2.LEFT
			return
		var next := front + COLS
		if front >= 0 and _grounded and next < COLS * ROWS and _kind[next] in [HOT, SPIKE]:
			_bot_left = 0.5
			if _bot_way.x == 0.0 or _pos.x < 30.0 or _pos.x > WIDE - 30.0:
				_bot_way = Vector2.RIGHT if _pos.x < WIDE * 0.5 else Vector2.LEFT
			return
		pad.move.x = clampf(((floorf(_pos.x / CELL) + 0.5) * CELL - _pos.x) * 0.3, -1.0, 1.0)
	else:
		# Yolun altındaki sıcak işlemciyi uzaktan kır.
		var under := _cell(_pos + way * 20.0 + Vector2(0, CELL))
		if under >= 0 and _kind[under] == HOT and _grounded and not (front >= 0 and _is_solid(front)):
			pad.aim = _to(_center(under))
			pad.fire = true
			return
		pad.move.x = way.x
		if front >= 0 and _kind[front] == STEEL:
			pad.hop = true
	pad.aim = _to(_pos + way * 30.0)
	pad.fire = front >= 0 and _is_solid(front)


func _bot_zip(least: int) -> bool:
	var best := -1
	for i in _lit:
		if _center(i).distance_to(_pos) > _zip_reach() - 4.0:
			continue
		var many := 0
		for k in _frame(i, _frame_size()):
			many += int(k >= 0 and _ore[k] > 0)
		if many >= least:
			least = many + 1
			best = i
	if best < 0:
		return false
	pad.aim = _to(_center(best))
	pad.alt = true
	return true
