class_name W3Audio
extends Node
## World 3'ün sesleri. Ortak sesler AudioManager'dan, yenileri tools/build_sfx3.py üretiminden (assets/audio/sfx/w3_*.wav) gelir.

const ROOT := "res://assets/audio/sfx/w3_%s.wav"
const DB: Dictionary[String, float] = {
	"kes_0": -19.0, "kes_1": -19.0, "kes_2": -18.0, "et_0": -14.0, "et_1": -14.0, "et_2": -14.0, "ol": -13.0, "zipla": -18.0, "kon": -16.0, "adim": -20.0, "basamak": -10.0, "kapi": -6.0,
	"tirnak": -13.0, "tavan_cek": -21.0, "avuc": -12.0, "birak": -9.0, "cit": -8.0, "firca_yukari": -17.0, "firca_asagi": -17.0, "cetvel": -12.0, "silgi": -11.0, "islak_boya": -9.0, "cirt": -11.0,
	"el_yuru": -21.0, "el_vur": -14.0, "el_ol": -12.0, "portre_homur": -15.0, "portre_ol": -11.0, "taslak_vur": -15.0, "taslak_ol": -13.0, "silgi_vur": -14.0, "silgi_ol": -12.0,
	"kedi_miyav": -13.0, "kedi_ol": -9.0, "para_galeri": -24.0, "para_tuval": -24.0, "basyapit_giris": -6.0, "basyapit_firca": -8.0, "basyapit_ofke": -5.0, "basyapit_darbe": -13.0, "basyapit_olum": -5.0,
	"kopya": -8.0, "yapis": -6.0, "sok": -9.0, "karisim": -5.0, "para": -25.0, "al": -11.0, "top": -9.0, "hayalet": -14.0, "bulas": -13.0, "sis": -14.0, "patla": -7.0,
	"me": -20.0, "mo": -16.0, "pencere": -15.0, "carpi": -9.0, "balik": -16.0, "yarasa": -14.0, "zipac": -11.0, "hav": -12.0, "sihir": -8.0, "ileri": -9.0, "yuzde": -8.0, "ofke": -5.0,
	"kay": -20.0, "vur": -8.0, "buldok_0": -13.0, "buldok_1": -13.0, "buldok_2": -13.0, "disket_0": -14.0, "disket_1": -14.0, "disket_2": -14.0, "dene_0": -10.0, "dene_1": -11.0, "dene_2": -11.0, "kokla": -13.0, "kilit": -6.0, "siper": -7.0, "ret": -13.0, "atil": -12.0,
	"para_bant": -24.0, "para_cakisma": -24.0, "paket_dogdu": -22.0, "zincir": -9.0, "zincir_kop": -9.0, "ertele": -13.0, "buyuk_surum": -6.0, "beta_ters": -11.0,
	"tokat": -17.0, "nakavt": -9.0, "duduk": -11.0, "kafes": -13.0, "dovus_ol": -13.0,
	"ray_bin": -11.0, "ray_kay": -21.0, "ray_yuz": -9.0, "dll_al": -11.0, "dll_takas": -13.0, "roket": -8.0, "dll_zipla": -10.0, "don": -8.0, "don_biter": -13.0,
	"matkap": -21.0, "kesildi": -9.0, "pit": -16.0, "buyuk": -9.0, "kalp": -10.0, "hapsu": -5.0, "kirildi": -12.0, "tas": -17.0, "uyandi": -7.0, "firlat": -14.0, "asansor": -11.0, "gulle": -9.0, "sandik": -10.0,
	"dilim": -7.0, "yavas": -13.0, "makas": -16.0, "bant": -9.0, "cokus": -7.0, "robot": -9.0,
	"boss_ses": -20.0, "boss_ses_deli": -22.0, "boss_laf": -15.0, "boss_glitch": -17.0, "boss_atil": -11.0, "boss_ciglik": -6.0, "boss_mavi": -9.0,
	"gol_dalis": -11.0, "gol_yut": -7.0, "gol_buyu": -12.0, "gol_ham": -15.0, "gol_gurk": -6.0, "gol_hat": -15.0, "gol_koptu": -7.0, "gol_cek": -10.0, "gol_firla": -8.0, "gol_ac": -11.0, "gol_son": -13.0, "gol_buyuk": -9.0,
	"gol_hop": -14.0, "gol_isin": -15.0, "gol_yuz": -21.0, "gol_marti": -13.0, "gol_olay": -11.0, "gol_dev": -6.0, "gol_takildi": -11.0, "gol_tipa": -6.0,
	"w4_terlik": -16.0, "w4_bot": -13.0, "w4_topuklu": -16.0, "w4_paten": -17.0, "w4_cizme": -15.0, "w4_palet": -14.0, "w4_isikli": -17.0, "w4_takunya": -13.0, "w4_ciplak": -20.0,
	"w4_tut": -14.0, "w4_dolu": -12.0, "w4_bas": -7.0, "w4_fitil": -17.0, "w4_iz": -10.0, "w4_kapak": -14.0, "w4_calindi": -10.0, "w4_sis": -9.0, "w4_hatira": -8.0, "w4_soltek": -17.0, "w4_bulus": -11.0,
	"w4_bagir": -10.0, "w4_iade": -6.0, "w4_buyu": -9.0, "w4_yut": -8.0, "w4_dustu": -15.0, "w4_giy": -11.0, "w4_ani": -6.0, "w4_catla": -12.0, "w4_kir": -6.0, "w4_siyir": -8.0, "w4_supur": -8.0, "w4_hami": -10.0,
	"w5_cek": -12.0, "w5_adim": -19.0, "w5_it": -11.0, "w5_dus": -12.0, "w5_sil": -13.0, "w5_kopar": -9.0, "w5_ada": -5.0, "w5_kur": -15.0, "w5_ez": -10.0, "w5_biter": -20.0, "w5_kay": -17.0,
	"w5_pil": -13.0, "w5_kup": -11.0, "w5_adak": -10.0, "w5_kaynas": -8.0, "w5_catlak": -15.0, "w5_boz": -9.0, "w5_hal": -7.0, "w5_geri": -13.0, "w5_sofra": -9.0,
	"odak": -17.0, "cakis_uyari": -14.0, "kaydir": -13.0, "gorev": -15.0,
}
## Büyük sürüm sesi sürerken (ms) susan sesler.
const MAJOR_TIME := 710
const HUSHED: Array[String] = ["zincir", "para_bant"]

var quiet := false
var _pool: Array[AudioStreamPlayer] = []
var _streams: Dictionary[String, AudioStream] = {}
var _last: Dictionary[String, int] = {}
var _next := 0
var _coins := 0


func _ready() -> void:
	for i in 10:
		var player := AudioStreamPlayer.new()
		player.bus = &"SFX" if AudioServer.get_bus_index(&"SFX") >= 0 else &"Master"
		add_child(player)
		_pool.append(player)


## gap: aynı sesin iki çalışı arasındaki en kısa süre (ms).
func play(cue: String, pitch := 1.0, gap := 45, db := 0.0) -> void:
	if quiet:
		return
	var now := Time.get_ticks_msec()
	if now - _last.get(cue, -10000) < gap or (cue in HUSHED and now - _last.get("buyuk_surum", -10000) < MAJOR_TIME):
		return
	_last[cue] = now
	if not _streams.has(cue):
		var path := ROOT % cue
		_streams[cue] = load(path) if ResourceLoader.exists(path) else null
	if _streams[cue] == null:
		return
	var player := _pool[_next]
	_next = (_next + 1) % _pool.size()
	player.stream = _streams[cue]
	player.volume_db = DB.get(cue, -12.0) + db
	player.pitch_scale = pitch
	player.play()


## Aynı sesin üç çeşidinden biri.
func vary(cue: String, pitch := 1.0) -> void:
	play("%s_%d" % [cue, randi() % 3], pitch * randf_range(0.94, 1.07), 30)


## Arka arkaya gelen paralar tizleşir.
## Odanın kendi para sesi varsa onu çalar.
func coin(room := "") -> void:
	var now := Time.get_ticks_msec()
	var cue := "para_" + room if DB.has("para_" + room) else "para"
	_coins = _coins + 1 if now - _last.get(cue, -10000) < 260 else 0
	play(cue, 1.0 + minf(_coins, 10) * 0.03, 34)