# World 3 notları (Masaüstü Avı)

Ayrıntı notlarıdır; kurallar ve güncel durum AGENTS.md'dedir. Yeni bilgi gelince günlük gibi sona ekleme, ilgili satırı güncelle.

Durum: docs/world3_durum.md, tasarım: docs/world3_tasarim.md.

## Güncel denge

- Robotla ilk Boss'a kadar 26-28 dk, alt dört oda 25-27 dk (Görev 70). Görev 72'nin karışımları ve düzelen BÜYÜK SÜRÜM ile yeniden koşulmadı.

## İlk parça

- Görev 65 (World 3 MASAÜSTÜ AVI, ilk oynanır parça): "kapak" filmi -> Buldok -> 4 oda (Otlak, Bahçe, Şelale, Zip Mağarası) -> FARKLI KAYDET ile 12 karışım -> kapak -> Boss ÜCRETSİZ_FULL_KURULUM.EXE. Sahne scenes/world3.tscn, kod scripts/w3/, kayıt `user://sloppy_world3.json`, durum docs/world3_durum.md.
  - Veri tools/build_world3.py (`veri` | `resim` | tek resim adı), karakterler tools/build_cast3.py; resources/w3 ve assets/sprites/w3 elle düzenlenmez. Yeni kural = `W3Rules.LIST` satırı + odalarda `_kural_olay` işlevi. Süre ayarı: build_world3.py `ROOMS`, `W3Progress.HATCH_COST`.
  - Duvar kâğıdı Disket'in çalınan altı bacaklı kedisidir, altında "çizen: ANA MODEL" yazar (filmlerle aynı çizgi).
  - W3Game kaydı girişte hemen yazar: `_on_save_wiped` silinmeyi dosyanın yokluğundan anlar, dosya yoksa oyuncuyu ana menüye atardı.
  - Denetim: `--headless res://tools/w3_check.tscn -- test` ve `-- denge <tohum>`; `res://tools/w3_shots.tscn -- <klasör> [canli | karisim | sinema | sahne adları]`. Ölen av ancak kareler arasında silinir, bu hataları yalnız `canli`/`karisim` görür. World 2 <-> 3 geçişi td_shots `gecis` içindedir.

## Sesler ve simgeler

- Görev 66 (World 3 sesleri ve kart simgeleri): 44 ses tools/build_sfx3.py (`python -X utf8 tools/build_sfx3.py [ad...]`), üç eski konsol kanalıyla yazılır: `pulse` kare dalga, `tri` basamaklı üçgen, `lfsr` gürültü; hayvan ağzı `mouth`. Yükseklik eşittir, oyundaki dB `W3Audio.DB`'dedir. Yeni ses = fonksiyon + `NAMES` + `DB` satırı.
  - 27 kart simgesi tools/build_icons.py `TREE3` (yalnız onları üret: `python -X utf8 tools/build_icons.py w3/icons`), dosya adı kart kimliğidir. Yeni ses, kart ve simgeden sonra Godot `--import` gerekir; eksik kalanı w3_check `test` yakalar.
- 4. kat sesleri (25.12.2026): 26 ses tools/build_sfx_kat4.py ile üretilir (`python -X utf8 tools/build_sfx_kat4.py`, `numpy` ister; ötekiler istemez), dB `W3Audio.DB`'dedir. Tarif: Masaüstü KAT4_SES_VE_KARTLAR.md; oradaki 15 kart bilerek EKLENMEDİ.
  - `W3Room.coin_voice()` ödül paralarının sesini seçer (yalnız bant ve cakisma doldurur). `W3Audio.HUSHED` sesleri büyük sürüm çalarken susar. `ray_kay` aralığı perdeye bölünür, yoksa hızlı rayda sessizlik kalır.
  - BÜYÜK SÜRÜM önceden hiç patlamıyordu (`data.center()` diye işlev yok, w3_bant.gd); düzeltildi. Yani "bant" 2. tezgâhı dolunca artık gerçekten 3 kat hasar verir, denge robotu bununla yeniden koşulmadı.
  - Denetim: w3_check `_test_kat4_sounds` her olayın sesini dinler. İnsan kulağı onayı bekliyor.

## Parkur ve tezgâhlar (Görev 67)

- Görev 67: World 3 artık parkur incremental'dır. Her odanın uzak duvarındaki kapı bir parkura çıkar (w3_tracks.gd veri, w3_track.gd kural, w3_track_view.gd çizim). İlk tur yeni hareket (duvar, çift zıplama, atılma, turbo) ve bir "SEN - Kopya" kazandırır; kopyalar en iyi turunu koşup para basar, kafalarına basılınca zıplatır. Alt basamaklar o odanın parkuru bitmeden kazılmaz (`dig_block()`).
- Görev 67: Basmalı tezgâhlar parkurun başındadır (w3_stand.gd, kural W3Room.tick_pads): tabelada resim, ad, fiyat; yanına gelince "şimdi > sonra" kartı; `W3Progress.advice` en kârlısını "BUNU AL" ile gösterir. Üstünde durmak ya da üstüne zıplamak alır, koşup geçmek almaz.
- Görev 67: Parkur ölçüsü ya da oyuncu hızı değişirse dördünü de yeniden kanıtla: `--headless res://tools/w3_track_bot.tscn -- <0-3> [altin]` (gerçek fizikle bitirir). Robotun süreleri 15.1 / 9.9 / 15.7 / 11.3 sn, madalya süreleri `times` bunlara göre seçildi.
- Görev 67: Gerçek tuşlarla canlı koşu ve kare süresi: w3_shots.tscn `pist` (~7 ms). shots.tscn `opening` tıklaması çok sayıda test aynı anda açılırsa kaçar, onu tek koş. Denge robotu parkuru zıplamaz, tahmini insan süresi bekler; insan denemesi bekliyor.

## 3. ve 4. kat

- Görev 70 (World 3'ün 3. ve 4. katı, gardırop, yeni sesler ve kartlar oyuna bağlandı): Boss yenilince arenanın zemini açılır, merdiven ikinci kuyuya iner. Sıra: 4 oda -> kapak -> Boss -> Galeri, Tuval (`C:\Resimlerim`) -> Güncelleme Bandı, Çakışma Arenası (`C:\Program Dosyaları`).
  - `W3Progress.COINS` = 8 (oda ve para sayısı), `HATCH_ROOMS` = 4 (Boss'tan önceki odalar), `below_open()` ikinci kuyu açık mı, `steps_above(n)` / `leg_steps(i)` basamak hesabı. Dört odalı eski kayıt olduğu gibi açılır. Yeni oda = build_world3.py `ROOMS` + `BOARDS` satırı, `W3Game._room_script`, `W3Tracks.LIST`, `W3Rules.MIXES`, `W3Lines` (kapi_<id>, <id>, hareket_<ödül>), w3_stand `GOODS`, w3_room_view `LAMPS`, w3_weather `KINDS`.
  - Oda kuralları: w3_galeri.gd (portre bakınca poz verir, sırtını dönünce sarkar ve 2.5 kat eder), w3_tuval.gd (taslak kendini tamamlar, silgi canavarı onu yer ve değerlenir), w3_bant.gd (numara sırasıyla kesince zincir), w3_cakisma.gd (iki takım dövüşür, kazanan ganimeti yutar). Bu dört odanın kendi yapıştırma kuralı YOK (`rule` boş), eski 4 kural onlara yapıştırılır (KAVGA ile birlikte toplam 36 karışım, Görev 72).
  - Resimler: tools/build_kat3.py (av, para, parkur parçası, Boss), build_kat3_oda.py, build_kat4.py, build_skins3.py. Oyuncu artık `W3PlayerKat4`; parkur 4-5 `W3TrackKat3`, 6-7 `W3TrackKat4`.
  - KILIK düğmesi defterin [TAB] üstündedir: 12 kostüm + 8 iz, hepsi bedava, kayda `skin` / `trail` olarak yazılır (w3_skins.gd, w3_iz.gd, w3_gardirop_ui.gd).
  - Kart sayısı 35. Yeni etkiler: `katmaniz`, `karsivurus` (W3Game.slashed), `infaz` (W3Prey.hurt), `kopru_altin`, `kopru_karisim` (W3Progress). Taslaktaki 36 karttan kalanları kod ister: docs/bekleyen_w3/upgrade_ve_laflar.md.
  - Denge robotu: `denge <tohum>` ilk Boss'a kadar 26-28 dk; `denge <tohum> dip` alt dört oda 25-27 dk, en uzun boşluk 1 dk altı. Fiyat denemesi: `W3_KAT="kapı,basamak,tezgâh,can"` ortam değişkeni o koşuda alt odaları çarpar.
  - Denetim (hepsi ayrı APPDATA ile aynı anda koşabilir): `w3_check test 0/4` parçalar, `w3_shots karisim 0/4`, `kilik`, `parkur_4..7`, `delik`, `dip`; parkur robotları `w3_track_bot_kat3` (4|5 [altin]) ve `w3_track_bot_kat4` (6|7 [altin|yavas]).

## Karışımlar, prim sepeti ve KAVGA

- Görev 72 (World 3: mix_score, prim sepeti, KAVGA kuralı): tasarım Masaüstü YAPISTIRMA_MATRISI.md; yalnız bu üçü yapıldı.
  - `W3Progress.mix_score()`: ilk 28 karışım tam (+%5), sonrası 0.4 sayılır (+%2). `global_gain()` ve `damage()` bunu kullanır.
  - Prim sepeti `W3Rules.basket(av)`: primler çarpılmaz, toplanır; toplam prim en çok +2.0, yani değer en çok x3. Yeni prim `W3Prey.perks` içine yazılır. `value() = (worth * deed() + loot) * basket`. Avı yutan (silgi, arena) `raw()` alır, `value()` alırsa prim iki kez sayılır.
  - KAVGA dosyası Çakışma Arenası'nın duvarındadır (`W3RoomData.file` / `wall_file()`). Toplam 5 kural, 36 karışım. Dövüş kodu scripts/w3/w3_kavga.gd; oda başına menzil, sayı ve sözler `RINGS` tablosunda. Kazanan ganimeti taşır, 3 galibiyette durur; üstüne galibiyet başına sepete giren bir prim alır (`prize`, sepetin x3 tavanına uyar).
  - Gelir ayarı: belge "KAVGA para yaratmaz" der ama yalnız taşıyınca gelir x1'i aşamıyordu; `prize` bu yüzden var. Otlak ve bantta avlar ikişer doğar (`twin`, `pair_up`; ortalama doğum hızı aynı), zip'te iki yarasa birlikte uyanır, bantta kavga arası 3 sn.
  - Belgeden sapma: simge karesi 7 değil 5; pencere, portre, paket, koyun ve yarasada menzil daha geniş (yoksa kavga çıkmıyordu); zip'te iki yarasa uyanık.
  - Denetim: test toplamı bu görevde 429 idi. `w3_check gelir <kural> <oda> [dk] [bekle]` odanın gelir çarpanını ölçer; `w3_shots kavga` ve `defter` (defter_dolu: 36 ad hücreye sığıyor mu). Üç tohum ortalaması, iki oyun tarzından iyi olanı (belgenin tahmini): otlak 1.25 (1.7), bahçe 1.33 (1.7), şelale 1.86 (1.8), zip 1.36 (1.7), galeri 1.58 (1.9), tuval 1.39 (1.9), bant 1.59 (1.8), arena 1.14 (1.1). Hepsi belgenin %30 bandında.

## Eski ölçümler (yalnız kıyas için)

- Görev 67: Denge (6 tohum): 27.5-29.5 dk, ilk yapıştırma ~205 sn (parkur öne geldiği için eski 120 sn hedefi 270'e çekildi).
