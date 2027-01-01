class_name Gucler
extends Node3D
## Boss'lardan kazanılan özel güçler. Q ile kullanılır, dolana kadar beklenir.


func kullan(ad: String) -> bool:
	if Oyun.guc_dolum < 1.0:
		Ses.cal("bos", Vector3.INF, -8.0)
		return false
	var k: Kahraman = get_parent()
	Oyun.guc_dolum = 0.0
	Oyun.degisti.emit()
	k.beden.oynat("guc")
	Ses.cal("guc")
	call("_" + ad, k)
	return true


## Çevresini yakar ve aydınlatır.
func _kor_dalgasi(k: Kahraman) -> void:
	await _bekle(0.30)
	var yer := k.global_position + Vector3.UP * 0.3
	for i in 40:
		var y := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 40.0)
		Efekt.sac("kor", yer + y, 6, y + Vector3.UP * 0.35, 10.0, 0.25, 1.6)
	Efekt.sac("duman", yer, 14, Vector3.UP, 5.0, 0.95, 1.4, 1.0)
	Efekt.sars(0.6)
	var isik: IsikPatlamasi = Mekan.ekle(IsikPatlamasi.new(), yer + Vector3.UP * 1.5)
	isik.basla(Color(1.0, 0.5, 0.15), 7.0, 16.0, 6.0)
	for d in Dovus.alandakiler(yer, 7.0):
		var h := Hasar.yeni(30.0 * Oyun.hasar_carpani(""), "guc", d.global_position - yer, 7.0, d.global_position)
		h.agir = true
		h.etki = "yakar"
		d.hasar_al(h)
	for n: Node in get_tree().get_nodes_in_group("yanar"):
		if (n as Node3D).global_position.distance_to(yer) < 8.0:
			n.call("yakildi")


## 15 metredeki bütün eşyaları çeker.
func _miknatis(k: Kahraman) -> void:
	await _bekle(0.25)
	Efekt.sac("yildiz", k.global_position + Vector3.UP, 26, Vector3.UP, 4.0, 1.0, 1.4, 0.8)
	for g: Ganimet in get_tree().get_nodes_in_group("ganimet"):
		if g.global_position.distance_to(k.global_position) < 15.0:
			g.cek(k)


## 4 saniye hasar almaz.
func _demir_deri(k: Kahraman) -> void:
	k.demir = 4.0
	k.ort(_ortu("res://golgelendirici/demir_deri.gdshader"))
	Efekt.sac("kivilcim", k.global_position + Vector3.UP * 0.8, 40, Vector3.UP, 6.0, 0.95, 1.0, 0.4)


## Önüne bal döker; içindeki arılar yere yapışır.
func _bal_tuzagi(k: Kahraman) -> void:
	await _bekle(0.32)
	var yer := k.global_position + k.yon * 2.6
	(Mekan.ekle(BalBirikintisi.new(), Mekan.simdiki.zemine(yer, 0.03) if Mekan.simdiki.arazi else yer) as BalBirikintisi).kur(4.6, 6.0, true)
	Efekt.sac("bal", yer + Vector3.UP * 0.4, 60, Vector3.UP, 7.0, 0.8, 1.8, 0.8)


## 5 saniye görünmez olur.
func _kum_perdesi(k: Kahraman) -> void:
	k.gorunmez = 5.0
	var ortu := _ortu("res://golgelendirici/kum_perdesi.gdshader")
	if Cizici.sade:      # masaüstünde nesnenin saydamlığı örtüyü de seyreltir
		ortu.set_shader_parameter("pay", 0.6)
	k.ort(ortu)
	Efekt.sac("kum", k.global_position + Vector3.UP * 0.6, 40, Vector3.UP, 4.0, 0.95, 2.0, 0.6)
	Dovus.herkes_unutsun()


func _ortu(golge: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(golge)
	return m


func _bekle(sn: float) -> void:
	await get_tree().create_timer(sn, false, true).timeout
