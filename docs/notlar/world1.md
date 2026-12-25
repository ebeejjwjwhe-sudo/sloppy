# World 1 notları

Ayrıntı notlarıdır; kurallar ve güncel durum AGENTS.md'dedir. Yeni bilgi gelince günlük gibi sona ekleme, ilgili satırı güncelle.

## Güncel denge

- Bütün World 1, robotla (beceri 0.7): 4 tohum ort. 33.4 dk (30.0-37.8), hedef 28-32. Ayrıntı: Görev 74.

## Temel ve yetenek ağacı

- Görev 28 (World 1 yeniden kurulum): Tur süresi yok; can sürekli akar (`drain_per_second`), `boss_progress` her turda sıfırdan dolar, Boss kesmek `prestige` +1 ve Çekirdek verir, 5. Boss World 1'i bitirir. Ölçekler game_manager.gd'de prestige üssüdür. Sinyaller: run_clock_changed, boss_progress_changed, critical_changed, prestige_changed, revived. Kayıt v6 eski ilerlemeyi sıfırlar, v5'i `user://sloppy_save_v5_yedek.json` olarak yedekler, koleksiyonu korur.
- Yetenek ağacı 121 kart. Elle .tres düzenleme: `tools/build_world1_tree.py` tablosunu değiştir, `python -X utf8` ile çalıştır (konumlar ve `PRICE` sürüm fiyatları oradan). Etkiler `GameManager.stat(anahtar)` ile okunur. Denge `tools/sim_world1.tscn` ile ölçülür; her fiyat/HP değişikliğinden sonra yeniden çalıştır.
- slop_minion.gd: CAPTCHA, Clippy, Popup, Deepfake Orb. swarm_bot.gd Stajyer, electric_bot.gd Reply-All botudur (mail_chain_vfx.gd). boss_cockroach.gd prestige'e göre unvan/kostüm (`version()`), mimik (`Face`), prosedürel bacak-kanat ve ölüm animasyonu içerir. Sınırlar 26 Orb / 40 düşman.
- Görev 33 (orblar ve sesler): 5 kademede 15 orb var; kademe başına 1 ana (`ORBS`) + 2 kardeş (`EXTRA_ORBS`, ağaçta `orb_kind_*` kartları açar). Kardeşlerin canı ±%10, parası can başına en çok %6-8 fazladır. Yeni orb: build_cast.py'ye `orb_*` çizimi (4 kare: sakin, göz kırpma, endişeli, darbe), resources/orbs/*.tres, EXTRA_ORBS satırı ve build_world1_tree.py kartı. Seçim `GameManager.pick_orb(kademe)`.
- Görev 29 (World 1 ayarı): Parry az hasar verir, elle vurmak için pencere açar (x1.8 / x2.2).
- Slopdex 40 kayıt, Secret kademesi var, klasörden okunur (WorldData.slopdex_dir). bonus_type, ağaçtaki GameManager.stat anahtarlarını kullanabilir. Yeni kayıtlar tur sonunda slopdex_reveal_ui.gd ile tanıtılır; her Boss şansı +%20 artırır (LUCK_PER_BOSS).
- Görev 30 (tur geçişi): Turlar arasındaki tek ekran yetenek ağacıdır; tur sonu penceresi kaldırıldı (run_summary_ui.gd artık sahnede kullanılmıyor). run_transition_ui.gd ölüm kapanışını ve yeni tur girişini oynatır. Oyuncu turu `GameManager.request_run()` ile ister, `start_run()` animasyonsuz başlatır (debug/sim). Ağaç açılıp kapanış bitince `hub_entered` yayılır; `run_intro` açıkken süre ve can akmaz.

## Boss'lar

- Görev 34 (Boss'lar): KITS'te her Boss'un hamleleri yalnızca onundur; ortak olan tek şey `throw`'dur (eşya boss_item sayfasında, uçuş biçimi raid_projectile.gd `_path`/`_fly`). Can GATES'te durur: %50'de öfke (`_wild()`, boss_rage sayfası, RAGE_TITLES, aynı hamlelerin sert biçimi), %10'da iki gardiyan (boss_guardian.gd `CREW`; onlar ölmeden Boss'a hasar işlemez). Gösteri sırasında `GameManager.boss_cinematic` canı durdurur. İsim kartı boss_card.gd, unvan sinyali `boss_named`. Yeni alan saldırısı: boss_hazard.gd `Kind` + `threatens` (ve sim için `will_hit`). Botlar `boss_targets` grubunu hedefler. Zafer müziği Boss başınadır: audio_manager.gd `WINS`, üretimi build_sfx.py `win_*`.
- Boss kolaylığı: Aynı Boss'a 3 yenilgi 1. ayarı, o ayarda 5 yenilgi 2. ayarı açar (`EASE_LOSSES`, `EASE_NAMES`, `EASE_HP`, `EASE_DAMAGE`; ayarlar menüsünde BOSS ZORLUGU; `boss_ease_unlocked` 0 iken satır tamamen gizlidir, 2. seviye açılana dek ipucu verilmez). Yalnız HUB'da değişir, yalnız Boss savaşını etkiler; zafer sayaçları sıfırlar, seçili ayar kalır. Admin (F1): "Yenil +1", "Bittekin" (hepsini baştan anlattırır). Denetim: shots.tscn `bit_talk`, `film_<ad>`, `bit_poke`, `bit_ease`, `bit_visit`, `bit_rampage`, `bit_panel`; diğer bölümlerde Bittekin ve ziyaretleri `muted`'dır.
- Görev 73: W1 Boss: Rıfkı ilk fazda can barına oturur ("sit", açılış hamlesi). Kalkık sol uca `SIT_WINDOW` içinde 3 vuruş onu tavana fırlatır, canının `SIT_HURT` payı gider. Otururken öfke kapısı BEKLER; kaldırılırsa bot hasarı hamleyi keser ve fırlatma hiç görülmez. İlk Boss'un canı bu yüzden 2600 yerine 2200.
- Görev 74 (W1 2. Boss: Cevdet Bey'in yeni dövüşü, 25.12.2026): Masaüstü W1_W2_BOSS_REWORK.md'deki BOSS 2. Kod boss_cevdet.gd (`BossCevdet`); BossCockroach yalnız sürüm 1'de `act` olarak yaratır, saatini işletir. Kartlar ve fiyatlar değişmedi.
  - 1. faz KOVMA (`layoff`): 3 kartın etkisi durur, kapıya yürür. İmleç üstünden geçince döner; sarı şeritte yakalanan 10 sn iki kat olur. Hepsi sarıda: Boss'tan %10 + sersemlik. Kaçan, savaş bitene kadar yok (aynı anda en çok 4). `GameManager.laid_off` / `severance`; kayda yazılmaz, `_clear_boss` geri verir. Kovulabilen etkiler `FIREABLE` listesindedir; can, depo, sayı ve kilit açan etkileri ekleme.
  - 2. faz TOPLANTI (`meeting`): mikrofon kırmızıyken her vuruş canın %4'ü; `zam_yok_GIZLI.xlsx` penceresine vurmak %10 + 3 sn sersemlik.
  - 3. faz EVRAK: Bugra'nın sözleşmesine vurunca imlece yapışır, Nurten'in damgası üstüne inerse ikisi de %70 yanar. Yoksa damga 3 sn "imleç dururken vur" koyar. İkisinin eski saldırıları kalktı, canları 1.5 kat. Ölünce anket açılır.
  - `BossCockroach.TRICKS` {hamle: faz}: numara yalnız kendi fazında, açılış hamlesi olarak gelir; sürerken başka hamle yok ve öfke kapısı bekler. Yeni Boss numarası buraya eklenir.
  - Denetim: shots.tscn `cevdet`. Robot numaraları beceri oranında çözer (`_outwit`), `iz` sözcüğü her numarayı yazar. Ekransız koşuda `get_global_mouse_position()` robotun imlecini GÖRMEZ, `act.scripted_hand` verilmeli; yoksa bütün kartlar kaçar ve ölçüm yanlış çıkar.
  - Denge (Boss 1'den Boss 2'ye): beceri 0.7'de 4 tohum ort. 4.2 dk (öncesi 3.7), 0.85'te 4.0 ve 5.0, 0.2'de 6.1 ve bir koşuda 13.9 dk'ya kadar kesemedi. Bütün World 1, 0.7 beceriyle 4 tohum ort. 33.4 dk (30.0-37.8; öncesi 32.1, hedef 28-32): dünya hedefin biraz üstünde.

## KES-YAPIŞTIR

- Görev 48 (World 1, KES-YAPIŞTIR): Kırılan orb (kartı alınınca böcek de) bir YARIM düşürür; imleç üstünden geçince ele yapışır, öbür türden yarıma değince ŞLAK diye bir Melez doğar. Üst yarı vuruşu, alt yarı yürüyüşü belirler, adı ikisinden birleşir ("Tostböceği"); aynı şeyin iki yarısı ORİJİNAL olur (x2.5 güç, para).
  - Kod: melez_catalog.gd (`PARTS` tablosu; yeni kaynak = bir satır, kimlik CastArt sayfasıdır), melez_desk.gd (yarımlar, el, birleşme; world_scene.gd ekler, grup `melez_desk`), melez.gd (ucubenin kendisi), melez_album_ui.gd (Slopdex'in 2. sayfası; keşifler `GameManager.melez_found`, kalıcı Byte payı). Ağaçta `kes_*` kartları (20), sesler `kes_*`, Bittekin konusu `kes`. Denetim: shots.tscn `kes`.
  - Sınırlar bilerek var (10 yarım, 4 melez, 3 kafa); melez gücü toplanır, çarpılmaz. İlk iki kırık mutlaka uyumlu yarım bırakır (`learning()`).
- World 1'de UCUBE ALBÜMÜ ÖDÜLLERİ = `MelezCatalog.GIFTS` (10/30/60/100/150/200/300/441 ayrı ucube), `_recalculate_stats` ağaç etkileriyle toplar; kayda ayrıca yazılmaz.

## Açılış filmi

- Görev 50 (World 1'in açılış filmi): İlk OYNA'da oynar (65 sn, tıkla sonraki plan, ESC/GEÇ göz sahnesine atlar), sonunda oyuncu gözünü üç tıkla açar. opening_film.gd (`play()`, `stop()`, `finished`; layer 105, oyun duraklamışken çalışır) world_scene.gd'de `OpeningFilm` adıyla AdminLockUI'den önce eklenir. İzlenince `guide_seen`'e `acilis` yazılır; ana menüde AÇILIŞI İZLE, F2'de ACILIS FILMI yeniden oynatır.
  - Üç çizim dili hikâyenin kendisidir: önceki hayat kurşun kalem (saniyede 12 kare, titreyen çizgi), sloplar parlak çıkartma (akıcı), makine siyah ekran. Yeni plan = `SHOTS` satırı (süre + ses anları) + `_shot_<ad>`; her şey planın saati `_t`'den çizilir.
  - Kalem: opening_pencil.gd bütün çizgileri tek ağa toplar, `UV.x` çizginin doğduğu andır; `INK` gölgelendiricisi henüz doğmamış olanı göstermez, böylece resim kendini tek çizim çağrısıyla çizer. Sahneler opening_art.gd'dedir. Yollar "x,y x,y" yazısıdır: baştaki `/` köşeli, sondaki `z` kapalı. El yazısı `LETTERS` tablosudur, yeni harf oraya eklenir.
  - `draw_mesh`'e verilen kaydırmayı Godot ekran dışı elemesinde saymaz; bu yüzden `_sheet()` elle geniş bir sınır verir. Kaldırılırsa çizimler rastgele kaybolur.
  - Makine sahnesi World 1'in KES-YAPIŞTIR mekaniğini gizlice öğretir (`TRIES`: üst yarım + alt yarım + hüküm). Çıkartmalar tools/build_opening.py, sesler build_sfx.py `film_*` + `AudioManager.play_film()/stop_film()`. Denetim: shots.tscn `opening`; öteki bölümler filmi izlenmiş sayar.
  - Pencereli iki test aynı anda koşarsa gerçek tıklama denetimi yanlış HATA verebilir (odak kayar); `opening` tek başına çalıştırılır.

## Gece Baskını ve ARAYÜZÜ KES (Görev 73, 75)

- Görev 73 (W1 ve W2'ye yeni oynanış, 25.12.2026): Masaüstü W1_W2_YENI_GAMEPLAY.md, W1_W2_BOSS_REWORK.md, SKILL_TREE_EVRIMI.md notlarından beş mekanik.
  - W1 GECE BASKINI (`NightRaid`, night_raid.gd; kart `gece`): F ya da lamba düğmesi ışığı kapatır. Botlar kör, akış 1.25 kat; karanlıkta kesilen değerlenir, kaçan sonraki geceye büyüyüp gelir.
  - W1 ARAYÜZÜ KES (`HudCut`, hud_cut.gd; kart `arayuz`, sürüm 2): göstergeye 1 sn basılı tutunca kesilir, masada eşya olur (can duvar, çanta çuval, saat bilezik, Boss çubuğu erken Boss). Kesilen gösterge okunamaz.
  - Denetim: shots.tscn `gece`. Ölçüm: sim_world1 sonuna `gecesiz` / `otursuz` yazılınca özellik kapanır, karşılaştırılır.
- Görev 75 (bug taraması, 25.12.2026): Görev 73'ün iki mekaniğinde üç hata düzeltildi.
  - Çuval (HudCut `canta`): elektrikle ölen böceğin parası iki kez x1.25 oluyordu. Kural: yere saçılan parayı yalnız çuval toplarken çarpar, doğrudan giren parayı `bag_pay` çarpar; özel düşmanlar da artık `bag_pay` alır.
  - Çuvala koşan patlayan böcek (CARRIER) oyuncunun canını yakıyordu; hasarı artık çuval yer (`HudCut.absorb`). Prize ulaşmadan patlayan hiçbir böcek ısırmaz.
  - Gece Baskını: önceki gece kaçamayan böcek sonraki gecede eski kapısına koşuyordu; `kapi` artık ışık her açıldığında silinir.
  - Denetim: shots.tscn `cuval`.

## Eski ölçümler (yalnız kıyas için)

- Görev 54: World 1 28-31 dk, 26-29 tur (3 tohum).
- Görev 73: W1 4 tohum ort. 32.1 dk (29.9-34.0; eskisi 30.9 ve 31.8), ilk Boss 4.8-9.7 dk'da kesiliyor (eskisi 5.2-5.9): ilk savaş hâlâ biraz uzun, insan denemesinde bakılacak yer burası (`boss_max_hp` içindeki 2200).
