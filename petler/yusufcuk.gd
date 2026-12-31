class_name Yusufcuk
extends Pet
## Rüzgâr, yusufçuk. Yanındayken omuz hizasında süzülür; Yarık'ta sırtına binilir (dunya/ucus.gd uçurur).

signal yere_indi

const OTURAK := Vector3(0, 0.02, -0.04)   ## kahramanın eyerdeki yeri
const YANINDA := 0.42                     ## yanında süzülürken boyu; binilince 1 olur

var can := 3                          ## uçarken üç vuruşta yere iner
var suren := false                    ## sırtında kahraman var

var _kanatlar := []


func _kur() -> void:
	if _model:
		_kanatlar = _model.find_children("kanat_*", "Node3D", true, false)
	scale = Vector3.ONE * YANINDA
	Ses.dongu(self, "vizilti", -14.0, 3.0).pitch_scale = 1.7


func _gizlenme() -> float:
	return 0.0 if suren else YAKINLIK


func _yasa(dt: float) -> void:
	if not suren:
		# kameranın önünden geçmesin diye yeri kahramana değil bakışa göredir: solda ve biraz ileride
		var bakis := Basis(Vector3.UP, kahraman.kamera.yon)
		scale = scale.lerp(Vector3.ONE * YANINDA, 1.0 - exp(-4.0 * dt))
		_suzul(kahraman.global_position - bakis.x * 2.5 - bakis.z * 1.3 + Vector3.UP * (1.9 + 0.18 * sin(_zaman * 1.2)), 9.0, dt)
	kanat_cirp()


func kanat_cirp() -> void:
	for k: Node3D in _kanatlar:
		var on := String(k.name).contains("_on_")
		k.rotation.z = (0.05 + 0.42 * sin(_zaman * 78.0 + (0.0 if on else 2.0))) * (1.0 if String(k.name).ends_with("sol") else -1.0)


## Sırtındaki kahramanla birlikte verilen yere ve duruşa getirir. burun yukarı, yatis sola pozitiftir.
func kondur(k: Kahraman, yer: Vector3, yon: float, burun := 0.0, yatis := 0.0) -> void:
	global_position = yer
	rotation = Vector3(-burun, yon, -yatis)
	k.global_position = yer + global_basis.orthonormalized() * OTURAK
	k.yon = Vector3(sin(yon), 0.0, cos(yon))
	k.beden.yon_kilidi = yon
	k.beden.rotation = rotation


func bindir(k: Kahraman) -> void:
	suren = true
	scale = Vector3.ONE
	k.bin(self)
	kondur(k, global_position, rotation.y)


## Kahramanı sırtından indirip verilen yere koyar.
func indir(k: Kahraman, yer: Vector3) -> void:
	suren = false
	k.in_()
	k.beden.yon_kilidi = NAN
	k.beden.rotation = Vector3(0, k.beden.rotation.y, 0)
	k.global_position = yer
	k.velocity = Vector3.ZERO
	k.reset_physics_interpolation()


## Yusufçuğu verilen yerde, binilmeye hazır bekletir.
static func hazirla(k: Kahraman, yer: Vector3, yon: float) -> Yusufcuk:
	Oyun.pet = "yusufcuk"
	if not Pet.yaninda is Yusufcuk:
		Pet.cagir(k)
	var y := Pet.yaninda as Yusufcuk
	y.suren = true
	y.scale = Vector3.ONE
	y.global_position = yer
	y.rotation = Vector3(0, yon, 0)
	y.reset_physics_interpolation()
	return y


## İniş sahnesi: uzaktan gelip yere konar, kahraman yanına atlar. gelis, konulan yere göre başlangıç noktasıdır.
static func kon(m: Mekan, konma: Vector3, gelis: Vector3, kamera: Vector3, inilen: Vector3) -> void:
	var k := m.kahraman
	Sinema.basla()
	var y := hazirla(k, konma + gelis, atan2(-gelis.x, -gelis.z))
	y.bindir(k)
	Sinema.kamera(konma + kamera, y, 50.0)
	Ses.cal("kanat_buyuk", konma)
	var yatay := gelis * Vector3(1, 0, 1)
	await y.ucur(k, [konma + gelis, konma + yatay * 0.58 + Vector3.UP * gelis.y * 0.87, konma + yatay * 0.17 + Vector3.UP * 4.0, konma], 2.8, true)
	Efekt.sac("kum" if Mekan.kumlu() else "toz", konma, 26, Vector3.UP, 4.0, 0.95, 1.4, 1.2)
	Ses.cal("inis", konma)
	y.indir(k, inilen + Vector3.UP * 0.05)
	k.kilitle()
	k.don(k.global_position + (k.global_position - konma) * Vector3(1, 0, 1))
	await Sinema.bekle(0.3)


## Kalkış sahnesi: kahraman yanına yürür, biner, kum savurarak havalanır; ekran kararır.
static func kalk(m: Mekan, konma: Vector3, gidis: Vector3, kamera: Vector3) -> void:
	var k := m.kahraman
	Sinema.basla()
	var y := hazirla(k, konma, atan2(gidis.x, gidis.z))
	var yan := y.global_basis.x
	Sinema.kamera(konma + kamera * 0.85, konma + Vector3.UP * 0.4, 48.0, 0.5)
	await k.yuru(m.zemine(konma + yan * 1.0))
	k.beden.oynat("topla")
	await Sinema.bekle(0.25)
	y.bindir(k)
	Ses.cal("pet", konma)
	await Sinema.bekle(0.5)
	Ses.cal("kanat_buyuk", konma)
	Efekt.sac("kum" if Mekan.kumlu() else "toz", konma, 30, Vector3.UP, 5.0, 0.95, 1.5, 1.2)
	Sinema.kamera(konma + kamera, y, 52.0, 0.5)
	await y.ucur(k, [konma, konma + Vector3.UP * 3.6 + gidis * 0.03, konma + gidis * 0.45 + Vector3.UP * 5.0, konma + gidis], 2.3)
	await Ekran.karart(0.35)
	Sinema.bitir(0.0)


## Ara sahnede kavis çizerek uçurur. yol: başlangıç, iki yönlendirme noktası, bitiş.
func ucur(k: Kahraman, yol: Array[Vector3], sure: float, inerek := false) -> void:
	var t := 0.0
	var burun := 0.0
	kondur(k, yol[0], atan2(yol[1].x - yol[0].x, yol[1].z - yol[0].z))
	reset_physics_interpolation()
	k.reset_physics_interpolation()
	while t < sure and not Sinema.atla:
		var dt := maxf(get_physics_process_delta_time(), 0.001)
		t += dt
		var u := minf(t / sure, 1.0)
		u = 1.0 - pow(1.0 - u, 1.8) if inerek else pow(u, 1.6)
		var yeni := yol[0].bezier_interpolate(yol[1], yol[2], yol[3], u)
		var v := (yeni - global_position) / dt
		var yatay := Vector2(v.x, v.z).length()
		var yon := lerp_angle(rotation.y, atan2(v.x, v.z), 1.0 - exp(-7.0 * dt)) if yatay > 0.8 else rotation.y
		burun = lerpf(burun, 0.38 if inerek and u > 0.75 and u < 0.97 else clampf(atan2(v.y, maxf(yatay, 2.0)), -0.8, 0.8) * 0.8, 1.0 - exp(-5.0 * dt))
		kondur(k, yeni, yon, burun, clampf(wrapf(yon - rotation.y, -PI, PI) / dt * 0.3, -0.7, 0.7))
		await get_tree().physics_frame
	kondur(k, yol[3], rotation.y)


## Akıncı vurunca ya da mermi değince.
func vuruldu() -> void:
	if not suren or can <= 0:
		return
	can -= 1
	Efekt.sars(0.6)
	Efekt.sac("zerre", global_position, 20, Vector3.UP, 4.0, 0.9)
	Ses.cal("pet_yara", global_position)
	if can <= 0:
		yere_indi.emit()
