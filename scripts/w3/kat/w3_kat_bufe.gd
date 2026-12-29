extends W3Kat
## KAT 7, SLOP BÜFE: sipariş yetiştirme. Müşterinin balonundaki yığını aşağıdan yukarı dizer, köfteyi yeşilken ocaktan alır, tabağı verirsin.
## Bekleyen müşteri şişer (BÜYÜME): geç servis çok öder ama şişen, yanındakini sıkıştırır ve küserse olay çıkarır.
## Tezgâhtaki aletlerin sistemi (MUTFAK HATTI: tat, lezzet, evrim, kaynaşma) w3_bufe_hat.gd'dedir; tarif oradan değişir.

const Hat := preload("res://scripts/w3/kat/w3_bufe_hat.gd")
const RECIPES := Hat.RECIPES
## F2'den tek tuşla kurulan hazır hatlar (demo).
const DEMOS: Array[Dictionary] = [
	{"id": "hepsi", "name": "HAT: HER ŞEY DAHİL"},
	{"id": "evrim_a", "name": "EVRİMLER: ACI, TATLI"},
	{"id": "evrim_b", "name": "EVRİMLER: EKŞİ, TUZLU"},
	{"id": "kay_a", "name": "KAYNAŞMIŞ ÜÇ ALET"},
	{"id": "kay_b", "name": "KAYNAŞMIŞ ÖBÜR ÜÇÜ"},
	{"id": "sef", "name": "SON: YAPAY ŞEF"},
	{"id": "yanardag", "name": "SON: YANARDAĞ"},
	{"id": "dolap", "name": "SON: KARA BUZDOLABI"},
]

const NAME := "SLOP BÜFE"
const ICON := ["cerez", 0, 1.5, 4]
const HOW: Array[String] = [
	"Müşterinin balonundaki yığını aşağıdan yukarı diz, sonra ona tıkla.",
	"Malzeme: rakam tuşu ya da tıkla. BOŞLUK: tabağı uyan müşteriye ver.",
	"KÖFTE (2) ocağa girer, yeşilken bir daha 2. Sağ tık: çöpe at.",
	"Tabak giderken aletlerden geçer: yan yana iki tat LEZZET olur. [F]: kargo aç.",
]
const COUNT := "Doyan müşteri"
const SHOW := {
	"verb": "SİPARİŞİ DİZ, MÜŞTERİYE VER", "pay": "Doğru tabak para verir. Çabuk verirsen çok verir.",
	"steps": [["bak", "Balondaki yığına bak"], ["rakam", "Alttan üste aynısını diz"], ["tikla", "Müşteriye tıkla"]],
	"time": 11.0, "warm": 3, "goal": "3 müşteri doyur",
}
const JOBS: Array[Dictionary] = [
	{"id": "seri", "text": "Üst üste 6 kusursuz servis", "need": 6, "most": true, "did": "Kusursuz seri", "how": [["rakam", "Balondakinin aynısını diz"], ["sag", "Yanlış mı oldu? Çöpe at"]]},
	{"id": "gunun", "text": "Günün yemeğini 4 kez ver", "need": 4, "did": "Günün yemeği", "how": [["bak", "Adı yukarıda, isteyen x2 öder"], ["rakam", "Diz"], ["tikla", "Ver"]]},
	{"id": "lezzet", "text": "3 ayrı lezzet bul", "need": 3, "most": true, "did": "Bilinen lezzet", "how": [["f", "Kargoyu aç, aleti hatta koy"], ["bak", "Yan yana iki alet LEZZET yapar"]]},
	{"id": "fare", "text": "6 hırsız fareyi yakala", "need": 6, "event": "fare", "did": "Yakalanan fare", "how": [["bak", "Fareler malzeme çalıyor"], ["tikla", "Üstlerine tıkla"]]},
	{"id": "unlu", "text": "Eleştirmeni doyur", "need": 1, "sec": 75, "event": "elestiri", "did": "Doyan eleştirmen", "how": [["bak", "Üç tabak ister"], ["rakam", "Sırayla diz"], ["tikla", "Ver"]]},
	{"id": "pasta", "text": "Düğün pastasını yetiştir", "need": 1, "sec": 75, "event": "dugun", "did": "Yetişen pasta", "how": [["bak", "Katlar gelinin balonunda"], ["rakam", "Alttan üste diz"], ["tikla", "Geline ver"]]},
	{"id": "mesai", "text": "60 saniyede parayı topla", "need": 1, "sec": 60, "did": "Mesai", "how": [["bak", "Önce geliştirme al"], ["bak", "Sonra bildiğin her şeyi kullan"]]},
]

const WILD := {"name": "HERKES HER ŞEYİ YER", "text": "Tabağa ne koyarsan koy. Bir tabak bütün kuyruğu doyurur."}
const PEEK := {"sheet": "cerez", "frame": 0, "frames": 4, "line": "KAZANDIN MI? O zaman yemekler senden. Kuyruk şimdiden uzun."}
const BOARD: Array[Dictionary] = [
	{"id": "bahsis", "name": "BAHŞİŞ KAVANOZU", "text": "Herkes daha çok öder.", "cost": 7.0, "grow": 1.62, "most": 8, "value": 0.18, "unit": "x", "sheet": "cerez", "frame": 0},
	{"id": "ates", "name": "HARLI ATEŞ", "text": "Köfte daha çabuk pişer.", "cost": 6.0, "grow": 1.55, "most": 6, "value": 0.17, "unit": "x", "sheet": "hizlandirici", "frame": 0},
	{"id": "sabir", "name": "BEKLEME MÜZİĞİ", "text": "Müşterinin sabrı uzar.", "cost": 8.0, "grow": 1.55, "most": 6, "value": 0.13, "unit": "x", "sheet": "mp3", "frame": 0},
	{"id": "tabela", "name": "YANIP SÖNEN TABELA", "text": "Müşteri daha sık gelir.", "cost": 10.0, "grow": 1.6, "most": 7, "value": 0.16, "unit": "x", "sheet": "yalniz", "frame": 0},
	{"id": "ocak", "name": "OCAK GÖZÜ", "text": "Ocağa bir göz daha açılır.", "cost": 14.0, "grow": 2.3, "most": 3, "value": 1.0, "unit": "+", "base": 1.0, "sheet": "yama", "frame": 0},
	{"id": "derece", "name": "KÖFTE DERECESİ", "text": "Yeşil an uzar, köfte geç yanar.", "cost": 12.0, "grow": 1.6, "most": 5, "value": 0.5, "unit": "sn", "base": 2.0, "sheet": "boya_damla", "frame": 0},
	{"id": "menu", "name": "MENÜ YAPRAĞI", "text": "Yeni malzeme, yeni ve pahalı yemekler.", "cost": 30.0, "grow": 2.7, "most": 3, "value": 1.0, "unit": "+", "base": 3.0, "sheet": "dosya", "frame": 1},
	{"id": "tabure", "name": "TABURE", "text": "Tezgâha bir müşteri daha sığar.", "cost": 26.0, "grow": 2.4, "most": 3, "value": 1.0, "unit": "+", "base": 3.0, "sheet": "saksi", "frame": 1},
	{"id": "seri", "name": "ŞEF ŞAPKASI", "text": "Kusursuz serideki her servis kazancı biraz daha büyütür.", "cost": 22.0, "grow": 1.7, "most": 6, "value": 0.01, "unit": "%", "sheet": "yaldiz", "frame": 0},
	{"id": "yamyam", "kind": "u", "name": "MÜŞTERİ MÜŞTERİYİ YESİN", "text": "Sabrı biten müşteri gitmez, yanındakini yer. İkisinin hesabını tek başına, iki kat öder.", "bad": "Yenenin siparişi de midede kalır.", "cost": 70.0, "grow": 1.0, "most": 1, "need": 12.0, "value": 1.0, "unit": "+", "sheet": "inek", "frame": 0},
	{"id": "bant", "kind": "u", "name": "TEZGÂH YÜRÜSÜN", "text": "Tezgâh yürüyen bant olur. Sabır bitmez, herkes yarı kat fazla öder.", "bad": "Seri uzadıkça hızlanır. Ucundan düşen küser.", "cost": 160.0, "grow": 1.0, "most": 1, "need": 26.0, "value": 1.0, "unit": "+", "sheet": "yama", "frame": 1},
	{"id": "garson", "kind": "u", "name": "TERSTEN OKUYAN GARSON", "text": "Taslak garson arada bir siparişi kendi götürür. Ters yazdığı sipariş iki kat öder.", "bad": "Dört siparişten birini ters yazar: yukarıdan aşağı dizersin.", "cost": 280.0, "grow": 1.0, "most": 1, "need": 40.0, "value": 1.0, "unit": "+", "sheet": "taslak", "frame": 0},
	{"id": "menude", "kind": "u", "name": "MENÜDE MÜŞTERİ VAR", "text": "Müşteriye sağ tıkla: tabağa girer, eksik bütün malzemenin yerine geçer. O tabak iki buçuk kat eder.", "bad": "Görenlerin sabrı kaçar. 14 saniyede bir.", "cost": 480.0, "grow": 1.0, "most": 1, "need": 56.0, "value": 1.0, "unit": "+", "sheet": "koyun", "frame": 6},
	{"id": "sanat", "kind": "u", "name": "YANIK SANAT ESERİDİR", "text": "Yanık köfteli tabak çerçevelenir, üç kat fiyata gider.", "bad": "Yeşilken alınan köftenin kusursuzluk primi kalkar.", "cost": 800.0, "grow": 1.0, "most": 1, "need": 78.0, "value": 1.0, "unit": "+", "sheet": "tablo_raf", "frame": 0},
	{"id": "kazan", "kind": "u", "name": "DİPSİZ KAZAN", "text": "Çöpe giden her şey kazana düşer. Altı parçada taşar, tezgâhtaki herkes slop yer ve öder.", "bad": "Aç kalınca bir malzemeni yutar.", "cost": 1150.0, "grow": 1.0, "most": 1, "need": 105.0, "value": 1.0, "unit": "+", "sheet": "cop", "frame": 1},
]

const DEX: Array[Dictionary] = [
	{"id": "koyun", "name": "KISAYOL KOYUNU", "text": "Mutfağa kısa yoldan girmeye çalışır.", "rare": 0, "sheet": "koyun", "frame": 0},
	{"id": "paket", "name": "GÜNCELLEME PAKETİ", "text": "Yerken yüzde kaçta olduğunu söyler.", "rare": 0, "sheet": "paket", "frame": 0},
	{"id": "cikti", "name": "ÇIKTI", "text": "Fişi kendisi. Yine de fiş istiyor.", "rare": 0, "sheet": "cikti", "frame": 0},
	{"id": "yavru", "name": "YAVRU KÖPEK", "text": "Parası yok, gözleri var.", "rare": 1, "sheet": "yavru", "frame": 6},
	{"id": "antivirus", "name": "ANTİVİRÜS", "text": "Yemeği üç kez tarar. Yanık yemez.", "rare": 1, "sheet": "antivirus", "frame": 0},
	{"id": "inek", "name": "KURUMSAL İNEK", "text": "İki tabak yer. Fişi şirkete keser.", "rare": 1, "sheet": "inek", "frame": 0},
	{"id": "taslak", "name": "KARARSIZ TASLAK", "text": "Yarı yolda fikrini siler, baştan yazar.", "rare": 1, "sheet": "taslak", "frame": 0},
	{"id": "yarasa", "name": "ZİP YARASASI", "text": "Baş aşağı yer. Küserse malzeme çalar.", "rare": 2, "sheet": "yarasa", "frame": 2},
	{"id": "silgi", "name": "SİLGİ", "text": "Başkasının siparişini kemirir. Sana yarar.", "rare": 2, "sheet": "silgi", "frame": 0},
	{"id": "sihirbaz", "name": "KURULUM SİHİRBAZI", "text": "Ne istediğini adım adım söyler: İleri, İleri.", "rare": 2, "sheet": "sihirbaz", "frame": 0},
	{"id": "parmak", "name": "ALTI PARMAK", "text": "Altı kat ister. Parmak hesabı.", "rare": 2, "sheet": "alti_parmak", "frame": 0},
	{"id": "portre", "name": "ASİL PORTRE", "text": "Çerçevesinden çıkmadan yer. Bahşişi boldur.", "rare": 3, "sheet": "portre", "frame": 0},
	{"id": "hayalet", "name": "HAYALET MÜŞTERİ", "text": "2003'ten beri siparişini bekliyor.", "rare": 3, "sheet": "beta_paket", "frame": 0},
	{"id": "kedi", "name": "ALTIN KEDİ", "text": "Tezgâhtan bardak iter, sonra parasını öder.", "rare": 4, "sheet": "altin_kedi", "frame": 0},
	{"id": "elestirmen", "name": "BAŞ ELEŞTİRMEN", "text": "Üç tabak yer, dört yıldızı saklar.", "rare": 5, "sheet": "basyapit", "frame": 0},
	{"id": "kuru", "name": "EKMEK ARASI EKMEK", "text": "Vejetaryen. Bir de dürüst.", "rare": 0, "sheet": "yama", "frame": 0},
	{"id": "burger", "name": "SLOPBURGER", "text": "Etin nereden geldiğini piksel biliyor.", "rare": 0, "sheet": "yama", "frame": 1},
	{"id": "cift", "name": "ÇİFT ÇEKİRDEKLİ", "text": "İki köfte, tek iş parçacığı.", "rare": 2, "sheet": "yama", "frame": 1},
	{"id": "bolonez", "name": "KABLO BOLONEZ", "text": "Çatalı takınca yemek seni şarj eder.", "rare": 1, "sheet": "firca_izi", "frame": 0},
	{"id": "lazanya", "name": "SIKIŞTIRILMIŞ LAZANYA", "text": "Açınca dört kişilik oluyor.", "rare": 3, "sheet": "dosya", "frame": 1},
	{"id": "kabul", "name": "ÇEREZİ KABUL ET", "text": "Reddet düğmesi tabağın altında.", "rare": 2, "sheet": "cerez", "frame": 0},
	{"id": "kule", "name": "YIĞIN TAŞMASI", "text": "Isırmak için yönetici izni gerekir.", "rare": 3, "sheet": "cerez", "frame": 1},
	{"id": "balik", "name": "GÜNÜN DOSYASI", "text": "Bu sabah indirildi. Hâlâ kıpırdıyor.", "rare": 3, "sheet": "mp3", "frame": 0},
	{"id": "pasta", "name": "DÜĞÜN PASTASI.PSD", "text": "Yüz katman. Biri gizli, kimse bulamıyor.", "rare": 4, "sheet": "leke", "frame": 0},
	{"id": "kart", "name": "EKRAN KARTI IZGARASI", "text": "Oyun açılmıyor ama tost çok güzel.", "rare": 1, "sheet": "bufe_alet", "frame": 0},
	{"id": "tup", "name": "YANGIN TÜPÜ", "text": "Yangını söndürmez, cesaretlendirir.", "rare": 1, "sheet": "bufe_alet", "frame": 1},
	{"id": "kavanoz", "name": "ÇEREZ KAVANOZU", "text": "Tümünü kabul ettin. Kapağı kapanmıyor.", "rare": 1, "sheet": "bufe_alet", "frame": 2},
	{"id": "fan", "name": "PAMUK ŞEKER FANI", "text": "Bilgisayarı soğutmaz, şişmanlatır.", "rare": 1, "sheet": "bufe_alet", "frame": 3},
	{"id": "blender", "name": "BLENDER", "text": "Ne koyarsan koy, aynısını iki kere söyler.", "rare": 1, "sheet": "bufe_alet", "frame": 4},
	{"id": "fare", "name": "LİMON FARE", "text": "Sağ tıklayınca göze sıkar.", "rare": 1, "sheet": "bufe_alet", "frame": 5},
	{"id": "buzluk", "name": "BUZLUK", "text": "Kapağı açık kalmış. 2003'ten beri.", "rare": 1, "sheet": "bufe_alet", "frame": 6},
	{"id": "yazici", "name": "FİŞ YAZICISI", "text": "Kâğıt sıkıştı. Zaten hep sıkışıktı.", "rare": 1, "sheet": "bufe_alet", "frame": 7},
	{"id": "lez_karamel", "name": "KARAMEL PATLAMASI", "text": "Müşteri patladı. Yandakiler tatlı niyetine yedi.", "rare": 1, "sheet": "bufe_tat", "frame": 4},
	{"id": "lez_yangin", "name": "MİDE YANGINI", "text": "İtfaiye geldi, o da sipariş verdi.", "rare": 1, "sheet": "bufe_tat", "frame": 5},
	{"id": "lez_su", "name": "SU SU SU", "text": "Suyun fiyatını kimse sormadı.", "rare": 1, "sheet": "bufe_tat", "frame": 6},
	{"id": "lez_kriz", "name": "ŞEKER KRİZİ", "text": "Zıplıyor. Kapatma düğmesi bulunamadı.", "rare": 1, "sheet": "bufe_tat", "frame": 7},
	{"id": "lez_bagim", "name": "BAĞIMLILIK", "text": "Kalkmıyor. Tabureyle bütünleşti.", "rare": 2, "sheet": "bufe_tat", "frame": 8},
	{"id": "lez_tursu", "name": "TURŞU OLDU", "text": "İçeri müşteri girdi, dışarı turşu çıktı.", "rare": 2, "sheet": "bufe_tat", "frame": 9},
	{"id": "cift_aci", "name": "ÇİFTE ACI", "text": "Kulaktan duman çıkıyor. Normalmiş.", "rare": 1, "sheet": "bufe_tat", "frame": 10},
	{"id": "cift_tatli", "name": "DİŞ ÇÜRÜTEN", "text": "Altın diş tezgâhta kaldı. Bizimdir.", "rare": 1, "sheet": "bufe_tat", "frame": 11},
	{"id": "cift_eksi", "name": "YÜZ BURUŞTURAN", "text": "Yüz geri açılmadı.", "rare": 1, "sheet": "bufe_tat", "frame": 12},
	{"id": "cift_tuzlu", "name": "DENİZ SUYU", "text": "İçinden bir balık selam verdi.", "rare": 1, "sheet": "bufe_tat", "frame": 13},
	{"id": "tabak_dort", "name": "DÖRT MEVSİM", "text": "Aynı lokmada hem yanıyor hem üşüyor.", "rare": 2, "sheet": "bufe_tat", "frame": 14},
	{"id": "tabak_saf", "name": "TEK DERT", "text": "İnat da bir lezzettir.", "rare": 3, "sheet": "bufe_tat", "frame": 15},
	{"id": "tabak_hepsi", "name": "HER ŞEY DAHİL", "text": "Bileklik takmadan veremeyiz.", "rare": 4, "sheet": "bufe_tat", "frame": 16},
	{"id": "evrim_kart", "name": "MADENCİ IZGARASI", "text": "Dokuz fan, sıfır kâr. Köfte harika.", "rare": 3, "sheet": "bufe_alet", "frame": 8},
	{"id": "evrim_tup", "name": "EJDER TÜPÜ", "text": "Etiketinde 'çalkalamayınız' yazıyordu. Çalkalandı.", "rare": 3, "sheet": "bufe_alet", "frame": 9},
	{"id": "evrim_kavanoz", "name": "DİPSİZ KAVANOZ", "text": "Elini sokan omzuna kadar gidiyor.", "rare": 3, "sheet": "bufe_alet", "frame": 10},
	{"id": "evrim_fan", "name": "ŞEKER FIRTINASI", "text": "Hava durumu: yer yer pembe.", "rare": 3, "sheet": "bufe_alet", "frame": 11},
	{"id": "evrim_blender", "name": "SONSUZ BLENDER", "text": "Kapatma düğmesini de çekti.", "rare": 3, "sheet": "bufe_alet", "frame": 12},
	{"id": "evrim_fare", "name": "YEDİ DÜĞMELİ LİMON", "text": "Altısı ne işe yarıyor bilen yok.", "rare": 3, "sheet": "bufe_alet", "frame": 13},
	{"id": "evrim_buzluk", "name": "BUZUL ÇAĞI", "text": "Mamutlar sipariş vermek istiyor.", "rare": 3, "sheet": "bufe_alet", "frame": 14},
	{"id": "evrim_yazici", "name": "FİŞ SELİ", "text": "Durdur dedikçe bir tane daha basıyor.", "rare": 3, "sheet": "bufe_alet", "frame": 15},
	{"id": "kay_aci+tatli", "name": "ÇİKOLATA VOLKANI", "text": "Tatlı niyetine doğal afet.", "rare": 3, "sheet": "bufe_alet", "frame": 16},
	{"id": "kay_aci+eksi", "name": "MİKRODALGA", "text": "Metal koyma yazıyordu. Kendisi metal.", "rare": 3, "sheet": "bufe_alet", "frame": 17},
	{"id": "kay_aci+tuzlu", "name": "ŞARJLI TUZLUK", "text": "Yüzde yüz tuz. Fişten çekme.", "rare": 3, "sheet": "bufe_alet", "frame": 18},
	{"id": "kay_tatli+eksi", "name": "JÖLE TRAMBOLİN", "text": "Tabak geri geldi. Tabak yine geri geldi.", "rare": 3, "sheet": "bufe_alet", "frame": 19},
	{"id": "kay_tatli+tuzlu", "name": "MISIR.ZIP", "text": "Açınca dört katı yer kaplıyor.", "rare": 3, "sheet": "bufe_alet", "frame": 20},
	{"id": "kay_eksi+tuzlu", "name": "TURŞU MÜHRÜ", "text": "Resmî evrakta turşu.", "rare": 3, "sheet": "bufe_alet", "frame": 21},
	{"id": "son_sef", "name": "YAPAY ŞEF v9", "text": "Tarifleri uyduruyor ama çok emin.", "rare": 5, "sheet": "bufe_alet", "frame": 22},
	{"id": "son_yanardag", "name": "YANARDAĞ FIRIN", "text": "Pompei'de de açmışlar, tutmuş.", "rare": 5, "sheet": "bufe_alet", "frame": 23},
	{"id": "son_dolap", "name": "KARA BUZDOLABI", "text": "Işığı kapanınca içeride ne olduğunu biliyoruz artık.", "rare": 5, "sheet": "bufe_alet", "frame": 24},
]

const RULES: Dictionary = {
	"yuvarla": {"name": "YUVARLANAN TABAK", "text": "Verdiğin tabak tezgâhta yuvarlanır, yandaki müşteriyi de yarı fiyata doyurur."},
	"buyume": {"name": "İŞTAH KABARTAN", "text": "Bekleyen müşteri şişer, iki kata kadar öder. Şişen, yanındakini sıkıştırır."},
	"tekrar": {"name": "BİR DAHA AYNISINDAN", "text": "Doyan müşteri hayalet olup döner, aynı tabağı ister. Hiç acelesi yoktur."},
	"bulasma": {"name": "ONDAN İSTİYORUM", "text": "Servisi gören komşular aynı yemeği ister. Üst üste aynı tabak gittikçe çok öder."},
	"kavga": {"name": "SIRA KAVGASI", "text": "Sabırsız komşular dövüşür. Kazanan şişer, kaybedenin hesabını da öder."},
	"miknatis": {"name": "DEMİR KÖFTE", "text": "Yeşili bulan köfte, sırası geldiyse tabağa kendi uçar."},
	"yercekimsiz": {"name": "HAVADA SERVİS", "text": "Müşteriler tavana doğru süzülür, sabırları çok yavaş biter."},
}

const COMBOS: Array[Dictionary] = [
	{"id": "zincir", "a": "yamyam", "b": "menude", "name": "BESİN ZİNCİRİ", "text": "Birini yemiş müşteri tabağa girerse o tabak bir kat daha değerlidir."},
	{"id": "tren", "a": "bant", "b": "garson", "name": "SERVİS TRENİ", "text": "Garson banda biner: iki kat sık servis yapar."},
	{"id": "muze", "a": "sanat", "b": "kazan", "name": "MÜZE MUTFAĞI", "text": "Taşan kazan çağdaş sanattır. Slop iki kat fiyata gider."},
	{"id": "izgara", "a": "ocak", "b": "ates", "name": "SERİ IZGARA", "text": "Ocaktan alınan köftenin yerine yenisi kendiliğinden konur."},
	{"id": "salon", "a": "sabir", "b": "tabure", "name": "BEKLEME SALONU", "text": "Tezgâh tam doluyken herkes üçte bir fazla öder."},
	{"id": "alkis", "a": "seri", "b": "bahsis", "name": "ALKIŞLI HESAP", "text": "Her on kusursuz serviste tezgâhtaki herkes bahşiş atar."},
	{"id": "gununbaligi", "a": "menu", "b": "gol:kova", "name": "GÖLDEN SOFRAYA", "text": "Balıklı yemekler menüye girer, iki kat öder."},
]

const BAKI: Dictionary = {
	"istif": {"need": "ocak", "name": "DERİN DONDURUCU", "text": "Hiçbir köfteyi atmaz: pişen köfte yanmaz, yeşilde bekler."},
	"hinc": {"need": "seri", "name": "ACI SOS", "text": "Bir müşteri küserse sonraki üç tabağı öfkeyle basar: üçü de iki kat öder."},
	"uyku": {"need": "tabela", "name": "UYURGEZER AŞÇI", "text": "Uykusunda dizer: birkaç saniyede bir sıradaki malzeme kendiliğinden konur."},
	"kibir": {"need": "bahsis", "name": "ÜÇ YILDIZ", "text": "Her beş kusursuz serviste bir yıldız takar, zengin bir müşteri çağırır."},
	"obur": {"need": "menu", "name": "TADIM KAŞIĞI", "text": "Her beşinci tabaktan bir lokma alır. Ağzı doluyken (8 sn) herkes iki kat öder."},
}

const EVENTS: Array[Dictionary] = [
	{"id": "otobus", "name": "OTOBÜS MOLA VERDİ", "text": "Herkes aç, herkes basit yemek istiyor", "time": 16.0, "tint": "ff9a3c"},
	{"id": "denetci", "name": "DENETÇİ GELDİ", "text": "Üç kusursuz servis yap, ödülü kap. Yanık verme", "time": 20.0, "tint": "62d67a"},
	{"id": "dugun", "name": "DÜĞÜN SİPARİŞİ", "text": "Sekiz katlı pasta. Acele et, gelin sıkıldı", "time": 30.0, "tint": "ff8fd0"},
	{"id": "sigorta", "name": "SİGORTA ATTI", "text": "Ocak söndü. Şaltere TIKLA TIKLA", "time": 14.0, "tint": "9a8cff"},
	{"id": "fare", "name": "FARE İSTİLASI", "text": "İmleçler malzeme çalıyor. Üstlerine tıkla", "time": 14.0, "tint": "dfe8ee"},
	{"id": "karisik", "name": "MENÜ KARIŞTI", "text": "Tepsiler yer değiştirdi. Herkes yarı kat fazla öder", "time": 15.0, "tint": "6fd6ff"},
	{"id": "mutlu", "name": "MUTLU ON BEŞ SANİYE", "text": "Bütün hesaplar iki kat", "time": 15.0, "tint": "ffc93a"},
	{"id": "elestiri", "name": "ELEŞTİRMEN SOFRADA", "text": "Üç tabak yer. Bitirirsen servet bırakır", "time": 40.0, "tint": "ff6a5a"},
	{"id": "gurme", "name": "GURME TADIM", "text": "İstenen iki tadı yan yana getir, kargo hızlansın", "time": 15.0, "tint": "ff9f5a"},
]

## sheet, kaç kare, çizim boyu, sabır, ödeme, sıklık, ilk göründüğü servis sayısı, huyu.
const GUESTS: Array[Dictionary] = [
	{"id": "koyun", "sheet": "koyun", "frames": 6, "size": 1.28, "wait": 1.15, "tip": 1.0, "odds": 10.0, "from": 0},
	{"id": "paket", "sheet": "paket", "frames": 6, "size": 1.28, "wait": 1.0, "tip": 1.1, "odds": 9.0, "from": 0},
	{"id": "cikti", "sheet": "cikti", "frames": 4, "size": 2.07, "wait": 0.85, "tip": 1.15, "odds": 8.0, "from": 2},
	{"id": "yavru", "sheet": "yavru", "frames": 1, "first": 6, "size": 1.52, "wait": 1.4, "tip": 0.6, "odds": 5.0, "from": 5},
	{"id": "antivirus", "sheet": "antivirus", "frames": 6, "size": 1.22, "wait": 1.0, "tip": 1.3, "odds": 6.0, "from": 8},
	{"id": "inek", "sheet": "inek", "frames": 6, "size": 1.16, "wait": 1.5, "tip": 1.0, "odds": 5.0, "from": 10, "plates": 2},
	{"id": "taslak", "sheet": "taslak", "frames": 10, "size": 1.22, "wait": 1.2, "tip": 1.4, "odds": 5.0, "from": 14},
	{"id": "yarasa", "sheet": "yarasa", "frames": 5, "first": 1, "size": 1.04, "wait": 0.9, "tip": 1.5, "odds": 4.0, "from": 18},
	{"id": "silgi", "sheet": "silgi", "frames": 8, "size": 1.16, "wait": 1.1, "tip": 1.1, "odds": 3.0, "from": 22},
	{"id": "sihirbaz", "sheet": "sihirbaz", "frames": 5, "size": 0.62, "wait": 1.3, "tip": 1.9, "odds": 3.0, "from": 26},
	{"id": "parmak", "sheet": "alti_parmak", "frames": 6, "size": 1.28, "wait": 1.35, "tip": 1.0, "odds": 3.0, "from": 30},
	{"id": "portre", "sheet": "portre", "frames": 6, "size": 1.16, "wait": 0.75, "tip": 2.6, "odds": 1.3, "from": 16},
	{"id": "hayalet", "sheet": "beta_paket", "frames": 6, "size": 1.28, "wait": 1.6, "tip": 2.4, "odds": 1.2, "from": 20},
	{"id": "kedi", "sheet": "altin_kedi", "frames": 6, "size": 1.10, "wait": 0.6, "tip": 5.0, "odds": 0.4, "from": 24},
	{"id": "elestirmen", "sheet": "basyapit", "frames": 6, "size": 0.52, "wait": 2.4, "tip": 3.0, "odds": 0.0, "from": 0, "plates": 3},
	{"id": "gelin", "sheet": "koyun_pembe", "frames": 6, "size": 1.34, "wait": 1.4, "tip": 1.4, "odds": 0.0, "from": 0},
]
const CRITIC := 14
const BRIDE := 15
const GHOST := 12

## stack: aşağıdan yukarı malzeme numaraları.
const DISHES: Array[Dictionary] = [
	{"id": "kuru", "name": "EKMEK ARASI EKMEK", "stack": [1, 1], "worth": 2.4},
	{"id": "", "name": "SOSLU HİÇ", "stack": [1, 3, 1], "worth": 3.4},
	{"id": "burger", "name": "SLOPBURGER", "stack": [1, 2, 1], "worth": 4.6},
	{"id": "", "name": "SOSLU SLOPBURGER", "stack": [1, 2, 3, 1], "worth": 5.8},
	{"id": "", "name": "PİKSELLİ BURGER", "stack": [1, 2, 4, 1], "worth": 7.4},
	{"id": "cift", "name": "ÇİFT ÇEKİRDEKLİ", "stack": [1, 2, 4, 2, 1], "worth": 10.5},
	{"id": "", "name": "ERİYEN TOST", "stack": [1, 4, 3, 1], "worth": 6.2},
	{"id": "bolonez", "name": "KABLO BOLONEZ", "stack": [5, 2, 3], "worth": 9.0},
	{"id": "", "name": "KABLOLU BAĞLANTI", "stack": [5, 4, 3], "worth": 8.0},
	{"id": "lazanya", "name": "SIKIŞTIRILMIŞ LAZANYA", "stack": [5, 4, 5, 4, 3], "worth": 12.5},
	{"id": "kabul", "name": "ÇEREZİ KABUL ET", "stack": [6, 3, 6], "worth": 10.0},
	{"id": "", "name": "TATLI SERT", "stack": [1, 6, 2, 1], "worth": 12.0},
	{"id": "kule", "name": "YIĞIN TAŞMASI", "stack": [1, 2, 6, 4, 3, 1], "worth": 18.0},
	{"id": "balik", "name": "GÜNÜN DOSYASI", "stack": [1, 7, 3, 1], "worth": 9.0},
	{"id": "balik", "name": "HAM DOSYA", "stack": [7, 7], "worth": 7.5},
]
const CAKE: Array[int] = [1, 3, 1, 1, 3, 1, 1, 3]
const FOOD: Array[String] = ["", "EKMEK", "KÖFTE", "SOS", "PEYNİR", "KABLO", "ÇEREZ", "BALIK"]
const FOOD_TINT: Array[Color] = [Color.WHITE, Color("d99a52"), Color("8a4b36"), Color("e2483d"), Color("ffd24a"), Color("5fb8d8"), Color("b9793f"), Color("ff9a5a")]

const PRICE := 0.19
const RIM := 178.0
const BOARD_AT := Vector2(262, 284)
const STOVE := Rect2(424, 216, 206, 78)
const BIN := Vector2(54, 44)
const BIN_Y := 310.0
const TRASH := Vector2(394, 262)
const FUSE := Vector2(34, 236)
const RAW_TIME := 3.4
const GRAB_WAIT := 14.0
const POT_FULL := 6
const JOKER := 9

const STEEL := Color("8d9bb0")
const STEEL_LIGHT := Color("c3cedd")
const STEEL_DARK := Color("566176")
const COUNTER := Color("7a4a3a")
const COUNTER_LIGHT := Color("a5674a")
const GREEN_HOT := Color("8ed454")

## {g, x, seat, order, back, left, full, grow, served, plates, state, out, age, ate, ghost, note, mad, turn}
var _line: Array[Dictionary] = []
var _next := 0.4
## {food, cook 0 kusursuz 1 sıradan 2 yanık, fall, from, guest?}
var _plate: Array[Dictionary] = []
var _spoiled := false
var _joker_mult := 1.0
## Ocak gözleri: -1 boş, yoksa pişme süresi.
var _stove: Array[float] = [-1.0, -1.0, -1.0, -1.0]
var _streak := 0
var _best := 0
var _served := 0
var _event := {}
var _event_left := 0.0
var _event_next := 32.0
## Coşkuda ikinci olay da aynı anda sürer.
var _also := ""
var _event_tick := 0.0
var _event_last := ""
var _event_score := 0
var _gurme := ""
var _fuse := 0
var _dark := 0.0
var _mix: Array[int] = [1, 2, 3, 4, 5, 6, 7]
## Çalınan / yutulan tepsi: kalan süre.
var _gone: Array[float] = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
## Isırılan yerler: {seat, left}
var _bites: Array[Dictionary] = []
## {at, to, bin, vx, load}
var _mice: Array[Dictionary] = []
var _rolls: Array[Dictionary] = []
var _waiter := 6.0
var _waiter_run := {}
var _grab_wait := 0.0
var _pot := 0
var _pot_idle := 0.0
var _boil := 0.0
var _last_dish := -1
var _same := 0
var _rage := 0
var _full := 0.0
var _nap := 3.0
var _hand := 0.0
var _hand_at := Vector2.ZERO
var _shake_plate := 0.0
var _smoke := 0.0
var _belt := 0.0
var _tune := 0.0
var _bot_wait := 0.6
## Bu karenin sarsıntısı.
var _sway := Vector2.ZERO
## GÜNÜN YEMEĞİ: bunu isteyen iki kat öder.
var _special := 1
var _special_left := 28.0
## Mutfak hattı: aletler, yoldaki tabaklar, kargo.
var hat := Hat.new()


# ---------------------------------------------------------------- coşku (w3_cosku.gd)

const WILD_PAIRS: Array = [["otobus", "mutlu"], ["otobus", "fare"], ["mutlu", "karisik"], ["fare", "otobus"], ["mutlu", "fare"], ["otobus", "mutlu"]]


func paused() -> bool:
	return hat.busy()


func wild_ready() -> bool:
	return not hat.busy()


func wild_start() -> void:
	if _spoiled:
		_plate.clear()
		_spoiled = false


func wild_beat(n: int) -> void:
	_also = ""
	for which: String in WILD_PAIRS[n % WILD_PAIRS.size()]:
		if which != "karisik" or _bins() >= 4:
			_start_event(EVENTS.filter(func(item: Dictionary) -> bool: return item.id == which)[0])
	_also = WILD_PAIRS[n % WILD_PAIRS.size()][0]


func wild_step(_delta: float) -> void:
	_gone.fill(0.0)


## Coşku biter bitmez tabaktaki karma karışık yemek kimseye uymaz: silinir.
func wild_end() -> void:
	_also = ""
	_plate.clear()


func begin() -> void:
	hat.k = self
	hat.unpack()
	_line.clear()
	_event_next *= rush()


# ---------------------------------------------------------------- yardımcılar

func _is(event: String) -> bool:
	return not _event.is_empty() and (_event.id == event or _also == event)


func _seats() -> int:
	return 3 + lv("tabure")


func _seat_x(seat: int) -> float:
	return 62.0 + seat * 104.0


func _fishy() -> bool:
	return _fish_kinds() > 0 or combo("gununbaligi")


## İndirme Gölü'nde tutulan tür sayısı: balık tepsisini açar, balıklı yemeği pahalandırır.
func _fish_kinds() -> int:
	var many := 0
	for key: String in game.progress.dex:
		if key.begins_with("gol:"):
			many += 1
	return many


func _bins() -> int:
	return 3 + lv("menu")


func _bin_rect(slot: int) -> Rect2:
	return Rect2(10.0 + slot * 57.0, BIN_Y, BIN.x, BIN.y)


## Ekrandaki tepsi yerinde hangi malzeme var? (MENÜ KARIŞTI bunu bozar.)
func _food_in(slot: int) -> int:
	if slot == 6:
		return 7 if _fishy() else 0
	if slot >= _bins():
		return 0
	return _mix[slot] if _is("karisik") else slot + 1


func _slot_of(food: int) -> int:
	for slot in 7:
		if _food_in(slot) == food:
			return slot
	return -1


func _green() -> float:
	return (2.0 + up("derece")) * sqrt(reach())


func _want(guest: Dictionary) -> Array:
	var order: Array = guest.order
	if not bool(guest.back):
		return order
	var flipped := order.duplicate()
	flipped.reverse()
	return flipped


## Tabak bu müşterinin siparişinin başı mı? Joker her şeye uyar.
func _fits(guest: Dictionary) -> bool:
	if wild():
		return true
	var want := _want(guest)
	if _spoiled or _plate.size() > want.size():
		return false
	for i in _plate.size():
		if int(_plate[i].food) == JOKER:
			return true
		if int(_plate[i].food) != int(want[i]):
			return false
	return true


func _done_for(guest: Dictionary) -> bool:
	if not _fits(guest) or _plate.is_empty():
		return false
	if wild():
		return true
	return _plate.size() == (guest.order as Array).size() or int(_plate[-1].food) == JOKER


## Antivirüs yanık köfteyi geri çevirir.
func _refuses(guest: Dictionary) -> bool:
	if wild() or has_up("sanat") or str(GUESTS[int(guest.g)].id) != "antivirus":
		return false
	for item in _plate:
		if int(item.cook) == 2:
			return true
	return false


func _waiting(guest: Dictionary) -> bool:
	return guest.state == "bekler"


## Şu an kime çalışılıyor: tabağa uyanların en sabırsızı.
func _focus() -> Dictionary:
	var best := {}
	var low := INF
	for guest in _line:
		if _waiting(guest) and _fits(guest):
			var score_of := float(guest.left) if not has_up("bant") else float(guest.x) * 0.1
			if int(guest.g) == CRITIC or int(guest.g) == BRIDE:
				score_of *= 0.5
			if score_of < low:
				low = score_of
				best = guest
	return best


# ---------------------------------------------------------------- adım

func finish() -> void:
	hat.pack()


func step(delta: float) -> void:
	_tune += delta
	# Seçim ve kaynaşma gösterisi sırasında mutfak durur.
	if hat.show_left > 0.0:
		hat.step_show(delta)
		return
	if hat.busy():
		hat.step_offer(delta)
		return
	_hand = maxf(0.0, _hand - delta * 5.0)
	_shake_plate = maxf(0.0, _shake_plate - delta)
	_grab_wait -= delta
	_full = maxf(0.0, _full - delta)
	_boil = maxf(0.0, _boil - delta)
	for i in _gone.size():
		_gone[i] = maxf(0.0, _gone[i] - delta)
	for i in range(_bites.size() - 1, -1, -1):
		_bites[i].left -= delta
		if float(_bites[i].left) <= 0.0:
			_bites.remove_at(i)
	for item in _plate:
		item.fall = minf(1.0, float(item.fall) + delta * 5.0 * swift())
	_special_left -= delta
	if _special_left <= 0.0:
		_special_left = 30.0
		_special = _pool().pick_random()
		play("sihir", 1.2, 200, -8.0)
	_step_event(delta)
	_step_stove(delta)
	_step_line(delta)
	_step_rolls(delta)
	_step_waiter(delta)
	_step_pot(delta)
	_step_mice(delta)
	hat.step(delta)
	if hat.busy():
		return
	if pad.fill and hat.can_open():
		hat.open()
		return
	if baki("uyku"):
		_nap -= delta
		if _nap <= 0.0:
			_nap = 1.7
			_sleep_cook()
	if pad.digit > 0 and pad.digit <= 7:
		_use_bin(pad.digit - 1)
	if pad.tap:
		_click()
	if pad.alt:
		_right_click()
	if pad.hop:
		_serve_any()


func _click() -> void:
	for i in range(_mice.size() - 1, -1, -1):
		var at: Vector2 = _mice[i].at
		if at.distance_to(pad.aim) < 22.0:
			_mice.remove_at(i)
			job("fare")
			pay(at, 1.1 * _side(), true)
			fx.burst(at, Color.WHITE, 14, 130.0)
			play("carpi")
			return
	if _is("sigorta") and pad.aim.distance_to(FUSE) < 40.0:
		_pull_fuse()
		return
	if hat.click(pad.aim):
		return
	for slot in 7:
		if _food_in(slot) > 0 and _bin_rect(slot).grow(2.0).has_point(pad.aim):
			_use_bin(slot)
			return
	for i in 1 + lv("ocak"):
		if _burner(i).distance_to(pad.aim) < 23.0:
			_use_burner(i)
			return
	if TRASH.distance_to(pad.aim) < 26.0:
		_dump()
		return
	if pad.aim.y < RIM + 14.0:
		var near := {}
		var gap := 50.0
		for guest in _line:
			if _waiting(guest) and absf(float(guest.x) - pad.aim.x) < gap:
				gap = absf(float(guest.x) - pad.aim.x)
				near = guest
		if not near.is_empty():
			_offer(near)


func _right_click() -> void:
	if has_up("menude") and pad.aim.y < RIM + 14.0:
		for guest in _line:
			if _waiting(guest) and absf(float(guest.x) - pad.aim.x) < 46.0 and int(guest.g) != CRITIC:
				_grab(guest)
				return
	for i in 1 + lv("ocak"):
		if _burner(i).distance_to(pad.aim) < 23.0:
			if _stove[i] >= 0.0:
				_stove[i] = -1.0
				play("top", 0.8)
				if has_up("kazan"):
					_feed_pot(1)
			return
	_dump()


## MENÜDE MÜŞTERİ VAR: müşteri tabağa girer.
func _grab(guest: Dictionary) -> void:
	if _grab_wait > 0.0 or _spoiled:
		fx.word(Vector2(guest.x, 120), "daha sindirmedik", RetroUI.TEXT_DIM, 9)
		return
	var others := 0
	for other in _line:
		if _waiting(other) and not is_same(other, guest):
			others += 1
	if others == 0:
		return
	_grab_wait = GRAB_WAIT / swift()
	_joker_mult = 2.5 * (2.0 if combo("zincir") and bool(guest.ate) else 1.0)
	_plate.append({"food": JOKER, "cook": 0, "fall": 0.0, "from": Vector2(guest.x, 150), "guest": guest.g})
	_line.erase(guest)
	for other in _line:
		if _waiting(other):
			other.left = float(other.left) * 0.85
			other.mad = 0.6
	play("me", 1.6)
	fx.word(Vector2(guest.x, 110), "ben müşteriydim", RetroUI.TEXT_LIGHT, 10)
	jolt(3.0, 0.2)


func _side() -> float:
	return 0.8 * (1.0 + up("bahsis")) * (1.0 + 0.35 * lv("menu"))


# ---------------------------------------------------------------- mutfak

func _burner(i: int) -> Vector2:
	return Vector2(STOVE.position.x + 27.0 + i * 51.0, STOVE.position.y + 42.0)


func _step_stove(delta: float) -> void:
	_smoke += delta
	var heat := (1.0 + up("ates")) * swift()
	if _is("sigorta"):
		heat = 0.0
	if rule("yercekimsiz"):
		heat *= 0.85
	for i in 1 + lv("ocak"):
		if _stove[i] < 0.0:
			continue
		var before := _stove[i]
		if before < RAW_TIME:
			_stove[i] = minf(before + delta * heat, RAW_TIME + 0.001)
			if _stove[i] >= RAW_TIME:
				play("sok", 1.5, 100, -5.0)
		elif not baki("istif") and not (hat.freeze > 0.0 and hat.has_evo("buzluk")):
			_stove[i] += delta if heat > 0.0 else 0.0
			if before < RAW_TIME + _green() and _stove[i] >= RAW_TIME + _green():
				play("ret", 0.8, 100, -5.0)
		if rule("miknatis") and _ripe(i) and _next_food() == 2:
			_take_patty(i)


func _ripe(i: int) -> bool:
	return _stove[i] >= RAW_TIME and _stove[i] < RAW_TIME + _green()


func _next_food() -> int:
	var guest := _focus()
	if guest.is_empty():
		return 0
	var want := _want(guest)
	return int(want[_plate.size()]) if _plate.size() < want.size() else 0


func _use_bin(slot: int) -> void:
	var food := _food_in(slot)
	if food == 0:
		return
	if _gone[food] > 0.0 and not wild():
		fx.word(_bin_rect(slot).get_center() - Vector2(0, 20), "BOŞ!", RetroUI.ACCENT_RED, 11)
		play("ret")
		return
	_hand = 1.0
	_hand_at = _bin_rect(slot).get_center()
	if food == 2:
		# Pişmiş varsa al, yoksa boş göze koy, o da yoksa yanığı al.
		var ripe := -1
		var free := -1
		var burnt := -1
		for i in 1 + lv("ocak"):
			if _stove[i] < 0.0:
				free = i if free < 0 else free
			elif _ripe(i):
				ripe = i if ripe < 0 or _stove[i] > _stove[ripe] else ripe
			elif _stove[i] >= RAW_TIME:
				burnt = i
		if has_up("sanat") and burnt >= 0:
			_take_patty(burnt)
		elif ripe >= 0:
			_take_patty(ripe)
		elif free >= 0:
			_lay(free)
		elif burnt >= 0:
			_take_patty(burnt)
		else:
			fx.word(_burner(0) - Vector2(0, 20), "daha çiğ", RetroUI.TEXT_LIGHT, 10)
			play("ret", 1.2)
		return
	_add(food, 1, _hand_at)


func _lay(i: int) -> void:
	if _is("sigorta"):
		fx.word(_burner(i), "ocak sönük", RetroUI.TEXT_DIM, 9)
	_stove[i] = 0.0
	play("cirt", 1.4, 60, -6.0)
	fx.burst(_burner(i), Color("ffb45a"), 6, 60.0)


func _use_burner(i: int) -> void:
	_hand = 1.0
	_hand_at = _burner(i)
	if _stove[i] < 0.0:
		_lay(i)
	elif _stove[i] < RAW_TIME:
		fx.word(_burner(i) - Vector2(0, 20), "daha çiğ", RetroUI.TEXT_LIGHT, 10)
	else:
		_take_patty(i)


func _take_patty(i: int) -> void:
	var cook := 0 if _ripe(i) else 2
	_stove[i] = 0.0 if combo("izgara") else -1.0
	if cook == 0:
		fx.word(_burner(i) - Vector2(0, 18), "TAM KIVAM", GREEN_HOT, 10)
	else:
		fx.word(_burner(i) - Vector2(0, 18), "ESER!" if has_up("sanat") else "YANIK", RetroUI.ACCENT_AMBER if has_up("sanat") else RetroUI.TEXT_DIM, 10)
	_add(2, cook, _burner(i))


func _add(food: int, cook: int, from: Vector2) -> void:
	if _plate.size() >= 9:
		_dump()
	_plate.append({"food": food, "cook": cook, "fall": 0.0, "from": from})
	play("kon", 1.0 + 0.09 * _plate.size(), 30)
	if _spoiled:
		return
	var fits := false
	var any := false
	for guest in _line:
		if _waiting(guest):
			any = true
			if _fits(guest):
				fits = true
				if _done_for(guest):
					play("al", 1.5, 60)
	if any and not fits:
		_spoiled = true
		_shake_plate = 0.5
		if not hat.has_evo("fare"):
			_streak = 0
		play("ret", 0.7)
		fx.word(BOARD_AT - Vector2(0, 60), "BU HİÇBİR ŞEY DEĞİL. SLOP.", RetroUI.ACCENT_RED, 11)


func _dump() -> void:
	if _plate.is_empty():
		return
	if has_up("kazan"):
		_feed_pot(_plate.size())
	_plate.clear()
	_spoiled = false
	_joker_mult = 1.0
	play("top", 0.8)
	fx.dust(TRASH, 0.0, 6)


func _sleep_cook() -> void:
	if _spoiled:
		_dump()
		return
	var food := _next_food()
	var slot := _slot_of(food)
	if food == 0 or slot < 0 or _gone[food] > 0.0:
		return
	if food == 2 and _stove[0] >= 0.0 and _stove[0] < RAW_TIME:
		return
	_use_bin(slot)
	fx.word(BOARD_AT - Vector2(-50, 40), "zZz", Color("a99cff"), 11)


## DİPSİZ KAZAN.
func _feed_pot(parts: int) -> void:
	_pot += parts
	_pot_idle = 0.0
	fx.burst(TRASH - Vector2(0, 14), GREEN_HOT, 8, 90.0, Vector2(0, -60))


func _step_pot(delta: float) -> void:
	if not has_up("kazan"):
		return
	_pot_idle += delta
	if _pot_idle > 16.0:
		_pot_idle = 0.0
		var food := randi_range(1, _bins())
		_gone[food] = 4.0
		_pot += 2
		fx.word(TRASH - Vector2(0, 30), "%s YUTTU" % FOOD[food], GREEN_HOT, 10)
		play("mo", 0.7)
	if _pot >= POT_FULL:
		_pot = 0
		_boil = 1.2
		shout("KAZAN TAŞTI", GREEN_HOT)
		play("patla", 0.8)
		jolt(6.0, 0.35)
		for guest in _line.duplicate():
			if _waiting(guest):
				fx.burst(Vector2(guest.x, 150), GREEN_HOT, 16, 130.0)
				_feed(guest, 0.75 * (2.0 if combo("muze") else 1.0), false)


# ---------------------------------------------------------------- müşteri

func _pool() -> Array[int]:
	var pool: Array[int] = []
	var most := _bins()
	for i in DISHES.size():
		var ok := true
		for food: int in DISHES[i].stack:
			if (food == 7 and not _fishy()) or (food < 7 and food > most):
				ok = false
		if ok:
			pool.append(i)
	return pool


func _pick_dish() -> int:
	if _served + _line.size() < 3 and game.progress.feat(id) < 3.0:
		return [0, 1, 2][_line.size() % 3]
	var pool := _pool()
	if _is("otobus"):
		return [0, 1, 2][randi() % 3]
	if asks("gunun") and randf() < 0.55:
		return _special
	# Menü büyüdükçe pahalı yemekler sık istenir.
	var best := pool[randi() % pool.size()]
	if randf() < 0.25 + 0.15 * lv("menu"):
		var other := pool[randi() % pool.size()]
		if float(DISHES[other].worth) > float(DISHES[best].worth):
			best = other
	return best


func _pick_guest() -> int:
	var done := game.progress.feat(id)
	var sum := 0.0
	var lift := luck()
	for guest in GUESTS:
		if done >= float(guest.from):
			sum += float(guest.odds) * (lift if float(guest.tip) >= 2.0 else 1.0)
	var roll := randf() * sum
	for i in GUESTS.size():
		if done >= float(GUESTS[i].from):
			roll -= float(GUESTS[i].odds) * (lift if float(GUESTS[i].tip) >= 2.0 else 1.0)
			if roll <= 0.0 and float(GUESTS[i].odds) > 0.0:
				return i
	return 0


func _free_seat() -> int:
	var taken: Array[int] = []
	for guest in _line:
		if guest.state != "gider":
			taken.append(int(guest.seat))
	for bite in _bites:
		taken.append(int(bite.seat))
	for seat in _seats():
		if seat not in taken:
			return seat
	return -1


func _come(kind: int, seat: int, dish := -1) -> Dictionary:
	var data := GUESTS[kind]
	if dish < 0:
		dish = _pick_dish()
	var order: Array = (DISHES[dish].stack as Array).duplicate()
	if data.id == "parmak":
		while order.size() < 6:
			order.append(randi_range(1, _bins()))
	var full := (20.0 + 3.2 * order.size()) * float(data.wait) * (1.0 + up("sabir"))
	var guest := {"g": kind, "x": 690.0, "seat": seat, "dish": dish, "order": order, "back": has_up("garson") and randf() < 0.25, "left": full, "full": full, "grow": 1.0, "served": 0, "plates": int(data.get("plates", 1)), "state": "gelir", "age": 0.0, "ate": false, "ghost": false, "mad": 0.0, "bonus": 1.0, "swapped": false, "nibble": 5.0, "happy": false, "spot": maxf(300.0, _belt_spot()), "love": Hat.ORDER.pick_random()}
	_line.append(guest)
	return guest


func _step_line(delta: float) -> void:
	_next -= delta
	var waiting := 0
	for guest in _line:
		if guest.state != "gider":
			waiting += 1
	if waiting == 0 or wild():
		_next = minf(_next, 0.25 if wild() else 0.7)
	if _next <= 0.0:
		var seat := _free_seat()
		if seat >= 0 and (not has_up("bant") or _belt_spot() > 0.0):
			_next = 3.4 / (1.0 + up("tabela")) * (0.4 if _is("otobus") else 1.0) * randf_range(0.8, 1.2)
			_come(_pick_guest(), seat)
			play("adim", 1.0, 200)
	var moving := has_up("bant")
	var roll_speed := 13.0 + 0.8 * minf(_streak, 25.0)
	_belt = fposmod(_belt + (roll_speed if moving else 0.0) * delta, 24.0)
	for i in range(_line.size() - 1, -1, -1):
		var guest := _line[i]
		guest.age += delta
		guest.mad = maxf(0.0, float(guest.mad) - delta)
		var data := GUESTS[int(guest.g)]
		match str(guest.state):
			"gelir":
				var goal := _seat_x(int(guest.seat)) if not moving else float(guest.spot)
				guest.x = move_toward(float(guest.x), goal, 250.0 * delta)
				if absf(float(guest.x) - goal) < 1.0:
					guest.state = "bekler"
					play({"koyun": "me", "inek": "mo", "yarasa": "yarasa", "kedi": "kedi_miyav", "yavru": "hav"}.get(data.id, "pencere"), 1.0, 300, -6.0)
			"gider":
				guest.x += (190.0 if bool(guest.happy) else -250.0) * delta
				if float(guest.x) > 700.0 or float(guest.x) < -60.0:
					_line.remove_at(i)
			"yolda":
				# Tabağı yolda: bekler, sabrı azalmaz.
				if moving:
					guest.x = maxf(40.0, float(guest.x) - roll_speed * delta)
			"bekler":
				if moving:
					guest.x -= roll_speed * delta
					if float(guest.x) < 26.0:
						_storm_off(guest)
						continue
				var drain := 1.0
				if rule("yercekimsiz"):
					drain *= 0.55
				if _is("sigorta"):
					drain *= 0.4
				if bool(guest.ghost) or moving or wild() or hat.freeze > 0.0:
					drain = 0.0
				for other in _line:
					if not is_same(other, guest) and _waiting(other) and float(other.grow) > 1.7 and absf(float(other.x) - float(guest.x)) < 120.0:
						drain *= 1.25
				if _served < 3 and game.progress.feat(id) < 3.0:
					drain *= 0.4
				guest.left -= delta * drain
				if rule("buyume"):
					var share := 1.0 - float(guest.left) / float(guest.full) if not moving else (585.0 - float(guest.x)) / 560.0
					guest.grow = maxf(float(guest.grow), 1.0 + minf(1.0, 0.95 * share * rule_power()))
				_habits(guest, data, delta)
				if float(guest.left) <= 0.0:
					_storm_off(guest)
	if rule("kavga"):
		_queue_brawl()


## Yürüyen bantta binilecek ilk boşluk; yoksa -1.
func _belt_spot() -> float:
	for spot: float in [300.0, 395.0, 490.0, 585.0]:
		var free := true
		for guest in _line:
			if guest.state != "gider" and absf(float(guest.x if guest.state == "bekler" else guest.spot) - spot) < 88.0:
				free = false
		if free:
			return spot
	return -1.0


## Müşterilerin kendi huyları.
func _habits(guest: Dictionary, data: Dictionary, delta: float) -> void:
	match str(data.id):
		"taslak":
			if not bool(guest.swapped) and float(guest.age) > 7.0 and not _fits_started(guest):
				guest.swapped = true
				guest.dish = _pick_dish()
				guest.order = (DISHES[int(guest.dish)].stack as Array).duplicate()
				guest.bonus = float(guest.bonus) * 1.3
				guest.mad = 0.5
				fx.word(Vector2(guest.x, 116), "yok, bunu istiyorum", RetroUI.TEXT_LIGHT, 10)
		"silgi":
			guest.nibble -= delta
			if float(guest.nibble) <= 0.0:
				guest.nibble = 6.0
				for other in _line:
					if _waiting(other) and not is_same(other, guest) and (other.order as Array).size() > 2 and not _fits_started(other):
						(other.order as Array).remove_at(1)
						fx.word(Vector2(other.x, 100), "bir kat silindi", Color("ff9ab0"), 9)
						fx.spores(Vector2(guest.x, 140), Vector2(other.x, 90), Color("ff9ab0"))
						play("silgi", 1.4)
						break


## Tabakta bir şey varken onun siparişi hazırlanıyor sayılır.
func _fits_started(guest: Dictionary) -> bool:
	return not _plate.is_empty() and _fits(guest)


func _queue_brawl() -> void:
	for i in _line.size():
		for j in range(i + 1, _line.size()):
			var a := _line[i]
			var b := _line[j]
			if not _waiting(a) or not _waiting(b) or absf(float(a.x) - float(b.x)) > 125.0 or int(a.g) >= CRITIC or int(b.g) >= CRITIC:
				continue
			if float(a.age) > 9.0 and float(b.age) > 9.0:
				var win := a if randf() < 0.5 else b
				var lose := b if is_same(win, a) else a
				win.bonus = float(win.bonus) + float(lose.bonus) * _worth(lose) / maxf(1.0, _worth(win)) * rule_power()
				win.bonus = minf(float(win.bonus), 6.0)
				win.grow = minf(2.6, float(win.grow) + 0.4)
				win.left = float(win.full)
				win.age = 0.0
				lose.state = "gider"
				lose.happy = false
				fx.burst(Vector2((float(a.x) + float(b.x)) * 0.5, 150), RetroUI.ACCENT_RED, 22, 150.0)
				fx.word(Vector2((float(a.x) + float(b.x)) * 0.5, 124), "SIRA BENİMDİ", RetroUI.ACCENT_RED, 12)
				play("dovus_ol")
				jolt(3.0, 0.2)
				return


func _worth(guest: Dictionary) -> float:
	return float(DISHES[int(guest.dish)].worth) if int(guest.dish) >= 0 else 34.0


## Sabrı bitti.
func _storm_off(guest: Dictionary) -> void:
	var at := Vector2(guest.x, 150)
	if has_up("yamyam") and not has_up("bant") or has_up("yamyam") and float(guest.x) > 60.0:
		var prey := {}
		var gap := 130.0 if not has_up("bant") else 200.0
		for other in _line:
			if not is_same(other, guest) and _waiting(other) and absf(float(other.x) - float(guest.x)) < gap and int(other.g) < CRITIC:
				gap = absf(float(other.x) - float(guest.x))
				prey = other
		if not prey.is_empty():
			guest.bonus = (float(guest.bonus) + float(prey.bonus) * _worth(prey) / maxf(1.0, _worth(guest))) * 1.4
			guest.bonus = minf(float(guest.bonus), 6.0)
			guest.left = float(guest.full)
			guest.grow = minf(2.6, float(guest.grow) + 0.35)
			guest.ate = true
			_line.erase(prey)
			fx.burst(Vector2(prey.x, 150), RetroUI.ACCENT_RED, 24, 160.0)
			fx.word(at - Vector2(0, 30), "HART. Hesabı bende.", RetroUI.ACCENT_AMBER, 12)
			play("et_2")
			jolt(4.0, 0.25)
			return
	guest.state = "gider"
	guest.happy = false
	_streak = 0
	_same = 0
	if _is("elestiri") and int(guest.g) == CRITIC:
		_event_left = 0.0
	if bool(guest.ghost):
		return
	ouch(at)
	if baki("hinc"):
		_rage = 3
		fx.word(at - Vector2(0, 30), "ACI SOS HAZIR", RetroUI.ACCENT_RED, 11)
	var steals := str(GUESTS[int(guest.g)].id) == "yarasa" or randf() < 0.4
	if steals:
		var food := randi_range(1, _bins())
		_gone[food] = 5.0
		fx.word(at - Vector2(0, 16), "%s ÇALDI" % FOOD[food], RetroUI.ACCENT_RED, 11)
		play("yarasa")
	elif not has_up("bant"):
		_bites.append({"seat": guest.seat, "left": 7.0})
		fx.word(at - Vector2(0, 16), "TEZGÂHI ISIRDI", RetroUI.ACCENT_RED, 11)
		play("et_0")
		jolt(3.0, 0.2)


# ---------------------------------------------------------------- servis

func _serve_any() -> void:
	var best := {}
	var low := INF
	for guest in _line:
		if _waiting(guest) and (_done_for(guest) or _spoiled) and not _refuses(guest):
			if float(guest.left) < low:
				low = guest.left
				best = guest
	if best.is_empty():
		if not _plate.is_empty():
			_shake_plate = 0.3
			fx.word(BOARD_AT - Vector2(0, 50), "eksik", RetroUI.TEXT_DIM, 10)
	else:
		_offer(best)


func _offer(guest: Dictionary) -> void:
	if _plate.is_empty():
		return
	var burnt := false
	var ripe := true
	for item in _plate:
		if int(item.cook) == 2:
			burnt = true
		if int(item.cook) != 0 and int(item.food) == 2:
			ripe = false
	if _spoiled:
		# Slop da yemektir; kimse mutlu olmaz ama para paradır.
		if str(GUESTS[int(guest.g)].id) in ["antivirus", "portre", "elestirmen"]:
			fx.word(Vector2(guest.x, 116), "bunu taradım, hayır", RetroUI.ACCENT_RED, 10)
			guest.left = float(guest.left) * 0.85
			return
		var slop := _plate.duplicate()
		_plate.clear()
		_spoiled = false
		hat.send(guest, 0.3, false, slop, BOARD_AT - Vector2(0, 20))
		return
	if not _done_for(guest):
		fx.word(Vector2(guest.x, 116), "bu ne?" if not _fits(guest) else "yarım bu", RetroUI.TEXT_LIGHT, 10)
		guest.mad = 0.4
		guest.left = float(guest.left) - 1.0
		play("ret")
		return
	if _refuses(guest):
		fx.word(Vector2(guest.x, 116), "YANIK TESPİT EDİLDİ", RetroUI.ACCENT_RED, 10)
		guest.left = float(guest.left) * 0.8
		return
	var mult := _joker_mult
	var clean := true
	if burnt:
		mult *= 3.0 if has_up("sanat") else 0.5
		clean = has_up("sanat")
	elif ripe and not has_up("sanat"):
		for item in _plate:
			if int(item.food) == 2:
				mult *= 1.2
	var items := _plate.duplicate()
	_plate.clear()
	_joker_mult = 1.0
	hat.send(guest, mult, clean, items, BOARD_AT - Vector2(0, 20))


## Müşteri doyar. Oyuncu, garson, yuvarlanan tabak, kazan: hepsi buradan geçer.
func _feed(guest: Dictionary, mult: float, clean: bool, by_hand := true) -> void:
	var data := GUESTS[int(guest.g)]
	var at := Vector2(guest.x, 158)
	var dish := int(guest.dish)
	var haste := clampf(float(guest.left) / float(guest.full), 0.0, 1.0)
	var worth := _worth(guest) * PRICE * float(data.tip) * float(guest.bonus) * float(guest.grow) * mult
	worth *= (1.0 + up("bahsis")) * sqrt(strength())
	worth *= 1.0 + 0.3 * haste
	if bool(guest.back):
		worth *= 2.0
	if dish == _special or bool(guest.get("label", false)):
		job("gunun")
		worth *= 2.0
		fx.word(at - Vector2(0, 26), "GÜNÜN YEMEĞİ x2", RetroUI.ACCENT_AMBER, 10)
	if has_up("bant"):
		worth *= 1.5
	if data.id == "parmak":
		worth *= 1.9
	if bool(guest.ghost):
		worth *= 0.6
	if 7 in (guest.order as Array):
		worth *= (1.0 + 0.04 * _fish_kinds()) * (2.0 if combo("gununbaligi") else 1.0)
	if hat.freeze > 0.0 and hat.has_evo("buzluk"):
		worth *= 1.25
	if _is("mutlu"):
		worth *= 2.0
	elif _is("karisik"):
		worth *= 1.5
	if combo("salon") and _free_seat() < 0:
		worth *= 1.33
	if _rage > 0 and by_hand:
		_rage -= 1
		worth *= 2.0
		fx.burst(at, RetroUI.ACCENT_RED, 14, 140.0)
	if _full > 0.0:
		worth *= 2.0
	if rule("bulasma"):
		_same = _same + 1 if dish == _last_dish else 0
		worth *= 1.0 + 0.15 * mini(_same, 6) * rule_power()
		_last_dish = dish
		for other in _line:
			if _waiting(other) and not is_same(other, guest) and int(other.g) < CRITIC and absf(float(other.x) - at.x) < 125.0 and dish >= 0 and int(other.dish) != dish:
				other.dish = dish
				other.order = (guest.order as Array).duplicate()
				other.back = guest.back
				fx.spores(at, Vector2(other.x, 110), Color("4a7bff"))
				fx.word(Vector2(other.x, 112), "ondan istiyorum", Color("9ab4ff"), 9)
	if clean:
		_streak += 1
		_best = maxi(_best, _streak)
		job("seri", _streak)
		worth *= 1.0 + (0.015 + up("seri")) * mini(_streak, 20)
	elif by_hand:
		_streak = 0
	pay(at, worth, clean and _streak % 5 == 0)
	if clean and _streak > 1 and _streak % 5 == 0:
		fx.word(at - Vector2(0, 34), "SERİ x%d" % _streak, GREEN_HOT, 14)
		play("basamak", 1.2, 100, -4.0)
	feat()
	score()
	_served += 1
	if _is("denetci") and clean:
		_event_score += 1
	note(data.id if data.id != "gelin" else "pasta", at)
	if dish >= 0 and not str(DISHES[dish].id).is_empty():
		note(DISHES[dish].id, at)
	play("para", 1.0 + 0.03 * mini(_streak, 20), 30, 4.0)
	fx.burst(at, FOOD_TINT[clampi(int((guest.order as Array)[0]), 0, 7)], 12, 120.0, Vector2(0, -60))
	guest.served = int(guest.served) + 1
	if data.id == "yavru":
		for other in _line:
			if _waiting(other):
				other.left = minf(float(other.full), float(other.left) + 6.0)
		fx.word(at - Vector2(0, 30), "herkes gevşedi", RetroUI.TEXT_LIGHT, 9)
	if int(guest.served) < int(guest.plates):
		guest.dish = _pick_dish()
		guest.order = (DISHES[int(guest.dish)].stack as Array).duplicate()
		guest.left = float(guest.full)
		guest.back = false
		fx.word(at - Vector2(0, 26), "BİR TANE DAHA", RetroUI.ACCENT_AMBER, 11)
		if int(guest.g) == CRITIC:
			shout("ELEŞTİRMEN NOT ALIYOR  %d/3" % int(guest.served), Color("ff6a5a"))
	else:
		guest.state = "gider"
		guest.happy = true
		if int(guest.g) == CRITIC:
			job("unlu")
			shout("DÖRT YILDIZ. BİRİNİ KENDİNE TAKTI", RetroUI.ACCENT_AMBER)
			pay(at, 22.0 * _side(), true)
			jolt(4.0, 0.3)
			_event_left = 0.0
		elif int(guest.g) == BRIDE:
			job("pasta")
			shout("PASTA AYAKTA KALDI", Color("ff8fd0"))
			_event_left = 0.0
		if rule("tekrar") and not bool(guest.ghost) and int(guest.g) < CRITIC and randf() < 0.55 * rule_power():
			var seat := int(guest.seat)
			var back := _come(int(guest.g), seat, maxi(dish, 0))
			back.order = (guest.order as Array).duplicate()
			back.ghost = true
			back.x = float(guest.x)
			back.state = "bekler"
			play("hayalet")
	if by_hand:
		_after_serve(guest, clean)


func _after_serve(guest: Dictionary, clean: bool) -> void:
	if rule("yuvarla"):
		_rolls.append({"x": float(guest.x), "vx": 230.0 if float(guest.x) < 300.0 else -230.0, "turn": 0.0, "from": guest})
		play("top", 1.3)
	if clean and combo("alkis") and _streak % 10 == 0:
		shout("ALKIŞ!", RetroUI.ACCENT_AMBER)
		for other in _line:
			if other.state == "bekler":
				pay(Vector2(other.x, 150), 2.0 * _side(), true)
	if clean and baki("kibir") and _streak % 5 == 0:
		var seat := _free_seat()
		fx.word(BOARD_AT - Vector2(0, 90), "YILDIZ TAKILDI", Color("ff8fd0"), 13)
		if seat >= 0:
			_come(11, seat)
	if baki("obur") and _served % 5 == 0:
		_full = 8.0
		fx.word(BOARD_AT - Vector2(0, 90), "HAM. Güzelmiş.", Color("a6f04a"), 13)


func _step_rolls(delta: float) -> void:
	for i in range(_rolls.size() - 1, -1, -1):
		var ball := _rolls[i]
		ball.x += float(ball.vx) * delta
		ball.turn += float(ball.vx) * delta * 0.08
		var hit := false
		for guest in _line:
			if _waiting(guest) and not is_same(guest, ball.from) and absf(float(guest.x) - float(ball.x)) < 12.0:
				_feed(guest, 0.5 * rule_power(), false, false)
				hit = true
				break
		if hit or float(ball.x) < -20.0 or float(ball.x) > 660.0:
			_rolls.remove_at(i)


## TERSTEN OKUYAN GARSON: belli aralıkla bir siparişi kendi götürür.
func _step_waiter(delta: float) -> void:
	if not has_up("garson"):
		return
	if _waiter_run.is_empty():
		_waiter -= delta * swift()
		if _waiter <= 0.0:
			for guest in _line:
				if _waiting(guest) and int(guest.g) < CRITIC and not _fits_started(guest):
					_waiter_run = {"x": -30.0, "guest": guest}
					break
			_waiter = 9.0 * (0.5 if combo("tren") and has_up("bant") else 1.0)
	else:
		var guest: Dictionary = _waiter_run.guest
		_waiter_run.x = float(_waiter_run.x) + 210.0 * delta
		if float(_waiter_run.x) > 680.0:
			_waiter_run = {}
		elif not _waiter_run.has("done") and absf(float(_waiter_run.x) - float(guest.x)) < 9.0:
			_waiter_run.done = true
			if _waiting(guest):
				_feed(guest, 0.6, false, false)


# ---------------------------------------------------------------- olaylar

func _step_event(delta: float) -> void:
	_dark = move_toward(_dark, 1.0 if _is("sigorta") else 0.0, delta * 3.0)
	if _event.is_empty():
		_event_next -= delta * event_pace()
		if _event_next <= 0.0 and _served >= 4:
			var pool: Array[Dictionary] = []
			for item in EVENTS:
				if item.id != _event_last and (item.id != "elestiri" or game.progress.feat(id) >= 25.0) and (item.id != "karisik" or _bins() >= 4) and (item.id != "gurme" or not hat.can_make().is_empty()):
					pool.append(item)
			var which := fresh(pool.map(func(item: Dictionary) -> String: return item.id))
			_start_event(pool.filter(func(item: Dictionary) -> bool: return item.id == which)[0])
		return
	_event_left -= delta
	_event_tick -= delta
	if _is("fare") and _event_tick <= 0.0:
		_event_tick = 1.3
		var slot := randi_range(0, _bins() - 1)
		var goal := _bin_rect(slot).get_center() - Vector2(0, 12)
		var left := randf() < 0.5
		_mice.append({"at": Vector2(-10.0 if left else 650.0, goal.y), "to": goal, "slot": slot, "load": 0, "out": -30.0 if left else 670.0})
	if _is("denetci") and _event_score >= 3:
		shout("MÜHÜR YOK, ÖDÜL VAR", GREEN_HOT)
		pay(Vector2(600, 150), 9.0 * _side(), true)
		_event_left = 0.0
	if _event_left <= 0.0:
		if _is("denetci") and _event_score < 3:
			fx.word(Vector2(560, 130), "raporunuz evinize gelir", RetroUI.ACCENT_RED, 11)
			ouch(Vector2(560, 150), 0.02)
		_event = {}
		_gurme = ""
		_event_next = randf_range(28.0, 40.0) * rush()


func _start_event(what: Dictionary) -> void:
	_event = what
	_event_last = what.id
	_event_left = what.time
	_event_tick = 0.0
	_event_score = 0
	shout(what.name, Color(str(what.tint)))
	play("cakis_uyari")
	match str(what.id):
		"otobus":
			_next = 0.0
		"gurme":
			var able: Array = hat.can_make()
			_gurme = able.pick_random() if not able.is_empty() else "aci+tatli"
		"sigorta":
			_fuse = 5
			play("don")
		"karisik":
			var order: Array = range(1, _bins() + 1)
			order.shuffle()
			for i in order.size():
				_mix[i] = order[i]
		"dugun", "elestiri":
			var seat := _free_seat()
			if seat < 0:
				# Yer yoksa en sabırlı olan kalkar, parasını da bırakır.
				var best := _line[0]
				for guest in _line:
					if best.state == "yolda" or guest.state != "yolda" and float(guest.left) > float(best.left):
						best = guest
				seat = int(best.seat)
				best.state = "gider"
				best.happy = true
				fx.word(Vector2(best.x, 120), "buyurun, buyurun", RetroUI.TEXT_LIGHT, 9)
			var guest := _come(CRITIC if what.id == "elestiri" else BRIDE, seat)
			if what.id == "dugun":
				guest.order = CAKE.duplicate()
				guest.dish = -1
			guest.back = false


func _pull_fuse() -> void:
	_fuse -= 1
	play("yuzde", 1.6 - 0.15 * _fuse, 20)
	fx.burst(FUSE, Color("ffe07a"), 10, 140.0)
	jolt(1.5, 0.08)
	if _fuse <= 0:
		_event_left = 0.0
		shout("IŞIK GELDİ", RetroUI.ACCENT_AMBER)
		play("ileri")
		pay(FUSE, 4.0 * _side(), true)
		for i in 1 + lv("ocak"):
			if _stove[i] >= 0.0 and _stove[i] < RAW_TIME:
				_stove[i] = RAW_TIME


func _step_mice(delta: float) -> void:
	for i in range(_mice.size() - 1, -1, -1):
		var mouse := _mice[i]
		var at: Vector2 = mouse.at
		if int(mouse.load) == 0:
			at = at.move_toward(mouse.to, 135.0 * delta)
			if at.distance_to(mouse.to) < 2.0:
				mouse.load = _food_in(int(mouse.slot))
				if int(mouse.load) > 0:
					_gone[int(mouse.load)] = 3.5
				play("tirnak", 1.6)
		else:
			at.x = move_toward(at.x, float(mouse.out), 120.0 * delta)
			if absf(at.x - float(mouse.out)) < 2.0:
				_mice.remove_at(i)
				continue
		mouse.at = at


# ---------------------------------------------------------------- robot

func bot(delta: float) -> void:
	if hat.bot():
		return
	_bot_wait -= delta
	if _bot_wait > 0.0:
		return
	_bot_wait = randf_range(0.32, 0.6)
	if not _mice.is_empty() and randf() < 0.6:
		pad.aim = _mice[0].at
		pad.tap = true
		return
	if _is("sigorta"):
		pad.aim = FUSE
		pad.tap = true
		_bot_wait = 0.3
		return
	if _spoiled:
		if randf() < 0.5:
			pad.aim = Vector2(320, 250)
			pad.alt = true
		else:
			pad.hop = true
		return
	for guest in _line:
		if _waiting(guest) and _done_for(guest) and not _refuses(guest):
			pad.hop = true
			return
	if has_up("menude") and _grab_wait <= 0.0 and _line.size() > 2 and _waiting(_line[0]):
		pad.aim = Vector2(_line[0].x, 150)
		pad.alt = true
		return
	var food := _next_food()
	if food == 0:
		if not _plate.is_empty():
			pad.aim = Vector2(320, 250)
			pad.alt = true
		return
	if randf() < 0.025:
		pad.digit = randi_range(1, _bins())
		return
	if food == 2:
		var ready := false
		var free := false
		for i in 1 + lv("ocak"):
			ready = ready or _stove[i] >= RAW_TIME
			free = free or _stove[i] < 0.0
		if not ready and not free:
			return
	pad.digit = _slot_of(food) + 1


# ---------------------------------------------------------------- çizim

func _draw() -> void:
	_sway = shift()
	draw_set_transform(_sway)
	_draw_room()
	if not _waiter_run.is_empty():
		_put("taslak", int(clock * 12.0) % 10, Vector2(_waiter_run.x, 138), 0.95)
		if not _waiter_run.has("done"):
			_slab(1, Vector2(float(_waiter_run.x) + 24.0, 128), 0.7, 1)
			_slab(2, Vector2(float(_waiter_run.x) + 24.0, 122), 0.7, 1)
	for guest in _line:
		_draw_guest(guest)
	if _is("denetci"):
		_put("antivirus", 6 if fmod(clock, 2.0) > 1.0 else 0, Vector2(606, 152), 1.35, Color(0.8, 1.0, 0.85), 0.04 * sin(clock * 4.0), true)
	_draw_counter()
	hat.draw_low()
	for ball in _rolls:
		draw_circle(Vector2(ball.x, RIM + 2.0), 11.0, RetroUI.INK_BLACK)
		draw_circle(Vector2(ball.x, RIM + 2.0), 9.5, Color("eef2f6"))
		draw_circle(Vector2(ball.x, RIM + 2.0) + Vector2.from_angle(float(ball.turn)) * 4.0, 3.5, FOOD_TINT[2])
	_draw_stove()
	_draw_trash()
	_draw_bins()
	_draw_plate()
	for guest in _line:
		if _waiting(guest):
			_draw_order(guest)
	for mouse in _mice:
		_draw_mouse(mouse)
	hat.draw_rides()
	if _dark > 0.0:
		_draw_dark()
	_draw_front()
	hat.draw_high()
	draw_set_transform(Vector2.ZERO)


func _put(sheet: String, frame: int, at: Vector2, size := 1.0, tint := Color.WHITE, turn := 0.0, flip := false) -> void:
	stamp(sheet, frame, at + _sway, size, tint, turn, flip)
	draw_set_transform(_sway)


func _draw_room() -> void:
	draw_rect(Rect2(-10, 0, 660, 380), Color("1b2236"))
	draw_texture_rect_region(W3Art.texture("oda_bant_arka"), Rect2(-6, 20, 652, 174), Rect2(84, 60, 652, 174), Color(0.66, 0.6, 0.66))
	# Duvar rafı ve kirli fayans.
	draw_rect(Rect2(-10, 140, 660, 46), Color("2a3550"))
	for i in 11:
		for j in 2:
			var tile := Rect2(-4 + i * 60 + (j % 2) * 30, 142 + j * 19, 58, 17)
			draw_rect(tile, Color("33415f") if (i + j) % 3 else Color("3b4a6b"))
			draw_rect(Rect2(tile.position, Vector2(58, 2)), Color("4c5d82"))
	# Neon tabela.
	var lit := fmod(clock, 5.3) > 0.18 and fmod(clock, 3.1) > 0.09
	var sign_box := Rect2(222, 28, 196, 26)
	draw_line(Vector2(244, 20), Vector2(244, 31), RetroUI.INK_BLACK, 3.0)
	draw_line(Vector2(396, 20), Vector2(396, 31), RetroUI.INK_BLACK, 3.0)
	box(sign_box, Color("2a1730"))
	if lit:
		draw_rect(sign_box.grow(5.0), Color(1.0, 0.4, 0.6, 0.10))
	draw_rect(sign_box.grow(-3.0), Color("ff6a9a") if lit else Color("5b3347"), false, 1.5)
	text(Vector2(320, 47), "SLOP BÜFE", 16, Color("ffd9e6") if lit else Color("8a5a70"), true, 4)
	# Günün yemeği tabelanın altına asılır.
	var slate := Rect2(222, 60, 196, 15)
	draw_line(Vector2(240, 54), Vector2(240, 61), RetroUI.INK_BLACK, 2.0)
	draw_line(Vector2(400, 54), Vector2(400, 61), RetroUI.INK_BLACK, 2.0)
	box(slate, Color("22382f"))
	draw_rect(slate, Color("7a5a3a"), false, 1.0)
	_small(Vector2(320, 71), "GÜNÜN YEMEĞİ x2: " + str(DISHES[_special].name), Color("f4e9b0"))
	# Asılı tavalar, lambalar.
	for i in 3:
		var x: float = [112.0, 462.0, 584.0][i]
		var sway := 2.0 * sin(clock * 1.1 + i)
		draw_line(Vector2(x, 20), Vector2(x + sway, 42), RetroUI.INK_BLACK, 2.0)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 8 + sway, 42), Vector2(x + 8 + sway, 42), Vector2(x + 16 + sway, 52), Vector2(x - 16 + sway, 52)]), RetroUI.INK_BLACK)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 6 + sway, 43), Vector2(x + 6 + sway, 43), Vector2(x + 13 + sway, 51), Vector2(x - 13 + sway, 51)]), Color("c2512f"))
		if _dark < 0.5:
			var glow := Color(1.0, 0.85, 0.5, 0.11)
			draw_polygon(PackedVector2Array([Vector2(x - 13 + sway, 52), Vector2(x + 13 + sway, 52), Vector2(x + 74, RIM), Vector2(x - 74, RIM)]), PackedColorArray([Color(glow, 0.3), Color(glow, 0.3), Color(glow, 0.0), Color(glow, 0.0)]))
	draw_rect(Rect2(-6, 168, 652, 12), Color(0.05, 0.04, 0.12, 0.4))


func _draw_guest(guest: Dictionary) -> void:
	var data := GUESTS[int(guest.g)]
	var walking: bool = guest.state in ["gelir", "gider"]
	var first := int(data.get("first", 0))
	var speed := 9.0 if walking else 3.0
	var frame := first + int(clock * speed + float(guest.seat) * 1.7) % int(data.frames)
	var cell := W3Art.cell(data.sheet, 0).size * W3Art.PX * float(data.size)
	var grow := float(guest.grow)
	var anger := 1.0 - clampf(float(guest.left) / float(guest.full), 0.0, 1.0)
	var at := Vector2(guest.x, RIM + 7.0 - cell.y * 0.5 * grow)
	if walking:
		at.y -= 3.0 * absf(sin(clock * 11.0))
	else:
		at.y -= 1.2 * sin(clock * 2.4 + float(guest.x))
		if anger > 0.7:
			at.x += 1.4 * sin(clock * 40.0)
	if rule("yercekimsiz") and not walking:
		at.y -= 12.0 + 5.0 * sin(clock * 1.6 + float(guest.seat))
	var tint := Color.WHITE.lerp(Color(1.0, 0.55, 0.5), clampf((anger - 0.5) * 1.6, 0.0, 0.8))
	if float(guest.mad) > 0.0:
		tint = Color(1.0, 0.5, 0.45)
		at.x += 2.5 * sin(clock * 50.0)
	if data.id == "hayalet" or bool(guest.ghost):
		tint = Color(0.62, 0.9, 1.0, 0.55 + 0.25 * sin(clock * 4.0))
	tint = hat.look_tint(guest, tint)
	if guest.get("look", "") == "tursu":
		grow *= 0.72
		at.y += cell.y * 0.12
	elif guest.get("look", "") == "kriz":
		at.y -= 16.0 * absf(sin(clock * 13.0))
	var turn := 0.05 * sin(clock * 3.0 + float(guest.x))
	if data.id == "yarasa" and not walking:
		turn += PI
	if data.id in ["portre", "kedi", "elestirmen"]:
		draw_circle(at, cell.x * 0.55 * grow, Color(1.0, 0.85, 0.4, 0.13 + 0.05 * sin(clock * 5.0)))
	_put(data.sheet, frame, at, float(data.size) * grow, tint, turn, not bool(guest.happy))
	hat.draw_look(guest, at)
	if bool(guest.ate):
		text(at + Vector2(16, 14), "burp", 8, RetroUI.TEXT_DIM)
	if int(guest.g) == BRIDE:
		_put("koyun", frame, at + Vector2(40, 0), 1.05 * grow, Color.WHITE, -turn, true)
		draw_colored_polygon(PackedVector2Array([at + Vector2(-32, -24), at + Vector2(-8, -30), at + Vector2(6, 16), at + Vector2(-2, 22)]), Color(1, 1, 1, 0.45))


## Balon: yığın aşağıdan yukarı, başında rakamı.
func _draw_order(guest: Dictionary) -> void:
	var order: Array = guest.order
	var focus := _focus()
	var chosen := is_same(focus, guest)
	var row := 9.0 if order.size() <= 6 else 7.6
	var tall := order.size() * row + 9.0
	var area := Rect2(float(guest.x) - 29.0, 116.0 - tall, 58, tall)
	area.position.y = maxf(area.position.y, 27.0)
	area.position.x = clampf(area.position.x, 4.0, 578.0)
	var share := clampf(float(guest.left) / float(guest.full), 0.0, 1.0)
	var paper := RetroUI.PANEL_BEIGE if not bool(guest.back) else Color("ffc9bd")
	var line := RetroUI.INK_BLACK if not chosen else RetroUI.ACCENT_AMBER.lerp(Color.WHITE, 0.3 + 0.3 * sin(clock * 8.0))
	draw_rect(Rect2(area.position + Vector2(2, 3), area.size), Color(0, 0, 0, 0.3))
	draw_colored_polygon(PackedVector2Array([Vector2(guest.x - 5, area.end.y), Vector2(guest.x + 6, area.end.y), Vector2(guest.x, area.end.y + 9)]), RetroUI.INK_BLACK)
	draw_rect(area.grow(2.0), RetroUI.INK_BLACK)
	if chosen:
		draw_rect(area.grow(2.0), line, false, 2.0)
	draw_rect(area, paper)
	draw_colored_polygon(PackedVector2Array([Vector2(guest.x - 3, area.end.y - 1), Vector2(guest.x + 4, area.end.y - 1), Vector2(guest.x, area.end.y + 5)]), paper)
	var riddle: bool = GUESTS[int(guest.g)].id == "sihirbaz"
	var done := _plate.size() if chosen else 0
	for i in order.size():
		var food := int(order[i])
		var y := area.end.y - 5.0 - row * (i + 0.5)
		var step_at := i if not bool(guest.back) else order.size() - 1 - i
		var ready := step_at < done
		if chosen and step_at == done:
			draw_rect(Rect2(area.position.x + 1, y - row * 0.5, 56, row), Color(RetroUI.ACCENT_AMBER, 0.55))
		if riddle and step_at > done + 1:
			text(Vector2(area.position.x + 29, y + 4), "? ? ?", 8, RetroUI.TEXT_DARK, true, 0)
			continue
		text(Vector2(area.position.x + 7, y + 4), str(_slot_of(food) + 1), 9, RetroUI.PEN_GREEN if ready else RetroUI.TEXT_DARK, true, 0)
		_slab(food, Vector2(area.position.x + 34, y), 0.84, 1, 0.45 if ready else 1.0)
	if int(guest.dish) == _special:
		text(area.position + Vector2(56, 7), "x2", 11, RetroUI.ACCENT_AMBER)
	# Sevdiği tat: hatta varsa parlar.
	var liked: bool = str(guest.love) in Hat.chain_of(hat.line)
	draw_circle(area.position + Vector2(0, 1), 8.5, RetroUI.INK_BLACK if not liked else Hat.TATS[guest.love].tint)
	hat.tat_icon(guest.love, area.position + Vector2(0, 1), 13.0 + (1.5 * sin(clock * 6.0) if liked else 0.0), Color.WHITE if liked else Color(0.6, 0.6, 0.66))
	if bool(guest.back):
		text(Vector2(area.get_center().x, area.position.y - 5), "TERS! ↓", 8, Color("ff9a8a"))
	elif int(guest.plates) > 1:
		text(Vector2(area.get_center().x, area.position.y - 5), "%d/%d TABAK" % [int(guest.served) + 1, int(guest.plates)], 8, RetroUI.ACCENT_AMBER)
	if not has_up("bant") and not bool(guest.ghost):
		draw_rect(Rect2(area.position.x, area.end.y - 4, 58, 4), RetroUI.HEADER_DARK)
		draw_rect(Rect2(area.position.x, area.end.y - 4, 58.0 * share, 4), RetroUI.ACCENT_RED.lerp(RetroUI.ACCENT_GREEN, clampf(share * 1.6 - 0.2, 0.0, 1.0)))
	if float(guest.grow) > 1.25:
		text(Vector2(float(guest.x) + 26, RIM - 6), "x%.1f" % float(guest.grow), 10, RetroUI.ACCENT_AMBER)


## Bir kat yemek: 44 geniş, 9 yüksek dilim.
func _slab(food: int, at: Vector2, size := 1.0, cook := 1, alpha := 1.0) -> void:
	var ink := Color(RetroUI.INK_BLACK, alpha)
	var w := 21.0 * size
	var h := 4.4 * size
	var tint := Color(FOOD_TINT[food] if food < 8 else Color.WHITE, alpha)
	match food:
		1:
			var bun := PackedVector2Array([at + Vector2(-w, h), at + Vector2(-w, -h * 0.2), at + Vector2(-w + 4 * size, -h), at + Vector2(w - 4 * size, -h), at + Vector2(w, -h * 0.2), at + Vector2(w, h)])
			draw_colored_polygon(_grown(bun, at, 1.3), ink)
			draw_colored_polygon(bun, tint)
			draw_rect(Rect2(at + Vector2(-w, h * 0.35), Vector2(w * 2.0, h * 0.65)), tint.darkened(0.22))
			for i in 4:
				draw_rect(Rect2(at + Vector2((-13 + i * 8) * size, -h * 0.65), Vector2(2.2, 1.4) * size), Color("fff0c8", alpha))
		2:
			if cook == 2:
				tint = Color("2a2024", alpha)
			elif cook == 3:
				tint = Color("e08a86", alpha)
			draw_rect(Rect2(at - Vector2(w + 1.3, h + 1.3), Vector2(w + 1.3, h + 1.3) * 2.0), ink)
			draw_rect(Rect2(at - Vector2(w, h), Vector2(w, h) * 2.0), tint)
			for i in 6:
				draw_rect(Rect2(at + Vector2((-19 + i * 7) * size, (-3 + (i % 2) * 3) * size), Vector2(4, 2) * size), tint.lightened(0.18) if i % 2 else tint.darkened(0.25))
			if cook == 2:
				draw_rect(Rect2(at + Vector2(-8, -1) * size, Vector2(3, 2) * size), Color("ff7a3a", alpha))
				draw_rect(Rect2(at + Vector2(6, 0) * size, Vector2(3, 2) * size), Color("ff7a3a", alpha))
		3:
			draw_rect(Rect2(at - Vector2(w * 0.92 + 1.2, h * 0.5 + 1.2), Vector2(w * 0.92 + 1.2, h * 0.5 + 1.2) * 2.0), ink)
			for i in 3:
				draw_rect(Rect2(at + Vector2((-15 + i * 12) * size - 1.2, 0), Vector2(5 * size + 2.4, (6 + i % 2 * 3) * size * 0.8 + 1.2)), ink)
				draw_rect(Rect2(at + Vector2((-15 + i * 12) * size, 0), Vector2(5 * size, (6 + i % 2 * 3) * size * 0.8)), tint)
			draw_rect(Rect2(at - Vector2(w * 0.92, h * 0.5), Vector2(w * 0.92, h * 0.5) * 2.0), tint)
			draw_rect(Rect2(at - Vector2(w * 0.8, h * 0.4), Vector2(w * 0.9, 1.4 * size)), tint.lightened(0.45))
		4:
			var cheese := PackedVector2Array([at + Vector2(-w * 1.05, -h * 0.7), at + Vector2(w * 1.05, -h * 0.7), at + Vector2(w * 1.05, h * 0.3), at + Vector2(w * 0.6, h * 0.3), at + Vector2(w * 0.35, h * 1.5), at + Vector2(w * 0.1, h * 0.3), at + Vector2(-w * 1.05, h * 0.3)])
			draw_colored_polygon(_grown(cheese, at, 1.3), ink)
			draw_colored_polygon(cheese, tint)
			for i in 3:
				draw_rect(Rect2(at + Vector2((-14 + i * 10) * size, -1.5 * size), Vector2(3, 2) * size), tint.darkened(0.25))
		5:
			for pass_at in 2:
				for i in 3:
					var wire := PackedVector2Array()
					for j in 9:
						wire.append(at + Vector2(-w + j * w * 0.25, h * 0.75 * sin(j * 1.9 + i * 2.1)))
					draw_polyline(wire, ink if pass_at == 0 else Color([Color("5fb8d8"), Color("ff8a5a"), Color("8ed454")][i], alpha), (4.2 if pass_at == 0 else 2.0) * size)
			draw_rect(Rect2(at + Vector2(w - 2 * size, -3.4 * size), Vector2(7, 6.5) * size), ink)
			draw_rect(Rect2(at + Vector2(w - 1 * size, -2.4 * size), Vector2(5, 4.5) * size), Color("dfe6ee", alpha))
		6:
			var cookie := PackedVector2Array([at + Vector2(-w, 0), at + Vector2(-w * 0.8, -h), at + Vector2(w * 0.8, -h), at + Vector2(w, 0), at + Vector2(w * 0.8, h), at + Vector2(-w * 0.8, h)])
			draw_colored_polygon(_grown(cookie, at, 1.3), ink)
			draw_colored_polygon(cookie, tint)
			for i in 5:
				draw_rect(Rect2(at + Vector2((-15 + i * 7) * size, (-2.4 + (i * 2) % 3) * size), Vector2(3, 2) * size), Color("4a2a1c", alpha))
		7:
			_put("mp3", 6 if cook == 1 else int(clock * 8.0) % 6, at, 0.62 * size, Color(1, 1, 1, alpha))


static func _grown(points: PackedVector2Array, center: Vector2, by: float) -> PackedVector2Array:
	var result := PackedVector2Array()
	for point in points:
		result.append(point + Vector2(signf(point.x - center.x), signf(point.y - center.y)) * by)
	return result


func _draw_counter() -> void:
	draw_rect(Rect2(-8, RIM - 2.0, 656, 200), RetroUI.INK_BLACK)
	# Uzak kenar: çelik ray ya da yürüyen bant.
	if has_up("bant"):
		draw_rect(Rect2(-8, RIM, 656, 17), Color("33363f"))
		for i in 29:
			var x := -24.0 + i * 24.0 - _belt + 24.0
			draw_colored_polygon(PackedVector2Array([Vector2(x + 8, RIM + 1), Vector2(x + 16, RIM + 1), Vector2(x + 8, RIM + 8.5), Vector2(x + 16, RIM + 16), Vector2(x + 8, RIM + 16), Vector2(x, RIM + 8.5)]), Color("e0a93a", 0.8))
		draw_rect(Rect2(-8, RIM, 656, 2), Color("6d7280"))
		for x: float in [6.0, 634.0]:
			draw_circle(Vector2(x, RIM + 9), 9.0, RetroUI.INK_BLACK)
			draw_circle(Vector2(x, RIM + 9), 7.0, STEEL)
			draw_line(Vector2(x, RIM + 9) - Vector2.from_angle(-_tune * 3.0) * 6.0, Vector2(x, RIM + 9) + Vector2.from_angle(-_tune * 3.0) * 6.0, STEEL_DARK, 2.0)
	else:
		draw_rect(Rect2(-8, RIM, 656, 17), STEEL)
		draw_rect(Rect2(-8, RIM, 656, 4), STEEL_LIGHT)
		draw_rect(Rect2(-8, RIM + 13, 656, 4), STEEL_DARK)
		for bite in _bites:
			var x := _seat_x(int(bite.seat))
			for i in 4:
				draw_circle(Vector2(x - 22 + i * 15, RIM + 1), 9.0, RetroUI.INK_BLACK)
				draw_circle(Vector2(x - 22 + i * 15, RIM - 2), 8.0, Color("33415f"))
			text(Vector2(x, RIM - 12), "TAMİRDE %d" % ceili(float(bite.left)), 9, RetroUI.ACCENT_RED)
	# Tezgâhın üstü.
	draw_rect(Rect2(-8, RIM + 19, 656, 110), COUNTER)
	for i in 5:
		draw_rect(Rect2(-8, RIM + 19 + i * 22, 656, 1), COUNTER.darkened(0.2))
		for j in 9:
			draw_rect(Rect2(fposmod(j * 83.0 + i * 47.0, 640.0), RIM + 26 + i * 22, 22 + (i * j) % 17, 1), COUNTER_LIGHT.darkened(0.1))
	draw_rect(Rect2(-8, RIM + 19, 656, 3), COUNTER_LIGHT)
	draw_rect(Rect2(-8, 304, 656, 60), Color("2c3348"))
	draw_rect(Rect2(-8, 303, 656, 3), RetroUI.INK_BLACK)
	draw_rect(Rect2(-8, 306, 656, 2), Color("56617e"))
	# Bahşiş kavanozu: seri uzadıkça dolar.
	var jar := Vector2(112, 246)
	draw_colored_polygon(PackedVector2Array([jar + Vector2(-20, 27), jar + Vector2(22, 27), jar + Vector2(30, 31), jar + Vector2(-14, 31)]), Color(0, 0, 0, 0.25))
	draw_rect(Rect2(jar + Vector2(-19, -21), Vector2(38, 50)), RetroUI.INK_BLACK)
	draw_rect(Rect2(jar + Vector2(-17, -19), Vector2(34, 46)), Color("5d7f94"))
	for i in mini(_streak, 24):
		_put("cerez", (i + int(clock * 2.0)) % 2, jar + Vector2(-11 + (i % 3) * 11, 21 - floorf(i / 3.0) * 5.0), 0.8)
	draw_rect(Rect2(jar + Vector2(-17, -19), Vector2(34, 46)), Color(0.8, 0.95, 1.0, 0.16))
	draw_rect(Rect2(jar + Vector2(-14, -16), Vector2(4, 38)), Color(1, 1, 1, 0.35))
	draw_rect(Rect2(jar + Vector2(-21, -25), Vector2(42, 6)), RetroUI.INK_BLACK)
	draw_rect(Rect2(jar + Vector2(-19, -23), Vector2(38, 3)), STEEL_LIGHT)
	text(jar + Vector2(0, 12), "x%d" % _streak, 13 + (2 if _streak >= 10 else 0), GREEN_HOT if _streak > 0 else RetroUI.TEXT_DIM)
	text(jar + Vector2(0, 42), "SERİ  +%%%d" % roundi((0.015 + up("seri")) * mini(_streak, 20) * 100.0), 8, RetroUI.TEXT_LIGHT)
	# Şalter.
	box(Rect2(FUSE - Vector2(18, 22), Vector2(36, 46)), STEEL_DARK)
	draw_rect(Rect2(FUSE - Vector2(6, 14), Vector2(12, 28)), RetroUI.INK_BLACK)
	var down := _is("sigorta")
	draw_rect(Rect2(FUSE + Vector2(-8, 4 if down else -14), Vector2(16, 9)), RetroUI.ACCENT_RED if down else RetroUI.ACCENT_GREEN)
	draw_circle(FUSE + Vector2(12, -17), 2.5, RetroUI.ACCENT_RED if down else RetroUI.ACCENT_GREEN)


func _draw_stove() -> void:
	draw_rect(Rect2(STOVE.position + Vector2(4, 5), STOVE.size), Color(0, 0, 0, 0.3))
	box(STOVE, Color("3a4152"))
	draw_rect(Rect2(STOVE.position, Vector2(STOVE.size.x, 14)), Color("555f75"))
	text(STOVE.position + Vector2(24, 11), "OCAK", 9, RetroUI.TEXT_LIGHT)
	for i in 4:
		var at := _burner(i)
		var open := i <= lv("ocak")
		draw_circle(at, 22.0, RetroUI.INK_BLACK)
		draw_circle(at, 20.0, Color("23283a") if open else Color("2f3546"))
		if not open:
			draw_line(at - Vector2(8, 8), at + Vector2(8, 8), Color("4a5268"), 3.0)
			draw_line(at - Vector2(8, -8), at + Vector2(8, -8), Color("4a5268"), 3.0)
			continue
		if not _is("sigorta"):
			for j in 8:
				var way := Vector2.from_angle(j * TAU / 8.0)
				var tall := 3.0 + 2.0 * sin(clock * 17.0 + j * 2.0 + i)
				draw_line(at + way * 15.0, at + way * (15.0 + tall), Color("ff9a3c") if _stove[i] >= 0.0 else Color("5fb8ff"), 3.0)
		draw_arc(at, 14.0, 0, TAU, 20, Color("596179"), 2.0)
		if _stove[i] < 0.0:
			continue
		var ripe := _ripe(i)
		var burnt := _stove[i] >= RAW_TIME and not ripe
		_slab(2, at + Vector2(0, -1.0 + (0.8 * sin(clock * 30.0) if not burnt else 0.0)), 0.74, 2 if burnt else (1 if ripe else 3))
		# Pişme halkası: turuncu dolar, yeşil geri sayar.
		if ripe:
			var pulse := 0.5 + 0.5 * sin(clock * 12.0)
			draw_arc(at, 20.0, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - (_stove[i] - RAW_TIME) / _green()), 28, GREEN_HOT.lerp(Color.WHITE, pulse * 0.5), 4.0)
			text(at + Vector2(0, 33), "AL!", 11, GREEN_HOT)
		elif burnt:
			text(at + Vector2(0, 33), "YANDI" if not has_up("sanat") else "ESER", 9, RetroUI.TEXT_DIM if not has_up("sanat") else RetroUI.ACCENT_AMBER)
			for j in 3:
				var rise := fposmod(clock * 0.8 + j * 0.33, 1.0)
				draw_circle(at + Vector2(4.0 * sin(clock * 3.0 + j * 2.0), -6.0 - rise * 34.0), 3.0 + rise * 5.0, Color(0.25, 0.23, 0.28, 0.5 * (1.0 - rise)))
		else:
			draw_arc(at, 20.0, -PI * 0.5, -PI * 0.5 + TAU * _stove[i] / RAW_TIME, 28, Color("ff9a3c"), 4.0)


func _draw_trash() -> void:
	if has_up("kazan"):
		var full := clampf(float(_pot) / POT_FULL, 0.0, 1.0)
		var wob := Vector2(1.5 * sin(clock * 30.0), 0) if _boil > 0.0 else Vector2.ZERO
		draw_circle(TRASH + Vector2(0, 8) + wob, 24.0, RetroUI.INK_BLACK)
		draw_circle(TRASH + Vector2(0, 8) + wob, 21.5, Color("3b4358"))
		draw_rect(Rect2(TRASH + Vector2(-24, -12) + wob, Vector2(48, 8)), RetroUI.INK_BLACK)
		draw_rect(Rect2(TRASH + Vector2(-21, -10) + wob, Vector2(42, 5)), GREEN_HOT.darkened(0.2))
		for i in 4:
			var pop := fposmod(clock * 1.3 + i * 0.27, 1.0)
			draw_circle(TRASH + Vector2(-13 + i * 9, -10 - pop * (4.0 + 14.0 * full)), 3.5 * (1.0 - pop) + 1.0, GREEN_HOT)
		draw_rect(Rect2(TRASH + Vector2(-12, 4), Vector2(9, 7)), Color.WHITE)
		draw_rect(Rect2(TRASH + Vector2(4, 4), Vector2(9, 7)), Color.WHITE)
		draw_rect(Rect2(TRASH + Vector2(-9 + sin(clock), 6), Vector2(4, 4)), RetroUI.INK_BLACK)
		draw_rect(Rect2(TRASH + Vector2(7 + sin(clock), 6), Vector2(4, 4)), RetroUI.INK_BLACK)
		text(TRASH + Vector2(0, 26), "%d/%d" % [_pot, POT_FULL], 9, GREEN_HOT)
	else:
		_put("cop", 1 if TRASH.distance_to(pad.aim) < 26.0 else 0, TRASH, 0.62)


func _draw_bins() -> void:
	var next := _next_food()
	for slot in 7:
		var area := _bin_rect(slot)
		var food := _food_in(slot)
		draw_rect(Rect2(area.position + Vector2(2, 3), area.size), Color(0, 0, 0, 0.35))
		if food == 0:
			box(area, Color("272d40"))
			_small(area.get_center() + Vector2(0, 2), "menüde yok" if slot < 6 else "", Color("5c6685"))
			continue
		var want := food == next
		var hover := area.has_point(pad.aim)
		box(area, STEEL_LIGHT if hover else STEEL)
		draw_rect(Rect2(area.position + Vector2(3, 12), area.size - Vector2(6, 15)), Color("3a4256"))
		if want:
			draw_rect(area.grow(2.5 + sin(clock * 9.0)), RetroUI.ACCENT_AMBER, false, 2.5)
		if _gone[food] > 0.0:
			text(area.get_center() + Vector2(0, 8), "BOŞ %d" % ceili(_gone[food]), 10, RetroUI.ACCENT_RED)
		else:
			for i in 3:
				_slab(food, Vector2(area.get_center().x, area.end.y - 8.0 - i * 7.0), 0.82, 3 if food == 2 else 1)
		draw_rect(Rect2(area.position, Vector2(14, 12)), RetroUI.INK_BLACK)
		text(area.position + Vector2(7, 10), str(slot + 1), 10, RetroUI.ACCENT_AMBER if want else RetroUI.TEXT_LIGHT, true, 0)
		text(area.position + Vector2(34, 9), FOOD[food], 7, RetroUI.TEXT_DARK, true, 0)


func _draw_plate() -> void:
	var at := BOARD_AT + Vector2(3.0 * sin(clock * 60.0) if _shake_plate > 0.0 else 0.0, 0)
	# Kesme tahtası, tabak.
	draw_colored_polygon(PackedVector2Array([at + Vector2(-62, -8), at + Vector2(62, -8), at + Vector2(72, 14), at + Vector2(-72, 14)]), RetroUI.INK_BLACK)
	draw_colored_polygon(PackedVector2Array([at + Vector2(-59, -6), at + Vector2(59, -6), at + Vector2(68, 10), at + Vector2(-68, 10)]), Color("c98f58"))
	draw_line(at + Vector2(-50, 0), at + Vector2(52, 0), Color("b07a48"), 1.0)
	draw_line(at + Vector2(-60, 5), at + Vector2(58, 5), Color("b07a48"), 1.0)
	_ellipse(at + Vector2(0, 1), Vector2(38, 8), RetroUI.INK_BLACK)
	_ellipse(at + Vector2(0, 0), Vector2(36, 6.5), Color("eef2f6"))
	_ellipse(at + Vector2(0, 0.5), Vector2(25, 4), Color("cfd8e4"))
	var lift := 0.0
	var art := false
	for i in _plate.size():
		var item := _plate[i]
		var t := float(item.fall)
		var spot := at + Vector2(1.5 * sin(i * 2.4) + (1.0 + i * 0.4) * sin(clock * 2.0 + i * 0.3) * 0.5, -5.0 - lift)
		var place := (item.from as Vector2).lerp(spot, t) - Vector2(0, sin(t * PI) * 34.0)
		if int(item.food) == JOKER:
			var data := GUESTS[int(item.guest)]
			_put(data.sheet, int(data.get("first", 0)), place - Vector2(0, 14), float(data.size) * 0.85, Color.WHITE, 1.5 + 0.1 * sin(clock * 9.0))
			lift += 32.0
		else:
			_slab(int(item.food), place, 1.0 if not _spoiled else 0.94, int(item.cook))
			art = art or int(item.cook) == 2
			lift += 8.6
	if _spoiled:
		for i in 3:
			var wave := PackedVector2Array()
			for j in 6:
				wave.append(at + Vector2(-18 + i * 18 + 3.0 * sin(clock * 5.0 + j + i), -16.0 - lift - j * 5))
			draw_polyline(wave, Color(GREEN_HOT, 0.7), 2.0)
		text(Vector2(at.x, 302), "BU ARTIK SLOP.  BOŞLUK: ucuza ver   SAĞ TIK: at", 9, RetroUI.ACCENT_RED)
	elif art and has_up("sanat"):
		_put("tablo_raf", 0, at + Vector2(0, -4.0 - lift * 0.5), 0.9 + lift * 0.004, Color(1, 1, 1, 0.9))
	for guest in _line:
		if _waiting(guest) and _done_for(guest) and not _refuses(guest):
			var hop := 3.0 * absf(sin(clock * 7.0))
			text(at + Vector2(72, -22.0 - hop), "HAZIR!", 13, GREEN_HOT)
			text(at + Vector2(72, -10.0 - hop), "BOŞLUK", 10, GREEN_HOT)
			break
	# Aşçının elleri.
	var swing := sin(_hand * PI)
	var right := (at + Vector2(54, -6)).lerp(_hand_at, swing)
	_put("disket_el", 1 if _hand > 0.4 else 0, right, 1.25, Color.WHITE, 0.0, true)
	_put("disket_el", 0, at + Vector2(-54, -4 + sin(clock * 2.0)), 1.25)
	if baki("uyku"):
		text(at + Vector2(-60, -22), "z", 10 + int(3.0 * absf(sin(clock))), Color("a99cff"))


func _ellipse(at: Vector2, size: Vector2, tint: Color) -> void:
	var points := PackedVector2Array()
	for i in 18:
		points.append(at + Vector2(cos(i * TAU / 18.0) * size.x, sin(i * TAU / 18.0) * size.y))
	draw_colored_polygon(points, tint)


## Malzeme hırsızı: bacaklı bir fare imleci.
func _draw_mouse(mouse: Dictionary) -> void:
	var at: Vector2 = mouse.at
	var step_at := sin(clock * 24.0) * 3.0
	for side: float in [-1.0, 1.0]:
		draw_line(at + Vector2(side * 4, 8), at + Vector2(side * 5 + step_at * side, 16), RetroUI.INK_BLACK, 3.0)
	var arrow := PackedVector2Array([at + Vector2(-9, -15), at + Vector2(11, 3), at + Vector2(3, 4), at + Vector2(8, 13), at + Vector2(2, 15), at + Vector2(-3, 6), at + Vector2(-9, 11)])
	draw_colored_polygon(arrow, Color.WHITE)
	arrow.append(arrow[0])
	draw_polyline(arrow, RetroUI.INK_BLACK, 2.2)
	draw_circle(at + Vector2(-4, -2), 2.0, RetroUI.ACCENT_RED)
	draw_circle(at + Vector2(1, 1), 2.0, RetroUI.ACCENT_RED)
	if int(mouse.load) > 0:
		_slab(int(mouse.load), at - Vector2(0, 20), 0.6, 1)


func _draw_dark() -> void:
	draw_rect(Rect2(-8, 20, 656, 344), Color(0.02, 0.02, 0.08, 0.72 * _dark))
	for guest in _line:
		if _waiting(guest):
			for side: float in [-5.0, 5.0]:
				draw_circle(Vector2(float(guest.x) + side, 146), 3.0, Color(1.0, 0.95, 0.6, _dark))
	var pulse := 0.6 + 0.4 * sin(clock * 10.0)
	draw_arc(FUSE, 34.0, 0, TAU, 30, Color(1.0, 0.8, 0.3, pulse * _dark), 3.0)
	if _dark > 0.6:
		text(FUSE + Vector2(52, 6), "TIKLA x%d" % _fuse, 14, RetroUI.ACCENT_AMBER)


func _small(at: Vector2, words: String, tint: Color, size := 8) -> void:
	at.x -= THIN.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 0.5
	draw_string(THIN, at.round(), words, HORIZONTAL_ALIGNMENT_LEFT, -1, size, tint)


func _draw_front() -> void:
	if not _event.is_empty():
		var tint := Color(str(_event.tint))
		var area := Rect2(184, 26, 262, 27)
		draw_rect(area.grow(1.5), RetroUI.INK_BLACK)
		draw_rect(area, RetroUI.HEADER_DARK)
		draw_rect(Rect2(area.position + Vector2(0, 25), Vector2(area.size.x * clampf(_event_left / float(_event.time), 0.0, 1.0), 2)), tint)
		text(area.position + Vector2(131, 11), _event.name, 10, tint)
		_small(area.position + Vector2(131, 21), _event.text, RetroUI.TEXT_LIGHT)
		if _is("denetci"):
			text(Vector2(606, 118), "%d/3" % _event_score, 14, tint)
		elif _is("mutlu") or _is("karisik"):
			text(Vector2(48, 272), "HESAP %s" % ("x2" if _is("mutlu") else "x1.5"), 11, tint)
	if _full > 0.0:
		text(Vector2(48, 284), "DOLU x2 %.0f" % _full, 9, Color("a6f04a"))
	if _rage > 0:
		text(Vector2(48, 296), "ACI SOS x%d" % _rage, 9, RetroUI.ACCENT_RED)
	if has_up("menude"):
		var ready := 1.0 - clampf(_grab_wait / GRAB_WAIT, 0.0, 1.0)
		gauge(Rect2(424, 342, 90, 9), ready, Color("ff8fd0"))
		text(Vector2(469, 350), "SAĞ TIK: KAP", 8, RetroUI.TEXT_LIGHT if ready >= 1.0 else RetroUI.TEXT_DIM)
	var guest := _focus()
	if not guest.is_empty():
		var dish: String = DISHES[int(guest.dish)].name if int(guest.dish) >= 0 else "DÜĞÜN PASTASI"
		box(Rect2(424, 311, 206, 26), Color("132a22"))
		text(Vector2(527, 322), dish, 10, RetroUI.ACCENT_GREEN)
		_small(Vector2(527, 333), "SIRADAKİ: %s" % FOOD[_next_food()] if _next_food() > 0 else "TABAK HAZIR", RetroUI.TEXT_LIGHT)
	if not game.showing and _served < 4 and game.progress.feat(id) < 4.0 and _event.is_empty() and not guest.is_empty():
		var words := "BALONDAKİ YIĞINI ALTTAN ÜSTE DİZ"
		var next := _next_food()
		if next == 2:
			words = "2: KÖFTEYİ OCAĞA KOY. YEŞİL YANINCA YİNE 2"
		elif next == 0:
			words = "BOŞLUĞA BAS YA DA MÜŞTERİYE TIKLA"
		elif not _plate.is_empty():
			words = "SIRADAKİ PARLIYOR: %d" % (_slot_of(next) + 1)
		var wide := BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x + 16.0
		var area := Rect2(roundf(262.0 - wide * 0.5), 236, wide, 16)
		draw_rect(area.grow(1.5), RetroUI.INK_BLACK)
		draw_rect(area, RetroUI.ACCENT_AMBER)
		text(Vector2(262, 248), words, 10, RetroUI.INK_BLACK, true, 0)


func wild_skip() -> void:
	hat.offer.clear()
	hat.hold = ""
	hat.show_left = 0.0


## F2'nin hazır hatları: "kart" (kaynaşacak alet elde), "sira" (aynı aletler, sırası oyuncunun), "hepsi" (altı lezzet), evrimler, kaynaşmışlar, sonlar.
func demo(what: String) -> void:
	wild_skip()
	hat.rides.clear()
	var ready_line: Dictionary = {
		"kart": [["kart", 2], ["kavanoz", 2], ["blender", 2], [], []],
		"sira": [["kart", 2], ["tup", 2], ["fan", 2], ["kavanoz", 2], ["blender", 2]],
		"hepsi": [["aci+tatli", 2], ["eksi+tuzlu", 2], ["aci+eksi", 2], ["tatli+tuzlu", 2], ["aci+tuzlu", 2]],
		"evrim_a": [["kart", 3, true], ["fan", 3, true], ["tup", 3, true], ["kavanoz", 3, true], []],
		"evrim_b": [["buzluk", 3, true], ["fare", 3, true], ["yazici", 3, true], ["blender", 3, true], []],
		"kay_a": [["aci+tatli", 2], [], ["aci+eksi", 2], [], ["aci+tuzlu", 2]],
		"kay_b": [["tatli+tuzlu", 2], [], ["tatli+eksi", 2], [], ["eksi+tuzlu", 2]],
		"sef": [["sef", 2], ["kart", 2], ["aci+eksi", 2], [], []],
		"yanardag": [["yanardag", 2], ["blender", 2], ["fan", 2], ["kavanoz", 2], []],
		"dolap": [["dolap", 2], ["kart", 2], ["kavanoz", 2], ["tup", 2], []],
	}
	for i in Hat.SLOTS:
		var row: Array = ready_line[what][i]
		hat.line[i] = Hat.make(row[0], row[1], row.size() > 2) if not row.is_empty() else {}
		if not row.is_empty():
			note({"evrim": "evrim_" + str(row[0]), "kay": "kay_" + str(row[0]), "son": "son_" + str(row[0]), "": str(row[0])}["evrim" if row.size() > 2 else "kay" if Hat.MIXES.has(row[0]) else "son" if Hat.LASTS.has(row[0]) else ""], hat.slot_at(i))
	if what == "hepsi":
		hat.line[3].flip = true
	hat.pack()
	# Kuyruk dolu gelsin, tabaklar hemen yola çıksın.
	_plate.clear()
	_spoiled = false
	_line.clear()
	_event = {}
	for seat in _seats():
		var guest := _come([0, 1, 5, 9, 10, 2][seat], seat)
		guest.x = _seat_x(seat) if not has_up("bant") else 585.0 - 95.0 * seat
		guest.state = "bekler"
	if what == "kart":
		hat.boxes = 1
		hat.open()
		hat.offer.assign(["buzluk", "fare", "tup"])
	elif what == "sira":
		hat.boxes = 0
	else:
		hat.boxes = 0
		hat.till = 5
		hat._opened = maxi(1, hat._opened)
		for n in 2:
			hat.send(_line[n], 1.0, true, hat._plain_items(_line[n]), BOARD_AT - Vector2(0, 20))


## W3_IZ=1 denemesinde: hatta ne var?
func trace() -> String:
	return "servis %d  kutu %d  %s" % [_served, hat.boxes, " ".join(PackedStringArray(hat.line.map(func(tool: Dictionary) -> String: return "-" if tool.is_empty() else "%s%s%d" % [tool.kind, "!" if tool.evo else "", tool.lv])))]
