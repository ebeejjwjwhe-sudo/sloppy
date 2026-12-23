# Incremental TD tasarımı: dört oyun ve çıkan dersler

Tarih: 23 Aralık 2026. Tangy TD ve A Game About Feeding A Black Hole (kısaca Kara Delik) verileri bu bilgisayardaki kurulu oyun dosyalarından okundu; diğerleri mağaza sayfaları ve topluluk sitelerinden geldi.

## Kısa sonuç

- Dört oyunda da çekirdek aynı: **kısa savaş → kaynak → ağaç → daha güçlü savaş.** Fark, oyuncunun savaşta ne yaptığında.
- En çok beğenilen Booster Pack Heroes (%94). Yeniliği kulede değil, **kuleyi elde etme şeklinde:** paket açma.
- En düşük puanlı MAR (%78). En ağır şikâyetler tekrar ve az seçim.
- Kurulu iki oyunun ağacında düğümlerin neredeyse hepsi **tek seviyeli.** "+%5, 10 kez al" yerine haritada ilerleyen tek tek kararlar var.

## 1. Dört oyun yan yana

| | Tangy TD | Booster Pack Heroes | MAR | Orc Problem |
|---|---|---|---|---|
| Çıkış | Mar 2026 | Kas 2026 | 9 Ara 2026 | Tem 2026 |
| Fiyat | $9.99 | $9.99 | $7.99 | $9.99 |
| İnceleme / olumlu | 1.665 / %89 | 4.967 / %94 | 346 / %78 | 5.415 / %86 |
| Sahne | Yol ve kahramanlar | Dalgalara karşı kahramanlar (yerleşimi doğrulayamadım) | Çukurun kenarı | Üs ve kalabalık ordu |
| Oyuncu ne yapar | Cadıyla kuleleri taşır, eşya takar | Paket açar, imleçle katılır | Kule dizer, hava saldırısı | Kule dizer, yetenek atar |
| Kalıcı güç | 3 sınıf ağacı | Ustalıkla dallanan ağaç, 500+ yükseltme | Ağaç, ustalık, relic | Büyük ağaç |
| Süre | yaklaşık 5,5 saat | 6-7 saat | 7-9 saat | 4-6 saat |

Süreler geliştirici ya da topluluk tahminidir.

### Oyunculara göre

Kaynak: Steam incelemelerini makineyle özetleyen vaporlens.app. Sayı, konunun ağırlığıdır (en yüksek 1).

| Oyun | Sevilen | Şikâyet |
|---|---|---|
| Tangy TD | Benzersiz TD fikri 0,46; derin ağaç 0,42; build çeşidi 0,36 | Ani zorluk 0,37; karmaşıklık 0,36; tekrar 0,32; şansa bağlılık 0,27 |
| Booster Pack Heroes | Zengin içerik 0,47; katmanlı prestige 0,40; paket açma 0,38 | 3. perde dengesi 0,40; yavaş başlangıç 0,32; imleç savaşı ele geçiriyor 0,26 |
| MAR | Build çeşidi 0,56; ilerleme 0,44; arka planda oynama 0,36 | Tekrar için oynama 0,70; aynılık 0,64; demodan yavaş 0,50; az seçim 0,36 |
| Orc Problem | Stratejik derinlik | Kısa 0,50; fiyat 0,48; demo daha iyiydi 0,43; yalnızca istatistik 0,29 |

**İki oyunda demoyla kıyas şikâyeti var.** MAR'da ilerleme hızının yarıya indiği, Orc Problem'de demodaki otomasyonun kaldırıldığı söyleniyor. MAR'da tersini, tam sürümün demoyu geliştirdiğini söyleyenler de var (0,35).

### Yapı notları

- **Booster Pack Heroes:** 10 paket, 40 birim (kahraman + büyü), 40 relic, 14 bölüm, 3 perde. Bölüm Boss'u yeni paket açar. Perde geçişi sıradan ağacı sıfırlar, koleksiyon ve ikinci para kalır. Turlar yaklaşık 45-90 saniye.
- **MAR:** 21 çukur, füze/hava saldırısı/nükleer, Rare-Epic-Legendary relic, sonradan gelen tank ve fırlatıcı. Oyuncular 17. çukurdan sonra tur başına yalnızca 1-2 yükseltme alabildiğini söylüyor.
- **Orc Problem:** Kule ve düğüm ayrıntıları `RAPOR.md` içinde.

## 2. Kurulu oyunlardan çözülen ağaçlar

### Tangy TD: 266 düğüm (`tangy_td_tree.csv`)

| Ağaç | Düğüm | Toplam puan | Keystone | En uzak düğüm | Dal ucu |
|---|---:|---:|---:|---:|---:|
| Defender | 81 | 261 | 5 | 14 adım | 25 |
| Ranger | 82 | 251 | 7 | 15 adım | 25 |
| Healer | 81 | 232 | 3 | 12 adım | 22 |
| Tangy (ortak yetenekler) | 22 | - | - | 4 adım | 1 |

- **Her düğüm tek seviyeli.** Fiyat merkezde 1, uçta 6 puan; keystone'lar 4-8.
- Üç ağacı bitirmek 744 puan. Oyun kazanılabilecek puana bir üst sınır koyuyor; sınırın sayısını dosyada bulamadım.
- Düğümlerin yaklaşık dörtte biri **iki etki** verir ve bu etkiler genellikle aynı build'e hizmet eder: mermi sayısı +1 ve bölünme hasarı +%20.
- **Keystone kuralı değiştirir, sayıyı değil:**
  - *Lone Ranger:* yalnız duran okçu +%20 hasar.
  - *Master of Dots:* vuruş %50 az, zamanla hasar %100 fazla.
  - *Detonating Hemorrhage:* kanayan düşman ölünce canının %10'u kadar patlar.
  - *Splinterer:* mermi her delip sektiğinde ayrıca bölünür.
- Aynı iki eşya birleşince bir üst seviye olur. Oyun içi para, kahraman almayı ve yetenekleri aynı havuzdan öder.

### A Game About Feeding A Black Hole: 247 düğüm (`black_hole_tree.csv`)

TD değil, ama ağacı eksiksiz fiyat verisi içeriyor.

- 239 düğüm tek seviyeli. Yalnızca epilogdaki 8 düğüm 10 seviyeli.
- 60 farklı etki var; aynı etki ağacın farklı yerlerinde tekrar gelir (tıklama hasarı 28 kez).
- Oyun 8 perde; her perde kendi fiyat bandında:

| Perde | Düğüm | En ucuz | Ortanca | En pahalı |
|---|---:|---:|---:|---:|
| 1 | 70 | 2 | 1.025 | 20 milyon |
| 2 | 48 | 25 milyon | 350 milyon | 40 milyar |
| 3 | 15 | 60 milyar | 70 milyar | 300 milyar |
| 4 | 29 | 500 milyar | 1 trilyon | 2,4 trilyon |
| 5 | 52 | 1,5 trilyon | 7,5 trilyon | 50 trilyon |

- 1. perdede fiyat, **düğüm başına ortalama x1,26** artar. Artış düz değildir: birbirine yakın fiyatlı bir grup, sonra sıçrama (80 → 300, 2.000 → 10.000, 775 bin → 6,5 milyon). Oyuncu bir grubu hızla alır, sonra yeni eşiğe çalışır.

## 3. Senin oyunun için taslak (benim yorumum)

Sayılar başlangıç noktasıdır; prototipte ölçülmeli.

1. **Tek bir kanca seç.** Orc Problem'inki kalabalık, Booster Pack Heroes'unki paket, Tangy'ninki kuleyi taşımak. "Kule + ağaç" tek başına artık ayırt etmiyor.
2. **Savaşta küçük bir iş ver.** İmleç etkili olsun ama kulelerin yerine geçmesin; Booster Pack Heroes'ta şikâyet tam bu.
3. **Kısa tur:** başta 45-90 saniye, sonra 2-4 dakika. Kaybeden de kaynak alsın.
4. **Ağaç: 100-120 düğüm, çoğu tek seviyeli.**

| Tür | Pay | Örnek |
|---|---:|---|
| Küçük güç | %50 | +hasar, +hız, +menzil |
| İki etkili | %20 | +1 mermi ve +%20 sekme hasarı |
| Yeni kule / yetenek | %15 | alev kulesi, hava saldırısı |
| Kural değiştiren | %8 | "yalnız kule iki kat vurur" |
| Ekonomi, kolaylık | %7 | otomatik başlat, x2 hız |

5. **Fiyat:** aynı bölümde düğümden düğüme x1,2-1,3; bölüm sonunda x4-8'lik bir eşik. Her tur en az bir düğüm aldırsın, eşikten önce en çok 2-3 tur birikim istesin.
6. **Kuleler: 6 tane yeter,** ama her birinin ağaçta iki ayrı yolu olsun: tek hedef / alan / yavaşlatma / zamanla hasar / destek / para.
7. **Boss yeni sistem açsın,** yalnızca daha büyük sayı değil.
8. **Baştan koy:** ücretsiz geri alma, x2-x3 hız, satın almadan önce etki önizlemesi, otomatik tekrar. Orc Problem'de hızlandırma ve otomasyon eksikliği, Tangy TD'de duraklatma eksikliği ve belirsiz mekanikler şikâyet edilmiş; gerisi benim önerim.
9. **Tam sürümü demodan yavaşlatma.**

### Sloppy evreninde nasıl durur?

Priz zaten savunulan merkez; Site Güvenliği Dayı, Stajyer, Reply-All Botu ve Antivirüs otomatik savunmacı rolünde (Stajyer koşarak saldırır, sabit kule değildir). Eksik olan yerleştirme kararı. **En ucuz deneme:** prizin çevresine 6 yuva koy, bu dört karakteri oyuncu yerleştirsin, komşuluk bonusu ver. Var olan sanat ve düşmanlar kullanılır.

## 4. Güvenilirlik

- **Tangy TD:** Kurulu sürüm 393. Etki ve keystone adları oyunun kendi sembol listesiyle eşleştirildi. Tangy ağacındaki 11 düğümün etkisi dosyada yazmıyor; dosyadaki bağlantısız 30 kayıt tabloya alınmadı.
- **tangytdguide.online kullanılmadı:** Kontrol ettiğim beş düğüm adı ("Keen Eye", "Iron Constitution" gibi) kurulu oyunda yok.
- **MAR, Booster Pack Heroes ve Orc Problem kurulu değil.** Düğüm düğüm fiyatlarını açık kaynakta bulamadım. Sayıları topluluk wiki'lerinden; MAR'ın kule sayısı kaynaklarda 6, 10 ve "15'ten fazla" diye çelişiyor.
- **Şifreli dosyalara dokunulmadı:** Tower Wizard ve Gamblers Table. Kurulu Unity oyunları (Monsters are Coming! gibi) incelenmedi.
- CSV'ler başka oyunların tasarım verisidir: kıyas için kullan, sayı ve metinleri olduğu gibi oyununa koyma, tabloları yayımlama.

## 5. Kaynaklar

- Steam: [Tangy TD](https://store.steampowered.com/app/2245620/), [Booster Pack Heroes](https://store.steampowered.com/app/4618570/), [MAR](https://store.steampowered.com/app/5167550/), [Orc Problem](https://store.steampowered.com/app/4594150/)
- İnceleme özetleri: [Tangy TD](https://vaporlens.app/app/2245620/tangy_td.md), [Booster Pack Heroes](https://vaporlens.app/app/4618570/booster_pack_heroes.md), [MAR](https://vaporlens.app/app/5167550/mar_millions_are_rising.md), [Orc Problem](https://vaporlens.app/app/4594150/sir_we_have_an_orc_problem.md)
- MAR: [wiki](https://millionsarerising.wiki/), [ikinci wiki](https://www.millionsarerising.space/wiki)
- Booster Pack Heroes: [wiki](https://boosterpackheroeswiki.site/), [ikinci wiki](https://boosterpackheroeswiki.vercel.app/), [inceleme](https://www.tiny-gaming.net/posts/booster-pack-heroes)
