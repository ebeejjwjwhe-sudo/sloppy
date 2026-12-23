# Incremental Tower Defense: oyunlar, yetenek ağaçları, veriler

Toplama tarihi: 23 Aralık 2026. Ham veriler bu klasördeki CSV dosyalarındadır. Tangy TD, Booster Pack Heroes, MAR ve tower defense tasarım taslağı: [TD_TASARIM.md](TD_TASARIM.md).

## Kısa sonuç

1. **Türün standart ağacı yaklaşık 100 düğümdür.** Nodebuster 97 düğüm / 503 seviye; Outhold, Nock Nock Loose ve Heroes Die Here "100+" diyor. Sloppy World 1 de 99 kart / 382 seviye, yani boyut doğru yerde.
2. **Kısa ağaçlarda fiyat artışı serttir, uzun soluklularda yumuşar.** Infinitode 2 araştırmalarında seviye başına ortanca x1,38. The Tower ilk 10 seviyede x1,30, bütün seviyeler boyunca x1,09. Sloppy'de ortanca x1,65: 5-8 seviyelik kartlar için makul, ama 10 seviyeyi geçen kartta ağır gelir.
3. **En sık şikâyetler:** oyunun kısa olması, para için tekrar, yalnızca sayı artıran sıkıcı yükseltmeler ve seçimlerin geri alınamaması.
4. **Ağaçta ücretsiz geri alma sunduğunu doğrulayabildiğim tek oyun Outhold.** Zero Stress King'de kalıcı seçimler, Orc Problem'de (tek kaynağa göre) geri almanın olmaması öne çıkıyor.

## 1. Oyunlar

Fiyat indirimsiz ABD fiyatı, puan Steam'deki olumlu inceleme yüzdesidir.

### Çıkmış, türün tam içinde

| Oyun | Çıkış | Fiyat | İnceleme | Olumlu | Kalıcı ilerleme |
|---|---|---:|---:|---:|---|
| Sir, We Have an Orc Problem | Tem 2026 | $9.99 | 5.415 | %86 | Büyük ağaç, kaybedince de kaynak |
| The Perfect Tower II | Kas 2025 | Ücretsiz | 4.576 | %86 | Kasaba, bölgeler, mini oyunlar |
| Infinitode 2 | May 2021 | Ücretsiz | 4.305 | %91 | Araştırma ağacı + Endless + Prestige |
| Zero Stress King | Mar 2026 | $6.99 | 2.263 | %88 | Fetih haritası ağacın kendisi |
| Outhold | Ara 2025 | $6.99 | 2.135 | %87 | 100+ düğüm, ücretsiz iade |
| Idle Hero TD | May 2024 | Ücretsiz | 1.518 | %83 | Kahraman geliştirme, çevrimdışı kazanç |
| Tiny Fortress | 10 Ara 2026 | $5.99 | 361 | %94 | Büyük ağaç, prestige yok |
| Tower Ball | Haz 2021 | Ücretsiz | 238 | %61 | Kule + prestige puanı |
| castle idler | Nis 2026 | $3.99 | 204 | %78 | Prestige yükseltmeleri |
| Goblin Buster | Eki 2025 | $6.99 | 162 | %74 | Ağaç + kasaba + relic |
| Idle Tower Defense | Ara 2024 | $4.99 | 114 | %53 | Modüller + evrim |
| Idle Defense | May 2026 | $3.99 | 6 | - | 7 para birimi, her birine ayrı ağaç |
| Kingdom Contracts | Ağu 2026 | $4.99 | 1 | - | 36 perk, bölge itibarı |

Mobilde türün en ayrıntılı belgelenmiş örneği **The Tower - Idle Tower Defense**.

### Henüz çıkmamış

Nock Nock Loose (100+ yükseltme), Heroes Die Here (100+), Incremental Defense (iki ayrı oyun), Squars, RIMSTRIKE, Polyguard, Incremental Naval Defense.

### Karşılaştırma için komşu türler

| Oyun | İnceleme | Olumlu | Neden listede |
|---|---:|---:|---|
| Shelldiver | 18.277 | %98 | Sloppy'nin esin kaynağı |
| Nodebuster | 14.022 | %97 | İmleçle vurma + ağaç; Sloppy'ye en yakın yapı |
| Tower Wizard | 9.390 | %96 | Kısa, sonu olan incremental |
| Fortune Mill | 4.722 | %83 | Sloppy'nin esin kaynağı |

Diğerleri (Rogue Tower, GemCraft, Nordhold, The King is Watching, Incremental Infinity) `games.csv` içinde.

## 2. Yetenek ağaçları

### Nodebuster: 97 düğüm, 503 seviye

| Dal | Düğüm |
|---|---:|
| Can, yenilenme | 20 |
| Hasar, koşullu hasar, alan | 17 |
| Otomatik sistemler (Pulse Bolt, Pulser, yıldırım) | 15 |
| Zırh | 14 |
| Ganimet ve düşman sayısı | 14 |
| Gizemli yol ("???") | 9 |
| Kritik ve Boss | 5 |
| Yeni sekme açanlar | 3 |

- Ortanca seviye sayısı 5; 33 düğüm tek seviyeli.
- **Aynı istatistik büyüyen basamaklarla gelir:** hasar +1, +3, +6, +25, +100; can +4, +8, +80, +300, +4.000, +50.000, +100.000. Sloppy'deki 6. → 7. → 27. Parmak zinciriyle aynı yöntem.
- **Dallar birbirini besler:** Blood Armor zırhı cana, Bloodblade hasarı cana bağlar. Rehber, oyunun kırılma anı olarak Blood Armor'u gösteriyor.
- Zayıf başlayan dal son düğümde patlar: Pulse Bolt'un son düğümü zincirleme patlama getirir.

### Outhold: 100+ düğüm

- Düğüm başına en çok 10 seviye. Kule yolları birbirinden ayrılır: ok kulesi yıldırıma, çoklu oka ya da ağır oka dönüşebilir.
- **Bütün yükseltmeler ücretsiz iade edilir**, 5 kayıtlı dizilim vardır.
- Her görev türü (hayatta kal, zamana karşı, özel şart) kendi parasını verir.
- Oyun sonu, harcanabilecek yükseltme miktarını sınırlayan görevlerdir: ağaç bir bulmacaya dönüşür.
- Şikâyet: hızlandırma eksik, oyun kısa, ilk saatler tekrar.

### Sir, We Have an Orc Problem

- Kuleler: Gunner, Cannon, Flamethrower, Laser, Mortar, Tesla. Yetenekler: hava saldırısı, yörünge lazeri, nükleer.
- Örnek düğümler: Rapid Fire (+5 atış/sn), Power Shot (her 5. atış büyük), More Gunners (8,17K; sınır 12 → 13), Silver Orc (%1 altın düşman).
- Kusursuz bitirmeye ayrı bir para verilir. Bütün ağaç eski bir sürümde yaklaşık 1,36 milyon tutuyordu.
- Şikâyet: kısa, tekrar var, yükseltmeler "yalnızca istatistik".

### Infinitode 2: katmanlı araştırma

- Genel araştırmada 47 kalem çözümlendi: 25'i çok seviyeli, 22'si tek seviyeli (çoğu hikâye kilidi).
- Her kulenin ayrıca kendi dalı var (15 kule için veri alındı).
- **Aynı düğüm iki kez kullanılır:** Hasar normalde 10, Endless'ta 100 seviyedir.
- Üst seviyeler yeni hammadde ister (Scalar → Vector → Matrix → Tensor → Infiar), böylece eski bölümler değerini korur.

| Araştırma | Seviye | İlk fiyat | Son fiyat | Artış | Toplam etki |
|---|---:|---:|---:|---:|---|
| Hasar | 10 | 1.400 | 23.000 | x1,36 | +%30 |
| Saldırı hızı | 10 | 1.000 | 20.000 | x1,40 | +%30 |
| Menzil | 10 | 1.500 | 27.000 | x1,38 | +%10 |
| Yükseltme indirimi | 10 | 1.000 | 30.000 | x1,46 | -%5 |
| Başlangıç parası | 20 | 750 | 28.500 | x1,21 | +125 |

### The Tower: çok uzun soluklu model

| Yükseltme (atölye) | Son seviye | İlk fiyat | Son fiyat | Ortalama artış |
|---|---:|---:|---:|---:|
| Hasar | 6.000 | 30 | 5,10T | x1,004 |
| Can | 6.000 | 30 | 4,68T | x1,004 |
| Saldırı hızı | 99 | 30 | 118.800 | x1,088 |
| Coin/öldürme | 149 | 50 | 467.980 | x1,064 |
| Menzil | 79 | 50 | 61.400 | x1,096 |

- Fiyat sabit çarpanla değil, **seviyenin karesi-küpü gibi** büyür: başta sert, sonra yumuşak.
- Sayısı sınırlı güçlü kalemler ayrı fiyatlanır: ek hedef yaklaşık x3, ek küre x4,9, oyun hızı x3,9.
- Laboratuvar coin'in yanında gerçek zaman ister. Vault ağacı 649 satır / 32.674 anahtar tutar; "Harmony" sekmesi güç değil **otomasyon ve kolaylık** satar.

### GemCraft - Frostborn Wrath: 24 beceri

- n. seviye n puan tutar (50 seviye = 1.275 puan).
- Her 5 seviyede ikinci bir etki eklenir, seviye almak eşiklere bağlanır.
- 15 Battle Trait oyuncunun kendi seçtiği zorluktur: seviye başına +%10 XP.

### Diğerleri

- **Goblin Buster:** 9 kule, kule başına 3 eşya, Boss'tan relic, 13 bölüm. Şikâyet: etkinin satın almadan önce görünmemesi.
- **Zero Stress King:** Prestige sistemi en ağırlıklı şikâyet (eksik ve ödülsüz bulunuyor).
- **Tiny Fortress:** 45 bölüm, 4-5 saat. Şikâyet: altın için tekrar.

## 3. Sloppy ile karşılaştırma

| Ölçü | Sloppy World 1 | Nodebuster |
|---|---:|---:|
| Düğüm | 99 | 97 |
| Toplam seviye | 382 | 503 |
| Tek seviyelik düğüm | 38 | 33 |
| Süre | 34-39 dk (simülasyon) | yaklaşık 3-5 saat |

Süreler farklı kapsamdadır: Sloppy'ninki tek dünya, Nodebuster'ınki bütün oyun. Yine de Sloppy ağacı çok daha hızlı tükeniyor.

- **İyi olanlar:** ağaç boyutu, basamaklı istatistikler, Boss'la açılan sürümler, ağaca bağlı yeni mekanikler (Dayı, Stajyer, Parry), kart mizahı.
- **Dengesizlik:** 99 kartın 41'i baştan açık, son iki sürümde 9 ve 2 kart var. İçerik oyunun başında yığılıyor.
- **Az olan:** Bir istatistiği diğerine bağlayan kart neredeyse yok; açık örnek, mail hasarını el hasarına bağlayan "Bilgilerinize Sunarım".

## 4. Öneriler (benim yorumum)

Etki sırasıyla:

1. **2-3 köprü kart ekle.** Örnek: "azami canın %1'i kadar hasar", "her stajyer +%2 Byte". "Yalnızca istatistik" şikâyetinin en ucuz çözümü.
2. **Geç sürümleri doldur.** Yeni kartlar 3. ve 4. sürüme gitsin; başa kart eklenmesin.
3. **Eşik ödülü ver.** Çok seviyeli kartın son seviyesine küçük bir ek etki koy (GemCraft yöntemi).
4. **Var olan "JP SIFIRLA"yı Byte kartlarına genişletmeyi dene.** Bugün yalnızca JP kartları sıfırlanıyor. Çekirdek kartlarını dışarıda bırakmak dengeyi korur.
5. **Dünya bitince "Endless" seviyeleri aç.** Var olan kartların sınırını yükseltmek yeni içerikten ucuzdur (Infinitode 2 yöntemi).
6. **World 2 için fiyat:** 10+ seviyeli kartlarda x1,35-1,45; 4-8 seviyede bugünkü x1,5-1,8; ek hedef/ek bot gibi kalemlerde x2,1-3.

Her fiyat değişikliğinden sonra `tools/sim_world1.tscn` yeniden çalıştırılmalı.

## 5. Dosyalar

| Dosya | İçerik | Satır |
|---|---|---:|
| `games.csv` | Oyunlar, fiyat, inceleme, etiket | 33 |
| `nodebuster_tree.csv` | Bütün düğümler, etki, seviye | 97 |
| `infinitode2_research_levels.csv` | Araştırma, önkoşul, seviye, tam maliyet | 262 |
| `infinitode2_tower_research.csv` | Kuleye özel araştırma değerleri | 1.665 |
| `the_tower_upgrade_levels.csv` | Atölye, bot, laboratuvar seviye fiyatları | 6.806 |
| `the_tower_vault_tree.csv` | Vault ağacı | 649 |
| `tangy_td_tree.csv` | Tangy TD düğümleri, puan, bağlantı | 266 |
| `black_hole_tree.csv` | A Game About Feeding A Black Hole düğümleri, fiyat | 247 |
| `gemcraft_fw_skills.csv` | Beceriler | 24 |
| `cost_curves.csv` | Yükseltme başına ilk/son fiyat ve artış | 190 |

## 6. Eksikler ve güvenilirlik

- **Outhold, Goblin Buster, Orc Problem, Tiny Fortress, Zero Stress King ve castle idler'ın düğüm düğüm fiyat tablosu yok.** Açık bir kaynakta bulamadım; Outhold'un iki Steam rehberi isteği reddetti (429), Goblin Buster geliştirici günlüğü parola istiyor.
- Nodebuster listesi tek bir rehberden geliyor ve fiyat içermiyor; oyunda doğrulanmadı.
- The Tower, Infinitode 2 ve GemCraft verileri topluluk wiki'lerinden; güncel sürümden geri olabilir. Bazı The Tower tabloları her seviyeyi değil 10'ar ya da 100'er seviyeyi listeler. GemCraft wiki'si metinde 23 beceri der, tablosunda 24 vardır.
- Infinitode 2'de Basic kulesi ayrıştırılamadı, Sniper eksik (2 araştırma).
- Şikâyet özetleri vaporlens.app'ten; bu site Steam incelemelerini makineyle özetler. Orc Problem bilgileri Temmuz 2026 rehberlerindendir ve rehberler yer yer çelişir.
- The Perfect Tower II, Idle Hero TD ve Idle Defense'in ağaçları ayrıntılı incelenmedi.

## 7. Kaynaklar

- Steam mağaza sayfaları: bağlantılar `games.csv` içinde
- [Infinitode 2 Wiki: Researches](https://infinitode-2.fandom.com/wiki/Researches), [Prestige](https://infinitode-2.fandom.com/wiki/Prestige) (CC BY-SA)
- [The Tower Wiki: The Vault](https://the-tower-idle-tower-defense.fandom.com/wiki/The_Vault), [Laboratory](https://the-tower-idle-tower-defense.fandom.com/wiki/Laboratory) (CC BY-SA)
- [GemCraft Wiki: Skills](https://gemcraft.fandom.com/wiki/Skills_(GCFW)), [Battle Traits](https://gemcraft.fandom.com/wiki/Battle_Traits_(GCFW)) (CC BY-SA)
- [Nodebuster rehberi](https://www.mejoress.com/the-nodebuster-bible-complete-walkthrough-skill-tree-and-prestige-strategy/)
- [Outhold itch.io](https://tellusgames.itch.io/outhold), [Outhold incelemesi](https://higherplaingames.com/pc/outhold-review/)
- Orc Problem: [yükseltmeler](https://www.whisperofthehouse.com/sir-we-have-an-orc-problem/best-upgrades-farming), [kuleler](https://www.whisperofthehouse.com/sir-we-have-an-orc-problem/best-turrets-builds), [slashskill](https://www.slashskill.com/sir-we-have-an-orc-problem-best-turrets-upgrade-order-and-tips-to-beat-the-horde/)
- İnceleme özetleri: [Outhold](https://vaporlens.app/app/3767740/outhold.md), [Goblin Buster](https://vaporlens.app/app/2482250/goblin_buster_incremental_tower_defense.md), [Orc Problem](https://vaporlens.app/app/4594150/sir_we_have_an_orc_problem.md), [Zero Stress King](https://vaporlens.app/app/4271160/zero_stress_king_idle_defense.md), [Tiny Fortress](https://vaporlens.app/app/4352900/tiny_fortress.md), [Nodebuster](https://vaporlens.app/app/3107330/nodebuster.md)
