class_name Pet
extends Node3D
## Kahramanın yanındaki küçük dost. Aynı anda yalnızca biri çağrılır; R sıradakini getirir.
## Alt sınıflar kendi işini _yasa() içinde yapar.

const YAKINLIK := 2.1                 ## kameraya bundan yakın düşerse görünmez

static var yaninda: Pet

var kahraman: Kahraman
var kimlik := ""
var hiz := Vector3.ZERO

var _zaman := 0.0
var _model: Node3D
var _silik := -1.0                    # modele son verilen gizlenme uzaklığı


## Seçili peti kahramanın yanına getirir.
static func cagir(k: Kahraman) -> void:
	if is_instance_valid(yaninda):
		Efekt.sac("yildiz", yaninda.global_position, 8, Vector3.UP, 2.0, 0.9)
		yaninda.queue_free()
		yaninda = null
	if Oyun.pet == "" or Mekan.simdiki == null:
		return
	var p: Pet = (load("res://petler/%s.gd" % Oyun.pet) as GDScript).new()
	p.kimlik = Oyun.pet
	p.kahraman = k
	yaninda = Mekan.ekle(p, k.position + k.yon.cross(Vector3.UP) * 1.2 + Vector3.UP)
	Efekt.sac("yildiz", p.global_position, 12, Vector3.UP, 2.5, 0.9)


static func siradaki(k: Kahraman) -> void:
	if Oyun.petler.is_empty():
		return
	var i := Oyun.petler.find(Oyun.pet)
	if Oyun.petler.size() == 1 and is_instance_valid(yaninda):
		return
	Oyun.pet = Oyun.petler[(i + 1) % Oyun.petler.size()]
	cagir(k)
	var b: Dictionary = Veri.al("petler")[Oyun.pet]
	Ekran.bildir("%s yanında" % b.lakap, Tema.YESIL, Tema.ikon("pet_" + Oyun.pet))
	Ses.cal("pet", Vector3.INF, -4.0)


func _ready() -> void:
	var yol := "res://model/pet_%s.glb" % kimlik
	if ResourceLoader.exists(yol):
		_model = (load(yol) as PackedScene).instantiate()
		add_child(_model)
	_kur()


func _kur() -> void:
	pass


## Kameranın önüne geçen pet görüşü kapatmasın diye bu uzaklıktan yakında silikleşir. 0: hep görünür.
func _gizlenme() -> float:
	return YAKINLIK


func _silikles(uzaklik: float) -> void:
	if uzaklik == _silik or _model == null:
		return
	_silik = uzaklik
	for g: GeometryInstance3D in _model.find_children("*", "GeometryInstance3D", true, false):
		g.visibility_range_begin = uzaklik
		g.visibility_range_begin_margin = 0.7 if uzaklik > 0.0 else 0.0
		g.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF if uzaklik > 0.0 else GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED


func _physics_process(dt: float) -> void:
	_zaman += dt
	_silikles(_gizlenme())
	if is_instance_valid(kahraman):
		if global_position.distance_to(kahraman.global_position) > 26.0:
			global_position = kahraman.global_position + Vector3.UP
			reset_physics_interpolation()
		_yasa(dt)


func _yasa(_dt: float) -> void:
	pass


## Uçan petler için: kahramanın omzunun yanındaki noktaya süzülür.
func _suzul(hedef: Vector3, en_cok: float, dt: float) -> void:
	var fark := hedef - global_position
	hiz = hiz.lerp((fark * 3.0).limit_length(en_cok), 1.0 - exp(-4.0 * dt))
	global_position += hiz * dt
	var yatay := Vector3(hiz.x, 0, hiz.z)
	var yon := yatay if yatay.length() > 0.6 else kahraman.yon
	rotation.y = lerp_angle(rotation.y, atan2(yon.x, yon.z), 1.0 - exp(-7.0 * dt))
	rotation.x = lerpf(rotation.x, clampf(yatay.length() * 0.05, 0.0, 0.4), 1.0 - exp(-5.0 * dt))


func _parca(ad: String) -> Node3D:
	return _model.find_child(ad, true, false) if _model else null
