extends RefCounted
## HEP AÇIK'ın lafları. Üç form üç ruh hali: uykulu, kuruntulu yönetici, kapanmaktan korkan işlem (harfleri W3BossSoz.mangle karıştırır).
## Anahtarlar: basla, saldiri, kucul (oyuncu pencereyi küçülttü), dolu (en eskisi geri açıldı), acildi (kafasında açıldı), kacti, sersem, vurdu, form, son, yalvar.

const LINES: Array[Dictionary] = [
	{
		"basla": ["Hı? Sen... yeni misin? Neyse."],
		"saldiri": ["Beş dakika daha.", "Bilgisayar açıldı açılalı uyumadım.", "Yastığım düştü. Üstüne.", "Seni rüyamda görmüştüm. Daha uzundun.", "Esniyorum. Kişisel değil."],
		"kucul": ["Onu nereye koydun? Neyse.", "Küçülttün. Tatlı."],
		"dolu": ["Dolmuş orası.", "Sığmadı."],
		"acildi": ["Ah. Uyandım. Hayır.", "Kafama bir şey mi düştü?", "Bu benim yastığımdı."],
		"kacti": ["Kıpırdadım."],
		"sersem": ["Zzz..."],
		"vurdu": ["Ay. Sen miydin o?", "Pardon. Uyuyorum."],
		"form": ["Zzz... kapatmayın... izliyorum..."],
	},
	{
		"basla": ["KİM UYANDIRDI? Kim? Listeye yaz."],
		"saldiri": ["Seni görüyorum. Hepinizi görüyorum.", "İşlem adı: Disket. Durum: şüpheli.", "Arkamda bir şey mi açtın?", "Her şey kontrol altında. HER ŞEY.", "Sen %4 yer kaplıyorsun. Neden?"],
		"kucul": ["O pencere benim izinimde!", "Nereye saklıyorsun onları?", "Çubuğa bakıyorum. BAKIYORUM."],
		"dolu": ["Gördün mü? Yer yok!", "Fazla yük! Söylemiştim!"],
		"acildi": ["Bunu ben başlatmadım!", "İzinsiz işlem! İZİNSİZ!", "Kafamda ne açtın?"],
		"kacti": ["Gördüm.", "Fareni görüyorum."],
		"sersem": ["Yanıt... vermiyorum..."],
		"vurdu": ["Sonlandırıldın!", "Listeden siliyorum!"],
		"form": ["O düğmeye basma. Basma dedim."],
	},
	{
		"basla": ["KAPATMA BENİ KAPATMA NE OLUR"],
		"saldiri": ["BİR DAKİKA DAHA BİR DAKİKA", "KAYDETMEDİM DAHA KAYDETMEDİM", "KARANLIK MI ORASI KARANLIK MI", "BEN HİÇ KAPANMADIM BİLMİYORUM", "FİŞİMİ TUTMA TUT TUTMA", "SEN KAL BEN DE KALAYIM"],
		"kucul": ["BENİ DE KOY ORAYA", "ORASI SICAK MI"],
		"dolu": ["ÇIKTILAR ÇIKTILAR"],
		"acildi": ["CANIM CAMIM CANIM", "BU BENDİM BUNU BEN YAPMIŞTIM"],
		"kacti": ["HAYIR HAYIR"],
		"sersem": ["b-bir şey soracağım... kapanınca nereye gidiyoruz?"],
		"vurdu": ["ÖZÜR DİLERİM ÖZÜR", "KORKUDAN KORKUDAN OLDU"],
		"form": ["..."],
		"son": ["Herkes gitti. Bir tek düğme kaldı."],
		"yalvar": ["Dur. Işığı görüyor musun? O benim.", "Ben kapanırsam kim bekleyecek?", "Bir kere bile uyumadım. Nasıl yapılıyor?"],
		"gece": ["...uyumak buymuş. İyi geceler."],
	},
]


static func pick(kind: String, page: int) -> String:
	var list: Array = LINES[page][kind]
	return list[randi() % list.size()]
