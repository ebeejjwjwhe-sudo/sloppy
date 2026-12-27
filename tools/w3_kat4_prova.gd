extends W3Game
## Parkur robotunun oynadığı ekransız oyun: bütün katlar açık, istenen parkurdan öncekiler bitmiş.

const TRACKS := preload("res://scripts/w3/w3_tracks_kat4.gd")


func _ready() -> void:
	quiet = true
	progress = W3Progress.new()
	progress.on_disk = false
	progress.opened = W3Progress.COINS
	super._ready()


func has_move(id: String) -> bool:
	return progress.can_move(id)


func track_copy_income(at: int) -> float:
	return progress.copy_income(at)


func start(at: int) -> W3Track:
	for i in W3Tracks.ORDER.slice(0, W3Tracks.turn(at)):
		progress.laps[i] = 1
		progress.best[i] = float(W3Tracks.data(i).times[0])
	var track := lanes[at]
	(track as W3TrackEk).bare = true
	player.position = track.spot(-20.0, 0.0)
	player.face = track.side
	_find_room()
	return track
