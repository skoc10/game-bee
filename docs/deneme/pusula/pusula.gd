extends SceneTree

const YERLER := {
	"magara": ["Mağara"],
	"karakol": ["Karakol"],
	"maden": ["Maden", "Madenler"],
	"demirci": ["Demirci", "Demirci Masası"],
	"cicek_adam": ["Çiçek Adam", "Satıcı"],
	"kameraman": ["Kameraman", "Kameran"],
	"kovan": ["Dev Kovan", "Kovan", "Arı Kovanı"],
	"vaha": ["Kuru Vaha", "Vaha"],
	"vadi": ["Fırtına Vadisi", "Vadi"],
}

static func sade(s: String) -> String:
	var t := s.strip_edges()
	for cift in [["İ","i"],["I","i"],["ı","i"],["Ğ","g"],["ğ","g"],["Ü","u"],["ü","u"],["Ş","s"],["ş","s"],["Ö","o"],["ö","o"],["Ç","c"],["ç","c"]]:
		t = t.replace(cift[0], cift[1])
	return t.to_lower()

static func bul(sorgu: String) -> Array:
	var q := sade(sorgu)
	var en_iyi := ""
	var puan := 0.0
	for id in YERLER:
		for ad in YERLER[id]:
			var a := sade(ad)
			var p := 1.0 if a == q else a.similarity(q)
			if q.length() >= 3 and a.begins_with(q): p = maxf(p, 0.9)
			if p > puan:
				puan = p
				en_iyi = id
	return [en_iyi, snappedf(puan, 0.01)]

func _init() -> void:
	print("== motorun kendi to_lower() davranışı")
	for s in ["KARAKOL", "MAĞARA", "İĞNE", "IŞIK", "DEMİRCİ"]:
		var l: String = s.to_lower()
		print("  %s -> %s  (uzunluk %d -> %d)" % [s, l, s.length(), l.length()])
	print("  'DEMİRCİ'.to_lower() == 'demirci' ? ", "DEMİRCİ".to_lower() == "demirci")
	print("  'IŞIK'.to_lower() == 'ışık' ? ", "IŞIK".to_lower() == "ışık")
	print("== sadeleştirme + benzerlik")
	for s in ["karakol","KARAKOL","karakola","karkol","krakol","karakl","magara","MAĞARA","mağra","maara","demirci","DEMİRCİ","demırcı","çiçek adam","cicek","çiçekadam","kovan","dev kovan","arı kovanı","maden","madn","kameran","kamera","vaha","vadi","fırtına","prenses","asdf","zürafa","okul"]:
		var r := bul(s)
		print("  %-12s -> %-11s %.2f" % [s, r[0], r[1]])
	quit()
