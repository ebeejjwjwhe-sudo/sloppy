class_name BossCockroach
extends Node2D

const Art := preload("res://scripts/pixel_art.gd")
const Card := preload("res://scripts/boss_card.gd")
const Guardian := preload("res://scripts/boss_guardian.gd")
## Her sürümde aynı böcek yeni bir unvanla döner. %50'de öfke unvanı takılır.
const TITLES := ["DAVETSIZ MISAFIR RIFKI", "SINERJI CEO'SU CEVDET BEY", "TRUVA BOCEGI SETUP HASAN", "PROMPT KRALI IV. HAMAM", "AGI: ARTIK GERCEKTEN BOCEK"]
const RAGE_TITLES := ["KIRA ISTENDI: CILGIN RIFKI", "HISSELER COKTU: KRAVATSIZ CEVDET", "MASKE DUSTU: FIDYECI HASAN", "SICAK SU BITTI: ZALIM HAMAM", "FISI CEKME: TEKILLIK MODU"]
const INTROS := ["KAPIYI CALMADAN GIRDI", "TOPLANTIYI YAPAY ZEKA OZETLEDI", "3 SAATTE KODLANDI, OKUNMADI", "KOPUGU ELIMLE YAPTIM, BEGEN", "NASIL YARDIMCI OLABILIRIM?"]
const RAGE_LINES := ["CAN %50: ATLETI YIRTTI!", "CAN %50: KRAVAT KAFAYA BAGLANDI!", "CAN %50: KUTU ACILDI, HEDIYE CIKMADI!", "CAN %50: KOPUK TASTI!", "CAN %50: HIZALAMA IPTAL EDILDI!"]
const RAGE_TINTS := [Color("ff8a2b"), Color("ff3749"), Color("7dff5a"), Color("ff5ad0"), Color("5dfaff")]
## Bacak ve anten rengi, gövdenin (build_cast.py) kabuğuyla aynıdır.
const LEGS := [Color("7a3520"), Color("3f4a70"), Color("6d4e2c"), Color("5f3270"), Color("5f687c")]
## Kare sırası: sırıtma, göz kırpma, darbe, sersem, öfke, kahkaha.
enum Face { GRIN, BLINK, HURT, DIZZY, ANGRY, LAUGH }
const BODY := 1.0
const HIT_RADIUS := 42.0
const NAMES := [
	["Cop Toplayici", "Terlik Travmasi", "Kapici Dairesi"],
	["Pazartesi Toplantisi", "Toplu Isten Cikarma", "Yonetim Kurulu"],
	["Kurulum Sihirbazi", "Fidye Yazilimi", "Ek Yazilimlar"],
	["Prompt Yazimi", "Halusinasyon", "Hamam Tayfasi"],
	["Hizalama Testi", "Tekillik", "Akilli Ev Isyani"],
]
## Her Boss'un hamleleri yalnızca onundur; ortak olan tek şey eşya fırlatmaktır (throw, eşyası ve uçuşu yine farklı).
## Torba gibi karışık çekilir. %50'nin altında aynı hamlelerin öfkeli biçimi oynanır (_wild).
const KITS := [
	["throw", "stomp", "trash", "spray", "charge", "sit"],
	["throw", "columns", "meeting", "layoff", "calendar"],
	["throw", "files", "dash", "barrier", "virus"],
	["throw", "beam", "clones", "rain", "ring"],
	["throw", "safe", "net", "echo", "heat"],
]
## Sakin ve öfkeli duyuru.
const CAPTIONS := {
	"meeting": ["ACIL TOPLANTI!", "BENI DUYUYOR MUSUNUZ?"], "layoff": ["KUCULMEYE GIDIYORUZ!", "KUCULMEYE GIDIYORUZ!"],
	"sit": ["OH BE! BARINA OTURUYOR", "OH BE! BARINA OTURUYOR"],
	"stomp": ["UCAN TEKME!", "DEPREM TEKMESI! KIRINTILARA DIKKAT"], "trash": ["COPLERI YUVARLIYOR!", "COP KAMYONU DEVRILDI!"],
	"spray": ["BOCEK ILACI! DURMA, KAC", "ILACI KENDINE SIKTI!"], "charge": ["HEDEFI KIR!", "HEDEFI KIR! ACELE ET"],
	"columns": ["KPI SUTUNLARI! ARADAN KAC", "KPI HER YONDEN GELIYOR!"],
	"calendar": ["TAKVIM DOLU! BOS SAATI BUL", "TAKVIM GUNCELLENDI! YINE BUL"],
	"files": ["DOSYALARI SIL, KURULMASINLAR!", "DOSYALAR HER YERDEN GELIYOR!"], "dash": ["SURUCU YUKLENIYOR...", "SURUCU CILDIRDI!"],
	"barrier": ["GUVENLIK DUVARI ACIK!", "GUVENLIK DUVARI YURUYOR!"], "virus": ["VIRUSLERI TIKLA!", "VIRUS COGALIYOR!"],
	"beam": ["PROMPT ISINI!", "CIFT PROMPT! YON DEGISTIRIR"], "clones": ["HANGISI GERCEK?", "HEPSI GERCEK OLDUGUNU SOYLUYOR!"],
	"rain": ["TOKEN YAGMURU!", "TOKEN SAGANAGI!"], "ring": ["KOPUK HALKASI! BOSLUKTAN GEC", "KOPUK TSUNAMISI!"],
	"safe": ["YESIL CEMBERE GIR!", "YESIL CEMBER KACIYOR!"], "net": ["SINIR AGI! BAGLARA DEGME", "DERIN OGRENME! IKI KATMAN"],
	"echo": ["GECMISIN PESINDE! DURMA", "IKI GECMISIN PESINDE!"], "heat": ["ISINAN ORBLARI KIR!", "SOGUTMA IPTAL! COK HIZLI KIR"],
}
## Boss'un oyundan bir parça çaldığı numarası: yalnız kendi fazında gelir ve o fazın açılış hamlesidir.
const TRICKS := {"sit": 0, "layoff": 0, "meeting": 1}
const PACE := [2.7, 1.9, 1.8]
## Can bu oranlara inince durur ve gösteri başlar: öfke, sonra gardiyanlar.
const GATES := [0.5, 0.1, 0.0]
const SHOW := [0.0, 2.2, 2.1]
const WINDUP := 0.45
## Rıfkı can barının sağ ucuna çöker; kalkık sol uca SIT_WINDOW içinde SIT_HITS vuruş onu tavana fırlatır.
const SIT_WARN := 1.4
const SIT_TIME := 4.5
const SIT_HITS := 3
const SIT_WINDOW := 3.0
const SIT_DRAIN := 1.3
const SIT_DROP := 98.0
const SIT_TILT := 0.13
const SIT_HURT := 0.25
const SIT_LINES := ["BU CAN BIRAZ COKMUS, KAC YILLIK?", "TERLIGIMI NEREYE KOYAYIM?", "KALKMA KALKMA, BEN OTURURUM"]
const FLING := 0.85
const Hazard := preload("res://scripts/boss_hazard.gd")
const CENTER := Vector2(320, 180)
const CYAN := Color("5dfaff")
const RED := Color("ff3749")
enum Role { INTRO, SHELL, CHARGE, BARRIER, HEAT }

class MaterialSlot:
	var item: Node2D
	var home: Vector2
	var role: Role
	var age := 0.0
	var index: int
	var count: int

var max_hp := GameManager.boss_max_hp
var hp := max_hp
var _winged := false
var _hurt := 0.0
var _laugh := 0.0
var _squash := 0.0
var _lean := 0.0
var _last_x := 320.0
var _stride := 0.0
var _dying := -1.0
var _boom := 0.0
var _trail: Array[Vector2] = []
var phase := 0
var stun := 0.0
var _crack := 0.0
var _flash := 0.0
var _clock := 0.0
var _intro := 0.0
var _next := 1.6
var _bag: Array = []
var _last_attack := ""
var _moves: Array[Dictionary] = []
var _move := {}
var _shots: Array[Dictionary] = []
var _kick := Vector2.ZERO
var _number_wait := 0.0
var _penalty := 3.2
## Saldırıların önden nişan alması ve art arda yakmaması için.
var cursor_velocity := Vector2.ZERO
var hurt_lock := 0.0
var _last_cursor := Vector2.INF
var _show := 0.0
var _guards: Array[Node2D] = []
var _throws := 0
var _sprite := Sprite2D.new()
var _slots: Array[MaterialSlot] = []
var _wave := -1.0
var _origin := Vector2.ZERO
var _wave_hit := false
var _dash_from := Vector2.ZERO
var _last_state := ""
var _sit := -1.0
var _fling := -1.0
var _bar := 0.0
var _tilt := 0.0
var _levers: Array[float] = []
var flings := 0
var _lever_kick := 0.0
## Yalnız Cevdet Bey'de dolu (boss_cevdet.gd).
var act: BossCevdet
var _opened := -1


func _ready() -> void:
	add_to_group(&"cursor_boss")
	add_to_group(&"boss")
	add_to_group(&"boss_targets")
	position = Vector2(320, -48)
	z_index = 6
	CastArt.dress(_sprite, "boss")
	add_child(_sprite)
	_wings(false)
	if version() == 1:
		act = BossCevdet.new()
		act.setup(self)
		get_parent().add_child.call_deferred(act)
	for group in [SlopObject.GROUP, CodeBlock.GROUP]:
		for item: Node2D in get_tree().get_nodes_in_group(group):
			if not item.is_queued_for_deletion():
				_hold(item, Role.INTRO)


static func title(raging := false) -> String:
	return (RAGE_TITLES if raging else TITLES)[version()]


## Öfkelenince kıyafeti de değişir.
func sheet() -> String:
	return "boss_rage" if _wild() and _show <= SHOW[1] - 1.0 or phase == 2 else "boss"


func _wild() -> bool:
	return phase > 0


## Gardiyanlar yaşadıkça Boss'a hiçbir şey işlemez.
func shielded() -> bool:
	return _guards.any(func(guard: Variant) -> bool: return is_instance_valid(guard) and guard.hp > 0.0)


func aim_point() -> Vector2:
	return _cursor(Hazard.ARENA)


static func version() -> int:
	return mini(GameManager.prestige, LEGS.size() - 1)


func _set_face(face: Face) -> void:
	_sprite.frame = version() * _sprite.hframes + face


func _face() -> Face:
	if stun > 0.0 or _dying >= 0.0:
		return Face.DIZZY
	if _hurt > 0.0:
		return Face.HURT
	if _laugh > 0.0:
		return Face.LAUGH
	if _show > 0.0 or (_wild() and fmod(_clock, 3.4) < 2.6):
		return Face.ANGRY
	return Face.BLINK if fmod(_clock, 2.7) < 0.12 else Face.GRIN


func hp_ratio() -> float:
	return hp / max_hp


func _exit_tree() -> void:
	if is_instance_valid(act):
		act.queue_free()
	GameManager.boss_cinematic = false
	GameManager.drain_load = 1.0
	get_tree().call_group(&"hud", "seat", 0.0, 0.0)
	AudioManager.music.boss_phase = -1
	_release_all()
	Engine.time_scale = 1.0


func _wings(open: bool) -> void:
	_winged = open
	_sprite.scale = Vector2.ONE * BODY
	_set_face(Face.GRIN)


func _entrance(delta: float) -> void:
	var before := _intro
	_intro = minf(1.8, _intro + delta / maxf(0.01, Engine.time_scale))
	if _intro < 0.5:
		for slot in _slots:
			if is_instance_valid(slot.item):
				slot.item.global_position = slot.home + Vector2(roundf(sin(_intro * 96 + slot.home.x)), -5 * minf(1, _intro * 8))
		return
	if before < 0.5:
		_release_all()
		AudioManager.play_boss_intro()
	position.y = lerpf(-48, CENTER.y, pow(clampf((_intro - 0.66) / 0.54, 0, 1), 2))
	if before < 1.2 and _intro >= 1.2:
		(get_parent() as CockroachSpawner).hitstop(0.08)
		GameManager.request_screen_shake.emit(9, 0.32)
		GameManager.boss_landed.emit()
		GameManager.boss_named.emit(title())
		_card(INTROS[version()] if GameManager.boss_ease == 0 else ["LOSER DOG MODU: SANA ACIDIM, YARIM GELDIM", "OYNAMASAN DAHA IYIYDI MODU: UYKULU GELDIM"][GameManager.boss_ease - 1], [title()], Color("ffd43b"))
		AudioManager.music.boss_phase = 0
		_wings(true)
		_squash = 0.55
		_laugh = 1.4
		for i in 6:
			Art.burst(get_parent(), global_position + Vector2((i - 2.5) * 22, 30), Color("cdbb9a"), true)
		AudioManager.play_boss_cry()
		Art.burst(get_parent(), get_global_mouse_position(), CYAN, true)
		_report()
	_animate(delta)
	if _intro >= 1.8 and GameManager.no_parry_taunt_mode:
		GameManager.boss_banner.emit("", "PARRY ALMADAN MI GELDIN?! CLUELESS!")


func can_take_damage() -> bool:
	return GameManager.boss_active and hp > 0 and _intro >= 1.8 and _show <= 0.0 and not shielded() and not is_queued_for_deletion()


func _active(slot: MaterialSlot) -> bool:
	return is_instance_valid(slot.item) and not slot.item.is_queued_for_deletion() and slot.item.can_take_damage()


func _has(role: Role) -> bool:
	for slot in _slots:
		if slot.role == role and _active(slot):
			return true
	return false


func _state() -> String:
	if shielded():
		return "ONCE GARDIYANLARI KES!"
	if seated():
		return "BARINDA OTURUYOR: SOL UCA VUR!"
	if act != null and act.busy():
		return act.state()
	if stun > 0:
		return "SERSEMLEDI: VUR! x2.2"
	if _crack > 0:
		return "ZIRH CATLAK: VUR! x1.8"
	if _has(Role.SHELL):
		return "KALKAN"
	if _has(Role.CHARGE):
		return "HEDEFI KIR!"
	return ""


func _report() -> void:
	_last_state = _state()
	GameManager.boss_vitals.emit(hp / max_hp, "Faz %d / %s   %s" % [phase + 1, NAMES[version()][phase], _last_state], -1)


func take_damage(amount: float, bot := false, electric := false, parry := false, debug := false) -> void:
	if not can_take_damage():
		return
	var factor := 2.2 if stun > 0 else (1.8 if _crack > 0 else 1.0)
	var by_hand := not bot and not parry and not electric
	if by_hand:
		_kick = get_global_mouse_position().direction_to(global_position) * 9.0
		if _has(Role.SHELL):
			factor *= 0.35
			Art.burst(get_parent(), position, CYAN)
			AudioManager.play_electric_zap()
		else:
			AudioManager.play_hit()
	var dealt := amount * (1.0 if debug else factor)
	# Numara sürerken öfke kapısı bekler; yoksa bot hasarı onu yarıda keserdi.
	var gate: float = GATES[phase] + (0.01 if (_sit >= 0.0 or (act != null and act.busy())) and not debug else 0.0)
	hp = maxf(minf(hp, max_hp * gate), hp - dealt)
	_squash = maxf(_squash, 0.17 if by_hand else 0.05)
	if by_hand or parry:
		_hurt = 0.16
		_laugh = 0.0
	_number(dealt, by_hand, parry, factor > 1.0)
	if SettingsManager.get_value(&"flash"):
		_flash = 0.075
	if hp <= 0:
		_begin_death()
		return
	if phase < 2 and hp <= max_hp * GATES[phase]:
		_begin_show()
	_report()


# %50: öfke dönüşümü. %10: gardiyan çağrısı. Bu sırada ne can akar ne de Boss'a vurulur.
func _begin_show() -> void:
	_release_all()
	_halt()
	get_tree().call_group(BossHazard.GROUP, "queue_free")
	get_tree().call_group(&"raid_bullets", "queue_free")
	_wave = -1.0
	stun = 0.0
	_crack = 0.0
	phase += 1
	_show = SHOW[phase]
	_bag.clear()
	GameManager.boss_cinematic = true
	# Donusum boyunca sessizlik, patlama aninda yeni muzik.
	AudioManager.music.boss_phase = -1
	(get_parent() as CockroachSpawner).hitstop(0.12)
	AudioManager.play_boss_phase()
	var tint: Color = RAGE_TINTS[version()]
	if phase == 1:
		_card(RAGE_LINES[version()], [title(true)], tint)
	else:
		_card("CAN %10: OZEL GUVENLIK GELDI!", Guardian.names(version()), tint)


func _tick_show(delta: float) -> void:
	var before := _show
	_show -= delta
	var beat: float = SHOW[phase] - 1.0
	position = position.move_toward(Vector2(320, 140), 260 * delta)
	if phase == 1 and _show > beat:
		# Patlamadan önce giderek şiddetlenen titreme.
		var heat := inverse_lerp(SHOW[1], beat, _show)
		position += Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 5.0 * heat
		_squash = maxf(_squash, 0.25 * heat)
		if int(before * 9.0) != int(_show * 9.0):
			Art.burst(get_parent(), global_position + Vector2(randf_range(-50, 50), randf_range(-40, 40)), RAGE_TINTS[version()], true)
	if before > beat and _show <= beat:
		AudioManager.music.boss_phase = phase
		if phase == 1:
			CastArt.dress(_sprite, "boss_rage")
			_wings(true)
			_squash = 0.6
			for i in 3:
				(get_parent() as CockroachSpawner).shockwave(position, 150.0 + 110.0 * i, RAGE_TINTS[version()], 0.4 + 0.14 * i)
			GameManager.request_screen_shake.emit(15, 0.6)
			GameManager.boss_named.emit(title(true))
			AudioManager.play_rage_nova()
			AudioManager.play_boss_cry()
		else:
			_laugh = 1.2
			AudioManager.play_boss_cry()
			for i in 2:
				var guard := Guardian.new()
				guard.setup(self, i)
				_guards.append(guard)
				get_parent().add_child(guard)
	if _show <= 0.0:
		_show = 0.0
		GameManager.boss_cinematic = false
		_next = 0.5
		if phase == 1:
			(get_parent() as CockroachSpawner).summon(2 + GameManager.prestige)
		_report()


func _card(small: String, lines: PackedStringArray, tint: Color) -> void:
	var card := Card.new()
	card.setup(small, lines, tint)
	add_child(card)


func guard_down(guard: Node2D) -> void:
	_popup("%s ISTIFA ETTI!" % guard.title)
	if not shielded():
		_halt()
		_stagger(2.2)
		_popup("GARDIYAN KALMADI! SIMDI VUR!")
	_report()


## Admin: yaşayan gardiyanları öldürür, kaç tane olduğunu döndürür.
func debug_kill_guards() -> int:
	var killed := 0
	for guard in _guards:
		if is_instance_valid(guard) and guard.hp > 0.0:
			guard.die()
			killed += 1
	return killed


## Korunurken vurulunca boşa gittiğini gösterir.
func deny(point: Vector2) -> void:
	AudioManager.play_electric_zap()
	Art.burst(get_parent(), point, CYAN)
	_popup("ONCE GARDIYANLARI KES!")


func reflected(finisher: bool) -> void:
	for guard in _guards:
		if is_instance_valid(guard) and guard.can_take_damage():
			guard.take_damage(guard.max_hp * (0.7 if finisher else 0.45), false, false, true)
			return
	if not can_take_damage():
		return
	if seated():
		_launch()
		return
	for slot in _slots.duplicate():
		if slot.role == Role.SHELL:
			_release(slot)
	# Parry artik asil hasar degil, elle vurmak icin pencere acar.
	take_damage(max_hp * (0.04 if finisher else 0.022) * (1.0 + GameManager.stat("parry_power")), false, false, true)
	if hp <= 0:
		return
	if finisher:
		_stagger(3.0)
	else:
		_crack = 3.5
	_report()


func _stagger(seconds: float) -> void:
	stun = seconds
	_halt()
	AudioManager.play_boss_stun()
	GameManager.request_screen_shake.emit(5, 0.22)
	Art.burst(get_parent(), position, Color.GOLD, true)


func _hold(item: Node2D, role: Role, index := 0, count := 1) -> MaterialSlot:
	var slot := MaterialSlot.new()
	slot.item = item
	slot.role = role
	slot.index = index
	slot.count = count
	slot.home = item.global_position
	item.boss_held = true
	_slots.append(slot)
	return slot


func _release(slot: MaterialSlot, consume := false) -> void:
	_slots.erase(slot)
	var item := slot.item
	if not is_instance_valid(item) or item.is_queued_for_deletion():
		return
	item.boss_held = false
	item.modulate = Color.WHITE
	item.global_position = slot.home
	if consume:
		item.consume_material()


func _release_all() -> void:
	for slot in _slots.duplicate():
		_release(slot)
	GameManager.barrier_slow = false


func _pool(group: StringName, fresh := false) -> Array[Node2D]:
	var pool: Array[Node2D] = []
	for item: Node2D in get_tree().get_nodes_in_group(group):
		if item.boss_held or not item.can_take_damage():
			continue
		if fresh and ((item is CodeBlock and item.hp < item.max_hp) or (item is SlopObject and item.current_hp < item.max_hp)):
			continue
		pool.append(item)
	pool.sort_custom(func(a: Node2D, b: Node2D) -> bool:
		return global_position.distance_squared_to(a.global_position) < global_position.distance_squared_to(b.global_position))
	return pool


func _formation(role: Role) -> void:
	var pool := _pool(CodeBlock.GROUP, role == Role.HEAT)
	pool.append_array(_pool(SlopObject.GROUP, role == Role.HEAT))
	var count := mini(pool.size(), 2 if role == Role.SHELL else (4 if role == Role.BARRIER else 3))
	for i in count:
		_hold(pool[i], role, i, count)


# Eşya fırlatma: her Boss kendi eşyasını atar, uçuş biçimi raid_projectile.gd'dedir. Üçüncü eşya ağırdır.
func _throw(count: int) -> void:
	for i in count:
		_throws += 1
		_shots.append({"wait": 0.4 + (0.3 if _wild() else 0.45) * i, "offset": Vector2(56 if _throws % 2 else -56, 10), "fast": _wild(), "block": i > 0 and i % 2 == 0})


func _charge() -> void:
	var orbs := _pool(SlopObject.GROUP)
	var best := -1
	var target: Node2D
	for candidate in orbs:
		var density := 0
		for other in orbs:
			if candidate.global_position.distance_squared_to(other.global_position) < 90 * 90:
				density += 1
		if density > best:
			best = density
			target = candidate
	if target != null:
		_dash_from = global_position
		_hold(target, Role.CHARGE)


func near_barrier(point: Vector2) -> bool:
	for slot in _slots:
		if slot.role == Role.BARRIER and _active(slot):
			var d := (point - slot.item.global_position).abs()
			if d.x <= 24 and d.y <= 28:
				return true
	return false


func strike_material(point: Vector2) -> bool:
	for slot in _slots:
		if slot.role != Role.INTRO and _active(slot) and slot.item.try_strike(point):
			return true
	return false


func parry_wave(point: Vector2, radius: float) -> bool:
	if _wave < 0 or _wave_hit or absf(point.distance_to(_origin) - _wave) > radius:
		return false
	_wave = -1
	Art.burst(get_parent(), point, CYAN, true)
	return true


func _fire(start: Vector2, fast: bool, block: bool) -> void:
	var shot := RaidProjectile.new()
	get_parent().add_child(shot)
	shot.launch_boss(self, start, fast, block)
	_squash = maxf(_squash, 0.22)
	AudioManager.play_sniper_evade()


func _tick_slot(slot: MaterialSlot, delta: float) -> void:
	if not _active(slot):
		if slot.role == Role.CHARGE:
			_stagger(2.5)
		_release(slot)
		return
	slot.age += delta
	var item := slot.item
	var t := slot.age
	var offset := slot.index - (slot.count - 1) * 0.5
	match slot.role:
		Role.SHELL:
			var orbit := Vector2.from_angle(_clock * 2.2 + PI * slot.index) * 76
			item.global_position = slot.home.lerp(global_position + orbit, smoothstep(0, 0.35, t))
			if t >= 6.5:
				_release(slot)
		Role.CHARGE:
			global_position = _dash_from.lerp(slot.home + Vector2.UP * 22, smoothstep(0, 0.22, t))
			if t >= _fuse():
				_origin = slot.home
				_wave = 0.0
				_wave_hit = false
				_release(slot)
				AudioManager.play_boss_phase()
		Role.BARRIER:
			item.global_position = slot.home.lerp(CENTER + Vector2(offset * 48 + (150.0 * sin(t * 1.5) if _wild() else 0.0), 34.0 * sin(t * 2.3 + slot.index) if _wild() else 0.0), smoothstep(0, 0.35, t))
			if t >= 6.5:
				_release(slot)
		Role.HEAT:
			item.modulate = Color(2, 0.25, 0.25)
			if t >= _melt():
				Art.burst(get_parent(), item.global_position, RED, true)
				_release(slot, true)
				GameManager.screen_bitten.emit()
				GameManager.take_player_damage(GameManager.max_hp * 0.15)


# CHARGE ve HEAT için oyuncuya tanınan süre.
func _fuse() -> float:
	return 1.15 if _wild() else 1.52


func _melt() -> float:
	return 2.3 if _wild() else 3.0


func _process(delta: float) -> void:
	if not GameManager.is_gameplay_active() or not GameManager.boss_active:
		return
	queue_redraw()
	if _dying >= 0.0:
		if act != null and act.voting():
			act.tick(delta)
			_animate(delta)
			return
		_die(delta)
		return
	if _intro < 1.8:
		_entrance(delta)
		return
	_clock += delta
	hurt_lock = maxf(0, hurt_lock - delta)
	var cursor := get_global_mouse_position()
	if _last_cursor.is_finite():
		cursor_velocity = cursor_velocity.lerp((cursor - _last_cursor) / maxf(delta, 0.001), minf(1.0, delta * 9.0)).limit_length(520.0)
	_last_cursor = cursor
	if act != null:
		act.tick(delta)
		if not GameManager.boss_active:
			return
	_flash = maxf(0, _flash - delta)
	_crack = maxf(0, _crack - delta)
	_number_wait = maxf(0, _number_wait - delta)
	stun = maxf(0, stun - delta)
	_animate(delta)
	_tick_bar(delta)
	if _show > 0.0:
		_tick_show(delta)
		return
	for slot in _slots.duplicate():
		_tick_slot(slot, delta)
		if not GameManager.boss_active:
			return
	GameManager.barrier_slow = near_barrier(cursor)
	if _wave >= 0:
		_wave += (260 if _wild() else 190) * delta
		if not _wave_hit and _wave >= _origin.distance_to(BaseZone.CONTACT.get_center()):
			_wave_hit = true
			GameManager.screen_bitten.emit()
			GameManager.take_player_damage(GameManager.max_hp * 0.12)
			if not GameManager.boss_active:
				return
		if _wave > 740:
			_wave = -1
	if stun <= 0:
		_tick_attacks(delta)
	if _last_state != _state():
		_report()


# Hareketli saldirilari yarida keser.
func _halt() -> void:
	_moves.clear()
	_move = {}
	_shots.clear()
	_sit = -1.0
	_fling = -1.0
	GameManager.drain_load = 1.0
	if act != null:
		act.stop()


# ---------------------------------------------------------------- can barına oturma

func seated() -> bool:
	return _sit >= SIT_WARN


## Barın kalkık sol ucu.
func lever() -> Vector2:
	return Vector2(320, 13 + SIT_DROP * _bar) + Vector2(-106, 0).rotated(_tilt)


## Sol uca vuruş. true: vuruş bara gitti.
func strike_lever(point: Vector2) -> bool:
	if not seated() or point.distance_to(lever()) > 34.0:
		return false
	if not GameManager.consume_player_attack():
		return false
	_levers = _levers.filter(func(when: float) -> bool: return _clock - when < SIT_WINDOW)
	_levers.append(_clock)
	_lever_kick = 1.0
	_squash = maxf(_squash, 0.25)
	AudioManager.play_kes("snap", 0.7 + 0.2 * _levers.size())
	GameManager.player_slapped.emit(point, _levers.size() >= SIT_HITS)
	Art.burst(get_parent(), point, Color.GOLD, false, 8)
	if _levers.size() >= SIT_HITS:
		_launch()
	return true


# HOOP: bar kalkar, Rıfkı tavana çarpar, kafa üstü düşer.
func _launch() -> void:
	_halt()
	flings += 1
	_levers.clear()
	_fling = 0.0
	_tilt = -SIT_TILT * 1.6
	_hurt = FLING
	_popup("HOOP HOP HOP HOOOP!")
	AudioManager.play_sniper_evade()
	GameManager.request_screen_shake.emit(7.0, 0.25)


func _tick_sit(delta: float) -> void:
	var before := _sit
	_sit += delta
	var goal := Vector2(404, 13 + SIT_DROP - 38.0)
	if _sit < SIT_WARN:
		position = position.lerp(goal + Vector2(0, -26), minf(1.0, delta * 5.0))
		return
	if before < SIT_WARN:
		_squash = 0.5
		_laugh = SIT_TIME
		_levers.clear()
		GameManager.drain_load = SIT_DRAIN
		GameManager.request_screen_shake.emit(8.0, 0.25)
		AudioManager.play_end_task_slam()
		_popup("SOL UCA 3 KEZ VUR, FIRLASIN!")
	position = goal + Vector2(0, 9.0 + 1.5 * sin(_clock * 5.0))
	if before < SIT_WARN + 2.6 and _sit >= SIT_WARN + 2.6:
		_popup(SIT_LINES.pick_random())
	if _sit >= SIT_WARN + SIT_TIME:
		_sit = -1.0
		GameManager.drain_load = 1.0
		_laugh = 0.0


func _tick_fling(delta: float) -> void:
	var before := _fling
	_fling += delta
	var t := _fling / FLING
	if t < 0.4:
		position.y = lerpf(position.y, -14.0, minf(1.0, delta * 16.0))
	else:
		position.y = lerpf(-14.0, 176.0, pow((t - 0.4) / 0.6, 2.0))
	position.x = move_toward(position.x, 320.0, 150.0 * delta)
	_sprite.rotation = PI * minf(1.0, t * 2.2)
	if before / FLING < 0.4 and t >= 0.4:
		GameManager.request_screen_shake.emit(6.0, 0.15)
		AudioManager.play_end_task_slam()
	if t < 1.0:
		return
	_fling = -1.0
	(get_parent() as CockroachSpawner).shockwave(position, 110, Color("ffcf8a"), 0.3)
	take_damage(max_hp * SIT_HURT, false, false, true, true)
	if _show <= 0.0 and hp > 0.0:
		_stagger(3.0)
	_report()


func _tick_bar(delta: float) -> void:
	_bar = move_toward(_bar, 1.0 if _sit >= 0.0 else 0.0, delta * (1.6 if _sit >= 0.0 else 3.0))
	_lever_kick = maxf(0.0, _lever_kick - delta * 5.0)
	_tilt = lerpf(_tilt, SIT_TILT - 0.07 * _lever_kick if seated() else 0.0, minf(1.0, delta * 9.0))
	if version() == 0:
		get_tree().call_group(&"hud", "seat", SIT_DROP * _bar, _tilt if _bar > 0.0 else 0.0)


# Oturmadan önce barın üstüne gölgesi düşer; otururken can damlar, sol uçta ok ve sayaç durur.
func _draw_seat() -> void:
	if _sit < 0.0:
		return
	if not seated():
		draw_set_transform(to_local(Vector2(404, 13 + SIT_DROP * _bar)), 0, Vector2(1, 0.3))
		draw_circle(Vector2.ZERO, 20.0 + 26.0 * _sit / SIT_WARN, Color(0.05, 0.02, 0.08, 0.6))
		draw_set_transform(Vector2.ZERO)
		return
	var edge := to_local(Vector2(320, 13 + SIT_DROP) + Vector2(114, 4).rotated(_tilt))
	for i in 5:
		var fall := fmod(_clock * 1.3 + i * 0.2, 1.0)
		draw_circle(edge + Vector2(sin(i * 5.0) * 7.0, 90.0 * fall * fall), 3.4 * (1.0 - fall) + 1.0, RetroUI.ACCENT_GREEN)
	var tip := to_local(lever()) + Vector2(0, -16.0 - 5.0 * absf(sin(_clock * 7.0)))
	for grow: float in [3.0, 0.0]:
		draw_colored_polygon(PackedVector2Array([tip + Vector2(0, grow), tip + Vector2(-10 - grow, -13 - grow * 0.5), tip + Vector2(10 + grow, -13 - grow * 0.5)]), RetroUI.INK_BLACK if grow > 0.0 else Color.GOLD)
	var struck := _levers.filter(func(when: float) -> bool: return _clock - when < SIT_WINDOW).size()
	for i in SIT_HITS:
		var pip := to_local(lever()) + Vector2(-14 + i * 14, 20)
		draw_circle(pip, 5.5, RetroUI.INK_BLACK)
		draw_circle(pip, 4.0, Color.GOLD if i < struck else Color("5a5370"))


# Hasar sayisi: elle vurus buyuk, bot vuruslari kucuk ve seyrek.
func _number(amount: float, by_hand: bool, parry: bool, hot: bool) -> void:
	if not by_hand and not parry:
		if _number_wait > 0.0:
			return
		_number_wait = 0.18
	var label := Label.new()
	label.text = "-%d" % ceili(amount)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", 26 if parry else ((22 if hot else 17) if by_hand else 10))
	label.add_theme_constant_override("outline_size", 5)
	label.modulate = CYAN if parry else ((Color("ffd43b") if hot else Color.WHITE) if by_hand else Color("8fd8ff"))
	label.z_index = 9
	get_parent().add_child(label)
	label.position = position + Vector2(randf_range(-46, 26), randf_range(-66, -40))
	var tween := label.create_tween()
	tween.tween_property(label, "position:y", label.position.y - (30 if by_hand else 16), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.2).set_delay(0.35)
	tween.tween_callback(label.queue_free)
	if by_hand:
		GameManager.request_screen_shake.emit(3.4 if hot else 2.0, 0.1)
		Art.burst(get_parent(), get_global_mouse_position(), Color("ffd43b") if hot else Color("d08a55"), hot, 7)


func _popup(message: String) -> void:
	GameManager.boss_banner.emit("", message)


## Nefes alma, yürürken yana yatma, her darbede yaylanma ve şarjda iz.
func _animate(delta: float) -> void:
	var speed := (position.x - _last_x) / maxf(delta, 0.001)
	_last_x = position.x
	_lean = lerpf(_lean, clampf(speed / 420.0, -0.3, 0.3), minf(1.0, delta * 7.0))
	_stride += delta * (4.0 + minf(absf(speed), 300.0) * 0.07)
	_squash = move_toward(_squash, 0.0, delta * 1.5)
	_hurt = maxf(0.0, _hurt - delta)
	_laugh = maxf(0.0, _laugh - delta)
	_set_face(_face())
	var bounce := _squash * cos(_squash * 26.0)
	# Saldiridan hemen once geriler: ne geldigini goremesen de geldigini gorursun.
	var gather := clampf(1.0 - _next / WINDUP, 0.0, 1.0) if stun <= 0 and _move.is_empty() else 0.0
	_kick = _kick.lerp(Vector2.ZERO, minf(1.0, delta * 14.0))
	var breath := 0.035 * sin(_clock * 4.2) + 0.2 * gather + (0.05 * sin(_clock * 34.0) if _laugh > 0.0 else 0.0)
	_sprite.scale = Vector2(1.0 + bounce + breath, 1.0 - bounce - breath) * BODY
	_sprite.position = _kick + Vector2(randf_range(-2, 2) if _flash > 0 or gather > 0.0 else 0.0, -absf(sin(_stride)) * 3.0)
	if stun > 0:
		_sprite.rotation = lerp_angle(_sprite.rotation, 0.34 * sin(_clock * 5.0), minf(1.0, delta * 12))
	else:
		_sprite.rotation = lerp_angle(_sprite.rotation, _lean + 0.04 * sin(_clock * 5), minf(1.0, delta * 14))
	var rage := 1.0 + (0.35 * (0.5 + 0.5 * sin(_clock * 11)) if _wild() else 0.0)
	_sprite.modulate = Color(4, 4, 4) if _flash > 0 else (Color("ffba63") if _crack > 0 else Color(rage + 0.8 * gather, 1.0 + 0.3 * gather, 1))
	if _has(Role.CHARGE) and stun <= 0:
		_trail.append(global_position)
	if _trail.size() > 6 or (not _has(Role.CHARGE) and not _trail.is_empty()):
		_trail.pop_front()


func _begin_death() -> void:
	_release_all()
	_dying = 0.0
	_wave = -1.0
	GameManager.boss_dying = true
	AudioManager.play_boss_stun()
	GameManager.boss_vitals.emit(0.0, "YANIT VERMIYOR", -1)
	_popup("%s YANIT VERMIYOR..." % title())
	if act != null:
		act.vote()
	for shot in get_tree().get_nodes_in_group(&"raid_bullets"):
		shot.queue_free()


func _die(delta: float) -> void:
	_dying += delta
	_boom -= delta
	_stride += delta * 26.0
	var t := clampf(_dying / 1.7, 0.0, 1.0)
	_sprite.position = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * (2.0 + 9.0 * t)
	_sprite.rotation += delta * (1.0 + 14.0 * t * t)
	_sprite.scale = Vector2.ONE * BODY * (1.0 + 0.5 * t * absf(sin(_dying * 18)))
	_sprite.modulate = Color.WHITE.lerp(Color(5, 5, 5), t)
	_set_face(Face.DIZZY)
	if _boom <= 0.0:
		_boom = 0.2 - 0.12 * t
		Art.burst(get_parent(), global_position + Vector2(randf_range(-52, 52), randf_range(-40, 40)), [Color.GOLD, RED, CYAN].pick_random(), true)
		GameManager.request_screen_shake.emit(3.0 + 6.0 * t, 0.14)
	if t < 1.0:
		return
	for i in 14:
		Art.burst(get_parent().get_parent(), global_position + Vector2.from_angle(i * TAU / 14) * (24 + 14 * (i % 3)), [Color.GOLD, Color.WHITE, RED][i % 3], true)
	(get_parent() as CockroachSpawner).shockwave(position, 330, Color.WHITE, 0.6)
	GameManager.request_screen_shake.emit(16, 0.7)
	GameManager.defeat_boss()


func _draw_wings() -> void:
	var flap := sin(_clock * 26.0) * (0.5 if stun <= 0 else 0.1)
	for side: int in [-1, 1]:
		draw_set_transform(_sprite.position + Vector2(side * 26, -8), _sprite.rotation + side * (flap - 0.35), Vector2(side, 1))
		CastArt.stamp(self, "wing", 0, 0, 1.0, Color(1, 1, 1, 0.92), Vector2(30, -6))
	draw_set_transform(Vector2.ZERO)


# AGI: arkasında dönen kutsal ışık.
func _draw_rays() -> void:
	for i in 12:
		var a := _clock * 0.8 + i * TAU / 12
		draw_colored_polygon(PackedVector2Array([Vector2(0, -20), Vector2(0, -20) + Vector2.from_angle(a) * 92, Vector2(0, -20) + Vector2.from_angle(a + 0.24) * 92]), Color(1, 0.85, 0.4, 0.22))


# Altı bacak, ucunda terlik. Gövdenin altından çıkar, adımı _stride belirler.
func _draw_legs() -> void:
	var ink := RetroUI.INK_BLACK
	var shell: Color = LEGS[version()]
	for side: int in [-1, 1]:
		for i in 3:
			var swing := sin(_stride * 2.0 + i * 2.1 + (PI if side > 0 else 0.0))
			var hip := Vector2(side * 32, -4 + i * 14).rotated(_sprite.rotation) + _sprite.position
			var foot := Vector2(side * (60 - i * 7 + 5 * swing), 6 + i * 21 + 6 * swing)
			if stun > 0 or _dying >= 0.0:
				foot = hip + Vector2(side * 28, -20 + 14 * swing)
			var knee := hip.lerp(foot, 0.5) + Vector2(side * 5, -11 - 4 * swing)
			var leg := PackedVector2Array([hip, knee, foot])
			draw_polyline(leg, RetroUI.STICKER, 11)
			draw_circle(knee, 5.5, RetroUI.STICKER)
			draw_rect(Rect2(foot + Vector2(-9 if side < 0 else -5, -4), Vector2(14, 9)), RetroUI.STICKER)
			draw_polyline(leg, ink, 7)
			draw_circle(knee, 3.5, ink)
			draw_polyline(leg, shell, 4)
			draw_circle(knee, 2, shell)
			draw_rect(Rect2(foot + Vector2(-7 if side < 0 else -3, -2), Vector2(10, 5)), ink)
			draw_rect(Rect2(foot + Vector2(-6 if side < 0 else -2, -1), Vector2(8, 3)), RetroUI.SHIELD_BLUE)


func _tick_attacks(delta: float) -> void:
	for shot in _shots.duplicate():
		shot.wait -= delta
		if shot.wait <= 0.0:
			_shots.erase(shot)
			_fire(global_position + shot.offset, shot.fast, shot.block)
	if _sit >= 0.0:
		_tick_sit(delta)
		return
	if _fling >= 0.0:
		_tick_fling(delta)
		return
	if act != null and act.busy():
		position = position.move_toward(act.seat(), 230.0 * delta)
		return
	if not _has(Role.CHARGE) and not _tick_moves(delta):
		var goal := Vector2(320 + sin(_clock * 0.85) * (180 if _wild() else 116), 120 + cos(_clock * 1.6) * 24)
		position = position.move_toward(goal, (190 if _wild() else 104) * delta)
	if GameManager.no_parry_taunt_mode:
		_penalty -= delta
		if _penalty <= 0:
			_penalty = 7.5
			for i in 3:
				_fire(global_position + Vector2((i - 1) * 54, -i * 24), false, false)
	if not _moves.is_empty() or not _move.is_empty() or _has(Role.CHARGE):
		return
	_next -= delta * (1.0 + 0.05 * GameManager.prestige)
	if _next > 0.0:
		return
	_next = PACE[phase]
	_laugh = 0.6
	# Gardiyanlar dövüşürken Boss arkadan yalnızca eşya fırlatır.
	if shielded():
		_next = 3.0
		_throw(1)
		return
	if _bag.is_empty():
		_bag = KITS[version()].duplicate()
		_bag.shuffle()
		if _bag.back() == _last_attack:
			_bag.reverse()
		for trick: String in TRICKS:
			if trick in _bag:
				_bag.erase(trick)
				if phase == TRICKS[trick]:
					_bag.insert(_bag.size() if _opened != phase else randi_range(0, _bag.size() - 1), trick)
		_opened = phase
	_last_attack = _bag.pop_back() if not _bag.is_empty() else "throw"
	if CAPTIONS.has(_last_attack):
		_popup(CAPTIONS[_last_attack][int(_wild())])
	_attack(_last_attack)


## Sirayla oynatilan sicrama ve atilmalar. true: bu karede konumu bu belirledi.
func _tick_moves(delta: float) -> bool:
	if _move.is_empty():
		if _moves.is_empty():
			return false
		_move = _moves.pop_front()
		_move.from = position
		_move.age = 0.0
		if _move.has("slam"):
			_move.to = _cursor(Rect2(70, 84, 500, 176))
			_hazard(Hazard.Kind.BLAST, _move.to, 0.0).warn = _move.time
	_move.age += delta
	var t := clampf(_move.age / _move.time, 0.0, 1.0)
	position = (_move.from as Vector2).lerp(_move.to, smoothstep(0, 1, t)) + Vector2.UP * sin(PI * t) * float(_move.get("arc", 0.0))
	if t >= 1.0:
		if _move.has("slam"):
			_squash = 0.5
			if _wild():
				for i in 4:
					var crumb := _hazard(Hazard.Kind.BLAST, position + Vector2.from_angle(PI / 4 + i * PI / 2) * 74.0)
					crumb.radius = 33
					crumb.warn = 0.45
			(get_parent() as CockroachSpawner).shockwave(position, 80, Color("ffcf8a"), 0.3)
		_move = {}
	return true


func _cursor(bounds: Rect2) -> Vector2:
	return get_global_mouse_position().clamp(bounds.position, bounds.end)


func _hazard(kind: Hazard.Kind, point: Vector2, delay := 0.0) -> BossHazard:
	var hazard := BossHazard.new()
	hazard.setup(kind, self, point, delay)
	if _wild():
		hazard.warn *= 0.72
		hazard.hurt = 0.105
	get_parent().add_child(hazard)
	return hazard


func _beam(offset: float, spin: float, seconds: float, flip := false) -> void:
	var ray := _hazard(Hazard.Kind.BEAM, position)
	ray.angle = global_position.angle_to_point(get_global_mouse_position()) + offset
	ray.spin = spin
	ray.flip = flip
	ray.warn = 0.8 if _wild() else 1.05
	ray.live = seconds
	ray.hurt = 0.07


func _wall(way: Vector2, delay: float) -> void:
	var start := Vector2(320, 180) - way.normalized() * (340.0 if way.y == 0.0 else 150.0)
	var wall := _hazard(Hazard.Kind.WALL, start, delay)
	wall.velocity = way
	wall.gap_half = 30.0 if _wild() else 38.0
	wall.gap = randf_range(105, 275) if way.y == 0.0 else randf_range(110, 530)


# Takvim: kutuların çoğu dolu, birkaçı boş.
func _calendar(free: int, delay: float) -> void:
	var cells := range(12)
	cells.shuffle()
	for cell: int in cells.slice(free):
		var box := _hazard(Hazard.Kind.CELL, Hazard.ARENA.position + Vector2(75 + 150 * (cell % 4), 41 + 83 * floori(cell / 4.0)), delay)
		box.warn = 1.0 if _wild() else 1.45
		box.caption = ["TOPLANTI", "1:1", "SUNUM", "RETRO"][cell % 4]
		box.live = 0.45


# Bir hat boyunca atılır, geçtiği yer sırayla patlar.
func _dash(from: Vector2, to: Vector2, delay: float) -> void:
	var speed := 0.6 if _wild() else 0.95
	_moves.append({"to": from, "time": 0.32 if _wild() else 0.5})
	_moves.append({"to": to, "time": speed})
	for i in 5:
		var bomb := _hazard(Hazard.Kind.BLAST, from.lerp(to, 0.1 + 0.2 * i) + Vector2(0, 24 if i % 2 else -24), delay + 0.12 * i)
		bomb.radius = 50
		bomb.warn = 0.6 if _wild() else 0.85


func _net(delay: float) -> void:
	var nodes: Array[Vector2] = [aim_point()]
	for i in 7 if _wild() else 6:
		nodes.append(Vector2(randf_range(40, 600), randf_range(80, 300)))
	var net := _hazard(Hazard.Kind.NET, Vector2.ZERO, delay)
	for i in nodes.size():
		for hop: int in [1, 2]:
			net.points.append(nodes[i])
			net.points.append(nodes[(i + hop) % nodes.size()])
	net.warn = 0.85 if _wild() else 1.2
	net.live = 0.5
	net.tint = CYAN


func _attack(id: String) -> void:
	var wild := _wild()
	var aim := aim_point()
	_next = PACE[phase]
	match id:
		"throw":
			_throw(5 if wild else 3)
			return
		# ---- Rıfkı
		"sit":
			_sit = 0.0
			return
		"stomp":
			for i in 4 if wild else 3:
				_moves.append({"slam": true, "time": 0.62 if wild else 0.88, "arc": 74.0})
		"trash":
			var ways := [Vector2.RIGHT, Vector2.DOWN, Vector2(-1, 1), Vector2.LEFT, Vector2(1, 1)] if wild else [Vector2.RIGHT, Vector2.LEFT]
			for i in 8 if wild else 5:
				var bag := _hazard(Hazard.Kind.ROLLER, aim, (0.24 if wild else 0.42) * i)
				bag.velocity = (ways[i % ways.size()] as Vector2).normalized() * (560.0 if wild else 390.0)
				bag.track = 0.55
				bag.lead = 0.2 if wild else 0.0
				bag.tint = Color("a9c45a")
		"spray":
			for i in 13 if wild else 8:
				var puff := _hazard(Hazard.Kind.BLAST, aim, (0.2 if wild else 0.32) * i)
				puff.track = 0.4
				puff.lead = 0.3 if wild and i % 2 else 0.0
				puff.radius = 44 if wild else 40
				puff.warn = 0.46 if wild else 0.65
				puff.tint = Color("8fdc4a")
		"charge":
			_charge()
		# ---- Cevdet Bey
		"columns":
			for i in 7 if wild else 5:
				var bar := _hazard(Hazard.Kind.LANE, aim if i % 2 == 0 else Vector2(wrapf(aim.x + 128.0 * i, 40, 600), aim.y), (0.24 if wild else 0.32) * i)
				bar.angle = [PI / 2, 0.0, PI / 4, -PI / 4][i % 4] if wild else PI / 2
				bar.radius = 26 if wild else 34
				bar.track = 0.35 if i % 2 == 0 else 0.0
				bar.lead = 0.15 if wild else 0.0
				bar.caption = "KPI"
		"meeting":
			act.call_meeting()
			return
		"layoff":
			if act.fire():
				return
			# Kovulacak kartı olmayan oyuncuya eski duvarlar gelir.
			var way := -1.0 if randf() < 0.5 else 1.0
			_wall(Vector2(way * (235.0 if wild else 175.0), 0), 0.0)
			_wall(Vector2(-way * (235.0 if wild else 175.0), 0), 1.2 if wild else 2.4)
			if wild:
				_wall(Vector2(0, 120), 2.3)
			_next += 1.0
		"calendar":
			_calendar(3 if wild else 4, 0.0)
			if wild:
				_calendar(3, 1.25)
		# ---- Hasan
		"files":
			var lane := randf_range(0, 90)
			for i in 8 if wild else 5:
				var file := _hazard(Hazard.Kind.FILE, Vector2(70 + fmod(lane + i * 187.0, 500.0), 70), (0.3 if wild else 0.38) * i)
				if wild and i % 3 != 0:
					# Öfkelenince yanlardan prize doğru çapraz uçar.
					file.position = Vector2(24 if i % 3 == 1 else 616, randf_range(80, 210))
					file.velocity = file.position.direction_to(BaseZone.CONTACT.get_center()) * 78.0
		"dash":
			var side := -1.0 if randf() < 0.5 else 1.0
			var low := clampf(aim.y, 100, 260)
			_dash(Vector2(320 - side * 250, low), Vector2(320 + side * 250, low), 0.35)
			if wild:
				_dash(Vector2(320 + side * 230, 90), Vector2(320 - side * 230, 265), 1.15)
				_dash(Vector2(aim.x, 85), Vector2(aim.x, 270), 2.05)
		"barrier":
			_formation(Role.BARRIER)
			for i in 4 if wild else 2:
				var strip := _hazard(Hazard.Kind.LANE, aim, 0.7 * i)
				strip.angle = randf_range(-0.6, 0.6) + (PI / 2 if wild and i % 2 else 0.0)
				strip.radius = 20
				strip.track = 0.5
				strip.tint = Color("54ddff")
				strip.caption = "ENGELLENDI"
		"virus":
			for i in 6 if wild else 4:
				var bug := _hazard(Hazard.Kind.SEEKER, position + Vector2.from_angle(i * TAU / (6 if wild else 4)) * 62.0, 0.22 * i)
				bug.spin = 205.0 if wild else 145.0
				bug.tint = Color("7dff5a")
		# ---- IV. Hamam
		"beam":
			var turn := -1.0 if randf() < 0.5 else 1.0
			_beam(-turn * 0.9, turn * (1.0 if wild else 0.85), 2.8 if wild else 2.3, wild)
			if wild:
				_beam(-turn * 0.9 + PI * 0.66, turn, 2.8, true)
		"clones":
			var spots := [Vector2(150, 150), Vector2(320, 120), Vector2(490, 150)]
			if wild:
				spots.append_array([Vector2(230, 235), Vector2(410, 235)])
			spots.shuffle()
			Art.burst(get_parent(), global_position, Color("ff8bd8"), true)
			position = spots[0]
			_last_x = position.x
			for i in spots.size() - 1:
				_hazard(Hazard.Kind.CLONE, spots[i + 1]).warn = 0.0
				if wild:
					# Sahteler de tükürür: her biri imlece doğru bir köpük yollar.
					var spit := _hazard(Hazard.Kind.ROLLER, spots[i + 1], 0.5 + 0.45 * i)
					spit.velocity = (spots[i + 1] as Vector2).direction_to(aim) * 380.0
					spit.radius = 17
					spit.prop = 2
					spit.tint = Color("ff8bd8")
			AudioManager.play_sniper_evade()
		"rain":
			for i in 15 if wild else 10:
				var drop := _hazard(Hazard.Kind.BLAST, aim if i % 3 == 0 else Vector2(randf_range(50, 590), randf_range(85, 290)), (0.13 if wild else 0.2) * i)
				drop.radius = 46
				drop.track = 0.3 if i % 3 == 0 else 0.0
				drop.tint = Color("c45dff")
		"ring":
			for i in 4 if wild else 2:
				var ring := _hazard(Hazard.Kind.RING, position, (0.75 if wild else 1.3) * i)
				ring.spin = 215.0 if wild else 155.0
				ring.gap = position.angle_to_point(aim) + randf_range(-0.8, 0.8)
				ring.gap_half = 0.3 if wild else 0.4
				ring.tint = Color("ff8bd8")
		# ---- AGI
		"safe":
			var ring := _hazard(Hazard.Kind.SAFE, Vector2(640 - clampf(aim.x, 130, 510), randf_range(120, 240)))
			ring.radius = 50 if wild else 60
			ring.warn = 1.5 if wild else 1.55
			ring.live = 0.6 if wild else 0.45
			ring.hurt = 0.16
			if wild:
				ring.velocity = Vector2.from_angle(randf() * TAU) * 95.0
		"net":
			_net(0.0)
			if wild:
				_net(1.0)
		"echo":
			for i in 2 if wild else 1:
				var ghost := _hazard(Hazard.Kind.ECHO, aim)
				ghost.lag = (0.65 + 0.6 * i) if wild else 1.0
				ghost.warn = ghost.lag
				ghost.live = 6.0 if wild else 5.0
				ghost.tint = Color("ff5ad0") if i else CYAN
		"heat":
			_formation(Role.HEAT)
	# Öfkeliyken hamlenin üstüne bir de eşya biner.
	if wild:
		_throw(1)
		_shots.back().wait = 1.1


# Öfke formu: arkasında Boss'un kendi renginde alevler.
func _draw_fury() -> void:
	var tint: Color = RAGE_TINTS[version()]
	for ring: Array in [[78.0, 0.35], [58.0, 0.6]]:
		var flame := PackedVector2Array()
		for i in 36:
			var tall: float = ring[0] + (13.0 * sin(_clock * 13.0 + i * 2.4) + 9.0 if i % 2 else -9.0)
			flame.append(Vector2.from_angle(i * TAU / 36) * tall + Vector2(0, -8))
		draw_colored_polygon(flame, Color(tint, ring[1]))


# Gardiyanlardan Boss'a uzanan koruma bağı.
func _draw_shield() -> void:
	var glow := 0.55 + 0.35 * sin(_clock * 8.0)
	draw_circle(Vector2.ZERO, 66, Color(CYAN, 0.13))
	for i in 6:
		draw_arc(Vector2.ZERO, 66, _clock + i * TAU / 6, _clock + (i + 0.75) * TAU / 6, 8, Color(CYAN, glow), 4)
	for guard in _guards:
		if is_instance_valid(guard):
			var end := to_local(guard.global_position)
			draw_dashed_line(end.normalized() * 66.0, end, Color(CYAN, glow), 3, 7)


func _draw() -> void:
	if _intro >= 0.5 and _intro < 1.2:
		var reach := 125 * smoothstep(0.5, 0.92, _intro)
		for side in [-1, 1]:
			var tip := Vector2(side * 47, reach - position.y)
			draw_polyline(PackedVector2Array([Vector2(side * 14, -position.y), tip - Vector2(side * 16, 30), tip]), Color("120d21"), 5)
			draw_rect(Rect2(tip - Vector2.ONE * 3, Vector2(6,6)), RED)
	if _intro < 0.5:
		return
	var shadow := Vector2(0, 48 + maxf(0, 180 - position.y) * (1.0 if _intro < 1.2 else 0.0))
	draw_set_transform(shadow, 0, Vector2(1, 0.22))
	draw_circle(Vector2.ZERO, 62, Color(0.08, 0.05, 0.11, 0.5))
	draw_set_transform(Vector2.ZERO)
	for i in _trail.size():
		CastArt.stamp(self, sheet(), Face.LAUGH, version(), BODY, Color(1, 0.3, 0.3, 0.08 + 0.06 * i), to_local(_trail[i]))
	if _wild():
		_draw_fury()
	if _winged:
		_draw_wings()
	if version() == 4:
		_draw_rays()
	_draw_legs()
	if _wave >= 0:
		draw_arc(to_local(_origin), _wave, 0, TAU, 120, RED, 4)
		draw_arc(to_local(_origin), _wave + 3, 0, TAU, 120, Color("ffe1a6"), 1)
	if _has(Role.SHELL):
		draw_arc(Vector2.ZERO, 62, 0, TAU, 32, Color("7bdeff99"), 2)
	if stun > 0 or _crack > 0:
		for i in 5:
			var star := Vector2.from_angle(_clock * 4 + i * TAU / 5) * Vector2(38, 10)
			draw_rect(Rect2(star + Vector2.UP * 56, Vector2(5,5)), Color.GOLD)
	# Fırlatmadan önce eşya elinde büyür.
	for shot in _shots:
		if shot.wait < 0.4:
			var grow := 1.0 - clampf(shot.wait / 0.4, 0.0, 1.0)
			draw_set_transform(shot.offset, -1.2 * grow * signf(shot.offset.x), Vector2.ONE * (0.4 + 0.6 * grow) * (1.35 if shot.block else 1.0))
			CastArt.stamp(self, "boss_item", 0, version(), 0.8)
			draw_set_transform(Vector2.ZERO)
	_draw_seat()
	if shielded():
		_draw_shield()
	for slot in _slots:
		if not _active(slot):
			continue
		var p := to_local(slot.item.global_position)
		match slot.role:
			Role.SHELL:
				draw_arc(p, 16, 0, TAU, 16, CYAN, 2)
			Role.CHARGE:
				var f := clampf((slot.age - 0.22) / (_fuse() - 0.22), 0, 1)
				draw_arc(p, 16 + 54 * f, 0, TAU, 48, Color.YELLOW.lerp(RED, f), 3)
				draw_arc(p, 14, 0, TAU, 16, Color.YELLOW, 2)
			Role.BARRIER:
				draw_rect(Rect2(p - Vector2(24,28), Vector2(48,56)), Color("54ddff21"))
				for side in [-1, 1]:
					var a := p + Vector2(side * 10, 0)
					draw_polyline(PackedVector2Array([a, a + Vector2(side * 6, sin(_clock * 43) * 6), a + Vector2(side * 14,0)]), CYAN, 2)
			Role.HEAT:
				draw_arc(p, 17, -PI / 2, TAU * (1 - slot.age / _melt()) - PI / 2, 36, RED, 3)
				draw_string(ThemeDB.fallback_font, p + Vector2(-4,-20), str(ceili(_melt() - slot.age)), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)
