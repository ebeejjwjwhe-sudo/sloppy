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
| World 3 (`scripts/w3/`) | docs/notlar/world3.md, docs/world3_tasarim.md, docs/world3_durum.md |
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

- **Sürüm** 25.12.2026'da kullanıcı isteğiyle oyun `4e0cd5e` (bugfix) haline döndü. Son çalışmada (27.12.2026) World 3'ün İndirme Gölü baştan yazıldı, sonra 3-7. katların temposu yavaşlatıldı (sayı geliştirmesi seyrek ve pahalı, ucube fiyatı aynı), en son kat hedefinin yerine GEÇİŞ FİŞİ geldi.
- **World 1:** 5 Boss, 121 kart, KES-YAPIŞTIR, Gece Baskını, ARAYÜZÜ KES. Rıfkı ve Cevdet'in yeni dövüşleri var; Hasan, Hamam ve AGI eski halinde. Denge ort. 33.4 dk (hedef 28-32).
- **World 2:** 5 diyar, 53 kat (18 + 6 element + 9 element kaynaşması + 14 özel madde + 6 son kaynaşma), 109 kart, 26 olay, 24 denk ikili, kaçak bodrum, sonsuz döngü. 18 katın ikişer evrimi var: Sv.2 element, Sv.3 yeni saldırı (`TdMatter`). Halis lobide değil ilk turda ortaya çıkar: bariyerinde 10 basamaklık kendi oyununu oynatır (`td_lesson.gd`), defterde oklarla KATALOG'u gezdirir (`td_tour.gd`). Kalkan zamanla gelir, vuran kule de dayanan kule de tankı yener. Hurdalıkta 3 açılış, yönlü baskınlar, İADE, Boss hamlesini kesme ve 3 tür barikat var. Denge ort. 50,3 dk (4 tohum, hedef 45-55).
- **World 3** Girişte Buldok bizi yere mıhlayıp koklar, Disket ilk kez konuşur (`w3_tanisma_ui.gd`). 7 ayrı kat oyunu (`scripts/w3/kat/`), Parkur Salonu'nda 4 klasörde 16 parkur, her katta 7 işlik GEÇİŞ FİŞİ (5 iş yolu açar, biten iş bir basamak), geliştirme [E], KOMBO ve BAKİ KOMBO, 7 yapıştırma kuralı, 42 karışım, KATALOG [I], 42 kart, 5 Baki formu. Gardıropta 37 kostüm ve 12 iz var (Death Note, JJK, One Piece, Naruto, Dragon Ball, Berserk, Frieren, Steins;Gate + Kyouma özel animasyonları/Sapma Ölçer izi + Sunraku eklendi, Re:Zero adları ve ikizler gizlendi). Kayıt sürümü 2 eski kuyuyu yedekleyip sıfırlar. Robotla Boss kapağı 21-26 dk, hepsi 38-43 dk, 119-158 geliştirme. İkinci Boss BAŞYAPIT yalnız `origin/duet`'te, eski düzene göre.
- **Yedek:** Görev 76-78 (Midebayt, Soliter, Kule Acıktı) bu sürümde YOK; git stash'te durur: "YEDEK 25.12.2026: Midebayt + Soliter + Kule Acikti". Kullanıcı istemeden stash'i silme ya da geri yükleme. Yüklerken önce AGENTS.md değişikliğini kaydet ya da geri al, sonra `git stash apply` (`pop` değil, yedek kalsın).
- **Bekleyen** Kullanıcı World 3'ü oynadı (26.12.2026). İndirme Gölü'nü, Dev Madeni'ni, ilk Boss'u (MAKAS) ve 16 parkurlu Parkur Salonu'nu beğendi (dördüne de "Sardı", 27.12.2026): oynanışlarına dokunma. Izgaralı kazı madeni bir daha önerme. Tempoya dokunulmayacak. Geçiş fişi denemesini bekliyor; sırada kopya ve kombolar var (sormadan yapma). Ayrıntılar docs/notlar/yapilacaklar.md içinde. Maden ve göl dışındaki yeni katların kendi sesi yok. Kullanıcı KOLAJ denemesini istemedi.
- **Notlar:** AGENTS.md 25.12.2026'da bölündü; eski görev günlüğü docs/notlar/ içindedir.
