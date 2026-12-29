# World 3 notları (Masaüstü Avı)

Ayrıntı notlarıdır; kurallar ve güncel durum AGENTS.md'dedir. Yeni bilgi gelince günlük gibi sona ekleme, ilgili satırı güncelle.

Durum: docs/world3_durum.md, tasarım: docs/world3_tasarim.md, sıradaki 12 kat, 18 yedek ve 3 Boss için [ilk seçim](../world3_secim.md) ve [Codex seçimi](../world3_kat_secimi.md). İki önerinin ortak altı oyunu Codex seçiminde listeleniyor.

## İş zinciri, vardiya ve kart seçimi (28-29.12.2026)

Kullanıcı 28.12.2026'da "minigame'ler random, 2 dakikada bitiyor, boş; her birinin kendi core loop'u olsun" dedi (Boss'lara laf etmedi, yeni oyun ya da kaynaşma istemedi). Ertesi gün "baya tırt, bazılarında ne yaptığını anlamadan geçiyorsun" dedi. Oynayınca çıkan sebepler: işler kaos sırasında kendiliğinden doluyordu, üst şeritte yedi iş 6 saniyede bir dönüyordu, ilk 10 saniyede 5-8 "YENİ" bildirimi çıkıyordu, tur bitince ne kazandığını söyleyen ekran yoktu. F2'nin OYNA düğmesi de dersi ve vardiyayı atlıyordu; kullanıcı katları hep açıklamasız görmüştü.

- **İŞ ZİNCİRİ** (`w3_vardiya.gd` `chain`; vardiyalı 15 kat): fişin yedi işi TEK TEK oynanır. Sıra: BAŞLIK (katın fiili) > BULDOK GÖSTERİYOR (katın robotu birkaç saniye oynar, bastığı tuş üstte yanar, tıkla geç) > SIRA SENDE > ısınma > işler; her işten sonra SONUÇ penceresi (`w3_sonuc_ui.gd`: ne kazandın, ne buldun, üç geliştirme). [H] gösteriyi yeniden oynatır, 13 saniye boş duran oyuncuya da önerilir (`w3_goster_ui.gd`).
  - Isınma ile ilk iki iş sakindir (`calm()`): saat, olay ve silah/alet seçme kartı yok. Üçüncüden sonra saat ya da üç can; yetişemeyen iş kaldığı yerden, yarım kat fazla süreyle sürer. Beşinci işten sonra kat çıldırır ve yol açılır.
  - **İlk dokunuş kuralı** (`_awake`): oyuncu yeni bir hamle yapana dek ne saat işler ne iş sayılır. Bu olmadan bir önceki işten kalan top ya da gösterinin artığı yeni işi 0 saniyede bitiriyordu. Müzede hamle farenin kıpırdamasıdır (`BY_AIM`).
  - **MESAİ** her fişin son işidir: 60 saniyede, o oturumda ölçülen kazanç hızının (`progress.pace`) 1,35 katı istenir. Hız bütün olaysız işlerin toplamından ölçülür, ilk keşif ve iş ödülü sayılmaz (`windfall`); tek işten ölçülünce patlamalı kazanan katta (güreş) hedef 3 kat şişiyordu. İlk yetişemeyişte hedef durur, sonra son denemede yapılana iner.
  - Veri katın kendi dosyasında: `SHOW` (verb, steps, pay, time, warm, goal) ve `JOBS`'un `how`, `did`, `sec`, `event` alanları; açıklaması w3_kat.gd'nin başında. `event`'li iş olayını kendi çağırır. Kat `asks("iş")` ile sıradaki işi sorar, `asked("iş")` ile malzemesini hazırlar (ameliyatta eş organ, asfaltta yarışın çizgisi). Katın kendi ipucu yazıları `guided()` iken susar.
  - İş yazısı en çok 27 harf, yoksa kâğıt fişe sığmaz (`_test_sheet`).
- **VARDİYA** (`PLAN`): fiş bitince gelen sonsuz kip. 15 kat ortak iskelette 4 biçimden birini oynar: `sure` (süre bitmeden yetiştir), `ekle` (iş yaptıkça süre uzar), `ip` (çubuk kendi düşer, işle yükselir), `can` (üç can). Tur bitince kasayı al ya da bir kural daha bindirip devam et. Göl, Parkur, Maden ve Kuzu hariç. Tezgâh gücü hedefi 1-2 kat büyütür.
- **Kat dersi** (`w3_kat_ders.gd` `LINES`, `w3_kat_ders_ui.gd`) yalnız göl, parkur, maden ve kuzuda kaldı: Buldok adım adım oynatır, söyleneni yapınca geçer; sonunda fişi ve tezgâhı tanıtır. [H] yeniden açar. Kılık yeri masaüstündeki dolaptır (`W3Surface.CLOSET_AT`).
- **Kartlar:** Ctrl+C/V, kapasite ve kart fiyatı kalktı. İş bitirdikçe hak gelir, üç karttan biri seçilir (`w3_secim_ui.gd`, `progress.offer/buy_card`).
- **Kuzu PAZARLIK** kartı şansla gelir, alınınca havuzdan çıkar.
- **Ölçüm:** `w3_kat_test.tscn -- <id> vardiya [sn] [tohum]` robotla zinciri oynar, her işin saniyesini ve takıldığı işi yazar (`W3_IZ=1` neden takıldığını). Robotta yol 40-160 saniyede açılır, fiş 1,5-6 dakikada biter; insan daha yavaştır. Dev Madeni robotu şans işlerinde 4-37 dk takılıyor, toplam dengeyi o oynatıyor.
- **Denetim:** `w3_check` `_test_zincir`, `_test_vardiya`; gerçek pencere ve gerçek tıklama `w3_shots.tscn -- <klasör> vardiya <id>`.
- **İlham:** [Nodebuster](https://store.steampowered.com/app/3107330) ve [Keep on Mining](https://store.steampowered.com/app/3769130/) (kısa tur, sonra geliştirme, sonraki tur gözle görülür güçlü), [Digseum](https://store.steampowered.com/app/3361470/Digseum) (elle yapılan iş, görünen ilerleme), WarioWare (tek fiil, anında anlama), [Gnorp Apologue](https://gamedeveloper.com/design/interview-the-gnorp-apologue) (her şey ekranda; en çok da anlaşılmayan mekaniği eleştirilmiş).

## Yeni düzen: 19 kat, 19 ayrı oyun (26.12.2026, 8-19. katlar 27-28.12.2026)

Kullanıcı "her katta parkur var, sıkıcı, katların derinliği yok" dedi; avlanma üstüne kurulu 8 oda silindi. Her kat artık kendi başına bir oyun.

| # | id | Kat | Oyun | Para | Kendi kuralı |
|---|---|---|---|---|---|
| 1 | gol | İNDİRME GÖLÜ | kancayı yutan balık sen olursun; daha büyüğüne yutul, yukarı çek, havada kat kat aç | TOHUM | tekrar |
| 2 | parkur | PARKUR SALONU | 4 klasörde 16 parkur; her biri tek mekanik öğretir, bir hareket verir | TIK | yercekimsiz |
| 3 | poligon | SLOP POLİGONU | arkadan görünüşlü nişancı, rehineci, mermi vurma | YALDIZ | kavga |
| 4 | maden | DEV MADENİ | uyuyan devin içinde matkapla yüz, kendi izini kapat, çevirdiğin parçayı kopar | DİŞ | bulasma |
| - | arena | Boss | ÜCRETSİZ_FULL_KURULUM.EXE | w3_boss, boss/w3_boss_* | MAKAS: Boss'un attığını sağ tıkla çizip kes, ona geri dönsün |
| 5 | kuzu | KUZULARIN İNTİKAMI | kesilen koyunlar geri döner; gece boyu hayatta kal, kart seç | YAMA | yuvarla |
| 6 | piyango | SİSTEM PİYANGOSU | çivili top tahtası, kova, slot, çivi seçme | HATA | miknatis |
| 7 | bufe | SLOP BÜFE | sipariş yığını diz, pişir, sun | ÇEREZ | buyume |
| 8 | etiket | ETİKET SÖKME | reklamı köşesinden soy, yapışkan yumak yap, eşyayı kurtar | LEKE | yok (duvarında dosya asılı değil, yuvası yedi kuralı da alır) |
| 9 | beyan | BEYAN ESASTIR | duvardaki deliğe uydur: fazla uzvu süpürüp kopar, eksiği tepsiden tak, kapıyı indir | PUL | yok (8 gibi) |
| 10 | asfalt | AKORDİYON ASFALT | basılı tut yolu katla, bırak, trafiği uçur | JANT | yok (8 gibi) |
| 11 | hece | HECE HACZİ | avı göster, basılı tut, kol değince bırak; heceler birleşip kelime olur | HECE | yok (8 gibi) |
| 12 | gulle | BULDOK GÜLLESİ | köpeği geri çek, bırak; uçarken basılı tut, tasma direğe dolansın | KEMİK | yok (8 gibi) |
| 13 | ust | ÜST ÜSTE | pencereyi sürükle, öbürüyle kesiştir; canlılar kesişimin rengini ve biçimini ister | PİKSEL | yok (8 gibi) |
| 14 | ameliyat | ÇİFT TIK AMELİYATI | hastanın organına çift tıkla, imlecin o olsun; içindeki parçaları kenardan dışarı at | HAP | yok (8 gibi) |
| 15 | korku | SEN BAK BEN KORKAYIM | yaratığı tut, görüntüsünü bir odaya bırak; kendini gören ters yöne kaçar | PİL | yok (8 gibi) |
| 16 | nakliyat | KIRIK DÖKÜK NAKLİYAT | organı kamyona tak, baktığı yöne göre iş görür; yüzü eksik eve sök ver | KOLİ | yok (8 gibi) |
| 17 | kale | BİZİM KALE KAÇTI | direği tut çek, file adamları yutsun; bırak, kale uçar, içindekiler şut olur | KUPA | yok (8 gibi) |
| 18 | gures | ALTI PARMAK SERBEST | birinin elini tut, boş eliyle ötekini yakala; zinciri savur, bırak, ringden uçur | KEMER | yok (8 gibi) |
| 19 | muze | MÜZE HIRSIZI | eserleri başına yığ, bekçi koşunca sol tıkı tutup HEYKEL ol, ışığı yanan kapıya kaçır | MUZ | yok (8 gibi) |

- **Kod:** scripts/w3/kat/. Taban `W3Kat` (w3_kat.gd; başındaki açıklama alt sınıfın bütün sabitlerini anlatır), liste ve okuma `W3Kats` (`fact`, `board`, `row`), girdi `W3Pad` (robot da onu doldurur). Kat bütün ekranı kaplar, üstteki 22 piksel W3HudUI'nindir. Yeni kat = build_world3.py `ROOMS` satırı + `w3_kat_<id>.gd` + W3Lines (`<id>`, `kapi_<id>`, `kat_<id>`).
- **Para yalnız `pay()` ile kazanılır:** kritik, üçüncü kazanç, yankı, karşı vuruş kartları orada işler. Darbe `ouch()`, sayaç `feat()`, fiş işi `job()`, buluntu `note()`, başarı `score()` (OBUR formu).
- **Satın alma:** hiçbir şey üstüne basınca alınmaz. Yaklaşınca W3HudUI kartı çıkar, [E] alır (`W3Game.use()`, kartı `prompt` belirler; `W3Shaft.offer()` basamak, kapı, kapak). Tezgâh penceresi w3_tezgah_ui.gd: katın içinde de [E] ile açılır.
- **GEÇİŞ FİŞİ (27.12.2026, kat hedefinin yerine):** her katın kendi olaylarından 7 kısa işi var (`JOBS`: id, text, need; `most` olan en iyi sayıyı tutar, toplamaz). Herhangi 5'i (`W3Progress.NEED`) yolu açar. Biten her iş bir bedava basamak + küçük para (`JOB_SHARE`, sonraki kapının %6'sı), yedisi bir yavru verir (yavru doluysa 5 kat para). Basamak para istemez, tek ödeme kapıdır (eski basamak parası kapıya eklendi).
  - Kat `job("ad", miktar)` der, W3Game `work()` sayar ve duyurur (`job`, `cleared`, `full_sheet`). Parkurun işleri W3Game'dedir (`finished_lap`, `found_gold`, `stomped`). `feat()` yalnız sayaçtır (`COUNT`), yol açmaz.
  - Ekran: üst şeritte 7 kutu + sırayla bir iş, makinenin ve merdivenin yanında kâğıt fiş (`_draw_sheet`), katalogda liste. Metin sınırlarını `_test_sheet` ölçer.
  - Olay seçimi `W3Kat.fresh()`: bu oturumda en az görülen olay gelir. Yol açılana kadar olay arası `rush()` 0,6'dır (poligon, kuzu, piyango, büfe).
- **COŞKU (27.12.2026, w3_cosku.gd):** kullanıcı "her oyunda birazcık kaos görüp alt oyuna geçsek, bu sardı, sıradaki nasılmış desinler" dedi. Beşinci iş bitince kat bir kez 32 sn çıldırır: dört saniyede bir yeni bela (`wild_beat`), kaybetmek yok, para x2. Bitince YOL AÇILDI damgası ve alt katın yaratığı zemini delip laf atar (`PEEK`, madenden sonra Boss kafası).
  - Kat başına: gölde hat bitmez, olaylar çift; poligonda her mermi patlar; madende dev uyanmaz, turbo bitmez; kuzuda silahlar iki kat hızlı; piyangoda top bitmez; büfede ne koyarsan koy, bir tabak bütün kuyruğu doyurur; parkurda koşuda gökten bit, koyun, kopya yağar (W3Cilgin, haritada değil).
  - **Ortak kaos, KATLAR KARIŞTI (w3_kaos.gd, `W3Kaos`):** ilk hali yalnız katın kendi olaylarını üst üste bindiriyordu; kullanıcı Dev Madeni'nde coşkuyu oynadı ama FARK ETMEDİ (kaydında `wild: ["maden"]` vardı). Ders: coşku normal oyunda görülmeyen bir şey göstermeli.
    - Açılış 2,1 sn: oyun donar, ekran çatlar, kat adı bağırır. Sonra başka katların yaratıkları ekranı basar (`KIN`, `WAVES`, kat başına `KATS`), 4. ve 7. dalgada 9 canlı bir dev gelir.
    - Fare ve katın kendi karakteri (`W3Kat.hands()`, parkurda Disket) değdiğini patlatır. Patlattıkça ya da zamanla KAOS basamağı: 1 ekran çividen çıkıp sallanır (kat katmanı döner, fare hesabı bozulmaz), 2 kat hızlanır (`pace()`, parkurda yalnız yaratıklar), 3 renk kayar, 4 gelenler devleşir. "shake" ve "flash" ayarları kapalıysa sallanma ve renk olmaz.
    - Yaratık başına para, coşku başlarkenki gelirin 0,04 saniyesidir (`SHARE`); 0,2 iken Boss kapağı 2-3 dk erken açılıyordu. Coşku sürerken öbür damgalar (FİŞ BİTTİ) bekler.
  - `wild_ready()` false iken saat durur (göl iskelesi, maden yüzeyi, kart seçimi). 4 dalgadan az görüp çıkan baştan görür. `progress.wild` kaydedilir; eski kayıtta geçilmiş katlar da bir kez coşar. Yol coşkuyu BEKLEMEZ, basamak beşinci işte hazırdır.
  - Görmek için: F2 ÇILDIRT ya da SONU; araçta `w3_kat_test -- <id> resim <klasör> 12 cosku +6 cosku-son +3`, parkur `w3_shots -- <klasör> cosku`; hız `w3_kat_test -- <id> hiz cosku`; test `_test_cosku`, `_test_kaos`.
- **F2 HIZLI DENEME (w3_dene_ui.gd):** kullanıcı isteği: her yeni şey kapı ve Boss derdi olmadan tek tuşla denenebilsin. Kat başına OYNA, ÇILDIRT, SONU (son 5 sn ve alttan uzanan yaratık), Boss'un üç formu, katın tek tek olayları, parkurun 16 parkuru, geliştirme YOK / YARI / DOLU. İlk basışta kaydın kopyası alınır ve `on_disk` kapanır; KAYDIMA DÖN ya da oyundan çıkmak eski kaydı aynen bırakır.
  - Vardiyalı katta OYNA iş zincirini gösteriden başlatır; `NEWS` satırındaki `is:<iş>` zincire o işten girer. Geliştirme düğmesi OTO iken zincir geliştirmesiz, olaylar ve Boss yarı dolu başlar.
  - **Yeni bir şey ekleyince `NEWS`'in başına satır yaz** (üstteki SON EKLENEN kutusu ve GÖSTER düğmesi). Yeni olay `EVENTS`'e girince panelde kendiliğinden çıkar (en çok 16). Test `_test_dene`, gerçek tıklama `w3_shots -- <klasör> dene`.
  - Fişten önceki kayıt `_restore_jobs()` ile çevrilir: geçilmiş katın ilk 5 işi bitmiş, dizilmiş basamak kadar iş yapılmış sayılır.
- **UCUBE geliştirme:** `kind: "u"`, bedeli `bad`, sayaç dolmadan görünmüyorsa `need`. Her katta 6 tane.
- **KOMBO:** `COMBOS` satırındaki iki geliştirme alınınca açılır; `b` başka kattan olabilir ("kuzu:guc"). **BAKİ KOMBO:** `BAKI[form].need` alınmış ve o form giyilmişse. Yeni açılanı `fresh_combos()` bildirir, ekranda damga ve Buldok'un sözü çıkar.
- **FARKLI KAYDET:** 7 kural, 126 karışım (kuralı olmayan 8-19. katlarda yedişer tane); her katın `RULES` tablosu kuralın orada ne yaptığını yazar, kod `rule("...")` ile sorar. İkinci odaya ilk girişte Buldok odadaki dosyayı, boş yuvayı ve RAM'i göstererek anlatır (`kopya_ders`, 9 satır, w3_ders_ui.gd `_outside`), SİNEMA'dan yeniden izlenir.
- **KUZU TARİFLERİ (27.12.2026, w3_kuzu_huy.gd):** W2'nin element, evrim, kaynaşma, KATALOG zincirinin Vampire Survivors tarzı kata uyarlanmış hali. Tarifin tek yeri bu dosyadır (`OF_ARM`, `REACTS`, `MIXES`, `LASTS`, `RECIPES`).
  - Zincir: silah Sv.2'de huyunu uyandırır (ATEŞ, BUZ, CEREYAN, VİRÜS; her huydan iki silah) -> vurduğu koyun huyu taşır, ölünce yanındakilere geçirir -> başka huy değerse TEPKİME (6) -> Sv.3 iki ayrı huylu silah KAYNAŞIR (6), bir yuva boşalır -> iki kaynaşmış silah SON KAYNAŞMA (3; ortak huya bakar, ortak yoksa KIYAMET YUMAĞI). Aynı huydan iki silah ÇİFT (4). Evrimli silah kaynaşınca bir seviye yukarıda doğar: önce evrim mi, hemen kaynaşma mı kararı oyuncunundur.
  - Kartta: huy işareti, tek satır ipucu (`_hint`: UYANIR, ile KAYNAŞIR, EVRİM: x VAR/LAZIM, EVRİMİ İÇİN), altta en yakın üç tarif (`draw_plans`), [F] ile gecede iki yenileme (`ROLLS`). Bulunmamış kaynaşmanın adı kartta ??? durur. Bulunan her şey DEX'e yazılır, ilk buluş öder; ayrı kayıt alanı yok. KATALOG'da TARİFLER sekmesi, `RECIPES` sabiti olan her katı kendiliğinden gösterir; aynı satırlar BULUNANLAR'da tekrar etmez.
  - Sürünün onda biri huylu gelir (`born`), tek silahla da tepkime görülür. Zincir `_budget` (karede 5 tepkime) ve `_depth` ile sınırlıdır.
  - Ölçüm: `w3_kat_test -- kuzu eller <gece>` (iki Sv.3 silah < kaynaşma < son; 8. gecede 150-235 / 200-265 / 250-310 koyun), `W3_IZ=1 ... kuzu sim 420` gece gece silahları yazar: robot ilk kaynaşmayı 45-60. saniyede, son kaynaşmayı 3-4. gecede yapar. Görüntü `w3_shots -- <klasör> huy`, test `_test_huy`. F2: `tarif:<id>`, katın `DEMOS` sabiti ve `demo()` işlevi.
  - İlham: Vampire Survivors (silah + güç = evrim, iki silah birleşir), Ball x Pit (iki silah tek yuvaya iner, yuva açılır), Soulstone Survivors (durum etkileri birbirini tetikler).
- **PİYANGO TARİFLERİ (27.12.2026, w3_piyango_el.gd):** kullanıcı kuzu sistemini görünce "aynen böyle ilham almaya devam" dedi; ikinci kat. Kuzu kalıbı kopyalanmadı, kumarhaneye uygun biçim bulundu. Tarifin tek yeri bu dosyadır (`OF_PIN`, `HANDS`, `EVOLVES`, `MIXES`, `LASTS`, `RECIPES`).
  - Zincir: 12 çivi 4 iskambil takımına bölünür (KARO para, KUPA canlı, SİNEK hareket, MAÇA kaza) -> çarpan top o takımın kâğıdını alır -> beşinci kâğıtta havada ya da cebe düşünce EL açılır (PER, DÖPER, ÜÇ KÂĞIT, DÖRT TAKIM, FUL, KARE, FLOŞ; her elin kendi numarası var) -> aynı takım yan yana (`BOND` 44 piksel) BAĞ kurar, bir çarpış iki kâğıt -> aynı çivi üst üste, Sv.3 + geliştirme Sv.2 EVRİM (12) -> Sv.2 çivinin üstüne başka takım KAYNAŞIR (6) -> iki ayrı kaynaşmış çivi SON ÇİVİ (JOKER, MAKİNENİN KALBİ, KARA DELİK; ortak takıma bakar) ve yanında üç bedava çivi.
  - Karar tahtadadır: yan yana koyup floş mu, dağıtıp dört takım mı, kaynaştırıp az ama güçlü çivi mi. Çakarken yeşil halka büyür, mor kaynaşır. Seçenek başına bir [F] yenileme. Seçim artık en geç dört turda bir gelir. Başlangıçta ÇOĞALTAN Sv.2'dir ki ilk seçimde kaynaşma görülsün.
  - El açınca doğan toplar `mute`dir (kâğıt toplamaz); yoksa floş floşu doğurur. ÇİVİLİ MAKARA kombosu 16 özel çividen sonra çivi değil seviye verir (`FREE_PINS`), yoksa tahta 70 özel çiviyle doluyordu.
  - Tahta artık kayda yazılır (`W3Progress.tahta`, 76 satır, bozuksa yenisi kurulur).
  - Resimler: `python -X utf8 tools/build_piyango.py [önizleme.png]` -> piyango_kagit (15 kare), piyango_civi (21 kare), sonra --import.
  - Ölçüm: `w3_kat_test -- piyango eller` (40 sn kazanç: başlangıç 295, kaynaşma 1000-2600, el tahtası 2500, son 6800-9300, 12 evrim birden 12400). Görüntü `w3_shots -- <klasör> civi`, test `_test_civi`.
  - İlham: Balatro (poker eli), Ballionaire (üç tetikten birini seç, yeri önemli), Ball x Pit (kaynaşma), Peglin.
- **POLİGON TARİFLERİ, NUMARA VE KOLİ BANDI (27.12.2026, w3_poligon_dolap.gd):** dördüncü kat. Tarifin ve silah sayılarının tek yeri bu dosyadır (`GUNS`, `MIXES`, `LASTS`, `TRICKS`, `SPECIALS`, `RECIPES`). Nişan, dalga ve olaylar değişmedi.
  - Zincir: slop'u NASIL vurduğun NUMARADIR (12; kafadan, havada, takladan, siperden...) -> numara ŞARJÖRE kendi CİNSİNDEN (KESKİN, SEKEN, ŞİPŞAK, PATLAK) mermi koyar -> iki mermi dolunca sıradaki tık ÖZEL ATIŞ (6 karışık + 4 ÇİFT; eldeki silahın cinsi şarjördeyse BÜYÜK) -> silah vurdukça büyür, Sv.3 + geliştirme Sv.2 EVRİM (8) -> Sv.2 iki ayrı cins silah KOLİ BANDIYLA bantlanır (6, bir kılıf boşalır) -> Sv.2 iki bantlı silah SON SİLAH (3, ortak cins belirler).
  - Üç kılıf: [F] sıradaki silah, 1-3 seçer. SİLAH DOLABI artık silah vermez: bütün silahları güçlendirir (`POWER`) ve bir balon indirir. Balon ayrıca ilk 8 slop'ta ve patronda gelir (`BOX_GAP` 38 sn). Balonlar açıkken salon durur (`busy()`), basılı tetik seçmez.
  - Özel atışın devirdikleri numara sayılmaz (`mute`), aynı numara üst üste sayılmaz; yoksa şarjör kendini doldurur. `_damage()` tek merminin vuruşu, `_might()` silahtan bağımsız güçtür (bomba, varil, özel atış).
  - `W3Kat.paused()` true iken üst köşedeki YENİ bildirimleri bekler (balonun üstünü kapatıyordu).
  - Kayıt `silahlik`; bozuksa zımbayla başlar. Resimler `tools/build_poligon.py`. Test `w3_check test kilif`; ölçüm `w3_kat_test poligon eller` (her silah tek başına, W3_OZELSIZ=1 özel atışsız); görüntü `w3_shots <klasör> kilif`. Robotla özel atış 5-6 saniyede bir, ilk bant 40-80 sn, son silah 3-4 dk.
- **BÜFE TARİFLERİ, MUTFAK HATTI (27.12.2026, w3_bufe_hat.gd):** üçüncü kat. Tarifin tek yeri bu dosyadır (`TOOLS`, `FLAVORS`, `TWINS`, `DISHES`, `MIXES`, `LASTS`, `RECIPES`). Yemeği dizme oynanışı değişmedi, tabağın yolu değişti.
  - Zincir: tezgâhta 5 yer -> tabak müşteriye giderken aletlerin üstünden SOLDAN SAĞA geçer -> her alet bir TAT ekler (ACI, TATLI, EKŞİ, TUZLU) ve kendi işini yapar -> yan yana iki ayrı tat LEZZET (6, yiyene bir şey olur), aynı tat ÇİFT (4), tabağın bütünü TABAK (3) -> alet çalıştıkça büyür, Sv.3 + geliştirme EVRİM (8) -> Sv.2 aletin üstüne başka tat KAYNAŞIR (6, iki tat tek yer) -> iki ayrı kaynaşmış SON ALET (3, ortak tat belirler).
  - Karar SIRADIR: iki alete tıklayınca yer değişir, kaynaşmış alete iki kere tıklayınca içi ters döner. Yangın Tüpü sonrakini, Blender öncekini çoğaltır; Kavanoz ve Şarjlı Tuzluk sona yakışır.
  - KARGO servisle gelir, [F] açar; üç kart, bir yenileme, sağ tık iade. İlki kendisi açılır, ötekiler 9 saniye bekler ve elde tabak varken araya girmez. Seçerken mutfak durur, uçuşan yazılar (`k.fx`) gizlenir. Kartlar solda durur, sağ üst köşe bildirimlerindir.
  - Tabağı yolda olan müşterinin durumu "yolda"dır: sabrı akmaz, `_waiting` onu saymaz. Müşterinin sevdiği tat (`love`) balonun köşesindedir.
  - "5 ayrı yemek pişir" işi (robotta hep 2/5 kalıyordu) yerine "5 ayrı lezzet bul" geldi. Hat `W3Progress.mutfak`e yazılır, bozuksa yenisi kurulur.
  - Resimler: `python -X utf8 tools/build_bufe.py [önizleme.png]` -> bufe_tat (17 kare), bufe_alet (25 kare), sonra --import.
  - Ölçüm: `w3_kat_test -- bufe eller` (40 sn kazanç: aletsiz 270, başlangıç 430, evrim 730-1070, kaynaşma 930-1700, son 850-1380, altı lezzetli hat 4170). `PRICE` 0.36'dan 0.19'a indi, çünkü hat tabağı büyütüyor. Görüntü `w3_shots -- <klasör> hat` (`W3_YALNIZ=sef,dolap` hat seçer), test `_test_hat`.
  - İlham: PlateUp! (tezgâha dizilen aletler), Balatro (jokerlerin soldan sağa sırası), Omelet You Cook (yan yana gelen malzeme).
- **SÜRÜMLER DENENDİ, KALDIRILDI (27.12.2026):** her katta üç geliştirmeyi A/B diye ikiye ayırıyordu. Kullanıcı: "yetersiz ve random şeyler". Bir daha önerme; derinlik birbirine bağlı tek sistem olmalı.
- **ETİKET SÖKME (27.12.2026, w3_kat_etiket.gd, w3_etiket_rulo.gd, w3_etiket_cizim.gd):** 8. kat, oda görünüşü "tuval" + `w3_paper.gd` `ADS` (duvardaki reklamlar).
  - El: köşeden tut, yavaş çek (hızlı çeken yırtar) -> kopan etiketin arkası yapışkan, öbürlerine sürülünce yumak olur, her etiket yapışkanı azaltır -> büyük etiket yalnız büyük yumağa kalkar (`NEED` 0, 3, 7, 16) -> bırakınca rafa uçar, para olur. Eşya tertemiz olunca tanınır, yenisi gelir.
  - Zincir: 4 yapışkan -> art arda iki renk 6 TEPKİME -> yumağın çoğunluğu rafta RULO doğurur, büyütür -> Sv.3 + geliştirme EVRİM -> [F] Sv.2 iki rulo KAYNAŞMA (raf boşalır) -> iki kaynaşmış rulo SON. Sağ tık ya da rakam dolu ruloyu salar. Raf `W3Progress.rulo`da, bozuksa ayıklanır.
  - Kapı: `W3Progress.door_guard()` sıradaki kapıyı tutan derin Boss'u söyler; BAŞYAPIT yenilmeden 8. kapı satılmaz, merdiven bunu yazar. Kapıyı eskiden açmış kayıt etkilenmez.
  - Resim `python -X utf8 tools/build_etiket.py`. Test `w3_check test etiket`. Ölçüm: `W3_KAT=etiket w3_check denge <tohum>` yalnız o kattan başlar (1 dakikadan kısa); görüntüde `tarif:son` hazır eli kurar. Kare 0,1-0,16 ms.
  - İlham: Cozy Game Restoration (etiket soyup eşya kurtarma), PowerWash Simulator (biten parçanın sesi, son kalanın parlaması), Katamari Damacy (büyüdükçe daha büyüğünü alma).
- **BEYAN ESASTIR (27.12.2026, Codex; w3_kat_beyan.gd, w3_beyan_kase.gd, w3_beyan_cizim.gd):** 9. kat. **Ana hareketi 29.12.2026'da değişti:** kaşeye basıp beklemek yerine duvar yolcunun üstüne gelir, yolcu deliğe uymalı. Fazla kol, göz, ayak basılı tutup süpürülerek kopar, eksik parça tepsiden tıklanır, Boşluk kapıyı indirir; uymayan SIĞMADI olur, seri biter, seri uzadıkça duvar hızlanır. Kaşe tarifleri, olaylar, emsal ve COŞKU aynı kaldı: docs/gorevler/beyan_esastir_rapor.md (oradaki "İlk deneme" ve tuş tablosu eskidir).
  - Kaşe takımı `W3Progress.kase`de; her onayda ve emsal inince `_keep()` yazar, `begin()` okur, bozuksa baştan kurulur. Kazanç çarpanı `PAY` 0,12: tek başına ölçünce komşularının on katını kazanıyor görünür, ama 0,03 denenince tam oyunda kat 2,5 dakikadan 7 dakikaya çıktı. Son söz `denge`nindir. Süren olay `_event`dedir, F2 denetimi oraya bakar.
  - Oda ve para `python -X utf8 tools/build_gumruk.py` (oda_gumruk_*, pul), kat resimleri `tools/build_beyan.py`. Test `w3_check test beyan`.
  - `build_world3.py` `AREAS` oda resmi adını ROOMS'un 13. sütunundan okur; sütun eklenirse orayı da düzelt (kaymıştı, soldaki odaların deliği kesitte açılmıyordu).
- **KATALOG [I]:** w3_katalog_ui.gd. KATLAR, TARİFLER (poligon, kuzu, piyango ya da büfe açılınca), UCUBELER, KOMBOLAR, BAKİ KOMBO (yalnız tanışınca), KURALLAR, KARIŞIMLAR, BULUNANLAR, HAREKETLER. Bulunmayan "???" görünür, ipucu verir.
- **Parkur sırası (27.12.2026)** Kullanıcı "içerik az, son bölümdeki mekanikleri yavaş yavaş öğret" dedi; araya 8 parkur girdi.
  - `W3Tracks.LIST` sırası KAYIT sırasıdır: değişmez, yeni parkur sona eklenir. Oynama sırası `W3Tracks.ORDER`, haritadaki dört klasör `SECTIONS`, kartta yazan ders `TEACH`. Bir parkurun `need`'i sırada öncekinin `gift`'idir; kapı `W3Progress.track_open(at)`.
  - Sınıflar: W3Track <- W3TrackKat4 (ray, .dll) <- W3TrackEk (yeni parçalar) <- W3TrackKat3 (müze, `look: "muze"`). Oyuncu W3PlayerEk. Parçaların yazımı w3_track_ek.gd'nin başında, parkurlar w3_tracks_ek.gd'de, uzaktaki resimler w3_track_far.gd'de (`look`).
  - Kovalayan (`kovala`): yalnız kendi `kayıt` sayısında uyanır. Bu sayı yanlışsa başka bölümden geçerken erken uyanır, Disket'in önüne geçer. Boyalı yerin hepsi yakalar. `LEASH` onu ekranın kenarında tutar.
  - CEP: `cep_*` ödülleri tura eldeki .dll'lerden sonra silinen bir kart ekler (`pocket`, haritada [F] ya da tıkla). Düşünce geri gelir. Eski parkurlarda da işler.
- **Parkur** Ucubelerin olayları w3_cilgin.gd (W3Cilgin). Kopya geliri `COPY_SHARE` 0.06, `LAP_SHARE` 0.47, altın kestirme `GOLD_GAIN` 0.05 (16 tane var, eskiden 8 x 0.10). İlk ikisi büyürse kat para basar. Hızlı düşüşte karakter tek karede çukurun dibini aşabilir. `W3Game.tick` o karede pist değiştirmeden önce mevcut pistin `touch()` denetimini çalıştırır. 24 kare/sn denemesi `w3_shots` içindeki `saatci` seçeneğinde.
- **İndirme Gölü** (27.12.2026'da baştan yazıldı). Kullanıcı eskisine "düz Stardew mantığı, çok basit, olay az" dedi. Bar, ünlem ve olta fırlatma geri GELMEZ. Eski kod git'te: `a422b14`. Ana mekanik YUTUL:
  - Akış `_mode`: IDLE (iskele) -> CAST -> DIVE (fare yön verir) -> GULP (yutuldun, artık o balıksın) -> REEL (sol tık, roket gibi yukarı) -> SKY (düşen balığa tıkla, içindeki çıksın). Ayrı kipler: STUCK (%99'da takıldı), BELLY (devin midesi), DRAIN (gölün tıpası).
  - Yutma kuralı `_can_swallow`: senden bir ya da iki boy büyük olan, ağzından girersen. Aynı boy yalnız geğirince (`_lured`), kopyaysa ya da kızgınsa. Küçüğü sen yersin; 5 lokma = GURK, büyükler kokuya gelir. En çok 14 kat.
  - 24 balığın her birinde `way` (sen o balıkken sürüş, 8 tür) ve `huy` (seni yutma huyu, 6 tür) var. Yeni balık = `DEX` satırı + `tools/build_fish3.py` çizimi.
  - Tek kaynak HAT: kat arttıkça hızlı biter, yutulmak ve yemek uzatır. Biterse dış yarısı kaçar. Son denge değerleri `LINE_TIME` 10, `PRICE` 0.21, `GOAL` 125. Zincir uzarsa para patlar: önce `_step_dive` içindeki akışa bak.
  - Ödeme gökte: prim `_chain` (kat başına +%15), suya yakın tıklama x1.4, son anda x2. Suya düşen yarı fiyat.
  - Olaylar `EVENTS` (12 tane, 7-11 sn'de bir). Tehlikeler: mayın, karantina robotu, korsan, rakip kanca, gökte martı. Dipteki TIPA çekilince göl boşalır, yeni göl %35 pahalıdır (`gol:tipa` sayısı kaçıncı göl olduğudur).
  - Dosyalar: `w3_gol_cizim.gd` (görünüş, durum, soru fonksiyonları) -> `w3_kat_gol.gd` (kurallar, robot). Grafik `tools/build_fish3.py`, 20 ses `tools/build_sfx_gol.py`.
  - Ders oynatarak öğretir (`_lesson`, bitince `seen` içinde "gol_ders"); derste hat bitmez.
  - Denetim: `w3_check` `_test_lake`. Tek olayın resmi: `W3_GORDU=gol_ders ... gol resim <klasör> 6 kip2 olay:gece +1.5`. `kur:_plug=true` katın bir değişkenini değiştirir.
- **Dev Madeni** (27.12.2026'da Diş Madeni'nin yerine yazıldı). Kullanıcı üç madeni üst üste reddetti (Zip Madeni, Diş Madeni ve ondan öncesi): ızgarada kaz, taşı, eve dön onu sıkıyor. Yeni madene ızgara, yürüme, can, çanta ya da eve dönme EKLEME. Ana mekanik KES:
  - Matkap hep gider, fareye (ya da WASD'ye) doğru döner (`_step_drill`). Arkasında iz bırakır, izin ardı kapanır. İZİNE DEĞİNCE (`_closing`, en eski nokta) çokgen parça olarak sökülür (`_cut_out` -> `_tear`), içindeki her şey ödenir. Bütün kesimler (kola, makas, ikiz, kurt, hayalet) `_cut_out`'tan geçer; fiyat payı `_share_of`.
  - Bir halkada n şey: x(1 + 0,08(n-1)). Arka arkaya kesim SERİ. Yolda çarpılan diş küçük pay verir (`_snack`). Boş halka seri saymaz.
  - Yutulmuş 14 dev eşya (`SWALLOW`) dokuz noktasından işaretlenir, tek halkada çıkarsa x2. Dipteki TAŞ KALP üç halkada sökülür, yeni devin eti başka renk ve daha serttir (`maden:dip` sayısı kaçıncı dev olduğudur).
  - Tek kaynak UYKU: süre odur, darbe de ondan yer. Son 8 sn her şey x2, bitince HAPŞU: yoldaki dişleri de toplayarak yüzeye uçar. Para her kesimde anında ödenir, içi her dalışta yenilenir (`_new_giant`). Varılan katman `seen` içine `maden_kat_<dev>_<n>` yazılır, dalış oradan başlayabilir.
  - Olaylar `EVENTS` (8 tane, 9-13 sn'de bir), yaratıklar mikrop (izi kemirir), antikor (kovalar), sinir topu, tenya, kral antikor.
  - Zemin 4 piksellik iki maske: `_base` kalıcı, `_mass` görünen (iz açıkken boş). Görünüş `w3_maden.gdshader`; sökülen parça aynı gölgelendiriciyle ayrı bir düğümdür. `quiet` iken sahne kurulmaz.
  - Dosyalar: `w3_maden_zemin.gd` (maskeler, içerik) -> `w3_maden_cizim.gd` (görünüş ve ekranda duran durum) -> `w3_kat_maden.gd` (kurallar, robot).
  - KOPAN KENAR (`bulasma`) bu odanın kendi kuralıdır, hep açıktır: halkaya değen dişler de gelir.
  - Ders oynatarak öğretir (`_lesson`, bitince `seen` içinde "maden_ders3"); derste süre akmaz, yaratık kıpırdamaz.
  - Grafik `tools/build_mine3.py`, 13 ses `tools/build_sfx_maden.py`. Yedekler: docs/bekleyen_w3/dis_madeni/ ve zip_madeni/.
  - Denetim: `w3_check` `_test_mine`. Resim: `W3_GORDU=maden_ders3 ... maden resim <klasör> 5 kip3 +0.5 dolu`. Hız: `maden hiz`. Kuralları karşılaştırırken birkaç `W3_TOHUM` dene, tek tohum yanıltır.
- **Buldok oyun sürerken konuşmaz** (kullanıcı şikâyeti): kat, parkur ve Boss içinde `W3GuideUI.in_play()` doğrudur; `W3Lines.TIPS`'teki kısa ipucu ince şeritte çıkar, boş olan atlanır, geri kalanın en çok üç dört satırı odaya dönünce söylenir. Yeni oyun içi konuşma = `TIPS` satırı.
- **Müze parkuru:** tablo rayı ve el, W ya da Boşluk basılıyken tutar (w3_track_kat3.gd `stroke`); yanına gelince "[W] BASILI TUT" yazar. Yalnız "yukarıyı tut" yazdığı için kullanıcı bozuk sanmıştı.
- **İlk Boss, MAKAS** (27.12.2026; pencereyi durmadan kesen DİLİMLE denemesi kullanıcıya "hep aynı şey" geldi, kalktı). Bıçak (sol tık) Boss'a vurunca makas doldurur, uçan saldırıya işlemez. Makas (sağ tık basılı, zaman 0.06) çizilen çizginin değdiği her şeyi ikiye böler, yarımlar Boss'a döner (`slice`, `halve`, `_returned`). Aynı çizgideki her fazladan şey hepsini %25 güçlendirir (`bonus`, en çok 2 kat).
  - KOMBO: kesilen her şey +1. Makasın dolma hızı `1 + .22 x kombo`, en çok 4 kat. 6 sn boş kalınca biter, darbe yiyince yarıya iner. 10 şey kesen bir can alır (`PATCH_EVERY`).
  - Üç form, canın payı `SHARES` (.22/.25/.53). 1 KURULUM SİHİRBAZI: kibirli, bütün pencere. 2 YAMALI SÜRÜM: oyuncunun kestiği biçimde, bantlı, kekeler; kesilen üç parça bacaklanıp kovalar. 3 YANIT VERMİYOR: yalnız kablolu ekran kafa, yerinde duramaz, bağırır, ekranı yırtar.
  - Pencere yalnız form arasında kesilir (`Move.CUT`, 3 sonra 4 bedava kesik, 9 sn). `split`/`tear` tam çizgiden böler; az kesilirse `_carve` tamamlar. Yenilen, vardığı formun bir gerisinden başlar (`arena.reached`, kayda yazılmaz).
  - Saldırılar `W3BossSaldiri.ATTACKS` + `_cast`, form torbaları `W3Boss.POOLS`, araya karışan eskiler `EXTRAS`. Her saldırı üç basamaklıdır, her gelişinde zorlaşır. `fury()` (0-3) hızı ve üst üste binmeyi artırır. Altı hamlede bir takılır (2 kat hasar). Son formda atılırken üstünden çizmek KARŞI KESİK'tir (18 vuruş, sersemletir).
  - Haksızlık kuralları: mavi ekranda boş sütun hep bir yandakidir, uzun maddeler aynı yandan ve eşit hızla gelir, sel 1.7 sn önceden belli olur.
  - Sözler `w3_boss_soz.gd` (`mangle` harfleri karıştırır). Ekran yırtılması `W3BossCizim.TEAR`, parlaklık değiştirmez ve "flash" ayarı kapalıyken çıkmaz.
  - Ders üç adımdır, `seen` içinde `boss_makas` olunca bir daha açılmaz. Dosyalar: `w3_boss.gd` kurallar ve formlar; `boss/` içinde `w3_boss_govde` (geometri), `w3_boss_saldiri`, `w3_boss_soz`, `w3_boss_cizim`, `w3_boss_cizim_saldiri`. Resimler `tools/build_boss3.py`, sesler `tools/build_sfx_boss3.py`.
  - Zamanı `W3Game._process` yavaşlatır (`boss.tempo`); 0 dönerse `tick` atlanır, çünkü gelir hesabı delta'ya böler. Kurallar `_<kural>_boss`, `_<kural>_boss_hurt`, `_<kural>_sliced` ile karışır.
- **İkinci Boss, BAŞYAPIT_SON(3)** (27.12.2026): tam ekran. Büfe'nin fişi yolu açınca odada tuval belirir (`W3Room.DEEP_AT`), [E] açar. İlham: Okami ve Magic Cat Academy (çizerek dövüş).
  - Sol tıkla çiz: çizgi MIZRAK, daire BALON (kendi etrafına çizilirse kalkan), üçgen KULE, zikzak YILDIRIM, sarmal GİRDAP. İki çizim üst üste gelince 6 karışımdan biri olur (`MIXES`). Şekli `W3Cizgi.read` tanır, titreyen eli önce yumuşatır.
  - Art arda aynı şekil EZBER olur ve zayıflar, unutulan şekil TAZE x1,5. Ressam çizdiklerini albümüne alıp SON(3) imzasıyla geri atar; kopyanın üstü çizilince oyuncuya döner.
  - Formlar: KÜRATÖR (kibirli), KISKANÇ (boya akar, silgi, sahteler), GERÇEK_SON(3) (oyuncuyu taklit eder, tuvali çevirir, çizilenleri geri yollar). Torbalar `POOLS`, eskiler `EXTRAS`, her saldırı üç basamaklı. Yenilen aynı formdan sürdürür (`deep_page`).
  - Canı bitince oyuncu imzasını atar; `progress.imza` kayda yazılır ve odadaki tuvalde görünür. Ödül: gelir x1,5 (`W3Progress.DEEP`).
  - Dosyalar: `w3_kat_basyapit.gd` kurallar, `w3_basyapit_cizim.gd` görünüş, `w3_basyapit_soz.gd` sözler, `w3_cizgi.gd` çizgi araçları. Resim aynalanınca göğüsteki yazı `PLATES` ile düz basılır; sprite değişirse o yerler de değişir.
  - **Yeni Boss eklemek:** `W3Progress.DEEP`'e satır, `kat/w3_kat_<id>.gd` (`extends W3KatBoss`), `w3_lines.gd`'ye `cikti_`, `kat_`, `yendi_` satırları. Oda, F2 paneli, müzik ve kayıt listeden okur; `w3_surface.gd` `_draw_deep` içinde her Boss'un kendi resmi vardır (duzelt, acik: `draw_desk`). Çizim dosyası `w3_basyapit_cizim.gd`'den türeyebilir: kalp, konuşma, zarar çerçevesi oradan gelir.
- **Üçüncü Boss, OTOMATİK DÜZELTME** (27.12.2026): Hece Haczi'nin fişi yolu açınca odada kürsü belirir. İlham: Lewis Carroll'ın Doublets bulmacası (her adımda bir harf), Cryptmaster (harflerle dövüş).
  - Boss kelime atar, kelime neyse öyle saldırır (`bad`: at, kovala, dus, dalga, kur, tuzak, don). Kelimeye tıkla: cepteki 4 harften uyanı oturur, yeni kelime senin olur ve işini yapar (`good`, 10 çeşit). Düşen harf cebe girer. Sağ tık ya da 1-4 harf seçer. Üstüne gelince zaman yavaşlar (odak 2,6 sn).
  - Gitmeden (1 sn) bir harf daha değişirse ZİNCİR (+%50, en çok x5). 6 sn içinde iki uygun kelime DEYİM olur (`PAIRS`, 10 tane). Yeni kelime x1,3, son dörtte olan x0,55. Bulunan kelimeler `progress.sozcuk`'a yazılır; 14, 28 ve 41 kelimede bu Boss'ta birer kalp.
  - Formlar: KİBAR HOCA, KOCA EDİTÖR (kelimeni kırmızı kalemle geri çevirir; dördüncü uzanışta kalemi kırılır, sersemler), SÖZLÜK ÇÖKTÜ (harf kusar, yarım kelime, Disket'i MİSKET yapar). Geçişte yakasındaki HOCA yazısının H'si KOCA olur, sonra dört harf sökülür. 14 saldırı, üçer basamak.
  - `_feed` bozulan kelimenin yerine 0,45 sn'de yenisini getirir; `_pick` cepteki harflerden birine uyan kelime seçer, 7 sn'de bir altın harf düşer. Oyuncu Boss'u fakirleştiremez, elinde uyan harf kalmaz diye de takılmaz.
  - Son: SİSTEM DİSKETİ SİLER cümlesinde iki kelimeye tıklanır, DİSKET SİSTEMİ SİLER olur. Ödül: gelir x1,5, cümle odada çerçevede.
  - Dosyalar: `w3_kat_duzelt.gd` kurallar, `w3_duzelt_sozluk.gd` 41 kelime (sırası resim sırasıdır), `w3_duzelt_soz.gd`, `w3_duzelt_cizim.gd`; resimler `tools/build_duzelt.py`. Kelime eklerken: tek harfle başka bir kelimeye varmalı (test bakar).
  - Ölçüm (robot, 4 tohum): 172-197 sn, 5-11 darbe (kalp 6, yenilen formdan sürer). BAŞYAPIT 100-106 sn, 2-4 darbe. Deneme: `w3_deep_test duzelt kural | bot | canli | resim`.
  - Kendi müziği ve sesi yok, eldeki Boss parçaları çalar.
- **Dördüncü Boss, HEP AÇIK** (28.12.2026): 15. katın fişi yolu açınca odada açık kalmış ekran belirir. İlham: Windowkill (pencerelerle dövüş), OverLay (arayüzün kendisi düşman).
  - Her saldırı bir penceredir. Sol tık küçültür (`_store`), görev çubuğunda 5 sn'de %300 olur, sağ tık (ya da 1-2, ya da çubuktan sürükleme) farenin yerinde açar (`_launch`), bu kez oyuncunundur. Vuruş `force(grow)`: %300'de x3,2.
  - Küçültmek yok etmez: iki yer var, üçüncüsü en eskiyi küçüldüğü yerde büyümüş ve kızgın açar; %300'den sonra 6 sn bekleyen de kendi taşar (`_burst_out`).
  - 2,4 sn içinde açılan iki pencerenin aileleri (AĞIR, ELEKTRİK, RÜZGÂR, SES) BİRLEŞİK İŞLEM olur (`w3_acik_islem.gd` `PAIRS`, 10 tane, 6 çeşit etki). Aynısı art arda yarım vurur. Bulunanlar `progress.islem`'e yazılır; 4 ve 10'da bu Boss'ta birer kalp.
  - Formlar: UYKU MODU (ekran koruyucu, horultu, esneme, göz kapağı), GÖREV YÖNETİCİSİ (öncelik, tarama, çalan el, işlemci, kilit; üstünde uzun bekleyen dolu fareden kaçar), KAPATILIYOR (priz, minikler, kapanan bölümler, hortum, eskileri yeniden başlatma). Üçüncüde gövde üçe bölünür (`parts`), parçalar toplanınca vuruş artar; ışık, ses, zemin sırayla gider (`_outage`). 14 saldırı, üçer basamak.
  - Geçişler: uyuyan ekran fare sallanarak uyandırılır; sonra kaçan SONLANDIR düğmesine üç kere basılır. Son: masaüstü çubuğa sığar, düğmeye basınca Boss arkasından çıkar, küçültülür, ağırlaşınca düğmenin üstünde açılır. Son sahne öldürmez.
  - Dosyalar: `w3_kat_acik.gd` kurallar, `w3_acik_islem.gd` pencere tablosu (`KINDS` sırası resim sırasıdır), `w3_acik_soz.gd`, `w3_acik_cizim.gd`; resimler `tools/build_acik.py`. `_feed` masaüstünü boş bırakmaz.
  - Ölçüm (robot, 6 tohum): 83-110 sn, 2-6 darbe (kalp 6). Deneme: `w3_deep_test acik kural | bot | canli resim | resim`. Kendi sesi ve müziği yok.
- **Beşinci Boss, BENSİZ OYNAYIN** (28.12.2026): kullanıcının tarif ettiği kuş; 19. katın fişi yolu açınca müze odasında çatı merdiveni iner. Kuşlar kullanıcının üç resminden esinlenir ama bizim çizimimizdir (telif istemedi): köşeli kafalı kırmızı kuş, uçuş gözlüklü mavi postacı, mumlu taçlı baykuş. Laflar da benzer ama kendi cümlelerimizdir; istediği ırkçı söz konmadı.
  - Oyuncu: sol tık kes (`_swing`, üçüncüsü geniş), sağ tık karşıla (`_guard` 0,24 sn, her şeyi geri çevirir, denge çubuğunu doldurur; dolunca kuş sersemler x1,6), Boşluk ya da Shift atıl. Kesilen eşya sahibine döner, tüy dağılır, alev yalnız karşılanır (`SHOTS.cut`).
  - Formlar: KIRMIZI KUŞ (kanat, hidoi, 20x bu senin, minik, tüy yağmuru, yumurta), MAVİ KURYE (rüya, tilki, posta, rüzgâr, kafes, BIG YAHU yıldızları), GECE EFENDİSİ (BIG YAHU'yu arama: uçak, füze, tank; pençe, göz ışını, tutulma, taç mumları, tüy duvarları). Sonraki form öncekilerden 2-3 saldırı daha katar (`_deal`), saldırı her gelişte bir basamak zorlaşır.
  - Tercih soranlar: `minik` (yanında dur: kalp + saygı; kaç ya da vur: kaçılmaz darbe), `ruya` (kabarcığa kılıç değerse ekran boyu yüz, kaçılmaz darbe, öfke; değmezse sersemler), `tilki` (vurulan her tilki dövüş boyu hız; hiç vurmayan saygı kazanır, kuş ağabey gibi konuşur). `pace()` = öfke ve saygının tek yeri.
  - Misafirler (`w3_kus_olay.gd`, aralık 11 / 8,5 / 6,5 sn): EUBAR (çok darbeden sonra; sözü bitince ters yön, ağırlık ya da kısa kılıç; önce vurulursa susar), TÜKENMEZ (gösterip parlar, kılıcı çalar; 7 sn sonra ESKİ KAYIT: kılıç ağızdan çıkar, çalındığı andaki kalpler döner), kedi, müzik kutusu (fare çevrilir, toplam 9 sn çalınca yayı kopar), GTA bekleyen araba (vurulursa kalp). Slot 2. formdan sonra 19 sn'de bir döner, üçüncüsü hep tutar.
  - JACKPOT 17 sn: dans dışında hasar x0,35, dans ederken tam; her dans hızlandırır. Hiç çıkmadıysa son anda SON JETON hep tutar. Son: kuş küçülür, yanına gidip bir el oynarsın.
  - `veiled` / `fresh_left`: formun altı saldırısından dördü görülmeden form bitmez, erken eriyen can yavaşlar (kullanıcı "çoğunu görmeden yenmesin" dedi).
  - Dosyalar: `w3_kat_kus.gd`, `w3_kus_olay.gd`, `w3_kus_soz.gd`, `w3_kus_cizim.gd`; resimler `tools/build_kus.py`. Ölçüm (robot): 221-272 sn, 3-8 darbe (kalp 6); iki kat silahla 174-192 sn. Deneme: `w3_deep_test kus kural | bot [sayı] [tohum] [silah gücü] | canli resim | resim`. Kendi sesi ve müziği yok.
- **3. dalga olayları (28.12.2026):** Antigravity ekibi 1. ve 2. dalgayı (hata, okunabilirlik) bitirdi, 3. dalga kotada yarım kaldı; Claude üç işçiyle düzeltip bitirdi. Hepsi `NEWS`'te, F2'den tek tuşla denenir.
  - Boss: BAŞYAPIT `katman` (göz `EYE_AT` çizilince görünen kopyalar geri döner; akıntıdan kalan `puddles` pembe güç, turkuaz süre), OTOMATİK DÜZELTME `arama` (form 3, ikinci harf tutunca 1,5 sn sersem; deyim `_pick` ile sıklaşır), HEP AÇIK `bildirim` (en küçük yuva %300) ve `snap` (sol ve sağ kenar art arda), BENSİZ OYNAYIN `duello` (form 3, saygı 2+, öfke 0, bir kez) ve dansta altın nota (`armor_break` dans bitince akar). Saldırı listesinde olmayanlar F2'ye `DEEP_EXTRA` ile girer.
  - Kat olayları: poligon `yonetmen` (`wish()` yalnız yapılabileni ister), kuzu `paratoner` (`rod`), piyango `dagitici` (yalnız atılan top), büfe `gurme` (`can_make()`), etiket `kampanya` (`campaign()`), beyan `mufettis` (`ask`, oyuncunun `kit.wall` ayarına dokunmaz), asfalt `boya`, hece `tekrar`, gülle `avize`, üst `simge`, ameliyat `rontgen`, korku `ayna`, nakliyat `gecit`, kale `penalti`, güreş `kose`, müze `turist` (tam ekran flaş yok).
  - Hamleler: ÇİFT TUR (uçuş başına bir, yoksa nefes bitmez), KÖŞE kesişimi (yarı hızda donar, hiç donmasa boş masa para basardı), ekrana sağ tık TERS YÖN, EL FRENİ ([A] iki kısa basış; basılı tutmak yalnız frendir), ALKIŞ (direkler 0,3 sn birleşik), POZ ZİNCİRİ (5 sn).
  - `w3_check test <ad>` yalnız TEK ad alır, sonrakileri sessizce atlar: her ad ayrı koşulur.
- **Birikmeyen yazılar** (28.12.2026): F1 TEZGÂHLAR DOLU bütün komboları birden açınca 3,4 sn'lik damgalar dakikalarca art arda çıkıyordu. Aynı türden bekleyenler (`pile`) tek yazıda toplanır ("62 KOMBO DAHA"), F2 başlarken ve bitince `hush()` sırayı siler.
- **Boss tabelaları** (28.12.2026): kullanıcı "bosslar nerde ya" dedi; bütün odaları ve fişleri açık kaydında Boss'lar makinenin arkasında, para listesinin altında kalıyordu. `W3Progress.boss_waiting(oda)` yenilmemiş Boss'u söyler: kuyuda kapı üstünde BOSS BURADA, odada kırmızı ok şeridi (`_draw_boss_way`), derinlik çubuğunda yanıp sönen kırmızı kare, odaya girince Buldok'un `cikti_` sözü; Boss'un yanında para listesi çekilir. F2'de beş Boss ilk sayfanın başında. Görüntü: `w3_shots <klasör> boss_ara` (sim klasöründe `oyuncu.json` ister).
- **Kayıt sürümü 2:** eski kayıtta yalnız kılık, iz, Baki tanışması, form ve hatıra kalır, kuyu baştan başlar; eski dosya `user://sloppy_world3_eski.json` olarak saklanır.

## Güncel denge

- **İş zinciriyle** (29.12.2026, tohum 3 ve 8): son 74-75 dk, 229-255 geliştirme. Zincirli bir kat 1,7-4,5 dk sürer (Büfe, Hece ve Korku'nun ardından gelen Boss'a ayrıca 2,5 dk yazılır), yol 1-2,6 dk'da açılır, 11-38 sn'de bir alım. En uzunu Asfalt (4-4,5), Beyan 2,9-3,7. Dev Madeni robotu şansa takılınca toplam 82-90 dk'ya çıkar. Yalnız robotla ölçüldü.
- 19 katla (tohum 1-2): 78-83 dk, 286-299 geliştirme; Müze Hırsızı'nda yol 1,5-1,6 dk'da açılır, hedef 2,3 dk'da dolar, 14 sn'de bir alım, ucube 5/6. Yalnız robotla ölçüldü.
- 18 katla (tohum 1-2): 76-84 dk, 289-293 geliştirme; kat 2,1-5 dk sürdü, yol 1,3-1,7 dk, 11-12 sn'de bir alım, ucube 4-6/6. Yalnız robotla ölçüldü.
- 17 katla (tohum 1-2): son 73-78 dk, 266-279 geliştirme; Bizim Kale Kaçtı 2,2-2,3 dk (15 sn'de bir alım, ucube 3-4/6). Yalnız robotla ölçüldü.
- 16 katla (tohum 1-2): son 71-75 dk, 259-271 geliştirme; Kırık Dökük Nakliyat 2,2-2,4 dk (10 sn'de bir alım, ucube 4/6). Yalnız robotla ölçüldü.
- 15 katla (tohum 1-2): 15. kapı 64,4-68,2 dk, son 66,2-70,3 dk, 245-257 geliştirme; Sen Bak Ben Korkayım 1,9-2,1 dk (11-13 sn'de bir alım). Yalnız robotla ölçüldü.
- 14 katla (tohum 1-2): 14. kapı 61,8-66,1 dk, son 64,3-68,2 dk, 235-247 geliştirme; Çift Tık Ameliyatı 2,1-2,5 dk (14-17 sn'de bir alım, 5 işte biter). Yalnız robotla ölçüldü.
- 13 katla (tohum 1-2): 13. kapı 58,6-62,8 dk (3. Boss için 2,5 dk yazılır), son 61,7-65,7 dk, 226-242 geliştirme; Üst Üste 2,9-3,1 dk (10-14 sn'de bir alım). Yalnız robotla ölçüldü.
- 12 katla (tohum 1-2): 12. kapı 56,1-59,2 dk (3. Boss için 2,5 dk yazılır), son 58,6-62,9 dk, 213-224 geliştirme; Buldok Güllesi 2,5-3,7 dk (17-24 sn'de bir alım), Hece Haczi Boss hariç 3,7-3,8 dk.
- Önceki ölçüm, 11 katla (tohum 1-2): 11. kapı 49,8-52,9 dk, son 53,6-56,7 dk, 215-229 geliştirme; Akordiyon Asfalt 3,4 dk (18-19 sn'de bir alım), Hece Haczi 3,8 dk (9-10 sn'de bir).
- Önceki ölçüm, 10 katla: 10. kapı 46,5-49,5 dk, son 49,5-52,1 dk, 196-210 geliştirme; Akordiyon Asfalt 2,7-3,0 dk (11-12 sn'de bir alım, `PAY` 0.055).
- 9 katla (tohum 1-2): Boss kapağı 20,7-26,8 dk, 8. kapı 37,2-40,2 dk (2. Boss için 2,5 dk yazılır), 9. kapı 42,4-45,5 dk, son 46,5-49,5 dk, 195-207 geliştirme; Etiket Sökme 5,2 dk (15-22 sn'de bir alım), Beyan Esastır 4,1 dk (9-10 sn'de bir). Tek kattan başlatılan `W3_KAT` ölçümü kazancı düşük gösterir, son ayarı tam oyunda yap.
- POLİGON TARİFLERİ sonrası (`PAY` 0,17'den 0,12'ye indi; tohum 1-2): Poligon 3,1-3,4 dk (önce 2,9-3,9), Boss kapağı 20,7-26,8 dk, son 34,7-37,7 dk, 167-191 geliştirme.
- `w3_check denge <tohum>` bütün katları sırayla oynar (yürüme ve Boss için sabit süre yazar), POLİGON TARİFLERİ'nden önce: Boss kapağı 21,5-23,8 dk, son katın coşkusu 35,7-36,5 dk, 170-219 geliştirme (tohum 1-4, 27.12.2026, KUZU, PİYANGO ve BÜFE TARİFLERİ ile; piyango katı 2,2-3,7, büfe 2,3-4,4 dk sürer; önce 36,1-39,1; KATLAR KARIŞTI'dan öncesi 23,1-26,2 ve 37,9-42,2; robot coşku bitmeden inmez). Parkur Salonu 7,3-11,2 dk, Dev Madeni 3,8-6,5 dk (robot dalış ortasında da alışveriş eder, insan daha yavaştır). Kapak 600 DİŞ (`HATCH_COST`). `denge` yolun kaçıncı dakikada açıldığını ve biten işi de yazar; robot yol açılınca iner, 6.-7. işi kovalamaz.
- **Tempo:** kullanıcı "gelişim çok hızlı" dedi; ölçünce 3-7. katlarda 4-6 saniyede bir geliştirme alındığı görüldü. Ayar oda verisindedir (build_world3.py `ROOMS` son iki sütun): `steep` fiyatın seviyeyle dikleşmesi, `dear` ek çarpan. İkisi de yalnız sayı geliştirmesini etkiler, UCUBE'yi değil. Göl ve parkurda 1'dir. `steep` tek başına yetmez, çünkü gelir kat içinde katlanarak büyür. Hedef 10-20 saniyede bir alım.
  - `denge` her kat için alım sıklığını, en uzun beklemeyi ve alınan ucubeyi yazar. `W3_DIK="poligon=1.4*2"` (dik*pahalı) dosyaya yazmadan dener. Robot görünen ucubeye 45 saniyelik geliri kadar para biriktirir.
  - Boss etkilenmez: `BLADE` altındaki bıçakta can aynı oranda iner (kapakta bıçak artık 54-70).
- Boss süresi `w3_boss_test.tscn -- bot <sayı> [dikkat] [kural]` ile ölçülür: hiç durmayan robot 120-165 sn (form 36/70/34), 14-24 darbe, tek denemede dövüşlerin yaklaşık yarısını kazanır (6 can + form araları + kestikçe). İnsan süresi ölçülmedi. Can bıçağa göredir: `BLADE` altında aynı oranda iner (zayıf bıçak dövüşü uzatmaz), üstünde karekökü kadar çıkar; kapaktaki bıçak değişirse `BLADE` de değişir. `-- canli` gerçek fareyle dersi, form arasını ve son kesiği dener, `-- resim <klasör> <saniye...> [ders] [form2|form3] [kes]` görüntü alır.
- Bütün geliştirmeler dolunca bir katın kazancı ilk halinin 80 katını aşar; kısmak için poligon ve kuzuda `PAY` sabiti var. Piyangoda altın dakika + Tur Topu tek seferde çok büyük ödeyebilir.
- Tek katı `sim` ile ölçerken fiyatlar oda `scale`iyle çarpılır ama Boss sonrası çarpan gelmez: alt katlar olduğundan yavaş görünür, son söz `denge`nindir.
- Tek kat: `w3_kat_test.tscn -- <id> sim [sn] [tohum]` dakikalık geliri ve her işin bittiği saniyeyi yazar.
- Parkur robotu tur koşmaz, süre bekler. Hiçbir kat insanla denenmedi.

## BAKİ.BAK ve formlar

- Merdiven boşluğunda yaşayan bozuk yedek kaseti: silindikçe son yedekten geri döner. Özgün karakterdir, hiçbir animenin adı, yüzü, repliği ya da form adı kullanılmaz.
- 2 kat açılınca merdivende belirir. İlk karşılaşmada "baki" filmi (scripts/baki_film.gd), sonra Buldok konuşur; film SİNEMA'da yeniden izlenir. Tanışmadan ağaç dalı, kartlar ve [R] görünmez.
- Hatıra: parkurda düşmek +1, tur +2, Boss'a yenilmek +3. Formlar 2/8/18/32/50 hatırada açılır, her birinin iyi ve kötü yanı var; ilk giyilişte 2.3 sn'lik kesme oynar. Boss dövüşünde form değişmez.
- Sayılar ve eşikler `W3Forms.LIST` (w3_forms.gd), etkiler `W3Progress.form_power()`. Yeni form = LIST satırı + tools/build_baki.py `FORMS` satırı (sıra aynı).
- Kural ve merdivendeki resim w3_baki.gd, pencere ve kesme w3_baki_ui.gd. Pencereyi kapatan [R] aynı karede oyuna da ulaşır; `_shut_at` 100 ms boyunca yeniden açılmayı engeller.
- 7 kart (GERİ YÜKLEME dalı, build_world3.py): geri_sar, hatira, oldukce, dal_guc, dal_bedel, tasinir, son_yedek.
- **Kılık** `W3Skins.resolve` varsayılan Disket, Marketten Dönen, Eşofmanlı F5 (`subaru`) ve Saatçi'nin seçili forma uygun çizimini döndürür. Diğer kostümler korunur. Kayda temel kılık, iz ve form ayrı yazılır. `W3Skins.draw_part` mini oyunlarda, atılmada ve kopyalarda ilgili gövdeyi, eli veya silahı çizer.
- **Eşofmanlı F5 (`subaru`) ve Re:Zero gizlemeleri** Adlar ve açıklamalar doğrudan ele vermeyecek şekilde ucubeleştirildi (`Eşofmanlı F5`, `Paspaslı Abla`, `Vileda Hanım`, `Kızıl Fırça`); düşüşte "AZ ÖNCE OLMADI" yazar. `ram`/`rem` temizlikçi tulumu, puantiyeli başörtüsü ve zincirli paspas giyer; `aldebaran` (Teneke Niyazi) eski miğferli halinde bırakıldı. İç kimlikler eski kayıtları korumak için sabit.
- **Mikrodalga Meczubu (`kyouma`), Steins;Gate, Sunraku ve popüler anime paketi** Tüm anime kostümlerinin adları doğrudan isim vermeyecek ucube lakaplarla eklendi (`Mikrodalga Meczubu`, `Tostçu Haker`, `Tüplü Kel`, `Asabi Çatal`, `Kuş Kafalı`, `Cipsli Defter`, `Uykusuz Çömel`, `Elmacı Zargana`, `Gözü Bağlı Artist`, `Hasır Şapkalı`, `Yolunu Kaybeden`, `Turuncu Ninja`, `Süper Savaşçı`, `Kara Kılıççı`, `Bin Yıllık Elf`). `kyouma` özel zıplama pozu + Nixie halka/sözleri, merdivende önlük savrulması + kıvılcımlar, düşüşte "DÜNYA ÇİZGİSİ KAYDI" (1.048596) ve özel `sapma` (**Sapma Ölçer**) izine sahip; Death Note (`tuy` **Kara Tüy**) ve Gojo (`mor` **Sonsuz Mor**) izleri boşken otomatik takılır.
- **Saatçi** [R] ekranında açılmış dalların görünümü ve ilk giyme animasyonu değişir. İSTİF Altın Saat, HINÇ Kızıl Saat, UYKU Gece Saati, KİBİR Taçlı Saat, OBUR beyaz saçlı Ak Saç olur. Formun bedeli ve etkisi aynı kalır. İz boşken Saatçi seçilirse Ters Nabız takılır, İZLER sekmesinden kapatılabilir. Düşüş ve Boss dönüşünde iki hayalet birleşir. Kalpli saat parkur, Boss, poligon ve kuzu yenilgilerinde 0,84 sn görünür. Bu animasyon ek can vermez.
- **Çizim** İnsan gövdeleri, silahlar ve eller için `python -X utf8 tools/build_skins3.py ...` (`kyouma daru braun kurisu sunraku ram rem aldebaran ...`). Her gövde 26 poz ve 6 faz içerir. Üretimden sonra test APPDATA ile `--headless --import` çalıştır.
- Ders: `W3DersUI` (w3_ders_ui.gd), satırlar `W3Lines.LESSONS`, gösterilen yerler w3_baki_ui.gd `target()`. Pencere ilk açılınca "baki_ders", sonra her yeni formda `ders_<form>` (birden çok açıldıysa yalnız sonuncusu). ESC geçer, SİNEMA'dan yeniden izlenir.
- Olmayan arayüz sesi (`play_ui(&"hover")`) kartların üstüne gelince oyunu düşürmüştü; w3_check artık scripts/ içindeki bütün `play_ui` adlarını denetler, `baki_canli` fareyi gerçekten kartların üstünde gezdirir.
- Denetim: `w3_shots.tscn -- <klasör> baki_canli` (gerçek tuş ve fare, 28 adım), görüntü `baki baki_formlar baki_kesme baki_agac baki_film baki_ders`; formla denge: `W3_FORM=hinc` ortam değişkeni + `w3_check.tscn -- denge <tohum>`. F1 panelinde BAKİ VE FORMLAR.
- Kendi sesi yok, var olan w3_ sesleri çalar.

## Denetim

- Kurallar: `w3_check.tscn -- test 0/4` (dört parça aynı anda, ayrı APPDATA). Kat sabitleri, ses adları, geliştirme ve kombo kodda işleniyor mu, [E] kartı, kayıt, Boss'un makası, formları ve saldırıları hepsi burada. Tek denetim: `-- test makas`.
- Kat: `w3_kat_test.tscn -- <id> sim | hepsi | resim <klasör> [sn...] [dolu]` (`W3_EK=tezgah` tezgâh resmi ekler). `hepsi` bütün geliştirme, kural ve formu açıp hata arar.
- Derin Boss: `w3_deep_test.tscn -- basyapit kural` (149 kontrol) | `bot <sayı> <tohum>` | `canli` (gerçek fare) | `resim <klasör> <sahne+sn>`. Durmadan çizen robot 103-106 sn, 2-3 darbe (6 kalp).
- Canlı kontrol için `w3_shots.tscn -- <klasör> canli | koku | karisim n/7 | pist | kilik | sinema | baki_canli | saatci | subaru`. `saatci` gardırobu, beş dalı, ana dala dönüşü, kayıt verisini ve hızlı düşüşü sınar, katları görüntüler. Godot 4.8'de `subaru` 18, `saatci` 14, `kilik` 3, `baki_canli` 28 ve `w3_check.tscn -- test` 1863 kontrolden geçti. `w3_kat_test.tscn -- maden hepsi` 29 senaryoyu çalıştırdı. Çıkışta RID ve ObjectDB kaynak uyarıları sürüyor.
- Görüntü: masaustu kuyu kapi oda_0..6 yapis boss (ilk iki form) ofke (son form) agac katalog tezgah parkur_0..7 delik dip baki... dersler.
- Parkur bitirilebilir mi (numara LIST sırasıdır): `w3_track_bot` 0-3, `w3_track_bot_kat3` 4|5, `w3_track_bot_kat4` 6|7, `w3_track_bot_ek` 8-15 ve `7 altin`. Süreler 15.0 / 10.1 / 15.8 / 11.5 / 13.9 / 14.4 / 9.5 / 10.3, yeniler 11.0 / 16.3 / 15.3 / 11.8 / 13.6 / 14.2 / 11.1 / 15.2 sn. On altı altın kestirme de geçti. Oyuncu hızı ya da pist değişince hepsi koşulur.
  - Yeni robot: `w3_track_bot_ek.tscn -- <no> [altin]`, turu `user://ek_<no>_0|1.json`'a yazar. `W3_BAS=<k>` yalnız k. kayıttan sonrasını, `W3_IZ=1` yolu gösterir. Robotlar pasif ödülsüz ve cepsiz koşar (`track.bare`). Aramalar 45-75 sn sürer; aynı anda 8'den fazlası süreye takılır.
  - Resim: `w3_shots.tscn -- <klasör> kos_<no>` (`W3_KOS=<json>`) robotun turunu gerçek oyunda oynatır, `harita` haritayı, `parkur_0..15` parkuru çeker.

## Bilinmesi gerekenler

- **Koku sahnesi** (w3_tanisma_ui.gd, `W3TanismaUI`): "kapak" filminden sonra Buldok koşup Disket'i mıhlar, koklar, Bittekin'in yüzü çakar (`cakis` 1 sn), geri sıçrar (`kac` 1,15 sn). Disket 5 tıkla ilk kelimesini söyler (`TRIES`), "birinci" filmi oynar, Buldok işi defterde çizerek anlatır (`PAGES`). Satırlar `W3Lines.MEET`, biçimi dosyanın başında. [ESC] hepsini geçer. Görüldüğü `seen` içinde "koku" olarak yazılır, eski kayıtlarda da bir kez oynar. SİNEMA'da ve F1'de (BULDOK KOKLASIN) var. Tuşları sonra "tanisma" konuşması anlatır. Yeni sesler `disket`, `dene`, `kokla` (build_sfx3.py). Bütün konuşma adları `W3Lines.ids()`. Denetim: `w3_shots.tscn -- <klasör> koku`.
- Film "kapak" -> koku sahnesi -> Buldok -> katlar. Duvar kâğıdı Disket'in çalınan altı bacaklı kedisidir, altında "çizen: ANA MODEL" yazar.
- W3Game kaydı girişte hemen yazar: `_on_save_wiped` silinmeyi dosyanın yokluğundan anlar, dosya yoksa oyuncuyu ana menüye atardı.
- Temiz profilde kayıt açıkken film girer; deneme aracı `GameManager.guide_seen`'e "w3_film" ve "w3_baki" ekler.
- Boss yenilince arenanın zemini açılır, merdiven ikinci kuyuya iner. `HATCH_ROOMS` = 4, `COINS` = 7, `below_open()`.
- `mix_score()`: ilk 28 karışım tam (+%5), sonrası 0.4 sayılır. Prim sepeti ve w3_kavga.gd artık yalnız arenada iş görür.
- KILIK düğmesi defterin [TAB] üstündedir. 37 kostüm ve 12 iz bedava. Varsayılan Disket ve kapalı iz de sayılınca sekmelerde 38 ve 13 seçenek görünür (w3_skins.gd, w3_iz.gd, w3_gardirop_ui.gd).
- Üreticiler: veri ve manzara tools/build_world3.py (`veri` | `resim`), karakter build_cast3.py (`dosya` sayfası 8 kare: kural simgeleri), kostüm build_skins3.py, Baki build_baki.py, kart simgesi build_icons.py `TREE3`.
- Sesler: 44 ses build_sfx3.py, 26 ses build_sfx_kat4.py (`numpy` ister), dB `W3Audio.DB`. Yeni katlardan yalnız madenin kendi sesi var (build_sfx_maden.py). `W3Audio.HUSHED` büyük sürüm çalarken susar.
- Parkur robotları gerçek fizikle bitirir; madalya süreleri `times` onlara göre seçildi. Kullanıcı üç sayfalık KOLAJ denemesini istemedi.

## 10. kat AKORDİYON ASFALT (27.12.2026)
- Sahte 3B yarış: basılı tutunca yol önünde katlanır (`FOLD_TIME`), bırakınca dalga trafiği uçurur. Az katla uçanın altından geçilir, çok katla hurda kamyonu ve zeplin vurulur. Sağ tık korna. 5 rakip, 2 tur; fişteki yarış işi yarım turdur, rakipler önünde dizilir, yolda damalı BİTİŞ kapısı durur (`race_length()`, `_line_up()`). `PAY` 0,08: iş zinciri katı 3,4 dakikadan 5 dakikaya çıkarmıştı, 0,055 iken.
- `w3_asfalt_yol.gd` renk, tarif ve kasisler: 4 renk, 4 çift, 6 karışım, 4 evrim, 6 kaynaşma, 3 son. Karışım turda KASİS bırakır, her turda yeniden atar. Kayıt alanı `asfalt` (pack/unpack; bozuk kayıt baştan kurulur).
- `w3_kat_asfalt.gd` oynanış, `w3_asfalt_cizim.gd` şerit şerit yol çizimi. Resimler `tools/build_asfalt.py`, oda ve JANT parası `tools/build_garaj.py`.
- Bir arabanın değeri havada birleşince 40'ı geçmez, üst yol aynı arabayı bir kez yağdırır: ikisi birlikte sonsuz para veriyordu.
- Ölçüm: adım 0,3-0,4 ms; dolu coşkuda çizim ortanca 4 ms (yalnız 19 kare ölçüldü).
- Çizim süresi: 110 karede ortanca 3,7 ms, %99 5,3 ms.
- Boss MAKAS'ın HATA saldırısı oyuncu kenardayken kartları dışarı düşürüp boşa gidiyordu; nişan ±290 ile sınırlandı.

## 11. kat HECE HACZİ (27.12.2026)

- Codex yazdı (oynanış ve ilham: docs/gorevler/hece_haczi_rapor.md), Claude bağladı. Dosyalar: `w3_kat_hece.gd`, `w3_hece_agiz.gd` (açılan kelimeler ve kaynaşma), `w3_hece_cizim.gd`. Oda ve tezgâh simgeleri `tools/build_reji.py` (oda, hece, alet).
- Ağız `progress.agiz` içinde saklanır; kata girince yüklenir, çıkınca ve av bitince yazılır. `XP` 10/30, `PAY` 0,6.
- F2 panelinde kat listesi ve olaylar artık sayfalıdır (`KATS_A_PAGE` 11, `EVENT_SLOTS` 16). Ağaçta yalnız kartların kullandığı 7 para görünür.

## 12. kat BULDOK GÜLLESİ (27.12.2026)

- İlham: Angry Birds (germe), Super Ball & Chain ve String Mace (zincirin ucundaki ağırlık), Katamari (yapışan kırıklar). Köpek Buldok değil, bozuk kopyası BULDOK(2).
- Dosyalar: `w3_kat_gulle.gd` (oynanış), `w3_gulle_tasma.gd` (uzuvlar, kulübeler, tarifler), `w3_gulle_cizim.gd` (görünüş). Resimler `tools/build_gulle.py`, oda ve KEMİK parası `tools/build_ornek.py` (önce gulle resimleri üretilmiş olmalı).
- Dört hal: REST, STRETCH, FLY, ORBIT. Çekilen yönün tam tersine gider; kemik (sağ tık) yalnız hafif çeker, yön hep tutar.
- Zincir: kokulu kutu uzuv takar (iki yuva) > iki uzuv karışım ya da çift olur > direkte her tam tur onu ateşler ve direğe KULÜBE kurar > uzuv büyür (Sv.2 36, Sv.3 140 deneyim), Sv.3 + geliştirme evrim > ikisi Sv.2 iken aynı karışım ikinci kez kaynaşır > tamamlayan iki kaynaşma SON. 27 tarif, tek yeri `Tasma.RECIPES`.
- NEFES: aynı uçuşta her yeni direk köpeğe daha az hız verir (`breath()`). Bu olmadan köpek hiç durmuyor, tek atış yüzlerce eşya kırıyordu. "Tek savuruş" sayacı her direkte sıfırlanır. Çıldırmada nefes bitmez.
- Kayıt `progress.tasma`; bozuksa baştan kurulur. Kapıyı 3. Boss tutar (`door_guard`), kapıda ve yazıda sözlüğün kendi uyarısı çıkar.
- Test `w3_check test gulle`; görüntü `w3_kat_test gulle resim <klasör> 1 tarif:son1 +2`; tek kat ölçümü `W3_KAT=gulle w3_check denge <tohum>`. Adım 0,2-0,3 ms, %99 1,3 ms.

## 13. kat ÜST ÜSTE (27.12.2026)

- İlham: Little Alchemy (iki şeyi birleştir, üçüncüsü çıksın), Windowkill (pencerenin kendisi oyuncu), Gorogoa (çerçeveler üst üste binince dünya değişir). "Hepsini dene" listesine dönmesin diye canlının balonu cevabı gösterir: iki renk ve biçim.
- Dosyalar: `w3_kat_ust.gd` (oynanış), `w3_ust_masa.gd` (pencereler, yapışma, tarifler), `w3_ust_cizim.gd` (görünüş). Resimler `tools/build_ust.py`, oda ve PİKSEL parası `tools/build_ekran.py` (önce ust resimleri üretilmiş olmalı).
- Kesişim türü `çift x 2 + geniş mi`: kısa kenar 42 pikselden inceyse ŞERİT, değilse GENİŞ. On iki kesişimin işi `_effect()` içinde, akıntısı `_drift()` içinde. İstediğini alan 0,34 sn'de sevinir ve üç kat öder; yanlış yerdeki 1,25 sn'de sevinir, az öder.
- Zincir: 4 pencere (14 ve 45 canlıda açılır) > 12 kesişim > iki pencere büyür (Sv.2 90, Sv.3 380 deneyim), Sv.3 + geliştirme evrim > ikisi Sv.2 iken o çiftte 18 canlı: YAPIŞIK pencere (masada en çok 3) > dört dünyayı tamamlayan iki yapışık pencere üst üste SON. Sağ tık kopyası aslının üstüne binince ÇİFT. 33 tarif, tek yeri `Masa.RECIPES`.
- DONMA: iki pencere de 5 sn oynamazsa kesişim durur, oynayınca çözülür. Boşa bırakıp para basmayı bu engeller; yapışık pencere ve GÜNEŞ.JPG donmaz.
- Para küçük küçük birikir, 0,24 sn'de bir ödenir (`_earn`, `_pay_out`), yoksa ekran yazıyla dolar.
- Kayıt `progress.pencere`; bozuksa baştan kurulur. Test `w3_check test ust`; görüntü `w3_kat_test ust resim <klasör> tarif:son1 1.6 +0.8` (çalıştırma başına bir tarif); tek kat ölçümü `W3_KAT=ust w3_check denge <tohum>`. Adım 0,3-0,5 ms, %99 1 ms.

## 14. kat ÇİFT TIK AMELİYATI (28.12.2026)

- İlham: Surgeon Simulator (organ fırlatmak komik, ama sakar kontrol sonra sinir bozar: bizde kontrol tam isabetli, komiklik organlarda), Trauma Center (sırayla alet değiştirme, hiç durmayan zincir). Kesme ve kan yok; kesmek MAKAS'ın işi.
- Dosyalar: `w3_kat_ameliyat.gd` (oynanış), `w3_ameliyat_organ.gd` (organlar, dikiş, tarifler), `w3_ameliyat_cizim.gd` (görünüş). Resimler `tools/build_ameliyat.py`, oda ve HAP parası `tools/build_klinik.py` (önce ameliyat resimleri üretilmiş olmalı).
- El: çift tık (0,42 sn) organı alır, elde organ varken ikincisini diker, sağ tık geri koyar. Basılı tut güçlenir, bırakınca işini yapar. Akciğer iter, kalp çeker ve atar, mide yutar ve geğirir, göz utandırıp kaçırır. Parça kenardan `wall()` hızının üstünde geçerse çıkar, yavaşsa geri seker; çarpan parça öbürünü iter (`_bump`).
- Her dert (tıkaç, gaz, sakız, gizli dosya, mikrop, buz) dört organın her biriyle çözülür; test 24 eşleşmeyi tek tek dener. Bu bozulursa kat "hangi anahtar hangi kilit" oyununa döner.
- Zincir: 4 organ (25 ve 70 parçada açılır) > 6 karışım, 4 çift (aynı organın ikincisi sonraki hastadan ya da KARGODAN ORGAN ucubesinden gelir) > Sv.2 120, Sv.3 500 deneyim, Sv.3 + geliştirme evrim > ikisi Sv.2 iken aynı karışım 8 kez: HEMŞİRE (en çok 3, kenarda yürür, kendi çalışır) > dört organı tamamlayan iki hemşire SON. Tek tarif yeri `Organ.RECIPES`.
- 3. hastadan sonra karnın altında 1-2 kat daha vardır (`layers`, `_deeper`); yoksa hasta iki saniyede boşalıyordu. MİDE FESADI tek seferde en çok 14 parça eritir, ÇİFT organı bir kez büyütür.
- COŞKU'da hasta kalkar, Disket yatar (am_ic'in 7. karesi). Kayıt `progress.nakil`; bozuksa baştan kurulur.
- Test `w3_check test ameliyat`; görüntü `w3_kat_test ameliyat resim <klasör> tarif:son1 1.2 2.6` (tarif saniyelerden ÖNCE yazılır); tek kat ölçümü `W3_KAT=ameliyat w3_check denge <tohum>`. Adım 0,2-0,3 ms, %99 1,6 ms.

## 15. kat SEN BAK BEN KORKAYIM (28.12.2026)

- İlham: Five Nights at Freddy's 3 (sesle canavarı odadan odaya çekme; eleştirisi kapalı kutu mekanik olması, bizde oklar sonucu önceden gösterir), Ghost Master (korkutup evden kaçırma; eleştirisi tekrar etmesi, bizde aynı ekrana dört ayrı huy cevap verir). Korku hafif: ani çığlık, kan ve karanlıkta kaybolma yok.
- Dosyalar: `w3_kat_korku.gd` (oynanış), `w3_korku_huy.gd` (huylar, tarifler), `w3_korku_cizim.gd` (görünüş). Resimler `tools/build_korku.py`, oda ve PİL parası `tools/build_nobet.py` (önce korku resimleri üretilmiş olmalı).
- Bina 3x2 oda, dört gecede bir döner (ofis, otel, market, denizaltı). `sb_bina` her bina için karanlık ve aydınlık iki karedir; ışık (`_light`, `_torch_at`) aydınlık kareden parça çizer, gölgelendirici yoktur.
- El: yaratığı tut (kendisi yerinde kalır, görüntüsü gelir), bırak. Kendini gören `away()` yönüne kaçar, kapıdan kapıya düz gider, yolunda değdiğini de kaçırır (`hop` en çok 3). Yolda yine kendini görürse döner. Koştuğu oda parayı büyütür: 10 odadan sonrası para saymaz, `FAR` 14 odadan sonra ekrana bakmaz (sonsuz döngü olmaz). Sağ tık flaş: gezenleri dondurur.
- `answer()` tek karar yeridir: hem yaratık hem önceden gösteren ok, kalp, yumruk, kutu oradan okur. ÖDLEK kaçırır, ÂŞIK toplar, KAVGACI ekrana daldırıp öbür yana uçurur, SAKLANGAÇ kutuya sokar ve yanındakini kaçırır.
- Zincir: 4 huy (12, 40, 90 kaçanda açılır) > 6 karışım, 4 çift (duran ekranın üstüne bırak) > Sv.2 80, Sv.3 360 deneyim, Sv.3 + geliştirme evrim > ikisi Sv.2 iken aynı karışım 7 kez: KAMERA (en çok 3, taşınır, kendi çalışır) > dört huyu tamamlayan iki kamera SON. Tek tarif yeri `Huy.RECIPES`.
- Para üç yerden çarpılır (oda, aynı ekrandan kaçan sayısı, kendini görme). İlk hali tüm oyunda 3 sn'de bir alıma çıktı; çarpanlar kısıldı, coşkuda ödül 0,45 ile çarpılır. Bunları değiştirince tüm oyun dengesini ölç, tek kat ölçümü patlamayı göstermiyor.
- COŞKU'da duvar sayılmaz: tek ekranı bütün bina görür, altı oda dev bir yaratığın gözüdür, sonunda KENDİNDEN KAÇAN BİNA oynar. Kayıt `progress.kamera`; bozuksa baştan kurulur.
- Test `w3_check test korku`; görüntü `w3_kat_test korku resim <klasör> tarif:dongu 1 3`. Adım 0,4-0,5 ms, %99 2,2 ms.

## 16. kat KIRIK DÖKÜK NAKLİYAT (28.12.2026)

- İlham: Bad Piggies (parçadan araç kurma; eleştirisi yanlış kurunca baştan başlamak, bizde araç yolda giderken değişir), Totally Reliable Delivery Service (sarsak teslimat komedisi). Fark: yük, aracın kendi parçasıdır; teslim edince parça gider.
- Dosyalar: `w3_kat_nakliyat.gd` (oynanış), `w3_nakliyat_parca.gd` (organ deneyimi, 16 iş, tarifler), `w3_nakliyat_cizim.gd` (görünüş). Resimler `tools/build_nakliyat.py`, oda ve KOLİ parası `tools/build_depo.py`.
- Serbest fizik yok: sandık 4 yan x 3 yerdir (`truck[12]`), yol `land(x)` eğrisidir. `facing(slot)` dünyadaki yönü verir; iş `JOBS16[organ * 4 + yön]`. Sandık devrilince yönler döner, herkesin işi değişir. Elinde organ varken dünya 0,45 hızla akar.
- Kimse takılı değilken de kamyon gider (Disket iter), çukurdan trambolin çıkarır: kaybetmek ve takılmak yoktur.
- Ödeme yolla artar (`full_km`, sonrası artmaz: TAM FİYAT). Yanlış eve verilen organ geri gelir, fırlatılan da teslim olur (BASKET).
- Zincir: 4 organ (2, 6, 14 teslimde açılır) > korna: yan yana 6 karışım, 4 çift > Sv.2 90, Sv.3 420 deneyim, Sv.3 + geliştirme evrim > ikisi Sv.2 iken aynı karışım 7 kez: DEMİRBAŞ (en çok 3, sökülüp verilmez, kendi çalışır) > dört organı tamamlayan iki demirbaş SON. Tek tarif yeri `Parca.RECIPES`.
- COŞKU: evler bacaklanıp kamyonun üstünde kule olur (`pile`), sona doğru yıkılır, yeniden kurulur, bir daha yıkılır. Kule canlandırması `step` içinde sayılır: çizimde sayılırsa görüntü aracında donuk kalır.
- Gelir ilk halinde tüm oyunda 6-7 sn'de bir alım veriyordu; `PAY` yarıya indi, coşkuda 0,6 ile çarpılır, ucube eşikleri 10-80 teslime çekildi.
- Test `w3_check test nakliyat`; görüntü `w3_kat_test nakliyat resim <klasör> tarif:son0 +1`. Adım 0,5-0,8 ms, %99 1,5 ms. `w3_shots` ilk sözcüğü KLASÖR sayar: `w3_shots <klasör> oda_15`.

## 17. kat BİZİM KALE KAÇTI (28.12.2026)

- İlham: Mario Strikers: Battle League (kaotik futbol; eleştirisi içeriğin ince ve tekrarlı olması), Behold the Kickmen (futbolla dalga; eleştirisi zor kumanda), Codex'in önerdiği Rocket League ve Head Soccer. Fark: oyuncu futbolcu değil KALEDİR; top yerine adamlar gol olur, tek elle sürüklenir, kaybetmek yoktur.
- Dosyalar: `w3_kat_kale.gd` (oynanış), `w3_kale_kadro.gd` (huylar, deneyim, tarifler), `w3_kale_cizim.gd` (görünüş). Resimler `tools/build_kale.py`, oda ve KUPA parası `tools/build_stad.py`.
- Hareket: yakın direk tutulur (`grab`), öbürü çakılı kalır, lastik bitince (`stretch()`) sürüklenir. Direkler arası çizgiye 13 birimden yakın olan yutulur (`_catch`). Bırakınca kale tutulan direkten çakılı direğe doğru uçar (`launch`), durunca (`_land`) içindekiler topak olur (`_kick_off`). Kale `OWN` alanından çıkamaz, rakip kalenin içine giremez.
- Kaleci: topaktaki kişi sayısı gücünden azsa tutar ve 1 yorulur; gücü `need()` filenin aldığını geçmez. Tutulan ya da duran topak dağılır, adamlar yere düşer, tekrar toplanır. Seken topak fileye dönerse VER KAÇ (en çok 5, golü artırır).
- Zincir: 4 huy (2, 6, 14 golde açılır) > fileye SON giren iki kişi: 6 karışım, 4 çift > Sv.2 60, Sv.3 260 deneyim, Sv.3 + geliştirme evrim > ikisi Sv.2 iken aynı karışım 6 kez: TRANSFER (en çok 3, kendi oynar) > kulübede dört huyu tamamlayan iki kartı üst üste bırak: SON. Tek tarif yeri `Kadro.RECIPES`.
- 5 gol bir maç; her maçta saha değişir (çamur, kumsal, buz pisti, otopark). COŞKU: langırt demirleri sahaya girer (`rods`).
- Test `w3_check test kale`; görüntü `w3_kat_test kale resim <klasör> tarif:son0 +2` (her sözcükten sonra süre ister). Adım 0,25-0,36 ms, %99 0,8 ms.
- `_test_baki` parkurları kat sayısıyla sayıyordu, 17. katta taştı; artık `W3Tracks.LIST` boyuyla sayar.

## 18. kat ALTI PARMAK SERBEST (28.12.2026)

- İlham: Gang Beasts (tut, taşı, dışarı at; eleştirisi yumuşak kumanda ve çabuk tekrar), RetroMania Wrestling (eleştirisi tutuşların rastgele çıkması), Wrestling Empire (saçmalık), fikir Codex'in listesinden. Fark: rakip silahtır, tuttuğunun boş eli yeni elin olur; tek fareyle oynanır, tarifler sabittir, kaybetmek yoktur.
- Dosyalar: `w3_kat_gures.gd` (kurallar, zincir), `w3_gures_ekip.gd` (huylar, deneyim, tarifler), `w3_gures_cizim.gd` (görünüş). Resimler `tools/build_gures.py`: gövdeler kolsuzdur, lastik kolları kod çizer. Oda ve KEMER parası `tools/build_ring.py`.
- Zincir: `rope` {men, pts (men + 1), vel, loop}; ilk nokta farede. `_solve` boyları korur, `_join` ucun değdiğini takar, `_beat_with` savrulan gövdeyle tokatlar. `release` hepsini `flocks`'a yollar, el ele ikililer uçtan başlayarak sırayla patlar (en çok 5). Sağ tık/Boşluk `_flick`: yalnız uçtaki. Uç 4+ kişiyken fareye değerse ÇEMBER (`_wheel`).
- İp: `out_speed(true)` fırlatılan için 290, tokat yiyen için 540. Tokatla ringden kolay çıkılırsa kat kendi kendine oynanıyor; bu ayrımı düşürme.
- Zincir sırası: 4 huy (4, 14, 32 uçuşta açılır) > el ele 6 karışım, 4 çift > evrim > aynı karışım 7 kez: ORTAK (en çok 3, köşeden dalar) > dört huyu tamamlayan iki kartı üst üste bırak: SON. Tek tarif yeri `Ekip.RECIPES`.
- Her 9-14 uçuşta ŞAMPİYON iner; tokatla başı döner, 14 sn içinde tutup atılırsa KEMER gelir, salon değişir (spor salonu, kafes, plaj, çatı). Yerde üst üste düşenleri hakem altıya kadar sayar.
- Test `w3_check test gures`; görüntü `w3_kat_test gures resim <klasör> tarif:son0 +2`. Adım 0,22-0,30 ms, %99 1,2 ms.

## 19. kat MÜZE HIRSIZI (28.12.2026)

- İlham: The Marvellous Miss Take (sanat hırsızlığı; eleştirisi sıkıcılık ve birbirine benzeyen bölümler), Mask It Up (kılık ve kıpırdamama), Mace Seeker (müzede heykel), Statues (tek numara, içi boş), fikir Claude'un listesinden. Codex "beklemek sıkar" demişti: burada saklanmak yoktur, heykel olmak saldırıdır; koşan bekçi duramaz, çarpışır.
- Dosyalar: `w3_kat_muze.gd` (kurallar), `w3_muze_depo.gd` (cinsler, deneyim, tarifler), `w3_muze_cizim.gd` (görünüş). Resimler `tools/build_muze.py`, oda ve MUZ parası `tools/build_sergi.py`.
- Hırsız basmadan fareye koşar, değdiği eser `worn` kulesine girer. Sol tık tutulunca `frozen`; bırakınca BÖÖ, bakan bekçiler devrilir. Sağ tık/Boşluk en üsttekini fırlatır. Yakalanınca yalnız en üstteki gider. Kapı her teslimde yer değiştirir (`door`).
- Bekçi `state`: 0 gezer, 1 kovalar, 2 hayran, 3 devrildi, 4 taş (çalınabilir), 5 kayar. Her çarpma `knock`'tan geçer.
- Karışım kulenin en üstündeki iki eserdir, donunca bir kez patlar (`ready_pair`, `fired`); üste yeni eser gelince yeniden hazır olur.
- Zincir sırası: 4 cins (3, 9, 18 eserde açılır) > 6 karışım, 4 çift > evrim > aynı karışım 7 kez: SERGİDE KALIR (en çok 3) > dört cinsi tamamlayan iki kartı üst üste bırak: SON. Tek tarif yeri `Depo.RECIPES`; evrimin istediği geliştirme adı `BOARD` ile aynı olmalı (testte).
- BAŞ ESER: 14 eserde bir camda gelir, canı 5 + 3 x kaçırılan (en çok 26); koşan ya da uçan bekçi, fırlatılan eser ve karışım kırar. Kaçınca salon değişir (klasik, modern, kemik, çatı).
- F2'de kat listesi üç sayfa oldu; düğme son sayfada "İLK KATLAR" yazar.
- Test `w3_check test muze`; görüntü `w3_kat_test muze resim <klasör> tarif:son0 +2`. Adım 0,33-0,49 ms, %99 1,1 ms.

## Büyük anlar (28.12.2026, sekiz işçiyle)

Her kat kendi büyük anını (`tarif:<id>`) ve üç düzeltme aldı. Büfe (`takim/t2` dalında YARIM) ve Beyan yapılmadı.

### poligon

- Zayıftı: salonun ortası boş, slop uzak kapıda minicik ölüyor; para yazıları hedefi örtüyor; hangi slopun şarjöre ne koyacağı belli değil. Şimdi: yerden kapak açılıp yakından çıkıyorlar, para tek yazıda birleşiyor, işe yarayacak slopun başında cins rozeti var.
- Büyük olay SALON YÜRÜYOR (`w3_poligon_yol.gd`: `start`, `step`, `_station`, `_crack`, `_leave`): üç ayrı salon (devrilen kasalar, "DOLU" kabinler, balıklı akvaryum), sonunda HEDEF USTA. Çemberi yalnız kılıftan çıkan özel atış kırar; 16 sn'de sıkılır, yol verir, kaybetmek yok.
- İlham: Time Crisis ve The House of the Dead (rayda ilerleyen sahne). Kaçınılan şikayet: görülmeyen vuruştan can gitmesi; yürüyüşte can gitmez.
- İlk geliş 46. sn'den sonra ilk boşlukta, sonra 135 sn ara. F2: `tarif:yuruyus`, `tarif:usta`.
- Ölçüm (8 tohum, 360 sn): 357 -> 346 para/dk (-%3); yol açılışı 159 -> 179 sn. Adım ort. 0,18 ms boş, 0,20 ms dolu.

### kuzu

- Zayıftı: gecenin ilk yarım dakikası tek bıçak ve aynı beyaz koyunlar; silahın huyu havada görünmüyor; şövalye kalabalıkta kayboluyor. Şimdi: KARIŞIK SÜRÜ (`_gang`) tek bıçakla zincir tepkime çıkarır, huylu bıçak ve makine kendi renginde iz bırakır, şövalyenin ayağında ışıklı halka var.
- Büyük olay HIRSIZ KOYUN (`w3_kuzu_hirsiz.gd`: `come`, `_steal`, `steer`, `_fire`, `hit`, `give_back`, `leave`): silahı kapar, huyuyla kullanır; dört ilmeği yalnız başka huyun tepkimesi söker. Yakalanınca silah 18 sn kudurur. 24 sn'de yorulup bırakır; gece bitse de silah döner.
- İlham: Vampire Survivors türü (kendiliğinden vuran silahlar) ve Zelda'daki eşya çalan Like Like. Kaçınılan şikayet: çalınan eşyanın kaybolması; burada her zaman döner.
- Tek silah çalınmaz, kovalarken kart açılmaz, birikir. F2: `tarif:hirsiz`.
- Ölçüm (8 tohum, 360 sn): 574 -> 514 para/dk (-%10; son küçük ayardan önce ölçüldü). Adım ort. 0,33 ms boş, 0,36 ms dolu.

### piyango

- **Zayıf olan:** top bitince sol tık boşa gidiyordu (ölü bekleme); ilk dakika tahta hep aynı görünüyordu; özel çivinin ne yaptığı ancak seçerken yazıyordu.
- **Düzelen:** top bitince sol tık KOVA ZIPLAR (`_step_leap`, aynı topa en çok iki kafa); düz çivi topun son kâğıdının renginde yanar (`taban.touch`); fare özel çivinin üstünde durunca adı ve işi yazılır (`_draw_look`).
- **TABAN ÇÖKTÜ (`w3_piyango_taban.gd`):** düz çivilerin %74'ü yanınca cepler düşer, çiviler yukarı sokulup bağ kurar, krupiye delikten çıkar. 15 sn boyunca sol tık iki patiyle topu fareye atar. Pati, en çok çivin olan takımın kâğıdını takar; lamba bir kere kâğıt verip söner; 8. kafada HAPŞU. Kendi biter, 50 sn dinlenir, düşen top da öder. Olayda en çok 12 + 4 x CEP DOLUSU TOP kadar top olur (`most`).
- **İlham:** langırt masaları (tokmak, tampon; delikten kayıp korkusu yok), Peglin (yanan çivi; yalnız izleme şikâyeti yok), Balatro (el zinciri).
- **Ölçüm** (coşkusuz, dakika başına, olay kapalı/açık, robot): geliştirmesiz ort. 315/353 (ortanca 349/344, 14 tohum), üçte bir geliştirme ort. 1400/1303 (ortanca 1249/1247, 12 tohum). Tam dolu ölçüm süre aşımına uğradı, ÖLÇÜLMEDİ. Adım, yüklü makinede: boş 0,89 ms, dolu 2,26 ms (önce, daha az yükte 0,80 / 1,26); tek başına yeniden ölçülmeli.

### etiket

- Zayıf yerler: eşya değişirken 2,5 sn boş ekran, son bir iki etiketi tek tek aramak, arkadaki duvarın hiç değişmemesi. Artık yeni eşya eskisini iter (`GLEAM`), son iki etiketi eşya silker (`_shrug_off`), eldeki yumağın yanında sıradaki tepkimenin simgesi durur (`_next_react`).
- DUVAR (`w3_etiket_duvar.gd`): girişten 38 sn sonra (sonra 95 sn'de bir) temizlenen eşyanın ardından köşe kalkar, oyuncu bütün duvarı çeker (`_step_corner`), elinde yumak olur, altındaki odada temizlenmiş eşyalar etiket fırlatır (`_throw_from`). Dört duvar: tepe, sarı koridor, uzay, mavi ekran; açılan duvar kalır. Tutulmazsa kendi düşer, para vermez.
- Zincir: raftaki her rulo odaya kendi renginden 2 + seviye etiket çağırır, evrimli ve kaynaşmış olan dalar (`_rolls`); bitince rulolar yarım dolar. Bu yumak "18 etiket" işine sayılmaz.
- İlham: PowerWash Simulator (temiz şerit alındı, son lekeyi arama şikâyetinden kaçınıldı), Katamari Damacy (büyüyen top).
- Ölçüm: 8 dakikalık kazanç, 4 tohum toplamı 15.441 -> 16.380 (+%6). Katın süresi `denge` ile 3,0-4,3 dk'dan 2,0-2,7 dk'ya indi, çünkü coşku artık eşya değişirken de başlayabiliyor (`wild_ready`). Adım 0,14-0,17 ms.

### asfalt

- Zayıftı: (1) karışımı önceden görmek imkânsızdı, tarif şansa çıkıyordu; (2) uçan arabalar ufukta nokta gibi kalıyordu; (3) ekran dakikalarca aynı mor akşamdı. Çözüm: `_choice()` ikinci kattan önce her şeridin vereceği karışımı gösterir (bilinmeyende "?"), havadaki araba en az 19 piksel çizilir, `PLACES` ile her 450 metrede yer ve gök rengi değişir.
- YOL AYAĞA KALKTI (`stand`, `_step_stand`, `STAND_TIME`): 18 kat birikince (ilk seferde ~30. sn), sonra 55 kat + 60 sn dinlenme. Dört adım: kalk, duvar, ters (tavan), in. Yaklaştığını gösterge değil ufkun yükselmesi söyler (`stand_near`). Olay, coşku, son gösteri ve dev tır sırasında başlamaz; coşku ya da son gelirse iner.
- Duvar son katlanan 6 renkten örülür (`stand.paint`); her katlama `_tear()` ile o renkte parça koparır: pembe geri seker, buz ikiye bölünür, zift çeker, turbo durmaz. İniş dalgası koparılan son iki rengi taşır. Karışım, kasis ve kaynaşma duvarda da işler. Küvet deliği kendi atlar; duvarda çarpan araba para vermeden seker.
- İlham: Trackmania (duvar ve ters yol, akış alındı; "tek hata turu bitirir" şikâyetine karşı ceza yok), OutRun (yer değiştikçe renk değişmesi).
- Görüntü: `w3_asfalt_cizim.gd` `_look()` gözü, `put()` eğik kamerayı, `_xf()` tavandaki ters çizimi yapar. Yeni resim yok. Ölçüm: kat içi kazanç (6 tohum, `toplam` izi) 360 sn'de 869'dan 1033'e; coşkusu iki yanda da gelen 4 tohumda 1060'tan 1040'a. 180. sn'de yaklaşık %16 fazla (duvar erken geliyor). Çarpanlar `FALL_PAY` 0,2, `LAND_PAY` 0,25. Adım 0,30 ms boş, 0,57 ms dolu.

### gulle

- **Zayıftı:** oda bitmeye yakın son 3-4 eşyanın peşinde 20 sn boşa geçiyordu; her oda aynı direk dizilişiyle aynı resimdi; direğe bir an erken basınca köpek havada zınk diye duruyordu, gererken neyi kıracağın belli değildi.
- **Düzeldi:** `_huddle()` kalan eşyayı en yakın direğin dibine toplar; `LAYOUTS` + `_slide()` direkleri her odada kaydırır; `_pole_soon()` erken basışı 0,3 sn tutar; germe yolundaki eşyalar köşeli işaret alır (`_aim`).
- **DUVAR YIKILDI** (`w3_gulle_tur.gd`): kırdıkça yan duvar çatlar (`took`, `NEED`, `WAIT`), dolunca sert çarpan köpek deler (`start`, `_pass`), 4-9 komşu evden geçer (`reach()`: UZUN TASMA ve kaynaşma uzatır), sonda komşunun üç kafalı köpeği havlayıp geri yollar, tasma bütün deliklerden eve çeker (`_back`, `_land`). Komşu direkler evdeki kulübelerin işini yapar (`hut_of`), tur takılı uzuvları büyütür, kutu getirir; turda çıkan SON evde başlar (`last_kind`).
- **İlham:** Katamari (kırık yapışır, köpek büyür; kamera derdi alınmadı, hep yandan düz akar), Angry Birds (tek atış, zincir yıkım; "ıskaladım baştan" yok), Super Ball & Chain. Kat artık `area`, `spots`, `cam` kullanır: turda kayarlar, evde AREA/SPOTS/0'dır.
- **Ölçüm** (robot, 12 tohum, buluş ödülsüz, para/dk): önce 26 / 100 / 197 (geliştirme %0/%50/%100, 6 tohum), sonra 29 / 69 / 193; dalgalanma tohum başına ±%35, %50 satırında tek tohum 207 çıkmıştı. İlk tur çoğunlukla 50-85. sn'de, sonra ~2 dk'da bir. Adım 0,24 ms, %99 0,9 ms. Test: gulle 123.

### ameliyat

- Zayıftı: hasta değişirken yarım saniye simsiyah ekran (eski hasta şimdi soldan çıkar, `last_skin`); son 5-9 parça dağınık kalınca tek tek kovalanıyordu (`_gather`: 2,2 sn parça çıkmazsa hasta karnını içine çeker, hepsi bir yere toplanır); hangi organın hangisiyle ne olacağı görünmüyordu (elde tek organ varken öbürlerinin üstünde karışımın simgesi, yapılmadıysa karartılı ve soru işaretli).
- HASTANIN İÇİNDEN HASTA ÇIKTI (`w3_ameliyat_ic.gd`, `nest`): kapi > dal > oyna > hapsu. İki dalışta dört yerden ikisi gelir (küvet, bekleme odası, buzdolabı, saatçi; her birinin sürtünmesi ve hareketi ayrı, bir önceki sefer görülmeyenler seçilir), üçüncüde bebek. Yakınlaşma tek sayıdır: `view`; n. hasta `ZOOM^(n - view)` ölçeğinde çizilir. Dokunulmazsa 45 sn içinde kendisi biter.
- Tariflerle bağı: elindeki organ içeride eşiyle bekler, organlar her katta büyür (`GROW`), hapşırık elindeki dikili karışıma bir dikiş ekler (`nest_done`), sonraki hastaya tuttuğun organın KAÇAK EŞİ düşer (`_gift`), yani ÇİFT dikmek kolaylaşır. İlk kez 34. saniyeden sonra boşalan karında, sonra 115-145 sn'de bir.
- İlham: Patrick's Parabox ve Cocoon (iç içe dünyaya kesintisiz dalma; bulmaca ağırlığı alınmadı), Trauma Center (ritim), Surgeon Simulator (sakar kontrol şikâyeti: hedef 84 piksel, çift tık).
- Ölçüm: robotla 6 tohum, 4 dk: 670 > 691 HAP/dk (+%3). Adım 0,23-0,41 ms, %99 1,2-2,7 ms. Denetim: `_test_ameliyat` ve `_ameliyat_ic`.

### korku

- Zayıftı: yaratıklar tek tek girip dağınık geziyordu, bir ekran 1-2 kişiye yetiyordu (şimdi aynı yüzden üçü birlikte girer, bina boşalınca iki kat çabuk: `_enter`); ok yalnız ilk yönü gösteriyordu (`forecast`: yoldaki ekranlarda dönüş dahil kaç oda koşulacağı elin üstünde "14 ODA" diye yazar); karıştırılabileceği anlaşılmıyordu (elde görüntü varken duran ekran halkalanır, üstünde karışımın simgesi, yapılmadıysa karartılı ve soru işaretli). "N KAÇTI" sayacı haberlerin üstüne biniyordu, alta indi.
- HİÇBİR ŞEYDEN KORKMAYAN (`w3_korku_koca.gd`, `koca`): otur > kac (ya da git). Bir odayı doldurur, koşan ona çarpınca geri seker. Kendini `need` (3-5) odadan görmeli; eksikler başının üstündeki halkalardan ve elde görüntüsü varken yanıp sönen odalardan okunur (`eyes`). 9 sn'de bir göz kendiliğinden yanar; hiç uğraşılmazsa 27 sn'de sıkılıp gider ve ödemez.
- Tariflerle bağı: başka odadaki kamera bir göz, karışıma katılan görüntüsü iki göz; kaçışta dökülen herkes dört huyu birden büyütür, kameralar hemen çalışır, gece de biter. Kaçış: altı oda vagon olur (`wagon`, `ride`, `draw_train`), dönen bina sıradaki binadır. İlk kez 40. saniyeden sonraki ilk olaysız anda, sonra 125-155 sn'de bir.
- İlham: Ghost Master (kurbanı evden kaçırma; hep aynı numara şikâyeti: tek ekran işe yaramaz), Five Nights at Freddy's 3 (kapalı kutu kural şikâyeti: eksik göz ve oda sayısı ekranda yazar), Katamari Damacy (her şeyi peşine takma).
- Ölçüm: robotla 6 tohum, 4 dk: 757 > 763 PİL/dk (+%1). Adım 0,35-0,52 ms, %99 1,3-2,3 ms. Denetim: `_test_korku` ve `_korku_koca`. Testte `_koca_in` büyük tutulmalı, yoksa ölçümün ortasında taşınır.

### nakliyat

- Zayıf yanlar ve çözümleri: (1) hızlı giderken organ elden kaçıyordu, `loose_at` artık organın az önceki yerini de tutulmuş sayar; (2) geçilen ev boşa gidiyordu, aradığı organ sendeyse müşteri 2,6 sn yanında koşar (`home.run`, `_step_homes`); (3) kamyon hep solda, resim hep aynıydı ve iş adları üst üste biniyordu, kuyrukla kamyon sağa kayar, yazılar seyreltildi (`_word_at`).
- Eski çizim hatası düzeldi: çukur ekranın sağında beklerken bütün yol kayboluyordu (`_road`).
- EV TAŞINIYOR (`w3_nakliyat_tasin.gd`): 4 teslimden sonra ilk seferde yaklaşık 40 sn, sonra 48-80 sn'de bir, 26 sn sürer. En çok 8 vagon kamyonun izini sürer (`_trail`, `_lift`), zıplama dalga olup kuyrukta büyür. Vagon her organı alır (`give`), organ orada çalışır (`_work`), yan yana ikisi kornayla karışır (`pairs`, `honk`; dikişe sayılır, son dikiş kamyonda atılır). `_arrive` ve `_unload` hepsini YENİ SİTE diye üst üste boşaltır. Coşku kuyruk bitene kadar bekler.
- İlham: Bad Piggies (yolda parça takma; baştan başlatma şikâyetinden kaçınıldı, hiçbir şey bozulmaz), Snake (uzayan kuyruk; kendine çarpıp ölmek yok).
- Ölçüm (robot, 480 sn, 3 tohum): toplam para 3186 > 3384 (+%6). Adım boş 0,40, dolu 0,60 ms, %99 2,4 ms. Test: `w3_check test nakliyat` 161 denetim (`_nakliyat_tasin`).

### kale

- Zayıf yanlar ve çözümleri: (1) oyun hep rakip kalenin önünde geçiyor, sahanın solu boş duruyordu: yedekler artık her yerden girer, şut atan kale geri teper, golden sonra sahanın ortasına kayar (`_recoil`); (2) file dolunca elin nereye götürüleceği belli değildi: ok kaleyi tutmuyorsa yeşil halka "BURAYA ÇEK, BIRAK" gösterir (`_aim`); (3) ders ve gol yazıları üst üste biniyordu: ders alta indi, art arda goller kademeli yazılır.
- RAKİP KALE DE KAÇTI (`w3_kale_rakip.gd`): 5 golden sonra ilk seferde yaklaşık 35 sn, sonra 48-80 sn'de bir. Karşı kale direk direk yürüyüp adam yutar (`_hunt`), boş duran fileden çalar (`_meet`), dolunca bize şut çeker (`_spit`, topak `theirs`, para etmez, fileye düşerse bizimdir). Üstünden çekilen file 1, şut 1, karışımlı şut 2 direk gevşetir (`bite`, `PIPS` 5); sersemleyince fileyle bütünüyle yutulur (`_swallowed`) ya da topağa yapışır (`_stuck`) ve terlikten direklerin arasına gol olur (`scored`, her huya 3 deneyim). 20 sn'de ısırılmasa da sersemler; dokunulmasa da biter. Coşku bitene kadar bekler.
- İlham: Mario Strikers (kaotik futbol; içeriğin ince olması şikâyetine karşı rakip kale de oyuncu oldu), Rocket League (şutu yönlendirme; zor kumandasından kaçınıldı, yine tek el).
- Ölçüm (robot, 480 sn, 3 tohum): toplam para 3101 > 3010 (-%3). Adım boş 0,26, dolu 0,38 ms, %99 1,4 ms. Test: `w3_check test kale` 142 denetim (`_kale_rakip`).

### gures

- Zayıf yanlar: ne zaman bırakılacağı belli değildi (şimdi `clear_side()` çıkacak yanın iplerini yeşil yakar, BIRAK! yazar); karışımlar ancak yapılınca öğreniliyordu (`next_mix()` ucun yanındaki güreşçinin üstüne karışımı yazar, bilinmiyorsa YENİ KARIŞIM!); şampiyon her on uçuşta aynı can torbasıydı (şimdi vurulunca `champ.push` ile kayar, ipe çarpınca ip de vurur; üç çağrının biri DEV'dir).
- ADAMDAN DEV (`w3_gures_dev.gd`): ringdekiler tırmanır (`build`), kafa 1, kollar ve bacaklar ikişer güreşçidir; ikililer oyuncunun görmediği karışımlardan seçilir (`_plan`). Ucundan elle ya da zincirin eldiveniyle tutulur (`grab`), çekilince gerilir, kopar (`pull`, `_tear`), zincire girer. Vurdukça gevşer, parçası düşer (`hit`, `shake`). BİLEK GÜCÜ çabuk koparır, ZAMKLI FORMA zincirin gövdesiyle de tutar.
- Eksilen parça yürüyüşü değiştirir (`_move`): iki bacak yürür, tek bacak zıplar, bacaksız sürünür, yalnız kafa yuvarlanır. Son kalan parça KATALOG'da DEV grubudur (kafa, kol, bacak). 26 sn'de kendi iner, dokunulmazsa ödemez. Coşku onu bekler, SON onu dağıtır.
- İlham: Shadow of the Colossus (tek beden bir yer gibi), Gang Beasts (tut, çek; eleştirisi olan yumuşak kumandadan kaçınıldı: devin duruşu fizik değil hesaptır, tutulan uç hemen fareye gelir). `w3_check test gures` 154; F2 `tarif:adamdev`.
- Ölçüm: robotla 4 dakikada uçan güreşçi ort. 790 (önce 833), üç tohumda net kazanç -%3, yol 2,8-2,9 dk (önce 2,8). Adım 0,30 / 0,54 ms, önce 0,30 / 0,53.

### muze

- Zayıf yanlar: karışım ancak eser alınınca belli oluyordu (şimdi `next_mix()` yakındaki eserin üstüne karışımı yazar, bilinmiyorsa YENİ KARIŞIM!); heykelken yapacak iş yoktu (şimdi halka bakanları sayar, `boo_count()`, kalabalıkta BÖÖ daha uzağa iter); sağ üstteki karışım kutusu haberlerle üst üste biniyordu, uzun kule göstergenin altına giriyordu (kutu kalktı, ad ve dikiş noktaları kulenin üstünde; kule sıkışır).
- TABLONUN İÇİNE (`w3_muze_tablo.gd` kurallar, `w3_muze_firca.gd` boya): duvarda bir tablo canlanır (`open`), 3 eserle atlanır (`enter`). Dünyayı kulenin en üstündeki eser seçer: PORTRE kuru boya (çizgine takılırlar), BÜST mürekkep (donunca dökülür), VAZO kıvrım (donunca her şey döner, çizimler gelir), KLOZET küp (donunca bekçi bölünür). Donunca ağaç olunur.
- Peşindeki bekçiler de girer. Toplanan çizim çıkınca kulede `ink` işaretli gerçek eserdir, yer tutmaz, karışım yapar; içeride kalan bekçiler duvardaki tabloda görünür (`guards`), o tablo çalınınca daha çok öder. 17 sn'de kendi biter, yakalayan yalnız son çizimi siler. Müze o sırada bekler. Ortadaki yuva seçilmez, baş eserin camı yolu keser.
- Fırça: bütün şekiller `fill` ve `stroke`'tan geçer, dört tarz oradadır; `stamp` ve dönüşüm kullanılmaz ki resim çerçeveye küçülebilsin. Manzara üç kare saklanır (`scenery`). İlham: Super Mario 64 tabloları ve Okami'nin fırçası; kaçınılan eleştiri: ana oyundan kopuk yan oda (aynı el, aynı bekçiler, ganimet kuleye döner).
- `w3_check test muze` 198; F2 `tarif:tablo0`-`tablo3`. Robotla 4 dk'da net kazanç ort. 3314 (önce 3088, +%7), kaçan eser 245 (önce 276). Kat hedefi 2,3-2,4 dk (önce 1,8-2,5). Adım 0,38 / 0,50 ms (önce 0,34 / 0,45). İlk tablo robotta 30-40. sn'de.


### ust

- **Zayıftı:** MASAÜSTÜ YANA YATTI herkesi kenara yığıyor, robot 15-20 sn para alamıyordu; kesişim adları üst üste binip okunmuyordu; tuttuğun pencereyi kimin istediği küçük balondan seçilmiyordu.
- **Düzeldi:** olay artık MASAÜSTÜ SALLANIYOR, `tilt` 1,7 sn'de bir yön değiştirir; adlar `_names()` ile en üstte alt alta dizilir; `_partner()` ve `_wants()` eş pencereyi ve isteyenleri gösterir.
- **EKRAN DELİNDİ** (`w3_ust_delik.gd`): ölü pikseli üç ayrı pencere örtünce (`covering`, `triple`) delik açılır, fareyle sürüklenir, yutup büyür (`_eat`), duvar kâğıdı ve çerçeve bükülür (`warp`, `draw_wall`). Sonra arkadaki masaüstü öne geçer (`_other_side`), yutulanlar fışkırır (`_spit`). Çıkanı üç pencerenin bilinen kesişimleri belirler (`lit`); yapışık çift iki kez patlar, evrim çekimi güçlendirir, üç pencere deneyim alır.
- **İlham:** Donut County ve Hole.io (yutup büyüyen delik; süre baskısı ve kaybetme alınmadı), Windowkill (pencere oyuncudur), Gorogoa (deliğin içinden sıradaki resim görünür).
- **Ölçüm** (robot, para/dk, geliştirme %0/%50/%100): önce 47 / 120 / 413 (6 tohum), sonra 43 / 124 / 393 (12 tohum). İlk delik 41-63. sn, 4 dk oyunda 3 delik. Adım süresi (hiz) ölçülmedi. Test: ust 112.

### hece

- Zayıftı: (1) ilk 30 sn tek kelimeyle boş geçiyordu; (2) tam vuruş anı ekranın tepesindeki elmastan okunuyordu; (3) stüdyo hep aynı boş sahneydi. Çözüm: ilk manşet ilk yarım dakikada tamamlanabilir; avucun çevresinde kapanan vuruş halkası; haberdeki eşya sahnede kalır (`props`, son 4).
- MANŞET (`w3_hece_manset.gd`): bazı avlar kelime taşır (`_tag`), KİM + NEYİ + NE YAPTI dolunca haber 5,8 sn sahnede olur. 6 kahraman, 6 eşya, 6 fiil (`_swallow`, `_fly`, `_blast`, `_copy`, `_swell`, `_steal`) = 216. Haber başına en çok 9 av, sonra 26 sn ara; coşkuda durur.
- Tarif bağı: üçüncü kelimeyi kapan söz habere huy verir (KOL ikinci muhabir, BURUN iki köprü, DİL yapışkan zemin, HAP büyük boy); bitince o söz 2 deneyim alır ve yarım söz kalır (`Agiz.reward`).
- İlham: Scribblenauts (kelime gerçek olur). "Hep aynı birkaç kelime kazanır" şikâyetine karşı kelimeler en az görülenden gelir, yeni haber `PAY_NEW` 0,4, tekrar `PAY_OLD` 0,2 öder. Görülenler `progress.shown`'da, yalnız oturum boyunca.
- Ölçüm (tohum 1-3, kat içi kazanç, 60/180/360 sn): önce 74/373/738; sonrası aşağıda. Adım 0,23 ms.
  - hece 1  101.0  441.9  820.7  yol 195. sn
  - hece 2  100.4  437.7  767.5  yol 188. sn
  - hece 3  104.4  416.9  779.6  yol 198. sn
