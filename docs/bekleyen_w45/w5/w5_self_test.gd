extends Node
## WORLD 5 v2 bağımsız doğrulama ve robot denge testi.
## Çalıştırma (PowerShell, APPDATA mutlaka sloppy_sim içermeli):
##   $env:APPDATA = "$env:TEMP\sloppy_sim_w5_dev"
##   $env:LOCALAPPDATA = "$env:TEMP\sloppy_sim_w5_dev"
##   Godot --headless --path . res://docs/bekleyen_w45/w5/w5_self_test.tscn

const OdaV2 := preload("res://docs/bekleyen_w45/w5/w5_oda_v2.gd")
const GameV2 := preload("res://docs/bekleyen_w45/w5/w5_game_v2.gd")

var _passed := 0
var _failed := 0


func _ready() -> void:
	call_deferred("_run")


func _check(ok: bool, title: String) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		print("  KALDI: ", title)


func _run() -> void:
	if not OS.get_environment("APPDATA").contains("sloppy_sim"):
		push_error("Bu test yalnız sloppy_sim içeren APPDATA ile çalışır.")
		get_tree().quit(1)
		return
	seed(42)
	_test_rules()
	await _test_ui()
	_test_bot(40)
	print("SONUÇ: %d geçti, %d kaldı" % [_passed, _failed])
	get_tree().quit(int(_failed > 0))


func _setup_grid(oda: RefCounted, shape: Array, me_at: Vector2i) -> void:
	oda.cells.clear()
	oda.tile_kinds.clear()
	oda.back.clear()
	oda.foes.clear()
	oda.cube.clear()
	oda.state = "oda"
	oda.here = 0
	oda._wiped = false
	oda._jump_buff = false
	oda._shield_turns = 0
	for at: Vector2i in shape:
		oda.cells[at] = true
	oda.me = me_at


func _add_foe(oda: RefCounted, kind: String, at: Vector2i) -> Dictionary:
	var made := {
		"id": 900 + oda.foes.size(),
		"kind": kind,
		"at": at,
		"hp": int(OdaV2.FOES[kind].hp),
		"max": int(OdaV2.FOES[kind].hp),
		"aim": [] as Array[Vector2i],
		"wait": 0,
		"boss": OdaV2.FOES[kind].has("boss"),
	}
	oda.foes.append(made)
	return made


func _test_rules() -> void:
	var oda := OdaV2.new()
	oda.on_disk = false
	_check(OdaV2.HUNGER == 18, "HUNGER == 18 korunuyor")

	# 1) Temel geriye uyumluluk
	oda.start()
	_check(oda.cells.size() == OdaV2.START and oda._distances(oda.me).size() == OdaV2.START, "oda tek parça ve 28 kare")
	_check(not oda.tile_kinds.is_empty(), "odada özel zemin kareleri doğar")

	# 2) Boşluğa itme ve önizleme (preview_action)
	var line: Array = range(8).map(func(i: int) -> Vector2i: return Vector2i(i, 0))
	_setup_grid(oda, line, Vector2i(6, 0))
	_add_foe(oda, "sisko", Vector2i(7, 0))
	_add_foe(oda, "tik", Vector2i(0, 0))
	var pv: Dictionary = oda.preview_action(Vector2i.RIGHT)
	_check(pv.kind == "punch" and pv.fall == true, "preview_action boşluğa düşmeyi öngörür")
	oda.act(Vector2i.RIGHT)
	_check(oda.foes.size() == 1 and oda.falls >= 1, "kenardaki düşman itilince düşer")

	# 3) BOĞAZ KESME (Tectonic Cleave) + preview_wipe
	# Sol ana ada: 3x3 = 9 kare, köprü: (3,1), sağ küçük ada: (4,1), (5,1), (4,2) = 3 kare
	var bridge_shape: Array = []
	for x in range(0, 3):
		for y in range(0, 3):
			bridge_shape.append(Vector2i(x, y))
	bridge_shape.append(Vector2i(3, 1))
	bridge_shape.append(Vector2i(4, 1))
	bridge_shape.append(Vector2i(5, 1))
	bridge_shape.append(Vector2i(4, 2))
	_setup_grid(oda, bridge_shape, Vector2i(2, 1))
	_add_foe(oda, "sisko", Vector2i(4, 1))
	_add_foe(oda, "tik", Vector2i(5, 1))
	_add_foe(oda, "tik", Vector2i(0, 0))
	oda.charge = 2
	var pw: Dictionary = oda.preview_wipe(Vector2i(3, 1))
	_check(pw.ok and pw.cleave.size() == 3 and pw.falls.size() == 2, "preview_wipe kopacak adayı ve düşecekleri öngörür")
	var cleaves_before: int = oda.cleaves
	_check(oda.wipe(Vector2i(3, 1)), "köprü SİL ile kesilir")
	_check(oda.cleaves == cleaves_before + 1, "boğaz kesme sayacı artar")
	_check(oda.foes.size() == 1 and not oda.cells.has(Vector2i(4, 1)) and not oda.cells.has(Vector2i(5, 1)), "kopan adadaki düşmanlar ve kareler çöker")

	# Boss kopan adada: tutunur ve 5 hasar yer
	_setup_grid(oda, bridge_shape, Vector2i(2, 1))
	var boss := _add_foe(oda, "defrag", Vector2i(4, 1))
	oda.charge = 2
	oda.wipe(Vector2i(3, 1))
	_check(boss.hp == 4 and oda.cells.has(boss.at), "kopan adadaki Boss tutunur ve 5 hasar yer")

	# Küçük adadayken köprüyü kesmek büyük adayı çökertmez
	_setup_grid(oda, bridge_shape, Vector2i(4, 1))
	_add_foe(oda, "tik", Vector2i(0, 0))
	oda.charge = 2
	oda.wipe(Vector2i(3, 1))
	_check(oda.cells.has(Vector2i(0, 0)) and oda.cells.size() >= 11, "oyuncu küçük adadaysa büyük ana ada çökmez")

	# 4) Özel Zemin Kareleri: yay, catlak, geri, sarj
	# yay: düşmanı üstüne itince 1 kare daha uçup boşluğa düşer
	_setup_grid(oda, [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(0, 1)], Vector2i(0, 0))
	oda.tile_kinds[Vector2i(2, 0)] = "yay"
	_add_foe(oda, "sisko", Vector2i(1, 0))
	_add_foe(oda, "tik", Vector2i(0, 1))
	var pv_yay: Dictionary = oda.preview_action(Vector2i.RIGHT)
	_check(pv_yay.fall == true, "yaylı karede ekstra itme önizlenir")
	oda.act(Vector2i.RIGHT)
	_check(oda.foes.size() == 1, "yaylı kare düşmanı 1 kare daha kaydırıp boşluğa atar")

	# catlak: üstünden çıkınca kare çöker
	_setup_grid(oda, [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)], Vector2i(1, 0))
	oda.tile_kinds[Vector2i(1, 0)] = "catlak"
	_add_foe(oda, "tik", Vector2i(2, 0))
	oda.act(Vector2i.LEFT)
	_check(not oda.cells.has(Vector2i(1, 0)), "çatlak kareden çıkınca kare çöker")

	# geri: SİL ile silinince +2 kare büyütür
	_setup_grid(oda, [Vector2i(2, 2), Vector2i(3, 2), Vector2i(2, 3), Vector2i(3, 3)], Vector2i(2, 2))
	oda.tile_kinds[Vector2i(3, 2)] = "geri"
	_add_foe(oda, "tik", Vector2i(3, 3))
	oda.charge = 1
	var sz_before: int = oda.cells.size()
	oda.wipe(Vector2i(3, 2))
	_check(oda.cells.size() == sz_before - 1 + 2, "geri dönüşüm karesi silinince +2 kare büyütür")

	# sarj: üstüne basınca +1 SİL verir ve tüketilir
	_setup_grid(oda, [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)], Vector2i(0, 0))
	oda.tile_kinds[Vector2i(1, 0)] = "sarj"
	_add_foe(oda, "tik", Vector2i(2, 0))
	oda.charge = 0
	oda.act(Vector2i.RIGHT)
	_check(oda.charge == 1 and oda.tile_kind(Vector2i(1, 0)) == "", "silgi pili karesi +1 SİL verir")

	# 5) Veri Küpü
	_setup_grid(oda, [Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2), Vector2i(4, 3)], Vector2i(2, 2))
	_add_foe(oda, "tik", Vector2i(4, 3))
	oda.cube = {"at": Vector2i(3, 2), "ttl": 4}
	oda.charge = 0
	oda.rerolls = 0
	var before_cube: int = oda.cells.size()
	oda.act(Vector2i.RIGHT)
	_check(oda.cube.is_empty() and oda.rerolls == 1 and oda.charge == 1 and oda.cells.size() == before_cube + 3, "Veri Küpü +3 zemin, +1 SİL, +1 yenileme verir")

	# 6) Bağlı Yama Sinerjileri
	for syn_id: String in OdaV2.SYNERGIES:
		var pair: Array = OdaV2.SYNERGIES[syn_id].pair
		_check(OdaV2.PATCHES.has(pair[0]) and OdaV2.PATCHES.has(pair[1]), "sinerji çifti geçerli: " + syn_id)
	oda.patches.assign(["kol"])
	_check("makas" in oda.synergy_for_offer("genis"), "synergy_for_offer bekleyen sinerjiyi bulur")
	oda.patches.assign(["kol", "genis"])
	_check(oda.has_syn("makas") and oda.cleave_limit() == 7, "MAKAS BOĞAZI kopma sınırını 7 yapar")
	oda.patches.assign(["kenar", "atla"])
	_setup_grid(oda, [Vector2i(0, 0), Vector2i(2, 0), Vector2i(3, 0)], Vector2i(0, 0))
	_add_foe(oda, "sisko", Vector2i(3, 0))
	oda.act(Vector2i.RIGHT)
	_check(oda.me == Vector2i(2, 0) and oda._jump_buff, "UÇURUM DANSI atlayınca vuruş güçlendirir")

	# 7) Boşluk acıkması (HUNGER = 18)
	_setup_grid(oda, line, Vector2i(0, 0))
	_add_foe(oda, "tik", Vector2i(7, 0))
	oda.here = OdaV2.HUNGER - 1
	var hungry_before: int = oda.cells.size()
	oda.act(Vector2i.ZERO)
	_check(oda.cells.size() < hungry_before, "18. turda BOŞLUK acıkıp kare yer")

	# 8) Kayıt / geri yükleme + bozuk JSON koruması
	oda.on_disk = true
	oda.best = 7
	oda.wins = 2
	oda.found.assign(["yay", "domino"])
	oda.found_syn.assign(["bilardo"])
	oda.starter = "yay"
	oda.store()
	var loaded := OdaV2.new()
	loaded.on_disk = true
	loaded.restore()
	_check(loaded.best == 7 and loaded.wins == 2 and "bilardo" in loaded.found_syn and loaded.starter == "yay", "kayıt ve sinerji keşfi geri yüklenir")
	for junk: String in ["", "[1]", '{"best":"x","found_syn":99,"wins":1e999}']:
		var f := FileAccess.open(OdaV2.SAVE, FileAccess.WRITE)
		f.store_string(junk)
		f.close()
		var safe := OdaV2.new()
		safe.on_disk = true
		safe.restore()
		_check(safe.best == 0 and safe.found_syn.is_empty(), "bozuk kayıt güvenle geçilir: " + junk.left(10))


func _test_ui() -> void:
	var vp := SubViewport.new()
	vp.size = Vector2i(640, 360)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var game := GameV2.new()
	game.oda.on_disk = false
	game.audio.quiet = true
	vp.add_child(game)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(game.oda.state == "giris", "UI başlangıç ekranı hatasız çizilir")

	# Oda + boğaz kesme önizlemesi
	game._cheat_cleave_room()
	game._erase = true
	game.mouse = game._mid(Vector2i(5, 2))
	game._tick(0.05)
	game.view.queue_redraw()
	await get_tree().process_frame
	_check(game.oda.state == "oda", "UI boğaz kesme önizlemesi hatasız çizilir")

	# Vurma / itme önizlemesi
	game._erase = false
	game._cheat_synergies()
	game.mouse = game._mid(game.oda.me + Vector2i.RIGHT)
	game._tick(0.05)
	game.view.queue_redraw()
	await get_tree().process_frame

	# Yama ekranı (sinerji rozetli)
	game.oda.foes.clear()
	game.oda._check()
	game.oda.rerolls = 1
	game._tick(0.05)
	game.view.queue_redraw()
	await get_tree().process_frame
	_check(game.oda.state == "yama", "UI yama seçim ekranı hatasız çizilir")

	# Oyun sonu ekranı
	game.oda._over(true)
	game._tick(0.05)
	game.view.queue_redraw()
	await get_tree().process_frame
	_check(game.oda.state == "son", "UI bitiş ekranı hatasız çizilir")

	game.queue_free()
	vp.queue_free()
	await get_tree().process_frame


func _test_bot(runs: int) -> void:
	var oda := OdaV2.new()
	oda.on_disk = false
	var won := 0
	var total_rooms := 0
	var total_turns := 0
	var total_cleaves := 0
	var total_falls := 0
	var total_cubes := 0
	var max_turns := 0
	for _run in runs:
		oda.wins = 0
		oda.bot()
		for _step in 3000:
			if oda.state == "son":
				break
			oda.bot()
		won += int(oda.cells.size() > 1)
		total_rooms += oda.room + 1
		total_turns += oda.turn
		total_cleaves += oda.cleaves
		total_falls += oda.falls
		total_cubes += oda.cubes_saved
		max_turns = maxi(max_turns, oda.turn)
	var pct := 100.0 * float(won) / float(runs)
	print("ROBOT (%d koşu): kazanma %d/%d (%%%.1f) | ort. oda %.1f | ort. tur %.1f (maks %d) | boğaz kesme %d | düşen %d | küp %d" % [
		runs, won, runs, pct, float(total_rooms) / runs, float(total_turns) / runs, max_turns, total_cleaves, total_falls, total_cubes
	])
	_check(won > 0 and max_turns < 1500, "robot dengeli oynar ve takılmaz")
