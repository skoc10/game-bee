class_name Gezgin
extends Node
## Geliştirme aracı: bir mekânda meraklı bir oyuncu gibi gelişigüzel gezer ve oyuncunun canını sıkacak yerleri yazar:
## içinden çıkılamayan köşeler (KAPAN), aşağı düşülen kıyılar (DÜŞTÜ) ve kameranın kahramanı göremediği yerler (KAMERA).
## Bot hep doğru yoldan gider, bu ise gitmez. Arılar karşısına çıkınca yenilmiş sayılır, canı hiç bitmez.
##
##   godot --headless --fixed-fps 60 --path . res://arac/gezgin.tscn -- mekan=magara sure=900 tohum=1
##
## gorev=ad    ilerleme o göreve gelmiş gibi hazırlanır (varsayılan kralice: bütün kapılar açık)

const SIKISMA := 15.0                 ## bu kadar saniye iki metre öteye gidemezse kaçmayı dener
const DENEME := 1.2                   ## her yönde bu kadar saniye yürür
const YON := 16

var arg := {}
var sure := 0.0

var _yon_ani := 0.0
var _zipla := false
var _durak := Vector3.INF
var _durak_ani := 0.0
var _deneme := -1                     # kaçış denemesinin sırası; -1 gezerken
var _deneme_ani := 0.0
var _isinlanma := 0.0
var _son := Vector3.INF
var _gorunmez := 0.0
var _sayac := {}                      # bulgu -> [kaç kez, örnek]
var _gezilen := {}                    # 4 metrelik kareler: ne kadar yer gezildi
var _iz: Array[Vector3] = []          # son sekiz saniyenin yerleri, yarım saniyede bir
var _iz_ani := 0.0


func _ready() -> void:
	process_physics_priority = -100
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		arg[a.get_slice("=", 0)] = a.get_slice("=", 1)
	Kayit.klasor = "user://bot_%d/" % OS.get_process_id()
	DirAccess.make_dir_recursive_absolute(Kayit.klasor)
	KameraKolu.fareyi_yakala = false
	seed(int(arg.get("tohum", "1")))
	Oyun.yeni_oyun()
	Bot.hazirla(Oyun, String(arg.get("gorev", "kralice")))
	Oyun.seviye = Veri.al("denge").seviye_tavani
	Oyun.can = Oyun.en_cok_can()
	Oyun.mekan = String(arg.get("mekan", "kum_meydani"))
	(func() -> void:
		var d := (load(Veri.al("mekanlar")[Oyun.mekan].sahne) as PackedScene).instantiate()
		get_tree().root.add_child(d)
		get_tree().current_scene = d).call_deferred()


func _physics_process(dt: float) -> void:
	var k := Dovus.kahraman
	if not is_instance_valid(k) or not is_instance_valid(Mekan.simdiki) or Gecis.gecerken:
		return
	sure += dt
	if sure > float(arg.get("sure", "600")):
		_bitir()
		return
	Oyun.can = Oyun.en_cok_can()
	for d: Node3D in Dovus.dusmanlar.duplicate():
		if d is Dusman and not (d as Dusman).durum in [Dusman.Durum.SAHNE, Dusman.Durum.YENILDI]:
			(d as Dusman).hasar_al(Hasar.yeni(99999.0, "kilic", Vector3.FORWARD, 1.0, d.global_position))
	if Sinema.acik or k.durum in [Kahraman.Durum.KILITLI, Kahraman.Durum.OLU]:
		_tut("ileri", false)
		_tut("etkiles", Sinema.acik)
		_durak_ani = sure
		return
	_tut("etkiles", false)
	var yer := k.global_position
	if _son != Vector3.INF and yer.distance_to(_son) > 2.5:
		_bulgu("DÜŞTÜ ", yer, "%s  dibi %s  izi %s" % [Mekan.simdiki.kimlik, _son.round(), " ".join(_iz.map(func(p: Vector3) -> String: return "%d,%d,%d" % [p.x, p.y, p.z]))])
		_durak = yer
	_son = yer
	if sure > _iz_ani:
		_iz_ani = sure + 0.5
		_iz.append(yer)
		if _iz.size() > 16:
			_iz.pop_front()
	_gezilen[Vector2i(int(yer.x / 4.0), int(yer.z / 4.0))] = true
	_kameraya_bak(k, dt)
	if yer.distance_to(_durak) > 2.0:
		_durak = yer
		_durak_ani = sure
		_deneme = -1
	elif _deneme < 0 and sure - _durak_ani > SIKISMA:
		_deneme = 0
		_deneme_ani = sure
	if _deneme >= 0:
		_kac(k)
	else:
		_gez(k)


func _gez(k: Kahraman) -> void:
	if sure > _isinlanma:
		_isinlanma = sure + 50.0
		_basa_don(k)
	if sure > _yon_ani:
		_yon_ani = sure + randf_range(0.5, 4.0)
		k.kamera.yon = randf() * TAU if randf() < 0.45 else k.kamera.yon + randf_range(-1.2, 1.2)
		_zipla = randf() < 0.5
	_tut("ileri", true)
	_tut("zipla", _zipla and fmod(sure, 1.6) < 1.2)


## Sırayla bütün yönlere yürür, sonra zıplayarak bir daha dener. Hiçbiri olmazsa orası kapandır.
func _kac(k: Kahraman) -> void:
	if sure - _deneme_ani > DENEME:
		_deneme += 1
		_deneme_ani = sure
	if _deneme >= YON * 2:
		_bulgu("KAPAN ", k.global_position, "ferah %s  durum %d  yerde %s  binek %s  çarptığı %s" % [k.ferah(k.global_position), k.durum, k.is_on_floor(), k.durum == Kahraman.Durum.BINEK, k.get_slide_collision(0).get_collider().get_parent().name if k.get_slide_collision_count() > 0 else "-"])
		_deneme = -1
		_durak_ani = sure
		_basa_don(k)
		return
	k.kamera.yon = _deneme * TAU / YON
	_tut("ileri", true)
	_tut("zipla", _deneme >= YON and sure - _deneme_ani > 0.1)


## Mekânın bilinen yerlerinden birine döner; her köşesi gezilsin.
func _basa_don(k: Kahraman) -> void:
	var m := Mekan.simdiki
	var yerler: Array = m.isaretler.values() + m.girisler.values().map(func(g: Array) -> Vector3: return g[0]) + m.yol
	yerler = yerler.filter(func(y: Variant) -> bool: return y is Vector3)
	for i in 30:
		var y: Vector3 = yerler.pick_random()
		var ilk := y.y
		y.y = Mekan.zemin_yuksekligi(y + Vector3.UP * 0.8)
		if y.y > m.alt + 1.0 and absf(y.y - ilk) < 5.0 and k.ferah(y):
			k.global_position = y + Vector3.UP * 0.1
			k.velocity = Vector3.ZERO
			k._son_yer = y
			k.reset_physics_interpolation()
			break
	_son = k.global_position
	_iz.clear()
	_durak = _son
	_durak_ani = sure


func _kameraya_bak(k: Kahraman, dt: float) -> void:
	var goz := get_viewport().get_camera_3d()
	if goz == null:
		return
	var bas := k.global_position + Vector3.UP * 1.1
	var isin := PhysicsRayQueryParameters3D.create(goz.global_position, bas, 1)
	var kapali := not k.get_world_3d().direct_space_state.intersect_ray(isin).is_empty()
	_gorunmez = _gorunmez + dt if kapali else 0.0
	if _gorunmez > 2.0:
		_gorunmez = 0.0
		_bulgu("KAMERA", k.global_position, "kameranın yeri %s" % goz.global_position.snapped(Vector3.ONE * 0.1))


func _tut(tus: String, basili: bool) -> void:
	if basili != Input.is_action_pressed(tus):
		if basili:
			Input.action_press(tus)
		else:
			Input.action_release(tus)


func _bulgu(tur: String, yer: Vector3, ek: String) -> void:
	var ad := "%s %s" % [tur, (yer / 3.0).round() * 3.0]
	if not _sayac.has(ad):
		_sayac[ad] = [0, "yer %s  %s" % [yer.snapped(Vector3.ONE * 0.1), ek]]
	_sayac[ad][0] += 1


func _bitir() -> void:
	set_physics_process(false)
	var adlar := _sayac.keys()
	adlar.sort()
	for ad: String in adlar:
		print("%s  %d kez  %s" % [ad, _sayac[ad][0], _sayac[ad][1]])
	print("GEZGİN %s  %.0f sn  %d kare gezildi  %d bulgu" % [Oyun.mekan, sure, _gezilen.size(), _sayac.size()])
	for ad in DirAccess.get_files_at(Kayit.klasor):
		DirAccess.remove_absolute(Kayit.klasor + ad)
	DirAccess.remove_absolute(Kayit.klasor)
	get_tree().quit()
