@tool
extends EditorScenePostImport
## GLB dosyaları içe aktarılırken çalışır (proje ayarlarında varsayılan olarak seçilidir).
## Her yüzeye, Blender'daki malzeme adıyla aynı adı taşıyan malzeme/<ad>.tres dosyasını verir
## ve tüylü parçaları üst üste binen katmanlara çevirir.

const TUYLU := ["kurk", "karin", "polen"]
## Yerinden kımıldamayan modeller. Dolaylı ışığı (SDFGI) yalnızca bunlar yansıtır; gerisi iz bırakırdı.
const DURAN := ["para", "dugme", "kibrit", "kovan"]


func _post_import(sahne: Node) -> Object:
	var duran := get_source_file().get_file().get_basename() in DURAN
	for parca: MeshInstance3D in sahne.find_children("*", "MeshInstance3D", true, false):
		if not duran:
			parca.gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC
		for yuzey in parca.mesh.get_surface_count():
			var ad := parca.mesh.surface_get_material(yuzey).resource_name
			var yol := "res://malzeme/%s.tres" % ad
			if not ResourceLoader.exists(yol):
				push_error("%s: '%s' malzemesi yok, %s dosyasını oluştur" % [get_source_file(), ad, yol])
				continue
			parca.mesh.surface_set_material(yuzey, load(yol))
			if ad == "kanat":
				parca.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if ad in TUYLU:
				_tuylendir(parca, load(yol), sahne)
	return sahne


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
