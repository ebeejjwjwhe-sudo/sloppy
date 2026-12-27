# Codex görevi: 10. kat, BEYAN ESASTIR

Sen World 3'ün 10. katını yazıyorsun. Aynı anda Claude 8. katı (ETİKET SÖKME) yazıyor, klasör ortak. Kat bitince oyuna Claude bağlar.

## Önce oku
1. `AGENTS.md` (kurallar), `docs/lore.md`, `docs/world3_secim.md`.
2. `scripts/w3/kat/w3_kat.gd`: tabanın başındaki açıklama bütün sabitleri ve işlevleri anlatır. Bu senin sözleşmen.
3. Örnek kat: `scripts/w3/kat/w3_kat_bufe.gd` ile `w3_bufe_hat.gd`. Kuyruk, müşteri, tarif sistemi, olay ve kayıt orada.
4. `docs/notlar/world3.md` içinde BÜFE TARİFLERİ, KUZU TARİFLERİ, GEÇİŞ FİŞİ, COŞKU bölümleri.

## Yazabileceğin dosyalar
- `scripts/w3/kat/w3_kat_beyan.gd` (kural ve oynanış, `extends W3Kat`)
- `scripts/w3/kat/w3_beyan_cizim.gd` (görünüş), `scripts/w3/kat/w3_beyan_kase.gd` (kaşe ve tarif sistemi)
- `tools/build_beyan.py` ve ürettiği `assets/sprites/w3/beyan_*.png` (örnek: `tools/build_bufe.py`)
- `scripts/w3/w3_art.gd`: yalnız `FRAMES` içine kendi `beyan_*` sayfalarının tek satırı.
- `docs/gorevler/beyan_esastir_rapor.md` (bitince rapor)

**Başka hiçbir dosyaya dokunma.** Özellikle `w3_progress.gd`, `w3_game.gd`, `w3_lines.gd`, `w3_dene_ui.gd`, `w3_kaos.gd`, `AGENTS.md` ve `tools/` içindeki var olan dosyalar. Bir şey eksikse rapora yaz. Commit, push, stash, checkout yapma.

## Oyun
Sistem klasörünün gümrük memurusun. Yolcular bantta gelir, yanlarında beyan kâğıdı vardır. Kâğıtta kaç kol, kaç göz, kaç bacak olduğu RESİMLE yazar ve yolcuya hiç uymaz.

**Kuralı bozan fikir:** yalanı yakalamazsın, ONAYLARSIN. Kaşe basınca beyan gerçek olur: fazla altı kol patır patır yere düşer, eksik göz pıt diye çıkar, bir palto içindeki otuz kişi tek kişiye sıkışır.

**Kopan uzuv masada kalır.** Onu tutup sıradaki yolcuya takarsın. Yolcunun değeri, huyu ve sonraki beyanı buna göre değişir.

- İlk 30 saniye: tek yolcu, tek kaşe, ŞRAK, kollar düşer. Yazı okumadan anlaşılmalı.
- 5. dakika: bir yolcuyu bavula çevirip ötekine taşıtırsın, ikisinin beyanı birleşir.
- El: fare. Sol tık kaşe basar ya da uzvu tutup bırakır. Rakam tuşu kaşe seçer. Boşluk ve sağ tık sana kalmış.

### Kesin istekler
- Belge RESİMLİ olsun, yazı en çok iki üç kelime. Tek doğru cevap olmasın: her kaşenin başka, işe yarar bir sonucu var. Yanlış diye azarlayan, bekleten ekran yok.
- Kat chill ve kolay, ama her birkaç saniyede ekranda yeni bir şey olsun. Kuyruk hiç boş kalmasın.
- Sistem birbirine bağlı olsun (kullanıcı "random" ekleri ve yalnız sayı büyüten geliştirmeyi reddetti). Öneri: kaşe mürekkebi 4 cins > iki ayrı mürekkep üst üste gelince TEPKİME (6), aynısı ÇİFT (4) > kaşe kullandıkça büyür, Sv.3 + geliştirme EVRİM > Sv.2 iki kaşe KAYNAŞIR (6) > iki kaynaşmış SON KAŞE (3). Türün gerçek oyunlarına bak (Papers, Please; That's Not My Neighbor; Balatro kaşeleri) ve daha iyi bir biçim bulursan onu yap. Hangi oyundan ne aldığını rapora yaz.
- EMSAL KARAR fikrini kullan: bir kararı duvara asarsan aynı kusuru taşıyan herkese kendiliğinden uygulanır.
- COŞKU (`WILD`, `wild_start/step/beat/end`): bir slop gümrük binasını kişisel eşyası diye beyan eder; onaylayınca bina küçülüp cebine girer, oyun cebin içinde sürer. Coşkuda kaybetmek yok.
- Kansız, oyuncak gibi. Uzuvlar pıt diye çıkar, zıplar, kendi başına yürür.

## Sabitler (hepsi zorunlu)
`NAME` "BEYAN ESASTIR", `ICON`, `HOW` (4 satır), `COUNT`, `JOBS` (tam 7), `WILD`, `PEEK`, `BOARD` (8 civarı sayı + 6 `kind: "u"` ucube, her ucubede `bad` ve `need`), `DEX`, `RULES` (yedi kuralın yedisi: yuvarla, buyume, tekrar, bulasma, kavga, miknatis, yercekimsiz), `COMBOS` (5-7), `BAKI` (istif, hinc, uyku, kibir, obur; `need` bir geliştirmenin id'si), `EVENTS` (8), `RECIPES`, `DEMOS` (F2'den kurulan hazır haller, `demo(id)` ile).

- Yazılan her geliştirme, kural, kombo ve form kodda gerçekten işlemeli (`lv`, `up`, `rule`, `combo`, `baki`).
- Fiş işi: `text` ince yazıyla (sloppy.ttf, 8 punto) 118 pikselden dar, `job("id")` ile sayılır. İşler katın kendi olaylarından olsun.
- Para yalnız `pay()` ile verilir. Darbe `ouch()`, başarı `score()` ve `feat()`, buluntu `note()`.
- `bot(delta)` orta karar bir oyuncu gibi `pad`'i doldurur. Kaşe seçer, uzuv takar.
- `quiet` iken gösteri yok ama kurallar tam çalışır.
- Rastgele olay `fresh()` ile seçilir, aralarını `rush()` çarpar. Olaylar `_start_event(satır)` ile başlar.
- Kayda yazılacak bir şey varsa (kaşe takımı) `kase_state()` ve `kase_load(veri)` işlevlerini yaz, bozuk veride baştan kursun. Kayda Claude bağlar.
- Renk ve kutular `RetroUI`'dan, üst 22 piksel ortak şerit, sağ üst köşe bildirim yeri.
- Sesler yalnız `W3Audio.DB` içindekilerden. Yeni ses ve müzik yok.
- Yazılar Türkçe, kısa, ucube. Akraba, kasa içi, bulut yazma. Var olan bir oyunun adını ya da karakterini kullanma.
- `_draw` içinde `load()` yapma, alanı 0 olan çokgen çizme, silinmiş nesneyi tipli lambdaya verme.

## Denetim
Kat oyuna bağlı değilken de çalışır: test aracı bilmediği katı son odanın yerine koyar. `APPDATA` mutlaka adı `sloppy_sim_beyan` olan bir klasör olsun, yoksa oyuncunun kaydı bozulur. Aynı anda en çok 4 Godot çalıştır (Claude da çalıştırıyor).

`godot` = `C:/Users/HP/Desktop/Godot_v4.8-stable_win64.exe`

```
export APPDATA="$TEMP/sloppy_sim_beyan"
godot --headless --path . --import                                                   (yeni resimden sonra)
godot --headless --path . res://tools/w3_kat_test.tscn -- beyan sim 480 1            (robot 8 dakika oynar)
godot --headless --path . res://tools/w3_kat_test.tscn -- beyan hepsi                (her kural, form, geliştirme)
godot --headless --path . res://tools/w3_kat_test.tscn -- beyan hiz
godot --path . res://tools/w3_kat_test.tscn -- beyan resim <klasör> 5 20 60 120 cosku +8 +10
```

Bitti demek için:
1. `hepsi` hiç SCRIPT ERROR vermiyor, her satırın kazancı 0'dan büyük.
2. `sim` 480 saniyede 5 işi 3-4 dakikada bitiriyor, 7 işin 7'si de ulaşılabilir.
3. `hiz` ortası 2 ms altında.
4. Ekran görüntülerine kendin baktın: ilk karede ne yapılacağı belli, yazılar taşmıyor, her karede yeni bir şey var.
5. Rapor yazıldı: ne yaptın, hangi oyundan ne aldın, bağlarken Claude'un bilmesi gerekenler, Buldok için `kapi_beyan`, `beyan`, `kat_beyan` sözleri (`w3_lines.gd` tarzında), eksik kalanlar.
