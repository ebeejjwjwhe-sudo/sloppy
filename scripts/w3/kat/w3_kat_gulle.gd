extends W3Kat
## KAT 12, BULDOK GÜLLESİ: Buldok'un bozuk kopyası BULDOK(2) örnek daireyi yıkar. Fareyi çekip bırakınca tasma sapan olur, köpek ters yöne gülle gibi uçar;
## uçarken basınca tasma en yakın DİREĞE dolanır, köpek daire çizer, bırakınca teğetten gider. Her tam tur takılı iki uzvun işini ateşler (w3_gulle_tasma.gd).
## Yıkılan odanın yerine sıradaki oda iner. Görünüş: w3_gulle_cizim.gd. Ölçüler ekran pikseli; z yerden yükseklik.

const Tasma := preload("res://scripts/w3/kat/w3_gulle_tasma.gd")
const Tur := preload("res://scripts/w3/kat/w3_gulle_tur.gd")
const Cizim := preload("res://scripts/w3/kat/w3_gulle_cizim.gd")
const RECIPES := Tasma.RECIPES
const DEMOS: Array[Dictionary] = [
	{"id": "duvar", "name": "DUVAR YIKILDI"},
	{"id": "kulube", "name": "BEŞ DİREK, BEŞ KULÜBE"},
	{"id": "evrim", "name": "EVRİMLEŞMİŞ UZUVLAR"},
	{"id": "kay", "name": "KAYNAŞMIŞ KULÜBELER"},
	{"id": "son0", "name": "SON: KUYRUĞUNUN KOKUSU"},
	{"id": "son1", "name": "SON: ÜÇ KAFALI BEKÇİ"},
	{"id": "son2", "name": "SON: BULDOK(3)(4)(5)..."},
]

const NAME := "BULDOK GÜLLESİ"
const ICON := ["gulle_kopek", 0, 0.7, 1]
const HOW: Array[String] = [
	"ÇEK, BIRAK: köpek ters yöne gülle gibi uçar.",
	"UÇARKEN BASILI TUT: tasma direğe dolanır. Bırak, savrulsun.",
	"Kokulu kutular uzuv takar. Her tam tur ikisini ateşler.",
	"Sağ tık: kemik at, köpek oraya kıvrılsın.",
]
const COUNT := "Kırılan eşya"
const SHOW := {
	"verb": "KÖPEĞİ ÇEK, BIRAK, KIR", "pay": "Kırılan her eşya para verir.",
	"steps": [["tut", "Köpeği tut"], ["surukle", "Geriye çek"], ["birak", "Bırak, ters yöne uçsun"]],
	"time": 8.0, "warm": 8, "goal": "8 eşya kır",
}
const JOBS: Array[Dictionary] = [
	{"id": "tur", "text": "Direkte 12 tam tur at", "need": 12, "did": "Tam tur", "how": [["birak", "Köpeği uçur"], ["tut", "Uçarken basılı tut, direğe dolansın"], ["birak", "Bırak, savrulsun"]]},
	{"id": "zincir", "text": "Tek savuruşta 9 eşya kır", "need": 9, "most": true, "did": "Tek savuruşta kırılan", "how": [["surukle", "Kalabalık yere nişan al"], ["tut", "Direkte dolan, yolundakini kırar"]]},
	{"id": "carp", "text": "4 eşyayı eşyayla kır", "need": 4, "did": "Eşyayla kırılan", "how": [["surukle", "Sonuna kadar çek"], ["birak", "Uçan eşya ötekine çarpsın"]]},
	{"id": "oda", "text": "2 odayı yık", "need": 2, "did": "Yıkılan oda", "how": [["surukle", "Odada eşya bırakma"], ["bak", "Bitince yeni oda gelir"]]},
	{"id": "kopar", "text": "Tasmayı 3 kez kopar", "need": 3, "did": "Kopan tasma", "how": [["tut", "Direğe dolan, bırakma"], ["bak", "Çok dönünce tasma kopar"]]},
	{"id": "karisim", "text": "3 ayrı uzuv karışımı yap", "need": 3, "most": true, "did": "Ayrı karışım", "how": [["surukle", "Kokulu kutuya çarp, uzuv takılsın"], ["tut", "Direkte dön, iki uzuv karışsın"]]},
	{"id": "mesai", "text": "60 saniyede parayı topla", "need": 1, "sec": 60, "did": "Mesai", "how": [["bak", "Önce geliştirme al"], ["bak", "Sonra bildiğin her şeyi kullan"]]},
]

const WILD := {"name": "EV HORTUMA KAPILDI", "text": "Eşyalar odanın içinde dönüyor, köpek büyüdü, tasma kopmuyor. Dola, savur!", "wait": "KÖPEĞİ BIRAK, EV DÖNÜYOR"}
const PEEK := {"sheet": "gulle_kopek", "frame": 0, "frames": 4, "line": "Hav. (2). Hav hav. (3). Beni kim yapıştırdı?"}

const BOARD: Array[Dictionary] = [
	{"id": "dis", "name": "SİGORTA POLİÇESİ", "text": "Kırılan her eşya daha çok öder.", "cost": 7.0, "grow": 1.62, "most": 8, "value": 0.2, "unit": "x", "sheet": "gulle_esya", "frame": 28},
	{"id": "mama", "name": "AĞIR MAMA", "text": "Köpek daha sert vurur.", "cost": 8.0, "grow": 1.6, "most": 7, "value": 0.2, "unit": "x", "sheet": "gulle_kopek", "frame": 8},
	{"id": "lastik", "name": "LASTİK TASMA", "text": "Bıraktığında daha hızlı fırlar.", "cost": 9.0, "grow": 1.6, "most": 6, "value": 0.08, "unit": "x", "sheet": "gulle_kopek", "frame": 5},
	{"id": "kalabalik", "name": "TIKLIM TIKIŞ DAİRE", "text": "Her odada daha çok eşya olur.", "cost": 10.0, "grow": 1.62, "most": 7, "value": 2.0, "unit": "+", "base": 20.0, "sheet": "gulle_esya", "frame": 29},
	{"id": "uzun", "name": "UZUN TASMA", "text": "Daha uzaktaki direğe dolanır.", "cost": 12.0, "grow": 1.62, "most": 5, "value": 0.1, "unit": "x", "sheet": "gulle_sey", "frame": 1},
	{"id": "yag", "name": "YAĞLI DİREK", "text": "Köpek daha hızlı döner. Her iki seviyede bir tur fazla atar.", "cost": 14.0, "grow": 1.65, "most": 6, "value": 0.08, "unit": "x", "sheet": "gulle_sey", "frame": 0},
	{"id": "direk", "name": "TAŞIYICI KOLON", "text": "Odaya bir direk daha dikilir.", "cost": 26.0, "grow": 2.7, "most": 2, "value": 1.0, "unit": "+", "base": 3.0, "sheet": "gulle_sey", "frame": 7},
	{"id": "prim", "name": "DOMİNO PRİMİ", "text": "Aynı atışta kırılan her eşya öbürlerinin parasını büyütür.", "cost": 18.0, "grow": 1.7, "most": 6, "value": 0.015, "unit": "%", "base": 0.05, "sheet": "gulle_esya", "frame": 7},
	{"id": "egitmen", "name": "KÖPEK EĞİTMENİ", "text": "Uzuvlar daha çabuk büyür.", "cost": 20.0, "grow": 1.8, "most": 4, "value": 0.5, "unit": "+", "sheet": "gulle_kopek", "frame": 10},
	{"id": "ikiz", "kind": "u", "name": "YANINA YAPIŞTIR", "text": "Her atışta iki yanından birer kopya daha fırlar.", "bad": "Kopyaların kırdığı yarım öder.", "cost": 65.0, "grow": 1.0, "most": 1, "need": 60.0, "value": 1.0, "unit": "+", "sheet": "gulle_uzuv", "frame": 26},
	{"id": "tel", "kind": "u", "name": "TASMA KESSİN", "text": "Direkte dönerken gergin tasma da önüne geleni biçer.", "bad": "Köpek biraz yavaş döner.", "cost": 140.0, "grow": 1.0, "most": 1, "need": 140.0, "value": 1.0, "unit": "+", "sheet": "gulle_uzuv", "frame": 9},
	{"id": "tavan", "kind": "u", "name": "ÜST KAT DA GELSİN", "text": "Koca eşya kırılınca üst komşunun eşyası tavandan düşer.", "bad": "Köpeğin kafasına da düşer, sersemler.", "cost": 260.0, "grow": 1.0, "most": 1, "need": 240.0, "value": 1.0, "unit": "+", "sheet": "gulle_esya", "frame": 25},
	{"id": "tuy", "kind": "u", "name": "YAPIŞKAN TÜY", "text": "Kırıklar köpeğe yapışır, köpek büyür. Doyunca hepsi patlar.", "bad": "Büyüdükçe ağırlaşır.", "cost": 430.0, "grow": 1.0, "most": 1, "need": 380.0, "value": 1.0, "unit": "+", "sheet": "gulle_kopek", "frame": 6},
	{"id": "kedi", "kind": "u", "name": "KAPIYI AÇIK BIRAK", "text": "İçeri kedi girer. Köpek peşinden bütün evi deler geçer.", "bad": "O sırada köpek seni duymaz.", "cost": 720.0, "grow": 1.0, "most": 1, "need": 560.0, "value": 1.0, "unit": "+", "sheet": "gulle_esya", "frame": 24},
	{"id": "patlak", "kind": "u", "name": "KOLON PATLASIN", "text": "Tasma kopunca direk patlar, etrafı süpürür.", "bad": "Patlayınca tasma bir an tutmaz.", "cost": 1050.0, "grow": 1.0, "most": 1, "need": 760.0, "value": 1.0, "unit": "+", "sheet": "gulle_sey", "frame": 8},
]

const DEX_OWN: Array[Dictionary] = [
	{"id": "e_0", "name": "KOLTUK", "text": "Üç kişilik. Arasından otuz iki kumanda çıktı.", "rare": 0, "sheet": "gulle_esya", "frame": 0},
	{"id": "e_1", "name": "TELEVİZYON", "text": "Kırılırken kendi haberini verdi.", "rare": 1, "sheet": "gulle_esya", "frame": 1},
	{"id": "e_2", "name": "LAMBADER", "text": "Fikri vardı, söyleyemedi.", "rare": 0, "sheet": "gulle_esya", "frame": 2},
	{"id": "e_3", "name": "SAKSI", "text": "Plastik. Yine de sulanıyormuş.", "rare": 0, "sheet": "gulle_esya", "frame": 3},
	{"id": "e_4", "name": "BUZDOLABI", "text": "İçinde yarım limon ve bir umut.", "rare": 1, "sheet": "gulle_esya", "frame": 4},
	{"id": "e_5", "name": "ÇAYDANLIK", "text": "Son sözü fokurtuydu.", "rare": 0, "sheet": "gulle_esya", "frame": 5},
	{"id": "e_6", "name": "FIRIN", "text": "Kek hâlâ pişiyor. Yerde.", "rare": 1, "sheet": "gulle_esya", "frame": 6},
	{"id": "e_7", "name": "TABAK KULESİ", "text": "Misafir tabağı. Misafir hiç gelmedi, köpek geldi.", "rare": 0, "sheet": "gulle_esya", "frame": 7},
	{"id": "e_8", "name": "ÇAMAŞIR MAKİNESİ", "text": "Sıkma programındaydı. Biz de sıktık.", "rare": 1, "sheet": "gulle_esya", "frame": 8},
	{"id": "e_9", "name": "KLOZET", "text": "Kapağı açık bırakılmış. Hak etti.", "rare": 1, "sheet": "gulle_esya", "frame": 9},
	{"id": "e_10", "name": "ÖRDEK", "text": "Vaklamadı. Avukatını bekliyor.", "rare": 0, "sheet": "gulle_esya", "frame": 10},
	{"id": "e_11", "name": "KÂĞIT KULESİ", "text": "2020'den stok. Bugün için saklanmış.", "rare": 0, "sheet": "gulle_esya", "frame": 11},
	{"id": "e_12", "name": "AYICIK", "text": "İçinden pamuk çıktı. Bir de fiş.", "rare": 1, "sheet": "gulle_esya", "frame": 12},
	{"id": "e_13", "name": "KÜPLER", "text": "Kule yapılmıştı. İmar izni yoktu.", "rare": 0, "sheet": "gulle_esya", "frame": 13},
	{"id": "e_14", "name": "SALLANAN AT", "text": "Yıllardır koşuyor. İlk kez bir yere gitti.", "rare": 1, "sheet": "gulle_esya", "frame": 14},
	{"id": "e_15", "name": "TRAMPET", "text": "Komşular teşekkür mektubu yolladı.", "rare": 0, "sheet": "gulle_esya", "frame": 15},
	{"id": "e_16", "name": "FOTOKOPİ", "text": "Kırılırken kendini üç kere çoğalttı.", "rare": 2, "sheet": "gulle_esya", "frame": 16},
	{"id": "e_17", "name": "DÖNER SANDALYE", "text": "Toplantıdan ilk o çıktı.", "rare": 0, "sheet": "gulle_esya", "frame": 17},
	{"id": "e_18", "name": "SEBİL", "text": "Dedikodunun kaynağı kurudu.", "rare": 1, "sheet": "gulle_esya", "frame": 18},
	{"id": "e_19", "name": "DOSYA DOLABI", "text": "Bütün sırlar yerde. Hepsi yemek listesi.", "rare": 1, "sheet": "gulle_esya", "frame": 19},
	{"id": "e_20", "name": "BAHÇE CÜCESİ", "text": "Geceleri yer değiştiriyordu. Artık değiştirmez.", "rare": 1, "sheet": "gulle_esya", "frame": 20},
	{"id": "e_21", "name": "MANGAL", "text": "Köpek burada biraz oyalandı.", "rare": 1, "sheet": "gulle_esya", "frame": 21},
	{"id": "e_22", "name": "POSTA KUTUSU", "text": "İçinden kendi hasar faturası çıktı.", "rare": 0, "sheet": "gulle_esya", "frame": 22},
	{"id": "e_23", "name": "FLAMİNGO", "text": "Tek ayak üstünde duruyordu. Artık durmuyor.", "rare": 0, "sheet": "gulle_esya", "frame": 23},
	{"id": "e_24", "name": "ALTIN KEDİ", "text": "Yakaladı ama ne yapacağını bilemedi. Selam verdi.", "rare": 3, "sheet": "gulle_esya", "frame": 24},
	{"id": "e_25", "name": "PİYANO", "text": "Beşinci kata asansörsüz çıkmıştı. İnişi kolay oldu.", "rare": 3, "sheet": "gulle_esya", "frame": 25},
	{"id": "e_26", "name": "ROBOT SÜPÜRGE", "text": "Dağınıklığı temizliyordu. Dağınıklık kazandı.", "rare": 2, "sheet": "gulle_esya", "frame": 26},
	{"id": "e_27", "name": "MİSAFİR", "text": "Ev görmeye gelmişti. Gördü.", "rare": 2, "sheet": "gulle_esya", "frame": 27},
	{"id": "e_28", "name": "CAM VAZO", "text": "Bakınca kırılıyor. Baktı.", "rare": 1, "sheet": "gulle_esya", "frame": 28},
	{"id": "e_29", "name": "KOLİ", "text": "Üstünde 'kırılır' yazıyordu. Doğruymuş.", "rare": 0, "sheet": "gulle_esya", "frame": 29},
	{"id": "kopar", "name": "TASMA KOPTU", "text": "On yıl garantiliydi. Köpek için değil.", "rare": 1, "sheet": "gulle_sey", "frame": 1},
	{"id": "yirmi", "name": "YİRMİLİK ATIŞ", "text": "Ekspertiz raporuna 'köpek' yazıldı.", "rare": 4, "sheet": "gulle_kopek", "frame": 7},
	{"id": "duvar", "name": "KAPISIZ KOMŞU", "text": "Kapı vardı. Köpek duvarı daha samimi buldu.", "rare": 2, "sheet": "gulle_sey", "frame": 6},
	{"id": "devkomsu", "name": "KOMŞUNUN KÖPEĞİ", "text": "Üç kafası var, üçü de uyuyordu. Artık uyumuyor.", "rare": 4, "sheet": "gulle_kopek", "frame": 11},
	{"id": "altioda", "name": "KOMPLE DAİRE", "text": "Altı oda gitti. Manzara açıldı.", "rare": 3, "sheet": "gulle_sey", "frame": 6},
]
const DEX: Array[Dictionary] = DEX_OWN + Tasma.DEX

const RULES: Dictionary = {
	"yuvarla": {"name": "TEKERLEKLİ MOBİLYA", "text": "İtilen eşya durmaz, yuvarlanıp öbürlerini kırar."},
	"buyume": {"name": "ŞİŞEN EŞYA", "text": "Ayakta kalan eşya büyür, iki kata kadar çok öder."},
	"tekrar": {"name": "GÖLGE KÖPEK", "text": "Her atışın ardından gölgesi de aynı yoldan geçer."},
	"bulasma": {"name": "ÇATLAK HASTALIĞI", "text": "Kırılan eşya yanındakini de çatlatır."},
	"kavga": {"name": "EŞYA KAVGASI", "text": "Yan yana duran iki eşyadan biri öbürünü yutar, parasını da taşır."},
	"miknatis": {"name": "KOKU ÇEKİYOR", "text": "Eşyalar uçan köpeğe doğru kayar."},
	"yercekimsiz": {"name": "SÜRTÜNME YOK", "text": "İtilen eşya duvardan duvara seker, durmaz."},
}

const COMBOS: Array[Dictionary] = [
	{"id": "suru", "a": "ikiz", "b": "kalabalik", "name": "KÖPEK SÜRÜSÜ", "text": "Kopyaların kırdığı da tam öder."},
	{"id": "testere", "a": "tel", "b": "uzun", "name": "TESTERE TASMA", "text": "Tasma iki kat derin keser."},
	{"id": "apartman", "a": "tavan", "b": "mama", "name": "BÜTÜN APARTMAN", "text": "Tavandan iki eşya birden düşer, köpeğe zararı olmaz."},
	{"id": "hali", "a": "tuy", "b": "dis", "name": "HALIYI DA YUTTU", "text": "Köpek bir buçuk kat fazla büyür."},
	{"id": "tazi", "a": "kedi", "b": "lastik", "name": "TAZI OLDU", "text": "Kedi iki kat sık gelir, yakalanınca çok öder."},
	{"id": "dinamit", "a": "patlak", "b": "direk", "name": "DİNAMİT KOLON", "text": "Kolon patlaması odanın yarısını alır."},
	{"id": "salon", "a": "prim", "b": "asfalt:trafik", "name": "SALONDAN GEÇEN YOL", "text": "Yeni oda inince üst kattan bir araba dalar."},
]

const BAKI: Dictionary = {
	"istif": {"need": "uzun", "name": "SON TUR SENDE", "text": "Bıraktığın son tur saklanır, sıradaki direkte o da sayılır."},
	"hinc": {"need": "lastik", "name": "DUVARA KİN", "text": "Duvara her çarpış yanındakileri de vurur."},
	"uyku": {"need": "egitmen", "name": "UYURGEZER KÖPEK", "text": "Boşta kalınca üç saniyede bir kendi kendine fırlar."},
	"kibir": {"need": "prim", "name": "ŞOV KÖPEĞİ", "text": "Bir atışta onuncu eşyadan sonrası üçte bir fazla öder."},
	"obur": {"need": "dis", "name": "KOLTUK DA YENİR", "text": "Her onuncu eşyayı yer, beş kat öder."},
}

const EVENTS: Array[Dictionary] = [
	{"id": "kedi", "name": "ALTIN KEDİ GİRDİ", "text": "Odada koşuyor. Yakala, on eşya parası", "time": 14.0, "tint": "ffd95a"},
	{"id": "piyano", "name": "PİYANO İNDİ", "text": "Koca piyano. Her vuruşta koli döker", "time": 24.0, "tint": "b06ad8"},
	{"id": "misafir", "name": "EV GÖRMEYE GELDİLER", "text": "On misafir, on hediye. Bovling gibi devir", "time": 16.0, "tint": "8fe06a"},
	{"id": "cam", "name": "CAM REYONU", "text": "Yirmi vazo, hepsi tek dokunuşta kırılır", "time": 14.0, "tint": "8fe0ff"},
	{"id": "robot", "name": "ROBOTLAR ISINDI", "text": "Dört süpürge kaçıyor. Üç kat öder", "time": 18.0, "tint": "5fffb0"},
	{"id": "kargo", "name": "KARGO YAĞIYOR", "text": "Koliler tavandan iniyor. Düştüğü yeri de kırar", "time": 13.0, "tint": "ffb060"},
	{"id": "deprem", "name": "EV YANA YATTI", "text": "Bütün eşya bir köşeye kayıyor. Toplandıkları yere at", "time": 13.0, "tint": "ff7a7a"},
	{"id": "kemik", "name": "KEMİK YAĞMURU", "text": "Yerde kemikler var. Üstünden geçtikçe hızlanır", "time": 14.0, "tint": "fff1c8"},
	{"id": "avize", "name": "AVİZE SALLANIYOR", "text": "Kristal avize indi. Üç kez vur, kırılınca kutu saçar", "time": 16.0, "tint": "a8f0ff"},
]

## Eşyalar, gulle_esya sırasıyla: r yarıçap, hp dayanıklılık, tint kırık rengi. İlk 24'ü oda x 4.
const THINGS: Array[Dictionary] = [
	{"r": 19.0, "hp": 3.4, "worth": 3.6, "tint": "e8626e"}, {"r": 15.0, "hp": 2.0, "worth": 2.2, "tint": "8a5a3c"}, {"r": 11.0, "hp": 0.9, "worth": 1.0, "tint": "ffd95a"}, {"r": 11.0, "hp": 0.8, "worth": 0.9, "tint": "d8713c"},
	{"r": 18.0, "hp": 3.6, "worth": 3.8, "tint": "cfe6f0"}, {"r": 11.0, "hp": 0.9, "worth": 1.0, "tint": "e8434f"}, {"r": 16.0, "hp": 2.4, "worth": 2.6, "tint": "e8dcc8"}, {"r": 11.0, "hp": 0.6, "worth": 0.9, "tint": "8fd8ff"},
	{"r": 17.0, "hp": 3.0, "worth": 3.2, "tint": "e8eef8"}, {"r": 14.0, "hp": 2.0, "worth": 2.2, "tint": "dcece8"}, {"r": 11.0, "hp": 0.8, "worth": 1.0, "tint": "ffd23a"}, {"r": 11.0, "hp": 0.6, "worth": 0.9, "tint": "fff6e4"},
	{"r": 15.0, "hp": 2.0, "worth": 2.2, "tint": "c98f4a"}, {"r": 12.0, "hp": 1.0, "worth": 1.1, "tint": "4f8ff0"}, {"r": 16.0, "hp": 2.4, "worth": 2.6, "tint": "e8a05a"}, {"r": 12.0, "hp": 0.9, "worth": 1.0, "tint": "e8434f"},
	{"r": 18.0, "hp": 3.4, "worth": 3.6, "tint": "a8a0c0"}, {"r": 12.0, "hp": 1.0, "worth": 1.1, "tint": "3f9f8a"}, {"r": 13.0, "hp": 1.6, "worth": 1.8, "tint": "7fd8f8"}, {"r": 16.0, "hp": 2.6, "worth": 2.8, "tint": "7f98b8"},
	{"r": 11.0, "hp": 0.9, "worth": 1.1, "tint": "3f7ae0"}, {"r": 16.0, "hp": 2.4, "worth": 2.6, "tint": "4a4460"}, {"r": 12.0, "hp": 1.2, "worth": 1.4, "tint": "4f8ff0"}, {"r": 11.0, "hp": 0.7, "worth": 1.0, "tint": "ff7fb8"},
	{"r": 12.0, "hp": 1.0, "worth": 14.0, "tint": "ffc93a"}, {"r": 28.0, "hp": 22.0, "worth": 26.0, "tint": "5a3a6a"}, {"r": 13.0, "hp": 1.6, "worth": 4.5, "tint": "d8dce8"}, {"r": 12.0, "hp": 0.7, "worth": 1.8, "tint": "8fe06a"},
	{"r": 10.0, "hp": 0.1, "worth": 0.8, "tint": "a8f0ff"}, {"r": 14.0, "hp": 1.0, "worth": 1.4, "tint": "c98f55"},
]
const ROOMS: Array[String] = ["SALON", "MUTFAK", "BANYO", "ÇOCUK ODASI", "OFİS", "BAHÇE"]
const CAT := 24
const PIANO := 25
const ROBOT := 26
const GUEST := 27
const VASE := 28
const CRATE := 29
const SPOTS: Array[Vector2] = [Vector2(320, 192), Vector2(158, 138), Vector2(484, 248), Vector2(482, 134), Vector2(156, 252)]
## Yeni odada direkler bu yerlere kayar; ilk oda SPOTS'tur.
const LAYOUTS: Array = [
	SPOTS,
	[Vector2(200, 196), Vector2(440, 196), Vector2(320, 122), Vector2(84, 262), Vector2(556, 262)],
	[Vector2(320, 236), Vector2(130, 150), Vector2(510, 150), Vector2(320, 110), Vector2(130, 268)],
	[Vector2(140, 122), Vector2(320, 190), Vector2(500, 258), Vector2(500, 120), Vector2(140, 260)],
]
const AREA := Rect2(18, 66, 604, 246)

const PAY := 0.04
## Bütün eşyanın dayanıklılığı.
const TOUGH := 1.5
const PULL := 84.0
const REACH := 132.0
const DOG := 13.0
const MOST_THINGS := 64

## Köpeğin hali: yerde, geriliyor, uçuyor, direkte dönüyor.
enum {REST, STRETCH, FLY, ORBIT}

var tasma := Tasma.new()
var art := Cizim.new()
var tur := Tur.new()
## Oyun alanı, direkler ve kamera: evde AREA, SPOTS ve 0; DUVAR YIKILDI turunda komşulara doğru kayar.
var area := AREA
var spots: Array[Vector2] = SPOTS.duplicate()
var cam := 0.0

var mode := REST
var at := Vector2(320, 252)
var vel := Vector2.ZERO
var face := 1.0
var pull := Vector2.ZERO
## Direkteki dönüş: {pole, r, from, a, way, sum, turns}
var orbit: Dictionary = {}
var things: Array[Dictionary] = []
var boxes: Array[Dictionary] = []
## Kendi başına giden mermiler: teker, kamyon, kopya, araba, sürü.
var shots: Array[Dictionary] = []
## Süren gösteriler: pervane, hortum, dalga, düşen, dil.
var acts: Array[Dictionary] = []
var fires: Array[Dictionary] = []
var bones: Array[Vector2] = []
var bone: Dictionary = {}
var bone_wait := 0.0
## Tasmanın öbür ucu: Disket.
var me := Vector2(300, 262)
var shot := {"hits": 0}
var rooms := 0
var wrecked := 0
var fresh_room := 0.0
var fluff := 0.0
var roller := 0.0
var dazed := 0.0
var chase := 0.0
var tilt := Vector2.ZERO
var lock := 0.0
var finale: Dictionary = {}
var spin := 0.0
var swirl := 0.0
var hooks := 0
## Aynı uçuşta kaçıncı direk: her yenisi köpeğe daha az hız verir, sonunda nefesi biter ve yeniden germek gerekir.
var chain := 0

var _from := Vector2.ZERO
var _stop := 0.0
var _stop_wait := 0.0
var _rest := 0.0
var _gnaw := 0.0
var _started := 14
var _box_wait := 0.4
var _saved_turn := false
var _bite := 0.0
var _flame := 0.0
var _cat_wait := 10.0
var _sleep := 3.0
var _rule_wait := 1.5
var _eaten := 0
var _ghosts: Array[Dictionary] = []
var _event := {}
var _event_left := 0.0
var _event_next := 26.0
var _event_tick := 0.0
var _event_last := ""
var _also := ""


# ---------------------------------------------------------------- kuruluş ve kayıt

func begin() -> void:
	art.k = self
	tur.k = self
	if not tasma.unpack(game.progress.tasma):
		tasma = Tasma.new()
	tasma.mature(self)
	_event_next *= rush()
	_furnish()


func _keep() -> void:
	game.progress.tasma = tasma.pack()


func finish() -> void:
	_bank_wait = 0.0
	_pay_out(0.0)
	_keep()


## Turda komşuların direkleri de sayılır.
func poles() -> int:
	return spots.size() if tur.on() else home_poles()


## Direk i hangi kulübenin yerini tutar: komşu direkler evdekilerin işini yapar.
func hut_of(i: int) -> int:
	return i if i < SPOTS.size() else (i - SPOTS.size()) % home_poles()


func home_poles() -> int:
	return mini(SPOTS.size(), 3 + int(up("direk")))


func leash() -> float:
	return REACH * (1.0 + up("uzun")) * minf(1.4, reach())


func size() -> float:
	return 1.0 + fluff + (0.75 if roller > 0.0 else 0.0) + (0.45 if wild() else 0.0) + tur.fat


func radius() -> float:
	return DOG * size()


func most_turns() -> int:
	return 3 + lv("yag") / 2


# ---------------------------------------------------------------- eşyalar

func _want() -> int:
	return 20 + int(up("kalabalik"))


func _thing(n: int, where: Vector2, extra := {}) -> Dictionary:
	var facts := THINGS[n]
	var tough := TOUGH * (1.0 + 0.035 * mini(rooms, 40))
	var thing := {
		"n": n, "at": where.clamp(area.position + Vector2.ONE * 12.0, area.end - Vector2.ONE * 8.0), "vel": Vector2.ZERO, "r": facts.r, "hp": float(facts.hp) * tough, "full": float(facts.hp) * tough, "worth": facts.worth,
		"hurt": 0.0, "shake": 0.0, "z": 0.0, "vz": 0.0, "slam": 0.0, "grow": 0.0, "turn": 0.0, "born": 0.0, "gone": false, "guest": false, "shot": shot, "walk": Vector2.ZERO, "wait": 0.0, "face": 1.0 if randf() < 0.5 else -1.0,
	}
	thing.merge(extra, true)
	things.append(thing)
	return thing


func _free_at(where: Vector2, r: float) -> bool:
	if not area.grow(-r * 0.7).has_point(where) or where.distance_to(at) < r + 34.0:
		return false
	for i in poles():
		if where.distance_to(spots[i]) < r + 12.0:
			return false
	for thing in things:
		if where.distance_to(thing.at) < (r + float(thing.r)) * 0.86:
			return false
	return true


## Yeni oda. Dört dizilişten biri: direk halkası, bovling sırası, duvar dibi, öbek.
func _furnish() -> void:
	var first := (rooms % ROOMS.size()) * 4
	var home: Array = LAYOUTS[rooms % LAYOUTS.size()]
	var plan := rooms % 4
	var want := _want()
	for i in want:
		var n: int = first + [0, 1, 2, 3, 2, 3, 1, 3][i % 8]
		var r: float = THINGS[n].r
		for turn in 14:
			var where := Vector2(randf_range(area.position.x + 20, area.end.x - 20), randf_range(area.position.y + 14, area.end.y - 14))
			if turn < 9:
				match plan:
					0:
						where = home[i % home_poles()] + Vector2.from_angle(randf() * TAU) * randf_range(42.0, 74.0) * Vector2(1.1, 0.95)
					1:
						where = Vector2(96.0 + 112.0 * (i % 5) + randf_range(-9, 9), 92.0 + 50.0 * ((i / 5) % 4) + turn * randf_range(-5, 5))
					2:
						where = [Vector2(randf_range(40, 600), 88), Vector2(randf_range(40, 600), 290), Vector2(48, randf_range(90, 290)), Vector2(592, randf_range(90, 290))][i % 4]
					_:
						where = [Vector2(236, 232), Vector2(410, 158), Vector2(80, 190), Vector2(560, 180)][i % 4] + Vector2.from_angle(randf() * TAU) * randf_range(10.0, 62.0)
			if _free_at(where, r) and not home.slice(0, home_poles()).any(func(spot: Vector2) -> bool: return where.distance_to(spot) < r + 12.0):
				_thing(n, where, {"born": -0.03 * i, "z": 90.0 if rooms > 0 else 0.0})
				break
	_started = maxi(1, things.filter(func(thing: Dictionary) -> bool: return not thing.guest).size())
	fresh_room = 1.0


func _step_room() -> void:
	var left := things.filter(func(thing: Dictionary) -> bool: return not thing.guest)
	_huddle(left)
	if left.size() > maxi(1, int(_started * 0.14)) or not finale.is_empty():
		return
	for thing: Dictionary in left:
		_break(thing, shot)
	var word := ROOMS[rooms % ROOMS.size()]
	rooms += 1
	wrecked += 1
	job("oda")
	_earn(Vector2(320, 150), 5.0 * _rate(), true)
	shout(word + " YIKILDI", RetroUI.ACCENT_AMBER)
	play("cokus", 1.1)
	jolt(4.0, 0.3)
	if wrecked == ROOMS.size():
		note("altioda", Vector2(320, 150))
	if not quiet:
		art.new_room()
	_furnish()
	if combo("salon"):
		var y := randf_range(110.0, 280.0)
		_fire("araba", Vector2(-30, y), Vector2(430, 0), {"r": 24.0, "dmg": 4.0, "life": 2.2, "frame": [0, 2, 4, 8][randi() % 4]})
		play("duduk", 1.0)


## Oda boşalınca kalanlar korkup köpeğe en yakın direğin dibine zıplaya zıplaya toplanır: son üç eşyanın peşinde koşulmaz.
func _huddle(left: Array) -> void:
	_dry += 1.0 / 60.0
	if _dry < 2.6 or left.size() > _started * 0.55 or tasma.runs < 2 or mode == STRETCH:
		return
	if _huddle_at < 0:
		var far := INF
		for i in home_poles():
			if spots[i].distance_to(at) < far:
				far = spots[i].distance_to(at)
				_huddle_at = i
		_say(spots[_huddle_at] - Vector2(0, 30), "KORKTULAR, TOPLANDILAR", RetroUI.TEXT_LIGHT, 11)
	for i in left.size():
		var thing: Dictionary = left[i]
		var goal := spots[_huddle_at] + Vector2.from_angle(TAU * i / left.size()) * 54.0
		if float(thing.z) <= 0.0 and float(thing.born) > 0.5 and thing.at.distance_to(goal) > 12.0:
			thing.vz = 120.0
		if float(thing.z) > 0.0:
			thing.at = thing.at.move_toward(goal, 2.4)


var _dry := 0.0
var _huddle_at := -1


func _rate() -> float:
	return PAY * (1.0 + up("dis")) * sqrt(strength())


## Küçük kazançlar birikir, çeyrek saniyede bir tek yazıyla ödenir.
func _earn(where: Vector2, value: float, big := false) -> void:
	_bank += value
	_bank_big = _bank_big or big
	if value >= _bank_best:
		_bank_best = value
		_bank_at = where


func _pay_out(delta: float) -> void:
	_bank_wait -= delta
	if _bank > 0.0 and _bank_wait <= 0.0:
		_bank_wait = 0.24
		pay(_bank_at, _bank, _bank_big)
		_bank = 0.0
		_bank_best = 0.0
		_bank_big = false


var _bank := 0.0
var _bank_best := 0.0
var _bank_big := false
var _bank_at := Vector2(320, 180)
var _bank_wait := 0.0
var _said: Dictionary = {}


func _say(where: Vector2, words: String, tint: Color, size_now := 11) -> void:
	if quiet or clock < float(_said.get(words, 0.0)):
		return
	_said[words] = clock + 0.45
	fx.word((where - Vector2(0, 24)).clamp(Vector2(40.0 + cam, 46), Vector2(600.0 + cam, 300)), words, tint, size_now, 0.9)


## Eşyaya vurur; kırıldıysa true. push onu iter, itilen eşya öbürlerine çarpar.
func _hit(thing: Dictionary, damage: float, push: Vector2, by: Dictionary) -> bool:
	if thing.gone or float(thing.born) < 0.0:
		return false
	thing.hp = float(thing.hp) - damage * sqrt(strength())
	thing.hurt = 0.22
	thing.shake = 0.25
	thing.shot = by
	thing.vel += push * 13.0 / float(thing.r) * (0.25 if thing.n == PIANO else 1.0)
	if thing.vel.length() > 620.0:
		thing.vel = thing.vel.normalized() * 620.0
	if thing.n == PIANO and float(thing.hp) > 0.0 and things.size() < MOST_THINGS:
		play("tavan_cek", randf_range(0.7, 1.4), 60)
		if randf() < 0.45:
			_thing(CRATE, thing.at + Vector2.from_angle(randf() * TAU) * 48.0, {"guest": true, "z": 50.0})
	if float(thing.hp) <= 0.0:
		_break(thing, by)
		return true
	play("tokat", randf_range(0.8, 1.0), 60, -4.0)
	return false


func _break(thing: Dictionary, by: Dictionary, eaten := false) -> void:
	if thing.gone:
		return
	thing.gone = true
	_dry = 0.0
	_huddle_at = -1
	tur.took(thing)
	by.hits = int(by.get("hits", 0)) + 1
	var hits: int = by.hits
	var value := float(thing.worth) * (1.0 + float(thing.grow)) * _rate()
	value *= 1.0 + mini(40, hits - 1) * (0.05 + up("prim"))
	if by.get("half", false) and not combo("suru"):
		value *= 0.5
	if by.get("lazy", false):
		value *= 0.5
	if eaten:
		value *= 1.35
	if tur.on():
		value *= Tur.PAY
	if baki("kibir") and hits > 10:
		value *= 1.34
	_eaten += 1
	if baki("obur") and _eaten % 10 == 0:
		value *= 5.0
		_say(thing.at, "HAM", RetroUI.ACCENT_AMBER, 13)
	_earn(thing.at, value, float(thing.r) >= 16.0)
	feat()
	score()
	job("zincir", float(hits))
	note("e_%d" % int(thing.n), thing.at)
	if hits == 20:
		note("yirmi", thing.at)
	if hits >= 5 and hits % 5 == 0:
		_say(thing.at, "x%d" % hits, RetroUI.ACCENT_AMBER, 12 + mini(8, hits / 5))
	if has_up("tuy") and fluff < _fluff_cap():
		fluff += 0.035
	if has_up("tavan") and float(thing.r) >= 16.0 and not by.get("roof", false):
		for i in 2 if combo("apartman") else 1:
			acts.append({"kind": "dus", "at": (thing.at + Vector2(randf_range(-60, 60), randf_range(-40, 40))).clamp(area.position, area.end), "t": 0.0, "life": 0.9, "n": [0, 4, 6, 8, 16, 21][randi() % 6], "roof": true, "shot": {"hits": 0, "roof": true}})
	if rule("bulasma"):
		var near := _nearest(thing.at, 70.0)
		if not near.is_empty():
			_hit(near, 0.6 * rule_power(), Vector2.ZERO, by)
	if float(thing.r) >= 16.0:
		if _stop_wait <= 0.0:
			_stop = 0.045
			_stop_wait = 0.35
		jolt(2.5, 0.14)
	if not quiet:
		art.shatter(thing)
		play("kirildi" if float(thing.r) >= 14.0 else "cit", 0.9 + 0.04 * mini(14, hits), 40)


func _fluff_cap() -> float:
	return 1.2 if combo("hali") else 0.8


func _nearest(where: Vector2, far: float) -> Dictionary:
	var best: Dictionary = {}
	for thing in things:
		if thing.gone or float(thing.born) < 0.0:
			continue
		var gap := where.distance_to(thing.at)
		if gap < far:
			far = gap
			best = thing
	return best


func _blast(where: Vector2, far: float, damage: float, by: Dictionary, push := 260.0) -> void:
	for thing in things.duplicate():
		var gap: Vector2 = thing.at - where
		if gap.length() < far + float(thing.r):
			_hit(thing, damage, gap.normalized() * push, by)
	if not quiet:
		fx.ring(where, RetroUI.ACCENT_AMBER, far, 0.35)
		fx.burst(where, Color("fff1c8"), 10, 190.0)


func _step_things(delta: float) -> void:
	var drag := 60.0 if rule("yuvarla") else 26.0 if rule("yercekimsiz") else 260.0
	for thing in things:
		if thing.gone:
			continue
		if float(thing.born) < 0.0:
			thing.born = float(thing.born) + delta
			continue
		thing.born = float(thing.born) + delta
		thing.hurt = maxf(0.0, float(thing.hurt) - delta)
		thing.shake = maxf(0.0, float(thing.shake) - delta)
		if float(thing.z) > 0.0 or float(thing.vz) > 0.0:
			thing.vz = float(thing.vz) - 620.0 * delta
			thing.z = maxf(0.0, float(thing.z) + float(thing.vz) * delta)
			if float(thing.z) <= 0.0:
				thing.vz = 0.0
				if not quiet and float(thing.born) < 1.2:
					fx.dust(thing.at, 0.0, 2)
				if float(thing.slam) > 0.0:
					var slam: float = thing.slam
					thing.slam = 0.0
					_blast(thing.at, 24.0, slam * 0.6, thing.shot)
					_hit(thing, slam, Vector2.ZERO, thing.shot)
					continue
		if rule("buyume") and not thing.guest:
			thing.grow = minf(1.0, float(thing.grow) + delta * 0.02 * rule_power())
		_walk(thing, delta)
		if tilt != Vector2.ZERO:
			thing.vel += tilt * delta
		if swirl > 0.0 and thing.n != PIANO:
			var out: Vector2 = thing.at - SPOTS[0]
			thing.vel = thing.vel.lerp(out.orthogonal().normalized() * -(60.0 + out.length() * 0.55) * swirl - out * 0.12, minf(1.0, delta * 1.6))
		if rule("miknatis") and mode >= FLY:
			var way: Vector2 = at - thing.at
			if way.length() < 130.0:
				thing.vel += way.normalized() * 260.0 * rule_power() * delta
		var speed: float = thing.vel.length()
		if speed < 3.0:
			continue
		thing.at += thing.vel * delta
		thing.vel = thing.vel.move_toward(Vector2.ZERO, drag * delta)
		thing.turn = float(thing.turn) + thing.vel.x * delta * 0.03 if speed > 90.0 else lerpf(float(thing.turn), roundf(float(thing.turn) / TAU) * TAU, minf(1.0, delta * 8.0))
		_keep_in(thing, speed)
		if speed > 85.0 and not thing.gone:
			_knock(thing, speed)


func _keep_in(thing: Dictionary, speed: float) -> void:
	var r: float = float(thing.r) * 0.7
	var hit := false
	if thing.at.x < area.position.x + r or thing.at.x > area.end.x - r:
		thing.at.x = clampf(thing.at.x, area.position.x + r, area.end.x - r)
		thing.vel.x *= -0.7
		hit = true
	if thing.at.y < area.position.y + r * 0.6 or thing.at.y > area.end.y - r * 0.5:
		thing.at.y = clampf(thing.at.y, area.position.y + r * 0.6, area.end.y - r * 0.5)
		thing.vel.y *= -0.7
		hit = true
	if hit and speed > 150.0 and float(thing.hurt) <= 0.0:
		_hit(thing, speed / 340.0, Vector2.ZERO, thing.shot)


## İtilen eşya öbür eşyaya çarpar: ikisi de zarar görür, itiş ona geçer.
func _knock(thing: Dictionary, speed: float) -> void:
	for other in things:
		if other.gone or is_same(other, thing) or float(other.hurt) > 0.0 or float(other.born) < 0.0:
			continue
		var gap: Vector2 = other.at - thing.at
		if gap.length() > (float(other.r) + float(thing.r)) * 0.82:
			continue
		var push := gap.normalized() * speed * 0.62 * minf(1.4, float(thing.r) / float(other.r))
		if _hit(other, speed / 300.0 * float(thing.r) / 13.0, push, thing.shot):
			job("carp")
		thing.vel *= 0.55
		_hit(thing, speed / 520.0, Vector2.ZERO, thing.shot)
		return


## Ayağı olanlar kaçar: kedi, robot, misafir.
func _walk(thing: Dictionary, delta: float) -> void:
	if thing.n != CAT and thing.n != ROBOT and thing.n != GUEST:
		return
	thing.wait = float(thing.wait) - delta
	var away: Vector2 = thing.at - at
	var pace := 150.0 if thing.n == CAT else 62.0 if thing.n == ROBOT else 26.0
	if float(thing.wait) <= 0.0:
		thing.wait = randf_range(0.5, 1.3)
		thing.walk = Vector2.from_angle(randf() * TAU) * pace
		if away.length() < 110.0 and thing.n != GUEST:
			thing.walk = away.normalized().rotated(randf_range(-0.6, 0.6)) * pace
	if thing.vel.length() < 90.0:
		thing.at += thing.walk * delta
		if absf(thing.walk.x) > 4.0:
			thing.face = signf(thing.walk.x)
		if not area.grow(-14.0).has_point(thing.at):
			thing.walk = (spots[0] - thing.at).normalized() * pace
			thing.at = thing.at.clamp(area.position + Vector2.ONE * 10.0, area.end - Vector2.ONE * 10.0)


# ---------------------------------------------------------------- köpek

func step(delta: float) -> void:
	_stop_wait = maxf(0.0, _stop_wait - delta)
	if _stop > 0.0:
		_stop -= delta
		_hand()
		_pay_out(delta)
		if not quiet:
			art.tick(delta)
		return
	_hand()
	# İlk ders: direk menzile girince zaman yavaşlar, basmaya vakit kalır.
	var slow := delta * (0.3 if teaching() else 1.0)
	_move(slow)
	_step_things(slow)
	if not tur.on():
		_slide(delta)
		_step_boxes(delta)
	_step_shots(delta)
	_step_acts(delta)
	_step_finale(delta)
	_step_extras(delta)
	tur.step(delta)
	if not tur.on():
		_step_event(delta)
	for i in range(things.size() - 1, -1, -1):
		if things[i].gone:
			things.remove_at(i)
	if not tur.on():
		_step_room()
	_pay_out(delta)
	roller = maxf(0.0, roller - delta)
	dazed = maxf(0.0, dazed - delta)
	lock = maxf(0.0, lock - delta)
	bone_wait = maxf(0.0, bone_wait - delta)
	fresh_room = maxf(0.0, fresh_room - delta)
	swirl = move_toward(swirl, 1.0 if wild() else 0.0, delta)
	_step_me(delta)
	_early = maxf(0.0, _early - delta)
	if not quiet:
		fx.position.x = -cam
		fx.goal.x = 18.0 + cam
		art.tick(delta)


## Direkler yeni odanın yerlerine kayar.
func _slide(delta: float) -> void:
	var home: Array = LAYOUTS[rooms % LAYOUTS.size()]
	for i in SPOTS.size():
		spots[i] = spots[i].move_toward(home[i], 460.0 * delta)


func teaching() -> bool:
	return hooks == 0 and tasma.runs > 0 and tasma.runs < 4 and mode == FLY and near_pole() >= 0


## Tasmanın yetiştiği en yakın direk; yoksa -1.
func near_pole() -> int:
	var best := -1
	var far := leash()
	for i in poles():
		if tur.on() and (i < SPOTS.size() or i == _last_pole):
			continue
		var gap := at.distance_to(spots[i])
		if gap < far:
			far = gap
			best = i
	return best


var _stretch_t := 0.0
## Direğe varmadan bir an önce basıldı: köpek durmaz, menzile girince dolanır.
var _early := 0.0


func _pole_soon() -> bool:
	for i in range(1, 6):
		var spot := at + vel * 0.045 * i
		for n in poles():
			if spot.distance_to(spots[n]) < leash():
				return true
	return false


func _hand() -> void:
	if not finale.is_empty() or chase > 0.0:
		if mode == STRETCH:
			mode = REST
		return
	if pad.alt and bone_wait <= 0.0:
		bone = {"at": (pad.aim + Vector2(cam, 0)).clamp(area.position, area.end), "left": 3.0}
		bone_wait = 5.0
		play("firlat", 1.5)
	var press := pad.fire or pad.jump
	if tur.on():
		# Turda basılı tutmak yeter: menzile giren yeni direğe kendiliğinden dolanır.
		if tur.mode == Tur.GO:
			if mode == FLY and press and lock <= 0.0 and near_pole() >= 0:
				_hook(near_pole())
			elif mode == ORBIT and not press:
				_let_go(false)
		return
	if _early > 0.0 and mode == FLY and near_pole() >= 0 and lock <= 0.0:
		_early = 0.0
		if press:
			_hook(near_pole())
			return
	if pad.tap or pad.hop:
		if mode == FLY and vel.length() > 120.0 and lock <= 0.0 and near_pole() >= 0:
			_hook(near_pole())
		elif mode == FLY and vel.length() > 220.0 and lock <= 0.0 and _pole_soon():
			_early = 0.3
		elif mode != ORBIT and pad.tap and dazed <= 0.0:
			mode = STRETCH
			vel = Vector2.ZERO
			_from = pad.aim
			pull = Vector2.ZERO
			_stretch_t = 0.0
			play("tirnak", 0.8)
	if mode == STRETCH:
		_stretch_t += 1.0 / 60.0
		var before := pull.length()
		pull = (pad.aim - _from).limit_length(PULL)
		if int(pull.length() / 21.0) > int(before / 21.0):
			play("bant", 0.8 + pull.length() / 100.0, 40)
		if pull.length() > 8.0 and absf(pull.x) > 3.0:
			face = -signf(pull.x)
		if not press:
			_launch()
	elif mode == ORBIT and not press:
		_let_go(false)


func power() -> float:
	return clampf(pull.length() / PULL, 0.0, 1.0)


func _speed_now() -> float:
	return (1.0 + up("lastik")) * minf(1.4, swift()) * (1.0 - 0.14 * minf(1.0, fluff))


func _launch() -> void:
	mode = FLY
	if pull.length() < 11.0 and _stretch_t < 0.24:
		# Kısa tık: köpek oraya koşar.
		var way := pad.aim - at
		vel = way.normalized() * clampf(way.length() * 2.2, 160.0, 380.0) * _speed_now()
	else:
		var dir := -pull.normalized() if pull.length() >= 3.0 else (pad.aim - at).normalized()
		if dir == Vector2.ZERO:
			dir = Vector2(face, 0.0)
		vel = dir * (280.0 + 420.0 * power()) * _speed_now()
	pull = Vector2.ZERO
	shot = {"hits": 0}
	tasma.runs += 1
	chain = 0
	_relayed = false
	_pole_left = 0.0
	_rest = 0.0
	face = signf(vel.x) if absf(vel.x) > 1.0 else face
	play("firlat", 0.8 + vel.length() / 1400.0)
	play("hav", randf_range(0.9, 1.2), 300)
	if has_up("ikiz"):
		var twin := {"hits": 0, "half": true}
		for turn: float in [-0.42, 0.42]:
			_fire("kopya", at, vel.rotated(turn) * 0.9, {"shot": twin, "r": 12.0, "dmg": 1.3, "left": 2, "life": 1.5})
	if rule("tekrar"):
		_ghosts.append({"left": 0.55, "at": at, "vel": vel})
	if not quiet:
		fx.dust(at, -signf(vel.x), 8)
		jolt(1.5, 0.1)


## 1: dinç, 0: nefesi bitti.
func breath() -> float:
	return 1.0 if wild() else maxf(0.0, 1.0 - 0.34 * maxi(0, chain - 1))


## ÇİFT TUR: bırakılan direk ve başka direğe geçmek için kalan süre. Uçuş başına bir kez, yoksa nefes hiç bitmezdi.
var _last_pole := -1
var _pole_left := 0.0
var _relayed := false
var avize: Dictionary = {}


func _hook(pole: int) -> void:
	var out := at - spots[pole]
	var r := clampf(out.length(), 26.0, leash())
	var relay := _pole_left > 0.0 and _last_pole != pole and not _relayed
	orbit = {"pole": pole, "r": r, "from": r, "a": out.angle(), "way": 1.0 if out.cross(vel) >= 0.0 else -1.0, "sum": 0.0, "turns": 0, "speed": clampf(vel.length(), 210.0 + 130.0 * breath(), 760.0)}
	mode = ORBIT
	hooks += 1
	_pole_left = 0.0
	if relay:
		_relayed = true
		_say(spots[pole], "ÇİFT TUR!", RetroUI.ACCENT_AMBER, 13)
		play("gol_isin", 1.3)
		if not quiet:
			fx.ring(spots[pole], RetroUI.ACCENT_AMBER, 44.0, 0.25)
	else:
		chain += 1
	tasma.runs += 1
	shot = {"hits": 0}
	if breath() <= 0.0:
		_say(at, "NEFESİ BİTTİ", RetroUI.TEXT_LIGHT, 11)
	if _saved_turn:
		_saved_turn = false
		orbit.sum = TAU * 0.98
	play("zincir", 1.1)
	if not quiet:
		fx.ring(spots[pole], Color("ffc93a"), 26.0, 0.25)


func _let_go(snapped: bool) -> void:
	_last_pole = int(orbit.pole)
	_pole_left = 0.4
	var out := Vector2.from_angle(orbit.a)
	vel = Vector2(-out.y, out.x) * float(orbit.way) * float(orbit.speed) * (0.86 + (0.42 if snapped else 0.24) * breath())
	mode = FLY
	if tur.on():
		vel = tur.release(vel)
		lock = 0.12
	if not snapped:
		if baki("istif") and int(orbit.turns) > 0:
			_saved_turn = true
		play("atil", 1.0)
	elif not quiet:
		fx.burst(spots[orbit.pole], RetroUI.ACCENT_RED, 14, 220.0)
	if tasma.runs > 0:
		_keep()


func _snap() -> void:
	job("kopar")
	note("kopar", at)
	_say(at, "TASMA KOPTU", RetroUI.ACCENT_RED, 14)
	play("zincir_kop", 1.0)
	jolt(3.0, 0.16)
	_let_go(true)
	if has_up("patlak"):
		_blast(spots[orbit.pole], 160.0 if combo("dinamit") else 86.0, 3.0, shot, 420.0)
		lock = 0.7
		play("patla", 0.9)


func _move(delta: float) -> void:
	if not finale.is_empty() or tur.on() and tur.mode != Tur.GO:
		return
	if chase > 0.0:
		_chase(delta)
	match mode:
		REST:
			_idle(delta)
		FLY:
			_fly(delta)
		ORBIT:
			_turn(delta)
	if mode >= FLY:
		spin += vel.length() * delta * 0.045 * (face if mode == FLY else float(orbit.way))
		if tasma.has(2) and tasma.evolved[2]:
			_flame -= delta
			if _flame <= 0.0:
				_flame = 0.05
				fires.append({"at": at, "left": 1.5, "shot": shot})
		if tasma.has(3) and tasma.evolved[3]:
			_bite -= delta
			if _bite <= 0.0:
				_bite = 0.28
				var near := _nearest(at, 52.0)
				if not near.is_empty() and float(near.hurt) <= 0.0:
					_hit(near, 1.6, Vector2.ZERO, shot)
					_say(near.at, "KIT", Color("ffc52e"), 9)


## Boşta: kokuya yürür, küçük eşyayı kemirir.
func _idle(delta: float) -> void:
	_rest += delta
	if dazed > 0.0 or _rest < 0.7:
		return
	if baki("uyku"):
		_sleep -= delta
		if _sleep <= 0.0:
			_sleep = 3.0
			var target := _nearest(at, 400.0)
			if not target.is_empty():
				pull = (at - Vector2(target.at)).normalized() * PULL * 0.7
				_launch()
				return
	var goal := Vector2.INF
	var small: Dictionary = {}
	if not bone.is_empty():
		goal = bone.at
	elif not boxes.is_empty():
		goal = boxes[0].at
	else:
		small = _nearest(at, 500.0)
		if not small.is_empty():
			goal = small.at
	if goal == Vector2.INF:
		return
	var way := goal - at
	if absf(way.x) > 2.0:
		face = signf(way.x)
	if small.is_empty() or way.length() > float(small.r) + 10.0:
		at += way.normalized() * minf(way.length(), (190.0 if not bone.is_empty() else 50.0) * delta)
		at = at.clamp(area.position + Vector2.ONE * 8.0, area.end - Vector2.ONE * 6.0)
		_gather()
		return
	_gnaw -= delta
	if _gnaw <= 0.0:
		_gnaw = 0.45
		_hit(small, 0.55 * (1.0 + up("mama")), Vector2.ZERO, {"hits": 0, "lazy": true})


func _fly(delta: float) -> void:
	var speed := vel.length()
	var was_fast := speed
	var easy := tasma.has(0)
	speed = maxf(0.0, speed - (speed * (0.28 if easy else 0.5) + (40.0 if easy else 80.0)) * delta)
	if chase > 0.0:
		speed = maxf(speed, 420.0 * _speed_now())
	if not bone.is_empty():
		# Kemik: yön ona doğru kıvrılır, hız düşmez.
		vel = Vector2.from_angle(rotate_toward(vel.angle(), (Vector2(bone.at) - at).angle(), 6.5 * delta))
		speed = maxf(speed, 300.0)
	vel = vel.normalized() * speed
	if tur.on():
		vel = vel.normalized() * was_fast
		tur.steer(delta)
		speed = vel.length()
	if absf(vel.x) > 12.0:
		face = signf(vel.x)
	at += vel * delta
	_wall(speed)
	_gather()
	_ram(speed)
	if speed < 55.0:
		mode = REST
		vel = Vector2.ZERO
		_rest = 0.0
		spin = 0.0
		_keep()


func _wall(speed: float) -> void:
	var r := minf(radius(), 26.0) * 0.7
	var side := Vector2.ZERO
	if at.x < area.position.x + r:
		side.x = 1.0
	elif at.x > area.end.x - r:
		side.x = -1.0
	if at.y < area.position.y + r * 0.5:
		side.y = 1.0
	elif at.y > area.end.y - r * 0.4:
		side.y = -1.0
	if side == Vector2.ZERO:
		return
	if side.x == -float(tur.side) and speed > 230.0 and _can_tour():
		tur.start()
		return
	at = at.clamp(area.position + Vector2(r, r * 0.5), area.end - Vector2(r, r * 0.4))
	if side.x != 0.0:
		vel.x = absf(vel.x) * side.x
	if side.y != 0.0:
		vel.y = absf(vel.y) * side.y
	var bouncy := tasma.has(1)
	vel *= 1.0 if bouncy else 0.84
	if speed > 160.0:
		play("top", 0.7 + speed / 1500.0, 60)
		jolt(1.0 + speed / 420.0, 0.1)
		if not quiet:
			art.crack(at, side)
		if bouncy or baki("hinc"):
			_blast(at, 46.0, 0.9 if bouncy else 0.7, shot, 180.0)
		if bouncy and tasma.evolved[1]:
			var best := INF
			var orig := vel
			var pick := Vector2.ZERO
			for thing in things:
				if thing.gone or float(thing.born) < 0.0:
					continue
				var way: Vector2 = thing.at - at
				if way.length() < best and absf(angle_difference(orig.angle(), way.angle())) < 1.0:
					best = way.length()
					pick = way
			if best < INF and pick.length() > 0.01:
				vel = pick.normalized() * orig.length()


## Çatlak doldu mu, köpek şimdi duvarı delebilir mi?
func _can_tour() -> bool:
	return tur.ready() and not tur.on() and not wild() and chase <= 0.0 and finale.is_empty()


func _damage(speed: float) -> float:
	return (2.4 if tur.on() else 1.0) * speed / 300.0 * (1.0 + up("mama")) * (0.6 + 0.4 * size())


## Uçan ya da dönen köpek önüne geleni vurur.
func _ram(speed: float) -> void:
	var r := radius()
	for thing in things:
		if thing.gone or float(thing.hurt) > 0.0 or float(thing.born) < 0.0 or float(thing.z) > 34.0:
			continue
		var gap: Vector2 = thing.at - at
		if gap.length() > r + float(thing.r) * 0.85:
			continue
		if tasma.has(3) and float(thing.r) <= 13.0 and thing.n != CAT:
			_break(thing, shot, true)
			if not quiet:
				art.gulp = 0.25
			play("gol_ham", 1.2, 60)
			continue
		var away := gap.normalized() if gap.length() > 0.5 else vel.normalized()
		var push := (away * 0.55 + vel.normalized() * 0.65) * speed * (1.25 if tasma.has(2) else 0.8)
		var broke := _hit(thing, _damage(speed), push, shot)
		if tasma.has(2) and not broke:
			thing.vz = 150.0
			thing.slam = 1.6
		if mode != FLY:
			continue
		if tasma.has(0) and tasma.evolved[0]:
			continue
		if tur.on():
			# Komşuda sekmez, süpürür geçer.
			vel *= (0.995 if tasma.has(0) else 0.986) if broke else 0.96
		elif broke:
			vel *= 0.985 if tasma.has(0) else 0.955
		else:
			# Kırılmayan eşyadan seker.
			var face_in := vel.dot(away)
			if face_in > 0.0:
				vel -= away * face_in * 1.6
			vel *= 0.88
			speed = vel.length()


func _turn(delta: float) -> void:
	var top := 800.0 * (1.0 + up("yag"))
	orbit.speed = minf(top, float(orbit.speed) + 190.0 * (1.0 + up("yag")) * breath() * delta)
	var speed: float = float(orbit.speed) * (0.88 if has_up("tel") else 1.0)
	var step_angle := speed / float(orbit.r) * delta
	orbit.a = float(orbit.a) + step_angle * float(orbit.way)
	orbit.sum = float(orbit.sum) + step_angle
	var most := most_turns()
	orbit.r = maxf(24.0, lerpf(float(orbit.from), 26.0, minf(1.0, float(orbit.sum) / (TAU * (most + 0.5)))))
	var out := Vector2.from_angle(orbit.a)
	at = spots[orbit.pole] + out * float(orbit.r)
	vel = Vector2(-out.y, out.x) * float(orbit.way) * speed
	if absf(vel.x) > 40.0:
		face = signf(vel.x)
	if not area.has_point(at):
		at = at.clamp(area.position, area.end)
		if not quiet and randf() < 0.3:
			fx.burst(at, Color("ffe27a"), 2, 120.0)
	_gather()
	_ram(speed)
	if has_up("tel"):
		for thing in things:
			if not thing.gone and float(thing.hurt) <= 0.0 and Geometry2D.get_closest_point_to_segment(thing.at, spots[orbit.pole], at).distance_to(thing.at) < float(thing.r) * 0.7:
				_hit(thing, 1.8 if combo("testere") else 0.9, vel.normalized() * 120.0, shot)
	if float(orbit.sum) >= TAU * (int(orbit.turns) + 1):
		orbit.turns = int(orbit.turns) + 1
		_whole_turn()
		if mode == ORBIT and int(orbit.turns) >= most and not wild():
			_snap()


func _whole_turn() -> void:
	var pole: int = orbit.pole
	job("tur")
	play("ileri", 0.9 + 0.12 * int(orbit.turns), 30)
	var row := tasma.turned(self, hut_of(pole), int(orbit.turns) == 1)
	if int(row.kind) >= 0:
		job_kind("karisim", int(row.kind))
		_effect(int(row.kind), spots[pole], mini(3, maxi(1, int(row.lv))), bool(row.fused), int(orbit.turns) == 1)
	else:
		_blast(spots[pole], 40.0, 0.6, shot, 120.0)
	if tur.on() and int(row.last) >= 0:
		# Son gösteri eve dönünce başlar.
		tur.last_kind = int(row.last)
	elif int(row.last) >= 0:
		_last(int(row.last), spots[pole])


## Kokulu kutu ve kemik toplama.
func _gather() -> void:
	for i in range(boxes.size() - 1, -1, -1):
		var box: Dictionary = boxes[i]
		if at.distance_to(box.at) < radius() + 13.0:
			boxes.remove_at(i)
			tasma.wear(box.limb)
			tasma.grow(self, box.limb, 1)
			_box_wait = minf(_box_wait, 5.0)
			play("yapis", 1.1)
			_say(at, "+" + Tasma.LIMB[box.limb], Tasma.TINT[box.limb], 13)
			if tasma.kind() >= 0:
				_say(at + Vector2(0, -14), Tasma.name_of(Tasma.entry_of(tasma.kind())), RetroUI.TEXT_LIGHT, 11)
			if not quiet:
				fx.burst(at, Tasma.TINT[box.limb], 14, 150.0)
				art.pop = 1.0
			_keep()
	for i in range(bones.size() - 1, -1, -1):
		if at.distance_to(bones[i]) < radius() + 10.0:
			bones.remove_at(i)
			_earn(at, 1.4 * _rate())
			vel *= 1.12
			if mode == ORBIT:
				orbit.speed = float(orbit.speed) * 1.06
			play("al", 1.2 + 0.05 * (bones.size() % 8), 30)
	if not bone.is_empty() and at.distance_to(bone.at) < radius() + 8.0:
		bone = {}
		if mode == FLY:
			vel = vel.normalized() * minf(780.0, vel.length() * 1.3)
		play("gol_ham", 1.0)
		_say(at, "KEMİK!", RetroUI.TEXT_LIGHT, 11)


func _step_boxes(delta: float) -> void:
	if not bone.is_empty():
		bone.left = float(bone.left) - delta
		if float(bone.left) <= 0.0:
			bone = {}
	for box in boxes:
		box.age = float(box.age) + delta
	_box_wait -= delta
	var open := tasma.opened()
	if _box_wait > 0.0 or boxes.size() >= mini(2, open):
		return
	_box_wait = randf_range(4.0, 6.0)
	var here := boxes.map(func(box: Dictionary) -> int: return box.limb)
	var picks := range(open).filter(func(limb: int) -> bool: return limb not in here)
	# Yeni açılan uzuv hemen gelir.
	var limb: int = open - 1 if tasma.xp[open - 1] == 0 and open - 1 in picks else picks.pick_random()
	for i in 20:
		var spot := spots[randi() % poles()] + Vector2.from_angle(randf() * TAU) * randf_range(46.0, 96.0)
		if _free_at(spot, 12.0) or i == 19:
			boxes.append({"limb": limb, "at": spot.clamp(area.position + Vector2.ONE * 16.0, area.end - Vector2.ONE * 14.0), "age": 0.0})
			play("kon", 1.3)
			return


## Disket tasmanın öbür ucunda: gererken direnir, uçarken sürüklenir, dönerken direğe sarılır.
func _step_me(delta: float) -> void:
	if mode == STRETCH:
		me = me.lerp(at + pull * 0.8 + pull.normalized() * 22.0, minf(1.0, delta * 16.0))
	elif mode == ORBIT:
		me = me.lerp(spots[orbit.pole] + Vector2(0, 4), minf(1.0, delta * 18.0))
	else:
		var gap := me - at
		var far := 58.0 if mode == FLY else 40.0
		if gap.length() > far:
			me = at + gap.normalized() * lerpf(gap.length(), far, minf(1.0, delta * (18.0 if mode == FLY else 4.0)))
	me = me.clamp(area.position + Vector2(4, 0), area.end - Vector2(4, 0))


# ---------------------------------------------------------------- karışımların işi

func _fire(kind: String, where: Vector2, way: Vector2, extra := {}) -> void:
	if shots.size() > 60:
		return
	var item := {"kind": kind, "at": where, "vel": way, "r": 11.0, "dmg": 1.2, "left": 0, "life": 2.0, "turn": 0.0, "frame": 0, "shot": shot, "big": false}
	item.merge(extra, true)
	shots.append(item)


## Direğin yaptığı iş: 0-5 karışım, 6-9 çift. lv 1-3; big kaynaşmış.
func _effect(kind: int, where: Vector2, level: int, big: bool, loud := true) -> void:
	var hard := (0.8 + 0.35 * level) * (1.7 if big else 1.0) * (1.0 + 0.5 * up("mama"))
	var by := shot
	if loud and not quiet:
		_say(where - Vector2(0, 14), Tasma.name_of(Tasma.entry_of(kind, big)), Tasma.TINT[Tasma.PAIRS[kind][0] if kind < 6 else kind - 6], 13)
		fx.ring(where, Tasma.TINT[Tasma.PAIRS[kind][1] if kind < 6 else kind - 6], 60.0, 0.4)
	match kind:
		0:
			var many := (2 + level) * (2 if big else 1)
			var skew := randf() * TAU
			for i in many:
				_fire("teker", where, Vector2.from_angle(skew + TAU * i / many) * 330.0, {"dmg": hard, "left": 3 + (3 if big else 0), "life": 2.6})
			play("top", 1.2)
		1:
			acts.append({"kind": "pervane", "at": where, "t": 0.0, "life": 1.3 + 0.2 * level, "r": 62.0 + 12.0 * level + (44.0 if big else 0.0), "dmg": hard * 0.8, "tick": 0.0, "big": big, "shot": by})
			play("gol_marti", 0.6)
		2:
			for i in 3 if big else 1:
				var left := randf() < 0.5
				var y := clampf(where.y + (i - (1 if big else 0)) * 62.0, area.position.y + 22.0, area.end.y - 20.0)
				_fire("kamyon", Vector2(cam + (-40.0 if left else 680.0), y), Vector2(400.0 if left else -400.0, 0), {"r": 24.0 + 3.0 * level, "dmg": hard * 2.0, "life": 2.2, "big": big})
			play("duduk", 0.7)
		3:
			var fall := {"hits": 0}
			for i in (2 + level) * (2 if big else 1):
				var goal := where + Vector2.from_angle(randf() * TAU) * randf_range(30.0, 190.0)
				if not things.is_empty() and randf() < 0.8:
					goal = things.pick_random().at
				acts.append({"kind": "dus", "at": goal.clamp(area.position, area.end), "t": -0.12 * i, "life": 0.6, "n": -1, "dmg": hard * 1.5, "shot": fall if i > 0 else by, "roof": false})
			play("gol_dalis", 1.2)
		4:
			var near := things.filter(func(thing: Dictionary) -> bool: return not thing.gone and float(thing.born) >= 0.0)
			near.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return where.distance_squared_to(a.at) < where.distance_squared_to(b.at))
			for i in mini(near.size(), (1 + 2 * level) * (2 if big else 1)):
				acts.append({"kind": "dil", "at": where, "t": -0.05 * i, "life": 0.34, "goal": near[i], "to": near[i].at, "dmg": hard * 1.5, "shot": by, "done": false})
			play("gol_hop", 0.8)
		5:
			acts.append({"kind": "dalga", "at": where, "t": 0.0, "life": 0.5, "r": 96.0 + 26.0 * level + (90.0 if big else 0.0), "dmg": hard, "seen": [], "big": big, "shot": by})
			play("hav", 0.6)
			jolt(3.0, 0.2)
		6:
			roller = 2.2 + 0.6 * level
			play("gulle", 1.0)
		7:
			for thing in things:
				if float(thing.born) >= 0.0 and float(thing.z) <= 0.0:
					thing.vz = randf_range(140.0, 210.0)
					thing.slam = hard * 0.75
					thing.shot = by
			jolt(3.0, 0.2)
			play("zipla", 0.6)
		8:
			acts.append({"kind": "hortum", "at": where, "t": 0.0, "life": 1.4 + 0.3 * level, "r": 104.0 + 16.0 * level, "dmg": hard * 0.5, "tick": 0.0, "shot": by, "big": false})
			play("gol_isin", 0.7)
		9:
			var many := 0
			for thing in things:
				if not thing.gone and float(thing.born) >= 0.0 and float(thing.r) <= 14.0 and where.distance_to(thing.at) < 92.0 + 24.0 * level and thing.n != CAT and many < 2 + 3 * level:
					many += 1
					acts.append({"kind": "dil", "at": where, "t": -0.04 * many, "life": 0.3, "goal": thing, "to": thing.at, "dmg": 9.0, "shot": by, "done": false})
			play("gol_yut", 0.8)


func _step_shots(delta: float) -> void:
	for i in range(shots.size() - 1, -1, -1):
		var item := shots[i]
		item.life = float(item.life) - delta
		item.at += item.vel * delta
		item.turn = float(item.turn) + delta * 12.0
		var free: bool = item.kind in ["kamyon", "araba", "suru"]
		if not free:
			var r: float = float(item.r) * 0.6
			if item.at.x < area.position.x + r and item.vel.x < 0.0 or item.at.x > area.end.x - r and item.vel.x > 0.0:
				item.vel.x = -item.vel.x
				item.left = int(item.left) - 1
			if item.at.y < area.position.y + r and item.vel.y < 0.0 or item.at.y > area.end.y - r and item.vel.y > 0.0:
				item.vel.y = -item.vel.y
				item.left = int(item.left) - 1
		if float(item.life) <= 0.0 or int(item.left) < 0:
			if not quiet and not free:
				fx.dust(item.at, 0.0, 3)
			shots.remove_at(i)
			continue
		var here: Vector2 = item.at
		var wide: float = item.r
		for thing in things:
			if thing.gone or float(thing.hurt) > 0.0 or float(thing.born) < 0.0:
				continue
			if absf(thing.at.x - here.x) < wide + float(thing.r) and absf(thing.at.y - here.y) < wide * 0.8 + float(thing.r) * 0.7:
				_hit(thing, item.dmg, item.vel * 0.7, item.shot)


func _step_acts(delta: float) -> void:
	for i in range(acts.size() - 1, -1, -1):
		var act := acts[i]
		act.t = float(act.t) + delta
		if float(act.t) < 0.0:
			continue
		var done: bool = act.t >= act.life
		match str(act.kind):
			"pervane", "hortum":
				act.tick = float(act.tick) - delta
				var hit: bool = act.tick <= 0.0
				if hit:
					act.tick = 0.2
				for thing in things:
					if thing.gone or float(thing.born) < 0.0:
						continue
					var out: Vector2 = thing.at - act.at
					if out.length() > float(act.r) + float(thing.r) * 0.5:
						continue
					if act.kind == "hortum":
						thing.vel = out.orthogonal().normalized() * -230.0 - out * 1.6
						if hit and out.length() < 60.0:
							_hit(thing, act.dmg, Vector2.ZERO, act.shot)
					elif hit:
						_hit(thing, act.dmg, out.orthogonal().normalized() * -190.0 + out.normalized() * 60.0, act.shot)
			"dalga":
				var far: float = float(act.r) * float(act.t) / float(act.life)
				for thing in things:
					if thing.gone or float(thing.born) < 0.0 or thing in act.seen:
						continue
					var out: Vector2 = thing.at - act.at
					if out.length() < far:
						act.seen.append(thing)
						_hit(thing, act.dmg, out.normalized() * (430.0 if act.big else 330.0), act.shot)
			"dil":
				if float(act.t) > 0.13 and not act.done:
					act.done = true
					var goal: Dictionary = act.goal
					if not goal.gone:
						if not _hit(goal, act.dmg, (Vector2(act.at) - goal.at).normalized() * 380.0, act.shot):
							act.to = goal.at
			"dus":
				if done:
					_land(act)
		if done:
			acts.remove_at(i)
	for i in range(fires.size() - 1, -1, -1):
		fires[i].left = float(fires[i].left) - delta
		if float(fires[i].left) <= 0.0:
			fires.remove_at(i)
	_heat -= delta
	if _heat <= 0.0 and not fires.is_empty():
		_heat = 0.3
		for thing in things:
			if thing.gone or float(thing.born) < 0.0:
				continue
			for fire in fires:
				if thing.at.distance_squared_to(fire.at) < 500.0:
					_hit(thing, 0.5 + 0.3 * up("mama"), Vector2.ZERO, fire.shot)
					break


var _heat := 0.0


## Tavandan inen eşya ya da köpek yere vurdu.
func _land(act: Dictionary) -> void:
	_blast(act.at, 40.0, float(act.get("dmg", 2.4)), act.shot, 230.0)
	play("gulle" if int(act.n) < 0 else "tavan_cek", randf_range(0.9, 1.2), 50)
	jolt(2.5, 0.12)
	if act.roof:
		if not quiet:
			art.shatter({"n": act.n, "at": act.at, "r": 16.0, "vel": Vector2.ZERO})
		_earn(act.at, 1.4 * _rate())
		if at.distance_to(act.at) < 26.0 and not combo("apartman") and mode != ORBIT and not wild():
			dazed = 0.8
			vel = Vector2.ZERO
			mode = REST
			play("nakavt", 1.2)
			_say(at, "KAFAMA GELDİ", RetroUI.ACCENT_RED, 11)


# ---------------------------------------------------------------- son gösteriler

func _last(kind: int, where: Vector2) -> void:
	finale = {"kind": kind, "t": 0.0, "from": where, "beat": 0, "shot": shot, "wild": wild()}
	mode = REST
	vel = Vector2.ZERO
	shout(Tasma.RECIPES[24 + kind].how, RetroUI.TEXT_LIGHT)
	shout(Tasma.name_of("son_%d" % (24 + kind)), RetroUI.ACCENT_AMBER)
	play("ofke", 0.8)
	jolt(4.0, 0.4)


func _step_finale(delta: float) -> void:
	if finale.is_empty():
		return
	finale.t = float(finale.t) + delta
	var t: float = finale.t
	var by: Dictionary = finale.shot
	match int(finale.kind):
		0:
			# Kuyruğunun peşinde: gittikçe genişleyen hortum bütün odayı gezer.
			var a := t * (7.0 + t)
			var far := minf(1.0, t / 3.0)
			var goal := Vector2(320, 190) + Vector2.from_angle(a) * Vector2(250.0, 95.0) * far
			at = (finale.from as Vector2).lerp(goal, minf(1.0, t * 2.0))
			face = 1.0 if int(t * 14.0) % 2 == 0 else -1.0
			if int(t / 0.1) > int(finale.beat):
				finale.beat = int(t / 0.1)
				for thing in things:
					if thing.gone or float(thing.born) < 0.0:
						continue
					var out: Vector2 = thing.at - at
					if out.length() < 74.0:
						_hit(thing, 2.6 + up("mama"), out.orthogonal().normalized() * -260.0, by)
					elif out.length() < 170.0:
						thing.vel = out.orthogonal().normalized() * -200.0 - out * 1.5
				play("gol_isin", 0.6 + 0.2 * t, 200)
			if t > 3.4:
				_end_finale()
		1:
			# Üç kafalı bekçi: üç adımda odanın üç parçasına basar.
			for i in 4:
				if t > 0.55 + 0.6 * i and int(finale.beat) == i:
					finale.beat = i + 1
					var spot: Vector2 = [Vector2(130, 200), Vector2(320, 180), Vector2(510, 200), Vector2(320, 200)][i]
					_blast(spot, 118.0 if i < 3 else 320.0, 7.0 if i < 3 else 4.0, by, 380.0)
					for hut in poles():
						if spots[hut].distance_to(spot) < 120.0:
							_effect(5, spots[hut], 2, true, false)
					play("cokus", 0.8)
					jolt(7.0, 0.35)
			if t > 2.9:
				_end_finale()
		_:
			# Kopyala yapıştır: sürü odanın bir ucundan öbürüne geçer.
			if int(t / 0.055) > int(finale.beat) and t < 2.4:
				finale.beat = int(t / 0.055)
				var left := t < 1.2
				_fire("suru", Vector2(-24.0 if left else 664.0, randf_range(area.position.y + 6.0, area.end.y)), Vector2(520.0 if left else -520.0, randf_range(-30, 30)), {"r": 13.0, "dmg": 2.2, "life": 1.6, "frame": randi() % 4, "shot": by})
				play("hav", randf_range(0.8, 1.7), 90, -4.0)
			if t > 3.4:
				_end_finale()


func _end_finale() -> void:
	finale = {}
	at = at.clamp(area.position + Vector2.ONE * 10.0, area.end - Vector2.ONE * 10.0)
	dazed = 0.5


# ---------------------------------------------------------------- kendi kendine olanlar

func _chase(delta: float) -> void:
	chase -= delta
	mode = FLY
	var cat: Dictionary = {}
	for thing in things:
		if thing.n == CAT and thing.get("house", false):
			cat = thing
	if cat.is_empty() or chase <= 0.0:
		chase = 0.0
		if not cat.is_empty():
			cat.gone = true
			if not quiet:
				fx.dust(cat.at, 0.0, 8)
		return
	var way: Vector2 = Vector2(cat.at) - at
	vel = Vector2.from_angle(rotate_toward(vel.angle(), way.angle(), 7.0 * delta)) * maxf(vel.length(), 420.0)


func _step_extras(delta: float) -> void:
	for i in range(_ghosts.size() - 1, -1, -1):
		_ghosts[i].left = float(_ghosts[i].left) - delta
		if float(_ghosts[i].left) <= 0.0:
			_fire("kopya", _ghosts[i].at, _ghosts[i].vel, {"shot": {"hits": 0}, "r": 13.0, "dmg": 1.4 * rule_power(), "left": 1, "life": 1.6, "frame": 1})
			_ghosts.remove_at(i)
	if has_up("tuy") and fluff >= _fluff_cap() and mode == FLY:
		_blast(at, 70.0 + 50.0 * fluff, 3.0, shot, 420.0)
		_earn(at, 6.0 * _rate(), true)
		_say(at, "TÜY PATLADI", Color("d69af0"), 14)
		fluff = 0.0
		play("hapsu", 1.0)
		jolt(5.0, 0.25)
	if has_up("kedi") and not tur.on() and finale.is_empty() and chase <= 0.0:
		_cat_wait -= delta
		if _cat_wait <= 0.0 and mode <= REST and not wild():
			_cat_wait = 9.0 if combo("tazi") else 18.0
			chase = 3.0
			_thing(CAT, Vector2(40.0 if at.x > 320.0 else 600.0, randf_range(100, 280)), {"guest": true, "house": true, "hp": 2.4, "worth": 14.0 if combo("tazi") else 5.0})
			vel = Vector2(200, 0)
			shot = {"hits": 0}
			play("kedi_miyav", 1.1)
			_say(at, "KEDİ!", RetroUI.ACCENT_AMBER, 15)
	if rule("kavga"):
		_rule_wait -= delta
		if _rule_wait <= 0.0:
			_rule_wait = 1.3
			for thing in things:
				if thing.gone or thing.guest or float(thing.r) > 24.0 or float(thing.born) < 0.5:
					continue
				for foe in things:
					if foe.gone or foe.guest or is_same(foe, thing) or thing.at.distance_to(foe.at) > float(thing.r) + float(foe.r) + 10.0:
						continue
					thing.worth = minf(30.0, (float(thing.worth) + float(foe.worth)) * 1.25)
					thing.r = minf(26.0, float(thing.r) + 2.5)
					foe.gone = true
					_say(thing.at, "YUTTU", RetroUI.ACCENT_RED, 9)
					return


func _is(event: String) -> bool:
	return not _event.is_empty() and (_event.id == event or _also == event)


func _step_event(delta: float) -> void:
	_pole_left = maxf(0.0, _pole_left - delta)
	if not avize.is_empty():
		avize.hurt = maxf(0.0, float(avize.hurt) - delta)
		avize.swing = float(avize.swing) + delta * 2.4
		avize.at = Vector2(320.0 + sin(float(avize.swing)) * 54.0, 146.0 + absf(cos(float(avize.swing))) * 10.0)
		if mode >= FLY and at.distance_to(avize.at) < radius() + 26.0 and float(avize.hurt) <= 0.0:
			avize.hp = int(avize.hp) - 1
			avize.hurt = 0.25
			_earn(avize.at, 3.0 * _rate(), true)
			play("cit", 1.2)
			jolt(4.0, 0.2)
			if not quiet:
				fx.burst(avize.at, Color("a8f0ff"), 12, 160.0)
			if int(avize.hp) <= 0:
				var spot: Vector2 = avize.at
				avize = {}
				_blast(spot, 185.0, 2.2, shot, 320.0)
				var limbs := range(tasma.opened())
				limbs.shuffle()
				for i in mini(2, limbs.size()):
					boxes.append({"limb": limbs[i], "at": (spot + Vector2((i * 2 - 1) * 44.0, 22.0)).clamp(area.position + Vector2.ONE * 16.0, area.end - Vector2.ONE * 14.0), "age": 0.0})
				_event_left = minf(_event_left, 1.5)
				shout("AVİZE İNDİ!", Color("a8f0ff"))
				play("patla", 1.2)
				jolt(7.0, 0.35)
	if _event.is_empty():
		_event_next -= delta * event_pace()
		if _event_next <= 0.0 and not wild() and finale.is_empty() and tasma.runs >= 5:
			var pick := fresh(EVENTS.map(func(item: Dictionary) -> String: return item.id).filter(func(what: String) -> bool: return what != _event_last))
			_start_event(EVENTS.filter(func(item: Dictionary) -> bool: return item.id == pick)[0])
		return
	_event_left -= delta
	_event_tick -= delta
	if _event_tick <= 0.0:
		if _is("kargo"):
			_event_tick = 0.42
			if things.size() < MOST_THINGS:
				var box := _thing(CRATE, Vector2(randf_range(40, 600), randf_range(90, 296)), {"guest": true, "z": 170.0, "slam": 1.0})
				box.hp = 1.6
		elif _is("deprem"):
			_event_tick = 2.4
			tilt = Vector2.from_angle([0.0, PI, 0.6, PI - 0.6, -0.6][randi() % 5]) * 330.0
			play("tas", 0.6)
			jolt(4.0, 0.4)
	if _event_left <= 0.0:
		_event = {}
		_also = ""
		avize = {}
		tilt = Vector2.ZERO
		bones.clear()
		_event_next = randf_range(16.0, 23.0) * rush()
		for thing in things:
			if thing.n == CAT and not thing.get("house", false) or thing.n == ROBOT:
				thing.gone = true
				if not quiet:
					fx.dust(thing.at, 0.0, 6)


func _start_event(what: Dictionary) -> void:
	_event = what
	_event_last = what.id
	_event_left = what.time
	_event_tick = 0.0
	avize = {}
	shout(what.name, Color(str(what.tint)))
	play("cakis_uyari")
	match str(what.id):
		"kedi":
			_thing(CAT, Vector2(40.0 if at.x > 320.0 else 600.0, 180), {"guest": true})
			play("kedi_miyav", 1.0)
		"piyano":
			_thing(PIANO, Vector2(320, 120) if at.y > 180.0 else Vector2(320, 260), {"guest": true, "z": 200.0})
		"misafir":
			for i in 10:
				_thing(GUEST, Vector2(400.0 + 26.0 * (i % 4) + 13.0 * (i / 4), 130.0 + 30.0 * (i / 4) + 6.0 * (i % 4)), {"guest": true, "born": -0.05 * i, "z": 60.0})
		"cam":
			for i in 20:
				_thing(VASE, Vector2(70.0 + 55.0 * (i % 10), 104.0 + 156.0 * (i / 10) + randf_range(-10, 10)), {"guest": true, "born": -0.03 * i, "z": 70.0})
		"robot":
			for i in 4:
				_thing(ROBOT, Vector2(120.0 + 130.0 * i, 110.0 if i % 2 == 0 else 280.0), {"guest": true, "born": -0.1 * i})
		"kemik":
			bones.clear()
			for i in 34:
				bones.append(Vector2(randf_range(40, 600), randf_range(84, 300)))
		"avize":
			avize = {"at": Vector2(320, 146), "hp": 3, "hurt": 0.0, "swing": 0.0}


# ---------------------------------------------------------------- coşku (w3_cosku.gd)

const WILD_PAIRS := [["misafir", "kemik"], ["cam", "kargo"], ["robot", "kemik"], ["piyano", "cam"], ["misafir", "kargo"], ["cam", "misafir"]]


var _wild_last := false


func wild_ready() -> bool:
	return not tur.on() and (finale.is_empty() or bool(finale.get("wild", false))) and chase <= 0.0


func wild_start() -> void:
	_wild_last = false
	play("gol_isin", 0.5)


func wild_beat(n: int) -> void:
	var both: Array = WILD_PAIRS[n % WILD_PAIRS.size()]
	_also = ""
	for which: String in both:
		_start_event(EVENTS.filter(func(item: Dictionary) -> bool: return item.id == which)[0])
	_also = both[0]
	for i in 3 + n:
		_fire("kopya", spots[0], Vector2.from_angle(TAU * i / (3 + n) + n) * 380.0, {"shot": {"hits": 0}, "r": 13.0, "dmg": 2.0, "left": 4, "life": 3.6, "frame": 2})
	if n >= 5 and not _wild_last:
		_wild_last = true
		if mode == ORBIT:
			_let_go(false)
		_last(2, spots[0])
	play("hav", 0.7 - 0.05 * n)
	jolt(2.0 + n, 0.3)


func wild_end() -> void:
	_wild_last = false
	_also = ""
	_event = {}
	avize = {}
	_event_next = 20.0
	tilt = Vector2.ZERO
	bones.clear()


func wild_skip() -> void:
	_wild_last = false
	tur.stop()
	finale = {}
	chase = 0.0
	hooks = maxi(1, hooks)
	tasma.runs = maxi(tasma.runs, 20)


func hands() -> PackedVector2Array:
	return PackedVector2Array([pad.aim, at - Vector2(cam, 0)])


# ---------------------------------------------------------------- robot

## Orta karar oyuncu: en dolu yöne çeker, uçarken arada bir direğe dolanır, bir iki tur atıp önü doluyken bırakır.
func bot(delta: float) -> void:
	_bot_wait -= delta
	match mode:
		REST:
			pad.fire = false
			if _bot_wait <= 0.0 and dazed <= 0.0 and finale.is_empty() and chase <= 0.0:
				var best := -1.0
				for i in 16:
					var way := Vector2.from_angle(TAU * i / 16.0 + randf_range(-0.1, 0.1))
					var sum := randf() * 1.5
					for thing in things:
						var gap: Vector2 = thing.at - at
						if gap.dot(way) > 0.0 and absf(gap.cross(way)) < 22.0 and gap.length() < 340.0:
							sum += float(thing.worth)
					for box in boxes:
						var gap: Vector2 = box.at - at
						if gap.dot(way) > 0.0 and absf(gap.cross(way)) < 20.0:
							sum += 6.0
					if tur.ready() and way.x * tur.side > 0.9:
						sum += 25.0
					if sum > best:
						best = sum
						_bot_way = way
				pad.aim = Vector2(320, 190)
				pad.fire = true
				pad.tap = true
				_bot_wait = randf_range(0.3, 0.5)
				if randf() < 0.1 and bone_wait <= 0.0:
					pad.alt = true
		STRETCH:
			pad.fire = true
			pad.aim = pad.aim.move_toward(_from - _bot_way * PULL * 1.05, 420.0 * delta)
			if _bot_wait <= 0.0 and pull.length() > 60.0:
				pad.fire = false
				_bot_wait = randf_range(0.15, 0.4)
		FLY when tur.on():
			# Komşularda: önündeki eşyaya süzül, nefes varken direğe dolan.
			var next: Dictionary = {}
			for thing in things:
				if not thing.gone and (thing.at.x - at.x) * tur.side > 20.0 and (next.is_empty() or absf(thing.at.x - at.x) < absf(next.at.x - at.x)):
					next = thing
			if not next.is_empty():
				pad.aim = Vector2(320, next.at.y)
			pad.fire = breath() > 0.4 and vel.length() < 520.0
			_bot_turns = randi_range(1, 2)
		FLY:
			pad.fire = false
			if _bot_wait <= 0.0:
				_bot_wait = 0.16
				if near_pole() >= 0 and at.distance_to(spots[near_pole()]) < 90.0 and randf() < 0.55:
					pad.fire = true
					pad.tap = true
					_bot_turns = randi_range(1, 5)
				elif vel.length() < 170.0:
					# Yavaşladı: beklemeden yeniden ger.
					pad.fire = false
		ORBIT:
			pad.fire = not tur.on() or int(orbit.turns) < _bot_turns
			if int(orbit.turns) >= _bot_turns:
				for thing in things:
					var gap: Vector2 = thing.at - at
					if gap.dot(vel) > 0.0 and absf(gap.cross(vel.normalized())) < 16.0 and gap.length() < 200.0:
						pad.fire = false
						_bot_wait = 0.3
						break


var _bot_wait := 0.6
var _bot_way := Vector2.RIGHT
var _bot_turns := 2


# ---------------------------------------------------------------- F2

func demo(what: String) -> void:
	wild_skip()
	tasma.xp.fill(Tasma.XP[1])
	mode = REST
	vel = Vector2.ZERO
	at = Vector2(262, 226)
	boxes.clear()
	acts.clear()
	shots.clear()
	match what:
		"duvar":
			tur.crack = 1.0
			tur.due = 1.0
			tur.side = 1
			at = Vector2(330, 214)
			tasma.limbs.assign([1, 3])
		"kulube", "kay":
			game.progress.boards["gulle:direk"] = 2
			for i in 5:
				tasma.huts[i] = {"kind": i, "lv": 3, "fused": what == "kay"}
				if what == "kay":
					note(Tasma.entry_of(i, true))
			tasma.limbs.clear()
		"evrim":
			tasma.xp.fill(Tasma.XP[2])
			for i in 4:
				game.progress.boards["gulle:" + Tasma.NEED[i]] = maxi(1, lv(Tasma.NEED[i]))
			tasma.mature(self)
			tasma.limbs.assign([0, 2])
			boxes.append({"limb": 1, "at": Vector2(400, 230), "age": 0.0})
			boxes.append({"limb": 3, "at": Vector2(240, 140), "age": 0.0})
		_:
			# Son: iki uzuv takılı, öbür kaynaşma bekliyor; direkte ilk tam tur gösteriyi başlatır.
			var kind := int(what.right(1))
			tasma.glue.fill(2)
			tasma.ready.fill(false)
			tasma.ready[5 - kind] = true
			tasma.limbs.assign(Tasma.PAIRS[kind])
	_box_wait = 7.0
	_keep()


## W3_IZ=1 denemesinde: ne oluyor?
func trace() -> String:
	return "kip %d  oda %d  eşya %d  uzuv %s  deneyim %s  atış %d  olay %s" % [mode, rooms, things.size(), tasma.limbs, tasma.xp, tasma.runs, _event.get("id", "-")]


func _draw() -> void:
	art.draw()
