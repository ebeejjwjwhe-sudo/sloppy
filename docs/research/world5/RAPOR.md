# World 5 araştırması: incremental + roguelike (29.12.2026)

İstek: [itch.io'daki incremental + roguelike sayfasından](https://itch.io/games/tag-incremental/tag-roguelike) ilham al, tırtsa Dead Cells gibi oyunlara bak ve "bunu nasıl incremental yaparız"ı bul. Oyun kodu değişmedi. Buradan çıkan ilk tasarımı (sayı kılıcı, [world5_tasarim.md](../../world5_tasarim.md)) kullanıcı istemedi. Yerine gelen üç fikir ve onlara en yakın oyunlar: [world5_fikirler.md](../../world5_fikirler.md).

## Kısa sonuç

1. **Sayfa tırt değil ama birbirinin aynısı.** 545 oyunun ilk 216'sının tanıtımını okudum, 24'ünün sayfasını ve yorumlarını açtım, 6'sını kısaca oynadım. Çoğu kart, zar, otomatik dövüş, kule savunma ya da "imleci gezdir" oyunu.
2. **Yandan görünen, kılıçlı bir incremental neredeyse yok.** En yakını IGTAP: parkur var, dövüş yok. Boşluk gerçek.
3. **Dead Cells'in içinde zaten bir incremental saklı.** Her parşömen hasarı 1,15 ile çarpar: 10. seviyede 3,5 kat, 20. seviyede 14 kat.
4. **En büyük iki tuzak:** bekletmek ve yalnız sayı büyütmek. IGTAP'ın en çok aldığı şikâyet beklemek.
5. **İlk kararım (kullanıcı istemedi):** sayı köşede yazmasın, oyuncunun elindeki kılıç olsun. Kılıç vurdukça sayı Türkçe okunsun, her kelime bir vuruş olsun: 100 "yüz" der ve dalga gelir, 1.000 "bin" der ve üstüne binersin. Bunu yapan bir oyun bulamadım (7. bölüm).

## 1. itch.io'da öne çıkanlar

"Oynadım" kısa deneme demektir, hiçbirini bitirmedim. Puanlar az oyla verilmiş.

| Oyun | Puan (oy) | Ne | Saran yanı | Oyuncunun şikâyeti | Bize ders |
|---|---|---|---|---|---|
| [Squeak!Squeak!!Squeak!!!](https://parksongho.itch.io/squeak-squeak) (oynadım) | 4,0 (23) | Çoğalan fare sürüsü laboratuvarı dağıtır | Her şey kırılıyor, bilim insanları kaçışıyor. İlk para saniyeler içinde | İlk koşuda 40 bin para fazla, ağaç zor görünüyor | Kaos + mizah + 2 dakikalık koşu |
| [Here Be Dragons](https://littlepuly.itch.io/here-be-dragons) (oynadım) | 5,0 (1) | Uzun kolla kuleye fırlayıp ejderha dövme | Tek el hareketi, bol tepki | Az oy | Tek hareket çok iyi hissettirsin |
| [Rotten Bet](https://one-warrior-games.itch.io/rotten-bet) (oynadım) | 2,8 (8) | Domates, her vuruşta slot döner | Kendine özgü | Kısa; atılma, çift zıplama istiyorlar | Sayı değil YENİ HAREKET sat |
| [Shatterfall](https://mindsaver-games.itch.io/shatterfall) (oynadım) | 4,2 (21) | İmleçle kırma, 3 kart, 28 evrim | Kart sonucu söylüyor: "Boss N saniye kısalır" | - | Kartta sonucu yaz. İlk koşum 29 saniye sürdü, yetti |
| [Stacked Foes](https://justcore.itch.io/stacked-foes) (açtım, derste öldüm) | 4,8 (9) | Ölen düşman kulenin tuğlası olur | Düşman = malzeme | Tuğla, düşmanın huyunu taşısın istiyorlar | Düşmandan aldığın parça onun gibi davransın |
| [Trust No 1](https://localhugdealer.itch.io/trust-no-1) (oynadım) | 4,2 (6) | Sen bir sayısın, bölünüp çoğalırsın | "Çok yaratıcı" yorumları | Beş sayfa ders yazısı | Rakamın kimliği olunca ilgi çekiyor |
| [Echoes of Ruin](https://renx-dev.itch.io/echoes-of-ruin) | yeni | Her ölüm, hareketini tekrarlayan bir yankı bırakır | Eski senlerden ordu | - | Bu fikir artık alınmış |
| [How Many Dudes](https://bscotch.itch.io/how-many-dudes) | 4,7 (240) | Otomatik dövüş komedisi | Mizah | - | Komik olmak satıyor |
| [GroundBreaker](https://delunado.itch.io/groundbreaker) | 4,2 (139) | Oksijenli kazı | - | "Geri dönüş sıkıcı" | Boş yürüyüş koyma |
| [Loot Frog](https://clumsydog.itch.io/loot-frog) | 4,0 (10) | Yağma | - | Büyüyen sayı değil, farklı yetenek istiyorlar | Aynı ders |

## 2. Steam'de tutanlar ve şikâyetleri

| Oyun | Olumlu | Övülen | Yerilen |
|---|---|---|---|
| [IGTAP](https://store.steampowered.com/app/4364730/IGTAP/) (parkur + klon) | %80, 1.494 | Tür karışımı, bağımlılık | [Beklemek (71), sıkıcı tekrar (53), ikinci yarı aynı (50)](https://vaporlens.app/app/4364730/igtap_an_incremental_game_thats_also_a_platformer); klonlar oynamayı gereksiz kılıyor |
| [Loot Loop](https://store.steampowered.com/app/3972320/Loot_Loop/) (saniyelik koşular) | %90, 924 | Hızlı döngü | Zindan başına tek düşman, sıfırlama dolgu gibi, sonu çok kolay |
| [Chef Knight](https://store.steampowered.com/app/4304930/Chef_Knight/) (zindan + aşçılık) | %95, 1.732 | Döngü, sesler, sevimlilik | Çok kısa, sonda darbe önemsiz |
| [Orc Problem](https://store.steampowered.com/app/4594150/Sir_We_Have_an_Orc_Problem/) | %85, 3.332 | Anlaşılır | Yükseltmeler düz sayı, aynı bölümü tekrar |
| [Journey to Incrementalia](https://store.steampowered.com/app/3147430/Journey_to_Incrementalia/) | %86, 952 | Kombinasyon çokluğu | Duvarlar "zaman kapısı", geri alma cezalı |

(İnceleme sayıları 29.12.2026'da, İngilizce incelemeler.)

## 3. Dead Cells'in içi ve incremental karşılığı

| Dead Cells'te | Sayı | Bizde karşılığı |
|---|---|---|
| Parşömen hasarı katlar ([Stats](https://deadcells.wiki.gg/wiki/Stats)) | ×1,15 her seviye | Kılıca eklenen her basamak ×10 |
| Vurulunca giden canı hızlı vurup geri alma ([Mechanics](https://deadcells.wiki.gg/wiki/Mechanics)) | Kaybın %80'i kısa süre geri alınabilir | Düşen rakamını yerden kapıp geri takma |
| Toplayıcı, bölümler arasında kalıcı alışveriş ([Runes and upgrades](https://deadcells.wiki.gg/wiki/Runes_and_upgrades)) | 22 kalıcı yükseltme | KAPICI ve APARTMAN |
| Silah kalitesi ocağı ([Legendary Forge](https://deadcells.wiki.gg/wiki/Legendary_Forge)) | 500 / 3.000 / 10.000 hücre | KALIN rakamlar |
| Lanet ([Curse](https://deadcells.wiki.gg/wiki/Curse)) | 10 kişiyi darbe yemeden öldür, yoksa ölürsün | LANETLİ KAPI |
| Süreli ve darbesiz kapılar ([Doors](https://deadcells.wiki.gg/wiki/Time,_killstreak_and_no-hit_doors)) | Örnek: 2, 8, 15 dakika | SÜRELİ ve TERTEMİZ KAPI |
| 56 mutasyondan 3'ü ([Mutations](https://deadcells.wiki.gg/wiki/Mutations)) | 3 yuva | Haneler ve ÖZEL SAYILAR |
| İsteğe bağlı zorluk ([Boss Stem Cells](https://deadcells.wiki.gg/wiki/Boss_Stem_Cells)) | 5 basamak, ödülü artırır | Sıfır sayısı |

Yapımcının iki sözü tasarımı belirledi: ölümden aksiyona dönüş olabildiğince kısa olsun ve [oyun oyuncuya gizlice yardım etsin](https://www.gamedeveloper.com/design/video-how-cheating-and-making-player-life-easier-helped-i-dead-cells-i-shine) (konuşmanın özeti okundu, kendisi izlenmedi).

Öbür roguelike'lardan: [Risk of Rain 2](https://riskofrain2.wiki.gg/wiki/Difficulty) zamanı baskıya çevirir. [Rogue Legacy](https://roguelegacy.wiki.gg/wiki/Charon) kapıda bütün parayı alır, bu yüzden her ölümde hepsini harcarsın. [BALL x PIT](https://ballxpit.wiki.gg/wiki/Balls) birleşme tablosuyla yaşar. [Skul](https://twinfinite.net/2021/01/skul-hero-slayer-tips-tricks-beginners/) kafa değiştirmeyi saldırı yapar.

## 4. Kalıcı güçlenme isteniyor mu?

[ResetEra anketi](https://www.resetera.com/threads/do-you-like-meta-progression-in-your-roguelikes-roguelites.1341955/) (675 oy): %36,9 yalnız kalıcı güçlenme varsa oynuyor, %38,7 tercih ediyor, %7,4 sevmiyor. Yorumlarda sevilen: yeni silah, yeni hareket. Sevilmeyen: "çubuk dolduruyorum" hissi ve kasmadan kazanılamayan oyun.

## 5. Çıkan on kural

1. İlk para saniyeler içinde gelsin, ilk koşu birkaç dakikayı geçmesin.
2. Sona kadar yeni HAREKET gelsin, yalnız sayı değil.
3. Bekletme. Kira gibi kendiliğinden gelen para yalnız oyuncu oynarken işlesin.
4. Kopya ve otomasyon oyuncunun yerine geçmesin.
5. Kart sonucu söylesin: "Boss 48 saniyeden 31'e iner".
6. Ölünce para kalsın ve hemen harcansın.
7. Düşmandan alınan parça onun gibi davransın.
8. Her şey kırılabilsin, güç büyüdükçe ekran da dağılsın.
9. Risk isteyene kapı koy (süre, lanet, darbesiz); istemeyen geçip gitsin.
10. Yalnız hasar yığmak kazandırmasın, geri alma bedava olsun.

## 6. Düşünüp bıraktığım fikirler

| Fikir | Neden bıraktım |
|---|---|
| Eski ZEMİN KAT'a incremental eklemek | Sıra tabanlı satranç gibi oynanıyor; istenen Dead Cells tadı bu değil |
| "Zemin candır" kuralını gerçek zamanlı yapmak | Koşarken yere bakamazsın, can azaldıkça zıplayacak yer de kalmıyor |
| Eski koşularının kopyalarıyla ordu kurmak | Echoes of Ruin ve [Repeat After Death](https://gamermatters.com/repeat-after-death-is-roguelike-platformer-with-an-anti-super-time-force-mechanic/) yapmış; IGTAP'ta klon oynamayı gereksiz kılmış |

## 7. "Sayı kılıç olsun" yapılmış mı?

Bir düzine arama yaptım; itch.io'nun sayı, matematik, matematik + aksiyon ve matematik + roguelike sayfalarına ve Steam aramasına baktım. "Bulamadım" demek "yok" demek değildir.

| En yakın oyun | Ne yapıyor | Farkımız |
|---|---|---|
| [Cryptmaster](https://en.wikipedia.org/wiki/Cryptmaster) | Yendiğin düşmanın adından harf alıp yetenek açarsın; kahramanın canı adındaki harf sayısıdır | Kelime yazarak oynanıyor, kılıç yok. Eleştirmenler mekaniği özgün buldu (Metacritic 77): fikrin tuttuğunun kanıtı |
| [Talystro](https://cardgamer.com/reviews/talystro-review/) | Düşmanın sayısını tam tutturursan ölür | Kart ve zar, hesap yaptırıyor |
| [Detonumber!](https://store.steampowered.com/app/5555520/DETONUMBER/) (7 Aralık 2026, 12 yorumun hepsi olumlu) | Düşmanın çevresine devre kurarsın, dönen sayı büyür, patlatırsın | Üstten görünüyor, tek bir sayı var; rakamlar ayrı iş görmüyor, okunuşu yok |
| [Hydra Slayer](https://zenorogue.itch.io/hydra-slayer) | Kılıcın tam 5 kafa keser | Sıra tabanlı bulmaca, hesap yaptırıyor |
| [Trust No 1](https://localhugdealer.itch.io/trust-no-1) | Sen bir sayısın, sayında 1 varsa bozulursun | Üstten nişancı; rakam dairenin içinde yazı, şekli iş görmüyor |
| [10,Mal- Places](https://xdevily.itch.io/decimal-places) | Basamak basamak sabit sayı kurma | Dövüş yok |

**Uyarı:** PC Gamer'ın Talystro başlığı oyunun [eğitici oyun gibi göründüğünü](https://www.pcgamer.com/games/roguelike/this-roguelike-deckbuilder-may-look-like-edutainment-but-its-maths-based-battles-are-surprisingly-tense-and-strategic/) söylüyor. Aynı tuzağa düşmemek için bizde oyuncuya hiç hesap yaptırılmaz.

## Sınırlar

- itch.io'nun "en yüksek puanlı" listesi güvenlik doğrulaması istedi, geçmeye çalışmadım; normal liste kullanıldı.
- Oyunların bir kısmını tuşlara basan küçük bir betikle denedim; bu, elle oynamak kadar iyi fikir vermez.
- Steam yorumlarının hepsi değil, en beğenilenleri okundu. Vaporlens yorumları makineyle özetler.
- Dead Cells sayıları wiki'dendir, oyunun içinde doğrulanmadı.
