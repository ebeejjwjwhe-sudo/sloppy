# 16x16 ikonlari uretir:  python -X utf8 tools/build_icons.py
# Komutlar ';' ile ayrilir, koordinatlar 1..14 arasidir (dis cizgi otomatik eklenir):
#   R x y w h renk   dikdortgen      E x1 y1 x2 y2 renk  elips      L x1 y1 x2 y2 renk  cizgi
#   P x y x y ... renk  cokgen       D x y [x y ...] renk  nokta    O x1 y1 x2 y2 renk  ici bos elips
# Ust kenarlar otomatik aydinlanir, alt kenarlar koyulasir.
# Yalniz bir takim icin klasorunu ver: python -X utf8 tools/build_icons.py w3/icons
# World 2 ve World 3 ikonlari ayni komutlarla yazilir ama 32x32 cizilir: her sekil pixel_lab ile hacim, isik ve golge kazanir.
import math
import os
import sys
from PIL import Image, ImageDraw
from pixel_lab import Lab, mix

PAL = dict(k="16141c", w="f6f3ea", g="b9bcc9", d="686a7c", r="e63946", o="f58a33", y="ffd23f", l="6be35f", e="1f8f4d",
           c="5fe0f0", b="3f7cf0", n="26358c", p="9a5cf0", m="ff7ac0", s="ffc59a", t="a8693c", u="d8cfb8", v="5a3a8c", a="8a5a3a")

TREE = {
"kes_makas": "O 2 9 6 13 r;O 9 9 13 13 r;L 5 9 11 1 g;L 10 9 4 1 g;D 7 5 8 5 k",
"kes_tutkal": "R 5 5 5 9 y;R 5 2 5 3 w;R 4 5 7 1 k;R 6 8 3 3 r;E 9 11 13 14 w",
"kes_dmg": "R 1 4 14 7 r;R 2 4 2 3 w;R 5 4 2 3 w;R 8 4 2 3 w;R 11 4 2 3 w;R 2 9 2 2 w;R 5 9 2 2 w;R 8 9 2 2 w;R 11 9 2 2 w;L 2 5 12 5 g",
"kes_hiz": "P 1 5 5 5 8 8 13 9 14 12 1 12 r;R 1 12 14 2 w;D 3 13 l;D 7 13 y;D 11 13 c;L 5 6 7 8 w",
"kes_bant": "E 1 3 11 13 t;E 4 6 8 10 w;R 8 11 7 3 t;D 14 11 14 13 w",
"kes_poset": "R 2 3 12 11 c;R 2 3 12 2 b;E 5 7 10 12 o;D 4 5 w;L 3 6 3 11 w",
"kes_kofte": "E 2 4 13 9 a;R 2 9 12 2 l;E 2 10 13 13 t;D 5 6 8 5 11 6 y;L 3 3 1 1 k;L 12 3 14 1 k",
"kes_slak": "P 8 1 10 5 14 4 11 8 14 12 9 10 7 14 6 10 1 11 4 8 1 4 6 5 y;R 6 7 4 2 r",
"kes_alkis": "R 2 6 5 6 s;R 2 3 1 3 s;R 4 2 1 4 s;R 6 3 1 3 s;R 9 6 5 6 s;R 9 3 1 3 s;R 11 2 1 4 s;R 13 3 1 3 s;L 1 13 3 14 y;L 12 14 14 13 y",
"kes_kafa": "E 4 1 10 6 o;D 6 3 8 3 k;E 3 7 11 13 m;D 5 9 9 9 k;R 6 11 3 1 r;L 3 7 11 7 w",
"kes_aile": "E 1 2 5 6 l;E 6 1 10 5 c;E 10 4 14 8 o;R 1 8 4 5 l;R 6 7 4 6 c;R 10 10 4 4 o;D 3 4 8 3 12 6 k",
"kes_dikis": "E 3 5 11 13 k;D 5 7 w;L 9 5 12 2 t;D 12 1 13 2 14 1 y;L 4 10 10 8 w;L 5 9 6 11 w;L 8 8 9 10 w",
"kes_album": "R 1 2 14 12 a;R 2 3 12 10 u;R 3 4 4 4 c;R 8 4 4 4 m;R 3 9 4 3 l;R 8 9 4 3 o;D 5 5 10 5 k",
"kes_es": "P 3 1 7 1 7 8 12 10 13 13 5 13 3 10 b;R 3 3 5 1 w;R 3 5 5 1 w;E 10 10 13 13 r;P 10 3 11 1 12 2 13 1 14 3 12 6 r",
"kes_orijinal": "P 1 5 6 1 14 1 14 13 6 13 1 8 y;E 3 5 5 7 k;R 7 4 6 1 r;R 7 7 6 1 k;R 7 10 4 1 k",
"kes_geri": "P 7 1 11 6 3 6 l;P 1 13 3 7 7 12 l;P 14 13 12 7 8 12 l;R 6 8 3 3 w",
"kes_oto": "R 3 1 10 7 u;R 4 2 8 4 e;D 6 4 9 4 l;R 5 9 6 5 o;E 1 9 4 12 w;E 11 9 14 12 w;L 4 12 11 12 w",
"kes_dmg_2": "R 2 2 11 12 c;R 3 3 9 4 w;R 4 7 7 2 r;R 4 9 7 2 w;R 4 11 7 1 r;D 6 9 8 9 k",
"kes_dmg_3": "E 1 3 14 13 r;R 2 6 12 2 w;R 3 9 10 2 w;D 4 6 6 6 8 6 10 6 12 6 k;D 5 9 7 9 9 9 11 9 k",
"gece": "L 7 0 7 4 g;P 3 7 6 4 9 4 12 7 r;E 4 6 11 12 n;D 6 9 9 9 w;L 13 6 13 11 u;D 13 12 y",
"arayuz": "R 1 2 14 4 d;R 2 3 8 2 l;L 9 6 4 13 g;L 6 6 11 13 g;O 2 10 5 14 r;O 10 10 13 14 r",
"core_ikiz": "R 1 1 8 9 w;R 5 5 9 9 w;R 5 5 9 2 b;E 2 3 6 7 o;E 7 8 11 12 o",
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
"first_strike": "R 2 7 11 3 r;P 6 7 10 7 6 2 4 2 b;P 6 9 10 9 6 14 4 14 b;P 1 3 3 3 4 7 2 7 b;R 13 5 1 7 k;D 10 7 11 7 c;D 14 8 y",
"execute": "R 7 6 2 9 g;R 4 1 1 5 g;R 7 1 2 5 g;R 11 1 1 5 g;R 4 5 8 1 g;E 3 6 12 11 y;L 4 8 11 7 o;L 4 10 11 9 o;D 5 12 11 12 r",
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
"slop_farm": "P 4 3 10 2 13 6 12 11 7 14 5 12 9 10 10 7 8 5 4 6 o;P 5 11 2 10 3 14 m;D 5 4 k;L 4 3 1 1 r;L 4 5 1 5 r;D 11 5 11 8 9 11 r",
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
"run_duration": "P 8 1 14 4 8 7 2 4 l;P 2 4 7 7 7 14 2 11 a;P 14 4 8 7 8 14 14 11 t;D 4 8 6 9 k;D 10 9 12 8 k;D 1 1 14 1 2 14 c",
"drain_2": "R 4 2 8 12 k;D 6 4 r;D 6 7 8 7 10 7 6 9 8 9 10 9 g;L 1 4 14 10 c;L 1 10 14 4 c;D 3 3 12 12 w",
"heal_kill": "R 1 3 11 9 u;R 2 4 9 6 n;L 3 8 9 5 g;R 4 13 5 1 d;P 11 4 15 1 15 7 s;D 13 9 14 11 y",
"heal_kill_2": "E 5 1 10 6 s;R 4 1 8 2 b;R 6 5 4 1 a;R 3 7 10 7 b;L 9 13 13 8 g;D 13 7 14 9 g;R 5 9 3 3 w",
"heal_orb": "P 3 4 12 4 11 14 4 14 l;R 2 3 12 1 g;L 9 1 7 5 r;D 6 7 9 9 6 11 e;D 5 6 w",
"max_shield": "R 4 1 8 13 k;R 5 2 6 10 c;L 6 9 9 4 w;L 5 12 10 12 b;L 9 3 7 6 w",
"nokia": "R 4 2 8 12 n;R 5 4 6 4 l;D 6 6 8 6 k;D 5 9 7 9 9 9 5 11 7 11 9 11 w;R 10 1 2 2 n;D 1 13 2 11 13 13 y",
"shield_kill": "R 1 4 14 7 w;R 2 6 12 3 d;R 2 6 2 3 l;R 5 12 6 1 g;D 12 2 13 1 y",
"armor": "R 4 3 8 11 t;E 4 1 11 4 u;D 6 7 9 7 k;R 6 10 4 1 k;L 13 2 13 10 o;L 2 8 3 9 a;R 5 14 2 1 a;R 9 14 2 1 a",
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

# World 2 kartlari (tools/build_world2.py). Dosya adi w2_<kart>.
TREE2 = {
"bodrum": "R 1 6 14 8 t;R 3 8 10 6 k;R 4 1 8 5 u;R 6 2 3 3 r;P 5 8 10 8 9 12 6 12 p;D 6 10 9 10 y;L 11 13 13 9 o",
"kablo": "O 2 2 13 13 o;O 3 3 12 12 y;R 5 6 6 5 w;R 6 3 1 3 g;R 9 3 1 3 g;D 6 8 9 8 k;D 1 12 13 1 c",
"tornavida": "P 1 11 4 14 9 9 6 6 r;L 3 10 6 7 y;P 8 7 9 8 14 3 13 1 11 2 g;D 14 1 13 2 w",
"dayi_hasar": "P 6 1 10 2 11 8 8 14 4 13 4 7 a;P 4 6 11 5 11 8 4 9 b;D 6 11 7 12 t;R 11 11 3 3 y",
"dayi_hiz": "E 2 2 13 13 w;L 7 7 7 4 k;L 7 7 10 9 k;R 6 0 4 2 r;D 3 7 12 7 7 12 d",
"dayi_cift": "P 1 3 5 2 6 11 2 12 a;P 1 6 5 5 5 7 2 8 y;P 9 3 13 2 14 11 10 12 a;P 9 6 13 5 13 7 9 8 r",
"dayi_hop": "R 1 2 14 9 w;P 4 10 8 10 3 14 w;R 3 4 1 5 r;R 5 4 1 5 r;D 4 6 r;R 7 4 1 5 r;R 9 4 1 5 r;D 8 4 8 8 r;R 11 4 1 3 r;D 11 8 r",
"fan_hasar": "R 1 1 14 14 d;E 2 2 13 13 k;P 7 7 7 2 11 3 g;P 7 7 13 7 12 11 g;P 7 7 7 13 3 12 g;P 7 7 2 7 3 3 g;E 5 5 9 9 y",
"fan_itme": "E 1 4 7 11 g;E 3 6 5 9 k;L 9 5 14 4 c;L 9 8 14 8 c;L 9 11 14 12 c;D 12 3 12 9 w",
"fan_toz": "R 2 6 9 4 w;P 11 5 14 7 11 10 r;P 5 6 8 1 9 6 b;P 5 9 8 14 9 9 b;D 4 7 6 7 8 7 b;L 0 7 1 8 o",
"stajyer_hasar": "R 1 1 14 14 e;L 1 5 14 5 w;L 1 9 14 9 w;L 5 1 5 14 w;L 10 1 10 14 w;R 6 6 4 3 y",
"stajyer_alan": "E 1 2 5 6 s;E 6 1 10 5 s;E 10 2 14 6 s;R 1 7 14 4 b;L 1 13 14 6 r;L 1 14 14 7 r",
"stajyer_kosu": "R 4 4 7 10 w;R 3 3 9 2 a;R 4 7 7 3 e;D 6 1 8 0 9 2 g;L 0 6 2 6 c;L 0 9 2 9 c;L 0 12 2 12 c",
"bot_hasar": "R 1 2 14 10 w;R 1 2 14 2 b;R 3 6 9 1 d;R 3 8 6 2 y;D 13 2 r;P 9 9 15 11 11 14 r",
"bot_zincir": "E 1 1 5 5 s;E 10 1 14 5 s;E 1 9 5 13 s;E 10 9 14 13 s;E 5 5 10 10 r;L 4 4 11 11 y;L 11 4 4 11 y",
"bot_kritik": "R 1 3 14 10 r;R 3 5 2 4 w;D 3 10 4 10 w;R 7 5 2 4 w;D 7 10 8 10 w;R 11 5 2 4 w;D 11 10 12 10 w",
"macun_hasar": "P 1 3 13 3 7 14 y;R 1 1 13 2 t;E 3 5 5 7 r;E 8 5 10 7 r;E 6 9 8 11 r;D 6 4 7 8 w",
"macun_sure": "O 2 2 13 13 r;E 4 4 11 11 w;R 5 6 2 4 k;R 8 6 1 4 k;R 10 6 1 4 k;L 3 12 12 3 r",
"macun_yavas": "R 1 4 14 9 r;R 2 5 12 7 o;E 4 6 10 11 g;D 5 5 11 8 9 12 g;D 1 3 4 3 7 3 10 3 13 3 y;D 1 13 4 13 7 13 10 13 13 13 y",
"yazici_hasar": "R 2 1 11 13 w;R 4 3 7 1 k;R 4 5 6 1 d;R 4 7 7 1 d;R 4 9 4 1 r;E 9 9 13 13 r;D 10 11 12 11 y",
"yazici_sikisma": "P 3 1 12 1 12 6 9 8 12 10 12 14 3 14 5 10 3 7 w;L 1 12 5 8 e;L 5 8 14 2 e;L 1 13 5 9 l;L 5 9 14 3 l",
"yazici_hiz": "R 3 1 10 13 w;L 5 4 10 4 g;L 5 7 9 7 g;L 5 10 10 10 g;P 9 5 6 9 8 9 7 13 12 8 10 8 11 5 y",
"cay_guc": "P 4 3 11 3 9 8 11 13 4 13 6 8 r;R 4 3 8 2 w;R 2 14 12 1 w;D 6 1 9 0 6 2 g;D 7 6 7 10 o",
"cay_alan": "L 7 1 2 10 d;L 7 1 12 10 d;E 1 9 14 13 y;P 4 6 7 6 6 10 5 10 r;P 9 6 12 6 11 10 10 10 r;D 7 0 8 0 g",
"psu_hasar": "R 1 4 14 7 g;P 1 4 4 6 2 8 5 10 1 11 w;P 14 4 10 6 13 8 9 10 14 11 w;R 6 5 3 5 y;D 7 7 k",
"psu_hiz": "R 1 9 13 5 w;E 3 10 5 12 k;E 9 10 11 12 k;L 13 11 14 4 k;L 14 4 6 4 k;R 3 2 4 4 w;D 4 3 4 4 k",
"psu_alan": "E 2 6 7 12 a;E 8 6 13 12 a;D 4 7 10 7 u;D 3 11 9 11 k;L 4 4 5 1 g;L 9 4 10 1 g;D 5 3 10 3 w",
"gpu_hasar": "R 1 4 14 7 k;E 2 5 7 10 g;E 8 5 13 10 g;D 4 7 10 7 r;R 3 11 8 2 y;R 9 0 6 5 w;D 10 2 12 2 13 3 r",
"gpu_isi": "R 1 1 14 11 k;R 2 2 4 9 b;R 6 2 4 9 p;R 10 2 4 9 m;D 3 5 7 5 11 5 3 7 7 7 11 7 w;R 5 13 6 1 g",
"gpu_menzil": "R 1 2 14 6 k;E 2 3 6 7 g;E 8 3 12 7 g;R 9 8 2 5 y;P 9 13 10 13 10 14 s;R 9 8 2 1 r;R 2 14 12 1 a",
"hiz_1": "P 1 3 9 1 9 11 1 13 g;R 10 5 4 9 d;E 3 5 7 9 o;P 3 6 3 3 5 5 o;P 7 6 7 3 5 5 o;D 4 7 6 7 k",
"menzil_1": "P 7 5 14 11 1 11 u;P 7 7 11 10 4 10 z;L 7 4 7 2 d;L 7 2 9 1 d;D 2 3 1 5 3 1 13 3 14 5 12 1 c",
"hasar_1": "R 1 1 14 12 n;L 3 3 8 3 w;L 3 5 11 5 c;L 3 7 9 7 w;R 3 9 9 2 y;R 5 13 6 1 g",
"kritik": "P 3 5 11 5 13 8 8 14 6 14 1 8 r;D 4 7 7 8 10 7 6 10 9 10 7 12 y;P 3 4 7 6 11 4 9 2 5 2 e;R 7 0 1 3 e",
"kritik_guc": "E 4 4 11 11 w;L 7 0 7 2 r;L 7 13 7 15 b;L 0 7 2 7 l;L 13 7 15 7 p;D 2 2 12 12 y;D 12 2 2 12 m;E 6 6 9 9 y",
"zirh_del": "P 7 1 9 5 14 5 10 8 12 13 7 10 3 13 4 8 1 5 5 5 g;E 6 5 9 8 k;D 7 6 w",
"pin": "R 2 7 2 7 y;R 5 7 2 7 y;R 8 7 2 7 y;R 11 7 2 7 y;R 1 4 13 3 e;D 12 1 13 2 14 1 13 0 w",
"usta": "E 4 1 10 8 s;R 4 1 7 2 d;R 5 5 2 2 c;R 8 5 2 2 c;D 7 7 a;R 3 9 9 6 b;L 11 14 14 9 r;D 14 8 g",
"hasar_2": "R 3 3 9 11 g;R 5 1 5 3 d;R 4 7 7 5 c;D 5 5 8 6 w;D 1 1 2 3 13 2 14 4 0 6 c;R 5 9 5 1 w",
"hiz_2": "R 6 1 3 9 w;E 4 9 10 14 r;R 7 3 1 8 r;D 10 3 11 3 10 5 11 5 10 7 d;L 12 2 14 4 r;L 14 2 12 4 r",
"boss_hasar": "R 1 2 14 9 r;P 3 10 8 10 3 14 r;R 3 4 1 5 w;R 5 4 1 5 w;D 4 4 4 6 w;R 7 4 1 5 w;R 9 4 1 3 w;D 9 8 11 8 12 4 12 6 w",
"hasar_3": "O 1 5 14 10 p;O 5 1 10 14 c;E 6 6 9 9 y;P 6 8 8 6 12 2 13 3 9 9 r",
"kidem": "R 1 3 13 10 w;R 2 4 11 6 b;P 2 9 5 5 8 9 e;P 6 9 9 6 12 9 l;E 10 4 11 5 y;R 9 9 6 6 p;D 10 11 13 11 11 13 12 13 w",
"hasar_4": "R 1 9 14 5 a;E 3 1 11 9 g;R 4 3 6 4 k;D 5 4 8 4 l;L 5 6 8 6 l;P 10 9 13 9 12 12 11 12 r;L 7 0 7 1 r",
"hurda_1": "R 1 7 11 5 a;E 2 10 5 14 k;E 9 10 12 14 k;P 9 6 14 2 14 7 r;R 3 4 4 3 g;D 7 5 8 4 d",
"lehim_1": "E 2 3 11 12 g;E 5 6 8 9 k;O 3 4 10 11 w;L 11 8 14 13 g;D 14 14 y",
"lehim_2": "P 1 13 3 14 8 9 6 7 r;P 7 8 8 9 12 4 11 3 g;L 12 3 14 1 d;D 13 0 14 3 12 1 o;D 3 11 y",
"tekrar": "R 1 2 14 12 u;R 1 2 14 3 b;R 3 7 9 1 d;R 3 9 6 1 d;R 8 10 5 3 g;P 10 6 14 9 11 9 12 13 w",
"erken": "E 3 4 12 13 r;P 3 5 1 1 6 4 r;P 12 5 14 1 9 4 r;D 5 7 10 7 y;L 5 10 10 10 k;D 6 11 9 11 w",
"harclik": "R 1 2 14 9 k;R 2 3 12 7 r;P 6 4 10 6 6 9 w;R 5 11 6 1 d;R 3 13 10 1 g;E 11 8 15 13 y",
"hurda_2": "E 4 1 10 7 s;R 3 2 9 2 a;R 4 1 7 1 a;R 3 8 9 6 e;L 11 9 14 6 s;E 11 2 15 6 y;D 13 4 o",
"taki": "P 7 13 1 7 2 3 5 3 7 5 9 3 12 3 13 7 r;D 4 4 3 5 w;R 9 9 6 5 b;D 10 11 12 11 13 11 w",
"faiz": "R 1 1 13 13 y;R 3 3 9 9 p;E 4 4 9 10 t;D 5 6 8 6 w;R 5 8 4 1 k;R 9 10 6 5 r;D 10 12 12 12 w",
"toptan": "R 1 7 6 7 t;R 8 7 6 7 t;R 4 1 7 6 t;R 3 7 1 3 y;R 10 7 1 3 y;R 7 1 1 3 y",
"turbo": "R 1 5 14 8 u;E 3 4 12 12 r;P 6 5 11 8 6 11 w;D 2 2 7 1 13 2 y",
"kasadan": "R 1 5 13 9 d;R 2 6 11 7 k;E 3 7 6 10 r;R 8 7 2 5 y;P 11 7 13 7 12 11 w;D 4 11 5 11 c",
"hurda_3": "L 1 13 5 9 r;L 2 14 6 10 r;L 5 9 9 5 o;L 6 10 10 6 o;L 9 5 13 1 y;L 10 6 14 2 y;L 10 4 14 4 o",
"hurda_4": "R 1 9 9 5 d;L 10 11 14 11 k;R 2 8 7 2 y;D 3 6 6 5 8 6 o;D 4 3 7 2 g;R 2 14 7 1 o",
"hurda_5": "E 2 1 12 5 b;R 2 3 11 9 b;E 2 9 12 14 b;L 2 6 12 6 c;L 2 10 12 10 c;R 7 5 7 6 y;D 10 6 10 8 10 9 e",
"can_1": "R 1 3 10 11 b;R 3 3 6 4 g;R 3 9 6 4 w;E 8 7 15 12 w;D 10 9 12 10 u;R 12 0 3 5 c",
"sogut_1": "E 2 1 12 10 c;E 5 4 9 7 w;L 7 1 7 4 b;L 3 8 5 6 b;L 11 8 9 6 b;R 6 10 3 3 g;R 3 13 9 2 g",
"filtre": "P 4 1 10 1 10 7 14 10 13 13 9 13 4 9 w;R 4 1 7 2 r;R 4 4 7 1 r;D 10 11 11 12 k;D 1 3 2 6 1 9 g",
"pencere": "R 1 1 13 13 a;R 3 3 4 9 c;R 8 3 4 9 c;P 9 2 14 1 14 13 9 12 w;L 3 5 6 4 w;D 0 6 0 9 c",
"can_2": "R 1 1 13 13 b;R 4 1 7 5 g;R 8 2 2 3 k;R 3 8 9 6 w;R 11 11 3 3 r;D 12 12 w",
"kilit": "R 1 3 14 10 w;R 3 6 5 5 g;R 4 7 3 3 w;L 4 8 5 9 e;L 5 9 8 5 e;E 10 6 13 9 c;D 10 11 12 11 b",
"kapi": "E 1 2 13 14 t;E 9 1 15 6 w;D 4 5 7 8 4 10 9 11 6 12 10 8 a;D 6 4 3 8 v",
"sogut_2": "R 1 6 14 7 c;R 2 7 3 3 w;R 6 7 3 3 w;R 10 7 3 3 w;P 4 1 8 1 8 5 4 5 c;D 5 2 w",
"kirmizi": "R 1 2 13 4 d;R 1 7 13 4 d;D 3 3 3 8 r;D 5 3 5 8 y;L 8 3 12 3 k;L 8 8 12 8 k;P 11 8 15 14 8 14 y;D 11 11 11 13 k",
"can_3": "R 4 1 10 9 v;R 2 3 10 9 b;R 1 6 9 9 c;R 3 6 5 3 g;R 3 11 5 3 w;D 6 7 k",
"imlec_1": "R 2 6 12 8 b;R 3 7 10 6 c;P 5 1 10 2 9 7 4 7 w;D 6 3 8 5 g;D 12 2 13 4 c",
"imlec_alan": "L 13 1 8 6 d;L 14 2 9 7 d;P 6 6 9 9 3 14 1 12 r;D 2 13 3 14 k;D 1 8 3 9 0 10 g",
"imlec_hiz": "E 3 2 12 14 w;L 7 2 7 7 d;L 3 7 12 7 d;R 4 3 3 4 r;D 1 1 0 4 14 1 15 4 y",
"islak": "R 4 5 7 7 s;R 4 1 1 5 s;R 6 0 1 6 s;R 8 1 1 5 s;R 10 2 1 5 s;R 2 7 2 2 s;D 3 13 6 14 9 13 12 11 12 12 c",
"imlec_2": "P 2 14 1 12 8 5 10 7 t;P 5 4 8 1 14 7 11 10 g;D 8 2 9 3 w",
"imlec_3": "R 7 6 2 9 t;R 2 1 12 6 d;R 2 1 2 6 g;R 12 1 2 6 g;D 0 9 1 7 14 9 15 7 y",
"overclock": "E 1 6 13 13 k;E 3 6 10 10 w;E 5 7 8 9 y;R 12 9 3 2 a;D 4 4 7 3 9 4 r;D 4 2 7 1 9 2 o",
"oc_sure": "E 1 6 14 13 k;E 3 7 7 11 r;E 8 8 12 12 r;D 4 9 10 10 o;L 4 4 5 1 g;L 9 4 10 1 g",
"oc_guc": "E 1 3 14 14 w;P 7 8 11 3 14 7 r;L 7 9 12 5 k;E 6 8 8 10 k;D 3 7 4 5 d;R 0 12 16 4 z",
"oc_bekle": "R 5 7 6 6 w;R 6 4 1 3 g;R 9 4 1 3 g;L 7 13 7 15 k;P 1 5 3 1 5 5 l;P 14 2 12 6 10 2 l",
"devril": "P 3 13 6 13 13 4 9 1 u;P 5 11 8 13 9 11 6 9 r;P 7 8 10 10 11 8 8 6 b;P 9 5 12 7 13 4 10 2 y;R 1 13 13 1 a;D 14 9 13 11 2 9 3 7 c",
"devril_guc": "R 1 7 14 2 e;P 1 9 5 9 3 14 1 14 a;P 7 9 14 9 14 14 9 14 5 11 a;R 5 1 5 6 u;D 6 2 8 2 6 4 8 4 k;L 5 9 8 13 k",
"devril_sersem": "L 7 0 9 4 d;P 5 5 13 3 14 6 4 8 y;E 4 8 6 10 w;E 8 7 10 9 w;E 12 6 14 8 w;L 1 3 2 6 c;L 1 9 2 12 c;L 13 11 14 14 c",
"devril_bekle": "E 2 6 13 14 r;E 4 1 11 8 s;R 4 1 8 2 b;D 6 4 9 4 k;R 6 6 4 1 r;R 3 10 10 1 y",
"vinc_kalite": "R 2 1 2 14 y;R 1 1 14 2 y;L 3 6 7 2 o;L 11 3 11 7 d;P 10 7 12 7 13 9 11 11 9 9 g;R 9 11 5 3 r;D 5 1 9 1 13 1 k",
"vinc_sec": "R 1 1 14 2 d;L 2 3 2 6 g;L 6 3 6 6 g;L 10 3 10 6 g;L 13 3 13 6 g;R 1 7 3 4 r;R 5 7 3 4 b;R 9 7 3 4 l;R 12 9 3 5 y;D 13 11 w",
"mesai": "E 1 1 11 11 w;L 6 6 6 3 k;L 6 6 9 7 k;P 5 14 14 14 9 7 y;D 9 10 8 12 11 12 r",
"yakala": "O 5 0 14 9 g;L 8 2 11 7 w;L 7 5 12 4 w;L 6 8 1 14 a;D 9 4 10 4 m;D 8 5 11 5 9 5 10 5 o",
"slop_guc": "E 2 2 7 8 m;E 8 2 13 8 m;P 2 6 13 6 7 14 m;D 5 5 10 5 k;R 6 8 4 1 k;D 4 3 w",
"kat_1": "R 2 9 12 5 u;R 3 4 10 5 r;R 5 0 6 4 y;R 4 11 2 2 b;R 10 11 2 2 b;R 7 11 2 3 a;R 4 6 2 2 c;R 10 6 2 2 c;R 7 1 2 2 c",
"kat_2": "R 2 10 12 4 u;R 2 5 9 5 t;P 1 5 13 5 11 2 3 2 r;R 4 7 3 2 c;L 12 9 12 1 d;L 14 9 14 1 d;L 12 3 14 3 d;L 12 6 14 6 d",
"strafor": "R 3 1 10 2 g;R 5 3 6 9 w;R 3 12 10 2 g;D 6 5 8 4 9 7 6 9 8 10 g;D 13 6 14 8 2 9 w",
"demir": "L 2 14 5 1 t;L 6 14 9 1 t;L 10 14 13 1 t;L 2 5 14 5 a;L 1 10 13 10 a;D 5 5 9 5 13 5 3 10 7 10 11 10 y",
"cevap_alan": "R 1 1 13 10 c;P 3 10 8 10 3 14 c;R 3 3 9 1 k;R 3 5 9 1 k;R 3 7 9 1 k;D 13 12 14 13 12 13 y",
"cevap_ek": "R 1 1 10 7 c;P 2 7 5 7 2 10 c;R 5 6 9 6 l;P 10 11 13 11 13 14 l;D 7 9 9 9 11 9 k",
"c_kat": "R 1 2 9 12 w;R 2 4 6 1 d;R 2 6 6 1 d;R 2 8 4 1 d;E 7 7 14 13 r;P 8 10 10 12 14 7 w;D 9 11 w",
"c_windows": "R 1 1 6 6 r;R 8 1 6 6 l;R 1 8 6 6 b;R 8 8 6 6 y;R 2 11 12 3 k;D 3 12 5 12 7 12 9 12 11 12 w",
"c_sahibinden": "R 2 3 10 11 y;R 4 6 6 1 k;R 4 8 6 1 k;R 4 10 4 1 k;O 8 0 13 5 r;D 10 5 r",
"c_ekip": "E 1 6 5 10 r;E 5 3 9 7 b;E 10 6 14 10 l;R 1 11 4 3 r;R 5 8 4 6 b;R 10 11 4 3 l;L 2 1 12 1 y",
"c_format": "R 1 2 14 10 b;D 4 5 4 7 w;R 6 4 6 1 w;R 6 6 7 1 w;R 6 8 4 1 w;R 5 13 6 1 g;P 11 8 15 11 11 14 l",
"c_cay": "P 2 3 7 3 6 8 7 12 2 12 3 8 r;P 9 3 14 3 13 8 14 12 9 12 10 8 r;R 2 3 6 1 w;R 9 3 6 1 w;D 7 7 8 6 9 7 8 8 y",
"c_cekirdek": "R 2 3 12 10 e;R 4 5 4 6 g;R 9 5 4 6 g;D 5 7 10 7 k;D 1 4 1 7 1 10 14 4 14 7 14 10 y;D 5 9 6 9 k;D 10 9 11 9 11 8 k",
"c_agi": "R 2 5 11 9 e;R 4 7 7 5 g;D 5 8 9 8 r;L 5 10 9 10 k;O 3 0 11 4 y;D 1 7 1 11 14 7 14 11 y",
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

def render2(code):
    """Ikinci nesil ikon: komut basina bir hacimli parca, 32x32."""
    s = Lab(32, 32)
    for op in code.split(";"):
        a = op.split(); kind, name = a[0], a[-1]
        if name == "z": continue
        c = PAL[name]
        # Kart beyazinin ustunde bembeyaz ve simsiyah hacim gostermez, bir ton cekilir.
        c = {"w": "e9e4f2", "k": "3a3450"}.get(name, c)
        n = [int(v) * 2 - 16 for v in a[1:-1]]
        if kind == "R":
            w, h = int(a[3]) * 2, int(a[4]) * 2
            if min(w, h) <= 2: s.fr(n[0], n[1], w, h, c).flat()
            else: s.box(n[0], n[1], w, h, c, 2 if min(w, h) > 6 else 1, 2 if min(w, h) > 8 else 0).dither(.12).cut(min(w, h) > 4)
        elif kind == "E":
            x1, y1, x2, y2 = n[0], n[1], n[2] + 2, n[3] + 2
            s.ball((x1 + x2) / 2, (y1 + y2) / 2, (x2 - x1) / 2, (y2 - y1) / 2, c, 0, .25).dither(.12).cut(x2 - x1 > 6)
        elif kind == "O":
            x1, y1, x2, y2 = n[0], n[1], n[2] + 2, n[3] + 2
            ring = [((x1 + x2) / 2 + math.cos(i * math.tau / 20) * ((x2 - x1) / 2 - 1), (y1 + y2) / 2 + math.sin(i * math.tau / 20) * ((y2 - y1) / 2 - 1)) for i in range(21)]
            s.tube(ring, c, 1.5).cut()
        elif kind == "L": s.rod(n[0] + 1, n[1] + 1, n[2] + 1, n[3] + 1, c, 1.4).cut(False)
        elif kind == "P":
            pts = [(x + 1, y + 1) for x, y in zip(n[::2], n[1::2])]
            s.poly(pts, c, 2).dither(.12).cut()
        elif kind == "D":
            for x, y in zip(n[::2], n[1::2]): s.fr(x, y, 2, 2, c).fr(x, y, 1, 1, mix(c, "ffffff", .4))
            s.flat()
    return s.finish()


# World 3 kartlari (tools/build_world3.py CARDS kimlikleri).
TREE3 = {
"klasor": "P 1 2 6 2 8 4 14 4 14 13 1 13 y;R 1 6 14 8 o;R 7 7 2 6 w;R 5 9 6 2 w",
"bileme": "E 1 5 10 14 g;E 4 8 7 11 d;P 8 9 13 1 14 3 10 10 c;D 12 9 14 7 13 12 3 3 y",
"uzun": "P 1 1 9 8 6 9 8 13 6 14 4 10 1 12 w;R 11 1 4 14 y;D 11 3 11 5 12 5 11 7 11 9 12 9 11 11 11 13 k",
"cifttik": "E 4 4 11 14 u;R 4 5 3 4 r;R 7 4 1 5 k;L 2 6 1 4 y;L 4 3 3 1 y;L 11 3 12 1 y;L 13 6 14 4 y",
"sagtik": "E 1 2 8 14 u;R 5 3 3 5 r;R 4 3 1 5 k;R 8 6 7 8 w;R 9 7 5 1 d;R 9 9 5 2 r;R 9 12 4 1 d",
"ucuncu": "L 1 9 4 4 c;L 4 12 8 4 c;P 7 14 12 1 14 2 11 14 r;D 2 2 5 1 14 12 y",
"surukle": "P 5 1 10 1 10 5 13 5 8 11 2 5 5 5 c;R 1 12 14 2 t;D 2 10 13 10 1 8 14 8 y",
"kesctrl": "R 1 3 7 8 w;R 2 4 5 5 u;R 9 3 6 8 r;L 10 5 13 8 w;L 13 5 10 8 w;L 1 13 10 13 c;P 10 11 14 13 10 14 c",
"ram": "R 1 3 14 8 e;R 2 5 3 4 k;R 6 5 3 4 k;R 10 5 3 4 k;R 1 11 6 3 y;R 8 11 7 3 y",
"kalite": "P 4 2 11 2 14 6 8 14 1 6 c;P 4 2 6 6 8 14 1 6 b;L 5 3 10 3 w;D 13 1 2 12 14 12 1 2 y",
"kasif": "R 1 1 8 10 w;R 3 3 4 1 d;R 3 5 4 1 d;E 5 5 12 12 c;O 5 5 12 12 d;L 12 12 14 14 a;D 7 7 w",
"cig": "E 2 2 13 13 w;D 5 6 9 6 k;L 5 9 10 9 r;D 3 9 11 4 7 11 c;D 1 1 14 2 1 13 c",
"sinirsiz": "O 1 7 7 13 e;O 8 7 14 13 e;P 7 8 2 1 8 3 l;P 8 8 14 1 9 2 l",
"yanki": "E 1 4 6 13 n;E 4 3 9 13 p;E 7 2 14 11 m;R 7 7 8 6 m;D 9 6 12 6 9 7 12 7 k;D 10 9 11 9 w",
"salgin": "L 7 1 7 14 e;L 1 7 14 7 e;L 3 3 12 12 e;L 12 3 3 12 e;E 3 3 12 12 l;E 5 5 7 7 e;E 9 8 10 9 e;D 9 5 6 10 r",
"mama": "E 2 3 13 10 a;D 4 5 7 4 10 5 6 6 11 6 o;P 1 7 14 7 12 14 3 14 r;R 5 9 6 3 w",
"tasma": "O 2 1 13 10 r;L 11 2 14 1 g;D 3 4 3 7 12 7 5 9 10 9 w;E 5 9 10 14 y;D 7 11 8 11 k",
"kardes": "P 1 3 4 5 1 9 a;P 14 3 11 5 14 9 d;E 1 4 7 11 o;E 8 4 14 11 u;D 3 7 5 7 10 7 12 7 k;D 4 9 11 9 r;R 3 11 3 3 o;R 10 11 3 3 u",
"iz": "E 4 7 11 14 y;E 1 5 4 9 y;E 4 1 6 5 y;E 9 1 11 5 y;E 11 5 14 9 y;D 6 9 w",
"kemik": "L 5 10 10 5 w;E 2 8 5 11 w;E 4 10 7 13 w;E 8 2 11 5 w;E 10 4 13 7 w;R 1 11 14 3 a;D 3 12 8 13 12 12 t",
"yagli": "L 2 1 2 14 y;L 8 1 8 14 y;L 2 4 8 4 o;L 2 8 8 8 o;L 2 12 8 12 o;P 12 4 14 10 10 10 l;E 10 8 14 13 l;D 11 10 w",
"geri": "O 3 4 13 14 c;P 1 7 7 1 7 10 b;D 10 6 11 7 w",
"kacak": "E 2 2 13 12 y;R 1 8 14 3 o;R 6 1 3 7 o;L 2 13 9 13 a;R 9 11 5 4 g",
"toptan": "R 4 1 7 7 a;R 7 1 1 7 u;R 1 8 6 6 t;R 3 8 2 6 u;R 8 8 6 6 t;R 10 8 2 6 u;E 10 1 14 5 r;D 12 3 w",
"yedek": "R 1 1 12 12 b;R 4 1 6 4 g;R 3 7 8 6 w;E 7 7 14 14 e;L 9 11 10 12 w;L 10 12 12 9 w",
"kask": "P 1 2 8 1 14 2 13 9 8 14 2 9 b;P 8 1 14 2 13 9 8 14 c;R 7 4 2 7 w;R 5 6 6 2 w",
"varak": "P 2 14 1 11 10 2 14 1 13 5 4 14 y;L 3 12 12 3 w;R 1 11 4 3 a;D 13 9 11 12 6 4 w",
"altin_kopru": "L 3 11 12 4 y;L 3 4 12 11 y;E 1 2 5 6 o;E 10 2 14 6 o;E 1 9 5 13 o;E 10 9 14 13 o;E 6 5 9 9 y;D 7 6 w",
"katmaniz": "P 1 5 8 1 14 5 8 9 c;P 1 8 8 12 14 8 14 9 8 13 1 9 m;P 1 11 8 14 14 11 14 12 8 14 1 12 p;L 4 5 11 5 w",
"sanalram": "R 1 4 14 7 p;R 2 5 3 4 k;R 6 5 3 4 k;R 10 5 3 4 k;D 2 12 5 12 8 12 11 12 13 12 y;D 3 2 7 1 11 2 w",
"gorevyon": "R 1 2 14 11 w;R 1 2 14 3 b;D 13 3 r;L 3 11 5 8 e;L 5 8 7 10 e;L 7 10 9 6 e;L 9 6 12 9 e",
"copcu": "R 4 6 8 8 g;R 3 4 10 2 d;R 6 2 4 2 d;L 6 7 6 12 d;L 9 7 9 12 d;E 9 8 14 13 a;D 11 10 13 10 k",
"karsivurus": "O 1 2 12 13 u;P 1 6 6 1 6 9 b;L 9 6 14 2 y;L 10 8 14 8 y;L 9 10 14 13 y",
"imza_bicagi": "P 14 1 12 7 6 11 4 9 8 3 c;L 4 11 2 13 a;D 1 14 3 14 5 13 7 14 9 13 11 14 13 13 r",
"geri_sar": "R 1 3 14 10 n;P 7 5 2 8 7 11 c;P 13 5 8 8 13 11 c;D 3 4 12 4 w",
"hatira": "R 1 6 14 8 a;R 3 8 10 5 t;R 5 3 6 5 g;E 5 4 7 6 c;E 8 4 10 6 c;R 6 10 4 1 k",
"oldukce": "E 3 1 12 9 w;R 5 8 6 4 w;E 4 4 6 6 k;E 9 4 11 6 k;L 2 13 13 13 l;P 11 14 14 14 14 8 11 11 l;D 7 10 9 10 k",
"dal_guc": "R 7 6 3 9 a;L 8 8 3 3 a;L 8 8 13 3 a;E 1 1 5 5 y;E 11 1 14 5 r;E 6 1 10 5 p",
"dal_bedel": "P 1 6 8 1 14 7 7 14 y;O 9 3 11 5 k;L 5 7 9 9 r;L 6 10 10 6 r;D 5 6 10 10 r",
"tasinir": "R 2 7 12 7 b;R 3 6 10 2 n;R 4 2 8 5 g;E 5 3 7 5 c;E 8 3 10 5 c;D 7 10 8 10 w",
"son_yedek": "P 1 4 4 1 7 3 10 1 14 4 13 8 8 14 2 8 r;R 7 5 2 6 w;R 5 7 6 2 w",
"parlak": "L 7 1 7 14 o;L 1 7 14 7 o;L 3 3 12 12 o;L 12 3 3 12 o;E 3 3 12 12 y;E 5 5 8 8 w",
}

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "sprites")
for folder, table in (("w3/icons", TREE3), ("upgrades", TREE), ("upgrades", {"w2_" + k: v for k, v in TREE2.items()}), ("slopdex", DEX)):
    if sys.argv[1:] and folder not in sys.argv[1:]: continue
    os.makedirs(os.path.join(ROOT, folder), exist_ok=True)
    for name, code in table.items():
        (render2 if name.startswith("w2_") or folder.startswith("w3") else render)(code).save(os.path.join(ROOT, folder, name + ".png"))
print(len(TREE) + len(TREE2) + len(TREE3), "yetenek,", len(DEX), "slopdex ikonu")
