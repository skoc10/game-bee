extends Node
## Vuruş hissi: donma, ağır çekim, sarsıntı, parçacıklar ve kumdaki izler.

## Her tür için: en çok parçacık, ömür, boy, renk geçişi, yerçekimi, sönüm, boy eğrisi, çizim biçimi.
const TURLER := {
	"polen":    {"adet": 700, "omur": 1.3, "boy": 0.26, "renk": ["ffd27a00", "ffd27acc", "f5a94400"], "cekim": 0.35, "sonum": 4.0, "egri": [0.4, 1.0, 1.35], "doku": "bulut"},
	"zerre":    {"adet": 900, "omur": 1.5, "boy": 0.035, "renk": ["fff0b8", "ffc14d", "ffb03a00"], "cekim": -1.2, "sonum": 2.4, "egri": [1.0, 0.9, 0.2], "doku": "nokta", "parlak": 2.6},
	"kivilcim": {"adet": 500, "omur": 0.42, "boy": 0.028, "renk": ["ffffff", "ffd27a", "ff7a2a00"], "cekim": -14.0, "sonum": 1.0, "egri": [1.0, 0.8, 0.1], "doku": "nokta", "parlak": 5.0, "uzun": 6.0},
	"kum":      {"adet": 700, "omur": 0.95, "boy": 0.30, "renk": ["ffb98000", "ffb17a90", "ffab7000"], "cekim": -0.25, "sonum": 3.4, "egri": [0.35, 1.0, 1.6], "doku": "bulut", "aydinlik": 1.2},
	"toz":      {"adet": 500, "omur": 1.1, "boy": 0.34, "renk": ["8a7a9200", "8a7a92a0", "6a5c7800"], "cekim": -0.15, "sonum": 3.2, "egri": [0.35, 1.0, 1.7], "doku": "bulut", "isikli": true},
	"tane":     {"adet": 700, "omur": 0.7, "boy": 0.022, "renk": ["f6d3b2", "e9bd97", "dcae8800"], "cekim": -9.0, "sonum": 0.6, "egri": [1.0, 1.0, 0.7], "doku": "nokta", "isikli": true},
	"duman":    {"adet": 400, "omur": 1.8, "boy": 0.55, "renk": ["4a405000", "4a4050a0", "38304000"], "cekim": 0.9, "sonum": 2.2, "egri": [0.4, 1.0, 1.8], "doku": "bulut", "isikli": true},
	"kor":      {"adet": 700, "omur": 1.4, "boy": 0.045, "renk": ["ffe6a8", "ff8a2c", "c8280000"], "cekim": 1.6, "sonum": 1.2, "egri": [1.0, 0.8, 0.0], "doku": "nokta", "parlak": 6.0},
	"bal":      {"adet": 400, "omur": 0.9, "boy": 0.075, "renk": ["ffc648", "f79a14", "e07c0000"], "cekim": -11.0, "sonum": 0.4, "egri": [1.0, 1.0, 0.6], "doku": "nokta", "parlak": 1.5},
	"su":       {"adet": 500, "omur": 0.8, "boy": 0.05, "renk": ["eafcff", "bfeaf6", "9adcf000"], "cekim": -11.0, "sonum": 0.5, "egri": [1.0, 1.0, 0.5], "doku": "nokta", "isikli": true},
	"yildiz":   {"adet": 400, "omur": 1.2, "boy": 0.11, "renk": ["ffffff", "ffe08a", "ffb84a00"], "cekim": -1.5, "sonum": 2.0, "egri": [0.3, 1.0, 0.0], "doku": "yildiz", "parlak": 3.5},
	"tuy":      {"adet": 300, "omur": 1.6, "boy": 0.05, "renk": ["ffcf6e", "e9a53c", "d9922c00"], "cekim": -0.8, "sonum": 3.0, "egri": [1.0, 1.0, 0.5], "doku": "nokta", "uzun": 2.6},
	"misir":    {"adet": 260, "omur": 1.5, "boy": 0.17, "renk": ["fffbe9", "fff2cc", "ffe9b8"], "cekim": -10.0, "sonum": 0.5, "egri": [0.4, 1.0, 0.0], "doku": "misir", "isikli": true},
	"yaprak":   {"adet": 300, "omur": 2.6, "boy": 0.10, "renk": ["ff9fc6", "ff7fb2", "ff7fb200"], "cekim": -0.9, "sonum": 1.8, "egri": [0.6, 1.0, 0.8], "doku": "nokta"},
}

var sarsinti := 0.0             ## 0..1; kamera okur

var _saclar := {}
var _dokular := {}
var _dur := 0.0                 # donmanın kalan süresi (gerçek zaman)
var _yavas := 0.0               # ağır çekimin kalan süresi
var _yavas_oran := 1.0
var _izler: Array[Decal] = []
var _iz_demeti: MultiMeshInstance3D  # izlerin tarayıcıdaki karşılığı
var _iz_sirasi := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_dokular = {"nokta": _nokta(), "bulut": _bulut(), "yildiz": _yildiz(), "misir": _misir()}
	for tur: String in TURLER:       # yeni kurulan parçacık düğümü aynı karede saçamaz: hepsi baştan hazır dursun
		_sac(tur)


func _process(dt: float) -> void:
	var gercek := dt / Engine.time_scale
	_dur = maxf(0.0, _dur - gercek)
	_yavas = maxf(0.0, _yavas - gercek)
	if Cizici.bekliyor:
		Engine.time_scale = 0.001
	elif get_tree().paused:
		Engine.time_scale = 1.0
	elif _dur > 0.0:
		Engine.time_scale = 0.03
	elif _yavas > 0.0:
		Engine.time_scale = lerpf(1.0, _yavas_oran, smoothstep(0.0, 0.25, _yavas))
	else:
		Engine.time_scale = 1.0
	sarsinti = maxf(0.0, sarsinti - gercek * 1.9)


## Vuruş anında görüntü kısacık donar.
func dondur(sn := 0.07) -> void:
	_dur = maxf(_dur, sn)


func yavaslat(oran := 0.25, sn := 0.8) -> void:
	_yavas_oran = oran
	_yavas = maxf(_yavas, sn)


func sars(miktar: float, yer := Vector3.INF) -> void:
	if yer != Vector3.INF and Dovus.kahraman:
		miktar *= clampf(1.0 - Dovus.kahraman.global_position.distance_to(yer) / 26.0, 0.0, 1.0)
	sarsinti = minf(1.0, sarsinti + miktar)


## Verilen türden parçacık saçar. yon ve hiz çıkış yönü, yayilma 0..1 dağınıklıktır.
func sac(tur: String, yer: Vector3, sayi: int, yon := Vector3.UP, hiz := 3.0, yayilma := 0.8, boy := 1.0, genislik := 0.12) -> void:
	if tur == "kum" and not Mekan.kumlu():
		tur = "toz"
	var p: Node3D = _sac(tur)
	for i in sayi:
		var r := Vector3(randfn(0.0, 1.0), randfn(0.0, 1.0), randfn(0.0, 1.0)).normalized()
		var v := (yon.normalized().lerp(r, yayilma)).normalized() * hiz * randf_range(0.35, 1.15)
		var olcek := boy * randf_range(0.55, 1.4)
		var t := Transform3D(Basis().scaled(Vector3.ONE * olcek), yer + r * genislik * randf())
		if Cizici.sade:
			(p as Sacinti).sac(t.origin, v, olcek)
			continue
		(p as GPUParticles3D).emit_particle(t, v, Color.WHITE, Color.WHITE, GPUParticles3D.EMIT_FLAG_POSITION | GPUParticles3D.EMIT_FLAG_VELOCITY | GPUParticles3D.EMIT_FLAG_ROTATION_SCALE)


## Kuma ayak ya da darbe izi bırakır.
func iz_birak(yer: Vector3, yon: float, boy := Vector2(0.17, 0.30)) -> void:
	if Cizici.sade:
		_izleri_kur()
		var g := Mekan.simdiki.get_node_or_null("Gunes") as Node3D if Mekan.simdiki else null
		if g:
			(_iz_demeti.material_override as ShaderMaterial).set_shader_parameter("gunes", g.global_basis.z)
		_iz_demeti.multimesh.set_instance_transform(_iz_sirasi % 56, Transform3D(Basis(Vector3.UP, yon) * Basis.from_scale(Vector3(boy.x, 0.5, boy.y)), yer))
		_iz_sirasi += 1
		_iz_demeti.multimesh.visible_instance_count = mini(_iz_sirasi, 56)
		return
	if _izler.size() < 56:
		var yeni := Decal.new()
		yeni.texture_albedo = _iz_rengi()
		yeni.texture_normal = _iz_egimi()
		yeni.albedo_mix = 0.45
		yeni.cull_mask = 1
		yeni.distance_fade_enabled = true
		yeni.distance_fade_begin = 16.0
		yeni.distance_fade_length = 6.0
		add_child(yeni)
		_izler.append(yeni)
	var iz := _izler[_iz_sirasi % _izler.size()]
	_iz_sirasi = (_iz_sirasi + 1) % 56
	iz.size = Vector3(boy.x, 0.5, boy.y)
	iz.global_transform = Transform3D(Basis(Vector3.UP, yon), yer)


func _izleri_kur() -> void:
	if _iz_demeti == null:
		_iz_demeti = Damga.izler(56, _iz_rengi(), _iz_egimi())
		add_child(_iz_demeti)


## Tarayıcıda her şeyin çizim programı ilk çizildiğinde derlenir. Perde kapalıyken çağrılır: parçacıklar ve ayak izleri
## görünmeden çizilir, oyunun ilk tozu ve ilk izi geç çıkmaz.
func hazirla() -> void:
	_izleri_kur()
	if _iz_sirasi == 0:
		_iz_demeti.multimesh.set_instance_transform(0, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3.DOWN * 500.0))
		_iz_demeti.multimesh.visible_instance_count = 1
	for s: Sacinti in _saclar.values():
		s.hazirla()


## Sahne değişince eski yerin izleri kalmasın.
func temizle() -> void:
	for iz in _izler:
		iz.queue_free()
	_izler.clear()
	_iz_sirasi = 0
	if _iz_demeti:
		_iz_demeti.multimesh.visible_instance_count = 0
	for p: Node3D in _saclar.values():
		if p is Sacinti:
			p.temizle()
			continue
		(p as GPUParticles3D).restart()
		(p as GPUParticles3D).emitting = false


func _sac(tur: String) -> Node3D:
	if _saclar.has(tur):
		return _saclar[tur]
	var b: Dictionary = TURLER[tur]
	var gecis := Gradient.new()
	gecis.offsets = PackedFloat32Array([0.0, 0.18 if b.doku == "bulut" else 0.4, 1.0])
	gecis.colors = PackedColorArray([Color.html(b.renk[0]), Color.html(b.renk[1]), Color.html(b.renk[2])])
	var renk := GradientTexture1D.new()
	renk.gradient = gecis
	if Cizici.sade:
		var s := Sacinti.yeni(b, _dokular[b.doku], renk)
		add_child(s)
		_saclar[tur] = s
		return s
	var islem := ShaderMaterial.new()
	islem.shader = load("res://golgelendirici/parcacik.gdshader")
	islem.set_shader_parameter("cekim", b.cekim)
	islem.set_shader_parameter("sonum", b.sonum)
	islem.set_shader_parameter("egri", Vector3(b.egri[0], b.egri[1], b.egri[2]))
	islem.set_shader_parameter("renk", renk)
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = _dokular[b.doku]
	m.vertex_color_use_as_albedo = true
	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX if b.get("isikli", false) else BaseMaterial3D.SHADING_MODE_UNSHADED
	m.disable_receive_shadows = true
	# kameranın dibinden geçen parçacık ekranı kaplamasın
	m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	m.distance_fade_min_distance = 0.6
	m.distance_fade_max_distance = 2.2
	if b.has("parlak"):
		m.emission_enabled = true
		m.emission = Color.html(b.renk[1]).darkened(0.2)
		m.emission_energy_multiplier = b.parlak * 0.4
		m.albedo_color = Color(b.parlak, b.parlak, b.parlak) if b.parlak > 2.0 else Color.WHITE
	if b.has("aydinlik"):            # güneşteki kum kadar aydınlık toz
		m.albedo_color = Color(b.aydinlik, b.aydinlik, b.aydinlik)
	var levha := QuadMesh.new()
	levha.size = Vector2(b.boy, b.boy * b.get("uzun", 1.0))
	if b.has("uzun"):
		m.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	else:
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		m.billboard_keep_scale = true
	if b.doku == "bulut":
		m.proximity_fade_enabled = true
		m.proximity_fade_distance = 0.35
	levha.material = m
	var p := GPUParticles3D.new()
	p.amount = b.adet
	p.lifetime = b.omur
	p.emitting = false
	p.local_coords = false
	p.process_material = islem
	p.draw_pass_1 = levha
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.custom_aabb = AABB(Vector3.ONE * -2000.0, Vector3.ONE * 4000.0)
	if b.has("uzun"):
		p.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD_Y_TO_VELOCITY
	add_child(p)
	_saclar[tur] = p
	return p


# --- kodla çizilen küçük dokular -------------------------------------------

## Parçacık dokusu: "nokta", "bulut", "yildiz" ya da "misir".
func doku(ad: String) -> Texture2D:
	return _dokular[ad]


func _doku(boy: int, piksel: Callable) -> ImageTexture:
	var r := Image.create(boy, boy, false, Image.FORMAT_RGBA8)
	for y in boy:
		for x in boy:
			r.set_pixel(x, y, piksel.call((Vector2(x, y) + Vector2(0.5, 0.5)) / boy * 2.0 - Vector2.ONE))
	r.generate_mipmaps()
	return ImageTexture.create_from_image(r)


func _nokta() -> ImageTexture:
	return _doku(32, func(p: Vector2) -> Color: return Color(1, 1, 1, smoothstep(1.0, 0.35, p.length())))


func _bulut() -> ImageTexture:
	var g := FastNoiseLite.new()
	g.frequency = 1.1
	g.fractal_octaves = 4
	return _doku(96, func(p: Vector2) -> Color:
		var n := g.get_noise_2d(p.x * 2.0 + 7.0, p.y * 2.0) * 0.55
		return Color(1, 1, 1, smoothstep(0.95, 0.10, p.length() + n) * 0.8))


func _yildiz() -> ImageTexture:
	return _doku(64, func(p: Vector2) -> Color:
		var d := minf(absf(p.x) + absf(p.y) * 6.0, absf(p.y) + absf(p.x) * 6.0)
		return Color(1, 1, 1, clampf(smoothstep(0.95, 0.0, d) + smoothstep(0.4, 0.0, p.length()), 0.0, 1.0)))


func _misir() -> ImageTexture:
	return _doku(64, func(p: Vector2) -> Color:
		var a := 0.0
		for m: Vector2 in [Vector2(0.0, -0.35), Vector2(0.38, 0.02), Vector2(-0.36, 0.05), Vector2(0.12, 0.38), Vector2(-0.18, 0.36)]:
			a = maxf(a, smoothstep(0.50, 0.42, p.distance_to(m)))
		var golge := 1.0 - 0.35 * smoothstep(0.5, 0.0, p.length())
		return Color(golge, golge * 0.95, golge * 0.80, a))


func _iz_rengi() -> Texture2D:
	if not _dokular.has("iz"):
		_dokular["iz"] = _doku(32, func(p: Vector2) -> Color:
			return Color(0.42, 0.27, 0.22, smoothstep(1.0, 0.55, p.length()) * 0.75))
	return _dokular["iz"]


func _iz_egimi() -> Texture2D:
	if not _dokular.has("iz_egim"):
		_dokular["iz_egim"] = _doku(32, func(p: Vector2) -> Color:
			var u := p.length()
			var egim := smoothstep(0.35, 0.7, u) * smoothstep(1.0, 0.7, u) * 1.4
			var n := Vector3(-p.x / maxf(u, 0.01) * egim, -p.y / maxf(u, 0.01) * egim, 1.0).normalized()
			return Color(n.x * 0.5 + 0.5, n.y * 0.5 + 0.5, n.z * 0.5 + 0.5, 1.0))
	return _dokular["iz_egim"]
