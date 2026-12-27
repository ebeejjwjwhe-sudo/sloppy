# World 3 notları (Masaüstü Avı)

Ayrıntı notlarıdır; kurallar ve güncel durum AGENTS.md'dedir. Yeni bilgi gelince günlük gibi sona ekleme, ilgili satırı güncelle.

Durum: docs/world3_durum.md, tasarım: docs/world3_tasarim.md, sıradaki 12 kat, 18 yedek ve 3 Boss için [ilk seçim](../world3_secim.md) ve [Codex seçimi](../world3_kat_secimi.md). İki önerinin ortak altı oyunu Codex seçiminde listeleniyor.

## Yeni düzen: 15 kat, 15 ayrı oyun (26.12.2026, 8-15. katlar 27-28.12.2026)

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
| 9 | beyan | BEYAN ESASTIR | kaşe bas, kâğıttaki gerçek olsun; düşen uzvu sıradakine tak | PUL | yok (8 gibi) |
| 10 | asfalt | AKORDİYON ASFALT | basılı tut yolu katla, bırak, trafiği uçur | JANT | yok (8 gibi) |
| 11 | hece | HECE HACZİ | avı göster, basılı tut, kol değince bırak; heceler birleşip kelime olur | HECE | yok (8 gibi) |
| 12 | gulle | BULDOK GÜLLESİ | köpeği geri çek, bırak; uçarken basılı tut, tasma direğe dolansın | KEMİK | yok (8 gibi) |
| 13 | ust | ÜST ÜSTE | pencereyi sürükle, öbürüyle kesiştir; canlılar kesişimin rengini ve biçimini ister | PİKSEL | yok (8 gibi) |
| 14 | ameliyat | ÇİFT TIK AMELİYATI | hastanın organına çift tıkla, imlecin o olsun; içindeki parçaları kenardan dışarı at | HAP | yok (8 gibi) |
| 15 | korku | SEN BAK BEN KORKAYIM | yaratığı tut, görüntüsünü bir odaya bırak; kendini gören ters yöne kaçar | PİL | yok (8 gibi) |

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
  - **Yeni bir şey ekleyince `NEWS`'in başına satır yaz** (üstteki SON EKLENEN kutusu ve GÖSTER düğmesi). Yeni olay `EVENTS`'e girince panelde kendiliğinden çıkar (en çok 16). Test `_test_dene`, gerçek tıklama `w3_shots -- <klasör> dene`.
  - Fişten önceki kayıt `_restore_jobs()` ile çevrilir: geçilmiş katın ilk 5 işi bitmiş, dizilmiş basamak kadar iş yapılmış sayılır.
- **UCUBE geliştirme:** `kind: "u"`, bedeli `bad`, sayaç dolmadan görünmüyorsa `need`. Her katta 6 tane.
- **KOMBO:** `COMBOS` satırındaki iki geliştirme alınınca açılır; `b` başka kattan olabilir ("kuzu:guc"). **BAKİ KOMBO:** `BAKI[form].need` alınmış ve o form giyilmişse. Yeni açılanı `fresh_combos()` bildirir, ekranda damga ve Buldok'un sözü çıkar.
- **FARKLI KAYDET:** 7 kural, 98 karışım (kuralı olmayan 8-15. katlarda yedişer tane); her katın `RULES` tablosu kuralın orada ne yaptığını yazar, kod `rule("...")` ile sorar. İkinci odaya ilk girişte Buldok odadaki dosyayı, boş yuvayı ve RAM'i göstererek anlatır (`kopya_ders`, 9 satır, w3_ders_ui.gd `_outside`), SİNEMA'dan yeniden izlenir.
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
- **BEYAN ESASTIR (27.12.2026, Codex; w3_kat_beyan.gd, w3_beyan_kase.gd, w3_beyan_cizim.gd):** 9. kat. Oynanış, tarifler ve ilham: docs/gorevler/beyan_esastir_rapor.md.
  - Kaşe takımı `W3Progress.kase`de; her onayda ve emsal inince `_keep()` yazar, `begin()` okur, bozuksa baştan kurulur. Kazanç çarpanı `PAY` (0,07; Codex 1 yazmıştı, tam oyunda 4 saniyede bir alım çıkıyordu). Süren olay `_event`dedir, F2 denetimi oraya bakar.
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
  - **Yeni Boss eklemek:** `W3Progress.DEEP`'e satır, `kat/w3_kat_<id>.gd` (`extends W3KatBoss`), `w3_lines.gd`'ye `cikti_`, `kat_`, `yendi_` satırları. Oda, F2 paneli, müzik ve kayıt listeden okur; `w3_surface.gd` `_draw_deep` içinde her Boss'un kendi resmi vardır (duzelt: `draw_desk`). Çizim dosyası `w3_basyapit_cizim.gd`'den türeyebilir: kalp, konuşma, zarar çerçevesi oradan gelir.
- **Üçüncü Boss, OTOMATİK DÜZELTME** (27.12.2026): Hece Haczi'nin fişi yolu açınca odada kürsü belirir. İlham: Lewis Carroll'ın Doublets bulmacası (her adımda bir harf), Cryptmaster (harflerle dövüş).
  - Boss kelime atar, kelime neyse öyle saldırır (`bad`: at, kovala, dus, dalga, kur, tuzak, don). Kelimeye tıkla: cepteki 4 harften uyanı oturur, yeni kelime senin olur ve işini yapar (`good`, 10 çeşit). Düşen harf cebe girer. Sağ tık ya da 1-4 harf seçer. Üstüne gelince zaman yavaşlar (odak 2,6 sn).
  - Gitmeden (1 sn) bir harf daha değişirse ZİNCİR (+%50, en çok x5). 6 sn içinde iki uygun kelime DEYİM olur (`PAIRS`, 10 tane). Yeni kelime x1,3, son dörtte olan x0,55. Bulunan kelimeler `progress.sozcuk`'a yazılır; 14, 28 ve 41 kelimede bu Boss'ta birer kalp.
  - Formlar: KİBAR HOCA, KOCA EDİTÖR (kelimeni kırmızı kalemle geri çevirir; dördüncü uzanışta kalemi kırılır, sersemler), SÖZLÜK ÇÖKTÜ (harf kusar, yarım kelime, Disket'i MİSKET yapar). Geçişte yakasındaki HOCA yazısının H'si KOCA olur, sonra dört harf sökülür. 14 saldırı, üçer basamak.
  - `_feed` bozulan kelimenin yerine 0,45 sn'de yenisini getirir; `_pick` cepteki harflerden birine uyan kelime seçer, 7 sn'de bir altın harf düşer. Oyuncu Boss'u fakirleştiremez, elinde uyan harf kalmaz diye de takılmaz.
  - Son: SİSTEM DİSKETİ SİLER cümlesinde iki kelimeye tıklanır, DİSKET SİSTEMİ SİLER olur. Ödül: gelir x1,5, cümle odada çerçevede.
  - Dosyalar: `w3_kat_duzelt.gd` kurallar, `w3_duzelt_sozluk.gd` 41 kelime (sırası resim sırasıdır), `w3_duzelt_soz.gd`, `w3_duzelt_cizim.gd`; resimler `tools/build_duzelt.py`. Kelime eklerken: tek harfle başka bir kelimeye varmalı (test bakar).
  - Ölçüm (robot, 4 tohum): 172-197 sn, 5-11 darbe (kalp 6, yenilen formdan sürer). BAŞYAPIT 100-106 sn, 2-4 darbe. Deneme: `w3_deep_test duzelt kural | bot | canli | resim`.
  - Kendi müziği ve sesi yok, eldeki Boss parçaları çalar.
- **Kayıt sürümü 2:** eski kayıtta yalnız kılık, iz, Baki tanışması, form ve hatıra kalır, kuyu baştan başlar; eski dosya `user://sloppy_world3_eski.json` olarak saklanır.

## Güncel denge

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
- Sahte 3B yarış: basılı tutunca yol önünde katlanır (`FOLD_TIME`), bırakınca dalga trafiği uçurur. Az katla uçanın altından geçilir, çok katla hurda kamyonu ve zeplin vurulur. Sağ tık korna. 5 rakip, 2 tur.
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
