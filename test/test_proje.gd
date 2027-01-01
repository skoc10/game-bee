extends GutTest
## Proje ayarları, tuşlar ve model-malzeme eşleşmesi.

const TUSLAR := ["ileri", "geri", "sola", "saga", "zipla", "siyril", "vurus", "nisan", "etkiles", "silah_1", "silah_2",
	"silah_3", "silah_4", "ozel_guc", "bopcu", "tekme", "mesale", "pet", "pusula", "canta", "nektar", "duraklat"]


func test_butun_tuslar_tanimli_ve_cakismiyor() -> void:
	var kullanilan := {}
	for ad: String in TUSLAR:
		assert_true(InputMap.has_action(ad), "%s tuşu tanımlı olmalı" % ad)
		for olay in InputMap.action_get_events(ad):
			var kod := "fare%d" % olay.button_index if olay is InputEventMouseButton else "tus%d" % olay.physical_keycode
			assert_false(kullanilan.has(kod), "%s ile %s aynı tuşta" % [ad, kullanilan.get(kod, "")])
			kullanilan[kod] = ad


func test_mac_keskin_olceklemeyi_kullanir() -> void:
	assert_eq(ProjectSettings.get_setting("rendering/scaling_3d/mode.macos"), Viewport.SCALING_3D_MODE_METALFX_TEMPORAL)


func test_her_model_malzemesi_projedeki_dosyadan_gelir() -> void:
	for dosya in ResourceLoader.list_directory("res://model"):
		if not dosya.ends_with(".glb"):
			continue
		var model: Node = (load("res://model/" + dosya) as PackedScene).instantiate()
		for n in model.find_children("*", "GeometryInstance3D", true, false):
			var ag: Mesh = n.multimesh.mesh if n is MultiMeshInstance3D else n.mesh
			for y in ag.get_surface_count():
				assert_string_starts_with(ag.surface_get_material(y).resource_path, "res://malzeme/", "%s / %s" % [dosya, n.name])
		model.free()


## Hazır modellerin camına (mercek, ampul, saat) arac/model_aktar.gd bizim camımızı verir. Godot o betik değişince modelleri
## yenilemez: bu test düşerse .godot/imported içindeki modelleri silip projeyi yeniden içe aktarın.
func test_hazir_modellerin_cami_projedeki_dosyadan_gelir() -> void:
	var camli := 0
	for dosya in ResourceLoader.list_directory("res://model/hazir"):
		if not dosya.ends_with(".gltf"):
			continue
		var model: Node = (load("res://model/hazir/" + dosya) as PackedScene).instantiate()
		for n: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			for y in n.mesh.get_surface_count():
				var m := n.mesh.surface_get_material(y)
				if m.resource_path in ["res://malzeme/mercek.tres", "res://malzeme/cam_ince.tres"]:
					camli += 1
				else:
					var ad := m.resource_name.to_lower()
					assert_false(ad.contains("glass") or ad.contains("lens") and not ad.contains("body"), "%s: %s bayat" % [dosya, ad])
		model.free()
	assert_gt(camli, 0, "camlı model bulunmalı")


## Atlanan malzeme ya da model, ilk göründüğü anda oyunu takar.
func test_ilk_acilis_hazirligi_hicbir_dosyayi_atlamaz() -> void:
	assert_eq(ProjectSettings.get_setting("application/run/main_scene"), "res://arayuz/hazirlik.tscn")
	var hazirlik: Node = load("res://arayuz/hazirlik.gd").new()
	var isler: Array[String] = hazirlik._isler()
	for k: Array in [["res://malzeme", "tres"], ["res://model", "glb"], ["res://model/hazir", "gltf"]]:
		for dosya in DirAccess.get_files_at(k[0]):
			if dosya.get_extension() == k[1]:
				assert_eq(isler.count("%s/%s" % [k[0], dosya]), 1, "%s bir kez hazırlanmalı" % dosya)
	hazirlik.free()


func test_tuyler_katmanli_cizilir() -> void:
	var model: Node = (load("res://model/ari.glb") as PackedScene).instantiate()
	for ad: String in ["kurk_gogus", "kurk_karin", "kurk_bas"]:
		var parca := model.find_child(ad) as MultiMeshInstance3D
		assert_not_null(parca, "%s katmanlı olmalı" % ad)
		assert_eq(parca.multimesh.buffer.size(), parca.multimesh.instance_count * 12)
	model.free()


## Her tarifin malzemesi en geç o bölümde bulunabilmeli: arılardan, sandıklardan, damarlardan ya da boss'tan.
func test_tariflerin_malzemesi_zamaninda_bulunur() -> void:
	var ilk := {"komur": 2, "demir": 1}                  # damarlar (Mağara, Maden) ve şövalyeler
	for tur: String in Veri.al("arilar"):
		for ad: String in Veri.al("arilar")[tur].dusen:
			ilk[ad] = mini(ilk.get(ad, 9), 1)
	for bolum: String in Veri.al("sandiklar").malzeme:
		for ad: String in Veri.al("sandiklar").malzeme[bolum]:
			ilk[ad] = mini(ilk.get(ad, 9), int(bolum))
	var gorevler := {}
	for g: Dictionary in Veri.al("gorevler").sira:
		gorevler[g.kimlik] = int(g.bolum)
	var yenen := {"para_arisi_son": "karakol1", "komur_arisi": "komur", "demir_arisi": "demir", "bal_arisi": "karakol2", "kum_arisi": "kumari"}
	for tur: String in yenen:
		ilk[Veri.al("bosslar")[tur].oz] = gorevler[yenen[tur]]
	for ad: String in Veri.al("tarifler"):
		var t: Dictionary = Veri.al("tarifler")[ad]
		for m: String in t.malzeme:
			assert_true(Veri.al("esyalar").has(m), "%s eşya listesinde olmalı" % m)
			assert_lte(ilk.get(m, 99), int(t.bolum), "%s için %s o bölümde bulunmalı" % [ad, m])
