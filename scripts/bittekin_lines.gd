extends RefCounted
## Bittekin'in bütün lafları. Satır başı ruh halidir:
##   s| salak   l| lock in (ciddi)   f:film| eski hayatından film (bittekin_flashback.gd FILMS; altyazılar orada)
##   gag| tarağını kasaya kaptırır   rew| zamanı geri alır (ikisi yalnız rehberde, bittekin_tour.gd)
## Ruh halinden sonra @hedef (neyi göstersin) ve !iş (satır başlarken ne olsun) gelebilir: "s@hack!press|Bas."
## {tuş} yazıları SettingsManager.key_name ile doldurulur.

## Konu: band (üstteki şerit), lines, istenirse action = [düğme yazısı, komut].
## tour: ağaçta elle göstererek anlatır (bittekin_tour.gd). meet: run başında imleci yakalar (bittekin_meet.gd).
const TOPICS := {
	"tanis": {"band": "SEN DE KİMSİN LAN", "meet": true, "lines": [
		"s!grab|HOOP! Yakaladım! Sen nerden çıktın lan? Demin burası boştu. Baktım ya. Gözüm kapalıydı ama baktım.",
		"l!lamp|Kıpırdama. Düşman mısın? Böcek misin? Seni sloplar mı yolladı? Üç saniyen var. Konuş.",
		"l!wait|Konuşmuyor. Ya çok sert biri... ya da ağzı yok.",
		"s!sniff|Dur bi koklayım. Hıııf. Hıf hıf. Haaa... sen DÜZ İMLEÇSİN lan! Boşuna kaşımı çattım, kırış oldu.",
		"s!bald|Şu haline bak. Saç yok, kaş yok, kafan sivri. Burnumdan düşsen yerden alır geri takardım, aynısın.",
		"s!name|Adın SÜMÜK olsun. İtirazın varsa ağzınla söyle. Ağzın yok di mi? Hehe. Kanım ısındı lan sana.",
		"s!boast|Ben BİTTEKİN! Master of Bits! Bitlerin Efendisi! Bu da tarağım. Sapı tuvalet fırçası ama YIKADIM. Galiba.",
		"l|Bu masayı böcekler bastı. İmleç senin elin, priz senin kalbin. Priz sönerse ikimiz de söneriz. Onu koru.",
		"s!throw|Yeni bişey açılınca gelir anlatırım. Yavaş yavaş, aptala anlatır gibi. Alınma, sana özel. Hadi ÜLEN, işine!",
	]},
	"intro": {"band": "BİRİ UYANDI", "tour": true, "lines": [
		"s|Geldin mi Sümük? Burası AĞAÇ. Dibinde ben yatıyom. Kira vermiyom, sen de kimseye deme.",
		"s@bytes|Bak bu sayı var ya, BYTE o. Paran yani. Böcek ezince çıkıyo. Seninki az. Gülmüyom. Tamam gülüyom.",
		"s@card:click_damage|Bunlar da KART. Paran yeterse basıyosun, güçleniyosun. Basmak: parmağını indir. Şimdi kaldır. Aferin.",
		"l|Dur. Etiketindeki o çizim... Kurşun kalem. Elle çizilmiş. Seni tanıdım, Disket. Böcekleri sloplar üretti. En iyi slop ol, gerisini sil.",
		"l|Benim de bir önceki hayatım var. Bana Dünyanın Günahının Katili derlerdi. Sırası gelince gösteririm.",
		"s@wardrobe|Şurda GARDIROP var. Kıyafet de arkaplan da BELEŞ. Ben arkaplanı ters giydim, sırtım üşüdü.",
		"s@start|Bu da YENİ TUR düğmesi. Yeşil. Basınca gidiyosun, ölünce geliyosun, ben gülüyom. Düzen bu. Hadi.",
	]},
	"kes": {"band": "YENİ HUY: KES-YAPIŞTIR", "tour": true, "action": ["ALBÜME BAK", "ucube"], "lines": [
		"s@freaks|LAN! Bi şeyin yarısını öbürünün yarısına yapıştırdın, O DA YÜRÜDÜ! Ben kusucam. Bak düğmesi bile çıkmış: UCUBELER.",
		"l@freaks|Sloplar böyle doğar. Birinin emeğini keser, başkasınınkine yapıştırır, adına yeni derler. Şimdi aynı makas senin elinde.",
		"s@album_top!album|Bak bu üst sıra ÜST YARI. Nasıl VURACAĞINI bu seçiyo. Kafa yani. Hani sende boş olan.",
		"s@album_left|Bu yandaki sıra da ALT YARI. Nasıl YÜRÜYECEĞİNİ bu seçiyo. Bacak yani. Bende iki tane var, saydım.",
		"s@album_found|Bak bunu SEN yaptın. Annesi de sensin babası da sensin. Nafakası da senden.",
		"l@album_own|Sarı kareler ORİJİNAL. Aynı şeyin iki gerçek yarısı buluşursa olur. Onu kopyalayamazlar. En değerlisi odur.",
		"s@album_empty|Soru işaretliler BOŞ. Neden boş? Yapmadın da ondan. Her yenisi kalıcı Byte veriyo, üşenme lan.",
		"s!home|Eline yapışan yarımı beğenmezsen SAĞ TIKLA at. Ben beğenmediğimi yiyom ama sen at.",
	]},
	"slopdex": {"band": "YENİ AÇILDI: SLOPDEX", "tour": true, "action": ["SLOPDEX'İ AÇ", "slopdex"], "lines": [
		"s@dex_button|OHA LAN SLOPDEX AÇILDI! Bak düğmesi bu. Yerden çöp topluyosun, adı koleksiyon oluyo. Annen görmesin.",
		"s@dex_found!dex|Bak bu AÇILMIŞ olan. Resmi var, adı var, kaç tane bulduğun var. Renkli. Renk ne, biliyosun di mi?",
		"s@dex_note!found|Üstüne gelince BUFF'ı BURDA yazıyo. Bura. Bak tarağım nereyi gösteriyosa ora. Okudun mu? Bi daha oku.",
		"l@dex_sum|O bonus kalıcıdır, ölsen de gitmez. Bütün kayıtların toplamı da burada yazar: Byte, hasar, şans.",
		"s@dex_locked|Bunlar da karanlık. Neden? AÇILMAMIŞLAR. Açılmamış ne demek? Açılmamış demek. Daha nasıl anlatıyım?",
		"l@dex_note!locked|Karanlığın üstüne gelirsen kaç orbda bir düştüğü yazar. Tam {dex_total} kayıt var. Her Boss nadir şansını %20 artırır.",
		"f:byte|",
		"l|O geceden sonra tarağı hiç bırakmadım. Koleksiyon yapmak, kaybettiklerini saymaktır.",
		"s!home|Ben de burnumdan çıkanları biriktiriyodum. Benimki daha dolu. Kısayolu [{slopdex}]. Unutursun sen.",
	]},
	"case": {"band": "YENİ AÇILDI: KUSTURMATİK", "tour": true, "action": ["KUSTURMAYA GİT", "case"], "lines": [
		"s@case_button|BOSSU KESTİN LAN! Bak bu düğme demin yoktu. KUSTURMATİK bu! Kokusundan tanıdım. Gel gel gel.",
		"s@case_tab!case|Bak sekmede KUSTURMATİK yazıyo. Seçili mi? Seçili. Ben seçtim. Sana kalsa yarım saat ararsın.",
		"s@kasa|Bu da KASA. İmlecini yutuyo, midesi bulanıyo, yerine YENİ İMLEÇ kusuyo. Çok güzel. Öğlen burda yiyom.",
		"l@keys|Kural basit. 1 Root Anahtarı, 1 kusturma. Aynı imleç iki kez çıkmaz. İlk {key_bosses} Boss {boss_keys} anahtar verir, hepsine yeter.",
		"s@hack|Şu yeşile basınca... DUR LAN DOKUNMA! Önce ben göstericem. Master benim. Sen izle, ağzını da kapat.",
		"gag|",
		"l|O tarağı bir daha bırakmamaya yemin etmiştim. Bir kere bıraktım, lahmacun oldu. Zamanı geri alıyorum.",
		"rew|",
		"s@kasa|Hiçbi şey olmadı. Tarağım burda, saçım burda. Sen bişey gördün mü? GÖRMEDİN.",
		"s@hack!press|Şimdi SEN bas. Benim tarağımı değil, SENİN o kel imlecini yutsun. Ok nereyi gösteriyosa ora. Yeşil. BAS.",
		"s@keys!nokey|Sana da bastırırdım ama anahtarın SIFIR. Yemişsin hepsini. Boss kes, anahtar getir, sonra ağlarsın.",
		"s@hack!full|Bütün imleçleri kusturmuşsun zaten! Kasa bomboş, karnı gurulduyo. Canavar mısın lan?",
		"s@equip!wear|{won} çıktı! Senden yakışıklı. Şimdi KUŞAN'a bas da giy, kelliğin kapansın.",
		"l@count!home|Boss sana ÇEKİRDEK de bıraktı. Ağaçta üstünde CK yazan kartlar yalnızca onunla alınır.",
		"f:war|",
		"s|Neyse. Kusturmatik'in kısayolu [{case}]. Basınca GLUARKH diyo. Selam söyle, beni tanır.",
	]},
	"boss_2": {"band": "YENİ AÇILDI: SLOP v3.0", "tour": true, "lines": [
		"s|CEO'yu kestin! Tazminat istedi, ben de dilimi çıkardım. Benim de bi patronum vardı.",
		"l|Düşmanlar 3 kat güçlendi, ödüller 2 katına çıktı. Ağaca yeni kartlar geldi. Gösteriyorum.",
		"s@card:overclock|Bak bu OVERCLOCK. Yeni. Parlak. Yala... yok yalama, elektrik var. Ben yaladım, dilim hâlâ titriyo.",
		"s@card:nokia|Bu da NOKIA 3310 KASASI. Kafana düşse kafan kırılır, o kırılmaz. Kalkan yani. Al da saklan arkasına.",
		"f:duel|",
		"s|Gözüme sümük kaçtı, ağlamıyorum. Hehe. Ustamın sakalından çorba kokusu gelirdi.",
	]},
	"boss_3": {"band": "YENİ AÇILDI: SLOP v4.0", "tour": true, "lines": [
		"s|Truva böceğinin içinden daha küçük böcek çıktı! Onun içinden de ben çıkıcaktım ama sıkıştım.",
		"l|Dikkat et. Artık bazı orblar orb değil. Yeni kartların var, onlarsız gitme.",
		"s@card:finger_tensor|Bak bu PARMAK TENSÖRÜ. Ne demek bilmiyom. Benim sol elde dört tane var, yetiyo. Sana lazım ama.",
		"s@card:orb_tier_5|Bu da MAVİ EKRAN ÇEKİRDEĞİ. En pahalı orbu doğurtuyo. Bilgisayar çöktü diye sevinen bi sen varsın.",
		"f:gift|",
		"s|Ben sana hiç hediye verdim mi? Verdim. Akıl. Kutusunu bile açmamışsın.",
	]},
	"boss_4": {"band": "YENİ AÇILDI: SLOP v5.0", "tour": true, "lines": [
		"s|KRALI KESTİN! Hamamında yıkanabilir miyim? Son yıkandığımda disket vardı.",
		"l|Sıradaki World 1'in son Boss'u: AGI. Hazırlanmadan gitme.",
		"s@card:finger_inf|SONSUZ PARMAK! Say bakayım. Sayamadın di mi, sonsuz çünkü. Ben on ikiden sonrasını bilmiyom zaten.",
		"s@card:core_agi|Bu da AGI kartı. Boss'un adı da AGI. Adamı kendi kartıyla dövücen. Çok ayıp. Hemen al.",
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

## Yalnızca rehberde, o anki duruma göre söylenen satırların !işleri.
const LIVE := ["press", "nokey", "full", "wear"]
## Üstünde takılı imleç varken "bald" satırının yerine.
const DRESSED := "Üstüne {skin} giymişsin. Kaldırdım baktım, altı yine kel, yine sivri. Burnumdan düşenin süslüsü."
## Anlatılan kart daha görünmüyorsa: önündeki kartı gösterir.
const BEHIND := "Bak şimdi: önce BUNU alıyosun, arkasından {card} çıkıyo. Sırayla. Sıra ne, biliyosun di mi?"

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


## Satırı parçalar: mood, aim (@hedef), act (!iş), text.
static func cut(line: String) -> Dictionary:
	var bar := line.find("|")
	var head := line.left(bar)
	var act := head.get_slice("!", 1) if head.contains("!") else ""
	head = head.get_slice("!", 0)
	var aim := head.get_slice("@", 1) if head.contains("@") else ""
	return {"mood": head.get_slice("@", 0), "aim": aim, "act": act, "text": line.substr(bar + 1)}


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
