# World 2 notları (Çöp Kutusu)

Ayrıntı notlarıdır; kurallar ve güncel durum AGENTS.md'dedir. Yeni bilgi gelince günlük gibi sona ekleme, ilgili satırı güncelle.

## Güncel denge

- W2 için 1-4 tohumlarıyla beş diyar ortalama 50,3 dk sürdü (43,0-60,6 dk). Kullanıcı diyarları uzun bulduğu için hedef 45-55 dk'ya çekildi. `PRICE` `[1.18, 13.7, 104.0, 625.0, 3200.0]`, `WAVE_WAIT` 5,5 sn, son diyarın canı 95000. Evrim öncesi ölçüm: 61,9 dk.
- Robot yoğun kanada en az üç kara slopu gelince veya sıra boşalınca İADE kullanır. İmleçle nişan almaz ve Boss için özel olarak beklemez. İnsanla oyun hissi henüz ölçülmedi.

## İlk dakikalar ve kanat savunması

- `TdRaid.plan` tek dalga planını kurar. `TdGame.forecast()` vinç, önizleme ve düşmanlar için aynı sırayı saklar. Hurdalık ilk iki dalgada üç açılış çiftini döndürür. Diğer normal dalgalarda beş saldırı düzeni var. Boss ve fazla mesai, diyar verisindeki sırayı izler. Özel başlangıç grupları `td_raid.gd` içinde, temel diyar tabloları `tools/build_world2.py` içinde.
- `TdDraft` ilk Hurdalık vincine Fan, Token ve Köpekbalığı getirir. Sonraki eller ilk üç dalgada kuleye uyan, sürüyle başa çıkan ve önceki elde bulunmayan seçenekleri arar. İlk katı seçmeden dalgayı başlatma ve kısa kulede bekleyenlerin öteki yana taşması düzeltildi.
- `TdRebound` iki kanada ortak bir İADE hakkı verir. Dört otomatik cevapla dolar. Dolumlar arasında en az 0,91 oyun saniyesi geçer. Kargo, elle atış ve kablo turları sayılmaz. Bir kez savrulan slop tekrar savrulmaz. Yedi kara hedefine kadar değer. Boss hazırlanırken kendi tarafına yapılan İADE hamleyi keser, sonraki saldırı korunur.
- `TdBarricade` ilk kat takıldıktan sonra açılır. Bir dalgada tek kurulum, yanda en çok bir barikat. Zırh iki kat dayanır, Yaylım tek hedefe vurur, Şok alanı sersemletir. Tüketilen kat zincire veya bodruma dönmez. Uçanlar geçer, Boss ezer. `TdChain.autopilot` gücü düşürecek katı önce yoğun kanada kurmayı dener. Haklar ve barikatlar tur sonunda sıfırlanır. Kayıt şeması değişmedi.
- Denetim için APPDATA içinde `sloppy_sim` geçen ayrı bir klasör kullan. `--headless res://tools/td_check.tscn -- test` ile 124 kontrol, `-- denge <tohum> 50 ayrinti` ile tam koşu, aynı komuta `iadesiz` eklenirse robotta İADE kapalı. `res://tools/td_shots.tscn -- <klasör> iade` tuş, fare, siper ve Boss görüntülerini alır. Son argüman `deneme` olursa editör kilidi açıkken ayrı bir ilk tur doğrudan vinçte başlar. Bu pencerede World 2 ilerlemesi diske yazılmaz.

## Halis'in bariyeri (öğretici)

- Sıra: ilk girişte yalnız `halis_giris` filmi -> ilk YENİ TUR'da ders -> asıl tur baştan -> deftere ilk dönüşte `halis_lobi` turu. Halis bariyerde tanışılmadan defterde görünmez (`_known`). `cleared == 0` olan eski kayıtlar da dersi bir kez görür.
- `td_lesson.gd` (düğüm "Lesson"): baskın, "DURUN", bariyer, 10 basamak (sıra, elle prompt, evrim, Sv.3, denk, element, kaynaşma, barikat, İADE, son prova), dağılış. Gerçek TdGame mekanikleriyle çalışır; `TdGame.sandbox` açıkken dalga gelmez, kule yıkılmaz, `progress` geçici bir TdProgress'tir. `_clean()` her çıkışta gerçek kaydı geri koyar.
- Yeni basamak = td_lines.gd `LESSON` satırı + `_done()` koşulu + `TOUGH` canı; okun yeri `_guide()` / `_home()`. Kat atılır ya da kaybolursa basamak kendini yeniden kurar.
- `td_dome.gd` yalnız çizimdir: petekli kabuk, çatlaklar, dışarıdaki sloplar, Halis'in bozuk dünyası. `td_halis_talk.gd` bittekin_tour.gd'yi Halis'e çevirir; ders ve `td_tour.gd` ondan türer. bittekin_tour.gd değişirse üçü birlikte denenir.
- KATALOG oyunu durdurduğu için `td_tour.gd` duraklamada da işler; `TdIndexUI.guided` açıkken tuşlar onundur.
- Denetim: td_shots `ders`, `ders2`, `lobi` (robot yalnız okun gösterdiği yere basar; üçü ayrı süreçte aynı anda 50 saniye). Eski kayıtsız araçlar Halis'i `Lesson.muted` ile susturur.

## Elementler ve kaynaşma

- `TdSpells` (td_spells.gd) hepsini yönetir: 6 element katı rezistans (ateş), damacana (su), aku (elektrik), dondurucu (soğuk), asit, miknatis (çekim). Her tura üçü düşer (`DECKS`); ilk tur hep ateş, su, elektrik.
- ISITMA: element katı, üstündeki ilk silaha kendi elementini verir (`pulse.charm`, Disket'in cevabına da geçer). Destek katları atlanır.
- TEPKİME: su + elektrik ÇARPILDI, su + soğuk BUZ KESTİ, ateş + soğuk ÇATLADI (ağır düşmanın canına ve zırhına), ateş + su BUHARLAŞTI, ateş + asit ZEHİRLİ ALEV, elektrik + asit PİL PATLADI. Yanan varil de alevi bulaştırır. Aynı söz 0,8 sn içinde bir kez yazılır (`_shouts`).
- KAYNAŞMA: üst üste iki farklı element arasındaki + düğmesi ikisini tek kata çevirir (9 kat, sıra fark etmez, vinçten çıkmaz). Tarifler `TdProgress.recipes` içinde saklanır, ilk bulunuş Hurda verir.
- HEDEF: sol alttaki düğme ya da tekerlek kulenin önceliğini, kata sağ tık yalnız o katınkini değiştirir (yakın, büyücü, tank, kalabalık).
- Düşmanlar: havan, buyucu, kaynakci, ayna, varil, termos (zırhlı tank). Atışlar `TdThreats`'tedir; uçan mermiye tıklayınca düşer. Zırhı asit tamamen, ateş kısmen açar.
- `spell_mult()` element hasarını en iyi hasar kartıyla büyütür; yoksa son diyarlarda payı sıfıra iner.
- Çizim: tools/cast2_elements.py (tools/build_cast2.py kullanır). Yeni kat ya da düşman verisi resimsiz bırakılırsa vinç çöker; td_check `test` eksik resmi yakalar.
- Ölçü: kartsız Sv.1 kule, iki tank, 40 sn: düz kule canın %28'ini, element dizilişi %68'ini alır. Denetim: td_check `test`, td_shots `element`. `olaylar` bölümünü ad listesiyle gruplara böl; tek başına 5 dakikayı bulur.

## Evrim, özel madde ve son kaynaşma

- EVRİM = seviye. Sv.2 katın kendi elementini saldırısına katar, Sv.3 saldırının kendisini değiştirir (bumerang terlik, hortum, gayzer, delen ışın...). Metinler ve elementler build_world2.py `EVOS`; ad ve iş her yerde `title_at(level)` / `role_at(level)` ile okunur. Element katları evrilmez.
- Evrimli vuran kat iki element taşıyabilir ("rezistans+aku"); `TdSpells.touch` `+`'dan böler, renk `TdMatter.tint_of` ile alınır (`floor_of(element).tint` birleşik elementte çöker). Evrimli destek elementini üstündeki silaha verir.
- KAYNAŞMA: ikisi de Sv.2 olan iki farklı kat 14 özel maddeden birine iner (`MATTERS`). SON KAYNAŞMA: kaynaşmış herhangi iki kat (9 element + 14 madde) damarına göre (VURAN, SAÇAN, DAYANAN) 6 sondan birine iner. Tarif tek yerde: `TdSpells.blend`; seviye şartı `seam`'de.
- `TdMatter` (td_matter.gd): yol alan saldırılar (`Flyer`: BOOM, PIERCE, TWIST, HOLE, FALL), kaynaşmışların işi (`cast`), kalkan ve diken. Saldırı gücü değişirse `CROWD`, `EVOLVED`, `JABS` ve TdChain de değişir.
- KALKAN zamanla takılır (`SHIELD_EVERY`), prompt ya da tıklama hızlandırmaz, katta en çok 3 durur, sağdaki pembe rozetle gösterilir. Eskisi her prompt'ta yığılıp katı maviye boyuyordu; katın üstünü boyama, canı ve elektrik parıltısı görünmez olur.
- Tank kurmak: kat canı kartları DAYANAN katları sert de vurdurur (`bulk`), Kütük ısıranı yakar, Selfie kalkanı kırılınca yansıtır. Zırh artık vuruşun en az %35'ini geçirir (eskisi %25).
- KATALOG (td_index_ui.gd): defterden ve duraklatma menüsünden açılır; evrim, kaynaşma, son kaynaşma, denkler, hazır kuleler, işaretlerin anlamı. Kuleler ve işaretler td_lines.gd `BUILDS` ve `SIGNS`. Görülenler `TdProgress.evos` ve `recipes`.
- KATALOG düğmesi defterin sağ üstündedir, SİNEMA YENİ TUR'un üstünde. Anlatımı aşağıdaki "Halis'in bariyeri" bölümündedir.
- Çizim: tools/cast2_evo.py. Denetim: td_check `evrim` (KATALOG'daki altı kulenin gerçekten işe yaradığını da dener), td_shots `katalog` ve `evrim`. td_check `test` = `kural` + `buyu` + `evrim`; üçü ayrı pencerede aynı anda koşunca 25 saniye sürer.

## Temel

- Görev 46-47 (World 2'nin temeli; oynanışı Görev 49'dadır): scenes/world2.tscn, scripts/td/, `w2_*` sprite sayfaları (tools/build_cast2.py), ayrı kayıt `user://sloppy_world2.json` (`TdProgress`; KAYDI SIFIRLA onu da siler), Hurda ve Çip paraları, 5 diyar ve Boss'ları.
- Görev 49 (World 2, ÇÖP KUTUSU): Ortada tek kule, iki yanda geçici barikat yerleri var. Tasarım docs/world2_tasarim.md. Vinç üç kat getirir -> kat istenen araya yapıştırılır (aynı iki kat birleşir) -> PROMPT alttan girip her katta büyür ve onu çalıştırır -> tepede Disket CEVAP atar. Sloplar yığılıp katları ısırır, kırılanın üstü çöker. DEVRİL kuleyi silah yapar.
  - Bütün sayılar tools/build_world2.py tablolarındadır (FLOORS 33 + MATTERS 20, ENEMIES, BOARDS, CARDS 109); `python -X utf8 tools/build_world2.py` ile üret, resources/td/ altını elle düzenleme. Kartın etkisi `progress.total/mult/has` ile okunur; okunmayan etkiyi td_check `test` yakalar.
  - Kod: td_game.gd (tur, vinç, prompt `_act()`, ısırma, Boss, girdi), td_floor.gd (kat), td_chain.gd (aynı işin hesabı: yerleştirme önizlemesi, HUD şeridi, simülasyon robotu), td_enemy.gd (yürü/yığıl/fırla), td_sky.gd, td_hud_ui.gd. `_act()` değişirse TdChain de değişmeli; td_check tahmini gerçek hasarla karşılaştırır.
  - Dengeyi ayakta tutan kural: destek katları (`TdGame.GANG`) vurmaz, tekrarı/övgüyü harcamaz ve AYNI DESTEK ÜST ÜSTE BİNMEZ (en güçlüsü sayılır; tekrar en çok `MOST_AGAIN`). Çarpan yığılınca oyun tek kata iniyordu.
  - `PATIENCE` ve `STUN_REST` turun kilitlenmesini önler. `int("6@1.2")` Godot'ta 61'dir; dalga adedi yalnızca `_count_of()` ile okunur. Silinmiş düşman tipli lambda'ya verilince oyun çöker: listeyi önce `is_instance_valid` ile, tipsiz ele. `_draw` içinde `load()` edilip bırakılan doku beyaz çıkar, üyede tut.
  - Anlatıcı HALİS NASYON (Ana Model'in çöpe atılmış ilk sürümü): td_guide_ui.gd, bittekin_ui.gd'den türer ve yalnız kancaları (`_title`, `_paint_hero`, `_voice`, `_words`...) değiştirir; `b:` ile başlayan satırı Bittekin söyler. Çizim halis_art.gd (`HalisArt`, BittekinArt ile aynı kapılar) + tools/build_halis.py, sinir krizi td_sorry.gd, filmi td_flashback.gd (`OWN`), sesler `halis_*`. bittekin_ui.gd ya da skill_tree_ui.gd değişince iki dünya da denenmeli.
  - Manzara: tools/build_sky.py (sky_/near_), build_lift.py, ortak motor pixel_scene.py. Resim mantık ölçüsünün 1.5 katıdır, her yandan 10 pay vardır.
  - Denetim: `--headless res://tools/td_check.tscn -- test`, `-- denge <tohum> 45 [hp=.. artis=.. hurda=.. fiyat=..]` (dosyaya yazmadan dener), `-- sira <diyar> <Hurda>` (kat sırası fark ediyor mu). Ekran ve gerçek tıklama: td_shots.tscn `-- <klasör> [defter,oyun,diyarlar,olaylar,halis,film | gecis] [olay adları]` (`olaylar` ile `film`i ayrı süreçte koş, her biri 1-2 dk). İkisinde de APPDATA `sloppy_sim` içeren klasöre yönlendirilir. Güncel ölçüm bu dosyanın başındadır.

## Denk katlar ve Boss numaraları

- Görev 53 (World 2 derinliği): DENK KATLAR = 24 ikili (alt+üst sırası önemli), prompt ikiliden geçerken +%20 büyür; veri `COMBOS` (build_world2.py) -> resources/td/combos, `TdGame.combo_at`, bulunanlar `TdProgress.combos`'a kaydolur ve ilk bulunuş Hurda verir. `TdChain.power_of` aynı çarpanı uygular, biri değişirse öbürü de değişmeli. DİYAR OLAYLARI = `EVENTS`; 4. ve 7. dalgada 14 sn sürer (`EVENT_WAVES`, `start_event`, `_tick_event`): yagmur, camur, kesinti, kum, guncelleme. F1'de OLAY BAŞLAT. BOSS NUMARALARI = `TdEnemy.TRICKS`, yalnız öfkeliyken, iki hamlede bir: yut (katı ağzına alır, %8 can gidince ya da 9 sn'de geri verir), yayin (8 slopa 3 vuruşluk kalkan), ters (kule 7 sn ters döner), cokus (6 sn elektrik kesintisi); Ana Model hepsini kullanır. Numaralar hiçbir katı kalıcı silmez.

## Olaylar

- Görev 64 (World 2 olayları): Eskiden 5, şimdi 26 olay var: diyar başına 4 + 6 ortak. Her turda 3., 6. ve 8. dalgada gelir, önce afiş, sonda fiş çıkar; turda tekrar yok, son turun üçü elenir (`TdEvents.pick`, geçmiş `TdProgress.events`).
  - Yeni olay = tools/build_world2.py `EVENTS` satırı + scripts/td/events/ içinde `TdEvent` sınıfı + `TdEvents.KINDS`; çizimi tools/build_events2.py. `td_check -- test` hepsini oynatır, `td_check -- olay 20` robotun başarı oranını ölçer. F1 OLAY BAŞLAT listeden seçtirir.
  - Olay sürerken ekranın üst ortası afiş ve talimatındır; oraya başka yazı koyma (büyük cevap sayısı bu yüzden Disket'in yanına kayar).
  - World 2 "temizlik" filmiyle açılır, Ana Model silinince kapak açılır (td_result_ui.gd `_paint_lid`), defterde MASAÜSTÜNE ÇIK düğmesi World 3'e geçirir.

## Kaçak bodrum ve sonsuz döngü (Görev 73)

- Halis bodrumu ve kabloyu kartı alınınca anlatır (td_lines.gd `halis_bodrum`, `halis_kablo`; koşullar td_guide_ui.gd `_pending`). Yeni mekanik = TOPICS konusu + oradaki listeye bir satır.
- Görev 73: W2 KAÇAK BODRUM (`TdCellar`, td_cellar.gd; kart `bodrum`): yıkılan kat kök olur, prompt kuleye girmeden onlardan geçer. `TdChain.power_of` aynı sırayı ayrıca hesaplar, ikisi birlikte değişmeli.
- Görev 73: W2 SONSUZ DÖNGÜ (`TdLoop`, td_loop.gd; kart `kablo`): iki kat arasına kablo; prompt döner, büyür, ısıtır; fiş çekilince tek CEVAP, 8. turda SİGORTA. Isı kulenin CANIDIR: kablonun ısısı ödünçtür (`_lent`), zamanında çekince geri iner. Kalıcı yapılırsa kart zarar verir (W2 59 yerine 68 dk sürüyordu). Döngü öbür prompt'ları durdurmaz.
- Denetim: td_shots.tscn `kablo`, td_check `test`. Ölçüm: td_check `denge <tohum> 60 sade` yeni özellikleri kapatıp karşılaştırır.

## Eski ölçümler (yalnız kıyas için)

- Görev 73'te dört tohum ortalama 54,9 dk sürdü. Yeni kartlar kapalıyken süre 59,5 dk oldu.
- Görev 54: World 2 55-63 dk, 15-21 tur (4 tohum).
- Görev 64: 8 tohumda ortalama 58.7 dk (48.7-65.1, hedef 55-65); ayar kolu `PRICE`. Zorluk yalnız robotla ölçüldü, insan denemesi bekliyor.
