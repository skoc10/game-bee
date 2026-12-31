extends Node
## Modellerin resmini çeker: çanta ve dükkândaki küçük ikonlar ya da bakmak için toplu vitrin.
##
##   godot --path . res://arac/ikon.tscn -- ikon=para,igne        arayuz/ikon/<ad>.png dosyalarını yeniler
##   godot --path . res://arac/ikon.tscn -- vitrin=/tmp/v.png modeller=ari,hazir:sandik sutun=4 boy=480 aci=-25,15
##   odak=bas yazılırsa yalnızca adı öyle başlayan parçaya yaklaşır
##   godot --path . res://arac/ikon.tscn -- uygulama=arayuz/ikon/uygulama.png      uygulamanın simgesi

const IKONLAR := {                    ## ikon adı -> [model, sağa dönüş, yukarıdan bakış, yatış] (derece)
	"ikiz": ["silah_makas", 78, 4, 90], "kor": ["silah_kor", 60, 10, -45], "altin": ["silah_altin", 60, 10, -45], "demir_kilic": ["silah_demir", 60, 10, -45],
	"bal": ["silah_bal", 60, 10, -45], "cam": ["silah_cam", 60, 10, -45], "mizrak": ["silah_mizrak", 60, 10, -45], "yay": ["silah_yay", 70, 5, 20], "ayak_bicagi": ["silah_ayak_bicagi", 60, 20, -20],
}

var _arg := {}


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		_arg[a.get_slice("=", 0)] = a.get_slice("=", 1)
	if _arg.has("vitrin"):
		await _vitrin()
	elif _arg.has("uygulama"):
		await _uygulama()
	else:
		await _ikonlar()
	get_tree().quit()


func _vitrin() -> void:
	var adlar := String(_arg.modeller).split(",")
	var boy := int(_arg.get("boy", "420"))
	var aci := String(_arg.get("aci", "-28,14")).split_floats(",")
	var pencereler := []
	for ad in adlar:
		pencereler.append(_kur(ad, boy, aci[0], aci[1], 0.0, Color(0.42, 0.34, 0.46)))
	for i in 12:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var sutun := int(_arg.get("sutun", "5"))
	var hepsi := Image.create(boy * mini(sutun, adlar.size()), boy * ceili(float(adlar.size()) / sutun), false, Image.FORMAT_RGB8)
	for i in adlar.size():
		var r: Image = pencereler[i].get_texture().get_image()
		r.convert(Image.FORMAT_RGB8)
		hepsi.blit_rect(r, Rect2i(0, 0, boy, boy), Vector2i(i % sutun, i / sutun) * boy)
	hepsi.save_png(_arg.vitrin)


## Uygulama simgesi: mor-yeşil göğün önünde kahraman, arkasından bakan arı. Köşeleri yuvarlak, çevresi saydam karedir.
func _uygulama() -> void:
	const BOY := 1024
	const KARE := 824.0                 # macOS simge ızgarası: 1024'ün ortasında 824'lük kare
	_arg["odak"] = "bas"
	var p := _kur("kahraman", BOY, -14, 5, 0, Color(0.42, 0.34, 0.46))
	var kamera: Camera3D = p.find_children("*", "Camera3D", true, false)[0]
	var kok: Node3D = p.get_child(1)
	var bas: Node3D = kok.find_child("bas", true, false)
	var orta := _ust(bas, p) * Vector3.ZERO
	kamera.fov = 20.5
	kamera.position += Vector3(0.09, -0.01, 0)
	var ari := (load("res://model/ari.glb") as PackedScene).instantiate() as Node3D
	kok.add_child(ari)
	ari.scale = Vector3.ONE * 0.62
	ari.position = orta + Vector3(0.43, 0.36, -1.05)
	ari.rotation_degrees = Vector3(6, -20, -8)
	var gok := MeshInstance3D.new()
	var kare := QuadMesh.new()
	kare.size = Vector2.ONE * 9.0
	gok.mesh = kare
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.30, 0.52, 0.72])
	g.colors = PackedColorArray([Color("7a2fb0"), Color("3f7f86"), Color("57c79a")])
	var doku := GradientTexture2D.new()
	doku.gradient = g
	doku.fill_from = Vector2(0.4, 0)
	doku.fill_to = Vector2(0.6, 1)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = doku
	gok.material_override = m
	kok.add_child(gok)
	gok.position = orta + Vector3(0, 0, -5.0)
	for i in 20:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var r := p.get_texture().get_image()
	r.convert(Image.FORMAT_RGBA8)
	r.resize(int(KARE), int(KARE), Image.INTERPOLATE_LANCZOS)
	var son := Image.create(BOY, BOY, false, Image.FORMAT_RGBA8)
	var bosluk := (BOY - int(KARE)) / 2
	for y in int(KARE):
		for x in int(KARE):
			var q := (Vector2(x + 0.5, y + 0.5) - Vector2.ONE * KARE * 0.5).abs() - Vector2.ONE * (KARE * 0.5 - 185.0)
			var uzak := Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() - 185.0
			var c := r.get_pixel(x, y)
			c.a = clampf(0.5 - uzak, 0.0, 1.0)
			if c.a > 0.0:
				son.set_pixel(x + bosluk, y + bosluk, c)
	son.save_png(_arg.uygulama)


func _ikonlar() -> void:
	DirAccess.make_dir_recursive_absolute("res://arayuz/ikon")
	var liste := IKONLAR.duplicate()
	for ad: String in Veri.al("esyalar"):
		liste[ad] = ["esya_" + ad, -28, 18, 0]
	for ad: String in Veri.al("petler"):
		liste["pet_" + ad] = ["pet_" + ad, -35, 14, 0]
	for ad: String in Veri.al("sandiklar").altin:
		liste["gelisme_" + ad] = ["gelisme_" + ad, -28, 18, 0]
	var secilen := String(_arg.get("ikon", "")).split(",", false)
	for ad: String in liste:
		if not secilen.is_empty() and ad not in secilen:
			continue
		var b: Array = liste[ad]
		if not ResourceLoader.exists("res://model/%s.glb" % b[0]):
			print("ikon yok: ", ad)
			continue
		var p := _kur(b[0], 192, b[1], b[2], b[3], Color.TRANSPARENT)
		for i in 6:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var r := p.get_texture().get_image()
		r.convert(Image.FORMAT_RGBA8)
		r.save_png("res://arayuz/ikon/%s.png" % ad)
		if r.get_pixel(0, 0).a > 0.05:
			push_warning("%s ikonunun zemini saydam değil" % ad)
		p.queue_free()
	print("ikonlar tamam")


## Modeli kendi ışıklı küçük dünyasına koyar.
func _kur(ad: String, boy: int, don: float, egim: float, yatis: float, zemin: Color) -> SubViewport:
	var p := SubViewport.new()
	p.size = Vector2i(boy, boy)
	p.own_world_3d = true
	p.msaa_3d = Viewport.MSAA_4X
	p.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR      # MetalFX saydam zemini siyaha boyuyor
	p.scaling_3d_scale = 1.0
	p.transparent_bg = zemin.a < 0.5
	p.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(p)
	var o := WorldEnvironment.new()
	var e: Environment = (load("res://dunya/ortam.tres") as Environment).duplicate()
	e.volumetric_fog_enabled = false
	e.sdfgi_enabled = false
	if zemin.a < 0.5:             # bunlar saydam zemini siyaha boyar
		e.fog_enabled = false
		e.glow_enabled = false
		e.ssao_enabled = false
		e.ssil_enabled = false
		e.ssr_enabled = false
	e.background_mode = Environment.BG_COLOR if zemin.a > 0.5 else Environment.BG_CLEAR_COLOR
	e.background_color = zemin
	e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.72, 0.66, 0.80)
	e.ambient_light_energy = 0.75
	o.environment = e
	p.add_child(o)
	var kok := Node3D.new()
	kok.rotation_degrees = Vector3(0, 0, yatis)
	p.add_child(kok)
	var m: Node3D
	if ad.begins_with("hazir:"):
		m = (load("res://model/hazir/%s.gltf" % ad.get_slice(":", 1)) as PackedScene).instantiate()
	else:
		m = (load("res://model/%s.glb" % ad) as PackedScene).instantiate()
	m.rotation_degrees.y = don
	kok.add_child(m)
	var kutu := AABB()
	for g: GeometryInstance3D in m.find_children(String(_arg.get("odak", "")) + "*", "GeometryInstance3D", true, false):
		var k := (p.get_child(1) as Node3D).transform * _ust(g, p) * g.get_aabb()
		kutu = k if kutu.size == Vector3.ZERO else kutu.merge(k)
	var yaricap := kutu.size.length() * 0.5
	if zemin.a < 0.5:
		yaricap = maxf(kutu.size.x, kutu.size.y) * 0.56
	var k := Camera3D.new()
	k.projection = Camera3D.PROJECTION_ORTHOGONAL if zemin.a < 0.5 else Camera3D.PROJECTION_PERSPECTIVE
	k.size = yaricap * 2.0
	k.fov = 26.0
	p.add_child(k)
	var yon := Vector3(0, sin(deg_to_rad(egim)), cos(deg_to_rad(egim)))
	k.look_at_from_position(kutu.get_center() + yon * yaricap / tan(deg_to_rad(13.0)) * 0.94, kutu.get_center())
	for b: Array in [[Vector3(-0.7, 0.9, 0.8), Color(1.0, 0.86, 0.68), 2.4], [Vector3(0.9, 0.3, -0.7), Color(0.62, 0.72, 1.0), 1.5]]:
		var g := DirectionalLight3D.new()
		p.add_child(g)
		g.look_at_from_position(b[0], Vector3.ZERO)
		g.light_color = b[1]
		g.light_energy = b[2]
		g.shadow_enabled = b[2] > 2.0
		g.directional_shadow_max_distance = yaricap * 12.0
	return p


func _ust(n: Node3D, p: Node) -> Transform3D:
	var t := n.transform
	var u := n.get_parent()
	while u is Node3D and u.get_parent() != p:
		t = (u as Node3D).transform * t
		u = u.get_parent()
	return t
