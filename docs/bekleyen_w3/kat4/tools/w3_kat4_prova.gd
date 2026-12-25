extends W3Game
## Bu yalıtılmış kopyada 3. ve 4. kat odaları henüz ana veride yok; deneme sürecinde boş oda kabukları açılır.
## Asıl parkur, hareketler, çarpışma ve tur sonu oyunun kendi kodudur.

const TRACKS3 := preload("res://scripts/w3/w3_tracks_kat3.gd")
const TRACKS := preload("res://scripts/w3/w3_tracks_kat4.gd")

var _added: int = 0


func _ready() -> void:
	quiet = true
	progress = W3Progress.new()
	progress.on_disk = false
	progress.opened = 4
	player.free()
	player = W3PlayerKat4.new()
	super._ready()
	for i in range(4, 8):
		if i >= W3Progress.rooms().size():
			var data := _shell_room(i)
			W3Progress.rooms().append(data)
			_added += 1
			_add_room(W3Room.new(), i, data)
		if i >= progress.laps.size():
			progress.laps.append(0)
			progress.best.append(0.0)
			progress.golds.append(false)
			progress.tapes.append([])
			progress.prizes.append(0)
			progress.clones.append(0)
			progress.wallet.append(0.0)
			progress.earned.append(0.0)
			progress.pups.append(0)
		var track: W3Track = W3TrackKat3.new() if i < 6 else W3TrackKat4.new()
		track.setup(self, rooms[i])
		if lanes.size() > i:
			lanes[i].free()
			lanes[i] = track
		else:
			lanes.append(track)
		add_child(track)
	progress.opened = 8


func _shell_room(at: int) -> W3RoomData:
	var data := W3RoomData.new()
	match at:
		4:
			data.id = "galeri"
			data.title = str(TRACKS3.LIST[0].name)
			data.area = Rect2(-552, 1260, 500, 230)
			data.coin_tint = RetroUI.ACCENT_AMBER
			data.rule = "miknatis"
		5:
			data.id = "tuval"
			data.title = str(TRACKS3.LIST[1].name)
			data.area = Rect2(52, 1260, 500, 230)
			data.coin_tint = RetroUI.SHIELD_BLUE
			data.rule = "yercekimi_yok"
		6:
			data.id = "bant"
			data.title = str(TRACKS.LIST[0].name)
			data.area = Rect2(-552, 1920, 500, 230)
			data.coin_tint = RetroUI.ACCENT_GREEN
			data.rule = "ray"
		_:
			data.id = "kavga"
			data.title = str(TRACKS.LIST[1].name)
			data.area = Rect2(52, 1920, 500, 230)
			data.coin_tint = RetroUI.ACCENT_AMBER
			data.rule = "kavga"
	data.coin_sheet = "tik"
	data.worth = 1.0
	data.steps = 1
	data.board = PackedStringArray(["A|A|10|1.5|5|0.2", "B|B|10|1.5|5|0.2", "C|C|10|1.5|5|0.2"])
	return data


func track_data(at: int) -> Dictionary:
	return W3Tracks.data(at) if at < W3Tracks.LIST.size() else TRACKS.data(at)


func has_move(id: String) -> bool:
	if id.is_empty():
		return true
	var giver: int = W3Tracks.giver(id)
	if giver < 0:
		giver = TRACKS.giver(id)
	return giver >= 0 and giver < progress.laps.size() and progress.laps[giver] > 0


func track_copy_income(at: int) -> float:
	if at < W3Tracks.LIST.size():
		return progress.copy_income(at)
	if progress.copies(at) == 0 or at >= progress.opened:
		return 0.0
	var medal: int = TRACKS.medal(at, progress.best[at])
	var worth: float = float(TRACKS.data(at).worth) * W3Tracks.MEDAL_PAY[medal] * (1.0 + W3Tracks.PRIZE_GAIN * progress.prizes[at])
	return progress.copies(at) * worth * W3Tracks.COPY_SHARE * progress.unit(at) / maxf(8.0, progress.best[at])


func start(at: int) -> W3TrackKat4:
	for i in at:
		progress.laps[i] = 1
		var times: Array = track_data(i).times
		progress.best[i] = float(times[0])
	var track := lanes[at] as W3TrackKat4
	player.position = track.spot(-20.0, 0.0)
	player.face = track.side
	_find_room()
	return track


func _exit_tree() -> void:
	for i in _added:
		W3Progress.rooms().pop_back()
	super._exit_tree()
