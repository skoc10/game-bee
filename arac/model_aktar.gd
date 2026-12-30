@tool
extends EditorScenePostImport
## GLB dosyaları içe aktarılırken çalışır (proje ayarlarında varsayılan olarak seçilidir).
## Her yüzeye, Blender'daki malzeme adıyla aynı adı taşıyan malzeme/<ad>.tres dosyasını verir
## ve tüylü parçaları üst üste binen katmanlara çevirir.

##
## Hazır modeller (model/hazir/) kendi malzemeleriyle gelir. Hepsi hareketli sayılır: dolaylı ışığı (SDFGI)
## yalnızca Mekan.koy() ile yere konanlar yansıtır, hareket eden bir model orada iz bırakırdı.

const TUYLU := ["kurk", "kurk_dev", "karin", "polen"]


func _post_import(sahne: Node) -> Object:
	var hazir := get_source_file().contains("/hazir/")
	for parca: MeshInstance3D in sahne.find_children("*", "MeshInstance3D", true, false):
		parca.gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC
		if hazir:
			_camlari_ac(parca)
			continue
		for yuzey in parca.mesh.get_surface_count():
			var ad := parca.mesh.surface_get_material(yuzey).resource_name
			var yol := "res://malzeme/%s.tres" % ad
			if not ResourceLoader.exists(yol):
				push_error("%s: '%s' malzemesi yok, %s dosyasını oluştur" % [get_source_file(), ad, yol])
				continue
			parca.mesh.surface_set_material(yuzey, load(yol))
			if ad.begins_with("kanat"):
				parca.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if ad in TUYLU:
				_tuylendir(parca, load(yol), sahne)
	return sahne


## Hazır modellerde cam olan yüzeyler (ampul, saat camı, mercek) kendi cam malzememizi alır.
func _camlari_ac(parca: MeshInstance3D) -> void:
	for yuzey in parca.mesh.get_surface_count():
		var ad := parca.mesh.surface_get_material(yuzey).resource_name.to_lower()
		if ad.contains("glass") or ad.contains("lens") and not ad.contains("body"):
			parca.mesh.surface_set_material(yuzey, load("res://malzeme/mercek.tres" if ad.contains("lens") else "res://malzeme/cam_ince.tres"))


## Parçayı, her kopyası bir tüy katmanı olan MultiMesh ile değiştirir.
## Katmanın yüksekliğini kurk.gdshader kopya numarasından (INSTANCE_ID) bulur.
func _tuylendir(parca: MeshInstance3D, malzeme: ShaderMaterial, sahne: Node) -> void:
	var katman := int(malzeme.get_shader_parameter("katman"))
	var yerler := PackedFloat32Array()
	for i in katman:
		yerler.append_array([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0])
	var katmanlar := MultiMesh.new()
	katmanlar.transform_format = MultiMesh.TRANSFORM_3D
	katmanlar.mesh = parca.mesh
	katmanlar.instance_count = katman
	katmanlar.buffer = yerler
	var tuylu := MultiMeshInstance3D.new()
	tuylu.multimesh = katmanlar
	tuylu.transform = parca.transform
	tuylu.gi_mode = parca.gi_mode
	tuylu.extra_cull_margin = 0.2
	var ad := parca.name
	parca.replace_by(tuylu)
	tuylu.name = ad
	tuylu.owner = sahne
	parca.free()
