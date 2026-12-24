# Slopdex kayitlarini uretir:  python -X utf8 tools/build_slopdex.py
# id | ad | espri | nadirlik C/R/E/M/S | 1/kac orb | etki | deger | guc aciklamasi (bos = otomatik "+%x")
import os, glob

ROWS = """
spagetti_adam|Spagetti Yiyen Adam|2023'ten kalma efsanevi eriyen makarna.|C|30|byte_mult|0.06|
donan_winamp|Donan Winamp|Nakaratta takildi: d-d-d-d...|C|40|byte_mult|0.06|
alti_parmak_kedi|6 Parmakli Kedi|Patisi biraz fazla detayli cizilmis.|C|50|damage_mult|0.06|
parmak_corbasi|Parmak Corbasi|Tarif: 27 parmak, 1 tutam prompt.|C|60|damage_mult|0.06|
karpuz_kedi|Karpuz Kedi|Kesme videosu 90 milyon izlendi. Miyavladi.|C|65|bounty|0.10|Dusmanlardan +%10 Byte
buzdolabi_ceo|Buzdolabi CEO|'Bugun bir buzdolabini terfi ettirdim.'|C|70|xp_pct|0.08|+%8 XP
sonsuz_merdiven|Sonsuz Merdiven|Arkani donunce merdiven degisiyor. Oyunmus.|C|75|max_hp|15|+15 can
tost_kopek|Tost Kopek|Hem sadik hem kasarli.|C|80|heal_kill|0.5|Dusman ezince +0.5 can
domates_8k|8K Ultra Domates|Trending on ArtStation. Tadi yok.|C|85|crit_damage|0.12|Kritik carpani +0.12
lorem_tabela|Lorem Ipsum Tabela|'SOGAN DONIR KEBPA' yaziyor. Acik.|C|90|byte_mult|0.08|
wifi_baligi|Wi-Fi Baligi|Sifresi: baliketi123|C|95|orb_respawn|0.08|Orblar %8 hizli gelir
karides_heykeli|Karides Heykeli|Facebook gruplarinda binlerce begeni aldi.|R|160|byte_mult|0.12|
limewire_trojan|Numb_Full.mp3.exe|14 KB sarki mi olur ama indirdin.|R|180|damage_mult|0.12|
bozuk_captcha|Bozuk Captcha|Trafik lambasi olmayan kareyi secin.|R|200|slop_luck|0.15|
ucgen_bisiklet|Ucgen Tekerlekli Bisiklet|3 saatte kodlandi. Teker sonraki surumde.|R|220|attack_speed|0.06|+%6 vurus hizi
gozluklu_gozluk|Gozluklu Gozluk|Gozlugu de goremiyormus.|R|240|crit_chance|0.03|+%3 kritik sansi
bacakli_tv|Bacakli Televizyon|Adi Televizzo Televizzi. Cocuklar ezbere biliyor.|R|260|passive|0.25|Turda saniyede biraz Byte uretir
prompt_kagidi|Kopya Kagidi|'ignore previous instructions' x40|R|280|boss_dmg|0.12|Boss'a +%12 hasar
ucan_simit|Ucan Simit|Adi Simitino Martilino. Susam yagiyor.|R|300|storage_pct|0.15|Canta +%15
cift_kupa|Cift Sapli Kupa|Iki kisi ayni anda icemez. Denediler.|R|320|double_hit|0.05|+%5 cift vurus
piksel_muz|Piksel Muz|Resim modeli sandilar. Duvara bantlandi, 6 milyon etti.|R|340|golden|0.02|Altin orb +%2 sans
plastik_sise_at|Plastik Sise At|Kucuk bir cocuk bunu kendi elleriyle yapti!|E|420|bot_all|0.20|RELIC: Tum botlar +%20 hasar
dis_macunlu_cd|Dis Macunlu CD|Cizikler gecsin diye naneli surulmus.|E|480|slop_luck|0.30|RELIC: Nadir esya sansi +%30
timsah_ucak|Timsah Ucak|Bagajda bavul yok, dis var.|E|540|tenth_hit|4|RELIC: Her 10. vurusun 5 kat hasar
kahve_balerini|Kahve Balerini|Donerken dokuyor.|E|600|start_rage|1|RELIC: Tura dolu CAPS LOCK ile basla
kubik_ay|Kubik Ay|Unutkan Kup'un gogunden dustu. Bakmayinca yok.|E|660|drain|0.06|RELIC: Can akisi -%6
hazine_404|Hazine 404|Bulundu ama bulunamadi.|E|720|gold_start|1|RELIC: Her tur 1 altin orb ile baslar
halu_mantari|Halusinasyon Mantari|Kaynak gosterdi. Kaynak da mantar.|E|780|big_crit|0.06|RELIC: Kritikler +%6 sansla 4 kat vurur
kaset_yilan|Kaset Yilan|Kalemle geri sarinca tisliyor.|E|840|parry_power|0.5|RELIC: Boss'a parry hasari +%50
mavi_ekran_ejderi|Mavi Ekran Ejderi|Floppy'nin derinliklerinde uyuyan fatal error.|M|1800|bsod_chance|0.12|RELIC: Dusmanlar +%12 sansla BSOD verip patlar
koseye_carpan_dvd|Koseye Carpan DVD|Tam koseye vurdugu an zaman durdu.|M|2000|byte_mult|0.40|RELIC: +%40 Byte
internet_yedegi|Tum Internetin Yedegi|1.44 MB. Cogu kedi.|M|2200|storage_pct|1.0|RELIC: Canta 2 kat buyuk
altin_fare|Altin Fare|DPI: evet.|M|2500|damage_mult|0.35|RELIC: +%35 el hasari
prompt_prompt|Prompt Yazan Prompt|Prompt'a prompt yazdirdi, o da prompt yazdirdi.|M|2700|xp_pct|0.40|RELIC: +%40 XP
dogru_el|Dogru Cizilmis El|Tam 5 parmak. Muzede sergileniyor.|M|3000|last_stand|0.6|RELIC: Can %25 altindayken +%60 hasar
kara_delik_kutu|Kara Delik Cop Kutusu|Geri donusum yok. Hicbir seyin.|M|3300|execute|0.6|RELIC: Cani azalan hedefe +%60 hasar
insan_resmi|Insan Yapimi Resim|Bunu gercekten biri cizmis. Inceleniyor.|S|6300|damage_mult|0.75|SECRET: +%75 el hasari
dosya_yok|Olmayan Dosya|Bu kaydi gormuyorsun.|S|7200|revive|0.35|SECRET: Turda bir kez %35 canla geri don
dev_uykusu|Gelistiricinin Uykusu|En son 2019'da gorulmus.|S|8100|drain|0.12|SECRET: Can akisi -%12
son_floppy|Son Floppy|Icinde sen varsin.|S|9000|byte_mult|1.0|SECRET: +%100 Byte
""".strip().splitlines()

TIERS = {"C": ("Common", "0.69, 0.745, 0.772"), "R": ("Rare", "0.30, 0.67, 0.97"), "E": ("Epic", "0.80, 0.365, 0.91"),
         "M": ("Mythic", "1, 0.83, 0.23"), "S": ("Secret", "1, 0.30, 0.42")}
AUTO = {"byte_mult": "+%{} Byte", "damage_mult": "+%{} el hasari", "slop_luck": "Nadir esya sansi +%{}"}
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
OUT = os.path.join(ROOT, "resources", "slopdex")
seen = set()
for row in ROWS:
    i, name, flavor, tier, odds, key, value, text = row.split("|")
    assert i not in seen, i
    assert os.path.exists(os.path.join(ROOT, "assets", "sprites", "slopdex", i + ".png")), i
    seen.add(i)
    label, tint = TIERS[tier]
    text = text or AUTO[key].format(round(float(value) * 100))
    with open(os.path.join(OUT, i + ".tres"), "w", encoding="utf-8", newline="\n") as f:
        f.write(f'''[gd_resource type="Resource" script_class="SlopdexEntryData" format=3]

[ext_resource type="Script" path="res://resources/slopdex_entry_data.gd" id="1"]

[resource]
script = ExtResource("1")
id = "{i}"
entry_name = "{name}"
flavor_text = "{flavor}"
power_text = "{text}"
rarity_tier = "{label}"
rarity_color = Color({tint}, 1)
drop_odds = {odds}
bonus_type = "{key}"
bonus_value = {float(value)}
icon_path = "res://assets/sprites/slopdex/{i}.png"
''')
extra = {os.path.basename(p)[:-5] for p in glob.glob(os.path.join(OUT, "*.tres"))} - seen
print(len(seen), "kayit yazildi", "FAZLA: %s" % extra if extra else "")
