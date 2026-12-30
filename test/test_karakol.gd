extends GutTest
## Pusula, yusufçuk, Karakol'un nöbetleri ve Bal Arısı.

var sahne: Node3D
var k: Kahraman


func before_all() -> void:
	KameraKolu.fareyi_yakala = false
	Kayit.klasor = "user://test_karakol/"
	Bot.hazirla(Oyun, "karakol2")
	Oyun.isaretle("sahne:nobet2")
	Gecis.giris = "Karakol"
	sahne = (load("res://dunya/karakol.tscn") as PackedScene).instantiate()
	add_child(sahne)
	k = Dovus.kahraman
	await wait_physics_frames(20)


func after_all() -> void:
	Dovus.arena_yaricapi = 0.0
	Ekran.gostergeler.boss = null
	sahne.free()
	Kayit.sil()
	DirAccess.remove_absolute("user://test_karakol")
	Kayit.klasor = "user://"
	Oyun.yeni_oyun()


# --- pusula ----------------------------------------------------------------

func test_pusula_adi_bulur() -> void:
	for c: Array in [["karakol", "karakol"], ["KARAKOL", "karakol"], ["karakl", "karakol"], ["mağara", "magara"], ["magara", "magara"], ["çiçek", "cicek_adam"],
			["cicek adam", "cicek_adam"], ["maden", "maden"], ["MADEN", "maden"], ["fırtına", "firtina_vadisi"], ["kovan", "kovan"], ["prenses", "kovan"], ["vaha", "vaha"]]:
		assert_eq(PusulaIzi.bul(c[0]).get("kimlik", ""), c[1], c[0])
	assert_eq(PusulaIzi.bul("zzzq"), {})
	assert_eq(PusulaIzi.bul(""), {})
	assert_eq(PusulaIzi.sade("Işık İÇİN!"), "isikicin")


func test_kapali_yer_bilinir_ama_gosterilmez() -> void:
	var once := Oyun.durum()
	Oyun.yeni_oyun()
	assert_false(PusulaIzi.bul("karakol").acik)
	assert_true(PusulaIzi.bul("kameraman").acik)
	Bot.hazirla(Oyun, "ucus1")
	assert_true(PusulaIzi.bul("karakol").acik)
	Oyun.yukle_durum(once)


func test_baska_mekandaki_yerin_yolu_zincirle_bulunur() -> void:
	var m := Mekan.simdiki
	assert_eq(m.isarete("maden"), "maden")
	assert_eq(m.isarete("magara"), "cikis")
	m.kimlik = "kum_meydani"
	assert_eq(m.isarete("maden"), "yusufcuk")
	assert_eq(m.isarete("kovan"), "vadi")
	m.kimlik = "karakol"


func test_bos_arama_goreve_goturur() -> void:
	Oyun.aranan = PusulaIzi.GOREV
	assert_eq(PusulaIzi.yeri(Oyun.aranan), Mekan.simdiki.isaretler.boss)
	Oyun.aranan = ""


# --- yusufçuk ----------------------------------------------------------------

func test_yusufcuk_uc_vurusta_yere_iner() -> void:
	var y := Yusufcuk.hazirla(k, k.global_position + Vector3(2, 1, 0), 0.0)
	watch_signals(y)
	y.bindir(k)
	assert_eq(k.durum, Kahraman.Durum.BINEK)
	y.vuruldu()
	y.vuruldu()
	assert_signal_not_emitted(y, "yere_indi")
	y.vuruldu()
	assert_signal_emitted(y, "yere_indi")
	y.indir(k, k.global_position)
	assert_eq(k.durum, Kahraman.Durum.SERBEST)
	Oyun.pet = "geyik"
	Pet.cagir(k)


# --- nöbet -------------------------------------------------------------------

func test_nobet_bolumlerle_degisir() -> void:
	var once := Oyun.durum()
	var nobet: Callable = (sahne.get_script() as GDScript).nobet
	for c: Array in [["karakol1", 1], ["maden", 0], ["karakol2", 2], ["vadi", 0], ["kapi", 3], ["son", 3]]:
		Oyun.yeni_oyun()
		Bot.hazirla(Oyun, c[0])
		assert_eq(nobet.call(), c[1], c[0])
	Oyun.isaretle("nobet3")
	assert_eq(nobet.call(), 4, "oyun bitince her dönüşte yeni nöbet")
	Oyun.yeni_oyun()
	Bot.hazirla(Oyun, "kapi")
	Oyun.isaretle("nobet3")
	assert_eq(nobet.call(), 0, "aynı bölümde nöbet bir kez değişir")
	Oyun.yukle_durum(once)


func test_geri_gelen_bosslar_guclenir() -> void:
	var nobetci: Callable = (sahne.get_script() as GDScript).nobetci
	var onceki := 0.0
	for n in range(3, 12):
		var g: Array = nobetci.call(n)
		var can: float = float(Veri.al("bosslar")[g[0]].can) * float(g[1])
		assert_gte(can, onceki, "%d. nöbet" % n)
		onceki = can


func test_nobetciler_yenilince_zarlar_erir() -> void:
	var b: Bulusma = sahne.find_children("*", "Bulusma", true, false)[0]
	var oda: BalZari = sahne.get("_oda")
	assert_false(oda.acik)
	b.baslat()
	assert_false((sahne.get("_on") as BalZari).acik, "dövüş başlayınca ön kapı kapanır")
	var sinir := 0
	while not Oyun.oldu("nobet2_giris") and sinir < 200:
		for d in b.arilar.duplicate():
			d.hasar_al(Hasar.yeni(9999.0, "bopcu", Vector3.UP, 1.0, d.global_position))
		await wait_physics_frames(10)
		sinir += 1
	assert_true(Oyun.oldu("nobet2_giris"))
	assert_true(oda.acik)
	assert_true((sahne.get("_on") as BalZari).acik)


# --- Bal Arısı ---------------------------------------------------------------

func _bal_arisi() -> Boss:
	var b: Boss = Mekan.ekle(Dusman.uret("bal_arisi"), Mekan.simdiki.zemine(Vector3(0, 14, -625), 2.2))
	b.basla()
	return b


func test_bal_arisi_bolunur_parcalari_yenilince_sersemler() -> void:
	var b := _bal_arisi()
	b.hasar_al(Hasar.yeni(b.en_cok_can * 0.4, "kilic", Vector3.FORWARD, 1.0, b.global_position))
	await wait_physics_frames(3)
	var yavrular: Array[Dusman] = b.get("_yavrular")
	assert_eq(yavrular.size(), 3)
	assert_false(b.vurulabilir(), "dağınıkken boss'a vurulmaz")
	var can := b.can
	for d: Dusman in yavrular.duplicate():
		d.hasar_al(Hasar.yeni(999.0, "kilic", Vector3.UP, 1.0, d.global_position))
	await wait_seconds(0.9)
	assert_eq(b.durum, Dusman.Durum.SERSEM)
	assert_true(b.govde.visible)
	assert_eq(b.can, can)
	b.queue_free()
	await wait_physics_frames(2)


func test_kalan_parcalar_bal_arisini_iyilestirir() -> void:
	var b := _bal_arisi()
	b.hasar_al(Hasar.yeni(b.en_cok_can * 0.4, "kilic", Vector3.FORWARD, 1.0, b.global_position))
	await wait_physics_frames(3)
	var can := b.can
	b.set("_dagilma_ani", 99.0)
	await wait_seconds(1.0)
	assert_almost_eq(b.can, can + 3 * 90.0, 1.0)
	assert_true(b.vurulabilir())
	b.queue_free()
	await wait_physics_frames(2)
