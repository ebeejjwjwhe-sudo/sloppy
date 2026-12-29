extends "res://scripts/menu_ui.gd"
## World 3'ün F2 HIZLI DENEME paneli: kapı, basamak ve Boss derdi olmadan istenen kata, olaya, çıldırmaya ya da Boss formuna gider.
## İlk basışta kaydın kopyası alınır ve diske yazma durur: burada ne olursa olsun oyuncunun kaydı değişmez. KAYDIMA DÖN kopyayı geri koyar.
## Oyuna yeni bir şey eklenince NEWS'in BAŞINA bir satır yaz: {title, text, kat, run: "oyna" | "cildir" | "son" | "olay:<id>" | "tarif:<id>" | "form:<0-2>" | "is:<iş>" (iş zincirine o işten girer)}.

const Lock := preload("res://scripts/admin_lock_ui.gd")
const NEWS: Array[Dictionary] = [
	{"title": "İŞ ZİNCİRİ", "text": "Buldok gösterir, sıra sana geçer, ekranda tek iş yazar. Bitince SONUÇ açılır: geliştirmeni al, sıradakine geç. 15 katın [OYNA] düğmesi böyle başlar.", "kat": "kale", "run": "oyna"},
	{"title": "BEYAN BAŞTAN YAPILDI", "text": "Üstünde insan boyu delik olan duvar yolcuya geliyor. Basılı tutup fazla kolları kopar, eksik olanı tak, deliğe uydur.", "kat": "beyan", "run": "oyna"},
	{"title": "MESAİ: HER FİŞİN SON İŞİ", "text": "60 saniyede kendi kazancını geç. Yetmediyse SONUÇ'tan geliştirme al, yeniden dene.", "kat": "gures", "run": "is:mesai"},
	{"title": "OLAYLI İŞ: KEDİ GELDİ", "text": "Bazı işler olayını kendi çağırır, sen beklemezsin. Eşyanın üstünde koşan kediyi iki kez tıkla.", "kat": "etiket", "run": "is:kedi"},
	{"title": "ASFALT: BİTİŞ KAPISI", "text": "Yarış artık yarım tur. Beş rakibi uçur, damalı kapıdan ilk sen geç. Kaybedersen hemen baştan.", "kat": "asfalt", "run": "is:birinci"},
	{"title": "ASFALT: UÇANIN ALTINDAN GEÇ", "text": "Yolu az katla, bırak: araba dümdüz havalanır. O düşmeden altından geç.", "kat": "asfalt", "run": "is:alt"},
	{"title": "WORLD 4: YÜRÜ BAKALIM", "text": "Yol üçe ayrılır, sonundaki Boss'u sen seçersin (6 Boss, hepsi KABUKLU). Hamiler hediye getirir, köy MAHALLE oldu. Oradayken yine [F2]: Boss'lar, yol ayrımı, hami, huylu sürü.", "kat": "gol", "run": "dunya4"},
	{"title": "WORLD 5: ZEMİN KAT", "text": "Can yok, zemin var. Köprüyü sil, ada kopsun, düşmanlar düşsün. Oradayken yine [F2]: koparma dersi, sofra, kaynaşma, Boss.", "kat": "gol", "run": "dunya5"},
	{"title": "VARDİYA: ASFALT", "text": "Kural kartı seç, süre bitmeden arabaları uçur. Dolunca kasa birikir: al ya da bir kural daha bindirip devam et.", "kat": "asfalt", "run": "vardiya"},
	{"title": "VARDİYA: AMELİYAT", "text": "Nabız kendi kendine düşer, parça çıkardıkça yükselir. Düz çizgi olursa kasa gider.", "kat": "ameliyat", "run": "vardiya"},
	{"title": "VARDİYA: POLİGON", "text": "Süre yok, üç can var. Her üçüncü tur belalı olay getirir.", "kat": "poligon", "run": "vardiya"},
	{"title": "BEDAVA KART SEÇİMİ", "text": "Üç iş bitmiş gibi: kattan çıkınca üç karttan birini seçersin.", "kat": "piyango", "run": "kart"},
	{"title": "KILIK DOLABI", "text": "Masaüstünde duran dolap. Önünde [E].", "kat": "gol", "run": "dolap"},
	{"title": "ÜST ÜSTE: EKRAN DELİNDİ", "text": "Ölü pikselin üstüne üç ayrı pencere yığ. Basılı tutup deliği gezdir: canlı, yazı, pencere, hepsini yutsun.", "kat": "ust", "run": "tarif:delik"},
	{"title": "ÜST ÜSTE: KİM NE İSTİYOR", "text": "Pencere tutarken onu isteyenlerin balonu büyür, eş pencere sarı yanar.", "kat": "ust", "run": "tarif:acik"},
	{"title": "HECE HACZİ: MANŞET", "text": "Sırtında kelime taşıyan avları kap. KİM, NEYİ, NE YAPTI dolunca haber stüdyoda gerçekten olur. 216 haber var.", "kat": "hece", "run": "tarif:manset"},
	{"title": "POLİGON: SALON YÜRÜYOR", "text": "Salon raylara biner: depo, tuvalet, akvaryum. Sonda Hedef Usta bekler, çemberini yalnız özel atış kırar.", "kat": "poligon", "run": "tarif:yuruyus"},
	{"title": "POLİGON: HEDEF USTA", "text": "Kenardan uzanan renkli slop'ları vur, şarjör dolsun. İki mermi yan yana gelince ateş et: çember kırılır.", "kat": "poligon", "run": "tarif:usta"},
	{"title": "KUZULAR: HIRSIZ KOYUN", "text": "İri bir koyun silahını kapıp sana karşı kullanır. Yaklaş, başka huylu silahla dört ilmeğini söktür.", "kat": "kuzu", "run": "tarif:hirsiz"},
	{"title": "KUZULAR: KUDURMUŞ SİLAH", "text": "Hırsızı yakalarsan silahın 18 saniye kudurur: iki kat hızlı çalışır, iki huyu birden taşır.", "kat": "kuzu", "run": "tarif:hirsiz"},
	{"title": "PİYANGO: TABAN ÇÖKTÜ", "text": "Topun değdiği çivi yanar, yeterince yanınca taban çöker. Sol tık: iki pati şaplatır, top farene uçar.", "kat": "piyango", "run": "tarif:taban"},
	{"title": "ETİKET: DUVAR DA ETİKETMİŞ", "text": "Sol alttaki köşeyi tut, bütün duvarı sök. BIRAKMA: arkadakiler etiketlerini yumağına fırlatır.", "kat": "etiket", "run": "tarif:duvar"},
	{"title": "AKORDİYON: YOL AYAĞA KALKTI", "text": "Yol önünde duvar oluyor. Katla, bırak: yoldan kendi renginde parçalar kopup trafiği süpürsün. Sonra tavan var.", "kat": "asfalt", "run": "tarif:duvar"},
	{"title": "AKORDİYON: DİREKSİYON TARİF SEÇİYOR", "text": "Bir kat katla, basılı tut. Üç şeritte çıkacak karışımlar görünür, istediğine kay. Soru işareti yeni demek.", "kat": "asfalt", "run": "tarif:kasis"},
	{"title": "GÜLLE: DUVAR YIKILDI", "text": "Yan duvar çatlayınca köpeği oraya fırlat. Evden eve uçar, mobilya yapışır. Direkte basılı tut, hız al.", "kat": "gulle", "run": "tarif:duvar"},
	{"title": "GÜLLE: DİREKLER KAYIYOR", "text": "Her yeni odada direkler başka yere kayar. Oda boşalınca kalan eşyalar korkup bir direğe toplanır.", "kat": "gulle", "run": "tarif:evrim"},
	{"title": "AMELİYAT: HASTANIN İÇİNDEN HASTA ÇIKTI", "text": "Fermuar açılınca küçük hastaya çift tıkla, içine dal. En dipteki bebeği gıdıkla, hepsi dışarı uçsun.", "kat": "ameliyat", "run": "tarif:matruska"},
	{"title": "AMELİYAT: NE DİKECEĞİNİ GÖR", "text": "Elinde bir organ varken öbürlerinin üstünde ne olacağı görünür. Soru işareti: daha dikmedin.", "kat": "ameliyat", "run": "tarif:cift"},
	{"title": "KORKU: BİNAYI DA GÖTÜRDÜ", "text": "Gözlüklü Koca'yı tut, görüntüsünü üç ayrı odaya bırak. Kendini her yerde görünce binayla kaçar.", "kat": "korku", "run": "tarif:koca"},
	{"title": "KORKU: KAÇ ODA KOŞACAK, GÖR", "text": "Görüntüyü gezdir, elinin üstündeki ODA sayısı en büyük olunca bırak. Halkalı ekrana bırakırsan karışır.", "kat": "korku", "run": "tarif:karisim"},
	{"title": "NAKLİYAT: EV TAŞINIYOR", "text": "Evler ve koniler kamyonun peşine takılır. Boş yüzlere organ bırak, korna çal, sonunda hepsi üst üste boşalsın.", "kat": "nakliyat", "run": "tarif:tasin"},
	{"title": "KALE: RAKİP KALE DE KAÇTI", "text": "Rakip kale sahada adam avlıyor. Fileni üstünden çek ya da şutla, sersemlesin. Sonra kaleyi yut, kaleye at.", "kat": "kale", "run": "tarif:rakip"},
	{"title": "GÜREŞ: ADAMDAN DEV", "text": "Güreşçiler üst üste çıkıp tek dev olur. Elinden, ayağından, kafasından tut, çek, kopar: zincirine takılır.", "kat": "gures", "run": "tarif:adamdev"},
	{"title": "GÜREŞ: BIRAK İŞARETİ", "text": "Savururken ipler yeşil yanınca bırak, zincir ringden çıkar. Sıradaki karışım da takmadan önce yazar.", "kat": "gures", "run": "tarif:dolu"},
	{"title": "MÜZE: TABLONUN İÇİNE", "text": "Tablo canlanınca üç eserle içine atla. Çizimleri topla, çerçeveden çık: hepsi gerçek eser olur.", "kat": "muze", "run": "tarif:tablo0"},
	{"title": "MÜZE: DÖRT AYRI RESSAM", "text": "Kulenin en üstündeki eser dünyayı seçer: kuru boya, mürekkep, kıvrım, küp. Don, hünerini gör.", "kat": "muze", "run": "tarif:tablo2"},
	{"title": "2. BOSS: KATMAN GÖZÜ", "text": "Ressam çizimlerini soluklaştırır. Sağ üstteki gözün üstünü çiz: hepsi ona döner. Yerdeki boyadan başlayan çizim güçlenir.", "kat": "basyapit", "run": "saldiri:katman"},
	{"title": "3. BOSS: CTRL+F", "text": "Üstte ARA kutusu çıkar. İkinci harfi tutan bir kelime yap: kutu patlar, Boss sersemler.", "kat": "duzelt", "run": "saldiri:arama"},
	{"title": "4. BOSS: GÜNCELLEME VAR", "text": "Sağ alttaki kutuya sol tıkla: çubuktaki pencere hemen %300 olur. Bakmazsan kapanır.", "kat": "acik", "run": "saldiri:bildirim"},
	{"title": "4. BOSS: SNAP", "text": "Bir pencereyi en solda, hemen ardından ötekini en sağda sağ tıkla aç. Ekran iki yandan sıkışır.", "kat": "acik", "run": "saldiri:snap"},
	{"title": "5. BOSS: SAYGI DÜELLOSU", "text": "Kuş üç hızlı ateş atar. Üçünü de sağ tıkla karşıla, sersemlesin.", "kat": "kus", "run": "saldiri:duello"},
	{"title": "5. BOSS: ALTIN NOTA", "text": "Dansta altın halkalı notayı sağ tıkla karşıla. Dans bitince zırhı 2 saniye kırık kalır.", "kat": "kus", "run": "saldiri:dans"},
	{"title": "POLİGON: YÖNETMEN GELDİ", "text": "Yönetmenin istediği numarayı yap: şarjör dolar, özel atışın büyük çıkar.", "kat": "poligon", "run": "olay:yonetmen"},
	{"title": "KUZU: HUY PARATONERİ", "text": "Direk yakınındaki koyunlara huy yükler. Silahınla vur, tepkime patlasın.", "kat": "kuzu", "run": "olay:paratoner"},
	{"title": "PİYANGO: AÇIK EL", "text": "Attığın her top, tahtada en az olan takımın kâğıdıyla çıkar.", "kat": "piyango", "run": "olay:dagitici"},
	{"title": "BÜFE: GURME TADIM", "text": "Gurmenin istediği iki tadı yan yana getir, kargo hızlansın.", "kat": "bufe", "run": "olay:gurme"},
	{"title": "ETİKET: KARIŞIK KAMPANYA", "text": "Tek yumakta üç ayrı tepkime yap: rulolar yarı yarıya dolar.", "kat": "etiket", "run": "olay:kampanya"},
	{"title": "BEYAN: MÜFETTİŞ EMSALİ", "text": "Müfettişin istediği parçayı yolcuya tak, emsal iki kat hızlı bassın.", "kat": "beyan", "run": "olay:mufettis"},
	{"title": "ASFALT: BOYA KAMYONU", "text": "Üç şerit üç ayrı renk. Yolu katlarken şerit değiştir, renkler karışsın.", "kat": "asfalt", "run": "olay:boya"},
	{"title": "HECE: TEKRAR HATTI", "text": "Yarım sözün seni bekler, nefesin yavaş biter. Rahatça söz birleştir.", "kat": "hece", "run": "olay:tekrar"},
	{"title": "GÜLLE: AVİZE SALLANIYOR", "text": "Köpekle avizeye üç kez çarp, kırılınca kutu saçsın.", "kat": "gulle", "run": "olay:avize"},
	{"title": "ÜST ÜSTE: SİMGELEŞTİ", "text": "Alttaki simgenin üstünden pencere kaydır, kesişim bütün ekranı kaplasın.", "kat": "ust", "run": "olay:simge"},
	{"title": "AMELİYAT: RÖNTGEN IŞIĞI", "text": "Organını gezen ışıklı bandın içinde kullan, daha uzağa yetişsin.", "kat": "ameliyat", "run": "olay:rontgen"},
	{"title": "KORKU: AYNA KORİDORU", "text": "Aynanın yanına ekran bırak, öbür yanda kopyası çıksın.", "kat": "korku", "run": "olay:ayna"},
	{"title": "NAKLİYAT: ALÇAK ÜST GEÇİT", "text": "Köprünün altından geç: üstteki organlar öne uçar, engelleri yıkar.", "kat": "nakliyat", "run": "olay:gecit"},
	{"title": "KALE: PENALTI NOKTASI", "text": "Fileyi doldur, parlayan noktaya gel, bırak. Kaleci ters köşeye yatar.", "kat": "kale", "run": "olay:penalti"},
	{"title": "GÜREŞ: KÖŞE DİREĞİ", "text": "Zincirin ucunu parlayan köşeye değdir, bırak. Hepsi ringin ortasına atlar.", "kat": "gures", "run": "olay:kose"},
	{"title": "MÜZE: TURİST KAFİLESİ", "text": "Halka daralınca heykel ol. Flaşta donarsan para gelir, bekçiler kör olur.", "kat": "muze", "run": "olay:turist"},
	{"title": "GÜLLE: ÇİFT TUR", "text": "Direği bırak, hemen başka direğe dolan. Bu geçiş nefes harcamaz.", "kat": "gulle", "run": "oyna"},
	{"title": "ÜST ÜSTE: KÖŞE", "text": "Kesişimi ekranın köşesine kur. Geç donar, yakındakileri çeker.", "kat": "ust", "run": "oyna"},
	{"title": "KORKU: EKRANA FLAŞ", "text": "Kurduğun ekrana sağ tıkla. Uzun kalır, görenler ters yöne kaçar.", "kat": "korku", "run": "oyna"},
	{"title": "NAKLİYAT: EL FRENİ", "text": "[A] tuşuna iki kez hızlı bas. Sandık devrilir, organlar yeni iş yapar.", "kat": "nakliyat", "run": "oyna"},
	{"title": "KALE: ALKIŞ", "text": "İki direği birleştir, biraz tut, bırak. Yakındakiler ileri uçar.", "kat": "kale", "run": "oyna"},
	{"title": "MÜZE: POZ ZİNCİRİ", "text": "Beş saniye içinde yine son anda don. Para artar, üstteki ikili bir daha patlar.", "kat": "muze", "run": "tarif:dolu"},
	{"title": "5. BOSS: BENSİZ OYNAYIN (baştan, dersle)", "text": "Çatıdaki kuş. Sol tık kes, sağ tık karşıla, Boşluk atıl. Üç form; her form öncekinin saldırılarını da kullanır.", "kat": "kus", "run": "ders"},
	{"title": "5. BOSS: YANINA GELMEK İSTİYOR", "text": "Minik kuş yaklaşır. Yanında dur: oynar, kalp verir. Kaçarsan ya da vurursan kaçılmaz darbe.", "kat": "kus", "run": "saldiri:minik"},
	{"title": "5. BOSS: AKLINDAKİ KABARCIK", "text": "Kabarcığa kılıcını değdir: ekran boyu öfke. Dokunmazsan dalar gider, sersemler.", "kat": "kus", "run": "saldiri:ruya"},
	{"title": "5. BOSS: JACKPOT DANSI", "text": "Yeşil aura: zırhı %35 geçirir. Dans ederken tam geçer ama her dans onu hızlandırır.", "kat": "kus", "run": "saldiri:jackpot"},
	{"title": "5. BOSS: TÜKENMEZ GELİYOR", "text": "Sırıttığı yerden parlayıp geçer. Sağ tıkla karşıla ya da kaç; değerse kılıcın gider, sonra eski kayda dönersin.", "kat": "kus", "run": "saldiri:tukenmez"},
	{"title": "5. BOSS: MÜZİK KUTUSU", "text": "Yanına git, fareyi etrafında çevir. Şarkı çaldıkça kuş uyur, o ara vur.", "kat": "kus", "run": "saldiri:kutu"},
	{"title": "5. BOSS: GECE EFENDİSİ", "text": "Üçüncü form: BIG YAHU'yu arar (uçak, füze, tank), gözünden ışın, tutulma, gökten pençe.", "kat": "kus", "run": "form:2"},
	{"title": "YENİ KAT 19: MÜZE HIRSIZI", "text": "Eserlere değ, başına yığ. Bekçi koşunca sol tıkı tut: heykel ol. Işığı yanan kapıya kaçır. Baştan, dersle.", "kat": "muze", "run": "oyna"},
	{"title": "MÜZE: BEKÇİLER PEŞİNDE", "text": "Kulen hazır, altı bekçi koşuyor. Burnuna gelince sol tıkı tut: SON ANDA, hepsi çarpışsın.", "kat": "muze", "run": "tarif:dolu"},
	{"title": "MÜZE: BAŞ ESERİN CAMI ÇATLAK", "text": "Camın arkasına geç, bekçi cama çarpsın. Kırılınca baş eseri kap, kapıya koş.", "kat": "muze", "run": "tarif:bas"},
	{"title": "MÜZE: SON HAZIR", "text": "Üstteki iki karttan birini tut, öbürünün üstüne bırak: MÜZENİN SİFONU. Öbür ikisi sağdaki listede.", "kat": "muze", "run": "tarif:son0"},
	{"title": "MÜZE: BEDAVA GECE", "text": "Çıldırma: herkes içeride, eserler yağıyor. Yığ, don, kaçır.", "kat": "muze", "run": "cildir"},
	{"title": "YENİ KAT 18: ALTI PARMAK SERBEST", "text": "Birinin elini tut, boş eliyle ötekini yakala. Zincir uzayınca savur, bırak, ringden uçsunlar. Baştan, dersle.", "kat": "gures", "run": "oyna"},
	{"title": "GÜREŞ: DÖRT HUY DİZİLİ", "text": "Birini tut, ötekilere değdir. El ele her ikili ayrı karışım: fırlatınca sırayla patlar.", "kat": "gures", "run": "tarif:dolu"},
	{"title": "GÜREŞ: ŞAMPİYONUN BAŞI DÖNDÜ", "text": "Şampiyonu elinden tut, ringin dışına savur: kemer senin.", "kat": "gures", "run": "tarif:kemer"},
	{"title": "GÜREŞ: SON HAZIR", "text": "Üstteki iki karttan birini tut, öbürünün üstüne bırak: DEV ELDİVEN. Öbür ikisi sağdaki listede.", "kat": "gures", "run": "tarif:son0"},
	{"title": "GÜREŞ: RİNG TAHTEREVALLİ", "text": "Çıldırma: ring sallanır, seyirci sahaya iner. Eğim nereyeyse oraya savur.", "kat": "gures", "run": "cildir"},
	{"title": "YENİ KAT 17: BİZİM KALE KAÇTI", "text": "Bir direği tut çek, file üstünden geçtiği futbolcuyu yutsun. Bırak: kale uçar, içindekiler şut olur. Baştan, dersle.", "kat": "kale", "run": "oyna"},
	{"title": "KALE: DÖRT HUY SAHADA", "text": "Fileye son giren iki oyuncu şutu belirler. Kaleye çevirip bırak, ne olduğunu gör.", "kat": "kale", "run": "tarif:dolu"},
	{"title": "KALE: ÜÇ TRANSFER SAHADA", "text": "Karışımını çok yapan ikili takıma girer, kendi başına şut çeker.", "kat": "kale", "run": "tarif:kay"},
	{"title": "KALE: SON HAZIR", "text": "Üstteki iki karttan birini tut, öbürünün üstüne bırak: AÇ KALAN KALE. Öbür ikisi sağdaki listede.", "kat": "kale", "run": "tarif:son0"},
	{"title": "KALE: SAHA LANGIRTA DÖNDÜ", "text": "Çıldırma: demirler sahaya girer. Fileyi üstlerinden geçir, adamları demirden kopar.", "kat": "kale", "run": "cildir"},
	{"title": "YENİ KAT 16: KIRIK DÖKÜK NAKLİYAT", "text": "Yoldaki organı tut, kamyona tak: altta teker, önde far olur. Yüzü eksik eve o organı ver. Baştan, dersle.", "kat": "nakliyat", "run": "oyna"},
	{"title": "NAKLİYAT: DEVRİL, HERKES İŞ DEĞİŞSİN", "text": "Sandığa tıkla: kamyon devrilir, dört organ da baktığı yöne göre yeni iş yapar.", "kat": "nakliyat", "run": "tarif:devril"},
	{"title": "NAKLİYAT: KORNA HAZIR", "text": "Sağ tıkla korna çal: yan yana duran organlar karışır, üç karışım art arda gelir.", "kat": "nakliyat", "run": "tarif:korna"},
	{"title": "NAKLİYAT: SON HAZIR", "text": "Kamyondaki iki vidalı parçadan birini tut, öbürünün üstüne bırak: ASFALT YİYEN KAMYON. Öbür ikisi sağdaki listede.", "kat": "nakliyat", "run": "tarif:son0"},
	{"title": "NAKLİYAT: BİNALAR SIRTINA BİNDİ", "text": "Çıldırma: evler bacaklanıp kamyonun üstüne çıkar. Kuleye hangi organı bıraksan alır, sonunda kule yıkılır.", "kat": "nakliyat", "run": "cildir"},
	{"title": "4. BOSS: HEP AÇIK (baştan, dersle)", "text": "Saldırıları pencere. Tıkla, görev çubuğuna küçülsün; orada büyür. Sonra Boss'un üstünde sağ tıkla, kafasında açılsın.", "kat": "acik", "run": "ders"},
	{"title": "4. BOSS: İKİ PENCERE HAZIR", "text": "Çubukta iki saldırı da %300. Boss'un üstünde iki kere sağ tıkla: BİRLEŞİK İŞLEM çıkar.", "kat": "acik", "run": "saldiri:cift"},
	{"title": "4. BOSS: GÖREV YÖNETİCİSİ", "text": "İkinci form: çubuğunu kilitler, sakladığını çalar, faresini üstünde çok bekletenden kaçar.", "kat": "acik", "run": "form:1"},
	{"title": "4. BOSS: KAPATILIYOR", "text": "Üçüncü form: gövdesi üçe bölünür, ışık, ses ve zemin sırayla gider. Parçalar bir aradayken aç.", "kat": "acik", "run": "form:2"},
	{"title": "4. BOSS: KAPATMA DÜĞMESİ", "text": "Son sahne: düğmeye bas, arkasından geleni küçült, ağırlaşınca düğmenin üstünde aç.", "kat": "acik", "run": "saldiri:son"},
	{"title": "YENİ KAT 15: SEN BAK BEN KORKAYIM", "text": "Bir canavarı tut, görüntüsünü yanına bırak. Kendini gören ters yöne kaçar; çok oda koşan çok öder.", "kat": "korku", "run": "oyna"},
	{"title": "KORKU: DÖRT HUY AÇIK", "text": "Ödlek kaçar, âşık gelir, kavgacı ekrana dalar, saklangaç kutuya girer. İki ekranı üst üste bırak: karışır.", "kat": "korku", "run": "tarif:acik"},
	{"title": "KORKU: KENDİNDEN KAÇAN DÖNÜYOR", "text": "İki uçta aynı yüz var: ortadakiler arada gidip gelir, her oda parayı büyütür.", "kat": "korku", "run": "tarif:dongu"},
	{"title": "KORKU: SON HAZIR", "text": "Üstteki iki kameradan birini tut, öbürünün üstüne bırak: KENDİNDEN KAÇAN BİNA. Öbür ikisi sağdaki listede.", "kat": "korku", "run": "tarif:son0"},
	{"title": "KORKU: BİNANIN GÖZLERİ AÇILDI", "text": "Çıldırma: duvarlar kalkar, kameralar dev bir yaratığın gözü çıkar. Sonunda bina da kendini görür.", "kat": "korku", "run": "cildir"},
	{"title": "YENİ KAT 14: ÇİFT TIK AMELİYATI", "text": "Akciğere çift tıkla, imlecin o olsun. Parçaların yanında basılı tut, halka dolunca bırak: kenardan uçarlar.", "kat": "ameliyat", "run": "oyna"},
	{"title": "AMELİYAT: DÖRT ORGAN AÇIK", "text": "Elinde organ varken başka organa çift tıkla: ikisi dikilir. Altı karışım, dört çift. Sağ tık geri koyar.", "kat": "ameliyat", "run": "tarif:acik"},
	{"title": "AMELİYAT: ÜÇ HEMŞİRE İŞ BAŞINDA", "text": "Kaynaşan organlar masanın kenarında yürür, kendi çalışır. Hemşireye çift tıkla, eline gelsin.", "kat": "ameliyat", "run": "tarif:kay"},
	{"title": "AMELİYAT: SON HAZIR", "text": "Kenardaki iki hemşireden birine çift tıkla, sonra öbürüne: YÜRÜYEN YOĞUN BAKIM. Öbür ikisi sağdaki listede.", "kat": "ameliyat", "run": "tarif:son0"},
	{"title": "AMELİYAT: SIRA SENDE", "text": "Çıldırma: hasta kalkar, seni masaya yatırır. Bu kez Disket'in kendi içini boşaltırsın.", "kat": "ameliyat", "run": "cildir"},
	{"title": "YENİ KAT 13: ÜST ÜSTE", "text": "Pencereyi sürükle, öbürünün üstüne bindir: kesişen yer yaşar. Balondaki iki renk ve biçim, canlının istediği yerdir.", "kat": "ust", "run": "oyna"},
	{"title": "ÜST ÜSTE: DÖRT PENCERE AÇIK", "text": "Altı çift, her çiftin ince ve geniş hâli ayrı: on iki kesişim. Pencereyi fırlat, kaysın.", "kat": "ust", "run": "tarif:acik"},
	{"title": "ÜST ÜSTE: YAPIŞIK PENCERELER", "text": "Üç kaynaşmış pencere masada, tek başına çalışıyorlar. Tut, kalabalığın üstüne götür.", "kat": "ust", "run": "tarif:kay"},
	{"title": "ÜST ÜSTE: SON HAZIR", "text": "Ortadaki iki yapışık pencereyi üst üste sürükle: EKRAN KORUYUCU. Öbür ikisi sağdaki listede.", "kat": "ust", "run": "tarif:son0"},
	{"title": "ÜST ÜSTE: OYUN DA PENCEREYMİŞ", "text": "Çıldırma: oyunun kendi penceresi küçülür, herkes içeride sıkışır, hiçbir şey donmaz.", "kat": "ust", "run": "cildir"},
	{"title": "YENİ KAT 12: BULDOK GÜLLESİ", "text": "Çek, bırak: BULDOK(2) gülle gibi uçar. Uçarken basılı tut: tasma direğe dolanır, dönerken bırak savrulsun.", "kat": "gulle", "run": "oyna"},
	{"title": "GÜLLE: BEŞ DİREK, BEŞ KULÜBE", "text": "Her direkte bir karışım kurulu. Köpeği hangi direğe dolarsan onun işi ateşlenir.", "kat": "gulle", "run": "tarif:kulube"},
	{"title": "GÜLLE: EVRİMLEŞMİŞ UZUVLAR", "text": "TANK PALETİ ile EJDER KANADI takılı, öbür ikisinin kutusu yerde. Fırlat, üstlerinden geç.", "kat": "gulle", "run": "tarif:evrim"},
	{"title": "GÜLLE: SON GÖSTERİ HAZIR", "text": "Köpeği bir direğe dola, tek tam tur yeter: kendi kuyruğunun kokusunu alır. Öbür ikisi sağdaki listede.", "kat": "gulle", "run": "tarif:son0"},
	{"title": "GÜLLE: EV HORTUMA KAPILDI", "text": "Çıldırma: eşyalar odanın içinde döner, köpek büyür, tasma kopmaz. Dola, savur.", "kat": "gulle", "run": "cildir"},
	{"title": "3. BOSS: OTOMATİK DÜZELTME (baştan, dersle)", "text": "Kelime fırlatan sözlük. Kelimeye tıkla, bir harfi değişsin, senin olsun: TAŞ > KAŞ > KUŞ. Düşen harf cebine girer.", "kat": "duzelt", "run": "ders"},
	{"title": "3. BOSS: KOCA EDİTÖR", "text": "İkinci form: düzelttiğini geri düzeltir. Üç kere atışırsan kalemi kırılır.", "kat": "duzelt", "run": "form:1"},
	{"title": "3. BOSS: SÖZLÜK ÇÖKTÜ", "text": "Üçüncü form: harf kusar, yarım kelimeler yürür, adını MİSKET yapar. Uçan harfe tıkla, cebine girsin.", "kat": "duzelt", "run": "form:2"},
	{"title": "3. BOSS: SON CÜMLE", "text": "SİSTEM DİSKETİ SİLER. İki kelimeye sırayla tıkla, yerleri değişsin.", "kat": "duzelt", "run": "saldiri:son"},
	{"title": "YENİ KAT 11: HECE HACZİ", "text": "Avı göster, basılı tut: KOOOL ağızdan uzar. Değince bırak. Yeni kelimeler kendiliğinden açılır.", "kat": "hece", "run": "oyna"},
	{"title": "HECE: ISIRAN EL", "text": "Yarım KOL hazır. Basılı tut, bırak: HAP ile birleşir, avucunda diş çıkar.", "kat": "hece", "run": "tarif:bir2"},
	{"title": "HECE: SON SÖZ HAZIR", "text": "Tek basış: YAYIN KOPTU, bütün avlar alt yazıya dizilir. Öbür ikisi sağdaki listede.", "kat": "hece", "run": "tarif:son0"},
	{"title": "HECE: ALTYAZI FIRLADI", "text": "Çıldırma: spikerin dili stüdyoyu kaplar, altyazılar yürür. Nefesin bitmez, uzat da uzat.", "kat": "hece", "run": "cildir"},
	{"title": "YENİ KAT 10: AKORDİYON ASFALT", "text": "Basılı tut: yol önünde katlanır. Bırak: dalga trafiği uçurur. Farklı renkleri birlikte katla, karışsınlar.", "kat": "asfalt", "run": "oyna"},
	{"title": "ASFALT: TURDA KALAN KASİSLER", "text": "Altı karışımın kasisi önünde dizili. Üstünden geç, her biri kendi dalgasını atar. Her turda yine atar.", "kat": "asfalt", "run": "tarif:kasis"},
	{"title": "ASFALT: EVRİMLEŞMİŞ RENKLER", "text": "Dört yol rengi de son halinde. Basılı tut, bırak.", "kat": "asfalt", "run": "tarif:evrim"},
	{"title": "ASFALT: SON GÖSTERİ HAZIR", "text": "Yol zaten katlı: bir kez tıkla, YOL RULOSU sarılsın. Öbür ikisi sağdaki listede.", "kat": "asfalt", "run": "tarif:son0"},
	{"title": "ASFALT: UFUK KALKTI", "text": "Çıldırma: yol gökyüzüne kıvrılır, trafik tavandan yağar. Katla, fırlat.", "kat": "asfalt", "run": "cildir"},
	{"title": "YENİ KAT 9: BEYAN ESASTIR", "text": "Belgeye bas: kâğıtta ne çizilmişse o olur, fazla kollar yere düşer. Düşeni sıradakine sürükle.", "kat": "beyan", "run": "oyna"},
	{"title": "BEYAN: EMSAL KARAR", "text": "Karar duvarda asılı: aynı kusurla gelene kaşe kendi basar. Sağ tık yenisini asar, duvara tıkla insin.", "kat": "beyan", "run": "tarif:emsal"},
	{"title": "BEYAN: EVRİMLEŞMİŞ KAŞELER", "text": "Dört kaşe de son halinde. 1-4 ile seç, belgeye bas. Alttaki eski mürekkeple karışır.", "kat": "beyan", "run": "tarif:evrim"},
	{"title": "BEYAN: SON KAŞE HAZIR", "text": "Tek tık: TOPLU GEÇİŞ. Bekleyenler tek paltoya sıkışır. Öbür ikisi sağdaki listede.", "kat": "beyan", "run": "tarif:son0"},
	{"title": "BEYAN: CEBİMDE GÜMRÜK", "text": "Çıldırma: yolcu gümrük binasını beyan eder. Bas, bina cebine girsin, sen de içinde çalış.", "kat": "beyan", "run": "cildir"},
	{"title": "YENİ KAT 8: ETİKET SÖKME", "text": "Köşesinden tut, yavaş çek. Kopunca bırakma: arkası yapışkan, öbürlerine sür, yumak yap, sonra bırak.", "kat": "etiket", "run": "oyna"},
	{"title": "ETİKET: DÖRT RULO HAZIR", "text": "Sağ tıkla sırayla sal: sakız seker, bal çeker, sümük damlar, cırt yırtar. [F]: Sv.2 olan ikisi kaynaşır.", "kat": "etiket", "run": "tarif:ilk"},
	{"title": "ETİKET: EVRİMLER", "text": "Sağ tık: balon sakız, arı kovanı, dev salyangoz, fermuar. Rakam tuşu istediğin ruloyu salar.", "kat": "etiket", "run": "tarif:evrim"},
	{"title": "ETİKET: SON KAYNAŞMALAR", "text": "Eşya deri değiştirir, delik her şeyi yutar, dev tırnak üç kere kazır. Sağ tıkla sırayla sal.", "kat": "etiket", "run": "tarif:son"},
	{"title": "ETİKET: MASAÜSTÜ DE ETİKETMİŞ", "text": "Çıldırma: ekranın köşesi kalkar, altından yan bilgisayar bakar. Basılı tut, her yere sür.", "kat": "etiket", "run": "cildir"},
	{"title": "2. BOSS: BAŞYAPIT (baştan, dersle)", "text": "Çizimlerini çalan ressam. Sol tıkla çiz: çizgi mızrak, daire kalkan ya da balon. Çizdiğini öğrenir, bozuk halini sana atar.", "kat": "basyapit", "run": "ders"},
	{"title": "2. BOSS: DELİRMİŞ HALİ", "text": "Üçüncü form: seni taklit eder, çizdiklerini geri yollar, tuvali baş aşağı çevirir.", "kat": "basyapit", "run": "form:2"},
	{"title": "2. BOSS: SON, İMZANI AT", "text": "Canı bitti. Tuval senin: ne çizersen imzan olur, odadaki tuvalde asılı kalır.", "kat": "basyapit", "run": "saldiri:son"},
	{"title": "POLİGON: NUMARA VE ŞARJÖR", "text": "Nasıl vurduğun önemli: kafadan, havada, takladan. Her numara şarjöre bir mermi koyar, iki mermi dolunca sıradaki tık ÖZEL ATIŞ olur.", "kat": "poligon", "run": "tarif:numara"},
	{"title": "POLİGON: KOLİ BANDI", "text": "Üç balon iner. Mor balonu vur: Zımba ile Tost Makinesi bantlanır, tek silah olur, bir kılıf boşalır.", "kat": "poligon", "run": "tarif:bant"},
	{"title": "POLİGON: ON ÖZEL ATIŞ", "text": "Şarjör kendi kendine dolar, sen yalnız ateş et: karpuz, havai fişek, pinpon, çay molası... Onu da sırayla gelir.", "kat": "poligon", "run": "tarif:ozel"},
	{"title": "POLİGON: ÜÇ SON SİLAH", "text": "Projeksiyon cihazı, elektrik süpürgesi, bütün ofis. [F] ya da 1-3 ile değiştir.", "kat": "poligon", "run": "tarif:son"},
	{"title": "BÜFE: KARGO VE MUTFAK HATTI", "text": "Alet seç, mor yere koy: ikisi kaynaşır. Tabak giderken aletlerden soldan sağa geçer, yan yana iki ayrı tat LEZZET olur.", "kat": "bufe", "run": "tarif:kart"},
	{"title": "BÜFE: SIRA ÖNEMLİ", "text": "Beş alet hazır ama ikişer ikişer aynı tat. Bir alete tıkla, başka yere tıkla: yer değiştirirler. Daha çok lezzet çıkar.", "kat": "bufe", "run": "tarif:sira"},
	{"title": "BÜFE: HER ŞEY DAHİL", "text": "Altı lezzet tek tabakta. Müşteri alev üfler, patlar, turşu olur. Bütün kuyruk öder.", "kat": "bufe", "run": "tarif:hepsi"},
	{"title": "BÜFE: YAPAY ŞEF", "text": "Son alet: tabağı kendi yapar, hattan geçirir. YANARDAĞ ile KARA BUZDOLABI sağdaki listede.", "kat": "bufe", "run": "tarif:sef"},
	{"title": "PİYANGO: ÇİVİLER KAYNAŞIR", "text": "Bir çivi seç, mor halkalı çivinin üstüne çak: ikisi tek çivi olur. Yeşil halka seviye atlatır. [F] seçenekleri yeniler.", "kat": "piyango", "run": "tarif:kart"},
	{"title": "PİYANGO: TOP EL KURAR", "text": "Özel çivi topa kâğıt takar, beş kâğıt el açar: PER, KARE, FLOŞ. Aynı takım yan yana durunca BAĞ kurar, bir çarpış iki kâğıt verir.", "kat": "piyango", "run": "tarif:el"},
	{"title": "PİYANGO: EVRİMLEŞMİŞ ÇİVİLER", "text": "On iki çivinin evrimi aynı tahtada. Oyunda Sv.3 çivi ve kartta yazan geliştirme ister.", "kat": "piyango", "run": "tarif:evrim"},
	{"title": "PİYANGO: SON ÇİVİ", "text": "MAKİNENİN KALBİ: iki kaynaşmış çividen çıkar, attıkça bütün tahta çalar. JOKER ile KARA DELİK sağdaki listede.", "kat": "piyango", "run": "tarif:kalp"},
	{"title": "KUZU: KAYNAŞMA KARTI HAZIR", "text": "Bıçak ile Makas Sv.3: mor kartı seç, ikisi tek silah olur, bir yuva boşalır. Alttaki şerit sıradaki tarifleri gösterir, [F] kartları yeniler.", "kat": "kuzu", "run": "tarif:kart"},
	{"title": "KUZU: DÖRT HUY, ALTI TEPKİME", "text": "Ateş, buz, cereyan, virüs uyanık. Aynı koyunda iki huy buluşunca tepkime olur, zincirleme yayılır. Bulduğun [I] KATALOG'un TARİFLER sekmesine yazılır.", "kat": "kuzu", "run": "tarif:tepki"},
	{"title": "KUZU: SON KAYNAŞMA", "text": "KIYAMET YUMAĞI: iki kaynaşmış silah bir kez daha kaynaşınca çıkar. Öbür ikisi sağdaki listede.", "kat": "kuzu", "run": "tarif:son_dort"},
	{"title": "KATLAR KARIŞTI (çıldırma baştan)", "text": "Ekran çatlar, başka katların yaratıkları basar. Fareyi üstlerinden geçir, patlat: KAOS çıktıkça ekran sallanır, oyun hızlanır, renk kayar.", "kat": "maden", "run": "cildir"},
	{"title": "ALTTAKİ KAFASINI UZATIYOR", "text": "Çıldırma bitince zemin çatlar, bir alt katın yaratığı laf atar.", "kat": "poligon", "run": "son"},
]
const BOSS := "boss"
const ROW := 24
## Sol sütun ve olaylar sayfa sayfa: kat arttıkça düğme küçülmesin.
const KAT_ROW := 17.9
const KATS_A_PAGE := 11
const EVENT_SLOTS := 16
## Derin Boss'ların saldırı listesinde olmayan ama F2'den denenen anları (demo adı > görünen ad).
const DEEP_EXTRA: Dictionary[String, Dictionary] = {
	"basyapit": {"katman": "KATMAN GÖZÜ"},
	"duzelt": {"arama": "CTRL+F"},
	"acik": {"bildirim": "GÜNCELLEME VAR", "snap": "SNAP"},
	"kus": {"duello": "SAYGI DÜELLOSU"},
}
## Hazır sayılan oynatarak öğreten dersler.
const LESSONS: Array[String] = ["gol_ders", "maden_ders3", "boss_makas", "boss_basyapit", "boss_duzelt", "boss_acik", "boss_kus", "koku"]
## OTO: iş zinciri geliştirmesiz başlar (oyuncunun ilk girdiği gibi), Boss ve olaylar yarı donanımla.
const GEAR: Array[String] = ["OTO", "YOK", "YARI", "DOLU"]

var game: W3Game
## Denemeden önceki kayıt (JSON); boşsa deneme yok.
var _kept := ""
var _disk := false
var _pick := "gol"
var _gear := 0
var _new := 0
var _gear_buttons: Array[Button] = []
var _event_buttons: Array[Button] = []
var _names: Dictionary[String, Button] = {}
var _events: Array[Dictionary] = []
var _event_title: Label
var _rows: Array[Array] = []
var _page := 0
var _event_page := 0
var _page_button: Button
var _event_button: Button
var _news_title: Label
var _news_text: Label
var _state: Label
var _back: Button
var _badge := CanvasLayer.new()
## Kat hazır olunca başlayacak olay ya da çıldırmanın sonu.
var _due := ""


func _ready() -> void:
	layer = 101
	hide()
	var shade := ColorRect.new()
	shade.color = Color(RetroUI.BG_CRT, 0.75)
	_place(shade, Rect2(0, 0, 640, 360))
	var bar := RetroUI.dress_window(_panel(Rect2(14, 10, 612, 340), RetroUI.make_window_style()), "HIZLI DENEME  [F2]", true)
	RetroUI.close_button(bar).pressed.connect(close)
	_panel(Rect2(24, 36, 592, 46), RetroUI.make_inset_style())
	_news_title = _label("", Rect2(32, 38, 420, 16), 11, AMBER, false)
	_news_text = _label("", Rect2(32, 53, 424, 27), 9, PAPER, false)
	_news_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_small("GÖSTER", Rect2(462, 42, 92, 34), func() -> void: run(NEWS[_new].kat, NEWS[_new].run), GREEN, 12)
	_small(">", Rect2(560, 42, 48, 34), func() -> void:
		_new = (_new + 1) % NEWS.size()
		_sync(), PLAIN, 12)
	_label("BOSS VE KATLAR (adına bas)", Rect2(26, 84, 200, 14), 9, INK, false)
	_page_button = _small("", Rect2(238, 83, 99, 15), func() -> void:
		_page = (_page + 1) % ceili(float(_rows.size()) / KATS_A_PAGE)
		_sync(), AMBER, 8)
	# Boss'lar ilk sayfanın başında: katların arasında kaybolmasın.
	var order: Array[String] = [BOSS]
	for item in W3Progress.DEEP:
		order.append(item.id)
	for data in W3Progress.rooms():
		order.append(data.id)
	for i in order.size():
		var id := order[i]
		var y := roundf(100.0 + i % KATS_A_PAGE * KAT_ROW)
		var fight := id == BOSS or is_deep(id)
		var row: Array[Button] = []
		_names[id] = _small(("%d. BOSS: " % (i + 1) if fight else "") + ("MAKAS" if id == BOSS else str(W3Kats.fact(id, "NAME"))), Rect2(24, y, 138, 17), _select.bind(id), PLAIN, 9)
		row.append(_names[id])
		var acts: Array = [["FORM 1", "form:0"], ["FORM 2", "form:1"], ["FORM 3", "form:2"]] if fight else [["OYNA", "oyna"], ["ÇILDIRT", "cildir"], ["SONU", "son"]]
		for k in acts.size():
			row.append(_small(acts[k][0], Rect2(166 + k * 58, y, 55, 17), run.bind(id, acts[k][1]), [GREEN, RED, PLAIN][k] if not fight else RED, 9))
		_rows.append(row)
	_event_title = _label("", Rect2(350, 84, 200, 14), 9, INK, false)
	_event_title.clip_text = true
	_event_button = _small("", Rect2(552, 83, 63, 15), func() -> void:
		_event_page += 1
		_sync(), AMBER, 8)
	for i in EVENT_SLOTS:
		var button := _small("", Rect2(350 + (i % 2) * 134, 100 + (i / 2) * ROW, 131, 22), _run_event.bind(i), PLAIN, 8)
		_event_buttons.append(button)
	_label("GELİŞTİRME", Rect2(24, 298, 76, 22), 9, INK, false)
	for i in GEAR.size():
		_gear_buttons.append(_small(GEAR[i], Rect2(102 + i * 54, 298, 51, 22), func() -> void:
			_gear = i
			if trying():
				_equip()
			_sync(), PLAIN, 9))
	_back = _small("KAYDIMA DÖN", Rect2(484, 298, 132, 22), restore, AMBER, 10)
	_state = _label("", Rect2(24, 323, 592, 20), 9, INK)
	_badge.layer = 20
	var tag := Label.new()
	tag.text = "DENEME: KAYIT DURDU  [F2]"
	tag.add_theme_font_size_override("font_size", 8)
	tag.add_theme_color_override("font_outline_color", RetroUI.INK_BLACK)
	tag.add_theme_constant_override("outline_size", 4)
	tag.modulate = AMBER
	tag.position = Vector2(250, 346)
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge.add_child(tag)
	_badge.hide()
	add_child(_badge)
	_sync()


func _small(caption: String, bounds: Rect2, action: Callable, accent := PLAIN, font := 9) -> Button:
	var button := _button(caption, bounds, action, accent, font)
	button.focus_mode = Control.FOCUS_NONE
	button.clip_text = true
	return button


func _input(event: InputEvent) -> void:
	if not Lock.unlocked or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_F2:
		get_viewport().set_input_as_handled()
		if visible:
			close()
		elif not GameManager.is_admin_open and not get_tree().paused:
			open()
	elif visible and event.is_action(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func _exit_tree() -> void:
	if visible:
		GameManager.is_admin_open = false


func open() -> void:
	if game.kat != null:
		_select(game.kat.id)
	show()
	GameManager.is_admin_open = true
	_sync()


func close() -> void:
	hide()
	GameManager.is_admin_open = false


func trying() -> bool:
	return not _kept.is_empty()


func _select(id: String) -> void:
	_pick = id
	_event_page = 0
	_page = _names.keys().find(id) / KATS_A_PAGE
	_sync()


func _sync() -> void:
	_news_title.text = "SON EKLENEN %d/%d:  %s" % [_new + 1, NEWS.size(), NEWS[_new].title]
	_news_text.text = NEWS[_new].text
	_events = events_of(_pick) + demos_of(_pick)
	_event_title.text = {"parkur": "PARKURLAR", BOSS: "BOSS: FORMU SOLDAN SEÇ"}.get(_pick, ("OLAYLAR ve + HAZIR ELLER: " if not demos_of(_pick).is_empty() else "OLAYLAR: ") + (_names[_pick].text))
	var pages := maxi(1, ceili(float(_events.size()) / EVENT_SLOTS))
	_event_page %= pages
	_event_button.visible = pages > 1
	_event_button.text = "%d/%d  >" % [_event_page + 1, pages]
	_events = _events.slice(_event_page * EVENT_SLOTS, (_event_page + 1) * EVENT_SLOTS)
	for i in _rows.size():
		for button: Button in _rows[i]:
			button.visible = i / KATS_A_PAGE == _page
	_page_button.text = "SONRAKİ KATLAR >" if (_page + 1) * KATS_A_PAGE < _rows.size() else "< İLK KATLAR"
	for i in EVENT_SLOTS:
		_event_buttons[i].visible = i < _events.size()
		if i < _events.size():
			_event_buttons[i].text = _events[i].name
	for id: String in _names:
		RetroUI.apply_button(_names[id], AMBER if id == _pick else PLAIN)
	for i in GEAR.size():
		RetroUI.apply_button(_gear_buttons[i], AMBER if i == _gear else PLAIN)
	_back.disabled = not trying()
	_state.text = "Deneme açık: kaydın güvende, burada olan yazılmıyor. KAYDIMA DÖN seni eski haline götürür." if trying() else "Bir düğmeye basınca kaydının kopyası saklanır. Deneme bitince KAYDIMA DÖN."
	_badge.visible = trying()


# ---------------------------------------------------------------- olaylar

## {id, name}: katın olayları, parkurda parkurların kendisi.
static func events_of(id: String) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	if id == "parkur":
		for i in W3Tracks.ORDER:
			list.append({"id": str(i), "name": W3Tracks.TEACH[i]})
	elif is_deep(id):
		var acts: Dictionary = W3Kats.fact(id, "ATTACKS")
		for key: String in acts:
			if key != "imza2":
				list.append({"id": key, "name": acts[key].name, "run": "saldiri:" + key})
		var extra: Dictionary = DEEP_EXTRA.get(id, {})
		for key: String in extra:
			list.append({"id": key, "name": "+ " + str(extra[key]), "run": "saldiri:" + key})
		var guests: Variant = W3Kats.fact(id, "GUEST_LIST")
		if guests != null:
			for key: String in guests:
				list.append({"id": key, "name": "+ " + str(guests[key]), "run": "saldiri:" + key})
		list.append({"id": "son", "name": "+ SON: " + str({"duzelt": "SON CÜMLE", "acik": "KAPATMA DÜĞMESİ", "kus": "BİR EL DAHA"}.get(id, "İMZANI AT")), "run": "saldiri:son"})
	elif id != BOSS:
		var all: Variant = W3Kats.fact(id, "EVENTS")
		if all is Dictionary:
			for key: String in all:
				list.append({"id": key, "name": all[key].name})
		else:
			for item: Dictionary in all:
				list.append({"id": item.id, "name": item.name})
	return list


## Katın hazır elleri (DEMOS): F2'de olayların altında durur.
static func is_deep(id: String) -> bool:
	return W3Progress.DEEP.any(func(item: Dictionary) -> bool: return item.id == id)


static func demos_of(id: String) -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	var all: Variant = W3Kats.fact(id, "DEMOS") if W3Progress.room_index(id) >= 0 else null
	if all != null:
		for item: Dictionary in all:
			list.append({"id": item.id, "name": "+ " + str(item.name), "run": "tarif:" + str(item.id)})
	return list


func _run_event(at: int) -> void:
	run(_pick, _events[at].get("run", "olay:" + str(_events[at].id)))


# Her katın _start_event'i kendi türünü ister: sıra numarası, satırın kendisi ya da ad.
func _fire(which: String) -> void:
	var all: Variant = W3Kats.fact(game.kat.id, "EVENTS")
	if all is Dictionary:
		game.kat.call("_start_event", which)
		return
	for i in all.size():
		if all[i].id == which:
			if game.kat.id in ["poligon", "kuzu"]:
				game.kat.set("event_last", -1)
				game.kat.call("_start_event", i)
			else:
				game.kat.call("_start_event", all[i])


# ---------------------------------------------------------------- gidiş

## Panelin bütün düğmeleri buradan geçer (w3_check de bunu dener).
func run(id: String, what: String) -> void:
	if what.begins_with("dunya"):
		close()
		game.progress.save()
		GameManager.open_chapter(GameManager.CHAPTER_4 if what == "dunya4" else GameManager.CHAPTER_5)
		return
	if game.held or GameManager.guide_open:
		_state.text = "Önce konuşma ya da film bitsin (ESC geçer), sonra tekrar bas."
		return
	close()
	_leave()
	if not trying():
		game.progress.save()
		_kept = JSON.stringify(game.progress.state())
		_disk = game.progress.on_disk
		game.progress.on_disk = false
	_due = ""
	if game.has_node("Hud"):
		game.get_node("Hud").call("hush")
	if id == BOSS:
		_to_boss(int(what.trim_prefix("form:")))
	elif is_deep(id):
		_to_deep(id, what)
	else:
		_to_kat(id, what)
	_sync()


## Ne oynanıyorsa sessizce kapatır.
func _leave() -> void:
	game.cosku.stop()
	game.leave_kat()
	if game.lane != null:
		game.lane.running = false
		game.lane = null
	if game.boss != null:
		game.boss.queue_free()
		game.boss = null
		game.arena._clear()


func _stand(spot: Vector2) -> void:
	game.shaft.depth = game.shaft.target()
	game.rebuild()
	game.player.arrive(spot)
	game.player.climbing = false
	game._find_room()
	game._look = game._aim_camera()
	game.changed.emit()


func _to_boss(form: int) -> void:
	var p := game.progress
	p.boss_wins = 0
	p.opened = W3Progress.HATCH_ROOMS
	p.steps = W3Progress.steps_above(W3Progress.HATCH_ROOMS)
	p.hatch_open = true
	_equip()
	_stand(Vector2(-160, W3Arena.info().floor_y()))
	# Arena bir gerisinden başlatır.
	game.arena.reached = form + 1
	game.arena.start()


## what: "form:0-2", "saldiri:<ad>" (o saldırıyla başlar) ya da "ders".
func _to_deep(id: String, what: String) -> void:
	var p := game.progress
	var row: Dictionary = W3Progress.DEEP.filter(func(item: Dictionary) -> bool: return item.id == id)[0]
	p.hatch_open = true
	p.boss_wins = maxi(1, p.boss_wins)
	p.opened = W3Progress.COINS
	p.steps = W3Progress.all_steps()
	_equip()
	for item: Dictionary in W3Progress.job_list(W3Progress.rooms()[row.room].id).slice(0, W3Progress.NEED):
		p.jobs[W3Progress.rooms()[row.room].id + ":" + item.id] = float(item.need)
	if what == "ders":
		p.seen.erase("boss_" + id)
	var room := game.rooms[row.room]
	_stand(Vector2(room.data.inward(W3Room.DEEP_AT), room.data.floor_y()))
	var act := what.trim_prefix("saldiri:")
	var page := int(what.trim_prefix("form:")) if what.begins_with("form:") else 0
	if what.begins_with("saldiri:"):
		for i in 3:
			if act in W3Kats.fact(id, "POOLS")[i]:
				page = i
	game.enter_boss(id, page)
	if what.begins_with("saldiri:"):
		game.kat.call("demo", act)


func _to_kat(id: String, what: String) -> void:
	var p := game.progress
	var at := W3Progress.room_index(id)
	p.hatch_open = true
	p.boss_wins = maxi(1, p.boss_wins)
	p.opened = W3Progress.COINS
	p.steps = W3Progress.all_steps()
	_equip(W3Vardiya.has(id) and (what == "oyna" or what.begins_with("is:")))
	# Fiş baştan: kat kendi yoluyla da yeniden çıldırabilir.
	_fill_jobs(id, 0)
	var room := game.rooms[at]
	_stand(Vector2(room.data.inward(W3Room.PLAY_AT), room.data.floor_y()))
	if what in ["cildir", "son"]:
		_fill_jobs(id, W3Progress.NEED)
		p.wild.erase(id)
	if id == "parkur" and what != "oyna":
		game.enter_lane(int(what.trim_prefix("olay:")) if what.begins_with("olay:") else 0)
	elif what in ["vardiya", "kart", "dolap"] or what.begins_with("is:") or what == "oyna" and W3Vardiya.has(id):
		_to_new(room, what)
	else:
		game.enter_kat(room)
		if what != "oyna":
			game.kat.wild_skip()
	if what == "son" or what.begins_with("tarif:") or what.begins_with("olay:") and id != "parkur":
		_due = what


# Fişin ilk n işini bitmiş sayar, gerisini siler. Yolu açılmış kat yeniden çıldırmaz.
func _fill_jobs(id: String, count: int) -> void:
	var p := game.progress
	var list := W3Progress.job_list(id)
	for i in list.size():
		if i < count:
			p.jobs[id + ":" + str(list[i].id)] = float(list[i].need)
		else:
			p.jobs.erase(id + ":" + str(list[i].id))
	p.wild.erase(id)
	if count >= W3Progress.NEED:
		p.wild.append(id)


# İş zinciri (baştan ya da istenen işten), sonsuz vardiya, bedava kart ve dolap.
func _to_new(room: W3Room, what: String) -> void:
	var p := game.progress
	if what == "dolap":
		_stand(W3Surface.CLOSET_AT + Vector2(14, 0))
		return
	var id := room.data.id
	for mark: String in ["izle_" + id, "isin_" + id]:
		p.seen.erase(mark)
		if what != "oyna":
			p.seen.append(mark)
	if what == "vardiya" or what.begins_with("is:"):
		var ids: Array = W3Progress.job_list(id).map(func(item: Dictionary) -> String: return item.id)
		_fill_jobs(id, ids.size() if what == "vardiya" else maxi(0, ids.find(what.trim_prefix("is:"))))
	if what == "vardiya" or what == "oyna" or what.begins_with("is:"):
		game.play_kat(room)
		return
	p.picked = p.all_picks() - 3
	p.levels.clear()
	p.offered.clear()
	p.recount()
	game.enter_kat(room)
	game.leave_kat()


func _process(_delta: float) -> void:
	if _due.is_empty():
		return
	if _due == "son":
		if game.cosku.left > 0.0 and not game.kaos.frozen():
			game.cosku.left = minf(game.cosku.left, 5.0)
			_due = ""
		elif game.kat == null and game.lane == null:
			_due = ""
	elif game.kat == null:
		_due = ""
	elif game.kat.wild_ready() and _due.begins_with("tarif:"):
		game.kat.call("demo", _due.trim_prefix("tarif:"))
		_due = ""
	elif game.kat.wild_ready():
		_fire(_due.trim_prefix("olay:"))
		_due = ""


## Deneme kaydını seçilen geliştirme kadar donatır: konuşma ve ders araya girmez, bütün parkurlar açıktır.
func _equip(bare := false) -> void:
	var p := game.progress
	for id: String in W3Lines.ids() + LESSONS:
		if id not in p.seen:
			p.seen.append(id)
	p.met_baki = true
	var share: float = [0.0 if bare else 0.5, 0.0, 0.5, 1.0][_gear]
	for data in W3Progress.rooms():
		p.feats[data.id] = maxf(p.feat(data.id), 999.0)
		for item: Dictionary in W3Kats.fact(data.id, "BOARD"):
			if item.id != "yavru":
				p.boards[data.id + ":" + item.id] = int(ceilf(int(item.most) * share))
	for i in W3Progress.COINS:
		p.wallet[i] = maxf(p.wallet[i], 500.0)
	for i in p.laps.size():
		if p.laps[i] == 0:
			p.laps[i] = 1
			p.best[i] = W3Tracks.data(i).times[0]
	p.fresh_combos()
	game.changed.emit()


## Denemeden önceki kayda döner, diske yazma yeniden açılır.
func restore() -> void:
	if not trying():
		return
	close()
	_leave()
	_due = ""
	if game.has_node("Hud"):
		game.get_node("Hud").call("hush")
	var p := game.progress
	p.restore(JSON.parse_string(_kept))
	p.on_disk = _disk
	_kept = ""
	game.arena.reached = 0
	game.deep_page = 0
	for room in game.rooms:
		room.refresh_rules()
	_stand(Vector2.ZERO)
	_sync()
