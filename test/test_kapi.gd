extends GutTest
## Kovan Kapısı savaşı: dev flaş, dalgalarla mancınığın sırası ve kapının kırılışı.

var m: Mekan


func before_all() -> void:
	KameraKolu.fareyi_yakala = false
	Kayit.klasor = "user://test_kapi/"
	Bot.hazirla(Oyun, "kapi")
	Oyun.isaretle("sahne:kapi")
	Gecis.giris = "Baslangic"
	m = load("res://dunya/kovan_kapisi.tscn").instantiate()
	add_child(m)
	await wait_physics_frames(20)
	Dovus.dur = true


func after_all() -> void:
	Dovus.dur = false
	m.free()
	Kayit.sil()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_kapi"))
	Oyun.yeni_oyun()


func after_each() -> void:
	Efekt.temizle()


func test_dostlar_yaninda() -> void:
	var flasli: int = m._dostlar.filter(func(d: Node3D) -> bool: return d is Flasci).size()
	var dikenli: int = m._dostlar.filter(func(d: Node3D) -> bool: return d is Dikenci).size()
	assert_eq([flasli, dikenli], [3, 4])
	for d: Node3D in m._dostlar:
		assert_almost_eq(d.global_position.y, m.zemine(Vector2(d.global_position.x, d.global_position.z)).y, 0.6, "yere basar")


## Flaş uyanık arıların hepsini kör eder, sonra dolana kadar beklemek gerekir.
func test_dev_flas() -> void:
	var arilar: Array[Dusman] = []
	for i in 3:
		var d := Dusman.uret("normal")
		Mekan.ekle(d, m.zemine(Vector2(i * 2.0 - 2.0, 24.0), 1.5))
		d.uyandir()
		arilar.append(d)
	await wait_physics_frames(2)
	m.flas.patlat()
	for d in arilar:
		assert_gt(d._kor, 3.0)
		d._kor = 0.0
	assert_false(m.flas.dolu())
	m.flas.patlat()
	assert_eq(arilar[0]._kor, 0.0, "boşken bir daha patlamaz")
	m.flas._process(DevFlas.DOLUM + 0.1)
	assert_true(m.flas.dolu())
	for d in arilar:
		d.free()


## Arılar dururken mancınık atmaz; son atışta kapı kırılır ve görev biter.
func test_mancinik_kapiyi_kirar() -> void:
	m._atis_zamani()
	assert_true(m.mancinik.hazir)
	assert_almost_eq(m.isaretler.kapi, m._istem.position, Vector3.ONE * 0.1, "pusula ipi gösterir")
	var d: Dusman = Mekan.ekle(Dusman.uret("normal"), m.zemine(Vector2(0, 20), 1.5))
	d.uyandir()
	m._ates()
	assert_true(m.mancinik.hazir, "savaş sürerken ip çekilmez")
	for x: Dusman in Dovus.dusmanlar.duplicate():
		x.free()
	assert_true(m.kapi_modeli._engel.disabled == false, "kapı kapalı")
	Oyun.isaretle("atis_1")
	Oyun.isaretle("atis_2")
	m._ates()
	assert_true(await wait_until(func() -> bool: return Oyun.oldu("atis_3"), 6.0), "mısır kapıya vardı")
	Sinema.atla = true
	assert_true(await wait_until(func() -> bool: return Oyun.gecti("kapi") and not Sinema.acik, 9.0), "görev bitti")
	assert_true(m.kapi_modeli.acik)
	assert_true(m.kapi_modeli._engel.disabled, "geçit açık")
	Dovus.dur = true


## Yarım kalan savaş kaldığı atıştan sürer.
func test_atilan_misirlar_sayilir() -> void:
	var eski := Oyun.olaylar.duplicate()
	for i in 3:
		Oyun.olaylar.erase("atis_%d" % (i + 1))
	assert_eq(m._atilan(), 0)
	Oyun.isaretle("atis_1")
	assert_eq(m._atilan(), 1)
	Oyun.olaylar = eski


## Ara sahnede yeni bir çekim, süren kamera hareketini durdurur.
func test_yeni_cekim_eskisini_birakir() -> void:
	Sinema.basla()
	Sinema.kamera(Vector3(0, 5, 0), Vector3(0, 5, -9), 40.0)
	Sinema.kamera(Vector3(9, 5, 0), Vector3(0, 5, -9), 40.0, 1.0)
	await wait_physics_frames(6)
	Sinema.kamera(Vector3(0, 20, 0), Vector3(0, 5, -9), 40.0)
	await wait_physics_frames(12)
	assert_almost_eq(Sinema._kamera.global_position, Vector3(0, 20, 0), Vector3.ONE * 0.01)
	await Sinema.bitir(0.0)
	Dovus.dur = true
