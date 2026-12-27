extends RefCounted
## OTOMATİK DÜZELTME'nin lafları. Üç form üç ruh hali: tatlı dilli hoca, bağıran editör, çökmüş sözlük (harfleri W3BossSoz.mangle karıştırır).
## Anahtarlar: basla, saldiri, duzeldi (oyuncu kelimeyi çevirdi), geri (editör geri çevirdi), deyim, vurdu, sersem, form, son.

const LINES: Array[Dictionary] = [
	{
		"basla": ["Merhaba canım. Bunu mu demek istedin?"],
		"saldiri": ["Taş demek istedin. Al sana taş.", "Defterini çıkar. Kafanı da.", "Sormadan düzelttim. Teşekküre gerek yok.", "Ben yardım ediyorum. Kaçma.", "Seni seviyorum. Seni sevmiyorum. Hangisiydi?"],
		"duzeldi": ["O kelime öyle yazılmaz!", "Ben ona taş demiştim!", "Kim izin verdi?"],
		"geri": ["Düzelttim."],
		"deyim": ["Deyim mi? Onlar bende yok!"],
		"vurdu": ["Yanlışın altını çizdim.", "Sıfır. Ama sevgiyle."],
		"sersem": ["Bir saniye. Harfler oynuyor."],
		"form": ["Yakamdaki harfe dokunma!"],
	},
	{
		"basla": ["KOCA mı? Peki. Artık kocayım."],
		"saldiri": ["Bu cümle çöp. Sen de çöp.", "Kırmızı kalemim bitmez!", "Baştan yaz. Baştan. BAŞTAN.", "Virgül nerede? VİRGÜL NEREDE?", "Bunu kim yazdı? Ayağa kalksın."],
		"duzeldi": ["Benim düzelttiğimi düzeltme!", "Geri al onu!", "O kelimeye ben baktım!"],
		"geri": ["Düzelttim. Yine.", "Olmamış. Ben düzelttim.", "Son hali BENİM halim."],
		"deyim": ["Deyimlere param yetmedi!"],
		"vurdu": ["Üstünü çizdim!", "Yayından kaldırıldın!"],
		"sersem": ["Kalemim... kalemimi kırdın.", "Hangi baskıdayım ben?"],
		"form": ["Dur. O harfler beni tutuyor!"],
	},
	{
		"basla": ["KELİMELER DÖKÜLÜYOR TUT TUT TUT"],
		"saldiri": ["BUNU MU DEMEK İSTEDİN BUNU MU BUNU MU", "MİDEM ALFABE", "SEN MİSKETSİN HEP MİSKETTİN", "A A A A A B", "SONUÇ BULUNAMADI SEN BULUNAMADIN", "DİSKET DİYE BİR ŞEY YOK"],
		"duzeldi": ["O HARF BENİMDİ", "KELİMEM KELİMEM KELİMEM"],
		"geri": ["DÜZELTTİM DÜZLETTİM DÜZTELTİM"],
		"deyim": ["İKİ KELİME YAN YANA OLAMAZ"],
		"vurdu": ["BULDUM SENİ BULDUM", "HATA HATA HATA"],
		"sersem": ["b-ben... ne demek istemiştim"],
		"form": ["..."],
		"son": ["Bir cümlem kaldı. Doğru yazdım. Değil mi?"],
	},
]


static func pick(kind: String, page: int) -> String:
	var list: Array = LINES[page][kind]
	return list[randi() % list.size()]
