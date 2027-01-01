class_name Cizici
## Oyunu çizen yöntemler arasındaki farklar. Masaüstü sürümü Forward+ ile, tarayıcıdaki sürüm Compatibility (WebGL 2)
## ile çizilir; ikincisinde olmayan özelliklerin karşılıkları buradan kurulur.

static var sade := RenderingServer.get_current_rendering_method() == "gl_compatibility"
static var bekliyor := false            ## perde kapalı, görüntü hazırlanıyor: Efekt o sırada oyunun saatini durdurur

static var _hayaller := {}
static var _golgelik: StandardMaterial3D


## Nesneye özel gölgelendirici değeri verir. Tarayıcıdaki çizici böyle değerlere yalnızca 64 nesnelik yer ayırıyor:
## orada nesne, malzemesinin kendine ait bir kopyasını taşır.
static func deger_ver(g: GeometryInstance3D, ad: StringName, deger: Variant) -> void:
	if not sade:
		g.set_instance_shader_parameter(ad, deger)
		return
	if g.material_override or g is MultiMeshInstance3D:
		var m := g.material_override
		if m == null:
			m = (g as MultiMeshInstance3D).multimesh.mesh.surface_get_material(0)
		if m is ShaderMaterial:
			g.material_override = _kendi(g, m)
			(g.material_override as ShaderMaterial).set_shader_parameter(ad, deger)
		return
	for i in (g as MeshInstance3D).mesh.get_surface_count():
		var m := (g as MeshInstance3D).get_active_material(i) as ShaderMaterial
		if m and "ORNEK " in m.shader.code:
			m = _kendi(g, m)
			(g as MeshInstance3D).set_surface_override_material(i, m)
			m.set_shader_parameter(ad, deger)


## Nesneyi saydamlaştırır: 0 görünür, 1 görünmez. Tarayıcıdaki çizicide nesne saydamlığı yoktur; yarıdan sonra her yüzey
## kendi renginde bir hayale döner.
static func saydamlik(g: GeometryInstance3D, x: float) -> void:
	if not sade:
		g.transparency = x
		return
	var yuzlu := g as MeshInstance3D
	if x >= 0.5 and not g.has_meta("katman"):
		g.set_meta("katman", g.layers)
		g.set_meta("asil", g.material_override)
		g.set_meta("yuzler", range(yuzlu.mesh.get_surface_count()).map(yuzlu.get_surface_override_material) if yuzlu and yuzlu.mesh else [])
	elif x < 0.5 and g.has_meta("katman"):
		g.layers = g.get_meta("katman")
		g.material_override = g.get_meta("asil")
		var yuzler: Array = g.get_meta("yuzler")
		for i in yuzler.size():
			yuzlu.set_surface_override_material(i, yuzler[i])
		for ad: String in ["katman", "asil", "yuzler"]:
			g.remove_meta(ad)
	if x < 0.5:
		return
	g.layers = 0 if x > 0.95 else int(g.get_meta("katman"))
	var asil: Material = g.get_meta("asil")
	if asil or not yuzlu:
		g.material_override = _hayal(asil, 1.0 - x)
		return
	g.material_override = null
	var yuzler: Array = g.get_meta("yuzler")
	for i in yuzler.size():
		yuzlu.set_surface_override_material(i, _hayal(yuzler[i] if yuzler[i] else yuzlu.mesh.surface_get_material(i), 1.0 - x))


## Malzemenin saydam, sade karşılığı: yalnızca rengi ve dokusu. Alev gibi ışık ekleyenler olduğu gibi kalır.
static func _hayal(m: Material, a: float) -> Material:
	if m is ShaderMaterial and "blend_add" in (m as ShaderMaterial).shader.code:
		return m
	var renk := Color(0.42, 0.34, 0.30)
	var doku: Texture2D = null
	if m is BaseMaterial3D:
		renk = (m as BaseMaterial3D).albedo_color
		doku = (m as BaseMaterial3D).albedo_texture
	elif m is ShaderMaterial and (m as ShaderMaterial).get_shader_parameter("renk") is Color:
		renk = (m as ShaderMaterial).get_shader_parameter("renk")
	var ad := [renk, doku, snappedf(a, 0.05)]
	if not _hayaller.has(ad):
		var h := StandardMaterial3D.new()
		h.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		h.albedo_color = Color(renk, snappedf(a, 0.05))
		h.albedo_texture = doku
		h.roughness = 0.8
		_hayaller[ad] = h
	return _hayaller[ad]


## Otuz katlı tüyün her katını gölgeye de çizmek tarayıcıda pahalı: gölgeyi tüyün boyu kadar büyütülmüş tek kat düşürür.
static func tuy_golgesi(tuy: MultiMeshInstance3D) -> void:
	tuy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if _golgelik == null:
		_golgelik = StandardMaterial3D.new()
	var ag := tuy.multimesh.mesh
	var kutu := ag.get_aabb()
	var uzunluk := float((ag.surface_get_material(0) as ShaderMaterial).get_shader_parameter("uzunluk"))
	var buyume := 1.0 + 1.2 * uzunluk / kutu.size.y
	var g := MeshInstance3D.new()
	g.mesh = ag
	g.material_override = _golgelik
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	g.scale = Vector3.ONE * buyume
	g.position = kutu.get_center() * (1.0 - buyume)
	tuy.add_child(g)


## Mekânın havası: hacimli sis mesafe sisine çevrilir. ic: lambalarla aydınlanan kapalı mekân.
static func havayi_uyarla(ust: Node, hava: Environment, ic: bool) -> void:
	var p := Pus.new()
	p.name = "Pus"
	p.hava = hava
	p.lambali = ic
	p.gunes_payi = 0.04 if ic else 0.8
	ust.add_child(p)


## Perdeyi açacak olan burada bekler; masaüstünde hemen döner. İlk girişte yavaş bilgisayarda uzun sürebilir: oyunun
## saati o sırada durur ki açılış sahnesi perdenin arkasında oynamasın.
static func hazirla(ust: Node) -> void:
	if not Sayfa.var_mi:
		return
	bekliyor = true
	Efekt.hazirla()
	if Mekan.simdiki and Mekan.simdiki.kahraman:
		await _cevreye_bak(ust.get_tree(), Mekan.simdiki.kahraman.global_position + Vector3.UP * 1.5)
	await bekle(ust)
	bekliyor = false


## Görüntüdeki her şeyin programı derlenene kadar bekler (Sayfa.kalan); masaüstünde hemen döner.
static func bekle(ust: Node, en_cok := 40.0) -> void:
	if not Sayfa.var_mi:
		return
	var agac := ust.get_tree()
	var son := Time.get_ticks_msec() + int(en_cok * 1000.0)
	var tamam := 0
	while tamam < 4 and Time.get_ticks_msec() < son:
		await agac.process_frame
		tamam = tamam + 1 if Sayfa.kalan() == 0 else 0
	if Sayfa.sondalar_eksik():
		await sondalari_yenile(agac)


## Kamera her yöne birer kare bakar. Böylece oyuncunun arkasında kalanlar da perde kapalıyken hazırlanır; yoksa kamera
## oraya ilk dönünce yavaş bilgisayarda cisimler geç belirir, programları arka planda derleyemeyen tarayıcıda oyun takılır.
static func _cevreye_bak(agac: SceneTree, yer: Vector3) -> void:
	var asil := agac.root.get_camera_3d()
	if asil == null:
		return
	var k := Camera3D.new()
	k.fov = 100.0
	k.far = asil.far
	agac.root.add_child(k)
	k.make_current()
	for yon: Vector3 in [Vector3.FORWARD, Vector3.RIGHT, Vector3.BACK, Vector3.LEFT, Vector3.UP, Vector3.DOWN]:
		k.look_at_from_position(yer, yer + yon, Vector3.UP if yon.y == 0.0 else Vector3.BACK)
		await agac.process_frame
	if k.current and is_instance_valid(asil):      # bu sırada başlayan ara sahne kendi kamerasına geçmiş olabilir
		asil.make_current()
	k.queue_free()


## Yansıma sondaları bir kez çekilir; o sırada derlenmemiş cisimler yansımada eksik kalır.
static func sondalari_yenile(agac: SceneTree) -> void:
	var sondalar := agac.root.find_children("*", "ReflectionProbe", true, false)
	for s: ReflectionProbe in sondalar:
		s.update_mode = ReflectionProbe.UPDATE_ALWAYS
	for i in 2:
		await agac.process_frame
	for s: Variant in sondalar:
		if is_instance_valid(s):
			s.update_mode = ReflectionProbe.UPDATE_ONCE


static func _kendi(g: GeometryInstance3D, m: ShaderMaterial) -> ShaderMaterial:
	if m.get_meta("sahip", 0) == g.get_instance_id():
		return m
	m = m.duplicate()
	m.set_meta("sahip", g.get_instance_id())
	return m
