# World 3, 4. kat (Program Dosyaları) seslerini üretir:  python -X utf8 tools/build_sfx_kat4.py [klasör]
# numpy ister (öteki ses araçları istemez). Klasör verilmezse assets/audio/sfx'e yazar. dB ayarları W3Audio.DB'dedir.
import os
import sys
import wave

import numpy as np

RATE = 22050                                   # projedeki build_sfx.py ile aynı
nota = lambda n: 440 * 2 ** ((n - 69) / 12)    # MIDI numarası → Hz

def lfilter(b, a, x):                          # y[n] = b0 x[n] - a1 y[n-1] - a2 y[n-2]  (scipy.signal.lfilter ile aynı)
    b0, a1, a2 = b[0], a[1], a[2] if len(a) > 2 else 0.0; y1 = y2 = 0.0; out = np.empty(len(x))
    for i, v in enumerate(x.tolist()): out[i] = y = b0 * v - a1 * y1 - a2 * y2; y1, y2 = y, y1
    return out
def zaman(sec): return np.arange(int(sec * RATE)) / RATE
def egri(p, t): return np.full_like(t, p) if np.isscalar(p) else np.interp(t, *zip(*p))
def kis(p, sec, t):                            # 16 basamaklı ses yüksekliği (eski konsol)
    return np.round(egri(p or [(0, 1), (sec, 0)], t) * 15) / 15
def faz(f, t, tik=True):                       # perde 60 Hz'lik adımlarla kayar: 8-bit tırtığı
    t2 = np.floor(t * 60) / 60 if tik and len(t) > .05 * RATE else t
    return np.cumsum(egri(f, t2)) / RATE % 1

def kare(f, sec, en=.5, z=None):               # kare dalga; en = 0.125 / 0.25 / 0.5
    t = zaman(sec); return np.where(faz(f, t) < egri(en, t), 1.0, -1.0) * kis(z, sec, t)
def ucgen(f, sec, z=None):                     # 15 basamaklı üçgen (bas ve tok vuruş)
    t = zaman(sec); return np.round((4 * abs(faz(f, t, False) - .5) - 1) * 7.5) / 7.5 * kis(z, sec, t)
def gurultu(f, sec, z=None, kisa=False, tohum=7):   # örnekle-tut gürültüsü; kisa=True metalik
    t = zaman(sec); dizi = np.random.default_rng(tohum).choice([-1.0, 1.0], 93 if kisa else 32767)
    return dizi[np.floor(np.cumsum(egri(f, t)) / RATE).astype(int) % len(dizi)] * kis(z, sec, t)
def merdiven(notalar, adim, en=.25, son=None):  # hızlı nota dizisi, sonuncusu uzar
    return karis(*[(kare(nota(n), son if son and i == len(notalar) - 1 else adim, en), i * adim, 1) for i, n in enumerate(notalar)])
def karis(*p):                                 # (ses, başlangıç sn, kazanç)
    out = np.zeros(max(int(a * RATE) + len(b) for b, a, _ in p))
    for b, a, g in p: out[int(a * RATE):int(a * RATE) + len(b)] += b * g
    return out
def yumusat(x, k): return lfilter([k], [1, k - 1], x)          # tek kutuplu alçak geçiren
def cinla(x, f, w):                                            # tek rezonans (metal, ağız)
    r = np.exp(-np.pi * w / RATE); return lfilter([1 - r], [1, -2 * r * np.cos(2 * np.pi * f / RATE), r * r], x)
def ez(x, tut=3, bit=4):                                       # kaba örnekleme
    q = 2 ** (bit - 1); u = max(1e-6, abs(x).max()); return np.round(np.repeat(x[::tut], tut)[:len(x)] / u * q) / q

# ---- Güncelleme Bandı
def para_bant():      # iki küçük ciğer: fiş yazıcısı
    return yumusat(karis((ucgen(nota(72), .03, [(0, 1), (.03, .7)]), 0, 1), (ucgen(nota(84), .08), .026, .9), (gurultu(7000, .012, kisa=True), .02, .25)), .40)
def para_cakisma():   # bozuk para, dibi çatlak
    return yumusat(karis((ucgen(nota(69), .03, [(0, 1), (.03, .6)]), 0, 1), (kare(nota(76), .07, .125), .024, .45), (gurultu(3000, .02), 0, .3)), .42)
def paket_dogdu():    # tıslayan kapak, sonra küt
    return yumusat(karis((gurultu([(0, 8000), (.07, 2400)], .08, [(0, .2), (.02, .8), (.08, 0)]), 0, .6), (ucgen([(0, 210), (.05, 90)], .07), .07, 1.0)), .45)
def zincir():         # her 5'te: mandal + yükselen beşli
    return karis((gurultu([(0, 9000), (.02, 4000)], .024, kisa=True), 0, .6), (merdiven([64, 71, 76], .035, .25, .11), .015, .7), (ucgen(nota(52), .10), .015, .6))
def zincir_kop():     # çat, halkalar yere
    return karis((gurultu([(0, 11000), (.03, 1500)], .035), 0, 1.0), (kare([(0, 330), (.10, 110)], .12, .5), .01, .6), (gurultu(6500, .014, kisa=True), .11, .5), (gurultu(5200, .014, kisa=True), .17, .4), (gurultu(4200, .014, kisa=True), .215, .3))
def ertele():         # 'boink' + saat tıkırtısı
    return karis((ucgen([(0, 180), (.05, 520), (.12, 300), (.18, 380)], .19), 0, .9), (gurultu(5000, .008, kisa=True), .20, .5), (gurultu(3800, .008, kisa=True), .27, .5))
def buyuk_surum():    # hava çek, dört nota, küt
    return karis((gurultu([(0, 900), (.20, 9000)], .20, [(0, 0), (.19, .8), (.2, 0)]), 0, .5), (merdiven([57, 64, 69, 76], .07, .25, .30), .20, .75), (ucgen([(0, 220), (.06, 55), (.35, 40)], .42), .20, 1.2), (gurultu([(0, 6000), (.2, 700)], .22), .41, .4))
def beta_ters():      # bant geri sarar: kasnak ciyaklaması
    return yumusat(karis((kare([(0, 700), (.12, 240), (.20, 260), (.34, 620)], .36, [(0, .125), (.36, .5)]), 0, .6), (gurultu([(0, 5000), (.18, 1200), (.34, 4200)], .35, [(0, .5), (.18, 1), (.35, 0)]), 0, .4)), .5)

# ---- Çakışma Arenası
def tokat():          # program programa: kuru, karton
    return yumusat(karis((gurultu([(0, 6500), (.04, 1200)], .05), 0, .9), (ucgen([(0, 260), (.04, 90)], .06), 0, 1.0)), .5)
def nakavt():         # küt + iki çan vuruşu
    can = lambda: cinla(kare(nota(81), .16, .125) + gurultu(9000, .16, kisa=True, z=[(0, 1), (.02, 0)]), 2400, 260)
    return karis((ucgen([(0, 170), (.10, 42)], .20), 0, 1.3), (gurultu([(0, 3000), (.12, 500)], .13), 0, .7), (can(), .12, 1.6), (can(), .24, 1.2))
def duduk():          # hakem düdüğü: iki perde hızla titrer (gerçek düdük kaydı değil)
    t = zaman(.30); f = np.where(np.floor(t * 44) % 2 == 0, 1960.0, 2200.0)
    ses = np.where(np.cumsum(f) / RATE % 1 < .5, 1.0, -1.0) * kis([(0, 0), (.02, 1), (.24, .9), (.30, 0)], .30, t)
    return yumusat(karis((ses, 0, .6), (gurultu(8000, .30, [(0, 0), (.02, .6), (.30, 0)]), 0, .35)), .55)
def kafes():          # elektrik: 100 Hz uğultu + çatırtı
    v = kare(100, .26, [(0, .125), (.13, .4), (.26, .125)], [(0, 1), (.2, .7), (.26, 0)])
    c = sum((karis((gurultu(10000, .012, kisa=True, tohum=i), at, 1), (np.zeros(int(.26 * RATE)), 0, 0)) for i, at in enumerate((.01, .05, .075, .13, .19, .215))), np.zeros(int(.26 * RATE)))
    return karis((v, 0, .6), (c, 0, .7))
def dovus_ol():       # program kapanır: pencere sesi baş aşağı, sonra puf
    return karis((merdiven([76, 69, 64, 57], .03, .5, .07), 0, .7), (gurultu([(0, 3800), (.16, 600)], .18), .10, .5), (ucgen([(0, 200), (.12, 60)], .14), .10, .8))

# ---- Parkur
def ray_bin():        # ayak raya oturur: tık + metal çınlama
    return karis((gurultu(9500, .012, kisa=True), 0, .7), (cinla(gurultu(7000, .14, kisa=True), 1500, 120), .006, 2.4), (ucgen([(0, 300), (.04, 150)], .05), 0, .7))
def ray_kay():        # DÖNGÜ: tam 0,40 sn = 8820 örnek, 150 Hz = 60 tam dalga
    n = int(.4 * RATE); u = np.arange(n) / RATE
    ug = np.round((4 * abs(150 * u % 1 - .5) - 1) * 7.5) / 7.5 * (.8 + .2 * np.cos(2 * np.pi * 10 * u))
    ham = gurultu(5200, .46, [(0, 1), (.46, 1)], kisa=True); k = len(ham) - n; a = np.linspace(0, np.pi / 2, k)
    su = ham[:n].copy(); su[:k] = su[:k] * np.sin(a) + ham[n:n + k] * np.cos(a)
    x = karis((ug, 0, .7), (su, 0, .35)); return yumusat(np.tile(x, 2), .35)[n:]
def ray_yuz():        # %100!: doldu, fırladı
    return karis((merdiven([69, 76, 81], .03, .25, .06), 0, .7), (kare([(0, 330), (.14, 1320)], .16, .25, [(0, 1), (.1, .7), (.16, 0)]), .09, .6), (gurultu([(0, 2000), (.12, 9000)], .14, [(0, .3), (.05, 1), (.14, 0)]), .09, .5))
def dll_al():         # disket sürücüsü: kıt-kıt, bip
    return karis((gurultu(4200, .018), 0, .7), (gurultu(5600, .018), .04, .7), (kare(nota(74), .035, .25), .075, .6), (kare(nota(81), .08, .25), .11, .6))
def dll_takas():      # iki kart yer değiştirir: yukarı-aşağı fiske
    return yumusat(karis((gurultu([(0, 3000), (.05, 8000)], .05), 0, .7), (gurultu([(0, 8000), (.05, 3000)], .05), .055, .7), (ucgen([(0, 420), (.05, 630)], .05), 0, .6), (ucgen([(0, 630), (.05, 420)], .05), .055, .6)), .5)
def roket():          # ucuz havai fişek: fıs + düz itki
    return karis((gurultu([(0, 1500), (.05, 9500), (.28, 5000)], .30, [(0, .3), (.04, 1), (.22, .7), (.30, 0)]), 0, .8), (kare([(0, 180), (.06, 420), (.28, 390)], .29, .5, [(0, .6), (.22, .5), (.29, 0)]), 0, .4), (ucgen([(0, 130), (.08, 50)], .10), 0, 1.0))
def dll_zipla():      # yaylı topuk: aşağı gıcırtı, yukarı 'yoink'
    return karis((kare([(0, 520), (.04, 210)], .045, .5), 0, .5), (kare([(0, 210), (.05, 480), (.17, 1240)], .18, .25, [(0, 1), (.12, .7), (.18, 0)]), .04, .7), (ucgen([(0, 160), (.14, 520)], .15), .04, .7))
def don():            # Ctrl+Alt+Del: her şey takılır, cam gibi donar
    takil = np.tile(kare(nota(66), .022, .5, [(0, 1), (.022, .6)]), 5)
    return karis((ez(takil, 4, 3), 0, .5), (cinla(gurultu(11000, .30, kisa=True), 3300, 90), .11, 2.6), (cinla(gurultu(11000, .30, kisa=True, tohum=3), 4400, 90), .13, 1.8), (ucgen([(0, 120), (.1, 60)], .16), .10, .9))
def don_biter():      # çözülme: çat, damla
    return yumusat(karis((gurultu([(0, 9000), (.03, 2500)], .035, kisa=True), 0, .8), (ucgen([(0, 700), (.03, 1100)], .035), .05, .6), (ucgen([(0, 560), (.03, 900)], .035), .11, .5)), .55)
def odak():           # Alt+Tab: 'tup' ve ön plana gelen pencere
    return karis((ucgen([(0, 340), (.02, 190)], .03), 0, .9), (kare(nota(71), .03, .125), .03, .45), (kare(nota(78), .06, .125), .06, .45))
def cakis_uyari():    # darbe geliyor: iki kısa kalın bip, sonuncusu yakın
    return karis((kare(nota(50), .05, .5, [(0, 1), (.05, .6)]), 0, .7), (kare(nota(50), .05, .5, [(0, 1), (.05, .6)]), .10, .8), (kare(nota(45), .09, .5), .17, .9), (gurultu(2600, .05), .17, .4))
def kaydir():         # atılırken zıplama: kayan tekerlek + hop
    return karis((gurultu([(0, 9000), (.09, 3000)], .10, [(0, 1), (.06, .6), (.1, 0)], kisa=True), 0, .45), (kare([(0, 300), (.03, 420), (.13, 980)], .14, .25, [(0, .8), (.08, .8), (.14, 0)]), .02, .65), (ucgen([(0, 200), (.05, 95)], .06), 0, .8))
def gorev():          # GÖREV YÖNETİCİSİ: atılma yenilendi, 'ding-tık'
    return karis((kare(nota(83), .04, .125), 0, .5), (kare(nota(88), .12, .125, [(0, 1), (.04, .6), (.12, 0)]), .035, .5), (gurultu(8000, .01, kisa=True), .035, .5))

KLASOR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio", "sfx")
SESLER = [para_bant, para_cakisma, paket_dogdu, zincir, zincir_kop, ertele, buyuk_surum, beta_ters,
          tokat, nakavt, duduk, kafes, dovus_ol,
          ray_bin, ray_kay, ray_yuz, dll_al, dll_takas, roket, dll_zipla, don, don_biter, odak, cakis_uyari, kaydir, gorev]

def yaz(f, klasor):
    x = f(); x = x - x.mean()
    if f.__name__ != "ray_kay": x[-32:] *= np.linspace(1, 0, 32)    # döngü dışında uç tıkırtısı kalmasın
    pencere = int(.05 * RATE); g = max(np.sqrt(np.mean(x[i:i + pencere] ** 2)) for i in range(0, max(1, len(x) - pencere // 2), pencere // 2))
    x *= min(.20 / g, .89 / abs(x).max())                           # en yüksek 50 ms ~ 0,20 RMS, tepe en çok 0,89
    with wave.open(os.path.join(klasor, f"w3_{f.__name__}.wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE); w.writeframes(np.int16(x * 32767).astype("<i2").tobytes())
    return len(x) / RATE, abs(x).max(), x

if __name__ == "__main__":
    for f in SESLER: print("w3_%-14s %.3f sn  tepe %.2f" % (f.__name__, *yaz(f, sys.argv[1] if len(sys.argv) > 1 else KLASOR)[:2]))
