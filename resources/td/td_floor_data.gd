class_name TdFloorData
extends Resource
## World 2 kulesinin bir katı. Dosyaları tools/build_world2.py üretir.

## Prompt alttan yukarı çıkar, her kata sırayla uğrar. Vuranlar şarjla vurur, çeteciler şarjı ya da sonraki katı değiştirir.
## SLIPPER terlik, GUST üfler, SMASH dibi ezer, CHAIN mail seker, PUDDLE macun, SNIPE en canlıya tek atış, BLAST üçte bir patlar,
## BEAM ısınan ışın, TEA şarjı katlar | TOKEN şarja ekler, AGAIN sonraki kat bir daha çalışır, PRAISE sonraki katı güçlendirir,
## ECHO alttakini taklit eder, RUSH prompt'u hızlandırır, WALL dayanıklı, FILTER kalkan verir, CARGO fazladan prompt, BOMBS rastgele bomba.
enum Act { SLIPPER, GUST, SMASH, CHAIN, PUDDLE, SNIPE, BLAST, BEAM, TEA, TOKEN, AGAIN, PRAISE, ECHO, RUSH, WALL, FILTER, CARGO, BOMBS }
## Diyarlar bir sınıfı güçlendirir (TdBoardData.favors). SLOP: yakalanıp yapıştırılan düşman.
enum Kind { SCRAP, CHIP, SLOP }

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
## 3. seviyede kazandığı özellik.
@export var master_text := ""
## Boşsa baştan açıktır, değilse bu kartla açılır.
@export var unlock_card := ""
## Sloplar bu diyardan itibaren vinçte çıkar.
@export var from_board := 0
## Makas: karenin neresinden neresine kadarı görünür (sprite pikseli) ve büyütme.
@export var cut := Vector2(10, 58)
@export var zoom := 1.0


func is_slop() -> bool:
	return kind == Kind.SLOP
