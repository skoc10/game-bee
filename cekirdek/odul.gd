extends Node
## Bütün ödül anları: yeni eşya, yeni silah, seviye atlama, boss gücü, lisans damgası.
## Aynı tür sahne üçüncü seferden sonra kısalır.

var _gosterilen := {}
var _atlanan := 0                    # sahne bitince gösterilecek seviye sayısı
var _isik: OmniLight3D


func _ready() -> void:
	Oyun.seviye_atladi.connect(seviye)


## Kahraman eşyayı başının üstüne kaldırır, kamera önüne geçer, adı yazar.
func goster(model: String, ust: String, alt: String, renk := Tema.BAL, sure := 2.4) -> void:
	var k := Dovus.kahraman
	if not is_instance_valid(k):
		return
	var kez: int = _gosterilen.get(ust, 0)
	_gosterilen[ust] = kez + 1
	if kez >= 2:
		sure = minf(sure, 1.4)
	Sinema.basla()
	var g := k.global_position
	k.yon = _bos_yon(k)
	var on := k.yon
	k.beden.duygu = "mutlu"
	k.beden.oynat("goster")
	for yan: String in ["sag", "sol"]:
		k.beden.tak(yan, null)
		k.beden.bicak_goster(yan, false)
	var esya := Ganimet.model(model)
	esya.scale = Vector3.ONE * _sigdir(esya)
	var tasiyici := Node3D.new()
	tasiyici.add_child(esya)
	Mekan.ekle(tasiyici, g + Vector3.UP * 1.72 + on * 0.10)
	_isik = Mekan.simdiki.isik(g + Vector3.UP * 2.3 + on * 0.5, renk, 3.2, 5.0)
	Ses.cal("odul")
	Efekt.sac("yildiz", g + Vector3.UP * 1.7, 14, Vector3.UP, 2.6, 1.0, 1.2, 0.2)
	Ekran.baslik(ust, alt, sure, true)
	Sinema.kamera(g + on * 3.1 + on.cross(Vector3.UP) * 0.9 + Vector3.UP * 1.0, g + Vector3.UP * 1.18, 42.0)
	var t := 0.0
	Sinema.kamera(g + on * 2.7 - on.cross(Vector3.UP) * 0.5 + Vector3.UP * 1.2, g + Vector3.UP * 1.22, 40.0, sure + 0.4)
	while t < sure and not Sinema.atla:
		t += get_process_delta_time()
		tasiyici.rotation.y += get_process_delta_time() * 2.0
		if randf() < 0.15:
			Efekt.sac("zerre", tasiyici.global_position, 1, Vector3.UP, 0.8, 1.0, 1.0, 0.35)
		await get_tree().process_frame
	tasiyici.queue_free()
	_isik.queue_free()
	k.beden.birak()
	k.silahi_tak()
	await Sinema.bitir(0.5)


## Kameranın önüne kimse girmesin: kahramanın baktığı yöne en yakın boş yön.
func _bos_yon(k: Kahraman) -> Vector3:
	var uzay := k.get_world_3d().direct_space_state
	for aci: float in [0.0, 0.9, -0.9, 1.7, -1.7, 2.5, -2.5]:
		var y := k.yon.rotated(Vector3.UP, aci)
		var bos := true
		for yan: float in [-0.7, 0.0, 0.7]:
			var bas := k.global_position + Vector3.UP * 0.9
			var isin := PhysicsRayQueryParameters3D.create(bas, bas + y * 3.4 + y.cross(Vector3.UP) * yan, 1 | Mekan.SUS_KATMANI)
			if not uzay.intersect_ray(isin).is_empty():
				bos = false
				break
		if bos:
			return y
	return k.yon


## Modelin en büyük kenarını yarım metreye getiren ölçek.
func _sigdir(n: Node3D) -> float:
	var en := 0.05
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		var k := m.get_aabb().size
		en = maxf(en, maxf(k.x, maxf(k.y, k.z)) * m.scale.x)
	return clampf(0.52 / en, 0.15, 4.0)


## Seviye atlama oyunu durdurmaz: altın halka, ışık ve yazı. Bir sahne sürüyorsa bitmesini bekler.
func seviye(_yeni: int, kac: int) -> void:
	_atlanan += kac
	if _atlanan > kac:
		return
	while Sinema.acik or Gecis.gecerken or not is_instance_valid(Dovus.kahraman):
		await get_tree().process_frame
	var k := Dovus.kahraman
	kac = _atlanan
	_atlanan = 0
	if Oyun.seviye <= 1:                 # beklerken yeni oyuna başlandı
		return
	Ses.cal("seviye")
	Ekran.baslik("Seviye %d" % Oyun.seviye, "Can +%d     Hasar +%%%d" % [Oyun.denge().can.artis * kac, roundi(Oyun.denge().seviye_hasari * 100) * kac], 1.5)
	var isik: IsikPatlamasi = Mekan.ekle(IsikPatlamasi.new(), k.global_position + Vector3.UP * 1.2)
	isik.basla(Color(1.0, 0.82, 0.4), 6.0, 9.0, 1.4)
	if k.durum == Kahraman.Durum.SERBEST:
		k.beden.oynat("sevin")
	for i in 26:
		var y := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 26.0)
		Efekt.sac("yildiz", k.global_position + y * 0.7 + Vector3.UP * 0.1, 2, Vector3.UP + y * 0.35, 4.2, 0.15, 1.0)
	Efekt.sac("zerre", k.global_position + Vector3.UP * 0.6, 50, Vector3.UP, 5.0, 0.8, 1.3, 0.5)


## Bölüm bitince lisansa vurulan damga.
func damga(no: int, ad: String) -> void:
	Oyun.damga = maxi(Oyun.damga, no)
	Oyun.degisti.emit()
	Sinema.basla()
	var kart := Lisans.new()
	kart.damgalanacak = no
	Ekran.add_child(kart)
	kart.gir()
	await Sinema.bekle(0.9)
	kart.damgala()
	Ses.cal("damga")
	Efekt.sars(0.35)
	Ekran.parla(Color(1.0, 0.8, 0.5), 0.35, 0.4)
	await Sinema.bekle(2.0)
	await kart.cik()
	await Sinema.bitir(0.3)
	Ekran.baslik("Bölüm %d bitti" % no, ad, 2.0)
