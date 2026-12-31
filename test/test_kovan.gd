extends GutTest
## Dev Kovan'ın içi: düşen petekler ve Kraliçe'nin üç evresi.

var m: Mekan
var b: Kralice


func before_all() -> void:
	KameraKolu.fareyi_yakala = false
	Kayit.klasor = "user://test_kovan/"
	Bot.hazirla(Oyun, "kralice")
	for o: String in ["sahne:kovan", "kovan_d", "giris:kralice_boss"]:
		Oyun.isaretle(o)
	Gecis.giris = "Taht"
	m = load("res://dunya/kovan_ici.tscn").instantiate()
	add_child(m)
	await wait_physics_frames(20)
	Dovus.dur = true


func after_all() -> void:
	Dovus.dur = false
	Ekran.gostergeler.boss = null
	m.free()
	Kayit.sil()
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_kovan"))
	Oyun.yeni_oyun()


func after_each() -> void:
	Efekt.temizle()


## Altın sandıklardan çıkan her gelişmenin gösterilecek modeli vardır; Kovan Mührü en çok canı artırır.
func test_gelismeler() -> void:
	for ad: String in Veri.al("sandiklar").altin:
		assert_true(ResourceLoader.exists("res://model/gelisme_%s.glb" % ad.rstrip("0123456789")), ad)
	var once := Oyun.en_cok_can()
	Oyun.gelismeler.append("can2")
	assert_eq(Oyun.en_cok_can(), once + 40.0)
	Oyun.gelismeler.erase("can2")


## Üstüne basılan petek düşer, biraz sonra yerinde yeniden biter.
func test_kirilgan_petek() -> void:
	var p := KirilganPetek.koy(Vector3(0, 60, 40), 0.0)
	await wait_physics_frames(2)
	m.kahraman.global_position = p.global_position + Vector3.UP * 0.1
	m.kahraman.coz()
	assert_true(await wait_until(func() -> bool: return p.dustu, 3.0), "düştü")
	m.kahraman.global_position = m.girisler.Taht[0]
	assert_true(await wait_until(func() -> bool: return not p.dustu, 5.0), "yerine geldi")
	assert_false(p._s.disabled)
	p.free()


func _vur(pay: float) -> void:
	b.can = b.en_cok_can * pay + 1.0
	b.hasar_al(Hasar.yeni(4.0, "bopcu", Vector3.FORWARD, 0.0, b.global_position))


## Yenilen boss'ların parçalarını kuşanır, parçalar can indikçe kırılır, sonuncusundan sonra kafes düşer.
func test_uc_evre() -> void:
	m._alan.getir()
	b = m._alan.boss
	b.basla()
	_vur(0.655)
	assert_eq(b.evre, 1, "tahtındayken vurulamaz")
	b._in()
	assert_true(b.giyili.is_empty())
	_vur(0.655)
	assert_eq(b.evre, 2)
	assert_eq(b.giyili.size(), 5, "beş boss'un parçasını kuşandı")
	assert_almost_eq(b._zayiflik(Hasar.yeni(1.0, "kilic", Vector3.FORWARD)), Kralice.ZIRH_PAYI, 0.001, "zırh hafif vuruşu tutar")
	assert_eq(b._zayiflik(Hasar.yeni(1.0, "bopcu", Vector3.FORWARD)), 1.0)
	_vur(0.58)
	assert_eq(b.giyili.size(), 4)
	assert_false("kum" in b.giyili, "ilk cam omuzluk kırılır")
	assert_false(b.saldirilar.hortum.kosul.call(), "omuzluk gidince hortum da biter")
	_vur(0.39)
	assert_eq(b.giyili, ["para"] as Array[String])
	_vur(0.32)
	assert_eq(b.evre, 3)
	assert_true(b.giyili.is_empty())
	assert_true(Oyun.oldu("kralice:evre3"))
	assert_true(await wait_until(func() -> bool: return m.kafes.dustu and not Sinema.acik, 9.0), "kafes düştü")
	assert_eq(m.kafes.abla.hal, Abla.Hal.DOVUS, "abla dövüşe katıldı")
	Dovus.dur = true


## Son evreyi gören oyuncu yeniden denerken şövalye dalgalarını atlar.
func test_yeniden_deneme() -> void:
	Oyun.isaretle("kralice:evre3")
	var y: Kralice = Mekan.ekle(Dusman.uret("kralice"), m.isaretler.taht + Vector3.UP * 3.0)
	y.taht = m.isaretler.taht
	y.basla()
	assert_eq(y.evre, 2)
	assert_almost_eq(y.can_payi(), 0.66, 0.01)
	y.free()
