# World 5: üç yeni fikir (29.12.2026)

Durum: kullanıcı seçecek. Oyuna bağlı kod yok. Üçünün de küçük, oynanır oyuncağı var: [fikirler.html](research/world5/fikirler.html) (tarayıcıda aç). Önceki fikir olan sayı kılıcını kullanıcı reddetti; istediği şey Dead Cells'e daha yakın, elde hissedilen gerçek dövüş.

**Önerim: 1. DÖRT DUVAR.** Gerekçesi "Kıyas" bölümünde.

## Üçünde de aynı olan

- Yandan görünen, gerçek zamanlı kılıç: koş, zıpla, atıl, vur. Hareket ölçüleri `scripts/w3/w3_player.gd`'den (koşu 152, zıplama 335, atılma 430).
- Koşu 5-8 dakika: odalar, arada seçim, sonda Boss. Düşünce para kalır, koşu yeniden başlar.
- Anlatıcı BOŞLUK: döşemenin altındaki nazik, aç karanlık. Her fikirde başka bir işi var.
- Büyüyen şey sayı değil, vuruşun ne yaptığıdır. (Spiritfall yorumlarındaki üç şikâyet: sıkıcı sayı yükseltmesi, can torbası Boss, birbirine benzeyen küçük odalar.)
- Yalnız hasar yığmak kazandırmaz; her fikirde bunu engelleyen bir kural var.

## Kıyas

| | 1. DÖRT DUVAR | 2. DİLİM | 3. CEPTEKİ DELİK |
|---|---|---|---|
| Kural | Vurduğun yöne düşer | Kestiğin düşer | Sığarsa yutar |
| Dead Cells tadı | En yakın: dört duvar = dört eşya yuvası | Orta: dövüşten çok yıkım | Orta: kılıç, deliğe hazırlık yapar |
| Büyüme | Bir vuruşta gezilen duvar, oda, kalabalık | Kesik boyu, ton, bina | Santimden metreye |
| Bağlı sistem | En derin: rulo, evrim, köşe, tarif | Orta: kılıca bulaşan malzeme | En sığ: mide karışımı |
| Benzerlik derdi | Birebir aynısını bulamadım | Bulamadım | "hole.io gibi" denebilir |
| Godot'da yapımı | Kolay-orta | En zor (parçalanan bina) | Orta |
| En büyük risk | Dört yönü okumak | Hız ve kilitlenme | Kılıcın ikinci planda kalması |

DÖRT DUVAR'ı seçerdim: dövüşü en gerçek olan o, kullanıcının World 2'de sevdiği zincir (parça, evrim, kaynaşma, keşif, KATALOG) ona kendiliğinden oturuyor ve yapımı en güvenli olan da o. 3. fikrin en komik yanı, yani aç delik, ona sonradan bir rulo olarak girebilir.

## 1. DÖRT DUVAR

**Kural:** Kılıçla vurduğun şey, vurduğun yöne düşer ve artık orada yaşar.

**İlk dakika (oyuncakta var):**

1. İki kâğıt yürüyor. Yukarı vur: tavana düşer, tavanda yürümeye başlar.
2. Oda bitince yere rulo düşer. Rulo da aynı kurala uyar: hangi yöne vurursan o duvara serilir. Menü yok.
3. Tavana diken serdin. Şimdi düşmanı tavana vurmak üç kat acıtır.
4. Sağ tık: kendine vur, sen de o duvara düş ve orada yürü.

**Bağlı sistem:**

- **Parça:** 12 rulo. Oyuncakta 5'i var: DİKEN acıtır, TRAMBOLİN karşı duvara fırlatır, SOBA yakar, BUZLUK dondurur, KABLO o duvardaki herkesi çarpar. Sonra gelecekler: BAL (yapıştırır, salkım olur), AYNA (düşeni ikiye böler), ÜTÜ (dümdüz eder, kâğıt gibi fırlatırsın), SU, VANTİLATÖR, RAF (düşeni saklar, Boss'a fırlatırsın), BOŞLUK'UN AĞZI (yer ve büyür).
- **Evrim:** Aynı ruloyu aynı duvara sermek seviye atlatır. Karşılıklı iki duvara sermek evrimleştirir: iki trambolin PİNPON, iki soba FIRIN, iki diken TOST MAKİNESİ.
- **Kaynaşma:** Yan yana iki duvarın köşesi üçüncü bir eşya olur: SOBA ile BUZLUK'un köşesi SAUNA, KABLO ile SU'nun köşesi ŞOK HAVUZU.
- **Tarif:** Düşman dokunduğu duvarın etkisini taşır, sıra önemlidir. Oyuncaktaki altı tarif aşağıda.
- **TAM TUR:** Aynı düşman dört duvara da değerse beş kat para. Tek duvara yığılan bu yüzden kazanamaz.
- **KATALOG:** Bulunan tarif, evrim ve köşeler.

| Önce | Sonra | Tarif | Ne olur |
|---|---|---|---|
| Buzluk | Diken | BUZ KIRACAĞI | Parçaları komşulara saçılır |
| Soba | Diken | ŞİŞ KEBAP | Üç kat para |
| Buzluk | Trambolin | BUZ HOKEYİ | Durmadan kayar, önüne geleni devirir |
| Buzluk | Soba | HAŞLANDI | Buharı herkesi karşı duvara üfler |
| Soba | Buzluk | ÇATLADI | Patlar, çevresini dağıtır |
| Soba | Kablo | SİGORTA ATTI | Bütün oda çarpılır |

**Büyüyen şey:** SEKME, yani vurduğunun kaç duvara daha düşeceği: 0, 1, 2 ve sonunda durmayana kadar. Onunla birlikte oda (300x168'den 960x540'a) ve kalabalık (2'den 60'a) büyür. Koşular arasında kalıcı olarak yeni rulo türü ve başlangıç rulosu açılır.

**Büyük dönüş, dördüncü duvarı yıkmak:** Oyunun ortasında ekranın camı da duvar olur. Düşman sana doğru düşüp cama yapışır, cama da rulo serilir.

**Boss, EV SAHİBİ:** Oda onundur, senin yönünü çevirir ve seni kendi serdiğin duvarlara düşürür. Duvara değmeden hemen önce vurursan o düşer (iade).

1. KİRA GÜNÜ: sakin. Duvarları içeri iter, oda daralır.
2. TADİLAT: huysuz. Rulolarının yerini değiştirir.
3. TAHLİYE: öfkeli. Odayı ikinizle birlikte döndürür.
4. DEPREM: çıldırmış. Camı da kullanır, sana doğru düşer.

**Kaos, ÇAMAŞIR MAKİNESİ:** Oda dönmeye başlar, herkes duvardan duvara düşer, sonunda SIKMA gelir.

**BOŞLUK'un işi:** kıskanç. "Eskiden herkes bana düşerdi."

**Yakın oyunlar:** [Forcebound](https://onatsustudio.itch.io/forceboundprototype) (düşman yalnız duvara itilince ölür), [Hook & Shield](https://tinytouchtales.itch.io/hook-and-shield) (dikenli duvara it ya da çek), [Maraka](https://rawg.io/games/maraka) (dikene ya da obur bitkiye fırlat), [Spiritfall](https://store.steampowered.com/app/1835240) (duvara çarptırma), [The Flaws of Gravity](https://store.steampowered.com/app/628700/The_Flaws_of_Gravity/) (duvarda yürür, dünyanın yönünü değiştirirsin), [BALL x PIT](https://www.gamesradar.com/games/roguelike/ball-x-pit-review) (duvardan seken mermi). Farkımız: düşman öbür duvara TAŞINIYOR, duvarları sen döşüyorsun ve dokunma sırası tarif oluyor.

**Riskler:** Dört yönü aynı anda okumak zor olabilir: düşeceği yönü gösteren ok hep görünsün, oda ekrana sığsın. Tek ekranlık odalar Dead Cells'in koşma hissini azaltır: aralara kısa koridor girsin.

## 2. DİLİM

**Kural:** Kılıcın her şeyi keser. Bağı kopan parça, üstündeki herkesle birlikte düşer.

**İlk dakika (oyuncakta var):** Zemini üç zincir tutuyor. Üçünü de kes, son zinciri kesince kenara zıpla. Zemin düşmanlarla birlikte BOŞLUK'un ağzına gider, o da tonla para öder.

**Bağlı sistem:** Kılıç kestiği şeyin huyunu alır. Kablo elektrik verir (dört kesik boyunca kestiğin parçanın üstündekiler çarpılır), gaz borusu sonraki kesiği patlatır. Sonra gelecekler: su, bal, cam. İki malzeme kaynaşır (su ile kablo bütün katı çarpar). Kesiğin şekli evrimleşir: UZUN, ÇİFT (arası dilim olup düşer), ARTI. KATALOG'un adı YIKIM RAPORU: bulduğun çöküş türleri.

**Büyüyen şey:** kesik boyu (oyuncakta 3 metreden başlar), sonra bütün kat, sonra bütün bina. Ağır parça alttaki katı kırar, çöküş zincirlenir. Tek yere vuran kazanamaz, çünkü para düşen TONDAN gelir.

**Büyük dönüş:** Kamera geri çekilir: meğer bütün bina bir üst binanın ZEMİN KATIYMIŞ.

**Boss, KOLON:** Kestiğin parçaları toplayıp kendine kol bacak yapar. KOLON ağırbaşlıdır ve kiriş savurur, KEPÇE sinirlidir ve zemini koparıp atar (havada kesersen ona döner), GÖKDELEN çıldırmıştır: üstünde durduğun bina odur, içeriden kesersin.

**Kaos, YIKIM KARARI:** Bina on iki saniye kendi kendini keser.

**BOŞLUK'un işi:** tonla alan müşteri. Beklemeyi sevmez: 9 saniye boş durursan bir bağı kendi koparır. Bu, ulaşılamayan yerde düşman kalınca oyunun kilitlenmesini de önler.

**Yakın oyunlar:** Metal Gear Rising (serbest kesme), Broforce (yıkılan bölüm), [SplitSlice](https://medimonster.itch.io/splitslice) (kesmeli küçük platform oyunu), [Wallbreaker](https://store.steampowered.com/app/5394990) (üstüne inen binaları yukarı doğru kırarsın). Kılıçla bina kesen bir roguelite ya da incremental bulamadım.

**Riskler:** Godot'da en zoru budur: her kesikte binanın hangi parçasının havada kaldığı bulunmalı. Üstelik dövüş, yıkımın gölgesinde kalabilir.

## 3. CEPTEKİ DELİK

**Kural:** Can çubuğu yok, BOY var. Vurduğun küçülür, cebindeki deliğe sığan yutulur, delik büyür.

**İlk dakika (oyuncakta var):** Deliği çerezlerin yanına at, yutsun. Koyunun yanına at: sığmaz, boğazına TAKILIR. Kılıçla kesip küçült: GLUP. Delik 150 santim olunca kapağa at: zemini yutar, her şeyin iki kat büyük olduğu kata düşersin.

**Bağlı sistem:** Delik son yuttuğunu tükürür: koyun düşmandan düşmana seker, virüs beşe bölünür, yarasa kovalar. Sonra: midede iki lokma karışır (koyun ile virüs beş seken koyun eder). KATALOG'un adı MENÜ. Az kesersen lokma büyük kalır ve delik daha çok büyür: hasar yığan aç kalır.

**Büyüyen şey:** delik, 50 santimden metrelere. Delik büyüdükçe kamera uzaklaşır, dünün devi çerez olur.

**Sen de küçülürsün:** Vurulunca boyun kısalır, mavi parçalarını toplarsan geri büyürsün (Dead Cells'teki kaybedilen canı geri alma). Çok küçülürsen delik seni de yutar.

**Boss, 18 METRELİK BLOK:** Can çubuğu yok, boyu yazar. 18 metrede ağır ve kibirli, 12'de öfkeli ve zıplayan, 6'da panik içinde ve hızlı, 2'de incecik sesiyle pazarlık eden biri. Tuğlasını deliğe yutturup geri tükürürsün (iade).

**Kaos, AÇLIK KRİZİ:** Delik dokuz saniye kontrolden çıkar, seni de kovalar.

**BOŞLUK'un işi:** silahın kendisi. Cebinde yaşar, her lokmaya yorum yapar.

**Yakın oyunlar:** [Gluttony](https://playtester.io/gluttony) (zayıflat, atılıp yut), [Downsizing](https://itch.io/jam/gmtk-2024/rate/2910999) (vurulan küçülür, boy candır), [A Game About Feeding A Black Hole](https://store.steampowered.com/app/3694480/) (3.890 inceleme, Çok Olumlu; şikâyet: dümdüz ağaç, yarım saat sonra aynı his), Donut County, hole.io, Kirby. Parçaların hepsi ayrı ayrı yapılmış, yeni olan birleşimi.

**Riskler:** Delik öne çıkıp kılıcı gereksiz kılabilir. İlk bakışta tanıdık gelebilir.

## Yedekler

- **DİSKET SÜRÜCÜSÜ** (makinenin içine girip onu sür): [RAM: Random Access Mayhem](https://store.steampowered.com/app/2256450/) çok yakın, bıraktım.
- **EL EMEĞİ** (silahını kendin çiz, çizdiğin şekil vursun): en yakını [Draw Sword](https://store.steampowered.com/app/3886770); orada silahın şekli değil, gideceği yol çiziliyor.

## Oyuncakların deneme sonucu

Robotla ölçüldü, insan denemesi yapılmadı. Robot iyi oynamaz, süreler yalnız kaba fikir verir.

| Oyuncak | Baştan sona biten tur | Süre | Not |
|---|---|---|---|
| DÖRT DUVAR | 12 / 12 | 46-104 sn | 138-270 düşman, altı tarifin altısı da çalışıyor |
| DİLİM | 8 / 9 | 54-150 sn | 379-664 ton. Biten sayılmayan turda robot var olmayan 4. karta bastı, oyun takılmadı |
| CEPTEKİ DELİK | 8 / 8 | 62-73 sn | delik 50 cm'den 9-15 metreye |

En kalabalık anlarda tarayıcıda saniyede 76-142 kare. Oyuncaklarda sesler kodla üretiliyor, oyunun kendi sesleri değil; Boss yalnız 3. oyuncakta var.

## Seçimden sonra

Yalnız İLK DİLİM yapılır: tek kat, yedi oda, bir Boss formu, kaos anı ve BOŞLUK'un konuşması, hızlı deneme panelinden tek tuşla açılır. Sevilmezse orada durulur. Sıra tabanlı eski ZEMİN KAT silinmez.
