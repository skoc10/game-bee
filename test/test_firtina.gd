extends GutTest
## Fırtına Vadisi: esinti ve siper, hava sütunu, paraşütçü arı, Kum Arısı'nın kaçışı ve vantilatörün fişi.

const ADIM := 1.0 / 60.0

var vadi: Mekan


func before_all() -> void:
	KameraKolu.fareyi_yakala = false
	Kayit.klasor = "user://test_firtina/"
	Bot.hazirla(Oyun, "vadi")
	Oyun.isaretle("sahne:firtina")
	Gecis.giris = "Baslangic"
	vadi = load("res://dunya/firtina_vadisi.tscn").instantiate()
	add_child(vadi)
	await wait_physics_frames(20)
	Dovus.dur = true


func after_all() -> void:
	Dovus.dur = false
	vadi.free()
	Kayit.sil()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_firtina"))
	Oyun.yeni_oyun()


func after_each() -> void:
	Input.action_release("etkiles")
	Efekt.temizle()


func test_yerler_zeminde() -> void:
	for ad: String in ["Baslangic", "Arka", "Vantilator"]:
		var p: Vector3 = vadi.girisler[ad][0]
		assert_almost_eq(vadi.zemine(p).y, p.y, 0.7, ad + " zeminde")
	assert_gt(vadi.find_children("*", "Sandik", true, false).size(), 4)
	assert_eq(vadi.isarete("kum_meydani"), "cikis")
	assert_eq(vadi.isarete("kovan"), "kovan")


## Esinti açıkta duranı önüne katar, siperdekine dokunmaz.
func test_esinti_ve_siper() -> void:
	var e: Esinti = vadi.esinti
	var k := vadi.kahraman
	var kutu := StaticBody3D.new()
	var s := CollisionShape3D.new()
	s.shape = BoxShape3D.new()
	(s.shape as BoxShape3D).size = Vector3(4, 4, 1)
	kutu.add_child(s)
	var yer := k.global_position
	kutu.position = yer + Vector3(0, 1, -3)
	assert_eq(e.degen(yer), 1.0, "açıkta")
	add_child(kutu)
	await wait_physics_frames(2)
	assert_eq(e.degen(yer), 0.0, "siperde")
	e.siddet = 1.0
	k.surukleme = Vector3.ZERO
	e._kahramani_it()
	assert_almost_eq(k.surukleme.length(), 0.0, 0.01, "siperdeki itilmez")
	kutu.free()
	await wait_physics_frames(2)
	e.siddet = 1.0
	e._kahramani_it()
	assert_gt(k.surukleme.z, 3.0, "açıktaki savrulur")
	k.surukleme = Vector3.ZERO
	e.siddet = 0.0


## Esmeden önce en az 0,6 saniye ıslığı duyulur.
func test_esinti_haber_verir() -> void:
	var e: Esinti = vadi.esinti
	assert_gt(e.islik, 0.6)
	e.acik = true
	e._gec(Esinti.Evre.SAKIN)
	e.ani = e.sakin
	e._physics_process(ADIM)
	assert_eq(e.evre, Esinti.Evre.ISLIK)
	e.ani = e.islik
	e._physics_process(ADIM)
	assert_eq(e.evre, Esinti.Evre.ESIYOR)
	e.guc = 0.0
	e._physics_process(ADIM)
	assert_eq(e.evre, Esinti.Evre.SAKIN, "fırtına bitince diner")
	e.guc = 1.0
	e.acik = false


func test_hava_sutunu_kaldirir() -> void:
	var h: HavaSutunu = vadi._sutunlar[1]
	var k := vadi.kahraman
	var eski := k.global_position
	k.global_position = h.global_position + Vector3.UP * 6.0
	k.ruzgar = Vector3.ZERO
	h._physics_process(ADIM)
	assert_gt(k.ruzgar.y, 5.0, "ortasında yükseltir")
	k.global_position = h.global_position + Vector3(h.r + 2.0, 6.0, 0)
	k.ruzgar = Vector3.ZERO
	h._physics_process(ADIM)
	assert_eq(k.ruzgar.y, 0.0, "dışında etkisiz")
	k.global_position = eski
	k.velocity = Vector3.ZERO
	await wait_physics_frames(3)


func test_parasutcunun_tohumu_kopar() -> void:
	var p := Dusman.uret("parasutcu") as Parasutcu
	Mekan.ekle(p, vadi.girisler.Baslangic[0] + Vector3(4, 4, 0))
	await wait_physics_frames(2)
	p.hasar_al(Hasar.yeni(1.0, "kilic", Vector3.RIGHT))
	assert_eq(p.durum, Dusman.Durum.SERSEM, "ilk vuruşta tohumu kopar, yere düşer")
	p.free()


## Fiş yalnızca açıkken ve E basılıyken çıkar; bırakınca iş yarıda kalır.
func test_fis_cekilir() -> void:
	var f := Fis.new()
	Mekan.ekle(f, vadi.girisler.Baslangic[0] + Vector3(-3, 0, -6))
	await wait_physics_frames(2)
	var k := vadi.kahraman
	assert_false(f.etkilesebilir(), "savaş açmadan çekilemez")
	f.acik = true
	assert_true(f.etkilesebilir())
	k.global_position = f.tutulan()
	watch_signals(f)
	f.etkiles(k)
	Input.action_press("etkiles")
	for i in 60:
		f._physics_process(ADIM)
	assert_between(f.ilerleme, 0.45, 0.6, "yarısı geldi")
	Input.action_release("etkiles")
	f._physics_process(ADIM)
	assert_eq(f.kac, 0)
	Input.action_press("etkiles")
	f.etkiles(k)
	for i in 70:
		f._physics_process(ADIM)
	assert_eq(f.kac, 1, "ikinci asılışta çıktı")
	assert_signal_emitted_with_parameters(f, "cekildi", [1])
	assert_false(f.acik, "yeniden savaş açana dek kapalı")
	f.free()
	k.velocity = Vector3.ZERO


## Kum Arısı fişli kipte ölmez, kuma kaçar; üçüncü çekişte biter. Fişsiz (nöbet) kipte sıradan boss'tur.
func test_kum_arisi_kacar() -> void:
	var b := Dusman.uret("kum_arisi") as Boss
	Mekan.ekle(b, vadi.isaretler.fis + Vector3.UP * 3.0)
	await wait_physics_frames(2)
	b.set("fis", vadi.fis)
	b.durum = Dusman.Durum.DOLANIR
	b.can = 5.0
	b.hasar_al(Hasar.yeni(500.0, "kilic", Vector3.FORWARD))
	await wait_physics_frames(2)
	assert_true(b.get("kacti_mi"), "kuma kaçtı")
	assert_gt(b.can, 0.0, "fiş çıkmadan bitmez")
	assert_true(vadi.fis.acik, "fiş çekilebilir")
	b.call("fis_cekildi", 1)
	assert_false(b.get("kacti_mi"))
	assert_eq(b.durum, Dusman.Durum.SERSEM, "rüzgârı kesilince sersemler")
	vadi.fis.acik = false
	b.free()


## Vantilatör her çekişte yavaşlar.
func test_vantilator_yavaslar() -> void:
	var v: Vantilator = vadi.vantilator
	vadi._fis_cekildi(1)
	assert_almost_eq(v.guc, 0.72, 0.01)
	vadi._fis_cekildi(2)
	assert_almost_eq(v.guc, 0.45, 0.01)
	assert_almost_eq(vadi.esinti.guc, 0.45, 0.01, "esinti de hafifler")
	v.guc = 1.0
	vadi.esinti.guc = 1.0
