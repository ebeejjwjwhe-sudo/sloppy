extends RefCounted
## Bittekin'in bütün lafları. Satır başı ruh halidir:
##   s| salak   l| lock in (ciddi)   f:film| eski hayatından film (bittekin_flashback.gd FILMS; altyazılar orada)
## {tuş} yazıları SettingsManager.key_name ile doldurulur.

## Konu: band (üstteki şerit), lines, istenirse action = [düğme yazısı, komut].
const TOPICS := {
	"intro": {"band": "BİRİ UYANDI", "lines": [
		"s|Höööö... ağacın dibinde uyumuşum. Gözünü açtın mı lan sonunda? Üç kere seslendim. İkisi hapşırıktı.",
		"l|Dur. Etiketindeki o çizim... Kurşun kalem. Elle çizilmiş. Seni tanıdım, Disket.",
		"l|Ekrandaki böcekleri sloplar üretti. İmleç senin elin, priz de kalbin. Onu koru, en iyi slop ol, gerisini sil.",
		"s|Ben de BİTTEKİN. Öbür terliğimi arıyom. Elimdeki de bit tarağı. Sapı tuvalet fırçası ama YIKADIM. Galiba.",
		"l|Bana Bitlerin Efendisi derler. Master of Bits. Dünyanın Günahının Katili. Benim de bir önceki hayatım var. Sırası gelince gösteririm.",
		"s|Üstteki GARDIROP'a bak. Kıyafet de arkaplan da BELEŞ. Ben arkaplanı ters giydim, sırtım üşüdü.",
		"s|Neyse hehe sümüğüm atletime damladı. Yeni bi şey açılırsa gelir anlatırım. Ölürsen de gelir gülerim.",
	]},
	"kes": {"band": "YENİ HUY: KES-YAPIŞTIR", "action": ["ALBÜME BAK", "ucube"], "lines": [
		"s|LAN! Yerde yarım tost buldun, böceğin yarısına yapıştırdın, O DA YÜRÜDÜ! Ben kusucam. Bi daha yap!",
		"l|Sloplar böyle doğar. Birinin emeğini keser, başkasınınkine yapıştırır, adına yeni derler. Şimdi aynı makas senin elinde.",
		"l|Kırdığın şeyden bir yarı düşer. Üstünden geç, eline yapışsın. Öbür yarıya değdir. ÜST yarı nasıl vuracağını, ALT yarı nasıl yürüyeceğini belirler.",
		"l|Bir de şunu unutma. Aynı şeyin iki gerçek yarısı buluşursa o bir ORİJİNAL olur. Onu kopyalayamazlar. En değerlisi odur.",
		"s|Elindeki yarımı beğenmezsen SAĞ TIKLA at. Ben beğenmediğimi yiyom ama sen at. Her yeni ucube üstteki UCUBELER albümüne girer, kalıcı Byte verir.",
	]},
	"slopdex": {"band": "YENİ AÇILDI: SLOPDEX", "action": ["SLOPDEX'İ AÇ", "slopdex"], "lines": [
		"s|OHA LAN SLOPDEX AÇILDI! Yerden çöp topluyosun, adı koleksiyon oluyo. Annen görmesin.",
		"l|Dinle. Kırdığın orblardan nadiren eşya düşer. Her YENİ eşya kalıcı bir bonus verir. Ölsen de gitmez.",
		"l|Tam {dex_total} kayıt var. Kestiğin her Boss, nadir eşya şansını %20 artırır.",
		"f:byte|",
		"l|O geceden sonra tarağı hiç bırakmadım. Koleksiyon yapmak, kaybettiklerini saymaktır.",
		"s|Ben de burnumdan çıkanları biriktiriyodum. Benimki daha dolu. Üstteki SLOPDEX düğmesi ya da [{slopdex}], hadi bas.",
	]},
	"case": {"band": "YENİ AÇILDI: KUSTURMATİK", "action": ["KUSTURMAYA GİT", "case"], "lines": [
		"s|BOSSU KESTİN LAN! Arkadan alkışladım ama ellerim yapışıktı, ses çıkmadı.",
		"s|Bak KUSTURMATİK açıldı! Kasaya imleç yediriyosun, kasa kusuyo, kusmuktan yeni imleç çıkıyo. Çok güzel, midem bulandı.",
		"l|Kural basit. 1 Root Anahtarı, 1 kusturma. Aynı imleç iki kez çıkmaz. İlk {key_bosses} Boss {boss_keys} anahtar verir, bütün imleçlere yeter.",
		"l|En geç 6 kusturmada Beta ya da üstü, 12 kusturmada 0-Day gelir. Öbür kıyafetler ve arkaplanlar GARDIROP'ta beleş.",
		"f:war|",
		"l|Kazanmak yalnız bir iştir. Neyse. ÇEKİRDEK de kazandın. Ağaçta üstünde CK yazan kartlar yalnızca onunla alınır.",
		"s|Düğmesi ağacın üstünde, kısayolu [{case}]. Basınca GLUARKH diyo. Öğle yemeğimi orda yiyorum ben.",
	]},
	"boss_2": {"band": "YENİ AÇILDI: SLOP v3.0", "lines": [
		"s|CEO'yu kestin! Tazminat istedi, ben de dilimi çıkardım. Benim de bi patronum vardı.",
		"l|Düşmanlar 3 kat güçlendi, ödüller 2 katına çıktı. Ağaçta OVERCLOCK ve NOKIA 3310 KASASI açıldı. Önce onlara bak.",
		"f:duel|",
		"s|Gözüme sümük kaçtı, ağlamıyorum. Hehe. Ustamın sakalından çorba kokusu gelirdi.",
	]},
	"boss_3": {"band": "YENİ AÇILDI: SLOP v4.0", "lines": [
		"s|Truva böceğinin içinden daha küçük böcek çıktı! Onun içinden de ben çıkıcaktım ama sıkıştım.",
		"l|Dikkat et. Artık bazı orblar orb değil. PARMAK TENSÖRÜ, FİBER ve MAVİ EKRAN ÇEKİRDEĞİ kartların açıldı.",
		"f:gift|",
		"s|Parmak tensörü ne demek bilmiyom. Benim sol elde dört tane var, yetiyo.",
	]},
	"boss_4": {"band": "YENİ AÇILDI: SLOP v5.0", "lines": [
		"s|KRALI KESTİN! Hamamında yıkanabilir miyim? Son yıkandığımda disket vardı.",
		"l|Sıradaki World 1'in son Boss'u: AGI. SONSUZ PARMAK ve AGI kartların açıldı. Hazırlanmadan gitme.",
		"f:last|",
		"s|Saçımdaki bitin adı Hüsnü. Bugün huysuz. Doğum günü yaklaşıyo.",
	]},
	"boss_5": {"band": "WORLD 1 BİTTİ", "lines": [
		"s|BİTTİ LAN BİTTİ! Bittekin bitti dedi hehehe. Anladın mı? BİT-ti. Neyse.",
		"l|World 1'i temizledin. AGI giderken seni çöpe attı: Bölüm 2, Çöp Kutusu açıldı, ana menüden girersin. Buradaki Boss'lar da geri gelmeye ve güçlenmeye devam edecek.",
		"f:fall|",
		"l|Terliği bulursan haber ver. Seninle gurur duyuyorum.",
		"s|Bunu bi daha söylemem ha. Dilimi kurutuyo.",
	]},
	"ease_1": {"band": "YENİ AÇILDI: BOSS ZORLUĞU", "action": ["AYARLARI AÇ", "settings"], "lines": [
		"s|AYNI BÖCEĞE 3 KERE Mİ YENİLDİN? HAHAHAHA salyam boğazıma kaçtı!",
		"l|Ayarlara senin için bir şey koydum: BOSS ZORLUĞU. Boss canı %30, dövüşte yediğin hasar %35 azalır. Ödüller aynı kalır.",
		"f:baby|",
		"l|Yardım istemek ayıp değildir.",
		"s|Şaka lan, çok ayıp. Ayarın adı da MAL MISIN LAN SEN LOSER DOG. Adını ben koydum hehe.",
	]},
	"ease_2": {"band": "YENİ AÇILDI: DAHA DA KOLAY BOSS", "action": ["AYARLARI AÇ", "settings"], "lines": [
		"s|Kolay modda da 5 kere mi... dur parmağımla sayayım... bi, iki, dört... evet, 5 kere.",
		"l|Son bir ayar açtım. Boss canı %60, dövüşte yediğin hasar %65 azalır. Bunun bir altı yok. Bunun altı benim.",
		"f:rematch|",
		"s|Adı: BUNU SEÇİYOSAN OYNAMASAN DAHA İYİ LAN İT. Çerçeveletip duvarına as.",
	]},
}

const DEATH := [
	"Öldün mü? Ben de içim geçmiş, kaçırdım. Bi daha ölsene.",
	"HAHA priz seni değil sen prizi korucaktın.",
	"Fena değildi. Fenaydı yani.",
	"Üzülme, ben her gün ölüyom içten içe.",
	"Bittin mi? Bit mi? BİT Mİ DEDİN?!",
	"Terliğim senden iyi oynuyo, tek teki var.",
	"Kartlardan birini al bari, ağaç süs değil.",
	"Gözümün biri seni izliyodu, öbürü ağlıyodu.",
	"{sn} saniye mi? Ben sümüğümü daha uzun tutuyom.",
	"{sn} saniye dayandın. Yoğurt bile daha geç bozulur.",
	"{bocek} böcek ezmişsin. Onlar da aileydi. Şaka, helal.",
	"Oyun mu zor sen mi yumuşaksın? Ben göbeğime sordum, sen dedi.",
	"Sen oynarken elektrikler kesik miydi?",
	"Bi tur da gözün açık oynasan?",
	"Klavyeyi ters mi tutuyosun? Klavye kullanılmıyo zaten.",
	"Fare elinde mi, sen farenin elinde misin?",
]
## Kendi isteğiyle çıkana.
const EXIT := [
	"Kaçtın mı? Kaçtın. Tavuk sesi çıkarayım mı? GIT GIT GIDAAK.",
	"E tuşuna basmak da bi yetenek. Tek yeteneğin.",
	"Daha oturuyoduk lan, nereye?",
	"{sn} saniye oynayıp mola. Maraton mu koştun?",
	"Annen mi çağırdı? Selam söyle, kekini yedim.",
	"{orb} orb kırıp çıktın. Ben uyurken daha çok kırıyom.",
	"Çıkışı buldun ya, helal. Bi de oynamayı bulsan.",
	"Depoyu doldurdun mu bari? Ben donumu doldurdum.",
	"Taktiksel geri çekilme mi o? Bizim köyde ona kaçmak denir.",
	"Dur dur, çıkarken ışığı kapat. Kapatamadın di mi?",
]
## Boss'u kesene bile.
const WIN := [
	"Kestin de ne oldu? Böcek zaten hastaydı.",
	"Bravo. Alkışlıcaktım, elimde tost var.",
	"Boss ayağı kaydı diyo. Ben ona inanıyom.",
	"Kazandın! Şimdi havaya girersin, sonra yine ölürsün. Klasik.",
	"Boss'u ben yormuştum, sen son vuruşu çaldın.",
]
const BOSS_LOSS := [
	"Böcek seni yedi, sonra dişini karıştırdı.",
	"Boss'a mı yenildin? Ben onu gıdıklayarak kestim.",
	"Az kalmıştı! Yalan söyledim, kalmamıştı.",
	"Boss senin için çiçek yollamış. Plastik.",
	"Kaçmayı denedin mi? Hani imleci oynatıyosun ya.",
	"Boss seni hatırlamıyo bile. Sordum, \"kim?\" dedi.",
	"Videoya çektim. Kendime izletip gülüyom.",
]
const EASY_LOSS := [
	"KOLAY MODDA?! Dilimi yuttum. Tamam geri çıktı.",
	"Boss'un yarısı yoktu lan, neyine yenildin?",
	"Böcek utandı, özür mektubu yazıyo.",
]
const EASY_WIN := [
	"Kestin tamam da, kolay modda. Kimseye demem. Herkese dedim.",
	"Loser dog kazandı! Mama veriyom, ağzını aç.",
]
## Ağaçta oyalananlara, arada bir.
const HECKLE := [
	"Hâlâ kart mı seçiyosun? Benim tırnağım uzadı.",
	"Şu karta bas. Yok, şuna. Yok, yanlış. Hepsi yanlış.",
	"Bakma öyle, dilim kurudu.",
	"Matematik mi yapıyosun? Kulağından duman çıktı.",
	"Hüsnü sıkıldı. Hüsnü saçımdaki bit.",
	"Ağaca bakıp düşünen insan. Orman müdürü müsün?",
	"Tura gir de güleyim lan, canım sıkıldı.",
	"Benim yerimde olsan ne alırdın? Terlik alırdın.",
]
const BROKE := [
	"Paran yok ki lan. Benim donum var, satalım mı?",
	"Fakirsin. Sorun değil, ben de çıplağım.",
	"Karta değil cüzdanına tıkla. Haa, o da boş.",
	"Veresiye defteri kapandı. Sayfasını yedim.",
]
const EASE_ON := [
	"Normal mi? Oo beyefendi gururunu yerden aldı.",
	"LOSER DOG modu açık. Hav de bakayım.",
	"Oynamasan daha iyiydi de... neyse, buyur it.",
]
const POKE := [
	"Hehe gıdıklandım.", "Orası göbeğim. Orası da göbeğim.", "Parmağın sümük oldu.",
	"Bitim düştü, bi dakka.", "Dilime basma!", "Höööö?",
]

# ---- Haritaya daldığında (bittekin_visit.gd). Küçük balona sığsın: en çok 60 harf.
const ARRIVE := ["GELDİM LAN! Burası tuvalet mi?", "Selam ezik, yardıma muhtaçmışsın.", "Kokunu takip ettim. Kötüydü.", "Çekil lan, profesyonel geldi.", "Böcekler ağlıyo, sen mi oynuyosun?"]
const BEG := ["Tıkla lan, sana bişey vericem.", "Göbeğime bas, çekinme.", "Tıkla. Korkak mısın?", "Farenin pili mi bitti?", "Bak gidiyom ha. Bak. Bak gidiyom."]
const IGNORED := ["Tıklamadın. Hediyeni yedim.", "Tamam, ağlamıyom. Gözüme sen kaçtın.", "Bir daha gelmem. Yarım dakka sonra gelirim.", "Buff vericektim. Artık böceklere vericem."]
const GIFTS := {
	"hiz": ["Al sana hız. Yavaşlığın midemi bulandırdı.", "Parmağını yağladım. Neyle yağladım sorma."],
	"guc": ["Güç verdim. Boşa gidicek ama verdim.", "Kolun çöp gibiydi, benimkini ödünç al."],
	"sumuk": ["Dur, zemini cilalıyom. HOOAARK!", "Burnumdan sana özel. PTÜÜH!"],
	"yara": ["Yara bandı. Az kullanılmış.", "Gel öpeyim geçsin. Kaçma lan!"],
	"hapsirik": ["Hah... hah... HAPŞUUUU!", "Burnumda para var, dur... HAPŞU!"],
}
const RAGEBAIT := ["Bufflı halin buysa vay halimize.", "Ninem buffsız daha iyi oynuyo.", "Buff verdim, yetenek veremedim.", "Yine ölüceksin de hızlı ölüceksin.", "Teşekkür etme, zaten etmezsin.", "Bunu herkese veriyom, özel değilsin.", "Beni oynat, sen kenarda otur."]
const LICK := ["Hlööörp. Oh, tuzlu.", "Hlöp. Yerli üretim."]
const SLIPPER := ["Benim terliğim nerdeydi?", "Pisi pisi terliiik... geç geel..."]

const WARN := ["Dokunma lan artık, bitlerim uyuyo.", "Bak son kez diyom. Şu tarak süs değil."]
const DOOM := "Sakinim."
const VOID := ["BANA BULAŞMA.", "BİR DAHA."]
const GRUDGE := ["Bulaşma dedim.", "Hâlâ mı lan?", "Ekranı zor yapıştırdım."]
const FORGET := "Hehe selam! Sen kimsin? Ekranın niye çatlak?"


const POOLS := {"DEATH": DEATH, "EXIT": EXIT, "WIN": WIN, "BOSS_LOSS": BOSS_LOSS, "EASY_LOSS": EASY_LOSS, "EASY_WIN": EASY_WIN, "HECKLE": HECKLE, "BROKE": BROKE,
	"POKE": POKE, "GRUDGE": GRUDGE, "ARRIVE": ARRIVE, "BEG": BEG, "IGNORED": IGNORED, "RAGEBAIT": RAGEBAIT, "LICK": LICK,
	"GIFT_hiz": GIFTS.hiz, "GIFT_guc": GIFTS.guc, "GIFT_sumuk": GIFTS.sumuk, "GIFT_yara": GIFTS.yara, "GIFT_hapsirik": GIFTS.hapsirik}
static var _last: Array[String] = []


## Havuzdan laf seçer; yakında söyleneni tekrar etmez.
static func pick(pool: String) -> String:
	var all: Array = POOLS[pool]
	var fresh := all.filter(func(line: String) -> bool: return line not in _last)
	var line: String = (all if fresh.is_empty() else fresh).pick_random()
	_last.append(line)
	if _last.size() > 24:
		_last.pop_front()
	return line


## Tur özetindeki sayıları lafa yazar.
static func tally(text: String, summary: Dictionary) -> String:
	return text.replace("{sn}", str(int(summary.time))).replace("{bocek}", str(summary.roaches)).replace("{orb}", str(summary.objects))


static func fill(text: String) -> String:
	for key: String in ["slopdex", "case"]:
		text = text.replace("{%s}" % key, SettingsManager.key_name(StringName(key)))
	return text.replace("{dex_total}", str(GameManager.slopdex_entries.size())).replace("{boss_keys}", str(GameManager.keys_per_boss())).replace("{key_bosses}", str(GameManager.key_bosses()))
