extends RefCounted

const NAMES := ["DEMİRCİ", "FIRIN", "TABANCI"]
const ROAD := ["KILIÇ", "EKMEK", "KALKAN"]
const FOES := ["PAKET", "DÜĞÜM", "VİRÜS", "SAKIZ", "YAMA", "SOL TEK"]
const LIFE := [28, 54, 45, 76, 57, 150]
const HIT := [5, 8, 10, 14, 14, 19]
const TYPE := [0, 1, 2, 0, 1, 2]
const MAX_HP := 32
const SHIELD_CAP := 26
const BEAT := 1.0
const BURST_TEXT := "Ev ve taş birlikte çalışır, darbe yok."
const TITLES := ["ÇELİK ASTAR", "SERT KABUK", "VOLAN", "AYNA", "SICAK TEPSİ", "MAHMUZ"]
const DESCS := [
	"Kılıç gücünün yarısı kadar kalkan.",
	"Ekmek gücü kadar da hasar verir.",
	"Kalkan taşı +20 enerji verir.",
	"Engellenen hasar düşmana döner.",
	"Her ev bir de taze ekmek verir.",
	"Çift Adım +18 hasar verir."
]
var town: Array[int] = [0, 0, 0]
var coins := 0
var up: Array[bool] = [true, true, false, false, true, false]
var stock: Array[int] = [0, 0, 0, 0, 0, 0]
var clips: Array[int] = []
var hp := MAX_HP
var target: int = LIFE[0]
var stage := 0
var steps := 0
var running := false
var won := false
var message := "Ev bağcık verir. Eve tıkla, biriken gücü taşta kullan."
var damage := 0
var hurt := 0
var shield := 0
var energy := 0
var burst_ready := false
var picking := false
var offers: Array[int] = []
var relics: Array[int] = []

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
	energy = 0
	burst_ready = false
	picking = false
	offers.clear()
	relics.clear()
	message = "Köyün yerinde duruyor. Yeni bir yol dene."

func done() -> bool:
	return hp <= 0 or won

func flip(i: int) -> void:
	if not done() and not picking and i >= 0 and i < up.size():
		up[i] = not up[i]

# İki mandal, her geçişin SONUNDA kartı çevirir. Dizilimle birlikte korunur.
func clip(i: int) -> void:
	if done() or picking or i < 0 or i >= up.size():
		return
	if clips.has(i):
		clips.erase(i)
	else:
		if clips.size() == 2:
			clips.pop_front()
		clips.append(i)

func build(i: int) -> void:
	if i >= 0 and i < town.size() and coins >= 4 and town[i] < 3 and not picking:
		town[i] += 1
		coins -= 4

func power(i: int) -> int:
	var kind: int = TYPE[i]
	var base: int = [5, 2, 5][kind] + town[kind]
	var charge := stock[i]
	if burst_ready and i == steps % 6:
		charge = mini(2, charge + 1)
	return base * (1 + charge * 2)

func burst() -> void:
	if not done() and not picking and energy >= 100 and not burst_ready:
		energy = 0
		burst_ready = true
		message = "ÇİFT ADIM hazır. Bu adımda darbe almayacaksın."

func pick(i: int) -> void:
	if not picking or i < 0 or i >= offers.size():
		return
	var id := offers[i]
	relics.append(id)
	offers.clear()
	picking = false
	running = true
	message = "%s  •  %s" % [TITLES[id], DESCS[id]]

func intent() -> String:
	match stage:
		0: return "Her üçüncü adımda vurur."
		1: return "Evde yakalarsa +5 vurur."
		2: return "2 hasar kalkanı deler."
		3: return "Peş peşe iki kez vurur."
		4: return "Yalnızca evlere vurur."
		_: return "Her tur saldırı sırası değişir."

# Her karonun sıradaki geçişi. Arkada kalan karolarda sonraki tur görünür.
func hit_at(i: int) -> int:
	if done() or (burst_ready and i == steps % 6):
		return 0
	var amount: int = HIT[stage]
	match stage:
		0: return amount if i == 2 or i == 5 else 0
		1: return amount + (5 if up[i] else 0) if i == 0 or i == 3 else 0
		2: return amount if i == 1 or i == 4 else 0
		3: return amount if i == 1 or i == 2 or i == 4 or i == 5 else 0
		4: return amount if up[i] else 0
		_:
			var next_step := steps + posmod(i - steps, 6)
			return amount if i % 2 == int(next_step % 12 >= 6) else 0

func attack(i: int) -> bool:
	return hit_at(i) > 0

func _eat(amount: int) -> void:
	hp = mini(MAX_HP, hp + amount)
	if relics.has(1):
		damage += amount

func _victory() -> void:
	if stage == FOES.size() - 1:
		won = true
		running = false
		message = "SOL TEK yenildi!"
		return
	stage += 1
	target = LIFE[stage]
	message = "%s  •  %s" % [FOES[stage], intent()]
	if stage == 2 or stage == 4:
		picking = true
		running = false
		var first := 0 if stage == 2 else 3
		offers.assign([first, first + 1, first + 2])

func step() -> void:
	if done() or not running or picking:
		return
	var i := steps % 6
	var kind: int = TYPE[i]
	var amount := power(i)
	var incoming := hit_at(i)
	damage = 2
	hurt = 0
	energy += 15 if up[i] or burst_ready else 5
	if up[i] or burst_ready:
		coins += 1
		stock[i] = mini(stock[i] + 1, 2)
		if relics.has(4):
			_eat(2 + town[1])
		message = "%s   +1 bağcık  /  bu taş ×%d" % [NAMES[kind], 1 + 2 * stock[i]]
	if not up[i] or burst_ready:
		match kind:
			0:
				damage += amount
				if relics.has(0):
					shield = mini(SHIELD_CAP, shield + floori(amount * 0.5))
			1:
				_eat(amount)
			2:
				shield = mini(SHIELD_CAP, shield + amount)
				if relics.has(2):
					energy += 20
		stock[i] = 0
		message = "%s   +%d" % [ROAD[kind], amount]
		if burst_ready:
			message = "ÇİFT ADIM  •  +1 bağcık  •  " + message
			if relics.has(5):
				damage += 18
	energy = mini(100, energy)
	if clips.has(i):
		up[i] = not up[i]
	burst_ready = false
	steps += 1
	# Öldürücü vuruş önce gelir. Yansıtılan darbe ile karşılıklı ölümde oyuncu düşer.
	if damage < target and incoming > 0:
		var blocked := mini(shield, incoming - (2 if stage == 2 else 0))
		shield -= blocked
		hurt = incoming - blocked
		hp = maxi(0, hp - hurt)
		if relics.has(3):
			damage += blocked
	target = maxi(0, target - damage)
	if hp == 0:
		running = false
	elif target == 0:
		_victory()
