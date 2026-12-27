class_name W3RoomData
extends Resource
## World 3'ün bir odası: yeri, parası, kapısı, duvar panosu ve yavrusu. Üretici tools/build_world3.py.

@export var id: String
@export var title: String
## Oda resimlerinin adı (assets/sprites/w3/oda_<look>_*.png); boşsa id.
@export var look: String
## Derinlik göstergesindeki yol.
@export var path: String
## Paranın adı ve kare sayfası.
@export var coin: String
@export var coin_sheet: String
@export var coin_tint: Color
## Odanın kendi kuralı (W3Rules.LIST anahtarı).
@export var rule: String
## Duvardan kopyalanan ama bu odada kendiliğinden işlemeyen kural (boşsa duvarda rule asılıdır).
@export var file: String
## Odanın içi, dünya koordinatında. Taban = area.end.y.
@export var area: Rect2
## Kapının ücreti, bir önceki odanın parasıyla.
@export var door_cost: float
## Buradan bir alttaki sahanlığa basamak sayısı (biten her iş bir basamak).
@export var steps: int
## Bir avın temel değeri ve canı.
@export var worth: float
@export var hp: float
## Karartma ve lamba rengi.
@export var ambient: Color
@export var light: Color
## Kat tezgâhındaki fiyatların çarpanı (geliştirmeler scripts/w3/kat/ içindedir).
## Fiyatın seviyeyle dikleşmesi: 1 = tezgâhtaki "grow" aynen, 1.5 = üssü bir buçuk kat. Katın temposu budur.
@export var steep := 1.0
## Sayı geliştirmelerinin fiyat çarpanı. Ucubeler buna uymaz: sayı seyrek, ucube erişilir olsun.
@export var dear := 1.0
@export var scale := 1.0
## Bir yavrunun saniyede yakaladığı av.
@export var pup_rate: float
@export var music: String


## Duvarda asılı dosya: [C] ile kopyalanan kural.
func wall_file() -> String:
	return rule if file.is_empty() else file


func side() -> int:
	return -1 if area.position.x < 0.0 else 1


func floor_y() -> float:
	return area.end.y


## Kapıya en yakın iç kenar.
func door_x() -> float:
	return area.end.x if side() < 0 else area.position.x


## Kapıdan içeri doğru uzaklık -> dünya x.
func inward(distance: float) -> float:
	return door_x() + side() * distance


func art() -> String:
	return id if look.is_empty() else look
