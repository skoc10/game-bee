class_name Surus
extends Node3D
## Yol üstünde kendiliğinden ilerleyen sürüşlerin ortak yanı: kayma, vagon ve uçuş.
## Oyuncu yalnızca yana ve yukarı gider; yer, yola göre (s ileri, x sağa, y yukarı) tutulur.

signal bitti

var rota: Rota
var kahraman: Kahraman
var binek: Node3D
var s := 0.0
var x := 0.0
var y := 0.0
var hiz := 0.0                       ## ileri hız (m/sn)
var hiz_x := 0.0
var hiz_y := 0.0
var genis := 4.4                     ## yana en çok bu kadar gidilir
var bitis := 3.0                     ## yolun sonuna bu kadar kala biter
var suruyor := false
var engeller: Array[Dictionary] = [] ## {s, x, y, r, h, dugum, tur}; h engelin boyu, isteğe bağlı gx yana yarı genişliği
var paralar: Array[Dictionary] = []  ## {s, x, y, dugum}

var _carpma := 0.0                   # çarptıktan sonra kısa süre yeniden çarpmaz
var _kam_yolu := NAN                 # kameranın en son uyduğu yol yönü


func basla(k: Kahraman, b: Node3D) -> void:
	kahraman = k
	binek = b
	k.mesaleyi_sondur()
	k.bin(b)
	suruyor = true
	yerlestir(0.016)
	k.kamera.yon = atan2(-rota.ileri(s).x, -rota.ileri(s).z)
	reset_physics_interpolation()
	k.reset_physics_interpolation()


func _physics_process(dt: float) -> void:
	if not suruyor or not is_instance_valid(kahraman):
		return
	_carpma = maxf(0.0, _carpma - dt)
	ilerle(dt, Input.get_axis("sola", "saga") if kahraman.girdi_acik() else 0.0)
	s += hiz * dt
	x = clampf(x + hiz_x * dt, -genis, genis)
	if absf(x) >= genis:
		hiz_x = 0.0
	yerlestir(dt)
	_degenler()
	if s >= rota.uzunluk - bitis:
		suruyor = false
		bitti.emit()


## Alt sınıf: hızları günceller. yana -1 ile 1 arasında basılan yön.
func ilerle(_dt: float, _yana: float) -> void:
	pass


## Bineği ve kahramanı yola göre yerine koyar; kamera gidişe döner.
func yerlestir(dt: float) -> void:
	var c := rota.cerceve(s)
	var yer := rota.nokta(s, x, y + taban(x))
	binek.global_position = yer
	var yatis := clampf(-hiz_x * 0.045, -0.5, 0.5)
	binek.global_basis = Basis(c * Basis(Vector3.BACK, yatis)).orthonormalized() * Basis(Vector3.UP, PI)
	kahraman.global_position = yer + oturak()
	var ileri := rota.ileri(s)
	kahraman.yon = (ileri * Vector3(1, 0, 1)).normalized()
	kahraman.beden.yon_kilidi = atan2(ileri.x, ileri.z)
	kahraman.beden.rotation.x = -asin(clampf(ileri.y, -0.9, 0.9)) * 0.7
	kahraman.beden.rotation.z = -yatis
	kahraman.velocity = ileri * hiz
	kamerayi_cevir(rota.ileri(s + 6.0), 3.5, 0.8, dt)


## Kamera yola döner. Oyuncu bir arıya nişan alırken ya da fareyle bakınırken serbesttir, yalnızca yolun kıvrımına uyar;
## fare durduktan bekle saniye sonra yeniden yola döner. Yola ne kadar döndüğünü (0-1) verir.
func kamerayi_cevir(on: Vector3, cabukluk: float, bekle: float, dt: float) -> float:
	var kam := kahraman.kamera
	var yol := atan2(-on.x, -on.z)
	var kivrim := 0.0 if is_nan(_kam_yolu) else wrapf(yol - _kam_yolu, -PI, PI)
	_kam_yolu = yol
	var pay := 0.0 if kahraman.nisanda and is_instance_valid(kahraman._hedef) else smoothstep(bekle, bekle + 0.8, kam.fareden_beri)
	kam.yon = lerp_angle(wrapf(kam.yon + kivrim * (1.0 - pay), -PI, PI), yol, 1.0 - exp(-cabukluk * pay * dt))
	return pay


## Yolun ortasına göre zeminin yüksekliği.
func taban(_x: float) -> float:
	return 0.0


func oturak() -> Vector3:
	return Vector3.UP * 0.1


func _degenler() -> void:
	for e in engeller:
		if absf(e.s - s) < e.r + hiz * 0.02 and absf(e.x - x) < e.get("gx", e.r) + 0.45 and y < e.y + e.h and y + 1.3 > e.y and _carpma <= 0.0:
			_carpma = 0.9
			carpti(e)
	for p: Dictionary in paralar.duplicate():
		if absf(p.s - s) < 1.4 and absf(p.x - x) < 1.25 and absf(p.y - y - 0.6) < 1.5:
			paralar.erase(p)
			Oyun.ekle("para", 1)
			Ses.cal("para", Vector3.INF, -9.0, randf_range(0.95, 1.1))
			Efekt.sac("yildiz", (p.dugum as Node3D).global_position, 5, Vector3.UP, 2.0, 0.9)
			(p.dugum as Node3D).queue_free()


func carpti(_e: Dictionary) -> void:
	pass


func para_koy(ps: float, px: float, py := 0.0) -> void:
	var m := Ganimet.model("para")
	m.scale = Vector3.ONE * 1.7
	for g: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
		g.material_override = load("res://malzeme/sikke_isil.tres")      # hızla geçerken uzaktan seçilsin
	add_child(m)
	m.global_position = rota.nokta(ps, px, py + taban(px) + 0.7)
	m.rotation.y = rota.cerceve(ps).get_euler().y
	paralar.append({"s": ps, "x": px, "y": py, "dugum": m})


func _process(dt: float) -> void:
	for p in paralar:
		(p.dugum as Node3D).rotation.y += 2.6 * dt


## Bot: önündeki engellerin arasından en boş yere yönelir.
func bot(b: Bot) -> void:
	var en_iyi := 0.0
	var puan := -INF
	for i in 9:
		var yer := lerpf(-genis, genis, i / 8.0)
		var p := -absf(yer - x) * 0.25
		for e in engeller:
			var ara: float = e.s - s
			if ara > -1.0 and ara < maxf(16.0, hiz * 1.5) and absf(e.x - yer) < e.r + 1.0 and e.h > 0.7:
				p -= 60.0 / maxf(3.0, ara)
		if p > puan:
			puan = p
			en_iyi = yer
	if absf(en_iyi - x) > 0.3:
		b._bas("saga" if en_iyi > x else "sola")
	for e in engeller:
		if e.s - s > 0.5 and e.s - s < hiz * 0.28 and absf(e.x - x) < e.r + 0.8:
			b._bas("zipla")
