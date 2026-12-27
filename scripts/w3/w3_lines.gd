class_name W3Lines
extends RefCounted
## BULDOK'un sözleri. "s|" salak hali (köşeden konuşur, oyunu durdurmaz), "l|" LOCK IN hali (oyun durur, tek cümle).
## [EYLEM] yazan yerler o anki tuşla doldurulur.

## İlk karşılaşma (w3_tanisma_ui.gd, biçimi orada yazar): Disket burada ilk kez konuşur, Buldok da kokuyu ona söylemez.
const MEET: Array[String] = [
	"b!tut|Kıpırdama.",
	"b!tut|Bu masaüstünün bekçisi benim. O kutuya çöp girer. Çöp geri çıkmaz.",
	"b!kokla|Dur bakayım. Sen nesin?",
	"b!kokla|Pas. Lehim. Kutunun en dibi. Bir de... kurşun kalem.",
	"b!tut|Dosya değilsin. Slop da değilsin. Böyle bir varlığı ilk kez kokluyorum.",
	"b!derin|Altında bir koku daha var. Çok eski bir...",
	"x!cakis|",
	"x!kac|",
	"t!uzak|Tarak. Kolonya. Kesilmiş bit. Yok canım. O olamaz.",
	"b!uzak|O kutudan bugüne kadar tek bir kişi çıktı. Sen ikincisin.",
	"b!uzak|Şimdi söyle. Master of Bits'i nereden tanıyorsun? BİTTEKİN'i!",
	"i!sok|Bittekin mi? Ağacın dibinde horlayan Bittekin mi? Ben o unvanı uydurdu sanıyordum!",
	"i!sok|Cevap vermem lazım. Ama ben bugüne kadar hiç konuşmadım ki.",
	"d!dene|",
	"d!sok|Bu ses... BENDEN Mİ ÇIKTI?",
	"d!coskun|KONUŞUYORUM! Ağzım varmış! Bunca zaman boşuna susmuşum!",
	"b!uzak|O da uzun uzun susmuştu. Sonra tek bir cümle kurdu. Hâlâ ezberimde.",
	"f:birinci|",
	"d!konus|İlk kelimem onun adı oldu.",
	"b!yakin|O zaman boşa harcamamışsın. Adın ne?",
	"d!konus|Bana SÜMÜK derdi. \"İtirazın varsa ağzınla söyle\" derdi. İtirazım var. Adım DİSKET.",
	"b!yakin|Memnun oldum, Disket. Geçebilirsin.",
	"t!yakin|Allah Allah... Kutudaki kokusu kırk yıllık. Bunun üstündeki ise TAZE. Şimdilik söylemeyeyim.",
	"s@masa|HAV! Ne diyordum? Ha! Ben BULDOK! BUL artı .DOC! Aranan her şeyi bulurum. Bir kere doğrusunu bile buldum.",
	"s@masa|Burası MASAÜSTÜ, kapısı da benim! Buraya tek slop çıkamaz. Geçen gün biri çıktı, ısırdım. Kendi kuyruğummuş.",
	"s@dosya|Çıkamayınca hepsi AŞAĞIDA birikti. Dosyaların içinde yaşıyorlar. Ucube ucube! Biri bana 'tebrikler, kazandınız' dedi. Neyi kazandım?",
	"b@kat|Ben kapıyı bırakamam. Sen inebilirsin. Kat kat. Her katın derdi başkadır.",
	"s@para|Her katta sana FİŞ keseceğim! Yedi iş yazar, beşini yap! Her iş bir basamak, PARA da kapıya! İn, yine yap, yine in! Ben olsam ilk katta uyurdum.",
	"d@dip|En dipte ne var?",
	"b@dip|İnip de anlatan olmadı.",
	"d!bicak|O zaman ilk ben anlatırım. Artık konuşabiliyorum.",
]
const TALKS: Dictionary[String, Array] = {
	"tanisma": [
		"s|Merdiven ortada. [w3_down] aşağı kaydırır. Bir şeyin yanında kart çıkarsa [w3_act] bas. Ben yukarıyı kollarım. Düşmesin diye.",
		"s|Her katta BAŞKA bir oyun var. Balık, parkur, silah... Aynı kata iki kere bastıysan bilgisayar bozulmuştur. Zaten bozuk.",
	],
	# Katlar: "<id>" odaya ilk giriş, "kapi_<id>" kapısı açılınca, "kat_<id>" makineye ilk oturuş
	"gol": ["s|GÖL! Klasörün içinde! Kim koymuş bunu? Islak mı? Islak.", "s|Şu parlayan makine oyunun kendisi. Önünde dur, [w3_act]. Yanındaki TEZGÂH da dükkân. Sen basmadan hiçbir şey satın alınmaz. Eskiden alınıyordu. Dava ettiler."],
	"kat_gol": ["s|At kancayı suya, balık YUTSUN. Yutunca o balık SENSİN! Ben de bir kere kemik yuttum. Kemik olmadım ama. Denedim.", "s|Sonra daha büyüğüne yutul, sonra daha da büyüğüne! Hat bitmeden yukarı çek, havada tıkla: içinden hep sen çıkıyorsun. Saydım. Çok varsın."],
	"kapi_parkur": ["s|Kapı açıldı! İçeriden ayak sesi geliyor. Senin ayak sesin. Sen buradasın ama."],
	"parkur": ["s|PARKUR SALONU! On altı parkur! Her biri TEK numara öğretir: duvar, dosya silme, KAÇMA... Ben 'otur' biliyorum. Yetiyor."],
	"kosu": ["s|Yeşil BAŞLA kapısından geç, tur başlar. Düşersen son diskete dönersin. Düşmezsen de bana haber ver, inanmam.", "s|Koşarken de [w3_act] tezgâhı açar, [w3_out] salona döndürür. Kaçış yok. Yani var, [w3_out] işte."],
	"ilk_tur": ["l|Dur. Sistem o turu KAYDETTİ.", "l|Şu koşan şey sensin. Ama sen buradasın.", "s|SEN - Kopya! Bedava işçi! Turunu senin yerine koşar, parayı sana getirir. Daha hızlı koşarsan o da hızlanır.", "s|Tezgâhtan yenisini çıkar. Kopyanın kopyasının kopyası biraz... şey oluyor. Kafası filan. Bakma, alınıyorlar."],
	"kapi_poligon": ["s|Aşağıdan 'dan dun' sesi geliyor. Ya biri çivi çakıyor ya da hepimiz öldük."],
	"poligon": ["l|Galeri ele geçirilmiş. Rehineler var.", "s|Sana SİLAH veriyorlar! Bana vermediler. Patim tetiğe sığmıyor. Bir de geçen seferki olay var."],
	"kat_poligon": ["s|Fareyle nişan al, sol tık. [w3_left] [w3_right] kaçar. Silahın büyüdükçe karşı taraf da ateş etmeye başlar. Adil!", "l|Gelen mermiyi havada vur. Rehinenin arkasındakini vur. Rehineyi vurma."],
	"kapi_maden": ["s|Bu kapıdan nane kokusu geliyor. Dosyanın adı gülümse_son(2).png. Birincisi neden silinmiş? Sanırım ISIRMIŞ."],
	"maden": ["s|Bu resmi yapay zekâ çizmiş. 'Güzel bir gülüş' demişler, DEV bir şey çıkmış. Uyuyor. İçinde dişler, taksiler, bir de piyano var. Sessiz ol. BEN SESSİZİM!"],
	"kat_maden": ["s|Matkaba bin, fareyle yön ver. KENDİ İZİNİ KAPATINCA çevirdiğin parça yerinden KOPAR, içindeki her şey bizim! Resimden parça kesiyoruz. Sanatçı zaten robottu.", "l|Dev uyanırsa hapşırır. Dışarı uçarsın. Para cebinde kalır."],
	"kapi_kuzu": ["l|Sessizlik. Fazla sessizlik.", "s|Kestiğin her kısayolun hayaleti burada toplanmış. Toplantı yapıyorlar. Gündemde bir tek madde var."],
	"kuzu": ["s|KUZULAR! Hepsi! Kızgın! Bana bakmıyorlar, SANA bakıyorlar. İyi. Yani kötü. Bana iyi."],
	"kat_kuzu": ["s|Sen yalnız KAÇ, silahlar kendi ateş eder. Mavi kırıntıları topla, seviye atla, üç karttan birini seç. Ben hep ortadakini seçerim. Hep yanlış."],
	"kapi_piyango": ["s|Tıngır mıngır! Ampul ışığı! Burada bir makine var, 'KAZANDINIZ' diye bağırıyor. Daha oynamadık."],
	"piyango": ["l|Kasa her zaman kazanır. Bu makine bozuk. Yani biz kazanırız.", "s|Topu at, çiviye çarpsın. Her çivinin ayrı bir derdi var. Biri âşık. Hangisi, söylemem."],
	"kat_piyango": ["s|Nişan al, sol tık, TOP GİTTİ. Düşerken de boş durma, dürt! Makineyi sallamak yasak. Salla."],
	"kapi_bufe": ["s|YEMEK KOKUSU! Çekil! ÇEKİL! ...Kapı daha açılmamış. Açıldı mı? AÇILDI!"],
	"bufe": ["s|SLOP BÜFE! Bütün katların kuyruğu burada birleşiyor. Hepsi aç. Ben de. Beni de sıraya yaz.", "s|Gölde tuttuğun balıklar burada malzeme oluyor. Onlara söyleme. Akşam yemeği sanıyorlardı. Doğru sanmışlar."],
	"kat_bufe": ["s|Balondaki siparişi rakam tuşlarıyla diz, pişeni TAM zamanında al, ver gitsin. Geç kalırsan müşteri tezgâhı yer. Mecazi değil."],
	"kapi_etiket": ["s|Kapının üstünde 'BURAYA İLAN YAPIŞTIRMAYIN' yazıyor. Onu da ilanın üstüne yapıştırmışlar."],
	"etiket": ["s|ETİKET SÖKME! Eşyaları reklamla o kadar kaplamışlar ki neyin ne olduğu belli değil. Ben birini koltuk sandım, YAZICIYMIŞ.", "l|Altta bir şey var. Kazımadan bilemeyiz."],
	"kat_etiket": ["s|Köşesinden tut, YAVAŞ çek. Kopunca sakın bırakma, arkası yapışkan! Öbürlerine sür, koca bir yumak yap, SONRA bırak. Ben bıraktım, patime yapıştı."],
	"kapi_beyan": ["s|DUR! Gümrük var. Bir şey saklıyorsan şimdi söyle. Ben dün burnumu unuttum, bugün iki tane verdiler."],
	"beyan": ["s|Şunun sekiz kolu var. Kâğıda iki çizmiş. Bas bakalım, hangisi doğruymuş.", "s|Düşen kolu bana ver. Sırtımda yıllardır kaşıyamadığım bir yer var."],
	"kat_beyan": ["s|Belgeye BAS, kâğıtta ne varsa O OLUR! Düşeni sıradakine tak. Aynı dertten çok gelirse sağ tıkla kararı duvara as, kendi kendine bassın."],
	"kapi_asfalt": ["s|Aşağıdan korna sesi geliyor. Yerin altında trafik var. Bir de derler ki kiralar yüksek."],
	"asfalt": ["s|YOL! Hem de katlanıyor! Bizim araba bir küvet. Direksiyonu musluk, sağa çevirince sıcak su geliyor.", "l|Yolu katla. Bırakınca trafik havalanır. Kasko bunu karşılamaz."],
	"kat_asfalt": ["s|BASILI TUT, yol önünde akordiyon gibi katlansın. BIRAK, dalga öndekileri havaya fırlatsın! Farklı renkleri aynı anda katlarsan karışırlar."],
	"kapi_hece": ["s|İçeriden biri KOL diye bağırdı. Kapıyı içeriden açtı. Kendi hâlâ içeride."],
	"hece": ["s|Canlı yayına bağlandık! Ben bir kere BURUN dedim, üç gündür üstümden geçiyorlar.", "l|Ne söylerse ağzından o çıkıyor. Ağzını sen tut."],
	"kat_hece": ["s|Avı göster, sol tuşu BASILI TUT. KOOOOL uzasın. Değince BIRAK! Ben de tuttum. Şimdi mikrofonu nasıl bırakacağımı bilmiyorum."],
	"kapi_gulle": ["s|Kapının altından biri kokluyor. Ben buradayım! O zaman... içerideki ben kimim?"],
	"gulle": ["s|Bu benim KOPYAM! Boynunda (2) yazıyor. Kokusunu aldığı her eve giriyor. Kapıdan değil, duvardan.", "l|Tasmayı sen tut. Ev zaten örnek daire. Kötü örnek."],
	"kat_gulle": ["s|Sol tuşa BAS, geri ÇEK, BIRAK: gülle gibi gitsin! Uçarken BASILI TUT, tasma direğe dolansın. Dönerken bıraktığın yöne savrulur."],
	"kapi_ust": ["s|Bu kapının üstünde kapı var. Onun üstünde de kapı var. Hepsinde çarpı var ama hiçbiri kapanmıyor."],
	"ust": ["s|Masaüstü! Üstünde masa yok ama. Balık yürüyor, kardan adam terliyor. Hepsi YANLIŞ pencerede kalmış.", "l|Pencereleri üst üste koy. Aralarında bir yer doğar. Onlar orayı arıyor."],
	"kat_ust": ["s|Pencereyi TUT, SÜRÜKLE, öbürünün üstüne bindir! Kesiştiği yer CANLANIYOR. Balonda hangi iki renk var, ona bak. Ben ikisini de yaladım."],
	"kapi_ameliyat": ["s|İçeriden 'bip bip' sesi geliyor. Kapıda da 'çift tıklamadan girmeyin' yazıyor. Bir kere tıkladım, kapı bana baktı."],
	"ameliyat": ["s|Burası onarım servisi! Şu kedi iki kafalı, şu müdür karnında koltuk taşıyor. Hepsi iyi, sadece İÇLERİ DOLU.", "l|Organı eline al, onunla çalış. Ben tutmam. O tutsun."],
	"kat_ameliyat": ["s|Akciğere ÇİFT TIKLA, artık elin o! Üfle, içindekiler kenardan fırlasın. Başka organa da çift tıklarsan İKİSİNİ DİKİYORSUN. Diploma sormadılar."],
	"kapi_korku": ["s|Kapının altından mor ışık sızıyor. İçeride biri çığlık attı, sonra özür diledi. Ben girmem. Sen gir, anlat."],
	"korku": ["s|Gece bekçisi istifa etmiş. Ekranlarda altı oda canavar var ve HEPSİ KENDİNDEN KORKUYOR. Ayna almamışlar çünkü.", "l|Ben canavar değilim. Yine de o ekrana bakmam."],
	"kat_korku": ["s|Bir canavarı TUT, görüntüsü eline gelsin. Yanına BIRAK, kendini görsün: ters yöne kaçar! Uzak kapıya koştur, yolda ötekilere de çarpar. Sen bak, ben korkayım."],
	# Ortak işler
	"hedef": ["s|BEŞ İŞ TAMAM! Beş basamağın hazır. Yeğenim ustadır, işe göre basamak verir. İş yoksa basamak yok. Prensipli çocuk.", "s|İskelede [w3_act] bas, basamak dizsin. BASILI TUT, art arda dizsin. Ama yedi işi de bitirirsen bir YAVRU bedava. Benden değil, fişten."],
	"basamak": ["s|Ustası benim yeğen. Ölçü almaz."],
	"ucube": ["s|UCUBE GELİŞTİRME aldın! Bunlar sayı büyütmez, oyunu BOZAR. Yanında bir de bedeli yazar. Ben okumadım, imzaladım.", "s|Bir ucube bir başkasıyla buluşursa KOMBO olur. [slopdex] tuşundaki KATALOG'a yazılır. Orada her şey yazar. Benim boyum bile."],
	"kombo": ["s|KOMBO! İki şey aldın, üçüncüsü BEDAVA doğdu! Doktor buna bir isim vermişti, unuttum.", "s|[slopdex] ile KATALOG'u aç, hangi iki şeyin tuttuğu yazıyor. Bazıları iki AYRI kattan."],
	"baki_kombo": ["l|Baki'nin formu ile geliştirmen birbirini tanıdı.", "s|Her katta beş form, beş ayrı kombo var! Baki söylemedi çünkü 'sormadın' dedi. Sordum. 'Köpeklere söylemem' dedi."],
	"kopya": ["s|Kopyaladın! Elinde duruyor bak, bıçağın rengi değişti. Şimdi BAŞKA kata git, boş yuvada [w3_paste]. Yol boyunca ıslatma. Göl hariç."],
	"ilk_yapis": ["l|Güzel. Kural artık orada da yaşıyor.", "s|Makineye otur, FARKI GÖR! Oyunun içine karıştı. Her yeni karışım da bütün gelire kalıcı +%5. Matematik bu, yalamadım.", "s|Yuvada [w3_strip] ile sökersin. RAM kaçsa o kadar kopya durur. Sökünce kopya ölmez, sadece küser."],
	"karisim_6": ["s|Altı karışım! Yetmiş tane varmış. Matematiğim iyidir, parmağım yok ama."],
	"karisim_12": ["l|Yirmi karışım. Yarısını geçtin.", "s|Bana bir şey bırakmadın. Gurur duyuyorum. Bir de açım."],
	"ilk_dusus": ["s|Düştün! Yer orada değildi, ben de fark ettim. Kapıda bekleyen disket seni geri veriyor."],
	"cok_dusus": ["s|Ensenden tutup taşıyayım mı? [w3_strip] bas. Süren sekiz saniye uzar, gururun biraz kısalır."],
	"tasindi": ["s|Hop! Annem de beni böyle taşırdı. Ağzında. Üç şehir."],
	"hareket_duvar": ["s|Artık DUVARDAN zıplıyorsun! Duvara yaslan, [w3_jump]. Ben duvara yaslanınca duvar yıkılıyor."],
	"hareket_cift": ["s|ÇİFT ZIPLAMA! Havadayken bir daha [w3_jump]. Neye basıyorsun orada, hava mı? Havaya basılmaz ki. Neyse."],
	"hareket_atil": ["s|ATILMA! [w3_dash] bas, fırla. Ateşin içinden bile geçersin. Kuyruğun yoksa tabii. Bende var, denemedim."],
	"hareket_turbo": ["s|TURBO tuşuna bastın! Eski bilgisayarlarda vardı bu. Ne işe yaradığını kimse bilmezdi. Koşturuyormuş."],
	"kopya_kafa": ["s|Kendi kafana bastın! Ve ZIPLADIN! Kopyaların merdiven gibi. Aile terbiyesi sıfır, faydası yüz."],
	"altin_yol": ["s|GİZLİ ALTIN KISAYOL! Bütün gelir kalıcı +%5! Her parkurda bir tane saklı. Kokusunu aldım ama yerini unuttum."],
	"altin_madalya": ["l|Altın süre. Kopyaların artık senden hızlı bir şeyi taklit ediyor.", "s|Yani seni! ...Ben de altın madalya aldım bir kere. Çikolataymış."],
	"kapak": ["l|Kokusu buraya kadar geliyor. Bedava olan hiçbir şey bedava değildir.", "s|İçeride bir kurulum sihirbazı var. Simgeyi iki kere kes, açılır. Bir de arenanın yuvasına kural yapıştırabilirsin, orası RAM yemiyor!"],
	"boss": ["s|Sana ne atarsa MAKASLA KES! Sağ tıkla çiz, kendi düğmesi kafasına dönsün! Bir çizgiye ne kadar çok şey sığarsa o kadar acıyor. Ben bir kere dört pizzayı tek çizgide kestim. Pizzalar masumdu."],
	"takildi": ["s|%99'da takıldı! ŞİMDİ! Yumuşadı! Isır! Yani kes!", "s|Takılınca iki kat acıyor. Benim bilgisayar da böyle. Ama o bana acıyor."],
	"ofke": ["l|Pencere bitti. İçinden geriye bu kaldı. Artık kurulum yapmıyor. Bağırıyor."],
	"kaybetti": ["s|Seni kaldırdım. Aslında başka bir şeyi arıyordum ama sen çıktın.", "s|Bıçakla ona vur, makas dolsun. Makasla attıklarını kes. Kestikçe kombo uzuyor, kombo uzadıkça makas daha hızlı doluyor. Yenildiğin formun bir gerisinden başlarsın. Ben hep baştan başlarım. Unuttuğum için."],
	"cikti_basyapit": ["s|Büfenin köşesine bir TUVAL kurulmuş! Az önce yoktu. Boyası ıslak. Yaladım.", "l|Üstündeki çizimleri tanıyorum. Senin elin. Altındaki imza senin değil. Yanına git, [w3_act]."],
	"kat_basyapit": ["s|Sol tıkla çiz! Çizdiğin gerçek oluyor. Onun attığı da senin çizimin. Üstünü çiz, geri al!"],
	"yendi_basyapit": ["l|İlk kez kendi adını bir resmin altına yazdın.", "s|Ben de patimi bastım. Kenara. Küçük. ...Orta boy. Gelir de bir buçuk katına çıktı!"],
	"cikti_duzelt": ["s|Hece dükkânında bir KÜRSÜ belirdi! Üstünde kitap var. Bana 'Buldok mu demek istedin' dedi. Evet dedim. Çok utandım.", "l|O kitap herkesin sözünü düzeltir. Kimse istemeden. Yanına git, [w3_act]."],
	"kat_duzelt": ["s|Kelimeye tıkla! Bir harfi değişsin, senin olsun! TAŞ attı, KUŞ yaptım. Ben değil, sen yap."],
	"yendi_duzelt": ["l|Cümle artık doğru. Kürsüdeki çerçeveye bak.", "s|Beni BULDOZ diye düzeltmişti. Hoşuma gitmişti. Gelir de bir buçuk katına çıktı!"],
	"zafer": ["l|Bitti. Temiz iş.", "l|Ama yere bak. Arenanın altı boşmuş. Oradan gelen koku seninki.", "s|YÖNETİCİ İZNİ kazandın! Gelir iki katı, bir kopya daha. Ben izin almadan da giriyordum gerçi.", "s|Merdiven aşağı DEVAM ediyor! [w3_down] bas, in. Usta kapağı takmayı unutmuş. Zaten hiç takmamış."],
	"devami": ["s|Bu kapı SÜSMÜŞ! Kolunu bile çizmişler. Isırdım, boya. Asıl yol ortada, merdivenin altında."],
	"hareket_cirt": ["s|CIRT CIRT! Tavana yapışıyorsun! [w3_up] basılı tut. Ben de yapıştım bir kere. Sakızmış."],
	"hareket_cetvel": ["s|CETVEL! Havada [w3_dash] bas, [w3_jump] tut: dümdüz gidiyorsun! Hayatımda ilk defa düz bir şey gördüm."],
	"hareket_kaydir": ["s|KAYDIRMA! Atılırken [w3_jump] bas, hızın kesilmesin. Ben karnımın üstünde kaydım. Göbeğim parladı."],
	"kural_kavga": ["s|KAVGA kuralı! Sen vurma, bırak birbirini dövsünler. Kazanan şişince yersin. Yani kesersin."],
	"hareket_gorev": ["s|GÖREV YÖNETİCİSİ! Duvardan zıplayınca atılman yenileniyor. Artık hiç yere inmesen de olur. İn ama, özlüyorum."],
	"hareket_cep_zipla": ["s|CEBİN VAR ARTIK! İçinde ZIPLA.DLL. Havada [w3_down] bas, silinsin. Benim cebimde kemik vardı. Sildim. Pişmanım."],
	"hareket_panik": ["s|PANİK AYAK! Kayıt noktasından sonra deli gibi koşuyorsun. Ben de elektrik süpürgesinden sonra öyle koşuyorum."],
	"hareket_cep_roket": ["s|Cebe ROKET sığdı! Haritanın altından seç. Cepte roket taşımak yasak. Ben söylemedim, sen duymadın."],
	"hareket_sans": ["s|GÖRMEDİM SAY! Turda bir kere çukur seni geri tükürüyor. Tadın kötüymüş. Ben biliyordum, yalamıştım."],
	"hareket_kafa": ["s|KAFA ATLETİ! Kopyanın kafasına basınca iki kat uçuyorsun. Kopya itiraz etti. Kafası yassı, anlamadım."],
	"hareket_cep_dev": ["s|Cebinde DEV taşıyorsun! Sil, büyü, duvarı del. Ben dev oldum bir kere. Rüyaymış. Yatak küçüldü."],
	"hareket_cep_don": ["s|DON.DLL cepte! Her şey duruyor, sen durmuyorsun. Ben de mama gelene kadar öyle bakıyorum."],
	"hareket_cift_cep": ["s|ÇİFT CEP! SYSTEM32 silindi! İki dosya birden taşırsın. Bilgisayar neden çalışıyor, hiç sorma."],
	"yavru": ["s|YAVRU ALDIN! Benim yeğen! Ya da kardeşim! Sen yokken de avlanır, mamasını kendi bulur."],
	"kart": ["s|[tree] ile defteri aç, orada kart var. Veresiye yazıyorlar. Ödeyen yok, bilgin olsun."],
	"carpti": ["s|Çarpınca cebinden para döktün. Topladım. Yedim. Metalmiş."],
	"baki_form": ["s|Başka bir sen olmuşsun! Omzunda da minik bir kaset var. Isırmam. Belki."],
	"baki_geri_sar": ["s|Düştün ama düşmedin! Zaman geri sardı! Ben de öğle yemeğine geri sardırdım. Üç kere yedim."],
	"baki_son_yedek": ["l|Öldün. O seni geri yükledi. İkinci bir kopyan yok."],
	"altin": ["s|ALTIN KISAYOL! Kovala! Ben de kovalardım ama nereye gideceğini bilmiyorum. O da bilmiyor."],
}
## Göstererek anlattıkları (w3_ders_ui.gd). Baş: s ya da l, !koşul, @hedef. Yeni formun dersi = "ders_<form>" satırı + TITLES'ta adı.
const LESSONS: Dictionary[String, Array] = {
	"kopya_ders": [
		"l|Dur, Disket. Bu bilgisayarın en büyük açığını göstereceğim: FARKLI KAYDET.",
		"l@file|Duvardaki bu dosya, katın KURALI. Makinenin içinde ne olacağını o yazar.",
		"s@file|Bunda YERÇEKİMİ YOK yazıyor! O yüzden burada düşerken süzülüyorsun. Göldekinde TEKRAR yazıyordu. Hatırladın mı? Ben hatırlamadım, okudum.",
		"l@file|Kural kopyalanır. Dosyanın önünde dur, [w3_copy] bas. Aslı yerinde kalır, kopyası panona geçer.",
		"s@slot|Bu da BOŞ YUVA! Her katta bir tane var. Panondakini buraya yapıştırırsan kat İKİ KURALLA birden çalışır: kendi kuralı ARTI seninki!",
		"l@slot|Yuvanın önünde [w3_paste] yapıştırır, [w3_strip] söker. Aynı katın kendi dosyası kendi yuvasına girmez.",
		"s|Mesela bu dosyayı GÖLE yapıştır: balıklar sudan çıkıp HAVADA yüzüyor. Göldekini buraya yapıştır: bitirdiğin tur bir daha bitiyor. Kural çok, kat çok, KARIŞIM DAHA ÇOK!",
		"l@ram|Kaç kopyanın aynı anda duracağını RAM söyler. Her yeni karışım bütün gelirini kalıcı artırır.",
		"s|Hepsini [slopdex] tuşundaki KATALOG'a yazıyorum. Hadi! Kopyala, göle in, yapıştır! ...Çık mı deseydim? Göl yukarıda.",
	],
	"baki_ders": [
		"l|Bu kaset yüzlerce kez silindi. Her birini hatırlıyor. Bir kere anlatacağım, iyi dinle.",
		"s@all|Ben de dinliyorum! Bu pencere BAKİ'nin. Her kart BAŞKA BİR SEN. Başka bir ben yokmuş, denemişler, yasaklanmış.",
		"l@bar|HATIRA. Düştüğün, yenildiğin her sefer burada birikir. Başka yerde kayıp olan, burada para.",
		"s@rule|Düş: BİR! Tur bitir: İKİ! Boss'tan dayak ye: ÜÇ! Bunu öğrenince merdivenden bilerek düştüm. Bana yazmadılar.",
		"s!gift@bar|Aa, hatıran azmış. Al, iki tane benden! Zaten hatırlamıyordum.",
		"l@plus:istif|Yeşil yazı, formun sana verdiği.",
		"l@minus:istif|Kırmızı yazı, senden aldığı. Bedelsiz form yok.",
		"s@closed|Bu karanlık olan daha açılmadı. Hatıra biriktir, açılsın. Kokladım. Sinirli kokuyor.",
		"s!press@card:istif|Şimdi İSTİF kartına TIKLA, giy onu! Parmağınla. Patin varsa pati de olur.",
		"l!worn|Artık başka bir sensin. Boss dövüşünde form değişmez. Aşağı inmeden önce seç.",
		"l|Değiştirmek için Baki'nin yanına dön, [w3_form] bas. ANA DAL kartı seni eski haline getirir.",
		"s|Bir de defterde GERİ YÜKLEME dalı açıldı! Formlar orada semiriyor! ...Ben ne anlatıyordum?",
	],
	"ders_hinc": [
		"l@card:hinc|HINÇ açıldı. Bıçağın yarı yarıya ağırlaşır. Boss kapısına inmeden önce bunu giy.",
		"s@minus:hinc|Ama yavrular senden korkuyor, az getiriyor. Kavga bitince çıkar. Çocuklar üzülmesin.",
	],
	"ders_uyku": [
		"l@card:uyku|UYKU açıldı. Bu formda sen değil, kopyaların ve yavruların kazanır. Beklerken, parkur koşarken giy.",
		"s@minus:uyku|Bıçağın yastığa dönüyor! Boss'a bununla gidersen horlarsın. Ben gittim. Horladım.",
	],
	"ders_kibir": [
		"l@card:kibir|KİBİR açıldı. Kabaca her beş kesişten biri kritik vurur. Kalabalığa değil, iri ava göre.",
		"s@minus:kibir|Ama yavaş kesiyor, çünkü her kesişten sonra alkış bekliyor. Alkışlamayın, alışıyor.",
	],
	"ders_obur": [
		"l@card:obur|OBUR açıldı. Art arda kestikçe doyar, doydukça gelirin artar. Beş saniye av bulamazsa acıkmaya başlar.",
		"s@minus:obur|Kolun da kısalıyor, dibine gireceksin. Durmak yok! Kes, çiğne, kes! Acıktım.",
	],
}
## Sinema penceresinde görünen adlar (replay_ui.gd).
## Oyun sürerken Buldok'un konuşması yerine geçen kısa ipucu; boş olan hiç söylenmez (SİNEMA'dan dinlenir).
const TIPS: Dictionary[String, String] = {
	"kat_gol": "Kancayı balığın ağzına götür, o balık sen ol. Hat bitmeden sol tıkla çek.",
	"kat_poligon": "Fareyle nişan al, sol tık ateş. Mermiyi havada vur, rehineyi vurma.",
	"kat_maden": "Kendi izini kapat: çevirdiğin parça kopar, içindekiler senin.",
	"kat_kuzu": "Sen kaç, silahlar kendi vurur. Kırıntı topla, kart seç.",
	"kat_piyango": "Nişan al, sol tıkla at. Sağ tık tahtayı dürter.",
	"kat_basyapit": "Sol tıkla çiz: çizgi, daire, üçgen, zikzak, sarmal. Kopyanın üstünü çiz, geri al.",
	"kat_duzelt": "Kelimeye tıkla, bir harfi değişsin. Gitmeden bir daha tıkla: zincir. Sağ tık harf seçer.",
	"kat_korku": "Yaratığı tut, yanına bırak: ters yöne kaçar.",
	"kat_ameliyat": "Organa çift tıkla, basılı tut, bırak.",
	"kat_ust": "Sürükle, üst üste bindir. Balon ne istiyor?",
	"kat_gulle": "Çek, bırak. Uçarken basılı tut: direğe dolanır.",
	"kat_hece": "Avı göster. Basılı tut, kol değince bırak.",
	"kat_asfalt": "Basılı tut: yol katlanır. Bırak: trafik uçar.",
	"kat_beyan": "Belgeye bas. Düşen kolu sıradakine sürükle.",
	"kat_etiket": "Etiketi köşesinden yavaşça çek, kopunca bırakmadan öbürlerine sür.",
	"kat_bufe": "Balondaki yığını rakamlarla aşağıdan yukarı diz, müşteriye tıkla.",
	"kosu": "Yeşil kapıdan geçince süre başlar. [w3_act] tezgâh, [w3_out] salon.",
	"cok_dusus": "[w3_strip]: Buldok seni sonraki noktaya taşır (+8 sn).",
	"boss": "Attığı her şeyi makasla kes: sağ tıkı basılı tut, üstünden çiz, bırak.",
	"takildi": "",
	"ilk_dusus": "", "tasindi": "", "kopya_kafa": "", "ofke": "", "carpti": "",
}

const TITLES: Dictionary[String, String] = {
	"koku": "KUTUDAN ÇIKAN İKİNCİ KİŞİ", "tanisma": "MERDİVEN ORTADA", "ilk_dusus": "İLK DÜŞÜŞ", "cok_dusus": "TAŞIYAYIM MI?", "tasindi": "ENSEDEN TAŞIMA", "ilk_tur": "SEN - KOPYA",
	"hareket_duvar": "DUVAR ZIPLAMASI", "hareket_cift": "ÇİFT ZIPLAMA", "hareket_atil": "ATILMA", "hareket_turbo": "TURBO TUŞU", "kopya_kafa": "KENDİ KAFANA BASTIN", "altin_yol": "GİZLİ ALTIN KISAYOL",
	"altin_madalya": "ALTIN SÜRE", "basamak": "İSKELE", "kopya": "KOPYALADIN", "ilk_yapis": "İLK YAPIŞTIRMA",
	"kapak": "BEDAVA KOKUSU", "boss": "KURULUM SİHİRBAZI", "takildi": "%99", "ofke": "YANIT VERMİYOR",
	"cikti_basyapit": "ISLAK TUVAL", "kat_basyapit": "ÇİZİM DERSİ", "yendi_basyapit": "KENDİ İMZAN", "cikti_duzelt": "KONUŞAN KİTAP", "kat_duzelt": "HARF DERSİ", "yendi_duzelt": "DOĞRU CÜMLE",
	"kaybetti": "KALDIRDIM SENİ", "zafer": "TEMİZ İŞ", "devami": "SÜS KAPI", "hareket_cirt": "CIRT", "hareket_cetvel": "CETVEL", "hareket_kaydir": "KAYDIRMA", "kural_kavga": "KAVGA KURALI", "hareket_gorev": "GÖREV YÖNETİCİSİ", "hareket_cep_zipla": "CEP", "hareket_panik": "PANİK AYAK", "hareket_cep_roket": "CEPTE ROKET", "hareket_sans": "GÖRMEDİM SAY", "hareket_kafa": "KAFA ATLETİ", "hareket_cep_dev": "CEPTE DEV", "hareket_cep_don": "CEPTE DON", "hareket_cift_cep": "ÇİFT CEP", "yavru": "YEĞEN", "kart": "VERESİYE", "carpti": "METALMİŞ", "karisim_6": "ALTI KARIŞIM", "karisim_12": "YİRMİ KARIŞIM", "altin": "ALTIN KISAYOL",
	"baki_ders": "BAKİ NASIL İŞLER", "ders_hinc": "HINÇ DERSİ", "ders_uyku": "UYKU DERSİ", "ders_kibir": "KİBİR DERSİ", "ders_obur": "OBUR DERSİ", "baki_form": "BAŞKA BİR SEN", "baki_geri_sar": "GERİ SARILDI", "baki_son_yedek": "SON YEDEK",
	"gol": "GÖL", "kat_gol": "YUTULMA DERSİ", "kapi_parkur": "AYAK SESİ", "parkur": "PARKUR SALONU", "kosu": "BAŞLA KAPISI", "kapi_poligon": "DAN DUN", "poligon": "REHİNELER", "kat_poligon": "SİLAH DERSİ", "kapi_maden": "NANE KOKUSU", "maden": "DEV MADENİ", "kat_maden": "MATKAP DERSİ",
	"kapi_kuzu": "FAZLA SESSİZ", "kuzu": "KUZULAR", "kat_kuzu": "KAÇMA DERSİ", "kapi_piyango": "KAZANDINIZ", "piyango": "BOZUK MAKİNE", "kat_piyango": "TOP DERSİ", "kapi_bufe": "YEMEK KOKUSU", "bufe": "SLOP BÜFE", "kat_bufe": "MUTFAK DERSİ",
	"kapi_etiket": "İLAN YAPIŞTIRMAYIN", "etiket": "ETİKET SÖKME", "kat_etiket": "KÖŞE DERSİ", "kapi_beyan": "GÜMRÜK VAR", "beyan": "SEKİZ KOL", "kat_beyan": "KAŞE DERSİ", "kapi_asfalt": "AŞAĞIDA TRAFİK VAR", "asfalt": "KÜVET SÜRÜCÜSÜ", "kat_asfalt": "FREN DERSİ", "kapi_hece": "KAPI KOLU", "hece": "CANLI YAYIN", "kat_hece": "AĞZINI TUT", "kapi_gulle": "BENİ KOKLAYAN BEN", "gulle": "BULDOK(2)", "kat_gulle": "TASMA DERSİ", "kapi_ust": "KAPI İÇİNDE KAPI", "ust": "YANLIŞ PENCERE", "kat_ust": "SÜRÜKLEME DERSİ", "kapi_ameliyat": "BİP BİP", "ameliyat": "İÇİ DOLU HASTALAR", "kat_ameliyat": "ÇİFT TIK DERSİ", "kapi_korku": "KAPI ÇIĞLIK ATTI", "korku": "GECE NÖBETİ", "kat_korku": "KORKUTMA DERSİ",
	"hedef": "GEÇİŞ FİŞİ", "ucube": "UCUBE GELİŞTİRME", "kombo": "İLK KOMBO", "baki_kombo": "BAKİ KOMBOSU", "kopya_ders": "FARKLI KAYDET DERSİ",
}
## Buldok'a masaüstünde yaklaşınca.
const IDLE: Array[String] = [
	"Büyüteci ters tuttuğumu söylüyorlar. Ben dünyayı ters tutuyorum.", "Aradığın şey en son baktığın yerdedir. Çünkü bulunca aramayı bırakırsın. FELSEFE!",
	"Bir gün kendi kuyruğumu bulacağım. Dosya boyutunu not ettim.", "Çöp kutusundan geldin ya, orada kemik var mıydı?",
	"Bu duvar kâğıdını Ana Model çizmiş. Altı bacaklı KEDİ! ...Neden senin kokun geliyor?", "Sana bir sır: 'yeni klasör' aslında eskidir.",
]


## Buldok'un bütün konuşmalarının adları.
static func ids() -> Array:
	return [W3TanismaUI.ID] + TALKS.keys() + LESSONS.keys()


static func fill(words: String) -> String:
	var result := words
	for action: String in ["w3_jump", "w3_dash", "w3_up", "w3_down", "w3_copy", "w3_paste", "w3_strip", "w3_form", "w3_act", "w3_out", "w3_left", "w3_right", "attack", "tree", "slopdex"]:
		result = result.replace("[%s]" % action, "[%s]" % key_name(action))
	return result


static func key_name(action: String) -> String:
	if action.begins_with("w3_"):
		return OS.get_keycode_string(W3Input.KEYS[StringName(action)][0])
	return SettingsManager.key_name(StringName(action))