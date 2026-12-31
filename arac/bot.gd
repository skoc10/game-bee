class_name Bot
extends Node
## Oyunu kendi kendine oynar: görev işaretine gider, dövüşür, eşyaları toplar, ara sahneleri geçer.
## Oyunun baştan sona bitirilebildiğini denetler.
##
##   godot --headless --fixed-fps 60 --path . res://arac/bot.tscn -- bas=tepe bit=pusu sinir=300
##
## bas, bit    veri/gorevler.json'daki görev adları;  sinir  bu kadar oyun saniyesi içinde bitmezse başarısız olur
## iz=3        her 3 saniyede bir kahramanın yerini yazar;  yara=1  alınan her yarayı ve boss'un o anki işini yazar
## gorev_siniri  tek bir görevde en çok bu kadar oyun saniyesi;  seviye  başlangıç seviyesi;  sessiz=1  yalnızca sonucu yazar

const TUSLAR := ["ileri", "geri", "sola", "saga", "zipla", "siyril", "vurus", "nisan", "etkiles", "tekme", "bopcu", "ozel_guc", "mesale", "nektar", "pusula"]

var arg := {}
var sure := 0.0                      ## geçen oyun süresi
var olum := 0                        ## kaç kez yenildi
var gunluk := []                     ## [görev, bittiği an]

var _basili := {}
var _tik := 0
var _son_yer := Vector3.ZERO
var _takilma := 0.0
var _son_nokta := Vector3.INF         # yaklaşma ölçümü: hedef, en yakın gelinen uzaklık, son yaklaşma anı
var _en_yakin := INF
var _yaklasma_ani := 0.0
var _dolanma_sonu := 0.0
var _dolanma_yonu := 0.0
var _yan := 1.0
var _bekle := 0.0
var _gorev_ani := 0.0
var _son_gorev := ""
var _rastgele := RandomNumberGenerator.new()
var _deneme := 0
var _aranan := {}                    ## eşya -> ona gitmek için geçen süre
var _kullanilan := {}                ## etkileşim -> kullanıldığı an; hemen yeniden kullanmasın
var _son_can := 0


func _ready() -> void:
	process_physics_priority = -100
	process_mode = Node.PROCESS_MODE_ALWAYS
	if get_tree().current_scene == self:
		_tek_basina()


## Komut satırından açılınca: ilerlemeyi hazırlar ve görevin mekânını açar.
func _tek_basina() -> void:
	for a in OS.get_cmdline_user_args():
		arg[a.get_slice("=", 0)] = a.get_slice("=", 1)
	Kayit.klasor = "user://bot_%d/" % OS.get_process_id()
	DirAccess.make_dir_recursive_absolute(Kayit.klasor)
	KameraKolu.fareyi_yakala = false
	seed(int(arg.get("tohum", "1")))
	Oyun.yeni_oyun()
	hazirla(Oyun, String(arg.get("bas", "tepe")))
	if arg.has("seviye"):
		Oyun.seviye = int(arg.seviye)
	Oyun.can = Oyun.en_cok_can()
	get_tree().root.add_child.call_deferred.bind(self)
	var kok := get_tree().root
	(func() -> void:
		get_tree().current_scene = null
		var mekan: String = arg.get("mekan", Oyun.hedef().mekan)
		Gecis.giris = arg.get("giris", "Baslangic")
		Oyun.mekan = mekan
		Oyun.giris = Gecis.giris
		var sahne: PackedScene = load(Veri.al("mekanlar")[mekan].sahne)
		var d := sahne.instantiate()
		kok.add_child(d)
		get_tree().current_scene = d).call_deferred()


## Verilen göreve gelmiş bir oyuncunun taşıyacağı ilerleme: seviye, silah, pet ve eşya.
static func hazirla(oyun: Node, gorev: String) -> void:
	var no: int = oyun.gorev_no(gorev)
	var sira: Array = Veri.al("gorevler").sira
	var bolum: int = sira[no].bolum
	for i in no:
		oyun.isaretle("gorev:" + sira[i].kimlik)
		oyun.isaretle(sira[i].kimlik)
	oyun.gorev = no
	oyun.seviye = [1, 5, 8, 11, 14, 18][bolum - 1] if no > 0 else 1
	oyun.damga = bolum - 1
	oyun.kilic_artisi = bolum - 1
	oyun.para = 60 * bolum
	for ad: String in ["bopcu", "ok", "nektar"]:
		oyun.canta[ad] = {"bopcu": 3, "ok": 20, "nektar": 2}[ad] if no > 4 else 0
	for m: String in ["igne", "balmumu"]:
		oyun.canta[m] = 6 * (bolum - 1)
	if no > oyun.gorev_no("kamp1"):
		oyun.silahlar.append("ayak_bicagi")
		oyun.petler.append("geyik")
		oyun.pet = "geyik"
	if no > oyun.gorev_no("mesale"):
		oyun.isaretle("mesale")
	if no > oyun.gorev_no("komur"):
		oyun.gucler.append("kor_dalgasi")
		oyun.guc = "kor_dalgasi"
	if no > oyun.gorev_no("kamp2"):
		oyun.silahlar.append_array(["mizrak", "kor", "yay"])
		oyun.silah = "kor"
		oyun.petler.append("ates")
	if no > oyun.gorev_no("yusufcuk"):
		oyun.petler.append("yusufcuk")
		oyun.isaretle("pusula")
	if no > oyun.gorev_no("demir"):
		oyun.gucler.append("demir_deri")
		oyun.guc = "demir_deri"


func _physics_process(dt: float) -> void:
	sure += dt / maxf(Engine.time_scale, 0.001)
	_tik += 1
	_bekle = maxf(0.0, _bekle - dt)
	_birak_hepsini()
	if Oyun.hedef().kimlik != _son_gorev:
		if _son_gorev != "":
			gunluk.append([_son_gorev, snappedf(sure, 0.1), snappedf(sure - _gorev_ani, 0.1), Oyun.seviye])
			_yaz("%7.1f sn  %-10s bitti (%.0f sn)  Lv %d  can %d  para %d" % [sure, _son_gorev, sure - _gorev_ani, Oyun.seviye, Oyun.can, Oyun.para])
		_son_gorev = Oyun.hedef().kimlik
		_gorev_ani = sure
	if get_tree().current_scene == null or arg.is_empty():
		_oyna(dt)
		return
	if arg.has("iz") and _tik % int(60.0 * float(arg.iz)) == 0 and is_instance_valid(Dovus.kahraman):
		var k := Dovus.kahraman
		print("%6.1f  yer %s  durum %d  can %d  savaş %s  yakın %s  hedef %s" % [sure, k.global_position.snapped(Vector3.ONE * 0.1), k.durum, Oyun.can, Dovus.savas_var(),
			k._yakindaki.etkilesim_metni() if k._yakindaki else "-", _hedef(k).snapped(Vector3.ONE * 0.1)])
	if arg.has("yara"):
		if Oyun.can < _son_can:
			var b: Variant = Ekran.gostergeler.boss
			print("%6.1f  yara %d -> %d  boss %s" % [sure, Oyun.can - _son_can, Oyun.can, "%s/%d can %.0f evre %d uzak %.1f" % [b.saldiri, b.durum, b.can, b.evre, b.global_position.distance_to(Dovus.kahraman.global_position)] if is_instance_valid(b) else "-"])
		_son_can = Oyun.can
	if Oyun.gecti(String(arg.get("bit", "kralice"))) and not Sinema.acik and not Gecis.gecerken:
		_bitir(true)
	elif sure > float(arg.get("sinir", "300")) or sure - _gorev_ani > float(arg.get("gorev_siniri", "150")):
		_bitir(false)
	else:
		_oyna(dt)


func _bitir(oldu_: bool) -> void:
	set_physics_process(false)
	var k := Dovus.kahraman
	print("BOT %s  süre %.0f sn  yenilgi %d  Lv %d  para %d  görev %s  mekân %s  yer %s  çanta %s" % ["TAMAM" if oldu_ else "TAKILDI", sure, olum, Oyun.seviye, Oyun.para, Oyun.hedef().kimlik,
		Mekan.simdiki.kimlik if Mekan.simdiki else "-", k.global_position.snapped(Vector3.ONE * 0.1) if is_instance_valid(k) else Vector3.INF, Oyun.canta])
	for ad in DirAccess.get_files_at(Kayit.klasor):
		DirAccess.remove_absolute(Kayit.klasor + ad)
	DirAccess.remove_absolute(Kayit.klasor)
	get_tree().quit(0 if oldu_ else 1)


func _yaz(metin: String) -> void:
	if not arg.has("sessiz") and not arg.is_empty():
		print(metin)


# --- oynama ----------------------------------------------------------------

func _oyna(dt: float) -> void:
	var k := Dovus.kahraman
	if Ekran.pencere != null:
		if Ekran.pencere.has_method("bot"):
			Ekran.pencere.call("bot")
		else:
			Ekran.kapat_pencere()
		return
	if Sinema.acik:
		if arg.has("izle"):
			return
		_bas("etkiles")
		return
	if Gecis.gecerken or not is_instance_valid(k) or k.durum == Kahraman.Durum.KILITLI:
		return
	if k.durum == Kahraman.Durum.OLU:
		if _bekle <= 0.0:
			olum += 1
			_bekle = 4.0
			_yaz("%7.1f sn  yenildi (%s, %s)" % [sure, Mekan.simdiki.kimlik, Oyun.hedef().kimlik])
		return
	if Mekan.simdiki.has_method("bot_yap") and Mekan.simdiki.call("bot_yap", self, k, dt):
		return
	if Oyun.can < Oyun.en_cok_can() * 0.4 and Oyun.adet("nektar") > 0:
		_bas_an("nektar", 20)
	if Dovus.savas_var():
		_dovus(k, dt)
		return
	if k._yakindaki and not _yanlis_kapi(k._yakindaki) and sure - float(_kullanilan.get(k._yakindaki.get_instance_id(), -99.0)) > 25.0:
		if _tik % 10 < 2:
			_bas("etkiles")
			_deneme += 1
			if not k._yakindaki is Ganimet and _deneme >= 6:      # üç basışta olmadıysa bir süre bırakır
				_deneme = 0
				_kullanilan[k._yakindaki.get_instance_id()] = sure
		return
	if Oyun.hedef().kimlik == "pusula" and Oyun.oldu("pusula") and k.durum == Kahraman.Durum.SERBEST and k.is_on_floor():
		_bas_an("pusula", 30)
		return
	var hedef := _hedef(k)
	if hedef != Vector3.INF:
		git(k, hedef, dt)


## Görev bu mekândayken ya da kapı görevin yerine açılmıyorken kapıdan geçilmez.
func _yanlis_kapi(e: Node) -> bool:
	if not e.has_meta("kapi"):
		return false
	var m := Mekan.simdiki
	var yer: Vector3 = m.isaretler.get(m.hedef_isareti(), Vector3.INF)
	return yer == Vector3.INF or yer.distance_to((e as Node3D).global_position) > 6.0


## Yerdeki eşya yakınsa ona, yoksa görev işaretine gider.
func _hedef(k: Kahraman) -> Vector3:
	for g: Ganimet in get_tree().get_nodes_in_group("ganimet"):
		var no := g.get_instance_id()
		if g.etkilesebilir() and g.global_position.distance_to(k.global_position) < 9.0 and float(_aranan.get(no, 0.0)) < 5.0:
			_aranan[no] = float(_aranan.get(no, 0.0)) + get_physics_process_delta_time()    # 5 saniyede varamazsa vazgeçer
			return g.global_position
	var m := Mekan.simdiki
	return m.siradaki_nokta(k.global_position)


## Verilen noktaya koşar; takılırsa zıplar, yana kaçar.
func git(k: Kahraman, nokta: Vector3, dt: float, dur := 0.4) -> void:
	var fark := (nokta - k.global_position) * Vector3(1, 0, 1)
	if fark.length() < dur:
		return
	# altı saniyede hiç yaklaşamadıysa (bir çıkıntıda kalmıştır) gelişigüzel bir yöne yürür
	if nokta.distance_to(_son_nokta) > 1.5 or fark.length() < _en_yakin - 0.5:
		_son_nokta = nokta
		_en_yakin = fark.length()
		_yaklasma_ani = sure
	if sure < _dolanma_sonu:
		k.kamera.yon = _dolanma_yonu
		_bas("ileri")
		return
	if sure - _yaklasma_ani > 6.0:
		_yaklasma_ani = sure
		_en_yakin = INF
		_dolanma_sonu = sure + _rastgele.randf_range(0.8, 1.8)
		_dolanma_yonu = atan2(-fark.x, -fark.z) + PI + _rastgele.randf_range(-1.6, 1.6)
	k.kamera.yon = atan2(-fark.x, -fark.z)
	_bas("ileri")
	_takilma = _takilma + dt if k.global_position.distance_to(_son_yer) < 1.2 * dt else maxf(0.0, _takilma - dt * 2.0)
	_son_yer = k.global_position
	if nokta.y > k.global_position.y + 0.9 and fark.length() < 3.0 or _takilma > 0.25:
		if _tik % 24 < 12:
			_bas("zipla")
	if _takilma > 0.9:
		_bas("saga" if _yan > 0.0 else "sola")
		if _takilma > 2.2:
			_takilma = 0.3
			_yan = -_yan
	# önü boşluksa atlar
	if k.is_on_floor() and fark.length() > 2.0:
		var on := k.global_position + fark.normalized() * 1.1
		if Mekan.zemin_yuksekligi(on) < k.global_position.y - 2.4:
			_bas("zipla")
	if not k.is_on_floor() and _tik % 40 > 3:
		_bas("zipla")


func _dovus(k: Kahraman, dt: float) -> void:
	var hedef: Dusman = null
	var en_iyi := INF
	for d in Dovus.dusmanlar:
		if not d.vurulabilir():
			continue
		var uzak := d.global_position.distance_to(k.global_position)
		var tehlike: bool = d.durum in [Dusman.Durum.HAZIRLANIR, Dusman.Durum.SALDIRIR]
		if tehlike and uzak < 6.0 and k.is_on_floor() and _bekle <= 0.0 and (d.durum == Dusman.Durum.SALDIRIR or d.ani > 0.62) and k.durum != Kahraman.Durum.SIYRILMA:
			# yana kaç
			_bekle = 0.55 + _rastgele.randf() * 0.5
			var fark := (d.global_position - k.global_position) * Vector3(1, 0, 1)
			k.kamera.yon = atan2(-fark.x, -fark.z)
			_bas("saga" if _yan > 0.0 else "sola")
			_bas("siyril")
			_yan = -_yan
			return
		var puan := uzak + (0.0 if d.uyanik else 30.0)
		if puan < en_iyi:
			en_iyi = puan
			hedef = d
	if hedef == null:
		return
	# boss'un döktüğü paraları geri emmeden toplar
	if k._yakindaki is Ganimet and _tik % 6 < 2:
		_bas("etkiles")
	if hedef.has_method("bot_nokta"):
		var ozel: Vector3 = hedef.call("bot_nokta", k)
		if ozel != Vector3.INF:
			git(k, ozel, dt, 0.8)
			if k._yakindaki:
				_bas_an("etkiles", 14)
			return
	var fark := (hedef.global_position - k.global_position) * Vector3(1, 0, 1)
	if hedef is Boss and Oyun.adet("bopcu") > 0 and _bekle <= 0.0 and fark.length() > 3.0 and fark.length() < 9.0 and _tik % 90 == 0:
		_bas("bopcu")
	if hedef is Sovalye and not (hedef as Sovalye).kalkansiz and hedef.durum == Dusman.Durum.DOLANIR:
		if fark.length() < 9.0 and fark.length() > 3.0 and Oyun.adet("bopcu") > 0 and _bekle <= 0.0:
			_bas_an("bopcu", 30)
			_bekle = 1.0
			return
		if "ayak_bicagi" in Oyun.silahlar and fark.length() < 2.8:
			_bas_an("tekme", 20)
		else:
			# arkasına dolan
			var arka := hedef.global_position - hedef.ileri() * 1.7
			if arka.distance_to(k.global_position) > 1.3:
				var yan := fark.normalized().cross(Vector3.UP) * _yan * 2.6
				git(k, (arka + yan) if fark.normalized().dot(-hedef.ileri()) > 0.2 else arka, dt, 0.5)
				return
	if Oyun.guc != "" and Oyun.guc_dolum >= 1.0 and fark.length() < 5.0:
		_bas_an("ozel_guc", 40)
	if fark.length() > hedef.yaricap + 1.7:
		git(k, hedef.global_position, dt, 0.3)
	else:
		k.kamera.yon = atan2(-fark.x, -fark.z)
		if k.is_on_floor():
			_bas_an("vurus", 9)
		else:
			_bas("zipla")


func _bas(tus: String) -> void:
	_basili[tus] = true
	if not Input.is_action_pressed(tus):
		Input.action_press(tus)


## Tuşa her n adımda bir dokunur.
func _bas_an(tus: String, n: int) -> void:
	if _tik % n < 2:
		_bas(tus)


func _birak_hepsini() -> void:
	for tus: String in TUSLAR:
		if Input.is_action_pressed(tus) and (not _basili.has(tus) or tus in ["vurus", "siyril", "tekme", "bopcu", "ozel_guc"]):
			Input.action_release(tus)
	_basili.clear()
