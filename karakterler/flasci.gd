class_name Flasci
extends Karakter
## Savaştaki Kameraman: arıya yaklaşır, flaşını patlatıp gözlerini kamaştırır. Yenilmez, arılar ona saldırmaz.

const MENZIL := 9.0
const KORLUK := 2.2

var savasta := false
var hucum := false                    ## ara sahnede de koşar, arılara bakmadan yuvasına gider
var yuva := Vector3.ZERO              ## savaş yokken durduğu yer

var _sayac := randf_range(1.5, 4.5)
var _cekiyor := 0.0


static func ac(yer: Vector3, yon_derece: float, ikinci := false) -> Flasci:
	var f := Flasci.new()
	f.kim = "kameraman_2" if ikinci else "kameraman"
	f.model = f.kim
	f.yon = deg_to_rad(yon_derece)
	f.ilgi = 0.0
	f.kati = false
	f.yuva = yer
	f.position = yer
	return f


func _physics_process(dt: float) -> void:
	if (savasta and not Sinema.acik) or hucum:
		_dovus(dt)
	else:
		hiz = Vector3.ZERO
	super(dt)


func _dovus(dt: float) -> void:
	_sayac -= dt
	if _cekiyor > 0.0:
		_cekiyor -= dt
		if _cekiyor <= 0.0:
			beden.birak()
	var d: Dusman = null if hucum else yakin_dusman(global_position, 26.0)
	if _cekiyor > 0.0:
		hiz = Vector3.ZERO
		if d:
			bakilan(d.global_position)
		return
	var hedef := yuva
	var dur := 0.6
	if d:
		hedef = d.global_position
		dur = 5.2
	var f := (hedef - global_position) * Vector3(1, 0, 1)
	hiz = f.normalized() * minf(3.9, (f.length() - dur) * 3.0) if f.length() > dur + 0.2 else Vector3.ZERO
	hiz += uzak_dur(self) * 2.0
	if d and f.length() < dur + 1.5:
		yon = atan2(f.x, f.z)
		if _sayac <= 0.0:
			_sayac = randf_range(5.0, 7.0)
			_flas(d)


func _flas(d: Dusman) -> void:
	_cekiyor = 1.1
	hiz = Vector3.ZERO
	bakilan(d.global_position)
	beden.oynat("foto")
	Ses.cal("makara", global_position, -4.0, 1.5)
	await get_tree().create_timer(0.55).timeout
	if not is_inside_tree():
		return
	var yer := global_position + Vector3.UP * 1.1 + Vector3(sin(yon), 0, cos(yon)) * 0.5
	Ses.cal("flas", yer, -2.0, 1.15)
	(Mekan.ekle(IsikPatlamasi.new(), yer) as IsikPatlamasi).basla(Color(0.95, 0.97, 1.0), 9.0, MENZIL, 0.35)
	for a in Dovus.alandakiler(yer, MENZIL):
		if a.uyanik and not a.bilgi.has("unvan"):
			a.kor_et(KORLUK)
			Efekt.sac("yildiz", a.global_position + Vector3.UP * a.yaricap, 4, Vector3.UP, 1.6, 0.8, 0.9, 0.3)


## Savaşın içinde en yakın uyanık arı.
static func yakin_dusman(yer: Vector3, menzil: float) -> Dusman:
	var bulunan: Dusman = null
	var en := menzil
	for d in Dovus.dusmanlar:
		if d.uyanik and d.vurulabilir():
			var u := (d.global_position - yer).length()
			if u < en:
				en = u
				bulunan = d
	return bulunan


## Dostlar iç içe geçmesin, kahramanın ayağına dolanmasın diye yana iten küçük bir yön.
static func uzak_dur(n: Node3D) -> Vector3:
	var it := Vector3.ZERO
	var digerleri: Array = n.get_tree().get_nodes_in_group("dostlar")
	if is_instance_valid(Dovus.kahraman):
		digerleri.append(Dovus.kahraman)
	for o: Node3D in digerleri:
		var f := (n.global_position - o.global_position) * Vector3(1, 0, 1)
		if o != n and f.length() < 1.7:
			it += (f.normalized() if f.length() > 0.05 else Vector3.RIGHT) * (1.7 - f.length())
	return it


func _enter_tree() -> void:
	add_to_group("dostlar")
