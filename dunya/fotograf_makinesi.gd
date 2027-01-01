class_name FotografMakinesi
extends Node3D
## Kuma gömülü eski fotoğraf makinesi ve içinde yaşayan iki Kameraman adam.
## Fotoğraf çektirmek oyunu kaydeder, canı doldurur, ipucu verir, yakındaki arıları 3 saniye kör eder.
## Kahraman bu düğümün durduğu yerde poz verir; makine +Z yönünde durur ve ona bakar.

signal cekildi

const KORLUK := 14.0                 ## flaşın kör ettiği uzaklık
const TABAN: Array[Vector3] = [Vector3(-5.1, 0, -3.0), Vector3(5.1, 0, -3.0), Vector3(-5.1, 0, -0.7), Vector3(5.1, 0, -0.7)]      ## modelin yere değen köşeleri

var giris := "Kameraman"             ## mekânın girişler listesindeki adı: yenilen oyuncu burada uyanır
var gorev := ""                      ## ilk fotoğrafla biten görev
var olcek := 1.0                     ## makinenin boyu
var uzaklik := 5.4                   ## makinenin poz yerine uzaklığı

var _adamlar: Array[Karakter] = []
var _istem := Etkilesim.new()
var _cekiyor := false
var _flas: OmniLight3D


func _ready() -> void:
	add_to_group("fotograf")
	var m := Mekan.model_ac("makine")
	m.scale = Vector3.ONE * olcek
	m.rotation_degrees = Vector3(4, 180, -5)
	add_child(m)
	m.position = Vector3(0.0, 0.0, uzaklik)
	m.global_position.y = Mekan.zemin_yuksekligi(m.global_position) - 0.55 * olcek
	if Mekan.simdiki and Mekan.simdiki.arazi:
		_kuma_oturt(m)
	Mekan.carpisma_ekle(m, "makine")
	for n in 2:
		var a := Karakter.yeni("kameraman", rotation_degrees.y + 180.0, "", "kameraman" if n == 0 else "kameraman_2")
		add_child(a)
		a.top_level = true
		a.global_rotation = Vector3.ZERO
		var yer := global_transform * Vector3(-3.4 * olcek - 0.6 if n == 0 else 2.6 * olcek + 0.9, 0.0, uzaklik - 1.9 * olcek - 0.4)
		a.global_position = Vector3(yer.x, Mekan.zemin_yuksekligi(yer), yer.z)
		_adamlar.append(a)
	_adamlar[1].kim = "kameraman_2"
	_adamlar[1].beden.remove_from_group("konusan_kameraman")
	_istem.metin = "Fotoğraf çektir"
	_istem.mesafe = 3.4
	_istem.position = Vector3(0, 0.6, 0.9)
	_istem.etkilesildi.connect(func(_k: Kahraman) -> void: cek())
	add_child(_istem)
	_flas = OmniLight3D.new()
	_flas.light_color = Color(0.95, 0.97, 1.0)
	_flas.omni_range = 26.0
	_flas.light_energy = 0.0
	_flas.position = Vector3(1.6 * olcek, 5.0 * olcek, uzaklik - 1.5 * olcek)
	add_child(_flas)


## Makineyi kumun eğimine yatırır; gövdesinin hiçbir köşesi havada kalmaz.
func _kuma_oturt(m: Node3D) -> void:
	var y: Array[float] = []
	for k in TABAN:
		y.append(Mekan.zemin_yuksekligi(m.global_transform * k) - m.global_position.y)
	var sag := (y[1] - y[0] + y[3] - y[2]) / (4.0 * TABAN[1].x * olcek)          # modelin kendi +X ve +Z yönündeki eğimler
	var on := (y[2] - y[0] + y[3] - y[1]) / (2.0 * (TABAN[2].z - TABAN[0].z) * olcek)
	m.basis = m.basis * Basis(Quaternion(Vector3.UP, Vector3(-clampf(sag, -0.18, 0.18), 1.0, -clampf(on, -0.18, 0.18)).normalized()))
	var bosluk := -INF
	for k in TABAN:
		var p := m.global_transform * k
		bosluk = maxf(bosluk, p.y - Mekan.zemin_yuksekligi(p))
	m.global_position.y -= bosluk + 0.12 * olcek


## Dövüşürken poz verilmez: istem, aynı tuşla yapılan işlerin (vagon itme, fiş çekme) önüne geçmesin.
func _physics_process(_dt: float) -> void:
	_istem.acik = not _cekiyor and not Dovus.savas_var()


## Çekim sahnesi. İlkinde Kameraman kendini tanıtır, sonrakiler kısadır.
func cek() -> void:
	if _cekiyor or Dovus.savas_var():
		return
	_cekiyor = true
	var ilk := not Oyun.oldu("tanisma_kameraman")
	var kam := _adamlar[0]
	var k := Dovus.kahraman
	var orta := global_position
	var on := global_basis.z.normalized()
	var yan := global_basis.x.normalized()
	var cekim := _cekim_yeri(k)
	Sinema.basla()
	if ilk:
		Sinema.kamera(orta - on * 3.2 + yan * 2.2 + Vector3.UP * 1.5, orta + on * 3.0 + Vector3.UP * 1.6, 50.0, 0.8)
	else:                                   # kahraman yürüyüp kareye kendisi girer
		Sinema.kamera(cekim, orta + Vector3.UP * 0.92, 41.0, 0.5)
	await k.yuru(orta)
	k.don(cekim)
	if ilk:
		kam.beden.oynat("el_salla")
		await Sinema.konus("kameraman", "Dur! Kımıldama! Işık tam şu an çok güzel!")
		Sinema.kamera(kam.global_position + Vector3.UP * 1.2 - on * 2.3 + yan * 0.8, kam.global_position + Vector3.UP * 1.0, 38.0)
		kam.beden.oynat("anlat")
		await Sinema.konus("kameraman", "Biz Kameraman adamlarız. Bu makinenin içinde yaşar, cesurların fotoğrafını çekeriz.")
		await Sinema.konus("kameraman", "Fotoğrafı çekilen kaybolmaz. Lisansına ne basarsak o kalır.")
		kam.beden.birak()
	k.beden.oynat("foto")
	k.beden.duygu = "mutlu"
	if ilk:
		Sinema.kamera(cekim, orta + Vector3.UP * 0.92, 41.0)
	await Sinema.bekle(1.0 if ilk else 0.6)
	await _patlat(k, cekim)
	var kart := Lisans.new()
	Ekran.add_child(kart)
	kart.gir()
	Ses.cal("sec")
	_kaydet()
	if ilk:
		await Sinema.konus("kameraman", "İşte lisansın! Lv gücün, Sv. serüvendeki yerin.", 3.0)
		Oyun.isaretle("tanisma_kameraman")
	else:
		await Sinema.konus("kameraman", Oyun.hedef().get("ipucu", "Çok güzel çıktın!"), 2.2)
	kart.cik()
	if ilk:
		await Sinema.konus("kameraman", Oyun.hedef().get("ipucu", ""), 0.0)
	await Sinema.bitir()
	Ekran.bildir("Oyun kaydedildi", Tema.YESIL)
	_cekiyor = false
	cekildi.emit()


## Çekim yeri: merceğin hemen yanı, kahramanın geldiği yönün karşısı.
## Tam önünden çekilse kamera makinenin içinde kalırdı.
func _cekim_yeri(k: Kahraman) -> Vector3:
	var yan := -1.0 if global_basis.x.dot(k.global_position - global_position) > 0.0 else 1.0
	var yerler: Array[Vector3] = []
	for aci: float in [30.0, -30.0, 42.0, -42.0, 56.0, -56.0]:
		yerler.append(global_position + global_basis.z.normalized().rotated(Vector3.UP, deg_to_rad(aci) * yan) * 2.35 + Vector3.UP * 1.12)
	return Sinema.acik_yer(global_position + Vector3.UP * 1.0, yerler)


## Flaş: önce lisans fotoğrafı çekilir, sonra ışık patlar.
func _patlat(k: Kahraman, cekim: Vector3) -> void:
	await fotograf_al(get_tree(), cekim, k.global_position + Vector3.UP * 0.98)
	_flas.light_energy = 16.0
	create_tween().tween_property(_flas, "light_energy", 0.0, 0.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	Ekran.parla(Color(1, 1, 1), 0.95, 0.8)
	Ses.cal("flas")
	for d in Dovus.dusmanlar:
		if d.global_position.distance_to(global_position) < KORLUK:
			d.kor_et(3.0)
	Oyun.iyiles(Oyun.en_cok_can())
	await Sinema.bekle(0.55)


func _kaydet() -> void:
	Oyun.mekan = Mekan.simdiki.kimlik
	Oyun.giris = giris
	if gorev != "":
		Oyun.gorev_bitir(gorev)
	if not Oyun.kaydet():
		Ekran.bildir("Kayıt yazılamadı", Tema.KIRMIZI)


## Verilen yerden küçük bir kare çeker; lisans kartı bunu gösterir.
static func fotograf_al(agac: SceneTree, yer: Vector3, bak: Vector3, fov := 34.0) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var v := SubViewport.new()
	v.size = Vector2i(512, 512)
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	v.msaa_3d = Viewport.MSAA_4X
	v.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	v.scaling_3d_scale = 1.0
	var c := Camera3D.new()
	c.fov = fov
	v.add_child(c)
	Mekan.simdiki.add_child(v)
	c.look_at_from_position(yer, bak)
	c.make_current()
	# fotoğrafın flaşı: gölgedeki yüzü aydınlatır
	var isik := SpotLight3D.new()
	isik.light_color = Color(1.0, 0.96, 0.9)
	isik.light_energy = 5.0
	isik.spot_range = 9.0
	isik.spot_angle = 38.0
	isik.spot_attenuation = 0.6
	v.add_child(isik)
	isik.global_transform = c.global_transform.translated_local(Vector3(0.35, 0.45, 0.0))
	for i in 3:
		await agac.process_frame
	await Cizici.bekle(v, 2.0)
	await RenderingServer.frame_post_draw
	var resim := v.get_texture().get_image()
	v.queue_free()
	if resim and not resim.is_empty():
		resim.convert(Image.FORMAT_RGB8)
		DirAccess.make_dir_recursive_absolute(Kayit.klasor)
		resim.save_png(Lisans.dosya())
		Lisans.fotograf = ImageTexture.create_from_image(resim)
