extends GutTest
## Sesler: kodda adı geçen her ses vardır, döngüler çıt sesi olmadan başa bağlanır.


## Bütün oyun betiklerini dolaşır.
func _betikler(klasor: String, liste: PackedStringArray) -> PackedStringArray:
	for d in DirAccess.get_directories_at(klasor):
		if d not in ["addons", "test", ".godot", "blender", "cikti"]:
			_betikler(klasor.path_join(d), liste)
	for d in DirAccess.get_files_at(klasor):
		if d.ends_with(".gd"):
			liste.append(klasor.path_join(d))
	return liste


func test_adi_gecen_her_ses_var() -> void:
	var arama := RegEx.create_from_string("Ses\\.(cal|dongu|ortam|ozel_muzik|mekan_muzigi)\\((.*)")
	var ad := RegEx.create_from_string("\"([a-z_0-9]+)\"")
	var sayi := 0
	for yol in _betikler("res://", []):
		for satir in FileAccess.get_file_as_string(yol).split("\n"):
			var m := arama.search(satir)
			if m == null or satir.strip_edges().begins_with("#"):
				continue
			for a in ad.search_all(m.get_string(2)):
				var isim := a.get_string(1)
				if m.get_string(1) in ["ozel_muzik", "mekan_muzigi"]:
					isim = "muzik_" + isim
				elif isim in ["para_", "agir"]:
					continue
				sayi += 1
				assert_not_null(Ses.dosya(isim), "%s: '%s' sesi yok (%s)" % [yol.get_file(), isim, satir.strip_edges()])
	assert_gt(sayi, 30)


func test_donguler_basa_kusursuz_baglanir() -> void:
	for ad: String in ["vizilti", "ruzgar", "muzik_kovan", "muzik_kamp", "muzik_dovus"]:
		var akis: AudioStreamOggVorbis = Ses._dongule(Ses.dosya(ad))
		var uzunluk := int(round(akis.get_length() * 44100.0)) - Ses.EK
		var c := akis.instantiate_playback()
		c.start((uzunluk - 8000) / 44100.0)
		var ornek := c.mix_audio(1.0, 16000)
		assert_eq(ornek.size(), 16000, ad)
		var farklar := []
		for i in range(1, ornek.size()):
			farklar.append(absf(ornek[i].x - ornek[i - 1].x))
		var dikis: float = farklar.slice(7600, 8400).max()
		farklar.sort()
		assert_lt(dikis, farklar[int(farklar.size() * 0.995)] * 3.0 + 0.004, ad + " döngüsünde sıçrama var")
