extends "res://scripts/w3/kat/w3_maden_cizim.gd"
## DİŞ MADENİ: uyuyan bir ağzın içinde kaz. Dişler peşindeki ipe dizilir, yan yana üç aynı diş KAYNAR ve bir üstü olur; sağ tıktaki kanca seni duvara, dişi sana çeker.
## Zemin ve odalar: w3_maden_zemin.gd. Görünüş ve ekranda duran durum: w3_maden_cizim.gd. Burada kurallar var.

const NAME := "DİŞ MADENİ"
const ICON := ["maden_dis", 4, 1.0, 1]
const HOW: Array[String] = [
	"SOL TIK kazar. Dişler peşindeki İPE dizilir.",
	"Yan yana 3 AYNI DİŞ kaynar, bir üstü olur: sırayı sen seç.",
	"SAĞ TIK basılı: ipi at. Duvar seni çeker, köklü dişi sen çekersin.",
	"Ortadaki boşluk ASANSÖRDÜR. Ağız uyanmadan çık ve sat.",
]
const GOAL := 120.0
const GOAL_TEXT := "Yüzeye çıkan diş"
const BOARD: Array[Dictionary] = [
	{"id": "matkap", "name": "KAZMA", "text": "Daha sert vurur, dişi daha çabuk söker. Alt katmanlar bunsuz açılmaz.", "cost": 5.0, "grow": 1.55, "most": 10, "value": 0.5, "unit": "x", "sheet": "maden_esya", "frame": 21},
	{"id": "bagaj", "name": "UZUN DİŞ İPİ", "text": "İpe iki diş daha dizilir. Naneli olanından aldık.", "cost": 6.0, "grow": 1.6, "most": 10, "value": 2.0, "unit": "+", "base": 8.0, "sheet": "maden_esya", "frame": 22},
	{"id": "pil", "name": "NİNNİ KASETİ", "text": "Ağız daha uzun uyur. Kaset sarınca bitiyor, sarma.", "cost": 7.0, "grow": 1.5, "most": 10, "value": 7.0, "unit": "sn", "base": 60.0, "sheet": "maden_dis", "frame": 10},
	{"id": "far", "name": "ALIN AYNASI", "text": "Işığın daha uzağa yetişir. Doktorlar da ne işe yaradığını bilmiyor.", "cost": 9.0, "grow": 1.5, "most": 7, "value": 0.14, "unit": "%", "sheet": "maden_esya", "frame": 19},
	{"id": "oran", "name": "KAYNAK MAKİNESİ", "text": "Kaynayan diş çok daha değerli çıkar. Yanık kokusu normal.", "cost": 11.0, "grow": 1.65, "most": 8, "value": 0.2, "unit": "x", "base": 1.0, "sheet": "maden_dis", "frame": 4},
	{"id": "deger", "name": "TARTI HİLESİ", "text": "Her diş daha pahalıya gider. Tartıya basan parmak bizim.", "cost": 12.0, "grow": 1.7, "most": 10, "value": 0.2, "unit": "x", "sheet": "dis", "frame": 0},
	{"id": "kask", "name": "PORSELEN KASK", "text": "Bir can daha. İçinde hâlâ dişçinin fişi var.", "cost": 14.0, "grow": 2.2, "most": 4, "value": 1.0, "unit": "+", "base": 3.0, "sheet": "maden_esya", "frame": 9},
	{"id": "vinc", "name": "ÇELİK KANCA", "text": "İp daha uzağa gider, köklü dişi daha çabuk söker. Asansör de hızlanır.", "cost": 15.0, "grow": 1.6, "most": 7, "value": 0.18, "unit": "x", "sheet": "kapan_el", "frame": 4},
	{"id": "dinamit", "name": "ÇALKALANMIŞ KOLA", "text": "Her inişte bir kola daha. Asitli derler, patlıyor demezler.", "cost": 18.0, "grow": 1.7, "most": 6, "value": 1.0, "unit": "+", "base": 1.0, "sheet": "maden_esya", "frame": 8},
	{"id": "damar", "name": "DİŞ GÜBRESİ", "text": "Sen satarken eski tünellerinde daha çok ve daha iyi diş çıkar.", "cost": 24.0, "grow": 1.65, "most": 8, "value": 0.12, "unit": "%", "sheet": "maden_dis", "frame": 5},
	{"id": "isiran", "name": "ISIRAN KOLYE", "text": "İpindeki dişler canlanır, ipe değen mikrobu ve kurdu ısırır.", "cost": 60.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "maden_dis", "frame": 8, "kind": "u", "bad": "Canı sıkılınca seni de ısırır, zıplarsın.", "need": 20.0},
	{"id": "ikili", "name": "İKİLİ KAYNAK", "text": "Üç yerine İKİ aynı diş yan yana gelince kaynar. Zincirler çıldırır.", "cost": 140.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "maden_dis", "frame": 6, "kind": "u", "bad": "Yamuk kaynar: çıkan diş %15 ucuzdur.", "need": 45.0},
	{"id": "gazli", "name": "GAZLI DİŞ", "text": "[2] ile attığın diş çarptığı yerde patlar. Büyük diş, büyük patlama.", "cost": 260.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "maden_esya", "frame": 1, "kind": "u", "bad": "Attığın diş geri gelmez.", "need": 75.0},
	{"id": "dil", "name": "DİL EHLİYETİ", "text": "Uyanan dilin sırtına bin: 8 saniye sen sürersin, yaladığı bütün dişler senin.", "cost": 380.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "maden_esya", "frame": 20, "kind": "u", "bad": "Ağız beşte bir daha kısa uyur. Ucu hâlâ yalar.", "need": 105.0},
	{"id": "kanal", "name": "KANAL TEDAVİSİ", "text": "Sallanan dişler patlayarak çıkar, sallantı üç diş öteye kadar bulaşır.", "cost": 600.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "maden_esya", "frame": 2, "kind": "u", "bad": "Her patlama ağzın uykusunu biraz kaçırır.", "need": 140.0},
	{"id": "sendika", "name": "MİKROP SENDİKASI", "text": "Üç evcil mikrop peşinden iner, kendi söker, dişi doğrudan yüzeye yollar.", "cost": 900.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "virus", "frame": 0, "kind": "u", "bad": "Arada grev yaparlar. Yanlarına gidip özür dilemen gerekir.", "need": 180.0},
]
const DEX: Array[Dictionary] = [
	{"id": "sut", "name": "SÜT DİŞİ", "text": "Düşünce yenisi çıkıyor. Ağız bunu durduramıyor.", "rare": 0, "sheet": "maden_dis", "frame": 1},
	{"id": "kesici", "name": "KESİCİ DİŞ", "text": "Kes-yapıştırı ilk bulan diş.", "rare": 0, "sheet": "maden_dis", "frame": 2},
	{"id": "kopek", "name": "KÖPEK DİŞİ", "text": "Buldok 'benim değil' diyor. Terliyor.", "rare": 1, "sheet": "maden_dis", "frame": 3},
	{"id": "azi", "name": "AZI DİŞİ", "text": "Dolgusu var, siniri yok, keyfi hiç yok.", "rare": 1, "sheet": "maden_dis", "frame": 4},
	{"id": "altin", "name": "ALTIN DİŞ", "text": "Yapay zekâ gülüşü pahalı göstersin diye koymuş.", "rare": 2, "sheet": "maden_dis", "frame": 5},
	{"id": "elmas", "name": "ELMAS DİŞ", "text": "Fırçalamana gerek yok. Fırçayı kırıyor.", "rare": 3, "sheet": "maden_dis", "frame": 6},
	{"id": "kral", "name": "KRAL DİŞİ", "text": "Üç elmas kaynadı, ortaya bu çıktı. Vergi istiyor.", "rare": 5, "sheet": "maden_dis", "frame": 7},
	{"id": "joker", "name": "PROTEZ", "text": "Hangi dişin yanına koysan 'ben de ondanım' der.", "rare": 2, "sheet": "maden_dis", "frame": 8},
	{"id": "curuk", "name": "ÇÜRÜK DİŞ", "text": "Beş para etmez ama fırlatınca patlıyor. Yani para eder.", "rare": 1, "sheet": "maden_dis", "frame": 9},
	{"id": "ninni", "name": "NİNNİ KASETİ", "text": "B yüzünde aynı ninni, daha sinirli.", "rare": 1, "sheet": "maden_dis", "frame": 10},
	{"id": "kemik", "name": "BULDOK'UN KEMİĞİ", "text": "Üstünde 'kime ne' yazıyor.", "rare": 3, "sheet": "maden_dis", "frame": 11},
	{"id": "kaynak", "name": "İLK KAYNAK", "text": "Üç diş girdi, bir diş çıktı. Matematik öğretmeni istifa etti.", "rare": 1, "sheet": "maden_dis", "frame": 2},
	{"id": "zincir", "name": "ZİNCİRLEME KAYNAK", "text": "Kaynayan diş yanındakilerle bir daha kaynadı.", "rare": 3, "sheet": "maden_dis", "frame": 3},
	{"id": "kokulu", "name": "KÖKÜYLE SÖKÜLEN", "text": "Acıtmadı. Ona sordum.", "rare": 1, "sheet": "maden_esya", "frame": 18},
	{"id": "kapi", "name": "KAPIYA BAĞLI DİŞ", "text": "İpi bağla, boşluğa atla, ŞLAK. Dedelerin yöntemi.", "rare": 3, "sheet": "maden_esya", "frame": 22},
	{"id": "matkap", "name": "DİŞÇİ MATKABI", "text": "VIZZZZ sesini duyan mikroplar bayılıyor. Sen de biraz.", "rare": 3, "sheet": "maden_esya", "frame": 14},
	{"id": "sakiz", "name": "SAKIZ BALONU", "text": "Çiğnenmiş. Kimin çiğnediği sorulmuyor.", "rare": 3, "sheet": "maden_esya", "frame": 15},
	{"id": "florur", "name": "FLORÜRLÜ KREM", "text": "Asit değince 'pff' diyor.", "rare": 4, "sheet": "maden_esya", "frame": 16},
	{"id": "delici", "name": "DELİCİ İĞNE", "text": "İp artık etin içinden geçiyor. Et şikâyetçi.", "rare": 4, "sheet": "maden_esya", "frame": 17},
	{"id": "kerpeten", "name": "DEV KERPETEN", "text": "Üstünde 'yalnız doktor kullanır' yazıyor. Doktor da kullanmıyor.", "rare": 4, "sheet": "maden_esya", "frame": 18},
	{"id": "sandik", "name": "DİŞ KUTUSU", "text": "Yastığın altına konmuş, sonra yastık da yutulmuş.", "rare": 2, "sheet": "maden_esya", "frame": 7},
	{"id": "kron", "name": "ALTIN KRON", "text": "Yerinden oynatınca neden şeker yuvarlandığını kimse bilmiyor.", "rare": 4, "sheet": "maden_esya", "frame": 12},
	{"id": "gulle", "name": "DEV ŞEKER", "text": "Bütün ağzın düşmanı. Yuvarlanmayı seviyor.", "rare": 3, "sheet": "maden_gulle", "frame": 0},
	{"id": "mikrop", "name": "MİKROP", "text": "Kenara gelince döner. Hayatta tek bildiği bu.", "rare": 1, "sheet": "virus", "frame": 0},
	{"id": "kurt", "name": "DİŞ KURDU", "text": "'Diş kurdu diye bir şey yok' diyen doktorun ipini yedi.", "rare": 2, "sheet": "maden_esya", "frame": 23},
	{"id": "balon", "name": "KOLA BALONU", "text": "Dokunma. Kancala, düşmanına götür, öyle dokun.", "rare": 2, "sheet": "maden_esya", "frame": 24},
	{"id": "sinir", "name": "SİNİR KRİZİ", "text": "Bir tanesine vurdun, bütün mahalle ayaklandı.", "rare": 2, "sheet": "maden_esya", "frame": 2},
	{"id": "peri", "name": "DİŞ PERİSİ", "text": "Bıyıklı. Fiş kesmez. Hırsızı hiç affetmez.", "rare": 3, "sheet": "maden_peri", "frame": 0},
	{"id": "firar", "name": "KUSURSUZ SOYGUN", "text": "Perinin malını çaldın ve yüzeye çıktın. Seni arıyor.", "rare": 4, "sheet": "maden_peri", "frame": 4},
	{"id": "dil", "name": "DİL", "text": "Uyanınca ilk iş ağzını yokladı. Seni buldu.", "rare": 3, "sheet": "maden_esya", "frame": 20},
	{"id": "hasta", "name": "MUTLU HASTA", "text": "Dişleri birbirini tutmuyor ama gülüyor.", "rare": 2, "sheet": "maden_hasta", "frame": 0},
	{"id": "patron", "name": "SENDİKA TEMSİLCİSİ", "text": "Çay molası pazarlık konusu değil.", "rare": 3, "sheet": "virus", "frame": 1},
	{"id": "dip", "name": "YİRMİLİK", "text": "Çekince altından yeni bir ağız çıktı. Mantıklı.", "rare": 5, "sheet": "maden_yirmilik", "frame": 1},
]
const RULES: Dictionary = {
	"yuvarla": {"name": "TOP DİŞ", "text": "Kırdığın diş top olur, tünel açarak yuvarlanır, ezdiği etin dişini de çıkarır."},
	"buyume": {"name": "HORMONLU DİŞ", "text": "Işığında bekleyen diş şişer, üç katına kadar eder. İyice şişenin içinden mikrop çıkabilir."},
	"tekrar": {"name": "HAYALET DİŞ", "text": "Kırdığın diş az sonra hayalet olup bir daha düşer. Hayalet ipte yer kaplamaz ama kaynar."},
	"bulasma": {"name": "SALLANAN DİŞ", "text": "Bir diş çıkınca yanındakiler de sallanır, az sonra kendiliğinden düşer."},
	"kavga": {"name": "DİŞ GICIRTISI", "text": "Işıkta yan yana duran dişler birbirine girer. Kazanan ötekini yutar, değeri toplanır."},
	"miknatis": {"name": "TEL TEDAVİSİ", "text": "Yakındaki dişler etten kendileri sökülür, uzaktan sana uçar."},
	"yercekimsiz": {"name": "HAFİF ÇENE", "text": "Taşlar düşmez, daha yükseğe zıplarsın, ipe sığmayan diş yüzeye süzülüp satılır."},
}
const COMBOS: Array[Dictionary] = [
	{"id": "halat", "a": "vinc", "b": "bagaj", "name": "SÜPÜREN ASANSÖR", "text": "Asansör giderken boşluğun iki yanındaki dişler de sökülüp ipe dizilir."},
	{"id": "damardan", "a": "dinamit", "b": "damar", "name": "GÜBRELİ KOLA", "text": "Patlamayla çıkan diş 1.5 kat eder."},
	{"id": "vitrin", "a": "far", "b": "oran", "name": "AİLECE ÇEKİM", "text": "Kancayla söktüğün dişin yanındaki aynı cins dişler de birlikte gelir."},
	{"id": "kuduz", "a": "isiran", "b": "kanal", "name": "KUDUZ KOLYE", "text": "Peşindeki ip değdiği her dişi sallandırır, geçtiğin tünel boşalır."},
	{"id": "otobus", "a": "dil", "b": "bagaj", "name": "DİL OTOBÜSÜ", "text": "Dili 14 saniye sürersin, yaladığı diş iki kat eder."},
	{"id": "matruska", "a": "ikili", "b": "gazli", "name": "ÇİFT DİKİŞ", "text": "Attığın diş iki kez patlar, ikincisi daha geniş."},
	{"id": "mesai", "a": "sendika", "b": "pil", "name": "GECE VARDİYASI", "text": "İşçi mikroplar her dişte ağza 1.5 saniyelik ninni söyler."},
	{"id": "grizu", "a": "dinamit", "b": "piyango:usta", "name": "GAZOZ İKRAMİYESİ", "text": "Kola cebi patlayınca üç diş fışkırır. Yedide biri altındır."},
]
const BAKI: Dictionary = {
	"istif": {"need": "bagaj", "name": "SIRTTA TAŞIR", "text": "Baki de ipe asılır: ip yarı yarıya uzar, peri pay kesmez."},
	"hinc": {"need": "dinamit", "name": "KAN DAVASI", "text": "Sana dokunana Baki bedava kola fırlatır."},
	"uyku": {"need": "matkap", "name": "UYURGEZER KAZI", "text": "Elini çekince Baki en yakın dişi senin yerine kazar."},
	"kibir": {"need": "far", "name": "TERTEMİZ ÇIKIŞ", "text": "Hiç darbe yemeden dolu iple çıkarsan yük 1.6 kat eder."},
	"obur": {"need": "matkap", "name": "DİŞ YİYEN", "text": "Topladığın her diş kazmayı %8 güçlendirir, iki katına kadar. Durunca acıkır."},
}

const RUN := 108.0
const GRAVITY := 760.0
const JUMP := 248.0
const FALL_MOST := 340.0
const FILL_MOST := 16
const GUM_TIME := 1.5

## Yalnız kuralların gördüğü durum.
var _want := 0.0
var _coyote := 0.0
var _lock := 0.0
var _lock_way := 0.0
var _air := 0
var _dash_left := 0.0
var _dash_wait := 0.0
var _fall_from := 0.0
var _hauled := false
var _was_up := false
var _relock := 0.0
var _idle := 0.0
var _hunger := 0.0
var _swing_wait := 0.0
var _freeze := 0.0
var _kept_alt := false
var _kept_digit := 0
var _down := false
var _cut_share := 0.0
var _pulse_left := 0.0
var _slow_pulse := 0.0
var _next_event := 34.0
var _last_event := ""
var _event_beat := 0.0
var _vein: Array[int] = []
var _echo: Array[Dictionary] = []
var _belt_left := 0.0
var _band_seen := -1
var _bands_met: Array[int] = []
var _broken := 0
var _picked := 0
var _hooked := 0
var _fused := 0
var _dug_for_fill := 0
var _stolen := false
var _wisdom_step := 0
var _nibble := 9.0
var _swept := 0.0
var _maze := AStarGrid2D.new()
var _maze_left := 0.0
var _way: PackedVector2Array = []
var _bot_way := Vector2.ZERO
var _bot_left := 0.0
var _bot_side := -1.0
var _bot_still := 0.0
var _bot_at := Vector2.ZERO
var _bot_stop := 0
var _bot_home := false
var _bot_bored := 0.0
var _bot_count := 0
var _bot_tug := 0.0
var _bot_pull := 0.0
## Kattan çıkıp girince tüneller yerinde durur.
static var _kept := {}


func begin() -> void:
	var p := game.progress
	_mouth = 1 + int(p.dex.get("maden:dip", 0))
	for n in range(1, 5):
		if _stop_key(n) in p.seen:
			_opened = n
	if _kept.get("owner", 0) == p.get_instance_id() and _kept.mouth == _mouth:
		for key: String in _kept.state:
			set(key, _kept.state[key])
		_sprout(6)
	else:
		_new_mine()
	_refit()
	_lesson = 9 if "maden_ders2" in p.seen else 0
	if _order.is_empty():
		_new_order()
	if not quiet:
		_paint_lights()


## Yarıda bırakılan yük boşa gitmesin: çıkarken de satılır.
func finish() -> void:
	_pack_up(0.3)
	for item in _belt:
		game.earn(index, float(item.value) * (1.0 + up("deger")))
	_belt.clear()
	var state := {}
	for key: String in ["_kind", "_hp", "_ore", "_big", "_foes", "_loose", "_clinic", "_record", "_order", "_jar", "_wisdom", "_wisdom_step", "_bands_met"]:
		state[key] = get(key)
	_kept = {"owner": game.progress.get_instance_id(), "mouth": _mouth, "state": state}


func _stop_key(n: int) -> String:
	return "maden_durak_%d_%d" % [_mouth, n]


# ---------------------------------------------------------------- güçler

func _cap() -> int:
	var cap := 8 + int(up("bagaj"))
	return int(cap * 1.5) if baki("istif") else cap


func _sleep_max() -> float:
	return (60.0 + up("pil")) * (0.8 if has_up("dil") else 1.0)


func _hearts_max() -> int:
	return 3 + int(up("kask"))


func _light() -> float:
	return 108.0 * (1.0 + up("far")) * reach()


func _rope_len() -> float:
	return 130.0 * (1.0 + up("vinc")) * reach()


func _drill() -> float:
	return (1.0 + up("matkap")) * strength() * (1.0 + _hunger)


func _weight() -> int:
	var sum := 0
	for bead in _load:
		sum += int(not bead.free)
	return sum


func _taxi_cut() -> float:
	return 0.0 if baki("istif") else 0.2


func _weld_need() -> int:
	return 2 if has_up("ikili") else 3


## Şu an satılsa yükün çarpanı: derinlik, dolu ip, temiz çıkış serisi, mutlu hastalar, kaçıncı ağız.
func _mult() -> float:
	var fill := minf(float(_weight()) / _cap(), 1.0)
	var fame := 0.04 * mini(int(game.progress.dex.get("maden:hasta", 0)), 25)
	var worth := (0.55 + 0.02 * _deep) * (1.0 + 0.3 * fill) * (1.0 + 0.08 * mini(_streak, 6)) * (1.0 + fame) * (1.0 + 0.4 * (_mouth - 1))
	if baki("kibir") and _clean and fill >= 1.0:
		worth *= 1.6
	return worth


## İpin ucundaki aynı dişler bir tane daha bulsa kaynar: aranan cins.
func _wants() -> int:
	var need := _weld_need() - 1
	if _load.size() < need:
		return 0
	var tier := 0
	for bead: Dictionary in _load.slice(_load.size() - need):
		if bead.ore == JOKER:
			continue
		if bead.ore >= KING or tier > 0 and bead.ore != tier:
			return 0
		tier = bead.ore
	return tier


func _refit() -> void:
	_sleep = _sleep_max()
	_hearts = _hearts_max()
	_bombs = maxi(_bombs, 1 + int(up("dinamit")))
	_fills = maxi(_fills, 4)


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
	_relock = maxf(0.0, _relock - delta)
	_hunger = maxf(0.0, _hunger - delta * 0.04)
	_spin = maxf(0.0, _spin - delta * 0.7)
	_mood = maxf(0.0, _mood - delta)
	_pulse_left -= delta
	if _pulse_left <= 0.0:
		_pulse_left = 0.2
		_pulse()
	match _mode:
		WALK:
			_step_rope(delta)
			_step_walk(delta)
			_step_hands(delta)
		LIFT:
			_step_lift(delta)
			_step_hands(delta)
		CARRY:
			_step_carry(delta)
		RIDE:
			_step_ride(delta)
	_step_trail(delta)
	_step_sleep(delta)
	_step_ground(delta)
	_step_loose(delta)
	_step_foes(delta)
	_step_shots(delta)
	_step_sticks(delta)
	_step_tongue(delta)
	_step_event(delta)
	_step_crew(delta)
	_step_belt(delta)
	_step_order(delta)
	_step_lesson()
	if _mode == LIFT:
		_cage = _pos.y
	elif absf(_pos.x - SHAFT_X) < CELL * 4.0 or _pos.y < 0.0:
		_cage = move_toward(_cage, -HY if _pos.y < 0.0 else clampf(_pos.y, CELL * 1.5, _shaft_end() * CELL - HY), 420.0 * delta)
	for n in range(_welds.size() - 1, -1, -1):
		_welds[n].age += delta
		if _welds[n].age > 0.45:
			_welds.remove_at(n)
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
	var light := rule("yercekimsiz") or _is("esneme")
	var go := pad.move.x if _lock <= 0.0 else _lock_way
	var fast := RUN * clampf(swift(), 0.8, 1.5)
	_vel.x = move_toward(_vel.x, go * fast, (1100.0 if _grounded else (240.0 if _hauled or absf(_vel.x) > fast + 10.0 else 700.0)) * delta)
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
		var high := JUMP * (1.2 if light else 1.0)
		if _hauled:
			_rope = {}
			_hauled = false
			_hop(high)
		elif _coyote > 0.0:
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
	_spent_gum = false
	if _hauled:
		_fall_from = _pos.y
	elif tool("sakiz") and _gum > 0.0 and pad.jump and not _grounded and _vel.y > -60.0 and _lock <= 0.0:
		_vel.y = move_toward(_vel.y, -105.0, 1500.0 * delta)
		_gum -= delta
		_spent_gum = true
		_fall_from = _pos.y
		if _gum <= 0.0:
			play("birak", 1.6)
			_spark(_pos + Vector2(0, -30), Color("ff7fc0"), 14)
	elif _dash_left > 0.0:
		_vel = Vector2(_face * 330.0, 0)
	elif _relock > 0.0 and _vel.y >= 0.0 and _in_shaft(_pos + Vector2(-_face * HX, 0)):
		# Kabinden yana adım: ayağın boşluğa düşüp istasyonun demirine takılmaz.
		_vel = Vector2(_face * RUN, 0)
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
		_gum = GUM_TIME
		if not was:
			_land = 0.12
			if speed > 160.0:
				play("kon", 1.1)
				_puff(_pos + Vector2(0, HY))
			if _pos.y - _fall_from > CELL * 11.0:
				_hurt(1, _pos)
		_fall_from = _pos.y
	_land = maxf(0.0, _land - delta)
	_stride += absf(_vel.x) * delta
	_touch_ground(speed)
	_note_depth()
	if _pos.y > 30.0:
		_down = true
	elif _pos.y < -2.0 and _down:
		_arrive()
	_step_stops(delta)


func _note_depth() -> void:
	var row := _row_now()
	_deep = maxi(_deep, row)
	_record = maxi(_record, row)


func _hop(speed: float) -> void:
	_vel.y = -speed
	_want = 0.0
	_coyote = 0.0
	_grounded = false
	play("zipla", randf_range(0.95, 1.1))


## Ayağın altı: kürdan ve asit.
func _touch_ground(speed: float) -> void:
	var foot := _cell(_pos + Vector2(0, HY - 3.0))
	if foot < 0:
		return
	if _kind[foot] == SPIKE and speed > 70.0:
		_hurt(1, _center(foot))
		_vel.y = -170.0
	elif _kind[foot] == ACID and not tool("florur") and _safe <= 0.0:
		_hurt(1, _center(foot))
		_vel.y = -225.0


## Asansöre biniş, istasyon, dükkân, taksi.
func _step_stops(delta: float) -> void:
	var band := _band_of(_row_now())
	var ask := pad.move.y < -0.5
	if _pos.y > 0.0 and band != _band_seen:
		_band_seen = band
		if not band in _bands_met and _lesson >= 5:
			_bands_met.append(band)
			_banner = {"name": BAND_NAMES[band], "text": BAND_WORDS[band], "left": 3.0, "full": 3.0, "tint": BAND_TINT[band].lightened(0.45)}
	if band > _opened and _pos.y > 0.0 and _row_now() % BAND < 2 and absf(_pos.x - SHAFT_X) < 60.0:
		_open_stop(band)
	if _pos.y < 0.0 and _grounded and pad.move.y > 0.5 and absf(_pos.x - SHAFT_X) < 26.0:
		_board()
		_pos.y = CELL * 1.5
		_down = true
	elif _in_shaft(_pos) and _relock <= 0.0 and not _hauled:
		_board()
	if pad.digit == 3 and _pos.y > 24.0 and _taxi <= 0.0 and _mode == WALK:
		if _angry:
			_word(_pos, "PERİ SANA KÜS", RetroUI.ACCENT_RED)
			play("ret")
		else:
			_taxi = 1.6
			play("ileri", 1.3)
	elif _taxi > 0.0:
		_taxi -= delta
		if _taxi <= 0.0 and _mode == WALK:
			_go_up(_taxi_cut())
	# Tezgâh: malın önünde yukarı bas.
	_offer = {}
	for foe in _foes:
		if foe.kind == "mal" and foe.at.distance_to(_pos) < 17.0:
			_offer = foe
			if ask and not _was_up:
				_buy(foe)
			break
	_was_up = ask


func _open_stop(band: int) -> void:
	_opened = band
	var key := _stop_key(band)
	if not key in game.progress.seen:
		game.progress.seen.append(key)
	_build_shaft()
	_hearts = mini(_hearts + 1, _hearts_max())
	_sleep = minf(_sleep + 15.0, _sleep_max())
	shout("%d. İSTASYON: ASANSÖR BURAYA İNİYOR" % band, RetroUI.ACCENT_GREEN)
	play("asansor")
	jolt(4.0, 0.4)
	for row in range(maxi(1, _row_now() - 7), _shaft_end()):
		_spark(Vector2(SHAFT_X, (row + 0.5) * CELL), Color("c98a4a"), 4)


# ---------------------------------------------------------------- asansör

func _board() -> void:
	_mode = LIFT
	_vel = Vector2.ZERO
	_rope = {}
	_hauled = false
	_taxi = 0.0
	_grounded = true
	play("asansor", 1.5, 300, -6.0)


func _step_lift(delta: float) -> void:
	_pos.x = lerpf(_pos.x, SHAFT_X, 1.0 - exp(-delta * 14.0))
	var speed := 230.0 * (1.0 + up("vinc"))
	var go := signf(pad.move.y) if absf(pad.move.y) > 0.4 else 0.0
	_pos.y += go * speed * delta
	_fall_from = _pos.y
	_note_depth()
	_down = true
	_gum = GUM_TIME
	if go != 0.0:
		play("ray_kay", 0.8, 160, -4.0)
		if combo("halat"):
			for x: float in [-2.0, -1.0, 1.0, 2.0]:
				var i := _cell(_pos + Vector2(x * CELL, 0))
				if i >= 0 and _ore[i] > 0 and _kind[i] == DIRT:
					_break(i, "ip")
	if _pos.y < CELL * 1.4:
		_mode = WALK
		_pos = Vector2(SHAFT_X, -HY)
		_vel = Vector2.ZERO
		_arrive()
		return
	_pos.y = minf(_pos.y, _shaft_end() * CELL - HY)
	if _want > 0.0:
		_want -= delta
	if pad.hop:
		_mode = WALK
		_relock = 0.35
		_hop(JUMP * 0.9)
	elif absf(pad.move.x) > 0.3 and go == 0.0:
		var side := int(signf(pad.move.x))
		_face = side
		# Kapının biraz altında ya da üstündeysen de çıkarsın.
		for slack: float in [0.0, -11.0, 11.0]:
			var row := clampi(floori((_pos.y + slack) / CELL), 0, ROWS - 1)
			if not _is_solid(row * COLS + MIDCOL + side):
				_mode = WALK
				_relock = 0.3
				_pos.y = clampf(_pos.y, row * CELL + HY + 0.1, (row + 1) * CELL - HY - 0.1)
				_vel = Vector2(side * RUN, 0)
				break


## Perinin ya da dilin seni yukarı taşıması.
func _go_up(share: float) -> void:
	_mode = CARRY
	_cut_share = share
	_taxi = 0.0
	_rope = {}
	_hauled = false
	_vel = Vector2.ZERO
	play("asansor")


func _step_carry(delta: float) -> void:
	_pos.y = move_toward(_pos.y, -HY, maxf(320.0, absf(_pos.y) * 1.8) * delta)
	_pos.x = lerpf(_pos.x, SHAFT_X + 60.0, 1.0 - exp(-delta * 2.0))
	_fall_from = _pos.y
	if _pos.y >= -HY - 0.01 and _pos.y <= -HY + 0.01:
		_mode = WALK
		_arrive()


# ---------------------------------------------------------------- dükkân

func _price() -> float:
	return roundf(7.0 * (1.0 + _band_of(_row_now())) * (1.0 + 0.5 * (_mouth - 1)))


func _buy(foe: Dictionary) -> void:
	var purse := game.progress.wallet
	if purse[index] < _price():
		play("ret")
		_word(_pos, "PARAN YETMİYOR", RetroUI.ACCENT_RED)
		return
	purse[index] -= _price()
	_foes.erase(foe)
	note("peri", _to(foe.at))
	_gift(foe.ware)
	play("al")


func _gift(ware: int) -> void:
	match ware:
		HEART:
			_hearts = mini(_hearts + 1, _hearts_max() + 1)
			_word(_pos, "+1 CAN", Color("ff7a9a"))
		CANS:
			_bombs += 3
			_word(_pos, "+3 KOLA", RetroUI.ACCENT_RED)
		NIGHT_TAPE:
			_sleep += 25.0
			_word(_pos, "+25 SN UYKU", Color("b8a8ff"))
		BUCKET:
			_fills = mini(_fills + 8, FILL_MOST + 8)
			_word(_pos, "+8 DOLGU", RetroUI.SHIELD_BLUE)
		JOKER:
			_thread({"ore": JOKER, "worth": ORE_WORTH[JOKER], "count": 1, "free": true})


## Malı iple çekersen hırsızsın: peri peşine düşer.
func _steal(foe: Dictionary) -> void:
	_foes.erase(foe)
	_gift(foe.ware)
	_stolen = true
	_word(foe.at, "ÇALDIN", RetroUI.ACCENT_RED, 12)
	_enrage(foe.at)


func _enrage(at: Vector2) -> void:
	_angry = true
	_taxi = 0.0
	for foe in _foes:
		if foe.kind == "peri" and foe.state == 0 and foe.at.distance_to(at) < 280.0:
			foe.state = 1
			foe.wait = 0.9
			shout("DİŞ PERİSİ: HIRSIZ VAR!", RetroUI.ACCENT_RED)
			play("ofke")
			jolt(3.0, 0.3)


# ---------------------------------------------------------------- eller: kazma, dolgu, kola, diş atma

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
	if pad.fire and _swing_wait <= 0.0:
		var hurry := clampf(swift(), 0.7, 1.7) * (1.0 + (1.3 * _spin if tool("matkap") else 0.0)) * (2.0 if _is("kriz") else 1.0)
		_swing_wait = 0.19 / hurry
		_swing = 0.16
		_swing_way = way
		if absf(way.x) > 0.25:
			_face = signf(way.x)
		_strike(way)
	elif baki("uyku") and _idle > 0.8 and _swing_wait <= 0.0:
		var pick := _nearest(_lit, 90.0)
		if pick >= 0:
			_swing_wait = 0.24
			_hit(pick, _drill())
	match pad.digit:
		1:
			if _bombs > 0 and _pos.y > -30.0:
				_bombs -= 1
				_sticks.append({"at": _pos, "vel": way * 190.0 + Vector2(0, -50), "left": 1.0})
				play("firlat", 0.8)
		2:
			_throw_bead(way)
	if pad.fill:
		_place_fill(way)


func _strike(way: Vector2) -> void:
	var landed := false
	for foe: Dictionary in _foes.duplicate():
		var gap: Vector2 = foe.at - _pos
		if foe.kind != "mal" and gap.length() < 36.0 and (gap.normalized().dot(way) > 0.35 or gap.length() < 12.0):
			_smack(foe, _drill() * 1.4, way)
			landed = true
	if not _tongue.is_empty() and _tongue.at.distance_to(_pos + way * 18.0) < 26.0:
		_burn_tongue(0.8, way)
		landed = true
	if landed:
		play("et_%d" % (randi() % 3), 1.1)
		_freeze = 0.03
	elif _target >= 0:
		_hit(_target, _drill())


func _hit(i: int, power: float) -> void:
	var at := _center(i)
	match _kind[i]:
		STEEL:
			play("tas")
			_spark(at.lerp(_pos, 0.4), STEEL_LIGHT, 4)
			return
		CORE:
			play("tas", 0.7)
			_word(_pos, "KAZMA İŞLEMEZ, İPLE ÇEK", RetroUI.ACCENT_AMBER)
			return
		NERVE:
			_zap(i)
			return
	if not _is_solid(i):
		return
	_hp[i] -= power
	play("kazma_%d" % (randi() % 3), randf_range(0.9, 1.12) - 0.06 * _band_of(i / COLS), 30)
	_spark(at.lerp(_pos, 0.45), BAND_TINT[_band_of(i / COLS)].lightened(0.25), 3)
	if _hp[i] <= 0.0:
		_break(i, "kazma")


## Kırılan hücre. cause: kazma, ip, patla, top, sallan, ezilme, dil...
func _break(i: int, cause: String) -> void:
	var kind := _kind[i]
	var ore := _ore[i] if kind in [DIRT, ROOT] else 0
	var big := _big[i]
	var at := _center(i)
	if not _is_solid(i) or kind in [STEEL, CORE]:
		return
	if kind == NERVE:
		_zap(i)
		return
	if kind == CHEST:
		_open_chest(i)
		return
	_kind[i] = EMPTY
	_ore[i] = 0
	_big[i] = 1.0
	_shaky.erase(i)
	_unsettle(i)
	_spark(at, BAND_TINT[_band_of(i / COLS)], 7)
	if cause == "kazma":
		_broken += 1
		_spin = minf(1.0, _spin + 0.2)
		play("kirildi", randf_range(0.9, 1.15) + 0.25 * _spin)
		if ore > 0:
			_freeze = 0.02
		if kind in [DIRT, ROCK]:
			_dug_for_fill += 1
			if _dug_for_fill >= 4 and _fills < FILL_MOST:
				_dug_for_fill = 0
				_fills += 1
	if kind == COLA:
		_later.append({"left": 0.14, "at": at, "wide": 46.0})
		if combo("grizu"):
			for n in 3:
				_spill(at, GOLD if randi() % 7 == 0 else _pick_tooth(i / COLS), 1.0, "patla")
	elif kind == TRAP:
		_spill(at, LULL, 1.0, cause)
	if ore == 0:
		return
	if kind == ROOT:
		# Kazmayla kırılan köklü diş yarım gelir.
		_word(at, "KÖKÜ KALDI: YARI DEĞER", RetroUI.ACCENT_RED)
		_spill(at, maxi(1, ore - 1), big, cause)
	else:
		_spill(at, ore, big, cause)
	_after_tooth(i, big)


## Bir diş yerinden çıkınca olanlar (kazma ya da ip).
func _after_tooth(i: int, big: float) -> void:
	if rule("bulasma"):
		_infect(i, 3 if has_up("kanal") else 1)
	if big > 2.7 and rule("buyume") and randf() < 0.3:
		_foe("mikrop", _center(i), 4.0)


## Diş yere düşer.
func _spill(at: Vector2, ore: int, big: float, cause: String) -> void:
	var worth := ORE_WORTH[ore] * big
	if cause == "patla" and combo("damardan"):
		worth *= 1.5
	var push := Vector2(randf_range(-50, 50), randf_range(-120, -50))
	_drop(at, ore, worth, push, false, 5 if rule("yuvarla") and cause != "top" and ore <= JOKER else 0)
	if rule("tekrar") and ore <= KING:
		_echo.append({"left": 0.9, "at": at, "ore": ore, "worth": worth * 0.45 * rule_power()})


func _unsettle(i: int) -> void:
	var above := i - COLS
	if above >= 0 and _kind[above] == ROCK and not rule("yercekimsiz"):
		_shaky[above] = 0.5


func _open_chest(i: int) -> void:
	var at := _center(i)
	_kind[i] = EMPTY
	_unsettle(i)
	note("sandik", _to(at))
	play("sandik")
	_freeze = 0.06
	jolt(2.0)
	_spark(at, RetroUI.ACCENT_AMBER, 18)
	# İçinden bir üçlü çıkar: sıraya sen dizersin.
	var tooth := _pick_tooth(mini(i / COLS + BAND, BAND * 5 - 1))
	for n in 3:
		_spill(at, tooth, 1.2, "sandik")
	_spill(at, [JOKER, LULL, RELIC, GOLD][randi() % 4], 1.0, "sandik")


func _place_fill(way: Vector2) -> void:
	var at := _pos + (_aim() - _pos).limit_length(62.0)
	var i := _cell(at)
	# Üstünde duruyorsan ayağının altına koyar.
	if i >= 0 and _over_player(i) and way.y > 0.5:
		i = _cell(_pos + Vector2(0, HY + 5.0))
	if _fills <= 0 or i < 0 or not _kind[i] in [EMPTY, SPIKE, ACID] or _over_player(i) or _in_shaft(_center(i)) or _loose.any(func(item: Dictionary) -> bool: return item.ore >= TOOL and _cell(item.at) == i):
		play("ret", 1.2)
		return
	_fills -= 1
	_kind[i] = FILL
	_ore[i] = 0
	_harden(i)
	play("tas", 1.5)
	_spark(_center(i), RetroUI.SHIELD_BLUE, 6)
	for foe: Dictionary in _foes.duplicate():
		if foe.kind != "mal" and _cell(foe.at) == i:
			_word(foe.at, "DOLGU!", RetroUI.ACCENT_AMBER)
			_smack(foe, 20.0 + _drill() * 5.0, Vector2.DOWN)


## İpin ucundaki dişi fırlatır: hem silah hem sırayı düzeltme yolu.
func _throw_bead(way: Vector2) -> void:
	if _load.is_empty() or _pos.y < 0.0:
		play("ret", 1.2)
		return
	var bead: Dictionary = _load.pop_back()
	_shots.append({"at": _pos + way * 8.0, "vel": way * 340.0 + Vector2(0, -40), "left": 1.6, "mine": true, "coin": false, "bead": bead})
	play("firlat", 1.2)


# ---------------------------------------------------------------- kanca

func _step_rope(delta: float) -> void:
	_hauled = false
	if pad.alt and (_rope.is_empty() or _rope.state == "back") and _pos.y > -60.0:
		var way := (_aim() - _pos).normalized()
		_rope = {"state": "fly", "at": _pos, "way": way, "cell": -1, "tense": 0.0, "gone": 0.0, "deep": 0, "last": -1}
		if absf(way.x) > 0.2:
			_face = signf(way.x)
		play("ip")
	if _rope.is_empty():
		return
	match str(_rope.state):
		"fly":
			for n in 3:
				if _rope.state == "fly":
					_fly_hook(maxf(4.0, 720.0 * delta / 3.0))
		"wall":
			if not pad.grip or not _is_solid(_rope.cell) and _rope.cell >= 0:
				_drop_rope()
				return
			var gap: Vector2 = _rope.at - _pos
			_hauled = true
			if gap.length() > 13.0:
				_vel = _vel.move_toward(gap.normalized() * 290.0, 2600.0 * delta)
			else:
				_vel = Vector2.ZERO
		"pull":
			_pull(delta)
		"item":
			var item: Dictionary = _rope.item
			var gap: Vector2 = _pos - item.at
			item.at += gap.normalized() * minf(gap.length(), 420.0 * delta)
			item.vel = Vector2.ZERO
			_rope.at = item.at
			if gap.length() < 15.0 or not item in _loose:
				if item in _loose and (item.ore >= HEART or item.free or _weight() < _cap()):
					_loose.erase(item)
					_take(item)
				_rope = {}
		"foe":
			var foe: Dictionary = _rope.foe
			var gap: Vector2 = _pos - foe.at
			if not foe in _foes or gap.length() < 24.0 or _rope.gone > 1.2:
				if foe in _foes and foe.kind != "balon":
					_smack(foe, _drill(), -gap.normalized())
				_drop_rope()
				return
			_rope.gone += delta
			foe.stun = 0.7
			foe.vel = gap.normalized() * 250.0
			_rope.at = foe.at
		"back":
			var gap: Vector2 = _pos - _rope.at
			_rope.at += gap.normalized() * minf(gap.length(), 900.0 * delta)
			if gap.length() < 12.0:
				_rope = {}


func _drop_rope() -> void:
	if not _rope.is_empty():
		_rope.state = "back"
		_rope.tense = 0.0
		_rope.cell = -1


func _fly_hook(far: float) -> void:
	_rope.at += _rope.way * far
	_rope.gone += far
	var at: Vector2 = _rope.at
	for item in _loose:
		if item.at.distance_to(at) < 11.0 and item.age > 0.15:
			_rope.state = "item"
			_rope.item = item
			return
	for foe: Dictionary in _foes:
		if foe.at.distance_to(at) > 14.0 or foe.kind in ["kaya", "gulle"]:
			continue
		_hooked += 1
		play("cit")
		if foe.kind == "mal":
			_steal(foe)
			_drop_rope()
		elif foe.kind == "peri":
			_smack(foe, _drill(), _rope.way)
			_drop_rope()
		else:
			_rope.state = "foe"
			_rope.foe = foe
			_rope.gone = 0.0
		return
	if not _tongue.is_empty() and _tongue.at.distance_to(at) < 15.0:
		_burn_tongue(0.5, _rope.way)
		_drop_rope()
		return
	if _solid(at):
		var i := _cell(at)
		if i >= 0:
			var held := _ore[i] > 0 and _kind[i] in [DIRT, ROOT]
			if held or _kind[i] in [CORE, CHEST, ROCK]:
				_rope.state = "pull"
				_rope.cell = i
				_rope.at = _center(i)
				_hooked += 1
				play("cit")
				return
			if _kind[i] == NERVE:
				_zap(i)
				_drop_rope()
				return
			if _kind[i] == COLA:
				_break(i, "ip")
				_drop_rope()
				return
			if tool("delici") and _kind[i] == DIRT:
				_rope.deep += int(i != _rope.last)
				_rope.last = i
				if _rope.deep <= 2 and _rope.gone < _rope_len():
					return
		_rope.state = "wall"
		_rope.cell = i
		_hooked += 1
		play("cit", 0.8)
		_spark(at, STEEL_LIGHT, 4)
		return
	if _rope.gone > _rope_len():
		_drop_rope()


## Dişi asılıp söker. Kazılmış yanlar, geri çekilmek ve boşluğa atlamak çabuklaştırır.
func _pull(delta: float) -> void:
	var i: int = _rope.cell
	if not pad.grip or not _is_solid(i):
		_drop_rope()
		return
	var spot := _center(i)
	var gap := _pos - spot
	var length := _rope_len() + 20.0
	var away := _vel.dot(gap.normalized())
	var loose := 0
	for way: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		loose += int(_open_at(i, way.x, way.y))
	var hard := _hardness(i) / _drill()
	var time := 0.0
	match _kind[i]:
		CORE:
			time = 15.0 / (1.0 + up("vinc")) / (1.6 if tool("kerpeten") else 1.0) / (1.0 + 0.12 * lv("matkap"))
		ROOT:
			time = clampf(0.35 + hard * 0.17, 0.5, 6.0) / (1.0 + up("vinc") * 2.0) / (5.0 if tool("kerpeten") else 1.0)
		CHEST, ROCK:
			time = clampf(0.3 + hard * 0.1, 0.4, 4.0)
		_:
			time = clampf(0.16 + hard * 0.13, 0.2, 3.0) / (1.0 + up("vinc"))
	time /= 1.0 + 0.3 * loose
	var lean := 1.0 + 0.8 * float(pad.move.dot(gap.normalized()) > 0.4)
	_rope.tense += delta / time * lean
	play("ger", 0.8 + _rope.tense * 0.9, 90)
	if _kind[i] == CORE:
		_pull_wisdom(delta / time * lean)
		return
	# Boşluğa atla: ip gerilince ŞLAK. Dedelerin yöntemi.
	var slam := _kind[i] == ROOT and gap.y > 20.0 and _vel.y > 190.0 and gap.length() > 34.0
	if gap.length() > length and away > 0.0:
		_vel -= gap.normalized() * away
	if _rope.tense < 1.0 and not slam:
		return
	_rope.at = spot
	_drop_rope()
	match _kind[i]:
		CHEST:
			_open_chest(i)
		ROCK:
			_shaky[i] = 0.05
			if not _open_at(i, 0, 1):
				_break(i, "ip")
		_:
			_extract(i, slam)


func _extract(i: int, slam: bool) -> void:
	var ore := _ore[i]
	var root := _kind[i] == ROOT
	var worth := ORE_WORTH[ore] * _big[i] * (2.2 if root else 1.1) * (1.6 if slam else 1.0)
	var at := _center(i)
	_kind[i] = EMPTY
	_ore[i] = 0
	var big := _big[i]
	_big[i] = 1.0
	_unsettle(i)
	_spark(at, ORE_TINT[mini(ore, RELIC)], 12)
	play("slap", 0.8 if root else 1.1)
	if root:
		note("kokulu", _to(at))
		_freeze = 0.06
		jolt(3.5)
		_word(at, "KÖKÜNDEN! x2.2" if not slam else "KAPIYI ÇARPTIN! x3.5", RetroUI.ACCENT_GREEN, 13)
	if slam:
		note("kapi", _to(at))
	var item := _drop(at, ore, worth, (_pos - at).normalized() * 160.0 + Vector2(0, -60))
	item.age = 1.0
	if item.ore >= HEART or _weight() < _cap():
		_rope = {"state": "item", "at": at, "item": item, "cell": -1, "tense": 0.0, "gone": 0.0}
	if combo("vitrin"):
		for way: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var other := i + way.y * COLS + way.x
			if absi(other % COLS - i % COLS) <= 1 and other > 0 and other < _ore.size() and _ore[other] == ore and _kind[other] == DIRT:
				_break(other, "ip")
	_after_tooth(i, big)


## Yirmilik: asıldıkça uyanır. Gerginlik kaybolmaz, bırakıp soluklanabilirsin.
func _pull_wisdom(amount: float) -> void:
	_rope.tense = _wisdom
	_wisdom += amount
	jolt(1.5, 0.1)
	var part := int(_wisdom * 4.0)
	if part > _wisdom_step and _wisdom < 1.0:
		_wisdom_step = part
		play("ofke")
		jolt(7.0, 0.5)
		shout(["", "NE OLUYOR?", "BIRAK LAN!", "ANNEEEE!"][part], RetroUI.ACCENT_RED)
		for n in 2 + part:
			var side := -1.0 if n % 2 == 0 else 1.0
			_foe("kurt" if n % 3 > 0 else "balon", Vector2(SHAFT_X + side * randf_range(90, 130), (BAND * 5 + 0.5) * CELL), 3.0 + 12.0 * part).state = 0
		if part >= 2:
			_wake(_sleep)
	if _wisdom >= 1.0:
		_new_mouth()


func _new_mouth() -> void:
	var at := Vector2(SHAFT_X, (ROWS - 3) * CELL)
	note("dip", _to(at))
	pay(_to(at), 60.0 * _mouth * (1.0 + up("deger")), true)
	_mouth += 1
	_wisdom = 0.0
	_wisdom_step = 0
	_record = 0
	_opened = 0
	_tongue = {}
	shout("%d. AĞIZ AÇILDI: daha sert, daha pahalı" % _mouth, RetroUI.ACCENT_GREEN)
	play("buyuk_surum")
	jolt(9.0, 0.8)
	_go_up(0.0)
	_new_mine()


# ---------------------------------------------------------------- ip: diziliş ve kaynaşma

func _step_trail(delta: float) -> void:
	if _trail.is_empty() or _trail[0].distance_to(_pos) > 3.4:
		_trail.push_front(_pos)
		if _trail.size() > 160:
			_trail.pop_back()
	_nibble -= delta
	if _nibble <= 0.0:
		_nibble = randf_range(11.0, 18.0)
		if has_up("isiran") and _load.size() >= 5 and _mode == WALK and _grounded:
			_vel.y = -190.0
			_word(_pos, "ÇATIR!", RetroUI.ACCENT_RED)
			play("tokat")
	if _mode == WALK and int(clock * 10.0) != int(_swept * 10.0) and combo("kuduz"):
		_swept = clock
		for rank in _load.size():
			for way: Vector2 in [Vector2(14, 0), Vector2(-14, 0), Vector2(0, 14), Vector2(0, -14)]:
				var i := _cell(_bead(rank) + way)
				if i >= 0 and _ore[i] > 0 and _kind[i] == DIRT:
					_loosen(i, 1)


## Dişi ipe dizer, kaynaşma arar.
func _thread(bead: Dictionary) -> void:
	_load.append(bead)
	_picked += 1
	_combo_pitch = _combo_pitch + 1 if clock - _took < 0.9 else 0
	_took = clock
	play("cevher", 0.9 + 0.05 * mini(_combo_pitch, 12), 20)
	var chain := 0
	while _weld():
		chain += 1
		if chain == 2:
			note("zincir", _to(_pos))
		if chain >= 2:
			_load[-1].worth *= 1.25
			_word(_pos + Vector2(0, -14), "ZİNCİR x%d" % chain, RetroUI.ACCENT_GREEN, 13)
	if chain == 0 and _weight() >= _cap() and not bead.free:
		_word(_pos, "İP DOLU: SAT YA DA KAYNAT", RetroUI.ACCENT_AMBER)


func _weld() -> bool:
	var need := _weld_need()
	if _load.size() < need:
		return false
	var tier := 0
	var worth := 0.0
	var count := 0
	var free := true
	for bead: Dictionary in _load.slice(_load.size() - need):
		if bead.ore != JOKER:
			if bead.ore >= KING or tier > 0 and bead.ore != tier:
				return false
			tier = bead.ore
		worth += bead.worth
		count += bead.count
		free = free and bead.free
	if tier == 0:
		tier = GOLD - 1
	for n in need:
		_load.pop_back()
	worth *= (1.35 + up("oran")) * (0.85 if need == 2 else 1.0)
	_load.append({"ore": tier + 1, "worth": maxf(worth, ORE_WORTH[tier + 1]), "count": count, "free": free})
	_fused += 1
	_welds.append({"ore": tier + 1, "age": 0.0})
	note("kaynak", _to(_pos))
	note(ORE_IDS[tier + 1], _to(_pos))
	_word(_pos, ORE_NAMES[tier + 1] + " DİŞ!", ORE_TINT[tier + 1], 12)
	_spark(_pos, ORE_TINT[tier + 1], 14)
	play("kaynak", 0.85 + 0.09 * tier)
	jolt(1.0 + tier * 0.5)
	_freeze = 0.04
	score("kaynak")
	return true


## Kurt ipi keser: gerisi yere dökülür, sıra bozulur.
func _cut(at: int, foe: Dictionary) -> void:
	for n in range(at, -1, -1):
		var bead := _load[n]
		var spot := _bead(_load.size() - 1 - n)
		if n == at:
			foe.bead = bead
			continue
		var item := _drop(spot, bead.ore, bead.worth, Vector2(randf_range(-40, 40), -70), bead.free)
		item.count = bead.count
	_load = _load.slice(at + 1)
	foe.state = 1
	foe.wait = 4.0
	_word(foe.at, "İPİN KOPTU!", RetroUI.ACCENT_RED, 12)
	play("zincir_kop")
	jolt(2.0)


# ---------------------------------------------------------------- zemin

func _pulse() -> void:
	_lit.clear()
	var light := _light()
	var top := clampi(floori((_pos.y - light) / CELL), 0, ROWS - 1)
	var low := clampi(floori((_pos.y + light) / CELL) + 1, 0, ROWS)
	for i in range(top * COLS, low * COLS):
		if _ore[i] > 0 and _kind[i] in [DIRT, ROOT] and _center(i).distance_to(_pos) < light:
			_lit.append(i)
			if rule("buyume") and _big[i] < 3.0:
				_big[i] = minf(3.0, _big[i] + 0.05 * rule_power())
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
				if other in _lit and absi(other % COLS - i % COLS) <= 1 and _kind[other] == DIRT:
					_big[i] = minf(6.0, _big[i] + _big[other] * ORE_WORTH[_ore[other]] / ORE_WORTH[_ore[i]])
					_ore[other] = 0
					_spark(_center(other), Color.WHITE, 6)
					play("tokat")
					break


## Kazarak alınacak en yakın diş (köklüler ipin işi).
func _nearest(list: Array[int], far: float) -> int:
	var best := -1
	for i in list:
		var gap := _center(i).distance_to(_pos)
		if gap < far and _ore[i] > 0 and _kind[i] == DIRT:
			far = gap
			best = i
	return best


func _step_ground(delta: float) -> void:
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
			_boom(item.at, item.wide)
	for n in range(_zaps.size() - 1, -1, -1):
		_zaps[n].left -= delta
		if _zaps[n].left <= 0.0:
			var cells: Array = _zaps[n].cells
			_zaps.remove_at(n)
			_discharge(cells)
	for n in range(_wobble.size() - 1, -1, -1):
		_wobble[n].left -= delta
		if _wobble[n].left <= 0.0:
			var item := _wobble[n]
			_wobble.remove_at(n)
			var i: int = item.cell
			var ore := _ore[i]
			if ore == 0 or _kind[i] != DIRT:
				continue
			var big := _big[i]
			_kind[i] = EMPTY
			_ore[i] = 0
			_big[i] = 1.0
			_unsettle(i)
			_spill(_center(i), ore, big, "sallan")
			_spark(_center(i), ORE_TINT[ore], 8)
			play("bulas", 1.2)
			if int(item.gen) > 1:
				_infect(i, int(item.gen) - 1)
			if has_up("kanal"):
				_boom(_center(i), 28.0, false)
	for n in range(_echo.size() - 1, -1, -1):
		_echo[n].left -= delta
		if _echo[n].left <= 0.0:
			_drop(_echo[n].at, _echo[n].ore, _echo[n].worth, Vector2(0, -60), true)
			_echo.remove_at(n)


func _loosen(i: int, gen: int) -> void:
	if not _wobble.any(func(item: Dictionary) -> bool: return item.cell == i):
		_wobble.append({"cell": i, "left": 0.55, "gen": gen})


func _infect(from: int, gen: int) -> void:
	for x in range(-1, 2):
		for y in range(-1, 2):
			var i := from + y * COLS + x
			if i >= 0 and i < COLS * ROWS and absi(i % COLS - from % COLS) <= 1 and _ore[i] > 0 and _kind[i] == DIRT:
				_loosen(i, gen)


## Sinire dokunuldu: bağlı bütün sinirler az sonra çarpar.
func _zap(from: int) -> void:
	if _zaps.any(func(zap: Dictionary) -> bool: return from in zap.cells):
		return
	var cells: Array[int] = [from]
	var at := 0
	while at < cells.size() and cells.size() < 60:
		for way: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var col := cells[at] % COLS + way.x
			var next := cells[at] + way.y * COLS + way.x
			if col >= 0 and col < COLS and next >= 0 and next < _kind.size() and _kind[next] == NERVE and not next in cells:
				cells.append(next)
		at += 1
	_zaps.append({"cells": cells, "left": 0.65})
	_word(_center(from), "SİNİRE DOKUNDUN: KAÇ", RetroUI.ACCENT_AMBER, 12)
	play("cakis_uyari")


func _discharge(cells: Array) -> void:
	note("sinir", _to(_center(cells[0])))
	play("patla", 1.5)
	jolt(6.0, 0.3)
	_wake(4.0)
	var hurt := false
	for i: int in cells:
		if _kind[i] != NERVE:
			continue
		_kind[i] = EMPTY
		_unsettle(i)
		var at := _center(i)
		_spark(at, Color("fff6a8"), 8)
		hurt = hurt or _pos.distance_to(at) < 32.0
		for foe: Dictionary in _foes.duplicate():
			if foe.at.distance_to(at) < 34.0:
				_smack(foe, 14.0 + _drill() * 5.0, (foe.at - at).normalized())
		for way: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next := i + way.y * COLS + way.x
			if absi(next % COLS - i % COLS) <= 1 and next > 0 and next < _kind.size() and _kind[next] in [DIRT, ROOT]:
				_break(next, "patla")
	if hurt and not tool("florur"):
		_hurt(1, _pos + Vector2(0, 8))


func _boom(at: Vector2, wide: float, hurts := true) -> void:
	_wake(2.0 if hurts else 0.7)
	if not quiet:
		fx.burst(_to(at), Color("ffb08a"), 22, 210.0)
		fx.ring(_to(at), Color("fff2c4"), wide * 1.2, 0.3)
		jolt(5.0, 0.25)
	play("patla", 1.3 if wide < 40.0 else 1.0)
	var span := ceili(wide / CELL)
	var mid := Vector2i(floori(at.x / CELL), floori(at.y / CELL))
	for y in range(-span, span + 1):
		for x in range(-span, span + 1):
			var spot := mid + Vector2i(x, y)
			if spot.x < 0 or spot.x >= COLS or spot.y < 0 or spot.y >= ROWS:
				continue
			var i := spot.y * COLS + spot.x
			if _center(i).distance_to(at) <= wide and _is_solid(i):
				_break(i, "patla")
	for foe: Dictionary in _foes.duplicate():
		if foe.at.distance_to(at) < wide + 6.0 and foe.kind != "mal":
			_smack(foe, 10.0 + _drill() * 4.0, (foe.at - at).normalized())
	if not _tongue.is_empty() and _tongue.at.distance_to(at) < wide + 14.0:
		_burn_tongue(3.0, (_tongue.at - at).normalized())
	if hurts and _pos.distance_to(at) < wide * 0.8:
		_hurt(1, at)


func _step_loose(delta: float) -> void:
	var pull := 105.0 if rule("miknatis") else 46.0
	var space := _cap() - _weight()
	for n in range(_loose.size() - 1, -1, -1):
		if n >= _loose.size():
			continue
		var item := _loose[n]
		item.age += delta
		var gap: Vector2 = _pos - item.at
		if absf(gap.y) > 420.0 or _rope.get("item", {}) == item and _rope.state == "item":
			continue
		var fits: bool = item.ore >= LULL or item.free or space > 0
		if not fits and rule("yercekimsiz") and gap.length() < 60.0:
			_belt.append({"ore": item.ore, "value": float(item.worth) * _mult() * 0.7, "count": item.count})
			_loose.remove_at(n)
			continue
		if item.roll > 0:
			if item.vel.x == 0.0:
				item.vel.x = 150.0 * _face
			var front := _cell(item.at + Vector2(signf(item.vel.x) * 13.0, 0))
			if front < 0 or _kind[front] in [STEEL, ROCK, CORE, CHEST, NERVE]:
				item.roll = 0
			elif _is_solid(front):
				item.roll -= 1
				_break(front, "top")
			item.vel.x = signf(item.vel.x) * 150.0
		# Çürük, alet ve kron kendiliğinden gelmez; çürüğü iple alırsın.
		var near := 18.0 if item.ore >= CROWN else pull
		if fits and item.ore != ROTTEN and item.age > 0.25 and gap.length() < near and _mode != CARRY:
			item.at += gap.normalized() * minf(gap.length(), (90.0 + (pull - gap.length()) * 5.0) * delta)
			if gap.length() < 14.0:
				_loose.erase(item)
				_take(item)
				space = _cap() - _weight()
			continue
		item.vel.y = minf(item.vel.y + (0.0 if item.ore >= TOOL else 560.0) * delta, 260.0)
		var hit := _slide(item, Vector2(4, 5), delta)
		if hit.y > 0 and item.roll == 0:
			item.vel.x = move_toward(item.vel.x, 0.0, 420.0 * delta)
	while _loose.size() > 160:
		_loose.pop_front()


func _take(item: Dictionary) -> void:
	var ore: int = item.ore
	if ore >= TOOL:
		_find_tool(ore - TOOL)
		return
	match ore:
		HEART, CANS, NIGHT_TAPE, BUCKET:
			_gift(ore)
			play("cevher")
			return
		CROWN:
			note("kron", _to(_pos))
			play("sandik")
			_belt.append({"ore": GOLD, "value": float(item.worth) * _mult(), "count": 1})
			_word(_pos, "KRON YÜZEYE YOLLANDI", RetroUI.ACCENT_AMBER)
			for foe in _foes:
				if foe.kind == "gulle" and foe.state == 0 and foe.at.distance_to(_pos) < 330.0:
					foe.state = 1
					shout("ŞEKER YERİNDEN OYNADI. KAÇ!", RetroUI.ACCENT_RED)
					play("gulle")
					jolt(4.0, 0.5)
			return
		LULL:
			note("ninni", _to(_pos))
			_sleep = minf(_sleep + 9.0, _sleep_max() * 1.5)
			_word(_pos, "+9 SN UYKU", Color("b8a8ff"))
			play("cevher", 0.7)
			return
		RELIC:
			note("kemik", _to(_pos))
			_belt.append({"ore": RELIC, "value": float(item.worth) * _mult(), "count": 1})
			_word(_pos, "KALINTI YÜZEYE YOLLANDI", RetroUI.ACCENT_AMBER)
			play("cevher", 1.3)
			return
	note(ORE_IDS[ore], _to(_pos))
	if baki("obur"):
		_hunger = minf(1.0, _hunger + 0.08)
	_thread({"ore": ore, "worth": item.worth, "count": item.get("count", 1), "free": item.free})


## Klinikten alet çıktı: oyunun kalanı değişir.
func _find_tool(n: int) -> void:
	_clinic[n] = -1
	note(TOOL_IDS[n], _to(_pos))
	_banner = {"name": TOOL_NAME[n], "text": TOOL_WORDS[n], "left": 5.0, "full": 5.0, "tint": RetroUI.ACCENT_GREEN, "item": 14 + n}
	_hearts = _hearts_max()
	_sleep = _sleep_max()
	_safe = 2.0
	_freeze = 0.25
	play("buyuk_surum")
	jolt(5.0, 0.5)
	_spark(_pos, Color("9fffe8"), 30)
	game.progress.save()


# ---------------------------------------------------------------- yüzey: satış ve hastalar

## İpteki her şey tartıya çıkar; hastanın istediği diş önce hastaya gider.
func _pack_up(cut: float) -> Dictionary:
	var many := _mult() * (1.0 - cut)
	var sum := 0.0
	var count := 0
	var served := 0.0
	for bead in _load:
		var value := float(bead.worth) * many
		var slot := _order_slot(bead.ore)
		if slot >= 0:
			_order.got[slot] = true
			_order.paid = float(_order.paid) + value
			value *= 2.0
			served += value
		_belt.append({"ore": bead.ore, "value": value, "count": bead.count})
		sum += value
		count += bead.count
	_load.clear()
	return {"count": count, "many": many, "order": served * (1.0 + up("deger")), "sum": sum * (1.0 + up("deger")), "clean": _clean, "deep": _deep, "left": 4.0, "cut": cut}


func _order_slot(ore: int) -> int:
	if _order.is_empty() or _order.get("happy", 0.0) > 0.0:
		return -1
	for n in (_order.want as Array).size():
		if _order.want[n] == ore and not _order.got[n]:
			return n
	return -1


## İstenen dişler açtığın katmana göre büyür: bazısı ancak kaynatınca olur.
func _new_order() -> void:
	var done := int(game.progress.dex.get("maden:hasta", 0))
	var want: Array[int] = []
	for n in mini(2 + done / 3, 6):
		want.append(clampi(randi_range(1, 2 + _opened) + int(randf() < 0.35), 1, 6))
	want.sort()
	var got: Array[bool] = []
	got.resize(want.size())
	got.fill(false)
	var who := randi() % PATIENTS.size()
	if who == _order.get("who", -1):
		who = (who + 1) % PATIENTS.size()
	_order = {"who": who, "want": want, "got": got, "paid": 0.0, "happy": 0.0}


func _step_order(delta: float) -> void:
	if _order.is_empty():
		return
	if _order.happy > 0.0:
		_order.happy -= delta
		if _order.happy <= 0.0:
			_new_order()
	elif not false in _order.got:
		_order.happy = 2.6
		note("hasta")
		var gift: float = maxf(6.0, float(_order.paid) * 1.5)
		_belt.append({"ore": GOLD, "value": gift, "count": 1})
		shout("HASTA GÜLDÜ: SATIŞ +%4", RetroUI.ACCENT_GREEN)
		play("karisim", 1.2)
		score("hasta")
		if not quiet:
			fx.burst(_to(Vector2(90, -60)), RetroUI.ACCENT_AMBER, 30, 160.0)


func _arrive() -> void:
	_down = false
	if _stolen:
		_stolen = false
		note("firar", _to(_pos))
	if not _load.is_empty():
		_streak = _streak + 1 if _clean else 0
		_receipt = _pack_up(_cut_share)
		_trips += 1
		_sprout(12 + 4 * lv("damar"))
	_cut_share = 0.0
	_clean = true
	_deep = 0
	_band_seen = -1
	_tongue = {}
	_angry = false
	for foe in _foes:
		if foe.kind == "peri" and foe.state == 1:
			foe.state = 0
			foe.hp = foe.full
			foe.at = foe.home if foe.has("home") else foe.at
	_taxi = 0.0
	_refit()


func _step_belt(delta: float) -> void:
	_belt_left -= delta
	if _belt.is_empty() or _belt_left > 0.0:
		return
	_belt_left = 0.09
	var item: Dictionary = _belt.pop_front()
	_jar += 1
	pay(_to(Vector2(440, -30)).clamp(Vector2(90, 40), Vector2(560, 340)), float(item.value) * (1.0 + up("deger")), item.ore >= GOLD)
	feat(float(item.count))
	score("cevher")


# ---------------------------------------------------------------- uyku, can

func _wake(seconds: float) -> void:
	if _pos.y > 0.0 and not _is("esneme"):
		_sleep = maxf(0.0, _sleep - seconds)


func _step_sleep(delta: float) -> void:
	if _pos.y <= 0.0 or not _mode in [WALK, LIFT] or _is("esneme"):
		return
	_sleep = maxf(0.0, _sleep - delta)
	if _sleep <= 0.0 and _tongue.is_empty():
		_wake_tongue()


func _hurt(amount: int, from: Vector2) -> void:
	if _safe > 0.0 or _mode != WALK or _pos.y < 0.0:
		return
	_hearts -= amount
	_clean = false
	_safe = 1.3
	_taxi = 0.0
	_drop_rope()
	_hauled = false
	_mood = 0.4
	_vel = Vector2(signf(_pos.x - from.x) * 130.0, -140.0)
	_freeze = 0.07
	jolt(5.0, 0.2)
	play("vur")
	_spark(_pos, RetroUI.ACCENT_RED, 12)
	if baki("hinc"):
		_sticks.append({"at": _pos, "vel": (from - _pos).normalized() * 160.0 + Vector2(0, -60), "left": 1.0, "kind": true})
	if _hearts <= 0:
		_faint("BAYILDIN: İPİN YARISI DÖKÜLDÜ")


## Yükün yarısı (en eski dişler) gider, peri seni acıyıp çıkarır.
func _faint(words: String) -> void:
	ouch(_to(_pos))
	shout(words, RetroUI.ACCENT_RED)
	_load = _load.slice(ceili(_load.size() * 0.5))
	_streak = 0
	_clean = false
	_stolen = false
	_tongue = {}
	_go_up(0.0)


# ---------------------------------------------------------------- dil

## Ağız uyandı: dil yüzeyden iner, açtığın tünelleri izler.
func _wake_tongue() -> void:
	var from := Vector2(SHAFT_X, -6.0)
	_tongue = {"at": from, "trail": [from] as Array[Vector2], "age": 0.0, "wait": 0.8, "numb": 0.0, "sting": 0.0, "way": PI * 0.5}
	_way.clear()
	_maze_left = 0.0
	shout("AĞIZ UYANDI: DİL GELİYOR", RetroUI.ACCENT_RED)
	note("dil")
	play("uyandi")
	jolt(6.0, 0.6)


## Sersemleyen dil az sonra alışır: aynı numarayla sonsuza kadar tutulmaz.
func _burn_tongue(seconds: float, way: Vector2) -> void:
	if _tongue.numb > 0.0 and seconds < 2.0:
		return
	_tongue.numb = seconds + 2.2
	_tongue.wait = maxf(_tongue.wait, seconds)
	_tongue.sting = 0.15
	if _mode != RIDE:
		_tongue.at += way * 8.0


func _find_way() -> void:
	if _maze.region.size != Vector2i(COLS, ROWS + 1):
		_maze.region = Rect2i(0, -1, COLS, ROWS + 1)
		_maze.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
		_maze.update()
	for i in _kind.size():
		var spot := Vector2i(i % COLS, i / COLS)
		var kind := _kind[i]
		_maze.set_point_solid(spot, kind == CORE or kind == STEEL and i / COLS > 0)
		if not kind in [CORE, STEEL]:
			_maze.set_point_weight_scale(spot, 9.0 if kind in [FILL, ROCK, CHEST] else (6.0 if _is_solid(i) else 1.0))
	var from := Vector2i(clampi(floori(_tongue.at.x / CELL), 0, COLS - 1), clampi(floori(_tongue.at.y / CELL), -1, ROWS - 2))
	var goal := Vector2i(clampi(floori(_pos.x / CELL), 0, COLS - 1), clampi(floori(_pos.y / CELL), -1, ROWS - 2))
	_maze.set_point_solid(from, false)
	_way.clear()
	for spot: Vector2i in _maze.get_id_path(from, goal, true).slice(1):
		_way.append(Vector2(spot.x + 0.5, spot.y + 0.5) * CELL)


func _step_tongue(delta: float) -> void:
	if _tongue.is_empty():
		return
	_tongue.sting = maxf(0.0, _tongue.sting - delta)
	_tongue.numb = maxf(0.0, _tongue.numb - delta)
	if _mode == RIDE:
		return
	if _pos.y < 0.0 and _mode == WALK:
		_tongue = {}
		return
	_tongue.age += delta
	if _tongue.wait > 0.0:
		_tongue.wait -= delta
		return
	_maze_left -= delta
	if _maze_left <= 0.0:
		_maze_left = 0.4
		_find_way()
	var goal := _pos
	if _tongue.at.distance_to(_pos) > 26.0 and not _way.is_empty():
		goal = _way[0]
		if _tongue.at.distance_to(goal) < 5.0:
			_way.remove_at(0)
	var inside := _cell(_tongue.at)
	var stuck := inside >= 0 and _is_solid(inside) and inside / COLS > 0
	var gap: Vector2 = goal - _tongue.at
	var speed := minf(70.0 + _tongue.age * 1.3, 125.0) * (0.3 if stuck else 1.0)
	# Uzaktayken yetişsin, yakında kaçılabilir olsun.
	if _tongue.at.distance_to(_pos) > 260.0:
		speed *= 3.0
	_tongue.at += gap.normalized() * minf(gap.length(), speed * delta)
	_lick(inside, stuck)
	if _mode != WALK:
		return
	if has_up("dil"):
		var trail: Array = _tongue.trail
		for n in range(0, trail.size() - 4):
			if trail[n].distance_to(_pos) < 14.0:
				_mode = RIDE
				_rope = {}
				_hauled = false
				_ride_left = 14.0 if combo("otobus") else 8.0
				shout("DİLİ SEN SÜRÜYORSUN: WASD", RetroUI.ACCENT_GREEN)
				play("ray_bin")
				return
	if _tongue.at.distance_to(_pos) < 17.0 and _safe <= 0.0:
		play("yala")
		_faint("YALANDIN: İPİN YARISI GİTTİ")


## Dilin geçtiği yer: diş cilalanır, dolgu ve et ezilir.
func _lick(inside: int, stuck: bool) -> void:
	if _tongue.trail[-1].distance_to(_tongue.at) > 7.0:
		_tongue.trail.append(_tongue.at)
	if inside < 0:
		return
	for way: Vector2i in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var i := inside + way.y * COLS + way.x
		if i > 0 and i < _ore.size() and _ore[i] > 0 and _big[i] < 3.0:
			_big[i] = 3.0
			_spark(_center(i), Color.WHITE, 8)
	if stuck and _tongue.at.distance_to(_center(inside)) < 7.0 and _kind[inside] != NERVE and not _in_shaft(_center(inside)):
		_break(inside, "dil")


func _step_ride(delta: float) -> void:
	_ride_left -= delta
	if not _tongue.is_empty():
		if pad.move.length() > 0.2:
			_tongue.way = rotate_toward(_tongue.way, pad.move.angle(), 7.0 * delta)
		_tongue.at = (_tongue.at + Vector2.from_angle(_tongue.way) * 165.0 * delta).clamp(Vector2(14, CELL + 14.0), Vector2(WIDE - 14.0, BAND * 5 * CELL - 14.0))
		if _tongue.trail[-1].distance_to(_tongue.at) > 7.0:
			_tongue.trail.append(_tongue.at)
		for spot: Vector2 in [Vector2.ZERO, Vector2(12, 0), Vector2(-12, 0), Vector2(0, 12), Vector2(0, -12)]:
			var i := _cell(_tongue.at + spot)
			if i < 0 or not _is_solid(i) or _kind[i] in [STEEL, CORE]:
				continue
			if _ore[i] > 0 and _ore[i] <= JOKER:
				_thread({"ore": _ore[i], "worth": ORE_WORTH[_ore[i]] * _big[i] * (2.0 if combo("otobus") else 1.0), "count": 1, "free": true})
			_kind[i] = EMPTY
			_ore[i] = 0
			_big[i] = 1.0
			_unsettle(i)
			_spark(_center(i), BAND_TINT[_band_of(i / COLS)], 3)
		_pos = _tongue.at
		_note_depth()
	_fall_from = _pos.y
	if _ride_left <= 0.0 or _tongue.is_empty() or pad.hop:
		_mode = WALK
		_tongue = {}
		_sleep = maxf(_sleep, 25.0)
		_safe = 1.2
		_vel = Vector2(0, -160)
		# İndiğin yer kapalıysa aç.
		for x: float in [-HX, HX]:
			for y: float in [-HY, HY - 1.0]:
				var i := _cell(_pos + Vector2(x, y))
				if i >= 0 and _is_solid(i) and _kind[i] != STEEL:
					_kind[i] = EMPTY
					_ore[i] = 0


# ---------------------------------------------------------------- yaratıklar

func _smack(foe: Dictionary, power: float, way: Vector2) -> void:
	if foe.kind in ["kaya", "gulle", "mal"] or not foe in _foes:
		return
	if foe.kind == "balon":
		if foe.state == 0:
			foe.state = 1
			foe.wait = 0.35
			foe.vel += way * 150.0
		return
	foe.hp -= power
	foe.sting = 0.15
	foe.vel += way * 110.0
	if foe.kind == "peri" and foe.state == 0:
		_enrage(foe.at)
	_spark(foe.at, Color.WHITE, 5)
	if foe.hp <= 0.0:
		_kill(foe)


func _kill(foe: Dictionary) -> void:
	_foes.erase(foe)
	var row := maxi(0, floori(foe.at.y / CELL))
	play("ol")
	_spark(foe.at, Color("ff7a9a"), 14)
	_freeze = 0.04
	score(foe.kind)
	match str(foe.kind):
		"mikrop":
			note("mikrop", _to(foe.at))
			_spill(foe.at, _pick_ore(row), 1.2, "av")
		"kurt":
			note("kurt", _to(foe.at))
			if foe.has("bead"):
				var item := _drop(foe.at, foe.bead.ore, float(foe.bead.worth) * 1.5, Vector2(0, -100), foe.bead.free)
				item.count = foe.bead.count
				_word(foe.at, "GERİ ALDIN x1.5", RetroUI.ACCENT_GREEN)
			else:
				_spill(foe.at, _pick_tooth(row), 1.5, "av")
		"peri":
			note("peri", _to(foe.at))
			var tooth := _pick_tooth(mini(row + BAND, BAND * 5 - 1))
			for n in 3:
				_spill(foe.at, tooth, 1.5, "av")
			_spill(foe.at, GOLD, 1.0, "av")
			_drop(foe.at, [HEART, CANS, NIGHT_TAPE][randi() % 3], 0.0, Vector2(0, -100))


func _step_foes(delta: float) -> void:
	for foe: Dictionary in _foes.duplicate():
		var gap: Vector2 = _pos - foe.at
		if absf(gap.y) > 300.0 or foe.kind == "mal":
			continue
		foe.age += delta
		foe.wait -= delta
		foe.sting = maxf(0.0, foe.sting - delta)
		foe.stun = maxf(0.0, float(foe.stun) - delta)
		var bite := false
		match str(foe.kind):
			"mikrop":
				if foe.stun > 0.0:
					_slide(foe, Vector2(7, 8), delta)
				else:
					foe.vel.y = minf(foe.vel.y + 620.0 * delta, 300.0)
					foe.vel.x = move_toward(foe.vel.x, foe.face * (34.0 if not _is("kriz") else 78.0), 300.0 * delta)
					var hit := _slide(foe, Vector2(8, 9), delta)
					if hit.x != 0 or hit.y > 0 and not _solid(foe.at + Vector2(foe.face * 11.0, 14.0)):
						foe.face = -foe.face
						foe.vel.x = 0.0
				bite = absf(gap.x) < 13.0 and absf(gap.y) < 16.0
			"kurt":
				bite = _step_grub(foe, gap, delta)
			"balon":
				_step_bubble(foe, gap, delta)
			"peri":
				bite = _step_fairy(foe, gap, delta)
			"gulle":
				if foe.state == 1:
					bite = _step_ball(foe, gap, delta)
			"kaya":
				_step_rock(foe, gap, delta)
		if has_up("isiran") and foe.kind in ["mikrop", "kurt"] and foe.sting <= 0.0:
			for rank in _load.size():
				if _bead(rank).distance_to(foe.at) < 13.0:
					_smack(foe, _drill() * (1.0 + 0.4 * _load[_load.size() - 1 - rank].ore), Vector2.UP * 0.5)
					play("tokat", 1.4)
					break
		if not bite or _mode != WALK or not foe in _foes:
			continue
		# Tepesine basınca ezersin.
		if _vel.y > 50.0 and gap.y < -7.0 and foe.kind != "gulle":
			_vel.y = -210.0
			_air = 1
			_smack(foe, _drill() * 2.0, Vector2.DOWN)
		else:
			_hurt(1, foe.at)


## Diş kurdu etin içinden yüzer, ipin en arkasındaki dişe gelir, koparıp kaçar.
func _step_grub(foe: Dictionary, gap: Vector2, delta: float) -> bool:
	var goal := Vector2.INF
	var rank := _load.size() - 1
	if foe.state == 1:
		goal = foe.at - gap.normalized() * 60.0
		if foe.wait <= 0.0:
			_word(foe.at, "YUTTU", RetroUI.TEXT_DIM)
			foe.erase("bead")
			foe.state = 0
			foe.wait = 5.0
	elif gap.length() < 190.0 and foe.wait <= 0.0:
		goal = _bead(rank) if rank >= 0 else _pos
	if goal != Vector2.INF and foe.stun <= 0.0:
		var speed := (46.0 + 6.0 * _band_of(_row_now())) * (1.6 if _is("kriz") else 1.0) * (1.25 if foe.state == 1 else 1.0)
		foe.vel = foe.vel.lerp((goal - foe.at).normalized() * speed, 1.0 - exp(-delta * 5.0))
	elif foe.stun <= 0.0:
		foe.vel = foe.vel.lerp(Vector2.from_angle(foe.age * 0.7) * 14.0, 1.0 - exp(-delta * 3.0))
	var to: Vector2 = foe.at + foe.vel * delta
	var i := _cell(to)
	if i < 0 or _kind[i] in [STEEL, CORE, ROCK, NERVE] or to.y < 14.0:
		foe.vel = -foe.vel * 0.6
	else:
		foe.at = to
	if foe.state == 0 and foe.stun <= 0.0 and foe.wait <= 0.0 and _mode == WALK and _pos.y > 0.0:
		for n in _load.size():
			if _bead(_load.size() - 1 - n).distance_to(foe.at) < 11.0:
				_cut(n, foe)
				return false
		return rank < 0 and gap.length() < 13.0
	return false


## Kola balonu: yavaşça sana süzülür, değince ya da vurulunca patlar. Kancalayıp savurabilirsin.
func _step_bubble(foe: Dictionary, gap: Vector2, delta: float) -> void:
	if foe.state == 0:
		var pull := gap.normalized() * 17.0 if gap.length() < 150.0 else Vector2.ZERO
		if foe.stun <= 0.0:
			foe.vel = foe.vel.lerp(pull + Vector2(0, sin(foe.age * 2.0) * 10.0), 1.0 - exp(-delta * 2.0))
		_slide(foe, Vector2(8, 8), delta)
		if gap.length() < 15.0 and foe.stun <= 0.0:
			foe.state = 1
			foe.wait = 0.4
		return
	foe.vel *= exp(-delta * 1.5)
	_slide(foe, Vector2(8, 8), delta)
	if foe.wait <= 0.0:
		_foes.erase(foe)
		note("balon", _to(foe.at))
		_boom(foe.at, 50.0)


func _step_fairy(foe: Dictionary, gap: Vector2, delta: float) -> bool:
	if foe.state == 0:
		if not foe.has("home"):
			foe.home = foe.at
		return false
	foe.face = signf(gap.x) if gap.x != 0.0 else 1.0
	var goal := gap.normalized() * (72.0 if gap.length() > 70.0 else 30.0) + Vector2(0, sin(foe.age * 5.0) * 30.0)
	foe.vel = foe.vel.lerp(goal, 1.0 - exp(-delta * 3.0))
	foe.at += foe.vel * delta
	if foe.wait <= 0.0 and gap.length() < 230.0:
		foe.wait = 1.25
		_shots.append({"at": foe.at, "vel": gap.normalized() * 170.0, "left": 2.0, "mine": false, "coin": true})
		play("firlat", 1.4)
	return gap.length() < 15.0


func _step_rock(foe: Dictionary, gap: Vector2, delta: float) -> void:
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
		_spark(foe.at + Vector2(0, 10), Color("cbb27a"), 6)
		if i >= 0 and not _over_player(i) and not _in_shaft(_center(i)) and not _is_solid(i):
			_kind[i] = ROCK
			_ore[i] = 0
			_harden(i)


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
		_spark(foe.at, Color("ff8fd0"), 20)
		play("patla", 1.5)
		for n in 3:
			_spill(foe.at, ROTTEN, 1.0, "top")
	return gap.length() < 19.0


func _step_shots(delta: float) -> void:
	# Kürdan atarlar: aynı sırada görünce ateş eder.
	var top := clampi(_row_now() - 7, 0, ROWS - 1)
	for i in range(top * COLS, mini(top + 14, ROWS) * COLS):
		if _kind[i] != TRAP:
			continue
		_cool[i] = _cool.get(i, 0.4) - delta
		if _cool[i] > 0.0 or _mode != WALK:
			continue
		var at := _center(i)
		if absf(_pos.y - at.y) < 13.0 and absf(_pos.x - at.x) < 210.0:
			var way := signf(_pos.x - at.x)
			if _clear(at + Vector2(way * 15.0, 0), Vector2(_pos.x, at.y)):
				_cool[i] = 1.7
				_shots.append({"at": at + Vector2(way * 15.0, 0), "vel": Vector2(way * 215.0, 0), "left": 1.6, "mine": false, "coin": false})
				play("firlat")
	for n in range(_shots.size() - 1, -1, -1):
		var shot := _shots[n]
		if shot.has("bead"):
			shot.vel.y += 420.0 * delta
		shot.at += shot.vel * delta
		shot.left -= delta
		var dead: bool = shot.left <= 0.0 or _solid(shot.at)
		if shot.mine:
			for foe: Dictionary in _foes.duplicate():
				if foe.kind != "mal" and foe.at.distance_to(shot.at) < 13.0:
					_smack(foe, 5.0 + _drill() * (1.5 + (0.8 * shot.bead.ore if shot.has("bead") else 0.0)), shot.vel.normalized())
					dead = true
			if not _tongue.is_empty() and _tongue.at.distance_to(shot.at) < 18.0:
				_burn_tongue(1.6, shot.vel.normalized())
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
			_shots.remove_at(n)
			_land_shot(shot)


func _land_shot(shot: Dictionary) -> void:
	if not shot.has("bead"):
		_spark(shot.at, RetroUI.PANEL_BEIGE, 4)
		return
	var bead: Dictionary = shot.bead
	var back: Vector2 = shot.at - shot.vel.normalized() * 10.0
	if bead.ore == ROTTEN or has_up("gazli"):
		var wide: float = 44.0 + 5.0 * (bead.ore if bead.ore <= KING else 0)
		_boom(back, wide)
		if combo("matruska"):
			_later.append({"left": 0.35, "at": back, "wide": wide + 22.0})
		return
	play("kon", 1.6)
	var item := _drop(back, bead.ore, bead.worth, Vector2(-shot.vel.x * 0.15, -60), bead.free)
	item.count = bead.count
	item.age = -0.6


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
			# Baki'nin attığı kola sana dokunmaz, yoksa kendi kendini besler.
			_boom(stick.at, 52.0, not stick.get("kind", false))


# ---------------------------------------------------------------- sendika

func _step_crew(delta: float) -> void:
	if _pos.y < 0.0 or _mode == CARRY or not has_up("sendika"):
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
			_sleep = minf(_sleep + 1.5, _sleep_max() * 1.5)


# ---------------------------------------------------------------- olaylar

func _step_event(delta: float) -> void:
	if _event.is_empty():
		if _pos.y > CELL * 4.0 and _mode == WALK and _tongue.is_empty() and _lesson >= 5:
			_next_event -= delta
			if _next_event <= 0.0:
				_start_event()
		return
	_event.left -= delta
	_event_beat -= delta
	if _event_beat <= 0.0:
		_event_beat = 0.35
		if _is("titreme"):
			var spot := Vector2i(randi() % COLS, clampi(_row_now() + randi_range(-6, 6), 1, BAND * 5 - 1))
			var i := spot.y * COLS + spot.x
			jolt(2.0, 0.3)
			for n in COLS:
				var k := spot.y * COLS + n
				if _kind[k] == ROCK and randf() < 0.5:
					_shaky[k] = 0.4
			if _kind[i] == DIRT and _ore[i] == 0:
				_ore[i] = _pick_ore(spot.y)
	if _event.left <= 0.0 or _pos.y < 0.0:
		for i in _vein:
			if _ore[i] == GOLD:
				_ore[i] = 0
		_vein.clear()
		_event = {}
		_next_event = randf_range(28.0, 42.0)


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
				if _vein.size() < 6 and spot.x >= 0 and spot.x < COLS and spot.y > 0 and spot.y < BAND * 5:
					var i := spot.y * COLS + spot.x
					if _kind[i] == DIRT and _ore[i] == 0:
						_ore[i] = GOLD
						_vein.append(i)
						_spark(_center(i), RetroUI.ACCENT_AMBER, 6)
		"goc":
			var added := 0
			for n in 80:
				var at := _pos + Vector2(randf_range(-200, 200), randf_range(-140, 140))
				if added < 5 and at.y > 0.0 and not _blocked(at, Vector2(8, 8)) and at.distance_to(_pos) > 60.0:
					_foe("balon", at, 1.0)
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
			done = _picked >= 2
		2:
			done = _fused > 0
		3:
			done = _hooked >= 2 or _trips > 0
		4:
			done = _trips > 0
	if done:
		_lesson += 1
		play("basamak", 1.3)
		if _lesson == 5 and not "maden_ders2" in game.progress.seen:
			game.progress.seen.append("maden_ders2")


# ---------------------------------------------------------------- robot

func bot(delta: float) -> void:
	pad.move = Vector2.ZERO
	pad.fire = false
	pad.jump = true
	pad.grip = false
	if _mode == RIDE:
		pad.move = Vector2(sin(clock), 0.4)
		return
	if _mode == CARRY or _taxi > 0.0:
		return
	_bot_home = _pos.y > 0.0 and (_bot_home or _weight() >= _cap() or _hearts <= 1 or _sleep < 8.0)
	if _mode == LIFT:
		if _bot_home or not _load.is_empty() and _sleep < 14.0:
			pad.move.y = -1.0
			return
		var goal := (_bot_stop * BAND + 2) * CELL - HY if _bot_stop > 0 else 5.0 * CELL - HY
		if absf(_pos.y - goal) > 5.0:
			pad.move.y = signf(goal - _pos.y)
		else:
			if _bot_left != 0.5:
				var way := _bot_path()
				_bot_side = way.x if way.x != 0.0 else _bot_side
			_bot_left = 0.5
			_bot_way = Vector2(_bot_side, 0)
			pad.move.x = _bot_side
		return
	if _pos.y < 0.0:
		# Kazmasının yettiği duraklardan birini seçer.
		_bot_side = -1.0 if randf() < 0.5 else 1.0
		_bot_stop = randi_range(0, _opened)
		while _bot_stop > 0 and _bot_hard(_bot_stop * BAND) > 5.0:
			_bot_stop -= 1
		var side := SHAFT_X - _pos.x
		if absf(side) > 8.0:
			pad.move.x = signf(side)
		elif _belt.is_empty():
			pad.move.y = 1.0
		return
	# Başladığı asılmayı bitirir.
	if _bot_pull > 0.0 and not _rope.is_empty() and _rope.state in ["fly", "pull"]:
		_bot_pull -= delta
		pad.grip = true
		return
	_bot_pull = 0.0
	for foe in _foes:
		if foe.kind in ["mikrop", "kurt", "peri"] and (foe.kind != "peri" or foe.state == 1) and foe.at.distance_to(_pos) < 34.0:
			pad.aim = _to(foe.at)
			pad.fire = true
			return
	# On iki saniye iş çıkmazsa yukarı döner, öbür yandan iner.
	_bot_bored += delta
	if _picked != _bot_count or _wisdom != _bot_tug:
		_bot_count = _picked
		_bot_tug = _wisdom
		_bot_bored = 0.0
	if _bot_bored > 12.0:
		_bot_bored = 0.0
		_bot_home = true
	# Takılırsa bir süre rastgele yana kazar.
	_bot_still = _bot_still + delta if _pos.distance_to(_bot_at) < 10.0 else 0.0
	if _bot_still == 0.0:
		_bot_at = _pos
	_bot_left -= delta
	if _bot_still > 4.0:
		_bot_still = 0.0
		_bot_left = 1.5
		_bot_way = [Vector2.LEFT, Vector2.RIGHT][randi() % 2]
	if _bot_left > 0.5:
		pad.hop = _grounded and randf() < 0.05
	if _bot_left <= 0.0:
		_bot_left = 0.25
		_bot_way = _bot_path()
	if _bot_home or _bot_way == Vector2.ZERO:
		_bot_home = true
		pad.digit = 3
		if _angry:
			# Peri küsse: istasyonun demir tabanının yanından tırman, sonra ortaya gel.
			var base := _shaft_end()
			var goal := SHAFT_X + (_bot_side * CELL * 4.0 if _row_now() >= base else 0.0)
			if absf(_pos.x - goal) > 6.0 and _bot_left <= 0.3:
				_bot_dig(Vector2(signf(goal - _pos.x), 0))
			else:
				_bot_dig(Vector2.UP)
				pad.alt = _rope.is_empty()
				pad.grip = true
		return
	if _rope.is_empty():
		for i in _lit:
			var at := _center(i)
			var gap := at.distance_to(_pos)
			if _kind[i] == ROOT and gap < _rope_len() - 6.0 and gap > 14.0 and _clear(_pos, at - (at - _pos).normalized() * 17.0):
				_bot_hook(at, 4.0)
				return
		var tooth := Vector2(SHAFT_X, (ROWS - 3.5) * CELL)
		if _pos.distance_to(tooth) < _rope_len() and _clear(_pos, tooth - (tooth - _pos).normalized() * 30.0):
			_bot_hook(tooth, 5.0)
			return
	_bot_dig(_bot_way)


func _bot_hook(at: Vector2, time: float) -> void:
	pad.aim = _to(at)
	pad.alt = true
	pad.grip = true
	_bot_pull = time


func _bot_hard(row: int) -> float:
	return BAND_HARD[_band_of(row)] * (1.0 + 0.3 * (_mouth - 1)) / _drill()


## Aşağı ve yana giden en ucuz yolu bulur: önce ışıktaki dişler, yoksa daha derini. İlk adımın yönünü verir.
func _bot_path() -> Vector2:
	var top := clampi(_row_now(), 0, ROWS - 1)
	var from := clampi(floori(_pos.x / CELL), 0, COLS - 1)
	var need := _wants()
	var above: Array[float] = []
	above.resize(COLS)
	above.fill(INF)
	above[from] = 0.0
	# Her hücrenin ilk adımı: 0 aşağı, -1 sol, 1 sağ.
	var first_above: Array[int] = []
	first_above.resize(COLS)
	first_above.fill(0)
	var best := INF
	var way := 9
	var deep_best := INF
	var deep_way := 9
	for row in range(top, mini(top + 9, ROWS - 1)):
		if _bot_hard(row) > 6.0:
			break
		var cost: Array[float] = []
		var first: Array[int] = []
		for col in COLS:
			var price := 0.0 if row == top and col == from else _bot_price(row, col)
			cost.append(above[col] + price)
			first.append(first_above[col])
		for turn in 2:
			for n in range(1, COLS):
				var col := n if turn == 0 else COLS - 1 - n
				var back := col - 1 if turn == 0 else col + 1
				var price := cost[back] + _bot_price(row, col) + 0.4
				if price < cost[col]:
					cost[col] = price
					first[col] = (1 if turn == 0 else -1) if row == top and back == from else first[back]
		for col in COLS:
			var i := row * COLS + col
			if cost[col] == INF:
				continue
			if _ore[i] > 0 and _ore[i] != ROTTEN and _kind[i] == DIRT:
				var price := cost[col] - (3.0 if _ore[i] == need else 0.0)
				if price < best:
					best = price
					way = first[col]
			# Diş yoksa derine; istasyona yaklaşırken ortaya.
			var stop := (_opened + 1) * BAND
			var pull := absf(col - MIDCOL) * 0.5 if _opened < 4 and absi(row - stop) < 4 or row > BAND * 5 - 3 else 0.0
			var price := cost[col] + pull - (row - top) * 6.0
			if row > top and price < deep_best:
				deep_best = price
				deep_way = first[col]
		above = cost
		first_above = first
	if best == INF:
		way = deep_way
	if way == 9:
		return Vector2.ZERO
	return Vector2.DOWN if way == 0 else Vector2(way, 0)


func _bot_price(row: int, col: int) -> float:
	var i := row * COLS + col
	if col == MIDCOL and row < _shaft_end():
		return INF
	match _kind[i]:
		STEEL, SPIKE, ACID, NERVE, CORE, TRAP, COLA:
			return INF
		EMPTY:
			for n in range(1, 9):
				var under := i + n * COLS
				if under >= _kind.size() or _is_solid(under):
					return 0.6
				if _kind[under] in [ACID, SPIKE]:
					return INF
			return 0.8
	return 1.0 + _hardness(i) / _drill() * 0.25


func trace() -> String:
	return "sütun %d satır %d kip %d can %d uyku %d ip %d durak %d sefer %d kaynak %d hasta %d kazma %.1f dil %s" % [int(_pos.x / CELL), floori(_pos.y / CELL), _mode, _hearts, int(_sleep), _weight(), _opened, _trips, _fused, int(game.progress.dex.get("maden:hasta", 0)), _drill(), "" if _tongue.is_empty() else "%s %.1f" % [_tongue.at / CELL, _tongue.wait]]


func _bot_dig(way: Vector2) -> void:
	var front := _cell(_pos + way * 21.0)
	if way.y > 0.0:
		pad.move.x = clampf(((floorf(_pos.x / CELL) + 0.5) * CELL - _pos.x) * 0.3, -1.0, 1.0)
	elif way.y == 0.0:
		pad.move.x = way.x
	pad.aim = _to(_pos + way * 30.0)
	pad.fire = front >= 0 and _is_solid(front) and _kind[front] != NERVE
