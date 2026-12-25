extends W3Game
## Bu kopyada henüz iki oda yok. Yalnız deneme sürecinde boş oda kabukları açılır.
## Asıl parkur, hareketler, çarpışma ve tur sonu oyunun kendi kodudur.

const TRACKS := preload("res://scripts/w3/w3_tracks_kat3.gd")
var _added: int = 0


func _ready() -> void:
	quiet = true
	progress = W3Progress.new()
	progress.on_disk = false
	progress.opened = 4
	player.free()
	player = W3PlayerKat3.new()
	super._ready()
	for i in range(4, 6):
		if i >= W3Progress.rooms().size():
			var data := W3RoomData.new()
			data.id = "galeri" if i == 4 else "tuval"
			data.title = TRACKS.LIST[i - 4].name
			data.area = Rect2(-552 if i == 4 else 52, 1260, 500, 230)
			data.coin_tint = RetroUI.ACCENT_AMBER if i == 4 else RetroUI.SHIELD_BLUE
			data.coin_sheet = "tik"
			data.worth = 1.0
			data.steps = 1
			data.rule = "miknatis" if i == 4 else "yercekimi_yok"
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
		var track := W3TrackKat3.new()
		track.setup(self, rooms[i])
		if lanes.size() > i:
			lanes[i].free()
			lanes[i] = track
		else:
			lanes.append(track)
		add_child(track)
	progress.opened = 6


func start(at: int) -> W3TrackKat3:
	for i in at:
		progress.laps[i] = 1
		progress.best[i] = W3Tracks.data(i).times[0]
	var track := lanes[at] as W3TrackKat3
	player.position = track.spot(-20.0, 0.0)
	player.face = track.side
	_find_room()
	return track


func _exit_tree() -> void:
	for i in _added:
		W3Progress.rooms().pop_back()
	super._exit_tree()
