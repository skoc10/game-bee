class_name Kahraman
extends CharacterBody3D
## Oyuncunun yönettiği minik insan: koşar, zıplar, süzülür, sıyrılır ve dövüşür.
## Görünüşünü beden.gd, kamerayı kamera.gd yönetir; vuruşların sayıları veri/vuruslar.json'dadır.

signal vurdu(dusman: Dusman)          ## kılıç bir arıya değdi; ısıran pet bunu dinler

enum Durum { SERBEST, SALDIRI, SIYRILMA, YARALI, KILITLI, OLU, BINEK }

const SIYRILMA := 0.42                ## sıyrılmanın süresi
const DOKUNULMAZ := [0.03, 0.34]      ## sıyrılırken vurulamadığı aralık
const TAMPON := 0.24                  ## erken basılan tuşun hatırlandığı süre
const DOLUM := 0.35                   ## yayın gerilme süresi

@export_group("Koşma")
@export var kosma_hizi := 5.4
@export var hizlanma := 32.0
@export var yavaslama := 38.0
@export var havada_hizlanma := 14.0
@export_group("Zıplama")
@export var ziplama_yuksekligi := 1.5
@export var yercekimi := 24.0
@export var dusme_carpani := 1.35     ## düşerken yerçekimi bu kadar artar, zıplama dolgun hissettirir
@export var gec_ziplama := 0.10       ## kenardan düştükten sonra zıplanabilen süre

var durum := Durum.SERBEST
var yon := Vector3.FORWARD            ## bedenin baktığı yön
var ruzgar := Vector3.ZERO            ## rüzgâr alanları her adımda doldurur; yukarı esen, açık kanadı kaldırır
var surukleme := Vector3.ZERO         ## esintinin sürüklediği hız (m/sn); her adımda yeniden verilir
var yapiskan := 0.0                   ## bala basınca 1 olur, kendiliğinden geçer
var gorunmez := 0.0                   ## Kum Perdesi'nin kalan süresi
var demir := 0.0                      ## Demir Deri'nin kalan süresi
var nisanda := false
var binek: Node3D
var binek_durusu := "otur"            ## binekteki hareketi; vagonda boştur, ayakta durur
var mesale: Mesale                    ## elde yanan kibrit; yoksa null

var _istek := {}                      # tuş -> hatırlanan süre
var _ani := 0.0                       # bu durumda geçen süre
var _dokunulmaz := 0.0                # yaralanınca kısa süre yeniden vurulmaz
var _yerden_ayrilali := 0.0
var _cift := false                    # havadaki ikinci zıplama kullanıldı mı
var _suzulme := 3.0                   # kalan süzülme süresi
var _dalista := false
var _inis_hizi := 0.0
var _vurus := {}                      # süren vuruşun veri/vuruslar.json satırı
var _vurus_turu := ""
var _vurus_hizi := 1.0
var _vurulanlar := []
var _hedef: Dusman
var _kombo := 0
var _kombo_bekle := 0.0
var _vurus_sayisi := 0
var _tekme_bekle := 0.0
var _sonraki_is: Callable             # hareketin vuruş anında yapılacak iş: ok, bopçu
var _is_ani := 0.0
var _gerilme := 0.0
var _yakindaki: Node3D
var _guc_basili := -1.0
var _izler := {}
var _son_yer := Vector3.ZERO          # kahramanın bastığı son sağlam yer
var _yer_sayaci := 0.0               # yerde aralıksız geçen süre
var _sikisma := 0.0
var _gecilen: Array[Vector3] = []     # arkada bırakılan sağlam yerler; sıkışan oyuncu bunlardan birine konur
var _dusulen := Vector3.INF           # son düşüşten önce basılan yer
var _dusus_sayisi := 0                # oradan üst üste kaç kez düşüldüğü
var _dar_yer := Vector3.INF           # uğraşıp da ayrılamadığı yer
var _dar_sure := 0.0
var _dar_yonler := PackedFloat32Array([0, 0, 0, 0, 0, 0, 0, 0])   # sekiz yönün her birinde boşa geçen süre
var _hayalet: ShaderMaterial
var _yuruyus := 0                       # sahnelerdeki yürüyüşün sırası; yenisi eskisini keser

@onready var kamera: KameraKolu = $KameraKolu
@onready var beden: Beden = $Beden
@onready var gucler: Gucler = $Gucler


func _ready() -> void:
	Dovus.kahraman = self
	yon = Vector3.FORWARD.rotated(Vector3.UP, rotation.y)
	kamera.yon = rotation.y
	rotation = Vector3.ZERO
	beden.rotation.y = atan2(yon.x, yon.z)
	_suzulme = Oyun.suzulme_suresi()
	_son_yer = global_position
	beden.ayak_basti.connect(_ayak_basti)
	Oyun.silah_degisti.connect(silahi_tak)
	for yan: String in ["sag", "sol"]:
		_izler[yan] = BicakIzi.new()
		add_child(_izler[yan])
	silahi_tak()
	fareyi_al()


func _exit_tree() -> void:
	if Dovus.kahraman == self:
		Dovus.kahraman = null


func fareyi_al() -> void:
	if kamera.fareyi_yakala:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


# --- her fizik adımı -------------------------------------------------------

func _physics_process(dt: float) -> void:
	_ani += dt
	_dokunulmaz = maxf(0.0, _dokunulmaz - dt)
	_tekme_bekle = maxf(0.0, _tekme_bekle - dt)
	_kombo_bekle = maxf(0.0, _kombo_bekle - dt)
	yapiskan = maxf(0.0, yapiskan - dt * 1.5)
	_suruyor(dt)
	_tuslari_oku(dt)
	if durum == Durum.BINEK:
		_binekte(dt)
		return
	var yerde := is_on_floor()
	var yatay := Vector3(velocity.x, 0.0, velocity.z)
	var istenen := _istenen_yon()
	match durum:
		Durum.SERBEST:
			yatay = _serbest(dt, yatay, istenen, yerde)
		Durum.SALDIRI:
			yatay = _saldiri(dt, yatay, istenen, yerde)
		Durum.SIYRILMA:
			yatay = yon * lerpf(11.0, 4.6, smoothstep(0.10, SIYRILMA, _ani)) * (0.6 if yapiskan > 0.0 else 1.0)
			if _ani >= SIYRILMA:
				_gec(Durum.SERBEST)
		Durum.YARALI:
			yatay = yatay.move_toward(Vector3.ZERO, 22.0 * dt)
			if _ani > 0.34:
				_gec(Durum.SERBEST)
		_:
			yatay = yatay.move_toward(Vector3.ZERO, yavaslama * dt)
	_hareket_et(dt, yatay, yerde)
	_darda_mi(dt, istenen)
	_etkilesim(yerde)
	_gorunus(dt)


func _suruyor(dt: float) -> void:
	gorunmez = maxf(0.0, gorunmez - dt)
	demir = maxf(0.0, demir - dt)
	if _hayalet and gorunmez <= 0.0 and demir <= 0.0:
		_kapla(null)
	if _sonraki_is.is_valid():
		_is_ani -= dt
		if _is_ani <= 0.0:
			var is_ := _sonraki_is
			_sonraki_is = Callable()
			is_.call()


func _tuslari_oku(dt: float) -> void:
	for ad: String in _istek.keys():
		_istek[ad] -= dt
		if _istek[ad] <= 0.0:
			_istek.erase(ad)
	nisanda = false
	if not girdi_acik():
		_istek.clear()
		return
	for ad: String in ["zipla", "siyril", "vurus", "tekme", "bopcu", "etkiles", "mesale", "pet", "pusula", "nektar"]:
		if Input.is_action_just_pressed(ad):
			_istek[ad] = TAMPON
	for i in 4:
		if Input.is_action_just_pressed("silah_%d" % (i + 1)):
			Oyun.yuva_sec(i + 1)
	nisanda = Input.is_action_pressed("nisan") and durum in [Durum.SERBEST, Durum.BINEK]
	# Q'ya kısa basınca güç kullanılır, basılı tutunca güç seçilir
	if Input.is_action_just_pressed("ozel_guc") and Oyun.guc != "":
		_guc_basili = 0.0
	elif _guc_basili >= 0.0:
		_guc_basili += dt
		if _guc_basili > 0.4 and Oyun.gucler.size() > 1:
			_guc_basili = -1.0
			Ekran.ac_pencere("res://arayuz/guc_sec.gd")
		elif not Input.is_action_pressed("ozel_guc"):
			_guc_basili = -1.0
			gucler.kullan(Oyun.guc)
	if _tuket("mesale"):
		mesaleyi_degistir()
	if _tuket("nektar"):
		nektar_ic()
	if _tuket("pusula") and Oyun.oldu("pusula"):
		Ekran.ac_pencere("res://arayuz/pusula.gd")
	if _tuket("pet") and durum != Durum.BINEK:
		Pet.siradaki(self)


func girdi_acik() -> bool:
	return durum not in [Durum.KILITLI, Durum.OLU] and not Sinema.acik and not Gecis.gecerken and Ekran.pencere == null


func _tuket(tus: String) -> bool:
	return _istek.erase(tus)


## Basılan yön tuşlarının dünyadaki yönü; uzunluğu 0 ile 1 arasındadır.
func _istenen_yon() -> Vector3:
	if not girdi_acik():
		return Vector3.ZERO
	var girdi := Input.get_vector("sola", "saga", "ileri", "geri")
	return Basis(Vector3.UP, kamera.yon) * Vector3(girdi.x, 0.0, girdi.y)


func kosma() -> float:
	return kosma_hizi * (1.1 if "hiz" in Oyun.gelismeler else 1.0) * (0.45 if yapiskan > 0.0 else 1.0)


func _serbest(dt: float, yatay: Vector3, istenen: Vector3, yerde: bool) -> Vector3:
	var hiz := kosma() * (0.5 if nisanda else 1.0) * (1.22 if beden.suzuluyor else 1.0)
	var oran := havada_hizlanma if not yerde else (hizlanma if istenen.length() > 0.1 else yavaslama)
	yatay = yatay.move_toward(istenen * hiz, oran * dt)
	if nisanda:
		yon = -(Basis(Vector3.UP, kamera.yon) * Vector3.BACK)
	elif yatay.length() > 0.4:
		yon = yatay.normalized()
	_nisan_al(dt)
	if _tuket("siyril"):
		_siyril(istenen)
	elif _tuket("tekme"):
		_tekme_at(istenen)
	elif _tuket("bopcu"):
		_bopcu_at()
	elif not nisanda and _tuket("vurus"):
		_vur(istenen, yerde)
	return yatay if durum == Durum.SERBEST else Vector3(velocity.x, 0.0, velocity.z)


func _hareket_et(dt: float, yatay: Vector3, yerde: bool) -> void:
	_yerden_ayrilali = 0.0 if yerde else _yerden_ayrilali + dt
	var dikey := velocity.y - yercekimi * (dusme_carpani if velocity.y < 0.0 else 1.0) * dt
	beden.suzuluyor = false
	if yerde:
		_cift = false
		_suzulme = minf(Oyun.suzulme_suresi(), _suzulme + dt * 6.0)
	if durum == Durum.SERBEST or (durum == Durum.SALDIRI and not _dalista and _ani * _vurus_hizi > _vurus.get("iptal", 9.0)):
		if _istek.has("zipla") and _yerden_ayrilali <= gec_ziplama:
			dikey = sqrt(2.0 * yercekimi * ziplama_yuksekligi)
			_tuket("zipla")
			_yerden_ayrilali = INF
			_gec(Durum.SERBEST)
			Ses.cal("zipla", Vector3.INF, -8.0)
		elif _istek.has("zipla") and not yerde and not _cift:
			dikey = sqrt(2.0 * yercekimi * ziplama_yuksekligi * 0.85)
			_tuket("zipla")
			_cift = true
			beden.kanat_cirp()
			Efekt.sac("tuy", global_position + Vector3.UP * 0.8, 6, Vector3.DOWN, 2.0, 0.7)
			Ses.cal("kanat", Vector3.INF, -5.0)
		elif dikey > 0.0 and girdi_acik() and Input.is_action_just_released("zipla") and not _cift:
			dikey *= 0.45    # kısa basınca kısa zıplar
		if not yerde and velocity.y < 1.0 and _suzulme > 0.0 and girdi_acik() and Input.is_action_pressed("zipla") and _yerden_ayrilali > 0.18:
			beden.suzuluyor = true
			if ruzgar.y > 2.0:      # hava sütununda kanat yorulmaz
				_suzulme = minf(Oyun.suzulme_suresi(), _suzulme + dt * 6.0)
				_cift = false
			else:
				_suzulme -= dt
			dikey = lerpf(velocity.y, maxf(-1.7, ruzgar.y - 1.7), 1.0 - exp(-7.0 * dt))
			yatay += Vector3(ruzgar.x, 0.0, ruzgar.z) * dt * 2.2
	yatay += Vector3(ruzgar.x, 0.0, ruzgar.z) * dt * (0.6 if yerde else 0.3)
	ruzgar = ruzgar.move_toward(Vector3.ZERO, 30.0 * dt)
	if _dalista:
		dikey = -25.0
	velocity = Vector3(yatay.x, maxf(dikey, -32.0), yatay.z)
	_inis_hizi = -velocity.y
	_suruklen()
	_arenada_tut()
	# dar bir yarıkta asılı kalan dalış ya da düşüş biter
	_sikisma = _sikisma + dt if not is_on_floor() and get_real_velocity().length() < 0.6 else 0.0
	if _sikisma > 0.5 and _dalista:
		_dalista = false
		_gec(Durum.SERBEST)
		beden.birak()
	elif _sikisma > 1.5:
		_sikisma = 0.0
		dustu()
	if not is_on_floor():
		_yer_sayaci = 0.0
	else:
		_yer_sayaci += dt
		if _yer_sayaci > 0.5 and get_floor_normal().y > 0.8:
			_son_yer = global_position
			_yer_sayaci = 0.0
			if _gecilen.is_empty() or _gecilen[-1].distance_to(_son_yer) > 5.0:
				_gecilen.append(_son_yer)
				if _gecilen.size() > 8:
					_gecilen.pop_front()
		if not yerde:
			_indi()
	if global_position.y < Mekan.alt_sinir():
		dustu()


## Kendi hızına esintininkini ekleyip ilerler; sonra yine yalnızca kendi hızını bilir ki koşusu ve yönü bozulmasın.
func _suruklen() -> void:
	if surukleme == Vector3.ZERO:
		move_and_slide()
		return
	var esen := surukleme.normalized()
	var kendi := velocity.dot(esen)
	velocity += surukleme
	move_and_slide()
	velocity -= surukleme
	velocity += esen * maxf(0.0, minf(kendi, 0.0) - velocity.dot(esen))      # arkası duvara dayanınca geri tepmesin
	surukleme = Vector3.ZERO


func _indi() -> void:
	beden.yere_in(_inis_hizi)
	if _inis_hizi > 7.0:
		Efekt.sac("kum", global_position, 7, Vector3.UP, 1.6, 0.9)
		Ses.cal("inis", Vector3.INF, -9.0)
	if _dalista:
		_dalista = false
		_baslat(Veri.al("vuruslar").dalis, "dalis", yon)
		Efekt.sac("kum", global_position + Vector3.UP * 0.1, 34, Vector3.UP, 5.5, 0.95, 1.5, 0.8)
		Efekt.sac("tane", global_position + Vector3.UP * 0.1, 40, Vector3.UP, 6.0, 0.6)
		Efekt.sars(0.45)
		Ses.cal("dalis")


## Son bastığı sağlam yer.
func zemini() -> Vector3:
	return _son_yer


## Bir yere sıkışan oyuncuyu geçtiği son açık yere, yoksa en yakın girişe koyar (duraklat menüsündeki "Takıldım").
func kurtar() -> bool:
	if durum in [Durum.BINEK, Durum.OLU, Durum.KILITLI]:
		return false
	var yerler: Array[Vector3] = []
	for i in range(_gecilen.size() - 1, -1, -1):
		if _gecilen[i].distance_to(global_position) > 3.0:
			yerler.append(_gecilen[i])
	if Dovus.arena_yaricapi > 0.0:                # dövüş alanında kalmalı
		for i in 8:
			yerler.append(Dovus.arena_merkezi + Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 8.0) * Dovus.arena_yaricapi * 0.55)
		yerler = yerler.filter(func(y: Vector3) -> bool: return ((y - Dovus.arena_merkezi) * Vector3(1, 0, 1)).length() < Dovus.arena_yaricapi)
	elif is_instance_valid(Mekan.simdiki):
		var girisler: Array = Mekan.simdiki.girisler.values().map(func(g: Array) -> Vector3: return g[0])
		girisler.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_to(global_position) < b.distance_to(global_position))
		yerler.append_array(girisler)
	for y in yerler:
		y.y = Mekan.zemin_yuksekligi(y + Vector3.UP * 0.6)
		if ferah(y):
			global_position = y + Vector3.UP * 0.1
			velocity = Vector3.ZERO
			_son_yer = y
			reset_physics_interpolation()
			return true
	return false


## Her yana yürüyüp de kıpırdayamayan oyuncu kendiliğinden kurtarılır. Bir çukurda altı saniye uğraşana ise
## duraklat menüsündeki düğme söylenir.
func _darda_mi(dt: float, istenen: Vector3) -> void:
	if global_position.distance_to(_dar_yer) > 1.0:
		_dar_yer = global_position
		_dar_sure = 0.0
		_dar_yonler.fill(0.0)
	elif durum == Durum.SERBEST and istenen.length() > 0.5:
		_dar_sure += dt
		if (get_real_velocity() * Vector3(1, 0, 1)).length() < 1.5:
			_dar_yonler[roundi(atan2(istenen.x, istenen.z) / TAU * 8.0) & 7] += dt
		if _her_yon_kapali() and kurtar():
			Ekran.parla(Color.BLACK, 1.0, 0.7)
			return
		if _dar_sure > 6.0:
			_dar_sure = -60.0
			if not ferah(global_position):
				Ekran.ogret([["duraklat", "Sıkıştıysan \"Takıldım\"ı seç"]], 7.0)


## Dört bir yana yürümeyi denedi ama hiçbirinde yol alamadı mı? Tek bir duvara yaslanan oyuncu bunu sağlamaz.
func _her_yon_kapali() -> bool:
	for i in 8:
		if _dar_yonler[i] < 0.35 and _dar_yonler[(i + 1) & 7] < 0.35 and _dar_yonler[(i + 2) & 7] < 0.35:
			return false
	return true


## Kahraman bu noktaya konsa yürüyerek, zıplayarak ya da çift zıplayarak bir yöne 2,5 metre gidebilir mi?
func ferah(yer: Vector3) -> bool:
	var bas := Transform3D(Basis.IDENTITY, yer + Vector3.UP * 0.12)
	for boy: float in [0.12, 0.6, 1.3, 2.2, 2.7]:
		if test_move(bas, Vector3.UP * boy):
			return false
		var ust := bas.translated(Vector3.UP * boy)
		for i in 16:
			if not test_move(ust, Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 16.0) * 2.5):
				return true
	return false


## Bastığı yer birazdan düşecekse (kırılgan petek) son sağlam yer olarak akılda tutulmaz.
func yer_sayma() -> void:
	_yer_sayaci = 0.0


## Boş bir çukura düşen kahraman canının birazını yitirip son bastığı yere döner.
## Aynı yerden üst üste üçüncü düşüşünde, çıkışı olmayan bir çıkıntıda sayılıp daha önce geçtiği bir yere konur.
func dustu() -> void:
	_dusus_sayisi = _dusus_sayisi + 1 if _dusulen.distance_to(_son_yer) < 3.0 else 1
	_dusulen = _son_yer
	if _dusus_sayisi >= 3 and Dovus.arena_yaricapi <= 0.0:
		while not _gecilen.is_empty() and _gecilen[-1].distance_to(_dusulen) < 6.0:
			_gecilen.pop_back()
		if not _gecilen.is_empty():
			_son_yer = _gecilen[-1]
			_dusus_sayisi = 0
	global_position = _son_yer + Vector3.UP * 0.4
	velocity = Vector3.ZERO
	reset_physics_interpolation()
	Ekran.parla(Color.BLACK, 1.0, 0.7)
	Oyun.can = maxf(1.0, Oyun.can - Oyun.en_cok_can() * 0.10)
	Oyun.degisti.emit()


func _arenada_tut() -> void:
	if Dovus.arena_yaricapi <= 0.0:
		return
	var fark := global_position - Dovus.arena_merkezi
	fark.y = 0.0
	if fark.length() > Dovus.arena_yaricapi:
		var icerisi := Dovus.arena_merkezi + fark.normalized() * Dovus.arena_yaricapi
		global_position = Vector3(icerisi.x, global_position.y, icerisi.z)


func _gec(yeni: Durum) -> void:
	if yeni != Durum.SALDIRI:
		_iz_ac(false)
	durum = yeni
	_ani = 0.0


# --- vuruşlar --------------------------------------------------------------

func _vur(istenen: Vector3, yerde: bool) -> void:
	var takim: String = Veri.al("silahlar")[Oyun.silah].takim
	if takim == "yay":
		_hizli_ok(istenen)
	elif not yerde and _yerden_ayrilali > 0.12:
		_dalista = true
		_vurus = {"hareket": "dalis_hava", "sure": 9.0, "an": 9.0, "bit": 9.0, "iptal": 9.0, "atilim": 0.0}
		_vurus_turu = "dalis"
		_vurus_hizi = 1.0
		_hedefe_don(istenen, 7.0)
		_gec(Durum.SALDIRI)
		beden.oynat("dalis_hava")
		Ses.cal("savur", Vector3.INF, -4.0, 0.8)
	else:
		var kombo: Array = Veri.al("vuruslar")[takim]
		if _kombo_bekle <= 0.0:
			_kombo = 0
		var v: Dictionary = kombo[_kombo % kombo.size()]
		_kombo += 1
		_vurus_sayisi += 1
		_baslat(v, takim, istenen, float(Veri.al("silahlar")[Oyun.silah].hiz))
		Ses.cal("savur", Vector3.INF, -5.0, 0.85 if v.get("agir", false) else 1.05)


func _baslat(v: Dictionary, vurus_turu: String, istenen: Vector3, hiz := 1.0) -> void:
	_vurus = v
	_vurus_turu = vurus_turu
	_vurus_hizi = hiz
	_vurulanlar.clear()
	_gec(Durum.SALDIRI)
	if vurus_turu != "dalis":
		_hedefe_don(istenen, 5.0)
	beden.oynat(v.hareket, hiz)
	_kombo_bekle = v.sure / hiz + 0.35
	if vurus_turu == "kilic" and v.get("agir", false) and Oyun.silah == "ikiz" and Oyun.kilic_artisi >= 5:
		_dev_makas()


## Basılan yöne, yoksa bakılan yöne en uygun arıya döner.
func _hedefe_don(istenen: Vector3, menzil: float) -> void:
	var bakilan := istenen.normalized() if istenen.length() > 0.3 else yon
	_hedef = Dovus.hedef_sec(global_position, bakilan, menzil)
	if _hedef:
		var fark := _hedef.global_position - global_position
		fark.y = 0.0
		if fark.length() > 0.1:
			yon = fark.normalized()
	else:
		yon = bakilan


func _saldiri(dt: float, yatay: Vector3, istenen: Vector3, yerde: bool) -> Vector3:
	var t := _ani * _vurus_hizi
	if _dalista:
		return yatay.move_toward(yon * 7.0, 30.0 * dt)
	# vuruş anına kadar hedefe doğru atılır, dibine gelince durur
	var hiz := 0.0
	if t < _vurus.bit:
		hiz = _vurus.atilim * (1.0 if _hedef else 0.55)
		if is_instance_valid(_hedef):
			var uzak := Vector2(_hedef.global_position.x - global_position.x, _hedef.global_position.z - global_position.z).length() - _hedef.yaricap
			hiz = minf(hiz * clampf((uzak - 0.75) * 1.4, 0.0, 1.9), 11.0)
	yatay = yatay.move_toward(yon * hiz, (90.0 if hiz > 0.0 else 34.0) * dt)
	_iz_ac(t > _vurus.an - 0.05 and t < _vurus.bit + 0.05)
	if t >= _vurus.an and t <= _vurus.bit:
		_dilimi_vur()
	if _tuket("siyril"):
		_siyril(istenen)
	elif t > _vurus.iptal:
		if _tuket("tekme"):
			_tekme_at(istenen)
		elif _tuket("bopcu"):
			_bopcu_at()
		elif _tuket("vurus"):
			_vur(istenen, yerde)
		elif istenen.length() > 0.3 or t >= _vurus.sure:
			_gec(Durum.SERBEST)
			beden.birak()
	return yatay


func _dilimi_vur() -> void:
	var menzil: float = _vurus.menzil + (0.7 if _vurus_turu == "kilic" and Oyun.silah == "ikiz" and Oyun.kilic_artisi >= 5 and _vurus.get("agir", false) else 0.0)
	var silah: Dictionary = Veri.al("silahlar")[Oyun.silah]
	for d in Dovus.dilimdekiler(global_position + Vector3.UP * 0.8, yon, menzil, _vurus.aci):
		if d in _vurulanlar:
			continue
		_vurulanlar.append(d)
		var itme := (d.global_position - global_position) * Vector3(1, 0, 1)
		var tekme := _vurus_turu == "tekme"
		var h := Hasar.yeni(_vurus.hasar * Oyun.hasar_carpani("" if tekme else Oyun.silah), _vurus_turu, itme, _vurus.guc)
		h.agir = _vurus.get("agir", false)
		h.etki = "" if tekme else silah.get("etki", "")
		h.yer = d.global_position - itme.normalized() * d.yaricap * 0.8 + Vector3.UP * randf_range(-0.15, 0.25)
		match d.hasar_al(h):
			Dusman.VURDU:
				vurdu.emit(d)
				Efekt.dondur(0.095 if h.agir else 0.06)
				Efekt.sars(0.30 if h.agir else 0.16)
				Ses.cal("vurus_agir" if h.agir else "vurus", h.yer)
			Dusman.KESTI:
				Efekt.dondur(0.04)
				Efekt.sars(0.12)
				Efekt.sac("kivilcim", h.yer, 22, -yon + Vector3.UP * 0.6, 6.5, 0.65)
				Ses.cal("kalkan", h.yer)
				velocity = -yon * 3.0
	Dovus.esyalara_vur(global_position + Vector3.UP * 0.8, yon, menzil, _vurus.aci, _vurulanlar)
	if Oyun.silah == "cam" and _vurus_turu == "kilic" and _vurus.get("agir", false) and not _vurulanlar.has("dalga"):
		_vurulanlar.append("dalga")
		Mekan.ekle(CamDalga.new(), global_position + Vector3.UP * 0.7 + yon * 1.2).atil(yon)


func _siyril(istenen: Vector3) -> void:
	if istenen.length() > 0.2:
		yon = istenen.normalized()
	_dalista = false
	_sonraki_is = Callable()
	_gec(Durum.SIYRILMA)
	beden.oynat("siyril")
	Efekt.sac("kum", global_position + Vector3.UP * 0.1, 9, -yon + Vector3.UP * 0.5, 2.6, 0.5)
	Ses.cal("siyril", Vector3.INF, -6.0)


func _tekme_at(istenen: Vector3) -> void:
	if "ayak_bicagi" not in Oyun.silahlar or _tekme_bekle > 0.0:
		return
	_tekme_bekle = Veri.al("vuruslar").tekme.bekleme
	_baslat(Veri.al("vuruslar").tekme, "tekme", istenen)
	Ses.cal("savur", Vector3.INF, -5.0, 1.3)


## +5 olan ikiz kılıç, kombonun son vuruşunda dev makasa dönüşür.
func _dev_makas() -> void:
	for yan: String in ["sag", "sol"]:
		var bicak := beden.parca("makas_" + yan)
		if bicak:
			var t := create_tween()
			t.tween_property(bicak, "scale", Vector3(1.5, 1.5, 1.75), 0.14)
			t.tween_interval(0.30)
			t.tween_property(bicak, "scale", Vector3.ONE, 0.18)
	Efekt.sac("yildiz", global_position + Vector3.UP * 1.6, 8, Vector3.UP, 2.0, 0.9)


# --- yay ve bopçu ----------------------------------------------------------

func _nisan_al(dt: float) -> void:
	var yayli := Oyun.silah == "yay"
	Ekran.gostergeler.nisan = nisanda
	if nisanda and yayli:
		if not beden.oynuyor("yay_nisan") and not beden.oynuyor("yay"):
			beden.oynat("yay_nisan")
			_gerilme = 0.0
		_gerilme = minf(1.0, _gerilme + dt / DOLUM)
		if _gerilme >= 1.0 and _tuket("vurus"):
			_gerilme = 0.0
			beden.oynat("yay_nisan")
			ok_at(kamera.nisan_noktasi(60.0), 1.0)
	elif beden.oynuyor("yay_nisan"):
		beden.birak()
	elif nisanda and _tuket("vurus"):
		_vur(-(Basis(Vector3.UP, kamera.yon) * Vector3.BACK), is_on_floor())
	Ekran.gostergeler.nisan_dolu = _gerilme if yayli else 1.0


## Nişan almadan basılan sol tık: en yakın arıya çabuk bir ok.
func _hizli_ok(istenen: Vector3) -> void:
	if beden.oynuyor("yay"):
		return
	_hedefe_don(istenen, 22.0)
	beden.oynat("yay", 1.35)
	_sonraki_is = func() -> void:      # hedef üye değişkenden okunur; ok çıkana dek yenilmiş olabilir
		ok_at(_hedef.global_position if is_instance_valid(_hedef) else global_position + Vector3.UP * 0.9 + yon * 20.0, 0.8)
	_is_ani = 0.31


## hedef verilirse ok ona doğru kıvrılır. Binekteyken ok harcanmaz: heybede yedeği vardır.
func ok_at(nokta: Vector3, guc: float, hedef: Dusman = null) -> void:
	if durum != Durum.BINEK and not Oyun.harca("ok"):
		Ekran.bildir("Ok kalmadı, yakın silaha geçtin", Tema.KIRMIZI)
		Ses.cal("bos", Vector3.INF, -8.0)
		Oyun.silah_sec(Oyun.yakin_silah)
		return
	var cikis := beden.silah_yeri("sol").origin
	var ok: Ok = Mekan.ekle(Ok.new(), cikis)
	ok.hedef = hedef
	if durum == Durum.BINEK:
		ok.tasiyan = velocity
	ok.at((nokta - cikis).normalized(), Veri.al("vuruslar").yay.hasar * Oyun.hasar_carpani("yay") * guc)
	Ses.cal("yay", Vector3.INF, -4.0)


func _bopcu_at() -> void:
	if Oyun.adet("bopcu") <= 0:
		Ekran.bildir("Bopçu kalmadı", Tema.KIRMIZI)
		return
	if beden.oynuyor("firlat"):
		return
	var hedef := kamera.nisan_noktasi(16.0) if nisanda else Vector3.INF
	if not nisanda:
		_hedefe_don(_istenen_yon(), 11.0)
		hedef = _hedef.global_position if _hedef else global_position + yon * 6.5
	beden.oynat("firlat")
	_is_ani = Veri.al("vuruslar").bopcu.an
	_sonraki_is = func() -> void:
		if Oyun.harca("bopcu"):
			var b: Bopcu = Mekan.ekle(Bopcu.new(), beden.silah_yeri("sol").origin)
			b.at(hedef)
			Ses.cal("firlat", Vector3.INF, -5.0)


# --- hasar -----------------------------------------------------------------

func vurulabilir() -> bool:
	return durum not in [Durum.KILITLI, Durum.OLU] and gorunmez <= 0.0 and not Gecis.gecerken


## Gerçekten yaralandıysa doğru döner.
func hasar_al(h: Hasar) -> bool:
	if not vurulabilir() or Sinema.acik or _dokunulmaz > 0.0:
		return false
	if durum == Durum.SIYRILMA and _ani >= DOKUNULMAZ[0] and _ani <= DOKUNULMAZ[1]:
		_dokunulmaz = 0.35
		Efekt.yavaslat(0.35, 0.35)
		Efekt.sac("yildiz", global_position + Vector3.UP * 0.8, 5, Vector3.UP, 1.5, 1.0)
		Ses.cal("kusursuz", Vector3.INF, -5.0)
		return false
	if demir > 0.0:
		_dokunulmaz = 0.2
		Efekt.sac("kivilcim", h.yer, 14, -h.yon, 5.0, 0.7)
		Ses.cal("kalkan", h.yer)
		return false
	Oyun.can -= h.miktar * (Oyun.denge().kolay.alinan_hasar if Ayarlar.kolay else 1.0)
	_dokunulmaz = 0.55
	Ekran.gostergeler.yaralan()
	Efekt.sars(0.45)
	Efekt.dondur(0.05)
	Ses.cal("yara", Vector3.INF, -3.0)
	Oyun.degisti.emit()
	if durum == Durum.BINEK:
		if is_instance_valid(binek) and binek.has_method("vuruldu"):
			binek.call("vuruldu")
	elif Oyun.can <= 0.0:
		_ol()
		return true
	else:
		_dalista = false
		_sonraki_is = Callable()
		velocity = h.yon * h.guc * Vector3(1, 0, 1) + Vector3.UP * 2.5
		yon = -(h.yon * Vector3(1, 0, 1)).normalized() if absf(h.yon.y) < 0.95 else yon
		_gec(Durum.YARALI)
		beden.oynat("yarali")
	Oyun.can = maxf(Oyun.can, 1.0)
	return true


func _ol() -> void:
	Oyun.can = 0.0
	_gec(Durum.OLU)
	beden.oynat("yikil")
	beden.duygu = "aci"
	Dovus.dur = true
	Efekt.yavaslat(0.25, 1.4)
	Ses.cal("yenilgi")
	await get_tree().create_timer(1.6).timeout
	Gecis.yeniden_dog()


# --- ara sahneler ----------------------------------------------------------

func kilitle() -> void:
	if durum == Durum.BINEK or durum == Durum.OLU:
		return
	_dalista = false
	_sonraki_is = Callable()
	nisanda = false
	beden.birak()
	_gec(Durum.KILITLI)


func coz() -> void:
	if durum == Durum.KILITLI:
		beden.birak()
		beden.bak = null
		beden.duygu = "sakin"
		_gec(Durum.SERBEST)


## Ara sahnede verilen noktaya yürür. Atlanırsa ya da önünde bir engel varsa doğrudan oraya konur.
func yuru(nokta: Vector3, hiz := 3.2) -> void:
	var sinir := 6.0
	var en_yakin := INF
	var duran := 0.0
	_yuruyus += 1
	var benim := _yuruyus
	while sinir > 0.0 and not Sinema.atla:
		var fark := (nokta - global_position) * Vector3(1, 0, 1)
		if fark.length() < 0.15:
			break
		duran += get_physics_process_delta_time()
		if fark.length() < en_yakin - 0.05:
			en_yakin = fark.length()
			duran = 0.0
		elif duran > 0.6:
			sinir = 0.0
			break
		yon = fark.normalized()
		velocity = Vector3(yon.x * minf(hiz, fark.length() * 5.0 + 0.4), velocity.y, yon.z * minf(hiz, fark.length() * 5.0 + 0.4))
		sinir -= get_physics_process_delta_time()
		await get_tree().physics_frame
		if benim != _yuruyus:
			return
	if Sinema.atla or sinir <= 0.0:
		global_position = Vector3(nokta.x, Mekan.zemin_yuksekligi(nokta) + 0.02, nokta.z)
		reset_physics_interpolation()
	velocity = Vector3(0.0, velocity.y, 0.0)


## Süren yürüyüşü keser; kahramanı noktanın üstüne kaydırıp bak'a döndürür.
func konum(nokta: Vector3, bak: Vector3) -> void:
	_yuruyus += 1
	velocity = Vector3.ZERO
	create_tween().tween_property(self, "global_position", Vector3(nokta.x, Mekan.zemin_yuksekligi(nokta) + 0.02, nokta.z), 0.12)
	yon = ((bak - nokta) * Vector3(1, 0, 1)).normalized()


func don(nokta: Vector3) -> void:
	var fark := (nokta - global_position) * Vector3(1, 0, 1)
	if fark.length() > 0.05:
		yon = fark.normalized()


# --- binek -----------------------------------------------------------------

func bin(b: Node3D) -> void:
	binek = b
	velocity = Vector3.ZERO
	_yakindaki = null
	Ekran.gostergeler.istem = ""
	_gec(Durum.BINEK)
	beden.birak()
	if binek_durusu != "":
		beden.oynat(binek_durusu)
	$Sekil.set_deferred("disabled", true)
	silahi_tak()


func in_() -> void:
	binek = null
	binek_durusu = "otur"
	beden.burgu = 0.0
	_hedef = null
	Ekran.gostergeler.hedef = null
	kamera.hiz_acisi = 5.0
	$Sekil.set_deferred("disabled", false)
	beden.birak()
	_gec(Durum.SERBEST)
	silahi_tak()


## Binekte yalnızca kollar dövüşür: mızrak ve kılıç çevreye, yay uzağa yetişir.
## Yay hedefini kendi bulur: bakılan yere en yakın arı, görünürde yoksa en yakındaki. Sol tık basılı kaldıkça ok atılır;
## sağ tıkta bakış o arıya döner, fare oynatılınca başka bir arı seçilir.
func _binekte(dt: float) -> void:
	var yayli := Oyun.silah == "yay"
	var ek := "binekte_" if binek_durusu == "otur" else ""
	_binekte_nisan(dt, yayli)
	if _kombo_bekle <= 0.0 and (_tuket("vurus") or yayli and girdi_acik() and Input.is_action_pressed("vurus")):
		_kombo_bekle = 0.42
		if yayli and Dovus.alandakiler(global_position + Vector3.UP * 0.6, 2.8).is_empty():      # dibine girene yayın gövdesiyle vurur
			beden.oynat(ek + "yay", 1.5)
			ok_at(_hedef.global_position if _hedef else kamera.nisan_noktasi(60.0 if nisanda else 40.0), 1.0, _hedef)
		else:
			var mizrakli: bool = Veri.al("silahlar")[Oyun.silah].takim == "mizrak"
			_vurus = (Veri.al("vuruslar").mizrak if mizrakli else Veri.al("vuruslar").kilic)[0]
			_vurus_turu = "mizrak" if mizrakli else "kilic"
			_vurulanlar.clear()
			beden.oynat(ek + String(_vurus.hareket))
			Ses.cal("savur", Vector3.INF, -5.0)
			_is_ani = 0.14
			_sonraki_is = func() -> void:
				for d in Dovus.alandakiler(global_position + Vector3.UP * 0.6, 4.6 if mizrakli else 3.4):
					var h := Hasar.yeni(_vurus.hasar * 1.5 * Oyun.hasar_carpani(), _vurus_turu, d.global_position - global_position, 6.0, d.global_position)
					h.agir = true
					if d.hasar_al(h) == Dusman.VURDU:
						Efekt.dondur(0.05)
						Efekt.sars(0.2)
						Ses.cal("vurus", h.yer)
	# yay, atılacak bir arı varken gergin bekler
	var gergin := yayli and girdi_acik() and (nisanda or _hedef != null)
	if gergin and (not beden.oynuyor() or beden.oynuyor(binek_durusu)):
		beden.oynat(ek + "yay_nisan")
	elif not gergin and (not beden.oynuyor() or beden.oynuyor(ek + "yay_nisan")):
		if binek_durusu != "":
			beden.oynat(binek_durusu)
		else:
			beden.birak()
	beden.savasta = binek_durusu == ""
	beden.guncelle(dt, Vector3.ZERO, true)


## Yayın hedefini seçer, ekrandaki halkayı ve nişanı günceller; okçu belden yukarısıyla hedefine döner.
func _binekte_nisan(dt: float, yayli: bool) -> void:
	var g := Ekran.gostergeler
	_hedef = kamera.bakilan(45.0, 36.0 if nisanda else 50.0, _hedef if is_instance_valid(_hedef) else null) if yayli else null
	if _hedef == null and not nisanda:
		_hedef = Dovus.hedef_sec(global_position, yon, 30.0 if yayli else 5.0)
	if yayli and nisanda and _hedef and kamera.fareden_beri > 0.35:
		kamera.don(_hedef.global_position, 4.5, dt)
	g.hedef = _hedef if yayli and girdi_acik() else null
	g.nisan = nisanda
	g.nisan_dolu = 1.0 - clampf(_kombo_bekle / 0.42, 0.0, 1.0) if yayli else 1.0
	var bakis := beden.rotation.y
	if yayli and _hedef:
		var fark := _hedef.global_position - global_position
		bakis = atan2(fark.x, fark.z)
	elif yayli and nisanda:
		bakis = kamera.yon + PI
	beden.burgu = lerpf(beden.burgu, clampf(wrapf(bakis - beden.rotation.y, -PI, PI), -1.9, 1.9), 1.0 - exp(-12.0 * dt))


# --- etkileşim, silah ve görünüş -------------------------------------------

func _etkilesim(yerde: bool) -> void:
	_yakindaki = null
	if durum == Durum.SERBEST and yerde and girdi_acik():
		var en_iyi := INF
		for e: Node3D in get_tree().get_nodes_in_group("etkilesim"):
			var uzak := e.global_position.distance_to(global_position + Vector3.UP * 0.4)
			if uzak < e.mesafe and uzak < en_iyi and e.etkilesebilir():
				en_iyi = uzak
				_yakindaki = e
	Ekran.gostergeler.istem = _yakindaki.etkilesim_metni() if _yakindaki else ""
	if _yakindaki and _tuket("etkiles"):
		_yakindaki.etkiles(self)


## Bir nektar içer: 50 can.
func nektar_ic() -> bool:
	if Oyun.can >= Oyun.en_cok_can():
		return false
	if not Oyun.harca("nektar"):
		Ekran.bildir("Nektar kalmadı", Tema.KIRMIZI)
		return false
	Oyun.iyiles(Oyun.denge().nektar)
	if durum == Durum.SERBEST:
		beden.oynat("ic")
	Ses.cal("bal", Vector3.INF, -2.0, 1.2)
	Efekt.sac("polen", global_position + Vector3.UP * 0.9, 14, Vector3.UP, 1.8, 0.9, 0.8, 0.3)
	return true


func silahi_tak() -> void:
	var takim: String = Veri.al("silahlar")[Oyun.silah].takim
	beden.mizrakli = takim == "mizrak"
	beden.mesaleli = is_instance_valid(mesale)
	if "ayak_bicagi" in Oyun.silahlar:
		beden.ayak_bicagi_tak()
	if Oyun.silah == "ikiz":
		beden.tak("sag", null)
		beden.tak("sol", null)
	elif takim == "kilic":
		beden.tak("sag", _silah_modeli(Oyun.silah))
		beden.tak("sol", _silah_modeli(Oyun.silah))
	elif takim == "mizrak":
		beden.tak("sag", _silah_modeli("mizrak"))
		beden.tak("sol", null)
		beden.bicak_goster("sol", false)
	else:
		beden.tak("sol", _silah_modeli("yay"))
		beden.tak("sag", null)
		beden.bicak_goster("sag", false)
	if is_instance_valid(mesale):
		mesale.ele_al(beden)
	for yan: String in _izler:
		(_izler[yan] as BicakIzi).renk = Veri.renk(Veri.al("silahlar")[Oyun.silah].renk)
		(_izler[yan] as BicakIzi).uc = 2.1 if takim == "mizrak" else 1.08


func _silah_modeli(ad: String) -> Node3D:
	var yol := "res://model/silah_%s.glb" % ad
	return (load(yol) as PackedScene).instantiate() if ResourceLoader.exists(yol) else Node3D.new()


func _iz_ac(acik: bool) -> void:
	if _izler.is_empty():
		return
	var kollar := []
	if acik and _vurus_turu in ["kilic", "mizrak", "dalis"]:
		kollar = {"vurus_1": ["sag"], "vurus_2": ["sol"], "mizrak_1": ["sag"], "mizrak_2": ["sag"]}.get(_vurus.get("hareket", ""), ["sag", "sol"])
	for yan: String in _izler:
		(_izler[yan] as BicakIzi).acik = yan in kollar


func mesaleyi_degistir() -> void:
	if not Oyun.oldu("mesale") or durum == Durum.BINEK:
		return
	if is_instance_valid(mesale):
		mesaleyi_sondur()
	elif Oyun.kibrit > 0.02:
		_mesaleyi_al()
	else:
		Ekran.bildir("Kibrit bitti. Bir köz bul.", Tema.KIRMIZI)
		Ses.cal("bos", Vector3.INF, -8.0)


## Kibriti bir közden tazeler ve yakar.
func mesale_yak() -> void:
	Oyun.kibrit = 1.0
	_mesaleyi_al()


## Kibrit söner. bitir doğruysa yeniden yakmak için köz gerekir.
func mesaleyi_sondur(bitir := false) -> void:
	if bitir:
		Oyun.kibrit = 0.0
	if is_instance_valid(mesale):
		mesale.sondur()
	mesale = null
	silahi_tak()


func _mesaleyi_al() -> void:
	if not is_instance_valid(mesale):
		mesale = Mesale.new()
		add_child(mesale)
	silahi_tak()


func _ayak_basti(yer: Vector3, aci: float, guc: float) -> void:
	if not is_on_floor():
		return
	if Mekan.kumlu():
		Efekt.iz_birak(Vector3(yer.x, global_position.y, yer.z), aci)
		Efekt.sac("tane", yer + Vector3.UP * 0.03, int(5 * guc), Vector3.UP - yon * 0.6, 1.5, 0.5)
		if guc > 0.8:
			Efekt.sac("kum", yer, 1, Vector3.UP - yon, 0.8, 0.5, 0.8)
	Ses.cal("adim" if Mekan.kumlu() else "adim_sert", Vector3.INF, -17.0 + 5.0 * guc)


## Bütün bedene ince bir örtü geçirir: Demir Deri'nin parıltısı, Kum Perdesi'nin silikliği.
func _kapla(malzeme: ShaderMaterial) -> void:
	_hayalet = malzeme
	for g: GeometryInstance3D in beden.find_children("*", "GeometryInstance3D", true, false):
		g.material_overlay = malzeme
		g.transparency = 0.72 if malzeme and gorunmez > 0.0 else 0.0


func ort(malzeme: ShaderMaterial) -> void:
	_kapla(malzeme)


func _gorunus(dt: float) -> void:
	beden.yon_kilidi = NAN if durum == Durum.SERBEST and not nisanda and not _hedefli_is() else atan2(yon.x, yon.z)
	beden.savasta = Dovus.savas_var() and durum != Durum.KILITLI
	if durum == Durum.SERBEST and beden.duygu in ["sakin", "kizgin"]:
		beden.duygu = "kizgin" if beden.savasta else "sakin"
	beden.guncelle(dt, velocity, is_on_floor(), get_floor_normal() if is_on_floor() else Vector3.UP)
	for yan: String in _izler:
		(_izler[yan] as BicakIzi).ilerlet(beden.silah_yeri(yan), dt)
	Ekran.gostergeler.kanat = _suzulme / Oyun.suzulme_suresi() if not is_on_floor() else 1.0


func _hedefli_is() -> bool:
	return beden.oynuyor("yay") or beden.oynuyor("firlat")
