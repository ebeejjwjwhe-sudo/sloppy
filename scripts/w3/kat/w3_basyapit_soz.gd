extends RefCounted
## BAŞYAPIT'ın lafları. Üç form üç ruh hali: kibirli küratör, kıskanç, tamamen delirmiş. Son formda harfler karışır (W3BossSoz.mangle).
## Anahtarlar: basla, saldiri, caldin (kopyası geri alındı), ezber (aynı şekil üst üste), vurdu, sersem, form (çerçevesi kırılırken), son.

const LINES: Array[Dictionary] = [
	{
		"basla": ["Sergime hoş geldin. Ellerini cebine koy."],
		"saldiri": ["Bunu ben yaptım. Üç saniyede.", "Altı parmak bir tercihtir.", "Senin çizimlerin mi? Tanımıyorum. Hepsi imzalı.", "Kaç beğenin var? Hiç mi? Tahmin etmiştim.", "Çiz, çiz. Malzeme lazım."],
		"caldin": ["O artık benim tarzım!", "İmzama dokunma!", "Telif diye bir şey yok ki."],
		"ezber": ["Bunu ezberledim.", "Yine mi aynısı? Gözüm kapalı yaparım."],
		"vurdu": ["Eleştiri bu kadar.", "Soyut oldun.", "Bunu da sergiye koyalım."],
		"sersem": ["Bir dakika. Işık kötüydü.", "Hangi katmandayım ben?"],
		"form": ["Çerçeve on sekiz ayardı!"],
	},
	{
		"basla": ["Ben de çizebilirim. BEN DE ÇİZEBİLİRİM."],
		"saldiri": ["Nasıl yapıyorsun onu? Göster. GÖSTER.", "Beş parmak. Kim beş parmak çizer ki?", "Hepsi benim. Bu da benim. O da.", "Neden seninki canlı duruyor?", "Bakma. Daha bitmedi. Bakma."],
		"caldin": ["Geri ver! Onu sevmiştim!", "Hayır, o en iyisiydi!", "Bensiz o sadece bir çizgi!"],
		"ezber": ["Bunu biliyorum. Bunu biliyorum!", "Kolay. Kolay olanı ver bana."],
		"vurdu": ["Gördün mü? Ben de sanatçıyım!", "Bunu ben çizdim! Ben!"],
		"sersem": ["Boyam... akıyor.", "Elim niye titriyor?"],
		"form": ["Dur, altında ne var bakma!"],
	},
	{
		"basla": ["SON HALİ BU GERÇEK SON HALİ BU"],
		"saldiri": ["BEN SENİM SEN BENSİN BEN SENİM", "GERİ AL GERİ AL GERİ AL", "BOŞ SAYFA İSTEMİYORUM", "ÇİZ BANA NE OLUR ÇİZ", "SON SON SON SON SON", "PARMAK PARMAK PARMAK PARMAK"],
		"caldin": ["BENDE BİR ŞEY KALMADI", "ONU DA MI ONU DA MI"],
		"ezber": ["BİLİYORUM BİLİYORUM BİLİYORUM", "AYNI AYNI AYNI"],
		"vurdu": ["BEĞENDİN Mİ BEĞENDİN Mİ", "BEĞEN BEĞEN BEĞEN"],
		"sersem": ["b-ben hiç... çizmedim ki"],
		"form": ["..."],
		"son": ["Hepsi seninmiş. Ben sadece imza atmayı biliyordum. Al. Sen at."],
	},
]


static func pick(kind: String, page: int) -> String:
	var list: Array = LINES[page][kind]
	return list[randi() % list.size()]
