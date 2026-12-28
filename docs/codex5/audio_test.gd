extends SceneTree

var sfx := preload("res://sfx.gd").new()
var failed := false


func _initialize() -> void:
	_check_audio.call_deferred()


func _expect(condition: bool, detail: String) -> void:
	if not condition:
		failed = true
		push_error(detail)


func _playing() -> int:
	var count := 0
	for player: AudioStreamPlayer in sfx.get_children():
		if player.playing:
			count += 1
	return count


func _check_audio() -> void:
	root.add_child(sfx)
	_expect(sfx._sounds.size() == 16, "16 efekt bekleniyor")
	for key: String in sfx._sounds:
		var pcm: PackedByteArray = sfx._sounds[key].data
		if pcm.size() < 4 or pcm.size() % 2 != 0:
			_expect(false, key + " boş veya bozuk")
			continue
		var peak := 0
		for offset in range(0, pcm.size(), 2):
			peak = maxi(peak, absi(pcm.decode_s16(offset)))
		var edge := maxi(absi(pcm.decode_s16(0)), absi(pcm.decode_s16(pcm.size() - 2)))
		print("%s peak=%d edge=%d" % [key, peak, edge])
		_expect(peak > 32 and peak < 32767, key + " sessiz veya kırpılmış")
		_expect(edge <= 32, key + " aniden başlıyor veya kesiliyor")
	for i in 12:
		sfx.play("win")
		_expect(_playing() == mini(i + 1, 6), "Kanal sayısı yanlış")
	_expect(sfx.get_child_count() == 6, "Altı kanal bekleniyor")
	await create_timer(0.026).timeout
	sfx.muted = true
	_expect(_playing() == 0, "Sesler durmadı")
	sfx.play("coin")
	_expect(_playing() == 0, "Sessizde efekt çaldı")
	sfx.muted = false
	sfx.play("coin")
	_expect(_playing() == 1, "Ses geri gelmedi")
	await create_timer(0.026).timeout
	sfx.muted = true
	await create_timer(0.35).timeout
	sfx.queue_free()
	await create_timer(0.22).timeout
	print("AUDIO FAIL" if failed else "AUDIO OK")
	quit(1 if failed else 0)


