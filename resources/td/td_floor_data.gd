class_name TdFloorData
extends Resource
## World 2 kulesinin bir katı. Dosyaları tools/build_world2.py üretir.

## Prompt alttan yukarı çıkar, her kata sırayla uğrar. Vuranlar şarjla vurur, çeteciler şarjı ya da sonraki katı değiştirir.
## SLIPPER terlik, GUST üfler, SMASH dibi ezer, CHAIN mail seker, PUDDLE macun, SNIPE en canlıya tek atış, BLAST üçte bir patlar,
## BEAM ısınan ışın, TEA şarjı katlar | TOKEN şarja ekler, AGAIN sonraki kat bir daha çalışır, PRAISE sonraki katı güçlendirir,
## SPELL element (TdSpells), MATTER evrimlerden kaynaşan özel madde (TdMatter),
## ECHO alttakini taklit eder, RUSH prompt'u hızlandırır, WALL dayanıklı, FILTER kalkan verir, CARGO fazladan prompt, BOMBS rastgele bomba.
enum Act { SLIPPER, GUST, SMASH, CHAIN, PUDDLE, SNIPE, BLAST, BEAM, TEA, TOKEN, AGAIN, PRAISE, ECHO, RUSH, WALL, FILTER, CARGO, BOMBS, SPELL, MATTER }
## Diyarlar bir sınıfı güçlendirir (TdBoardData.favors). SLOP: yakalanıp yapıştırılan düşman.
enum Kind { SCRAP, CHIP, SLOP }
## Son kaynaşma damara bakar: vuran tek hedefi, saçan kalabalığı eritir, dayanan kuleyi ayakta tutar.
enum Vein { NONE, STRIKER, SPREADER, KEEPER }

@export var id := ""
@export var title := ""
## CastArt sayfası.
@export var sheet := ""
@export var kind := Kind.SCRAP
@export var tint := Color.WHITE
@export var role := ""
@export var act := Act.SLIPPER
## Şarjın katı olarak hasar.
@export var damage := 1.0
## İşe özel sayı: alan, zincir boyu, çay gücü...
@export var power := 0.0
## 3. seviyede kazandığı özellik (evrilen katta evo_texts geçerlidir).
@export var master_text := ""
## Boşsa baştan açıktır, değilse bu kartla açılır.
@export var unlock_card := ""
## Sloplar bu diyardan itibaren vinçte çıkar.
@export var from_board := 0
## Makas: karenin neresinden neresine kadarı görünür (sprite pikseli) ve büyütme.
@export var cut := Vector2(10, 58)
@export var zoom := 1.0
## İki malzemesi olan büyü katı yalnızca kaynaştırma ile yapılır.
@export var ingredients := PackedStringArray()


## Sv.2'de vuruşuna geçen element (destekse üstündeki silaha verir). Kaynaşmışlarda taşıdığı elementler: "rezistans+aku".
@export var element := ""
## [Sv.2, Sv.3] evrimlerinin adı ve ne kazandığı. Elementler ve kaynaşmışlar evrilmez, kaynaşır.
@export var evo_titles := PackedStringArray()
@export var evo_texts := PackedStringArray()
## Kaynaşmadan çıkan özel madde ve son kaynaşmada ne işe yaradığı.
@export var matter := ""
@export var vein := Vein.NONE
## Can katı.
@export var sturdy := 1.0


## Seviyesine göre adı: evrim geçiren kat ad değiştirir.
func title_at(level: int) -> String:
	return title if evo_titles.is_empty() or level < 2 else evo_titles[mini(level, 3) - 2]


## Seviyesine göre tek satırda işi.
func role_at(level: int) -> String:
	return role if evo_texts.is_empty() or level < 2 else evo_texts[mini(level, 3) - 2]


func is_fused() -> bool:
	return not ingredients.is_empty()


## Son kaynaşmadan çıkan: artık kaynaşmaz.
func is_final() -> bool:
	return is_fused() and ingredients[0].begins_with("@")


func is_slop() -> bool:
	return kind == Kind.SLOP
