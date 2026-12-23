class_name SkinCatalog
extends RefCounted

const KEYS := ["cursor", "power_strip", "effect"]
const FOLDERS := ["cursors", "base", "effects"]
const NAMES := ["Crackli", "Orijinal OEM", "Kacak Beta", "0-Day Exploit"]
const COLORS := [Color("ADB5BD"), Color("339AF0"), Color("AE3EC9"), Color("FA5252")]
const S := SkinData.Slot
const R := SkinData.Rarity
static var all: Array[SkinData] = [
	_make("donmus_kum_saati", "Donmus Kum Saati", "Yukleme %99'da emekli oldu.", S.CURSOR, R.COMMON, "kum_saati"),
	_make("kacak_oem_ok", "Kacak OEM Ok", "Filigrani silmek icin Windows'u etkinlestir.", S.CURSOR, R.COMMON, "oem_ok"),
	_make("tekli_priz", "Tekli Priz", "Iki yuva bantla garanti altinda.", S.POWER_STRIP, R.COMMON, "tekli_priz"),
	_make("pixel_toz_bulutu", "Pixel Toz Bulutu", "Monitoru silince XP gitmez.", S.EFFECT, R.COMMON, "crt_toz"),
	_make("raid_damlasi", "Raid Damlasi Imlec", "Bocekler bu imleci engelledi.", S.CURSOR, R.RARE, "raid_ok"),
	_make("ibeam_kirigi", "I-Beam Kirigi", "Kalın yazıya dayanamadı.", S.CURSOR, R.RARE, "ibeam"),
	_make("pasli_priz", "Pasli Uclu Priz", "Topraklama yerine tetanos.", S.POWER_STRIP, R.RARE, "pasli_priz"),
	_make("modem_handshake", "Modem Handshake", "Her vurusta sari bir yildiz. Ses ayarlarda!", S.EFFECT, R.RARE, "modem_fx"),
	_make("bsod_kursor", "Mavi Ekran Kursori", "Bilgisayarin bir sorunla karsilasti. :)", S.CURSOR, R.EPIC, "bsod_ok"),
	_make("ups_prizi", "UPS Prizi", "Kesintisiz bip sesi garantili.", S.POWER_STRIP, R.EPIC, "ups_priz"),
	_make("missingno_ok", "Missingno Ok", "Dokunun. Garanti kapsamindan cikin.", S.CURSOR, R.LEGENDARY, "missingno"),
	_make("altin_priz", "Altin Kaplama Uclu Priz", "Faturasi da altinla geliyor.", S.POWER_STRIP, R.LEGENDARY, "altin_priz"),
]


static func _make(id: String, title: String, desc: String, slot: SkinData.Slot, rarity: SkinData.Rarity, file: String) -> SkinData:
	var skin := SkinData.new()
	skin.id = id
	skin.display_name = title
	skin.desc = desc
	skin.slot = slot
	skin.rarity = rarity
	skin.sprite_path = "res://assets/sprites/skins/%s/skin_%s.png" % [FOLDERS[slot], file]
	skin.accent_color = COLORS[rarity]
	return skin


static func by_id(id: String) -> SkinData:
	for skin in all:
		if skin.id == id:
			return skin
	return null


static func by_slot(slot: int) -> Array[SkinData]:
	return all.filter(func(skin: SkinData) -> bool: return skin.slot == slot)


static func by_rarity(rarity: int) -> Array[SkinData]:
	return all.filter(func(skin: SkinData) -> bool: return skin.rarity == rarity)
