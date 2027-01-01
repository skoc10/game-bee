class_name Petek
extends Node3D
## Dev Kovan'ın içini örer: duvarı kaplayan gözler, altıgen karolu tabanlar, duvara yaslanan sarmal yollar ve kubbe.
## Parçalar aynı ağın kopyalarıdır; öbek öbek toplanıp MultiMesh ile çizilir. En sonda bitir() çağrılır.

const EN := 2.598                     ## gözün eni (sivri ucu yukarıda, köşe yarıçapı 1,5)
const SATIR := 2.25                   ## göz sıralarının arası
const KARO := 2.6                     ## karonun köşe yarıçapı
const ARKA := 1.95                    ## kabuk, gözlerin ağzından bu kadar geride durur

static var _aglar := {}

var _yerler := {}                     # [model, öbek] -> [Transform3D]
var _isilti := {}                     # [model, öbek] -> [Color]; r gözün parlaklığı
var _taban := PackedVector3Array()    # basılan yüzlerin üçgenleri
var _duvar := PackedVector3Array()    # duvarın üçgenleri
var _kabuk := SurfaceTool.new()       # gözlerin arkasındaki koyu kabuk
var _govde := SurfaceTool.new()       # sarmal yolların balmumu gövdesi
var _g := FastNoiseLite.new()


func _init() -> void:
	_g.seed = 5
	_g.frequency = 0.055
	_kabuk.begin(Mesh.PRIMITIVE_TRIANGLES)
	_govde.begin(Mesh.PRIMITIVE_TRIANGLES)


static func ag(model: String) -> Mesh:
	if not _aglar.has(model):
		var m := Mekan.model_ac(model)
		_aglar[model] = (m.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
		m.free()
	return _aglar[model]


## Tek parça koyar. obek: birlikte çizilenlerin numarası.
func parca(model: String, yer: Transform3D, obek := 0, isilti := 0.0) -> void:
	var a := [model, obek]
	if not _yerler.has(a):
		_yerler[a] = []
		_isilti[a] = []
	_yerler[a].append(yer)
	_isilti[a].append(Color(isilti, 0, 0))


# --- duvar ve kubbe --------------------------------------------------------

## Dik duvar. r: func(açı, yükseklik) -> yarıçap. bos: func(açı, yükseklik) -> bool, kapı gibi açık bırakılan yerler.
func duvar(orta: Vector3, sira: int, r: Callable, bos: Callable, obek := 0) -> void:
	var n := roundi(TAU * float(r.call(0.0, 0.0)) / EN)
	for s in sira:
		var y := (s + 0.5) * SATIR
		for i in n:
			var a := TAU * (i + 0.5 * (s % 2)) / n
			if bos.call(a, y):
				continue
			var yari: float = r.call(a, y)
			var disa := Vector3(cos(a), 0.0, sin(a))
			var t := Transform3D(Basis.looking_at(disa) * Basis.from_scale(Vector3(TAU * yari / n / EN * 1.004, 1.0, 1.0)), orta + disa * yari + Vector3.UP * y)
			_goz(t, obek + i * 8 / n + (8 if s * 2 > sira else 0))
	_kabugu_or(orta, sira, r, bos)


## Duvarın üstünü kapatan kubbe; tepesinde ışığın girdiği yuvarlak bir açıklık kalır.
func kubbe(orta: Vector3, yari: float, boy: float, delik: float, obek := 0) -> void:
	var n := roundi(TAU * yari / EN)
	var fi := 0.0
	var sira := 0
	while fi < PI * 0.5:
		var rr := yari * cos(fi)
		if rr < delik + 1.0:
			break
		if TAU * rr / n / EN < 0.74:        # gözler sıkışınca sıradaki göz sayısı azalır
			n = maxi(6, roundi(TAU * rr / EN * 0.92))
		var dik := Vector2(cos(fi) / yari, sin(fi) / boy).normalized()      # yüzeyin dışa bakan yönü
		for i in n:
			var a := TAU * (i + 0.5 * (sira % 2)) / n
			var disa := Vector3(cos(a) * dik.x, dik.y, sin(a) * dik.x)
			var yukari := Vector3(-cos(a) * dik.y, dik.x, -sin(a) * dik.y)
			var b := Basis.looking_at(disa, yukari) * Basis.from_scale(Vector3(TAU * rr / n / EN * 1.02, 1.0, 1.0))
			_goz(Transform3D(b, orta + Vector3(cos(a) * rr, boy * sin(fi) + SATIR * 0.5, sin(a) * rr)), obek + i * 4 / n)
		sira += 1
		fi += SATIR / Vector2(yari * sin(fi), boy * cos(fi)).length()
	var son := acos(clampf(delik / yari, 0.0, 1.0))
	var m := 14
	for j in m:
		for i in 48:
			var d := []
			for k: Vector2 in [Vector2(i, j), Vector2(i + 1, j), Vector2(i + 1, j + 1), Vector2(i, j + 1)]:
				var a := TAU * k.x / 48.0
				var f := son * k.y / m
				d.append(orta + Vector3(cos(a) * (yari + ARKA) * cos(f), (boy + ARKA) * sin(f) - 0.2, sin(a) * (yari + ARKA) * cos(f)))
			_kare(_kabuk, d[0], d[1], d[2], d[3])
			for v: Vector3 in [d[0], d[1], d[2], d[0], d[2], d[3]]:
				_duvar.append(v)


## Gözün türünü gürültü seçer: aynı türler öbeklenir, bazıları içeriden ışıldar.
func _goz(t: Transform3D, obek: int) -> void:
	var p := t.origin
	var bal := _g.get_noise_3d(p.x, p.y, p.z) + 0.10 * randf_range(-1.0, 1.0)
	var kapak := _g.get_noise_3d(p.x + 90.0, p.y * 1.3, p.z) + 0.12 * randf_range(-1.0, 1.0)
	var model := "goz_bos"
	if bal > 0.17:
		model = "goz_damla" if randf() < 0.13 else "goz_bal"
	elif kapak > 0.16:
		model = "goz_kapak"
	var isilti := maxf(0.0, _g.get_noise_3d(p.x, p.y + 60.0, p.z) * 3.4 - 0.25) * randf_range(0.5, 1.2) if model == "goz_bos" else 0.0
	parca(model, t.translated_local(Vector3(0, 0, randf_range(-0.10, 0.10))), obek, isilti)


func _kabugu_or(orta: Vector3, sira: int, r: Callable, bos: Callable) -> void:
	var n := 72
	for j in range(-1, sira):
		for i in n:
			if bos.call(TAU * (i + 0.5) / n, (maxi(j, 0) + 0.5) * SATIR):
				continue
			var d := []
			var ic := []
			for k: Vector2 in [Vector2(i, j), Vector2(i + 1, j), Vector2(i + 1, j + 1), Vector2(i, j + 1)]:
				var a := TAU * k.x / n
				var y := k.y * SATIR
				var yari: float = r.call(a, y)
				d.append(orta + Vector3(cos(a) * (yari + ARKA), y, sin(a) * (yari + ARKA)))
				ic.append(orta + Vector3(cos(a) * yari, y, sin(a) * yari))
			_kare(_kabuk, d[0], d[1], d[2], d[3])
			for v: Vector3 in [ic[0], ic[1], ic[2], ic[0], ic[2], ic[3]]:
				_duvar.append(v)


static func _kare(s: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, renk := Color.WHITE) -> void:
	s.set_color(renk)
	for v: Vector3 in [a, b, c, a, c, d]:
		s.add_vertex(v)


## İki yer arasında, z ekseni boyunca altıgen tünel. orta: ağzının tabandaki ortası, yari: iç yarıçapı (tabandan tepeye 2 katı).
func tunel(orta: Vector3, boy: float, yari: float) -> void:
	var n := 36
	var dilim := int(boy / 0.9) + 1
	for j in dilim:
		for i in n:
			var d := []
			for k: Vector2 in [Vector2(i, j), Vector2(i + 1, j), Vector2(i + 1, j + 1), Vector2(i, j + 1)]:
				var a := TAU * k.x / n
				var r := yari / cos(wrapf(a - PI / 6.0, 0.0, PI / 3.0) - PI / 6.0)      # tabanı ve tavanı düz altıgen
				var p := Vector3(cos(a) * r, yari + sin(a) * r, -boy * k.y / dilim)
				var oynak := 0.22 * _g.get_noise_3d(p.x * 9.0, p.y * 9.0, p.z * 9.0) * smoothstep(0.1, 0.8, p.y)
				d.append(orta + p + Vector3(cos(a), sin(a), 0.0) * oynak)
			_kare(_govde, d[3], d[2], d[1], d[0], Color(1, 1, 1) * (0.62 + 0.3 * absf(_g.get_noise_2d(i * 30.0, j * 25.0))))
			for v: Vector3 in [d[0], d[1], d[2], d[0], d[2], d[3]]:
				_duvar.append(v)


# --- basılan yerler --------------------------------------------------------

## Altıgen karolu düz taban. icinde: func(x, z) -> bool, karonun ortası için sorulur (dünya koordinatı).
func taban(y: float, orta: Vector3, genis: float, icinde: Callable, obek := 0) -> void:
	var en := KARO * 1.7320508
	var n := int(genis / en) + 2
	for q in range(-n, n + 1):
		for p in range(-n, n + 1):
			var m := Vector3(orta.x + en * (p + 0.5 * (absi(q) % 2)), y, orta.z + KARO * 1.5 * q)
			if absf(m.x - orta.x) > genis + en or not icinde.call(m.x, m.z):
				continue
			parca("doseme", Transform3D(Basis(Vector3.UP, (randi() % 6) * PI / 3.0), m + Vector3.UP * randf_range(-0.012, 0.012)), obek)
			_karo_yuzu(m)


func _karo_yuzu(m: Vector3) -> void:
	for j in 6:
		var a := PI / 6.0 + j * PI / 3.0
		var b := a + PI / 3.0
		_taban.append_array([m, m + Vector3(cos(b), 0.0, sin(b)) * KARO, m + Vector3(cos(a), 0.0, sin(a)) * KARO])


## Tek basamak: arkası (-Z) duvara döner.
func basamak(yer: Vector3, yon: float, olcek := 1.0, tur := 1, obek := 0) -> void:
	parca("basamak_%d" % tur, Transform3D(Basis(Vector3.UP, yon).scaled(Vector3.ONE * olcek), yer), obek)
	for j in 6:
		var a := PI / 6.0 + j * PI / 3.0 + yon
		var b := a + PI / 3.0
		_taban.append_array([yer, yer + Vector3(cos(b), 0.0, sin(b)) * KARO * olcek, yer + Vector3(cos(a), 0.0, sin(a)) * KARO * olcek])


## Duvar boyunca tırmanan yol. n: yolun ortasındaki sık noktalar. yari: yarı eni.
func yol(n: Array[Vector3], yari: float, obek := 0) -> void:
	var olcek := yari / (KARO * 1.7320508 * 1.32)
	var rota := Rota.kur(n)
	var adim := KARO * 1.5 * olcek
	var en := KARO * 1.7320508 * olcek
	for i in int(rota.uzunluk / adim) + 1:
		var s := minf(i * adim, rota.uzunluk - 0.01)
		for x: float in ([-en, 0.0, en] if i % 2 == 0 else [-en * 0.5, en * 0.5]):
			var b := Basis.looking_at(rota.ileri(s)) * Basis(Vector3.UP, (randi() % 6) * PI / 3.0)
			parca("doseme", Transform3D(b.scaled_local(Vector3.ONE * olcek * 1.015), rota.nokta(s, x, randf_range(-0.01, 0.012))), obek)
	# gövde: üstü yolun yüzü, altı duvara doğru kalınlaşan balmumu
	var kesit := [Vector2(-1.0, -0.10), Vector2(-1.02, -0.34), Vector2(-0.80, -0.78), Vector2(-0.2, -1.0), Vector2(0.4, -1.15), Vector2(1.0, -1.0), Vector2(1.02, -0.10)]
	var sag := 1.0 if _disari_sagda(n) else -1.0
	var dilim := int(rota.uzunluk / 1.0)
	for i in dilim:
		var s0 := rota.uzunluk * i / dilim
		var s1 := rota.uzunluk * (i + 1) / dilim
		for k in kesit.size() - 1:
			var a: Vector2 = kesit[k]
			var b: Vector2 = kesit[k + 1]
			_kare(_govde, _kenar(rota, s0, a, yari, sag), _kenar(rota, s0, b, yari, sag), _kenar(rota, s1, b, yari, sag), _kenar(rota, s1, a, yari, sag), Color(1, 1, 1) * lerpf(0.95, 0.35, k / 6.0))
		var ust: Array[Vector3] = [rota.nokta(s0, -yari, 0.0), rota.nokta(s0, yari, 0.0), rota.nokta(s1, yari, 0.0), rota.nokta(s1, -yari, 0.0)]
		_kare(_govde, ust[0] - Vector3.UP * 0.05, ust[3] - Vector3.UP * 0.05, ust[2] - Vector3.UP * 0.05, ust[1] - Vector3.UP * 0.05, Color(0.8, 0.8, 0.8))
		_taban.append_array([ust[0], ust[1], ust[2], ust[0], ust[2], ust[3]])


func _kenar(rota: Rota, s: float, k: Vector2, yari: float, sag: float) -> Vector3:
	var oynak := 0.16 * _g.get_noise_2d(s * 9.0, k.x * 40.0 + k.y * 90.0)
	return rota.nokta(s, k.x * sag * (yari + oynak), k.y + oynak * 1.5 if k.y < -0.2 else k.y)


func _disari_sagda(n: Array[Vector3]) -> bool:
	var a := (n[1] - n[0]) * Vector3(1, 0, 1)
	var b := (n[-1] - n[-2]) * Vector3(1, 0, 1)
	return a.cross(b).y > 0.0


# --- bitiş -----------------------------------------------------------------

## Toplananları çizilir ve çarpılır hâle getirir.
func bitir() -> void:
	for a: Array in _yerler:
		var c := MultiMesh.new()
		c.transform_format = MultiMesh.TRANSFORM_3D
		c.use_custom_data = true
		c.use_colors = Cizici.sade                 # tarayıcıdaki çizici, verilmeyen kopya rengini siyah sayar
		c.mesh = ag(a[0])
		c.instance_count = _yerler[a].size()
		for i in c.instance_count:
			if c.use_colors:
				c.set_instance_color(i, Color.WHITE)
			c.set_instance_transform(i, _yerler[a][i])
			c.set_instance_custom_data(i, _isilti[a][i])
		var g := MultiMeshInstance3D.new()
		g.multimesh = c
		if (a[0] as String).begins_with("goz_"):
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # gölgeyi arkadaki kabuk düşürür
		add_child(g)
	_yerler.clear()
	_isilti.clear()
	var koyu := StandardMaterial3D.new()
	koyu.albedo_color = Color(0.10, 0.045, 0.02)
	koyu.roughness = 0.9
	koyu.cull_mode = BaseMaterial3D.CULL_DISABLED
	_ciz(_kabuk, koyu)
	_ciz(_govde, load("res://malzeme/petek_ic.tres"))
	for u: PackedVector3Array in [_taban, _duvar]:
		if u.is_empty():
			continue
		var s := ConcavePolygonShape3D.new()
		s.backface_collision = true
		s.set_faces(u)
		var govde := StaticBody3D.new()
		var k := CollisionShape3D.new()
		k.shape = s
		govde.add_child(k)
		add_child(govde)
		var t := TriangleMesh.new()
		t.create_from_faces(u)
		var kutu := AABB(u[0], Vector3.ZERO)
		for v in u:
			kutu = kutu.expand(v)
		Mekan.simdiki.ucgen_ekle(t, kutu)


func _ciz(s: SurfaceTool, malzeme: Material) -> void:
	s.index()
	s.generate_normals()
	var m := s.commit()
	if m.get_surface_count() == 0:
		return
	var g := MeshInstance3D.new()
	g.mesh = m
	g.material_override = malzeme
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	add_child(g)
