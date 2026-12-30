class_name Karakter
extends Node3D
## Oyuncu olmayan insan: yerinde durur, yaklaşana bakar, konuşur, yürür. Bedeni kahramanınkiyle aynı betiktir.

var kim := "kameraman"               ## Sinema.konus'taki adı
var model := "kameraman"
var bosta := ""                      ## işi yokken yaptığı hareket (kahraman/hareketler.gd)
var yon := 0.0                       ## işi yokken baktığı yön
var ilgi := 7.0                      ## bu kadar yakındaki kahramana döner; 0 ise dönmez
var kati := true                     ## içinden geçilemez
var beden: Beden
var hiz := Vector3.ZERO


static func yeni(kim_: String, yon_derece := 0.0, bosta_ := "", model_ := "") -> Karakter:
	var k := Karakter.new()
	k.kim = kim_
	k.model = model_ if model_ != "" else kim_
	k.yon = deg_to_rad(yon_derece)
	k.bosta = bosta_
	return k


func _ready() -> void:
	beden = Beden.new()
	beden.name = "Beden"
	beden.add_child(Mekan.model_ac(model))
	add_child(beden)
	beden.rotation.y = yon
	beden.add_to_group("konusan_" + kim)
	if bosta != "":
		beden.oynat(bosta)
	if kati:
		var g := StaticBody3D.new()
		var s := CollisionShape3D.new()
		var k := CapsuleShape3D.new()
		k.radius = 0.28
		k.height = 1.4
		s.shape = k
		s.position.y = 0.7
		g.add_child(s)
		add_child(g)


func _physics_process(dt: float) -> void:
	var k := Dovus.kahraman
	var yakin := is_instance_valid(k) and k.global_position.distance_to(global_position) < ilgi
	var donecek := yon
	if hiz.length() > 0.2:
		donecek = atan2(hiz.x, hiz.z)
	elif yakin and bosta != "yaz" and bosta != "cekic":
		donecek = atan2(k.global_position.x - global_position.x, k.global_position.z - global_position.z)
	beden.bak = k.beden.parca("bas") if yakin else null
	beden.yon_kilidi = lerp_angle(beden.rotation.y, donecek, 1.0 - exp(-6.0 * dt))
	global_position += hiz * dt
	if bosta != "" and not beden.oynuyor():
		beden.oynat(bosta)
	if hiz != Vector3.ZERO and Mekan.simdiki and Mekan.simdiki.arazi:
		global_position.y = Mekan.zemin_yuksekligi(global_position)
	beden.guncelle(dt, hiz, true)


## Verilen noktaya yürür. Sahne atlanırsa doğrudan oraya konur.
func yuru(nokta: Vector3, sur := 3.0) -> void:
	var sinir := 8.0
	while sinir > 0.0 and not Sinema.atla:
		var fark := (nokta - global_position) * Vector3(1, 0, 1)
		if fark.length() < 0.12:
			break
		hiz = fark.normalized() * minf(sur, fark.length() * 5.0 + 0.4)
		sinir -= get_physics_process_delta_time()
		await get_tree().physics_frame
	hiz = Vector3.ZERO
	if Sinema.atla or sinir <= 0.0:
		global_position = Vector3(nokta.x, Mekan.zemin_yuksekligi(nokta), nokta.z)
	yon = beden.rotation.y


func bakilan(nokta: Vector3) -> void:
	yon = atan2(nokta.x - global_position.x, nokta.z - global_position.z)
