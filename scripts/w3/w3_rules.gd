class_name W3Rules
extends RefCounted
## Kural kartlarının bütün kuralları burada durur (seçimi W3SecimUI, yığılması W3Progress.stack).
## Yeni kural: LIST'e bir satır + aşağıya "_<kural>_<olay>" adında bir işlev. Yeni oda: MIXES'e satırlar.
## Olaylar: removed(room, null) kural sökülünce, left(room, null) oyuncu odadan çıkınca, spawned(prey), tick(room, delta), hurt(prey, amount), died(prey, value), boss(boss, delta), boss_hurt(boss, amount), sliced(boss, cut)

## Boss'a yapıştırılınca _<kural>_boss, _<kural>_boss_hurt ve _<kural>_sliced işler; YERÇEKİMİ YOK düşen saldırıları süzdürür, YUVARLA yarımları bir kez daha sektirir (W3BossSaldiri, W3Boss._returned).
const LIST: Dictionary[String, Dictionary] = {
	"yuvarla": {"name": "YUVARLA", "file": "yuvarla.dll", "tint": Color("ff9a3c"), "icon": 0, "text": "Yakaladığın top olur, yuvarlanır, önüne geleni ezer."},
	"buyume": {"name": "BÜYÜME", "file": "buyume.sys", "tint": Color("7ee05a"), "icon": 1, "text": "Bekleyen şey şişer. Büyüğü çok daha değerlidir ama belalıdır."},
	"tekrar": {"name": "TEKRAR", "file": "tekrar(1).bat", "tint": Color("6fd6ff"), "icon": 2, "text": "Olan şey az sonra hayalet olup bir daha olur. Bir daha öder."},
	"bulasma": {"name": "BULAŞMA", "file": "bulasma.vbs", "tint": Color("c77dff"), "icon": 3, "text": "Bir şeye olan, yanındakilere de bulaşır."},
	"kavga": {"name": "KAVGA", "file": "dll_cakismasi.err", "tint": Color("ff5c5c"), "icon": 5, "text": "Yan yana gelen iki şey dövüşür. Kazanan ganimeti yutar, irileşir."},
	"miknatis": {"name": "MIKNATIS", "file": "cek.dll", "tint": Color("ff7fb0"), "icon": 6, "text": "Para eden ne varsa sana doğru çekilir."},
	"yercekimsiz": {"name": "YERÇEKİMİ YOK", "file": "newton.sil", "tint": Color("b8c4ff"), "icon": 7, "text": "Her şey ağırlığını unutur: yavaş düşer, uzağa süzülür."},
}

## Arenada (Boss) aynı kuralın adı.
const ARENA: Dictionary[String, String] = {
	"yuvarla": "KURULUM GÜLLESİ", "buyume": "ŞİŞİRİLMİŞ KURULUM", "tekrar": "YENİDEN YÜKLE", "bulasma": "TRUVA GRİBİ",
	"kavga": "KOPYALAR ARASI İSYAN", "miknatis": "BIÇAĞA YAPIŞAN SİHİRBAZ", "yercekimsiz": "UÇAN KURULUM",
}

## Kuraldan gelen değer primleri toplanır, en çok bu kadar olur: av en çok 3 katına çıkar.
const BASKET_MOST := 2.0

const GROW_RATE := 0.16
const GROW_WORTH := 1.5
const GHOST_WAIT := 1.0
const GHOST_PAY := 0.6
const MARK_TIME := 3.2
const MARK_BITE := 0.55
const JUMP_REACH := 110.0

static var _mixes: Array[String] = []

var game: W3Game


func _init(owner: W3Game) -> void:
	game = owner


## Seçilen kural kartının yavru gelirine katkısı.
static func auto_bonus(_room: String, _rule: String) -> float:
	return 0.25


## "kat+kural": adı ve o katta ne yaptığı (katın kendi dosyasındaki RULES).
static func mix(id: String) -> Dictionary:
	var parts := id.split("+")
	return (W3Kats.fact(parts[0], "RULES") as Dictionary).get(parts[1], {}) if parts.size() == 2 else {}


## Katın kendi kuralı karışım sayılmaz.
static func has_mix(id: String) -> bool:
	return id in all_mixes()


static func all_mixes() -> Array[String]:
	if _mixes.is_empty():
		for data in W3Progress.rooms():
			for rule: String in LIST:
				if rule != data.rule:
					_mixes.append(data.id + "+" + rule)
	return _mixes


static func tint(rule: String) -> Color:
	return LIST[rule].tint if LIST.has(rule) else Color.WHITE


## Odadaki her kuralın bu olaya karşılığı varsa çalıştırır.
func fire(rules: Array[String], event: String, first: Variant, second: Variant) -> void:
	for id in rules:
		var method := StringName("_%s_%s" % [id, event])
		if has_method(method):
			call(method, first, second)


## Prim sepeti: kuralların ava kattığı değer burada TOPLANIR ve av değerine bir kez uygulanır.
## Yüksek Kalite sepetin içini büyütür, tavanını büyütmez. Yeni kural primi = prey.perks'e bir satır; worth'e çarpan yazma.
func basket(prey: W3Prey) -> float:
	var sum := GROW_WORTH * prey.grow
	for id in prey.perks:
		sum += prey.perks[id]
	return 1.0 + minf(BASKET_MOST, sum * game.progress.rule_power())


# ---------------------------------------------------------------- YUVARLA

func _yuvarla_died(prey: W3Prey, value: float) -> void:
	if prey.kind == "top":
		return
	prey.room.feed_ball(prey.global_position + Vector2(0, -4), value * 0.5 * (1.0 + game.progress.total("yuvarla")) * game.progress.rule_power(), prey.look.sheet)


# Boss bıçağa çekilir (düşerken ve atılırken çekilmez); attıkları da birbirine sokulur, tek çizgiye daha çoğu sığar.
func _miknatis_boss(boss: W3Boss, delta: float) -> void:
	var here := game.player.position.x
	if boss.can_hurt() and not boss.move in [W3Boss.Move.SLAM, W3Boss.Move.DRAG, W3Boss.Move.DASH] and absf(here - boss.position.x) > 40.0:
		boss.position.x = clampf(boss.position.x + signf(here - boss.position.x) * 70.0 * game.progress.rule_power() * delta, -240.0, 240.0)
	boss.gather(34.0 * game.progress.rule_power() * delta)


func _yuvarla_boss(_boss: W3Boss, _delta: float) -> void:
	game.arena.keep_ball()


# Uçan her şey yolda şişer: kaçması zor, kesip geri yollaması çok daha acı.
func _buyume_boss(boss: W3Boss, delta: float) -> void:
	for shot in boss.shots:
		if boss.soft(shot) and not shot.still:
			shot.size = minf(1.25 + 0.2 * grow_cap(), shot.size + 0.22 * game.progress.rule_power() * delta)


# Boss'un attıkları birbirine çarpınca kavga eder, ikisi de parçalanıp ona döner.
func _kavga_boss(boss: W3Boss, _delta: float) -> void:
	boss.revolt()


# ---------------------------------------------------------------- BÜYÜME

func _buyume_tick(room: W3Room, delta: float) -> void:
	var top := grow_cap()
	for prey in room.prey:
		if prey.can_grow():
			prey.set_grow(minf(top, prey.grow + delta * GROW_RATE * prey.look.get("swell", 1.0)))


func grow_cap() -> float:
	return 1.0 + game.progress.total("buyume")




# ---------------------------------------------------------------- TEKRAR

func _tekrar_died(prey: W3Prey, value: float) -> void:
	if prey.ghost or prey.kind == "top":
		return
	prey.room.haunt(prey, value * GHOST_PAY * (1.0 + game.progress.total("tekrar")) * game.progress.rule_power())


func _tekrar_boss_hurt(boss: W3Boss, amount: float) -> void:
	boss.echo(amount * 0.5)


## Çizilen kesik bir saniye sonra aynı yerden bedavaya bir daha iner.
func _tekrar_sliced(boss: W3Boss, cut: Dictionary) -> void:
	boss.again(cut.from, cut.to)


func _bulasma_sliced(boss: W3Boss, _cut: Dictionary) -> void:
	boss.mark = MARK_TIME * 2.0


# ---------------------------------------------------------------- BULAŞMA

func _bulasma_hurt(prey: W3Prey, _amount: float) -> void:
	prey.mark = MARK_TIME


func _bulasma_tick(room: W3Room, delta: float) -> void:
	var bite := game.blade(room) * MARK_BITE * game.progress.rule_power() * delta
	for prey: W3Prey in room.prey.duplicate():
		if prey.mark > 0.0 and not prey.gone:
			prey.mark -= delta
			prey.rot(bite)


func _bulasma_died(prey: W3Prey, _value: float) -> void:
	if prey.mark <= 0.0:
		return
	var left := 2 + int(game.progress.total("bulasma"))
	var here := prey.center()
	var near := prey.room.prey.filter(func(other: W3Prey) -> bool: return other != prey and not other.gone and other.mark <= 0.0 and other.center().distance_to(here) < JUMP_REACH)
	near.sort_custom(func(a: W3Prey, b: W3Prey) -> bool: return a.center().distance_squared_to(here) < b.center().distance_squared_to(here))
	for other: W3Prey in near.slice(0, left):
		other.mark = MARK_TIME
		other.rot(game.blade(prey.room) * 0.5)
		game.fx.spores(here, other.center(), tint("bulasma"))


func _bulasma_boss(boss: W3Boss, delta: float) -> void:
	if boss.mark > 0.0:
		boss.mark -= delta
		boss.rot(game.progress.damage() * MARK_BITE * delta)


func _bulasma_boss_hurt(boss: W3Boss, _amount: float) -> void:
	boss.mark = MARK_TIME


# ---------------------------------------------------------------- KAVGA

func _kavga_tick(room: W3Room, delta: float) -> void:
	W3Kavga.tick(room, delta)


## Kavga ederken kesilen av rakibini serbest bırakır.
func _kavga_died(prey: W3Prey, _value: float) -> void:
	W3Kavga.part(prey)


## Oyuncu gidince kavga dağılır, kazanılmış ganimet durur.
func _kavga_left(room: W3Room, _none: Variant) -> void:
	for prey in room.prey:
		W3Kavga.part(prey)


func _kavga_removed(room: W3Room, _none: Variant) -> void:
	W3Kavga.clear(room)
