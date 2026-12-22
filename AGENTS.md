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
- Godot 4.8, 640×360. `game_manager.gd` ve `hud.gd` depoyu `storage_changed` ve `storage_full` ile günceller. `byte_drop.gd` ve `cursor_magnet.gd` fiziksel Byte toplama sistemini yönetir.
- `slop_spawner.gd` dört obje üretir. `slop_object.gd` basılı sürüklemeyi ve Bozuk Yumurta → Veri Piramidi → Glitch Kupu zincirini destekler. `object_destroyed` sonrası 0,5 saniyede yeni yumurta doğar.
- `skill_tree_ui.gd` altı yükseltme sunar. WinRAR 6 seviyede 352 Byte sağlar. `swarm_manager.gd` ve `swarm_bot.gd` ile Swarm It! en fazla beş bot üretir. `upgrades_changed` bot sayısını günceller, `skill_tree_changed` menüyü yönetir.
- Görev 4.5 — `byte_drop.gd` imlecin kareler arasındaki yolunu tarar. Kilitlenen Byte parlar, 420’den 1400 px/sn’ye hızlanır ve 18 px içinde toplanır. `storage_full` kilidi çözer. Godot 4.8’de 30, 60 ve 144 FPS süpürme testleri ile yavaşlama ve kısmi toplama testleri geçti.
