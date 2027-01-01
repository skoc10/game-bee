extends CanvasLayer
## Ara sahneler. Kamerayı devralır, sinema bantlarını ve alt yazıyı gösterir.
## E basılı tutulunca atla doğru olur; bütün beklemeler hemen biter, sahnenin sonucu yine uygulanır.

var acik := false
var atla := false
var konusuyor := false

var _kamera: Camera3D
var _oyun_kamerasi: Camera3D
var _hedef: Variant = Vector3.ZERO        # bakılan nokta ya da düğüm
var _derinlik := 0
var _basili := 0.0
var _bant := 0.0
var _ust: ColorRect
var _alt: ColorRect
var _yazi: RichTextLabel
var _gec: Label
var _atlanabilir := true
var _konusan: Node3D
var _cekim := 0                           # son istenen kamera hareketi; yenisi gelince eskisi bırakır


func _ready() -> void:
	layer = 20
	_kamera = Camera3D.new()
	_kamera.top_level = true
	_kamera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var mercek := CameraAttributesPractical.new()
	mercek.dof_blur_far_enabled = true
	mercek.dof_blur_amount = 0.07
	_kamera.attributes = mercek
	_kamera.far = 500.0
	add_child(_kamera)
	_ust = ColorRect.new()
	_alt = ColorRect.new()
	for bant: ColorRect in [_ust, _alt]:
		bant.color = Color(0.02, 0.01, 0.03)
		bant.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bant)
	_yazi = RichTextLabel.new()
	_yazi.bbcode_enabled = true
	_yazi.fit_content = true
	_yazi.scroll_active = false
	_yazi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_yazi.theme = Tema.al()
	_yazi.add_theme_font_size_override("normal_font_size", 34)
	_yazi.add_theme_constant_override("outline_size", 12)
	_yazi.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.08, 0.9))
	add_child(_yazi)
	_gec = Label.new()
	_gec.theme = Tema.al()
	_gec.text = "Geçmek için E'yi basılı tut"
	_gec.modulate = Color(1, 1, 1, 0.0)
	add_child(_gec)


func _process(dt: float) -> void:
	var gercek := minf(dt / Engine.time_scale, 0.1)      # saat bu karede yavaşladıysa bölüm gerçek süreden büyük çıkar
	_bant = move_toward(_bant, 1.0 if acik else 0.0, gercek * 2.6)
	var boy := get_viewport().get_visible_rect().size
	var kalin := boy.y * 0.105 * smoothstep(0.0, 1.0, _bant)
	_ust.size = Vector2(boy.x, kalin)
	_alt.position = Vector2(0, boy.y - kalin)
	_alt.size = Vector2(boy.x, kalin)
	_yazi.size.x = boy.x * 0.72
	# oyun sürerken söylenen söz, ipucu kutusuyla boss'un adı arasındaki boşluğa sığar
	var alt_kenar := 0.88 if acik else lerpf(0.835, 0.866, Ekran.gostergeler.boss_acilis)
	_yazi.position = Vector2(boy.x * 0.14, boy.y * alt_kenar - _yazi.size.y)
	_gec.position = Vector2(boy.x - _gec.size.x - 40, boy.y - 52)
	if not acik:
		_gec.modulate.a = 0.0
		return
	if Input.is_action_pressed("etkiles") and _atlanabilir:
		_basili += gercek
		if _basili > 0.7:
			atla = true
	else:
		_basili = 0.0
	_gec.modulate.a = move_toward(_gec.modulate.a, (1.0 if _basili > 0.0 else 0.45) if _atlanabilir and not atla else 0.0, gercek * 3.0)
	if _kamera.current:
		var nokta := _nokta(_hedef)
		if _kamera.global_position.distance_to(nokta) > 0.05:
			_kamera.look_at(nokta, Vector3.UP if absf((nokta - _kamera.global_position).normalized().y) < 0.99 else Vector3.BACK)
		(_kamera.attributes as CameraAttributesPractical).dof_blur_far_distance = _kamera.global_position.distance_to(nokta) + 2.5
		(_kamera.attributes as CameraAttributesPractical).dof_blur_far_transition = 14.0


## Ara sahneyi açar: kahraman ve arılar durur, sinema bantları iner.
func basla(atlanabilir := true) -> void:
	_derinlik += 1
	if _derinlik > 1:
		return
	acik = true
	atla = false
	_basili = -0.6
	_atlanabilir = atlanabilir
	Dovus.dur = true
	if Dovus.kahraman:
		Dovus.kahraman.kilitle()
	if get_viewport().get_camera_3d() != _kamera:      # kapanmakta olan bir sahnenin üstüne başlıyorsa oyun kamerası bellidir
		_oyun_kamerasi = get_viewport().get_camera_3d()
	if is_instance_valid(_oyun_kamerasi) and not _kamera.current:
		_kamera.global_transform = _oyun_kamerasi.global_transform
		_kamera.fov = _oyun_kamerasi.fov
		_hedef = _oyun_kamerasi.global_position - _oyun_kamerasi.global_basis.z * 6.0


## Ara sahneyi kapatır; kamera oyun kamerasına süzülerek döner.
func bitir(sure := 0.7) -> void:
	_derinlik -= 1
	if _derinlik > 0:
		return
	_derinlik = 0
	_cekim += 1
	sus()
	if is_instance_valid(_oyun_kamerasi) and _kamera.current and sure > 0.0 and not atla and not _kapali(_kamera.global_position, _oyun_kamerasi.global_position):
		var bas := _kamera.global_transform
		var fov := _kamera.fov
		var t := 0.0
		_hedef = bas.origin - bas.basis.z * 5.0
		while t < 1.0 and is_instance_valid(_oyun_kamerasi):
			t = minf(1.0, t + get_process_delta_time() / sure)
			var u := smoothstep(0.0, 1.0, t)
			_kamera.global_transform = bas.interpolate_with(_oyun_kamerasi.global_transform, u)
			_hedef = _kamera.global_position - _kamera.global_basis.z * 5.0
			_kamera.fov = lerpf(fov, _oyun_kamerasi.fov, u)
			await get_tree().process_frame
			if _derinlik > 0:                          # süzülürken yeni bir sahne başladı: kapatmak artık onun işi
				return
	if is_instance_valid(_oyun_kamerasi):
		_oyun_kamerasi.make_current()
	acik = false
	atla = false
	Dovus.dur = false
	if is_instance_valid(Dovus.kahraman):
		Dovus.kahraman.coz()


## Kamera için verilen yerlerden, bakılan noktayla arasına hiçbir şey girmeyen ilki.
## Hepsinin önü kapalıysa en açık olanının engelden önceki yeri.
func acik_yer(bak: Vector3, yerler: Array[Vector3]) -> Vector3:
	var kure := SphereShape3D.new()
	kure.radius = 0.22
	var yol := PhysicsShapeQueryParameters3D.new()
	yol.shape = kure
	yol.collision_mask = 1 | Mekan.SUS_KATMANI
	yol.transform = Transform3D(Basis(), bak)
	var en_iyi := yerler[0]
	var en_acik := -1.0
	for yer in yerler:
		yol.motion = yer - bak
		var pay: float = _kamera.get_world_3d().direct_space_state.cast_motion(yol)[0]
		if pay >= 1.0:
			return yer
		if pay > en_acik:
			en_acik = pay
			en_iyi = bak + (yer - bak) * pay
	return en_iyi


## Mekân değişirken yarım kalan sahneyi bırakır: onu sürdüren düğüm artık yoktur.
func sifirla() -> void:
	_derinlik = 0
	_cekim += 1
	sus()
	acik = false
	atla = false


## İki nokta arasında duvar, eşya ya da kahramanın kendisi var mı: kamera onun içinden süzülmez, kesme yapılır.
func _kapali(a: Vector3, b: Vector3) -> bool:
	if is_instance_valid(Dovus.kahraman):
		var gogus: Vector3 = Dovus.kahraman.global_position + Vector3.UP
		if Geometry3D.get_closest_point_to_segment(gogus, a, b).distance_to(gogus) < 0.95:
			return true
	return not _kamera.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, b, 1)).is_empty()


## Kamerayı verilen yere taşır. bak bir nokta ya da düğümdür; sure 0 ise kesme olur.
func kamera(yer: Vector3, bak: Variant, fov := 42.0, sure := 0.0, egri := Tween.TRANS_SINE) -> void:
	_cekim += 1
	var benim := _cekim
	if not _kamera.current:
		_kamera.make_current()
		if sure > 0.0 and _kapali(_kamera.global_position, yer):
			sure = 0.0
	if sure <= 0.0 or atla:
		_kamera.global_position = yer
		_kamera.fov = fov
		_hedef = bak
		return
	var bas_yer := _kamera.global_position
	var bas_bak := _nokta(_hedef)
	var bas_fov := _kamera.fov
	var t := 0.0
	while t < sure and not atla:
		t += get_process_delta_time()
		var u: float = Tween.interpolate_value(0.0, 1.0, minf(t, sure), sure, egri, Tween.EASE_IN_OUT)
		_kamera.global_position = bas_yer.lerp(yer, u)
		_hedef = bas_bak.lerp(_nokta(bak), u)
		_kamera.fov = lerpf(bas_fov, fov, u)
		await get_tree().process_frame
		if benim != _cekim:
			return
	_kamera.global_position = yer
	_kamera.fov = fov
	_hedef = bak


func bekle(sn: float) -> void:
	var t := 0.0
	while t < sn and not atla:
		t += get_process_delta_time()
		await get_tree().process_frame


## Alt yazıyı gösterir, karakter uydurma diliyle mırıldanır.
func konus(kim: String, metin: String, sure := 0.0) -> void:
	if atla:
		return
	var ad: String = {"kahraman": Oyun.ad, "prenses": "Prenses", "demirci": "Demirci", "cicek_adam": "Çiçek Adam", "kameraman": "Kameraman", "kralice": "Kraliçe Arı"}.get(kim, "")
	_yazi.text = "[center]%s%s[/center]" % ["[color=#ffce6b]%s:[/color] " % ad if ad != "" else "", metin]
	konusuyor = true
	if kim != "":
		Ses.mirilda(kim, metin)
	_konusan = _agiz(kim)
	if _konusan:
		_konusan.set("konusuyor", true)
	await bekle(sure if sure > 0.0 else 1.3 + metin.length() * 0.052)
	sus()


## Konuşanın ağzı olan düğüm: kahraman ya da "konusan_<ad>" grubundaki karakter.
func _agiz(kim: String) -> Node3D:
	if kim == "kahraman" and is_instance_valid(Dovus.kahraman):
		return Dovus.kahraman.beden
	return get_tree().get_first_node_in_group("konusan_" + kim) as Node3D


func sus() -> void:
	konusuyor = false
	_yazi.text = ""
	if is_instance_valid(_konusan):
		_konusan.set("konusuyor", false)
	_konusan = null


func _nokta(h: Variant) -> Vector3:
	if h is Vector3:
		return h
	if is_instance_valid(h) and h is Node3D and h.is_inside_tree():
		return (h as Node3D).get_global_transform_interpolated().origin
	return _kamera.global_position - _kamera.global_basis.z * 5.0
