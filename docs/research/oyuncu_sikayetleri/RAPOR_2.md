# Geniş tarama: 16 bin yorum Sloppy için ne diyor? (25.12.2026)

ScrapeCreators'taki 1.224 kredinin hepsi kullanıldı. 652 Reddit başlığı + 135 YouTube videosundan 16.254 yorum toplandı (yaklaşık 10 bin farklı yazar, çoğu 2026).
Hepsi tek tek okunmadı: konuyla ilgili yaklaşık 120 başlığın en beğenilen yorumları okundu. Köşeli parantez beğeni sayısıdır. Yorumlar özetlendi. **Hiçbir öneri uygulanmadı, oyun kodu değişmedi.**

Ham veri: `yorumlar.jsonl` (kullanıcı adları yok). Yeni bir soru çıkınca kredi harcamadan burada aranabilir. İlk rapor: [RAPOR.md](RAPOR.md).

## Kısa sonuç
1. **En somut risk açılış filmi.** 65 saniye, bu kitle için uzun.
2. **En büyük belirsizlik World 3'ün parkuru.** Seven çok seviyor, beceremeyen bırakıyor.
3. **"Görseller kodla çizildi" cümlesi seni tek başına kurtarmaz.** Kodu yapay zekâ yazdıysa bunu da söylemek gerekir.
4. **Defter/karalama görünümün gerçek bir avantaj.** Oyuncular yapay zekâ oyunlarını birbirinin aynı arayüzden tanıyor.
5. Ağaç ekranı mağazada ilk görüntü olmamalı; tek başına ilgi kaçırıyor.

## Bulgular ve Sloppy'deki karşılığı

| Oyuncular ne diyor | Sloppy'de durum | Güven |
|---|---|---|
| Tam bu soru sorulmuş: 1 dakikalık açılış filmi uzun mu? En beğenilen cevap "en iyisi 0 saniye" [59], sonra "isteyen izlesin" [15]. Kötü 1 dakikalık giriş yüzünden oyunu silen var; iyi görünüyorsa sorun etmeyen de. ([başlık](https://www.reddit.com/r/incremental_games/comments/1ucv2rl/how_long_is_too_long_in_an_opening_cutscene/)) | Film 65 sn, geçilebiliyor. İlk ŞLAK ondan sonra geliyor | Orta-yüksek |
| Oyun ortasında tür değiştirmek riskli: "iki tarafı da hayal kırıklığına uğratırsın" [90]. İşe yaraması için ortak hikâye ve benzer mekanik kalmalı [38]. Inscryption'ı bu yüzden seven de bırakan da var. ([1](https://www.reddit.com/r/gamedesign/comments/1t96645/is_it_bad_to_completely_change_gameplay_genre_mid/), [2](https://www.reddit.com/r/gamedesign/comments/181dk8p/would_a_genre_shift_midgame_be_annoying/)) | Üç dünya üç ayrı oyun. Hikâye ortak, oynanış değil | Orta |
| IGTAP (incremental + parkur, klonlu) "çok özgün" diye övülüyor. Ama "fazla beceri istiyor" ve "4. bölüm çok zor" diyen, oyun kolu isteyen de var. ([başlık](https://www.reddit.com/r/incremental_games/comments/1r9wy57/steam_demo_the_demo_for_igtap_an_incremental_game/)) | World 3 aynı fikre yakın. Buldok'un taşıması bu soruna iyi bir çözüm. Oyun kolu desteği yok | Orta |
| "Görseller kodla üretildi, kodu yapay zekâ yazdı" açıklaması ayrı bir tartışma olmuş. Bazıları bunu kaçamak buluyor; en beğenilen cevaplar ise umursamıyor ya da prosedürel çizimi normal görüyor. ([başlık](https://www.reddit.com/r/gamedev/comments/1y2vk09/anyone_else_bothered_by_the_visuals_generated_by/)) | Birebir Sloppy'nin durumu | Orta |
| Dürüstçe yazan bir geliştirici: insanlar tek bir yapay zekâ menü şarkısı yüzünden vazgeçti ve modelleri de yapay zekâ sandı. ([başlık](https://www.reddit.com/r/ClaudeAI/comments/1xus0wz/i_disclosed_every_aimade_part_of_my_solo_game_on/)) | Müzik ve sesler de senin kodundan çıkıyor; bunu açık yaz | Orta |
| 30 binden fazla Steam oyunu: bildirimi olanlar belirgin az satıyor, ama farkın çoğu çıkış gününden önce oluşmuş. Yazar bunun düşük özen ve zayıf tanıtımla da açıklanabileceğini söylüyor. ([başlık](https://www.reddit.com/r/GameDevelopment/comments/1xz3i8k/i_analysed_over_30k_games_on_steam_and_looked_at/)) | Bildirim tek başına oyunu batırmaz; ilk izlenim belirler | Orta |
| Yapay zekâ oyunları "hep aynı gri-mavi arka plan, aynı düğme, aynı yazı tipi". ([başlık](https://www.reddit.com/r/incremental_games/comments/1ubhczt/ai_coded_games_need_to_try_harder_on_their/)) | Kareli defter, koli bandı ve kendi yazı tipin bunun tersi | Orta |
| "AI slop" denen bir oyuna en beğenilen cevap [851]: oyunu göstermemişsin, ne yapıldığı anlaşılmıyor. ([başlık](https://www.reddit.com/r/SoloDevelopment/comments/1yn6dq1/2_years_of_my_life_dismissed_in_2_words_ai_slop/)) | Fragman filmle değil oynanışla başlamalı | Yüksek |
| "O ağacı görünce ilgim gidiyor" [70]. ([1](https://www.reddit.com/r/incremental_games/comments/1repseq/im_so_over_nodebuster_clones/), [2](https://www.reddit.com/r/incremental_games/comments/1q31x4a/am_i_the_only_one_who_gets_turned_off_when_they/)) | İki dünyada 100'den fazla kartlık ağaç var | Yüksek |
| Seçim olsun ama yanlış seçim ceza olmasın; bütün yollar kazandırsın [26-40]. Kolay sıfırlama şikâyeti azaltıyor [30]. ([1](https://www.reddit.com/r/incremental_games/comments/1vjemkw/do_you_prefer_skill_trees_with_meaningful_choices/), [2](https://www.reddit.com/r/incremental_games/comments/1x7k83n/i_hate_incremental_games_with_skillnode_trees/)) | JP SIFIRLA var. Çatal kart yok (altyapısı var, kullanılmıyor) | Orta-yüksek |
| Bıraktıran şey: otomasyonun geri alınması [34], aynı şeyi %1 hızlı tekrarlatan prestige [20]. ([başlık](https://www.reddit.com/r/incremental_games/comments/1xojjzr/what_makes_you_quit_an_incremental_game/)) | Her Boss ayrı ve üç dünya farklı: iyi. Dünya değişince her şeyin sıfırlanma hissi denenmeli | Orta-yüksek |
| 2 saatlik oyunlara kızgınlık büyük, ama kısa oyunu seven kitle de var. Ortak istek: süre mağazada yazsın [30-31]. ([başlık](https://www.reddit.com/r/incremental_games/comments/1ylntr6/the_recent_rise_of_what_i_call_2_hour_games_has/)) | Robotla ölçülen toplam 2 saatten biraz fazla | Yüksek |
| Bir şirketin 2.000 oyunluk denemesinde bir numaralı hata: yeni oyuncu ne yapacağını anlamıyor (963 oyun). Hedef hep ekranda dursun, yazıyla değil yaptırarak öğret. ([başlık](https://www.reddit.com/r/IndieDev/comments/1uzpb17/we_playtested_over_2000_indie_games_here_are_the/)) | Bittekin yaptırarak öğretiyor: iyi. Çok sık bölüp bölmediği denenmeli | Orta (şirket kendi hizmetini tanıtıyor) |
| Tıklamak el ağrıtıyor [48]; basılı tutma seviliyor. Flaş ve sarsıntı kapatılabilsin. ([1](https://www.reddit.com/r/incremental_games/comments/1s3d43n/clicking_or_hovering/), [2](https://www.reddit.com/r/incremental_games/comments/1kn55q2/discussion_too_many_incremental_games_become/)) | Üçü de var, dokunma | Orta |

## Öneriler (önem sırasıyla)

1. **Açılış filmini öne koyma.** En iyi seçenek: oyuncu önce 30-60 saniye oynasın, ilk ŞLAK'ı görsün, film ondan sonra gelsin. Daha ucuzu: ilk gösterimi 20-25 saniyelik kısa kesim yap, tamamı SİNEMA'da kalsın. Önce denemede bak: kaç kişi GEÇ'e basıyor? Formda "film" düğmesi zaten var.
2. **World 3'ü parkur sevmeyen biriyle dene.** Ölçülecek şey: Buldok'un taşıma teklifi yeterince erken geliyor mu? Oyun kolu desteği World 3 için iyi olur ama denemeden sonraya kalabilir.
3. **Mağazada üç dünyayı da göster.** Tür değişimi sürpriz olursa kızdırır, vaat olursa satar. Parkuru IGTAP gibi değil, av ve masaüstü fikriyle tanıt; bu kitle kopyaya çok sert.
4. **İlk görüntüler:** ŞLAK ve Melez, sonra kapak kulesi, sonra masaüstü avı. Ağaç en sonda ya da hiç.
5. **Yapay zekâ açıklamasını şimdiden yaz.** "AI yok" deme. Taslak (yalnız doğruysa kullan): *"Bu oyunun kodu yapay zekâ yardımıyla yazıldı. Resimler, sesler ve müzikler bu kodun ürettiği içeriktir; resim üreten yapay zekâ kullanılmadı. Fikir, yön ve son karar bir insana ait."* Steam Destek'in koda dair cevabının ne demek olduğu [hâlâ tartışılıyor](https://www.reddit.com/r/IndieDev/comments/1yps99y/steam_support_appears_to_confirm_aigenerated_code/); emin olmak için kendi durumunu Steam'e sor.
6. **Çatal kart koyacaksan güç değil oynayış seçtirsin** ve geri alınabilsin. İlk rapordaki "o prestige boyunca kapanır" önerimi yumuşatıyorum: kilitli seçim bu kitlede "yanlış yaptım" korkusu yaratıyor.
7. **Süreyi mağazaya yaz, fiyatı düşük tut.** Bir geliştirici popüler olanları 5-8 dolar diye özetliyor; oyuncular "saat başına 1 dolar" diyor. Yaklaşık 2 saat için 3-5 dolar bana makul geliyor. Son sayı insan denemesindeki süreyle belli olsun.

## Değiştirme
- Basılı tutma, flaş/sarsıntı ayarları, JP SIFIRLA, her Boss'un ayrı hamlesi, geçilebilen filmler, albüm: hepsi oyuncuların istediği yönde.
- Sırf uzasın diye bekleme ya da tekrar ekleme.

## Sınırlar
- Reddit'te yazanlar sıkı oyunculardır, çoğunluğu temsil etmez. Beğeni sayısı doğruluk değildir.
- Türk başlıklarında (r/TurkOyunSektoru) görüş bölünmüş: kod yardımı daha çok kabul görüyor, özensiz çizim görmüyor. Örnek az.
- Shelldiver ve Fortune Mill için işe yarar olumsuz yorum az çıktı. Fortune Mill'e kızgınlığın çoğu geliştiricisine ve hatalara.
- Steam incelemeleri okunamadı: Steam istekleri geri çevirdi.
- World 3 ve film hakkındaki riskler tahmindir. Bunları yalnız gerçek oyuncu doğrular.
