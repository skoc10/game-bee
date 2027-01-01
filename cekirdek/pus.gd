class_name Pus
extends Node
## Tarayıcıdaki çizicide hacimli sis ve alan derinliği yoktur. Mekânın havasındaki hacimli sis değerlerini,
## arac/web/yama.py'nin aynı formülle hesaplattığı mesafe sisine çevirir; içeride lambaların pustaki ışığını da
## golgelendirici/hale.gdshader ile ekler. Kameranın uzak bulanıklığını motorun son geçişine yollar.
## Tarayıcıda her parçanın çizimi ayrı ayrı ekran kartı sürecine gönderilir ve hızı bu sayı belirler: birkaç piksele inen
## ya da kapalı mekânda duvarların ardında kalan parçalar çizilmez, uzaktaki lambalar gölge basmaz.

const LAMBA := 12                    ## hale.gdshader'ın aynı anda hesapladığı lamba sayısı
const TEPE := Color(0.05, 0.02, 0.15)                 ## göğün tepesinin doğrusal rengi
const INCE := 170.0                  ## cisim, yarıçapının bu kadar katı uzakta birkaç piksele iner
const KAPALI_GORUS := 80.0           ## kapalı mekânda görülebilen en uzak yer
const GOLGE_BOYU := 0.28             ## yarıçapı bundan küçük eşya gölge basmaz
const GOLGE_UZAGI := 34.0            ## bundan uzaktaki lamba gölge basmaz
const HUZME := 30.0                  ## menzili bundan uzun konik ışık, dışarıdan süzülen gün ışığıdır

var hava: Environment
var gunes_payi := 0.8                ## güneşin sisin ne kadarına ulaştığı; gölgede kalan yerler bunu düşürür
var lambali := false                 ## lambaların halesi: yalnızca karanlık mekânlarda

var _son: Array
var _isiklar: Array[Light3D] = []
var _secili: Array[Light3D] = []
var _levha: MeshInstance3D
var _m: ShaderMaterial
var _kare := 0
var _golgeliler := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 100
	hava.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	hava.fog_enabled = true
	hava.volumetric_fog_enabled = false
	if lambali:
		_m = ShaderMaterial.new()
		_m.shader = load("res://golgelendirici/hale.gdshader")
		_m.render_priority = 100
		_levha = MeshInstance3D.new()
		_levha.mesh = QuadMesh.new()
		_levha.material_override = _m
		_levha.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_levha.custom_aabb = AABB(Vector3.ONE * -5000.0, Vector3.ONE * 10000.0)
		add_child(_levha)
	for n in get_tree().root.find_children("*", "VisualInstance3D", true, false):
		_eklendi(n)
	get_tree().node_added.connect(_eklendi)
	_havayi_cevir()


func _eklendi(n: Node) -> void:
	if n is OmniLight3D or n is SpotLight3D:
		_isiklar.append(n)
		_golgeyi_duzelt.call_deferred(n)
	elif n is MeshInstance3D or n is MultiMeshInstance3D:
		_hafiflet.call_deferred(n)


## Kutusu elle verilenler (parçacıklar, ayak izleri) kutularından anlaşılmayacak kadar çok yere yayılır, hiç ellenmez.
func _hafiflet(g: Variant) -> void:
	if not is_instance_valid(g) or not g.is_inside_tree() or g.custom_aabb != AABB():
		return
	var olcek: Vector3 = g.global_basis.get_scale()
	var r: float = g.get_aabb().size.length() * 0.5 * maxf(1.0, maxf(olcek.x, maxf(olcek.y, olcek.z)))
	if g.visibility_range_end == 0.0:
		g.visibility_range_end = minf(r * INCE, KAPALI_GORUS if lambali else 1000.0) + r
	if r < GOLGE_BOYU and not _canli(g):
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _canli(n: Node) -> bool:
	while n:
		if n is CharacterBody3D:
			return true
		n = n.get_parent()
	return false


## Lamba gölgeleri bu çizicide daha kaba: eğik yüzeylerde çizgilenmesin diye yüzeyden biraz daha uzak tutulur.
func _golgeyi_duzelt(l: Variant) -> void:
	if is_instance_valid(l) and l.shadow_enabled:
		l.shadow_bias = 0.12
		l.shadow_normal_bias = 1.6
		_golgeliler[l] = 0


func _process(_dt: float) -> void:
	_havayi_cevir()
	_bulanikligi_cevir()
	_kare += 1
	if _kare % 10 == 1:
		_golgeleri_sec()
	if lambali:
		_haleleri_ver()


## Kapalı mekânda aynı anda tek lamba gölge basar; ikincisi, ışığındaki her cismi bir kez daha çizdirirdi. Dışarıdan süzülen
## huzme görünen bir yere düşüyorsa o seçilir, düşmüyorsa kahramanı en çok aydınlatan. Görünen hiçbir yere düşmeyen huzme
## büsbütün söner: gölgesi olmayınca kayaların içinden geçerdi.
func _golgeleri_sec() -> void:
	var k := get_viewport().get_camera_3d()
	if k == null:
		return
	var goz := k.global_position
	var orta := Dovus.kahraman.global_position if is_instance_valid(Dovus.kahraman) else goz
	var yerler := _gorunen_yerler(k, orta) if lambali else []
	var secilen: Light3D = null
	var en_cok := 0.0
	for l: Variant in _golgeliler.keys():
		if not is_instance_valid(l):
			_golgeliler.erase(l)
			continue
		var konik := l as SpotLight3D
		var menzil: float = konik.spot_range if konik else l.omni_range
		var yakin: bool = goz.distance_to(l.global_position) < GOLGE_UZAGI + (2.0 if l.shadow_enabled else 0.0) + (menzil if konik else 0.0)
		if not lambali:
			_golge_ver(l, yakin)
			continue
		var puan := 0.0
		if konik and menzil > HUZME:
			_golgeliler[l] = 0 if yerler.any(_degiyor.bind(konik)) else _golgeliler[l] + 1
			var sonuk: bool = _golgeliler[l] > 6
			if sonuk != (l.light_cull_mask == 0):
				l.light_cull_mask = 0 if sonuk else 0xffffffff
			puan = 0.0 if sonuk else 1000.0
		elif yakin and l.is_visible_in_tree():
			puan = l.light_energy * menzil / maxf(orta.distance_to(l.global_position), 2.0)
		if l.shadow_enabled:
			puan *= 1.6
		if puan > en_cok:
			en_cok = puan
			secilen = l
	if lambali:
		for l: Light3D in _golgeliler:
			_golge_ver(l, l == secilen)


## Aynı değeri yazmak bile çevredeki her şeyi lambaya yeniden bağlattığı için yalnızca değişince yazılır.
func _golge_ver(l: Light3D, bassin: bool) -> void:
	if l.shadow_enabled != bassin:
		l.shadow_enabled = bassin


## Kameranın gördüğü duvar ve tabandan dokuz nokta ile kahramanın yeri.
func _gorunen_yerler(k: Camera3D, orta: Vector3) -> Array:
	var yerler := [orta + Vector3.UP * 0.5]
	var m := Mekan.simdiki
	if m == null:
		return yerler
	var goz := k.global_position
	var ekran := get_viewport().get_visible_rect().size
	for x: float in [0.12, 0.5, 0.88]:
		for y: float in [0.15, 0.5, 0.85]:
			var yon := k.project_ray_normal(ekran * Vector2(x, y))
			var c := m.kabuga(goz, yon)
			if not c.is_empty():
				yerler.append((c.position as Vector3) - yon * 0.15)
	return yerler


func _degiyor(yer: Vector3, l: SpotLight3D) -> bool:
	var f := l.global_position - yer
	var u := f.length()
	if u > l.spot_range or (-f / u).angle_to(-l.global_basis.z) > deg_to_rad(l.spot_angle + 2.0):
		return false
	var c := Mekan.simdiki.kabuga(yer, f / u) if Mekan.simdiki else {}
	return c.is_empty() or yer.distance_to(c.position) > u


func _havayi_cevir() -> void:
	if hava.sky and hava.background_mode == Environment.BG_COLOR:      # bu çizici, sis açıkken düz renk yerine göğü çiziyor
		hava.sky = null
	var simdi := [hava.volumetric_fog_density, hava.volumetric_fog_albedo, hava.volumetric_fog_ambient_inject,
		hava.ambient_light_color, hava.ambient_light_energy, gunes_payi]
	if simdi == _son:
		return
	_son = simdi
	# Masaüstünde pusa düşen çevre ışığı, kapalı mekânda bile gökten gelir: yönlülük kadarı bakılan yönden, kalanı tepeden.
	var gok := hava.ambient_light_sky_contribution
	var guc := hava.ambient_light_energy * hava.volumetric_fog_ambient_inject
	var cevre := hava.ambient_light_color.srgb_to_linear().lerp(TEPE * (1.0 - hava.volumetric_fog_anisotropy), gok)
	cevre *= hava.volumetric_fog_albedo.srgb_to_linear() * guc
	hava.fog_density = hava.volumetric_fog_density
	hava.fog_light_color = hava.volumetric_fog_albedo
	hava.fog_light_energy = 1.0
	hava.fog_depth_end = hava.volumetric_fog_length
	hava.fog_depth_begin = cevre.r
	hava.fog_depth_curve = cevre.g
	hava.fog_height = cevre.b
	hava.fog_height_density = gok * hava.volumetric_fog_anisotropy * guc
	hava.fog_aerial_perspective = hava.volumetric_fog_anisotropy
	hava.fog_sun_scatter = 1.25 * gunes_payi
	hava.fog_sky_affect = hava.volumetric_fog_sky_affect * (1.0 - exp(-hava.volumetric_fog_density * hava.volumetric_fog_length))


## Motorun son geçişi bulanıklığı brightness değerinin içinden okur (arac/web/yama.py).
func _bulanikligi_cevir() -> void:
	var k := get_viewport().get_camera_3d()
	var m := k.attributes as CameraAttributesPractical if k else null
	var deger := 1.0
	if m and m.dof_blur_far_enabled and m.dof_blur_amount > 0.0:
		deger = 2.0 + clampi(roundi(m.dof_blur_far_distance * 8.0), 0, 1023) + (1024 if m.dof_blur_far_transition < 20.0 else 0)
	if hava.adjustment_brightness != deger:
		hava.adjustment_brightness = deger


func _haleleri_ver() -> void:
	var k := get_viewport().get_camera_3d()
	if k == null:
		return
	var goz := k.global_position
	if _kare % 6 == 1:
		_sec(goz, -k.global_basis.z)
	var yer := PackedVector4Array()
	var renk := PackedVector4Array()
	var yon := PackedVector4Array()
	var pus := hava.volumetric_fog_albedo.srgb_to_linear()
	for l in _secili:
		if not is_instance_valid(l) or not l.is_inside_tree() or not l.is_visible_in_tree():
			continue
		var konik := l as SpotLight3D
		var menzil: float = konik.spot_range if konik else (l as OmniLight3D).omni_range
		var p := l.global_position
		var guc := l.light_energy * PI * l.light_volumetric_fog_energy
		if _golgeliler.has(l):                     # halenin bir bölümü masaüstünde cisimlerin gölgesinde kalır
			guc *= 0.8 if konik else 0.65
		if l.distance_fade_enabled:
			guc *= 1.0 - smoothstep(l.distance_fade_begin, l.distance_fade_begin + l.distance_fade_length, goz.distance_to(p))
		var c := l.light_color.srgb_to_linear() * pus * guc
		yer.append(Vector4(p.x, p.y, p.z, menzil))
		renk.append(Vector4(c.r, c.g, c.b, konik.spot_attenuation if konik else (l as OmniLight3D).omni_attenuation))
		var y := -l.global_basis.z.normalized() if konik else Vector3.ZERO
		yon.append(Vector4(y.x, y.y, y.z, cos(deg_to_rad(konik.spot_angle)) if konik else -2.0))
	_levha.visible = not yer.is_empty()
	var adet := yer.size()
	yer.resize(LAMBA)
	renk.resize(LAMBA)
	yon.resize(LAMBA)
	for d: Array in [["adet", adet], ["yerler", yer], ["renkler", renk], ["yonler", yon], ["yogun", hava.volumetric_fog_density],
			["yonluluk", hava.volumetric_fog_anisotropy], ["son", hava.volumetric_fog_length]]:
		_m.set_shader_parameter(d[0], d[1])


## Gözün önündeki pusa en çok ışık veren lambalar.
func _sec(goz: Vector3, ileri: Vector3) -> void:
	var puanlar := []
	for i in range(_isiklar.size() - 1, -1, -1):
		var l: Variant = _isiklar[i]
		if not is_instance_valid(l):
			_isiklar.remove_at(i)
			continue
		if not l.is_inside_tree() or not l.is_visible_in_tree() or l.light_volumetric_fog_energy <= 0.0 or l.light_cull_mask == 0:
			continue
		var r: float = l.spot_range if l is SpotLight3D else l.omni_range
		var f: Vector3 = l.global_position - goz
		var u := f.length()
		if u > hava.volumetric_fog_length + r or (f.dot(ileri) < -r and not l is SpotLight3D):
			continue
		if l.distance_fade_enabled and u > l.distance_fade_begin + l.distance_fade_length:
			continue
		puanlar.append([l.light_energy * l.light_volumetric_fog_energy * r / maxf(u, 3.0), l])
	puanlar.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	_secili.clear()
	for p: Array in puanlar.slice(0, LAMBA):
		_secili.append(p[1])
