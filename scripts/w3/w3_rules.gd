class_name W3Rules
extends RefCounted
## FARKLI KAYDET'in bütün kuralları burada durur.
## Yeni kural: LIST'e bir satır + aşağıya "_<kural>_<olay>" adında bir işlev. Yeni oda: MIXES'e satırlar.
## Olaylar: removed(room, null) kural sökülünce, left(room, null) oyuncu odadan çıkınca, spawned(prey), tick(room, delta), hurt(prey, amount), died(prey, value), boss(boss, delta), boss_hurt(boss, amount)

const LIST: Dictionary[String, Dictionary] = {
	"yuvarla": {"name": "YUVARLA", "file": "yuvarla.dll", "tint": Color("ff9a3c"), "icon": 0, "text": "Ölen av yere yapışır, top olur. Top öbürlerini ezer. Topa vur!"},
	"buyume": {"name": "BÜYÜME", "file": "buyume.sys", "tint": Color("7ee05a"), "icon": 1, "text": "Bekleyen av şişer. Büyüğü değerlidir ama çarpınca uçurur."},
	"tekrar": {"name": "TEKRAR", "file": "tekrar(1).bat", "tint": Color("6fd6ff"), "icon": 2, "text": "Ölen av bir saniye sonra hayalet olup bir daha ölür. Bir daha öder."},
	"bulasma": {"name": "BULAŞMA", "file": "bulasma.vbs", "tint": Color("c77dff"), "icon": 3, "text": "Vurduğun av çürür. Ölünce hastalığı yanındakilere sıçrar."},
	"kavga": {"name": "KAVGA", "file": "dll_cakismasi.err", "tint": Color("ff5c5c"), "icon": 5, "text": "Çarpışan iki av dövüşür. Kazanan ganimeti yutar, irileşir, sana da vurur."},
}

## "oda+kural": ad, şaka, yavru gelirine katkı.
const MIXES: Dictionary[String, Dictionary] = {
	"otlak+buyume": {"name": "GÖBEKLİ KISAYOL", "joke": "Kısayoldu, uzadı.", "auto": 0.9},
	"otlak+tekrar": {"name": "KISAYOLUN KISAYOLU", "joke": "Nereye gittiğini o da bilmiyor.", "auto": 0.7},
	"otlak+bulasma": {"name": "KISAYOL VİRÜSÜ", "joke": "USB bellekten bulaşmış.", "auto": 1.1},
	"bahce+yuvarla": {"name": "REKLAM YUMAĞI", "joke": "Kapatınca toplanıp geri geliyor.", "auto": 1.0},
	"bahce+tekrar": {"name": "KAPANMAYAN PENCERE", "joke": "Kapatmak istediğine emin misin? Peki şimdi?", "auto": 1.2},
	"bahce+bulasma": {"name": "TOPLU ÇEREZ İZNİ", "joke": "Birini kabul edince hepsini kabul ettin.", "auto": 0.8},
	"selale+yuvarla": {"name": "İNDİRME ÇIĞI", "joke": "Kota bitti, dağ indi.", "auto": 0.8},
	"selale+buyume": {"name": "4K SÜRÜMÜ", "joke": "Aynı film, 90 GB daha.", "auto": 1.3},
	"selale+bulasma": {"name": "KEYGEN GRİBİ", "joke": "Arkada müzik çalıyor, kapanmıyor.", "auto": 1.0},
	"zip+yuvarla": {"name": "ZIP İÇİNDE ZIP", "joke": "İçinden zip çıktı. Onun içinden de.", "auto": 0.9},
	"zip+buyume": {"name": "ZIP BOMBASI", "joke": "42 KB. Açma. AÇMA DEDİM.", "auto": 1.1},
	"zip+tekrar": {"name": "SON (2) GERÇEK SON.ZIP", "joke": "Bu son. Gerçekten. Bundan sonra yok.", "auto": 1.4},
	"galeri+yuvarla": {"name": "KOLAJ TOPAĞI", "joke": "İçinde yirmi el, üç burun ve bir at ayağı var.", "auto": 1.3},
	"galeri+buyume": {"name": "YÜKSEK ÇÖZÜNÜRLÜK (8K)", "joke": "Detay arttıkça korku da artıyor.", "auto": 1.4},
	"galeri+tekrar": {"name": "SÜRÜM (2) SON_DUZELTME.JPG", "joke": "Her kayıtta biraz daha çamurlaştı.", "auto": 1.3},
	"galeri+bulasma": {"name": "STİL KOPYALAMA", "joke": "Aynı komutla kırk resim çizmişler.", "auto": 1.4},
	"tuval+yuvarla": {"name": "BOYA KÜRESİ", "joke": "Kova devrildi. Kova da topa girdi.", "auto": 1.4},
	"tuval+buyume": {"name": "FIRÇA BOYUTU: 999 PX", "joke": "Yanlışlıkla Ctrl+Artı'ya bastın.", "auto": 1.5},
	"tuval+tekrar": {"name": "KATMAN KOPYASI (17)", "joke": "Hangi katmana çizdiğini kimse bilmiyor.", "auto": 1.4},
	"tuval+bulasma": {"name": "BOYA KOVASI DOLDURMA", "joke": "Çizgiyi 1 piksel açık bırakmışsın, her yer kırmızı oldu.", "auto": 1.6},
	"bant+yuvarla": {"name": "TOPLU GÜNCELLEME PAKETİ", "joke": "47 güncelleme tek pakette. Bilgisayarı kapatmayın.", "auto": 1.5},
	"bant+buyume": {"name": "İLK GÜN YAMASI", "joke": "Oyunun kendisi 4 GB, yaması 140 GB.", "auto": 1.6},
	"bant+tekrar": {"name": "BAŞARISIZ, GERİ ALINIYOR", "joke": "Lütfen bekleyin. %35... %34... %33...", "auto": 1.6},
	"bant+bulasma": {"name": "ZORUNLU BAĞIMLILIK", "joke": "Bunu kurmak için 14 başka şey daha lazım.", "auto": 1.5},
	"cakisma+yuvarla": {"name": "KAVGA YUMAĞI", "joke": "İçeriden tekme, kol ve 'DLL eksik' sesleri geliyor.", "auto": 1.6},
	"cakisma+buyume": {"name": "BELLEK SIZINTISI", "joke": "Boşta dururken 32 GB RAM yiyor.", "auto": 1.7},
	"cakisma+tekrar": {"name": "SONSUZ DÖNGÜ", "joke": "Döngüyü yazmış, çıkışı unutmuş.", "auto": 1.7},
	"cakisma+bulasma": {"name": "ZİNCİRLEME ÇÖKÜŞ", "joke": "Bir program çöktü, görev çubuğu da gitti.", "auto": 1.6},
	"otlak+kavga": {"name": "KOÇ TOKUŞMASI", "joke": "Masaüstünde yer kalmadı, dövüşüyorlar.", "auto": 1.3},
	"bahce+kavga": {"name": "POP-UP SAVAŞI", "joke": "Biri kredi satıyor, öbürü şampuan. İkisi de kaybetmesin.", "auto": 1.4},
	"selale+kavga": {"name": "BANT GENİŞLİĞİ KAVGASI", "joke": "Evde biri 4K açınca öbürünün pingi uçtu.", "auto": 1.5},
	"zip+kavga": {"name": "WINRAR VS 7-ZIP", "joke": "Deneme süresi 2003'te bitti, hâlâ dövüşüyorlar.", "auto": 1.6},
	"galeri+kavga": {"name": "TELİF DAVASI", "joke": "İkisi de başkasından çalmış ama çok öfkeliler.", "auto": 1.7},
	"tuval+kavga": {"name": "SİLGİ VS KALEM", "joke": "Çiziyor, siliyor, yine çiziyor. Gece üç oldu.", "auto": 1.7},
	"bant+kavga": {"name": "SÜRÜM ÇATIŞMASI", "joke": "v2.1 ile v2.1_yeni birbirini dövüyor.", "auto": 1.7},
	"cakisma+kavga": {"name": "HERKES HERKESE", "joke": "Antivirüs en sonunda kendini de tehdit olarak işaretledi.", "auto": 1.2},
}
## Arenada (Boss) aynı kuralın adı.
const ARENA: Dictionary[String, String] = {
	"yuvarla": "KURULUM GÜLLESİ", "buyume": "ŞİŞİRİLMİŞ KURULUM", "tekrar": "YENİDEN YÜKLE", "bulasma": "TRUVA GRİBİ",
	"kavga": "KOPYALAR ARASI İSYAN",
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

var game: W3Game


func _init(owner: W3Game) -> void:
	game = owner


static func auto_bonus(room: String, rule: String) -> float:
	return MIXES.get(room + "+" + rule, {"auto": 0.0}).auto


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


func _yuvarla_boss(_boss: W3Boss, _delta: float) -> void:
	game.arena.keep_ball()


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
