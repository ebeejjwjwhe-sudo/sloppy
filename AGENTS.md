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
- Yetenek ağacı 89 kart / 372 seviye. Elle .tres düzenleme: `tools/build_world1_tree.py` tablosunu değiştir, `python -X utf8` ile çalıştır (konumlar ve `PRICE` sürüm fiyatları oradan). Etkiler `GameManager.stat(anahtar)` ile okunur. Denge `tools/sim_world1.tscn` ile ölçülür (3 beceri seviyesinde 35-39 dk, 34-36 tur); her fiyat/HP değişikliğinden sonra yeniden çalıştır.
- slop_minion.gd: CAPTCHA, Clippy, Popup, Deepfake Orb. swarm_bot.gd Stajyer, electric_bot.gd Reply-All botudur (mail_chain_vfx.gd). boss_cockroach.gd prestige'e göre unvan/aksesuar, prosedürel bacak ve ölüm animasyonu içerir. Sınırlar 26 Orb / 40 düşman.
- retro_ui_style.gd (`RetroUI`) tüm UI stilinin tek kaynağıdır; yeni UI burada olmayan renk veya StyleBox kurmasın. Kart ikonları upgrade_icons.gd'de id ile bulunur. `resources/upgrades/` artık kullanılmıyor.
- Görev 29 (World 1 ayarı): Boss saldırıları boss_cockroach.gd içindeki KITS tablosundan (sürüm x faz) karışık çekilir; alan saldırıları boss_hazard.gd. Parry az hasar verir, elle vurmak için pencere açar (x1.8 / x2.2).
- Slopdex 40 kayıt, Secret kademesi var, klasörden okunur (WorldData.slopdex_dir). bonus_type, ağaçtaki GameManager.stat anahtarlarını kullanabilir. Yeni kayıtlar tur sonunda slopdex_reveal_ui.gd ile tanıtılır; her Boss şansı +%20 artırır (LUCK_PER_BOSS).
- Veri üreticileri: tools/build_world1_tree.py, tools/build_slopdex.py, tools/build_icons.py (önce ikonlar). guard_bot.gd yalnızca düşmana ve Boss'a saldırır.
