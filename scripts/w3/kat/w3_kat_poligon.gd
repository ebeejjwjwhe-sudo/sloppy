extends W3Kat
## Kat 3: SLOP POLİGONU. Arkadan görünüşlü nişancı. Derinlik z (1 = şövalyenin önü, 7 = salonun dibi), ekran ölçeği 1/z.
## Akış: _spawn() slop yollar -> _shoot() mermileri z boyunca ilerler -> _hurt()/_kill() öder. Kotası dolan dalganın sonunda mini boss gelir.
## Bir mermi ekranda hep nişan noktasına gider; o noktanın altında, sırası gelen (z) ilk şeye çarpar.
## SALON YÜRÜYOR (halı yürür, üç koridor, sonunda HEDEF USTA) w3_poligon_yol.gd'dedir.
## Silahların sistemi (NUMARA, ŞARJÖR, evrim, KOLİ BANDI) w3_poligon_dolap.gd'dedir; tarif ve silah sayıları oradan değişir.

const Dolap := preload("res://scripts/w3/kat/w3_poligon_dolap.gd")
const Yol := preload("res://scripts/w3/kat/w3_poligon_yol.gd")
const RECIPES := Dolap.RECIPES
## F2'den tek tuşla kurulan hazır kılıflar (demo).
const DEMOS: Array[Dictionary] = [
	{"id": "ozel", "name": "ON ÖZEL ATIŞ SIRAYLA"},
	{"id": "evrim_a", "name": "EVRİM: ZIMBA, FAKS, TOST"},
	{"id": "evrim_b", "name": "EVRİM: DELGEÇ, MODEM, YAZICI"},
	{"id": "evrim_c", "name": "EVRİM: KOYUN, DİSKET"},
	{"id": "kay_a", "name": "BANTLI ÜÇ SİLAH"},
	{"id": "kay_b", "name": "BANTLI ÖBÜR ÜÇÜ"},
	{"id": "son", "name": "ÜÇ SON SİLAH"},
	{"id": "yuruyus", "name": "SALON YÜRÜYOR"},
	{"id": "usta", "name": "SALON YÜRÜYOR: HEDEF USTA"},
]

const NAME := "SLOP POLİGONU"
const ICON := ["virus", 0, 0.5, 3]
const HOW: Array[String] = [
	"Salonun dibinden slop geliyor. Vur, paran olsun. Masumu vurma.",
	"[SOL TIK] ateş   [SAĞ TIK] bomba   [SHIFT] takla   [F] silah değiştir",
	"[A/D] kay. Siperde ateş etmezsen korunursun. Mermiyi havada vur: SEKTİ.",
	"Havalı vuruş NUMARADIR. İki numara şarjörü doldurur: ÖZEL ATIŞ.",
]
const COUNT := "Vurulan slop"
const SHOW := {
	"verb": "SLOP VUR, PARA KAZAN", "pay": "Vurduğun her slop para verir. Beyaz bayraklıya ateş etme.",
	"steps": [["fare", "Nişan al"], ["tikla", "Vur"], ["ad", "Kay, vurulma"]],
	"time": 8.0, "warm": 12, "goal": "12 slop vur",
}
const JOBS: Array[Dictionary] = [
	{"id": "kafa", "text": "10 kafa vuruşu yap", "need": 10, "did": "Kafa vuruşu", "how": [["fare", "Kafasına nişan al"], ["tikla", "Vur"]]},
	{"id": "sekti", "text": "6 mermiyi havada vur", "need": 6, "did": "Seken mermi", "how": [["bak", "Sana mermi geliyor"], ["tikla", "MERMİYİ vur, geri seksin"]]},
	{"id": "patla", "text": "Tek bombayla 3 slop indir", "need": 2, "did": "Toplu patlama", "how": [["bak", "Üçü yan yana gelsin"], ["sag", "Bombayı ortalarına at"]]},
	{"id": "rehin", "text": "2 rehine kurtar", "need": 2, "did": "Kurtarılan rehine", "how": [["bak", "Öndeki masum, ona vurma"], ["tikla", "Arkasındaki slop'u vur"]]},
	{"id": "seri", "text": "40 seri yap", "need": 40, "most": true, "did": "En uzun seri", "how": [["tikla", "Ara vermeden vur"], ["bak", "3 saniye vuramazsan sıfırlanır"]]},
	{"id": "boss", "text": "Dalga patronunu devir", "need": 1, "did": "Devrilen patron", "how": [["tikla", "Patrona durmadan ateş et"], ["shift", "Takla at, mermiden kaç"]]},
	{"id": "mesai", "text": "60 saniyede parayı topla", "need": 1, "sec": 60, "did": "Mesai", "how": [["bak", "Önce geliştirme al"], ["bak", "Sonra bildiğin her şeyi kullan"]]},
]
const WILD := {"name": "MÜZE YIKILIYOR", "text": "Canın gitmez, her mermin patlar. Dök içini."}
const PEEK := {"sheet": "koyun_pembe", "frame": 0, "frames": 6, "line": "BİZİ REHİN ALDILAR! Burada silah da var. İmdat değil, davet."}
const BOARD: Array[Dictionary] = [
	{"id": "silah", "name": "SİLAH DOLABI", "text": "Bütün silahların güçlenir, üstüne silah balonu iner. Slop da silahlanır, daha çok öder.", "cost": 9.0, "grow": 1.75, "most": 7, "value": 1.0, "unit": "+", "base": 1.0, "sheet": "disket_el", "frame": 2},
	{"id": "hasar", "name": "SİVRİ UÇ", "text": "Her mermi daha çok acıtır.", "cost": 6.0, "grow": 1.5, "most": 10, "value": 0.25, "unit": "x", "sheet": "disket_bicak", "frame": 0},
	{"id": "hiz", "name": "HIZLI TETİK", "text": "Daha sık ateş edersin. Parmak şikâyetçi.", "cost": 8.0, "grow": 1.55, "most": 8, "value": 0.12, "unit": "x", "sheet": "hizlandirici", "frame": 0},
	{"id": "odul", "name": "ÖDÜL AFİŞİ", "text": "Vurulan slop daha çok yaldız bırakır.", "cost": 10.0, "grow": 1.58, "most": 10, "value": 0.2, "unit": "x", "sheet": "yaldiz", "frame": 0},
	{"id": "seri", "name": "SERİ DEFTERİ", "text": "Seri çarpanının tavanını yükseltir.", "cost": 14.0, "grow": 1.6, "most": 8, "value": 0.2, "unit": "+", "base": 1.6, "sheet": "dosya", "frame": 2},
	{"id": "can", "name": "YEDEK KALP", "text": "Fazladan bir darbe kaldırırsın.", "cost": 15.0, "grow": 1.7, "most": 5, "value": 1.0, "unit": "+", "base": 3.0, "sheet": "disket", "frame": 0},
	{"id": "sekti", "name": "SEKTİRME DERSİ", "text": "Havada vurulan mermi daha çok öder, vurması da kolaylaşır.", "cost": 12.0, "grow": 1.55, "most": 7, "value": 0.6, "unit": "x", "sheet": "hata", "frame": 0},
	{"id": "bomba", "name": "BOMBA SEPETİ", "text": "Sağ tık bombası daha çabuk dolar ve daha geniş patlar.", "cost": 18.0, "grow": 1.6, "most": 7, "value": 0.09, "unit": "-%", "sheet": "saksi", "frame": 0},
	{"id": "koyun", "name": "GERİ DÖNEN KOYUN", "text": "Her altıncı mermi koyundur. Üç slop'a toslar, sonra eve döner.", "bad": "Eve dönünce sana da toslar.", "kind": "u", "need": 75.0, "cost": 40.0, "grow": 1.5, "most": 1, "value": 1.0, "unit": "+", "sheet": "koyun", "frame": 0},
	{"id": "ikiz", "name": "KAVGALI NAMLU", "text": "Namlu ikiye ayrılır. İkincisi kendi hedefini seçer.", "bad": "Arada birbirine girerler, mermi her yere gider.", "kind": "u", "need": 140.0, "cost": 90.0, "grow": 1.5, "most": 1, "value": 1.0, "unit": "+", "sheet": "dosya", "frame": 5},
	{"id": "mancinik", "name": "REHİNE MANCINIĞI", "text": "Kurtardığın masum bomba olur. Sağ tık onu bedavaya fırlatır.", "bad": "Artık yanında savaşmaz, sana biraz kırgındır.", "kind": "u", "need": 230.0, "cost": 150.0, "grow": 1.5, "most": 1, "value": 1.0, "unit": "+", "sheet": "yavru", "frame": 6},
	{"id": "pazar", "name": "MERMİ PAZARI", "text": "Sana değecek mermiyi satın alırsın. Mermi taraf değiştirip döner.", "bad": "Her mermi cepten %2 alır.", "kind": "u", "need": 340.0, "cost": 260.0, "grow": 1.5, "most": 1, "value": 1.0, "unit": "+", "sheet": "cop", "frame": 1},
	{"id": "patlar", "name": "PATLAYAN PARALAR", "text": "Bazı slop'lar yere kocaman para düşürür. Para vurulunca patlar ve öder.", "bad": "Dibinde patlarsa seni de sayar.", "kind": "u", "need": 500.0, "cost": 420.0, "grow": 1.5, "most": 1, "value": 1.0, "unit": "+", "sheet": "yaldiz", "frame": 1},
	{"id": "ters", "name": "TERS POLİGON", "text": "Dakikada bir roller değişir. Slop'lar kaçar ve üç kat öder.", "bad": "O sırada koyunlar sana ateş eder.", "kind": "u", "need": 700.0, "cost": 620.0, "grow": 1.5, "most": 1, "value": 1.0, "unit": "+", "sheet": "koyun_pembe", "frame": 0},
]
const DEX: Array[Dictionary] = [
	{"id": "cikti", "name": "FAZLA ÇIKTI", "text": "Yazıcı bir tane istedi, o kendini kırk tane bastı.", "rare": 0, "sheet": "cikti", "frame": 0},
	{"id": "tebrik", "name": "TEBRİK KUTUSU", "text": "Bir milyonuncu hedefsin. Hepsine öyle diyor.", "rare": 0, "sheet": "tebrik", "frame": 0},
	{"id": "parmak", "name": "ALTI PARMAK", "text": "Tetiğe iki parmak birden sığdırıyor.", "rare": 0, "sheet": "alti_parmak", "frame": 0},
	{"id": "ray", "name": "RAYLI BALIK", "text": "Poligona yanlış servisle gelmiş.", "rare": 1, "sheet": "mp3", "frame": 0},
	{"id": "virus", "name": "37 VİRÜS", "text": "Karşılık veriyor. Otuz yedi kere.", "rare": 1, "sheet": "virus", "frame": 0},
	{"id": "yarasa", "name": "ZİP YARASA", "text": "Açılmadan vurulursa içindekiler de vuruluyor.", "rare": 1, "sheet": "yarasa", "frame": 1},
	{"id": "kalkan", "name": "SAHTE KALKAN", "text": "Her yeri kalkan, kafası hariç. Tasarım hatası.", "rare": 2, "sheet": "antivirus", "frame": 0},
	{"id": "kosucu", "name": "HIZLANDIRICI", "text": "Çok hızlı. Nereye gittiğini o da bilmiyor.", "rare": 2, "sheet": "hizlandirici", "frame": 0},
	{"id": "portre", "name": "KESKİN PORTRE", "text": "Üç yüz yıldır aynı pozda nişan alıyor.", "rare": 2, "sheet": "portre", "frame": 0},
	{"id": "kedi", "name": "YALDIZ KEDİ", "text": "Kaçarken bile fiyatı artıyor.", "rare": 4, "sheet": "altin_kedi", "frame": 0},
	{"id": "asker", "name": "ASKER KOYUN", "text": "Üç gün eğitim aldı. İkisi çay molasıydı.", "rare": 3, "sheet": "koyun", "frame": 0},
	{"id": "seken", "name": "SEKEN MERMİ", "text": "İki mermi havada selamlaştı.", "rare": 1, "sheet": "hata", "frame": 0},
	{"id": "varil", "name": "KIRMIZI VARİL", "text": "Üstünde 'vurma' yazıyor. Yani vur.", "rare": 1, "sheet": "cop", "frame": 0},
	{"id": "rehine", "name": "KURTULAN MASUM", "text": "Teşekkür etti. Faturayı da bıraktı.", "rare": 2, "sheet": "yavru", "frame": 0},
	{"id": "masum", "name": "VURULAN MASUM", "text": "Yalnız yünü gitti. Ama çok kırıldı.", "rare": 1, "sheet": "koyun", "frame": 6},
	{"id": "cifte", "name": "KAVGA GALİBİ", "text": "İki slop girdi, bir buçuk slop çıktı.", "rare": 2, "sheet": "dosya", "frame": 5},
	{"id": "kasa", "name": "UÇAN KASA", "text": "Balonu patladı, içindeki senin oldu.", "rare": 2, "sheet": "paket", "frame": 0},
	{"id": "duello", "name": "DÜELLOCU", "text": "Çok yavaş çekti. Bıyığı ağır geldi.", "rare": 4, "sheet": "taslak", "frame": 0},
	{"id": "usta", "name": "HEDEF USTA", "text": "Hayatı boyunca hedef gösterildi. Sonunda biri tutturdu.", "rare": 3, "sheet": "poligon_atis", "frame": 0},
	{"id": "boss0", "name": "ÇAKMA USTA", "text": "Tablosu bitmeden kendisi bitti.", "rare": 3, "sheet": "basyapit", "frame": 0},
	{"id": "boss1", "name": "KÜBİK İNEK", "text": "Her açıdan aynı süt.", "rare": 3, "sheet": "inek", "frame": 0},
	{"id": "boss2", "name": "BÜYÜK EL", "text": "El sıkışmak istemişti. Yanlış anlaşıldı.", "rare": 4, "sheet": "kapan_el", "frame": 0},
	{"id": "boss3", "name": "ŞİŞMAN YARASA", "text": "Bütün arşivi yemiş, uçmak zor.", "rare": 5, "sheet": "yarasa", "frame": 2},
	{"id": "zimba", "name": "ZIMBA", "text": "Vurduğunu olduğu yere zımbalar, bir an kıpırdayamaz.", "rare": 0, "sheet": "poligon_silah", "frame": 0},
	{"id": "delgec", "name": "DELGEÇ", "text": "Deler geçer, arkadakine de değer.", "rare": 0, "sheet": "poligon_silah", "frame": 1},
	{"id": "yazici", "name": "YAZICI", "text": "Hiç susmaz. Kâğıdı da hiç bitmez.", "rare": 0, "sheet": "poligon_silah", "frame": 2},
	{"id": "disket", "name": "DİSKET FIRTINASI", "text": "İkişer ikişer disket saçar. Yedeğin yedeği.", "rare": 0, "sheet": "poligon_silah", "frame": 3},
	{"id": "faks", "name": "FAKS", "text": "Boşa giden kâğıt geri döner, birine saplanır.", "rare": 0, "sheet": "poligon_silah", "frame": 4},
	{"id": "modem", "name": "MODEM", "text": "Cızırtısı yandaki iki slop'a da atlar.", "rare": 0, "sheet": "poligon_silah", "frame": 5},
	{"id": "tost", "name": "TOST MAKİNESİ", "text": "İki dilim birden atar, dilimler patlar.", "rare": 0, "sheet": "poligon_silah", "frame": 6},
	{"id": "koyun", "name": "KOYUN TOPU", "text": "Koyun atar. Koyun buna alışmış.", "rare": 0, "sheet": "poligon_silah", "frame": 7},
	{"id": "num_kafa", "name": "ÇİFTE KAFA", "text": "İkisi de aynı anda baş ağrısından şikâyetçi oldu.", "rare": 0, "sheet": "poligon_atis", "frame": 0},
	{"id": "num_uzak", "name": "DÜRBÜNSÜZ", "text": "Dürbün çantada kaldı. Çanta da evde.", "rare": 0, "sheet": "poligon_atis", "frame": 0},
	{"id": "num_siper", "name": "CE-E!", "text": "Saklambaç sanıyordu. Kaybetti.", "rare": 0, "sheet": "poligon_atis", "frame": 0},
	{"id": "num_iade", "name": "TEŞEKKÜRLER, İADE", "text": "Fişi yanındaydı, işlem çabuk bitti.", "rare": 0, "sheet": "poligon_atis", "frame": 1},
	{"id": "num_hava", "name": "İNİŞ İZNİ YOK", "text": "Kaptan konuşuyor: inmiyoruz.", "rare": 0, "sheet": "poligon_atis", "frame": 1},
	{"id": "num_kilpayi", "name": "SAÇIMI YALADI", "text": "Bantı yaktı, saçı kurtardı.", "rare": 0, "sheet": "poligon_atis", "frame": 1},
	{"id": "num_cifte", "name": "BİR TAŞLA İKİ", "text": "Taş hâlâ aranıyor.", "rare": 0, "sheet": "poligon_atis", "frame": 2},
	{"id": "num_takla", "name": "TAKLA VE DAN", "text": "Jüri dokuz verdi. Biri uyuyormuş.", "rare": 0, "sheet": "poligon_atis", "frame": 2},
	{"id": "num_el", "name": "EL ÇABUKLUĞU", "text": "Hangi elinde? İkisinde de.", "rare": 0, "sheet": "poligon_atis", "frame": 2},
	{"id": "num_toplu", "name": "GRUP FOTOĞRAFI", "text": "Peynir diyemediler.", "rare": 0, "sheet": "poligon_atis", "frame": 3},
	{"id": "num_varil", "name": "VURMA YAZIYORDU", "text": "Yazıyı okumadı. Zaten okumak istemiyordu.", "rare": 0, "sheet": "poligon_atis", "frame": 3},
	{"id": "num_kavga", "name": "ARABULUCU", "text": "Taraf tutmadı, ikisini de vurdu.", "rare": 0, "sheet": "poligon_atis", "frame": 3},
	{"id": "atis_bilardo", "name": "BİLARDO", "text": "Mermi yedi slop'un kafasını sırayla dolaşır.", "rare": 1, "sheet": "poligon_atis", "frame": 4},
	{"id": "atis_igne", "name": "İĞNE YAĞMURU", "text": "Tavandan iğne iner, salonu baştan başa diker.", "rare": 1, "sheet": "poligon_atis", "frame": 5},
	{"id": "atis_koridor", "name": "KORİDOR TEMİZLİĞİ", "text": "Baktığın yönde yer önden arkaya sırayla patlar.", "rare": 1, "sheet": "poligon_atis", "frame": 6},
	{"id": "atis_pinpon", "name": "PİNPON ZİYAFETİ", "text": "On iki pinpon topu salonda seker durur.", "rare": 1, "sheet": "poligon_atis", "frame": 7},
	{"id": "atis_fisek", "name": "HAVAİ FİŞEK", "text": "Tavana çarpar, oradan slop'ların başına yağar.", "rare": 1, "sheet": "poligon_atis", "frame": 8},
	{"id": "atis_catapat", "name": "ÇATAPAT", "text": "On iki çatapat saçılır, sırayla patlar.", "rare": 1, "sheet": "poligon_atis", "frame": 9},
	{"id": "atis_sansur", "name": "SANSÜR", "text": "Baktığın yükseklikte siyah bir bant geçer. Değdiği kafa sayılır.", "rare": 1, "sheet": "poligon_atis", "frame": 10},
	{"id": "atis_herkese", "name": "HERKESE İADE", "text": "Havadaki bütün mermiler sahibine döner, altı tane de senden.", "rare": 1, "sheet": "poligon_atis", "frame": 11},
	{"id": "atis_mola", "name": "ÇAY MOLASI", "text": "Slop'lar dört saniye ağır çekime girer. Sen girmezsin.", "rare": 1, "sheet": "poligon_atis", "frame": 12},
	{"id": "atis_karpuz", "name": "KARPUZ", "text": "Tavandan karpuz düşer. Çekirdekleri de patlar.", "rare": 1, "sheet": "poligon_atis", "frame": 13},
	{"id": "evrim_zimba", "name": "TEL KRALI", "text": "Tel herkesi deler, sıradakilerin hepsini yere zımbalar.", "rare": 2, "sheet": "poligon_silah", "frame": 8},
	{"id": "evrim_delgec", "name": "MATBAA DELGECİ", "text": "Durmadan deler. Her delişte daha çok acıtır.", "rare": 2, "sheet": "poligon_silah", "frame": 9},
	{"id": "evrim_yazici", "name": "KÂĞIT SELİ", "text": "Tetiği bırakmadıkça hızlanır, sonunda iki katına çıkar.", "rare": 2, "sheet": "poligon_silah", "frame": 10},
	{"id": "evrim_disket", "name": "ALTIN YEDEK", "text": "Sekizde bir disket altındır. Değdiği slop iki kat öder.", "rare": 2, "sheet": "poligon_silah", "frame": 11},
	{"id": "evrim_faks", "name": "ZİNCİRLEME FAKS", "text": "Vurulan slop'tan iki kâğıt daha çıkar, başkasına gider.", "rare": 2, "sheet": "poligon_silah", "frame": 12},
	{"id": "evrim_modem", "name": "FİBER", "text": "Altı slop'a atlar, yoldaki mermileri de çarpar.", "rare": 2, "sheet": "poligon_silah", "frame": 13},
	{"id": "evrim_tost", "name": "YANIK TOST", "text": "Her patlama az sonra aynı yerde bir daha patlar.", "rare": 2, "sheet": "poligon_silah", "frame": 14},
	{"id": "evrim_koyun", "name": "SÜRÜ TOPU", "text": "Koyun ikiye bölünür, iki slop'a daha toslar.", "rare": 2, "sheet": "poligon_silah", "frame": 15},
	{"id": "kay_keskin+seken", "name": "LAZERLİ CETVEL", "text": "Işın vurduğundan kırılır, yanındakilere de değer.", "rare": 3, "sheet": "poligon_silah", "frame": 16},
	{"id": "kay_keskin+sipsak", "name": "DİKİŞ MAKİNESİ", "text": "Slop'ları birbirine diker. Birine vurunca hepsinin canı yanar.", "rare": 3, "sheet": "poligon_silah", "frame": 17},
	{"id": "kay_keskin+patlak", "name": "EVRAK TORPİLİ", "text": "Sıradaki herkesi deler, her birinde patlar, dipte koca patlar.", "rare": 3, "sheet": "poligon_silah", "frame": 18},
	{"id": "kay_seken+sipsak", "name": "TENİS MAKİNESİ", "text": "Top slop'tan slop'a seker. Set, maç, slop.", "rare": 3, "sheet": "poligon_silah", "frame": 19},
	{"id": "kay_seken+patlak", "name": "TUVALET POMPASI", "text": "Yapıştığı yere bütün slop'ları çeker, sonra hepsi birden patlar.", "rare": 3, "sheet": "poligon_silah", "frame": 20},
	{"id": "kay_sipsak+patlak", "name": "MISIR PATLATICI", "text": "Slop'a mısır saplar. Üçüncü mısırda patlar, komşusuna mısır saçar.", "rare": 3, "sheet": "poligon_silah", "frame": 21},
	{"id": "son_ofis", "name": "BÜTÜN OFİS", "text": "Dolapta ne varsa hepsini birden atar. Zımba, koyun, tost, faks.", "rare": 5, "sheet": "poligon_silah", "frame": 22},
	{"id": "son_projektor", "name": "PROJEKSİYON CİHAZI", "text": "Işığı kimin üstündeyse o erir. Kimse sunumun sonunu göremez.", "rare": 5, "sheet": "poligon_silah", "frame": 23},
	{"id": "son_supurge", "name": "ELEKTRİK SÜPÜRGESİ", "text": "Slop'ları hortumla yutar. Beşincide hepsini geri tükürür.", "rare": 5, "sheet": "poligon_silah", "frame": 24},
]
const RULES: Dictionary = {
	"kavga": {"name": "SIRA KAVGASI", "text": "Yan yana gelen slop'lar kavga eder. Galip şişer, ikisinin parasını taşır."},
	"yuvarla": {"name": "SLOP BOVLİNGİ", "text": "Vurulan slop top olup geri yuvarlanır, arkadakileri devirir."},
	"buyume": {"name": "BEKLEYEN ŞİŞER", "text": "Vurmadığın slop büyür, değeri de artar. Yanına varmasını bekleme."},
	"tekrar": {"name": "HAYALET HEDEF", "text": "Vurulan slop az sonra hayalet olup döner, bir daha öder."},
	"bulasma": {"name": "MAVİ SALGIN", "text": "Vurulan slop maviye döner. Yanındakiler de bozulmaya başlar."},
	"miknatis": {"name": "NİŞANA ÇEKİLİR", "text": "Slop'lar ve mermileri nişanının altına doğru kayar."},
	"yercekimsiz": {"name": "HAVADA SEKTİR", "text": "Vurulan slop tavana süzülür. Havadayken vurdukça yine öder."},
}
const COMBOS: Array[Dictionary] = [
	{"id": "kizgin", "a": "hasar", "b": "hiz", "name": "KIZGIN NAMLU", "text": "Üç saniye ateş kesmezsen namlu kızarır, mermi 1,6 kat acıtır."},
	{"id": "tenis", "a": "koyun", "b": "sekti", "name": "KOYUN TENİSİ", "text": "Havada vurduğun mermi sahibine geri döner."},
	{"id": "ikili", "a": "ikiz", "b": "seri", "name": "İKİ KİŞİLİK SERİ", "text": "İkinci namlunun vurdukları seriye iki sayılır."},
	{"id": "bozuk", "a": "patlar", "b": "bomba", "name": "BOZUK PARA BOMBASI", "text": "Bomba yere altı patlayan para saçar."},
	{"id": "minnet", "a": "mancinik", "b": "can", "name": "MİNNET", "text": "Her kurtardığın masum bir kalp getirir."},
	{"id": "toptan", "a": "pazar", "b": "odul", "name": "TOPTAN MERMİ", "text": "Satın aldığın mermi üçe bölünüp döner."},
	{"id": "askeri", "a": "ters", "b": "koyun", "name": "FİRARİ KOYUNLAR", "text": "Ters poligonda koyunların yarısı senin tarafında savaşır."},
	{"id": "gece", "a": "silah", "b": "kuzu:guc", "name": "MAKAS SÜNGÜ", "text": "Dibine gelen ilk slop'u süngü keser, sana değemez. Beş saniyede bilenir."},
]
const BAKI: Dictionary = {
	"istif": {"need": "can", "name": "ÇÖP SİPER", "text": "Vurduklarını sipere yığarsın. Siper kırılmaz, ateş ederken de korur."},
	"hinc": {"need": "hasar", "name": "KİŞİSEL MESELE", "text": "Sana vuran slop işaretlenir. İntikamı dört kat öder, mermin ona iki kat acıtır."},
	"uyku": {"need": "hiz", "name": "UYKUDA NİŞAN", "text": "Ateş etmezsen silah kendi kendine en yakını vurur."},
	"kibir": {"need": "seri", "name": "ALKIŞ", "text": "Serinin her 15'inde slop'lar durup seni alkışlar. O sırada iki kat öderler."},
	"obur": {"need": "odul", "name": "MERMİ ÇEREZİ", "text": "Beş slop'ta bir, sana gelen mermiyi yersin. Doyurur, para eder."},
}

## Bütün ödemelerin ortak katsayısı (denge buradan).
const PAY := 0.12
const HORIZON := 118.0
const EYE := 215.0
const WALL := 1100.0
const ROOF := 560.0
const FAR := 7.0
const PLAYER_SPAN := 250.0
const PLAYER_Y := 336.0
const SHOT_SPEED := 24.0
const COVERS_AT: Array[float] = [-185.0, 185.0]
const COVER_Z := 1.16
## Slop'ların saklandığı kaideler: x, z, yarı en.
const PLINTHS: Array[Vector3] = [Vector3(-430, 3.0, 95), Vector3(430, 3.0, 95), Vector3(-250, 4.6, 100), Vector3(260, 4.6, 100), Vector3(0, 5.6, 110)]
const PLINTH_TALL := 98.0

## mode: yuru, kos, cik (kaide arkası), ray, uc, duvar. shot: ateş aralığı (0 = ateş etmez). heat: ne zaman gelmeye başlar.
const KINDS: Dictionary = {
	"cikti": {"sheet": "cikti", "first": 0, "count": 4, "dead": 4, "tall": 112.0, "hp": 1.6, "value": 0.6, "speed": 0.62, "mode": "yuru", "shot": 0.0, "heat": 0.0, "odds": 10.0},
	"tebrik": {"sheet": "tebrik", "first": 0, "count": 2, "dead": 3, "tall": 118.0, "hp": 1.6, "value": 0.7, "speed": 0.0, "mode": "cik", "shot": 0.0, "heat": 0.0, "odds": 7.0},
	"parmak": {"sheet": "alti_parmak", "first": 0, "count": 6, "dead": 6, "tall": 128.0, "hp": 3.0, "value": 0.9, "speed": 0.7, "mode": "yuru", "shot": 0.0, "heat": 0.5, "odds": 7.0},
	"ray": {"sheet": "mp3", "first": 0, "count": 6, "dead": 6, "tall": 120.0, "hp": 1.0, "value": 1.3, "speed": 330.0, "mode": "ray", "shot": 0.0, "heat": 0.6, "odds": 4.0},
	"virus": {"sheet": "virus", "first": 0, "count": 2, "dead": 3, "tall": 128.0, "hp": 4.5, "value": 1.4, "speed": 0.0, "mode": "cik", "shot": 2.6, "heat": 2.0, "odds": 7.0},
	"yarasa": {"sheet": "yarasa", "first": 1, "count": 5, "dead": 6, "tall": 120.0, "hp": 3.0, "value": 1.2, "speed": 0.5, "mode": "uc", "shot": 0.0, "heat": 1.0, "odds": 5.0},
	"kalkan": {"sheet": "antivirus", "first": 1, "count": 5, "dead": 7, "tall": 150.0, "hp": 7.0, "value": 2.1, "speed": 0.33, "mode": "yuru", "shot": 3.4, "heat": 3.5, "odds": 6.0},
	"kosucu": {"sheet": "hizlandirici", "first": 1, "count": 5, "dead": 7, "tall": 130.0, "hp": 4.0, "value": 1.6, "speed": 1.35, "mode": "kos", "shot": 0.0, "heat": 4.5, "odds": 4.0},
	"portre": {"sheet": "portre", "first": 0, "count": 2, "dead": 6, "tall": 170.0, "hp": 6.0, "value": 2.1, "speed": 0.0, "mode": "duvar", "shot": 2.9, "heat": 5.5, "odds": 4.0},
	"kedi": {"sheet": "altin_kedi", "first": 0, "count": 6, "dead": 6, "tall": 105.0, "hp": 2.0, "value": 6.0, "speed": 520.0, "mode": "ray", "shot": 0.0, "heat": 2.0, "odds": 0.7},
	"asker": {"sheet": "koyun", "first": 0, "count": 6, "dead": 6, "tall": 115.0, "hp": 2.0, "value": 1.3, "speed": 0.4, "mode": "yuru", "shot": 2.4, "heat": 999.0, "odds": 0.0},
	"kasa": {"sheet": "paket", "first": 0, "count": 6, "dead": 6, "tall": 95.0, "hp": 1.2, "value": 1.5, "speed": 170.0, "mode": "ray", "shot": 0.0, "heat": 999.0, "odds": 0.0},
	"duello": {"sheet": "taslak", "first": 0, "count": 1, "dead": 1, "tall": 215.0, "hp": 1.0, "value": 16.0, "speed": 0.0, "mode": "duello", "shot": 0.0, "heat": 999.0, "odds": 0.0},
	"varil": {"sheet": "", "first": 0, "count": 1, "dead": 0, "tall": 112.0, "hp": 1.0, "value": 0.7, "speed": 0.0, "mode": "dur", "shot": 0.0, "heat": 999.0, "odds": 0.0},
}
const TAKERS: Array[Dictionary] = [
	{"sheet": "silgi", "first": 0, "count": 8, "dead": 8}, {"sheet": "kapan_el", "first": 1, "count": 3, "dead": 4},
	{"sheet": "hizlandirici", "first": 0, "count": 1, "dead": 7}, {"sheet": "alti_parmak", "first": 0, "count": 6, "dead": 6},
]
const BOSSES: Array[Dictionary] = [
	{"name": "ÇAKMA USTA", "sheet": "basyapit", "first": 0, "count": 4, "dead": 9, "tall": 330.0},
	{"name": "KÜBİK İNEK", "sheet": "inek", "first": 0, "count": 6, "dead": 6, "tall": 260.0},
	{"name": "BÜYÜK EL", "sheet": "kapan_el", "first": 2, "count": 2, "dead": 4, "tall": 340.0},
	{"name": "ŞİŞMAN YARASA", "sheet": "yarasa", "first": 1, "count": 5, "dead": 6, "tall": 260.0},
]
const EVENTS: Array[Dictionary] = [
	{"id": "kagit", "name": "KÂĞIT SIKIŞTI", "text": "Yazıcı durmuyor. Hepsi buraya geliyor."},
	{"id": "suru", "name": "SÜRÜ GEÇİYOR", "text": "Koyunlara değmezsen sonunda prim var."},
	{"id": "yaldiz", "name": "YALDIZLI SAAT", "text": "Her şey iki kat öder, iki kat acele eder."},
	{"id": "karanlik", "name": "SİGORTA ATTI", "text": "Işık yalnız nişanında. Karanlık primi 1,7 kat."},
	{"id": "varil", "name": "VARİL İNDİRİMİ", "text": "Tavandan varil yağıyor. Vurma. Yani vur."},
	{"id": "tavan", "name": "TABLO TERS ASILDI", "text": "Slop'lar tavandan yürüyor, 1,5 kat ödüyor."},
	{"id": "duello", "name": "DÜELLO", "text": "ÇEK yazınca vur. Erken vuran da, geç kalan da yanar."},
	{"id": "ikizler", "name": "KOPYALA YAPIŞTIR", "text": "Gelen her slop'un bir kopyası da geliyor."},
	{"id": "rehin", "name": "REHİN GÜNÜ", "text": "Herkes bir masum kapmış. Kafaları kolla."},
	{"id": "yonetmen", "name": "YÖNETMEN GELDİ", "text": "Dediğini yap: şarjör dolar, atış BÜYÜK çıkar."},
]
## Uçan kasadan çıkanlar.
const GIFTS: Array[Dictionary] = [
	{"id": "tetik", "name": "ÇİFT TETİK", "text": "Ateş iki kat hızlı."},
	{"id": "dev", "name": "DEV MERMİ", "text": "Her mermi patlar."},
	{"id": "agir", "name": "AĞIR ÇEKİM", "text": "Slop'lar yarım hızda."},
	{"id": "yagmur", "name": "YALDIZ YAĞMURU", "text": "Her vuruş para düşürür."},
]
const GIFT_TIME := 9.0
const THREATS: Array[String] = ["YAKLAŞMA, KOPYALARIM!", "BU KOYUN BENİM!", "ÜÇE KADAR SAYARIM. BİR...", "ÖNCE SÖZLEŞMEYİ OKU!"]
const MOCKS: Array[String] = ["BEN YAPMADIM, SEN YAPTIN!", "HA HA, MASUMDU O!", "YILIN NİŞANCISI!", "KAYDA ALDIM!"]
const THANKS: Array[String] = ["SAĞ OL ABİ!", "ÇOK KORKTUM. AZ.", "YANINDAYIM!", "ZATEN KAÇACAKTIM."]
const EVENT_GAP := 34.0
const EVENT_TIME := 13.0
const REPAIR := 3.6
const ROLL_TIME := 0.42

const C_ROOF := Color("1a1022")
const C_BEAM := Color("38233f")
const C_FLOOR_A := Color("4b2f3c")
const C_FLOOR_B := Color("3e2634")
const C_CARPET := Color("8f2440")
const C_CARPET_EDGE := Color("c98a34")
const C_FOG := Color("4a3558")
const C_STONE := Color("cfc6b4")
const C_STONE_DARK := Color("8d8494")
const C_CAPE := Color("2a2238")
const C_CAPE_LIT := Color("574873")
const C_BODY := Color("2f63c4")
const C_BODY_LIT := Color("5b9bf0")
const C_BODY_DARK := Color("1d3a80")
const C_BAND := Color("d8343c")
const C_METAL := Color("c4cbd8")
const C_BARREL := Color("d0402f")
const C_PAPER := Color("f3efe2")
const C_TOAST := Color("d08a3e")
const C_SPARK := Color("8ff0ff")
const C_GHOST := Color(0.6, 0.95, 1.0, 0.6)
const C_SICK := Color("5a7dff")

class Foe:
	var kind := ""
	var sheet := ""
	var first := 0
	var count := 1
	var dead_frame := 0
	var mode := ""
	var x := 0.0
	var y := 0.0
	var z := 7.0
	var tall := 100.0
	var hp := 1.0
	var full := 1.0
	var value := 1.0
	var speed := 1.0
	var shot := 0.0
	var wait := 0.0
	var goal := 0.0
	var way := 1.0
	var age := 0.0
	var flash := 0.0
	## 0 = tam görünür, 1 = kaidenin ardında.
	var sunk := 0.0
	var fight := 0.0
	var rival: Foe = null
	var ghost := false
	var sick := 0.0
	var roof := false
	var grudge := false
	var boss := -1
	var weak := Vector2.ZERO
	## Rehinecinin tuttuğu masum; boşsa rehineci değil.
	var held := ""
	var up := false
	var gone := false
	var plinth := -1
	var swell := 1.0
	## Silahların bıraktıkları: zımba teli (sn), dikiş ipi (sn), saplanan mısır, altın disket.
	var pin := 0.0
	var thread := 0.0
	var corn := 0
	var gold := false
	## SALON YÜRÜYOR: ne kadar uzandı, eğikliği, hangi derinlikte çıkar, vurulunca verdiği numara ("cins:keskin" = şarjöre doğrudan).
	var out := 0.0
	var tilt := 0.0
	var peek_z := 0.0
	var give := ""
	## Yerdeki kapaktan çıkıyor (sn).
	var hatch := 0.0

## Silah sistemi: w3_poligon_dolap.gd
var dolap := Dolap.new()
var yol := Yol.new()
## Kaidelerin şu anki yeri; halı yürüyünce onlar da kayar.
var stones: Array[Vector3] = PLINTHS.duplicate()
var foes: Array[Foe] = []
## {aim, z, dmg, sheep, second, from, spin, seen} ve dolap.dress()in ekledikleri: {gun, evo, pierce, fade, hops, gold}
var shots: Array[Dictionary] = []
## Düşman mermisi: {x, y, z, vx, vy, vz, owner, mine, wool}
var bullets: Array[Dictionary] = []
## Yuvarlanan slop topları: {x, z, v, sheet, frame, spin, left}
var balls: Array[Dictionary] = []
## Ölenler: {x, y, z, vx, vy, vz, sheet, frame, tall, spin, turn, life, float, hits, value}
var corpses: Array[Dictionary] = []
## Patlayan paralar: {x, z, left, fall}
var coins: Array[Dictionary] = []
## Yanımızda savaşanlar: {sheet, x, left, wait}
var pals: Array[Dictionary] = []
## Geçen sürü: {x, z, v, hop, hurt}
var flock: Array[Dictionary] = []
## {x, y, z, words, life}
var talks: Array[Dictionary] = []
## Hayalet olarak dönecekler: {left, foe bilgisi}
var returning: Array[Dictionary] = []
var bombs: Array[Dictionary] = []

var px := 0.0
var cam := 0.0
var lean := 0.0
var hearts := 3
var safe := 0.0
var roll := 0.0
var roll_way := 1.0
var roll_wait := 0.0
var bomb_wait := 0.0
var fire_wait := 0.0
var kick := 0.0
var heat_up := 0.0
var idle := 0.0
var down := 0.0
var chain := 0.0
var chain_left := 0.0
var wave := 1
var wave_kills := 0
var wave_rest := 1.0
var boss_on := false
var spawn_wait := 0.0
var event := -1
var event_left := 0.0
var event_wait := 24.0
var event_last := -1
var dir_trick := ""
var event_tick := 0.0
var flock_clean := true
var shot_count := 0
var quarrel := 0.0
var quarrel_wait := 7.0
var cover_hp: Array[float] = [4.0, 4.0]
var cover_wait: Array[float] = [0.0, 0.0]
var junk := 0
var clap := 0.0
var clap_mark := 0
var bites := 0
var bite_kills := 0
var ammo: Array[String] = []
var backwards := 0.0
var backwards_wait := 30.0
var bayonet := 0.0
var brawl_wait := 0.0
var taker_wait := 16.0
var barrel_wait := 9.0
var gift := -1
var gift_left := 0.0
var crate_wait := 14.0
## Düello: işarete kalan süre; eksi ise işaret verildi.
var draw_in := 0.0
var duel_on := false
var duel_age := 0.0
var muzzle := Vector2(340, 300)
var _bot_jitter := Vector2.ZERO
var _bot_wait := 0.0
var _bot_way := 1.0


# ---------------------------------------------------------------- coşku (w3_cosku.gd)

const WILD_EVENTS: Array[String] = ["kagit", "varil", "tavan", "suru", "ikizler", "kagit"]


func wild_ready() -> bool:
	return down <= 0.0 and not duel_on and not dolap.busy() and not yol.active


func wild_start() -> void:
	hearts = _most_hearts()


func wild_step(_delta: float) -> void:
	if gift < 0:
		gift = 1
	gift_left = maxf(gift_left, 0.5)


func wild_beat(n: int) -> void:
	_start_event(range(EVENTS.size()).filter(func(i: int) -> bool: return EVENTS[i].id == WILD_EVENTS[n % WILD_EVENTS.size()])[0])
	var last := n == WILD_EVENTS.size() - 1
	for i in 14 if last else 4:
		if foes.size() < 34:
			var foe := _spawn(_pick_kind())
			foe.z = minf(foe.z, randf_range(3.0, 6.0))
	for i in 4 if last else 1:
		_spawn("varil")


func wild_end() -> void:
	gift = -1
	event_wait = EVENT_GAP


func wild_skip() -> void:
	dolap.put_off()
	yol.stop()


## F2'nin hazır kılıfları: "bant" (koli bandı balonda), "balon" (üç silah), "numara" (şarjör boş, ipucu açık), "ozel" (on özel atış sırayla), evrimler, bantlılar, sonlar.
func demo(what: String) -> void:
	wild_skip()
	if duel_on:
		_end_duel(false)
	down = 0.0
	hearts = _most_hearts()
	event = -1
	var ready_belt: Dictionary = {
		"bant": [["zimba", 2], ["tost", 2], []],
		"balon": [["zimba", 1], [], []],
		"numara": [["zimba", 2], ["yazici", 2], ["modem", 2]],
		"ozel": [["zimba", 2], ["yazici", 2], ["modem", 2]],
		"evrim_a": [["zimba", 3, true], ["faks", 3, true], ["tost", 3, true]],
		"evrim_b": [["delgec", 3, true], ["modem", 3, true], ["yazici", 3, true]],
		"evrim_c": [["koyun", 3, true], ["disket", 3, true], []],
		"kay_a": [["keskin+patlak", 2], ["seken+sipsak", 2], ["seken+patlak", 2]],
		"kay_b": [["keskin+seken", 2], ["keskin+sipsak", 2], ["sipsak+patlak", 2]],
		"son": [["projektor", 2], ["supurge", 2], ["ofis", 2]],
		"yuruyus": [["zimba", 2], ["tost", 2], ["modem", 2]],
		"usta": [["zimba", 2], ["tost", 2], ["modem", 2]],
	}
	for i in Dolap.SLOTS:
		var row: Array = ready_belt[what][i]
		dolap.belt[i] = Dolap.make(row[0], row[1], row.size() > 2) if not row.is_empty() else {}
		if not row.is_empty():
			note(("evrim_" if row.size() > 2 else "kay_" if Dolap.MIXES.has(row[0]) else "son_" if Dolap.LASTS.has(row[0]) else "") + str(row[0]), _feet())
	dolap.held = 0
	dolap.boxes = 0
	dolap.mag.clear()
	dolap.tour.clear()
	dolap._started = true
	if what == "ozel":
		dolap.tour.assign(Dolap.SPECIALS.keys())
	dolap.pack()
	for i in 8:
		var foe := _spawn(_pick_kind())
		foe.z = minf(foe.z, randf_range(3.0, 6.0))
	if what in ["yuruyus", "usta"]:
		yol.start(0.0 if what == "yuruyus" else 46.0)
	if what in ["bant", "balon"]:
		dolap.boxes = 1
		dolap.open()


## W3_IZ=1 denemesinde: kılıfta ne var?
func trace() -> String:
	return "dalga %d  numara %d  özel %d  %s" % [wave, dolap.tricks, dolap.specials, " ".join(PackedStringArray(dolap.belt.map(func(one: Dictionary) -> String: return "-" if one.is_empty() else "%s%s%d" % [one.kind, "!" if one.evo else "", one.lv])))]


func begin() -> void:
	dolap.k = self
	yol.k = self
	yol.wait = Yol.FIRST_WAIT * rush()
	dolap.unpack()
	wave = 1 + lv("silah")
	hearts = _most_hearts()
	event_wait *= rush()
	spawn_wait = 0.2
	for i in 4:
		_spawn("cikti").z = 4.2 + i * 0.7


# ---------------------------------------------------------------- izdüşüm

func _at(x: float, y: float, z: float) -> Vector2:
	return Vector2(320.0 + (x - cam) / z, HORIZON + (EYE - y) / z)


func _feet() -> Vector2:
	return Vector2(320.0 + px - cam, PLAYER_Y)


func _foe_rect(foe: Foe) -> Rect2:
	var cell := _cell(foe.sheet)
	var high := foe.tall * foe.swell / foe.z
	var wide := high * cell.x / cell.y * 0.84
	var low := _at(foe.x, foe.y, foe.z)
	if foe.roof:
		return Rect2(low.x - wide * 0.5, low.y, wide, high)
	return Rect2(low.x - wide * 0.5, low.y - high * (1.0 - foe.sunk), wide, high * (1.0 - foe.sunk))


func _cell(sheet: String) -> Vector2:
	if sheet.is_empty():
		return Vector2(80, 100)
	return W3Art.cell(sheet, 0).size


func _middle(foe: Foe) -> Vector2:
	return _foe_rect(foe).get_center()


func _fog(z: float) -> Color:
	return Color.WHITE.lerp(yol.fog(), clampf((z - 1.6) / 8.5, 0.0, 0.6))


# ---------------------------------------------------------------- güçler

func _most_hearts() -> int:
	return 3 + lv("can")


func _gun() -> Dictionary:
	return Dolap.info(dolap.tool().kind)


func _heat() -> float:
	return float(wave - 1) + 0.5 * lv("silah")


func _chain_mult() -> float:
	return 1.0 + minf(chain * 0.04, 0.6 + up("seri"))


## Tek merminin vuruşu.
func _damage() -> float:
	return _might() * float(_gun().dmg)


## Silahın merminden bağımsız gücü: bomba, varil, özel atış ve yan işler bunu kullanır.
func _might() -> float:
	var hit := dolap.power() * dolap.skill(dolap.tool()) * (1.0 + up("hasar")) * strength()
	if combo("kizgin") and heat_up >= 3.0:
		hit *= 1.6
	return hit


func _worth(base: float) -> float:
	var worth := base * PAY * (1.0 + 0.05 * (wave - 1)) * (1.0 + up("odul")) * _chain_mult()
	match _event_id():
		"yaldiz":
			worth *= 2.0
		"karanlik":
			worth *= 1.7
		"tavan":
			worth *= 1.5
	if backwards > 0.0:
		worth *= 3.0
	if clap > 0.0:
		worth *= 2.0
	return worth


func _gift_id() -> String:
	return GIFTS[gift].id if gift >= 0 else ""


func _event_id() -> String:
	return EVENTS[event].id if event >= 0 else ""


func _say(x: float, y: float, z: float, words: String, life := 1.8) -> void:
	if quiet:
		return
	if talks.size() > 3:
		talks.pop_front()
	talks.append({"x": x, "y": y, "z": z, "words": words, "life": life})


# ---------------------------------------------------------------- adım

func paused() -> bool:
	return dolap.busy()


func finish() -> void:
	dolap.pack()


func step(delta: float) -> void:
	if not quiet:
		position = shift()
	if clock < 0.2:
		wave = maxi(wave, 1 + lv("silah"))
	# Silah balonu ya da bantlama gösterisi: salon durur.
	if dolap.busy():
		dolap.step_busy(delta)
		return
	dolap.step(delta)
	if dolap.busy():
		return
	var calm := delta * (0.3 if dolap.slow > 0.0 else 1.0)
	_step_player(delta)
	_step_purse(delta)
	yol.step(calm)
	if not yol.active:
		_step_event(delta)
		_step_spawn(delta)
	elif gift >= 0:
		gift_left -= delta
		if gift_left <= 0.0:
			gift = -1
	_step_foes(calm)
	dolap.direct = true
	_step_shots(delta)
	dolap.direct = false
	_step_bullets(calm)
	_step_extras(delta)
	_sweep()


func _step_player(delta: float) -> void:
	safe = maxf(0.0, safe - delta)
	roll = maxf(0.0, roll - delta)
	roll_wait = maxf(0.0, roll_wait - delta)
	bomb_wait = maxf(0.0, bomb_wait - delta)
	fire_wait -= delta
	kick = maxf(0.0, kick - delta * 7.0)
	bayonet = maxf(0.0, bayonet - delta)
	if clap > 0.0:
		clap -= delta
	chain_left -= delta
	if chain_left <= 0.0 and chain > 0.0:
		chain = maxf(0.0, chain - delta * 14.0)
	clap_mark = mini(clap_mark, int(chain / 15.0))
	for i in 2:
		if cover_hp[i] <= 0.0:
			cover_wait[i] -= delta
			if cover_wait[i] <= 0.0:
				cover_hp[i] = 4.0
	if down > 0.0:
		down -= delta * swift()
		if pad.tap:
			down -= 0.22
			play("tirnak", 1.2)
			fx.burst(_feet() + Vector2(0, -20), C_SPARK, 5)
		if down <= 0.0:
			hearts = _most_hearts()
			safe = 2.0
			play("al")
			fx.ring(_feet() + Vector2(0, -25), RetroUI.ACCENT_GREEN, 60.0, 0.4)
		return
	var way := pad.move.x
	if pad.dash and roll_wait <= 0.0:
		roll = ROLL_TIME
		roll_wait = 1.1
		roll_way = signf(way) if absf(way) > 0.1 else (1.0 if pad.aim.x > _feet().x else -1.0)
		play("atil")
		fx.dust(_feet(), -roll_way, 6)
	var speed := 215.0 * swift()
	if roll > 0.0:
		px += roll_way * 470.0 * delta
	else:
		px += way * speed * delta
	px = clampf(px, -PLAYER_SPAN, PLAYER_SPAN)
	lean = lerpf(lean, way * 0.12, 1.0 - exp(-12.0 * delta))
	cam = lerpf(cam, px * 0.55, 1.0 - exp(-7.0 * delta))
	muzzle = _gun_root() + _gun_way() * 26.0
	if pad.alt:
		_throw_bomb()
	# Kavgalı namlu.
	if has_up("ikiz"):
		if quarrel > 0.0:
			quarrel -= delta
		else:
			quarrel_wait -= delta
			if quarrel_wait <= 0.0:
				quarrel_wait = randf_range(9.0, 13.0)
				quarrel = 1.6
				_say(px + 40.0, 130.0, 1.0, "BU BENİM HEDEFİMDİ!", 1.4)
	var firing := pad.fire and roll <= 0.0
	if firing:
		idle = 0.0
		heat_up += delta
	else:
		idle += delta
		heat_up = maxf(0.0, heat_up - delta * 2.0)
	if firing and fire_wait <= 0.0:
		_fire(pad.aim)
	elif baki("uyku") and not duel_on and idle > 0.6 and fire_wait <= 0.0:
		var target := _nearest_foe(pad.aim, 9999.0)
		if target != null:
			_fire(_middle(target))
			fire_wait *= 1.4


func _gun_root() -> Vector2:
	return _feet() + Vector2(23, -22 if _ducked() else -33)


func _gun_way() -> Vector2:
	return (pad.aim - _gun_root()).normalized()


## Siperin arkasında ve ateş etmiyor (ya da çömelik).
func _cover_near() -> int:
	if yol.active:
		return -1
	for i in 2:
		if cover_hp[i] > 0.0 and absf(px - COVERS_AT[i]) < 62.0:
			return i
	return -1


func _ducked() -> bool:
	return down <= 0.0 and roll <= 0.0 and _cover_near() >= 0 and (not pad.fire or pad.move.y > 0.5)


func _fire(at: Vector2) -> void:
	if duel_on and draw_in > 0.0:
		if duel_age > 1.1:
			# Erken çeken yanar.
			fx.word(_feet() + Vector2(0, -80), "ERKEN!", RetroUI.ACCENT_RED, 14)
			_end_duel(false)
			_struck(null)
		return
	if dolap.loaded() and not duel_on:
		fire_wait = 0.4
		dolap.release(at)
		return
	var gun := _gun()
	fire_wait = 1.0 / (float(gun.rate) * (1.0 + up("hiz")) * lerpf(1.0, swift(), 0.5) * dolap.pace())
	if _gift_id() == "tetik":
		fire_wait *= 0.5
	kick = 1.0
	shot_count += 1
	play(gun.cue, randf_range(0.92, 1.1), 55 if not Dolap.LASTS.has(dolap.tool().kind) else 420)
	var hit := _damage()
	var wild := quarrel > 0.0
	for i in (0 if dolap.beam(at, hit) else int(gun.get("pellets", 1))):
		var off := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * float(gun.get("spread", 0.0)) * (1.0 if i > 0 else 0.35)
		if wild:
			off = Vector2(randf_range(-110, 110), randf_range(-60, 60))
		_add_shot(at + off, hit, false)
	if has_up("ikiz"):
		var other := _nearest_foe(at, 9999.0, true)
		if wild:
			_add_shot(at + Vector2(randf_range(-120, 120), randf_range(-60, 60)), hit, true)
			_add_shot(at + Vector2(randf_range(-120, 120), randf_range(-60, 60)), hit, true)
		elif other != null and shot_count % 2 == 0:
			_add_shot(_middle(other), hit * 0.8, true)
	if has_up("koyun") and shot_count % 6 == 0:
		var sheep := {"aim": at, "z": 1.0, "dmg": _might() * 2.4, "sheep": true, "second": false, "from": muzzle, "spin": randf() * TAU, "seen": []}
		dolap.dress(sheep, "koyun", false)
		sheep.hops = 3
		shots.append(sheep)
		play("me", randf_range(1.0, 1.3))
	fx.burst(muzzle, RetroUI.ACCENT_AMBER, 2, 70.0)


func _add_shot(at: Vector2, hit: float, second: bool) -> void:
	if shots.size() > 60:
		return
	if rule("miknatis"):
		var pull := _nearest_foe(at, 46.0 * rule_power())
		if pull != null:
			var area := _foe_rect(pull)
			if not area.has_point(at):
				at = at.lerp(area.position + area.size * Vector2(0.5, 0.28), 0.85)
	var shot := {"aim": at, "z": 1.0, "dmg": hit, "sheep": false, "second": second, "from": muzzle + (Vector2(-9, 0) if second else Vector2.ZERO), "spin": randf() * TAU, "seen": []}
	dolap.dress(shot, dolap.pick_kind(), bool(dolap.tool().evo) or dolap.tool().kind == "ofis")
	shots.append(shot)


func _throw_bomb() -> void:
	if not ammo.is_empty():
		bombs.append({"aim": pad.aim, "t": 0.0, "from": muzzle, "sheet": ammo.pop_back(), "big": true})
		play("me", 0.8)
		return
	if bomb_wait > 0.0 or bombs.size() > 4 or duel_on:
		return
	bomb_wait = _bomb_time()
	bombs.append({"aim": pad.aim, "t": 0.0, "from": muzzle, "sheet": "saksi", "big": false})
	play("birak")


func _bomb_time() -> float:
	return (5.0 if asks("patla") else 11.0) * (1.0 - up("bomba"))


## Ekrandaki noktanın yerdeki derinliği; ufkun üstündeyse nişanın altındaki slop'un derinliği.
func _depth_under(at: Vector2) -> float:
	var foe := _nearest_foe(at, 60.0)
	if foe != null:
		return foe.z
	if at.y > HORIZON + EYE / FAR:
		return clampf(EYE / (at.y - HORIZON), 1.6, FAR)
	return 4.5


func _nearest_foe(at: Vector2, most: float, skip_first := false) -> Foe:
	var best: Foe = null
	var second: Foe = null
	var far := most
	for foe in foes:
		if foe.gone or foe.sunk > 0.6 or foe.kind == "varil" or not foe.held.is_empty():
			continue
		var gap := _middle(foe).distance_to(at)
		if gap < far:
			far = gap
			second = best
			best = foe
	return second if skip_first and second != null else best


# ---------------------------------------------------------------- dalga, olay, geliş

func _step_event(delta: float) -> void:
	if gift >= 0:
		gift_left -= delta
		if gift_left <= 0.0:
			gift = -1
	if duel_on:
		_step_duel(delta)
		return
	if event >= 0:
		event_left -= delta
		event_tick -= delta
		var kind := _event_id()
		if event_tick <= 0.0:
			match kind:
				"kagit":
					event_tick = 0.42
					_spawn("cikti").speed *= 1.35
				"varil":
					event_tick = 1.1
					_spawn("varil").y = 480.0
				"suru":
					event_tick = 0.55
					if event_left > 3.0:
						var way := 1.0 if event_last % 2 == 0 else -1.0
						flock.append({"x": -way * 900.0, "z": randf_range(2.2, 3.4), "v": way * randf_range(230, 300), "hop": randf() * TAU, "hurt": 0.0})
				"yonetmen":
					event_tick = 0.5
					# İstenen uçan slop kaçtıysa yerine yapılabilir bir numara gelir.
					if dir_trick == "hava" and not _flying():
						dir_trick = wish()
				_:
					event_tick = 1.0
		if event_left <= 0.0:
			if kind == "suru" and flock_clean:
				pay(Vector2(320, 150), _worth(7.0), true)
				shout("SÜRÜ SAĞ SALİM GEÇTİ", RetroUI.ACCENT_GREEN)
			event = -1
			dir_trick = ""
			event_wait = EVENT_GAP * randf_range(0.8, 1.2) * rush()
	else:
		event_wait -= delta * event_pace()
		if event_wait <= 0.0 and down <= 0.0 and backwards <= 0.0:
			_start_event()
	if has_up("ters"):
		if backwards > 0.0:
			backwards -= delta
		elif event < 0:
			backwards_wait -= delta * event_pace()
			if backwards_wait <= 0.0:
				backwards = 12.0
				backwards_wait = 48.0
				shout("TERS POLİGON", C_SICK)
				play("ileri", 0.7)
				for i in 3:
					_spawn("asker")


func _start_event(wanted := -1) -> void:
	var pick := wanted
	if wanted < 0:
		var ids := EVENTS.map(func(item: Dictionary) -> String: return item.id)
		var which := fresh(ids.filter(func(what: String) -> bool: return ids.find(what) != event_last and (what != "karanlik" or _heat() >= 1.0) and (what not in ["duello", "yonetmen"] or not boss_on)))
		pick = ids.find(which)
	event = pick
	event_last = pick
	event_left = EVENT_TIME
	event_tick = 0.0
	shout(EVENTS[pick].name)
	play("duduk")
	match _event_id():
		"duello":
			_start_duel()
		"suru":
			flock_clean = true
		"rehin":
			for i in 3:
				_spawn_taker()
		"yonetmen":
			event_left = 14.0
			dir_trick = wish()


func _flying() -> bool:
	return foes.any(func(foe: Foe) -> bool: return not foe.gone and (foe.mode == "uc" or foe.mode == "ray" and foe.y > 15.0))


## Yönetmenin isteği: eldeki silahla şu an yapılabilen, son yapılandan başka bir numara.
func wish() -> String:
	var pool: Array = ["uzak", "kafa", "siper", "takla"] + (["hava"] if _flying() else [])
	return pool.filter(func(what: String) -> bool: return what != dolap.last_trick).pick_random()


func _step_spawn(delta: float) -> void:
	if down > 0.0:
		return
	if wave_rest > 0.0:
		wave_rest -= delta
		return
	if not boss_on and wave_kills >= _quota():
		if asks("boss") or not game.vardiya.chain:
			_spawn_boss()
			return
		# Zincirde patron, iş onu isteyince gelir: dalga onsuz geçer, kalabalık büyür.
		wave += 1
		wave_kills = 0
	if duel_on:
		return
	crate_wait -= delta * push("kasa", 6.0)
	if crate_wait <= 0.0:
		crate_wait = randf_range(24.0, 34.0)
		var crate := _spawn("kasa")
		crate.y = 190.0
		crate.z = randf_range(2.4, 3.2)
	taker_wait -= delta * push("rehin", 3.0)
	if taker_wait <= 0.0:
		taker_wait = randf_range(20.0, 30.0)
		_spawn_taker()
	barrel_wait -= delta * push("patla", 3.0)
	if barrel_wait <= 0.0:
		barrel_wait = randf_range(9.0, 15.0)
		_spawn("varil")
	spawn_wait -= delta
	var crowd := 0
	for foe in foes:
		if foe.kind != "varil":
			crowd += 1
	var most := mini(20, int(9.0 + 0.7 * _heat()))
	if boss_on:
		most = 4
	if spawn_wait > 0.0 or crowd >= most:
		return
	spawn_wait = maxf(0.42, 1.0 - 0.05 * _heat())
	# Slop'lar manga manga gelir. Mermi vurma işinde yarısı ateş eden türdendir.
	var kind := "virus" if asks("sekti") and randf() < 0.55 else _pick_kind()
	var pack := 1 if _event_id() != "ikizler" else 2
	if kind in ["cikti", "parmak", "yarasa", "ray"]:
		pack *= randi_range(2, 4 + mini(3, int(_heat() * 0.4)))
	var lead: Foe = null
	for i in pack:
		var foe := _spawn(kind)
		if lead == null:
			lead = foe
		elif kind == "ray":
			foe.way = lead.way
			foe.y = lead.y
			foe.z = lead.z
			foe.x = lead.x - lead.way * 210.0 * i
		else:
			foe.x = lead.x + (i % 3 - 1) * 175.0
			foe.z = minf(FAR, lead.z + 0.45 * int(i / 3.0) + randf() * 0.3)
			foe.goal = clampf(lead.goal + (i % 3 - 1) * 130.0, -420.0, 420.0)
	# Bir kısmı halıdaki kapaklardan çıkar: salonun ortası boş kalmasın.
	if lead.mode in ["yuru", "kos"] and not lead.roof and randf() < 0.45:
		for i in pack:
			var foe := foes[foes.size() - 1 - i]
			foe.hatch = 0.6 + 0.12 * i
			foe.sunk = 1.0
			foe.y = 0.0
			foe.z = randf_range(3.1, 4.9)
			foe.x = randf_range(-1.0, 1.0) * (90.0 + 60.0 * foe.z)


func asked(name_id: String) -> void:
	match name_id:
		"seri":
			chain = 0.0
		"rehin":
			taker_wait = minf(taker_wait, 3.0)
		"patla":
			barrel_wait = 0.0
			bomb_wait = 0.0


func _quota() -> int:
	return 6 if asks("boss") else mini(56, 20 + wave * 3)


## Dalga ilerledikçe dayanıklılık.
func _hard() -> float:
	return pow(1.17, wave - 1)


func _pick_kind() -> String:
	var warm := _heat()
	var sum := 0.0
	for key: String in KINDS:
		if KINDS[key].heat <= warm:
			sum += _odds(key)
	var roll_at := randf() * sum
	for key: String in KINDS:
		if KINDS[key].heat <= warm:
			roll_at -= _odds(key)
			if roll_at <= 0.0:
				return key
	return "cikti"


func _odds(key: String) -> float:
	var odds: float = KINDS[key].odds
	if key == "kedi":
		return odds * luck()
	return odds / (1.0 + 0.16 * _heat()) if key in ["cikti", "tebrik"] else odds


func _spawn(kind: String) -> Foe:
	var data: Dictionary = KINDS[kind]
	var foe := Foe.new()
	foe.kind = kind
	foe.sheet = data.sheet
	foe.first = data.first
	foe.count = data.count
	foe.dead_frame = data.dead
	foe.mode = data.mode
	foe.tall = data.tall * 1.18
	foe.speed = data.speed * (1.25 if data.mode in ["yuru", "kos", "uc"] else 1.0)
	foe.shot = data.shot
	foe.value = data.value
	foe.full = data.hp * 1.8 * _hard()
	foe.hp = foe.full
	foe.wait = randf_range(1.0, 2.0)
	foe.age = randf() * 5.0
	foe.z = FAR
	foe.x = randf_range(-420, 420)
	foe.goal = randf_range(-300, 300)
	foe.way = 1.0 if randf() < 0.5 else -1.0
	match foe.mode:
		"cik":
			foe.plinth = randi() % PLINTHS.size()
			var spot := PLINTHS[foe.plinth]
			foe.x = spot.x + randf_range(-30, 30)
			foe.z = spot.y + 0.06
			foe.sunk = 1.0
			foe.wait = randf_range(0.2, 0.8)
		"ray":
			foe.z = randf_range(2.5, 4.8)
			foe.x = -foe.way * (WALL - 40.0)
			foe.y = randf_range(20, 170) if kind == "ray" else 0.0
		"uc":
			foe.y = randf_range(170, 300)
		"duvar":
			foe.z = randf_range(3.0, 5.0)
			foe.x = foe.way * (WALL - 130.0) * clampf(foe.z / 4.4, 0.6, 1.0)
			foe.y = 170.0
			foe.sunk = 1.0
		"dur":
			foe.z = randf_range(2.6, 5.2)
			foe.x = randf_range(-170, 170) * foe.z * 0.6
	# Bir kısmı yan duvardaki tablodan iner.
	if foe.mode in ["yuru", "kos"] and randf() < 0.35:
		foe.x = foe.way * WALL * 0.86
		foe.z = randf_range(2.5, 4.8)
		foe.y = 150.0
	if _event_id() == "tavan" and foe.mode in ["yuru", "kos"]:
		foe.roof = true
		foe.y = ROOF
	foes.append(foe)
	return foe


func _spawn_taker() -> void:
	var look: Dictionary = TAKERS[randi() % TAKERS.size()]
	var foe := Foe.new()
	foe.kind = "rehineci"
	foe.sheet = look.sheet
	foe.first = look.first
	foe.count = look.count
	foe.dead_frame = look.dead
	foe.mode = "rehine"
	foe.tall = 235.0
	foe.full = 4.0 * _hard()
	foe.hp = foe.full
	foe.value = 4.5
	foe.held = "koyun" if randf() < 0.55 else "yavru"
	foe.z = randf_range(2.3, 3.5)
	foe.way = 1.0 if randf() < 0.5 else -1.0
	foe.x = randf_range(70, 430) * foe.way
	foe.goal = foe.x
	foe.sunk = 0.58
	foe.wait = 1.4
	foes.append(foe)
	_say(foe.x, 230.0, foe.z, THREATS.pick_random(), 2.4)


func _spawn_boss() -> void:
	boss_on = true
	var pick := (wave - 1) % BOSSES.size()
	var look := BOSSES[pick]
	var foe := Foe.new()
	foe.kind = "boss"
	foe.boss = pick
	foe.sheet = look.sheet
	foe.first = look.first
	foe.count = look.count
	foe.dead_frame = look.dead
	foe.tall = look.tall
	foe.mode = "boss"
	foe.full = 34.0 * _hard()
	foe.hp = foe.full
	foe.value = 8.0
	foe.z = FAR
	foe.shot = 2.6
	foe.wait = 2.0
	foe.y = 90.0 if pick == 3 else 0.0
	foes.append(foe)
	shout(look.name, RetroUI.ACCENT_RED)
	play("ofke")


# ---------------------------------------------------------------- slop'lar

func _step_foes(delta: float) -> void:
	var rush := 1.5 if _event_id() == "yaldiz" else 1.0
	if _gift_id() == "agir":
		rush *= 0.5
	var frozen := clap > 0.0
	var aim_x := pad.aim.x
	for foe in foes:
		foe.age += delta
		foe.flash = maxf(0.0, foe.flash - delta * 6.0)
		if foe.gone:
			continue
		if foe.sick > 0.0:
			foe.sick -= delta
			_hurt(foe, _might() * 0.55 * delta * rule_power(), false, false, true)
			if foe.gone:
				continue
		foe.thread = maxf(0.0, foe.thread - delta)
		if rule("buyume") and foe.kind != "varil" and foe.swell < 2.2:
			foe.swell += 0.055 * delta * rule_power()
		if rule("miknatis") and foe.boss < 0 and foe.mode != "duvar" and foe.mode != "cik" and not yol.active:
			var want := (aim_x - 320.0) * foe.z + cam
			foe.x = move_toward(foe.x, want, 95.0 * delta * rule_power())
			if foe.held.is_empty():
				foe.goal = clampf(foe.x, -420.0, 420.0)
		if foe.fight > 0.0:
			_step_fight(foe, delta)
			continue
		if foe.pin > 0.0:
			foe.pin -= delta
			continue
		if frozen:
			continue
		if foe.hatch > 0.0:
			foe.hatch -= delta
			foe.sunk = clampf(foe.hatch / 0.35, 0.0, 1.0)
			continue
		if rule("yercekimsiz") and foe.mode in ["yuru", "kos"] and not foe.roof:
			foe.y = 42.0 + sin(foe.age * 1.7) * 34.0
		var flee := backwards > 0.0 and foe.kind != "asker"
		match foe.mode:
			"yuru", "kos":
				var step_z := foe.speed * delta * rush
				if flee:
					foe.z += step_z * 1.2
					if foe.z > FAR + 0.2:
						foe.gone = true
				else:
					foe.z -= step_z * (0.5 + foe.z * 0.14)
					foe.x += (foe.goal - foe.x) * delta * foe.speed * 0.5
					if foe.mode == "kos":
						foe.x += sin(foe.age * 5.0) * 260.0 * delta
					foe.x += sin(foe.age * 1.3) * 26.0 * delta
				if foe.roof and foe.z < 3.7:
					foe.roof = false
				if not foe.roof and foe.y > 0.0 and not rule("yercekimsiz"):
					foe.y = maxf(0.0, foe.y - 480.0 * delta)
				if foe.kind == "asker" and foe.z < 3.2:
					foe.z = 3.2
					foe.x += foe.way * 90.0 * delta
					if absf(foe.x) > 640.0:
						foe.way = -signf(foe.x)
			"uc":
				foe.z += (foe.speed * delta) if flee else (-foe.speed * delta * rush)
				foe.x += sin(foe.age * 2.1) * 300.0 * delta
				foe.y += cos(foe.age * 3.1) * 110.0 * delta
				if foe.z > FAR + 0.2:
					foe.gone = true
			"ray":
				foe.x += foe.way * foe.speed * delta * rush
				if absf(foe.x) > WALL + 60.0 and signf(foe.x) == foe.way:
					foe.gone = true
			"cik", "duvar":
				_step_popup(foe, delta)
			"rehine":
				_step_taker(foe, delta)
			"boss":
				foe.z = move_toward(foe.z, 3.0, delta * 1.4)
				foe.x = sin(foe.age * 0.8) * 300.0
				foe.weak = Vector2(sin(floorf(foe.age / 1.7) * 2.4) * 0.26, 0.5 + 0.3 * cos(floorf(foe.age / 1.7) * 3.7))
				if foe.boss == 3:
					foe.y = 90.0 + sin(foe.age * 2.0) * 50.0
			"dur":
				foe.y = maxf(0.0, foe.y - 620.0 * delta)
			"gecer", "sark", "kabin", "kabar", "yuzer", "kenar":
				yol.step_foe(foe, delta)
		if foe.gone:
			continue
		if foe.shot > 0.0 and foe.sunk < 0.3 and foe.z > 1.9 and down <= 0.0:
			foe.wait -= delta * (0.45 if flee else 1.0)
			if foe.wait <= 0.0:
				foe.wait = foe.shot * randf_range(0.85, 1.3)
				if bullets.size() < 26:
					_enemy_fire(foe)
		if foe.z < 1.55 and foe.mode in ["yuru", "kos", "uc"]:
			_reach_us(foe)
	brawl_wait -= delta
	if brawl_wait <= 0.0 and rule("kavga"):
		brawl_wait = 0.45 / rule_power()
		_match_fight()


func _step_popup(foe: Foe, delta: float) -> void:
	foe.wait -= delta if foe.shot <= 0.0 or foe.sunk > 0.3 else 0.0
	if foe.up:
		foe.sunk = move_toward(foe.sunk, 0.0, delta * 6.0)
		foe.way += delta
		if foe.way > 3.4:
			foe.up = false
			foe.way = 0.0
			foe.wait = randf_range(0.7, 1.5)
	else:
		foe.sunk = move_toward(foe.sunk, 1.0, delta * 5.0)
		if foe.wait <= 0.0:
			foe.up = true
			foe.way = 0.0
			foe.wait = foe.shot * 0.42
			if foe.mode == "cik" and foe.sunk >= 1.0:
				foe.plinth = randi() % PLINTHS.size()
				foe.x = PLINTHS[foe.plinth].x + randf_range(-30, 30)
				foe.z = PLINTHS[foe.plinth].y + 0.06


func _step_taker(foe: Foe, delta: float) -> void:
	foe.x = foe.goal + sin(foe.age * 1.1) * 60.0
	foe.wait -= delta
	if foe.wait <= 0.0:
		foe.up = not foe.up
		foe.wait = randf_range(1.1, 1.7) if foe.up else randf_range(0.8, 1.6)
		foe.way += 1.0
		if foe.way > 11.0 and not foe.up:
			_say(foe.x, 220.0, foe.z, "SÜREM DOLDU, KAÇTIM.")
			foe.gone = true
	foe.sunk = move_toward(foe.sunk, 0.0 if foe.up else 0.58, delta * 5.0)


func _match_fight() -> void:
	for i in foes.size():
		var a := foes[i]
		if not _can_fight(a):
			continue
		for j in range(i + 1, foes.size()):
			var b := foes[j]
			if _can_fight(b) and absf(a.x - b.x) < 150.0 and absf(a.z - b.z) < 0.5 and randf() < 0.5:
				a.fight = 2.4
				b.fight = 2.4
				a.rival = b
				b.rival = a
				b.x = a.x + 40.0
				b.z = a.z
				play("tokat")
				return


func _can_fight(foe: Foe) -> bool:
	return not foe.gone and foe.fight <= 0.0 and foe.mode in ["yuru", "kos"] and foe.z > 2.3 and foe.z < 6.6 and foe.swell < 2.0 and not foe.roof


func _step_fight(foe: Foe, delta: float) -> void:
	foe.fight -= delta
	if foe.rival == null or foe.rival.gone:
		foe.fight = 0.0
		foe.rival = null
		return
	if foe.fight > 0.0:
		return
	var other := foe.rival
	foe.rival = null
	other.rival = null
	other.fight = 0.0
	other.gone = true
	# Galip ikisinin parasını taşır.
	foe.value = (foe.value + other.value) * 1.35 * rule_power()
	foe.hp += other.hp * 0.7
	foe.full = maxf(foe.full, foe.hp)
	foe.swell = minf(2.2, foe.swell + 0.38)
	foe.way = 7.0
	foe.fight = 0.0
	_say(foe.x, foe.tall * foe.swell, foe.z, "BEN KAZANDIM!", 1.0)
	play("nakavt", 1.0, 80, -4.0)


func _enemy_fire(foe: Foe) -> void:
	var from_y := foe.y + foe.tall * foe.swell * 0.55
	var many := 1
	if foe.boss >= 0:
		many = mini(5, 2 + wave / 3)
	elif foe.kind == "virus" and _heat() > 8.0:
		many = 2
	for i in many:
		var time := randf_range(1.9, 2.4) / (1.0 + minf(0.5, 0.03 * wave))
		var to_x := px + (i - (many - 1) * 0.5) * 95.0
		bullets.append({"x": foe.x, "y": from_y, "z": foe.z - 0.05, "vx": (to_x - foe.x) / time, "vy": (55.0 - from_y) / time, "vz": -(foe.z - 1.0) / time, "owner": foe, "mine": false, "wool": foe.sheet == "koyun"})
	foe.flash = 0.6
	play("ret", 1.4, 90)


## Slop dibimize vardı.
func _reach_us(foe: Foe) -> void:
	if combo("gece") and bayonet <= 0.0:
		bayonet = 5.0
		_kill(foe, false, false)
		play("kes_0")
		fx.slash(_feet() + Vector2(0, -50), -PI * 0.5, 52.0, 1.0, C_METAL)
		return
	foe.gone = true
	_struck(foe)


func _struck(by: Foe) -> void:
	if down > 0.0 or safe > 0.0 or roll > 0.0 or wild():
		return
	if yol.active:
		# Halı yürürken kaybetmek yok: yalnız seri kısalır.
		safe = 1.0
		chain = floorf(chain * 0.6)
		fx.word(_feet() + Vector2(0, -70), "AH!", RetroUI.ACCENT_RED, 13)
		fx.burst(_feet() + Vector2(0, -30), RetroUI.ACCENT_RED, 8)
		play("vur")
		return
	hearts -= 1
	safe = 1.3
	chain = floorf(chain * 0.5)
	ouch(_feet() + Vector2(0, -50))
	jolt(4.0, 0.2)
	fx.burst(_feet() + Vector2(0, -30), RetroUI.ACCENT_RED, 14)
	if by != null and baki("hinc") and not by.gone:
		by.grudge = true
		_say(by.x, by.tall, by.z, "ŞEY... YANLIŞLIKLA.")
	if hearts <= 0:
		down = REPAIR
		game.tell(&"knocked_out")
		chain = 0.0
		play("kapi", 0.8)
		for foe in foes:
			if foe.boss < 0 and foe.z < 4.0 and foe.held.is_empty():
				foe.gone = true
				fx.burst(_middle(foe), C_PAPER, 6)
		for bullet in bullets:
			bullet.z = -1.0
		if not boss_on:
			wave = maxi(1, wave - 1)
			wave_kills = 0
			taker_wait = maxf(taker_wait, 8.0)


# ---------------------------------------------------------------- vurma ve ödeme

## Peş peşe gelen küçük ödemeler tek sayıda toplanır: hedefin üstü yazıyla kapanmasın.
var _purse := 0.0
var _purse_at := Vector2.ZERO
var _purse_left := 0.0
var _purse_loud := false


func _give(at: Vector2, value: float, loud: bool, tint: Color) -> float:
	if quiet or tint != room.data.coin_tint:
		return super(at, value, loud, tint)
	var amount := game.earn(index, value)
	gained += amount
	if _purse <= 0.0:
		_purse_left = 0.32
		_purse_loud = false
	_purse += amount
	_purse_at = at
	_purse_loud = _purse_loud or loud
	fx.pay(at, room.data.coin_sheet, clampi(int(1.0 + value), 1, 8))
	return amount


func _step_purse(delta: float) -> void:
	if _purse <= 0.0:
		return
	_purse_left -= delta
	if _purse_left <= 0.0:
		fx.word(_purse_at - Vector2(0, 18), "+" + (W3Progress.short(_purse) if _purse >= 10.0 else "%.1f" % _purse), room.data.coin_tint, 15 if _purse_loud else 10)
		_purse = 0.0


func _hurt(foe: Foe, amount: float, head: bool, second := false, silent := false) -> void:
	if foe.gone or (foe.kind == "duello" and draw_in > 0.0):
		return
	if foe.grudge:
		amount *= 2.0
	foe.hp -= amount
	# Görev Yöneticisi kartı
	if foe.boss < 0 and foe.hp < foe.full * game.progress.total("infaz"):
		foe.hp = 0.0
	if not silent:
		foe.flash = 1.0
		dolap.share(foe, amount)
	if foe.hp <= 0.0:
		_kill(foe, head, second)


func _kill(foe: Foe, head: bool, second: bool) -> void:
	if foe.gone:
		return
	foe.gone = true
	var at := _middle(foe)
	var worth := foe.value * (1.0 + (foe.swell - 1.0) * 1.6 if rule("buyume") else 1.0)
	if head:
		worth *= 1.3
	if foe.ghost:
		worth *= 0.5
	if foe.grudge:
		worth *= 4.0
		shout("MESELE KAPANDI", RetroUI.ACCENT_RED)
	if foe.gold:
		worth *= 2.0
	chain += 2.0 if second and combo("ikili") else 1.0
	chain_left = 3.4
	pay(at, _worth(worth), foe.boss >= 0 or head or worth >= 5.0)
	score(foe.kind)
	feat()
	if head:
		job("kafa")
	dolap.killed(foe, head, at)
	job("seri", chain)
	bite_kills += 1
	if bite_kills % 5 == 0 and bites < 3 and baki("obur"):
		bites += 1
	if baki("istif"):
		junk = mini(40, junk + 1)
	fx.burst(at, W3Rules.tint("kavga") if foe.kind == "varil" else room.data.coin_tint, 9 if foe.boss < 0 else 40, 150.0)
	if foe.boss < 0 and not boss_on:
		wave_kills += 1
	if KINDS.has(foe.kind):
		note(foe.kind, at)
		if foe.swell > 1.3 and rule("kavga"):
			note("cifte", at)
	if baki("kibir") and int(chain / 15.0) > clap_mark:
		clap_mark = int(chain / 15.0)
		clap = 2.4
		shout("ALKIŞ!", W3Forms.tint("kibir"))
		play("duduk", 1.3)
	if foe.kind == "varil":
		var before := game.progress.feat(id)
		dolap.mute += 1
		_blast(foe.x, foe.z, 330.0, 3.0 * _might() + 3.0, "patla")
		dolap.mute -= 1
		if game.progress.feat(id) > before:
			dolap.trick("varil", at)
		jolt(3.0)
		return
	if foe.boss >= 0:
		_boss_down(foe, at)
	elif foe.kind == "rehineci":
		_rescue(foe)
	else:
		play("ol", randf_range(0.9, 1.2), 50)
		if foe.kind == "kasa":
			gift = randi() % GIFTS.size()
			gift_left = GIFT_TIME
			shout(GIFTS[gift].name, C_SPARK)
			play("dll_al")
		elif foe.kind == "duello":
			_end_duel(true)
	_leave_body(foe, worth)


## Düello başlar: salon boşalır, tek rakip kalır.
func _start_duel() -> void:
	duel_on = true
	draw_in = randf_range(2.0, 3.8)
	duel_age = 0.0
	bullets.clear()
	shots.clear()
	for foe in foes:
		foe.gone = true
		fx.burst(_middle(foe), C_PAPER, 4)
	var rival := _spawn("duello")
	rival.z = 2.7
	rival.x = 0.0
	rival.hp = 0.1
	_say(0.0, 260.0, 2.7, "BU SALON İKİMİZE DAR.", 1.6)


func _end_duel(win: bool) -> void:
	duel_on = false
	event_left = 0.0
	if win:
		shout("TEMİZ ATIŞ", RetroUI.ACCENT_GREEN)
	for foe in foes:
		if foe.kind == "duello":
			foe.gone = true


func _step_duel(delta: float) -> void:
	duel_age += delta
	var before := draw_in
	draw_in -= delta
	if before > 0.0 and draw_in <= 0.0:
		shout("ÇEK!", RetroUI.ACCENT_RED)
		play("duduk", 1.5)
	if draw_in < -1.05:
		fx.word(_feet() + Vector2(0, -80), "GEÇ KALDIN", RetroUI.ACCENT_RED, 14)
		_say(0.0, 260.0, 2.7, "HEP AYNI HİKÂYE.")
		_end_duel(false)
		_struck(null)


func _boss_down(foe: Foe, at: Vector2) -> void:
	note("boss%d" % foe.boss, at)
	job("boss")
	boss_on = false
	dolap.boss_box()
	wave = maxi(wave + 1, 1 + lv("silah"))
	wave_kills = 0
	wave_rest = 1.4
	hearts = mini(_most_hearts(), hearts + 1)
	jolt(6.0, 0.4)
	play("basyapit_olum")
	shout("%s İNDİ" % BOSSES[foe.boss].name, RetroUI.ACCENT_GREEN)
	fx.ring(at, RetroUI.ACCENT_AMBER, 150.0, 0.6)


func _rescue(foe: Foe) -> void:
	note("rehine", _middle(foe))
	job("rehin")
	_say(foe.x, 130.0, foe.z, THANKS.pick_random() if not has_up("mancinik") else "NEREYE KOYUYORSUN BENİ?")
	play("hav" if foe.held == "yavru" else "me", 1.2)
	if combo("minnet"):
		hearts = mini(_most_hearts(), hearts + 1)
		fx.word(_feet() + Vector2(0, -70), "+KALP", RetroUI.ACCENT_RED, 12)
	if has_up("mancinik"):
		if ammo.size() < 5:
			ammo.append(foe.held)
	elif pals.size() < 4:
		pals.append({"sheet": foe.held, "x": foe.x * 0.3, "left": 16.0, "wait": 0.6})


func _hit_innocent(foe: Foe) -> void:
	note("masum", _middle(foe))
	chain = floorf(chain * 0.4)
	ouch(_middle(foe), 0.04)
	fx.word(_middle(foe), "MASUM!", RetroUI.ACCENT_RED, 13)
	fx.burst(_middle(foe), Color.WHITE, 12)
	_say(foe.x, 235.0, foe.z, MOCKS.pick_random())
	foe.up = false
	foe.wait = 1.2


## Ölünün ardında kalanlar: ceset, hayalet, top, salgın, patlayan para.
func _leave_body(foe: Foe, worth: float) -> void:
	var power := rule_power()
	if rule("bulasma"):
		for other in foes:
			if not other.gone and other.kind != "varil" and other.held.is_empty() and absf(other.x - foe.x) < 330.0 and absf(other.z - foe.z) < 1.3:
				other.sick = maxf(other.sick, 3.0 * power)
				fx.spores(_middle(foe), _middle(other), C_SICK)
	if rule("tekrar") and not foe.ghost and foe.boss < 0 and foe.held.is_empty() and returning.size() < 14:
		returning.append({"left": 1.3, "kind": foe.kind, "x": foe.x, "z": minf(FAR, foe.z + 0.6), "value": foe.value * power})
	if rule("yuvarla") and foe.boss < 0 and balls.size() < 9:
		balls.append({"x": foe.x, "z": foe.z, "v": 2.6, "sheet": foe.sheet, "frame": foe.dead_frame, "spin": 0.0, "left": 2.4})
		return
	if has_up("patlar") and coins.size() < 9 and randf() < 0.3:
		coins.append({"x": foe.x, "z": clampf(foe.z, 1.7, 6.0), "left": 9.0, "fall": 90.0})
	if corpses.size() > 14:
		corpses.pop_front()
	var floaty := rule("yercekimsiz")
	corpses.append({"x": foe.x, "y": foe.y, "z": foe.z, "vx": randf_range(-160, 160), "vy": 60.0 if floaty else 330.0, "vz": 0.15 if floaty else 1.1, "sheet": foe.sheet, "frame": foe.dead_frame, "tall": foe.tall * foe.swell, "spin": randf_range(-5, 5) * (0.3 if floaty else 1.0), "turn": 0.0, "life": 2.8 if floaty else 0.75, "floaty": floaty, "hits": 0, "value": worth * 0.3 * power, "ghost": foe.ghost})


## Dünya mesafesiyle patlama; masuma dokunmaz.
func _blast(x: float, z: float, wide: float, hit: float, cue := "") -> void:
	var at := _at(x, 50.0, z)
	fx.ring(at, RetroUI.ACCENT_AMBER, wide / z, 0.32)
	fx.burst(at, C_TOAST, clampi(int(wide / 20.0), 4, 22), 60.0 + wide / z)
	if not cue.is_empty():
		play(cue, randf_range(0.9, 1.15), 60)
	var before := game.progress.feat(id)
	for foe in foes.duplicate():
		if foe.gone or foe.sunk > 0.8 or (not foe.held.is_empty() and not foe.up):
			continue
		var gap := Vector2(foe.x - x, (foe.z - z) * 240.0).length()
		if gap < wide:
			_hurt(foe, hit * (1.0 - 0.5 * gap / wide), false)
	if game.progress.feat(id) - before >= 3.0:
		job("patla")
		dolap.trick("toplu", at)
	for coin in coins:
		if coin.left > 0.1 and Vector2(coin.x - x, (coin.z - z) * 240.0).length() < wide:
			coin.left = 0.05


# ---------------------------------------------------------------- mermiler

func _step_shots(delta: float) -> void:
	for i in range(shots.size() - 1, -1, -1):
		var shot := shots[i]
		var before: float = shot.z
		shot.z = before + SHOT_SPEED * delta
		shot.spin += delta * 14.0
		if _shot_hits(shot, before) or shot.z > FAR + 0.5:
			if dolap.over(shot):
				continue
			if shot.z > FAR + 0.5:
				if shot.sheep and shot.hops > 0:
					_sheep_home(shot)
				elif not quiet and shot.aim.y < HORIZON + EYE / FAR:
					fx.burst(shot.aim, C_METAL, 2, 50.0)
			shots.remove_at(i)


func _shot_hits(shot: Dictionary, before: float) -> bool:
	var at: Vector2 = shot.aim
	var after: float = shot.z
	# Mermiye mermi.
	for bullet in bullets:
		if bullet.mine or bullet.z < before - 0.15 or bullet.z > after:
			continue
		if _at(bullet.x, bullet.y, bullet.z).distance_to(at) < 24.0 / bullet.z + 7.0 + 1.6 * lv("sekti"):
			_deflect(bullet)
			return true
	for body in corpses:
		if body.floaty and body.hits < 3 and body.z >= before and body.z <= after and _at(body.x, body.y + body.tall * 0.5, body.z).distance_to(at) < body.tall * 0.5 / body.z + 4.0:
			body.hits += 1
			body.vy = 150.0
			body.life = 2.4
			body.spin = randf_range(-6, 6)
			chain_left = 3.4
			pay(at, _worth(body.value))
			fx.word(at + Vector2(0, -14), "HAVADA!", W3Rules.tint("yercekimsiz"), 9)
			return true
	for coin in coins:
		if coin.z >= before and coin.z <= after and _at(coin.x, 34.0 + coin.fall, coin.z).distance_to(at) < 40.0 / coin.z + 5.0:
			coin.left = 0.0
			return true
	for sheep in flock:
		if sheep.z >= before and sheep.z <= after and sheep.hurt <= 0.0 and _at(sheep.x, 45.0, sheep.z).distance_to(at) < 42.0 / sheep.z:
			sheep.hurt = 1.2
			flock_clean = false
			chain = floorf(chain * 0.5)
			note("masum", at)
			fx.word(at, "MASUM!", RetroUI.ACCENT_RED, 13)
			fx.burst(at, Color.WHITE, 12)
			play("me", 1.5)
			return true
	var best: Foe = null
	for foe in foes:
		if foe.gone or foe.z < before - 0.02 or foe.z > after or foe.sunk > 0.85 or (best != null and foe.z >= best.z) or foe in shot.seen:
			continue
		if _foe_rect(foe).grow(3.0).has_point(at):
			best = foe
	if yol.blocks(at, before, after, best):
		return true
	for plinth in stones:
		if plinth.y >= before and plinth.y <= after and (best == null or best.z > plinth.y):
			var top := _at(plinth.x, PLINTH_TALL, plinth.y)
			if absf(at.x - top.x) < plinth.z / plinth.y and at.y > top.y and at.y < _at(plinth.x, 0, plinth.y).y:
				fx.burst(at, C_STONE, 4, 60.0)
				return true
	if best == null:
		return false
	if not best.held.is_empty():
		var chest := _at(best.x, 0.0, best.z)
		var high := 118.0 / best.z
		if at.y > chest.y - high and absf(at.x - chest.x) < high * 0.62:
			_hit_innocent(best)
			return true
	_land(shot, best, at)
	if shot.sheep:
		shot.hops -= 1
		(shot.seen as Array).append(best)
		var next := _next_for_sheep(shot)
		if shot.hops > 0 and next != null:
			shot.aim = _middle(next)
			shot.z = minf(before, next.z - 0.4)
			shot.from = at
			play("me", 1.4)
			return false
		_sheep_home(shot)
		return true
	(shot.seen as Array).append(best)
	# Seken top: sıradaki slop'a gider.
	if shot.hops > 0 and shot.gun == "seken+sipsak":
		var next := _next_for_sheep(shot)
		if next != null:
			shot.hops -= 1
			shot.aim = _middle(next)
			shot.z = maxf(1.0, minf(before, next.z - 0.4))
			shot.from = at
			play("kon", 1.7, 60)
			return false
	if shot.pierce > 0:
		shot.pierce -= 1
		shot.dmg *= shot.fade
		shot.z = best.z
		return false
	return true


func _next_for_sheep(shot: Dictionary) -> Foe:
	for foe in foes:
		if not foe.gone and foe.sunk < 0.4 and foe.held.is_empty() and foe not in shot.seen:
			return foe
	return null


## Koyun eve döner ve şövalyeye toslar.
func _sheep_home(shot: Dictionary) -> void:
	bullets.append({"x": (shot.aim.x - 320.0) * 5.0 + cam, "y": 120.0, "z": 5.0, "vx": (px - (shot.aim.x - 320.0) * 5.0 - cam) / 1.1, "vy": -60.0, "vz": -4.0 / 1.1, "owner": null, "mine": false, "wool": true, "sheep": true})


func _land(shot: Dictionary, foe: Foe, at: Vector2) -> void:
	var gun := Dolap.info(shot.gun)
	var wide: float = gun.get("blast", 0.0)
	var arcs := int(gun.get("chain", 0)) + (4 if shot.gun == "modem" and shot.evo else 0)
	var area := _foe_rect(foe)
	var hit: float = shot.dmg
	var head := false
	if foe.boss >= 0:
		var spot := area.position + area.size * Vector2(0.5 + foe.weak.x, foe.weak.y)
		head = at.distance_to(spot) < area.size.y * 0.17 + 4.0
		hit *= 2.6 if head else 0.8
	else:
		head = at.y < area.position.y + area.size.y * 0.36 if not foe.roof else at.y > area.end.y - area.size.y * 0.36
		if head:
			hit *= 1.8
		elif foe.kind == "kalkan":
			hit *= 0.4
			fx.word(at, "TIN", C_METAL, 8, 0.35)
	if head and not quiet and randf() < 0.5:
		fx.word(at, "KAFA!" if foe.boss < 0 else "ZAYIF NOKTA!", RetroUI.ACCENT_AMBER, 9, 0.45)
	fx.burst(at, C_PAPER, 3, 80.0)
	if foe.rival != null and not foe.rival.gone:
		_hurt(foe.rival, hit * 0.7, false)
	_hurt(foe, hit, head, shot.second)
	if _gift_id() == "dev" and wide <= 0.0:
		_blast(foe.x, foe.z, 190.0, hit * 0.7, "patla")
	if _gift_id() == "yagmur":
		pay(at, _worth(0.22))
	if wide > 0.0:
		_blast(foe.x, foe.z, wide * reach(), hit * 0.55, "patla" if wide > 200.0 else "")
	if arcs > 0:
		_arc_from(foe, arcs, hit * 0.6)
	dolap.hit(shot, foe, at, hit)


func _arc_from(start: Foe, jumps: int, hit: float) -> void:
	var from := start
	var seen: Array[Foe] = [start]
	for i in jumps:
		var next: Foe = null
		var far := 420.0 * reach()
		for foe in foes:
			if foe.gone or foe in seen or foe.sunk > 0.6 or not foe.held.is_empty():
				continue
			var gap := Vector2(foe.x - from.x, (foe.z - from.z) * 200.0).length()
			if gap < far:
				far = gap
				next = foe
		if next == null:
			return
		fx.spores(_middle(from), _middle(next), C_SPARK)
		seen.append(next)
		from = next
		_hurt(next, hit, false)


func _deflect(bullet: Dictionary) -> void:
	var at := _at(bullet.x, bullet.y, bullet.z)
	note("seken", at)
	job("sekti")
	dolap._since["iade"] = 0.0
	chain += 1.0
	chain_left = 3.4
	pay(at, _worth(0.45 * (1.0 + up("sekti"))))
	fx.word(at + Vector2(0, -12), "SEKTİ!", C_SPARK, 11)
	fx.ring(at, C_SPARK, 26.0, 0.25)
	play("cit", randf_range(1.2, 1.5))
	if combo("tenis"):
		_send_back(bullet, 3.0)
	else:
		bullet.z = -1.0


## Mermi taraf değiştirir: sahibine (yoksa en yakına) döner.
func _send_back(bullet: Dictionary, power: float) -> void:
	bullet.mine = true
	bullet.power = power
	var owner: Foe = bullet.owner
	if owner == null or owner.gone:
		owner = _nearest_foe(pad.aim, 9999.0)
	bullet.owner = owner
	bullet.time = 0.0


func _step_bullets(delta: float) -> void:
	for i in range(bullets.size() - 1, -1, -1):
		var bullet := bullets[i]
		if bullet.z < 0.0:
			bullets.remove_at(i)
			continue
		if bullet.mine:
			var owner: Foe = bullet.owner
			bullet.time += delta
			if owner == null or owner.gone or bullet.time > 1.5:
				bullets.remove_at(i)
				continue
			bullet.z = move_toward(bullet.z, owner.z, delta * 7.0)
			bullet.x = lerpf(bullet.x, owner.x, 1.0 - exp(-9.0 * delta))
			bullet.y = lerpf(bullet.y, owner.y + owner.tall * 0.5, 1.0 - exp(-9.0 * delta))
			if absf(bullet.z - owner.z) < 0.1:
				_hurt(owner, _might() * float(bullet.power), false)
				fx.burst(_middle(owner), C_SPARK, 8)
				bullets.remove_at(i)
			continue
		bullet.x += bullet.vx * delta
		bullet.y += bullet.vy * delta
		bullet.z += bullet.vz * delta
		if rule("miknatis"):
			bullet.x = move_toward(bullet.x, (pad.aim.x - 320.0) * bullet.z + cam, 70.0 * delta * rule_power())
		if bullet.z <= COVER_Z and bullet.z - bullet.vz * delta > COVER_Z and not bullet.has("sheep"):
			var cover := _cover_near()
			if cover >= 0 and (_ducked() or baki("istif")) and absf(bullet.x - COVERS_AT[cover]) < 74.0:
				if not baki("istif"):
					cover_hp[cover] -= 1.0
					if cover_hp[cover] <= 0.0:
						cover_wait[cover] = 8.0
						fx.burst(_at(COVERS_AT[cover], 30, COVER_Z), RetroUI.WOOD, 18)
				fx.burst(_at(bullet.x, 40, COVER_Z), RetroUI.WOOD, 6)
				play("siper", 1.0, 60, -5.0)
				bullets.remove_at(i)
				continue
		if bullet.z <= 1.02:
			if down <= 0.0 and not bullet.has("sheep") and (absf(bullet.x - px) < 62.0 and absf(bullet.x - px) >= 30.0 or absf(bullet.x - px) < 34.0 and roll > 0.0):
				# Kıl payı.
				chain += 1.0
				chain_left = 3.4
				pay(_feet() + Vector2(0, -50), _worth(0.4))
				fx.word(_feet() + Vector2(0, -66), "SIYIRDI!", C_SPARK, 10)
				dolap._since["kilpayi"] = 0.0
				play("kay", 1.4)
			if absf(bullet.x - px) < 30.0 and roll <= 0.0 and down <= 0.0:
				if _arrive(bullet):
					continue
			bullets.remove_at(i)


## Mermi şövalyeye vardı. true: mermi oyunda kalıyor.
func _arrive(bullet: Dictionary) -> bool:
	var at := _feet() + Vector2(0, -34)
	if bullet.has("sheep"):
		px = clampf(px + (70.0 if randf() < 0.5 else -70.0), -PLAYER_SPAN, PLAYER_SPAN)
		fx.word(at, "ME!", Color.WHITE, 12)
		fx.burst(at, Color.WHITE, 8)
		play("me")
		jolt(2.0)
		return false
	if safe > 0.0:
		return false
	if bites > 0 and baki("obur"):
		bites -= 1
		pay(at, _worth(2.0), true)
		score("mermi")
		fx.word(at + Vector2(0, -16), "HAM!", W3Forms.tint("obur"), 14)
		play("al", 0.8)
		return false
	var p := game.progress
	if has_up("pazar") and p.wallet[index] >= 5.0:
		var price := p.wallet[index] * 0.02
		p.wallet[index] -= price
		fx.word(at, "SATILDI -" + W3Progress.short(price), RetroUI.ACCENT_AMBER, 11)
		play("al", 1.2)
		bullet.z = 1.1
		_send_back(bullet, 6.0)
		if combo("toptan"):
			for i in 2:
				var twin := bullet.duplicate()
				twin.owner = _nearest_foe(Vector2(randf_range(80, 560), 170), 9999.0)
				twin.x += (i * 2 - 1) * 60.0
				bullets.append(twin)
		return true
	_struck(bullet.owner)
	return false


# ---------------------------------------------------------------- yan işler

func _step_extras(delta: float) -> void:
	for i in range(balls.size() - 1, -1, -1):
		var ball := balls[i]
		ball.left -= delta
		ball.z += ball.v * delta
		ball.spin += delta * 13.0
		for foe in foes:
			if not foe.gone and foe.held.is_empty() and foe.sunk < 0.7 and foe.y < 90.0 and absf(foe.z - ball.z) < 0.2 and absf(foe.x - ball.x) < 110.0:
				_hurt(foe, (_might() * 3.5 + 1.0) * delta * 12.0 * rule_power(), false)
		if ball.left <= 0.0 or ball.z > FAR:
			balls.remove_at(i)
	for i in range(corpses.size() - 1, -1, -1):
		var body := corpses[i]
		body.life -= delta
		body.x += body.vx * delta * (0.4 if body.floaty else 1.0)
		body.y += body.vy * delta
		body.vy -= delta * (45.0 if body.floaty else 900.0)
		body.z += body.vz * delta
		body.turn += body.spin * delta
		if body.life <= 0.0 or body.y < -30.0:
			corpses.remove_at(i)
	for i in range(coins.size() - 1, -1, -1):
		var coin := coins[i]
		coin.fall = maxf(0.0, coin.fall - 260.0 * delta)
		coin.left -= delta
		if coin.left <= 0.0:
			coins.remove_at(i)
			pay(_at(coin.x, 30, coin.z), _worth(1.6), true)
			_blast(coin.x, coin.z, 300.0, _might() * 2.2 + 2.0, "patla")
			if coin.z < 2.0 and absf(coin.x - px) < 160.0:
				_struck(null)
	for i in range(returning.size() - 1, -1, -1):
		var item := returning[i]
		item.left -= delta
		if item.left <= 0.0:
			returning.remove_at(i)
			if not KINDS.has(item.kind) or foes.size() > 24:
				continue
			var foe := _spawn(item.kind)
			foe.ghost = true
			foe.value = item.value
			foe.hp = 0.5
			foe.shot = 0.0
			if foe.mode in ["yuru", "kos"]:
				foe.x = item.x
				foe.z = item.z
	for i in range(pals.size() - 1, -1, -1):
		var pal := pals[i]
		pal.left -= delta
		pal.x = lerpf(pal.x, px + [-62.0, 66.0, -104.0, 108.0][i % 4], 1.0 - exp(-4.0 * delta))
		pal.wait -= delta
		if pal.wait <= 0.0:
			pal.wait = 0.75
			var foe := _nearest_foe(Vector2(320, 190), 9999.0)
			if foe != null:
				_hurt(foe, _might() * 1.2 + 0.4, false)
				fx.spores(_feet() + Vector2(pal.x - px, -26), _middle(foe), C_PAPER)
		if pal.left <= 0.0:
			_say(pal.x, 80.0, 1.0, "MESAİM BİTTİ.")
			pals.remove_at(i)
	if backwards > 11.0 and combo("askeri") and pals.is_empty():
		for i in 2:
			pals.append({"sheet": "koyun", "x": px, "left": 14.0, "wait": 0.4})
	for i in range(flock.size() - 1, -1, -1):
		var sheep := flock[i]
		sheep.x += sheep.v * delta
		sheep.hop += delta * 9.0
		sheep.hurt = maxf(0.0, sheep.hurt - delta)
		if absf(sheep.x) > 1000.0:
			flock.remove_at(i)
	for i in range(bombs.size() - 1, -1, -1):
		var bomb := bombs[i]
		bomb.t += delta / 0.5
		if bomb.t >= 1.0:
			bombs.remove_at(i)
			_bomb_lands(bomb)
	for i in range(talks.size() - 1, -1, -1):
		talks[i].life -= delta
		if talks[i].life <= 0.0:
			talks.remove_at(i)


func _bomb_lands(bomb: Dictionary) -> void:
	var z := _depth_under(bomb.aim)
	var x: float = (bomb.aim.x - 320.0) * z + cam
	var wide := (460.0 if not bomb.big else 780.0) * (1.0 + up("bomba")) * reach()
	_blast(x, z, wide, (_might() * 5.0 + 4.0) * (2.0 if bomb.big else 1.0), "patla")
	jolt(5.0, 0.25)
	for bullet in bullets:
		if not bullet.mine and not bullet.has("sheep"):
			_deflect(bullet)
	if combo("bozuk"):
		for i in 6:
			if coins.size() < 14:
				coins.append({"x": x + randf_range(-380, 380), "z": clampf(z + randf_range(-0.9, 0.9), 2.1, 6.0), "left": randf_range(0.7, 5.0), "fall": 200.0})


func _sweep() -> void:
	for i in range(foes.size() - 1, -1, -1):
		if foes[i].gone:
			if foes[i].boss >= 0 and boss_on:
				boss_on = false
			foes.remove_at(i)


# ---------------------------------------------------------------- robot

func bot(delta: float) -> void:
	pad.move = Vector2.ZERO
	pad.fire = false
	if dolap.bot(delta):
		return
	if down > 0.0:
		pad.tap = randf() < delta * 3.0
		return
	if duel_on:
		pad.aim = pad.aim.move_toward(_at(0.0, 110.0, 2.7), 300.0 * delta)
		pad.fire = draw_in < -0.35
		return
	_bot_wait -= delta
	if _bot_wait <= 0.0:
		_bot_wait = randf_range(0.3, 0.6)
		_bot_jitter = Vector2(randf_range(-9, 9), randf_range(-9, 9))
		_bot_way = [-1.0, 0.0, 1.0].pick_random()
	var goal := pad.aim
	var threat := 0.0
	var found := false
	for bullet in bullets:
		if bullet.mine or bullet.has("sheep"):
			continue
		if bullet.z < 1.9 and absf(bullet.x + bullet.vx * 0.2 - px) < 45.0:
			threat = 1.0 if px >= bullet.x else -1.0
		if not found and bullet.z < 3.2 and bullet.z > 1.25 and not bullet.has("sheep"):
			goal = _at(bullet.x, bullet.y, bullet.z)
			found = true
	if not found:
		var best := 99.0
		for foe in foes:
			if foe.gone or foe.sunk > 0.4 or (not foe.held.is_empty() and not foe.up):
				continue
			var rank := foe.z + _middle(foe).distance_to(pad.aim) * 0.012 - (2.0 if not foe.held.is_empty() else 0.0)
			if rank < best:
				best = rank
				var area := _foe_rect(foe)
				goal = area.position + area.size * Vector2(0.5, 0.25 if foe.boss < 0 else foe.weak.y)
				if foe.boss >= 0:
					goal.x += foe.weak.x * area.size.x
				found = true
	pad.aim = pad.aim.move_toward(goal + _bot_jitter, 430.0 * delta)
	pad.fire = found and pad.aim.distance_to(goal) < 34.0
	if threat != 0.0:
		pad.move.x = threat
		pad.dash = roll_wait <= 0.0 and randf() < delta * 4.0
	else:
		pad.move.x = _bot_way * 0.6
	pad.alt = (bomb_wait <= 0.0 and foes.size() >= 4 or not ammo.is_empty()) and randf() < delta * 1.2


# ---------------------------------------------------------------- çizim: salon

func _draw() -> void:
	if yol.inside():
		yol.draw_hall()
	else:
		_draw_hall()
	_draw_things()
	if not yol.active:
		_draw_covers()
	_draw_pals()
	_draw_knight()
	_draw_shots()
	dolap.draw_high()
	_draw_near_bullets()
	if _event_id() == "karanlik":
		_draw_dark()
	if duel_on:
		# Sinema bantları.
		draw_rect(Rect2(-12, 22, 664, 34), RetroUI.INK_BLACK)
		draw_rect(Rect2(-12, 343, 664, 30), RetroUI.INK_BLACK)
		draw_rect(Rect2(-12, 56, 664, 287), Color(1.0, 0.55, 0.15, 0.12))
	_draw_talks()
	_draw_hud()
	dolap.draw_busy()


func _draw_hall() -> void:
	# SALON YÜRÜYOR başlarken dip duvar bize doğru gelir.
	var push: float = yol.push()
	var far := FAR - push
	var gold := _event_id() == "yaldiz"
	draw_rect(Rect2(-12, -12, 664, 384), C_ROOF)
	var page := W3Art.texture("oda_galeri_arka")
	# Tavan kirişleri.
	for i in 7:
		var z := 1.5 + i * 0.85 - push
		if z < 0.7:
			continue
		var a := _at(-WALL, ROOF, z)
		var b := _at(WALL, ROOF, z)
		var low := _at(0, ROOF - 34.0, z).y
		if low > -10.0:
			draw_rect(Rect2(a.x, a.y, b.x - a.x, maxf(1.0, low - a.y)), C_BEAM.lerp(C_ROOF, 0.1 * i))
	# Yer: parke sıraları.
	var edge := 1.0
	for i in 13:
		var next := minf(FAR, edge * 1.17)
		var near_z := maxf(0.8, edge * 0.9 - push)
		if next - push < near_z + 0.02:
			edge = next
			if edge >= FAR:
				break
			continue
		var tint := (C_FLOOR_A if i % 2 == 0 else C_FLOOR_B).lerp(C_FOG, (edge - 1.0) / 14.0)
		draw_colored_polygon(PackedVector2Array([_at(-WALL, 0, next - push), _at(WALL, 0, next - push), _at(WALL, 0, near_z), _at(-WALL, 0, near_z)]), tint)
		edge = next
		if edge >= FAR:
			break
	for i in 11 if far > 1.0 else 0:
		var x := -WALL + i * WALL * 0.2
		draw_line(_at(x, 0, far), _at(x, 0, 0.9), Color(0.12, 0.07, 0.12, 0.35), 1.0)
	# Halı.
	for side: float in [-1.0, 1.0] if far > 1.0 else []:
		draw_colored_polygon(PackedVector2Array([_at(side * 268, 0, far), _at(side * 300, 0, far), _at(side * 300, 0, 0.88), _at(side * 268, 0, 0.88)]), C_CARPET_EDGE)
	if far > 1.0:
		draw_colored_polygon(PackedVector2Array([_at(-270, 0, far), _at(270, 0, far), _at(270, 0, 0.88), _at(-270, 0, 0.88)]), C_CARPET)
	for i in 8:
		var z := 6.4 * pow(0.78, i) - push
		if z < 0.8:
			continue
		draw_colored_polygon(PackedVector2Array([_at(0, 0, z * 1.08), _at(70, 0, z), _at(0, 0, z * 0.93), _at(-70, 0, z)]), C_CARPET.lightened(0.16))
	# Arka duvar.
	var top := _at(-WALL, ROOF, far)
	var end := _at(WALL, 0, far)
	if page != null:
		draw_texture_rect_region(page, Rect2(top, end - top), Rect2(0, 66, 810, 218), Color(0.86, 0.8, 0.92) if not gold else Color(1.2, 1.05, 0.7))
	# Slop girişi: karanlık kapı ve ışıklı tabela.
	var door := _at(0, 330, far)
	var foot := _at(0, 0, far).y
	var grow := FAR / far
	box(Rect2(door.x - 24 * grow, door.y, 48 * grow, foot - door.y), Color("0d0814"), 2.0)
	draw_rect(Rect2(door.x - 28 * grow, door.y - 11 * grow, 56 * grow, 10 * grow), RetroUI.INK_BLACK)
	draw_rect(Rect2(door.x - 27 * grow, door.y - 10 * grow, 54 * grow, 8 * grow), C_BAND if int(clock * 3.0) % 5 != 0 else C_BAND.darkened(0.4))
	draw_string(THIN, Vector2(door.x - 25 * grow, door.y - 3 * grow), "SLOP GİRİŞİ", HORIZONTAL_ALIGNMENT_CENTER, 50 * grow, mini(60, int(7 * grow)), C_PAPER)
	for i in 3:
		var eye := Vector2(door.x - 13 + i * 12, door.y + 18 + sin(clock * 1.3 + i * 2.0) * 3.0)
		if sin(clock * 2.0 + i * 1.7) > -0.8:
			draw_rect(Rect2(eye, Vector2(2, 2)), RetroUI.ACCENT_AMBER)
			draw_rect(Rect2(eye + Vector2(4, 0), Vector2(2, 2)), RetroUI.ACCENT_AMBER)
	if far > 1.1:
		_draw_side_wall(page, -1.0)
		_draw_side_wall(page, 1.0)
	# Köşe çizgileri.
	for side: float in [-1.0, 1.0]:
		draw_line(_at(side * WALL, 0, far), _at(side * WALL, 0, minf(1.0, far)), RetroUI.INK_BLACK, 2.0)
		draw_line(_at(side * WALL, ROOF, far), _at(side * WALL, ROOF, minf(1.0, far)), RetroUI.INK_BLACK, 2.0)
		draw_line(_at(side * WALL, ROOF, far), _at(side * WALL, 0, far), RetroUI.INK_BLACK, 1.5)
	# Tavan lambaları ve ışık konileri.
	for i in 3:
		var z := 5.6 - i * 1.25 - push
		if z < 1.2:
			continue
		var sway := sin(clock * 0.9 + i) * 16.0
		var lamp := _at(sway + (0.0 if i != 1 else 0.0), ROOF - 110.0, z)
		var glow := Color(1.0, 0.86, 0.55, 0.05 if not gold else 0.13)
		var left := _at(-330 + sway, 0, z)
		var right := _at(330 + sway, 0, z)
		draw_colored_polygon(PackedVector2Array([lamp + Vector2(-9.0 / z * 3.0, 0), lamp + Vector2(9.0 / z * 3.0, 0), right, left]), glow)
		_oval((left + right) * 0.5, Vector2(330.0 / z, 34.0 / z), Color(glow, glow.a * 1.3))
		draw_line(_at(0, ROOF, z), lamp, RetroUI.INK_BLACK, 1.5)
		draw_colored_polygon(PackedVector2Array([lamp + Vector2(-5, -5), lamp + Vector2(5, -5), lamp + Vector2(40.0 / z, 2), lamp + Vector2(-40.0 / z, 2)]), C_CARPET_EDGE.darkened(0.3))
		draw_rect(Rect2(lamp + Vector2(-20.0 / z, 2), Vector2(40.0 / z, 2)), Color("fff2c4"))
	# Toz.
	for i in 16:
		var t := fmod(clock * (0.02 + 0.004 * (i % 5)) + i * 0.137, 1.0)
		var spot := Vector2(fmod(i * 97.3 + sin(clock * 0.5 + i) * 12.0, 640.0), 60.0 + 260.0 * (1.0 - t))
		draw_rect(Rect2(spot, Vector2.ONE * (1.0 + i % 2)), Color(1, 0.9, 0.7, 0.22 * sin(t * PI)))


func _draw_side_wall(page: Texture2D, side: float) -> void:
	var push: float = yol.push()
	var far := FAR - push
	var z := far
	var parts := 11
	for i in parts:
		var next := far * pow(1.0 / far, (i + 1.0) / parts)
		var u := (far - z) / (FAR - 1.0)
		var v := (far - next) / (FAR - 1.0)
		if side > 0.0:
			u = 1.0 - u
			v = 1.0 - v
		var spots := PackedVector2Array([_at(side * WALL, ROOF, z), _at(side * WALL, ROOF, next), _at(side * WALL, 0, next), _at(side * WALL, 0, z)])
		var a := Color(0.78, 0.7, 0.88).lerp(C_FOG, clampf((z - 1.0) / 14.0, 0, 1))
		var b := Color(0.78, 0.7, 0.88).lerp(C_FOG, clampf((next - 1.0) / 14.0, 0, 1))
		if page != null:
			draw_polygon(spots, PackedColorArray([a, b, b, a]), PackedVector2Array([Vector2(u, 0.02), Vector2(v, 0.02), Vector2(v, 0.99), Vector2(u, 0.99)]), page)
		z = next


## Elips; sıfır alanlı çizmez.
func _oval(at: Vector2, half: Vector2, tint: Color) -> void:
	if half.x < 0.8 or half.y < 0.5:
		return
	var spots := PackedVector2Array()
	for i in 16:
		spots.append(at + Vector2.from_angle(i * TAU / 16.0) * half)
	draw_colored_polygon(spots, tint)


## Ayağı verilen noktada duran sprite; sunk kadarı alttan kesilir.
func _stand(sheet: String, frame: int, foot: Vector2, high: float, tint: Color, turn := 0.0, flip := false, sunk := 0.0, squash := 1.0) -> void:
	var page := W3Art.texture(sheet)
	if page == null or high < 1.0:
		return
	var from := W3Art.cell(sheet, frame)
	var size := high / from.size.y
	from.size.y *= 1.0 - sunk
	draw_set_transform(foot, turn, Vector2((-1.0 if flip else 1.0) * size / squash, size * squash))
	draw_texture_rect_region(page, Rect2(Vector2(-from.size.x * 0.5, -from.size.y), from.size), from, tint)
	draw_set_transform(Vector2.ZERO)


# ---------------------------------------------------------------- çizim: derinlik sırası

func _draw_things() -> void:
	var order: Array[Dictionary] = []
	for foe in foes:
		if not foe.gone:
			order.append({"z": foe.z, "what": 0, "item": foe})
	for plinth in stones:
		order.append({"z": plinth.y, "what": 1, "item": plinth})
	for body in corpses:
		order.append({"z": body.z, "what": 2, "item": body})
	for ball in balls:
		order.append({"z": ball.z, "what": 3, "item": ball})
	for coin in coins:
		order.append({"z": coin.z, "what": 4, "item": coin})
	for sheep in flock:
		order.append({"z": sheep.z, "what": 5, "item": sheep})
	for bullet in bullets:
		if bullet.z > 1.7:
			order.append({"z": bullet.z, "what": 6, "item": bullet})
	if yol.inside():
		order.append_array(yol.things())
	order.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.z > b.z)
	for entry in order:
		match entry.what:
			0:
				_draw_foe(entry.item)
				dolap.draw_marks(entry.item, _foe_rect(entry.item))
			1:
				_draw_plinth(entry.item)
			2:
				var body: Dictionary = entry.item
				var tint := _fog(body.z)
				tint.a = minf(1.0, body.life * 3.0) * (0.6 if body.ghost else 1.0)
				var mid := _at(body.x, body.y + body.tall * 0.5, body.z)
				if body.sheet == "":
					continue
				stamp(body.sheet, body.frame, mid, body.tall / body.z / (_cell(body.sheet).y * W3Art.PX), tint, body.turn)
				if body.floaty and body.hits < 3:
					draw_arc(mid, body.tall * 0.55 / body.z, clock * 3.0, clock * 3.0 + 4.0, 14, Color(W3Rules.tint("yercekimsiz"), 0.8), 1.0)
			3:
				var ball: Dictionary = entry.item
				var mid := _at(ball.x, 55, ball.z)
				var wide : float = 58.0 / ball.z
				_oval(_at(ball.x, 0, ball.z), Vector2(wide, wide * 0.25), Color(0, 0, 0, 0.35))
				draw_circle(mid, wide + 1.5, RetroUI.INK_BLACK)
				draw_circle(mid, wide, W3Rules.tint("yuvarla"))
				if ball.sheet != "":
					stamp(ball.sheet, ball.frame, mid, wide * 1.9 / (_cell(ball.sheet).y * W3Art.PX), Color.WHITE, -ball.spin)
				draw_arc(mid, wide * 0.8, -2.4, -1.2, 8, Color(1, 1, 1, 0.6), 1.5)
			4:
				var coin: Dictionary = entry.item
				var hot: bool = coin.left < 2.0 and int(coin.left * 10.0) % 2 == 0
				_oval(_at(coin.x, 0, coin.z), Vector2(34.0, 9.0) / coin.z, Color(0, 0, 0, 0.4))
				stamp("yaldiz", int(clock * 9.0) % 4, _at(coin.x, 38.0 + coin.fall + sin(clock * 4.0) * 5.0, coin.z), 5.4 / coin.z, Color(1.0, 0.45, 0.4) if hot else Color.WHITE)
				var fuse := _at(coin.x + 14, 82.0 + coin.fall, coin.z)
				draw_rect(Rect2(fuse, Vector2(2, 2)), RetroUI.ACCENT_AMBER if int(clock * 12.0) % 2 == 0 else Color.WHITE)
			5:
				var sheep: Dictionary = entry.item
				_oval(_at(sheep.x, 0, sheep.z), Vector2(46, 10) / sheep.z, Color(0, 0, 0, 0.35))
				_stand("koyun", 6 if sheep.hurt > 0.0 else int(sheep.hop) % 6, _at(sheep.x, absf(sin(sheep.hop * 0.5)) * 16.0, sheep.z), 100.0 / sheep.z, _fog(sheep.z), 0.0, sheep.v < 0.0)
			6:
				_draw_bullet(entry.item)
			7:
				yol.draw_back(entry.item)
			8:
				yol.draw_front(entry.item)
			9:
				yol.draw_end()
			10:
				yol.draw_target()


func _draw_plinth(plinth: Vector3) -> void:
	var z := plinth.y
	var a := _at(plinth.x - plinth.z, PLINTH_TALL, z)
	var b := _at(plinth.x + plinth.z, 0, z)
	var back := z + 0.35
	var c := _at(plinth.x - plinth.z, PLINTH_TALL, back)
	var d := _at(plinth.x + plinth.z, PLINTH_TALL, back)
	var fog := _fog(z)
	_oval(Vector2((a.x + b.x) * 0.5, b.y), Vector2((b.x - a.x) * 0.62, 26.0 / z), Color(0, 0, 0, 0.35))
	draw_colored_polygon(PackedVector2Array([c, d, Vector2(b.x + 1, a.y), a - Vector2(1, 0)]), C_STONE.lightened(0.2) * fog)
	draw_rect(Rect2(a, b - a).grow(1.5), RetroUI.INK_BLACK)
	draw_rect(Rect2(a, b - a), C_STONE * fog)
	draw_rect(Rect2(a.x, a.y, b.x - a.x, 14.0 / z), C_STONE.lightened(0.12) * fog)
	draw_rect(Rect2(a.x, b.y - 13.0 / z, b.x - a.x, 13.0 / z), C_STONE_DARK * fog)
	draw_rect(Rect2(b.x - (b.x - a.x) * 0.18, a.y, (b.x - a.x) * 0.18, b.y - a.y), Color(0.2, 0.12, 0.25, 0.28))
	var sign_at := Rect2((a.x + b.x) * 0.5 - 34.0 / z, a.y + 38.0 / z, 68.0 / z, 34.0 / z)
	draw_rect(sign_at.grow(1.0), RetroUI.INK_BLACK)
	draw_rect(sign_at, C_CARPET_EDGE * fog)


func _draw_foe(foe: Foe) -> void:
	var foot := _at(foe.x, foe.y, foe.z)
	var high := foe.tall * foe.swell / foe.z
	var tint := _fog(foe.z)
	if foe.ghost:
		tint = C_GHOST
	if foe.sick > 0.0:
		tint = C_SICK.lerp(Color.WHITE, 0.2 + 0.2 * sin(clock * 20.0))
	if foe.flash > 0.0:
		tint = tint.lerp(Color(2.4, 2.2, 2.0), foe.flash * 0.7)
	if foe.mode != "duvar" and not foe.roof and foe.sunk < 0.9:
		_oval(_at(foe.x, 0, foe.z), Vector2(high * 0.42, high * 0.1), Color(0, 0, 0, 0.38))
	if foe.kind == "varil":
		_draw_barrel(foot, high, tint)
		return
	if foe.hatch > 0.0:
		_draw_hatch(foe)
	var frame := foe.first + int(foe.age * (7.0 + foe.speed * 3.0 if foe.mode in ["yuru", "kos"] else 6.0)) % foe.count
	var squash := 1.0 + 0.05 * sin(foe.age * 11.0) if foe.mode in ["yuru", "kos"] else 1.0
	var flip := foe.way < 0.0 if foe.mode == "ray" else (foe.x < 0.0) == (foe.mode != "duvar") and foe.boss < 0
	if foe.mode in ["yuru", "kos", "uc"]:
		flip = foe.goal < foe.x
	if foe.mode == "ray" and foe.kind == "ray":
		draw_line(_at(-WALL, foe.y - 6.0, foe.z), _at(WALL, foe.y - 6.0, foe.z), Color(0.1, 0.06, 0.1, 0.7), 1.5)
		draw_line(foot, _at(foe.x, foe.y - 8.0, foe.z), C_METAL, 2.0)
	if foe.fight > 0.0 and foe.rival != null:
		_draw_brawl(foe, foot, high, tint)
		return
	if clap > 0.0 and foe.boss < 0:
		foot.y -= absf(sin(clock * 12.0 + foe.age)) * high * 0.12
		if int(clock * 8.0 + foe.age * 3.0) % 3 == 0:
			text(foot + Vector2(0, -high - 3), "ŞAK", 8, W3Forms.tint("kibir"))
	if foe.kind == "kasa":
		# Balon.
		var top := foot + Vector2(sin(clock * 2.0) * 3.0, -high * 1.9)
		draw_line(foot + Vector2(0, -high), top, RetroUI.INK_BLACK, 1.5)
		draw_circle(top, high * 0.46 + 1.5, RetroUI.INK_BLACK)
		draw_circle(top, high * 0.46, C_BAND)
		draw_circle(top + Vector2(-high * 0.14, -high * 0.16), high * 0.13, Color(1, 0.8, 0.8))
	if foe.kind == "duello":
		_draw_duelist(foot, high)
		return
	if foe.kind == "kalkan" and foe.shot > 0.0 and foe.wait < 0.5:
		frame = 6
	if foe.roof:
		_stand(foe.sheet, frame, foot, high, tint, PI, flip, 0.0, squash)
	else:
		_stand(foe.sheet, frame, foot - Vector2(0, 0), high, tint, sin(foe.age * 5.0) * 0.04 if foe.mode == "yuru" else foe.tilt, flip, foe.sunk, squash)
	var area := _foe_rect(foe)
	if foe.mode == "kabar":
		# Baloncuk.
		var round_at := area.get_center()
		draw_circle(round_at, high * 0.66, Color(0.6, 0.95, 1.0, 0.2))
		draw_arc(round_at, high * 0.66, 0, TAU, 24, Color(0.8, 1.0, 1.0, 0.9), 1.5)
		draw_arc(round_at, high * 0.52, -2.6, -1.7, 8, Color.WHITE, 2.0)
	# Ateş edecek: ünlem.
	if foe.shot > 0.0 and foe.wait < 0.55 and foe.sunk < 0.3:
		text(Vector2(area.get_center().x, area.position.y - 2), "!", 14, RetroUI.ACCENT_RED)
	if foe.grudge:
		draw_arc(area.get_center(), high * 0.6, 0, TAU, 20, RetroUI.ACCENT_RED, 1.5)
		text(Vector2(area.get_center().x, area.position.y - 6), "O!", 9, RetroUI.ACCENT_RED)
	if not foe.held.is_empty():
		# Masum önde durur, titrer.
		var hold := _at(foe.x, 0, foe.z - 0.05) + Vector2(sin(clock * 30.0) * 0.6, 0)
		_stand(foe.held, 0 if foe.held == "koyun" else 6, hold, 112.0 / foe.z, _fog(foe.z), 0.0, foe.way > 5.0)
		draw_rect(Rect2(hold + Vector2(-14, -7) / foe.z * 2.4, Vector2(28, 5) / foe.z * 2.4), RetroUI.WOOD)
		text(hold + Vector2(0, 9), "MASUM", 7, RetroUI.ACCENT_GREEN)
		if foe.up:
			draw_arc(area.position + area.size * Vector2(0.5, 0.2), 60.0 / foe.z, 0, TAU, 16, Color(RetroUI.ACCENT_RED, 0.5 + 0.5 * sin(clock * 12.0)), 1.5)
	if foe.boss >= 0:
		var spot := area.position + area.size * Vector2(0.5 + foe.weak.x, foe.weak.y)
		var pulse := area.size.y * 0.13 * (1.0 + 0.15 * sin(clock * 10.0))
		draw_arc(spot, pulse, 0, TAU, 20, RetroUI.INK_BLACK, 4.0)
		draw_arc(spot, pulse, 0, TAU, 20, RetroUI.ACCENT_AMBER, 2.0)
		draw_circle(spot, 2.5, RetroUI.ACCENT_RED)
	elif foe.hp < foe.full and foe.full > 1.5:
		gauge(Rect2(area.get_center().x - 11, area.position.y - 6, 22, 2), foe.hp / foe.full, RetroUI.ACCENT_RED)


## Slop'un çıktığı yer kapağı.
func _draw_hatch(foe: Foe) -> void:
	var z := foe.z
	var wide := 74.0
	var hole := PackedVector2Array([_at(foe.x - wide, 0, z + 0.22), _at(foe.x + wide, 0, z + 0.22), _at(foe.x + wide, 0, z - 0.2), _at(foe.x - wide, 0, z - 0.2)])
	draw_colored_polygon(hole, Color("0d0814"))
	hole.append(hole[0])
	draw_polyline(hole, C_CARPET_EDGE, 1.5)
	var lid := _at(foe.x, 0, z + 0.22)
	draw_rect(Rect2(lid.x - wide / z, lid.y - 70.0 / z, wide * 2.0 / z, 70.0 / z).grow(1.0), RetroUI.INK_BLACK)
	draw_rect(Rect2(lid.x - wide / z, lid.y - 70.0 / z, wide * 2.0 / z, 70.0 / z), RetroUI.WOOD * _fog(z))


func _draw_duelist(foot: Vector2, high: float) -> void:
	var ready := draw_in <= 0.0
	_stand("taslak", 4 if ready else 0, foot, high, Color.WHITE, 0.0, true)
	var head := foot + Vector2(0, -high * 0.86)
	# Kovboy şapkası.
	for grow: float in [1.6, 0.0]:
		var tint := RetroUI.INK_BLACK if grow > 0.0 else RetroUI.WOOD
		draw_rect(Rect2(head + Vector2(-high * 0.26, -2), Vector2(high * 0.52, 4)).grow(grow), tint)
		draw_rect(Rect2(head + Vector2(-high * 0.14, -high * 0.16), Vector2(high * 0.28, high * 0.16)).grow(grow), tint)
	draw_rect(Rect2(head + Vector2(-high * 0.14, -5), Vector2(high * 0.28, 3)), C_BAND)
	text(head + Vector2(0, -high * 0.16 - 14), "ÇEK!" if ready else "BEKLE" + ".".repeat(1 + int(clock * 3.0) % 3), 22 if ready else 11, RetroUI.ACCENT_RED if ready else RetroUI.TEXT_LIGHT)


func _draw_barrel(foot: Vector2, high: float, tint: Color) -> void:
	var wide := high * 0.62
	var area := Rect2(foot.x - wide * 0.5, foot.y - high, wide, high)
	draw_rect(area.grow(1.5), RetroUI.INK_BLACK)
	draw_rect(area, C_BARREL * tint)
	draw_rect(Rect2(area.position, Vector2(wide * 0.22, high)), C_BARREL.lightened(0.3) * tint)
	draw_rect(Rect2(area.position + Vector2(wide * 0.8, 0), Vector2(wide * 0.2, high)), C_BARREL.darkened(0.35) * tint)
	for k: float in [0.0, 0.3, 0.68, 0.94]:
		draw_rect(Rect2(area.position + Vector2(-1, high * k), Vector2(wide + 2, maxf(1.0, high * 0.06))), C_BARREL.darkened(0.55) * tint)
	draw_rect(Rect2(area.position + Vector2(wide * 0.18, high * 0.4), Vector2(wide * 0.64, high * 0.24)), RetroUI.ACCENT_AMBER * tint)
	if high > 26.0:
		draw_string(THIN, area.position + Vector2(wide * 0.18, high * 0.59), "VURMA", HORIZONTAL_ALIGNMENT_CENTER, wide * 0.64, maxi(6, int(high * 0.17)), RetroUI.INK_BLACK)


func _draw_brawl(foe: Foe, foot: Vector2, high: float, tint: Color) -> void:
	# Toz topağını çiftin soldaki çizer.
	if foe.x > foe.rival.x:
		return
	var mid := (foot + _at(foe.rival.x, foe.rival.y, foe.rival.z)) * 0.5 + Vector2(0, -high * 0.45)
	for i in 9:
		var a := i * TAU / 9.0 + clock * 2.0
		var spot := mid + Vector2.from_angle(a) * high * (0.38 + 0.1 * sin(clock * 9.0 + i * 2.0)) * Vector2(1.25, 0.9)
		draw_circle(spot, high * 0.24 + 1.5, RetroUI.INK_BLACK)
	for i in 9:
		var a := i * TAU / 9.0 + clock * 2.0
		var spot := mid + Vector2.from_angle(a) * high * (0.38 + 0.1 * sin(clock * 9.0 + i * 2.0)) * Vector2(1.25, 0.9)
		draw_circle(spot, high * 0.24, Color("e8dcc8") * tint)
	draw_circle(mid, high * 0.4, Color("d8c8b4") * tint)
	var flick := int(clock * 9.0)
	var one := foe if flick % 2 == 0 else foe.rival
	stamp(one.sheet, one.first, mid + Vector2(sin(flick * 2.3), cos(flick * 1.7)) * high * 0.24, high * 0.62 / (_cell(one.sheet).y * W3Art.PX), tint, flick * 1.1)
	stamp("disket_el", 0, mid + Vector2.from_angle(flick * 2.1) * high * 0.62, high / 60.0, tint, flick * 2.1)
	for i in 3:
		var star := mid + Vector2.from_angle(clock * 5.0 + i * 2.1) * high * 0.75
		draw_rect(Rect2(star - Vector2(2, 0.5), Vector2(4, 1)), RetroUI.ACCENT_AMBER)
		draw_rect(Rect2(star - Vector2(0.5, 2), Vector2(1, 4)), RetroUI.ACCENT_AMBER)


func _draw_bullet(bullet: Dictionary) -> void:
	var at := _at(bullet.x, bullet.y, bullet.z)
	var big: float = 26.0 / bullet.z
	_oval(_at(bullet.x, 0, bullet.z), Vector2(big, big * 0.28), Color(0, 0, 0, 0.35))
	if bullet.get("wool", false):
		stamp("koyun", 0, at, 2.4 / bullet.z, Color.WHITE, clock * 9.0)
		return
	var tint: Color = C_SPARK if bullet.mine else RetroUI.ACCENT_RED
	draw_circle(at, big * 1.35 + 1.0, Color(tint, 0.28))
	draw_circle(at, big + 1.5, RetroUI.INK_BLACK)
	draw_circle(at, big, tint)
	stamp("hata", int(clock * 10.0) % 4, at, big / 7.5, Color.WHITE if not bullet.mine else C_SPARK)
	if not bullet.mine:
		var shrink := 1.0 + 1.2 * clampf(bullet.z - 1.0, 0.0, 2.0)
		draw_arc(at, big * shrink + 5.0, 0, TAU, 22, Color(1, 1, 1, 0.45), 1.0)


func _draw_near_bullets() -> void:
	for bullet in bullets:
		if bullet.z <= 1.7 and bullet.z > 0.0:
			_draw_bullet(bullet)
	for bomb in bombs:
		var t: float = bomb.t
		var at: Vector2 = (bomb.from as Vector2).lerp(bomb.aim, t) + Vector2(0, -sin(t * PI) * 70.0)
		var size := lerpf(1.3, 0.5, t)
		if bomb.big:
			stamp(bomb.sheet, 0, at, size * 1.3, Color.WHITE, t * 14.0)
		else:
			stamp("saksi", 0, at, size, Color.WHITE, t * 11.0)
			draw_rect(Rect2(at + Vector2(0, -12) * size, Vector2(3, 3)), RetroUI.ACCENT_AMBER)


func _draw_shots() -> void:
	for shot in shots:
		var t := 1.0 - 1.0 / float(shot.z)
		var at: Vector2 = (shot.from as Vector2).lerp(shot.aim, clampf(t * 1.16, 0.0, 1.0))
		var size := clampf(1.5 / float(shot.z), 0.3, 1.3)
		if shot.sheep:
			stamp("koyun", 0, at, size * 1.4 + 0.3, Color.WHITE, shot.spin)
			continue
		var back: Vector2 = (shot.from as Vector2).lerp(shot.aim, clampf(t * 1.16 - 0.14, 0.0, 1.0))
		if dolap.draw_shot(shot, back, at, size):
			continue
		match str(shot.gun):
			"zimba", "delgec":
				draw_line(back, at, Color(C_METAL, 0.4), 2.0 * size + 0.5)
				_chip(at, Vector2(9, 4) * size, C_METAL, shot.spin)
			"yazici", "faks":
				_chip(at, Vector2(12, 15) * size, C_PAPER, shot.spin)
			"tost":
				_chip(at, Vector2(15, 14) * size, C_TOAST, shot.spin)
			"modem":
				var bend := back
				for i in 5:
					var next := back.lerp(at, (i + 1) / 5.0) + Vector2(randf_range(-5, 5), randf_range(-5, 5))
					draw_line(bend, next, C_SPARK, 3.0 * size)
					draw_line(bend, next, Color.WHITE, 1.0)
					bend = next
			"koyun":
				stamp("koyun", 0, at, size * 1.7 + 0.35, Color.WHITE, shot.spin)
			_:
				_chip(at, Vector2(13, 13) * size, C_BODY_LIT if not shot.gold else RetroUI.ACCENT_AMBER, shot.spin)


func _chip(at: Vector2, size: Vector2, tint: Color, turn: float) -> void:
	draw_set_transform(at, turn)
	draw_rect(Rect2(-size * 0.5, size).grow(1.0), RetroUI.INK_BLACK)
	draw_rect(Rect2(-size * 0.5, size), tint)
	draw_rect(Rect2(-size * 0.3, size * Vector2(0.6, 0.25)), tint.darkened(0.3))
	draw_set_transform(Vector2.ZERO)


# ---------------------------------------------------------------- çizim: ön plan

func _draw_covers() -> void:
	for i in 2:
		var low := _at(COVERS_AT[i], 0, COVER_Z)
		var area := Rect2(low.x - 48, low.y - 30, 96, 32)
		_oval(low + Vector2(0, 2), Vector2(60, 8), Color(0, 0, 0, 0.4))
		if cover_hp[i] <= 0.0:
			for k in 5:
				_chip(low + Vector2(-36 + k * 18, -2 - k % 2 * 3), Vector2(16, 5), RetroUI.WOOD.darkened(0.2), k * 0.9)
			gauge(Rect2(low.x - 16, low.y - 16, 32, 3), 1.0 - cover_wait[i] / 8.0, RetroUI.ACCENT_AMBER)
			continue
		draw_rect(area.grow(2.0), RetroUI.INK_BLACK)
		draw_rect(area, RetroUI.WOOD)
		for k in 4:
			draw_rect(Rect2(area.position + Vector2(0, 8 * k), Vector2(96, 2)), RetroUI.WOOD.darkened(0.35))
		draw_rect(Rect2(area.position, Vector2(96, 3)), RetroUI.WOOD.lightened(0.35))
		for k: float in [0.06, 0.88]:
			draw_rect(Rect2(area.position + Vector2(96 * k, 0), Vector2(6, 32)), RetroUI.WOOD.darkened(0.5))
		for k in int(4.0 - cover_hp[i]):
			draw_line(area.position + Vector2(16 + k * 24, 4), area.position + Vector2(28 + k * 22, 26), RetroUI.INK_BLACK, 2.0)
		text(area.get_center() + Vector2(0, 5), "SANAT ESERİ", 8, RetroUI.PANEL_BEIGE, true, 2)
		if baki("istif"):
			for k in junk / 2:
				var pile := Vector2(area.position.x + 8 + (k * 17) % 82, area.position.y - 4 - (k / 5) * 9)
				_chip(pile, Vector2(14, 10), [RetroUI.CARDBOARD, C_METAL, C_BARREL, C_PAPER][k % 4], k * 1.3)


func _draw_pals() -> void:
	for pal in pals:
		var foot := Vector2(320.0 + pal.x - cam, PLAYER_Y + 4)
		_oval(foot, Vector2(20, 5), Color(0, 0, 0, 0.4))
		_stand(pal.sheet, int(clock * 8.0) % 6, foot, 42.0, Color.WHITE, 0.0, pad.aim.x < foot.x)
		var tip := foot + Vector2(0, -26)
		var way := (pad.aim - tip).normalized()
		draw_line(tip, tip + way * 17.0, RetroUI.INK_BLACK, 6.0)
		draw_line(tip, tip + way * 16.0, C_METAL, 3.0)
		gauge(Rect2(foot.x - 12, foot.y + 6, 24, 2), pal.left / 16.0, RetroUI.ACCENT_GREEN)


## Disket Şövalyesi'nin sırtı.
func _draw_knight() -> void:
	var foot := _feet()
	_oval(foot + Vector2(0, 1), Vector2(26, 6), Color(0, 0, 0, 0.45))
	if down > 0.0:
		_draw_repair(foot)
		return
	if safe > 0.0 and int(clock * 16.0) % 2 == 0:
		return
	var duck := _ducked()
	var moving := absf(pad.move.x) > 0.1
	var bob := absf(sin(clock * 11.0)) * 3.0 if moving else sin(clock * 2.6) * 1.0
	var turn := lean
	var pivot := foot + Vector2(0, -bob)
	if roll > 0.0:
		turn = roll_way * (1.0 - roll / ROLL_TIME) * TAU
		pivot = foot + Vector2(0, -26)
	elif duck:
		pivot.y += 11.0
	var drop := Vector2(0, 26) if roll > 0.0 else Vector2.ZERO
	if game.progress.skin in ["subaru", "ram", "rem", "aldebaran", "reinhard", "kyouma", "daru", "braun", "kurisu", "sunraku", "light", "elle", "ryuk", "gojo", "luffy", "zoro", "naruto", "goku", "guts", "frieren", "saatci", "gelgit", "kor", "tunc"]:
		var pose := 14 + (int(clock * 9.0) % 4 if moving else 0)
		var scale_y := 0.65 if duck else 0.9
		draw_set_transform(pivot + (drop - Vector2(0, 44 * scale_y)).rotated(turn), turn, Vector2(0.94, scale_y))
		draw_hunter("disket", pose, Color.WHITE)
		draw_set_transform(Vector2.ZERO)
		if roll <= 0.0:
			_draw_gun()
		return
	var low := drop
	# Bacaklar.
	draw_set_transform(pivot, turn)
	var stride := sin(clock * 11.0) * 5.0 if moving else 0.0
	if not duck:
		for side: float in [-1.0, 1.0]:
			var leg := low + Vector2(side * 8.0 - 3.0, -15 + maxf(0.0, side * stride) * 0.6)
			draw_rect(Rect2(leg, Vector2(6, 11)).grow(1.5), RetroUI.INK_BLACK)
			draw_rect(Rect2(leg, Vector2(6, 11)), C_BODY_DARK)
			draw_rect(Rect2(leg + Vector2(-2, 9), Vector2(10, 5)).grow(1.0), RetroUI.INK_BLACK)
			draw_rect(Rect2(leg + Vector2(-2, 9), Vector2(10, 5)), RetroUI.WOOD.darkened(0.25))
	# Disketin arka yüzü.
	var body := Rect2(low + Vector2(-19, -54), Vector2(38, 40))
	draw_rect(body.grow(2.0), RetroUI.INK_BLACK)
	draw_rect(body, C_BODY)
	draw_rect(Rect2(body.position, Vector2(4, 40)), C_BODY_LIT)
	draw_rect(Rect2(body.position + Vector2(33, 0), Vector2(5, 40)), C_BODY_DARK)
	# Metal sürgü ve göbek.
	draw_rect(Rect2(body.position + Vector2(9, 27), Vector2(20, 13)), RetroUI.INK_BLACK)
	draw_rect(Rect2(body.position + Vector2(10, 28), Vector2(18, 12)), C_METAL)
	draw_rect(Rect2(body.position + Vector2(13, 30), Vector2(5, 9)), C_BODY_DARK)
	var hub := body.position + Vector2(19, 16)
	draw_circle(hub, 9.0, RetroUI.INK_BLACK)
	draw_circle(hub, 7.5, C_METAL)
	draw_circle(hub, 7.5, Color(0.5, 0.55, 0.68, 0.45))
	draw_rect(Rect2(hub - Vector2(2, 2), Vector2(4, 4)), RetroUI.INK_BLACK)
	draw_rect(Rect2(hub + Vector2(3, -4), Vector2(2, 4)), RetroUI.INK_BLACK)
	# Pelerin iki yana açılır, göbek görünür.
	for side: float in [-1.0, 1.0]:
		var wind := sin(clock * 5.0 + side) * 3.0 - lean * 50.0
		var cape := PackedVector2Array([low + Vector2(side * 9.0, -51), low + Vector2(side * 21.0, -50), low + Vector2(side * 27.0 + wind, -20), low + Vector2(side * 24.0 + wind, -6), low + Vector2(side * 17.0 + wind * 0.8, -11), low + Vector2(side * 12.0 + wind * 0.6, -5), low + Vector2(side * 9.0, -20)])
		draw_colored_polygon(cape, C_CAPE)
		cape.append(cape[0])
		draw_polyline(cape, RetroUI.INK_BLACK, 1.5)
		draw_line(low + Vector2(side * 16.0, -46), low + Vector2(side * 19.0 + wind * 0.7, -14), C_CAPE_LIT, 2.0)
	# Kırmızı bant ve düğümü.
	var band := Rect2(low + Vector2(-22, -57), Vector2(44, 9))
	draw_rect(band.grow(1.5), RetroUI.INK_BLACK)
	draw_rect(band, C_BAND)
	draw_rect(Rect2(band.position, Vector2(44, 3)), C_BAND.lightened(0.3))
	for side: float in [-1.0, 1.0]:
		var knot := low + Vector2(side * 2.0, -52)
		var tip := knot + Vector2(side * 9.0 - lean * 60.0 + sin(clock * 7.0 + side) * 4.0, 17)
		draw_line(knot, tip, RetroUI.INK_BLACK, 6.0)
		draw_line(knot, tip, C_BAND.darkened(0.1), 3.5)
	draw_circle(low + Vector2(0, -52), 4.0, RetroUI.INK_BLACK)
	draw_circle(low + Vector2(0, -52), 2.8, C_BAND.lightened(0.15))
	draw_set_transform(Vector2.ZERO)
	if roll <= 0.0:
		_draw_gun()


func _draw_gun() -> void:
	var root := _gun_root()
	var way := _gun_way()
	var turn := way.angle()
	var back := Vector2.ZERO - way * kick * 4.0
	var flip := -1.0 if way.x < 0.0 else 1.0
	var twins := has_up("ikiz")
	for n in (2 if twins else 1):
		var off := Vector2.ZERO
		var bend := 0.0
		if twins:
			off = way.orthogonal() * (5.0 if n == 0 else -5.0)
			bend = (sin(clock * 34.0) * 0.6 * (1.0 if n == 0 else -1.0)) if quarrel > 0.0 else (0.12 if n == 0 else -0.12)
		draw_set_transform(root + back + off, turn + bend, Vector2(1.0, flip))
		dolap.draw_held(combo("kizgin") and heat_up >= 3.0)
		if combo("gece"):
			stamp_blade()
		if twins:
			draw_circle(Vector2(20, -3), 3.0, Color.WHITE)
			draw_circle(Vector2(21, -3), 1.4, RetroUI.ACCENT_RED if quarrel > 0.0 else RetroUI.INK_BLACK)
	draw_set_transform(Vector2.ZERO)
	# Eldivenli el.
	var hand := root + back + way * 3.0
	draw_circle(hand, 5.5, RetroUI.INK_BLACK)
	draw_circle(hand, 4.2, C_PAPER)
	if kick > 0.6:
		draw_circle(muzzle, 6.0 * kick, Color(1.0, 0.85, 0.4, 0.8))
		draw_circle(muzzle, 3.0 * kick, Color.WHITE)
	if quarrel > 0.0:
		text(root + Vector2(8, -28), "@#!%", 9, RetroUI.ACCENT_RED)


## Makas süngü; boştayken sönük.
func stamp_blade() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(20, 6), Vector2(42, 3), Vector2(20, 11)]), C_METAL if bayonet <= 0.0 else C_METAL.darkened(0.5))
	draw_colored_polygon(PackedVector2Array([Vector2(20, 9), Vector2(40, 13), Vector2(20, 14)]), C_METAL.darkened(0.2) if bayonet <= 0.0 else C_METAL.darkened(0.6))


func _draw_repair(foot: Vector2) -> void:
	stamp("disket", 0, foot + Vector2(0, -10), 1.0, Color(0.75, 0.75, 0.85), PI * 0.5)
	for i in 3:
		var star := foot + Vector2(cos(clock * 4.0 + i * 2.1) * 26.0, -44 + sin(clock * 4.0 + i * 2.1) * 6.0)
		draw_rect(Rect2(star - Vector2(2, 2), Vector2(4, 4)), RetroUI.ACCENT_AMBER)
	var area := Rect2(foot.x - 78, foot.y - 108, 156, 46)
	box(area, RetroUI.PANEL_BEIGE, 2.0)
	draw_rect(Rect2(area.position, Vector2(156, 12)), C_BODY)
	text(area.position + Vector2(78, 10), "DİSKET ONARILIYOR", 9, RetroUI.TEXT_LIGHT, true, 0)
	gauge(Rect2(area.position + Vector2(10, 19), Vector2(136, 6)), 1.0 - down / REPAIR, RetroUI.ACCENT_GREEN)
	text(area.position + Vector2(78, 39), "Tıkla, çabuk bitsin. Dalga bir geri.", 9, RetroUI.TEXT_DARK, true, 0)


func _draw_dark() -> void:
	var fade := clampf(minf(event_left, EVENT_TIME - event_left) * 2.0, 0.0, 1.0)
	var near := 46.0
	var far := 96.0
	var shade := Color(0.03, 0.01, 0.07, 0.9 * fade)
	var clear := Color(shade, 0.0)
	for i in 24:
		var a := Vector2.from_angle(i * TAU / 24.0)
		var b := Vector2.from_angle((i + 1) * TAU / 24.0)
		draw_polygon(PackedVector2Array([pad.aim + a * near, pad.aim + b * near, pad.aim + b * far, pad.aim + a * far]), PackedColorArray([clear, clear, shade, shade]))
		draw_colored_polygon(PackedVector2Array([pad.aim + a * far, pad.aim + b * far, pad.aim + b * 900.0, pad.aim + a * 900.0]), shade)
	# Karanlıkta yalnız gözler.
	for foe in foes:
		if foe.gone or foe.sunk > 0.4 or foe.kind == "varil":
			continue
		var area := _foe_rect(foe)
		var eye := area.position + area.size * Vector2(0.5, 0.3)
		var wide := maxf(2.0, area.size.x * 0.08)
		draw_rect(Rect2(eye + Vector2(-wide * 2.0, 0), Vector2(wide, wide)), Color(RetroUI.ACCENT_AMBER, fade))
		draw_rect(Rect2(eye + Vector2(wide, 0), Vector2(wide, wide)), Color(RetroUI.ACCENT_AMBER, fade))
	for bullet in bullets:
		if bullet.z > 0.0 and not bullet.mine:
			draw_circle(_at(bullet.x, bullet.y, bullet.z), 14.0 / bullet.z, Color(RetroUI.ACCENT_RED, 0.8 * fade))


func _draw_talks() -> void:
	for talk in talks:
		var at := _at(talk.x, talk.y, talk.z)
		var wide := THIN.get_string_size(talk.words, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x + 10.0
		at.x = clampf(at.x, wide * 0.5 + 6.0, 634.0 - wide * 0.5)
		at.y = clampf(at.y - 10.0, 62.0, 300.0)
		var area := Rect2(at.x - wide * 0.5, at.y - 12, wide, 13).abs()
		box(area, RetroUI.PANEL_BEIGE)
		draw_colored_polygon(PackedVector2Array([Vector2(at.x - 4, area.end.y), Vector2(at.x + 4, area.end.y), Vector2(at.x, area.end.y + 6)]), RetroUI.PANEL_BEIGE)
		draw_string(THIN, Vector2(area.position.x + 5, area.end.y - 3), talk.words, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, RetroUI.TEXT_DARK)


# ---------------------------------------------------------------- çizim: gösterge

func _draw_hud() -> void:
	# Dalga çubuğu.
	var boss: Foe = null
	for foe in foes:
		if foe.boss >= 0 and not foe.gone:
			boss = foe
	if boss != null:
		gauge(Rect2(200, 40, 240, 6), boss.hp / boss.full, RetroUI.ACCENT_RED)
		text(Vector2(320, 37), BOSSES[boss.boss].name, 10, RetroUI.ACCENT_RED)
	elif yol.active:
		yol.draw_hud()
	else:
		gauge(Rect2(260, 40, 120, 4), float(wave_kills) / _quota(), RetroUI.ACCENT_GREEN)
		text(Vector2(320, 37), "DALGA %d" % wave, 10)
	if yol.veil > 0.0:
		draw_rect(Rect2(-12, 22, 664, 350), Color(Color("0d0814"), clampf(yol.veil, 0.0, 1.0)))
	if event >= 0:
		_draw_banner(EVENTS[event].name, EVENTS[event].text, event_left / EVENT_TIME, RetroUI.ACCENT_AMBER)
	elif backwards > 0.0:
		_draw_banner("TERS POLİGON", "Slop'lar kaçıyor, üç kat öder. Koyunlar silahlı.", backwards / 12.0, C_SICK)
	if gift >= 0:
		var name_of: String = GIFTS[gift].name
		box(Rect2(272, 50, 96, 13), C_BODY_DARK, 1.0)
		draw_rect(Rect2(272, 61, 96.0 * gift_left / GIFT_TIME, 2), C_SPARK)
		text(Vector2(320, 59), name_of, 8, C_SPARK, true, 2)
	# Kalpler.
	for i in _most_hearts():
		_heart(Vector2(14 + i * 15, 347), i < hearts)
	# Silah adı, bomba.
	text(Vector2(8, 335), "%s  Sv.%d" % [dolap.title_of(dolap.tool()), dolap.tool().lv], 9, RetroUI.TEXT_LIGHT, false)
	dolap.draw_hud()
	var ready := bomb_wait <= 0.0
	box(Rect2(604, 326, 26, 26), RetroUI.HEADER_DARK if not ready else RetroUI.WOOD)
	stamp("saksi" if ammo.is_empty() else ammo[-1], 0, Vector2(617, 339), 0.62 if ammo.is_empty() else 0.5, Color.WHITE if ready or not ammo.is_empty() else Color(0.4, 0.4, 0.5))
	if not ready and ammo.is_empty():
		var share := bomb_wait / _bomb_time()
		draw_rect(Rect2(604, 326, 26, 26.0 * share), Color(0, 0, 0, 0.55))
	if ammo.size() > 0:
		text(Vector2(626, 352), str(ammo.size()), 10, RetroUI.ACCENT_AMBER)
	text(Vector2(617, 322), "SAĞ TIK", 7, RetroUI.TEXT_LIGHT if ready else RetroUI.TEXT_DIM)
	if bites > 0:
		text(Vector2(8, 290), "HAM x%d" % bites, 9, W3Forms.tint("obur"), false)
	# Seri.
	if chain >= 2.0:
		var mult := _chain_mult()
		var hot := clampf((mult - 1.0) / (0.6 + up("seri")), 0.0, 1.0)
		var tint := RetroUI.TEXT_LIGHT.lerp(RetroUI.ACCENT_AMBER, hot)
		var beat := 1.0 + 0.12 * maxf(0.0, chain_left - 3.1) / 0.3
		text(Vector2(560, 338), "x%.1f" % mult, int(20 * beat), tint)
		text(Vector2(560, 349), "SERİ %d" % int(chain), 8, tint)
		gauge(Rect2(536, 353, 48, 2), chain_left / 3.4, tint)
	_draw_sight()


func _draw_banner(title: String, words: String, share: float, tint: Color) -> void:
	var wide := maxf(BOLD.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x, THIN.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x) + 16.0
	var area := Rect2(8, 28, wide, 28)
	box(area, RetroUI.HEADER_DARK)
	draw_rect(Rect2(area.position, Vector2(3, 28)), tint)
	draw_string(BOLD, area.position + Vector2(8, 11), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, tint)
	draw_string(THIN, area.position + Vector2(8, 21), words, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, RetroUI.TEXT_LIGHT)
	draw_rect(Rect2(area.position + Vector2(3, 26), Vector2((wide - 3) * clampf(share, 0, 1), 2)), tint)


func _heart(at: Vector2, full: bool) -> void:
	var tint := RetroUI.ACCENT_RED if full else Color("4a3a4e")
	for grow: float in [1.5, 0.0]:
		var paint := RetroUI.INK_BLACK if grow > 0.0 else tint
		draw_rect(Rect2(at + Vector2(-5, -4), Vector2(4, 5)).grow(grow), paint)
		draw_rect(Rect2(at + Vector2(1, -4), Vector2(4, 5)).grow(grow), paint)
		draw_rect(Rect2(at + Vector2(-4, -2), Vector2(8, 5)).grow(grow), paint)
		draw_rect(Rect2(at + Vector2(-2, 2), Vector2(4, 3)).grow(grow), paint)
	if full:
		draw_rect(Rect2(at + Vector2(-4, -3), Vector2(2, 2)), Color(1, 0.8, 0.8))


func _draw_sight() -> void:
	var at := pad.aim
	var gap := 5.0 + kick * 4.0
	var tint := RetroUI.TEXT_LIGHT
	for foe in foes:
		if not foe.gone and foe.sunk < 0.6 and _foe_rect(foe).has_point(at):
			tint = RetroUI.ACCENT_RED
			break
	for way: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		draw_line(at + way * gap, at + way * (gap + 7.0), RetroUI.INK_BLACK, 4.0)
	for way: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		draw_line(at + way * gap, at + way * (gap + 6.0), tint, 2.0)
	draw_rect(Rect2(at - Vector2.ONE, Vector2(2, 2)), tint)
