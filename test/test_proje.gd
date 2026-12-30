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


func test_tuyler_katmanli_cizilir() -> void:
	var model: Node = (load("res://model/ari.glb") as PackedScene).instantiate()
	for ad: String in ["kurk_gogus", "kurk_karin", "kurk_bas"]:
		var parca := model.find_child(ad) as MultiMeshInstance3D
		assert_not_null(parca, "%s katmanlı olmalı" % ad)
		assert_eq(parca.multimesh.buffer.size(), parca.multimesh.instance_count * 12)
	model.free()
