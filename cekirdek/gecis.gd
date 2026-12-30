extends Node
## Mekânlar arası geçiş: ekran kararır, yeni sahne arka planda yüklenir, kahraman girişe konur.

var giris := "Baslangic"        ## yeni mekânda kahramanın duracağı işaret
var gecerken := false


func git(mekan: String, isaret := "Baslangic", kapanis := 0.6) -> void:
	if gecerken:
		return
	gecerken = true
	giris = isaret
	if Dovus.kahraman:
		Dovus.kahraman.kilitle()
	await Ekran.karart(kapanis)
	await _sahne_ac(Veri.al("mekanlar")[mekan].sahne)


## Ana menüye döner; son fotoğraftan sonrası kaydedilmez.
func menuye() -> void:
	if gecerken:
		return
	gecerken = true
	await Ekran.karart(0.6)
	await _sahne_ac("res://arayuz/acilis.tscn")


func _sahne_ac(yol: String) -> void:
	ResourceLoader.load_threaded_request(yol)
	while ResourceLoader.load_threaded_get_status(yol) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
	var sahne: PackedScene = ResourceLoader.load_threaded_get(yol)
	Dovus.temizle()
	Efekt.temizle()
	Ses.ozel_muzik("")
	get_tree().change_scene_to_packed(sahne)
	await get_tree().scene_changed
	for i in 3:
		await get_tree().process_frame
	gecerken = false
	Ekran.ac(0.8)


## Canı biten oyuncu son fotoğrafın yanında uyanır; topladıkları kaybolmaz.
func yeniden_dog() -> void:
	Oyun.can = Oyun.en_cok_can()
	Oyun.degisti.emit()
	await git(Oyun.mekan, Oyun.giris, 0.9)
