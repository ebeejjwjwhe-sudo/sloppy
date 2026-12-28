extends RefCounted

const NAMES := ["DEMİRCİ", "FIRIN", "TABANCI"]
const ROAD := ["KILIÇ", "EKMEK", "KALKAN"]
const FOES := ["PAKET", "VİRÜS", "DÜĞÜM"]
const LIFE := [26, 42, 88]
const HIT := [5, 7, 9]
const TYPE := [0, 1, 2, 0, 1, 2]
const MAX_HP := 32
const BEAT := 1.15
var town: Array[int] = [0, 0, 0]
var coins := 0
var up: Array[bool] = [true, true, false, false, true, false]
var stock: Array[int] = [0, 0, 0, 0, 0, 0]
var hp := MAX_HP
var target: int = LIFE[0]
var stage := 0
var steps := 0
var running := false
var won := false
var message := "YÜRÜ ile başla. İlk turdan sonra demirciye tıklayıp kılıcını dene."
var damage := 0
var hurt := 0
var shield := 0

func restart() -> void:
	hp = MAX_HP
	won = false
	running = false
	stage = 0
	steps = 0
	target = LIFE[0]
	stock.fill(0)
	shield = 0
	damage = 0
	hurt = 0
	message = "Köyün yerinde duruyor. Yeni bir yol dene."

func done() -> bool:
	return hp <= 0 or won

func flip(i: int) -> void:
	if not done():
		up[i] = not up[i]

func build(i: int) -> void:
	if coins >= 4 and town[i] < 3:
		town[i] += 1
		coins -= 4

func power(i: int) -> int:
	var kind: int = TYPE[i]
	var base: int = [5, 2, 5][kind] + town[kind]
	return base * (1 + stock[i] * 2)

func attack(i: int) -> bool:
	return i == 2 or i == 5 or (stage == 2 and i == 3)

func step() -> void:
	if done() or not running:
		return
	var i := steps % 6
	var amount := power(i)
	damage = 2
	hurt = 0
	if up[i]:
		coins += 1
		stock[i] = mini(stock[i] + 1, 2)
		message = "%s   +1 bağcık  /  bu taş ×%d" % [NAMES[TYPE[i]], 1 + 2 * stock[i]]
	else:
		match TYPE[i]:
			0:
				damage += amount
			1:
				hp = mini(MAX_HP, hp + amount)
			2:
				shield = mini(26, shield + amount)
		message = "%s   +%d" % [ROAD[TYPE[i]], amount]
		stock[i] = 0
	steps += 1
	target = maxi(0, target - damage)
	if target == 0:
		if stage == 2:
			won = true
			running = false
		else:
			stage += 1
			target = LIFE[stage]
			message = "%s geldi! Kırmızı adımlara dikkat." % FOES[stage]
	elif attack(i):
		hurt = maxi(0, HIT[stage] - shield)
		shield = maxi(0, shield - HIT[stage])
		hp = maxi(0, hp - hurt)
		if hp == 0:
			running = false


