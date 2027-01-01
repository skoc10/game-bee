class_name Mekan
extends Node3D
## Bütün mekânların ortak yanı: zemin, eşya yerleştirme, girişler, karşılaşmalar ve görev işaretleri.
## Her mekân bunu genişletip _kur() içinde kendini döşer.

const KAMERA_KATMANI := 16            ## yalnızca kameranın çarptığı kabuklar; kahraman ve arılar içinden geçer
const SUS_KATMANI := 32               ## direk gibi ince parçalar: kahramanı ve sahne kameralarını durdurur, oyun kamerası bunlarda zıplamaz
const AGZI_ACIK := ["konserve"]        ## içine girilince çıkılmaz ya da kamera sığmaz; ağızları kapalıymış gibi çarpışırlar

static var simdiki: Mekan
static var menu := false              ## ana menü arkasında duruyorsa kahraman ve arılar gelmez

var kimlik := ""                      ## veri/mekanlar.json'daki adı
var arazi: Arazi
var kum := true                       ## ayak izi ve kum tozu çıksın mı
var tasli := false                    ## arazinin üstünde kaya da var: basılan yer ışınla bulunur
var alt := -60.0                      ## bundan aşağı düşen kahraman geri gelir
var isaretler := {}                   ## ad -> yer: görevlerin ve pusulanın gösterdiği noktalar
var girisler := {"Baslangic": [Vector3.ZERO, 0.0]}   ## ad -> [yer, bakış yönü (derece)]
var yol: Array[Vector3] = []          ## girişten sona ana yol; iç mekânlarda pusula ve bot bunu izler
var rota: Rota                        ## iç mekânın ana yolu, başından uzaklıkla okunur
var kahraman: Kahraman
var hava: Environment                 ## mekânın ışığı ve sisi
var varis_kaydi := true               ## gelince yeri sessizce kaydedilsin mi

static var _sekiller := {}            # model adı -> çarpışma şekli

var _ucgenler := []                   # iç mekân kabuğunun üçgenleri: [TriangleMesh, AABB]


func _enter_tree() -> void:
	simdiki = self


func _exit_tree() -> void:
	if simdiki == self:
		simdiki = null


func _ready() -> void:
	_kur()
	if menu:
		return
	kahraman = (load("res://kahraman/kahraman.tscn") as PackedScene).instantiate()
	var g: Array = girisler.get(Gecis.giris, girisler.get("Baslangic"))
	kahraman.position = zemine(g[0], 0.05)
	kahraman.rotation.y = deg_to_rad(g[1])
	add_child(kahraman)
	Pet.cagir(kahraman)
	add_child(PusulaIzi.new())
	if varis_kaydi and Oyun.oldu("acilis") and (Oyun.mekan != kimlik or Oyun.giris != _varis_girisi()):
		Oyun.mekan = kimlik
		Oyun.giris = _varis_girisi()
		Oyun.kaydet()
	_basla()


## Yenilen ya da oyunu kapatan oyuncunun bu mekânda uyanacağı giriş. Sahneyle gelinen girişler için ezilir.
func _varis_girisi() -> String:
	return Gecis.giris if girisler.has(Gecis.giris) else "Baslangic"


## Mekânın döşenmesi.
func _kur() -> void:
	pass


## Kahraman geldikten sonra: karşılaşmalar, görevler, açılış sahneleri.
func _basla() -> void:
	pass


# --- her yerden sorulanlar -------------------------------------------------

## Düğümü bulunulan mekâna koyar.
static func ekle(dugum: Node3D, yer: Vector3) -> Variant:
	dugum.position = yer
	simdiki.add_child(dugum)
	return dugum


static func kumlu() -> bool:
	return simdiki != null and simdiki.kum


## Güneş görmeyen mekân: ateş böceği burada işe yarar.
static func karanlik() -> bool:
	return simdiki != null and simdiki.kimlik in ["magara", "maden", "kovan_ici"]


static func alt_sinir() -> float:
	return simdiki.alt if simdiki else -100.0


## Verilen noktanın altındaki zeminin yüksekliği.
static func zemin_yuksekligi(yer: Vector3) -> float:
	if simdiki == null:
		return 0.0
	if simdiki.arazi and not simdiki.tasli:
		return simdiki.arazi.yukseklik(yer.x, yer.z)
	var c := simdiki.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(yer + Vector3.UP * 0.6, yer + Vector3.DOWN * 24.0, 1))
	if c.is_empty() and simdiki.arazi:
		return simdiki.arazi.yukseklik(yer.x, yer.z)
	if c.is_empty():      # fizik daha hazır değilse ya da nokta kabuğun içinde kaldıysa
		c = simdiki.kabuga(yer + Vector3.UP * 1.2, Vector3.DOWN)
	return c.position.y if not c.is_empty() else yer.y - 24.0


## Noktanın üstündeki boşluk; açık havada sonsuz sayılır.
func tavan(yer: Vector3) -> float:
	if arazi:
		return 99.0
	var c := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(yer + Vector3.UP * 0.3, yer + Vector3.UP * 30.0, 1))
	return c.position.y - yer.y if not c.is_empty() else 30.0


## Görevin (ya da pusulada aranan yerin) işaretine giderken varılacak ilk nokta.
func siradaki_nokta(yer: Vector3, isaret := "") -> Vector3:
	if isaret == "":
		isaret = hedef_isareti()
	if not isaretler.has(isaret):
		return Vector3.INF
	var son: Vector3 = isaretler[isaret]
	if yol.is_empty():
		return son
	var i := _yoldaki_yeri(yer)
	var j := _yoldaki_yeri(son)
	if absf(i - j) < 1.0:
		return son
	var k := clampi(floori(i) + 1 if j > i else ceili(i) - 1, 0, yol.size() - 1)
	if Vector2(yol[k].x - yer.x, yol[k].z - yer.z).length() < 1.2:      # varılmış sayılır, bir sonrakine
		k = clampi(k + (1 if j > i else -1), 0, yol.size() - 1)
	return yol[k]


## Sıradaki görevin bu mekândaki işareti; görev başka yerdeyse oraya giden kapının işareti.
func hedef_isareti() -> String:
	var g := Oyun.hedef()
	return g.isaret if g.mekan == kimlik else isarete(g.mekan)


## Listedeki bir yere buradan gidilirken varılacak işaret. Yer başka bir mekânın içinden geçiyorsa zincir izlenir:
## Maden'e Karakol'dan, Karakol'a Kum Meydanı'ndaki yusufçuktan gidilir.
func isarete(aranan: String) -> String:
	var liste: Dictionary = Veri.al("mekanlar")
	var gorulen := []
	while aranan not in gorulen:
		gorulen.append(aranan)
		var yer: Dictionary = liste.get(aranan, {}).get("yer", {})
		if yer.is_empty():
			break
		if yer.mekan == kimlik:
			return yer.isaret
		aranan = yer.mekan
	return "cikis"


## Noktanın yol üzerindeki yeri: 2.5, ikinci ile üçüncü noktanın ortası demektir.
func _yoldaki_yeri(yer: Vector3) -> float:
	var en_iyi := INF
	var sonuc := 0.0
	for i in yol.size() - 1:
		var ara := yol[i + 1] - yol[i]
		var u := clampf((yer - yol[i]).dot(ara) / ara.length_squared(), 0.0, 1.0)
		var uzak := (yol[i] + ara * u).distance_squared_to(yer)
		if uzak < en_iyi:
			en_iyi = uzak
			sonuc = i + u
	return sonuc


# --- döşeme ----------------------------------------------------------------

## yari_z verilirse alan z boyunca uzun bir dikdörtgendir.
func arazi_kur(orta: Vector2, yari: float, bicim: Callable, malzeme: Material, ufuk := 260.0, yari_z := 0.0) -> void:
	arazi = Arazi.new()
	arazi.name = "Kum"
	arazi.orta = orta
	arazi.yari = yari
	arazi.yari_z = yari_z
	arazi.ufuk = ufuk
	arazi.bicim = bicim
	arazi.malzeme = malzeme
	add_child(arazi)
	arazi.kur()


## (x, z) ya da (x, _, z) noktasını zemine oturtur. İç mekânda noktanın altındaki tabanı bulur.
func zemine(yer: Variant, ustu := 0.0) -> Vector3:
	var x: float = yer.x
	var z: float = yer.y if yer is Vector2 else yer.z
	if arazi:
		return Vector3(x, arazi.yukseklik(x, z) + ustu, z)
	var y: float = yer.y if yer is Vector3 else 0.0
	var c := kabuga(Vector3(x, y + 1.6, z), Vector3.DOWN)
	return Vector3(x, (c.position.y if not c.is_empty() else y) + ustu, z)


## İç mekânın kabuğunu koyar (blender/ic.py üretir), ana yolu doldurur.
func ic_kur(ad: String, yol_olsun := true) -> Node3D:
	var n := model_ac(ad)
	n.name = "Kabuk_" + ad
	add_child(n)
	carpisma_ekle(n, ad)
	for g: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		_ucgenler.append([g.mesh.generate_triangle_mesh(), g.get_aabb()])
	if yol_olsun:
		for p: Array in Veri.al("ic_mekanlar")[ad].yollar[0]:
			yol.append(Vector3(p[0], p[1], p[2]))
		rota = Rota.kur(yol)
	return n


## Kodla örülen duvar ve tabanların üçgenleri de kabuktan sayılır (dunya/petek.gd).
func ucgen_ekle(ag: TriangleMesh, kutu: AABB) -> void:
	_ucgenler.append([ag, kutu])


## Kabuğun, verilen noktadan bakılınca görünen yeri: {position, normal} ya da boş. Fizik henüz hazır değilken de çalışır.
func kabuga(bas: Vector3, yon: Vector3) -> Dictionary:
	var en_iyi := {}
	for u: Array in _ucgenler:
		if (u[1] as AABB).grow(0.1).intersects_ray(bas, yon) == null:
			continue
		var c: Dictionary = (u[0] as TriangleMesh).intersect_ray(bas, yon)
		if not c.is_empty() and (en_iyi.is_empty() or bas.distance_squared_to(c.position) < bas.distance_squared_to(en_iyi.position)):
			en_iyi = c
	return en_iyi


## Kabuğun duvarına ya da tavanına, yüzeyine dik duracak biçimde eşya asar.
func duvara(model: String, bas: Vector3, yon: Vector3, olcek := 1.0, gomme := 0.0) -> Node3D:
	var c := kabuga(bas, yon.normalized())
	if c.is_empty():
		return null
	var n := model_ac(model)
	var dik: Vector3 = c.normal if (c.normal as Vector3).dot(yon) < 0.0 else -c.normal
	var on := Vector3.UP if absf(dik.y) < 0.8 else Vector3.BACK
	n.transform = Transform3D(Basis.looking_at(-dik.cross(on).cross(dik).normalized(), dik).scaled(Vector3.ONE * olcek), c.position - dik * gomme)
	add_child(n)
	return n


## İç mekânda duvar dibinde bir nokta: ana yolun s metresinde, sağda (1) ya da solda (-1), duvardan pay kadar içeride.
func kenar(s: float, taraf: float, pay := 0.7) -> Vector3:
	var yan := rota.yan(s) * taraf
	var p := rota.yer(s) + Vector3.UP
	var c := kabuga(p, yan)
	var n: Vector3 = c.position if not c.is_empty() else p + yan * 3.0
	return zemine(n - yan * pay - Vector3.UP)


## Modelin eski adlı malzemesini yenisiyle değiştirir (malzeme/ klasöründeki adlar).
static func malzeme_degis(n: Node3D, eski: String, yeni: String) -> void:
	for g: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for i in g.mesh.get_surface_count():
			var m := g.mesh.surface_get_material(i)
			if m and m.resource_path.ends_with("/%s.tres" % eski):
				g.set_surface_override_material(i, load("res://malzeme/%s.tres" % yeni))


## Bu kadar uzaktan sonra çizilmez; küçük süsler için.
static func uzakta_gizle(n: Node3D, uzak: float) -> void:
	for g: GeometryInstance3D in n.find_children("*", "GeometryInstance3D", true, false):
		g.visibility_range_end = uzak
		g.visibility_range_end_margin = 4.0
		g.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF


## Düşünce ya da değince canı biraz götürüp kahramanı son bastığı yere döndüren kutu: kor çukuru, uçurum.
func tehlike(yer: Vector3, boy: Vector3, kor := false) -> Area3D:
	var a := Area3D.new()
	a.collision_layer = 0
	a.collision_mask = 2
	var s := CollisionShape3D.new()
	var k := BoxShape3D.new()
	k.size = boy
	s.shape = k
	a.add_child(s)
	a.position = yer
	add_child(a)
	a.body_entered.connect(func(b: Node3D) -> void:
		if b is Kahraman:
			if kor:
				Efekt.sac("kor", b.global_position, 40, Vector3.UP, 7.0, 0.8, 1.4, 0.4)
				Ses.cal("sonme", b.global_position)
			(b as Kahraman).dustu())
	return a


## Bölümün son görevi bittiyse lisansa damga vurur ve sıradaki bölümü söyler.
func bolum_sonu() -> void:
	var no := Oyun.bolum() - 1 if Oyun.hedef().kimlik != "son" else 6
	if Oyun.damga >= no:
		return
	await Odul.damga(no, bolum_adi(no + 1) if no < 6 else "")


## "Bölüm 3" -> "Karakol"
static func bolum_adi(no: int) -> String:
	for m: Dictionary in Veri.al("mekanlar").values():
		if m.get("alt", "") == "Bölüm %d" % no:
			return m.ad
	return ""


## Modeli yerleştirir. don derece, gomme kuma gömülme payıdır. carpisma: "ag", "kabuk", "sus" (yalnız kahramana engel) ya da "yok".
func koy(model: String, yer: Variant, don := Vector3.ZERO, olcek := 1.0, ustu := 0.0, carpisma := "ag", ust: Node = null) -> Node3D:
	var n := model_ac(model)
	n.name = model.capitalize().replace(" ", "")
	n.position = zemine(yer, ustu)
	n.rotation_degrees = don
	n.scale = Vector3.ONE * olcek
	(ust if ust else self).add_child(n, true)
	if carpisma == "sus":
		sus_engeli(n, model, "ag")
	elif carpisma != "yok":
		carpisma_ekle(n, model, "kabuk" if model in AGZI_ACIK else carpisma)
	return n


## Modeli açar: bizim ürettiğimiz (model/) ya da hazır (model/hazir/) olabilir.
static func model_ac(ad: String) -> Node3D:
	var yol := "res://model/%s.glb" % ad
	return (load(yol if ResourceLoader.exists(yol) else "res://model/hazir/%s.gltf" % ad) as PackedScene).instantiate()


static func carpisma_ekle(n: Node3D, model: String, tur := "ag") -> StaticBody3D:
	var govde := StaticBody3D.new()
	var parcalar := n.find_children("*", "MeshInstance3D", true, false)
	if n is MeshInstance3D:
		parcalar.append(n)
	n.add_child(govde)
	for g: MeshInstance3D in parcalar:
		var anahtar := "%s/%s/%s" % [model, g.name, tur]
		if not _sekiller.has(anahtar):
			_sekiller[anahtar] = g.mesh.create_trimesh_shape() if tur == "ag" else g.mesh.create_convex_shape(true, true)
		var s := CollisionShape3D.new()
		s.shape = _sekiller[anahtar]
		govde.add_child(s)
		s.global_transform = g.global_transform
	return govde


## İnce süsün engeli: yalnızca kahramanı durdurur.
static func sus_engeli(n: Node3D, model: String, tur := "kabuk") -> StaticBody3D:
	var govde := carpisma_ekle(n, model, tur)
	govde.collision_layer = SUS_KATMANI
	govde.collision_mask = 0
	return govde


## carpisma_ekle ile kurulmuş bir parçanın şekli.
static func carpisma_sekli(model: String, parca: String, tur := "ag") -> Shape3D:
	return _sekiller.get("%s/%s/%s" % [model, parca, tur])


## Görünmez duvar kutusu.
func duvar(yer: Vector3, boy: Vector3, don := 0.0) -> StaticBody3D:
	var b := StaticBody3D.new()
	var s := CollisionShape3D.new()
	var k := BoxShape3D.new()
	k.size = boy
	s.shape = k
	b.add_child(s)
	b.position = yer
	b.rotation_degrees.y = don
	add_child(b)
	return b


func isaretle(ad: String, yer: Vector3) -> void:
	isaretler[ad] = yer


func giris(ad: String, yer: Vector3, yon := 0.0) -> void:
	girisler[ad] = [yer, yon]


## Kahraman içine girince bir kez iş yapan alan.
func bolge(yer: Vector3, yaricap: float, is_: Callable, bir_kez := true) -> Area3D:
	var a := Area3D.new()
	a.collision_layer = 0
	a.collision_mask = 2
	var s := CollisionShape3D.new()
	var k := SphereShape3D.new()
	k.radius = yaricap
	s.shape = k
	a.add_child(s)
	a.position = yer
	add_child(a)
	a.body_entered.connect(func(_b: Node3D) -> void:
		if bir_kez:
			a.queue_free()
		is_.call())
	return a


## Fotoğraf makinesi. yon, kahramanın poz verirken baktığı yön (derece, 0 = +Z).
func fotograf(giris_adi: String, yer: Vector3, yon := 0.0, olcek := 1.0, gorev := "") -> FotografMakinesi:
	var f := FotografMakinesi.new()
	f.giris = giris_adi
	f.olcek = olcek
	f.uzaklik = 5.4 * olcek + 0.6
	f.gorev = gorev
	f.position = yer
	f.rotation_degrees.y = yon
	add_child(f)
	if not girisler.has(giris_adi):
		giris(giris_adi, yer, yon)
	return f


## Eşya sandığı. altin doluysa içinden o kalıcı gelişme çıkar.
func sandik(olay: String, yer: Vector3, yon := 0.0, altin := "", hazir := {}, gizli := false) -> Sandik:
	var s := Sandik.new()
	s.olay = olay
	s.altin = altin
	s.hazir = hazir
	s.gizli = gizli
	s.position = yer
	s.rotation_degrees.y = yon
	add_child(s)
	return s


func boss_alani(olay: String, tur: String, yer: Vector3, yaricap: float, sahne := Callable()) -> BossAlani:
	var b := BossAlani.new()
	b.olay = olay
	b.tur = tur
	b.yaricap = yaricap
	b.sahne = sahne
	b.position = yer
	add_child(b)
	return b


## Konuşulan karakter. yon baktığı yön, 0 = +Z.
func karakter(kim: String, yer: Vector3, yon := 0.0, bosta := "", model := "") -> Karakter:
	var k := Karakter.yeni(kim, yon, bosta, model)
	k.position = yer
	add_child(k)
	return k


## Boss yenilince Kameraman kendiliğinden gelir: uzaktan bir flaş patlar, oyun kaydedilir.
func kendiliginden_kaydet(giris_adi: String) -> void:
	if not is_instance_valid(kahraman):
		return
	Ekran.parla(Color.WHITE, 0.7, 0.6)
	Ses.cal("flas")
	FotografMakinesi.fotograf_al(get_tree(), kahraman.global_position + kahraman.yon * 2.4 + Vector3.UP * 1.1, kahraman.global_position + Vector3.UP * 0.95)
	Oyun.mekan = kimlik
	Oyun.giris = giris_adi
	Oyun.iyiles(Oyun.en_cok_can())
	Oyun.kaydet()
	Ekran.bildir("Kameraman uzaktan çekti. Oyun kaydedildi.", Tema.YESIL)


## Kapalı mekânda metaller çevrelerini yansıtsın diye: verilen kutunun içi bir kez çekilir. Yoksa gölgede kapkara kalırlar.
func yansima(orta: Vector3, boy: Vector3, goz := 0.0) -> void:
	var a := ReflectionProbe.new()
	a.size = boy
	a.origin_offset = Vector3(0, goz, 0)
	a.position = orta
	a.interior = true
	a.ambient_mode = ReflectionProbe.AMBIENT_DISABLED      # genel ışık mekânınki kalsın
	a.max_distance = 60.0
	a.intensity = 1.6
	add_child(a)


## Yanına gelince E ile yapılan iş.
func etkilesim(yer: Vector3, metin: String, is_: Callable, mesafe := 2.4) -> Etkilesim:
	var e := Etkilesim.new()
	e.metin = metin
	e.mesafe = mesafe
	e.position = yer
	add_child(e)
	e.etkilesildi.connect(func(_k: Kahraman) -> void: is_.call())
	return e


## Başka bir mekâna açılan kapı. Kilitliyse nedenini söyler.
func kapi(yer: Vector3, metin: String, hedef: String, isaret := "Baslangic", acik := Callable(), mesafe := 3.4) -> Etkilesim:
	var e := Etkilesim.new()
	e.metin = metin
	e.mesafe = mesafe
	e.position = yer
	e.set_meta("kapi", hedef)
	add_child(e)
	e.etkilesildi.connect(func(_k: Kahraman) -> void:
		var neden: String = acik.call() if acik.is_valid() else ""
		if neden != "":
			Ekran.bildir(neden, Tema.KIRMIZI)
		else:
			Gecis.git(hedef, isaret))
	return e


## Kibriti tazeleyen köz.
func koz(yer: Vector3, olcek := 0.45) -> Koz:
	var k := Koz.new()
	k.olcek = olcek
	k.position = yer
	add_child(k)
	return k


## Yakılabilen dev mum.
func mum(olay: String, yer: Vector3, olcek := 1.0) -> Mum:
	var m := Mum.new()
	m.olay = olay
	m.olcek = olcek
	m.position = yer
	add_child(m)
	return m


## Kırılınca malzeme veren damar.
func yatak(olay: String, yer: Vector3, malzeme := "komur", adet := 3, model := "komur_2", olcek := 0.55) -> Yatak:
	var y := Yatak.new()
	y.olay = olay
	y.malzeme = malzeme
	y.adet = adet
	y.model = model
	y.olcek = olcek
	y.position = yer
	add_child(y)
	return y


## Bir öbek düşman. liste: [[tür, x, z], ...]
func bulusma(olay: String, yer: Vector3, yaricap: float, dalgalar: Array, kapali := false) -> Bulusma:
	var b := Bulusma.new()
	b.olay = olay
	b.yaricap = yaricap
	b.dalgalar = dalgalar
	b.kapali = kapali
	b.position = yer
	add_child(b)
	return b


## gokte ise gökyüzündeki güneş de oraya taşınır.
func gunes(yon: Vector3, renk: Color, enerji: float, golge_uzakligi := 45.0, gokte := false) -> DirectionalLight3D:
	if gokte and hava and hava.sky:
		hava.sky = hava.sky.duplicate()
		hava.sky.sky_material = hava.sky.sky_material.duplicate()
		(hava.sky.sky_material as ShaderMaterial).set_shader_parameter("gunes", yon.normalized())
	var g := DirectionalLight3D.new()
	g.name = "Gunes"
	add_child(g)
	g.look_at_from_position(yon.normalized() * 20.0, Vector3.ZERO)
	g.light_color = renk
	g.light_energy = enerji
	g.light_volumetric_fog_energy = 1.25
	g.light_angular_distance = 0.7
	g.shadow_enabled = true
	g.shadow_blur = 1.3
	g.directional_shadow_split_1 = 0.12
	g.directional_shadow_max_distance = golge_uzakligi
	if Cizici.sade:
		g.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		g.directional_shadow_split_1 = 0.24
	return g


func ortam(dosya: String) -> Environment:
	var w := WorldEnvironment.new()
	w.name = "Ortam"
	w.environment = (load(dosya) as Environment).duplicate()
	add_child(w)
	hava = w.environment
	if Cizici.sade:
		Cizici.havayi_uyarla(self, hava, dosya.ends_with("_ic.tres"))
	return hava


func isik(yer: Vector3, renk: Color, enerji := 2.0, menzil := 8.0, golge := false, ust: Node = null) -> OmniLight3D:
	var o := OmniLight3D.new()
	o.position = yer
	o.light_color = renk
	o.light_energy = enerji
	o.omni_range = menzil
	o.shadow_enabled = golge
	o.distance_fade_enabled = true
	o.distance_fade_begin = 38.0
	o.distance_fade_length = 10.0
	(ust if ust else self).add_child(o)
	return o


## Tabelanın üstüne kazınmış yazı.
func yazi(metin: String, yer: Vector3, yon := 0.0) -> Label3D:
	var l := Label3D.new()
	l.text = metin
	l.font = Tema.yazi()
	l.font_size = 96
	l.pixel_size = 0.0042
	l.outline_size = 0
	l.modulate = Color(0.30, 0.13, 0.06)
	l.shaded = true
	l.position = yer + Basis(Vector3.UP, deg_to_rad(yon)) * Vector3(0.0, 0.0, 0.14)
	l.rotation_degrees.y = yon
	add_child(l)
	return l
