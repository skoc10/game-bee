class_name AriBedeni
extends Node3D
## Arıların görünen bedeni: kanat çırpar, bacaklarını, başını ve silahını oynatır. Model ilk çocuğudur.
## Davranış betikleri yalnızca aşağıdaki duruş değerlerini verir; geçişler burada yumuşatılır.

const IZ_SAYDAMLIGI := [0.13, 0.07]
const UZAK := 13.0                  ## bundan uzaktaki arının tüyü seyrek çizilir
const SEYREK_KATMAN := 11

var cirpma := 17.0                  ## saniyedeki kanat çırpışı
var genlik := 0.55
var egim := 0.16                    ## + öne eğilir
var yatis := 0.0
var bas := Vector3.ZERO
var karin := 0.0                    ## + iğnesini öne kıvırır
var bacak := 0.0                    ## + bacaklarını öne toplar
var silah := Vector3.ZERO           ## mızrak ya da kılıcın kayması
var silah_don := Vector3.ZERO
var kalkan := Vector3.ZERO
var kalkan_don := Vector3.ZERO
var parlama := 0.0                  ## saldırı uyarısı: gözler parlar
var ezilme := 0.0                   ## vuruşta basılıp uzama
var takla := Vector3.ZERO           ## sersemken dönüş hızı
var hiz := 14.0                     ## duruşlara geçiş çabukluğu

static var _seyrekler := {}         # tüy ağı -> [seyrek MultiMesh, malzemesi]

var _model: Node3D
var _p := {}
var _kanatlar := []                 # her biri: [düğüm, taraf, gecikme]
var _bacaklar: Array[Node3D] = []
var _tuyler := []                   # her biri: [düğüm, sık MultiMesh]
var _gozler: MeshInstance3D
var _goz_isigi: StandardMaterial3D
var _duruslar := {}                 # silah ve kalkanın ilk yeri
var _zaman := randf() * 20.0
var _vurus := 0.0
var _itme := Vector3.ZERO
var _yazilan := Vector4.INF          # tüylere en son verilen savrulma ve vuruş
var _seyrek := false
var _donus := Vector3.ZERO


func _ready() -> void:
	_model = get_child(0)
	for d: Node3D in find_children("*", "Node3D", true, false):
		var ad := String(d.name)
		_p[ad] = d
		if d is MultiMeshInstance3D:
			_tuyler.append([d, (d as MultiMeshInstance3D).multimesh])
		if ad.begins_with("bacak_"):
			_bacaklar.append(d)
		if ad in ["mizrak", "kilic", "kalkan"]:
			_duruslar[ad] = d.transform
		if Cizici.sade and d is GeometryInstance3D:      # küçük parçaların gölgesi seçilmiyor
			if d is MultiMeshInstance3D and not ad.begins_with("kurk_polen"):
				Cizici.tuy_golgesi(d)
			elif d is MultiMeshInstance3D or ad.begins_with("bacak_") or ad in ["igne", "bas_goz"]:
				(d as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for ad: String in _p.keys():
		if ad.begins_with("kanat_") and _p[ad] is MeshInstance3D:
			_kanat_ekle(_p[ad])
	_gozler = _p.get("bas_goz")
	if _gozler:
		_goz_isigi = StandardMaterial3D.new()
		_goz_isigi.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_goz_isigi.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_goz_isigi.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_goz_isigi.grow = true
		_goz_isigi.grow_amount = 0.012


## Hızlı kanadın bulanıklığı: arkasından gelen iki soluk kopya.
func _kanat_ekle(kanat: MeshInstance3D) -> void:
	var taraf := 1.0 if String(kanat.name).ends_with("sol") else -1.0
	_kanatlar.append([kanat, taraf, 0.0])
	if not kanat.mesh.surface_get_material(0) is ShaderMaterial:
		return
	for i in IZ_SAYDAMLIGI.size():
		var iz: MeshInstance3D = kanat.duplicate()
		var zar: ShaderMaterial = kanat.mesh.surface_get_material(0).duplicate()
		zar.set_shader_parameter("saydam", IZ_SAYDAMLIGI[i])
		zar.set_shader_parameter("damar_renk", Color(0.75, 0.60, 0.42))
		iz.material_override = zar
		if Cizici.sade:
			zar.set_shader_parameter("solukluk", 0.70 - 0.25 * i)
			iz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		else:
			iz.transparency = 0.30 + 0.25 * i
		kanat.get_parent().add_child(iz)
		_kanatlar.append([iz, taraf, 0.010 * (i + 1)])


func parca(ad: String) -> Node3D:
	return _p.get(ad)


## Vuruş anında tüyler savrulur, beden basılıp uzar ve kısa süre ağarır.
func vuruldu(yon: Vector3, guc := 1.0) -> void:
	_vurus = 1.0
	ezilme = 0.34 * guc
	_itme = global_basis.inverse() * yon.normalized() * 1.6 * guc


func guncelle(dt: float, hareket: Vector3) -> void:
	_zaman += dt
	var k := 1.0 - exp(-hiz * dt)
	_vurus = maxf(0.0, _vurus - dt * 7.0)
	ezilme = lerpf(ezilme, 0.0, 1.0 - exp(-11.0 * dt))
	_itme = _itme.lerp(-(global_basis.orthonormalized().inverse() * hareket) * 0.10, 1.0 - exp(-6.0 * dt))
	# beden: gittiği yöne yatar, sersemken döner
	if takla != Vector3.ZERO:
		_donus += takla * dt
	else:
		_donus = Vector3(wrapf(_donus.x, -PI, PI), wrapf(_donus.y, -PI, PI), wrapf(_donus.z, -PI, PI)).lerp(Vector3.ZERO, 1.0 - exp(-9.0 * dt))
	var yerel := global_basis.orthonormalized().inverse() * hareket
	rotation.x = lerpf(rotation.x, egim + clampf(yerel.z * 0.07, -0.35, 0.40), k * 0.7) 
	rotation.z = lerpf(rotation.z, yatis + clampf(-yerel.x * 0.09, -0.45, 0.45) + sin(_zaman * 1.3) * 0.05, k * 0.7)
	_model.rotation = _donus
	var kup := Vector3(1.0 + ezilme, 1.0 - ezilme * 0.7, 1.0 + ezilme) if ezilme > 0.01 else Vector3.ONE
	_model.position.y = sin(_zaman * 2.4) * 0.035
	scale = kup
	for w: Array in _kanatlar:
		(w[0] as Node3D).rotation = Vector3(0.0, 0.0, w[1] * (0.12 + genlik * sin(TAU * cirpma * (_zaman - w[2]))))
	for ad: String in ["kurk_bas", "bas"]:
		if _p.has(ad):
			var b: Node3D = _p[ad]
			b.rotation = b.rotation.lerp(bas + Vector3(sin(_zaman * 1.9) * 0.05, sin(_zaman * 1.1) * 0.10, 0.0), k)
	for ad: String in ["kurk_karin", "karin"]:
		if _p.has(ad):
			var g: Node3D = _p[ad]
			g.rotation.x = lerpf(g.rotation.x, sin(_zaman * 2.3) * 0.07 - 0.03 + karin, k)
	for i in _bacaklar.size():
		_bacaklar[i].rotation.x = lerpf(_bacaklar[i].rotation.x, sin(_zaman * 2.1 + i * 1.3) * 0.09 - bacak, k)
	for ad: String in _duruslar:
		if not is_instance_valid(_p[ad]):
			continue
		var d: Node3D = _p[ad]
		var ilk: Transform3D = _duruslar[ad]
		var kayma := kalkan if ad == "kalkan" else silah
		var don := kalkan_don if ad == "kalkan" else silah_don
		d.position = d.position.lerp(ilk.origin + kayma, k)
		d.basis = d.basis.orthonormalized().slerp(Basis.from_euler(don) * ilk.basis.orthonormalized(), k).scaled(ilk.basis.get_scale())
	_isikla()


func _isikla() -> void:
	if _gozler:
		_gozler.material_overlay = _goz_isigi if parlama > 0.02 else null
		_goz_isigi.albedo_color = Color(1.9, 0.42, 0.08, parlama)
	var yeni := Vector4(_itme.x, _itme.y, _itme.z, _vurus)
	if yeni.distance_to(_yazilan) <= (0.004 if Cizici.sade else 0.0):
		return
	_yazilan = yeni
	for t: Array in _tuyler:
		var tuy: MultiMeshInstance3D = t[0]
		Cizici.deger_ver(tuy, "vurus", _vurus)
		Cizici.deger_ver(tuy, "savrul", _itme)


## Kameraya uzaklığa göre sık ya da seyrek tüye geçer.
func tuy_ayari(kamera: Vector3) -> void:
	var uzak := global_position.distance_to(kamera) > (UZAK - 1.0 if _seyrek else UZAK + 1.0)
	if uzak == _seyrek:
		return
	_seyrek = uzak
	_yazilan = Vector4.INF
	for t: Array in _tuyler:
		var tuy: MultiMeshInstance3D = t[0]
		var sik: MultiMesh = t[1]
		if uzak:
			var s := _seyrelt(sik)
			tuy.multimesh = s[0]
			tuy.material_override = s[1]
		else:
			tuy.multimesh = sik
			tuy.material_override = null


static func _seyrelt(sik: MultiMesh) -> Array:
	if not _seyrekler.has(sik):
		var az := MultiMesh.new()
		az.transform_format = MultiMesh.TRANSFORM_3D
		az.mesh = sik.mesh
		az.instance_count = SEYREK_KATMAN
		az.buffer = sik.buffer.slice(0, SEYREK_KATMAN * 12)
		var m: ShaderMaterial = sik.mesh.surface_get_material(0).duplicate()
		m.set_shader_parameter("katman", float(SEYREK_KATMAN))
		_seyrekler[sik] = [az, m]
	return _seyrekler[sik]
