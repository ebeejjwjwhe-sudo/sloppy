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
- Görev 16–19 ile GameManager ve HUD, XP/JP ve kayıtları yönetir. Üçlü Priz, Parry, CAPS LOCK öfkesi, üç fazlı Boss, boss_victory ve 2.5D imleçler çalışır.
- Görev 20 Nodebuster Kaos sistemi hareketli Orbları, dört dalga kademesini, beş yükseltmeyi ve data_leaked ile pulse_requested sinyallerini kullanır. Orb, canlı böcek ve fiziksel Byte sınırları 42, 48 ve 95’tir.
- Görev 21 Hacking the Case için SkinData, SkinCatalog ve case_hack_ui.gd eklendi. Root Anahtarları, tekrarsız 12 kozmetik, garanti sayaçları ve üç slotlu envanter keys_changed, skin_unlocked ve skin_equipped sinyalleriyle çalışır.
- Görev 22 ile skill_tree_ui.gd ve GameManager üç Byte düğümünün aç/kapa durumunu kaydeder. code_block_spawner.gd ve code_block.gd, Kayan 0101 lazerini, sıralı RAM ödülünü ve ZIP bonusunu yönetir. chain_targets.gd zincirleri üç halkayla sınırlar. boss_ready ve run_ended blokları temizler.
