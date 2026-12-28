# World 4 (YÜRÜ BAKALIM) — Walk Hero Araştırması & Tasarım Spesifikasyonu

> **Hazırlayan:** `w4-researcher`  
> **Tarih:** 28.12.2026  
> **Kapsam:** Walk Hero ve benzeri auto-walker / sıra-dizilim roguelite oyunlarının analizi, mevcut `w4_yol.gd` + `w4_game.gd` prototipinin eksiklerinin tespiti ve `w4-coder` için doğrudan uygulanabilir teknik tasarım spesifikasyonu.  
> **Not:** Bu belge tasarım/araştırma çıktısıdır; canlı oyun dosyalarına dokunulmamıştır.

---

## 1. Piyasa Araştırması: Walk Hero & Benzer Oyunlar

### 1.1 Walk Hero (TERNOX, Aralık 2026) Analizi

**Walk Hero**, tek yönlü otomatik yürüyüş ve savaşı (*auto-walker*), Diablo tarzı yoğun ekipman/ganimet yönetimi ve *Loop Hero* tarzı kalıcı köy inşasıyla birleştiren bir karanlık fantezi roguelite'tir.

| Başlık | Walk Hero'da Nasıl Çalışır? | Oyuncuyu Bağlayan (Övgüler) | Oyuncuyu Soğutan (Şikâyetler) |
|---|---|---|---|
| **Ana Döngü** | Kahraman hiç durmadan sağa yürür ve otomatik savaşır; hareket/kaçınma kontrolü yoktur. | Refleks yorgunluğu olmadan "build kurma" kaşıntısını giderir. | **"Solitaire" Tuzağı:** Dövüş ters giderse seyirci kalırsın; anlık müdahale şansı yoktur. |
| **Mesafe = XP** | XP düşmandan değil, yürünen mesafeden gelir. Hızlanmak hızlı seviye ama Boss'a erken varmak demektir. | Akıllı risk/ödül dengesi: hız stat'ı hem ödül hem tehlikedir. | Düşman çeşitliliği azalınca mesafe sadece sayaç gibi hissettirir. |
| **Tempo / Hız** | Dahili **3x ve 5x hızlandırma** düğmeleri vardır; bir koşu 5–10 dk sürer. | Zamanına saygılıdır; 30 dk'lık survivor yorgunluğu yapmaz. | Hız açılınca eşya kıyaslamak için sürekli duraklatmak gerekir. |
| **Loot & Build** | Düşmanlar sürekli eşya yağdırır; seviye atlayınca Hades tarzı yetenek seçilir. Boss'ların elemental zayıflıkları vardır. | Yolda build pivotlama (ateşten yıldırıma dönme) ve lanetli eşyaların riski heyecan verir. | **Loot Angaryası (Busywork):** Sürekli küçük `+%` artışlı eşyaları metin dolu kutularda kıyaslamak akışı öldürür. |
| **Köy / Meta** | Koşuda toplanan kaynakla köy büyütülür; yeni kahramanlar (6+), pasifler ve tüccarlar açılır. | "Bir koşu daha" hissi güçlüdür, kalıcı ilerleme nettir. | **İkili Zorluk Duvarı (Binary Spikes):** Köy stat'ı yetmezse Boss tek atar; yeterse ezip geçersin. Koşu içi kararlar gölgede kalır. |

### 1.2 Aynı Damardaki Referans Oyunlardan Alınan Tasarım Dersleri

| Oyun | Çekirdek Güç | Sloppy W4'e Alınacak Ders | Kaçınılacak Tuzak |
|---|---|---|---|
| **Loop Hero** | Köy binaları sadece stat değil, **yeni sınıf, iksir, kart yönetimi** açar. Komşu karolar dönüşür (Oasis, Shipwreck, Mountain Peak). | Köy binaları yeni **kural/kalıp/hizmet** açmalı. Yan yana taşlar sadece bonus değil, **fiziksel kaynaşma (dönüşüm)** yapmalı. | Ekranı karmaşık 2D harita ve aşırı kaynak türüne boğma. |
| **Shogun Showdown** | 1D koridor satrancı, **aksiyon kuyruğu (sıra) bulmacası**, düşman niyetlerinin %100 önceden görünmesi (*telegraph*), itme/yer değiştirme. | Düşmanların hamlesi **0.8 sn önceden simgeyle** görünmeli ki `[A]` geri yürüme ve taş sürükleme (0.35x yavaş çekim) gerçek bir taktiksel karara dönüşsün. | Aşırı hesap isteyen ağır satranç temposu (W4 akıcı ve keyifli kalmalı). |
| **Backpack Battles** | Görsel **tarif kaynaşması (recipe fusion)**, siluetle keşif ("Aha!" anı), parça birleştikçe yer açılması. | İki Sv.2+ taş birleşince **tek yuvaya düşen Kaynaşmış Taş** olsun; hem güç patlaması hem tabanda yer açma kararı yaratır. | 6 farklı çapraz çarpanı takip ettiren "Excel tablosu yorgunluğu". |
| **He is Coming** | Yaklaşan Boss'un önceden görünmesi ve koşu boyunca ona karşı build kurma. | Yol haritasında/tabelada sıradaki Boss ve zayıflığı önceden görülsün. | **Counter-Pick Duvarı:** Uzmanlaşmış bir build'i tamamen kilitleyen Boss yapma; her Boss'un en az 2 çözümü olsun. |
| **One Way Heroics** | Sürekli ilerleme baskısı, yol üstü kısa olaylar, stamina/nefes ekonomisi. | Kamplar arası tek tıkla çözülen **mini yol olayları** ve **2 rotalı çatal** seçimi. | Uzun metinli diyalog pencereleri (Sloppy kuralı: kısa, net, akıcı). |
| **Ballionaire / Peglin** | Tetikleme zincirleri (*cascading triggers*), tek bir parçanın bütün sırayı beslemesi. | `ÇAN` gibi zincir tetikleyicileri ve kaynaşmış taşların birbirini beslemesi. | Sonsuz çarpan yığılması (W2 kuralı: destekler üst üste binmez). |

### 1.3 Oyuncu Şikâyetleri Raporuyla Çapraz Kontrol (`docs/research/oyuncu_sikayetleri/RAPOR.md`)
- En büyük şikâyet **"seçimim bir şeyi değiştirmiyor"** ve **"otomasyon beni seyirciye çevirdi"**dir.
- Bizim W4 prototipimizdeki **ADIM DİZME + `[A]` GERİ YÜRÜME (TERS SIRA) + YÜRÜRKEN 0.35x SÜRÜKLEME** mekaniği, Walk Hero'nun en büyük zayıflığı olan *"dövüş ortasında seyirci kalma"* sorununu kökünden çözen **türü kıran** bir buluştur.
- Asıl görevimiz bu çekirdeği bozmak değil, etrafındaki **derinlik (Evrim -> Kaynaşma -> Katalog), aktif köy, yol kararları ve düşman okunaklılığı** katmanlarını W2/W3 seviyesine çıkarmaktır.

---

## 2. Mevcut W4 Prototipi (`w4_yol.gd` + `w4_game.gd`) Eksik Analizi

| Alan | Mevcut Prototip Durumu | Sorun / Eksik | Hedeflenen Çözüm |
|---|---|---|---|
| **Taş İlerlemesi** | 9 taş var; aynı taş üstüne konunca sadece `lv` artar (`0.6 + 0.4 * lv`). 12 adet `PAIRS` (çift) var. | Düz sayı artışı, "yeni davranış" yok. W2/W3'teki **Evrim -> Kaynaşma -> Son Kaynaşma** keşif döngüsü eksik. | Her taşa **Sv.2 Huy** ve **Sv.3 Usta Biçimi**; 12 **Kaynaşma**; 6 **Son Kaynaşma**; **KATALOG [I]**. |
| **Köy Binaları** | 5 bina (`firin`, `demirci`, `taban`, `ip`, `nefes`). `taban` hariç hepsi düz `+%` / `+8` stat. | Walk Hero'daki "stat duvarı" tuzağı. Bina kurmak yeni bir oynanış kapısı açmıyor. | 6 **Aktif Bina**: Çorba seçimi, Kaynaşma/Reroll Örsü, **4 Ayakkabı Kalıbı (Sınıf)**, Lanetli Bağcık, Ritim Çeşmesi, Rota Tabelası. |
| **Yol & Çevre** | `_walk()` sadece 190..goal arası düz düşman listesi dizer. | Yolda çevresel karar, zemin farkı, yol ayrımı veya olay yok; her yürüyüş aynı hissettirir. | 4 **Zemin Bölgesi** (Su, Çamur, Yokuş, Buz), kampta **2 Rota Çatalı**, 6 **Tek-Tık Yol Olayı**. |
| **Düşman & Okunaklılık** | 5 normal düşman (`paket`, `yarasa`, `inek`, `virus`, `antivirus`), niyet göstergesi yok. | Oyuncu ne zaman zıplayacağını veya geri yürüyeceğini tahmin edemiyor; sadece Boss'larda taktik çıkıyor. | **0.8 sn Niyet Simgesi** (`!`, `#`, `<<<`, `~`), 4 yeni düşman (`supurge`, `suluk`, `ayna`, `kirkayak`), her Boss'a 2 çözüm yolu. |
| **Anlatıcı & Lore** | SAĞ TEK komik ve temaya uygun ama `lore.md` kuralındaki **LOCK IN** anı yok. | Boss dövüşünde dramatik ton sıçraması eksik. | SOL TEK karşılaşmasında SAĞ TEK'in **LOCK IN** anı + ilk zafer sonrası NG+ (**Çift Ayakkabı**). |

---

## 3. Kapsamlı Tasarım Spesifikasyonu (W4: YÜRÜ BAKALIM 2.0)

### 3.1 Taş Evrimi (Sv.1 -> Sv.2 -> Sv.3)

Aynı taş üstüne konduğunda `lv` yine artar, ancak **Sv.2** ve **Sv.3** eşiklerinde taşın **adı, simgesi ve davranışı** evrilir (W2 `EVOS` felsefesi). Sv.4+ sadece makul ölçekleme (+%20/Sv) verir; asıl patlama **Kaynaşma** ile gelir.

| Taş ID | Damar | Sv.1 (Temel) | Sv.2 (Evrim — Huy/Element) | Sv.3 (Usta Biçimi — Yeni Davranış) |
|---|---|---|---|---|
| `kilic` | **VURAN** | **KILIÇ:** Önündekine 6 vurur. | **KIVILCIM KILIÇ:** 9 vurur + düşmanı 1 sn **Yavaşlatır**. | **BİÇEN KILIÇ:** Önündeki **tüm** yakın düşmanları (menzil 68) tek darbede keser. |
| `ok` | **VURAN** | **OK:** En uzaktakine 4 vurur. | **DELEN OK:** 6 vurur, yoldaki tüm düşmanları **deler**. | **BUMERANG OK:** En uzağa gider, **dönerken** bir daha vurur (2x). |
| `ates` | **VURAN** | **ATEŞ:** Yakındakileri yakar. | **KOR ATEŞ:** Yanık hasarı x1.6 + zırh/kalkan **eritir**. | **YANARDAĞ:** Yanan düşman ölünce patlar, çevresine **12** vurur. |
| `zipla` | **KOŞAN** | **ZIPLA:** 0.62 sn dokunulmaz, uzun adım. | **YAYLI TABAN:** Zıplarken yere inince **4 şok hasarı** vurur. | **ÇİFT SIÇRAMA:** Havada kalma 0.85 sn + **nefes +%25** doldurur. |
| `tekme` | **KOŞAN** | **TEKME:** 3 vurur, geri iter, sersemletir. | **ÇİVİLİ TEKME:** İtilen düşman arkadakine çarparsa ikisi de **6 yer**. | **HORTUM TEKME:** İleri doğru küçük bir rüzgâr dalgası yollar, **herkesi** iter. |
| `can` | **KOŞAN** | **ÇAN:** Sıradaki taş 2 kez çalışır. | **YANKI ÇANI:** Sıradaki taş 2 kez çalışır + **çift bozulmaz**, +1 nefes. | **KİLİSE ÇANI:** Hem **önceki** hem **sonraki** taşı birer kez ekstra tetikler! |
| `kalkan` | **DAYANAN** | **KALKAN:** Sıradaki darbeyi yutar. | **DİKENLİ KALKAN:** Yuttuğu darbede vurana **5 geri vurur**. | **SIĞINAK:** Kalkan doluyken basılırsa tüm düşmanları **geri iter**. |
| `corap` | **DAYANAN** | **ÇORAP:** 2 can doldurur. | **YÜN ÇORAP:** 4 can doldurur + **1 düğümü/çamuru** temizler. | **TERMAL ÇORAP:** Can doluysa fazlalığı **Kalkan**'a çevirir. |
| `para` | **DAYANAN** | **BAĞCIK:** 1 bağcık kazandırır. | **ALTIN BAĞCIK:** 2 bağcık + sıradaki saldırı **+%35** güçlü. | **DÜĞÜM KESESİ:** 3 bağcık + eldeki **en düşük Sv** taşa tur sonuna kadar +1 geçici güç. |

> **Denge Kuralı (W2'den miras):** `ÇAN` üst üste binmez (iki Çan yan yana gelirse 4x değil, 2x + 1 ekstra adım hızı verir). Sonsuz çarpan yığılması yasaktır.

---

### 3.2 Bağlı Tarifler: 12 Kaynaşma + 6 Son Kaynaşma + KATALOG [I]

#### Nasıl Çalışır? (0 Sürtünme, Tek Tık)
1. **Çiftler (`PAIRS`, 12 adet):** Mevcut sistem aynen kalır! İki temel taş yan yana durduğunda (Sv.1 bile olsa) adım sırasına göre çift bonusu tetiklenir. İleri `[D]` ve geri `[A]` yürüyünce **farklı çiftler** çalışır.
2. **Kaynaşma (Füzyon — 12 adet):**
   - **Koşul:** Kunduracı Örsü (Köy binası Sv.1+) açıksa VE yan yana duran iki farklı taşın **ikisi de en az Sv.2** ise (veya kampta/özel olayda), iki yuvanın tam arasındaki ok simgesi parlayan bir **`+` (DİKİŞ)** düğmesine dönüşür.
   - **Sonuç:** `+` düğmesine tıklayınca (sıra fark etmez!) iki taş **tek bir Kaynaşmış Taşa** dönüşür, diğer yuva **boşalır** (yeni taş koyabilirsin!).
   - Kaynaşmış taşlar doğrudan mevcut 12 `PAIRS` temasının "fiziksel formudur" — oyuncu çiftleri öğrendikçe kaynaşmaları sezgisel olarak tahmin eder.

| # | Malzeme A + B (ikisi de Sv.2+) | Kaynaşmış Taş Adı | Damar | Ne Yapar? (Tek Yuvada!) |
|---|---|---|---|---|
| 1 | `zipla` + `kilic` | **GÖKTAŞI TOPUK** | VURAN | Zıplar, inerken önündekine **20** vurur + şok dalgası. |
| 2 | `ates` + `ok` | **FİŞEK** | VURAN | En uzağa delen **16** vurur, geçtiği herkesi yakar. |
| 3 | `ok` + `ok` *(Sv.2+Sv.2)* | **OK YAĞMURU** | VURAN | Ekrandaki tüm düşmanlara **2 dalga** ok yağdırır (her biri 7). |
| 4 | `tekme` + `kilic` | **BİÇERDÖVER** | VURAN | Yakındakini **14** keser, geri iter ve sersemletir. |
| 5 | `kalkan` + `tekme` | **KOÇBAŞI BOT** | DAYANAN | +1 Kalkan alır ve tüm hattı süpürüp **10** vurarak iter. |
| 6 | `kalkan` + `kalkan` *(Sv.2+Sv.2)* | **KALE KABUK** | DAYANAN | +2 Kalkan; kalkan kırılınca çevresine **12** diken patlatır. |
| 7 | `corap` + `ates` | **SİS ÇORABI** | DAYANAN | +3 Can + yakındaki tüm düşmanları **yakar ve sersemletir**. |
| 8 | `para` + `para` *(Sv.2+Sv.2)* | **ALTIN MAKARA** | DAYANAN | +5 Bağcık + harcanmamış her 50 bağcık için tüm vuruşlar +%3 (en çok +%30). |
| 9 | `ates` + `zipla` | **ROKET ÇİZME** | KOŞAN | Zıplar, kalkarken çevresine **16** yakıcı patlama + 2 kat ileri atılır. |
| 10 | `kilic` + `para` | **HARAMİ BIÇAĞI** | KOŞAN | Önündekine **12** vurur, her vuruşta **+4 Bağcık** düşürür. |
| 11 | `corap` + `zipla` | **PAMUK BULUT** | KOŞAN | Zıplar, +5 Can doldurur ve **tüm düğüm/çamurları** siler. |
| 12 | `can` + `tekme` *(yeni çift)* | **GÖKGÜRÜLTÜSÜ** | KOŞAN | Herkesi sersemletir + sıradaki taşı **2 kez** çalıştırır. |

> *Not:* `kilic+zipla` (Vur Kaç) ve `zipla+kilic` (Tepeden İniş) çift olarak ayrı kalır (sıra önemli!); ancak ikisi kaynaşınca **GÖKTAŞI TOPUK** olur. `ok+ok`, `kalkan+kalkan`, `para+para` aynı türden iki ayrı yuvadaki Sv.2+ taşın yan yana gelmesiyle kaynaşır!

#### Son Kaynaşma (6 Nihai Taban — W2 `MATTERS -> FINALS` Modeli)
Yan yana duran **herhangi iki farklı Kaynaşmış Taş**, damarlarına göre (**VURAN / KOŞAN / DAYANAN**) 6 Son Kaynaşma'dan birine birleşebilir:

| Damar İkilisi | Son Kaynaşma Adı | Etki |
|---|---|---|
| **VURAN + VURAN** | **YILDIRIM ÖKÇE** | Her basışta ekrandaki en güçlü 3 düşmana **28** + zincirleme yakma. |
| **VURAN + KOŞAN** | **KASIRGA ADIM** | Zıplar, havadan **22** alan hasarı indirir, sıradaki taş **2x** çalışır. |
| **VURAN + DAYANAN** | **VOLKAN KALE** | +2 Kalkan, yakındaki herkesi yakar ve **18** patlama vurur. |
| **KOŞAN + KOŞAN** | **IŞIK HIZI** | Nefesi tamamen doldurur, 1.5 sn ücretsiz depar + **her düşmanı itip 14 vurur**. |
| **KOŞAN + DAYANAN** | **ALTIN YOL** | +6 Can, +8 Bağcık, tüm düğümleri çözer, 0.8 sn dokunulmazlık. |
| **DAYANAN + DAYANAN** | **DEMİR ÇİFT** | +3 Kalkan, +6 Can; her bloklanan darbe **20** karşı şok dalgası atar. |

#### KATALOG `[I]` (Taban Defteri)
- Köyde sağ üstte ve duraklatmada/yolda `[I]` tuşuyla açılır.
- 5 sekme: **EVRİMLER (27)** | **ÇİFTLER (12)** | **KAYNAŞMALAR (12)** | **SON TABANLAR (6)** | **HAZIR DİZİLİMLER (4)**.
- Keşfedilmemiş tarifler *Backpack Battles* tarzı **siluet + malzeme ipucu** ("? + ?") gösterir.
- **Keşif Ödülü:** Her yeni Çift `+5`, yeni Evrim `+8`, yeni Kaynaşma `+15`, yeni Son Kaynaşma `+30` kalıcı Bağcık verir! (İlk dakikadan itibaren koleksiyon motivasyonu).

---

### 3.3 Aktif Köy Binaları & 4 Ayakkabı Kalıbı (Loop Hero + Walk Hero Dersi)

Düz `+%` stat veren 5 bina yerine, **her seviyesi somut bir kural veya seçenek açan 6 Aktif Bina** tasarlanır. Eski kayıtların `houses` sözlüğüyle uyumlu olacak şekilde ID'ler korunabilir veya eşlenebilir:

| ID | Yeni Adı | Eski İşlev | Yeni Aktif İşlev (Seviyelerle Açılan Kurallar) |
|---|---|---|---|
| `firin` | **ÇORBA KAZANI** | Can +8 | Her seviye +5 HP **VE** koşu başı seçilen **Çorba Menüsü** açar: **Sv.1** *Mercimek* (ilk 3 darbe yarı hasar), **Sv.2** *İşkembe* (geri yürürken her 2 adımda +1 can), **Sv.3** *Tarhana* (1. yuvadaki taş Sv.2 başlar), **Sv.4** *Kelle Paça* (Boss'a +%25 hasar). |
| `demirci` | **KUNDURACI ÖRSÜ** | Hasar +%15 | Her seviye +%8 hasar **VE** mekanik açar: **Sv.1** Tabanda **KAYNAŞMA (`+`)** açılır, **Sv.2** Kampta koşu başı 2 **YENİLE (Reroll)**, **Sv.3** Kampta **TAŞ SÖK** (yuvayı boşalt, +10 Bağcık), **Sv.4** Son Kaynaşma açılır. |
| `taban` | **TABAN ATÖLYESİ** | +1 Yuva (max 3) | **Sv.1–3:** +1 Taban Yuvası (6 -> 9) **VE** her seviyede yeni bir **AYAKKABI KALIBI (Oynanabilir Stil)** açılır! |
| `ip` | **BAĞCIK DOKUMA** | Bağcık +%25 | Her seviye +%15 bağcık **VE**: **Sv.1** Yolda **Lanetli Bağcık** (yüksek ödüllü riskli taşlar) belirir, **Sv.2** Ölünce tabandaki 1 taşı **YADİGÂR** olarak sonraki koşuya sakla, **Sv.3** Katalog keşif ödülleri x2. |
| `nefes` | **RİTİM ÇEŞMESİ** | Nefes +%30 | Nefes kapasitesi **VE**: **Sv.1** **2x HIZ** düğmesi (Walk Hero tempo konforu), **Sv.2** **TAM ADIM** (boşluk/D'ye adım anında basınca ücretsiz depar), **Sv.3** Koşarken basılan taşlar +%20 güçlü. |
| `tabela` *(YENİ)* | **ROTA TABELASI** | *(yok)* | **Sv.1** Kampta **2 ROTA ÇATALI** (Kısa/Elit vs Uzun/Olay) açılır, **Sv.2** Sıradaki Boss ve zayıflığı üst çubukta görünür, **Sv.3** Koşu ortası **1 Kestirme** (doğrudan Elit/Örs odasına atla). |

#### 4 Ayakkabı Kalıbı (Walk Hero Karakter Çeşitliliği — Taban Atölyesiyle Açılır)

| Kalıp | Açılış | Taban & Oynanış Farkı |
|---|---|---|
| **1. SPOR AYAKKABI** | Başlangıç | Dengeli. 6 yuva, standart nefes, başlangıç: Kılıç, Kılıç, Zıpla, Kalkan. |
| **2. ÇİVİLİ KRAMPON** | Atölye Sv.1 | Geri itme x1.8, `TEKME` ve `KILIÇ` +%25 hasar; ama `ZIPLA` süresi %30 kısa. |
| **3. TERLİK** | Atölye Sv.2 | **Sadece 4 yuva**, ama adım ritmi **%40 daha hızlı** (`BEAT * 0.65`)! Kombo makinesi. |
| **4. YAĞMUR ÇİZMESİ** | Atölye Sv.3 | Çamur/Sakız yavaşlatmaz, kalkan tavanı +2, başlangıçta `KALKAN` Sv.2; ama `[D]` koşamaz (ağır tank). |

---

### 3.4 Zemin Tipleri, Kampta Çatal Seçimi ve 6 Mini Yol Olayı

#### 4 Çevresel Zemin Bölgesi (Her yürüyüşte 1 bölge, 180–240 px uzunluğunda)
Yolun ortasında görsel olarak belirgin bir şerit olarak çizilir. Oyuncu bölgeye girerken tabanını sürükleyip (0.35x yavaş çekim) o zemine göre yeniden dizebilir:

| Zemin | Biyom | Kural Etkisi | Taktiksel Karar |
|---|---|---|---|
| **SU BİRİKİNTİSİ** | Kaldırım / Çamur | `ATEŞ` çalışmaz; ama `OK` ve `ÇAN` +%50 güçlü, `ÇORAP` ıslanır (+1 can yerine sersemletici şapırtı). | Suya girmeden `ATEŞ`'i arkaya kaydır, `OK`'u öne al! |
| **DERİN ÇAMUR** | Çamur | Yürüme hızı %60, koşma 2x nefes yer; ama `TEKME` düşmanı çamura gömer (2x sersemletme). | `TEKME` öne, `ZIPLA` ile üstünden atla! |
| **DİK YOKUŞ** | Merdiven Altı | İleri yürümek yavaş ama her adım +1 Bağcık; `[A]` geri yürümek **2x hızlı** (kayarak inme). | Geri yürüyüş çiftlerini (savunma/vur-kaç) burada parlat! |
| **BUZLU ZEMİN** | Merdiven Altı | Her 2. adımda kayıp **iki yuva birden** tetiklenir (hızlı ama tehlikeli). | Yüksek tempo hasar için ideal, ama kalkanı zamanla! |

#### Kampta 2 Rota Çatalı (Rota Tabelası Sv.1+)
Kamp ekranında taş seçtikten sonra (veya seçmeden önce) iki kısa tabela çıkar:
- **SOL TABELA (TEHLİKELİ):** *"ÇAMUR + ELİT DÜŞMAN -> Ödül: Sv.2 Taş"*
- **SAĞ TABELA (SÜRPRİZ):** *"YOL OLAYI (Kunduracı / Sepet / Örs) -> Normal Düşmanlar"*

#### 6 Mini Yol Olayı (Yolun ortasında, tek tık 2 seçenek — metin duvarı YOK)

| Olay | Seçenek A | Seçenek B |
|---|---|---|
| **1. Seyyar Kunduracı** | Tabandaki 2 uyumlu taşı (Sv.1 bile olsa!) **hemen Kaynaştır**. | Rastgele bir taşı **+1 Sv** yükselt. |
| **2. Kayıp Çorap Sepeti** | **Lanetli Taş** al (Sv.3 başlar, 2 yürüyüş sökülmez/sürüklenmez). | Güvenli **+20 Bağcık** al. |
| **3. Parlak Kaldırım Taşı** | Seçtiğin bir yuvayı koşu sonuna kadar **ALTIN YUVA** yap (o yuvadaki taş +%35 güçlü). | Canını **%40** doldur. |
| **4. Ters Giymiş Yolcu** | Taban dizilimini komple **ters çevir**, karşılığında tüm taşlara **+1 Sv** (1 yürüyüş). | Pas geç (+10 Bağcık). |
| **5. Çamur Çukuru** | Tabanında `ZIPLA` varsa üstünden atla (**+25 Bağcık + 1 Ücretsiz Taş**). | Çamuru yut (1 yuva 1 yürüyüş bağlanır, ama **+15 Bağcık**). |
| **6. Bağcık Dilencisi** | 15 Bağcık ver -> Sıradaki Boss'a karşı **+2 Kalkan** ve zayıflık ipucu. | Reddet -> Dilenci seni kovalar (mini hızlı düşman, kesince +25 Bağcık). |

---

### 3.5 Düşman Niyet Gösterimi (Telegraph), 4 Yeni Düşman ve Boss Cilası

#### Niyet Gösterimi (*Shogun Showdown* Kuralı)
Her düşman saldırmadan **0.8 sn önce** (`wait <= 0.8`) kafasının üstünde net bir piksel simge yanıp söner:
- **`!` (Kırmızı):** Ağır darbe geliyor -> `ZIPLA` veya `KALKAN` zamanla ya da `TEKME` ile kes!
- **`#` (Mavi):** Zırh/Kalkan açtı -> Fiziksel vuruş yarıya iner, `ATEŞ` veya `TEKME` kırar.
- **`<<<` (Mor):** İtme/Çekme/Bozma hamlesi.
- **`~` (Sarı):** Uzak menzil atışı -> `ZIPLA` ile sıyrıl veya `OK` ile önce onu indir.

#### 4 Yeni Düşman (Toplam 9 Normal Düşman)

| ID | Biyom | HP / Hasar | Özgün Huyu (Taban/Adım Etkileşimi) |
|---|---|---|---|
| `supurge` | Kaldırım | 18 / 3 | Vurunca kahramanı **45 px geri iter** ve sıradaki adımı boşa düşürür -> `KALKAN` veya `OK` ile çöz. |
| `suluk` | Çamur | 22 / 2 | Yaklaşınca en sağdaki **dolu yuvayı emer** (çalışmaz); sülük ölünce yuva açılır. |
| `ayna` | Merdiven Altı | 28 / 4 | Uzak saldırıları (`OK`) **geri yansıtır**! -> Yürürken `OK`'u arkaya, `KILIÇ/TEKME`'yi öne sürükle! |
| `kirkayak` | Merdiven Altı | 40 / 3 | Her darbede en fazla **8 hasar** alır (halka düşürür) -> Tek ağır vuruş yerine `YAYLIM`, `ATEŞ` veya `ÇAN` ister. |

#### Boss İyileştirmeleri (Her Boss'a 2 Çözüm + SAĞ TEK LOCK IN)
1. **DÜĞÜM (4. Yürüyüş):** Yuva bağlar. Çözüm 1: `[A]` geri 3 adım. **Çözüm 2 (Yeni):** `ATEŞ` / `YÜN ÇORAP` basılınca bağlı 1 yuva yanıp çözülür.
2. **SAKIZ (8. Yürüyüş):** Nefesi bitirir, geri yürümeyene çift vurur. Çözüm 1: `[A]` geri yürü. **Çözüm 2 (Yeni):** `ZIPLA` havadayken sakızı koparır ve boss'a 10 geri teper.
3. **SOL TEK (12. Yürüyüş):** Her 3. adımı sana karşı basar. Çözüm 1: 3. adımı `KALKAN`/`ZIPLA`/`ÇORAP`'a denk getir. **Çözüm 2 (Yeni):** `ÇAN` basıldığında adım sayacı kayar, Sol Tek'in ritmi bozulur ve 1.5 sn sersemler!
4. **SAĞ TEK LOCK IN Anı (`lore.md` uyumu):** SOL TEK ekrana girdiğinde müzik bir an kesilir, SAĞ TEK'in çizimi keskinleşir/ciddileşir: *"Şaka bitti. Kırk kilometre tek ayak geldim. Bağcığını bağla, bu sefer ters giyilmeyeceğim."* — Sonra dövüş başlar.

---

## 4. Alternatif / Hibrit Walk Hero Mekanik Fikirleri

Mevcut "Taban Dizilimi" sistemini daha da benzersiz kılmak için 3 hibrit mekanik önerisi (Faz 4 veya NG+ için):

| Fikir | Nasıl Çalışır? | Neden Güçlü? | Uygulama Maliyeti |
|---|---|---|---|
| **Hibrit A (ÖNERİLEN): "AYAK İZİ" (Yola İz Bırakma)** | `ATEŞ` yola **Kor İzi**, `ÇORAP` **Yumuşak İz**, `KALKAN` **Tümsek** bırakır (yerde 6 sn kalır). `[A]` ile geri yürüyüp düşmanı kendi izlerinin üstüne çektiğinde izler tetiklenir! | `[A]` geri yürüme mekaniğini sadece "ters taban" olmaktan çıkarır, **uzamsal tuzak** kurma oyununa çevirir (*Loop Hero* + *Shogun Showdown* sentezi). | **Düşük** (`footprints: Array[Dictionary]` dizisi, 30 satır kural). |
| **Hibrit B: "VİTESLİ YÜRÜYÜŞ" (Tempo Çarpanı)** | Hasar almadan her 8 adımda bir **VİTES** artar (Vites 1 -> 2 -> 3 COŞKU). Vites 3'te taşlar %35 hızlı basılır, bağcık x1.5 olur; darbe yiyince Vites 1'e düşer. | Walk Hero'nun "hız = ödül/risk" duygusunu doğrudan adım ritmine bağlar; `KALKAN` ve `ZIPLA`'yı çok değerli kılar. | **Düşük** (1 sayaç + üst çubukta vites göstergesi). |
| **Hibrit C (NG+ / İlk Zafer Sonrası): "ÇİFT AYAKKABI"** | SOL TEK yenilip barışınca (`wins >= 1`) açılan **ÇİFT MODU**: Taban ikiye bölünür (Sağ 4 yuva + Sol 4 yuva), adımlar Sağ-1 -> Sol-1 -> Sağ-2 -> Sol-2 diye çapraz basılır! | Lore ile %100 bütünleşir ("Artık ÇİFTİZ!"), oyunu bitirdikten sonra bambaşka bir dizilim bulmacası açar. | **Orta** (ayrı mod bayrağı, NG+ kilidi). |

---

## 5. `w4-coder` İçin Teknik Mimari & Uygulama Planı

### 5.1 Dosya Yapısı (Kural / Görsel Ayrımını Koruyarak)
`BolumSahne` ve `tools/w45_check.tscn` kuralına uygun olarak **tüm oyun kuralları çizimsiz `RefCounted` sınıflarında** kalmalıdır:

| Dosya | Sorumluluk | Not |
|---|---|---|
| `scripts/w4/w4_tarif.gd` *(YENİ)* | `EVOS` (9x3), `PAIRS` (12), `FUSIONS` (12), `FINALS` (6), `can_fuse(a, b)`, `fuse(a, b)`, `title_of(slot)`, `desc_of(slot)` | Tek gerçeklik kaynağı (W2 `TdSpells` gibi). Çizim bilmez. |
| `scripts/w4/w4_koy.gd` *(YENİ)* | `HOUSES` (6 aktif bina), `SHOES` (4 ayakkabı kalıbı), `SOUPS` (4 çorba), `EVENTS` (6 yol olayı), `GROUNDS` (4 zemin) | Saf veri + yardımcı kural fonksiyonları. |
| `scripts/w4/w4_yol.gd` *(GÜNCELLE)* | Çekirdek koşu döngüsü, adım, zemin bölgesi, yol olayı, niyet (`intent`), kaynaşma tetiği, ayak izi (`prints`), vites (`gear`), güncellenmiş `bot()`. | Eski kayıtlarla geriye uyumlu `restore()`/`store()`. |
| `scripts/w4/w4_katalog_ui.gd` *(YENİ)* | KATALOG `[I]` çizim katmanı (Evrimler, Çiftler, Kaynaşmalar, Son Tabanlar, Hazır Dizilimler). | `W4Game` içinde `_draw_world()` üzerinden çağrılır. |
| `scripts/w4/w4_game.gd` *(GÜNCELLE)* | Yeni köy UI (kalıp + çorba seçimi), tabanda `+` kaynaşma düğmesi, niyet simgeleri, zemin şeridi, yol olayı/çatal ekranı, 2x hız, LOCK IN, F2 hileleri. | UI renkleri yalnız `RetroUI`'dan; düğmelere ekstra ses bağlama (`UiFeel` veya mevcut `audio.play` desenini koru). |

### 5.2 Kayıt Şeması (`user://sloppy_world4.json` — Geriye Uyumlu)
Mevcut anahtarlar (`laces`, `houses`, `best`, `wins`, `seen`) aynen korunur; yeni alanlar varsayılan değerle eklenir:
```json
{
  "laces": 0,
  "houses": {"firin": 0, "demirci": 0, "taban": 0, "ip": 0, "nefes": 0, "tabela": 0},
  "best": 0,
  "wins": 0,
  "seen": [],
  "evos": [],
  "fusions": [],
  "finals": [],
  "shoe": "spor",
  "soup": "",
  "heirloom": {}
}
```

### 5.3 F2 Hızlı Deneme (`_cheats()`) Yeni Girişleri
Kullanıcının tüm yenilikleri tek tıkla deneyebilmesi için `_cheats()` başına şunlar eklenmeli:
1. `"KAYNAŞMA DENE (Sv.2 TABAN)"` — Tabanı Sv.2 uyumlu taşlarla doldurup `+` düğmelerini hemen gösterir.
2. `"SON KAYNAŞMA DENE"` — Tabana 2 kaynaşmış taş koyar.
3. `"YOL OLAYI AÇ"` — Rastgele bir mini yol olayını anında tetikler.
4. `"KATALOG [I]"` — Taban Defteri'ni açar.
5. `"TÜM KÖYÜ AÇ"` — 6 binayı, 4 kalıbı ve çorbaları denerken açar.
*(Mevcut Boss atlama, Kampa Var, +200 Bağcık, W5/W3 geçişleri altta korunur.)*

### 5.4 Önerilen Uygulama Fazları & Denge Hedefleri
- **Faz 1 (Çekirdek Derinlik — En Yüksek Etki):** `w4_tarif.gd` (Evrim Sv.2/Sv.3 + 12 Kaynaşma + 6 Son Kaynaşma), tabanda `+` kaynaşma düğmesi, `w4_katalog_ui.gd` + keşif ödülleri.
- **Faz 2 (Aktif Köy & Kalıplar):** `w4_koy.gd` (6 aktif bina, 4 ayakkabı kalıbı, çorba menüsü, 2x hız, kampta Reroll/Sök).
- **Faz 3 (Yol & Dövüş Cilası):** Düşman niyet simgeleri (`!`, `#`, `<<<`, `~`), 4 yeni düşman, 4 zemin bölgesi, 2 rota çatalı, 6 mini yol olayı, Boss 2. çözümleri + SAĞ TEK LOCK IN.
- **Faz 4 (Hibrit İmza Mekanikler):** Ayak İzi (Hibrit A) + Vitesli Yürüyüş (Hibrit B) + NG+ Çift Ayakkabı (Hibrit C).

**Robot & Denge Hedefi (`tools/w45_check.tscn`):**
- `bot()` kaynaşma yapmayı, zemin/olay seçmeyi ve kalıp kullanmayı bilmeli.
- İlk bitiriş (12. yürüyüş / Sol Tek): **5–8. koşu** arası (mevcut 6. koşu hedefiyle uyumlu).
- Tek koşu süresi: **3–7 dk** (2x hızda 2–4 dk).
- Tüm testlerde `APPDATA` içinde `sloppy_sim` geçen geçici klasör kullanılmalı.
