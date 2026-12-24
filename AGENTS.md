\# AGENTS.md — Sloppy (Godot 4.8)



\## Project Overview

\- \*\*Game:\*\* Sloppy — a 2D side-view pixel art incremental, collection, and light-automation game inspired by Shelldiver and Fortune Mill.

\- \*\*Engine:\*\* Godot 4.8 (Stable)

\- \*\*Language:\*\* GDScript ONLY (strictly typed where possible). Do NOT use C# or deprecated Godot 3 syntax.

\- \*\*Communication:\*\* Always explain steps and editor instructions to the user in clear, beginner-friendly Turkish.



\## Folder Structure

\- `res://scenes/` — `.tscn` scene files

\- `res://scripts/` — `.gd` scripts (autoloads, gameplay, objects)

\- `res://resources/` — Custom `Resource` classes (`.gd`) and data files (`.tres`) for worlds, slop objects, upgrades, and Slopdex entries

\- `res://ui/` — HUD, Skill Tree, Hardware Map, Slopdex UI

\- `res://assets/` — Sprites and audio (use `ColorRect` / `Polygon2D` placeholders during prototyping)



\## Strict Rules for AI Agent

1. **Direct Scene & Resource Creation:** You may create and edit `.tres`, simple `.tscn`, and `project.godot` files directly using valid Godot 4.8 syntax. Keep `.tscn` files minimal and build dynamic/complex child nodes procedurally in GDScript to avoid broken UIDs or node paths. Always tell the user if they need to reload the project in Godot.

2\. \*\*Data-Driven Design:\*\* Use Godot `Resource` classes for Worlds, Breakable Slop Objects (with chaining via `next\_stage: Resource`), Upgrades, and Collectibles so new content can be added without duplicating scenes.

3\. \*\*One Feature Per Task:\*\* Only modify files relevant to the current request. Do not refactor unrelated working systems.

4\. \*\*Placeholder-First:\*\* Do not wait for art assets. Use clean procedural visuals (`ColorRect`, `Polygon2D`, `Label`, `ProgressBar`) and juice (`Tween` squash/stretch, hit flash, floating numbers) so gameplay feels good immediately.

5\. \*\*Error Prevention:\*\* Always verify node paths with `@onready` or exported variables (`@export`) instead of brittle hardcoded paths. Check for `null` before accessing optional nodes.



\## Core Architecture

\- `GameManager` (Autoload): Holds current Bytes, storage capacity cap, active WorldData, unlocked upgrades, and Slopdex collection state. Emits signals when values change.

\- `WorldScene`: Single reusable 2D scene driven by a `WorldData` resource.

\- `SlopObject`: Reusable breakable node with HP, hit feedback, Byte drops, rare Slopdex drop chance, and optional `next\_stage` chain spawn.


6. **Auto-Update `AGENTS.md`:** Automatically update the `## Current Progress
- Görev 28 (World 1 yeniden kurulum): Tur süresi yok; can sürekli akar (`drain_per_second`), `boss_progress` her turda sıfırdan dolar, Boss kesmek `prestige` +1 ve Çekirdek verir, 5. Boss World 1'i bitirir. Ölçekler game_manager.gd'de prestige üssüdür. Sinyaller: run_clock_changed, boss_progress_changed, critical_changed, prestige_changed, revived. Kayıt v6 eski ilerlemeyi sıfırlar, v5'i `user://sloppy_save_v5_yedek.json` olarak yedekler, koleksiyonu korur.
- Yetenek ağacı 99 kart / 382 seviye. Elle .tres düzenleme: `tools/build_world1_tree.py` tablosunu değiştir, `python -X utf8` ile çalıştır (konumlar ve `PRICE` sürüm fiyatları oradan). Etkiler `GameManager.stat(anahtar)` ile okunur. Denge `tools/sim_world1.tscn` ile ölçülür (Görev 34 sonrası 0.7 beceride 3 tohum: 34-39 dk, 33-38 tur); her fiyat/HP değişikliğinden sonra yeniden çalıştır.
- slop_minion.gd: CAPTCHA, Clippy, Popup, Deepfake Orb. swarm_bot.gd Stajyer, electric_bot.gd Reply-All botudur (mail_chain_vfx.gd). boss_cockroach.gd prestige'e göre unvan/kostüm (`version()`), mimik (`Face`), prosedürel bacak-kanat ve ölüm animasyonu içerir. Sınırlar 26 Orb / 40 düşman.
- Görev 32 (tema "Veresiye Defteri"): Kareli defter, koli bandı, kara tahta, kesme çıkartma. UI iskeleti her dünyada AYNIDIR; dünya yalnızca WorldData'daki `desk_color`, `desk_stripe`, `tape_color`, `desk_note` ile masayı, bandı ve notu değiştirir. Yeşil/kırmızı/sarı anlamları hiçbir dünyada değişmez. Kâğıtta `PEN_*`, kara tahtada `ACCENT_*` renkleri kullanılır. Pencere başlığı `RetroUI.set_title`, konuşma balonu `RetroUI.draw_bubble`, simgeye beyaz kenar `RetroUI.sticker_texture`.
- Karakterler sprite sayfasıdır: tools/build_cast.py üretir (`python -X utf8 tools/build_cast.py [ad...]`), cast_art.gd (`CastArt`) çizer. Vuruş yarıçapları script sabitleridir, görsel boyundan bağımsızdır. Yazı tipi tools/build_font.py ile üretilir (Türkçe harfler var; yeni karakter gerekirse oraya ekle). Ekran görüntüsü aracı: tools/shots.tscn (APPDATA `sloppy_sim` içermeli).
- Görev 33 (orblar ve sesler): 5 kademede 15 orb var; kademe başına 1 ana (`ORBS`) + 2 kardeş (`EXTRA_ORBS`, ağaçta `orb_kind_*` kartları açar). Kardeşlerin canı ±%10, parası can başına en çok %6-8 fazladır. Yeni orb: build_cast.py'ye `orb_*` çizimi (4 kare: sakin, göz kırpma, endişeli, darbe), resources/orbs/*.tres, EXTRA_ORBS satırı ve build_world1_tree.py kartı. Seçim `GameManager.pick_orb(kademe)`.
- Ses efektleri tools/build_sfx.py ile üretilir (assets/audio/sfx, darbuka-çay bardağı-zurna-kazoo tarzı); audio_manager.gd yalnızca çalar. Admin panelinde (F1) Sınırsız Can ve Boss -%1/-%10/-%35 HP tuşları vardır.
- retro_ui_style.gd (`RetroUI`) tüm UI stilinin tek kaynağıdır; yeni UI burada olmayan renk veya StyleBox kurmasın. Kart ikonları upgrade_icons.gd'de id ile bulunur. `resources/upgrades/` artık kullanılmıyor.
- Görev 29 (World 1 ayarı): Parry az hasar verir, elle vurmak için pencere açar (x1.8 / x2.2).
- Görev 34 (Boss'lar): KITS'te her Boss'un hamleleri yalnızca onundur; ortak olan tek şey `throw`'dur (eşya boss_item sayfasında, uçuş biçimi raid_projectile.gd `_path`/`_fly`). Can GATES'te durur: %50'de öfke (`_wild()`, boss_rage sayfası, RAGE_TITLES, aynı hamlelerin sert biçimi), %10'da iki gardiyan (boss_guardian.gd `CREW`; onlar ölmeden Boss'a hasar işlemez). Gösteri sırasında `GameManager.boss_cinematic` canı durdurur. İsim kartı boss_card.gd, unvan sinyali `boss_named`. Yeni alan saldırısı: boss_hazard.gd `Kind` + `threatens` (ve sim için `will_hit`). Botlar `boss_targets` grubunu hedefler. Zafer müziği Boss başınadır: audio_manager.gd `WINS`, üretimi build_sfx.py `win_*`.
- Slopdex 40 kayıt, Secret kademesi var, klasörden okunur (WorldData.slopdex_dir). bonus_type, ağaçtaki GameManager.stat anahtarlarını kullanabilir. Yeni kayıtlar tur sonunda slopdex_reveal_ui.gd ile tanıtılır; her Boss şansı +%20 artırır (LUCK_PER_BOSS).
- Görev 30 (tur geçişi): Turlar arasındaki tek ekran yetenek ağacıdır; tur sonu penceresi kaldırıldı (run_summary_ui.gd artık sahnede kullanılmıyor). run_transition_ui.gd ölüm kapanışını ve yeni tur girişini oynatır. Oyuncu turu `GameManager.request_run()` ile ister, `start_run()` animasyonsuz başlatır (debug/sim). Ağaç açılıp kapanış bitince `hub_entered` yayılır; `run_intro` açıkken süre ve can akmaz.
- SLOPDEX düğmesi ilk kayıtla (`is_slopdex_unlocked`), KUSTURMATIK (eski adı Kasa Hack; kodda hâlâ `case_*`) ilk Boss'la (`is_case_unlocked`) görünür. Kayıt sıfırlama ayarlar menüsündedir. Ağaç yazıları yakınlığa göre yeniden boyutlanır (`_sharpen`), imleç altındaki kartın adı `_tag` ile her yakınlıkta görünür.
- Görev 31 (tuşlar ve öfke): Tuş atamaları SettingsManager.BINDS'tedir ve InputMap'e yazılır (attack, rage, finish, start, tree, slopdex, case, pause). Yeni girdi kodu sabit KEY_ yerine `event.is_action_pressed(&"...")`, etiketler `SettingsManager.key_name()` kullansın. Pencere: key_binds_ui.gd. ESC her zaman menüdür. CAPS LOCK öfkesinin görselleri rage_vfx.gd'dedir.
- Vuruş sesi ayarlarda, Hızlı Aç yalnızca kasa ekranındadır (kasada vuruş efekti kategorisi yoktur).
- Görev 35 (kozmetikler): 114 kozmetik (Görev 36 ile), 7 sekme (SkinData.Slot): imleç, priz, robot, düşman ve robot/düşman/imleç aksesuarı. Hepsi şimdilik tek havuzdadır, dünyalara sonra bölünecek; anahtar sayısı ve oranlar değişmedi. `GameManager.equipped_skins` anahtarı `SkinData.key`'dir; robot ve düşman skinlerinde bu, CastArt sayfasının adıdır ve `CastArt.sheet(id)` skini kendiliğinden giydirir. Aksesuarı `CastArt.accessorize` basar (kafa yerleri `HEADS`, şapkalı skin payı `LIFTS`), imleçteki glove_cursor.gd `_draw_charm`'dadır. Boss ve gardiyanlar skin ya da aksesuar takmaz.
- Yeni kozmetik: tools/build_skins.py'ye çizim (karakter skini = `LOOKS` satırı: asıl çizim + renk tablosu + ek parça; şapka payı için CastArt `LIFTS`) ve skin_catalog.gd'ye `_make` satırı.
- Görev 36 (hareketli kozmetikler): Her kozmetik 6 karelik döngüyle oynar (`PHASES`: build_skins.py ve skin_catalog.gd'de aynı olmalı; zaman `SkinCatalog.beat()`). Karakter skini sayfasında asıl satırlar alt alta 6 kez tekrarlanır, imleç/priz/aksesuar yan yana 6 karedir. Çizimde hareket `w()`, `limb()` (dokunaç/bant), `peek()` (bakınan göz), `orbit()`, `rise()` ile verilir. Oyunda doku `SkinCatalog.icon(skin)`, envanterde `SkinCatalog.portrait(skin)`; Sprite2D pozu `CastArt.pose()` ile seçilir, `skin.sprite_path` doğrudan basılmaz. İlk 15 skin ve varsayılan priz `old_*` fonksiyonlarıyla durgun asıl PNG'den `anim_*.png` olarak üretilir; asılları silme. Envanter sayfasızdır, ScrollContainer ile kayar (`RetroUI.apply_scroll`).
- Kasa gösterisi case_hack_show.gd'dedir: imleç hacklenir, çoğalır, kasayı tıklar, ışınlar, yutulur, dev imleç kusulur ve kabuğundan ödül çıkar (9 sn, atlanabilir). Tümü `_t` zamanından çizilir. Çark/şerit yoktur ve nadirlik gösteride renkle ele VERİLMEZ (kullanıcı isteği). Gösteri sırasında `GameManager.cursor_hijacked` oyuncunun imlecini gizler. Admin: Skinleri Ac, Giydir (rastgele takar), +100 anahtar. Denetim: shots.tscn `show`, `skins`, `case`, `hand` (imleçler).
- Veri üreticileri: tools/build_world1_tree.py, tools/build_slopdex.py, tools/build_icons.py (önce ikonlar). guard_bot.gd yalnızca düşmana ve Boss'a saldırır.
- Görev 37 (Bittekin): Yetenek ağacının sol altında duran rehber karakter. bittekin_ui.gd `world_scene.gd` `_ready`'de kodla eklenir (tscn'de yoktur). Yeni açılan özellikleri anlatır, "lock in" anında ciddileşir, bittekin_flashback.gd sahnelerini oynatır; ölüm, Boss yenilgisi ve parasızlıkta balonla dalga geçer. Yeni konu eklemek: bittekin_lines.gd `TOPICS` kaydı (satır başı `s|` salak, `l|` lock in, `f:film|` eski hayatından film) + bittekin_ui.gd `_pending()` koşulu. Anlatılanlar `GameManager.guide_seen`'de kaydedilir; `guide_open` açıkken tur başlamaz. Tıklama sabrı `PATIENCE`, 100 parçaya bölünme screen_shatter.gd'dedir. Çizim bittekin_art.gd, sprite tools/build_bittekin.py, sesler build_sfx.py `bit_*`.
- Boss kolaylığı: Aynı Boss'a 3 yenilgi 1. ayarı, o ayarda 5 yenilgi 2. ayarı açar (`EASE_LOSSES`, `EASE_NAMES`, `EASE_HP`, `EASE_DAMAGE`; ayarlar menüsünde BOSS ZORLUGU; `boss_ease_unlocked` 0 iken satır tamamen gizlidir, 2. seviye açılana dek ipucu verilmez). Yalnız HUB'da değişir, yalnız Boss savaşını etkiler; zafer sayaçları sıfırlar, seçili ayar kalır. Admin (F1): "Yenil +1", "Bittekin" (hepsini baştan anlattırır). Denetim: shots.tscn `bit_talk`, `film_<ad>`, `bit_poke`, `bit_ease`, `bit_visit`, `bit_rampage`, `bit_panel`; diğer bölümlerde Bittekin ve ziyaretleri `muted`'dır.
- Görev 38 (Bittekin haritada): bittekin_visit.gd tur ortasında (Boss dışında) gelir, tıklanınca hediye verir. Yeni hediye = `GIFTS` + `TITLES` + `_give()` dalı + bittekin_lines.gd `GIFTS`/`POOLS` + F2 `VISITS`. Hız/güç süresi GameManager `bit_speed_left`/`bit_power_left` (`BIT_TIME`, `BIT_BOOST`). Sümük bittekin_slime.gd: düşmanlar `_process`'te delta'yı `Slime.drag(self)` ile çarpar; yeni düşman türü de çarpmalıdır. `RAMPAGE` olasılığıyla lock in katliamı ekrandaki her düşman ve orbu keser. `GameManager.bit_show` açıkken tur donar (`is_gameplay_active()` false); açan mutlaka kapatmalıdır.
- Bittekin filmleri: bittekin_flashback.gd `FILMS` (başlık + planlar: [plan, süre, altyazı, varyant]); her plan bir `_draw_<ad>` fonksiyonudur, kendi saati `_t`'dir. Müzik `AudioManager.play_mood()/stop_mood()`. Laflar bittekin_lines.gd `POOLS`'ta, `Lines.pick(havuz)` ile tekrarsız seçilir; `{sn}`, `{bocek}`, `{orb}` tur özetinden dolar. Ana menüye dönüş dışında her tur çıkışında laf vardır.
- Görev 39 (müzik ve arayüz sesi): Müzikleri tools/build_music.py üretir (`python -X utf8 tools/build_music.py [ad...]`, ffmpeg gerekir; parçalar `SONGS` tablosudur, kusursuz döner). music_player.gd (`AudioManager.music`) hangi parçanın çalacağına oyun durumundan kendisi karar verir: `menu`, `tree`, sırayla `run_0..2`, `boss_<sürüm>_<faz>` (0 normal, 1 öfke, 2 gardiyan). Bütün Boss'larda tek parça istenirse `ONE_BOSS_TRACK` yazılır. Boss sahne anlarını `boss_phase` ile bildirir (-1 sessizlik). Ayarlar açıkken müzik KESİLMEZ (kullanıcı isteği); ayrı "Music" bus'ı ve kaydırıcısı vardır.
- Arayüz sesleri `AudioManager.play_ui(ad)` ile çalar ve oyun duraklasa da duyulur (`ui_*`, build_sfx.py). ui_feel.gd (`UiFeel`) her BaseButton'a basma sesi ve ezilme efektini kendiliğinden takar, pasif düğmeye kilit sesi verir; yeni düğmede ayrıca ses bağlama. `UiFeel.sparkle` parıltı çizer. Denetim: shots.tscn `audio`.
- Görev 40 (admin kilidi): ESC'nin altındaki tuş (`physical_keycode == KEY_QUOTELEFT`) admin_lock_ui.gd kod penceresini açar; doğru kod F1 ve F2'yi oyun kapanana kadar açar (`AdminLock.unlocked`, kaydedilmez). Editörden çalışınca kilit açık başlar, dışa aktarılan release ve debug sürümlerinde kapalıdır; paneller artık `OS.is_debug_build()`'e bakmaz. Projede yalnız kodun özeti durur, kodu dosyalara ya da buraya YAZMA; değiştirmek için `python -X utf8 tools/set_admin_code.py`. Yeni admin/hile girişi de `AdminLock.unlocked`'a bağlanmalı. AdminLockUI world_scene.gd'de en son eklenen düğüm kalmalıdır (yazarken bütün tuşları yutar). Dışa aktarılan sürüm komut satırından sahne açmaz; onu denemek için proje kopyasında `main_scene` değiştirilir.
- F2 (admin kilidi açıkken): bittekin_panel_ui.gd bütün filmleri, anlatımları, harita hediyelerini, katliamı ve 100 parçayı izletir; izlemek `guide_seen`'i değiştirmez. Yeni Bittekin içeriği buraya da eklenir.
- Görev 41 (araştırma, kod değişmedi): Incremental tower defense oyunları ve yetenek ağaçları docs/research/incremental_td/RAPOR.md'de, ham verileri yanındaki CSV'lerdedir (klasörde `.gdignore` var, Godot içe aktarmaz). Yeni kart ya da World 2 fiyatı tasarlarken oradaki maliyet eğrilerine ve önerilere bak; öneriler henüz uygulanmadı.
- Görev 42 (araştırma, kod değişmedi): Kullanıcı incremental tower defense tasarlamak istiyor. Tangy TD, Booster Pack Heroes, MAR ve Orc Problem karşılaştırması ile taslak docs/research/incremental_td/TD_TASARIM.md'dedir; ağaç verileri tangy_td_tree.csv ve black_hole_tree.csv (kurulu oyunlardan okundu, yalnız kıyas için, oyuna kopyalanmaz). Sonuç: Sloppy'nin Bölüm 2'si oldu (Görev 43-45).
- Görev 43-44 (TD denemesi ve küçük ağacı): Görev 46 ile yerini World 2'ye bıraktı; td_test.tscn, Fiş ve build_td_tree.py artık yoktur.
- Görev 45 (Bölüm bağlantısı): `chapter2_unlocked` (5. Boss) olunca zafer ekranındaki ve ana menüdeki BÖLÜM 2 düğmesi açılır; World 2'de Ayarlar > ANA MENÜYE DÖN geri getirir. Bölüm değiştirmenin tek yolu `GameManager.open_chapter(CHAPTER_1 / CHAPTER_2)`: kaydeder, durumu açılıştaki haline getirir, sahneyi değiştirir; yeni bir "açık mı" bayrağı eklenirse orada da kapatılmalı.
- Görev 46 (World 2'nin sistemi; teması Görev 47'de değişti): scenes/world2.tscn, kod scripts/td/, tasarım docs/world2_tasarim.md. Döngü: defter (HUB) -> 10 dalgalı diyar (PLAY) -> mavi ekran ya da zafer -> defter. 5 diyar, 9 kule, 15 slop (5'i Boss), 95 kart / 434 seviye, sonunda sonsuz FAZLA MESAİ. Para: Lehim (turda), Hurda (kalıcı), Çip (Boss). Kayıt ayrı dosyadır: `user://sloppy_world2.json` (`TdProgress`); KAYDI SIFIRLA onu da siler.
  - Bütün sayılar tools/build_world2.py ve tools/world2_boards.py (yol, soket, dalga) tablolarındadır (`python -X utf8 tools/build_world2.py`; `-I` kullanma, yandaki modülleri bulamaz); resources/td/ altındaki .tres'ler oradan üretilir, elle düzenlenmez. Kule/slop/diyar/kart eklemek = tabloya satır. Kartın etkisi kodda `progress.total("anahtar")` / `mult("anahtar")` / `has("kart_id")` ile okunur; okunmayan etkiyi td_check `test` yakalar. Kule açan kartta etki `kule`dir. Dalga yazımı: `slop*adet@aralık`.
  - Çizimler: tools/build_cast2.py (`w2_*` sayfaları), kart simgeleri build_icons.py `TREE2`. Ses: build_sfx.py `w2_*` + `AudioManager.play_td()`, müzik `run_3-5`, `boss_5_*`, `boss_6_*`. Laflar ve hikâye td_lines.gd; filmler bittekin_flashback.gd `FILMS` ve `FILMS_2`.
  - World 1 parçaları miras alınır: td_tree_ui.gd <- skill_tree_ui.gd, td_guide_ui.gd <- bittekin_ui.gd (kancalar: `_level_of`, `_can_buy`, `_is_open`, `_art_of`, `_topic_data`...). Bu iki dosya değişince iki dünya da denenmeli. F1 paneli aynı kodla açılır.
  - Denge: `--headless res://tools/td_check.tscn -- test` (kurallar), `-- denge <tohum> 45 [rastgele]` (baştan sona oynar), `-- yerlesim <diyar> <Hurda>`; `hp=a,b,c,d,e hurda=... fiyat=...` dosyaya yazmadan dener. Hedef: 20-25 tur, x1 hızda 65-80 dk. Ekran ve gerçek tıklama: tools/td_shots.tscn `-- <klasör> [defter,oyun,diyarlar,film | gecis]`. İkisinde de APPDATA `sloppy_sim` içeren geçici klasöre yönlendirilir.
  - Bozulmaması gerekenler: `TdGame.PATIENCE` ve `TdEnemy.STUN_REST` turun kilitlenmesini önler (sersemletme + iyileştirme sonsuza dek sürüyordu). `int("6@1.2")` Godot'ta 61'dir; dalga adedi yalnızca `_count_of()` ile okunur.
- Görev 47 (World 2 teması: ÇİP HURDALIĞI, 2. nesil çizim):
  - Hikâye: Oyuncu önceki hayatında elle çizen ama hiç beğeni alamayan biriydi; SLOP kamyonu çarptı, slop'ların dünyasında 1.44 MB'lık bir Disket olarak doğdu. Amacı en iyi slop olup öbürlerini silmek. Film `dogus` iki dünyanın ilk konuşmasında oynar. Akraba teması tamamen kalktı; yeni metinde akraba, kasa içi, Aile Grubu yazma.
  - Çizim nesli: her dünya ucube çizgiyi koruyup tekniği bir adım ileri taşır. World 1 = düz çıkartma (build_cast.py), World 2 = hacim, ışık, ton kaydırma, dither, 32x32 simge (tools/pixel_lab.py; build_cast2.py, build_icons.py `render2`, haritalar build_maps2.py). World 3-5 daha da gelişmeli; eski dünyaların çizimi yükseltilmez.
  - Kule sınıfı `TdTowerData.kind` (SCRAP / CHIP), diyarın sevdiği sınıf `TdBoardData.favors`; hasar payı `TdGame.favor_share()` (+%15, ikisi birden +%10).
  - Harita yolu iki yerde aynı eğriyle hesaplanır: world2_boards.py `smooth` ve td_board.gd. Birini değiştirirsen öbürünü de değiştir, sonra build_world2.py + build_maps2.py çalıştır.
  - Lazer çökmesi: silinmiş düşman tipli lambda'ya (`func(foe: TdEnemy)`) verilince hata çıkar. Düşman listesi saklayan kod önce `is_instance_valid` ile, tipsiz ve indeksle elemelidir (`TdTower._drop_lost`). Denetimi td_check `test` içindeki `_lost_targets`; ölen düşman ancak kare bitince silindiği için gerçek kare bekler.
  - Haritayı çizen doku `TdBoard._map`'te tutulur; `_draw` içinde `load()` edip bırakılırsa harita beyaz kalır.
  - World 1 göndermeleri: 8 kart, 7 Slopdex açıklaması, Boss tanıtımları ve menü lafları; hiçbir sayı değişmedi (yedekle karşılaştırıldı). Denge: World 2 4 tohumda 19-25 tur, 63-79 dk.
