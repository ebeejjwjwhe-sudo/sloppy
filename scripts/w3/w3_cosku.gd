extends RefCounted
## COŞKU: geçiş fişinin beşinci işi bitince kat bir kez çıldırır. Olaylar üst üste biner, kaybetmek yoktur, para iki kat gelir;
## bitince yol açılır ve alt katın yaratığı zemini delip laf atar. Oyuncu katın en çılgın halini görmeden inmesin diye var.
## Ortak gösteri ve ekranı basan yaratıklar W3Kaos'tadır; burası saattir.
##
## Kat (W3Kat) ya da parkur koşusunda W3Cilgin "ev sahibi"dir: wild_ready(), wild_start(), wild_step(delta), wild_beat(n), wild_end().
## Adı ve sözü katın WILD sabitindedir {name, text, wait?: hazır değilken şeritte yazan}, üst kata uzanan yaratığı PEEK {sheet, frame, frames, line}.

const TIME := 32.0
const BEAT := 4.0
## İş biter bitmez değil, bir nefes sonra başlar.
const WAIT := 1.4
const PAY := 2.0
## wild_beat'in en büyük n'i.
const LAST := 5
## Bu kadar dalgayı gören yarıda çıksa da görmüş sayılır.
const ENOUGH := 4
## Dev Madeni'nin altında kat yok, Boss var.
const BOSS_PEEK := {"sheet": "boss_kafa", "frame": 0, "frames": 1, "line": "KAPAĞI AÇMA. Aç dersem açarsın. Aç."}

var game: W3Game
var at := -1
var left := 0.0
var sum := 0.0
var _beat := 0.0
var _count := 0
var _wait := WAIT


func on(index: int) -> bool:
	return left > 0.0 and index == at


func facts(index: int) -> Dictionary:
	return W3Kats.fact(W3Progress.rooms()[index].id, "WILD")


## Bu kattan sonra kim kafasını uzatır? En alttaki katta kimse.
static func peek(index: int) -> Dictionary:
	if index == W3Progress.HATCH_ROOMS - 1:
		return BOSS_PEEK
	for item in W3Progress.DEEP:
		if item.room == index:
			return W3Kats.fact(item.id, "PEEK")
	return W3Kats.fact(W3Progress.rooms()[index + 1].id, "PEEK") if index + 1 < W3Progress.COINS else {}


func tick(delta: float, index: int, host: Object) -> void:
	game.kaos.show_step(delta)
	if game.kaos.frozen():
		return
	if not host.call("wild_ready"):
		if left <= 0.0:
			_wait = WAIT
		else:
			game.kaos.pause(true)
		return
	if left <= 0.0:
		if not game.progress.wild_due(index):
			return
		_wait -= delta
		if _wait <= 0.0:
			_start(index, host)
		return
	left -= delta
	game.kaos.pause(false)
	game.kaos.step(delta)
	host.call("wild_step", delta)
	_beat -= delta
	if _beat <= 0.0 and left > 1.0:
		_beat = BEAT
		# Katın altı belası var; saat uzadığı için sonuncusu yinelenir.
		host.call("wild_beat", mini(_count, LAST))
		game.kaos.beat(_count)
		_count += 1
		game.audio.play("patla", 0.8 + 0.08 * _count, 60, -6.0)
		game.jolt(4.0, 0.25)
	if left <= 0.0:
		host.call("wild_end")
		game.kaos.finish()
		_finish()


func _start(index: int, host: Object) -> void:
	at = index
	left = TIME
	sum = 0.0
	_count = 0
	_beat = 0.8
	_wait = WAIT
	host.call("wild_start")
	game.kaos.pause(false)
	game.kaos.start(index)
	game.audio.play("ofke", 1.25)
	game.jolt(7.0, 0.5)
	game.tell(&"wild", {"id": W3Progress.rooms()[index].id})


## Oyuncu kattan çıktı: az gördüyse bir dahaki girişte baştan başlar.
func stop() -> void:
	if left > 0.0 and _count >= ENOUGH:
		_finish()
	left = 0.0
	_wait = WAIT
	game.kaos.stop()


func _finish() -> void:
	left = 0.0
	var id := W3Progress.rooms()[at].id
	game.progress.wild.append(id)
	game.audio.play("kilit", 0.8)
	game.tell(&"wild_end", {"id": id, "sum": sum, "peek": peek(at)})
	game.progress.save()
