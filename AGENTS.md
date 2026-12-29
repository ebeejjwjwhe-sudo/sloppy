# AGENTS.md — Sloppy (Godot 4.8)

## Project Overview

- **Game:** Sloppy — a 2D side-view pixel art incremental, collection, and light-automation game inspired by Shelldiver and Fortune Mill.
- **Engine:** Godot 4.8 (Stable)
- **Language:** GDScript ONLY (strictly typed where possible). Do NOT use C# or deprecated Godot 3 syntax.
- **Communication:** Always explain steps and editor instructions to the user in clear, beginner-friendly Turkish.

## Önce hangi notu oku

Ayrıntılar docs/notlar/ içindedir. Göreve başlamadan yalnız ilgili olanı oku; "Görev NN" atıflarını orada ara.

| Dokunduğun yer | Oku |
|---|---|
| World 1 (`world_scene`, orblar, Boss'lar, KES-YAPIŞTIR, yetenek ağacı, açılış filmi) | docs/notlar/world1.md |
| World 2 (`scripts/td/`) | docs/notlar/world2.md, docs/world2_tasarim.md |
| World 3 (`scripts/w3/`) | docs/notlar/world3.md, docs/world3_tasarim.md, docs/world3_durum.md; yeni kat ya da Boss: docs/world3_secim.md |
| World 4 ve 5 prototipleri (`scripts/w4/`, `scripts/w5/`, `bolum_sahne.gd`) | docs/notlar/world45.md; World 5 için seçim bekleyen üç fikir: docs/world5_fikirler.md |
| Arayüz, Bittekin, kozmetik, arkaplan, film, ses, müzik, kayıt, admin paneli | docs/notlar/ortak.md |
| Yeni laf, film, bölüm adı | docs/lore.md (hikâyenin tek kaynağı) |
| Yeni dünya ya da ana mekanik | docs/research/yeni_mekanik/OZET.md |
| agy, codex, ElevenLabs, last30days, TokenEconomizer, Duet, araştırmalar | docs/notlar/araclar.md |
| Sırada ne var | docs/notlar/yapilacaklar.md |

## Folder Structure

- `res://scenes/` — `.tscn` scene files
- `res://scripts/` — `.gd` scripts, including autoloads and all UI (`*_ui.gd`); World 2 in `scripts/td/`, World 3 in `scripts/w3/`
- `res://resources/` — Custom `Resource` classes (`.gd`) and data files (`.tres`); `resources/upgrades/` is no longer used
- `res://assets/` — Sprites and audio
- `res://tools/` — Python generators (data, sprites, sound, music) and Godot check / screenshot scenes
- `docs/` — Design, lore, research and notes

## Strict Rules for AI Agent

1. **Direct Scene & Resource Creation:** You may create and edit `.tres`, simple `.tscn`, and `project.godot` files directly using valid Godot 4.8 syntax. Keep `.tscn` files minimal and build dynamic/complex child nodes procedurally in GDScript to avoid broken UIDs or node paths. Always tell the user if they need to reload the project in Godot.
2. **Data-Driven Design:** Use Godot `Resource` classes for Worlds, Breakable Slop Objects, Upgrades, and Collectibles so new content can be added without duplicating scenes.
3. **One Feature Per Task:** Only modify files relevant to the current request. Do not refactor unrelated working systems.
4. **Placeholder-First:** Do not wait for art assets. Use clean procedural visuals (`ColorRect`, `Polygon2D`, `Label`, `ProgressBar`) and juice (`Tween` squash/stretch, hit flash, floating numbers) so gameplay feels good immediately.
5. **Error Prevention:** Always verify node paths with `@onready` or exported variables (`@export`) instead of brittle hardcoded paths. Check for `null` before accessing optional nodes.
6. **Auto-Update notes:** At the end of every task update the `## Current Progress` section below and the matching file in docs/notlar/. This file is NOT a log: edit the existing line instead of appending a new task entry, delete what is no longer true, and keep `Current Progress` under about 15 lines. Details, measurements and check commands go to docs/notlar/.

## Core Architecture

- `GameManager` (Autoload): Holds current Bytes, storage capacity cap, active WorldData, unlocked upgrades, and Slopdex collection state. Emits signals when values change.
- `WorldScene`: World 1's 2D scene, driven by a `WorldData` resource.
- `scenes/world2.tscn` + `scripts/td/`: World 2's own scene and code; it does not use `WorldScene`. Save: `user://sloppy_world2.json`.
- `scenes/world3.tscn` + `scripts/w3/`: World 3's own scene and code. Save: `user://sloppy_world3.json`.
- `scenes/world4.tscn`, `scenes/world5.tscn` + `scripts/w4/`, `scripts/w5/`: prototypes on the shared `BolumSahne` base. Saves: `user://sloppy_world4.json`, `user://sloppy_world5.json`.
- `SlopObject`: Reusable breakable node with HP, hit feedback, Byte drops, and rare Slopdex drop chance. (`next_stage` remains in the data class but is no longer used.)
- Bölüm değiştirmenin tek yolu `GameManager.open_chapter(...)`'dır.

## Kalıcı uyarılar

Kullanıcının istekleri:

- En büyük şikâyeti "klasik clicker / klasik tower defense gibi duruyor"dur. Her dünyanın türü kıran, başka oyunda olmayan tek bir ana mekaniği ve KENDİ anlatıcısı olur.
- Müzikleri onayladı: istemeden müziklere, özellikle `menu` ve `tree`'ye dokunma. Zurna, darbuka, saz, doğu ezgisi yok (nota kuralı: ortak.md, Görev 60).
- Arkaplanlar ve imleç dışındaki kozmetikler bedavadır, fiyat EKLEME. Kasa gösterisi nadirliği renkle ele vermez. Ayarlar açıkken müzik kesilmez.
- Açılmamış özelliğin izi hiçbir pencerede görünmez.
- Metinlerde akraba, kasa içi, Aile Grubu ve "bulut" yok.

Kod:

- UI rengi ve StyleBox yalnız `RetroUI`'dan gelir; tuşlar `event.is_action_pressed` ve `SettingsManager.key_name()` ile okunur; düğmeye ses bağlama, `UiFeel` kendisi takar.
- Üretilen dosyaları (ağaç kartları, resources/td, resources/w3, sprite'lar, sesler) elle düzenleme; tools/ altındaki üreticiyi değiştir (`python -X utf8 ...`). Yeni ses, kart ve simgeden sonra Godot `--import` gerekir.
- World 3'e yeni bir şey ekleyince F2 HIZLI DENEME panelindeki `NEWS` listesinin başına da ekle (w3_dene_ui.gd); kullanıcı yeniliği oradan tek tuşla dener.
- Türkçe metni `MelezCatalog.upper()` ile büyüt; `to_upper()` i'yi I yapar.
- Admin kodunu hiçbir dosyaya YAZMA. Yeni hile girişi `AdminLock.unlocked`'a bağlanır.
- `GameManager.bit_show` turu dondurur; açan mutlaka kapatır. Yeni World 1 düşmanı delta'yı `Slime.drag(self)` ile çarpar.
- World 2'de `_act()`, `TdMatter.cast()` ya da `combo_at` / bodrum sırası değişirse `TdChain` de değişir.
- bittekin_ui.gd ya da skill_tree_ui.gd değişince World 1 ve World 2 birlikte denenir.
- Silinmiş düşman tipli lambda'ya verilirse oyun çöker: önce tipsiz `is_instance_valid` ile ele. `_draw` içinde `load()` edilen dokuyu üyede tut. Autoload sinyaline statik fonksiyon bağlama. Alanı 0 olan çokgen çizme.

Denetim:

- Test ve ekran görüntüsü araçlarında APPDATA, adı `sloppy_sim` içeren bir klasöre yönlendirilir; yoksa oyuncunun kaydı bozulur.
- Fiyat ya da HP değişince denge yeniden ölçülür: World 1 `tools/sim_world1.tscn`, World 2 `tools/td_check.tscn`, World 3 `tools/w3_check.tscn`.
- Gerçek tıklama deneyen pencereli testleri (`opening`) tek başına çalıştır.

## Current Progress

- **Sürüm** 25.12.2026'da kullanıcı isteğiyle oyun `4e0cd5e` (bugfix) haline döndü. Son çalışmada (27.12.2026) World 3'ün İndirme Gölü baştan yazıldı, sonra 3-7. katların temposu yavaşlatıldı (sayı geliştirmesi seyrek ve pahalı, ucube fiyatı aynı), en son kat hedefinin yerine GEÇİŞ FİŞİ ve her kata COŞKU, coşkuya KATLAR KARIŞTI kaosu, F2 HIZLI DENEME paneli ve Kuzu, Piyango, Büfe, Poligon katlarına W2 tarzı bağlı tarif sistemleri geldi.
- **World 1:** 5 Boss, 121 kart, KES-YAPIŞTIR, Gece Baskını, ARAYÜZÜ KES. Rıfkı ve Cevdet'in yeni dövüşleri var; Hasan, Hamam ve AGI eski halinde. Denge ort. 33.4 dk (hedef 28-32).
- **World 2:** 5 diyar, 53 kat (18 + 6 element + 9 element kaynaşması + 14 özel madde + 6 son kaynaşma), 109 kart, 26 olay, 24 denk ikili, kaçak bodrum, sonsuz döngü. 18 katın ikişer evrimi var: Sv.2 element, Sv.3 yeni saldırı (`TdMatter`). Halis lobide değil ilk turda ortaya çıkar: bariyerinde 10 basamaklık kendi oyununu oynatır (`td_lesson.gd`), defterde oklarla KATALOG'u gezdirir (`td_tour.gd`). Kalkan zamanla gelir, vuran kule de dayanan kule de tankı yener. Hurdalıkta 3 açılış, yönlü baskınlar, İADE, Boss hamlesini kesme ve 3 tür barikat var. Denge ort. 50,3 dk (4 tohum, hedef 45-55).
- **World 3** Girişte Buldok bizi yere mıhlayıp koklar, Disket ilk kez konuşur (`w3_tanisma_ui.gd`). 19 ayrı kat oyunu (`scripts/w3/kat/`), Parkur Salonu'nda 4 klasörde 16 parkur, her katta 7 işlik GEÇİŞ FİŞİ (5 iş yolu açar, biten iş bir basamak) ve 5. işte 32 sn'lik COŞKU (`w3_cosku.gd` saat, `w3_kaos.gd` ekranı basan yaratıklar), geliştirme [E], KOMBO ve BAKİ KOMBO, Kuzu'da silah tarifleri (4 huy, 6 tepkime, 4 çift, 8 evrim, 6 kaynaşma, 3 son; `w3_kuzu_huy.gd`), Piyango'da çivi tarifleri (4 takım, 7 el, 4 bağ, 12 evrim, 6 kaynaşma, 3 son; `w3_piyango_el.gd`, tahta kayda yazılır), Büfe'de mutfak hattı (tabak 5 aletin üstünden geçer: 4 tat, 6 lezzet, 4 çift, 3 tabak, 8 evrim, 6 kaynaşma, 3 son; `w3_bufe_hat.gd`, hat kayda yazılır), Poligon'da silah tarifleri (nasıl vurduğun şarjörü doldurur: 4 cins, 12 numara, 10 özel atış, 8 evrim, koli bandıyla 6 kaynaşma, 3 son; `w3_poligon_dolap.gd`, kılıf kayda yazılır), Etiket Sökme'de rulo tarifleri (4 yapışkan, 6 tepkime, 4 rulo, 4 evrim, 6 kaynaşma, 3 son; `w3_etiket_rulo.gd`, raf kayda yazılır), Beyan Esastır'da yolcuyu duvardaki deliğe uydurma ve kaşe tarifleri (Codex yazdı: 4 mürekkep, 6 tepkime, 4 çift, 4 evrim, 6 kaynaşma, 3 son; `w3_beyan_kase.gd`, takım kayda yazılır), Akordiyon Asfalt'ta yol katlama, Hece Haczi'nde ağız ve kelimeler (Codex yazdı, `w3_hece_agiz.gd`, `progress.agiz`), Buldok Güllesi'nde sapanla köpek fırlatma, direğe dolanma ve uzuv/kulübe tarifleri (`w3_gulle_tasma.gd`, `progress.tasma`), Üst Üste'de pencere kesiştirme (`w3_ust_masa.gd`, `progress.pencere`), Çift Tık Ameliyatı'nda imleç yerine organ tutma ve organ dikme (`w3_ameliyat_organ.gd`, `progress.nakil`), Sen Bak Ben Korkayım'da yaratığı kendi görüntüsüyle kaçırma (`w3_korku_huy.gd`, `progress.kamera`), Kırık Dökük Nakliyat'ta yükü organ olan kamyon (`w3_nakliyat_parca.gd`, `progress.yuk`), Bizim Kale Kaçtı'da topa giden, adam yutan lastik kale (`w3_kale_kadro.gd`, `progress.fikstur`), Altı Parmak Serbest'te el ele güreşçi zinciri (`w3_gures_ekip.gd`, `progress.ring`), Müze Hırsızı'nda başa yığılan eser tarifleri (`w3_muze_depo.gd`, `progress.sergi`), 7 yapıştırma kuralı, 126 karışım, KATALOG [I], 42 kart, 5 Baki formu. Gardıropta 37 kostüm ve 12 iz var (Death Note, JJK, One Piece, Naruto, Dragon Ball, Berserk, Frieren, Steins;Gate + Kyouma özel animasyonları/Sapma Ölçer izi + Sunraku eklendi, Re:Zero adları ve ikizler gizlendi). Kayıt sürümü 2 eski kuyuyu yedekleyip sıfırlar. Robotla Boss kapağı 18-23 dk, 230-255 geliştirme. F2 HIZLI DENEME her kata, olaya ve Boss formuna götürür, kaydı korur (`w3_dene_ui.gd`). İkinci Boss BAŞYAPIT (`w3_kat_basyapit.gd`, tam ekran): oyuncu fareyle çizer, çizdiği gerçek olur, ressam onu çalıp geri atar; Büfe odasındaki tuvalden girilir, yenilmeden 8. katın kapısı satılmaz (`door_guard`). Üçüncü Boss OTOMATİK DÜZELTME (`w3_kat_duzelt.gd`): kelime fırlatan sözlük, tıklayınca bir harf değişir (TAŞ > KAŞ > KUŞ), kelime senin olur; Hece Haczi odasındaki kürsüden girilir, yenilmeden 12. katın kapısı satılmaz. Dördüncü Boss HEP AÇIK (`w3_kat_acik.gd`): saldırıları pencere, tıklayınca görev çubuğuna küçülür, orada büyür, sağ tıkla Boss'un kafasında açılır; iki yer var, üçüncüsü en eskiyi kızgın açar; 15. kattaki açık kalmış ekrandan girilir, 16. katın kapısını tutar. Beşinci Boss BENSİZ OYNAYIN (`w3_kat_kus.gd`, misafirler `w3_kus_olay.gd`): kullanıcının kuşu, çatıda kılıç dövüşü (sol tık kes, sağ tık karşıla, Boşluk atıl), üç form, 18 saldırı + JACKPOT dansı + 6 misafir; 19. katın fişinde açılır. 2-5. Boss'lara ve 3-19. katlara (göl, parkur, maden hariç) 28.12.2026'da birer yeni olay, 12-19. katlara 6 küçük hamle eklendi (3. dalga, ayrıntı world3.md; kullanıcının denemesi bekleniyor). 28.12.2026'da sekiz işçiyle 14 kata (3, 5, 6, 8, 10-19) birer BÜYÜK AN ve üç düzeltme girdi (world3.md "Büyük anlar", F2 `tarif:`; kullanıcının denemesi bekleniyor); Büfe `takim/t2` dalında yarım, Beyan yapılmadı. Bekleyen Boss'un yerini kuyu tabelası, odadaki ok ve derinlik çubuğu gösterir (`boss_waiting`). Sonraki Boss'lar aynı iskelete (`W3KatBoss` + `W3Progress.DEEP`) yazılır.
- **World 3 iş zinciri** (29.12.2026, kullanıcının denemesi bekleniyor): kullanıcı katlara "baya tırt, bazılarında ne yaptığını anlamadan geçiyorsun" dedi. Göl, parkur, maden ve kuzu dışındaki 15 katta fişin 7 işi artık TEK TEK oynanır (`w3_vardiya.gd`): Buldok katı önce kendi oynayıp gösterir ([H] yeniden, `w3_goster_ui.gd`), ekranda tek hedef durur, oyuncu dokunmadan iş sayılmaz, her işten sonra SONUÇ penceresinde geliştirme alınır (`w3_sonuc_ui.gd`), 5. işte kat çıldırır, son iş MESAİ kendi kazanç hızını geçmektir. Fiş bitince kural kartlı sonsuz VARDİYA başlar. Beyan Esastır'ın ana hareketi değişti (duvardaki deliğe uydur). Kılık dolabı ve işle kazanılan bedava kart seçimi 28.12.2026'dan kaldı. Denge robotu 74-75 dk (Dev Madeni'nde takılırsa 90).
- **World 4 ve 5** (28.12.2026, kullanıcının denemesi bekleniyor): YÜRÜ BAKALIM Walk Hero mantığıyla yeniden yazıldı (Ucube Yolu: kendi yürür ve vurur, seviye atlayınca organ çıkar, eşya rafı, yol olayları, son anda BAĞIR), sonra derinleştirildi (üç yoldan birini ve sonundaki Boss'u seçme, 6 Boss, 8 huy, 7 hava, 8 haminin 40 hediyesi, Boss kabuğu, komşulu mahalle, 5 kahraman, 8 yokuş; yalnız hasar yığmak artık yetmez; çizim `tools/build_w4_ucube.py`, `tools/build_w4_hami.py` ve `tools/build_w4.py`, ses `tools/build_sfx4.py`, eski kod `docs/eski_w4/`); ZEMİN KAT Neon ve Codex'in fikirleriyle yeniden yazıldı (can yerine zemin; ada koparma, zemini çekilen TEZGÂH odaları, günlük koşu, kaynaşan yama, disk, hâl değiştiren Boss; çizim `tools/build_w5.py`, ses `tools/build_sfx5.py`). F1 W4/W5 ya da World 3 F2. Claude için bağımsız W4 `docs/codex4/` (mandal ve Çift Adım), W5 `docs/codex5/` (Macera, Günlük, 10 Desen bulmacası ve ayrı rekor kaydı), ilk demolar `docs/codex45/` içinde. Ana oyuna bağlanmadılar. Ayrıntı world45.md. World 5 için kullanıcı Dead Cells'e yakın bir oyun istiyor, sayı kılıcı fikrini reddetti. Üç yeni fikir tarayıcı oyuncağıyla hazır, seçimi bekleniyor (29.12.2026, oyuna bağlı kod yok): DÖRT DUVAR (vurduğun yöne düşer, önerilen), DİLİM (kestiğin düşer), CEPTEKİ DELİK (sığarsa yutar). Tasarım docs/world5_fikirler.md, oyuncak docs/research/world5/fikirler.html, araştırma docs/research/world5/RAPOR.md. Seçilince önce yalnız İLK DİLİM yapılır.
- **Yedek:** Görev 76-78 (Midebayt, Soliter, Kule Acıktı) bu sürümde YOK; git stash'te durur: "YEDEK 25.12.2026: Midebayt + Soliter + Kule Acikti". Kullanıcı istemeden stash'i silme ya da geri yükleme. Yüklerken önce AGENTS.md değişikliğini kaydet ya da geri al, sonra `git stash apply` (`pop` değil, yedek kalsın).
- **Bekleyen** BAŞYAPIT'ı, 8. kat ETİKET SÖKME'yi, 9. kat BEYAN ESASTIR'ı, 10. kat AKORDİYON ASFALT'ı, 11. kat HECE HACZİ'ni, 12. kat BULDOK GÜLLESİ'ni, 13. kat ÜST ÜSTE'yi, 14. kat ÇİFT TIK AMELİYATI'nı, 15. kat SEN BAK BEN KORKAYIM'ı, 16. kat KIRIK DÖKÜK NAKLİYAT'ı, 17. kat BİZİM KALE KAÇTI'yı, 18. kat ALTI PARMAK SERBEST'i, 19. kat MÜZE HIRSIZI'nı, 3. Boss OTOMATİK DÜZELTME'yi, 4. Boss HEP AÇIK'ı ve 5. Boss BENSİZ OYNAYIN'ı kullanıcının denemesi bekleniyor. Sıradaki 12 kat ve 3 Boss'un planı docs/world3_secim.md'dedir, kullanıcı "Başla" ile onayladı (27.12.2026); işler Claude ve Codex'e bölündü. 12 yeni kat ve 3 Boss'un hepsi bağlandı, plan bitti; 5. Boss'ta SEN - KOPYA (2) yerine kullanıcının tarif ettiği kuş yapıldı (kopya fikri yedekte). Kuşun lafına ırkçı söz konmadı, konmayacak; yeni kat hep EN ALTA eklenir (araya girerse kayıttaki para sırası kayar). Kullanıcı World 3'ü oynadı (26.12.2026). İndirme Gölü'nü, Dev Madeni'ni, ilk Boss'u (MAKAS) ve 16 parkurlu Parkur Salonu'nu beğendi (dördüne de "Sardı", 27.12.2026): oynanışlarına dokunma. Izgaralı kazı madeni bir daha önerme. Tempoya dokunulmayacak. Fişi ve ucuz kapıyı onayladı (chill kalsın); COŞKU'nun kaotik halini ve Piyango'nun kâğıt/kaynaşma sistemini, Büfe'nin mutfak hattını ve Poligon'un numara/şarjör/koli bandı sistemini F2'den denemesi bekleniyor. Kuzu'nun sistemine "aynen böyle ilham almaya devam" dedi; Büfe ve Poligon da yapıldı. A/B SÜRÜMLER reddedildi (rastgele, yetersiz), geri getirme: derinlik W2 gibi birbirine bağlı sistem ister, benzer oyunlardan ilham alınır; sırada kopya ve kombolar var (sormadan yapma). Ayrıntılar docs/notlar/yapilacaklar.md içinde. Maden ve göl dışındaki yeni katların kendi sesi yok. Kullanıcı KOLAJ denemesini istemedi.
- **Notlar:** AGENTS.md 25.12.2026'da bölündü; eski görev günlüğü docs/notlar/ içindedir.
