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


6. **Auto-Update `AGENTS.md`:** Automatically update the `## Current Progress` section at the bottom of this file at the end of EVERY completed task without waiting for user confirmation. Keep it to 2–4 concise bullet points listing implemented scripts, signals, and working features. Do not alter the rules above.

## Current Progress
- Görev 27: retro_ui_style.gd (`RetroUI`) tüm UI stilinin tek kaynağıdır: palet, 9-slice Win98 bevel/inset/buton, dither başlık, pop_label, slider/FileDialog teması. Yeni UI burada olmayan renk veya StyleBox kurmasın. Dönen stiller önbellektedir, değiştirme. pixel_ui.gd artık kullanılmıyor. crt_overlay.gd (layer 115) statik scanline çizer.
- Görev 26.5 (korunuyor): game_manager.gd 20 sn başlangıç, 8 seviyeli run_duration (60 sn), Slop Çiftliği 4->16 ve 75 sn aktif oynanışlık Boss ilerlemesini yönetir. Boss sırasında süre ve Overtime akar. Kayıt v5 eski ilerlemeyi korur.
- hud.gd boss_timer_changed ile `BOSS %XX` barını doldurur. boss_ready 1.8 sn SYSTEM_INTERRUPT girişini, boss_landed Boss can barını açar. Boss sırasında sayaç/Overtime sağ üstte küçülür. Admin butonu barı %96 yapar, 3 sn sonra Boss gelir. Beş Orb 32x32 çizimdir (1.0x, Altın 1.12x). Sınırlar 26 Orb / 24 Böcek, Orb ayrılması 36 px. Düşman, kod bloğu, bot ve priz ölçekleri 0.88-0.95x.
- skill_tree_ui.gd 38 kartı ve üç Kaos Paketini gösterir. Üst/alt şeritler 8 px margin ve clip_contents ile her zoomda ekranda kalır. skin_catalog.gd 17 kozmetik içerir.
