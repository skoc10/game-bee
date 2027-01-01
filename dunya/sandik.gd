class_name Sandik
extends Etkilesim
## Eşya sandığı: kahraman içine dalıp karıştırır, bulduğunu gösterir. Her sandık bir kez açılır.
## Altın sandıktan kalıcı bir gelişme çıkar. İçindekilerin olasılıkları veri/sandiklar.json'dadır.

signal acildi

const DEGER := {"beyaz": Color(1.0, 0.95, 0.85), "mavi": Color(0.35, 0.7, 1.0), "altin": Color(1.0, 0.72, 0.18)}

var olay := ""                       ## Oyun.olaylar'daki adı
var altin := ""                      ## doluysa içindeki gelişme: can, kanat, kibrit, guc, hasar, hiz
var hazir := {}                      ## içindekiler önceden belliyse: eşya -> adet
var gizli := false                   ## yalnızca ateş böceği yanındayken görülür

var _model: Node3D
var _kapak: Node3D
var _isik: OmniLight3D
var _parilti := 0.0
var _gorunur := false


func _ready() -> void:
	super()
	metin = "Altın sandığı aç" if altin != "" else "Sandığı aç"
	mesafe = 2.6
	_model = Mekan.model_ac("sandik")
	add_child(_model)
	_kapak = _model.find_child("kapak", true, false)
	Mekan.carpisma_ekle(_model, "sandik", "kabuk")
	_isik = OmniLight3D.new()
	_isik.position = Vector3(0, 0.95, 0.1)
	_isik.omni_range = 4.0
	_isik.light_energy = 0.0
	_isik.light_color = DEGER.altin if altin != "" else DEGER.beyaz
	add_child(_isik)
	if altin != "":
		for g: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
			g.material_overlay = _altin_ortusu()
	if gizli:
		add_to_group("gizli")
	if olay != "" and Oyun.oldu(olay):
		acik = false
		_kapak.rotation.x = -1.9
	parlat(false)


func _altin_ortusu() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(1.0, 0.66, 0.12, 0.42)
	m.metallic = 0.9
	m.roughness = 0.25
	m.emission_enabled = true
	m.emission = Color(1.0, 0.6, 0.1)
	m.emission_energy_multiplier = 0.25
	return m


func _process(dt: float) -> void:
	_parilti += dt
	if acik and (altin != "" or gizli) and Engine.get_process_frames() % 14 == 0 and visible:
		Efekt.sac("yildiz" if altin != "" else "zerre", global_position + Vector3.UP * 0.8, 1, Vector3.UP, 1.0, 0.8, 0.9, 1.0)
	if acik and altin != "":
		_isik.light_energy = 0.9 + 0.4 * sin(_parilti * 2.2)


## Ateş böceği yaklaşınca gizli sandık belirir.
func parlat(yakin: bool) -> void:
	if not gizli:
		return
	_gorunur = yakin
	for g: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		Cizici.saydamlik(g, 0.0 if yakin or not acik else 0.82)


func etkilesebilir() -> bool:
	return super() and (not gizli or _gorunur)


func etkiles(kahraman: Kahraman) -> void:
	acik = false
	var on := global_basis.z.normalized()
	var yan := global_basis.x.normalized()
	var once := global_position + on * 1.25
	var bulunan := _icindekiler()
	var renk: Color = DEGER.altin if altin != "" else (DEGER.mavi if bulunan[0][0] in ["bopcu", "nektar"] else DEGER.beyaz)
	Sinema.basla()
	kahraman.yuru(once, 4.5)
	# kapak titrer, aralığından ışık sızar
	Ses.cal("sandik_titre", global_position)
	_isik.light_color = DEGER.beyaz
	Sinema.kamera(_kamera_yeri(once + on * 1.7, yan * 1.9, 1.5), global_position + Vector3.UP * 0.75, 44.0, 0.35)
	var t := 0.0
	while t < 0.6 and not Sinema.atla:
		t += get_process_delta_time()
		_kapak.rotation.x = -0.10 * absf(sin(t * 38.0)) * smoothstep(0.0, 0.2, t)
		_isik.light_energy = 2.2 * t
		await get_tree().process_frame
	kahraman.konum(once, global_position)
	for y: String in ["sag", "sol"]:
		kahraman.beden.tak(y, null)
		kahraman.beden.bicak_goster(y, false)
	Ses.cal("sandik_ac", global_position)
	create_tween().tween_property(_kapak, "rotation:x", -1.9, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Efekt.sac("zerre", global_position + Vector3.UP * 0.9, 30, Vector3.UP, 3.5, 0.6, 1.0, 0.6)
	# içine dalar: yalnızca bacakları görünür, dışarı düğme ve makara uçar
	kahraman.beden.oynat("sandik_ara")
	Ses.cal("karistir", global_position)
	Sinema.kamera(_kamera_yeri(once + on * 1.2, yan * -1.6, 1.25), global_position + Vector3.UP * 0.8, 46.0, 1.5)
	for i in 5:
		await Sinema.bekle(0.3)
		_dokuntu(on, yan)
		_isik.light_energy = randf_range(1.2, 2.4)
	# bir an durur, ışık eşyanın değerini söyler
	kahraman.beden.oynat("sandik_ara", 0.0)
	create_tween().tween_property(_isik, "light_color", renk, 0.25)
	_isik.light_energy = 4.5
	await Sinema.bekle(0.55)
	kahraman.beden.birak()
	kahraman.silahi_tak()
	kahraman.yon = on
	_ver(bulunan)
	if olay != "":
		Oyun.isaretle(olay)
	if altin != "":
		var g: Dictionary = Veri.al("sandiklar").altin[altin]
		await Odul.goster("gelisme_" + altin.rstrip("0123456789"), g.ad, g.aciklama, Tema.BAL, 2.6)
	else:
		var esya: Dictionary = Veri.al("esyalar")[bulunan[0][0]]
		await Odul.goster(bulunan[0][0], "%d %s" % [bulunan[0][1], esya.ad], esya.get("aciklama", "Demirci bununla bir şey yapabilir."), Veri.renk(esya.renk), 1.8)
	create_tween().tween_property(_isik, "light_energy", 0.0, 1.0)
	await Sinema.bitir(0.5)
	acildi.emit()


## Kamera sandığın bir yanından bakar; o yanı duvar ya da eşya kapatıyorsa öbür yandan, o da olmazsa tam önden.
func _kamera_yeri(orta: Vector3, yana: Vector3, boy: float) -> Vector3:
	var yerler: Array[Vector3] = [orta + yana + Vector3.UP * boy, orta - yana + Vector3.UP * boy, orta + Vector3.UP * (boy + 0.9)]
	return Sinema.acik_yer(global_position + Vector3.UP * 0.9, yerler)


## Sandıktan çıkacaklar: [[eşya, adet], ...]; ilki gösterilir.
func _icindekiler() -> Array:
	if altin != "":
		return [["para", Oyun.bolum() * 10]]
	var v: Dictionary = Veri.al("sandiklar")
	var bolum := str(Oyun.bolum())
	var liste := []
	if hazir.is_empty():
		var zar := randf()
		for tur: String in v.esya:
			zar -= v.esya[tur]
			if zar < 0.0:
				var ad: String = tur if tur != "malzeme" else (v.malzeme[bolum] as Array).pick_random()
				if ad == "ok" and "yay" not in Oyun.silahlar:
					ad = "bopcu"
				liste.append([ad, int(v.adet[tur])])
				break
		liste.append(["para", int(v.para[bolum])])
	else:
		for ad: String in hazir:
			liste.append([ad, int(hazir[ad])])
	return liste


func _ver(bulunan: Array) -> void:
	for b: Array in bulunan:
		Oyun.ekle(b[0], b[1])
	if altin != "" and altin not in Oyun.gelismeler:
		Oyun.gelismeler.append(altin)
		Oyun.iyiles(Oyun.en_cok_can())


## Karıştırırken sandıktan fırlayan ıvır zıvır.
func _dokuntu(on: Vector3, yan: Vector3) -> void:
	if Sinema.atla:
		return
	var m := Mekan.model_ac(["dugme", "makara_1", "makara_2", "raptiye", "misket_1"].pick_random())
	var parca: MeshInstance3D = m.find_children("*", "MeshInstance3D", true, false)[0]
	add_child(m)
	m.scale = Vector3.ONE * (0.26 / maxf(0.1, parca.get_aabb().get_longest_axis_size()))
	m.position = Vector3(randf_range(-0.4, 0.4), 1.0, 0.0)
	var e: Enkaz = Mekan.ekle(Enkaz.new(), parca.global_position)
	e.kur(parca, on * randf_range(1.0, 3.4) + yan * randf_range(-2.4, 2.4) + Vector3.UP * randf_range(3.5, 5.5))
	m.queue_free()
	Efekt.sac("tane", global_position + Vector3.UP, 8, Vector3.UP, 3.0, 0.8)
