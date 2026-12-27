"""3. Boss OTOMATİK DÜZELTME resimleri • python -X utf8 tools/build_duzelt.py [esya|boss|önizleme.png]

duzelt_esya: kelimelerin eşyaları, 80x80 kareler (sıra WORDS; w3_duzelt_sozluk.gd aynı sırayı okur).
duzelt_boss: konuşan sözlük, 200x200, 15 kare. Form başına 5: bekle, bekle, konuş, saldır, sersem (0-4 HOCA, 5-9 KOCA, 10-14 BOŞ).
"""
import math
import os
import random
import sys

from PIL import Image, ImageDraw

from build_asfalt import INK, Pen, tone

ART = os.path.join(os.path.dirname(__file__), "..", "assets", "sprites", "w3")
WHITE, GOLD, RED, BLUE, GREEN, PINK, GREY, BROWN = "#fff6e4", "#ffc93a", "#e8434f", "#58a8ff", "#5fd06a", "#ff7eb0", "#9aa0b8", "#a8683c"
WORDS = ["TAŞ", "KAŞ", "KUŞ", "BAŞ", "YAŞ", "TUŞ", "DUŞ", "DİŞ", "DİL", "BUZ", "MUZ", "TUZ", "SEL", "SAL", "TEL", "JEL", "ÇAN", "CAN", "ÇAM", "FİL", "PİL", "ZİL", "ZAR", "NAR", "KAR", "ARI", "AYI", "KAYA", "MAYA", "KAFA", "YILAN", "YALAN", "KAZIK", "KAZAK", "KAYIK", "KAPAN", "KAZAN", "KABAN", "SOPA", "SOBA", "SODA"]


def goz(p, x, y, r=3, look=0, kizgin=False):
	p.ball(x, y, r, r, WHITE); p.flat(x - 1 + look, y - 1, 2, 3, INK)
	if kizgin: p.line([(x - r - 1, y - r - 1 if look > 0 else y - r + 1), (x + r + 1, y - r + 1 if look > 0 else y - r - 1)], INK, 2)


def yuz(p, x, y, ac=9, r=3, agiz=True):
	goz(p, x - ac // 2, y, r, 1, True); goz(p, x + ac // 2 + 1, y, r, 0, True)
	if agiz: p.box(x - 3, y + 5, 8, 4, "#5a1430"); p.flat(x - 2, y + 5, 2, 2, WHITE); p.flat(x + 2, y + 5, 2, 2, WHITE)


def tas(p): p.poly([(6, 32), (3, 21), (11, 9), (25, 6), (36, 17), (36, 31), (28, 36), (12, 36)], GREY); p.poly([(11, 11), (24, 8), (28, 14), (14, 18)], tone(GREY, .4), None); p.line([(28, 28), (32, 24), (30, 20)], tone(GREY, -.4)); yuz(p, 18, 23)
def kas(p):
	for x, s in ((4, 1), (36, -1)): p.poly([(x, 15), (x + s * 9, 9), (x + s * 15, 17), (x + s * 14, 23), (x + s * 7, 17), (x + s * 1, 22)], "#3c2430"); p.line([(x + s * 4, 14), (x + s * 9, 11), (x + s * 13, 16)], "#7a4a50", 2)
	p.ball(12, 28, 4, 4, WHITE); p.ball(28, 28, 4, 4, WHITE); p.flat(12, 27, 3, 3, INK); p.flat(26, 27, 3, 3, INK)
def kus(p): p.poly([(14, 20), (2, 10), (4, 24), (12, 28)], BLUE); p.ball(21, 22, 12, 10, BLUE); p.ball(22, 26, 8, 5, WHITE, None); p.poly([(31, 17), (39, 21), (31, 24)], GOLD); goz(p, 26, 17, 3, 1); p.line([(18, 31), (18, 37)], GOLD, 2); p.line([(24, 31), (24, 37)], GOLD, 2); p.poly([(16, 16), (24, 20), (15, 28), (9, 22)], tone(BLUE, -.25))
def bas(p): p.ball(20, 21, 14, 15, "#ffc89a"); p.d.pieslice((5, 3, 35, 27), 180, 360, fill="#5a3420", outline=INK); p.flat(8, 15, 24, 4, "#ffc89a"); yuz(p, 19, 21, 11); p.ball(5, 22, 3, 4, "#ffb080"); p.ball(35, 22, 3, 4, "#ffb080")
def yas(p):
	for x, y, k in ((20, 16, 13), (8, 27, 6), (32, 28, 6)): p.poly([(x, y - k - 2), (x + int(k * .75), y + 1), (x - int(k * .75), y + 1)], BLUE); p.ball(x, y + k // 3, int(k * .8), int(k * .75), BLUE); p.flat(x - int(k * .4), y, max(1, k // 5), max(2, k // 3), WHITE)
	goz(p, 16, 21, 2); goz(p, 24, 21, 2)
def tus(p): p.box(4, 12, 32, 25, tone(GREY, -.3), 4); p.box(6, 6, 28, 23, WHITE, 4); p.flat(9, 8, 22, 2, "#ffffff"); p.line([(14, 22), (20, 13), (26, 22)], INK, 2); p.line([(17, 19), (23, 19)], INK, 1)
def dus(p):
	p.line([(33, 38), (33, 7), (18, 7), (18, 12)], INK, 5); p.line([(33, 38), (33, 7), (18, 7), (18, 12)], tone(GREY, .4), 3); p.poly([(9, 19), (14, 12), (23, 12), (28, 19)], GREY)
	for i in range(5): p.line([(10 + i * 4, 22 + i % 2 * 2), (8 + i * 4, 35)], BLUE, 2)
def dis(p): p.poly([(6, 8), (13, 4), (20, 8), (27, 4), (34, 8), (35, 20), (29, 37), (24, 24), (16, 24), (11, 37), (5, 20)], WHITE); yuz(p, 19, 14, 11, 3, False); p.line([(9, 9), (9, 18)], "#ffffff", 2)
def dil(p): p.box(4, 3, 32, 13, "#8a1f3c", 5); p.flat(8, 4, 24, 4, WHITE); p.box(11, 10, 19, 27, PINK, 8); p.line([(20, 12), (20, 30)], tone(PINK, -.35), 2); p.flat(14, 14, 2, 10, tone(PINK, .5))
def buz(p): p.poly([(5, 14), (19, 6), (35, 12), (35, 30), (21, 37), (5, 31)], "#a8ecff"); p.poly([(5, 14), (19, 6), (35, 12), (21, 19)], "#e0fbff"); p.line([(21, 19), (21, 37)], "#6fc4e8", 2); yuz(p, 13, 22, 7, 2)
def muz(p): p.poly([(8, 6), (13, 5), (15, 18), (24, 27), (36, 28), (35, 33), (22, 36), (10, 27), (6, 15)], GOLD); p.poly([(12, 9), (14, 20), (24, 29), (32, 30), (22, 31), (12, 23)], tone(GOLD, .5), None); p.box(7, 3, 6, 5, BROWN); goz(p, 15, 24, 2); goz(p, 21, 28, 2)
def tuz(p):
	p.poly([(11, 14), (29, 14), (33, 37), (7, 37)], WHITE); p.box(10, 5, 20, 10, GREY, 4)
	for x in (14, 19, 24): p.flat(x, 8, 2, 2, INK)
	p.line([(23, 21), (17, 21), (17, 26), (23, 26), (23, 31), (17, 31)], RED, 2)
def sel(p): p.poly([(1, 37), (2, 22), (9, 10), (21, 5), (32, 10), (35, 18), (28, 15), (22, 18), (23, 26), (31, 31), (39, 30), (39, 37)], BLUE); p.line([(6, 24), (11, 14), (20, 9), (29, 11)], WHITE, 3); p.ball(33, 20, 2, 2, WHITE, None); p.ball(29, 23, 2, 2, WHITE, None); yuz(p, 13, 23, 7, 3)
def sal(p):
	for i in range(5): p.box(3, 22 + i * 3, 34, 5, BROWN if i % 2 else tone(BROWN, .25), 2)
	p.line([(18, 23), (18, 3)], INK, 3); p.poly([(20, 4), (34, 17), (20, 19)], WHITE); p.line([(22, 14), (28, 14)], RED, 2)
def tel(p):
	p.line([(4, 32), (4, 8)], INK, 4); p.line([(35, 32), (35, 8)], INK, 4); p.d.arc((4, -4, 35, 22), 20, 160, fill=INK, width=4); p.d.arc((4, -3, 35, 21), 20, 160, fill=GOLD, width=2); p.box(1, 30, 7, 7, GREY); p.box(32, 30, 7, 7, GREY)
	p.poly([(21, 20), (14, 30), (19, 30), (16, 39), (27, 27), (21, 27), (25, 20)], GOLD)
def jel(p): p.box(8, 10, 24, 27, "#7de88a", 7); p.box(13, 2, 14, 9, WHITE, 2); p.flat(11, 14, 3, 14, "#d8ffd8"); p.ball(25, 29, 2, 2, "#d8ffd8", None); goz(p, 17, 22, 2); goz(p, 24, 22, 2)
def can(p): p.d.arc((15, 1, 25, 11), 0, 360, fill=INK, width=3); p.poly([(20, 6), (30, 13), (33, 29), (38, 33), (2, 33), (7, 29), (10, 13)], GOLD); p.line([(13, 14), (11, 27)], tone(GOLD, .6), 3); p.ball(20, 35, 4, 3, BROWN); yuz(p, 20, 20, 9)
def kalp(p): p.poly([(20, 37), (4, 20), (4, 11), (11, 5), (20, 11), (29, 5), (36, 11), (36, 20)], RED); p.ball(12, 13, 3, 3, tone(RED, .6), None); goz(p, 15, 20, 3); goz(p, 25, 20, 3); p.d.arc((16, 23, 24, 29), 10, 170, fill=INK, width=2)
def cam(p):
	p.box(17, 31, 6, 8, BROWN)
	for y, w in ((22, 16), (13, 13), (3, 9)): p.poly([(20, y), (20 + w, y + 11), (20 - w, y + 11)], "#2fa866"); p.line([(20, y + 2), (20 - w + 5, y + 9)], "#7de8a0", 2)
	goz(p, 17, 25, 2); goz(p, 24, 25, 2)
def fil(p): p.ball(24, 20, 14, 13, GREY); p.box(13, 28, 7, 10, GREY); p.box(27, 28, 7, 10, GREY); p.ball(12, 17, 9, 9, GREY); p.ball(18, 16, 5, 7, tone(GREY, -.2)); p.poly([(4, 18), (10, 21), (8, 32), (3, 36), (1, 33), (4, 29)], GREY); p.poly([(8, 24), (14, 24), (6, 29)], WHITE); goz(p, 9, 14, 2, 0, True)
def pil(p): p.box(15, 1, 10, 5, GREY, 1); p.box(9, 5, 22, 33, "#2c3a4c", 4); p.box(9, 5, 22, 13, GOLD, 4); p.flat(12, 21, 3, 13, "#56708c"); p.poly([(22, 19), (15, 28), (20, 28), (18, 36), (27, 25), (21, 25)], GOLD); p.line([(20, 8), (20, 15)], INK, 2); p.line([(17, 11), (23, 11)], INK, 2)
def zil(p):
	p.box(5, 28, 30, 8, BROWN, 2); p.d.pieslice((5, 9, 35, 47), 180, 360, fill=GOLD, outline=INK); p.d.arc((9, 13, 30, 40), 190, 260, fill=tone(GOLD, .6), width=3); p.box(17, 4, 7, 6, RED, 2); p.box(5, 28, 30, 8, BROWN, 2)
	for a in ((2, 9, 6, 13), (38, 9, 34, 13), (3, 18, 0, 17)): p.line([a[:2], a[2:]], WHITE, 2)
def zar(p):
	p.poly([(6, 13), (20, 5), (34, 13), (20, 21)], WHITE); p.poly([(6, 13), (20, 21), (20, 38), (6, 29)], "#e0d0c8"); p.poly([(34, 13), (20, 21), (20, 38), (34, 29)], "#c0a8b0")
	for x, y in ((14, 12), (20, 13), (26, 13)): p.ball(x, y, 2, 1, RED, None)
	goz(p, 10, 24, 2); goz(p, 16, 28, 2); p.ball(27, 27, 2, 3, INK, None)
def nar(p):
	p.poly([(15, 8), (13, 2), (18, 5), (20, 1), (23, 5), (28, 2), (26, 8)], RED); p.ball(20, 23, 15, 15, RED); p.poly([(20, 13), (30, 20), (29, 31), (19, 33), (14, 23)], "#ffd8a8")
	for x, y in ((20, 18), (25, 21), (19, 24), (25, 27), (20, 30)): p.ball(x, y, 2, 2, "#c01840")
	p.ball(10, 17, 2, 3, tone(RED, .5), None)
def kar(p):
	for i in range(6):
		a = math.radians(60 * i + 30); c, s = math.cos(a), math.sin(a)
		p.line([(20, 20), (20 + c * 17, 20 + s * 17)], INK, 5)
	for i in range(6):
		a = math.radians(60 * i + 30); c, s = math.cos(a), math.sin(a)
		p.line([(20, 20), (20 + c * 16, 20 + s * 16)], "#d8f6ff", 3)
		for k in (-.6, .6): p.line([(20 + c * 10, 20 + s * 10), (20 + c * 10 + math.cos(a + k) * 6, 20 + s * 10 + math.sin(a + k) * 6)], "#d8f6ff", 2)
	p.ball(20, 20, 6, 6, "#8fdcff"); p.flat(17, 19, 2, 2, INK); p.flat(22, 19, 2, 2, INK)
def ari(p):
	p.ball(13, 11, 8, 6, "#d8f6ff"); p.ball(24, 9, 8, 6, "#d8f6ff"); p.ball(20, 23, 15, 10, GOLD)
	for x in (14, 21): p.flat(x, 14, 4, 19, INK)
	p.poly([(34, 20), (40, 23), (34, 26)], INK); goz(p, 9, 21, 3, 0, True); p.line([(8, 13), (5, 7)], INK, 2)
def ayi(p): p.ball(9, 10, 6, 6, BROWN); p.ball(31, 10, 6, 6, BROWN); p.ball(20, 22, 16, 15, BROWN); p.ball(20, 28, 8, 7, tone(BROWN, .45)); p.ball(20, 25, 3, 2, INK); p.flat(16, 30, 9, 3, "#5a1430"); p.flat(17, 30, 2, 2, WHITE); p.flat(22, 30, 2, 2, WHITE); goz(p, 13, 18, 3, 1, True); goz(p, 27, 18, 3, 0, True)
def kaya(p): p.poly([(2, 30), (3, 15), (12, 4), (27, 3), (37, 13), (38, 29), (29, 38), (11, 38)], "#8a7480"); p.poly([(5, 16), (13, 6), (26, 5), (20, 15)], "#b8a0a8", None); p.line([(30, 10), (27, 18), (33, 24)], "#4a3850", 2); p.line([(8, 27), (13, 32)], "#4a3850", 2); yuz(p, 18, 21, 11, 4)
def maya(p): p.box(8, 20, 24, 18, BLUE, 2); p.flat(11, 26, 18, 8, WHITE); p.line([(13, 32), (13, 28), (17, 31), (20, 28), (20, 32)], RED, 1); p.ball(20, 14, 16, 11, "#ffe0b0"); p.ball(9, 18, 6, 5, "#ffe0b0"); p.ball(31, 18, 6, 5, "#ffe0b0"); p.flat(9, 15, 22, 5, "#ffe0b0"); goz(p, 15, 13, 3); goz(p, 25, 13, 3); p.ball(20, 18, 2, 2, "#8a3040")
def kafa(p): p.ball(20, 20, 15, 16, "#8fd86a"); p.flat(9, 5, 5, 9, INK); p.flat(26, 5, 5, 9, INK); p.flat(9, 5, 22, 4, INK); goz(p, 13, 19, 4, 1, True); goz(p, 27, 19, 4, 0, True); p.box(11, 27, 19, 6, "#5a1430", 2); [p.flat(12 + i * 4, 28, 3, 2, WHITE) for i in range(4)]; p.box(2, 20, 5, 4, GREY); p.box(34, 20, 5, 4, GREY)
def yilan(p):
	pts = [(4, 34), (12, 36), (18, 30), (12, 24), (16, 17), (25, 18), (29, 12)]
	p.line(pts, INK, 9); p.line(pts, GREEN, 6)
	for x, y in ((12, 35), (14, 25), (20, 18)): p.flat(x, y, 3, 2, "#2f8a4a")
	p.ball(30, 10, 8, 7, GREEN); goz(p, 27, 8, 2, 0, True); goz(p, 33, 8, 2, 0, True); p.line([(34, 16), (38, 20), (36, 23)], RED, 2)
def yalan(p): p.ball(13, 19, 11, 14, "#ffc89a"); p.box(12, 17, 26, 6, "#e8a06a", 3); goz(p, 11, 13, 3, 1); goz(p, 18, 13, 3, 1); p.d.arc((6, 22, 17, 30), 10, 170, fill=INK, width=2); p.line([(33, 17), (36, 12)], GREEN, 2); p.ball(37, 11, 2, 2, GREEN); p.poly([(4, 8), (13, 1), (22, 8)], RED)
def kazik(p):
	for x, h in ((3, 26), (14, 34), (25, 28)): p.poly([(x, 38), (x, 38 - h + 8), (x + 5, 38 - h), (x + 11, 38 - h + 8), (x + 11, 38)], BROWN); p.line([(x + 3, 38 - h + 9), (x + 3, 35)], tone(BROWN, .35), 2)
	p.box(1, 26, 38, 6, tone(BROWN, -.25)); goz(p, 17, 17, 2, 1, True); goz(p, 23, 17, 2, 0, True)
def kazak(p): p.poly([(12, 5), (28, 5), (38, 14), (35, 27), (29, 25), (29, 37), (11, 37), (11, 25), (5, 27), (2, 14)], RED); p.d.arc((14, 0, 26, 11), 0, 180, fill=INK, width=2); [p.poly([(12 + i * 6, 22), (15 + i * 6, 17), (18 + i * 6, 22)], WHITE, None) for i in range(3)]; p.flat(12, 26, 17, 2, GOLD); p.flat(12, 33, 17, 3, tone(RED, -.3))
def kayik(p): p.poly([(1, 21), (39, 21), (32, 35), (8, 35)], BROWN); p.flat(4, 21, 33, 3, tone(BROWN, .45)); p.line([(31, 6), (12, 34)], INK, 4); p.line([(31, 6), (12, 34)], GOLD, 2); p.ball(32, 6, 4, 5, GOLD); goz(p, 14, 28, 3); goz(p, 22, 28, 3); p.line([(0, 37), (8, 38), (16, 36), (24, 38), (32, 36), (39, 38)], BLUE, 2)
def kapan(p):
	p.ball(20, 28, 18, 9, tone(GREY, -.35)); p.ball(20, 27, 10, 4, "#5a1430")
	for i in range(6): p.poly([(4 + i * 6, 24), (7 + i * 6, 11 + abs(i - 2) * 2), (10 + i * 6, 24)], WHITE)
	for i in range(5): p.poly([(6 + i * 6, 31), (9 + i * 6, 23), (12 + i * 6, 31)], WHITE)
	p.box(3, 30, 35, 5, GREY, 2); goz(p, 14, 35, 2, 1); goz(p, 26, 35, 2)
def kazan(p):
	p.ball(20, 23, 17, 14, "#3a3450"); p.box(2, 9, 36, 7, "#56506e", 3); p.ball(20, 11, 14, 4, "#8ff05a"); p.flat(8, 20, 3, 8, "#6a6488"); goz(p, 15, 24, 3, 1); goz(p, 26, 24, 3)
	for x, y in ((12, 4), (21, 2), (28, 5)): p.ball(x, y, 2, 2, "#8ff05a")
	p.flat(8, 35, 4, 4, INK); p.flat(29, 35, 4, 4, INK)
def kaban(p): p.poly([(13, 3), (27, 3), (36, 12), (38, 30), (31, 31), (31, 38), (9, 38), (9, 31), (2, 30), (4, 12)], "#4a78b8"); p.poly([(13, 3), (20, 14), (27, 3)], WHITE); p.line([(20, 14), (20, 37)], INK, 1); [p.ball(23, y, 1, 1, GOLD) for y in (20, 26, 32)]; p.poly([(9, 3), (13, 3), (20, 14), (13, 14)], "#2f4f80"); p.poly([(31, 3), (27, 3), (20, 14), (27, 14)], "#2f4f80")
def sopa(p): p.line([(7, 34), (31, 8)], INK, 13); p.line([(7, 34), (31, 8)], BROWN, 9); p.line([(9, 29), (29, 8)], tone(BROWN, .4), 2); p.line([(4, 32), (11, 38)], RED, 4); goz(p, 25, 11, 3, 0, True); goz(p, 31, 15, 3, 0, True)
def soba(p):
	p.box(24, 1, 8, 12, "#4a4460"); p.box(6, 11, 28, 24, "#56506e", 3); p.box(3, 9, 34, 5, GREY, 1); p.box(11, 18, 18, 12, "#5a1430", 2); p.poly([(13, 29), (15, 22), (18, 26), (21, 19), (24, 26), (26, 23), (27, 29)], GOLD); p.poly([(17, 29), (20, 24), (23, 29)], RED, None)
	p.flat(8, 35, 4, 4, INK); p.flat(28, 35, 4, 4, INK)
def soda(p):
	p.box(15, 2, 10, 7, RED, 1); p.poly([(16, 8), (24, 8), (30, 18), (30, 38), (10, 38), (10, 18)], "#8fe8c0"); p.flat(10, 22, 21, 10, WHITE); p.line([(14, 27), (18, 24), (22, 29), (27, 25)], RED, 2); p.flat(13, 18, 2, 4, "#e8fff4")
	for x, y in ((4, 6), (34, 5), (6, 14), (35, 13)): p.ball(x, y, 2, 2, "#d8fff0")
CIZ = [tas, kas, kus, bas, yas, tus, dus, dis, dil, buz, muz, tuz, sel, sal, tel, jel, can, kalp, cam, fil, pil, zil, zar, nar, kar, ari, ayi, kaya, maya, kafa, yilan, yalan, kazik, kazak, kayik, kapan, kazan, kaban, sopa, soba, soda]


def esya():
	page = Image.new("RGBA", (80 * len(WORDS), 80))
	for i, boya in enumerate(CIZ):
		p = Pen(40, 40); boya(p); page.paste(p.im.resize((80, 80), 0), (i * 80, 0))
	page.save(os.path.join(ART, "duzelt_esya.png"))


# ---------------------------------------------------------------- sözlük

def el(p, x, y, c, kalem=True, yon=1):
	p.ball(x, y, 6, 6, c)
	if kalem:
		p.line([(x - yon * 5, y + 13), (x + yon * 6, y - 17)], INK, 7); p.line([(x - yon * 5, y + 13), (x + yon * 6, y - 17)], RED, 4); p.poly([(x + yon * 4, y - 17), (x + yon * 9, y - 16), (x + yon * 9, y - 24)], WHITE); p.ball(x, y, 5, 4, c)
	else:
		for i in range(3): p.box(x - 7 + i * 5, y - 9, 5, 8, c, 2)
		p.flat(x - 5, y - 3, 11, 4, c)


def kapak(p, x0, y0, x1, y1, c, egri):
	"""Açık kitap: kapak, sayfa kalınlığı, iki sayfa."""
	m = (x0 + x1) // 2
	p.poly([(x0, y0 + egri), (m, y0 + 6), (x1, y0 - egri), (x1, y1 - egri), (m, y1 + 4), (x0, y1 + egri)], c)
	p.line([(x0 + 2, y0 + 3 + egri), (x0 + 2, y1 - 2 + egri)], tone(c, .4), 2); p.line([(x1 - 2, y0 + 3 - egri), (x1 - 2, y1 - 2 - egri)], tone(c, -.35), 2)


def sayfalar(p, x0, y0, x1, y1, c, egri, dal=0):
	m = (x0 + x1) // 2
	for k, t in ((3, -.3), (1, -.12), (0, 0)):
		p.poly([(x0 - k, y0 + egri + k), (x0 + (m - x0) // 2, y0 - 5 + k), (m, y0 + 4 + k), (m, y1 + k), (x0 + (m - x0) // 2, y1 - 7 + k), (x0 - k, y1 + egri + k)], tone(c, t))
		p.poly([(x1 + k, y0 - egri + k), (x1 - (x1 - m) // 2, y0 - 5 + k), (m, y0 + 4 + k), (m, y1 + k), (x1 - (x1 - m) // 2, y1 - 7 + k), (x1 + k, y1 - egri + k)], tone(c, t - .06))
	p.line([(m, y0 + 4), (m, y1)], tone(c, -.45), 2)


def yazi(p, x, y, w, n, c, rng):
	for i in range(n):
		at = x
		while at < x + w:
			k = rng.randrange(3, 8); p.flat(at, y + i * 5, min(k, x + w - at), 1, c); at += k + 2


def agiz(p, x, y, w, h, ac, c="#5a1430", disler=5):
	p.box(x - w // 2, y, w, max(4, int(h * ac)), c, 3)
	t = w / disler
	for i in range(disler): p.poly([(x - w // 2 + 1 + i * t, y + 1), (x - w // 2 + 1 + (i + 1) * t, y + 1), (x - w // 2 + 1 + (i + .5) * t, y + 3 + min(5, int(h * ac) // 3))], WHITE, None)
	if ac > .5: p.ball(x + 2, y + int(h * ac) - 3, w // 4, 3, "#ff7496")


def hoca(kare):
	p = Pen(100, 100); rng = random.Random(3); up = [0, 1, 0, -1, 3][kare]
	el(p, 9, 60 + up * 2, "#ffd8a8", False); p.line([(12, 64), (22, 62)], INK, 6); p.line([(12, 64), (22, 62)], "#3a62b8", 4)
	kapak(p, 17, 22 + up, 83, 80 + up, "#3a62b8", 1); sayfalar(p, 21, 22 + up, 79, 75 + up, "#fbeccb", 1)
	yazi(p, 26, 28 + up, 18, 2, "#c8a888", rng); yazi(p, 56, 28 + up, 18, 2, "#c8a888", rng)
	# Elma ve kep.
	p.ball(50, 14 + up, 7, 7, RED); p.line([(50, 8 + up), (52, 3 + up)], BROWN, 2); p.poly([(53, 6 + up), (59, 2 + up), (59, 7 + up)], GREEN); p.ball(47, 12 + up, 2, 2, tone(RED, .6), None)
	for x in (36, 64):
		p.ball(x, 45 + up, 10, 10, INK); p.ball(x, 45 + up, 9, 9, "#dff4ff")
		if kare == 4: p.line([(x - 4, 41 + up), (x + 4, 49 + up)], INK, 2); p.line([(x + 4, 41 + up), (x - 4, 49 + up)], INK, 2)
		else: p.ball(x + (1 if x < 50 else -1), 46 + up, 4, 5, INK); p.flat(x - 1, 43 + up, 2, 2, WHITE)
		p.d.arc((x - 9, 36 + up, x + 9, 54 + up), 200, 260, fill="#ffffff", width=2)
	p.line([(46, 44 + up), (54, 44 + up)], INK, 2)
	p.d.arc((27, 27 + up, 44, 40 + up), 200, 330, fill="#6a4030", width=2); p.d.arc((56, 27 + up, 73, 40 + up), 210, 340, fill="#6a4030", width=2)
	if kare in (2, 3): agiz(p, 50, 59 + up, 24 if kare == 3 else 16, 14, 1 if kare == 3 else .7)
	else: p.d.arc((40, 54 + up, 60, 67 + up), 15, 165, fill=INK, width=2)
	p.poly([(50, 80 + up), (39, 74 + up), (39, 87 + up)], RED); p.poly([(50, 80 + up), (61, 74 + up), (61, 87 + up)], RED); p.ball(50, 80 + up, 3, 3, tone(RED, .3))
	el(p, 90, (52 if kare != 3 else 36) + up, "#ffd8a8")
	return p.im


def koca(kare):
	p = Pen(100, 100); rng = random.Random(5); up = [0, 1, 1, -2, 3][kare]
	for i, (x, y) in enumerate(((22, 14), (31, 9), (69, 9), (78, 14))):
		s = -1 if x < 50 else 1; p.line([(x, 28 + up), (x + s * 6, y - 4 + up)], INK, 6); p.line([(x, 28 + up), (x + s * 6, y - 4 + up)], (RED, BLUE, GOLD, RED)[i], 4); p.ball(x + s * 6, y - 5 + up, 2, 2, INK)
	el(p, 7, (66 if kare != 3 else 48) + up, "#e8a878")
	kapak(p, 10, 20 + up, 90, 84 + up, "#8a3a2c", 2)
	for x, y in ((13, 24), (87, 20), (13, 82), (86, 78)): p.ball(x, y + up, 3, 3, GOLD)
	sayfalar(p, 15, 21 + up, 85, 78 + up, "#f0d8a8", 2)
	yazi(p, 21, 27 + up, 24, 2, "#b89068", rng); yazi(p, 56, 27 + up, 22, 2, "#b89068", rng); yazi(p, 21, 66 + up, 12, 2, "#b89068", rng); yazi(p, 69, 66 + up, 11, 2, "#b89068", rng)
	p.d.arc((58, 60 + up, 82, 82 + up), 0, 330, fill="#c08a50", width=2)
	for x, s in ((33, 1), (67, -1)):
		p.ball(x, 45 + up, 9, 9, WHITE)
		if kare == 4: p.line([(x - 5, 41 + up), (x + 5, 50 + up)], INK, 2); p.line([(x + 5, 41 + up), (x - 5, 50 + up)], INK, 2)
		else: p.ball(x + s * 2, 46 + up, 3, 4, RED); p.ball(x + s * 2, 46 + up, 1, 2, INK)
		# Kırmızı dalgalı alt çizgi: kaşı.
		pts = [(x - s * 13 + s * i * 4, 32 + up + i + (i % 2) * 4) for i in range(7)]; p.line(pts, INK, 6); p.line(pts, RED, 3)
	agiz(p, 50, 57 + up, 38, 20, {2: .75, 3: 1.0, 4: .5}.get(kare, .45), "#4a1020", 7)
	p.poly([(46, 84 + up), (54, 84 + up), (57, 97), (50, 100), (43, 97)], "#3a62b8"); p.poly([(44, 81 + up), (56, 81 + up), (53, 87 + up), (47, 87 + up)], "#5a86e0")
	el(p, 93, (58 if kare != 3 else 40) + up, "#e8a878")
	return p.im


def bos(kare):
	p = Pen(100, 100); rng = random.Random(20 + kare); up = [0, 2, -1, -2, 4][kare]; j = lambda v=2: rng.randrange(-v, v + 1)
	for i in range(7):
		x, y = 50 + int(math.cos(i * .9 + kare) * 44), 46 + int(math.sin(i * .9 + kare) * 40); p.poly([(x, y), (x + 9, y + 3 + j()), (x + 7, y + 11), (x - 2, y + 8 + j())], "#e8e0f0"); p.flat(x + 2, y + 4, 4, 1, "#8a7898")
	kapak(p, 12, 22 + up, 88, 82 + up, "#4a2458", 4 + j(1))
	for k, c in ((3, "#6fffe8"), (-3, "#ff4f8f")): p.d.line([(14 + k, 20 + up), (14 + k, 84 + up)], fill=c, width=2); p.d.line([(86 + k, 16 + up), (86 + k, 80 + up)], fill=c, width=2)
	sayfalar(p, 17, 23 + up, 83, 76 + up, "#f4eefc", 4)
	p.poly([(17, 27 + up), (29, 20 + up), (25, 33 + up), (32, 38 + up), (19, 41 + up)], "#4a2458"); p.poly([(83, 58 + up), (72, 62 + up), (76, 69 + up), (68, 77 + up), (83, 73 + up)], "#4a2458")
	# Gözleri boş: biri kocaman delik, biri karalama.
	p.ball(35, 45 + up, 12, 13, INK); p.ball(37 + j(1), 47 + up, 3, 3, "#ff4f6a"); p.ball(67, 41 + up, 8, 9, WHITE)
	pts = [(67 + math.cos(a * .8) * a * .42, 41 + up + math.sin(a * .8) * a * .42) for a in range(20)]; p.line(pts, INK, 2)
	if kare == 4: p.line([(28, 38 + up), (43, 53 + up)], "#ff4f6a", 2); p.line([(43, 38 + up), (28, 53 + up)], "#ff4f6a", 2)
	h = (20, 24, 27, 33, 14)[kare]; p.box(30, 60 + up, 42, h, "#1a0a20", 6)
	for i in range(6): p.poly([(31 + i * 7, 61 + up), (37 + i * 7, 61 + up), (33 + i * 7 + j(1), 67 + up + (i % 2) * 4)], WHITE, None); p.poly([(33 + i * 6, 59 + up + h), (39 + i * 6, 59 + up + h), (36 + i * 6, 54 + up + h - (i % 2) * 3)], WHITE, None)
	p.poly([(47, 66 + up), (57, 66 + up), (61, 58 + up + h), (52, 64 + up + h), (45, 58 + up + h)], RED)
	for x, y in ((24, 57), (58, 28), (76, 53)): p.line([(x, y + up), (x + 6, y + 2 + up)], "#ff4f6a", 2); p.line([(x + 1, y - 2 + up), (x + 1, y + 3 + up)], "#ff4f6a", 1); p.line([(x + 4, y - 1 + up), (x + 4, y + 4 + up)], "#ff4f6a", 1)
	el(p, 8 + j(1), 54 + up + j(), "#d8b8e8", False); el(p, 92 + j(1), (50 if kare != 3 else 34) + up, "#d8b8e8", True)
	return p.im


def boss():
	page = Image.new("RGBA", (200 * 15, 200))
	for f, boya in enumerate((hoca, koca, bos)):
		for k in range(5): page.paste(boya(k).resize((200, 200), 0), ((f * 5 + k) * 200, 0))
	page.save(os.path.join(ART, "duzelt_boss.png"))


if __name__ == "__main__":
	args = sys.argv[1:]; names = [a for a in args if not a.endswith(".png")] or ["esya", "boss"]
	if "esya" in names: esya()
	if "boss" in names: boss()
	for path in args:
		if path.endswith(".png"):
			a, b = (Image.open(os.path.join(ART, "duzelt_%s.png" % n)) for n in ("esya", "boss"))
			out = Image.new("RGBA", (1600, 240 + 600), "#6a5a80")
			for i in range(len(WORDS)): out.alpha_composite(a.crop((i * 80, 0, i * 80 + 80, 80)), (i % 20 * 80, i // 20 * 80))
			for i in range(15): out.alpha_composite(b.crop((i * 200, 0, i * 200 + 200, 200)), (i % 5 * 200 + 200, 240 + i // 5 * 200))
			out.save(path)
