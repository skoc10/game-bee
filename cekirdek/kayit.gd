class_name Kayit
extends RefCounted
## Kayıt dosyası: sürüm numaralı JSON. Önce geçici dosyaya yazılır, önceki kayıt yedek olarak kalır.

const SURUM := 1

static var klasor := "user://"    ## testler başka bir klasör verir


static func var_mi() -> bool:
	return not oku().is_empty()


static func yaz(durum: Dictionary) -> bool:
	DirAccess.make_dir_recursive_absolute(klasor)
	var dosya := FileAccess.open(klasor + "kayit.tmp", FileAccess.WRITE)
	if dosya == null:
		push_error("Kayıt yazılamadı: %s" % error_string(FileAccess.get_open_error()))
		return false
	dosya.store_string(JSON.stringify({"surum": SURUM, "durum": durum}, "\t"))
	dosya.close()
	var d := DirAccess.open(klasor)
	if d.file_exists("kayit.json"):
		d.rename("kayit.json", "kayit.yedek.json")
	return d.rename("kayit.tmp", "kayit.json") == OK


## Son kaydı, o bozuksa yedeği okur. İkisi de yoksa boş döner.
static func oku() -> Dictionary:
	for ad: String in ["kayit.json", "kayit.yedek.json"]:
		if not FileAccess.file_exists(klasor + ad):
			continue
		var json := JSON.new()
		if json.parse(FileAccess.get_file_as_string(klasor + ad)) != OK or not json.data is Dictionary:
			continue
		if int(json.data.get("surum", 0)) == SURUM and json.data.get("durum") is Dictionary:
			return Veri._tamsayi(json.data["durum"])
	return {}


static func sil() -> void:
	for ad: String in ["kayit.json", "kayit.yedek.json", "kayit.tmp"]:
		if FileAccess.file_exists(klasor + ad):
			DirAccess.remove_absolute(klasor + ad)
