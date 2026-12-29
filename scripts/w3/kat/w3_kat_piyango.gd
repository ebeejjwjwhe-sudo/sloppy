extends W3Kat
## SİSTEM PİYANGOSU: üstten nişan al, topu at; toplar çivilerden seker, altta çarpanlı ceplere düşer.
## Her tur birkaç top, turda çarpan çivi sayısıyla yükselir. Birkaç turda bir oyuncu bir çivi seçip tahtaya kendi koyar.
## Çivilerin altındaki sistem (KÂĞIT, EL, BAĞ, EVRİM, KAYNAŞMA) w3_piyango_el.gd'dedir; tarif oradan değişir.

const El := preload("res://scripts/w3/kat/w3_piyango_el.gd")
const Taban := preload("res://scripts/w3/kat/w3_piyango_taban.gd")
const RECIPES := El.RECIPES
## F2'den tek tuşla kurulan hazır tahtalar (demo).
const DEMOS: Array[Dictionary] = [
	{"id": "taban", "name": "TABAN ÇÖKTÜ"},
	{"id": "karo+kupa", "name": "YUMURTLAYAN KOYUN"},
	{"id": "karo+sinek", "name": "ÇARKIFELEK"},
	{"id": "karo+maca", "name": "KASA SOYGUNU"},
	{"id": "kupa+sinek", "name": "TAVŞAN DELİĞİ"},
	{"id": "kupa+maca", "name": "BOMBACI KEDİ"},
	{"id": "sinek+maca", "name": "LANGIRT KOLU"},
	{"id": "joker", "name": "SON: JOKER"},
	{"id": "kalp", "name": "SON: MAKİNENİN KALBİ"},
	{"id": "delik", "name": "SON: KARA DELİK"},
]

const NAME := "SİSTEM PİYANGOSU"
const ICON := ["hata", 0, 1.3, 4]
const HOW: Array[String] = [
	"Fareyle nişan al, sol tıkla at. Çiviye çarpan top değerlenir.",
	"A / D: kova. Tutulan top iki kat eder ve geri gelir.",
	"Sağ tık: tahtayı dürt. Sırası gelince çivi seç, kendin çak.",
	"Özel çivi topa kâğıt takar. Kâğıtlar el olur: PER, KARE, FLOŞ.",
]
const COUNT := "Cebe giren top"
const SHOW := {
	"verb": "TOP AT, ÇİVİLERE ÇARPSIN", "pay": "Top her çivide değerlenir, cebe düşünce para olur.",
	"steps": [["fare", "Nişan al"], ["tikla", "Topu at"], ["ad", "Kovayı altına getir"]],
	"time": 9.0, "warm": 8, "goal": "8 topu cebe düşür",
}
const JOBS: Array[Dictionary] = [
	{"id": "dort", "text": "Bir turda 3 topu kovayla tut", "need": 3, "most": true, "did": "Kovanın tuttuğu", "how": [["ad", "Kovayı topun altına getir"], ["bak", "Tutulan top 2 kat öder, geri gelir"]]},
	{"id": "cak", "text": "Tahtaya 3 çivi çak", "need": 3, "did": "Çakılan çivi", "how": [["tikla", "Tur bitince bir çivi seç"], ["tikla", "Tahtada yerine çak"]]},
	{"id": "elli", "text": "Bir topu 40 çiviye çarptır", "need": 40, "most": true, "did": "Bir topun çarpışı", "how": [["fare", "Çivilerin sık yerine at"], ["sag", "Top düşerken tahtayı dürt"]]},
	{"id": "kenar", "text": "Kenar ceplere 4 top düşür", "need": 4, "did": "Kenar cebe giren", "how": [["fare", "Duvara doğru at"], ["sag", "Dürt, yana kaysın"]]},
	{"id": "birles", "text": "Aynı çiviyi üst üste çak", "need": 1, "did": "Birleşen çivi", "how": [["tikla", "Tahtada olan çiviyi seç"], ["tikla", "Eşinin üstüne çak"]]},
	{"id": "uclu", "text": "2 kez üç aynı resim getir", "need": 2, "did": "Üçlü", "how": [["fare", "Ortadaki MAKARA cebine at"], ["bak", "Düşen her top bir çevirir"]]},
	{"id": "mesai", "text": "60 saniyede parayı topla", "need": 1, "sec": 60, "did": "Mesai", "how": [["bak", "Önce geliştirme al"], ["bak", "Sonra bildiğin her şeyi kullan"]]},
]
const WILD := {"name": "MAKİNE BOZULDU", "text": "Top bitmez, basılı tut. Kasa ağlıyor."}
const PEEK := {"sheet": "hata", "frame": 0, "frames": 4, "line": "BİR TOP AT. Sonra bir tane daha. Sonra ev, araba."}
const BOARD: Array[Dictionary] = [
	{"id": "puan", "name": "ÇİVİ CİLASI", "text": "Her çarpış topa daha çok değer katar.", "cost": 5.0, "grow": 1.55, "most": 10, "value": 0.13, "unit": "x", "sheet": "yaldiz", "frame": 0},
	{"id": "top", "name": "CEP DOLUSU TOP", "text": "Her tur bir top daha. Topların nereden geldiğini sorma.", "cost": 8.0, "grow": 1.95, "most": 6, "value": 1.0, "unit": "+", "base": 3.0, "sheet": "hata", "frame": 0},
	{"id": "cep", "name": "DERİN CEPLER", "text": "Alttaki bütün cepler daha çok öder.", "cost": 9.0, "grow": 1.6, "most": 9, "value": 0.08, "unit": "x", "sheet": "tik", "frame": 0},
	{"id": "kova", "name": "AÇGÖZLÜ KOVA", "text": "Kova genişler, hızlanır, mıknatısı güçlenir.", "cost": 10.0, "grow": 1.55, "most": 7, "value": 0.14, "unit": "%", "sheet": "cop", "frame": 0},
	{"id": "durt", "name": "DÜRTME HAKKI", "text": "Turda daha çok dürtersin. Görevli başka yöne bakıyor.", "cost": 14.0, "grow": 1.6, "most": 5, "value": 1.0, "unit": "+", "base": 2.0, "sheet": "disket_el", "frame": 2},
	{"id": "cift", "name": "İKİZ TOP", "text": "Atılan top bu ihtimalle ikiz çıkar.", "cost": 18.0, "grow": 1.65, "most": 7, "value": 0.08, "unit": "%", "sheet": "cerez", "frame": 0},
	{"id": "makara", "name": "MAKARA YAĞI", "text": "Slot makarası daha çok öder, üçlü ve 7-7-7 sıklaşır.", "cost": 24.0, "grow": 1.65, "most": 8, "value": 0.18, "unit": "x", "sheet": "yama", "frame": 0},
	{"id": "usta", "name": "ÇİVİ USTASI", "text": "Özel çiviler daha güçlü çalışır, seçenekler daha nadir gelir.", "cost": 30.0, "grow": 1.7, "most": 7, "value": 0.1, "unit": "x", "sheet": "hizlandirici", "frame": 0},
	{"id": "kopek", "name": "TOP DEĞİL, YAVRU", "text": "Her üç toptan biri yavru köpektir. Çivi kovalar, düşmek yerine özel çivilere koşar.", "cost": 70.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "yavru", "frame": 0, "kind": "u", "bad": "Arada havada oturup kaşınır.", "need": 60.0},
	{"id": "fon", "name": "ŞANSSIZLIK FONU", "text": "Kötü cepler, top başka yere düştükçe birikir: x12'ye kadar çıkar. Düşen fonu boşaltır.", "cost": 150.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "saksi", "frame": 0, "kind": "u", "bad": "Kenardaki x5 cepler x3'e iner.", "need": 120.0},
	{"id": "ask", "name": "ÂŞIK ÇİVİLER", "text": "Çiviler birbirine âşık olur. Aynı top ikisine de değerse çarpan fırlar, yavru çivi doğar.", "cost": 270.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "yalniz", "frame": 0, "kind": "u", "bad": "Sonra küserler. Küsen çivi topa dokunmaz.", "need": 190.0},
	{"id": "takla", "name": "TAKLA ATAN TAHTA", "text": "Her üç turda bir tahta ters döner: toplar yukarı düşer, çarpışlar iki kat eder.", "cost": 420.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "dosya", "frame": 2, "kind": "u", "bad": "O sırada kova da şaşırır, ters yöne gider.", "need": 270.0},
	{"id": "not", "name": "NOT TUTAN TOPLAR", "text": "Her top bir not taşır, cebe girince okunur. Notta ne yazıyorsa olur.", "cost": 650.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "cikti", "frame": 0, "kind": "u", "bad": "Bazı notlar kira hatırlatması.", "need": 360.0},
	{"id": "dev", "name": "TUR TOPU", "text": "Tur bitince kazancın yarısı dev bir top olup yeniden düşer, cebi ne diyorsa bir daha öder.", "cost": 950.0, "grow": 1.0, "most": 1, "value": 1.0, "unit": "+", "sheet": "inek", "frame": 0, "kind": "u", "bad": "Çivileri yamultur. Düzelmeleri biraz sürer.", "need": 480.0},
]
const DEX: Array[Dictionary] = [
	{"id": "taban", "name": "TABAN ÇÖKTÜ", "text": "Yeterince çivi yandı, cepler düştü. Krupiyenin patileri artık senin.", "rare": 2, "sheet": "buldok_k", "frame": 2},
	{"id": "hapsu", "name": "HAPŞU", "text": "Krupiyenin kafasına sekiz top çarptı. Çok yaşa.", "rare": 3, "sheet": "buldok_k", "frame": 3},
	{"id": "el_per", "name": "PER", "text": "Topun değerine 0.2 kat ekler. Mütevazı başlangıç.", "rare": 0, "sheet": "piyango_kagit", "frame": 4},
	{"id": "el_doper", "name": "DÖPER", "text": "0.3 kat ekler, makarayı bir kez çevirir.", "rare": 0, "sheet": "piyango_kagit", "frame": 5},
	{"id": "el_uc", "name": "ÜÇ KÂĞIT", "text": "0.45 kat. KARO altınlar, KUPA iki yavru çağırır, SİNEK topu üçe bölüp fırlatır, MAÇA patlar.", "rare": 1, "sheet": "piyango_kagit", "frame": 6},
	{"id": "el_takim", "name": "DÖRT TAKIM", "text": "0.5 kat ekler, sıradaki çiviyi bir tur yaklaştırır.", "rare": 1, "sheet": "piyango_kagit", "frame": 7},
	{"id": "el_ful", "name": "FUL", "text": "0.7 kat ekler, tur çarpanını yükseltir, makarayı çevirir.", "rare": 2, "sheet": "piyango_kagit", "frame": 8},
	{"id": "el_kare", "name": "KARE", "text": "1 kat ekler. O takımın bütün çivileri birden çalar.", "rare": 2, "sheet": "piyango_kagit", "frame": 9},
	{"id": "el_flos", "name": "FLOŞ", "text": "1.6 kat ekler. Tavandan dokuz altın top yağar.", "rare": 3, "sheet": "piyango_kagit", "frame": 10},
	{"id": "bag_karo", "name": "KARO BAĞI", "text": "Yan yana duran iki çivi el ele verdi. Bir çarpışta iki kâğıt.", "rare": 0, "sheet": "piyango_kagit", "frame": 11},
	{"id": "bag_kupa", "name": "KUPA BAĞI", "text": "Yan yana duran iki çivi el ele verdi. Bir çarpışta iki kâğıt.", "rare": 0, "sheet": "piyango_kagit", "frame": 12},
	{"id": "bag_sinek", "name": "SİNEK BAĞI", "text": "Yan yana duran iki çivi el ele verdi. Bir çarpışta iki kâğıt.", "rare": 0, "sheet": "piyango_kagit", "frame": 13},
	{"id": "bag_maca", "name": "MAÇA BAĞI", "text": "Yan yana duran iki çivi el ele verdi. Bir çarpışta iki kâğıt.", "rare": 0, "sheet": "piyango_kagit", "frame": 14},
	{"id": "evrim_cogal", "name": "FOTOKOPİ MAKİNESİ", "text": "Tek topu dörde çoğaltır. Toner bitti, toplar bitmedi.", "rare": 3, "sheet": "piyango_civi", "frame": 0},
	{"id": "evrim_patlak", "name": "ZİNCİRLEME HATA", "text": "Patlayınca üç özel çiviyi daha patlatır. Bir hata, üç hata daha çağırdı.", "rare": 3, "sheet": "piyango_civi", "frame": 1},
	{"id": "evrim_koyun", "name": "SÜRÜ BAŞI", "text": "Her çarpışta tahtaya bir kuzu çağırır. Arkasına bakıyor. Gelen var.", "rare": 3, "sheet": "piyango_civi", "frame": 2},
	{"id": "evrim_obur", "name": "DİPSİZ MİDE", "text": "Yakındaki bütün topları yutar, üç kat tükürür. Tatlıya hâlâ yeri var.", "rare": 3, "sheet": "piyango_civi", "frame": 3},
	{"id": "evrim_kumar", "name": "HİLELİ ZAR", "text": "Hiç kaybetmez. Arada beş kat atar. Her yüzü altı. Kimse bakmadı.", "rare": 3, "sheet": "piyango_civi", "frame": 4},
	{"id": "evrim_durtuk", "name": "DEPREM DÜĞMESİ", "text": "Dört saniyede bir kendi kendine tahtayı hoplatır. Basma yazıyordu. Kendi kendine bastı.", "rare": 3, "sheet": "piyango_civi", "frame": 5},
	{"id": "evrim_sayan", "name": "PARA MAKİNESİ", "text": "Sekizde değil dörtte bir makara döndürür. Sekize kadar saymak uzun geliyordu.", "rare": 3, "sheet": "piyango_civi", "frame": 6},
	{"id": "evrim_mavi", "name": "SONSUZ DÖNGÜ", "text": "Top başa döner, kopyası düşmeye devam eder. Top düştü. Top düştü. Top düştü.", "rare": 3, "sheet": "piyango_civi", "frame": 7},
	{"id": "evrim_zipzip", "name": "TRAMBOLİN", "text": "Topu tahtanın en üstüne fırlatır. Tavanla tanışma fırsatı.", "rare": 3, "sheet": "piyango_civi", "frame": 8},
	{"id": "evrim_simsek", "name": "TRAFO", "text": "Tahtadaki on özel çiviye birden çarpar. Mahallenin elektriği gitti, bizimki geldi.", "rare": 3, "sheet": "piyango_civi", "frame": 9},
	{"id": "evrim_altin", "name": "KÜLÇE", "text": "Çevresindeki düz çivileri de altına çevirir. Dokunduğu altın oluyor. Tuvalete gidemiyor.", "rare": 3, "sheet": "piyango_civi", "frame": 10},
	{"id": "evrim_kedi", "name": "ALTI KOLLU PATİ", "text": "Yakından geçen her topu birden yukarı vurur. Altı pati, sıfır pişmanlık.", "rare": 3, "sheet": "piyango_civi", "frame": 11},
	{"id": "kay_karo+kupa", "name": "YUMURTLAYAN KOYUN", "text": "Yürür, çarpınca altın yumurta top bırakır.", "rare": 3, "sheet": "piyango_civi", "frame": 12},
	{"id": "kay_karo+sinek", "name": "ÇARKIFELEK", "text": "Her çarpışta döner: kat, top, makara, çarpan. Boş yok.", "rare": 3, "sheet": "piyango_civi", "frame": 13},
	{"id": "kay_karo+maca", "name": "KASA SOYGUNU", "text": "Patlar, topun parasını o an öder. Top da sende kalır.", "rare": 3, "sheet": "piyango_civi", "frame": 14},
	{"id": "kay_kupa+sinek", "name": "TAVŞAN DELİĞİ", "text": "Top içine düşer, başka bir özel çivinin üstünden çıkar.", "rare": 3, "sheet": "piyango_civi", "frame": 15},
	{"id": "kay_kupa+maca", "name": "BOMBACI KEDİ", "text": "Durmadan özel çivilere bomba atar.", "rare": 3, "sheet": "piyango_civi", "frame": 16},
	{"id": "kay_sinek+maca", "name": "LANGIRT KOLU", "text": "Topu yukarı çakar. Sonraki çarpışlar üç kat.", "rare": 3, "sheet": "piyango_civi", "frame": 17},
	{"id": "son_joker", "name": "JOKER", "text": "Topun elinde en çok ne varsa ondan iki kâğıt daha takar.", "rare": 5, "sheet": "piyango_civi", "frame": 18},
	{"id": "son_kalp", "name": "MAKİNENİN KALBİ", "text": "Her 40 çarpışta bir atar, bütün özel çiviler aynı anda çalar.", "rare": 5, "sheet": "piyango_civi", "frame": 19},
	{"id": "son_delik", "name": "KARA DELİK", "text": "Topları çevresinde döndürür, sonra hepsini değerlenmiş fırlatır.", "rare": 5, "sheet": "piyango_civi", "frame": 20},
	{"id": "cogal", "name": "ÇOĞALTAN", "text": "Bir girdi, iki çıktı. Muhasebe ağlıyor.", "rare": 0, "sheet": "cerez", "frame": 0},
	{"id": "patlak", "name": "PATLAYAN", "text": "Çivi değil, sorun.", "rare": 0, "sheet": "hata", "frame": 0},
	{"id": "koyun", "name": "KOYUN ÇİVİ", "text": "Çakıldığını kabul etmiyor.", "rare": 1, "sheet": "koyun", "frame": 0},
	{"id": "obur", "name": "TOP YİYEN", "text": "Yer, düşünür, iki kat geri verir.", "rare": 1, "sheet": "tohum", "frame": 0},
	{"id": "kumar", "name": "KUMARBAZ", "text": "Ya x3 ya x0. Evini çoktan kaybetti.", "rare": 2, "sheet": "korsan", "frame": 0},
	{"id": "durtuk", "name": "DÜRTÜK", "text": "Sen dürtünce o da dürter. Zincirleme ayıp.", "rare": 1, "sheet": "disket_el", "frame": 2},
	{"id": "sayan", "name": "PARA SAYAN", "text": "Sekize kadar sayabiliyor. Gururlu.", "rare": 1, "sheet": "tik", "frame": 0},
	{"id": "mavi", "name": "MAVİ EKRAN", "text": "Top çöktü, baştan başlatılıyor.", "rare": 2, "sheet": "dosya", "frame": 3},
	{"id": "zipzip", "name": "ZIPZIP", "text": "Kahve değil, yay.", "rare": 0, "sheet": "leke", "frame": 0},
	{"id": "simsek", "name": "KAÇAK ELEKTRİK", "text": "Topraklama yapılmadı, komşular yandı.", "rare": 2, "sheet": "miknatis", "frame": 0},
	{"id": "altin", "name": "ALTIN ÇİVİ", "text": "Kaplama. Ama kaplaması altın.", "rare": 3, "sheet": "yaldiz", "frame": 0},
	{"id": "kedi", "name": "PATİ", "text": "Masadan düşen her şeye karşı. Ters yönde.", "rare": 3, "sheet": "altin_kedi", "frame": 0},
	{"id": "yildiz", "name": "BİRLEŞİK ÇİVİ", "text": "Aynı çiviyi üstüne çaktın. Doğru yaptın.", "rare": 2, "sheet": "yama", "frame": 0},
	{"id": "uclu", "name": "ÜÇLÜ", "text": "Üç tane aynı. Tesadüf dediler.", "rare": 2, "sheet": "yama", "frame": 1},
	{"id": "jackpot", "name": "7-7-7", "text": "Makine kendi kendini alkışladı.", "rare": 5, "sheet": "yaldiz", "frame": 1},
	{"id": "tilt", "name": "TİLT", "text": "Tahta kırıldı sandı, küstü, barıştınız.", "rare": 1, "sheet": "carpi", "frame": 0},
	{"id": "elli", "name": "ELLİ ÇARPIŞ", "text": "Tek top elli çiviye çarptı. Kask takmıyordu.", "rare": 3, "sheet": "hata", "frame": 1},
	{"id": "kova3", "name": "KOVA USTASI", "text": "Bir turda dört top tuttun. Elin alışmış.", "rare": 2, "sheet": "cop", "frame": 1},
	{"id": "vergi", "name": "VERGİ İADESİ", "text": "İki katını geri verdi. Belli ki yeni başlamış.", "rare": 4, "sheet": "antivirus", "frame": 0},
	{"id": "mektup", "name": "BOŞ NOT", "text": "Arkasında da bir şey yazmıyor.", "rare": 1, "sheet": "cikti", "frame": 0},
]
const RULES: Dictionary = {
	"yuvarla": {"name": "GÜLLE", "text": "Top her çarpışta irileşir. İrisi düz çiviyi ezip geçer, ezdiği üç kat sayar."},
	"buyume": {"name": "ŞİŞEN ÇİVİ", "text": "Uzun süre dokunulmayan çivi şişer, dört katına kadar değer verir. Dokununca söner."},
	"tekrar": {"name": "TOPUN HAYALETİ", "text": "Cebe giren top az sonra hayalet olarak yukarıdan bir daha düşer, yarım öder."},
	"bulasma": {"name": "BULAŞICI ÇİVİ", "text": "Özel çiviye çarpınca yanındaki düz çivi 4 saniye onun kopyası olur."},
	"kavga": {"name": "TOP KAVGASI", "text": "Değen iki top dövüşür. Kazanan ötekinin değerini yutar, her yutuşta biraz daha değerlenir."},
	"miknatis": {"name": "METAL TOPLAR", "text": "Kovanın altında mıknatıs var: yaklaşan toplar kovaya çekilir."},
	"yercekimsiz": {"name": "TÜY TOP", "text": "Toplar ağır ağır süzülür, daha çok seker, daha çok çiviye değer."},
}
const COMBOS: Array[Dictionary] = [
	{"id": "saganak", "a": "top", "b": "cift", "name": "SON TOP SAĞANAĞI", "text": "Turun son topu üç top olarak çıkar."},
	{"id": "sert", "a": "durt", "b": "puan", "name": "SERT DÜRTÜŞ", "text": "Dürtülen topların sonraki dört çarpışı üç kat sayar."},
	{"id": "dipsiz", "a": "kova", "b": "cep", "name": "DİPSİZ KOVA", "text": "Kova iki değil iki buçuk kat öder."},
	{"id": "civili", "a": "makara", "b": "usta", "name": "ÇİVİLİ MAKARA", "text": "Makarada üçlü gelince bedava özel çivi çakılır. Tahta doluysa bir çivi seviye atlar."},
	{"id": "sadik", "a": "kopek", "b": "ask", "name": "YAVRU AŞKI", "text": "Yavru köpekler âşık çivilere koşar, aşk iki kat çarpan verir."},
	{"id": "talih", "a": "takla", "b": "fon", "name": "TERS TALİH", "text": "Tahta tersken her çarpış fonu da büyütür."},
	{"id": "posta", "a": "not", "b": "kopek", "name": "POSTACI YAVRU", "text": "Yavruların taşıdığı notta kötü haber olmaz."},
	{"id": "gulle", "a": "dev", "b": "maden:dinamit", "name": "DİNAMİTLİ TUR TOPU", "text": "Tur topu çarptığı özel çivide patlar, çevresini de çaldırır."},
]
const BAKI: Dictionary = {
	"istif": {"need": "top", "name": "ATMAM, DURSUN", "text": "Kötü cebe düşen top bir kereliğine geri alınır, değeriyle birlikte yeniden atılır."},
	"hinc": {"need": "durt", "name": "ÇİVİLERİN ÖFKESİ", "text": "Kötü cebe düşen her top hınç biriktirir. Beşincide dört çivi birden patlar."},
	"uyku": {"need": "cift", "name": "UYKUDA KUMAR", "text": "Elini çekince toplar kendi atılır, kova uyurgezer gibi topları izler."},
	"kibir": {"need": "cep", "name": "ALKIŞLI CEP", "text": "Kenar cebe giren her top alkış alır: tur çarpanı +1."},
	"obur": {"need": "kova", "name": "DOYMAYAN KOVA", "text": "Kova tuttukça genişler ve %15 fazla öder, tur bitince acıkır."},
}

# ---------------------------------------------------------------- ölçüler
const BOX := Rect2(130, 24, 380, 334)
const MUZZLE := Vector2(320, 44)
const POCKET_Y := 328.0
const KOVA_Y := 309.0
const PIN_R := 5.2
const LEAP := 0.42
const BALL_R := 5.6
const FALL := 560.0
const HIT := 0.0065
const MOST_BALLS := 60
const POCKET_WIDE: Array[float] = [36.0, 62.0, 60.0, 64.0, 60.0, 62.0, 36.0]
const POCKET_PAY: Array[float] = [5.0, 1.2, 0.5, 1.0, 0.5, 1.2, 5.0]
const POCKET_TINT: Array[Color] = [Color("ffcf3f"), Color("4a9be0"), Color("8a4bd0"), Color("e2483d"), Color("8a4bd0"), Color("4a9be0"), Color("ffcf3f")]

const PLAIN := "duz"
## Tahtadaki çivi yeri sayısı (_lay).
const BOARD_PINS := 76
## ÇİVİLİ MAKARA bu kadar özel çiviye dek yenisini çakar.
const FREE_PINS := 16
## Özel çiviler: sıra boya sayfasındaki sıradır. rare: seçenekte çıkma ağırlığı.
const PINS: Dictionary[String, Dictionary] = {
	"cogal": {"name": "ÇOĞALTAN", "text": "Çarpan top ikiye bölünür", "rare": 9.0, "tint": Color("7ee05a"), "r": 7.5, "wait": 2.4},
	"patlak": {"name": "PATLAYAN", "text": "Çevresindeki bütün çivileri çaldırır", "rare": 9.0, "tint": Color("ff7a3c"), "r": 8.0, "wait": 2.6},
	"koyun": {"name": "KOYUN ÇİVİ", "text": "Yürür. Çarpış dört kat sayar", "rare": 8.0, "tint": Color("e8f2ff"), "r": 8.5, "wait": 0.0},
	"obur": {"name": "TOP YİYEN", "text": "Topu yutar, iki kat değerle tükürür", "rare": 7.0, "tint": Color("58c25a"), "r": 9.0, "wait": 1.4},
	"kumar": {"name": "KUMARBAZ", "text": "Topun değeri ya x3 ya x0", "rare": 6.0, "tint": Color("c77dff"), "r": 8.0, "wait": 0.9},
	"durtuk": {"name": "DÜRTÜK", "text": "Dürtünce yakın topları yukarı fırlatır", "rare": 6.0, "tint": Color("ff9ab0"), "r": 7.5, "wait": 0.0},
	"sayan": {"name": "PARA SAYAN", "text": "Her sekizinci çarpışta makara döner", "rare": 7.0, "tint": Color("ffd23f"), "r": 8.0, "wait": 0.0},
	"mavi": {"name": "MAVİ EKRAN", "text": "Top çöker, değeriyle en üstten başlar", "rare": 5.0, "tint": Color("3f7bff"), "r": 8.0, "wait": 3.0},
	"zipzip": {"name": "ZIPZIP", "text": "Çok sert sektirir, tur çarpanı artar", "rare": 9.0, "tint": Color("3fd8c8"), "r": 9.0, "wait": 0.0},
	"simsek": {"name": "KAÇAK ELEKTRİK", "text": "Yakındaki dört çiviye çarpar", "rare": 5.0, "tint": Color("ffe95a"), "r": 7.5, "wait": 1.8},
	"altin": {"name": "ALTIN ÇİVİ", "text": "Top altınlanır: cepte 1.5 kat", "rare": 3.5, "tint": Color("ffc21f"), "r": 7.5, "wait": 1.0},
	"kedi": {"name": "PATİ", "text": "Altından geçen topa vurup geri yollar", "rare": 3.5, "tint": Color("ffb03a"), "r": 10.0, "wait": 1.8},
}
const SYMBOLS: Array[String] = ["7", "yavru", "hata", "koyun", "cerez", "tik"]
const NOTES: Array[Dictionary] = [
	{"id": "uc", "text": "İKİYE KATLA", "good": true}, {"id": "geri", "text": "BİR DAHA AT", "good": true}, {"id": "makara", "text": "MAKARAYI ÇEVİR", "good": true},
	{"id": "patla", "text": "HERKESE SELAM", "good": true}, {"id": "kardes", "text": "KARDEŞİM GELİYOR", "good": true}, {"id": "carpan", "text": "ÇARPAN +0.3", "good": true},
	{"id": "bos", "text": "( boş )", "good": false}, {"id": "kira", "text": "KİRAYI UNUTMA", "good": false},
]
const EVENTS: Dictionary[String, Dictionary] = {
	"yana": {"name": "YERÇEKİMİ YANA DÖNDÜ", "text": "Bir sağa bir sola. Çarpışlar 1.5 kat", "time": 12.0, "tint": Color("b8c4ff")},
	"dev": {"name": "DEV TOPLAR", "text": "Toplar iki kat iri, çarpışlar iki kat", "time": 13.0, "tint": Color("ff9a4a")},
	"grev": {"name": "ÇİVİLER GREVDE", "text": "Yarısı çalışmıyor, çalışana üç kat mesai", "time": 12.0, "tint": Color("ff8a8a")},
	"vergi": {"name": "VERGİ MEMURU", "text": "Durduğu cep öder gibi yapar. İadesi iki kat", "time": 13.0, "tint": Color("7ee08a")},
	"altin": {"name": "ALTIN DAKİKA", "text": "Bir dakika sürmez ama her şey iki kat", "time": 13.0, "tint": Color("ffd84a")},
	"yagmur": {"name": "TOP YAĞMURU", "text": "Tavan delindi, bedava top düşüyor", "time": 10.0, "tint": Color("ff8fd0")},
	"suru": {"name": "KOYUN SÜRÜSÜ", "text": "Altı koyun tahtaya girdi, çıkmıyor", "time": 14.0, "tint": Color("e8f2ff")},
	"dagitici": {"name": "AÇIK EL", "text": "Attığın top, tahtada en az olan takımın kâğıdıyla çıkar", "time": 13.0, "tint": Color("6fd6ff")},
}
const FELT := Color("2a1838")
const NEON := Color("ff4f7a")
const GOLD_TINT := Color("ffcf3f")

# ---------------------------------------------------------------- durum
var el := El.new()
## Bu seçimde kalan yenileme hakkı.
var _rolls := 1

## {at, home, kind, lv, evo, cool, flash, count, grow, way, off, copy, life, sulk, rest, beat, gild}
var _pins: Array[Dictionary] = []
## {at, vel, r, worth, hits, kind, age, last, last_age, stuck, gold, ghost, flat, note, back, hot, cards, card_age, mute}
var taban := Taban.new()
## Kovanın zıplayışından kalan süre: atacak top kalmayınca sol tık.
var _leap := 0.0
## Farenin üstünde durduğu özel çivi (adı ve işi yazılır).
var _look := {}
var _look_age := 0.0
var _balls: Array[Dictionary] = []
var _grid: Array[Array] = []
var _ammo := 3
var _shot_left := 0.0
var _shots := 0
var _round := 0
var _round_age := 0.0
var _round_sum := 0.0
var _round_wait := 0.0
var _hits := 0
var _mult := 1.0
var _nudges := 2
var _nudge_flash := 0.0
var _tilt := 0.0
var _angle := PI * 0.5
var _kova := 320.0
var _kova_pop := 0.0
var _caught := 0
var _returned := 0
var _craft := 0
var _craft_need := 2
var _offer: Array[String] = []
var _hold := ""
var _offer_age := 0.0
var _fund := 0.0
var _anger := 0
var _down := Vector2(0, 1)
var _flip := 0.0
var _flipped := false
var _spins := 0
## {left, reels, result}
var _slot := {}
var _slot_show := ["7", "yavru", "7"]
var _slot_flash := 0.0
var _slot_word := "MAKARA"
var _pairs: Array[Dictionary] = []
var _pair_left := 1.0
var _booms: Array[Dictionary] = []
var _bolts: Array[Dictionary] = []
var _event := {}
var _last_event := ""
var _next_event := 24.0
## Coşkuda ikinci olay da aynı anda sürer.
var _also := ""
var _wild_rain := 0.0
var _event_beat := 0.0
var _tax := 0.0
var _tax_at := 1
var _idle := 0.0
var _pocket_pop: Array[float] = [0, 0, 0, 0, 0, 0, 0]
var _quip := "Kurallar basit: kazanıyorsun."
var _quip_left := 4.0
var _face := 0
var _sheet: ImageTexture
var _off := Vector2.ZERO
var _bot_left := 0.0
var _bot_angle := PI * 0.5
var _bot_aim := Vector2(320, 150)


# ---------------------------------------------------------------- coşku (w3_cosku.gd)

const WILD_PAIRS: Array = [["yagmur", "suru"], ["yagmur", "dev"], ["yagmur", "yana"], ["dev", "suru"], ["yagmur", "altin"], ["dev", "altin"]]


func paused() -> bool:
	return not _offer.is_empty() or not _hold.is_empty() or el.show_left > 0.0


func wild_ready() -> bool:
	return _offer.is_empty() and _hold.is_empty() and el.show_left <= 0.0 and not taban.busy()


func wild_step(delta: float) -> void:
	_ammo = _ammo_max()
	_wild_rain -= delta
	if _wild_rain <= 0.0 and _balls.size() < 34:
		_wild_rain = 0.4
		_free_ball()


func wild_beat(n: int) -> void:
	_also = ""
	for which: String in WILD_PAIRS[n % WILD_PAIRS.size()]:
		_start_event(which)
	_also = WILD_PAIRS[n % WILD_PAIRS.size()][0]
	for i in 16 if n == WILD_PAIRS.size() - 1 else 3:
		_free_ball()


func wild_end() -> void:
	_also = ""


func _free_ball() -> void:
	_spawn(Vector2(randf_range(150, 490), 40), Vector2(randf_range(-60, 60), 10), 0.025 * (1.0 + up("puan")))


func begin() -> void:
	_grid.resize(13 * 12)
	el.k = self
	taban.k = self
	if not _unpack():
		_lay()
	_ammo = _ammo_max()
	_nudges = _nudge_max()
	_next_event *= rush()
	if not quiet:
		_paint()


func finish() -> void:
	_pack()


## Tahta kayda yazılır: oyuncunun kurduğu çiviler oyundan çıkınca da durur.
func _pack() -> void:
	var list := []
	for pin in _pins:
		if pin.life < 0.0:
			var real: bool = pin.copy <= 0.0
			list.append([pin.home.x, pin.home.y, pin.kind if real else PLAIN, pin.lv if real else 1, pin.evo and real])
	game.progress.tahta = list


func _unpack() -> bool:
	var list: Array = game.progress.tahta
	if list.size() != BOARD_PINS:
		return false
	for row: Variant in list:
		if not (row is Array and row.size() == 5 and row[2] is String and (row[2] == PLAIN or PINS.has(row[2]) or El.is_new(row[2]))):
			_pins.clear()
			return false
		var home := Vector2(clampf(W3Progress._clean(row[0]), 140, 500), clampf(W3Progress._clean(row[1]), 80, 300))
		var pin := _new_pin(home, row[2], clampi(int(W3Progress._clean(row[3])), 1, El.MOST))
		pin.evo = row[4] is bool and row[4] and PINS.has(row[2])
		_pins.append(pin)
	return true


func _new_pin(home: Vector2, kind := PLAIN, level := 1) -> Dictionary:
	return {"at": home, "home": home, "kind": kind, "lv": level, "cool": 0.0, "flash": 0.0, "count": 0, "grow": 0.0, "way": 1.0 if randf() < 0.5 else -1.0, "off": Vector2.ZERO, "copy": 0.0, "life": -1.0, "sulk": 0.0, "strike": false, "evo": false, "rest": 0.0, "beat": 0.0, "gild": 0.0, "lamp": ""}


func _lay() -> void:
	for row in 8:
		var odd := row % 2 == 1
		for n in 10 if odd else 9:
			_pins.append(_new_pin(Vector2(320.0 + (n - (4.5 if odd else 4.0)) * 38.0, 92.0 + row * 28.0)))
	_nail("zipzip", Vector2(320, 120))
	# Sv.2 başlar: ilk seçilen çivi hemen kaynaşabilsin.
	_nail("cogal", Vector2(240, 150))
	_nail("cogal", Vector2(240, 150))
	_nail("sayan", Vector2(400, 176))
	_nail("koyun", Vector2(300, 205))
	_nail("patlak", Vector2(350, 240))
	# Eski oyunun emeği boşa gitmesin.
	for n in mini(14, int(game.progress.feat(id) / 60.0)):
		_nail(_roll_pin(), Vector2(randf_range(160, 480), randf_range(95, 285)))


## En yakın çivinin yerine çakar; aynı türse birleşip güçlenir. Elle çakılan çivi başka takımla kaynaşabilir.
func _nail(kind: String, at: Vector2, by_hand := false) -> Dictionary:
	var pick := _closest(at)
	if pick.is_empty():
		return {}
	var what := el.what_if(kind, pick)
	if by_hand and what == "dolu":
		play("ret")
		fx.word(pick.at - Vector2(0, 18), "EN ÜST SEVİYE", RetroUI.ACCENT_RED, 10)
		return {}
	if by_hand and what == "kaynas":
		el.fuse(pick, kind)
		return pick
	if what in ["ayni", "dolu"] or by_hand and what == "besle":
		pick.lv = mini(El.MOST, int(pick.lv) + 1)
		note("yildiz", pick.at)
		fx.word(pick.at, "BİRLEŞTİ: %d. SEVİYE" % pick.lv, GOLD_TINT, 12)
	else:
		pick.kind = kind
		pick.lv = 1
		pick.copy = 0.0
		pick.evo = false
	pick.flash = 0.4
	pick.cool = 0.0
	return pick


func _closest(at: Vector2, only_plain := false) -> Dictionary:
	var pick := {}
	var low := INF
	for pin in _pins:
		if pin.life >= 0.0 or only_plain and pin.kind != PLAIN:
			continue
		var gap: float = (pin.home as Vector2).distance_to(at)
		if gap < low:
			low = gap
			pick = pin
	return pick


func _roll_pin() -> String:
	var rich := luck() * (1.0 + up("usta"))
	var sum := 0.0
	for kind in PINS:
		sum += _odds(kind, rich)
	var roll := randf() * sum
	for kind in PINS:
		roll -= _odds(kind, rich)
		if roll <= 0.0:
			return kind
	return "cogal"


func _odds(kind: String, rich: float) -> float:
	var rare: float = PINS[kind].rare
	return rare * rich if rare < 6.5 else rare


func _info(kind: String) -> Dictionary:
	return PINS[kind] if PINS.has(kind) else El.info(kind)


# ---------------------------------------------------------------- güçler

func _ammo_max() -> int:
	return 3 + int(up("top"))


func _nudge_max() -> int:
	return 2 + int(up("durt"))


func _kova_half() -> float:
	return minf(80.0, 17.0 * (1.0 + up("kova")) * reach() * (1.0 + (0.1 * _caught if baki("obur") else 0.0)))


func _skill(pin: Dictionary) -> float:
	return (1.0 + up("usta")) * (0.6 + 0.4 * int(pin.lv))


## Bir turda kaç top tuttuğun iş gelince sıfırdan sayılır.
func asked(name_id: String) -> void:
	if name_id == "dort":
		_caught = 0


## Tur çarpanı yükseldikçe zor yükselir.
func _raise(amount: float) -> void:
	_mult += amount / (1.0 + 3.0 * (_mult - 1.0))


func _is(event: String) -> bool:
	return _event.get("id", "") == event or _also == event and not _event.is_empty()


## Makara ve ödül çivilerinin para birimi.
func _unit() -> float:
	return 0.12 * (1.0 + up("puan")) * (1.0 + up("cep")) * strength() * (2.0 if _is("altin") else 1.0)


func _pocket_pay(n: int) -> float:
	var worth := POCKET_PAY[n]
	if has_up("fon"):
		if n in [0, 6]:
			worth = 3.0
		elif n in [2, 4]:
			worth = minf(12.0, 0.5 + _fund)
	return worth


func _ball_r(ball: Dictionary) -> float:
	return float(ball.r) * (1.9 if _is("dev") and not ball.flat else 1.0)


# ---------------------------------------------------------------- adım

func step(delta: float) -> void:
	if el.show_left > 0.0:
		el.step_show(delta)
		return
	_shot_left -= delta
	_tilt = maxf(0.0, _tilt - delta)
	_nudge_flash = maxf(0.0, _nudge_flash - delta * 3.0)
	_kova_pop = maxf(0.0, _kova_pop - delta * 4.0)
	_quip_left -= delta
	for n in 7:
		_pocket_pop[n] = maxf(0.0, _pocket_pop[n] - delta * 4.0)
	if not taban.busy():
		_step_event(delta)
	_step_slot(delta)
	_step_pins(delta)
	el.step(delta)
	taban.step(delta)
	if taban.open():
		_down = _down.lerp(Vector2(0, 1), 1.0 - exp(-delta * 7.0))
	else:
		if _offer.is_empty() and _hold.is_empty():
			_step_shoot(delta)
		else:
			_step_offer(delta)
		_step_kova(delta)
		_step_leap(delta)
		_step_down(delta)
	_step_nudge()
	_step_look(delta)
	_fill_grid()
	for n in range(_balls.size() - 1, -1, -1):
		if not _step_ball(_balls[n], delta):
			_balls.remove_at(n)
	if rule("kavga"):
		_step_fights()
	for n in range(_booms.size() - 1, -1, -1):
		_booms[n].left -= delta
		if _booms[n].left <= 0.0:
			var item := _booms[n]
			_booms.remove_at(n)
			_boom(item.at, item.reach, item.power)
	for n in range(_bolts.size() - 1, -1, -1):
		_bolts[n].left -= delta
		if _bolts[n].left <= 0.0:
			_bolts.remove_at(n)
	if not taban.busy():
		_step_round(delta)


func _step_shoot(delta: float) -> void:
	var way := pad.aim - MUZZLE
	if way.y < 8.0:
		way.y = 8.0
	_angle = clampf(way.angle(), 0.22, PI - 0.22)
	var pull := pad.fire or pad.tap
	if pad.move != Vector2.ZERO or pull or pad.alt:
		_idle = 0.0
	else:
		_idle += delta
	if baki("uyku") and _idle > 1.0:
		_angle = PI * 0.5 + sin(clock * 0.9) * 1.1
		pull = true
	if pull and _shot_left <= 0.0 and _ammo > 0:
		_shoot()


func _shoot() -> void:
	_shot_left = 0.26 / swift()
	_ammo -= 1
	var count := 1
	if randf() < up("cift"):
		count += 1
	if _ammo == 0 and combo("saganak"):
		count = maxi(3, count)
	for n in count:
		_shots += 1
		var turn := _angle + (n - (count - 1) * 0.5) * 0.14 + randf_range(-0.012, 0.012)
		var ball := _spawn(MUZZLE + Vector2.from_angle(turn) * 14.0, Vector2.from_angle(turn) * 250.0, 0.025 * (1.0 + up("puan")), 1 if has_up("kopek") and _shots % 3 == 0 else 0)
		if _is("dagitici"):
			ball.cards.append(_rarest_suit())
			ball.card_age = 0.0
	play("tokat", 1.3 + randf() * 0.2, 40, -4.0)
	fx.burst(MUZZLE + Vector2.from_angle(_angle) * 16.0, Color("fff2b8"), 4, 80.0)


func _spawn(at: Vector2, vel: Vector2, worth: float, kind := 0) -> Dictionary:
	var ball := {"at": at, "vel": vel, "r": BALL_R, "worth": worth, "boost": 1.0, "hits": 0, "kind": kind, "age": 0.0, "last": {}, "last_age": 9.0, "stuck": 0.0, "gold": 1.0, "ghost": false, "flat": false, "note": -1, "back": false, "hot": 0, "eaten": {}, "sit": randf_range(1.0, 4.0), "cards": [], "card_age": 9.0, "mute": false, "slap": -9.0, "saved": false, "kick": 0}
	if has_up("not"):
		ball.note = randi() % NOTES.size()
		if kind == 1 and combo("posta"):
			ball.note = randi() % 6
	if _balls.size() < taban.most():
		_balls.append(ball)
	return ball


## Tahtada en az çivisi olan takım; eşitse rastgele biri.
func _rarest_suit() -> String:
	var counts := {}
	for suit: String in El.ORDER:
		counts[suit] = 0
	for pin in _pins:
		if pin.kind != PLAIN and pin.life < 0.0:
			for suit: String in El.suits_of(pin.kind):
				counts[suit] += 1
	var least: int = counts.values().min()
	return El.ORDER.filter(func(suit: String) -> bool: return counts[suit] == least).pick_random()


func _step_round(delta: float) -> void:
	_round_age += delta
	# Son bir top hâlâ geziyorsa yeni tur beklemeden başlar.
	var busy := _balls.size() > 1 or not _balls.is_empty() and _shot_left > -1.6
	busy = busy and _shot_left > -8.0
	if _ammo > 0 or busy or not _offer.is_empty() or not _hold.is_empty():
		_round_wait = 0.0
		return
	_round_wait += delta
	if _round_wait < 0.25:
		return
	if has_up("dev") and _round_sum > 0.0:
		var ball := _spawn(MUZZLE + Vector2(0, 14), Vector2(randf_range(-90, 90), 60), _round_sum * 0.5)
		ball.flat = true
		ball.r = 17.0
		ball.kind = 0
		ball.note = -1
		fx.word(MUZZLE + Vector2(0, 30), "TUR TOPU", GOLD_TINT, 14, 1.0)
		play("roket", 0.8)
	_end_round()


func _end_round() -> void:
	if _round_sum > 0.0 and _mult >= 2.0:
		fx.word(Vector2(320, 190), "TUR %d  x%.1f" % [_round + 1, _mult], GOLD_TINT, 16, 1.0)
	_round += 1
	_craft += 1
	_round_age = 0.0
	_round_sum = 0.0
	_hits = 0
	_mult = 1.0
	_caught = 0
	_returned = 0
	_flipped = false
	_ammo = _ammo_max()
	_nudges = _nudge_max()
	_round_wait = 0.0
	if _craft >= (1 if asks("cak") or asks("birles") else _craft_need):
		_craft = 0
		_craft_need = mini(4, _craft_need + 1)
		_rolls = 1
		_deal_offer()
		play("yuzde")
		_talk("Bir çivi seç. İade yok.", 2)


## Üç çivi: iki kaynaşmış çivi varsa biri SON ÇİVİ kartıdır, biri de çoğu zaman tahtadakini büyütür.
func _deal_offer() -> void:
	_offer.clear()
	_offer_age = 0.0
	var plan := el.last_plan()
	if not plan.is_empty():
		_offer.append(plan.key)
	var mine: Array = _pins.filter(func(pin: Dictionary) -> bool: return PINS.has(pin.kind) and pin.life < 0.0 and pin.copy <= 0.0 and pin.lv < El.EVOLVE)
	if not mine.is_empty() and (randf() < 0.85 or asks("birles")):
		_offer.append(mine.pick_random().kind)
	while _offer.size() < 3:
		var kind := _roll_pin()
		if kind not in _offer:
			_offer.append(kind)


# ---------------------------------------------------------------- çivi seçme

func _card(n: int) -> Rect2:
	return Rect2(146 + n * 118, 122, 112, 130)


func _step_offer(delta: float) -> void:
	_offer_age += delta
	if _offer_age < (0.5 if _hold.is_empty() else 0.2):
		return
	if _hold.is_empty():
		if _rolls > 0 and (pad.fill or pad.tap and ROLL_AREA.has_point(pad.aim)):
			_rolls -= 1
			_deal_offer()
			play("ret", 1.2)
			return
		var pick := pad.digit - 1
		if pad.tap:
			for n in _offer.size():
				if _card(n).has_point(pad.aim):
					pick = n
		if baki("uyku") and _offer_age > 6.0:
			pick = randi() % 3
		if pick >= 0 and pick < _offer.size():
			var kind := _offer[pick]
			_offer.clear()
			_offer_age = 0.0
			play("dll_al")
			if El.LASTS.has(kind):
				el.finish_last()
				_shot_left = 0.3
				_pack()
			else:
				_hold = kind
				if not El.MIXES.keys().any(func(key: String) -> bool: return el.known("kay_" + key)) and _pins.any(func(pin: Dictionary) -> bool: return el.what_if(kind, pin) == "kaynas"):
					_quip_left = 0.0
					_talk("Mor halkaya çak. İkisi tek çivi olur.", 2)
		return
	if pad.tap and BOX.has_point(pad.aim) or baki("uyku") and _offer_age > 4.0:
		var target := pad.aim
		if not (pad.tap and BOX.has_point(pad.aim)):
			var pick := _closest(target)
			if not pick.is_empty() and el.what_if(_hold, pick) == "dolu":
				var plain := _closest(target, true)
				if not plain.is_empty():
					target = plain.home
		var pin := _nail(_hold, target, true)
		if pin.is_empty():
			return
		note(_hold, pin.at)
		job("cak")
		if pin.lv > 1 and PINS.has(pin.kind):
			job("birles")
		play("cit", 0.7)
		jolt(3.0)
		fx.ring(pin.at, _info(pin.kind).tint, 36.0)
		fx.burst(pin.at, _info(pin.kind).tint, 14)
		_hold = ""
		_shot_left = 0.3
		el._check_evolve(pin)
		_pack()


# ---------------------------------------------------------------- dürtme, kova, yerçekimi

func _step_nudge() -> void:
	if not pad.alt or _balls.is_empty():
		return
	if _nudges <= 0:
		# Hakkın bitti: tahta küser, kova bir süre kilitlenir ama kimse para kaybetmez.
		if _tilt <= 0.0:
			_tilt = 1.6
			note("tilt", pad.aim)
			fx.word(Vector2(320, 170), "TİLT!", RetroUI.ACCENT_RED, 20, 1.0)
			play("ret")
		return
	_nudges -= 1
	_nudge_flash = 1.0
	jolt(6.0, 0.2)
	play("kay", 0.8, 45, 8.0)
	_talk("Görmedim.", 3)
	for ball in _balls:
		var way: Vector2 = pad.aim - ball.at
		ball.vel = (ball.vel as Vector2) * 0.4 + way.limit_length(120.0) * 1.9 + Vector2(0, -90)
		if combo("sert"):
			ball.hot = 4
	for pin in _pins:
		if pin.kind != "durtuk":
			continue
		for ball in _balls:
			if (ball.at as Vector2).distance_to(pin.at) < 62.0 * reach():
				ball.vel = Vector2(randf_range(-80, 80), -330.0)
				ball.boost += 0.35 * _skill(pin)
				pin.flash = 0.3
				note("durtuk", pin.at)
				fx.word(ball.at, "HOP!", PINS.durtuk.tint, 12)
				play("avuc", 1.3)


func _step_kova(delta: float) -> void:
	var way := pad.move.x
	var speed := 270.0 * (1.0 + 0.6 * up("kova")) * swift()
	var half := _kova_half()
	if baki("uyku") and _idle > 1.0:
		var low := _lowest()
		if low.x > 0.0:
			way = clampf((low.x - _kova) / 12.0, -1.0, 1.0)
	elif absf(way) < 0.1 and _ammo == 0 and _offer.is_empty() and _hold.is_empty():
		# Atacak top kalmayınca kova fareyi izler.
		way = clampf((pad.aim.x - _kova) / 14.0, -1.0, 1.0)
	if _flip > 0.0:
		way = -way
	if _tilt > 0.0:
		way = 0.0
	_kova = clampf(_kova + way * speed * delta, BOX.position.x + half, BOX.end.x - half)


## Atacak top yokken sol tık boşa gitmesin: kova zıplar, topa kafa atar. Aynı topa iki kere, sonra ağzı açık durur.
func _step_leap(delta: float) -> void:
	if _leap <= 0.0:
		if pad.tap and _ammo == 0 and _shot_left <= 0.0 and _tilt <= 0.0 and _flip <= 0.0 and _offer.is_empty() and _hold.is_empty():
			_leap = LEAP
			play("zipla", 0.9, 60, -2.0)
		return
	_leap = maxf(0.0, _leap - delta)
	var top := KOVA_Y - _leap_high()
	for ball in _balls:
		if ball.flat or ball.stuck > 0.0 or ball.kick >= 2 or ball.vel.y < -100.0 or ball.age >= 15.0:
			continue
		if absf(ball.at.x - _kova) < _kova_half() + 9.0 and absf(ball.at.y - top) < 17.0:
			ball.kick += 1
			ball.vel = Vector2(clampf((ball.at.x - _kova) / _kova_half(), -1.0, 1.0) * 130.0, -470.0)
			ball.last = {}
			_kova_pop = 0.7
			fx.word(ball.at, ["KAFA!", "BİR DAHA!"][ball.kick - 1], RetroUI.SHIELD_BLUE, 12)
			play("avuc", 1.1, 40)


func _leap_high() -> float:
	return 40.0 * sin(PI * (1.0 - _leap / LEAP)) if _leap > 0.0 else 0.0


func _step_look(delta: float) -> void:
	if quiet:
		return
	var near := {}
	if _offer.is_empty() and _hold.is_empty() and not taban.busy():
		for pin in _pins:
			if pin.kind != PLAIN and pin.life < 0.0 and (pin.at as Vector2).distance_to(pad.aim) < 13.0:
				near = pin
	if near.is_empty() or not is_same(near, _look):
		_look_age = 0.0
	_look = near
	_look_age += delta


func _lowest() -> Vector2:
	var pick := Vector2(-1, -1)
	for ball in _balls:
		if ball.at.y > pick.y and ball.vel.y > -40.0:
			pick = ball.at
	return pick


func _step_down(delta: float) -> void:
	var goal := Vector2(0, 1)
	if _flip > 0.0:
		_flip -= delta
		goal = Vector2(0, -0.9)
	elif has_up("takla") and _round % 3 == 2 and not _flipped and _ammo == 0 and _balls.size() > 0 and _round_age > 1.0:
		_flipped = true
		_flip = 3.2
		shout("TAHTA TAKLA ATTI", Color("b8c4ff"))
		play("beta_ters")
		jolt(8.0, 0.4)
	if _is("yana"):
		goal = Vector2(signf(sin(_event.left * 1.5)) * 0.85, 0.42)
	_down = _down.lerp(goal, 1.0 - exp(-delta * 7.0))


# ---------------------------------------------------------------- toplar

func _fill_grid() -> void:
	for n in _grid.size():
		if not _grid[n].is_empty():
			_grid[n].clear()
	for pin in _pins:
		if pin.sulk > 0.0 or pin.strike:
			continue
		var wide := _pin_r(pin) + 12.0
		var at: Vector2 = pin.at
		var x0 := clampi(int((at.x - wide - BOX.position.x) / 32.0), 0, 11)
		var x1 := clampi(int((at.x + wide - BOX.position.x) / 32.0), 0, 11)
		var y0 := clampi(int((at.y - wide - BOX.position.y) / 32.0), 0, 11)
		var y1 := clampi(int((at.y + wide - BOX.position.y) / 32.0), 0, 11)
		for y in range(y0, y1 + 1):
			for x in range(x0, x1 + 1):
				_grid[y * 12 + x].append(pin)


func _pin_r(pin: Dictionary) -> float:
	var r: float = PIN_R if pin.kind == PLAIN else float(_info(pin.kind).r) * (1.25 if pin.evo else 1.0)
	return r * (1.0 + 0.3 * float(pin.grow))


## Yanlış dönerse top tahtadan çıkmıştır.
func _step_ball(ball: Dictionary, delta: float) -> bool:
	ball.age += delta
	ball.last_age += delta
	var at: Vector2 = ball.at
	var vel: Vector2 = ball.vel
	if ball.stuck > 0.0:
		ball.stuck -= delta
		if not ball.eaten.is_empty():
			ball.at = ball.eaten.at
			if ball.stuck <= 0.0:
				var pin: Dictionary = ball.eaten
				ball.eaten = {}
				ball.vel = Vector2(randf_range(-110, 110), -270.0) if _down.y > 0.0 else Vector2(randf_range(-110, 110), 200.0)
				ball.last = pin
				ball.last_age = 0.0
				pin.flash = 0.25
				play("birak", 1.5)
				fx.word(pin.at, "x2 TÜÜ!", PINS.obur.tint, 12)
		return true
	var r := _ball_r(ball)
	var heavy := FALL * (0.42 if rule("yercekimsiz") else 1.0)
	if ball.kind == 1:
		ball.sit -= delta
		if ball.sit <= 0.0:
			ball.sit = randf_range(3.0, 6.0)
			ball.stuck = 0.45
			fx.word(at, "KAŞ KAŞ", Color("ffd9a0"), 8)
			return true
		var goal := _dog_goal(ball)
		if goal != Vector2.ZERO:
			vel += (goal - at).normalized() * 380.0 * delta
	if rule("miknatis") and _tilt <= 0.0 and not ball.flat:
		var pull := Vector2(_kova, KOVA_Y) - at
		if pull.length() < 62.0 and _down.y > 0.0:
			vel += pull.normalized() * 260.0 * rule_power() * (1.0 + up("kova")) * delta
	vel += _down * heavy * delta
	vel = vel.limit_length(520.0)
	var parts := 3 if vel.length() * delta > 4.0 else 2
	for n in parts:
		var before := at
		at += vel * delta / parts
		if at.x < BOX.position.x + r:
			at.x = BOX.position.x + r
			vel.x = absf(vel.x) * 0.8 + 12.0
		elif at.x > BOX.end.x - r:
			at.x = BOX.end.x - r
			vel.x = -absf(vel.x) * 0.8 - 12.0
		if at.y < 60.0 and vel.y < 0.0:
			at.y = maxf(at.y, 34.0 + r)
			if at.y <= 34.0 + r:
				vel.y = absf(vel.y) * 0.75 + 30.0
		if ball.age < 15.0:
			var cell := _grid[clampi(int((at.y - BOX.position.y) / 32.0), 0, 11) * 12 + clampi(int((at.x - BOX.position.x) / 32.0), 0, 11)]
			for pin: Dictionary in cell:
				var gap: Vector2 = at - pin.at
				var need := _pin_r(pin) + r
				if gap.length_squared() >= need * need:
					continue
				if rule("yuvarla") and pin.kind == PLAIN and ball.r > 8.0 and not ball.flat:
					# İri top düz çiviyi ezip geçer.
					if pin.cool <= 0.0:
						pin.cool = 1.2
						pin.off = -gap.normalized() * 9.0
						ball.at = at
						_count_hit(ball, pin, 3.0)
					continue
				var way := gap.normalized() if gap.length_squared() > 0.01 else Vector2.UP
				at = pin.at + way * (need + 0.1)
				var into := vel.dot(way)
				if into < 0.0:
					var springy := 0.62 + (0.12 if rule("yercekimsiz") else 0.0)
					if pin.kind == "zipzip":
						springy = 1.25
					vel -= way * into * (1.0 + springy)
					if vel.length() < 70.0:
						vel += way * 40.0 + Vector2(randf_range(-22, 22), 0)
					vel.x += randf_range(-9, 9)
				if ball.last_age > 0.1 or not is_same(ball.last, pin):
					ball.at = at
					ball.vel = vel
					_touch(ball, pin)
					if ball.stuck > 0.0:
						return true
					at = ball.at
					vel = ball.vel
		if _down.y > 0.0 and not taban.open() and before.y < KOVA_Y and at.y >= KOVA_Y and absf(at.x - _kova) < _kova_half() + 2.0 and vel.y > 0.0:
			ball.at = at
			return _catch(ball)
	ball.at = at
	ball.vel = vel
	if taban.phase == "oyun":
		return taban.drain(ball) if taban.collide(ball) else true
	if at.y > POCKET_Y + 6.0:
		return _land(ball)
	return true


func _dog_goal(ball: Dictionary) -> Vector2:
	var low := 95.0
	var goal := Vector2.ZERO
	if combo("sadik"):
		for pair in _pairs:
			for pin: Dictionary in [pair.a, pair.b]:
				if not is_same(pin, ball.last) and (pin.at as Vector2).distance_to(ball.at) < 130.0:
					return pin.at
	for pin in _pins:
		if pin.kind == PLAIN or pin.cool > 0.0 or is_same(pin, ball.last):
			continue
		var gap: float = (pin.at as Vector2).distance_to(ball.at)
		if gap < low:
			low = gap
			goal = pin.at
	return goal


## Çarpışın parası: topa yazılır, cepte ödenir.
func _count_hit(ball: Dictionary, pin: Dictionary, times := 1.0) -> void:
	var worth := HIT * (1.0 + up("puan")) * strength() * times
	worth *= 1.0 + float(pin.grow) * 3.0
	if _is("grev"):
		worth *= 3.0
	if _is("dev"):
		worth *= 2.0
	if _is("yana"):
		worth *= 1.5
	if _flip > 0.0:
		worth *= 2.0
		if combo("talih"):
			_fund = minf(11.5, _fund + 0.04)
	if ball.hot > 0:
		ball.hot -= 1
		worth *= 3.0
	if pin.life >= 0.0:
		worth *= 4.0
	if pin.grow > 0.4:
		fx.word(pin.at, "ŞİŞ x%.1f" % (1.0 + pin.grow * 3.0), Color("7ee05a"), 9)
	pin.grow = 0.0
	pin.flash = 0.16
	ball.hits += 1
	job("elli", ball.hits)
	_hits += 1
	_raise(0.007)
	if not ball.flat:
		# Çok gezen top yorulur: sonraki çarpışlar biraz daha az yazar.
		ball.worth += worth / (1.0 + float(ball.hits) / 28.0)
		if rule("yuvarla"):
			ball.r = minf(13.0, float(ball.r) + 0.45 * rule_power())
	if ball.hits == 50:
		note("elli", ball.at)
	var scale := [1.0, 1.125, 1.25, 1.5, 1.667, 2.0]
	play("para_cakisma", 0.8 * float(scale[mini(int(ball.hits) / 2, 11) % 6]) * (2.0 if ball.hits >= 12 else 1.0) * 0.8, 24, 4.0)


func _touch(ball: Dictionary, pin: Dictionary) -> void:
	var kind: String = pin.kind
	var before: Dictionary = ball.last
	ball.last = pin
	ball.last_age = 0.0
	_count_hit(ball, pin, 4.0 * _skill(pin) if kind == "koyun" else (2.0 if kind != PLAIN else 1.0))
	if has_up("ask") and not before.is_empty():
		_check_love(ball, pin)
	if ball.flat:
		pin.off = ((pin.at as Vector2) - (ball.at as Vector2)).normalized() * 16.0
		jolt(2.0, 0.1)
		if kind != PLAIN and combo("gulle") and pin.cool <= 0.0:
			pin.cool = 1.0
			_booms.append({"at": pin.at, "reach": 52.0, "power": 1.0, "left": 0.05})
		return
	if kind == PLAIN:
		taban.touch(ball, pin)
		if pin.gild > 0.0:
			ball.gold = minf(2.5, float(ball.gold) + 0.12)
		return
	if pin.cool > 0.0:
		return
	if kind != "sayan" and PINS.has(kind):
		note(kind, pin.at)
	pin.cool = float(_info(kind).wait) / (1.0 + 0.25 * (int(pin.lv) - 1))
	_ring(ball, pin)
	el.deal(ball, pin)
	if rule("bulasma") and pin.copy <= 0.0 and not El.LASTS.has(kind) and kind not in ["koyun", "sayan"] and _copies() < 7:
		var near := {}
		var low := 58.0
		for other in _pins:
			var gap: float = (other.at as Vector2).distance_to(pin.at)
			if other.kind == PLAIN and gap < low:
				low = gap
				near = other
		if not near.is_empty():
			near.kind = kind
			near.lv = 1
			near.copy = 4.0 * rule_power()
			near.flash = 0.3
			fx.spores(pin.at, near.at, Color("3f7bff"))
			play("bulas", 1.2, 90)


func _copies() -> int:
	var sum := 0
	for pin in _pins:
		if pin.copy > 0.0:
			sum += 1
	return sum


## Özel çivinin işi.
func _ring(ball: Dictionary, pin: Dictionary) -> void:
	if el.ring(ball, pin):
		return
	var at: Vector2 = pin.at
	var tint: Color = PINS[pin.kind].tint
	var skill := _skill(pin)
	match str(pin.kind):
		"cogal":
			for n in int(pin.lv) if pin.lv > 2 else 1:
				var twin := _spawn(ball.at, (ball.vel as Vector2).rotated(randf_range(0.5, 1.0) * (1.0 if randf() < 0.5 else -1.0)), float(ball.worth) * minf(1.0, 0.5 * skill), ball.kind)
				twin.last = pin
				twin.last_age = 0.0
				twin.gold = ball.gold
				twin.boost = 1.0 + (float(ball.boost) - 1.0) * 0.5
				twin.back = ball.back
				twin.age = ball.age * 0.7
			fx.ring(at, tint, 22.0)
			play("dll_takas", 1.4)
		"patlak":
			_booms.append({"at": at, "reach": 48.0 + 8.0 * int(pin.lv), "power": skill, "left": 0.08})
		"obur":
			ball.eaten = pin
			ball.stuck = 0.8
			ball.boost += minf(3.0, skill)
			play("mo", 1.5)
			fx.word(at, "HAP", tint, 11)
		"kumar":
			if randf() < 0.55 + 0.03 * (luck() - 1.0) + 0.04 * (int(pin.lv) - 1):
				ball.boost += 2.0
				fx.word(at, "x3!", GOLD_TINT, 15)
				fx.burst(at, GOLD_TINT, 12)
				play("yuzde", 1.3)
			else:
				# Sıfırlansa da teselli kalır, makara da bir tur döner.
				ball.worth = 0.025 * (1.0 + up("puan"))
				ball.boost = 1.0
				_spins += 1
				fx.word(at, "x0. TESELLİ: MAKARA", tint, 10)
				play("ret", 0.8)
		"sayan":
			pin.count += 1
			if int(pin.count) % 8 == 0:
				note("sayan", at)
				pay(at, _unit() * 2.0 * skill, true)
				_spins += 1
				play("dll_al", 1.4)
		"mavi":
			ball.at = Vector2(clampf(ball.at.x, 160, 480), 62.0)
			ball.vel = Vector2(randf_range(-60, 60), 20.0)
			ball.stuck = 0.35
			ball.age = minf(ball.age, 5.0)
			ball.boost += 0.15 * skill
			fx.spores(at, ball.at, tint)
			fx.word(at, ":( YENİDEN", tint.lightened(0.4), 11)
			play("sok", 1.3)
		"zipzip":
			_raise(0.03 * skill)
			fx.ring(at, tint, 18.0, 0.2)
			play("zipla", 1.3, 60, 4.0)
		"simsek":
			var hit := 0
			for other in _pins:
				if hit < 3 + int(pin.lv) and not is_same(other, pin) and (other.at as Vector2).distance_to(at) < 78.0 and randf() < 0.6:
					hit += 1
					_bolts.append({"from": at, "to": other.at, "left": 0.2})
					_count_hit(ball, other, 2.0 * skill)
			play("sok", 1.7, 80)
		"altin":
			ball.gold = minf(2.5, float(ball.gold) + 0.3 + 0.2 * skill)
			fx.burst(at, GOLD_TINT, 10)
			play("kedi_miyav", 1.8, 200, -6.0)
		"kedi":
			ball.vel = Vector2(randf_range(-130, 130), -360.0 * _down.y)
			ball.boost += 0.2 * skill
			fx.word(at, "PATİ!", tint, 11)
			play("kedi_miyav", 1.2, 100)


func _boom(at: Vector2, reach_to: float, power: float) -> void:
	fx.ring(at, Color("ff9a3c"), reach_to, 0.3)
	fx.burst(at, Color("ffb84a"), 16, 170.0)
	jolt(4.0)
	play("patla", 1.5, 70, -5.0)
	var sum := 0.0
	for pin in _pins:
		var gap: float = (pin.at as Vector2).distance_to(at)
		if gap > reach_to or gap < 1.0:
			continue
		pin.flash = 0.2
		pin.off = ((pin.at as Vector2) - at).normalized() * 6.0
		sum += HIT * (1.0 + up("puan")) * strength() * power * (2.0 if pin.kind != PLAIN else 1.0)
		_hits += 1
		if pin.kind == "patlak" and pin.cool <= 0.0:
			pin.cool = float(PINS.patlak.wait)
			_booms.append({"at": pin.at, "reach": 48.0 + 8.0 * int(pin.lv), "power": _skill(pin), "left": 0.16})
	_raise(0.03)
	var near := {}
	for ball in _balls:
		var gap: Vector2 = ball.at - at
		if gap.length() < reach_to and ball.stuck <= 0.0:
			ball.vel = gap.normalized() * 260.0 + Vector2(0, -90.0 * _down.y)
			near = ball
	if not near.is_empty() and not near.flat:
		near.worth += sum
	else:
		pay(at, sum)


func _step_fights() -> void:
	for a in range(_balls.size() - 1, 0, -1):
		var one := _balls[a]
		if one.age < 0.5 or one.stuck > 0.0 or one.flat:
			continue
		for b in a:
			var two := _balls[b]
			if two.age < 0.5 or two.stuck > 0.0 or two.flat:
				continue
			if (one.at as Vector2).distance_to(two.at) < _ball_r(one) + _ball_r(two):
				two.worth = float(one.worth) + float(two.worth)
				two.r = minf(11.0, float(two.r) + 1.0)
				two.gold = maxf(one.gold, two.gold)
				two.boost = minf(6.0, maxf(one.boost, two.boost) + 0.8 * rule_power())
				two.vel = (two.vel as Vector2) * 0.5 + Vector2(randf_range(-80, 80), -170)
				fx.word(two.at, "GÜM!", Color("ff5c5c"), 11)
				fx.burst(two.at, Color("ff5c5c"), 9)
				play("tokat", 0.9)
				_balls.remove_at(a)
				# Yutulan top da cebe girmiş sayılır.
				feat()
				break


# ---------------------------------------------------------------- kova, cepler

func _catch(ball: Dictionary) -> bool:
	_caught += 1
	job("dort", _caught)
	_kova_pop = 1.0
	var times := 2.5 if combo("dipsiz") else 2.0
	if baki("obur"):
		times *= 1.0 + 0.15 * _caught
	if ball.flat:
		times = 1.6
	fx.ring(Vector2(_kova, KOVA_Y), RetroUI.ACCENT_GREEN, 34.0)
	play("dll_al", 1.0 + 0.08 * minf(_caught, 8))
	var again := _cash(ball, times, Vector2(_kova, KOVA_Y - 6.0))
	if not ball.flat and not ball.ghost and _returned < 2:
		_returned += 1
		_ammo += 1
		fx.word(Vector2(_kova, KOVA_Y - 22.0), "TOP GERİ GELDİ", RetroUI.ACCENT_GREEN, 10)
	if _caught == 4:
		note("kova3", Vector2(_kova, KOVA_Y))
		_talk("Bunu evde de yapıyor musun?", 1)
	return again


func _pocket_at(x: float) -> int:
	var edge := BOX.position.x
	for n in 7:
		edge += POCKET_WIDE[n]
		if x < edge:
			return n
	return 6


func _land(ball: Dictionary) -> bool:
	var n := _pocket_at(ball.at.x)
	_pocket_pop[n] = 1.0
	var at := Vector2(ball.at.x, POCKET_Y - 4.0)
	var bad := n in [2, 4]
	if bad and baki("istif") and not ball.back and not ball.flat:
		ball.back = true
		ball.at = Vector2(randf_range(200, 440), 60)
		ball.vel = Vector2(randf_range(-60, 60), 10)
		ball.age = 0.0
		fx.word(at, "ATMAM!", W3Forms.tint("istif"), 11)
		play("me", 0.8)
		return true
	var times := _pocket_pay(n)
	if bad and has_up("fon"):
		if _fund > 3.0:
			shout("FON BOŞALDI x%.1f" % times, Color("c77dff"))
			play("ileri")
		_fund = 0.0
	elif has_up("fon"):
		_fund = minf(11.5, _fund + 0.5)
	if bad and baki("hinc"):
		_anger += 1
		if _anger >= 5:
			_anger = 0
			_raise(0.5)
			shout("ÇİVİLER ÖFKELENDİ", W3Forms.tint("hinc"))
			for k in 4:
				_booms.append({"at": _pins[randi() % _pins.size()].at, "reach": 60.0, "power": 2.0, "left": 0.1 + k * 0.15})
	if n in [0, 6]:
		job("kenar")
		_talk(["Kenardan yürüyor.", "Ölçerek mi atıyorsun?", "Müdürü çağırıyorum."][randi() % 3], 1)
		play("yuzde", 1.4)
		fx.burst(at, GOLD_TINT, 20, 180.0, Vector2(0, -60))
		if baki("kibir"):
			_raise(1.0)
			fx.word(at - Vector2(0, 20), "ALKIŞ! +x1", W3Forms.tint("kibir"), 13)
	if n == 3:
		_spins += 1
	if _is("vergi") and n == _tax_at and not ball.flat:
		_tax += float(ball.worth) * _heat(ball) * maxf(1.0, times) * (1.0 + up("cep"))
		fx.word(at, "MAKBUZ KESİLDİ", Color("7ee08a"), 10)
		play("cirt", 1.2)
		feat()
		return false
	return _cash(ball, times, at)


## Topun kendi katları ile tur çarpanı toplanır.
func _heat(ball: Dictionary) -> float:
	return minf(6.0, float(ball.boost)) + float(ball.gold) + _mult - 2.0


## Topu bozdurur. Doğruysa top (notu yüzünden) oyunda kalır.
func _cash(ball: Dictionary, times: float, at: Vector2) -> bool:
	if not ball.flat and ball.cards.size() >= 2:
		el.open_hand(ball, at)
	ball.cards.clear()
	var worth: float
	if ball.flat:
		worth = float(ball.worth) * clampf(times, 1.0, 2.0)
	else:
		worth = float(ball.worth) * _heat(ball) * times * (1.0 + up("cep"))
		if _is("altin"):
			worth *= 2.0
		if ball.ghost:
			worth *= 0.5 * rule_power()
	var again := false
	if int(ball.note) >= 0:
		var slip := NOTES[ball.note]
		ball.note = -1
		fx.word(at - Vector2(0, 16), "\"%s\"" % slip.text, Color("fff2dc") if slip.good else Color("ff9a9a"), 10, 1.1)
		match str(slip.id):
			"uc":
				worth *= 2.0
			"geri":
				again = true
			"makara":
				_spins += 1
			"patla":
				_booms.append({"at": _pins[randi() % _pins.size()].at, "reach": 70.0, "power": 2.0, "left": 0.1})
			"kardes":
				_spawn(Vector2(randf_range(180, 460), 62), Vector2(0, 20), ball.worth * 0.6, 1).note = -1
			"carpan":
				_raise(0.3)
			"bos":
				worth *= 0.7
				note("mektup", at)
			"kira":
				worth *= 0.5
	var got := pay(at, worth, times >= 3.0 or worth > 6.0 * _unit())
	if got > 0.0 and not ball.flat:
		_round_sum += worth
	feat()
	score("top")
	if rule("tekrar") and not ball.ghost and not ball.flat:
		var ghost := _spawn(Vector2(clampf(ball.at.x, 170, 470), 60), Vector2(randf_range(-50, 50), 0), float(ball.worth) * 0.5)
		ghost.ghost = true
		ghost.boost = ball.boost
		ghost.stuck = 0.5
		ghost.note = -1
	if again:
		ball.at = Vector2(randf_range(200, 440), 60)
		ball.vel = Vector2.ZERO
		ball.age = 0.0
	return again


# ---------------------------------------------------------------- çiviler

func _step_pins(delta: float) -> void:
	for n in range(_pins.size() - 1, -1, -1):
		var pin := _pins[n]
		pin.cool = maxf(0.0, pin.cool - delta)
		pin.flash = maxf(0.0, pin.flash - delta)
		pin.sulk = maxf(0.0, pin.sulk - delta)
		pin.off = (pin.off as Vector2).lerp(Vector2.ZERO, 1.0 - exp(-delta * (0.6 if has_up("dev") else 3.0)))
		if rule("buyume"):
			pin.grow = minf(1.0, float(pin.grow) + delta * 0.075 * rule_power())
		if pin.copy > 0.0:
			pin.copy -= delta
			if pin.copy <= 0.0:
				pin.kind = PLAIN
				pin.lv = 1
		if pin.life >= 0.0:
			pin.life -= delta
			if pin.life < 0.0:
				_pins.remove_at(n)
				continue
		var at := taban.home(pin.home)
		if pin.kind in ["koyun", "karo+kupa"]:
			at = pin.at - pin.off * 0.0
			at.x += pin.way * 24.0 * delta
			if at.x < BOX.position.x + 14.0 or at.x > BOX.end.x - 14.0:
				pin.way = -pin.way
				at.x = clampf(at.x, BOX.position.x + 14.0, BOX.end.x - 14.0)
			at.y = taban.home(pin.home).y
			pin.at = at
		else:
			pin.at = at + pin.off
	if not has_up("ask"):
		return
	_pair_left -= delta
	for n in range(_pairs.size() - 1, -1, -1):
		if _pairs[n].a.sulk > 0.0 or _pairs[n].b.sulk > 0.0:
			_pairs.remove_at(n)
	if _pair_left <= 0.0 and _pairs.size() < 5:
		_pair_left = 0.8
		var one := _pins[randi() % _pins.size()]
		for k in 12:
			var two := _pins[randi() % _pins.size()]
			var gap: float = (one.at as Vector2).distance_to(two.at)
			if gap > 20.0 and gap < 62.0 and one.sulk <= 0.0 and two.sulk <= 0.0 and one.life < 0.0 and two.life < 0.0:
				_pairs.append({"a": one, "b": two, "ball": {}})
				break


func _check_love(ball: Dictionary, pin: Dictionary) -> void:
	for n in range(_pairs.size() - 1, -1, -1):
		var pair := _pairs[n]
		if not is_same(pair.a, pin) and not is_same(pair.b, pin):
			continue
		if pair.ball.is_empty() or not is_same(pair.ball.who, ball):
			pair.ball = {"who": ball, "pin": pin}
			continue
		if is_same(pair.ball.pin, pin):
			continue
		var middle: Vector2 = ((pair.a.at as Vector2) + (pair.b.at as Vector2)) * 0.5
		var gain := 0.25 * (2.0 if combo("sadik") else 1.0)
		_raise(gain)
		fx.word(middle, "AŞK! +x%.2f" % gain, Color("ff8fc0"), 13, 1.0)
		fx.burst(middle, Color("ff8fc0"), 16)
		play("me", 1.6)
		pair.a.sulk = 2.5
		pair.b.sulk = 2.5
		_pairs.remove_at(n)
		var babies := 0
		for other in _pins:
			if other.life >= 0.0:
				babies += 1
		if babies < 10:
			var baby := _new_pin(middle)
			baby.life = 14.0
			_pins.append(baby)
		return


# ---------------------------------------------------------------- makara

func _step_slot(delta: float) -> void:
	_slot_flash = maxf(0.0, _slot_flash - delta)
	if _slot.is_empty():
		if _spins > 0:
			_spins -= 1
			_slot = {"left": 1.15, "reels": _roll_slot(), "stop": 0}
			play("ray_kay", 1.4, 60, 2.0)
		return
	_slot.left -= delta * (1.0 + 0.4 * mini(_spins, 6))
	for n in 3:
		var stop := 0.7 - n * 0.32
		if _slot.left > stop:
			if int(clock * 22.0) != int((clock - delta) * 22.0):
				_slot_show[n] = SYMBOLS[randi() % SYMBOLS.size()]
		elif _slot.stop == n:
			_slot.stop = n + 1
			_slot_show[n] = _slot.reels[n]
			play("cit", 0.9 + n * 0.15, 20, -4.0)
	if _slot.left <= 0.0:
		_finish_slot(_slot.reels)
		_slot = {}


func _roll_slot() -> Array:
	var rich := (1.0 + 0.5 * up("makara")) * luck()
	var roll := randf()
	if asks("uclu"):
		roll *= 0.5
	if roll < 0.008 * rich:
		return ["7", "7", "7"]
	if roll < minf(0.4, 0.1 * rich):
		var one := SYMBOLS[1 + randi() % 5]
		return [one, one, one]
	var a := SYMBOLS[randi() % 6]
	var b := SYMBOLS[randi() % 6]
	if roll < 0.55:
		b = a
	var c := SYMBOLS[randi() % 6]
	while c == a and a == b:
		c = SYMBOLS[randi() % 6]
	return [a, b, c]


func _finish_slot(reels: Array) -> void:
	var at := Vector2(577, 196)
	var stake := _unit() * (1.0 + up("makara"))
	_slot_flash = 1.0
	if reels[0] == reels[1] and reels[1] == reels[2]:
		if reels[0] == "7":
			note("jackpot", at)
			job("uclu")
			_slot_word = "JACKPOT"
			shout("JACKPOT  7-7-7", GOLD_TINT)
			_slot_flash = 3.0
			pay(at, stake * 45.0, true)
			jolt(14.0, 0.8)
			play("buyuk_surum")
			_raise(2.0)
			for n in 18:
				var ball := _spawn(Vector2(BOX.position.x + 20 + n * 20, 40 + (n % 4) * 7), Vector2(randf_range(-40, 40), 10), 0.025 * (1.0 + up("puan")))
				ball.gold = 1.5
			_talk("BU MAKİNE BOZUK. ONUN SUÇU.", 2)
			return
		note("uclu", at)
		job("uclu")
		_slot_word = "ÜÇLÜ!"
		pay(at, stake * 7.0, true)
		play("yuzde")
		match str(reels[0]):
			"yavru":
				for n in 5:
					_spawn(Vector2(200 + n * 60, 46), Vector2(0, 20), 0.025 * (1.0 + up("puan")), 1)
				_slot_word = "BEŞ YAVRU"
			"hata":
				for n in 5:
					_booms.append({"at": _pins[randi() % _pins.size()].at, "reach": 60.0, "power": 2.0, "left": 0.1 + n * 0.14})
				_slot_word = "TOPLU HATA"
			"koyun":
				_herd(4)
				_slot_word = "SÜRÜ GELDİ"
			"cerez":
				_raise(1.0)
				_slot_word = "ÇARPAN +1"
			"tik":
				_ammo += 4
				_slot_word = "4 TOP DAHA"
		if combo("civili"):
			var pin := _closest(Vector2(randf_range(160, 480), randf_range(95, 285)), true)
			var mine := _pins.filter(func(one: Dictionary) -> bool: return one.kind != PLAIN and one.life < 0.0 and one.copy <= 0.0)
			if mine.size() < FREE_PINS and not pin.is_empty():
				pin.kind = _roll_pin()
				pin.flash = 0.5
				fx.word(pin.at, "BEDAVA ÇİVİ", GOLD_TINT, 11)
			else:
				# Tahta dolu: yeni çivi değil, seviye. Yoksa seçtiğin çivinin önemi kalmıyor.
				mine = mine.filter(func(one: Dictionary) -> bool: return one.lv < El.MOST)
				if not mine.is_empty():
					pin = mine.pick_random()
					pin.lv += 1
					pin.flash = 0.5
					fx.word(pin.at, "BEDAVA SEVİYE", GOLD_TINT, 11)
					el._check_evolve(pin)
			_pack()
		return
	if reels[0] == reels[1] or reels[1] == reels[2] or reels[0] == reels[2]:
		_slot_word = "ÇİFT"
		pay(at, stake * 1.2)
		play("al", 1.2)
	else:
		_slot_word = "TESELLİ"
		pay(at, stake * 0.25)


func _herd(count: int) -> void:
	for n in count:
		var pin := _new_pin(Vector2(randf_range(150, 490), 106.0 + (n % 6) * 28.0), "koyun")
		pin.life = 14.0
		_pins.append(pin)
	play("me")


# ---------------------------------------------------------------- olaylar

func _step_event(delta: float) -> void:
	if _event.is_empty():
		_next_event -= delta * event_pace()
		if _next_event <= 0.0 and _offer.is_empty() and _hold.is_empty():
			_start_event()
		return
	if not _offer.is_empty() or not _hold.is_empty():
		return
	_event.left -= delta
	_event_beat -= delta
	if _event.left <= 0.0:
		if _is("vergi") and _tax > 0.0:
			note("vergi", Vector2(320, 300))
			shout("VERGİ İADESİ: İKİ KATI", Color("7ee08a"))
			pay(Vector2(320, 300), _tax * 2.0, true)
			play("ileri")
			_tax = 0.0
		for pin in _pins:
			pin.strike = false
		_event = {}
		_next_event = randf_range(28.0, 42.0) * rush()
		return
	if _is("yagmur") and _event_beat <= 0.0:
		_event_beat = 0.5
		_spawn(Vector2(randf_range(150, 490), 40), Vector2(randf_range(-30, 30), 10), 0.025 * (1.0 + up("puan")))
	elif _is("vergi") and _event_beat <= 0.0:
		_event_beat = 3.2
		_tax_at = 1 + randi() % 5


func _start_event(pick := "") -> void:
	if taban.busy():
		taban.stop()
	if pick.is_empty():
		pick = fresh(EVENTS.keys().filter(func(what: String) -> bool: return what != _last_event))
	_last_event = pick
	_event = {"id": pick, "left": float(EVENTS[pick].time), "full": float(EVENTS[pick].time)}
	_event_beat = 0.0
	shout(EVENTS[pick].name, EVENTS[pick].tint)
	play("gorev", 0.8)
	match pick:
		"grev":
			for pin in _pins:
				pin.strike = randf() < 0.45 and pin.life < 0.0
			_talk("Çay molası sekiz saat olsun diyorlar.", 3)
		"suru":
			_herd(6)
		"vergi":
			_talk("Ben burada çalışmıyorum.", 3)
		"altin":
			_talk("Ne duruyorsun, at!", 2)
		"dagitici":
			_talk("İlk kâğıt benden. Gerisini tahta versin.", 2)


func _talk(words: String, face: int) -> void:
	if _quip_left > 1.0:
		return
	_quip = words
	_quip_left = 3.0
	_face = face


# ---------------------------------------------------------------- robot

func bot(delta: float) -> void:
	pad.move = Vector2.ZERO
	pad.fire = false
	if taban.open():
		taban.bot()
		return
	_bot_left -= delta
	if not _offer.is_empty():
		if _bot_left <= 0.0:
			_bot_left = 0.8
			# Orta karar oyuncu: çoğu zaman tahtadakini büyüteni ya da kaynaşanı seçer.
			var pick := randi() % 3
			for n in _offer.size():
				if El.LASTS.has(_offer[n]) or randf() < 0.6 and _pins.any(func(pin: Dictionary) -> bool: return el.what_if(_offer[n], pin) in ["ayni", "kaynas"]):
					pick = n
					break
			pad.digit = 1 + pick
		return
	if not _hold.is_empty():
		pad.aim = Vector2(randf_range(170, 470), randf_range(100, 280))
		var good := _pins.filter(func(pin: Dictionary) -> bool: return pin.life < 0.0 and el.what_if(_hold, pin) in ["ayni", "kaynas", "besle"])
		if not good.is_empty() and randf() < 0.7:
			pad.aim = good.pick_random().at
		if _bot_left <= 0.0:
			_bot_left = 0.8
			pad.tap = true
		return
	if _bot_left <= 0.0:
		_bot_left = 0.45
		_bot_angle = PI * 0.5 + randf_range(-1.0, 1.0)
		pad.alt = _nudges > 0 and _ammo == 0 and randf() < 0.25 and _lowest().y > 240.0
		pad.fire = true
	pad.aim = MUZZLE + Vector2.from_angle(_bot_angle) * 90.0
	var low := _lowest()
	if _ammo == 0 and low.y > 270.0 and absf(low.x - _kova) < 30.0 and randf() < 0.05:
		pad.tap = true
	if low.y > 180.0:
		# Orta karar oyuncu: kovayı geç ve kabaca götürür.
		pad.move.x = clampf((low.x + sin(clock * 1.7) * 26.0 - _kova) / 20.0, -1.0, 1.0) * 0.7 * (-1.0 if _flip > 0.0 else 1.0)


# ---------------------------------------------------------------- çizim

const TILE := 36
const ROLL_AREA := Rect2(258, 262, 124, 20)
const ORDER: Array[String] = ["duz", "cogal", "patlak", "koyun", "obur", "kumar", "durtuk", "sayan", "mavi", "zipzip", "simsek", "altin", "kedi"]

func _paint() -> void:
	var page := Image.create(TILE * 14, TILE * 2, false, Image.FORMAT_RGBA8)
	for n in ORDER.size():
		_paint_pin(page, n * TILE + 18, 18, ORDER[n])
	# Toplar: çelik, altın, hayalet, hata
	var ball_tints: Array[Color] = [Color("b9c4de"), GOLD_TINT, Color("8fd8ff"), Color("e2483d")]
	for n in 4:
		var x := n * TILE + 18
		_disc(page, x, TILE + 18, 15.0, RetroUI.INK_BLACK)
		_disc(page, x, TILE + 18, 13.0, ball_tints[n].darkened(0.35))
		_disc(page, x - 1, TILE + 17, 11.0, ball_tints[n])
		_disc(page, x - 4, TILE + 13, 5.0, ball_tints[n].lightened(0.45))
		_disc(page, x - 5, TILE + 12, 2.0, Color.WHITE)
	_sheet = ImageTexture.create_from_image(page)


func _disc(page: Image, x: int, y: int, r: float, hue: Color) -> void:
	for dy in range(-ceili(r), ceili(r) + 1):
		var half := sqrt(maxf(0.0, r * r - dy * dy))
		if half >= 0.5:
			page.fill_rect(Rect2i(x - roundi(half), y + dy, roundi(half) * 2 + 1, 1), hue)


func _dab(page: Image, x: int, y: int, w: int, h: int, hue: Color) -> void:
	page.fill_rect(Rect2i(x, y, w, h), hue)


func _paint_pin(page: Image, x: int, y: int, kind: String) -> void:
	var ink := RetroUI.INK_BLACK
	var tint: Color = Color("d8c7ea") if kind == PLAIN else PINS[kind].tint
	_disc(page, x, y, 15.0, ink)
	_disc(page, x, y, 13.0, tint.darkened(0.3))
	_disc(page, x - 1, y - 1, 11.0, tint)
	_disc(page, x - 5, y - 6, 3.0, tint.lightened(0.6))
	match kind:
		"duz":
			_dab(page, x - 5, y - 1, 11, 3, tint.darkened(0.45))
			_dab(page, x - 1, y - 5, 3, 11, tint.darkened(0.45))
		"cogal":
			_dab(page, x - 7, y - 1, 6, 2, ink)
			_dab(page, x - 5, y - 3, 2, 6, ink)
			_dab(page, x + 1, y - 1, 6, 2, ink)
			_dab(page, x + 3, y - 3, 2, 6, ink)
		"patlak":
			_dab(page, x - 1, y - 9, 3, 11, ink)
			_dab(page, x - 1, y + 5, 3, 3, ink)
		"obur":
			_disc(page, x, y + 3, 7.0, ink)
			for n in 4:
				_dab(page, x - 6 + n * 4, y - 3, 2, 4, Color.WHITE)
				_dab(page, x - 5 + n * 4, y + 6, 2, 3, Color.WHITE)
			_disc(page, x - 5, y - 8, 2.4, Color.WHITE)
			_disc(page, x + 5, y - 8, 2.4, Color.WHITE)
			_dab(page, x - 5, y - 8, 2, 2, ink)
			_dab(page, x + 5, y - 8, 2, 2, ink)
		"kumar":
			_dab(page, x - 8, y - 8, 17, 17, ink)
			_dab(page, x - 7, y - 7, 15, 15, Color("fff9ea"))
			for spot: Vector2i in [Vector2i(-5, -5), Vector2i(3, -5), Vector2i(-1, -1), Vector2i(-5, 3), Vector2i(3, 3)]:
				_dab(page, x + spot.x, y + spot.y, 3, 3, Color("e2483d"))
		"durtuk":
			_dab(page, x - 2, y - 9, 5, 12, ink)
			_dab(page, x - 1, y - 8, 3, 10, Color("fff2dc"))
			_dab(page, x - 6, y + 1, 13, 7, ink)
			_dab(page, x - 5, y + 2, 11, 5, Color("fff2dc"))
		"sayan":
			_dab(page, x - 7, y - 5, 15, 11, ink)
			_dab(page, x - 6, y - 4, 13, 9, Color("243b2a"))
			_dab(page, x - 1, y - 3, 3, 7, Color("7dff8a"))
			_dab(page, x - 3, y - 2, 2, 2, Color("7dff8a"))
		"mavi":
			_dab(page, x - 6, y - 5, 3, 3, Color.WHITE)
			_dab(page, x - 6, y + 2, 3, 3, Color.WHITE)
			_dab(page, x + 1, y - 4, 2, 9, Color.WHITE)
			_dab(page, x + 3, y - 6, 3, 2, Color.WHITE)
			_dab(page, x + 3, y + 5, 3, 2, Color.WHITE)
		"zipzip":
			_disc(page, x, y, 7.0, ink)
			_disc(page, x, y, 5.4, Color("fff9ea"))
			_disc(page, x, y, 3.0, Color("e2483d"))
		"simsek":
			_dab(page, x, y - 9, 4, 5, ink)
			_dab(page, x - 3, y - 5, 5, 4, ink)
			_dab(page, x - 5, y - 1, 11, 3, ink)
			_dab(page, x - 1, y + 2, 4, 3, ink)
			_dab(page, x - 3, y + 5, 3, 4, ink)
		"altin":
			_dab(page, x - 1, y - 7, 3, 15, Color("fffbe0"))
			_dab(page, x - 7, y - 1, 15, 3, Color("fffbe0"))
			_dab(page, x - 3, y - 3, 7, 7, Color("fffbe0"))


func _pic(n: int, row: int, at: Vector2, size: float, tint := Color.WHITE) -> void:
	draw_texture_rect_region(_sheet, Rect2(at - Vector2(size, size) * 0.5, Vector2(size, size)), Rect2(n * TILE, row * TILE, TILE, TILE), tint)


func _draw() -> void:
	if _sheet == null:
		return
	_off = shift()
	_draw_back()
	if taban.open():
		taban.draw_low(_off)
	else:
		_draw_pockets()
		taban.draw_cracks(_off)
	_draw_pins()
	if taban.open():
		taban.draw_high(_off)
	_draw_balls()
	el.draw_high(_off)
	_draw_gun()
	if not taban.open():
		_draw_kova()
	_draw_left()
	_draw_right()
	_draw_event()
	if not _offer.is_empty() or not _hold.is_empty():
		_draw_offer()
	if _look_age > 0.2 and not _look.is_empty():
		_draw_look()
	if el.show_left > 0.0:
		el.draw_show()


func _draw_back() -> void:
	draw_rect(Rect2(0, TOP, 640, 338), Color("160c20"))
	var page := W3Art.texture("oda_cakisma_arka")
	if page != null:
		draw_texture_rect_region(page, Rect2(0, TOP, 640, 338), Rect2(60, 0, 690, 414), Color(0.62, 0.55, 0.7))
	# Tahta: keçe, ışın demeti, ampuller
	var area := Rect2(BOX.position + _off, BOX.size)
	draw_rect(area.grow(9.0), RetroUI.INK_BLACK)
	draw_rect(area.grow(7.5), Color("8a1f3c") if not _is("altin") else Color("b07a12"))
	draw_rect(area.grow(6.0), Color("c9385a") if not _is("altin") else Color("f0b52e"))
	draw_rect(area.grow(2.0), RetroUI.INK_BLACK)
	draw_rect(area, FELT)
	var hub := MUZZLE + _off
	for n in 9:
		var a := 0.12 + n * (PI - 0.24) / 8.5 + sin(clock * 0.3) * 0.05
		var one := hub + Vector2.from_angle(a) * 420.0
		var two := hub + Vector2.from_angle(a + 0.16) * 420.0
		if n % 2 == 0:
			var ray := PackedVector2Array([hub, one, two])
			var cut := Geometry2D.intersect_polygons(ray, PackedVector2Array([area.position, Vector2(area.end.x, area.position.y), area.end, Vector2(area.position.x, area.end.y)]))
			for shape in cut:
				draw_colored_polygon(shape, Color(1.0, 0.45, 0.65, 0.09))
	for y in 11:
		for x in 12:
			var spot := area.position + Vector2(18 + x * 31.5, 22 + y * 27.0)
			draw_rect(Rect2(spot, Vector2(2, 2)), Color(1, 1, 1, 0.05))
	var glow := 0.5 + 0.5 * sin(clock * 3.0)
	draw_string(BOLD, area.position + Vector2(92, 190), "404", HORIZONTAL_ALIGNMENT_LEFT, -1, 110, Color(1.0, 0.35, 0.5, 0.07 + 0.03 * glow))
	var fast := _is("altin") or _slot_flash > 0.5 or _mult > 3.0
	for n in 58:
		var t := n / 58.0 * 1444.0
		var spot: Vector2
		if t < 388.0:
			spot = Vector2(126 + t, 20 + 1.5)
		elif t < 722.0:
			spot = Vector2(514, 20 + t - 388.0)
		elif t < 1110.0:
			spot = Vector2(514 - (t - 722.0), 361)
		else:
			spot = Vector2(126, 354 - (t - 1110.0))
		if spot.y < 24.0:
			continue
		var lit := (n + int(clock * (12.0 if fast else 4.0))) % 3 == 0
		draw_rect(Rect2(spot + _off - Vector2(2, 2), Vector2(4, 4)), Color("fff2a8") if lit else Color("7a4a1e"))
	if _down.y < 0.2 or absf(_down.x) > 0.3:
		# Yerçekiminin yönü oklarla görünür.
		for n in 12:
			var drift := fmod(clock * 90.0 + n * 57.0, 340.0)
			var from := area.get_center() + Vector2(((n * 71) % 340) - 170, ((n * 113) % 260) - 130) + _down * (drift - 170.0) * 0.5
			if area.grow(-20.0).has_point(from):
				draw_line(from, from + _down * 16.0, Color(0.75, 0.8, 1.0, 0.35), 2.0)
				draw_line(from + _down * 16.0, from + _down * 10.0 + _down.orthogonal() * 5.0, Color(0.75, 0.8, 1.0, 0.35), 2.0)
				draw_line(from + _down * 16.0, from + _down * 10.0 - _down.orthogonal() * 5.0, Color(0.75, 0.8, 1.0, 0.35), 2.0)


func _draw_pockets() -> void:
	var x := BOX.position.x + _off.x
	var y := POCKET_Y + _off.y
	for n in 7:
		var wide := POCKET_WIDE[n]
		var tint := POCKET_TINT[n]
		var pop := _pocket_pop[n]
		var area := Rect2(x, y - 2.0 * pop, wide, 30 + 2.0 * pop)
		draw_rect(area, tint.darkened(0.55).lerp(Color.WHITE, pop * 0.6))
		draw_rect(Rect2(area.position + Vector2(0, 14), Vector2(wide, 16)), tint.darkened(0.25).lerp(Color.WHITE, pop * 0.6))
		draw_rect(Rect2(area.position, Vector2(wide, 2)), tint)
		var words := "MAKARA" if n == 3 else "x" + str(snappedf(_pocket_pay(n) * (1.0 + up("cep")), 0.1)).trim_suffix(".0")
		var fund := n in [2, 4] and has_up("fon")
		var size := 9 if n == 3 else (13 if n in [0, 6] else 11) + (int(minf(5.0, _fund * 0.5)) if fund else 0)
		text(Vector2(x + wide * 0.5, y + 19 - pop * 4.0), words, size, GOLD_TINT if fund and _fund > 2.5 else Color.WHITE)
		if n > 0:
			draw_rect(Rect2(x - 2, y - 12, 4, 44), RetroUI.INK_BLACK)
			draw_rect(Rect2(x - 1, y - 11, 2, 42), Color("d8c7ea"))
		if _is("vergi") and n == _tax_at:
			stamp("antivirus", int(clock * 5.0) % 6, Vector2(x + wide * 0.5, y - 8), 0.6)
			if _tax > 0.0:
				text(Vector2(x + wide * 0.5, y - 32), "İADE BİRİKİYOR", 8, Color("7ee08a"))
		x += wide


func _draw_pins() -> void:
	el.draw_low(_off)
	for pair in _pairs:
		var a: Vector2 = pair.a.at + _off
		var b: Vector2 = pair.b.at + _off
		draw_dashed_line(a, b, Color(1.0, 0.55, 0.75, 0.5 + 0.3 * sin(clock * 5.0)), 2.0, 4.0)
		_heart((a + b) * 0.5 + Vector2(0, sin(clock * 4.0) * 1.5), 4.0 if pair.ball.is_empty() else 6.0)
	for pin in _pins:
		var at: Vector2 = pin.at + _off
		var kind: String = pin.kind
		var r := _pin_r(pin)
		var flash: float = pin.flash
		var size := r * 2.4 * (1.0 + flash * 1.6)
		var tint := Color.WHITE
		if pin.strike:
			tint = Color(0.45, 0.42, 0.5, 0.45)
		elif pin.sulk > 0.0:
			tint = Color(0.5, 0.5, 0.8, 0.4)
		elif kind != PLAIN and pin.cool > 0.0:
			tint = Color(0.62, 0.58, 0.68)
		if kind == PLAIN and pin.lamp != "":
			taban.draw_lamp(pin, at)
		draw_circle(at + Vector2(2, 3), r, Color(0, 0, 0, 0.3))
		if flash > 0.0:
			draw_circle(at, r + 5.0, Color(1.0, 0.95, 0.7, flash * 2.2))
		elif kind != PLAIN and pin.cool <= 0.0 and not pin.strike:
			draw_circle(at, r + 3.0 + sin(clock * 3.0 + at.x) * 0.8, Color(_info(kind).tint, 0.18))
		if pin.grow > 0.05:
			tint = tint.lerp(Color("a8ff7a"), pin.grow * 0.6)
		if pin.gild > 0.0:
			tint = Color("ffd23f")
		if kind != PLAIN and not pin.strike:
			# Takımın rengi çivinin çevresinde durur.
			var suits := El.suits_of(kind) if not El.LASTS.has(kind) else El.ORDER as Array
			for n in suits.size():
				draw_arc(at, r + 1.5, -PI * 0.5 + n * TAU / suits.size(), -PI * 0.5 + (n + 1) * TAU / suits.size(), 14, El.SUITS[suits[n]].tint, 1.6)
		match kind:
			"koyun" when not pin.evo:
				stamp("koyun", int(clock * 8.0) % 6, at, 0.4 * r / 8.5, tint, 0.0, pin.way < 0.0)
			"kedi" when not pin.evo:
				stamp("altin_kedi", int(clock * 4.0) % 6, at, 0.42 * r / 10.0 * (1.0 + flash), tint, -flash, sin(at.x + clock * 0.5) < 0.0)
			_ when pin.evo or El.is_new(kind):
				var spin := 0.0
				if kind == "karo+sinek":
					spin = pin.beat * 18.0
				elif kind == "sinek+maca":
					spin = -pin.beat * 4.0
				var beat := 0.12 * maxf(0.0, sin(clock * 5.0)) if kind == "kalp" else 0.0
				el.icon(kind, pin.evo, at, r * 2.7 * (1.0 + flash + beat), tint, spin, kind == "karo+kupa" and pin.way < 0.0)
			_:
				if pin.life >= 0.0:
					_heart(at, 5.0 + sin(clock * 8.0))
				else:
					_pic(ORDER.find(kind), 0, at, size, tint)
		if kind == "sayan":
			text(at + Vector2(0, r + 9), "%d/%d" % [int(pin.count) % (4 if pin.evo else 8), 4 if pin.evo else 8], 7, GOLD_TINT)
		if pin.strike and (int(pin.home.x) + int(pin.home.y)) % 5 == 0:
			draw_line(at, at + Vector2(0, -12), RetroUI.WOOD, 2.0)
			box(Rect2(at + Vector2(-13, -21), Vector2(26, 10)), RetroUI.PANEL_BEIGE, 1.0)
			text(at + Vector2(0, -13), "GREV", 8, RetroUI.ACCENT_RED, true, 0)
		if pin.copy > 0.0:
			draw_arc(at, r + 3.0, 0, TAU, 16, Color("3f7bff"), 1.5)
		if int(pin.lv) > 1:
			for n in int(pin.lv) - 1:
				var spot := at + Vector2((n - (int(pin.lv) - 2) * 0.5) * 5.0, -r - 5.0)
				draw_rect(Rect2(spot - Vector2(2, 2), Vector2(4, 4)), RetroUI.INK_BLACK)
				draw_rect(Rect2(spot - Vector2(1, 1), Vector2(2.5, 2.5)), GOLD_TINT)
	for bolt in _bolts:
		var from: Vector2 = bolt.from + _off
		var to: Vector2 = bolt.to + _off
		var middle := (from + to) * 0.5 + Vector2(randf_range(-7, 7), randf_range(-7, 7))
		draw_polyline(PackedVector2Array([from, middle, to]), bolt.get("tint", Color("ffe95a")), 3.0)
		draw_polyline(PackedVector2Array([from, middle, to]), Color.WHITE, 1.2)


## Farenin üstünde durduğu özel çivi: adı, seviyesi, takımı, işi.
func _draw_look() -> void:
	var info: Dictionary = El.EVOLVES[_look.kind] if _look.evo else _info(_look.kind)
	var name_line := "%s  Sv.%d" % [info.name, _look.lv]
	var suits := El.suits_of(_look.kind) if not El.LASTS.has(_look.kind) else []
	var wide := maxf(BOLD.get_string_size(name_line, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 14.0 * suits.size(), THIN.get_string_size(info.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x) + 12.0
	var at: Vector2 = _look.at
	var area := Rect2(clampf(at.x - wide * 0.5, BOX.position.x + 4.0, BOX.end.x - wide - 4.0), at.y + 16.0 if at.y < 250.0 else at.y - 46.0, wide, 28.0)
	box(area, RetroUI.PANEL_BEIGE)
	text(area.position + Vector2(6, 11), name_line, 9, RetroUI.TEXT_DARK, false, 0)
	for n in suits.size():
		el.card_at(suits[n], area.position + Vector2(wide - 10.0 - n * 13.0, 8), 13.0)
	draw_string(THIN, area.position + Vector2(6, 23), info.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.TEXT_DARK)


func _heart(at: Vector2, size: float) -> void:
	for pass_n in 2:
		var s := size + (1.6 if pass_n == 0 else 0.0)
		var hue := RetroUI.INK_BLACK if pass_n == 0 else Color("ff6fa5")
		draw_circle(at + Vector2(-s * 0.45, -s * 0.2), s * 0.55, hue)
		draw_circle(at + Vector2(s * 0.45, -s * 0.2), s * 0.55, hue)
		draw_colored_polygon(PackedVector2Array([at + Vector2(-s * 0.98, 0), at + Vector2(s * 0.98, 0), at + Vector2(0, s)]), hue)


func _draw_balls() -> void:
	for ball in _balls:
		if not ball.eaten.is_empty():
			continue
		var at: Vector2 = ball.at + _off
		var vel: Vector2 = ball.vel
		var r := _ball_r(ball)
		var kind := 3
		if ball.ghost:
			kind = 2
		elif ball.gold > 1.0 or ball.flat:
			kind = 1
		if vel.length() > 120.0 and ball.stuck <= 0.0:
			var tail := vel.normalized()
			for n in 3:
				draw_circle(at - tail * (5.0 + n * 4.5), r * (0.75 - n * 0.2), Color(1.0, 0.5, 0.5, 0.22) if kind == 3 else Color(1.0, 0.9, 0.5, 0.22))
		draw_circle(at + Vector2(2, 3), r, Color(0, 0, 0, 0.3))
		if ball.kind == 1:
			stamp("yavru", 6 if ball.stuck > 0.0 else int(clock * 14.0) % 6, at, 0.5 * r / BALL_R, Color.WHITE, clampf(vel.y * 0.001, -0.4, 0.4), vel.x < 0.0)
		else:
			_pic(kind, 1, at, r * 2.4, Color(1, 1, 1, 0.6) if ball.ghost else Color.WHITE)
			if kind == 3 and not ball.flat:
				draw_line(at + Vector2(-r, -r) * 0.32, at + Vector2(r, r) * 0.32, Color("fff9ea"), 1.4)
				draw_line(at + Vector2(r, -r) * 0.32, at + Vector2(-r, r) * 0.32, Color("fff9ea"), 1.4)
		if ball.hot > 0:
			draw_arc(at, r + 3.0, clock * 9.0, clock * 9.0 + 4.0, 10, Color("ffb03a"), 1.5)
		if int(ball.note) >= 0:
			draw_rect(Rect2(at + Vector2(3, -r - 7), Vector2(7, 8)), RetroUI.INK_BLACK)
			draw_rect(Rect2(at + Vector2(4, -r - 6), Vector2(5, 6)), RetroUI.PANEL_BEIGE)
		if not ball.cards.is_empty():
			el.draw_cards(ball, at, r)
		if ball.flat:
			text(at + Vector2(0, 5), "TUR", 11, RetroUI.INK_BLACK, true, 0)


func _draw_gun() -> void:
	var at := MUZZLE + _off
	var way := Vector2.from_angle(_angle)
	if _ammo > 0 and _offer.is_empty() and _hold.is_empty():
		# İlk çiviye kadar noktalı yol
		var spot := at + way * 14.0
		var vel := way * 250.0
		for n in 34:
			vel += _down * FALL * (0.42 if rule("yercekimsiz") else 1.0) * 0.016
			spot += vel * 0.016
			if n % 3 == 0:
				draw_rect(Rect2(spot - Vector2(1, 1), Vector2(2, 2)), Color(1, 1, 1, 0.75 - n * 0.018))
			var stop := spot.x < BOX.position.x + 4.0 or spot.x > BOX.end.x - 4.0
			for pin in _pins:
				if (pin.at as Vector2).distance_squared_to(spot) < 110.0:
					stop = true
			if stop:
				draw_arc(spot, 5.0, 0, TAU, 12, Color(1, 1, 1, 0.5), 1.2)
				break
	draw_rect(Rect2(at + Vector2(-26, -20), Vector2(52, 13)), RetroUI.INK_BLACK)
	draw_rect(Rect2(at + Vector2(-24, -20), Vector2(48, 11)), Color("5b6484"))
	draw_rect(Rect2(at + Vector2(-24, -20), Vector2(48, 2)), Color("93a0c4"))
	draw_set_transform(at, way.angle())
	var kick := 4.0 * clampf(_shot_left / 0.26, 0.0, 1.0)
	draw_rect(Rect2(-6 - kick, -9, 24, 18), RetroUI.INK_BLACK)
	draw_rect(Rect2(-4 - kick, -7, 20, 14), RetroUI.ACCENT_RED)
	draw_rect(Rect2(-4 - kick, -7, 20, 3), Color("ff9a86"))
	draw_rect(Rect2(13 - kick, -9, 5, 18), RetroUI.INK_BLACK)
	draw_rect(Rect2(14 - kick, -8, 3, 16), GOLD_TINT)
	draw_set_transform(Vector2.ZERO)
	draw_circle(at, 10.0, RetroUI.INK_BLACK)
	draw_circle(at, 8.0, Color("5b6484"))
	stamp("disket", 0, at + Vector2(0, -6), 0.36, Color.WHITE, 0.0, way.x < 0.0)


func _draw_kova() -> void:
	var at := Vector2(_kova, KOVA_Y - _leap_high()) + _off
	var half := _kova_half() * (1.0 + 0.12 * _kova_pop)
	var hue := Color("7fa8d8") if _tilt <= 0.0 else Color("8a8594")
	if rule("miknatis") and _tilt <= 0.0:
		for n in 3:
			var r := 26.0 + fmod(clock * 40.0 + n * 20.0, 60.0)
			draw_arc(at, r, PI + 0.5, TAU - 0.5, 14, Color(1.0, 0.5, 0.7, 0.3 * (1.0 - r / 90.0)), 2.0)
	var shape := PackedVector2Array([at + Vector2(-half, -4), at + Vector2(half, -4), at + Vector2(half - 6, 15), at + Vector2(-half + 6, 15)])
	draw_colored_polygon(PackedVector2Array([shape[0] + Vector2(-2, -2), shape[1] + Vector2(2, -2), shape[2] + Vector2(2, 2), shape[3] + Vector2(-2, 2)]), RetroUI.INK_BLACK)
	draw_colored_polygon(shape, hue)
	draw_rect(Rect2(at + Vector2(-half, -4), Vector2(half * 2.0, 4)), hue.lightened(0.45))
	draw_rect(Rect2(at + Vector2(-half + 3, -2), Vector2(half * 2.0 - 6, 2)), RetroUI.INK_BLACK)
	for n in 3:
		draw_line(at + Vector2((n - 1) * half * 0.55, 4), at + Vector2((n - 1) * half * 0.48, 13), hue.darkened(0.3), 2.0)
	if rule("miknatis"):
		stamp("miknatis", int(clock * 5.0) % 4, at + Vector2(0, 5), 0.36)
	if not game.progress.form.is_empty():
		stamp("baki", W3Forms.index(game.progress.form) * 3 + int(clock * 3.0) % 3, at + Vector2(half + 6, -8), 0.36)
	if _tilt > 0.0:
		text(at + Vector2(0, -10), "TİLT", 10, RetroUI.ACCENT_RED)


func _panel(area: Rect2, title: String, tint := Color("c9385a")) -> void:
	draw_rect(Rect2(area.position + Vector2(2, 3), area.size), Color(0, 0, 0, 0.4))
	draw_rect(area.grow(1.5), RetroUI.INK_BLACK)
	draw_rect(area, RetroUI.HEADER_DARK)
	draw_rect(Rect2(area.position, Vector2(area.size.x, 12)), tint)
	draw_rect(Rect2(area.position, Vector2(area.size.x, 1.5)), tint.lightened(0.4))
	text(area.position + Vector2(area.size.x * 0.5, 10), title, 8, RetroUI.TEXT_LIGHT, true, 0)


func _draw_left() -> void:
	_panel(Rect2(6, 30, 108, 68), "TUR %d" % (_round + 1))
	var heat := clampf((_mult - 1.0) / 4.0, 0.0, 1.0)
	var size := int(24 + 8 * heat + 2.0 * sin(clock * 10.0) * heat)
	text(Vector2(60, 72), "x%.2f" % _mult, size, Color.WHITE.lerp(GOLD_TINT, minf(1.0, heat * 2.0)))
	text(Vector2(60, 91), "%d çarpış" % _hits if not baki("hinc") else "%d çarpış  HINÇ %d/5" % [_hits, _anger], 8, RetroUI.TEXT_DIM)
	_panel(Rect2(6, 106, 108, 44), "TOPLAR")
	for n in mini(_ammo, 18):
		_pic(3, 1, Vector2(16 + (n % 9) * 11, 127 + (n / 9) * 12), 11.0)
	if _ammo == 0:
		text(Vector2(60, 138), "havada: %d" % _balls.size(), 9, RetroUI.TEXT_DIM)
	_panel(Rect2(6, 158, 108, 36), "DÜRTME (SAĞ TIK)", Color("8a4bd0"))
	for n in mini(_nudges, 8):
		stamp("disket_el", 2, Vector2(20 + n * 12.5, 183), 0.72)
	if _nudges == 0:
		text(Vector2(60, 187), "bitti, zorlama", 8, RetroUI.TEXT_DIM)
	el.draw_panel(Rect2(6, 202, 108, 32))
	# Krupiye
	draw_rect(Rect2(0, 322, 120, 38), RetroUI.INK_BLACK)
	draw_rect(Rect2(0, 324, 120, 36), Color("1f6b48"))
	draw_rect(Rect2(0, 324, 120, 3), Color("3aa873"))
	stamp("buldok_k", _face if _quip_left > 0.0 else (1 if int(clock * 0.5) % 5 == 0 else 0), Vector2(36, 300 + sin(clock * 3.0)), 0.95)
	draw_rect(Rect2(0, 324, 120, 3), Color("3aa873"))
	for n in 3:
		for k in 3 - n:
			draw_rect(Rect2(78 + n * 13, 318 - k * 4, 11, 5), RetroUI.INK_BLACK)
			draw_rect(Rect2(79 + n * 13, 319 - k * 4, 9, 3), [RetroUI.ACCENT_RED, GOLD_TINT, RetroUI.SHIELD_BLUE][n])
	if _quip_left > 0.0:
		var lines := THIN.get_multiline_string_size(_quip, HORIZONTAL_ALIGNMENT_LEFT, 98, 8)
		var area := Rect2(8, 262 - lines.y, 106, lines.y + 6)
		box(area, RetroUI.PANEL_BEIGE)
		draw_colored_polygon(PackedVector2Array([Vector2(44, area.end.y), Vector2(54, area.end.y), Vector2(44, area.end.y + 7)]), RetroUI.PANEL_BEIGE)
		draw_multiline_string(THIN, area.position + Vector2(5, 10), _quip, HORIZONTAL_ALIGNMENT_LEFT, 98, 8, -1, RetroUI.TEXT_DARK)


func _draw_right() -> void:
	# Tahtadaki özel çiviler
	var counts := {}
	for pin in _pins:
		if pin.kind != PLAIN and pin.life < 0.0:
			var key: String = pin.kind + ("!" if pin.evo else "")
			counts[key] = int(counts.get(key, 0)) + 1
	_panel(Rect2(526, 30, 108, 92), "ÇİVİ DESTEN", Color("4a7bd0"))
	var n := 0
	# Kıymetlisi önde: son, kaynaşmış, evrimli, sonra düz özel çiviler.
	for kind: String in El.LASTS.keys() + El.MIXES.keys() + El.EVO_ORDER.map(func(one: String) -> String: return one + "!") + PINS.keys():
		if not counts.has(kind) or n >= 15:
			continue
		var at := Vector2(537 + (n % 5) * 21, 54 + (n / 5) * 25)
		el.icon(kind.trim_suffix("!"), kind.ends_with("!"), at, 18.0)
		text(at + Vector2(8, 10), str(counts[kind]), 8, RetroUI.TEXT_LIGHT)
		n += 1
	# Slot makarası
	var area := Rect2(526, 140, 108, 116)
	var hot := _slot_flash > 0.0 and int(clock * 14.0) % 2 == 0
	draw_rect(area.grow(3.0), RetroUI.INK_BLACK)
	draw_rect(area.grow(1.5), GOLD_TINT if hot else Color("a8741a"))
	draw_rect(area, Color("8a1f3c"))
	draw_rect(Rect2(area.position, Vector2(108, 5)), Color("c9385a"))
	text(Vector2(580, 158), "7-7-7", 13, GOLD_TINT if not hot else Color.WHITE)
	for k in 3:
		var reel := Rect2(532 + k * 33, 166, 30, 42)
		draw_rect(reel.grow(1.5), RetroUI.INK_BLACK)
		draw_rect(reel, Color("fff4dc"))
		draw_rect(Rect2(reel.position, Vector2(30, 7)), Color("cdb894"))
		draw_rect(Rect2(reel.position + Vector2(0, 35), Vector2(30, 7)), Color("cdb894"))
		var rolling: bool = not _slot.is_empty() and _slot.stop <= k
		_symbol(_slot_show[k], reel.get_center() + Vector2(0, fmod(clock * 170.0, 16.0) - 8.0 if rolling else 0.0))
	draw_rect(Rect2(530, 186, 100, 1.5), Color(1, 0.2, 0.2, 0.6))
	draw_rect(Rect2(532, 214, 96, 15), RetroUI.INK_BLACK)
	text(Vector2(580, 225), "DÖNÜYOR" if not _slot.is_empty() else _slot_word, 9, Color("7dff8a"), true, 0)
	text(Vector2(580, 245), "Sırada %d çevirme" % _spins if _spins > 0 else "MAKARA cebi çevirir", 8, Color("ffc9d4"))
	draw_rect(Rect2(634, 170, 4, 34), RetroUI.INK_BLACK)
	draw_circle(Vector2(635, 170.0 + (20.0 if not _slot.is_empty() else 0.0)), 6.0, RetroUI.INK_BLACK)
	draw_circle(Vector2(635, 170.0 + (20.0 if not _slot.is_empty() else 0.0)), 4.5, RetroUI.ACCENT_RED)
	# Sıradaki çivi seçimi
	_panel(Rect2(526, 272, 108, 36), "YENİ ÇİVİYE", Color("2f8f5b"))
	for k in _craft_need:
		var wide := 100.0 / _craft_need
		draw_rect(Rect2(530 + k * wide, 289, wide - 2, 9), RetroUI.INK_BLACK)
		draw_rect(Rect2(531 + k * wide, 290, wide - 4, 7), RetroUI.ACCENT_GREEN if k < _craft else Color("3b3452"))
	text(Vector2(580, 306), "%d tur kaldı" % maxi(0, _craft_need - _craft), 7, RetroUI.TEXT_DIM, true, 0)
	if taban.open():
		text(Vector2(580, 330), "SOL TIK: ŞAPLAT", 10, RetroUI.ACCENT_AMBER)
		text(Vector2(580, 345), "%d şaplak" % taban.hits, 9, RetroUI.TEXT_LIGHT)
	elif _ammo > 0:
		text(Vector2(580, 330), "SOL TIK: AT", 10, RetroUI.ACCENT_GREEN)
		text(Vector2(580, 345), "SAĞ TIK: DÜRT", 9, Color("d79bff") if _nudges > 0 else RetroUI.TEXT_DIM)
	else:
		text(Vector2(580, 330), "A / D: KOVA", 10, RetroUI.ACCENT_AMBER)
		text(Vector2(580, 345), "SOL TIK: ZIPLA", 9, RetroUI.ACCENT_GREEN)


func _symbol(what: String, at: Vector2) -> void:
	match what:
		"7":
			text(at + Vector2(0, 10), "7", 26, RetroUI.ACCENT_RED)
		"yavru":
			stamp("yavru", 6, at, 0.72)
		"koyun":
			stamp("koyun", 0, at, 0.58)
		_:
			stamp(what, 0, at, 1.7)


func _draw_event() -> void:
	if _flip > 0.0:
		text(Vector2(320, 300), "TERS! ÇARPIŞLAR İKİ KAT  %.0f" % ceilf(_flip), 11, Color("b8c4ff"))
	if _event.is_empty() or float(_event.full) - float(_event.left) < 1.4:
		return
	var info := EVENTS[_event.id]
	var wide := maxf(BOLD.get_string_size(info.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x, THIN.get_string_size(info.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x) + 14.0
	var area := Rect2(320.0 - wide * 0.5, 62, wide, 25)
	draw_rect(area, Color(RetroUI.HEADER_DARK, 0.88))
	draw_rect(Rect2(area.position, Vector2(wide * _event.left / _event.full, 2.0)), info.tint)
	text(Vector2(320, 74), info.name, 10, info.tint, true, 0)
	draw_string(THIN, Vector2(320.0 - THIN.get_string_size(info.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x * 0.5, 83), info.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.TEXT_LIGHT)


func _draw_offer() -> void:
	if _hold.is_empty():
		draw_rect(Rect2(BOX.position, BOX.size), Color(0.06, 0.03, 0.1, 0.72))
		text(Vector2(320, 108), "ÇİVİ SEÇ: 1, 2, 3 YA DA TIKLA", 13, GOLD_TINT)
		for n in _offer.size():
			var kind := _offer[n]
			var info := _info(kind)
			var last := El.LASTS.has(kind)
			var slide := pow(1.0 - clampf(_offer_age * 4.0 - n * 0.25, 0.0, 1.0), 2.0)
			var area := _card(n)
			area.position.y += 200.0 * slide
			var over := area.has_point(pad.aim)
			if over:
				area.position.y -= 4.0
			draw_rect(Rect2(area.position + Vector2(4, 5), area.size), Color(0, 0, 0, 0.5))
			draw_rect(area.grow(3.0 if over else 2.0), GOLD_TINT if over else RetroUI.INK_BLACK)
			draw_rect(area, RetroUI.PANEL_BEIGE if not last else Color("e6d2ff"))
			draw_rect(Rect2(area.position, Vector2(area.size.x, 15)), (info.tint as Color).darkened(0.45) if not last else Color("5a2391"))
			text(area.position + Vector2(area.size.x * 0.5, 11), info.name if not last else "SON KAYNAŞMA", 9, RetroUI.TEXT_LIGHT, true, 2)
			var middle := area.position + Vector2(area.size.x * 0.5, 43)
			draw_circle(middle, 22.0, (info.tint as Color).lightened(0.55))
			var words: String = info.text
			if last:
				var plan := el.last_plan()
				if not plan.is_empty():
					el.icon(plan.a.kind, false, middle - Vector2(24, 0), 30.0)
					el.icon(plan.b.kind, false, middle + Vector2(24, 0), 30.0)
					text(middle + Vector2(0, 5), "+", 14, RetroUI.TEXT_DARK, true, 0)
				if not el.known("son_" + kind):
					words = "Ne çıkacağını kaynaştırınca görürsün."
			else:
				el.icon(kind, false, middle, 34.0 + 2.0 * sin(clock * 5.0 + n))
				el.card_at(El.OF_PIN[kind], area.position + Vector2(area.size.x - 13, 30), 22.0, 0.14)
			draw_multiline_string(THIN, area.position + Vector2(6, 78), words, HORIZONTAL_ALIGNMENT_CENTER, area.size.x - 12, 9, 3, RetroUI.TEXT_DARK)
			text(area.position + Vector2(9, 27), str(n + 1), 11, RetroUI.PEN_RED, true, 0)
			var hint := el.hint(kind)
			if hint[0] != "":
				draw_rect(Rect2(area.position + Vector2(0, 114), Vector2(area.size.x, 16)), Color(hint[1], 0.16))
				var size := 9
				while size > 6 and BOLD.get_string_size(hint[0], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > area.size.x - 6.0:
					size -= 1
				text(area.position + Vector2(area.size.x * 0.5, 125), hint[0], size, hint[1], true, 0)
		if _rolls > 0:
			var hot := ROLL_AREA.has_point(pad.aim)
			box(ROLL_AREA, RetroUI.PANEL_BEIGE if not hot else GOLD_TINT)
			text(ROLL_AREA.get_center() + Vector2(0, 4), "[F] YENİLE", 10, RetroUI.TEXT_DARK, true, 0)
		return
	var pick := _closest(pad.aim)
	# Neresi ne işe yarar: yeşil büyür, mor kaynaşır.
	var purple := Color("d79bff")
	for pin in _pins:
		if pin.life >= 0.0:
			continue
		var what := el.what_if(_hold, pin)
		if what in ["ayni", "besle", "kaynas"]:
			var tint := purple if what == "kaynas" else RetroUI.ACCENT_GREEN
			draw_circle(pin.at, 17.0 + 2.0 * sin(clock * 6.0), Color(tint, 0.22))
			draw_arc(pin.at, 17.0 + 2.0 * sin(clock * 6.0), 0, TAU, 20, tint, 1.6)
	draw_rect(Rect2(150, 288, 340, 17), Color(RetroUI.HEADER_DARK, 0.85))
	text(Vector2(320, 300), "YEŞİL: BÜYÜR   MOR: KAYNAŞIR   AYNI TAKIMIN YANI: BAĞ", 9, GOLD_TINT)
	if not pick.is_empty():
		var at: Vector2 = pick.at
		var what := el.what_if(_hold, pick)
		var tint: Color = {"kaynas": purple, "ayni": RetroUI.ACCENT_GREEN, "besle": RetroUI.ACCENT_GREEN, "koy": GOLD_TINT}.get(what, RetroUI.ACCENT_RED)
		if what == "dolu":
			var pulse := 13.0 + 2.0 * sin(clock * 12.0)
			draw_circle(at, pulse, Color(RetroUI.ACCENT_RED, 0.25))
			draw_arc(at, pulse, 0, TAU, 20, RetroUI.ACCENT_RED, 2.5)
			draw_line(at + Vector2(-5, -5), at + Vector2(5, 5), RetroUI.ACCENT_RED, 2.0)
			draw_line(at + Vector2(5, -5), at + Vector2(-5, 5), RetroUI.ACCENT_RED, 2.0)
		else:
			draw_arc(at, 13.0 + 2.0 * sin(clock * 8.0), 0, TAU, 20, tint, 2.0)
		if what == "koy":
			for pin in _pins:
				if El.OF_PIN[_hold] in El.suits_of(pin.kind) and (pin.at as Vector2).distance_to(at) < El.BOND:
					draw_dashed_line(at, pin.at, El.SUITS[El.OF_PIN[_hold]].tint, 2.0, 4.0)
		var words: String = {"ayni": "Sv.%d OLUR" % (int(pick.lv) + 1), "besle": "BESLE: Sv.%d" % (int(pick.lv) + 1), "sil": "YERİNE GEÇER", "dolu": "EN ÜST SEVİYE"}.get(what, "")
		if what == "kaynas":
			words = "KAYNAŞIR: " + el.title(El.pair(El.OF_PIN[_hold], El.OF_PIN[pick.kind]))
		if words != "":
			text(at + Vector2(0, -18), words, 10, tint)
	el.icon(_hold, false, pad.aim, 21.0)


func wild_skip() -> void:
	if taban.busy():
		taban.stop()
	_offer.clear()
	_hold = ""
	el.show_left = 0.0


## F2'nin hazır tahtaları: "kart" (kaynaşacak çivi elde), "el" (dört takım bağlı), "evrim" (hepsi evrimli), kaynaşmış ve son çiviler.
func demo(what: String) -> void:
	wild_skip()
	for pin in _pins:
		if pin.kind != PLAIN or pin.lv > 1:
			pin.kind = PLAIN
			pin.lv = 1
			pin.evo = false
			pin.at = pin.home
	var put := func(kind: String, at: Vector2, level := 1, evo := false) -> void:
		var pin := _closest(at)
		pin.kind = kind
		pin.lv = level
		pin.evo = evo
		pin.cool = 0.0
		pin.beat = 0.0
	match what:
		"taban":
			for item: Array in [["altin", 230, 150], ["sayan", 268, 150], ["kedi", 400, 150], ["zipzip", 320, 120], ["patlak", 320, 205], ["cogal", 230, 232], ["simsek", 410, 232]]:
				put.call(item[0], Vector2(item[1], item[2]), 2)
			_event = {}
			for n in _pins.size():
				if _pins[n].kind == PLAIN:
					_pins[n].lamp = (El.ORDER + ["ak"])[n % 5]
			taban.cool = 0.0
			taban.start()
		"kart":
			for item: Array in [["altin", 240, 150], ["kedi", 330, 176], ["cogal", 400, 150], ["patlak", 280, 232], ["obur", 380, 232]]:
				put.call(item[0], Vector2(item[1], item[2]), 2)
			_rolls = 1
			_offer.assign(["simsek", "zipzip", "sayan"])
			_offer_age = 0.0
		"el":
			var groups := [["altin", "kumar", "altin", 225], ["obur", "kedi", "obur", 285], ["cogal", "zipzip", "cogal", 350], ["patlak", "simsek", "patlak", 410]]
			for group: Array in groups:
				for n in 3:
					put.call(group[n], Vector2(group[3] + (n % 2) * 19, 148 + n * 28 + 28 * (groups.find(group) % 2)), 1)
		"evrim":
			for n in El.EVO_ORDER.size():
				put.call(El.EVO_ORDER[n], Vector2(200 + (n % 4) * 80, 120 + (n / 4) * 62), 3, true)
		_:
			if El.MIXES.has(what):
				for at: Vector2 in [Vector2(230, 150), Vector2(400, 150), Vector2(320, 205), Vector2(240, 260), Vector2(400, 260)]:
					put.call(what, at, 2)
				for item: Array in [["zipzip", 320, 120], ["patlak", 180, 205], ["obur", 460, 205], ["altin", 320, 270]]:
					put.call(item[0], Vector2(item[1], item[2]), 1)
				note("kay_" + what, Vector2(320, 180))
			else:
				put.call(what, Vector2(320, 190), 2)
				for item: Array in [["altin", 230, 150], ["kumar", 250, 178], ["cogal", 410, 150], ["zipzip", 390, 178], ["obur", 240, 250], ["kedi", 260, 278], ["patlak", 400, 250], ["simsek", 380, 278]]:
					put.call(item[0], Vector2(item[1], item[2]), 1)
				note("son_" + what, Vector2(320, 180))
	_ammo = maxi(_ammo, 5)
	for n in 6 if what != "kart" else 0:
		_spawn(Vector2(190 + n * 52, 42 + (n % 2) * 8), Vector2(randf_range(-30, 30), 10), 0.025 * (1.0 + up("puan")))


## W3_IZ=1 denemesinde: tahtada ne var?
func trace() -> String:
	var list := _pins.filter(func(pin: Dictionary) -> bool: return pin.kind != PLAIN and pin.life < 0.0).map(func(pin: Dictionary) -> String: return "%s%s%d" % [pin.kind, "!" if pin.evo else "", pin.lv])
	list.sort()
	return "tur %d  el %d  bağ %d  %s" % [_round, el.hands, el.links.size(), " ".join(PackedStringArray(list))]
