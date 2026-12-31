extends Mekan
## Bölüm 5: iki yanı kaya duvarlı, dar bir vadi. Sonundaki dev vantilatör aralıklarla esinti yollar: eserken siperde
## beklenir, dinince koşulur. Ortadaki yarık, borulardan çıkan havaya kanat açılarak geçilir. İlerisi -Z'dir.

const ARENA := Vector3(0, -0.6, -90)
const ARENA_R := 21.0
const VANTILATOR := Vector3(-7, -0.7, -118)
const FIS := Vector3(12.5, -0.86, -103.5)
const DIP := -17.6
const TEPE := 7.6                    ## botun bir sütundan ötekine geçtiği yükseklik

var esinti: Esinti
var vantilator: Vantilator
var fis: Fis

var _b: Dictionary = Veri.al("vadi")
var _g := FastNoiseLite.new()
var _orta := PackedVector4Array()     # vadinin ekseni: z, ortası, yarı genişliği, kumunun yüksekliği
var _yarik := Vector2.ZERO            # yarığın ön ve arka kıyısı
var _carklar := []                   # her biri: [rüzgâr gülünün çarkı, hız payı, dönüşü]
var _ucurtmalar := []                # her biri: [düğüm, ilk dönüşü, faz]
var _zaman := 0.0
var _alan: BossAlani
var _gunes: DirectionalLight3D
var _sutunlar: Array[HavaSutunu] = []
var _bot_asama := 0


func _init() -> void:
	kimlik = "firtina_vadisi"
	_g.seed = 8
	_g.frequency = 0.11
	_g.fractal_octaves = 3
	for a: Array in _b.orta:
		_orta.append(Vector4(a[0], a[1], a[2], a[3]))
	_yarik = Vector2(_b.yarik.on, _b.yarik.arka)


## Vadinin z'deki ortası, yarı genişliği ve kumunun yüksekliği (veri/vadi.json).
func _vadi(z: float) -> Vector3:
	var a := _orta[0]
	for b in _orta:
		if z >= b.x:
			var u := 0.0 if a == b else (a.x - z) / (a.x - b.x)
			return Vector3(a.y, a.z, a.w).lerp(Vector3(b.y, b.z, b.w), u)
		a = b
	return Vector3(a.y, a.z, a.w)


## Yarığın kıyısına uzaklık; içinde eksidir (blender/vadi.py ile aynı).
func _kiyi(x: float, z: float) -> float:
	var oynak := 0.55 * sin(x * 0.37 + 1.0) + 0.40 * sin(x * 0.83 + 2.2)
	return maxf(z - _yarik.x - oynak, _yarik.y - z + oynak)


## Kumun yüksekliği: duvar diplerine yığılır, arenada düzleşir, yarıkta biter.
func bicim(x: float, z: float) -> float:
	var v := _vadi(z)
	var t := _kiyi(x, z)
	var y := v.z + (_g.get_noise_2d(x, z) * 0.22 + _g.get_noise_2d(x * 0.3 + 40.0, z * 0.3) * 0.9) * smoothstep(1.0, 7.0, t)
	y = lerpf(ARENA.y + _g.get_noise_2d(x, z) * 0.08, y, smoothstep(ARENA_R * 0.75, ARENA_R * 1.3, Vector2(x - ARENA.x, z - ARENA.z).length()))
	y += 2.0 * smoothstep(0.62, 1.10, absf(x - v.x) / v.y)
	y -= 0.75 * (1.0 - smoothstep(1.6, 4.0, t))      # kıyıda kayanın altına girer
	return lerpf(-24.0, y, smoothstep(1.1, 1.9, t))


func _kur() -> void:
	tasli = true
	alt = -11.0
	ortam("res://dunya/ortam.tres")
	hava.volumetric_fog_density = 0.0058
	hava.volumetric_fog_albedo = Color(0.98, 0.72, 0.56)
	hava.ambient_light_color = Color(0.74, 0.56, 0.66)
	hava.ambient_light_energy = 1.25
	_gunes = gunes(Vector3(-0.30, 0.56, -0.78), Color(1.0, 0.75, 0.48), 3.3, 80.0, true)
	ic_kur("vadi", false)
	arazi_kur(Vector2(0, -28), 46.0, bicim, load("res://malzeme/kum.tres"), 300.0, 146.0)
	duvar(Vector3(0, 0, 111.8), Vector3(60, 80, 2))      # iki ucu kaya duvarların bittiği yere dayanır, arada boşluk kalmaz
	duvar(Vector3(14, 0, -165.2), Vector3(60, 80, 2))
	for p: Array in [[0, 104], [0, 90], [-4, 74], [2, 56], [7, 38], [0, 26], [0, -25], [-6, -36], [-3, -50], [0, -64], [0, -90], [8, -112], [6, -128], [10, -146], [13, -158]]:
		yol.append(zemine(Vector2(p[0], p[1])))
	giris("Baslangic", zemine(Vector2(0, 104)), 0.0)
	giris("Arka", zemine(Vector2(12, -152)), 180.0)
	isaretle("cikis", zemine(Vector2(0, 108)))
	isaretle("fis", ARENA + Vector3(0, 0, 2))
	isaretle("kovan", zemine(Vector2(13, -158)))
	_yolu_dose()
	_yarigi_kur()
	_arenayi_kur()
	_uzaklari_kur()


# --- döşeme ----------------------------------------------------------------

func _yolu_dose() -> void:
	koy("tabela", Vector2(6.2, 99.0), Vector3(0, -22, 3), 1.0, -0.1, "sus")
	yazi("Fırtına Vadisi", zemine(Vector2(6.2, 99.0), 1.86), -22.0)
	fotograf("Giris", zemine(Vector2(-4.4, 95.0)), -118.0)
	# siperler: esinti gelince arkasına geçilecek büyük eşyalar
	koy("saksi", Vector2(-5.0, 84.0), Vector3(74, 30, 0), 1.0, 1.05)
	koy("konserve", Vector2(4.6, 76.0), Vector3(0, 30, 6), 1.15, -0.5)
	koy("teneke", Vector2(-13.6, 66.0), Vector3(-5, 40, 9), 0.95, -1.0)
	koy("kaya_3", Vector2(-1.4, 63.0), Vector3(0, 70, 0), 1.35, -0.5)
	koy("beyzbol", Vector2(6.6, 57.0), Vector3(20, 60, 10), 0.72, -0.8)
	koy("kaya_1", Vector2(-3.6, 49.0), Vector3(0, 100, 0), 1.7, -0.4)
	koy("makara_1", Vector2(2.4, 40.0), Vector3(0, 20, 4), 1.0, -0.3)
	koy("balikkutusu", Vector2(11.6, 30.6), Vector3(64, 14, 0), 1.0, 1.5)
	koy("kaya_3", Vector2(-1.6, 28.6), Vector3(0, 190, 0), 1.2, -0.5)
	koy("semsiye", Vector2(-8.8, 77.0), Vector3(13, 0, 9), 1.0, 0.0)
	koy("semsiye", Vector2(17.0, 52.0), Vector3(16, 60, -8), 0.8, 0.0)
	koy("kalem", Vector2(-17.0, 75.0), Vector3(12, 78, 30), 1.0, 1.4)
	koy("dal", Vector2(-8.0, 53.0), Vector3(0, 40, 0), 0.8, -0.3)
	koy("misket_3", Vector2(5.4, 87.6), Vector3.ZERO, 1.0, -0.08)
	DevDugme.koy(zemine(Vector2(1.6, 70.0), -0.04), 10.0)
	koy("atac", Vector2(7.6, 66.0), Vector3(82, 40, 0), 1.0, 0.1)
	koy("mandal", Vector2(-2.0, 57.6), Vector3(3, 20, 0), 1.0, 0.15)
	for p: Array in [[-10.4, 91.0, 24, 1.0], [9.0, 82.0, -16, 0.9], [-15.0, 58.0, 30, 0.95], [16.6, 60.0, -28, 1.05], [-5.0, 38.0, 14, 1.0], [20.0, 34.0, -20, 1.1], [-17.0, -31.0, 22, 1.0], [6.0, -44.0, -24, 1.0]]:
		_firildak(Vector2(p[0], p[1]), p[2], p[3])
	for p: Array in [[9.6, 92.4, 0.62], [-11.0, 84.0, 0.75], [13.6, 70.0, 0.7]]:      # tohumların geldiği karahindibalar
		koy("karahindiba", Vector2(p[0], p[1]), Vector3(-7, p[0] * 20.0, 0), p[2], -0.2, "yok")
	for p: Array in [[-6.0, 103.0, 0.5], [7.6, 104.5, 0.6], [-14.6, 71.0, 0.6], [16.4, 45.0, 0.6], [-12.0, 34.0, 0.5], [-19.0, -26.0, 0.55]]:
		koy("egrelti", Vector2(p[0], p[1]), Vector3(-9, p[1] * 30.0, 0), p[2], -0.2, "yok")
	_ucurtma(Vector3(-13.0, 21.5, 44.0), Vector3(-26, 18, 24), 1.2)
	_ucurtma(Vector3(17.0, 25.0, 8.0), Vector3(-20, -30, -30), 0.9)
	sandik("vadi_1", zemine(Vector2(-11.6, 61.7)), 70.0)
	# küçük deneme sütunu: ters duran saksının tepesinde bir sandık
	koy("boru_agzi", Vector2(11.0, 45.4), Vector3(0, 20, 0), 0.9, -0.3)
	_sutun(Vector2(11.0, 45.4), zemine(Vector2(11.0, 45.4)).y, 2.5, 11.0)
	var s := koy("saksi", Vector2(16.4, 40.2), Vector3(180, 0, 0), 1.0, 5.2)
	sandik("vadi_2", s.position + Vector3.UP * 0.04, -60.0)


func _firildak(yer: Vector2, yon: float, olcek: float) -> void:
	var n := koy("firildak", yer, Vector3(0, yon, randf_range(-5, 5)), olcek, 0.0)
	_carklar.append([n.find_child("cark", true, false), randf_range(0.8, 1.25), randf() * TAU])


func _ucurtma(yer: Vector3, don: Vector3, olcek: float) -> void:
	var n := model_ac("ucurtma")
	n.position = yer
	n.rotation_degrees = don
	n.scale = Vector3.ONE * olcek
	add_child(n)
	_ucurtmalar.append([n, n.rotation, randf() * TAU])


func _sutun(yer: Vector2, dip: float, r: float, boy: float) -> void:
	_sutunlar.append(HavaSutunu.koy(Vector3(yer.x, dip, yer.y), r, boy))


## Vadiyi kesen yarık: dibindeki borular havayı yukarı üfler, sütunların tepesinde sandıklar durur.
func _yarigi_kur() -> void:
	for s: Array in _b.sutun_hava:
		var yer := Vector3(s[0], DIP, s[1])
		var n := model_ac("boru_agzi")
		n.position = yer
		n.scale = Vector3.ONE * 1.15
		add_child(n)
		_sutun(Vector2(s[0], s[1]), DIP + 1.0, s[2], s[3])
		isik(yer + Vector3.UP * 6.0, Color(1.0, 0.70, 0.44), 2.4, 15.0)
	sandik("vadi_altin", _tepesi(0), 40.0, "hiz")
	sandik("vadi_3", _tepesi(1), -20.0, "", {"bopcu": 2, "ok": 10, "para": 30})
	for i in 3:
		var y: Vector3 = [Vector3(-16, 0, 15), Vector3(15, 0, 12), Vector3(-9, 0, -14)][i]
		var c := kabuga(Vector3(y.x, -6.0, y.z), Vector3.DOWN)
		if not c.is_empty():
			var n := model_ac(["kasik", "kosteklisaat", "anahtar"][i])
			n.position = c.position + Vector3.UP * 0.6
			n.rotation_degrees = Vector3(-30, 40 + 70 * i, 20)
			add_child(n)


## Yarıktaki kaya sütununun tepesi.
func _tepesi(no: int) -> Vector3:
	var s: Array = _b.sutunlar[no]
	var c := kabuga(Vector3(s[0], s[3] + 5.0, s[1]), Vector3.DOWN)
	return c.position if not c.is_empty() else Vector3(s[0], s[3], s[1])


func _arenayi_kur() -> void:
	vantilator = Vantilator.new()
	vantilator.position = VANTILATOR
	vantilator.rotation_degrees.y = 4.0
	add_child(vantilator)
	fis = Fis.new()
	fis.position = FIS
	fis.rotation_degrees.y = -18.0
	add_child(fis)
	# kablo: fişin ucundan vantilatörün tabanına dolanır
	var uc := fis.transform * Vector3(-1.2, 0.24, 8.8)
	var n: Array[Vector3] = [fis.transform * Vector3(-1.3, 0.24, 7.4), uc]
	for p: Array in [[7.0, -91.2], [3.2, -90.6], [0.4, -93.6], [1.0, -98.6], [1.4, -103.0], [-1.0, -107.0], [-3.4, -110.5]]:
		n.append(zemine(Vector2(p[0], p[1]), 0.06))
	Kablo.ger(n, 0.32, "lastik", 12)
	# siperler
	koy("kaya_3", Vector2(-14.5, -82.0), Vector3(0, 40, 0), 1.4, -0.6)
	koy("makara_2", Vector2(9.4, -77.6), Vector3(0, 60, 5), 1.0, -0.4)
	koy("kaya_1", Vector2(-10.0, -98.5), Vector3(0, 100, 0), 1.5, -0.4)
	koy("tahta_kup_2", Vector2(17.4, -88.0), Vector3(6, 30, -5), 1.15, -0.4)
	koy("kaya_3", Vector2(3.4, -58.5), Vector3(0, 150, 0), 1.4, -0.6)
	fotograf("Vantilator", zemine(Vector2(-9.4, -57.0)), -118.0)


## Yarıktan sonraki sırt, arenanın ötesi ve kovana giden yol.
func _uzaklari_kur() -> void:
	koy("cekic", Vector2(-15.0, -41.0), Vector3(82, 40, 0), 0.8, 1.2)
	koy("kaya_3", Vector2(-5.0, -29.0), Vector3(0, 20, 0), 1.5, -0.6)
	koy("kaya_1", Vector2(2.6, -40.0), Vector3(0, 60, 0), 1.6, -0.5)
	koy("konserve", Vector2(-12.6, -49.0), Vector3(84, 60, 0), 1.0, 1.4)
	koy("kok", Vector2(8.0, -51.0), Vector3(0, 80, 0), 0.7, -0.4)
	sandik("vadi_4", zemine(Vector2(4.6, -27.0)), -50.0)
	sandik("vadi_gizli", zemine(Vector2(-17.2, -45.0)), 80.0, "", {"bopcu": 2, "nektar": 2, "para": 45}, true)
	yatak("vadi_demir_1", zemine(Vector2(-18.6, -36.0)), "demir", 3, "hurda_1", 0.10)
	yatak("vadi_demir_2", zemine(Vector2(20.4, 44.0)), "demir", 3, "hurda_1", 0.10)
	koy("ucurtma", Vector2(16.0, -124.0), Vector3(-78, 30, 0), 1.0, 0.5)
	koy("semsiye", Vector2(-1.0, -139.0), Vector3(70, 40, 0), 0.8, 2.0, "yok")
	koy("kaya_1", Vector2(4.6, -146.0), Vector3(0, 20, 0), 1.6, -0.5)
	var k := koy("kovan", Vector3(34, 0, -330), Vector3(0, 30, 0), 4.4, 0.0, "yok")
	k.position.y = -14.0


# --- olup bitenler ----------------------------------------------------------

func _basla() -> void:
	esinti = Esinti.new()
	esinti.acik = false
	add_child(esinti)
	kapi(zemine(Vector2(0, 109.4), 0.8), "Kum Meydanı'na dön", "kum_meydani", "Vadi")
	kapi(zemine(Vector2(13.4, -160.0), 0.8), "Dev Kovan'a git", "kovan_kapisi", "Baslangic", func() -> String:
		return "" if Oyun.gecti("kumari") else "Fırtına seni geri savuruyor. Önce vantilatörü durdur.")
	bulusma("vadi_a", zemine(Vector2(-3, 71)), 15.0, [
		[["parasutcu", -4.0, -3.0, 4.0], ["parasutcu", 4.0, -5.0, 4.6]],
		[["parasutcu", 0.0, -5.0, 1.0], ["normal", -4.0, 0.0], ["normal", 4.0, -1.0]]])
	bulusma("vadi_b", zemine(Vector2(5, 38)), 13.0, [
		[["igneci", -6.0, -5.0, 2.6], ["tombul", 2.0, -4.0], ["parasutcu", 5.0, 1.0, 4.4]]])
	bulusma("vadi_c", zemine(Vector2(-6, -41)), 13.0, [
		[["sovalye_kilic", -3.0, 0.0], ["parasutcu", 4.0, -4.0, 4.5], ["parasutcu", -6.0, -5.0, 4.5]],
		[["sovalye_mizrak", 2.0, -3.0], ["akinci", -4.0, 0.0], ["parasutcu", 5.0, 2.0, 1.0]]])
	if Oyun.gecti("kumari"):
		esinti.guc = 0.0
		vantilator.guc = 0.0
		vantilator.hiz = 0.0
		fis.cikar()
		_dindi(true)
		Ses.mekan_muzigi("firtina", "dovus")
		return
	Ses.mekan_muzigi("firtina", "dovus")
	Ses.ortam("ruzgar", -9.0)
	bolge(ARENA + Vector3(0, 2, 31), 13.0, func() -> void:
		if not Oyun.gecti("vadi"):
			Oyun.gorev_bitir("vadi")
			kendiliginden_kaydet("Vantilator"))
	_alan = boss_alani("kum_arisi", "kum_arisi", ARENA, ARENA_R, _boss_sahnesi)
	_alan.tetik = 15.5
	_alan.basladi.connect(_dovus_basladi)
	_alan.bitti.connect(_boss_bitti)
	if not Oyun.oldu("sahne:firtina"):
		_gelis()
	else:
		esinti.acik = true


func _process(dt: float) -> void:
	_zaman += dt
	var s := esinti.siddet if esinti else 0.0
	var dinmis := esinti != null and esinti.guc <= 0.0
	for c: Array in _carklar:
		c[2] -= (0.25 if dinmis else 1.3 + 17.0 * s) * float(c[1]) * dt
		(c[0] as Node3D).rotation.z = c[2]
	for u: Array in _ucurtmalar:
		var t := _zaman * (1.0 + 1.6 * s) + float(u[2])
		(u[0] as Node3D).rotation = (u[1] as Vector3) + Vector3(0.10 * sin(t * 1.3) - 0.35 * s, 0.16 * sin(t * 0.9), 0.12 * sin(t * 1.7)) * (0.3 if dinmis else 1.0)


## İlk geliş: vadi, sonundaki dev gölge ve ilk esinti.
func _gelis() -> void:
	Oyun.isaretle("sahne:firtina")
	Sinema.basla()
	var k := kahraman
	k.kilitle()
	var yer := k.global_position
	Sinema.kamera(yer + Vector3(3.6, 5.6, 9.0), yer + Vector3(-2.0, 6.0, -40.0), 58.0)
	Sinema.kamera(yer + Vector3(1.6, 2.6, 5.4), yer + Vector3(-1.4, 3.4, -40.0), 50.0, 4.2)
	Ekran.baslik("Fırtına Vadisi", "Bölüm 5", 2.6)
	await Sinema.bekle(2.8)
	Ses.cal("islik", Vector3.INF, 2.0)
	await Sinema.bekle(1.1)
	esinti.evre = Esinti.Evre.ESIYOR
	esinti.ani = 0.0
	Sinema.kamera(yer + Vector3(-1.7, 1.2, -3.0), yer + Vector3.UP * 0.95, 42.0)
	Sinema.kamera(yer + Vector3(-1.2, 1.1, -2.5), yer + Vector3.UP * 1.0, 40.0, 2.4)
	k.beden.duygu = "saskin"
	await Sinema.konus("kahraman", "Bu rüzgâr... Biri beni üflüyor sanki!", 2.4)
	k.beden.duygu = "sakin"
	k.coz()
	await Sinema.bitir()
	esinti.acik = true
	Ekran.ogret([["Esinti", "Büyük eşyaların arkasında dur, dinince koş"]], 8.0)


## Vantilatör ilk kez bütün boyuyla görünür; fişin yolunu kumdan çıkan boss keser.
func _boss_sahnesi(b: Boss, ilk: bool) -> void:
	var a := b as Boss
	a.set("fis", fis)
	esinti.acik = false
	var k := kahraman
	var orta := ARENA + Vector3(0, 0, 0)
	b.global_position = orta + Vector3(4.0, 1.6, -6.0)
	b.visible = false
	k.don(VANTILATOR)
	if ilk:
		Sinema.kamera(k.global_position + Vector3(1.4, 0.7, 3.4), VANTILATOR + Vector3(0, 15, 0), 62.0)
		Sinema.kamera(k.global_position + Vector3(0.9, 0.5, 2.6), VANTILATOR + Vector3(0, 19, 0), 56.0, 3.0)
		await Sinema.konus("kahraman", "Fırtınayı estiren buymuş... Kocaman bir vantilatör!", 2.8)
		var f := fis.global_transform * Vector3(0, 1.2, 1.0)
		Sinema.kamera(f + Vector3(-5.6, 2.6, 6.4), f, 46.0)
		Sinema.kamera(f + Vector3(-4.0, 1.6, 4.6), f, 42.0, 2.0)
		await Sinema.konus("kahraman", "Fişini çekersem durur.", 1.8)
	# kumun altından gelen tümsek
	var t: Tumsek = ekle(Tumsek.new(), orta + Vector3(-13.0, 0.05, -3.0))
	t.kabarik = 1.0
	var son := Vector3(b.global_position.x, orta.y + 0.05, b.global_position.z)
	Sinema.kamera(k.global_position + Vector3(1.6, 1.5, 3.4), son + Vector3(0, 0.4, 0), 50.0)
	create_tween().tween_property(t, "global_position", son, 1.5).set_trans(Tween.TRANS_SINE)
	await Sinema.bekle(1.6 if ilk else 0.8)
	t.queue_free()
	Efekt.sac("kum", son, 60, Vector3.UP, 10.0, 0.7, 2.2, 1.2)
	Efekt.sac("tane", son, 90, Vector3.UP, 12.0, 0.5, 1.6, 1.0)
	Efekt.sars(0.9)
	Ses.cal("gumbur", son, 4.0)
	b.visible = true
	b.govde.ezilme = 0.8
	var ust := orta.y + 2.6
	b.position.y = orta.y
	create_tween().tween_property(b, "position:y", ust, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var yan := ((k.global_position - son) * Vector3(1, 0, 1)).normalized()
	b.rotation.y = atan2(yan.x, yan.z)
	Sinema.kamera(son + yan * 6.4 + yan.cross(Vector3.UP) * 2.2 + Vector3.UP * 0.8, b, 50.0)
	Sinema.kamera(son + yan * 4.8 + yan.cross(Vector3.UP) * 1.2 + Vector3.UP * 0.7, b, 44.0, 2.0)
	await Sinema.bekle(0.6)
	b.kukre()
	Ekran.baslik(b.bilgi.ad, b.bilgi.unvan, 1.8 if ilk else 1.0)
	await Sinema.bekle(1.9 if ilk else 0.8)


func _dovus_basladi(b: Boss) -> void:
	esinti.acik = true
	esinti.ani = 0.0
	if not fis.cekildi.is_connected(_fis_cekildi):
		fis.cekildi.connect(_fis_cekildi)
	isaretler["fis"] = fis.tutulan()
	b.set("fis", fis)


## Her çekişte vantilatör biraz daha yavaşlar; üçüncüde durur, fırtına diner.
func _fis_cekildi(kac: int) -> void:
	var b := _alan.boss
	var kalan: float = [1.0, 0.72, 0.45, 0.0][kac]
	esinti.guc = kalan
	vantilator.guc = kalan
	if kac < 3:
		if is_instance_valid(b):
			b.call("fis_cekildi", kac)
		return
	Ses.cal("fis", VANTILATOR + Vector3(0, 17, 0), 8.0, 0.8)
	Sinema.basla(false)
	Dovus.dur = true
	Sinema.kamera(ARENA + Vector3(7.0, 1.6, 4.0), VANTILATOR + Vector3(0, 16, 0), 58.0)
	Sinema.kamera(ARENA + Vector3(6.0, 2.2, 1.0), VANTILATOR + Vector3(0, 17, 0), 52.0, 3.4)
	_dindi(false)
	await Sinema.bekle(3.4)
	Dovus.dur = false
	if is_instance_valid(b):
		b.call("fis_cekildi", 3)
	await Sinema.bitir(0.0)


## Toz çöker, ışık açılır.
func _dindi(hemen: bool) -> void:
	Ses.ortam("ruzgar", -20.0)
	var t := create_tween().set_parallel()
	var sure := 0.01 if hemen else 4.0
	t.tween_property(hava, "volumetric_fog_albedo", Color(0.84, 0.66, 0.78), sure)
	t.tween_property(hava, "volumetric_fog_ambient_inject", 0.1, sure)
	t.tween_property(_gunes, "light_energy", 3.9, sure)


func _boss_bitti() -> void:
	Oyun.gorev_bitir("kumari")
	kendiliginden_kaydet("Vantilator")
	await get_tree().create_timer(1.0).timeout
	Sinema.basla()
	var yer := zemine(Vector2(9.0, -119.0), 2.0)
	Sinema.kamera(yer + Vector3(-1.0, 2.0, 6.0), Vector3(30, 44, -300), 52.0)
	Sinema.kamera(yer + Vector3(0.6, 3.6, 1.0), Vector3(30, 60, -300), 48.0, 3.4)
	await Sinema.konus("kahraman", "Dev Kovan. Az kaldı abla, geliyorum!", 3.0)
	await Sinema.bitir()
	await bolum_sonu()


# --- bot -------------------------------------------------------------------

func bot_yap(b: Bot, k: Kahraman, dt: float) -> bool:
	if k.durum != Kahraman.Durum.SERBEST and k.durum != Kahraman.Durum.SIYRILMA:
		return false
	var boss := _alan.boss if is_instance_valid(_alan) else null
	if is_instance_valid(boss) and boss.get("kacti_mi") and fis.acik:
		return _bot_fise(b, k, boss, dt)
	return _bot_yariktan(b, k, dt)


## Fişe koşar, asılır; altı kabarınca kaçar.
func _bot_fise(b: Bot, k: Kahraman, boss: Boss, dt: float) -> bool:
	var kac := boss.bot_nokta(k)
	if kac != Vector3.INF and kac.distance_to(k.global_position) < 5.0:
		b.git(k, kac, dt, 0.8)
		if boss.get("_alt_ani") > 0.55:
			b._bas_an("siyril", 30)
		return true
	var yer := fis.tutulan()
	if ((yer - k.global_position) * Vector3(1, 0, 1)).length() > 1.0:
		b.git(k, yer, dt, 0.5)
	else:
		b._bas("etkiles")
	return true


## Yarığı esinti dinince, hava sütunlarında yükselerek geçer.
func _bot_yariktan(b: Bot, k: Kahraman, dt: float) -> bool:
	var p := k.global_position
	if hedef_isareti() == "cikis" or p.z > 25.5 or p.z < -19.5 or Dovus.savas_var():
		_bot_asama = 0
		return false
	var sutun: Array[Vector3] = [_sutunlar[1].global_position, _sutunlar[2].global_position]
	var sakin := esinti.evre == Esinti.Evre.SAKIN and esinti.kalan() > 2.6
	if k.is_on_floor() and p.z < -16.0:
		b.git(k, Vector3(0, p.y, -27), dt)
		return true
	if k.is_on_floor():
		_bot_asama = 0 if p.z > 8.0 else 1
		if not sakin or esinti.kalan() < 3.4:
			return true
	else:
		b._bas("zipla")
		if _bot_asama < 2 and _sutunlar[_bot_asama + 1].icinde(p) and p.y > TEPE and sakin:
			_bot_asama += 1
	var hedef := sutun[_bot_asama] if _bot_asama < 2 else Vector3(0, 0, -27)
	var fark := (hedef - p) * Vector3(1, 0, 1)
	k.kamera.yon = atan2(-fark.x, -fark.z)
	if fark.length() > 0.6 or k.is_on_floor():
		b._bas("ileri")
	if k.is_on_floor() and _kiyi(p.x, p.z) < 1.4 and b._tik % 20 < 10:
		b._bas("zipla")
	return true
