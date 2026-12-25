# World 3, 3. Kat (Resimlerim) oda manzaralari ve 6 odanin on paralaks katmani:
#   python -X utf8 tools/build_kat3_oda.py [ad...]
# Cikti -> assets/sprites/w3/:
#   oda_galeri_{arka,orta,cerceve,on}.png
#   oda_tuval_{arka,orta,cerceve,on}.png
#   oda_{otlak,bahce,selale,zip}_on.png
# Yardimcilar build_world3, pixel_scene, pixel_lab ve build_font modullerinden ice aktarilir.
import functools
import math
import os
import random
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
if HERE not in sys.path:
    sys.path.insert(0, HERE)

from PIL import Image, ImageDraw

import build_world3 as world
from build_font import cells
from build_world3 import ART, P, slab, write_on
from pixel_lab import INK, mix, ramp, rgb
from pixel_scene import Scene, field

# 3. kat oda olculeri (mantik pikseli; mevcut 4 oda build_world3.AREAS icinden gelir).
# Sol oda (x < 0): kapi sagda, pano duvari sagda. Sag oda (x > 0): kapi solda, pano duvari solda.
KAT3_AREAS = {
    "galeri": (-552, 1240, 500, 240),
    "tuval": (52, 1440, 500, 260),
    "atolye": (-552, 1603, 500, 230),
}
KAT3_TITLES = {
    "galeri": "C:\\Resimlerim\\Altı Parmak Galerisi",
    "tuval": "C:\\Resimlerim\\Boş Tuval",
    "atolye": "C:\\Resimlerim\\Atölye (GİRİLMEZ)",
}
# cubuk rengi, zemin ustu, zemin alti
KAT3_LOOK = {
    "galeri": ("8c2444", "965b3d", "4b2824"),
    "tuval": ("3a72a8", "c9a474", "6e4e34"),
    "atolye": ("1f7a78", "7a5a4a", "3a2a3c"),
}
# Raflar (iceri uzaklik, genislik, tabandan yukseklik — mantik pikseli)
KAT3_LEDGES = {
    "galeri": [(220, 66, 56), (336, 76, 108), (434, 62, 62)],
    "tuval": [(205, 62, 62), (305, 72, 122), (402, 64, 70), (446, 56, 158)],
    "atolye": [(196, 70, 56), (330, 96, 112), (462, 66, 56)],  # w3_atolye.gd SHELVES; ortadaki tablonun ust cercevesi
}

world.AREAS.update(KAT3_AREAS)
world.TITLES.update(KAT3_TITLES)
world.LOOK.update(KAT3_LOOK)
world.LEDGES.update(KAT3_LEDGES)

AREAS, TITLES, LOOK, LEDGES = world.AREAS, world.TITLES, world.LOOK, world.LEDGES

NEAR_ROOMS = ("galeri", "tuval", "atolye", "otlak", "bahce", "selale", "zip")


# ================================================================ kucuk cizim yardimcilari

def _rgba(c, a=255):
    r, g, b = rgb(c)
    return (r, g, b, max(0, min(255, int(a))))


def _rect(d, x0, y0, x1, y1, fill=None, outline=None, width=1):
    x0, y0, x1, y1 = int(round(x0)), int(round(y0)), int(round(x1)), int(round(y1))
    if x1 < x0:
        x0, x1 = x1, x0
    if y1 < y0:
        y0, y1 = y1, y0
    d.rectangle([x0, y0, x1, y1], fill=fill, outline=outline, width=width)


def _ell(d, x0, y0, x1, y1, fill=None, outline=None, width=1):
    x0, y0, x1, y1 = int(round(x0)), int(round(y0)), int(round(x1)), int(round(y1))
    if x1 < x0:
        x0, x1 = x1, x0
    if y1 < y0:
        y0, y1 = y1, y0
    d.ellipse([x0, y0, x1, y1], fill=fill, outline=outline, width=width)


def _slab(d, x0, y0, x1, y1, c):
    x0, y0, x1, y1 = int(round(x0)), int(round(y0)), int(round(x1)), int(round(y1))
    if x1 - x0 < 4:
        x1 = x0 + 4
    if y1 - y0 < 6:
        y1 = y0 + 6
    slab(d, x0, y0, x1, y1, c)


def _blend_scene(scene, overlay):
    scene.im = Image.alpha_composite(scene.im.convert("RGBA"), overlay).convert("RGB")


def _catenary(ax, ay, bx, by, sag, n=14):
    return [
        (ax + (bx - ax) * i / n, ay + (by - ay) * i / n + sag * 4.0 * (i / n) * (1.0 - i / n))
        for i in range(n + 1)
    ]


def _word_width(word, k=1):
    return max(0, (sum(cells(ch)[1] for ch in word) - 1) * k)


def _tape(d, cx, cy, length, thick, angle, c="d9c58e", alpha=192):
    """Yirtik uclu yari saydam maskeleme bandi (RGBA katmana cizilir)."""
    ca, sa = math.cos(angle), math.sin(angle)
    hl, ht = length * 0.5, thick * 0.5

    def pt(u, v):
        return (cx + u * ca - v * sa, cy + u * sa + v * ca)

    body = [
        pt(-hl, -ht), pt(-hl + 2.2, -ht * 0.35), pt(-hl - 1.2, ht * 0.32), pt(-hl + 1.4, ht),
        pt(hl - 1.4, ht), pt(hl + 1.2, ht * 0.3), pt(hl - 2.2, -ht * 0.35), pt(hl, -ht),
    ]
    d.polygon([(x + 2, y + 2) for x, y in body], fill=(32, 24, 42, alpha // 4))
    d.polygon(body, fill=_rgba(c, alpha))
    d.line([pt(-hl + 2, -ht + 1), pt(hl - 2, -ht + 1)], fill=_rgba(mix(c, "ffffff", 0.42), min(255, alpha + 24)), width=1)
    d.line([pt(-hl + 2, ht - 1), pt(hl - 2, ht - 1)], fill=_rgba(mix(c, INK, 0.32), alpha // 2), width=1)


def _plaque(d, im, x0, y0, x1, y1, seed, tag=None, sold=False):
    """Ukala muze levhasi: okunmayan kargacik burgacik sahte metin."""
    rng = random.Random(seed)
    t = ramp("b6aa92")
    _rect(d, x0 + 2, y0 + 2, x1 + 2, y1 + 2, fill=rgb("22101e"))
    _rect(d, x0, y0, x1, y1, fill=t[0])
    _rect(d, x0 + 1, y0 + 1, x1 - 1, y1 - 1, fill=t[3])
    _rect(d, x0 + 1, y0 + 1, x1 - 1, y0 + 2, fill=t[4])
    _rect(d, x0 + 1, y1 - 2, x1 - 1, y1 - 1, fill=t[1])
    for px, py in ((x0 + 3, y0 + 3), (x1 - 3, y0 + 3), (x0 + 3, y1 - 3), (x1 - 3, y1 - 3)):
        _rect(d, px, py, px, py, fill=t[1])
    y = y0 + 5
    if tag:
        write_on(im, (x0 + x1) // 2, y, tag, "544048", 1, True)
        y += 10
    ink1, ink2 = rgb("52424a"), rgb("78686c")
    while y < y1 - 4:
        x = x0 + 5
        end = x1 - 5 - rng.randrange(0, max(1, (x1 - x0) // 4))
        while x < end:
            w = rng.randrange(2, 6)
            if x + w > end:
                break
            for k in range(w):
                h = rng.choice((1, 2, 2, 3))
                dy = rng.choice((0, 0, 1))
                _rect(d, x + k, y + dy, x + k, min(y1 - 3, y + dy + h - 1), fill=ink1 if rng.random() < 0.72 else ink2)
            x += w + rng.choice((1, 2))
        y += 4
    if sold:
        _ell(d, x1 - 7, y1 - 7, x1 - 3, y1 - 3, fill=rgb("a83244"))


def _gilt_frame(d, x0, y0, x1, y1, bg_c, rail_y=24):
    """Yaldizli barok cerceve; ic tuval dikdortgenini (ix0, iy0, ix1, iy1) dondurur."""
    g = ramp("9f7a34")
    edge_dark = mix(g[0], INK, 0.55)
    cx = (x0 + x1) // 2
    if rail_y < y0:
        d.line([(x0 + 14, y0), (cx, rail_y), (x1 - 14, y0)], fill=rgb("5e4838"), width=1)
        _ell(d, cx - 2, rail_y - 2, cx + 2, rail_y + 2, fill=g[3], outline=edge_dark)
    # Golge (isik sol ustten)
    _rect(d, x0 + 5, y0 + 6, x1 + 5, y1 + 6, fill=rgb("20101e"))
    # Dis yaldiz profil
    _rect(d, x0, y0, x1, y1, fill=edge_dark)
    _rect(d, x0 + 1, y0 + 1, x1 - 1, y1 - 1, fill=g[2])
    _rect(d, x0 + 1, y0 + 1, x1 - 1, y0 + 3, fill=g[4])
    _rect(d, x0 + 1, y0 + 1, x0 + 3, y1 - 1, fill=g[3])
    _rect(d, x0 + 1, y1 - 3, x1 - 1, y1 - 1, fill=g[1])
    _rect(d, x1 - 3, y0 + 1, x1 - 1, y1 - 1, fill=g[1])
    # Oyma oluk ve ic dudak
    _rect(d, x0 + 5, y0 + 5, x1 - 5, y1 - 5, fill=g[0])
    _rect(d, x0 + 7, y0 + 7, x1 - 7, y1 - 7, fill=g[3])
    _rect(d, x0 + 7, y0 + 7, x1 - 7, y0 + 8, fill=g[4])
    _rect(d, x0 + 7, y1 - 8, x1 - 7, y1 - 7, fill=g[1])
    # Kenar yaldiz incileri
    for px in range(x0 + 12, x1 - 10, 10):
        _rect(d, px, y0 + 2, px + 2, y0 + 3, fill=g[4])
        _rect(d, px, y1 - 3, px + 2, y1 - 2, fill=g[2])
    for py in range(y0 + 12, y1 - 10, 10):
        _rect(d, x0 + 2, py, x0 + 3, py + 2, fill=g[4])
        _rect(d, x1 - 3, py, x1 - 2, py + 2, fill=g[2])
    # Ustte kucuk ukala tac suslemesi
    _ell(d, cx - 10, y0 - 5, cx + 10, y0 + 4, fill=g[3], outline=edge_dark)
    _ell(d, cx - 4, y0 - 8, cx + 4, y0, fill=g[4], outline=edge_dark)
    _ell(d, cx - 2, y0 - 4, cx + 2, y0 - 1, fill=rgb("7e283c"))
    # Kose rozetleri
    for kx in (x0 + 3, x1 - 3):
        for ky in (y0 + 3, y1 - 3):
            _ell(d, kx - 5, ky - 5, kx + 5, ky + 5, fill=g[3], outline=edge_dark)
            _ell(d, kx - 2, ky - 2, kx + 2, ky + 2, fill=rgb("7d293e"))
    ix0, iy0, ix1, iy1 = x0 + 10, y0 + 10, x1 - 10, y1 - 10
    _rect(d, ix0 - 1, iy0 - 1, ix1 + 1, iy1 + 1, fill=edge_dark)
    _rect(d, ix0, iy0, ix1, iy1, fill=rgb(bg_c))
    # Ic golge (cerceve tuvale golge dusurur)
    _rect(d, ix0, iy0, ix1, iy0 + 2, fill=mix(bg_c, INK, 0.35))
    _rect(d, ix0, iy0, ix0 + 2, iy1, fill=mix(bg_c, INK, 0.35))
    return ix0, iy0, ix1, iy1


def _extra_hand(d, cx, cy, count, radius, angle0, angle1, skin="c89880", nail="8e3848", wrist=(0, 14)):
    """Portrelerin icindeki fazla parmakli el (soluk yagliboya tonunda)."""
    sk = ramp(skin)
    outline = mix(sk[0], INK, 0.45)
    # Bilek
    d.line([(cx + wrist[0], cy + wrist[1]), (cx, cy)], fill=outline, width=10)
    d.line([(cx + wrist[0], cy + wrist[1]), (cx, cy)], fill=sk[2], width=7)
    # Parmaklar
    for i in range(count):
        t = i / max(1, count - 1)
        a = angle0 + (angle1 - angle0) * t
        stretch = radius * (0.78 + 0.34 * math.sin(t * math.pi))
        mid = (cx + math.cos(a) * stretch * 0.56, cy + math.sin(a) * stretch * 0.56)
        tip = (cx + math.cos(a + (0.14 if i % 2 else -0.10)) * stretch, cy + math.sin(a + (0.14 if i % 2 else -0.10)) * stretch)
        d.line([(cx, cy), mid, tip], fill=outline, width=5, joint="curve")
        d.line([(cx, cy), mid, tip], fill=sk[3 if i < count // 2 else 2], width=3, joint="curve")
        _ell(d, tip[0] - 1, tip[1] - 1, tip[0] + 1, tip[1] + 1, fill=rgb(nail))
    # Avuc
    _ell(d, cx - 7, cy - 6, cx + 7, cy + 7, fill=sk[3], outline=outline)
    _ell(d, cx - 5, cy - 4, cx + 1, cy + 1, fill=sk[4])


def _rope(d, ax, ay, bx, by, sag, color="9c203c", width=5):
    """Sarkan kadife ip (goge golgeli, ustte parlak)."""
    pts = _catenary(ax, ay, bx, by, sag, 14)
    c = ramp(color)
    d.line(pts, fill=rgb(INK), width=width + 3, joint="curve")
    d.line(pts, fill=c[1], width=width + 1, joint="curve")
    d.line([(x, y - 1) for x, y in pts], fill=c[3], width=max(2, width - 2), joint="curve")
    d.line([(x, y - 2) for x, y in pts[2:-2]], fill=c[4], width=1, joint="curve")
    # Pirinc kanca uclari
    brass = ramp("c4963c")
    for px, py in ((ax, ay), (bx, by)):
        _ell(d, px - 3, py - 3, px + 3, py + 3, fill=brass[3], outline=rgb(INK))


# ================================================================ 1. ALTI PARMAK GALERISI

def arka_galeri():
    _, _, w, h = AREAS["galeri"]
    W, H = P(w + 40), P(h + 16)
    s = Scene(W, H, 31).sky([(0, "261326"), (70, "401d32"), (215, "4d243b"), (305, "3a1a2d"), (H, "241220")], 28, 10, 3)

    # Soluk sam ipegi duvar kagidi seritleri ve baklava deseni
    ov = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    od = ImageDraw.Draw(ov)
    dado = H - 88
    for i in range(0, W, 34):
        _rect(od, i, 26, i + 16, dado, fill=(32, 12, 26, 42))
        cx = i + 8
        for y in range(52, dado - 16, 44):
            od.polygon([(cx, y - 10), (cx + 6, y), (cx, y + 10), (cx - 6, y)], fill=(108, 52, 78, 30))
            _ell(od, cx - 2, y - 2, cx + 2, y + 2, fill=(138, 72, 98, 28))
    # Spot isik konileri (sol ustten hafif saga egik)
    spots = (150, 344, 530, 694)
    for sx in spots:
        od.polygon([(sx - 18, 22), (sx + 6, 22), (sx + 82, dado + 18), (sx - 66, dado + 18)], fill=(242, 206, 148, 22))
        od.polygon([(sx - 10, 22), (sx + 2, 22), (sx + 50, dado), (sx - 36, dado)], fill=(252, 224, 174, 16))
    _blend_scene(s, ov)
    for sx in spots:
        s.glow(sx + 6, 138, 92, "d8a86a", 0.16, 0.92)

    d = ImageDraw.Draw(s.im)

    # Alt ahsap lambri (wainscoting) ve supurgelik
    wood = ramp("4a282c")
    _rect(d, 0, dado, W - 1, H - 1, fill=wood[1])
    _rect(d, 0, dado - 6, W - 1, dado + 2, fill=wood[3])
    _rect(d, 0, dado - 6, W - 1, dado - 4, fill=ramp("9e7a3c")[3])
    _rect(d, 0, dado + 2, W - 1, dado + 4, fill=wood[0])
    for px in range(14, W - 20, 88):
        _rect(d, px, dado + 12, px + 70, H - 22, fill=wood[0])
        _rect(d, px + 3, dado + 15, px + 67, H - 25, fill=wood[2])
        _rect(d, px + 3, dado + 15, px + 67, dado + 17, fill=wood[0])
        _rect(d, px + 3, H - 27, px + 67, H - 25, fill=wood[3])
    _rect(d, 0, H - 16, W - 1, H - 1, fill=wood[0])
    _rect(d, 0, H - 16, W - 1, H - 14, fill=wood[2])

    # ---- Portre 1: Lord Altiparmak (8 parmakli gururlu asil)
    ix0, iy0, ix1, iy1 = _gilt_frame(d, 90, 74, 206, 218, "2d4c58")
    cx, cy = (ix0 + ix1) // 2, iy0 + 44
    # Sol perde ve uzak golge
    d.polygon([(ix0, iy0), (ix0 + 28, iy0), (ix0 + 14, iy1), (ix0, iy1)], fill=rgb("542438"))
    # Omuzlar ve yaka
    d.polygon([(ix0 + 8, iy1), (cx - 24, cy + 30), (cx + 24, cy + 30), (ix1 - 8, iy1)], fill=rgb("4c3464"))
    d.polygon([(cx - 10, cy + 28), (cx + 10, cy + 28), (cx + 5, cy + 56), (cx - 5, cy + 56)], fill=rgb("cfc5b0"))
    # Pudrali peruk (biraz erimis)
    wig = ramp("c4bcc8")
    for wx, wy, wr in ((-20, -4, 12), (-22, 10, 11), (18, -4, 12), (20, 10, 11), (-10, -18, 12), (8, -18, 12), (0, -20, 13)):
        _ell(d, cx + wx - wr, cy + wy - wr, cx + wx + wr, cy + wy + wr, fill=wig[3 if wy < 0 else 2], outline=wig[0])
    # Yuz
    face = ramp("c69278")
    _ell(d, cx - 16, cy - 14, cx + 16, cy + 22, fill=face[3], outline=face[0])
    _ell(d, cx - 9, cy - 2, cx - 3, cy + 4, fill=rgb("ebe4d8"), outline=rgb(INK))
    _ell(d, cx + 4, cy - 4, cx + 11, cy + 3, fill=rgb("ebe4d8"), outline=rgb(INK))
    _rect(d, cx - 7, cy, cx - 5, cy + 2, fill=rgb("2b5a64"))
    _rect(d, cx + 7, cy - 1, cx + 9, cy + 1, fill=rgb("4a2e66"))
    # Burun ve ukala biyik
    _ell(d, cx - 3, cy + 3, cx + 4, cy + 9, fill=face[2])
    d.line([(cx - 13, cy + 12), (cx, cy + 10), (cx + 14, cy + 11)], fill=rgb("442432"), width=3)
    # 8 parmakli gururlu el (artı minik ek basparmak)
    _extra_hand(d, cx + 12, cy + 58, 8, 22, -2.55, -0.22, "c8967c", "8a3044", wrist=(-10, 22))
    _plaque(d, s.im, 212, 174, 248, 206, 101, "No. 8")

    # ---- Portre 2: Meyve Tabagi ve 7+6 Spagetti Parmak
    ix0, iy0, ix1, iy1 = _gilt_frame(d, 276, 82, 412, 196, "3e2c2a")
    # Masa ve kase
    _rect(d, ix0, iy1 - 24, ix1, iy1, fill=rgb("5e4032"))
    _rect(d, ix0, iy1 - 24, ix1, iy1 - 22, fill=rgb("805b46"))
    mx = (ix0 + ix1) // 2
    d.polygon([(mx - 30, iy1 - 22), (mx + 30, iy1 - 22), (mx + 20, iy1 - 8), (mx - 20, iy1 - 8)], fill=rgb("8a7c6c"), outline=rgb("342428"))
    # Meyveler (birinin cift sapi var)
    _ell(d, mx - 18, iy1 - 44, mx + 2, iy1 - 22, fill=rgb("a4504a"), outline=rgb("3a1c24"))
    _ell(d, mx - 2, iy1 - 48, mx + 18, iy1 - 22, fill=rgb("8c9854"), outline=rgb("363e22"))
    d.line([(mx + 8, iy1 - 48), (mx + 5, iy1 - 56)], fill=rgb("4c3224"), width=2)
    d.line([(mx + 10, iy1 - 48), (mx + 15, iy1 - 55)], fill=rgb("4c3224"), width=2)
    # Iki yandan uzanan 7 ve 6 parmakli eller
    _extra_hand(d, ix0 + 26, iy0 + 44, 7, 24, -0.75, 0.95, "c6947c", "883648", wrist=(-16, 10))
    _extra_hand(d, ix1 - 26, iy0 + 42, 6, 23, 2.20, 3.85, "bf8c76", "883648", wrist=(16, 10))
    _plaque(d, s.im, 366, 204, 414, 228, 102)

    # ---- Portre 3: Mona Slop (13 parmakli elleri kucaginda)
    ix0, iy0, ix1, iy1 = _gilt_frame(d, 468, 72, 588, 212, "5d6d60")
    cx = (ix0 + ix1) // 2
    # Sfumato tepeler
    d.polygon([(ix0, iy0 + 52), (ix0 + 34, iy0 + 36), (cx + 12, iy0 + 48), (ix1, iy0 + 34), (ix1, iy1), (ix0, iy1)], fill=rgb("46544a"))
    # Sac ve koyu elbise
    _ell(d, cx - 22, iy0 + 10, cx + 22, iy0 + 62, fill=rgb("2e202e"))
    d.polygon([(ix0 + 10, iy1), (cx - 26, iy0 + 58), (cx + 26, iy0 + 58), (ix1 - 10, iy1)], fill=rgb("342636"))
    # Yuz
    face2 = ramp("ca9e84")
    _ell(d, cx - 14, iy0 + 16, cx + 14, iy0 + 52, fill=face2[3], outline=face2[0])
    _rect(d, cx - 9, iy0 + 30, cx - 4, iy0 + 32, fill=rgb("2e2028"))
    _rect(d, cx + 4, iy0 + 31, cx + 9, iy0 + 33, fill=rgb("2e2028"))
    d.line([(cx - 6, iy0 + 42), (cx + 1, iy0 + 44), (cx + 8, iy0 + 40)], fill=rgb("6e3844"), width=2)
    # Kucakta 6 + 7 = 13 parmakli birlesik eller
    _extra_hand(d, cx - 10, iy1 - 24, 6, 19, -0.55, 0.85, "c89c82", "8a3848", wrist=(-16, 12))
    _extra_hand(d, cx + 12, iy1 - 22, 7, 19, 2.30, 3.65, "be9078", "8a3848", wrist=(16, 12))
    _plaque(d, s.im, 594, 170, 632, 202, 103, sold=True)

    # ---- Portre 4: Absurt kalin cercevede minik modern "basyapit"
    ix0, iy0, ix1, iy1 = _gilt_frame(d, 646, 84, 744, 184, "b8ac94")
    # Ikinci ic altin cerceve (tuhaf abarti)
    _rect(d, ix0 + 6, iy0 + 6, ix1 - 6, iy1 - 6, fill=ramp("9f7a34")[2], outline=ramp("9f7a34")[0])
    _rect(d, ix0 + 14, iy0 + 14, ix1 - 14, iy1 - 14, fill=rgb("d2c8b4"), outline=rgb("6e5a44"))
    mx, my = (ix0 + ix1) // 2, (iy0 + iy1) // 2
    # Ortada minik 6 parmakli cubuk el
    for i in range(6):
        a = -2.4 + i * 0.34
        d.line([(mx, my + 8), (mx + math.cos(a) * 16, my + 8 + math.sin(a) * 16)], fill=rgb("46323c"), width=2)
    _ell(d, mx - 4, my + 4, mx + 4, my + 12, fill=rgb("46323c"))
    _plaque(d, s.im, 664, 192, 726, 220, 104, "99M₺", sold=True)

    # Uzak arka kadife ip (derinlik icin lambri onunde)
    far_posts = (64, 240, 434, 622, 760)
    for ax, bx in zip(far_posts, far_posts[1:]):
        pts = _catenary(ax, dado + 22, bx, dado + 22, 16, 12)
        d.line(pts, fill=rgb("5a1a2c"), width=4, joint="curve")
        d.line([(x, y - 1) for x, y in pts], fill=rgb("7e283e"), width=1, joint="curve")
    for px in far_posts:
        _rect(d, px - 2, dado + 18, px + 2, H - 14, fill=rgb("6e542c"))
        _ell(d, px - 3, dado + 15, px + 3, dado + 21, fill=rgb("96743a"))

    # ---- Eriyen tavan susu (Barok alci + yaldiz eriyip asagi akiyor)
    plaster = ramp("b6aa90")
    gold = ramp("a68038")
    _rect(d, 0, 0, W - 1, 24, fill=plaster[2])
    _rect(d, 0, 0, W - 1, 6, fill=plaster[0])
    _rect(d, 0, 16, W - 1, 22, fill=gold[2])
    _rect(d, 0, 16, W - 1, 18, fill=gold[4])
    _rect(d, 0, 23, W - 1, 25, fill=plaster[0])
    for px in range(6, W - 6, 16):
        _rect(d, px, 7, px + 9, 14, fill=plaster[3], outline=plaster[0])
    # Asagi sarkan eriyen alci ve altin damlalari (cerceve aralarinda daha uzun sarkar)
    rng = random.Random(77)
    frame_spans = ((90, 206), (276, 412), (468, 588), (646, 744))
    drip_xs = list(range(24, W - 20, 36))
    for i, dx in enumerate(drip_xs):
        over_art = any(a + 8 < dx < b - 8 for a, b in frame_spans)
        drop = rng.randrange(14, 34) if over_art else rng.randrange(34, 64)
        wide = rng.randrange(5, 10)
        pal = gold if i % 2 == 0 else plaster
        pts = [
            (dx - wide - 3, 21), (dx + wide + 3, 21),
            (dx + wide * 0.65, 22 + drop * 0.45),
            (dx + wide * 0.45, 22 + drop * 0.88),
            (dx, 24 + drop),
            (dx - wide * 0.45, 22 + drop * 0.88),
            (dx - wide * 0.65, 22 + drop * 0.45),
        ]
        d.polygon(pts, fill=pal[2], outline=pal[0])
        _ell(d, dx - wide * 0.55, 22 + drop - wide * 0.7, dx + wide * 0.55, 24 + drop + 2, fill=pal[3], outline=pal[0])
        d.line([(dx - 2, 23), (dx - 2, 22 + drop - 2)], fill=pal[4], width=1)
        if not over_art and drop > 42:
            # Kopmus suzulen damlacik (tablolarin arasindaki boslukta)
            by = 28 + drop + rng.randrange(6, 16)
            _ell(d, dx - 3, by - 4, dx + 3, by + 4, fill=pal[3], outline=pal[0])
            _rect(d, dx - 1, by - 2, dx - 1, by - 1, fill=pal[4])
    # Ortada yan yatip erimis barok rozet
    rx, ry = 436, 44
    _ell(d, rx - 15, ry - 11, rx + 15, ry + 13, fill=gold[2], outline=gold[0])
    _ell(d, rx - 10, ry - 6, rx + 9, ry + 8, fill=gold[3])
    d.polygon([(rx - 5, ry + 8), (rx + 7, ry + 8), (rx + 4, ry + 26), (rx - 2, ry + 28)], fill=gold[2], outline=gold[0])

    # Spot lambalari
    for sx in spots:
        _rect(d, sx - 10, 14, sx + 4, 24, fill=rgb("2c202c"))
        _rect(d, sx - 8, 22, sx + 2, 26, fill=rgb("e8c882"))

    s.settle("221226", 0.14, 0.08).edge("180c1e", 0.24, 90)
    s.finish(150, accents=("d4a450", "b83854")).convert("RGB").save(os.path.join(ART, "oda_galeri_arka.png"))


def orta_galeri():
    x, _, w, h = AREAS["galeri"]
    W, H = P(w), P(h)
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    flip = x < 0
    at = lambda v: W - P(v) if flip else P(v)

    # Kural dosyasi ve yuva panosu: kadife + maun muze bolmesi (at(12)..at(140))
    a, b = sorted((at(12), at(140)))
    for i in range(a, b, 16):
        _slab(d, i, H - 150, i + 16, H, mix("5c2438", INK, 0.18 + 0.08 * ((i // 16) % 2)))
    _slab(d, a - 6, H - 160, b + 8, H - 148, "8a523c")
    _rect(d, a - 4, H - 158, b + 6, H - 156, fill=ramp("c8963c")[4])
    for stud in range(a + 8, b - 4, 24):
        _ell(d, stud - 2, H - 155, stud + 2, H - 151, fill=ramp("c8963c")[3], outline=rgb(INK))

    # Raflar (LEDGES["galeri"])
    for n, (dist, wide, tall) in enumerate(LEDGES["galeri"]):
        la, lb, top = at(dist) - P(wide) // 2, at(dist) + P(wide) // 2, H - P(tall)
        cx = (la + lb) // 2
        if tall > 80:
            # Havada asili yaldizli cerceve-raf (altindan gecilir)
            for rx in (la + 10, lb - 10):
                d.line([(rx, 0), (rx, top)], fill=rgb("5e4628"), width=3)
                d.line([(rx - 1, 0), (rx - 1, top)], fill=rgb("c89c44"), width=1)
            _slab(d, la, top, lb, top + 24, "c28f36")
            _rect(d, la + 5, top + 4, lb - 5, top + 19, fill=rgb("7e1e38"), outline=rgb(INK))
            _rect(d, la + 6, top + 5, lb - 6, top + 8, fill=rgb("b83452"))
            for kx in (la + 4, lb - 4):
                for ky in (top + 4, top + 20):
                    _ell(d, kx - 4, ky - 4, kx + 4, ky + 4, fill=ramp("d4a442")[4], outline=rgb(INK))
                    _rect(d, kx - 1, ky - 1, kx + 1, ky + 1, fill=rgb("c82848"))
        else:
            # Yivli mermer muze kaidesi
            marble = ramp("cfc5b0")
            _slab(d, la + 5, top + 9, lb - 5, H - 10, "cfc5b0")
            for fx in range(la + 14, lb - 12, 10):
                d.line([(fx, top + 14), (fx, H - 14)], fill=marble[1], width=2)
                d.line([(fx + 2, top + 14), (fx + 2, H - 14)], fill=marble[4], width=1)
            _slab(d, la - 2, H - 12, lb + 2, H, "b4a894")
            _slab(d, la, top, lb, top + 10, "ded6c4")
            _rect(d, la + 2, top + 1, lb - 2, top + 3, fill=ramp("d4a442")[4])
            # Kaide onunde minik okunmayan pirinc levha
            _plaque(d, im, cx - 18, top + 20, cx + 18, top + 38, 210 + n)

    # Tabela (havadaki 2. rafin altinda, kadife ipin ustunde okunur)
    sign_word = "ANLAMADIYSAN SANATTIR"
    scx = at(336)
    half = _word_width(sign_word) // 2 + 8
    _slab(d, scx - 3, H - 62, scx + 3, H, "5c3428")
    _slab(d, scx - half, H - 78, scx + half, H - 58, "7c223c")
    _rect(d, scx - half + 2, H - 76, scx + half - 2, H - 75, fill=ramp("d4a442")[4])
    write_on(im, scx, H - 72, sign_word, "fff2d7")

    # Pirinc direkler ve kirmizi kadife ipler
    def post(px, tilt=0):
        brass = ramp("c8963c")
        _slab(d, px - 8, H - 8, px + 8, H, "9e722e")
        d.line([(px, H - 8), (px + tilt, H - 46)], fill=rgb(INK), width=6)
        d.line([(px, H - 8), (px + tilt, H - 46)], fill=brass[3], width=3)
        d.line([(px - 1, H - 10), (px + tilt - 1, H - 46)], fill=brass[4], width=1)
        _ell(d, px + tilt - 5, H - 54, px + tilt + 5, H - 44, fill=brass[3], outline=rgb(INK))
        _rect(d, px + tilt - 2, H - 52, px + tilt - 1, H - 51, fill=brass[5])

    # Iki kaide, tabela ve bolme arasinda kadife ip bariyerleri
    spans = ((162, 352, 22, 0, -2), (484, 528, 13, 0, 0))
    for p0, p1, sag, t0, t1 in spans:
        post(p0, t0)
        post(p1, t1)
        _rope(d, p0 + t0, H - 43, p1 + t1, H - 43, sag, "a62240", 5)

    # Zemin kenarinda koyu kirmizi hali sacagi
    rng = random.Random(31)
    carpet = ramp("8c2444")
    gold_t = ramp("d4a442")
    for px in range(0, W, 5):
        if rng.random() < 0.42:
            qh = rng.randrange(3, 7)
            _rect(d, px, H - qh, px + 2, H, fill=gold_t[3] if rng.random() < 0.22 else carpet[rng.randrange(1, 4)])

    im.save(os.path.join(ART, "oda_galeri_orta.png"))


# ================================================================ 2. BOS TUVAL

def _cat_underlay(od, cx, cy, sc=0.78):
    """Kedinin alt katmani: mavi kurgu cemberleri ve silinmis 7. bacak izi."""
    blue = (118, 146, 178, 118)
    ghost = (132, 126, 140, 74)

    def P2(x, y):
        return (cx + x * sc, cy + y * sc)

    def ring(x, y, rx, ry, n=24):
        return [P2(x + math.cos(i * math.tau / n) * rx, y + math.sin(i * math.tau / n) * ry) for i in range(n + 1)]

    _ell(od, cx - 10, cy + 28 * sc, cx + 68 * sc, cy + 84 * sc, fill=(224, 218, 204, 92))
    od.line([P2(82, 40), P2(88, 72), P2(96, 74)], fill=ghost, width=2)
    od.line([P2(80, 12), P2(106, 26), P2(118, 10)], fill=ghost, width=2)
    od.line(ring(20, 16, 68, 32, 24), fill=blue, width=1)
    od.line(ring(-62, -18, 33, 29, 20), fill=blue, width=1)
    od.line([P2(-96, -18), P2(-28, -18)], fill=blue, width=1)
    od.line([P2(-62, -52), P2(-62, 16)], fill=blue, width=1)
    od.line([P2(-48, 76), P2(88, 76)], fill=blue, width=1)


def _cat_draft(d, cx, cy, sc=0.78):
    """Alti bacakli kedinin ilk karakalem taslagi (desk() / td_flashback.gd ile ayni siluet)."""
    rng = random.Random(666)
    lead1 = rgb("4e4a5e")
    lead2 = rgb("706c80")

    def P2(x, y):
        return (cx + x * sc, cy + y * sc)

    def ring(x, y, rx, ry, n=26):
        return [P2(x + math.cos(i * math.tau / n) * rx, y + math.sin(i * math.tau / n) * ry) for i in range(n + 1)]

    def sketch(pts, w=2, jitter=1.1):
        p1 = [(x + rng.uniform(-jitter, jitter), y + rng.uniform(-jitter, jitter)) for x, y in pts]
        p2 = [(x + rng.uniform(-jitter, jitter), y + rng.uniform(-jitter, jitter)) for x, y in pts]
        d.line(p2, fill=lead2, width=max(1, w - 1), joint="curve")
        d.line(p1, fill=lead1, width=w, joint="curve")

    # Govde ve kafa karakalemi + hafif tarama cizgileri
    sketch(ring(20, 16, 66, 30), 3, 1.0)
    sketch(ring(-62, -18, 31, 27), 3, 0.9)
    for hx in range(-18, 58, 9):
        d.line([P2(hx, 34), P2(hx + 7, 44)], fill=lead2, width=1)
    # Kulaklar, gozler, biyik, w agiz
    for e in (-1, 1):
        sketch([P2(-62 + e * 26, -34), P2(-62 + e * 28, -66), P2(-62 + e * 8, -43)], 2, 0.9)
        ex, ey = P2(-62 + e * 11, -22)
        _ell(d, ex - 2.5, ey - 2.5, ex + 2.5, ey + 2.5, fill=lead1)
        for w_i in range(2):
            sketch([P2(-62 + e * 14, -10 + w_i * 5), P2(-62 + e * 44, -16 + w_i * 11)], 1, 0.7)
    sketch([P2(-72, -8), P2(-66, -3), P2(-61, -9), P2(-55, -3), P2(-50, -8)], 2, 0.5)
    # Alti bacak (kararsiz taslak)
    for i in range(6):
        lx = -34 + i * 21
        sketch([P2(lx, 42), P2(lx - 3 + (i % 2) * 5, 74), P2(lx - 10 + (i % 2) * 5, 76)], 2, 0.9)
    # Kuyruk
    sketch([P2(84, 6), P2(108, -12), P2(102, -40), P2(116, -56)], 2, 1.0)


def _taped_sheet(base_ov, x, y, w, h, tilt, draw_fn):
    """Kose bantli kagit referans kagidi."""
    pad = 24
    sheet = Image.new("RGBA", (w + pad * 2, h + pad * 2), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sheet)
    x0, y0, x1, y1 = pad, pad, pad + w, pad + h
    _rect(sd, x0 + 3, y0 + 4, x1 + 3, y1 + 4, fill=(38, 30, 48, 56))
    _rect(sd, x0, y0, x1, y1, fill=(224, 216, 198, 255), outline=(126, 116, 102, 255))
    _rect(sd, x0 + 1, y0 + 1, x1 - 1, y0 + 2, fill=(240, 234, 218, 255))
    draw_fn(sheet, sd, x0, y0, x1, y1)
    _tape(sd, x0 + 6, y0 + 2, 26, 9, -0.58)
    _tape(sd, x1 - 6, y0 + 4, 24, 9, 0.52)
    if tilt:
        sheet = sheet.rotate(tilt, Image.NEAREST, expand=True)
    px, py = int(x - sheet.width // 2), int(y - sheet.height // 2)
    base_ov.alpha_composite(sheet, (max(0, px), max(0, py)), (max(0, -px), max(0, -py)))


def arka_tuval():
    _, _, w, h = AREAS["tuval"]
    W, H = P(w + 40), P(h + 16)
    s = Scene(W, H, 43).sky([(0, "d4cbb8"), (155, "c8bea8"), (315, "bab09a"), (H, "aaa08a")], 24, 10, 4)

    # Ham keten tuval dokusu + arkadan belli olan ahsap sase golgesi + mavi kilavuz izgarasi
    weave = field(W, H, 8, 43, 2, 1.0)
    s.mist("a69b84", weave, 0.20, 4)
    ov = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    od = ImageDraw.Draw(ov)
    for y in range(0, H, 4):
        od.line([(0, y), (W, y)], fill=(120, 110, 94, 18), width=1)
    for x in range(0, W, 4):
        od.line([(x, 0), (x, H)], fill=(134, 124, 108, 14), width=1)
    # Ahsap gergi sasesinin tuval arkasindan dusen hafif golgesi
    _rect(od, W // 2 - 14, 0, W // 2 + 14, H - 1, fill=(96, 84, 70, 20))
    _rect(od, 0, H // 2 - 11, W - 1, H // 2 + 11, fill=(96, 84, 70, 16))
    for margin in (0, 20):
        _rect(od, margin, 0, margin + 6, H - 1, fill=(96, 84, 70, 14))
        _rect(od, W - margin - 7, 0, W - margin - 1, H - 1, fill=(96, 84, 70, 14))
    # Silik mavi kurgu izgarasi (sol orta ve sag ust bolgede)
    for gx in range(72, W - 40, 48):
        if gx % 96 == 72 or gx < 520:
            od.line([(gx, 26), (gx, H - 36)], fill=(116, 144, 174, 34), width=1)
    for gy in range(44, H - 24, 48):
        od.line([(48, gy), (W - 48, gy)], fill=(116, 144, 174, 30), width=1)

    # ---- Silinmis cizgi izleri (ovulan silgi lekeleri + hayalet karakalem denemeleri)
    eraser_pale = (224, 218, 204, 105)
    ghost = (118, 112, 126, 78)
    # Kedinin alt kurgu cizgileri (karakalemin altinda kalir)
    _cat_underlay(od, 198, 118, 0.78)
    # Silgi izi 1: alt ortada 3 kez silinmis el denemesi
    for ox, oy in ((388, 302), (420, 288), (450, 310)):
        _ell(od, ox - 32, oy - 19, ox + 32, oy + 19, fill=eraser_pale)
        od.line([(ox - 24, oy + 14), (ox + 26, oy - 14)], fill=(234, 228, 214, 88), width=7)
        for k in range(6):
            a = -2.2 + k * 0.36
            od.line([(ox, oy + 6), (ox + math.cos(a) * 20, oy + 6 + math.sin(a) * 20)], fill=ghost, width=2)
    # Silgi izi 2: sag altta silinmis perspektif kutu ve kafa cemberi
    _ell(od, 598, 290, 716, 358, fill=eraser_pale)
    od.line([(608, 346), (704, 298)], fill=(234, 228, 214, 85), width=9)
    _ell(od, 624, 300, 676, 346, fill=None, outline=ghost, width=2)
    od.line([(618, 324), (682, 322)], fill=ghost, width=1)
    od.line([(650, 294), (650, 352)], fill=ghost, width=1)
    # Silgi izi 3: 2. gozun altindaki ovulmus bolge
    _ell(od, 404, 90, 464, 140, fill=(224, 218, 204, 96))
    # Silgi toz zerrecikleri
    rng = random.Random(43)
    for _ in range(45):
        sx, sy = rng.randrange(290, 720), rng.randrange(220, 378)
        _rect(od, sx, sy, sx + rng.randrange(1, 3), sy + 1, fill=(196, 150, 158, 95) if rng.random() < 0.45 else (146, 138, 134, 85))

    _blend_scene(s, ov)
    d = ImageDraw.Draw(s.im)
    ov2 = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    od2 = ImageDraw.Draw(ov2)

    # ---- Kosede alti bacakli kedinin ilk taslagi (sol ust kose, _orta duvarinin ustunde tamamen acik)
    _cat_draft(d, 198, 118, 0.78)
    write_on(s.im, 198, 186, "kedi_v1 (6?)", "666276", 1, True)

    # ---- Yarim eskiz 1: Iki Goz Sorunu (sol goz ayrintili, sag goz bos cember)
    gx, gy = 400, 114
    lead, soft = rgb("504c62"), rgb("787488")
    # Sol goz: ayrintili karakalem
    d.arc([gx - 58, gy - 18, gx - 12, gy + 18], 195, 345, fill=lead, width=3)
    d.arc([gx - 56, gy - 12, gx - 14, gy + 20], 15, 165, fill=soft, width=2)
    _ell(d, gx - 43, gy - 9, gx - 25, gy + 11, fill=rgb("9c96a4"), outline=lead, width=2)
    _ell(d, gx - 38, gy - 4, gx - 30, gy + 5, fill=lead)
    _rect(d, gx - 39, gy - 5, gx - 37, gy - 3, fill=rgb("eae2d0"))
    for lx in range(-54, -14, 7):
        d.line([(gx + lx, gy - 14), (gx + lx - 3, gy - 21)], fill=lead, width=1)
    d.line([(gx - 60, gy - 26), (gx - 34, gy - 32), (gx - 10, gy - 24)], fill=lead, width=2)
    # Sag goz: yari silinmis yamuk kurgu cemberi
    _ell(d, gx + 14, gy - 14, gx + 54, gy + 16, fill=None, outline=soft, width=2)
    d.line([(gx + 10, gy + 2), (gx + 58, gy - 1)], fill=soft, width=1)
    write_on(s.im, gx + 34, gy - 4, "?", "666074", 2, True)
    write_on(s.im, gx + 34, gy + 26, "2. GÖZ (ZOR)", "6a647a", 1, True)

    # ---- Yarim eskiz 2: Sol yarisi taranmis, sag yarisi cop adam figuru
    fx, fy = 538, 264
    # Sol yari: taranmis omuz, bas ve pelerin
    d.arc([fx - 26, fy - 52, fx + 26, fy - 4], 90, 270, fill=lead, width=3)
    d.polygon([(fx, fy - 4), (fx - 34, fy + 10), (fx - 46, fy + 66), (fx, fy + 58)], fill=None, outline=lead)
    for hy in range(fy + 8, fy + 54, 7):
        d.line([(fx - 36, hy), (fx - 4, hy - 8)], fill=soft, width=1)
    # Sag yari: bitmemis tel kafes ve cop kol
    d.arc([fx - 24, fy - 50, fx + 24, fy - 6], 270, 90, fill=soft, width=1)
    d.line([(fx, fy - 4), (fx + 32, fy + 16), (fx + 46, fy - 4)], fill=soft, width=2)
    _ell(d, fx + 42, fy - 10, fx + 52, fy, fill=None, outline=soft, width=1)
    d.line([(fx, fy + 58), (fx + 18, fy + 92)], fill=soft, width=2)
    write_on(s.im, fx + 34, fy + 38, "SONRA", "6c667c", 1, True)

    # ---- Yarim eskiz 3: Perspektif kup + sol ustten "ISIK" oku (ic saka)
    kx, ky = 588, 126
    front = [(kx - 20, ky - 14), (kx + 12, ky - 14), (kx + 12, ky + 18), (kx - 20, ky + 18)]
    back_ = [(kx - 6, ky - 28), (kx + 26, ky - 28), (kx + 26, ky + 4), (kx - 6, ky + 4)]
    d.polygon(back_, fill=None, outline=soft)
    d.polygon(front, fill=None, outline=lead)
    for a_, b_ in zip(front, back_):
        d.line([a_, b_], fill=soft, width=1)
    d.line([(kx - 44, ky - 34), (kx - 24, ky - 18)], fill=lead, width=2)
    d.polygon([(kx - 22, ky - 16), (kx - 30, ky - 18), (kx - 26, ky - 24)], fill=lead)
    write_on(s.im, kx - 48, ky - 44, "IŞIK", "6a647a", 1, True)

    # Kenarda tereddutle surulmus 3 soluk boya deneme darbesi
    for i, c in enumerate(("7ea0b4", "c08490", "cbb276")):
        _ell(od2, 476 + i * 26, 178 + i * 6, 504 + i * 26, 188 + i * 6, fill=_rgba(c, 118))

    # ---- Bantlanmis referans kagitlari (3 adet)
    def ref_hand(sh, sd, x0, y0, x1, y1):
        mx, my = (x0 + x1) // 2, (y0 + y1) // 2 + 8
        for i in range(5):
            a = -2.35 + i * 0.42
            sd.line([(mx, my), (mx + math.cos(a) * 19, my + math.sin(a) * 19)], fill=(86, 76, 94, 255), width=3)
        _ell(sd, mx - 7, my - 6, mx + 7, my + 7, fill=(176, 152, 138, 255), outline=(86, 76, 94, 255))
        write_on(sh, (x0 + x1) // 2, y0 + 6, "5 PARMAK!", "8c3444", 1, True)

    def ref_palette(sh, sd, x0, y0, x1, y1):
        # Oranti cop adam + 4 renk kartelasi
        sx = x0 + 22
        _ell(sd, sx - 6, y0 + 10, sx + 6, y0 + 22, fill=None, outline=(86, 84, 102, 255), width=2)
        sd.line([(sx, y0 + 22), (sx, y0 + 50), (sx - 8, y0 + 66)], fill=(86, 84, 102, 255), width=2)
        sd.line([(sx, y0 + 50), (sx + 8, y0 + 66)], fill=(86, 84, 102, 255), width=2)
        sd.line([(sx - 10, y0 + 32), (sx + 10, y0 + 32)], fill=(86, 84, 102, 255), width=2)
        for i, sw in enumerate(("5e8eb0", "c06a7c", "cfa854", "649468")):
            _rect(sd, x0 + 44, y0 + 10 + i * 14, x1 - 10, y0 + 21 + i * 14, fill=_rgba(sw, 220), outline=(96, 86, 82, 255))
        _ell(sd, x0 + 40, y0 + 22, x1 - 6, y0 + 38, fill=None, outline=(168, 54, 66, 220), width=1)

    def ref_hill(sh, sd, x0, y0, x1, y1):
        _rect(sd, x0 + 4, y0 + 4, x1 - 4, y1 - 4, fill=(162, 198, 224, 255))
        _ell(sd, x0 + 12, y0 + 10, x0 + 34, y0 + 20, fill=(238, 236, 230, 255))
        sd.polygon([(x0 + 4, y1 - 18), (x0 + 26, y1 - 24), (x1 - 16, y1 - 20), (x1 - 4, y1 - 24), (x1 - 4, y1 - 4), (x0 + 4, y1 - 4)], fill=(116, 166, 98, 255))

    _taped_sheet(ov2, 312, 252, 74, 62, -5, ref_hand)
    _taped_sheet(ov2, 696, 100, 82, 74, 4, ref_palette)
    _taped_sheet(ov2, 496, 62, 72, 50, -3, ref_hill)

    _blend_scene(s, ov2)
    s.glow(165, 72, 250, "fff4dc", 0.12, 0.9)
    s.settle("383046", 0.12, 0.08).edge("2e263a", 0.18, 84)
    s.finish(150, accents=("d8c288", "6884a4", "b86a76")).convert("RGB").save(os.path.join(ART, "oda_tuval_arka.png"))


def orta_tuval():
    x, _, w, h = AREAS["tuval"]
    W, H = P(w), P(h)
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    flip = x < 0
    at = lambda v: W - P(v) if flip else P(v)

    # Kural dosyasi ve yuva panosu: ahsap cerceveli atolye mantar panosu (at(12)..at(140))
    a, b = sorted((at(12), at(140)))
    for i in range(a, b, 16):
        _slab(d, i, H - 150, i + 16, H, mix("9e7a52", INK, 0.14 + 0.06 * ((i // 16) % 2)))
    _slab(d, a - 6, H - 160, b + 8, H - 148, "cfa872")
    # Pano koselerine bant
    ov = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    od = ImageDraw.Draw(ov)
    _tape(od, a + 6, H - 154, 28, 10, -0.62)
    _tape(od, b - 4, H - 154, 28, 10, 0.58)
    im = Image.alpha_composite(im, ov)
    d = ImageDraw.Draw(im)

    # Raflar (LEDGES["tuval"]): sifir yercekimi atolye raflari
    for n, (dist, wide, tall) in enumerate(LEDGES["tuval"]):
        la, lb, top = at(dist) - P(wide) // 2, at(dist) + P(wide) // 2, H - P(tall)
        cx = (la + lb) // 2
        if n == 0:
            # Yere oturan ahsap boya/eskiz sandigi
            _slab(d, la + 4, top + 8, lb - 4, H, "a87c4e")
            _slab(d, la, top, lb, top + 10, "d4ae76")
            _rect(d, cx - 30, top + 28, cx + 30, top + 46, fill=rgb("e4dac4"), outline=rgb(INK))
            write_on(im, cx, top + 34, "TASLAK", "5a4236")
        elif n == 1:
            # Havada bantlanmis ahsap cetvel rafi
            _slab(d, la, top, lb, top + 18, "d8b464")
            for tx in range(la + 6, lb - 4, 8):
                th = 7 if (tx - la) % 16 == 6 else 4
                d.line([(tx, top + 2), (tx, top + 2 + th)], fill=rgb("5e4426"), width=1)
            ov_t = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            ot = ImageDraw.Draw(ov_t)
            _tape(ot, la + 6, top + 4, 24, 9, -0.65)
            _tape(ot, lb - 6, top + 4, 24, 9, 0.65)
            im = Image.alpha_composite(im, ov_t)
            d = ImageDraw.Draw(im)
        elif n == 2:
            # Havada duran boya paleti / kucuk sase rafi
            _slab(d, la, top, lb, top + 18, "c49660")
            for i, bc in enumerate(("d6486e", "3e88c8", "e4b444")):
                bx = la + 16 + i * 28
                _ell(d, bx - 7, top + 6, bx + 7, top + 14, fill=rgb(bc), outline=rgb(INK))
            # Alttan sarkan minik boya damlasi
            d.polygon([(la + 14, top + 18), (la + 20, top + 18), (la + 18, top + 28), (la + 16, top + 28)], fill=rgb("d6486e"), outline=rgb(INK))
        else:
            # Yukarida suzulen telli eskiz defteri rafi
            _slab(d, la, top, lb, top + 18, "dfd6c0")
            for ry in range(top + 3, top + 16, 4):
                _rect(d, la - 3, ry, la + 3, ry + 2, fill=rgb("5a566c"), outline=rgb(INK))
            ov_t = Image.new("RGBA", (W, H), (0, 0, 0, 0))
            _tape(ImageDraw.Draw(ov_t), lb - 5, top + 6, 22, 8, 0.52)
            im = Image.alpha_composite(im, ov_t)
            d = ImageDraw.Draw(im)

    # Tabela (havadaki 2. rafin altinda, ortada acik alan)
    sign_word = "BİTİNCE GÜZEL OLACAK"
    scx = at(305)
    half = _word_width(sign_word) // 2 + 8
    _slab(d, scx - 3, H - 40, scx + 3, H, "7a5838")
    _slab(d, scx - half, H - 60, scx + half, H - 40, "3a72a8")
    write_on(im, scx, H - 54, sign_word, "f6f4ec")

    # Zemin kenarinda silgi kirintilari ve kalem talasi
    rng = random.Random(43)
    crumbs = ("e89ab0", "dfd6c0", "c4a474", "7c788e")
    for px in range(0, W, 6):
        if rng.random() < 0.34:
            ch = rng.randrange(2, 6)
            cw = rng.randrange(2, 5)
            _rect(d, px, H - ch, px + cw, H, fill=rgb(rng.choice(crumbs)))

    im.save(os.path.join(ART, "oda_tuval_orta.png"))


# ================================================================ 3. ATOLYE (Boss BASYAPIT)

def _signature(d, x, y, c, k=1.0, width=2):
    """BASYAPIT'in kargacik burgacik imzasi: dovuste havaya attiginin aynisi."""
    pts = [(x + k * (90 * t + 9 * math.sin(t * math.tau * 3)), y - k * (13 * (1 - .45 * t) * math.cos(t * math.tau * 3))) for t in (i / 48 for i in range(49))]
    d.line(pts, fill=c, width=width, joint="curve")
    d.line([(x - 6 * k, y + 20 * k), (x + 104 * k, y + 15 * k)], fill=c, width=width)


def arka_atolye():
    _, _, w, h = AREAS["atolye"]
    W, H = P(w + 40), P(h + 16)
    s = Scene(W, H, 71).sky([(0, "1c2638"), (110, "2a3a4c"), (230, "35424e"), (H, "2a2a3c")], 26, 10, 3)
    d = ImageDraw.Draw(s.im)
    rng = random.Random(71)
    # Tas duvar siralari
    for row, y in enumerate(range(24, H - 60, 26)):
        for x in range(-40 + (row % 2) * 30, W, 60):
            if rng.random() < 0.62:
                c = mix("3a4a58", ("52606a", "2a3646", "46505e")[rng.randrange(3)], 0.55)
                _rect(d, x + 1, y + 1, x + 58, y + 24, fill=c)
                d.line([(x + 1, y + 1), (x + 58, y + 1)], fill=mix(c, "ffffff", 0.10), width=1)
                d.line([(x + 1, y + 24), (x + 58, y + 24)], fill=mix(c, INK, 0.35), width=1)
    # Egik tavan penceresi: ay, uzakta yanan pencereler
    x0, y0, x1, y1 = 60, 34, 300, 190
    _rect(d, x0 - 8, y0 - 8, x1 + 8, y1 + 8, fill=rgb(INK))
    _rect(d, x0 - 6, y0 - 6, x1 + 6, y1 + 6, fill=ramp("7a5a44")[2])
    for y in range(y0, y1 + 1):
        d.line([(x0, y), (x1, y)], fill=mix("23306a", "7a6ab8", (y - y0) / (y1 - y0)))
    _ell(d, 214, 52, 258, 96, fill=rgb("f6eccc"))
    _ell(d, 224, 60, 234, 68, fill=rgb("ddcfa8"))
    _ell(d, 238, 74, 246, 82, fill=rgb("ddcfa8"))
    for i in range(34):
        sx, sy = rng.randrange(x0 + 4, x1 - 4), rng.randrange(y0 + 4, y0 + 90)
        _rect(d, sx, sy, sx + 1, sy + 1, fill=rgb("d8dcf8"))
    for i, bx in enumerate(range(x0, x1 - 20, 30)):
        top = y1 - rng.randrange(28, 72)
        _rect(d, bx, top, bx + 27, y1, fill=rgb("1c2148"))
        for wy in range(top + 5, y1 - 4, 9):
            for wx in range(bx + 4, bx + 22, 7):
                if rng.random() < 0.45:
                    _rect(d, wx, wy, wx + 3, wy + 4, fill=rgb(rng.choice(("ffd070", "ffb04a", "8fd6ff"))))
    for bar in (x0 + 80, x0 + 160):
        _rect(d, bar - 3, y0, bar + 3, y1, fill=ramp("7a5a44")[2])
        _rect(d, bar - 3, y0, bar - 2, y1, fill=ramp("7a5a44")[4])
    _rect(d, x0, 108, x1, 113, fill=ramp("7a5a44")[2])
    # Ay isigi yere vurur
    ov = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(ov).polygon([(x0, y1 + 8), (x1, y1 + 8), (x1 + 110, H), (x0 + 60, H)], fill=(150, 170, 240, 26))
    _blend_scene(s, ov)
    d = ImageDraw.Draw(s.im)
    # Calinmis cizimler: alti bacakli kedinin ustune kendi imzasini atmis
    for i, (px, py, pw, ph, bg) in enumerate(((548, 54, 176, 126, "e4d8bc"), (352, 60, 76, 92, "c8dcd8"), (446, 44, 82, 74, "e8cdb8"))):
        _rect(d, px + 5, py + 6, px + pw + 5, py + ph + 6, fill=rgb("161c2a"))
        _rect(d, px, py, px + pw, py + ph, fill=rgb(INK))
        _rect(d, px + 1, py + 1, px + pw - 1, py + ph - 1, fill=ramp("a88a4a")[2])
        _rect(d, px + 1, py + 1, px + pw - 1, py + 3, fill=ramp("a88a4a")[4])
        _rect(d, px + 7, py + 7, px + pw - 7, py + ph - 7, fill=mix(bg, "2a3a4c", 0.22))
    _cat_draft(d, 634, 112, 0.58)
    _signature(d, 600, 154, rgb("c02a5c"), 0.82, 3)
    _ell(d, 372, 78, 408, 116, fill=mix("d89878", "2a3a4c", .2), outline=rgb(INK))
    for ex in (380, 390, 400):
        _ell(d, ex - 4, 90, ex + 4, 98, fill=rgb("f0ead8"), outline=rgb(INK))
        _rect(d, ex, 93, ex + 1, 95, fill=rgb(INK))
    _signature(d, 368, 134, rgb("c02a5c"), 0.4, 2)
    d.line([(458, 104), (478, 74), (494, 92), (508, 66), (518, 102)], fill=rgb("4e6a8a"), width=3)
    _signature(d, 464, 104, rgb("c02a5c"), 0.44, 2)
    # Reddedilen isimler
    for x, y, word in ((388, 172, "SON"), (460, 150, "SON(2)"), (430, 196, "SON_GERÇEK")):
        half = _word_width(word) // 2 + 6
        _rect(d, x - half, y - 5, x + half, y + 13, fill=rgb("cfc4a4"), outline=rgb(INK))
        write_on(s.im, x, y, word, "4a3a44")
        d.line([(x - half + 3, y + 5), (x + half - 3, y + 3)], fill=rgb("c0304a"), width=2)
    # Ahsap lambri
    wood = ramp("4a3640")
    _rect(d, 0, H - 84, W, H, fill=wood[1])
    _rect(d, 0, H - 88, W, H - 82, fill=wood[3])
    for x in range(0, W, 38):
        d.line([(x, H - 80), (x, H)], fill=wood[0], width=2)
        d.line([(x + 2, H - 80), (x + 2, H)], fill=wood[2], width=1)
    # Duvara sicramis boya
    for i in range(26):
        x, y, q = rng.randrange(330, W - 10), rng.randrange(H - 150, H - 20), rng.randrange(2, 8)
        c = mix(rng.choice(("d83a7a", "2fa8a0", "e0a03a", "6a5ad0")), "2a2a3c", 0.35)
        _ell(d, x - q, y - q * .8, x + q, y + q * .8, fill=c)
        if q > 5:
            d.line([(x, y), (x, y + q * 3)], fill=c, width=2)
    s.glow(238, 74, 120, "a8b4f0", 0.30, 0.9)
    s.settle("1c2036", .08, .05)
    s.finish(150, accents=("d8b46a", "c02a5c")).convert("RGB").save(os.path.join(ART, "oda_atolye_arka.png"))


def orta_atolye():
    x, _, w, h = AREAS["atolye"]
    W, H = P(w), P(h)
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    at = lambda v: W - P(v) if x < 0 else P(v)
    # Yuva panosu
    a, b = sorted((at(66), at(144)))
    for i in range(a, b, 16):
        _slab(d, i, H - 150, min(b, i + 16), H, mix("5a7a7c", INK, 0.16 + 0.07 * ((i // 16) % 2)))
    _slab(d, a - 6, H - 160, b + 6, H - 148, "8fb4ae")
    for n, (dist, wide, tall) in enumerate(LEDGES["atolye"]):
        la, lb, top = at(dist) - P(wide) // 2, at(dist) + P(wide) // 2, H - P(tall)
        cx = (la + lb) // 2
        if n == 1:
            # Tablonun yaldizli cercevesi: ici bos, tuvali w3_atolye.gd cizer
            g = ramp("c8922e")
            foot, iw = H - P(16), P(84) // 2
            for x0, y0, x1, y1 in ((la, top, lb, top + 12), (la, foot, lb, foot + 12), (la, top, cx - iw, foot + 12), (cx + iw, top, lb, foot + 12)):
                _slab(d, x0, y0, x1, y1, "c8922e")
            for i in range(la + 8, lb - 6, 12):
                _ell(d, i, top + 4, i + 5, top + 9, fill=g[4], outline=g[0])
                _ell(d, i, foot + 3, i + 5, foot + 8, fill=g[3], outline=g[0])
            for kx in (la + 4, lb - 4):
                for ky in (top + 6, foot + 6):
                    _ell(d, kx - 9, ky - 9, kx + 9, ky + 9, fill=g[3], outline=rgb(INK))
                    _ell(d, kx - 4, ky - 4, kx + 4, ky + 4, fill=rgb("a02a4c"), outline=g[0])
            _slab(d, cx - 40, foot + 12, cx - 30, H, "6a4a34")
            _slab(d, cx + 30, foot + 12, cx + 40, H, "6a4a34")
        else:
            # Boya tenekeleri uzerinde kalas
            for k, c in enumerate(("d83a7a", "2fa8a0", "e0a03a") if n == 0 else ("6a5ad0", "d8583a", "4fae5a")):
                tx = la + 8 + k * ((lb - la - 38) // 2)
                for row in range(2):
                    ty = top + 10 + row * ((H - top - 10) // 2)
                    _slab(d, tx, ty, tx + 24, ty + (H - top - 10) // 2, "8a90a4")
                    _rect(d, tx + 3, ty + 9, tx + 21, ty + 22, fill=ramp(c)[3], outline=rgb(INK))
                    d.line([(tx + 6, ty + 4), (tx + 6, ty + 12)], fill=ramp(c)[4], width=3)
            _slab(d, la, top, lb, top + 11, "c89a64")
    word = "ELEŞTİRME"
    scx, half = at(257), _word_width(word) // 2 + 6
    _slab(d, scx - 3, H - 30, scx + 3, H, "4a3640")
    _slab(d, scx - half, H - 50, scx + half, H - 30, "a02a4c")
    write_on(im, scx, H - 44, word, "fff0e0")
    # Yerde boya golcukleri ve firca saplari
    rng = random.Random(72)
    for i in range(0, W, 26):
        if rng.random() < 0.5:
            c = rng.choice(("d83a7a", "2fa8a0", "e0a03a", "6a5ad0"))
            q = rng.randrange(8, 20)
            _ell(d, i, H - 5, i + q, H + 4, fill=ramp(c)[3], outline=rgb(INK))
    im.save(os.path.join(ART, "oda_atolye_orta.png"))


def _near_atolye(im, W, H):
    d = ImageDraw.Draw(im)
    # Sol: yakinda duran sovale ve ortulu tuval; sag: sarkan perde kosesi
    _curtain_swag(d, W, 1, 96, 96)
    d.polygon([(4, H - 170), (18, H - 170), (52, H), (32, H)], fill=ramp("6a4a34")[1], outline=rgb(INK))
    d.polygon([(-10, H - 210), (74, H - 190), (66, H - 84), (-10, H - 72)], fill=ramp("b8b0a4")[2], outline=rgb(INK))
    for i in range(4):
        d.line([(i * 18, H - 200), (i * 15 - 4, H - 82)], fill=ramp("b8b0a4")[1], width=2)
    _slab(d, -8, H - 56, 84, H - 44, "6a4a34")
    for i, c in enumerate(("d83a7a", "2fa8a0")):
        _slab(d, 60 + i * 22, H - 26, 80 + i * 22, H, c)
    return _darken_fg(im, "141a26", 0.30)


# ================================================================ CERCEVELER (build_world3.frame ustune ince dokunus)

def cerceve(key):
    world.frame(key)
    path = os.path.join(ART, "oda_%s_cerceve.png" % key)
    with Image.open(path) as raw:
        im = raw.convert("RGBA")
    d = ImageDraw.Draw(im)
    _, _, w, h = AREAS[key]
    _, _, low = LOOK[key]
    W, bar, floor_ = P(w + 16), P(18), P(h + 4)
    door = floor_ - P(46)
    q = ramp(low)

    if key == "galeri":
        # Parke derzleri, ince yaldiz cizgisi ve kenarda kucuk pirinc percinler
        d.line([0, floor_ + 2, W, floor_ + 2], fill=ramp("d4a442")[4], width=1)
        for px in range(18, W - 10, 36):
            d.line([px, floor_ + 8, px, floor_ + 23], fill=q[0], width=1)
            d.line([px + 1, floor_ + 8, px + 1, floor_ + 23], fill=q[3], width=1)
        for ry in range(bar + 24, door - 12, 64):
            for rx in (5, W - 6):
                _rect(d, rx - 1, ry - 1, rx + 1, ry + 1, fill=ramp("c8963c")[3])
    elif key == "atolye":
        # Zemine damlamis boya
        rng = random.Random(73)
        for px in range(14, W - 20, 30):
            c = ramp(rng.choice(("d83a7a", "2fa8a0", "e0a03a", "6a5ad0")))
            _rect(d, px, floor_ + 1, px + rng.randrange(4, 14), floor_ + 3, fill=c[3])
            if rng.random() < 0.4:
                d.line([px + 3, floor_ + 3, px + 3, floor_ + rng.randrange(7, 14)], fill=c[2], width=2)
    elif key == "tuval":
        # Ahsap tuval sasesi zimba telleri ve kosede ufak maskeleme bandi
        for px in range(24, W - 20, 44):
            _rect(d, px, floor_ + 11, px + 5, floor_ + 13, fill=rgb("b8bcc8"), outline=rgb("484458"))
        ov = Image.new("RGBA", im.size, (0, 0, 0, 0))
        _tape(ImageDraw.Draw(ov), W - 24, floor_ + 10, 30, 10, -0.45)
        im = Image.alpha_composite(im, ov)

    im.save(path)


# ================================================================ 3. ON PARALAKS KATMANLARI (oda_<id>_on.png)
# w3_room_view.gd: _near.position = (area.size * 0.5 - shift * Vector2(0.16, 0.05)).round()
# shift clamp (-240..240, -140..140) -> en cok (+-38.4, +-7.0) mantik pikseli -> W = P(w + 80), H = P(h + 16).
# Ortadaki %70 tamamen bos (saydam), esyalar yalniz dis %14.5 kenarlarda ve seyrektir.

def _darken_fg(im, dark_c, k=0.28):
    alpha = im.getchannel("A")
    body = Image.blend(im.convert("RGB"), Image.new("RGB", im.size, rgb(dark_c)), k)
    body.putalpha(alpha)
    return body


def _clear_middle(im):
    W, H = im.size
    cut = int(W * 0.15)
    im.paste((0, 0, 0, 0), (cut - 2, 0, W - cut + 2, H))
    return im


def _curtain_swag(d, W, side, reach, drop):
    """Ust koseden sarkan koyu kadife perde kosesi ve altin puskul."""
    vel = ramp("5a162c")
    gold = ramp("b68834")
    fx = (lambda u: u) if side < 0 else (lambda u: W - 1 - u)
    # Perde govdesi (y = 0'a yapisik)
    pts = [
        (fx(0), 0), (fx(reach), 0),
        (fx(reach * 0.88), drop * 0.34),
        (fx(reach * 0.56), drop * 0.68),
        (fx(reach * 0.24), drop * 0.90),
        (fx(0), drop),
    ]
    d.polygon(pts, fill=vel[1], outline=rgb(INK))
    # Kıvrım golgeleri
    for k, f in ((2, 0.72), (0, 0.52), (3, 0.34), (0, 0.18)):
        d.line([(fx(reach * f), 0), (fx(reach * f * 0.35), drop * (0.55 + (1 - f) * 0.35))], fill=vel[k], width=3)
    # Altin kordon ve puskul
    tx, ty = fx(reach * 0.32), drop * 0.74
    d.line([(fx(0), drop * 0.66), (tx, ty)], fill=gold[3], width=3)
    d.line([(tx, ty), (tx, ty + 24)], fill=gold[2], width=2)
    d.polygon([(tx - 4, ty + 20), (tx + 4, ty + 20), (tx + 6, ty + 34), (tx - 6, ty + 34)], fill=gold[3], outline=rgb(INK))
    _ell(d, tx - 3, ty + 15, tx + 3, ty + 21, fill=gold[4], outline=rgb(INK))


def _near_galeri(im, W, H):
    d = ImageDraw.Draw(im)
    gold = ramp("9a722e")
    # Sol oda -> kapi sagda: sol kenar zengin, sag kenarda orta bant kural dosyasi icin acik
    _curtain_swag(d, W, -1, 108, 128)
    _curtain_swag(d, W, 1, 102, 106)
    # Ustten sarkan eriyen altin tavan damlalari
    for dx, drop in ((84, 38), (102, 22), (W - 88, 30)):
        d.polygon([(dx - 6, 0), (dx + 6, 0), (dx + 3, drop - 5), (dx, drop), (dx - 3, drop - 5)], fill=gold[2], outline=rgb(INK))
        _ell(d, dx - 4, drop - 7, dx + 4, drop + 1, fill=gold[3], outline=rgb(INK))
    # Sol orta: yakin dev yaldizli cercevenin kosesi
    _slab(d, -8, 168, 42, 266, "8a6228")
    _rect(d, -4, 178, 30, 256, fill=rgb("2c1824"), outline=rgb(INK))
    _ell(d, 34, 174, 44, 184, fill=gold[3], outline=rgb(INK))
    _ell(d, 34, 252, 44, 262, fill=gold[3], outline=rgb(INK))
    # Sol alt: kadife ip ve pirinc direk ucu
    _slab(d, 10, H - 64, 22, H, "8e6628")
    _ell(d, 10, H - 72, 22, H - 60, fill=gold[3], outline=rgb(INK))
    _rope(d, 16, H - 62, 106, H + 6, 10, "861a34", 5)
    # Sag alt: kucuk direk tabani ve kadife kose (kapiyi kapamaz)
    _slab(d, W - 36, H - 40, W + 4, H, "7e5a24")
    _rope(d, W - 26, H - 36, W - 88, H + 6, 6, "861a34", 4)
    return _darken_fg(im, "1c0d1c", 0.24)


def _near_tuval(im, W, H):
    # Sag oda -> kapi solda: sag kenar zengin, sol kenar orta bant acik
    # Sol ust: capraz bant + egik kursun kalem ucu
    ov = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    od = ImageDraw.Draw(ov)
    _tape(od, 44, 24, 96, 20, -0.58, "c4b07c", 184)
    _tape(od, 86, 14, 52, 14, 0.38, "bca874", 160)
    _tape(od, W - 44, 22, 88, 18, 0.56, "c4b07c", 180)
    im = Image.alpha_composite(im, ov)
    d = ImageDraw.Draw(im)

    # Sol ustten giren kalem govdesi (0..96, 36..102)
    wood, pink, lead = ramp("c89444"), ramp("c4647a"), rgb("2c2638")
    d.polygon([(-8, 36), (62, 74), (56, 86), (-8, 52)], fill=wood[2], outline=rgb(INK))
    d.polygon([(62, 74), (86, 94), (56, 86)], fill=ramp("d4bc94")[3], outline=rgb(INK))
    d.polygon([(76, 86), (88, 95), (73, 91)], fill=lead)
    # Sol alt: kucuk bant ucu ve 3 silgi kirintisi
    ov2 = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    _tape(ImageDraw.Draw(ov2), 34, H - 18, 66, 15, 0.44, "bfa876", 174)
    im = Image.alpha_composite(im, ov2)
    d = ImageDraw.Draw(im)
    for cx, cy, rx in ((56, H - 14, 5), (76, H - 10, 4), (88, H - 20, 3)):
        _ell(d, cx - rx, cy - 3, cx + rx, cy + 3, fill=pink[2], outline=rgb(INK))

    # Sag ustten giren firca ucu + sarkan boya damlasi
    handle = ramp("7c4a34")
    metal = ramp("9aa0b0")
    bristle = ramp("267884")
    d.polygon([(W + 6, 24), (W - 64, 72), (W - 56, 84), (W + 6, 40)], fill=handle[2], outline=rgb(INK))
    d.polygon([(W - 64, 72), (W - 78, 82), (W - 70, 94), (W - 56, 84)], fill=metal[2], outline=rgb(INK))
    d.polygon([(W - 78, 82), (W - 106, 108), (W - 92, 112), (W - 70, 94)], fill=bristle[2], outline=rgb(INK))
    d.polygon([(W - 104, 114), (W - 98, 128), (W - 106, 134), (W - 110, 128)], fill=bristle[3], outline=rgb(INK))

    # Sag alt: sovalye (easel) ayagi ve kose destek tahtasi
    easel = ramp("6c4c34")
    d.polygon([(W - 10, H - 142), (W + 6, H - 142), (W - 18, H), (W - 36, H)], fill=easel[1], outline=rgb(INK))
    d.line([(W - 14, H - 138), (W - 32, H)], fill=easel[3], width=2)
    _slab(d, W - 78, H - 48, W + 4, H - 34, "7c5a3e")
    _ell(d, W - 96, H - 18, W - 84, H - 6, fill=pink[2], outline=rgb(INK))
    return _darken_fg(im, "241c2c", 0.24)


def _leaf_cluster(d, cx, cy, r, c_hex, seed):
    rng = random.Random(seed)
    t = ramp(c_hex)
    for _ in range(5):
        ox, oy = rng.uniform(-r * 0.55, r * 0.55), rng.uniform(-r * 0.45, r * 0.45)
        rr = r * rng.uniform(0.45, 0.78)
        _ell(d, cx + ox - rr, cy + oy - rr * 0.78, cx + ox + rr, cy + oy + rr * 0.78, fill=t[rng.choice((1, 2, 2, 3))], outline=rgb(INK))


def _near_otlak(im, W, H):
    # Sol oda -> kapi sagda
    d = ImageDraw.Draw(im)
    leaf = "3c7432"
    # Ust koselerde sarkan yaprak dallari
    d.line([(0, 18), (64, 42), (104, 58)], fill=rgb("4a3222"), width=5)
    for cx, cy, r, sd in ((24, 18, 28, 1), (58, 32, 24, 2), (90, 52, 18, 3)):
        _leaf_cluster(d, cx, cy, r, leaf, sd)
    d.line([(W, 14), (W - 58, 36), (W - 96, 50)], fill=rgb("4a3222"), width=4)
    for cx, cy, r, sd in ((W - 22, 16, 26, 4), (W - 56, 30, 22, 5), (W - 86, 46, 16, 6)):
        _leaf_cluster(d, cx, cy, r, leaf, sd)

    # Sol alt: ahsap cit diregi ve uzun ot demeti
    _slab(d, -4, H - 114, 34, H, "6a462c")
    _slab(d, 26, H - 82, 64, H - 68, "5e3e26")
    grass = ramp("3e7a34")
    for i in range(11):
        bx = 6 + i * 10
        tall = max(22, 92 - i * 7)
        lean = 10 if i % 2 == 0 else -8
        pts = [(bx - 4, H), (bx + 4, H), (bx + lean, H - tall)]
        d.polygon(pts, fill=grass[1 + (i % 3)], outline=rgb(INK))
    # Minik karahindiba sapi
    d.line([(82, H), (88, H - 56)], fill=grass[2], width=2)
    _ell(d, 80, H - 64, 96, H - 48, fill=rgb("b8c4b4"), outline=rgb(INK))

    # Sag alt: alcak ot tutami (kapiyi kapamaz)
    for i in range(7):
        bx = W - 8 - i * 13
        tall = max(16, 48 - i * 5)
        lean = -7 if i % 2 == 0 else 6
        d.polygon([(bx - 4, H), (bx + 4, H), (bx + lean, H - tall)], fill=grass[1 + (i % 3)], outline=rgb(INK))
    return _darken_fg(im, "182a1e", 0.28)


def _popup_bud(d, cx, cy, r=9):
    """Kucuk X goncali bahce cicegi."""
    p = ramp("a83e6e")
    _ell(d, cx - r, cy - r, cx + r, cy + r, fill=p[2], outline=rgb(INK))
    _ell(d, cx - r + 2, cy - r + 2, cx + 1, cy + 1, fill=p[3])
    d.line([(cx - 4, cy - 4), (cx + 4, cy + 4)], fill=rgb("d8c4cc"), width=2)
    d.line([(cx + 4, cy - 4), (cx - 4, cy + 4)], fill=rgb("d8c4cc"), width=2)


def _near_bahce(im, W, H):
    # Sag oda -> kapi solda
    d = ImageDraw.Draw(im)
    vine = ramp("34663c")
    # Sol ust: sera cercevesi ve sarkan sarmaşık + X gonca
    _slab(d, -4, -4, 24, 96, "764a62")
    pts_l = [(16, 0), (34, 42), (62, 74), (88, 108)]
    d.line(pts_l, fill=rgb(INK), width=6, joint="curve")
    d.line(pts_l, fill=vine[2], width=3, joint="curve")
    for lx, ly in ((34, 42), (62, 74), (48, 22), (82, 92)):
        _ell(d, lx - 10, ly - 5, lx + 10, ly + 6, fill=vine[2], outline=rgb(INK))
    _popup_bud(d, 90, 110, 8)
    # Sol alt: kucuk saksi kosesi ve 2 yaprak
    d.polygon([(-4, H - 38), (52, H - 38), (44, H), (-4, H)], fill=ramp("8c4c34")[1], outline=rgb(INK))
    _slab(d, -6, H - 46, 56, H - 34, "9e583c")
    _ell(d, 48, H - 32, 74, H - 16, fill=vine[2], outline=rgb(INK))
    _ell(d, 64, H - 20, 88, H - 6, fill=vine[1], outline=rgb(INK))

    # Sag kenar: dikey sera cam diregi + sarkan sarmasiklar + alt cicek sapi
    _slab(d, W - 22, -4, W + 4, H + 4, "764a62")
    pts_r = [(W - 18, 0), (W - 44, 54), (W - 76, 98), (W - 96, 144)]
    d.line(pts_r, fill=rgb(INK), width=6, joint="curve")
    d.line(pts_r, fill=vine[2], width=3, joint="curve")
    for lx, ly in ((W - 36, 36), (W - 60, 74), (W - 84, 114), (W - 44, 104)):
        _ell(d, lx - 11, ly - 6, lx + 11, ly + 6, fill=vine[2], outline=rgb(INK))
    _popup_bud(d, W - 96, 148, 9)
    # Sag alt: yukselen cicek sapi ve gonca
    stem = [(W - 42, H), (W - 56, H - 48), (W - 76, H - 84)]
    d.line(stem, fill=rgb(INK), width=6, joint="curve")
    d.line(stem, fill=vine[2], width=3, joint="curve")
    _ell(d, W - 76, H - 56, W - 46, H - 40, fill=vine[2], outline=rgb(INK))
    _ell(d, W - 52, H - 34, W - 24, H - 18, fill=vine[1], outline=rgb(INK))
    _popup_bud(d, W - 78, H - 88, 10)
    return _darken_fg(im, "241428", 0.28)


def _near_selale(im, W, H):
    # Sol oda -> kapi sagda
    d = ImageDraw.Draw(im)
    rock = ramp("3e5874")
    # Sol ust islak kaya cikintisi
    d.polygon([(0, 0), (108, 0), (92, 46), (60, 82), (24, 116), (0, 134)], fill=rock[1], outline=rgb(INK))
    d.polygon([(0, 0), (96, 0), (80, 32), (28, 66), (0, 78)], fill=rock[2])
    # Sag ust kucuk kaya cikintisi
    d.polygon([(W, 0), (W - 100, 0), (W - 76, 40), (W - 34, 72), (W, 88)], fill=rock[1], outline=rgb(INK))
    d.polygon([(W, 0), (W - 86, 0), (W - 64, 28), (W, 56)], fill=rock[2])

    # Sol alt ve sag alt islak kayalar
    d.polygon([(0, H - 94), (36, H - 84), (72, H - 54), (94, H), (0, H)], fill=rock[1], outline=rgb(INK))
    d.line([(2, H - 92), (36, H - 82), (70, H - 52)], fill=rock[4], width=2)
    d.polygon([(W, H - 42), (W - 56, H - 36), (W - 84, H), (W, H)], fill=rock[1], outline=rgb(INK))
    d.line([(W - 56, H - 35), (W - 82, H - 2)], fill=rock[4], width=2)

    # Yari saydam su ve bayt seritleri
    ov = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    od = ImageDraw.Draw(ov)
    for sx, y0, y1, sw in ((46, 86, 224, 3), (78, 52, 186, 2), (96, 12, 122, 2), (W - 66, 46, 126, 2), (W - 92, 10, 98, 2)):
        od.line([(sx, y0), (sx, y1)], fill=(154, 218, 242, 118), width=sw)
        _ell(od, sx - 2, y1 + 8, sx + 2, y1 + 15, fill=(190, 236, 252, 148))
    # Su sicrama damlaciklari
    for dx, dy in ((64, H - 72), (88, H - 46), (104, H - 26), (W - 64, H - 48), (W - 90, H - 22)):
        _ell(od, dx - 2, dy - 2, dx + 2, dy + 2, fill=(182, 232, 250, 142))
    # Su damlalarinin icinde birkac soluk 0/1
    for bx, by, ch in ((46, 152, "1"), (78, 122, "0"), (W - 66, 88, "1")):
        dots, _ = cells(ch)
        for u, v in dots:
            _rect(od, bx - 2 + u, by + v, bx - 2 + u, by + v, fill=(210, 244, 255, 165))
    im = _darken_fg(im, "121e30", 0.24)
    return Image.alpha_composite(im, ov)


def _near_zip(im, W, H):
    # Sag oda -> kapi solda
    d = ImageDraw.Draw(im)
    cav = ramp("463670")
    brass = ramp("a48234")
    # Sol ust sarkitlar
    for sx, sw, sh in ((18, 20, 106), (56, 16, 72), (90, 12, 46)):
        d.polygon([(sx - sw, 0), (sx + sw, 0), (sx, sh)], fill=cav[1], outline=rgb(INK))
        d.polygon([(sx - sw + 3, 0), (sx - 1, 0), (sx - 1, sh - 6)], fill=cav[2])
    # Sag ust sarkitlar
    for sx, sw, sh in ((W - 22, 22, 124), (W - 62, 16, 84), (W - 96, 12, 50)):
        d.polygon([(sx - sw, 0), (sx + sw, 0), (sx, sh)], fill=cav[1], outline=rgb(INK))
        d.polygon([(sx - sw + 3, 0), (sx - 1, 0), (sx - 1, sh - 6)], fill=cav[2])

    # Sag kenarda dev fermuar disleri (y = 92..276; merkeze yaklasik 76 px kadar uzanir)
    _slab(d, W - 36, 82, W + 4, 282, "3c2e5a")
    for i, zy in enumerate(range(92, 272, 18)):
        out = 76 if i % 2 == 0 else 60
        _slab(d, W - out, zy, W - 30, zy + 11, "9c7a32")
        _rect(d, W - out + 2, zy + 2, W - 34, zy + 3, fill=brass[4])

    # Alt dikitler
    for sx, sw, sh in ((22, 18, 46), (62, 13, 28)):
        d.polygon([(sx - sw, H), (sx + sw, H), (sx, H - sh)], fill=cav[1], outline=rgb(INK))
        d.polygon([(sx - sw + 3, H), (sx - 1, H), (sx - 1, H - sh + 5)], fill=cav[2])
    for sx, sw, sh in ((W - 24, 22, 96), (W - 64, 16, 60), (W - 96, 12, 34)):
        d.polygon([(sx - sw, H), (sx + sw, H), (sx, H - sh)], fill=cav[1], outline=rgb(INK))
        d.polygon([(sx - sw + 3, H), (sx - 1, H), (sx - 1, H - sh + 5)], fill=cav[2])

    # Ust koselerde ince orumcek agi
    ov = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    od = ImageDraw.Draw(ov)
    web = (186, 174, 214, 96)
    for ax, ay in ((108, 2), (96, 46), (64, 82), (24, 108)):
        od.line([(0, 0), (ax, ay)], fill=web, width=1)
    for r in (28, 52, 76):
        pts = [(math.cos(a) * r, math.sin(a) * r) for a in (0.08, 0.48, 0.94, 1.38)]
        od.line(pts, fill=web, width=1)
    for ax, ay in ((W - 108, 2), (W - 92, 52), (W - 58, 92)):
        od.line([(W, 0), (ax, ay)], fill=web, width=1)
    for r in (32, 60):
        pts = [(W - math.cos(a) * r, math.sin(a) * r) for a in (0.08, 0.54, 1.05)]
        od.line(pts, fill=web, width=1)

    im = _darken_fg(im, "160f28", 0.28)
    return Image.alpha_composite(im, ov)


NEAR_DRAWERS = {
    "atolye": _near_atolye,
    "galeri": _near_galeri,
    "tuval": _near_tuval,
    "otlak": _near_otlak,
    "bahce": _near_bahce,
    "selale": _near_selale,
    "zip": _near_zip,
}


def near(key):
    _, _, w, h = AREAS[key]
    W, H = P(w + 80), P(h + 16)
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    im = NEAR_DRAWERS[key](im, W, H)
    _clear_middle(im)
    im.save(os.path.join(ART, "oda_%s_on.png" % key))


# ================================================================ is tablosu ve calistirma

JOBS = {
    "arka_galeri": arka_galeri,
    "orta_galeri": orta_galeri,
    "cerceve_galeri": functools.partial(cerceve, "galeri"),
    "arka_tuval": arka_tuval,
    "orta_tuval": orta_tuval,
    "cerceve_tuval": functools.partial(cerceve, "tuval"),
    "arka_atolye": arka_atolye,
    "orta_atolye": orta_atolye,
    "cerceve_atolye": functools.partial(cerceve, "atolye"),
}
for _key in NEAR_ROOMS:
    JOBS["on_" + _key] = functools.partial(near, _key)

GROUPS = {
    "galeri": ["arka_galeri", "orta_galeri", "cerceve_galeri", "on_galeri"],
    "tuval": ["arka_tuval", "orta_tuval", "cerceve_tuval", "on_tuval"],
    "atolye": ["arka_atolye", "orta_atolye", "cerceve_atolye", "on_atolye"],
    "arka": ["arka_galeri", "arka_tuval"],
    "orta": ["orta_galeri", "orta_tuval"],
    "cerceve": ["cerceve_galeri", "cerceve_tuval"],
    "on": ["on_" + k for k in NEAR_ROOMS],
    **{k: ["on_" + k] for k in ("otlak", "bahce", "selale", "zip")},
}


def resolve(args):
    if not args:
        return list(JOBS)
    picks = []
    for raw in args:
        name = raw[:-4] if raw.endswith(".png") else raw
        if name.startswith("oda_"):
            name = name[4:]
        if name not in JOBS and name not in GROUPS and "_" in name:
            parts = name.rsplit("_", 1)
            swapped = "%s_%s" % (parts[1], parts[0])
            if swapped in JOBS:
                name = swapped
        if name in JOBS:
            picks.append(name)
        elif name in GROUPS:
            picks.extend(GROUPS[name])
        else:
            raise KeyError(raw)
    return list(dict.fromkeys(picks))


def paint(name):
    os.makedirs(ART, exist_ok=True)
    JOBS[name]()
    return name


if __name__ == "__main__":
    t0 = time.perf_counter()
    try:
        names = resolve(sys.argv[1:])
    except KeyError as err:
        valid = ", ".join(list(JOBS) + list(GROUPS))
        print("Bilinmeyen ad: %s\nGecerliler: %s" % (err.args[0], valid), file=sys.stderr)
        sys.exit(2)
    for name in names:
        paint(name)
        print("cizildi", name, flush=True)
    print("toplam %d resim (%.2f sn)" % (len(names), time.perf_counter() - t0))
