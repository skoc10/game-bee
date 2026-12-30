class_name Fis
extends Etkilesim
## Vantilatörün fişi. E basılı tutulunca kahraman asılır; her asılışta üçte biri çıkar, üçüncüde fiş yerinden kurtulur.
## Önü +Z'dir: fiş o yana çekilir. Vurulunca ya da E bırakılınca iş yarıda kalır.

signal cekildi(kac: int)

const SURE := 1.9                     ## bir asılışın süresi
const ADIM := 0.62                    ## her asılışta fişin çıktığı yol (m)
const KULP := 1.35                    ## tutulan kulpun yana uzaklığı

var kac := 0                          ## kaç kez çekildi (3 = çıktı)
var ilerleme := 0.0

var _fis: Node3D
var _yer := Vector3.ZERO
var _sekil: CollisionShape3D            # fişin çarpışması kendisiyle birlikte kayar
var _ceken: Kahraman
var _isik: OmniLight3D


func _ready() -> void:
	super()
	metin = "Fişi çek (basılı tut)"
	acik = false
	var m := Mekan.model_ac("fis")
	add_child(m)
	_fis = m.get_node("fis")
	_yer = _fis.position
	for s: CollisionShape3D in Mekan.carpisma_ekle(m, "fis").get_children():
		if s.shape == Mekan.carpisma_sekli("fis", "fis"):
			_sekil = s
	_isik = OmniLight3D.new()
	_isik.light_color = Color(0.55, 0.80, 1.0)
	_isik.omni_range = 7.0
	_isik.light_energy = 0.0
	_isik.position = Vector3(0, 1.6, -0.1)
	add_child(_isik)
	_yerlestir()


## Kahramanın asılırken durduğu yer.
func tutulan() -> Vector3:
	return global_transform * Vector3(KULP, 0.0, 2.35 + kac * ADIM)


## Fiş çıkmış olarak başlasın: fırtına daha önce dinmişse.
func cikar() -> void:
	kac = 3
	acik = false
	_yerlestir()


func _yerlestir() -> void:
	_fis.position = _yer + Vector3.BACK * (kac + smoothstep(0.0, 1.0, ilerleme) * 0.8) * ADIM
	if kac >= 3:
		_fis.position += Vector3(0.5, -0.9, 0.9)
		_fis.rotation = Vector3(0.10, 0.35, 0.5)
	_sekil.transform = _fis.transform
	mesafe = 3.4 + kac * ADIM


func etkiles(k: Kahraman) -> void:
	if _ceken == null:
		_ceken = k
		k.beden.oynat("cek")
		Ses.cal("kivilcim", global_position, 0.0, 0.8)


func _physics_process(dt: float) -> void:
	_isik.light_energy = lerpf(_isik.light_energy, 0.0, 1.0 - exp(-7.0 * dt))
	if _ceken == null:
		if ilerleme > 0.0 and kac < 3:
			ilerleme = maxf(0.0, ilerleme - dt * 0.12)
			_yerlestir()
		return
	var k := _ceken
	var istek := Input.get_vector("sola", "saga", "ileri", "geri").length()
	if not acik or k.durum != Kahraman.Durum.SERBEST or not Input.is_action_pressed("etkiles") or istek > 0.4 or k.global_position.distance_to(tutulan()) > 2.4:
		_birak()
		return
	var yer := tutulan()
	k.global_position = k.global_position.lerp(Vector3(yer.x, k.global_position.y, yer.z), 1.0 - exp(-8.0 * dt))
	k.don(k.global_position - global_basis.z)
	k.surukleme = Vector3.ZERO
	if not k.beden.oynuyor("cek"):
		k.beden.oynat("cek")
	ilerleme += dt / SURE
	Ekran.gostergeler.istem_payi = ilerleme
	Efekt.sarsinti = maxf(Efekt.sarsinti, 0.18 + 0.2 * ilerleme)
	_yerlestir()
	_fis.position += Vector3(randf_range(-1, 1), randf_range(-1, 1), 0.0) * 0.03 * ilerleme
	if randf() < 0.35:
		_kivilcim(3)
	if ilerleme >= 1.0:
		_cikti()


func _kivilcim(sayi: int) -> void:
	Efekt.sac("kivilcim", global_transform * Vector3(randf_range(-0.6, 0.6), 1.5, 0.1), sayi, global_basis.z + Vector3.UP, 5.0, 0.8, 0.9)
	_isik.light_energy = randf_range(2.0, 5.0)
	if randf() < 0.3:
		Ses.cal("kivilcim", global_position, -6.0, 1.0, 0.2)


func _birak() -> void:
	if _ceken.beden.oynuyor("cek"):
		_ceken.beden.birak()
	_ceken = null
	Ekran.gostergeler.istem_payi = 0.0


func _cikti() -> void:
	var k := _ceken
	_birak()
	kac += 1
	ilerleme = 0.0
	acik = false
	_yerlestir()
	_kivilcim(40)
	_isik.light_energy = 14.0
	Ses.cal("fis", global_position, 5.0, 0.6)
	Ses.cal("catla", global_position, -2.0, 1.4)
	Efekt.sars(0.7)
	Ekran.parla(Color(0.6, 0.85, 1.0), 0.35, 0.4)
	k.velocity = global_basis.z * 4.5 + Vector3.UP * 3.0
	cekildi.emit(kac)
