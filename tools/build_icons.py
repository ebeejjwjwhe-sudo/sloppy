# 16x16 ikonlari uretir:  python -X utf8 tools/build_icons.py
# Komutlar ';' ile ayrilir, koordinatlar 1..14 arasidir (dis cizgi otomatik eklenir):
#   R x y w h renk   dikdortgen      E x1 y1 x2 y2 renk  elips      L x1 y1 x2 y2 renk  cizgi
#   P x y x y ... renk  cokgen       D x y [x y ...] renk  nokta    O x1 y1 x2 y2 renk  ici bos elips
# Ust kenarlar otomatik aydinlanir, alt kenarlar koyulasir.
import os
from PIL import Image, ImageDraw

PAL = dict(k="16141c", w="f6f3ea", g="b9bcc9", d="686a7c", r="e63946", o="f58a33", y="ffd23f", l="6be35f", e="1f8f4d",
           c="5fe0f0", b="3f7cf0", n="26358c", p="9a5cf0", m="ff7ac0", s="ffc59a", t="a8693c", u="d8cfb8", v="5a3a8c", a="8a5a3a")

TREE = {
"click_damage": "R 4 7 8 7 s;R 4 2 1 6 s;R 6 1 1 7 s;R 8 1 1 7 s;R 10 2 1 6 s;R 12 5 2 3 s;R 1 5 2 2 s;R 3 6 2 2 s;R 5 10 5 1 o",
"attack_speed": "R 1 3 14 9 u;R 3 5 10 5 r;P 8 5 5 8 7 8 6 10 11 7 8 7 10 5 y;R 2 12 12 1 d",
"hit_area": "P 5 1 10 1 11 5 10 13 6 14 4 9 m;P 4 5 11 5 11 8 4 9 r;D 6 2 8 2 7 3 7 11 8 12 w",
"roach_explode_chance": "R 1 2 14 10 b;D 4 5 4 7 w;R 7 4 1 5 w;D 8 3 8 9 w;R 5 13 6 1 g;L 11 5 13 9 y",
"belt_area": "R 1 6 14 4 t;R 5 4 5 8 y;R 7 6 1 4 t;D 11 8 13 8 k;R 9 7 3 1 y",
"double_hit": "R 2 4 5 8 s;R 2 2 1 3 s;R 4 1 1 4 s;R 6 2 1 3 s;R 9 6 5 8 m;R 9 4 1 3 m;R 11 3 1 4 m;R 13 4 1 3 m",
"overclock": "E 2 7 13 13 k;E 4 7 10 11 w;E 6 8 8 10 y;R 12 9 3 2 d;D 4 4 7 3 10 4 r;D 4 5 7 4 10 5 o",
"finger_7": "R 3 7 9 7 s;R 2 3 1 5 s;R 4 1 1 7 s;R 6 1 1 7 s;R 8 1 1 7 s;R 10 2 1 6 s;R 12 4 1 5 s;R 14 7 1 3 s;R 5 11 4 1 r",
"finger_27": "R 1 7 14 3 o;R 1 10 1 5 s;R 3 10 1 5 s;R 5 10 1 5 s;R 7 10 1 5 s;R 9 10 1 5 s;R 11 10 1 5 s;R 13 10 1 5 s;R 3 3 1 4 s;R 7 2 1 5 s;R 11 3 1 4 s",
"finger_tensor": "R 5 1 9 9 p;R 2 5 9 9 v;L 2 5 5 1 m;L 10 13 13 9 m;R 5 8 3 4 s;D 4 7 6 6 8 7 s",
"finger_inf": "O 1 4 7 11 s;O 8 4 14 11 s;O 2 5 6 10 o;O 9 5 13 10 o;D 1 3 14 3 r",
"prompt_engineer": "R 1 2 14 11 g;R 2 4 12 8 k;L 3 5 5 7 l;L 5 7 3 9 l;R 7 9 4 1 l;D 3 3 r;D 5 3 y",
"gpu_loan": "R 1 4 14 8 e;E 3 5 8 10 k;D 5 7 6 8 g;E 9 5 13 10 k;R 2 12 10 1 y;R 10 1 5 4 w;D 12 2 12 3 r",
"crit_chance": "E 1 2 12 10 w;P 3 9 7 9 2 13 w;D 4 6 7 6 10 6 r;E 10 8 14 13 b;R 12 9 1 2 w;D 12 12 w",
"crit_damage": "R 2 3 12 10 k;R 3 4 10 8 b;P 3 12 7 7 10 10 12 8 12 12 e;E 9 4 12 7 y;R 1 1 6 3 r;D 3 2 5 2 w",
"big_crit": "E 1 2 14 11 l;P 4 10 8 10 3 14 l;D 5 6 10 6 k;R 5 8 6 1 k;D 5 9 10 9 k;D 11 7 11 8 c",
"first_strike": "R 2 2 8 11 u;E 4 3 7 6 b;R 3 7 6 1 d;R 3 9 5 1 d;P 12 4 14 9 11 8 13 14 8 8 11 9 y",
"execute": "R 1 3 14 10 g;R 1 3 14 3 n;R 11 4 2 1 r;L 4 7 10 12 r;L 5 7 11 12 r;L 10 7 4 12 r;L 11 7 5 12 r",
"boss_dmg": "E 3 5 12 14 t;P 3 6 3 2 6 5 8 1 10 5 13 2 13 6 y;D 6 9 10 9 r;R 6 11 4 1 k",
"jp_rage_unlock": "R 1 5 14 8 u;R 2 6 12 5 w;P 7 6 10 9 5 9 k;R 7 9 2 2 k;R 11 2 3 2 l",
"jp_rage_duration": "P 4 1 11 1 10 8 5 8 r;R 5 3 5 2 w;P 3 10 12 10 14 13 2 14 a;D 6 9 8 11 5 12 a;D 12 14 a",
"jp_rage_power": "P 8 1 12 6 10 6 13 11 11 14 5 14 2 10 5 6 6 8 o;P 8 6 10 10 9 14 6 14 5 10 7 9 y",
"jp_rage_nova": "R 3 6 10 7 w;P 9 7 9 11 5 9 k;R 9 8 2 1 k;D 1 3 3 1 13 1 14 4 1 14 14 14 y;L 2 4 4 5 o;L 12 4 13 3 o;R 7 1 1 4 r",
"storage_capacity": "R 2 2 12 4 p;R 2 6 12 4 b;R 2 10 12 4 e;R 6 1 3 14 t;R 6 6 3 3 y;D 7 7 k",
"byte_mult": "R 1 3 14 9 r;P 6 5 11 7 6 10 w;R 2 13 9 1 d;R 9 13 3 1 r;D 13 1 14 2 y",
"seo_spam": "O 2 2 10 10 b;O 3 3 9 9 b;E 4 4 8 8 c;L 10 10 14 14 t;L 11 10 14 13 t;D 5 5 w",
"jp_winrar_omurluk": "R 1 3 14 10 w;R 1 3 14 2 b;R 3 7 6 1 d;R 3 9 4 1 d;E 9 7 13 11 y;D 11 9 r;P 9 11 9 14 11 12 13 14 13 11 r",
"bug_bounty": "E 4 4 11 13 l;R 7 4 1 9 e;E 5 1 10 5 e;L 1 6 4 7 k;L 11 7 14 6 k;L 1 12 4 10 k;L 11 10 14 12 k;D 6 7 9 9 y",
"xp_boost": "R 1 1 14 14 b;R 4 6 2 6 w;R 4 3 2 2 w;R 7 6 2 6 w;R 9 6 3 2 w;R 11 7 2 5 w",
"slop_farm": "R 1 10 14 4 t;L 1 12 14 12 a;R 3 4 4 5 b;R 4 4 2 2 w;R 9 5 4 5 m;R 10 5 2 2 w;D 7 9 13 10 l;D 2 9 8 10 l",
"orb_respawn": "O 2 2 13 13 l;O 3 3 12 12 l;R 6 6 4 4 y;P 10 1 14 4 10 6 e;P 5 10 1 11 5 14 e",
"orb_split_chance": "E 1 6 8 14 k;E 3 8 5 10 d;L 7 6 10 3 t;D 11 2 y;D 12 1 13 3 o;E 9 9 14 14 k;D 11 11 d",
"slop_farm_2": "R 1 7 14 7 d;P 1 7 5 3 5 7 r;P 5 7 9 3 9 7 r;R 11 2 3 5 t;D 12 1 14 1 g;R 3 9 2 2 y;R 7 9 2 2 y;R 11 9 2 5 k",
"jp_altin_damar": "P 1 13 5 5 9 3 14 13 d;L 4 10 7 7 y;L 7 7 9 10 y;L 9 10 12 9 y;D 5 9 6 8 10 10 y;D 12 2 14 4 w",
"nft_gold": "R 1 1 14 14 y;R 3 3 10 10 b;E 5 4 10 9 t;D 6 6 9 6 w;R 6 8 4 1 k;R 4 10 8 3 r",
"slop_luck": "E 3 2 8 7 l;E 8 2 12 7 l;E 2 7 7 11 l;E 8 7 13 11 l;L 8 8 10 14 e;D 7 7 y",
"gpu_mine": "E 1 4 11 14 o;R 5 6 2 6 w;R 4 7 4 1 w;R 4 10 4 1 w;L 9 7 14 2 t;P 10 1 14 1 14 5 g",
"pack_modem_selalesi": "R 1 8 14 5 u;D 3 10 l;D 5 10 r;D 7 10 y;L 3 7 3 2 k;L 12 7 12 1 k;R 9 10 4 1 d;D 5 3 7 5 9 2 6 1 10 5 l",
"pack_arka_plan_isyani": "R 4 1 10 8 u;R 4 1 10 2 r;R 2 4 10 8 u;R 2 4 10 2 b;R 1 7 10 7 w;R 1 7 10 2 e;D 4 11 8 11 r",
"pack_firewall_alti": "R 1 8 14 6 r;L 1 11 14 11 u;D 5 8 5 9 5 10 10 8 10 9 10 10 3 12 3 13 8 12 8 13 12 12 u;P 4 7 5 2 7 5 9 1 11 7 o;P 6 7 8 4 9 7 y",
"swarm_bots": "R 3 1 10 8 u;R 4 2 8 5 e;D 6 4 9 4 l;R 6 6 4 1 l;R 4 10 8 4 w;P 7 9 9 9 9 12 8 14 7 12 r",
"intern_dmg": "R 1 6 14 7 g;D 3 8 5 8 7 8 9 8 11 8 13 8 k;D 3 10 13 10 k;R 5 10 7 1 k;P 9 1 13 1 11 5 r",
"intern_speed": "R 5 1 6 13 b;R 5 3 6 1 g;P 9 4 6 9 8 9 7 13 11 7 8 7 y;R 6 1 4 1 g",
"intern_more": "R 1 3 5 4 u;R 2 4 3 2 e;R 1 8 5 6 c;R 9 1 6 5 u;R 10 2 4 3 e;R 9 7 6 7 o;D 3 9 3 10 12 8 12 9 r",
"electric_bot_count": "R 1 4 14 9 w;L 1 4 7 9 d;L 14 4 8 9 d;E 10 1 14 5 r;D 12 3 w;L 1 13 5 8 g;L 14 13 10 8 g",
"bot_damage": "P 10 1 14 5 7 11 4 12 5 8 b;P 10 1 14 5 12 7 8 3 g;L 1 14 12 14 n;D 4 12 k",
"bot_speed": "P 7 1 14 13 1 13 r;R 7 5 2 4 w;R 7 10 2 2 w",
"chain_cc": "E 2 2 6 6 s;R 1 7 6 4 b;E 9 2 13 6 s;R 9 7 6 4 r;E 5 5 10 9 t;R 4 10 8 4 l",
"jp_chain_overload": "R 1 8 8 5 w;L 1 8 5 11 d;L 8 8 5 11 d;R 4 4 8 5 u;R 7 1 7 5 w;L 7 1 10 4 r;L 13 1 10 4 r",
"jp_twin_bot": "R 1 3 6 5 u;D 3 5 5 5 k;R 2 9 4 4 n;R 9 3 6 5 u;D 10 5 12 5 k;R 10 9 4 4 r;L 7 11 8 11 y",
"jp_rage_bots": "E 1 6 14 13 t;E 3 7 12 11 a;R 2 2 3 3 s;R 7 1 3 3 s;R 11 2 3 3 s;R 6 8 4 2 w",
"antivirus": "P 7 1 13 3 12 9 7 14 2 9 1 3 e;P 7 3 11 4 10 8 7 12 l;L 4 7 6 9 w;L 6 9 10 5 w",
"antivirus_rate": "R 1 2 12 4 w;R 2 3 4 2 l;R 1 8 9 6 e;R 2 9 7 1 c;O 8 6 13 11 y;L 12 11 14 14 y",
"antivirus_count": "E 1 5 6 10 y;D 3 7 k;R 7 7 8 2 y;R 11 9 1 2 y;R 13 9 1 3 y;D 9 2 11 1 11 3 13 2 m",
"swarm_summit": "R 1 1 14 9 n;R 2 2 12 1 p;D 3 5 5 4 7 6 9 4 11 5 y;L 3 5 7 6 c;L 7 6 11 5 c;R 6 11 4 3 t;R 7 9 2 2 k;D 7 8 8 8 s",
"max_hp": "O 1 2 14 14 b;O 3 5 12 13 b;R 0 9 16 7 z;E 6 8 9 11 r;R 1 12 14 2 z",
"max_hp_2": "R 1 6 8 8 u;R 3 9 3 5 a;P 1 6 5 2 9 6 r;D 10 5 11 4 12 6 b;L 10 8 13 5 b;L 11 11 14 6 b;D 10 10 y",
"max_hp_3": "P 1 13 5 9 10 9 14 13 a;P 7 1 10 9 5 9 o;R 6 4 3 1 w;R 5 7 5 1 w;R 4 10 8 1 o",
"run_duration": "E 1 7 14 14 r;R 1 4 4 4 r;R 11 4 4 4 r;R 3 2 10 3 r;E 5 7 10 12 w;D 7 8 7 11 6 9 9 10 k",
"drain_2": "R 4 2 8 12 k;D 6 4 r;D 6 7 8 7 10 7 6 9 8 9 10 9 g;L 1 4 14 10 c;L 1 10 14 4 c;D 3 3 12 12 w",
"heal_kill": "R 1 3 11 9 u;R 2 4 9 6 n;L 3 8 9 5 g;R 4 13 5 1 d;P 11 4 15 1 15 7 s;D 13 9 14 11 y",
"heal_kill_2": "E 5 1 10 6 s;R 4 1 8 2 b;R 6 5 4 1 a;R 3 7 10 7 b;L 9 13 13 8 g;D 13 7 14 9 g;R 5 9 3 3 w",
"heal_orb": "P 3 4 12 4 11 14 4 14 l;R 2 3 12 1 g;L 9 1 7 5 r;D 6 7 9 9 6 11 e;D 5 6 w",
"max_shield": "R 4 1 8 13 k;R 5 2 6 10 c;L 6 9 9 4 w;L 5 12 10 12 b;L 9 3 7 6 w",
"nokia": "R 4 2 8 12 n;R 5 4 6 4 l;D 6 6 8 6 k;D 5 9 7 9 9 9 5 11 7 11 9 11 w;R 10 1 2 2 n;D 1 13 2 11 13 13 y",
"shield_kill": "R 1 4 14 7 w;R 2 6 12 3 d;R 2 6 2 3 l;R 5 12 6 1 g;D 12 2 13 1 y",
"armor": "R 3 1 9 13 p;R 4 2 3 3 k;D 5 3 c;L 4 10 10 5 w;L 6 12 11 8 w",
"recoil": "R 3 5 8 9 y;R 3 2 1 4 y;R 5 1 1 5 y;R 7 1 1 5 y;R 9 2 1 4 y;R 11 6 3 3 y;R 3 12 8 2 o",
"swarm_armor_per_enemy": "E 1 1 5 5 s;E 6 1 10 5 s;E 10 2 14 6 s;E 3 6 7 10 s;E 8 6 12 10 s;R 1 10 14 4 d;R 3 11 2 2 g;R 8 11 2 2 g",
"jp_parry_unlock": "R 1 6 8 7 t;R 1 6 8 2 u;R 4 6 2 7 y;P 9 1 14 4 9 7 c;R 5 3 5 2 c",
"jp_parry_window": "O 1 1 14 14 c;O 4 4 11 11 w;R 7 1 1 4 r;R 7 11 1 4 r;R 1 7 4 1 r;R 11 7 4 1 r;D 7 7 y",
"jp_parry_lightning": "P 9 0 3 8 7 8 5 15 13 6 8 6 11 1 y;D 2 3 13 12 3 13 c",
"jp_parry_explode": "P 7 0 9 4 14 2 11 7 15 10 10 10 9 15 6 11 1 13 4 8 0 5 5 5 o;E 5 5 10 10 y;D 7 7 w",
"jp_parry_golden": "E 2 2 13 13 y;E 4 4 11 11 o;R 7 5 2 6 y;D 5 4 4 5 w",
"core_gpt": "P 1 6 7 1 14 6 r;R 2 6 12 8 u;R 4 8 8 6 d;R 5 9 6 3 k;D 6 10 9 10 l",
"core_halu": "E 2 1 13 9 m;D 5 3 10 4 7 6 w;R 6 9 4 5 u;D 7 11 c;O 1 0 14 10 p",
"core_undo": "O 3 4 12 13 l;O 4 5 11 12 l;R 1 9 5 6 z;P 1 5 7 1 7 8 e",
"core_union": "R 6 6 4 8 s;R 4 2 8 5 r;L 6 2 6 6 a;L 8 2 8 6 a;L 10 2 10 6 a;R 5 11 6 3 b",
"core_agi": "O 3 0 12 4 y;R 3 5 10 8 g;R 4 7 3 3 c;R 9 7 3 3 c;D 5 8 10 8 k;R 5 11 6 1 k;D 1 7 14 7 y",
"guard": "E 5 1 10 6 s;R 4 1 8 2 n;R 6 5 4 1 k;R 4 7 8 5 n;D 6 8 y;R 2 9 2 5 w;R 12 9 2 5 w;R 3 11 10 1 w",
"guard_dmg": "P 6 1 10 2 11 8 8 14 4 13 4 7 a;P 4 6 11 5 11 8 4 9 y;D 6 11 7 12 t",
"guard_speed": "P 4 3 11 3 9 8 11 13 4 13 6 8 o;R 5 4 6 1 w;R 2 14 12 1 r;D 7 1 9 0 g",
"guard_multi": "P 2 2 6 3 6 11 2 12 b;P 2 5 6 5 6 7 2 8 w;P 9 4 13 3 14 12 10 14 r;P 9 7 13 6 13 8 9 9 w",
"guard_night": "E 3 1 13 12 y;E 1 0 9 10 z;R 8 9 6 5 n;R 10 7 3 2 s;D 2 11 4 13 5 5 w",
"jp_guard_push": "P 1 6 5 6 10 2 10 12 5 9 1 9 r;R 10 3 1 9 w;D 12 4 13 7 12 10 y;R 3 9 2 5 g",
"unknown": "P 3 1 9 1 12 4 12 14 3 14 w;P 9 1 12 4 9 4 g;R 6 6 3 1 d;R 8 7 1 2 d;D 7 9 7 11 d",
}

DEX = {
"parmak_corbasi": "E 1 7 14 14 r;R 1 6 14 4 w;R 3 2 1 6 s;R 6 1 1 7 s;R 9 2 1 6 s;R 12 3 1 5 s",
"karpuz_kedi": "E 2 4 13 14 e;E 4 6 11 13 r;P 2 6 2 1 6 4 e;P 9 4 13 1 13 6 e;D 6 8 10 8 k;R 7 10 2 1 k",
"buzdolabi_ceo": "R 3 1 9 13 g;L 3 6 11 6 d;R 10 3 1 2 k;D 5 4 8 4 k;P 6 7 9 7 8 12 7 12 r",
"sonsuz_merdiven": "R 1 11 5 3 g;R 4 8 5 3 g;R 7 5 5 3 g;R 10 2 4 3 g;R 1 2 4 2 p;R 3 4 3 2 p",
"tost_kopek": "R 3 5 10 9 o;R 4 6 8 7 u;R 1 5 3 5 t;R 12 5 3 5 t;D 6 8 9 8 k;R 7 10 2 2 k;R 5 2 2 3 w",
"domates_8k": "E 1 3 14 14 r;P 7 5 3 2 7 3 8 0 9 3 13 2 e;R 4 7 8 4 k;D 5 8 5 9 7 8 7 9 9 9 10 8 w",
"lorem_tabela": "R 1 2 14 7 e;R 3 4 4 1 w;R 8 4 5 1 w;R 3 6 7 1 w;R 7 9 2 6 g",
"wifi_baligi": "E 4 4 14 11 c;P 5 7 1 3 1 12 b;D 11 6 k;O 6 5 9 10 w",
"ucgen_bisiklet": "P 4 6 7 13 1 13 k;P 11 6 14 13 8 13 k;L 4 8 11 8 r;L 7 4 11 8 r;R 5 3 4 1 t;R 10 3 3 1 g",
"gozluklu_gozluk": "O 1 6 7 12 k;O 8 6 14 12 k;R 2 7 5 5 c;R 9 7 5 5 c;O 2 2 6 5 r;O 9 2 13 5 r;D 7 3 8 3 r",
"bacakli_tv": "R 2 2 12 8 t;R 3 3 7 6 c;D 5 5 8 5 k;D 12 4 12 6 y;L 4 10 3 14 k;L 11 10 12 14 k;L 6 0 8 2 g",
"prompt_kagidi": "R 3 1 10 13 w;R 5 3 6 1 b;R 5 5 6 1 d;R 5 7 4 1 d;R 5 9 6 1 r;R 5 11 5 1 r",
"ucan_simit": "O 3 5 12 13 t;O 4 6 11 12 o;O 5 7 10 11 t;P 3 7 0 2 5 5 w;P 12 7 15 2 10 5 w;D 5 6 9 12 w",
"cift_kupa": "R 4 4 8 9 b;O 1 5 5 10 b;O 10 5 14 10 b;R 5 4 6 1 a;D 6 2 9 1 g;D 7 8 w",
"piksel_muz": "P 3 1 6 1 6 7 9 10 14 11 12 14 6 13 3 9 y;D 4 1 13 12 a",
"timsah_ucak": "R 2 6 12 4 e;P 5 6 10 6 8 1 g;P 5 9 10 9 8 14 g;P 14 6 15 9 11 9 l;D 12 6 y;D 2 5 1 4 e;R 10 9 4 1 w",
"kahve_balerini": "P 4 1 11 1 10 6 5 6 w;R 5 1 6 1 a;P 7 6 14 9 1 9 m;L 6 9 5 14 s;L 9 9 12 13 s",
"kubik_ay": "R 3 3 9 9 g;R 3 3 9 3 w;R 5 7 2 2 d;R 9 9 2 2 d;D 1 1 14 2 13 13 y",
"hazine_404": "R 1 6 14 8 t;R 1 3 14 4 a;R 6 6 4 3 y;D 7 7 k;D 3 4 5 4 10 4 12 4 r;D 3 10 11 11 y",
"halu_mantari": "E 1 1 14 10 p;D 4 4 8 3 11 5 7 6 y;R 5 9 6 5 u;D 6 11 9 11 k",
"kaset_yilan": "R 1 6 9 7 k;E 2 8 4 10 w;E 6 8 8 10 w;L 9 7 12 4 l;L 12 4 11 1 l;E 9 0 13 3 l;D 11 1 k;D 14 2 r",
"internet_yedegi": "R 2 1 12 13 b;R 4 1 7 4 g;R 8 2 2 2 k;E 4 6 11 13 e;L 4 9 11 9 c;L 7 6 7 13 c",
"altin_fare": "E 3 4 12 14 y;L 7 4 7 8 o;L 4 8 11 8 o;L 7 3 10 1 g;D 5 6 w",
"prompt_prompt": "R 1 1 14 13 k;R 3 3 10 9 e;R 5 5 6 5 k;D 7 7 8 7 l;L 5 5 5 9 l",
"dogru_el": "R 4 6 8 8 s;R 4 2 1 5 s;R 6 1 1 6 s;R 8 1 1 6 s;R 10 2 1 5 s;P 12 8 14 6 14 9 11 12 s;D 1 2 14 1 1 13 y",
"kara_delik_kutu": "P 3 5 12 5 11 14 4 14 g;E 1 1 14 7 p;E 3 2 12 6 k;L 6 8 6 12 d;L 9 8 9 12 d",
"insan_resmi": "R 1 1 14 13 y;R 3 3 10 9 w;O 5 4 9 7 k;L 7 7 7 10 k;D 5 8 9 8 k;D 11 4 o",
"dosya_yok": "R 3 1 9 13 v;L 1 2 14 13 r;L 14 2 1 13 r;D 7 7 w",
"dev_uykusu": "R 1 9 14 4 b;R 1 6 4 4 w;E 3 5 7 9 s;R 6 8 9 3 n;R 9 1 3 1 c;D 11 2 10 3 c;R 9 4 3 1 c",
"son_floppy": "R 1 1 13 13 r;R 4 1 6 5 g;R 8 2 1 3 k;R 3 8 9 6 w;E 5 9 9 13 y;D 7 11 o",
}

RGB = {k: tuple(int(v[i:i + 2], 16) for i in (0, 2, 4)) + (255,) for k, v in PAL.items()}
RGB["z"] = (0, 0, 0, 0)

def render(code):
    im = Image.new("RGBA", (16, 16)); d = ImageDraw.Draw(im)
    for op in code.split(";"):
        a = op.split(); kind, col = a[0], RGB[a[-1]]; n = list(map(int, a[1:-1]))
        if kind == "R": d.rectangle([n[0], n[1], n[0] + n[2] - 1, n[1] + n[3] - 1], fill=col)
        elif kind == "E": d.ellipse(n, fill=col)
        elif kind == "O": d.ellipse(n, outline=col)
        elif kind == "L": d.line(n, fill=col)
        elif kind == "P": d.polygon(n, fill=col)
        elif kind == "D": d.point(n, fill=col)
        else: raise ValueError(op)
    src = im.load(); out = im.copy(); px = out.load()
    solid = lambda x, y: 0 <= x < 16 and 0 <= y < 16 and src[x, y][3] > 0
    ink = (18, 16, 24, 255)
    for y in range(16):
        for x in range(16):
            if solid(x, y):
                r, g, b, _ = src[x, y]
                if not solid(x, y - 1): px[x, y] = tuple(int(c + (255 - c) * .32) for c in (r, g, b)) + (255,)
                elif not solid(x, y + 1): px[x, y] = tuple(int(c * .70) for c in (r, g, b)) + (255,)
            elif any(solid(x + i, y + j) for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))): px[x, y] = ink
    return out

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "sprites")
for folder, table in (("upgrades", TREE), ("slopdex", DEX)):
    os.makedirs(os.path.join(ROOT, folder), exist_ok=True)
    for name, code in table.items():
        render(code).save(os.path.join(ROOT, folder, name + ".png"))
print(len(TREE), "yetenek,", len(DEX), "slopdex ikonu")
