class_name YarikKiyisi
extends Node3D
## Kum Meydanı'nın Yarık'a bakan kıyısı: ağa takılmış yusufçuk, kumdan çıkan pusula ve kalkış yeri.

const AG := Vector2(62.6, -3.4)
const KALKIS := Vector2(65.2, 4.4)

var _m: Mekan
var _ag: Node3D
var _tutsak: Node3D
var _kanatlar := []
var _istem: Etkilesim
var _zaman := 0.0


## Yarık'ın karşı duvarı ve üstünde parlayan Karakol: yarik.glb'nin sağ yakasındaki parçalar.
static func uzak_duvar(m: Mekan) -> void:
	var kap := Node3D.new()
	kap.name = "UzakDuvar"
	kap.position = Vector3(78, -11, 158)
	m.add_child(kap)
	var yarik := Mekan.model_ac("yarik")
	for g: MeshInstance3D in yarik.find_children("*", "MeshInstance3D", true, false):
		var c := g.transform * g.get_aabb().get_center()
		if c.x > 24.0 and c.z < -20.0 and c.z > -310.0:
			var t := g.transform
			g.get_parent().remove_child(g)
			g.owner = null
			kap.add_child(g)
			g.transform = t
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	yarik.queue_free()
	var k := Mekan.model_ac("karakol_dis")
	k.position = Vector3(172, 2.6, -46)
	k.rotation_degrees.y = 74.0
	m.add_child(k)


func _ready() -> void:
	_m = Mekan.simdiki
	_m.koy("kasik", Vector2(69.5, 5.2), Vector3(-3, 90, 0), 0.62, 0.05, "ag", self)      # boşluğa uzanan kaşık
	_m.koy("tabela", Vector2(60.6, -8.0), Vector3(0, -14, 0), 0.95, -0.1, "sus", self)
	_m.yazi("Karakol", _m.zemine(Vector2(60.6, -8.0), 1.77), -14.0)
	_m.koy("kaya_3", Vector2(56.0, -12.5), Vector3(0, 60, 0), 1.3, -0.5, "ag", self)
	_m.fotograf("Yarik", _m.zemine(Vector2(52.0, 5.0)), 20.0, 0.5)
	if "yusufcuk" in Oyun.petler:
		_agi_koy(true)
		_binis()
		if Gecis.giris == "Yusufcuk":
			_inis()
	else:
		Oyun.gorev_degisti.connect(_tutsagi_kur)
		_tutsagi_kur()


## Kampta Çiçek Adam'la konuşulunca yusufçuk ağa takılmış olur. Mekân yeniden yüklenmese de kurulmalı.
func _tutsagi_kur() -> void:
	if not Oyun.gecti("kamp2") or is_instance_valid(_ag):
		return
	Oyun.gorev_degisti.disconnect(_tutsagi_kur)
	_agi_koy(false)
	var b := _m.bulusma("yusufcuk_ari", _m.zemine(Vector2(57.5, -2.5)), 13.0, [[["akinci", 1.5, 3.4, 2.2], ["akinci", 1.5, -3.6, 2.6], ["normal", 3.0, 0.0, 1.6]]])
	b.basladi.connect(func() -> void:
		Ekran.baslik("Yarık", "Kum Meydanı'nın bittiği yer", 2.4))
	b.bitti.connect(_istemi_ac)
	if Oyun.oldu("yusufcuk_ari"):
		_istemi_ac()


## İki dala gerilmiş eski file. kesik ise yarıları dallarda sallanır.
func _agi_koy(kesik: bool) -> void:
	_ag = Mekan.model_ac("ag")
	_ag.position = _m.zemine(AG)
	_ag.rotation_degrees.y = -62.0
	add_child(_ag)
	for yan: String in ["direk_sol", "direk_sag"]:
		Mekan.sus_engeli(_ag.find_child(yan, true, false) as Node3D, "ag")
	if kesik:
		(_ag.find_child("ag_sol", true, false) as Node3D).rotation_degrees = Vector3(6, 118, -8)
		(_ag.find_child("ag_sag", true, false) as Node3D).rotation_degrees = Vector3(4, -126, 9)
		return
	_tutsak = Mekan.model_ac("pet_yusufcuk")
	_tutsak.scale = Vector3.ONE * 0.78
	_tutsak.position = Vector3(0.1, 2.15, 0.55)
	_tutsak.rotation_degrees = Vector3(-58, 14, 12)
	_ag.add_child(_tutsak)
	_kanatlar = _tutsak.find_children("kanat_*", "Node3D", true, false)


## Tutsak yusufçuk: arada bir çırpınır, ağ sallanır.
func _process(dt: float) -> void:
	if not is_instance_valid(_tutsak):
		set_process(false)
		return
	_zaman += dt
	var cirpinma := smoothstep(0.35, 1.0, sin(_zaman * 1.5)) * smoothstep(-0.6, 0.4, sin(_zaman * 0.6))
	for k: Node3D in _kanatlar:
		k.rotation.z = (0.35 + (0.10 + 0.55 * cirpinma) * sin(_zaman * 52.0 + (0.0 if String(k.name).contains("_on_") else 2.0))) * (1.0 if String(k.name).ends_with("sol") else -1.0)
	_tutsak.rotation.z = 0.2 + 0.10 * cirpinma * sin(_zaman * 31.0)
	_ag.rotation.x = 0.02 * cirpinma * sin(_zaman * 27.0)


func _istemi_ac() -> void:
	_istem = _m.etkilesim(_ag.position + Vector3(-0.7, 0.9, 0.4), "Ağı kes", _kurtar, 3.0)


# --- kurtarma --------------------------------------------------------------

func _kurtar() -> void:
	if not is_instance_valid(_istem):
		return
	_istem.queue_free()
	var k := _m.kahraman
	var on := _ag.global_basis.z          # ağın yusufçuğun baktığı yanı
	var orta := _ag.global_position + Vector3.UP * 2.0
	Sinema.basla()
	if is_instance_valid(Pet.yaninda):
		Pet.yaninda.visible = false          # böcek kadraja girmesin
	Sinema.kamera(orta + on * 4.6 - _ag.global_basis.x * 3.0 + Vector3.UP * 0.1, orta - Vector3.UP * 0.35, 46.0, 0.9)
	await k.yuru(_ag.global_position + on * 1.75)
	k.don(_ag.global_position)
	await Sinema.konus("kahraman", "Kıpırdama. Seni oradan çıkaracağım.", 1.7)
	k.silahi_tak()
	k.beden.oynat("vurus_3")
	await Sinema.bekle(0.32)
	Ses.cal("vurus_agir", orta)
	Ses.cal("kalkan_acil", orta, -4.0)
	Efekt.sac("tuy", orta, 30, on, 4.0, 1.0, 0.8, 1.2)
	Efekt.sac("kivilcim", orta, 14, on + Vector3.UP, 5.0, 0.8)
	Efekt.sars(0.35)
	for yan: Array in [["ag_sol", Vector3(6, 118, -8)], ["ag_sag", Vector3(4, -126, 9)]]:
		create_tween().tween_property(_ag.find_child(yan[0], true, false), "rotation_degrees", yan[1], 0.9).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	set_process(false)
	var y := _tutsak
	_tutsak = null
	var yeri := y.global_transform
	_ag.remove_child(y)
	_m.add_child(y)
	y.global_transform = yeri
	var yer := _m.zemine(_ag.global_position + on * 0.75, 0.46)
	var t := create_tween().set_parallel()
	t.tween_property(y, "position", yer, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(y, "rotation", Vector3(0.15, atan2(on.x, on.z), 0.0), 0.42)
	await Sinema.bekle(0.45)
	Efekt.sac("kum", yer, 26, Vector3.UP, 3.6, 0.95, 1.2, 0.8)
	Ses.cal("inis", yer)
	k.beden.duygu = "aci"
	await Sinema.bekle(0.6)
	await _silkin(y)
	k.beden.duygu = "mutlu"
	await _tur_at(y, k)
	Oyun.pet_ver("yusufcuk")
	Oyun.pet = "yusufcuk"
	var p: Dictionary = Veri.al("petler").yusufcuk
	Ekran.baslik(p.lakap, p.aciklama, 2.8, true)
	Ses.cal("odul")
	var yuz := y.global_basis.z.normalized()
	var yan := y.global_basis.x.normalized()
	k.konum(_m.zemine(y.global_position - yan * 1.75 + yuz * 0.5), y.global_position)
	Sinema.kamera(y.global_position + yuz * 1.5 + yan * 2.3 + Vector3.UP * 0.25, y.global_position + yuz * 0.1 + Vector3.UP * 0.12, 44.0)
	Sinema.kamera(y.global_position + yuz * 1.9 + yan * 1.7 + Vector3.UP * 0.45, y.global_position + yuz * 0.1 + Vector3.UP * 0.12, 40.0, 2.6)
	await Sinema.bekle(2.7)
	await _pusulayi_bul(y, k)
	y.queue_free()
	Oyun.gorev_bitir("yusufcuk")
	Pet.cagir(k)
	await Sinema.bitir()
	_binis()
	Ekran.ogret([["pusula", "Pusulayı aç, \"karakol\" yaz"]], 16.0)


func _cirp(y: Node3D, guc := 1.0) -> void:
	var z := Time.get_ticks_msec() * 0.001
	for k: Node3D in _kanatlar:
		k.rotation.z = (0.05 + 0.42 * guc * sin(z * 78.0 + (0.0 if String(k.name).contains("_on_") else 2.0))) * (1.0 if String(k.name).ends_with("sol") else -1.0)


## Kumu üstünden atar.
func _silkin(y: Node3D) -> void:
	Ses.cal("pet", y.global_position)
	var t := 0.0
	while t < 0.7 and not Sinema.atla:
		t += get_process_delta_time()
		y.rotation.z = sin(t * 46.0) * 0.16 * (1.0 - t / 0.7)
		_cirp(y, 0.6)
		if randf() < 0.5:
			Efekt.sac("kum", y.global_position, 1, Vector3.UP, 2.6, 1.0, 0.7, 0.5)
		await get_tree().process_frame


## Sevinçle havalanır, kahramanın çevresinde döner, önüne iner.
func _tur_at(y: Node3D, k: Kahraman) -> void:
	Ses.cal("kanat_buyuk", y.global_position, -4.0)
	var bas := y.global_position
	var orta := k.global_position + Vector3.UP * 1.5
	var a0 := atan2(bas.z - orta.z, bas.x - orta.x)
	Sinema.kamera(orta + (orta - bas).normalized() * 5.2 + Vector3(0, 0.9, 0), k.global_position + Vector3.UP * 1.3, 52.0, 1.0)
	k.beden.bak = y
	var t := 0.0
	while t < 2.6 and not Sinema.atla:
		var dt := get_process_delta_time()
		t += dt
		var u := smoothstep(0.0, 1.0, t / 2.6)
		var a := a0 + TAU * u
		var r := lerpf(Vector2(bas.x - orta.x, bas.z - orta.z).length(), 2.5, sin(PI * u))
		var yeni := Vector3(orta.x + cos(a) * r, bas.y + sin(PI * u) * 1.9, orta.z + sin(a) * r)
		var v := yeni - y.global_position
		if v.length() > 0.001:
			y.rotation = Vector3(-clampf(v.y * 3.0, -0.5, 0.5), lerp_angle(y.rotation.y, atan2(v.x, v.z), 1.0 - exp(-12.0 * dt)), 0.5 * sin(PI * u))
		y.global_position = yeni
		_cirp(y)
		if randf() < 0.35:
			Efekt.sac("zerre", yeni, 1, Vector3.DOWN, 1.0, 0.8)
		await get_tree().process_frame
	y.global_position = bas
	y.rotation = Vector3(0, atan2(k.global_position.x - bas.x, k.global_position.z - bas.z), 0)
	k.beden.bak = null


## Rüzgâr kumu eşeler; altından eski bir denizci pusulası çıkar.
func _pusulayi_bul(y: Node3D, k: Kahraman) -> void:
	var yan := y.global_basis.x.normalized()
	var yer := _m.zemine(y.global_position + y.global_basis.z.normalized() * 0.7 + yan * 0.5)
	Sinema.kamera(yer + yan * 2.3 + Vector3.UP * 0.9 - y.global_basis.z.normalized() * 0.6, yer + Vector3.UP * 0.15, 44.0, 0.6)
	var pusula := _m.koy("pusula", yer, Vector3(24, 40, 10), 0.5, -0.35, "yok")
	var t := 0.0
	while t < 1.5 and not Sinema.atla:
		t += get_process_delta_time()
		y.rotation.x = 0.32 + 0.10 * sin(t * 24.0)
		_cirp(y, 0.5)
		pusula.position.y = yer.y + lerpf(-0.35, 0.02, smoothstep(0.5, 1.4, t))
		if randf() < 0.7:
			Efekt.sac("kum", yer, 2, Vector3.UP - y.global_basis.z.normalized() * 0.7, 3.4, 0.6, 0.9, 0.3)
		if int(t * 60.0) % 14 == 0:
			Ses.cal("karistir", yer, -4.0)
		await get_tree().process_frame
	y.rotation.x = 0.0
	await Sinema.bekle(0.4)
	await k.yuru(yer + (k.global_position - yer).normalized() * 0.8)
	k.don(yer)
	k.beden.oynat("topla")
	await Sinema.bekle(0.3)
	pusula.queue_free()
	Oyun.isaretle("pusula")
	await Odul.goster("pusula", "Pusula", "Aradığın yerin adını yaz, polen yolu göstersin.", Tema.BAL, 2.6)
	await Sinema.konus("kahraman", "Para Arısı bu yöne kaçmıştı. Karakol'a!", 2.0)


# --- kalkış ve iniş --------------------------------------------------------

func _binis() -> void:
	if is_instance_valid(_istem) and not _istem.is_queued_for_deletion():
		return
	_m.isaretle("yusufcuk", _m.zemine(KALKIS + Vector2(-1.6, 0.6)))
	_istem = _m.etkilesim(_m.zemine(KALKIS, 0.8), "Rüzgâr'a bin, Karakol'a uç", _kalk, 2.6)
	_istem.set_meta("kapi", "karakol")


func _kalk() -> void:
	if not Oyun.gecti("pusula"):
		Ekran.bildir("Önce pusulaya nereye gideceğini yaz", Tema.KIRMIZI)
		return
	await Yusufcuk.kalk(_m, _m.zemine(KALKIS, 0.62), Vector3(36.0, -7.0, -6.0), Vector3(-4.6, 1.5, 2.2))
	Gecis.git("yarik", "Baslangic", 0.01)


## Karşı yakadan dönüş.
func _inis() -> void:
	await Yusufcuk.kon(_m, _m.zemine(KALKIS, 0.62), Vector3(52, 16, -10), Vector3(-5.6, 1.5, 3.2), _m.zemine(KALKIS + Vector2(-3.4, 1.4)))
	await Sinema.bitir()
	Pet.cagir(_m.kahraman)
