# Codex görevi: 11. kat, HECE HACZİ

Sen World 3'ün 11. katını yazıyorsun. Aynı anda Claude 10. katı (AKORDİYON ASFALT, id `asfalt`) yazıyor, klasör ortak. Kat bitince oyuna Claude bağlar. 9. kat BEYAN ESASTIR'ın bağlandı, kullanıcıya gitti.

## Önce oku
1. `AGENTS.md` (kurallar), `docs/lore.md`, `docs/world3_secim.md`.
2. `scripts/w3/kat/w3_kat.gd`: tabanın başındaki açıklama bütün sabitleri ve işlevleri anlatır. Bu senin sözleşmen. Girdi `scripts/w3/kat/w3_pad.gd` içindedir.
3. Örnek kat: kendi yazdığın `w3_kat_beyan.gd` ve Claude'un `w3_kat_etiket.gd` ile `w3_etiket_rulo.gd` dosyaları. Basılı tutma hissi etikette.
4. `docs/notlar/world3.md` içinde BEYAN, ETİKET, BÜFE TARİFLERİ, GEÇİŞ FİŞİ, COŞKU bölümleri.

## Yazabileceğin dosyalar
- `scripts/w3/kat/w3_kat_hece.gd` (kural ve oynanış, `extends W3Kat`)
- `scripts/w3/kat/w3_hece_cizim.gd` (görünüş), `scripts/w3/kat/w3_hece_agiz.gd` (hece ve tarif sistemi)
- `tools/build_hece.py` ve ürettiği `assets/sprites/w3/hece_*.png`
- `scripts/w3/w3_art.gd`: yalnız `FRAMES` içine kendi `hece_*` sayfalarının tek satırı.
- `docs/gorevler/hece_haczi_rapor.md` (bitince rapor)

**Başka hiçbir dosyaya dokunma.** Özellikle `w3_progress.gd`, `w3_game.gd`, `w3_lines.gd`, `w3_dene_ui.gd`, `w3_kaos.gd`, `AGENTS.md`, `w3_kat_asfalt.gd` ve `tools/` içindeki var olan dosyalar. Bir şey eksikse rapora yaz. Commit, push, stash, checkout yapma.

## Oyun
Bozuk bir yapay zekâ spikeri canlı yayında kelime kusuyor. Sen onun ağzını tutuyorsun. Ekranda slop yaratıklar geziyor, kelimelerle avlıyorsun.

**Kuralı bozan fikir:** basılı tuttuğun hece ekranda UZAR ve kelime söylediği şeyin ta kendisidir.
- `KOOOOL` ağızdan çıkan bir koldur, tuttukça uzar, bırakınca kapar.
- `BURUUUN` köprü ya da rampa olur, yaratıklar üstünde yürür, kayar.
- `DİİİİL` yere serilir, üstündekini yapıştırır, bırakınca toplar.
- `HAAAAP` ağzı açar, bırakınca ısırır.
Bir heceyi uzatmak sıradakinin nefesinden yer. Uzun tutmak bu yüzden hep doğru değildir.

- İlk 30 saniye: tek kelime, KOL. Bas, kol uzasın, yaratığa değince bırak, GAP. Yazı okumadan anlaşılmalı.
- 5. dakika: burnu köprü yapar, üstünden kayanları dille toplar, ağzı kapatırsın.
- El: fare nişan alır, sol tık basılı tutulur. Rakam ya da tekerlek sıradaki heceyi seçer. Boşluk ve sağ tık sana kalmış.

### Kesin istekler
- **Ses kapalıyken de tam oynanmalı.** Zamanlama gözle okunur: ağız animasyonu, akan hece şeridi, nefes çubuğu. Müziğe eşleme yok, yeni müzik ve ses yok. Vuruşa denk gelmek ödül olsun ama kaçırmak ceza olmasın.
- Bu kat 3. Boss'a hazırlıktır (OTOMATİK DÜZELTME: uçan kelimenin harfini değiştir, eşya değişsin). O yüzden **kelime = eşya** fikri ilk dakikada otursun. Boss'tan söz etme, ipucu verme.
- Son iki kat fareyle tutup bırakmaydı (etiket çek, uzuv sürükle). Bu kat onlara benzemesin: el hareketi NİŞAN + BASILI TUT + TAM ANINDA BIRAK.
- Chill ve kolay, ama her birkaç saniyede ekranda yeni bir şey olsun. Yaratık hiç bitmesin, bekleme ekranı yok.
- Sistem birbirine bağlı olsun (kullanıcı "random" ekleri ve yalnız sayı büyüten geliştirmeyi reddetti). Öneri: 4 kelime > yarım kalan heceye başka hece eklenince BİRLEŞİK KELİME (6), aynısı KEKEME (4) > kullandıkça Sv.3 + geliştirme EVRİM (4) > iki Sv.2 KAYNAŞIR (6) > iki kaynaşmış SON SÖZ (3). Birleşik kelime fiziksel olarak da iki şeyin karışımı görünmeli (kol + ağız = ısıran el). Türün gerçek oyunlarına bak (Rhythm Heaven, Trombone Champ, Patapon) ve daha iyi bir biçim bulursan onu yap. Hangi oyundan ne aldığını linkiyle rapora yaz.
- COŞKU (`WILD`, `wild_start/step/beat/end`): altyazılar ekrandan kopar, spikerin dili bütün sahneyi kaplar, sen de üstünde yürüyen kelimeleri uzatırsın. Coşkuda kaybetmek yok.
- Kansız, oyuncak gibi, lastik gibi. Uzayan şey esner, titrer, bırakınca şaklar. Ekrandaki en güzel şey uzuvların kendisi olsun, düz çizgi olmasın.

### Beyan'dan alınan dersler
- Kazancı düşük tut: Beyan'da onay kazancı 4 saniyede bir geliştirme aldırıyordu, Claude 0,07 ile çarptı. Kazancın tek bir `const PAY := 1.0` çarpanından geçsin, ince ayarı bağlarken Claude yapar.
- Süren olayın alanı `var _event: Dictionary` olsun (ortak denetim bu adı okur).
- `demo("sonN")` tek hareketle sonucu göstermeli; her tarif için bir demo olsun.
- Bir şey yazdığı gibi görünmeli: ilk karede tek eylem ve el işareti Beyan'da çok iyiydi, aynısını yap.

## Sabitler (hepsi zorunlu)
`NAME` "HECE HACZİ", `ICON`, `HOW` (4 satır), `COUNT`, `JOBS` (tam 7), `WILD`, `PEEK`, `BOARD` (8 civarı sayı + 6 `kind: "u"` ucube, her ucubede `bad` ve `need`), `DEX`, `RULES` (yedi kuralın yedisi: yuvarla, buyume, tekrar, bulasma, kavga, miknatis, yercekimsiz), `COMBOS` (5-7), `BAKI` (istif, hinc, uyku, kibir, obur; `need` bir geliştirmenin id'si), `EVENTS` (8), `RECIPES`, `DEMOS` (F2'den kurulan hazır haller, `demo(id)` ile).

- Yazılan her geliştirme, kural, kombo ve form kodda gerçekten işlemeli (`lv`, `up`, `rule`, `combo`, `baki`).
- Fiş işi: `text` ince yazıyla (sloppy.ttf, 8 punto) 118 pikselden dar, `job("id")` ile sayılır. İşler katın kendi olaylarından olsun.
- Para yalnız `pay()` ile verilir. Darbe `ouch()`, başarı `score()` ve `feat()`, buluntu `note()`.
- `bot(delta)` orta karar bir oyuncu gibi `pad`'i doldurur. Nişan alır, tutar, bırakır, hece seçer.
- `quiet` iken gösteri yok ama kurallar tam çalışır.
- Rastgele olay `fresh()` ile seçilir, aralarını `rush()` çarpar. Olaylar `_start_event(satır)` ile başlar.
- Kayda yazılacak bir şey varsa (kelime takımı) `agiz_state()` ve `agiz_load(veri)` işlevlerini yaz, bozuk veride baştan kursun. Kayda Claude bağlar.
- Renk ve kutular `RetroUI`'dan, üst 22 piksel ortak şerit, sağ üst köşe bildirim yeri.
- Sesler yalnız `W3Audio.DB` içindekilerden. Yeni ses ve müzik yok.
- Yazılar Türkçe, kısa, ucube. Akraba, kasa içi, bulut yazma. Var olan bir oyunun adını ya da karakterini kullanma.
- `_draw` içinde `load()` yapma, alanı 0 olan çokgen çizme, silinmiş nesneyi tipli lambdaya verme.

## Denetim
Kat oyuna bağlı değilken de çalışır: test aracı bilmediği katı son odanın yerine koyar. `APPDATA` mutlaka adı `sloppy_sim_hece` olan bir klasör olsun, yoksa oyuncunun kaydı bozulur. Aynı anda en çok 4 Godot çalıştır (Claude da çalıştırıyor).

`godot` = `C:/Users/HP/Desktop/Godot_v4.8-stable_win64.exe`

```
export APPDATA="$TEMP/sloppy_sim_hece"
godot --headless --path . --import                                                   (yeni resimden sonra)
godot --headless --path . res://tools/w3_kat_test.tscn -- hece sim 480 1            (robot 8 dakika oynar)
godot --headless --path . res://tools/w3_kat_test.tscn -- hece hepsi                (her kural, form, geliştirme)
godot --headless --path . res://tools/w3_kat_test.tscn -- hece hiz
godot --path . res://tools/w3_kat_test.tscn -- hece resim <klasör> 5 20 60 120 cosku +8 +10
```

Bitti demek için:
1. `hepsi` hiç SCRIPT ERROR vermiyor, her satırın kazancı 0'dan büyük.
2. `sim` 480 saniyede 5 işi 3-4 dakikada bitiriyor, 7 işin 7'si de ulaşılabilir.
3. `hiz` ortası 2 ms altında.
4. Ekran görüntülerine kendin baktın: ilk karede ne yapılacağı belli, yazılar taşmıyor, her karede yeni bir şey var.
5. Rapor yazıldı: ne yaptın, hangi oyundan ne aldın, bağlarken Claude'un bilmesi gerekenler, Buldok için `kapi_hece`, `hece`, `kat_hece` sözleri (`w3_lines.gd` tarzında), eksik kalanlar.
