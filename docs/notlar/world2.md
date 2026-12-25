# World 2 notları (Çöp Kutusu)

Ayrıntı notlarıdır; kurallar ve güncel durum AGENTS.md'dedir. Yeni bilgi gelince günlük gibi sona ekleme, ilgili satırı güncelle.

## Güncel denge

- W2 4 tohum ort. 54.9 dk (yeni kartsız 59.5). Görev 73, robotla. Hedef 55-65 dk, ayar kolu `PRICE`.

## Temel

- Görev 46-47 (World 2'nin temeli; oynanışı Görev 49'dadır): scenes/world2.tscn, scripts/td/, `w2_*` sprite sayfaları (tools/build_cast2.py), ayrı kayıt `user://sloppy_world2.json` (`TdProgress`; KAYDI SIFIRLA onu da siler), Hurda ve Çip paraları, 5 diyar ve Boss'ları.
- Görev 49 (World 2, ÇÖP KUTUSU: KAPAĞA ÇIKAN KULE): Yol, soket, menzil yok; ortada tek kule var. Tasarım docs/world2_tasarim.md. Vinç üç kat getirir -> kat istenen araya yapıştırılır (aynı iki kat birleşir) -> PROMPT alttan girip her katta büyür ve onu çalıştırır -> tepede Disket CEVAP atar. Sloplar yığılıp katları ısırır, kırılanın üstü çöker; DEVRİL kuleyi silah yapar.
  - Bütün sayılar tools/build_world2.py tablolarındadır (FLOORS 18, ENEMIES, BOARDS, CARDS 109); `python -X utf8 tools/build_world2.py` ile üret, resources/td/ altını elle düzenleme. Kartın etkisi `progress.total/mult/has` ile okunur; okunmayan etkiyi td_check `test` yakalar.
  - Kod: td_game.gd (tur, vinç, prompt `_act()`, ısırma, Boss, girdi), td_floor.gd (kat), td_chain.gd (aynı işin hesabı: yerleştirme önizlemesi, HUD şeridi, simülasyon robotu), td_enemy.gd (yürü/yığıl/fırla), td_sky.gd, td_hud_ui.gd. `_act()` değişirse TdChain de değişmeli; td_check tahmini gerçek hasarla karşılaştırır.
  - Dengeyi ayakta tutan kural: destek katları (`TdGame.GANG`) vurmaz, tekrarı/övgüyü harcamaz ve AYNI DESTEK ÜST ÜSTE BİNMEZ (en güçlüsü sayılır; tekrar en çok `MOST_AGAIN`). Çarpan yığılınca oyun tek kata iniyordu.
  - `PATIENCE` ve `STUN_REST` turun kilitlenmesini önler. `int("6@1.2")` Godot'ta 61'dir; dalga adedi yalnızca `_count_of()` ile okunur. Silinmiş düşman tipli lambda'ya verilince oyun çöker: listeyi önce `is_instance_valid` ile, tipsiz ele. `_draw` içinde `load()` edilip bırakılan doku beyaz çıkar, üyede tut.
  - Anlatıcı HALİS NASYON (Ana Model'in çöpe atılmış ilk sürümü): td_guide_ui.gd, bittekin_ui.gd'den türer ve yalnız kancaları (`_title`, `_paint_hero`, `_voice`, `_words`...) değiştirir; `b:` ile başlayan satırı Bittekin söyler. Çizim halis_art.gd (`HalisArt`, BittekinArt ile aynı kapılar) + tools/build_halis.py, sinir krizi td_sorry.gd, filmi td_flashback.gd (`OWN`), sesler `halis_*`. bittekin_ui.gd ya da skill_tree_ui.gd değişince iki dünya da denenmeli.
  - Manzara: tools/build_sky.py (sky_/near_), build_lift.py, ortak motor pixel_scene.py. Resim mantık ölçüsünün 1.5 katıdır, her yandan 10 pay vardır.
  - Denetim: `--headless res://tools/td_check.tscn -- test`, `-- denge <tohum> 45 [hp=.. artis=.. hurda=.. fiyat=..]` (dosyaya yazmadan dener), `-- sira <diyar> <Hurda>` (kat sırası fark ediyor mu). Ekran ve gerçek tıklama: td_shots.tscn `-- <klasör> [defter,oyun,diyarlar,olaylar,halis,film | gecis] [olay adları]` (`olaylar` ile `film`i ayrı süreçte koş, her biri 1-2 dk). İkisinde de APPDATA `sloppy_sim` içeren klasöre yönlendirilir. Güncel ölçüm bu dosyanın başındadır.

## Denk katlar ve Boss numaraları

- Görev 53 (World 2 derinliği): DENK KATLAR = 14 ikili (alt+üst sırası önemli), prompt ikiliden geçerken +%20 büyür; veri `COMBOS` (build_world2.py) -> resources/td/combos, `TdGame.combo_at`, bulunanlar `TdProgress.combos`'a kaydolur ve ilk bulunuş Hurda verir. `TdChain.power_of` aynı çarpanı uygular, biri değişirse öbürü de değişmeli. DİYAR OLAYLARI = `EVENTS`; 4. ve 7. dalgada 14 sn sürer (`EVENT_WAVES`, `start_event`, `_tick_event`): yagmur, camur, kesinti, kum, guncelleme. F1'de OLAY BAŞLAT. BOSS NUMARALARI = `TdEnemy.TRICKS`, yalnız öfkeliyken, iki hamlede bir: yut (katı ağzına alır, %8 can gidince ya da 9 sn'de geri verir), yayin (8 slopa 3 vuruşluk kalkan), ters (kule 7 sn ters döner), cokus (6 sn elektrik kesintisi); Ana Model hepsini kullanır. Numaralar hiçbir katı kalıcı silmez.

## Olaylar

- Görev 64 (World 2 olayları): Eskiden 5, şimdi 26 olay var: diyar başına 4 + 6 ortak. Her turda 3., 6. ve 8. dalgada gelir, önce afiş, sonda fiş çıkar; turda tekrar yok, son turun üçü elenir (`TdEvents.pick`, geçmiş `TdProgress.events`).
  - Yeni olay = tools/build_world2.py `EVENTS` satırı + scripts/td/events/ içinde `TdEvent` sınıfı + `TdEvents.KINDS`; çizimi tools/build_events2.py. `td_check -- test` hepsini oynatır, `td_check -- olay 20` robotun başarı oranını ölçer. F1 OLAY BAŞLAT listeden seçtirir.
  - Olay sürerken ekranın üst ortası afiş ve talimatındır; oraya başka yazı koyma (büyük cevap sayısı bu yüzden Disket'in yanına kayar).
  - World 2 "temizlik" filmiyle açılır, Ana Model silinince kapak açılır (td_result_ui.gd `_paint_lid`), defterde MASAÜSTÜNE ÇIK düğmesi World 3'e geçirir.

## Kaçak bodrum ve sonsuz döngü (Görev 73)

- Halis üç mekaniği de açılınca anlatır (td_lines.gd `halis_denk`, `halis_bodrum`, `halis_kablo`; koşullar td_guide_ui.gd `_pending`). Yeni mekanik = TOPICS konusu + oradaki listeye bir satır.
- Görev 73: W2 KAÇAK BODRUM (`TdCellar`, td_cellar.gd; kart `bodrum`): yıkılan kat kök olur, prompt kuleye girmeden onlardan geçer. `TdChain.power_of` aynı sırayı ayrıca hesaplar, ikisi birlikte değişmeli.
- Görev 73: W2 SONSUZ DÖNGÜ (`TdLoop`, td_loop.gd; kart `kablo`): iki kat arasına kablo; prompt döner, büyür, ısıtır; fiş çekilince tek CEVAP, 8. turda SİGORTA. Isı kulenin CANIDIR: kablonun ısısı ödünçtür (`_lent`), zamanında çekince geri iner. Kalıcı yapılırsa kart zarar verir (W2 59 yerine 68 dk sürüyordu). Döngü öbür prompt'ları durdurmaz.
- Denetim: td_shots.tscn `kablo`, td_check `test`. Ölçüm: td_check `denge <tohum> 60 sade` yeni özellikleri kapatıp karşılaştırır.

## Eski ölçümler (yalnız kıyas için)

- Görev 54: World 2 55-63 dk, 15-21 tur (4 tohum).
- Görev 64: 8 tohumda ortalama 58.7 dk (48.7-65.1, hedef 55-65); ayar kolu `PRICE`. Zorluk yalnız robotla ölçüldü, insan denemesi bekliyor.
