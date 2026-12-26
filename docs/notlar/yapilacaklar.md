# Yapılacaklar

Ayrıntı notlarıdır; kurallar ve güncel durum AGENTS.md'dedir. Yeni bilgi gelince günlük gibi sona ekleme, ilgili satırı güncelle.

## Bekleyen denemeler

- İnsan zorluk denemesi üç dünyada da yapılmadı; bütün denge yalnız robotla ölçüldü. World 1'de önce ilk savaşa bak (`boss_max_hp` içindeki 2200).
- 5 kişilik oynatma denemesi yapılmadı; form: docs/oynatma_denemesi/izleme_formu.html.
- İnsan kulağı onayı bekleyen sesler: Görev 73'ün 8 sesi, World 3'ün 44 sesi, 4. katın 26 sesi, koku sahnesinin 7 sesi (Disket'in sesi, koklama).
- World 3'ün yeni halini kullanıcı 26.12.2026'da baştan sona oynadı, notları aşağıda "World 3" bölümünde. Kopya (Ctrl+C/V) ve kombolara hiç dokunmadı.

## World 1 ve 2

- Görev 73: Yapılmadı: SÜRÜM düğmesi ve 161 kartın sadeleşmesi, kırılma düğümleri, öbür Boss'ların yeni dövüşleri, notlardaki öbür mekanikler, insan denemesi. Yeni 8 sesi insan kulağı dinlemedi.
- World 2 elementleri, evrimleri ve kaynaşmaları: yeni ses yapılmadı (eskiler kullanılıyor), insan denemesi yapılmadı. Denge yalnız robotla ölçüldü.
- Görev 74: Yapılmadı: yeni ses (eskiler kullanılıyor), öbür Boss'lar (Hasan, Hamam, AGI, W2'nin beşi), insan denemesi.

## World 3

Kullanıcının oynama notları (26.12.2026), sırası onun verdiği sıradır. Genel hüküm: "kurtardık, eskiye göre çok çok iyi."

1. **Dev Madeni** Diş Madeni'nin yerine yazıldı (27.12.2026): kullanıcı "halen çok tırt, mantığını değiştir" dedi. Matkapla yüz, izini kapat, parçayı kopar. Kullanıcının denemesini ve 13 sesin kulak onayını bekliyor (yeni altısını `agy` dinledi, matkap mırıltısı onun uyarısıyla boğuklaştırıldı).
2. **İlk Boss:** kafasının tepesinde durunca dövüş bitiyor, çok basit. Baştan tasarlanacak (w3_boss.gd). Şu anki `HEAD_GAIN` 1.6 ve 3.4 sn'lik `RIDE` bu yüzden yetersiz.
3. **Parkur Salonu:** içerik az. Son parkurların mekanikleri (tablo, el, tuval, ray, DLL) baştan yavaş yavaş öğretilip bölümlere yayılacak.
4. **İndirme Gölü:** düz Stardew mantığı, çok basit, olay az. Oynanış ve olaylar geliştirilecek.
5. **Tempo:** gelişim çok hızlı. Sonra yavaşlatılacak.
6. **Görev (quest) sistemi:** aşağı inerken istenen şey ve miktarların (kat hedefi, basamak, kapı, kapak fiyatı) hepsi gözden geçirilecek.
7. **Kopya ve kombolar:** oyuncu hiç fark etmeden bitirdi, yani dikkat çekmiyor. Nasıl entegre edileceği düşünülüyor, karar verilmedi; sormadan yapma.
8. **Beğendiği, bozma:** Slop Poligonu'nun kaosu ve olayları ("baya sardı"). Koyun geliştirmesi bedelini okumadan alınca canını yaktı ama "sorun değil, mermi sektirebiliyoruz" dedi.

Yapıldı: müzede tablo ve eller Boşlukla da tutar ve tuşu yazar; Buldok oyun sürerken konuşmaz.


- İkinci kuyunun Boss'u yok: BAŞYAPIT `origin/duet`'te eski düzene göre yazılmış duruyor.
- Yeni katların kendi sesi yok (balık, tüfek, kazı, top, ocak); kullanıcı isterse yapılır.
- RAY yapıştırma kuralı yapılmadı.
- 44 + 26 ses iki yapay zekâya dinletildi (agy, codex); insan kulağı onayı bekliyor.
- docs/bekleyen_w3/ yalnız kaynak arşividir.
