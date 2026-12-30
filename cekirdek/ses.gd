extends Node
## Sesler ve müzik. Ses dosyaları ses/ klasöründedir; adının sonunda _1, _2 olanlardan rastgele biri çalınır.

const YOL := "res://ses/%s"
const AYNI_ANDA := 20
const EK := 8192                # döngülerin sonunda, başlarından alınmış bu kadar örnek vardır (arac/ses/temel.py)

var _dosyalar := {}             # ad -> ses dosyaları
var _calanlar: Array[AudioStreamPlayer] = []
var _uzaktakiler: Array[AudioStreamPlayer3D] = []
var _muzik: AudioStreamPlayer
var _eski_muzik: AudioStreamPlayer
var _mekan_muzigi := ""
var _savas_muzigi := ""
var _calan := ""
var _sakin := 0.0
var _sabit := ""                # ara sahne ve boss müziği dövüşle değişmez
var _ortam: AudioStreamPlayer
var _ortam_adi := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for dosya in ResourceLoader.list_directory("res://ses"):
		if dosya.get_extension() in ["wav", "ogg"]:
			var ad := dosya.get_basename()
			var grup := ad.rstrip("0123456789").trim_suffix("_") if ad.right(1).is_valid_int() else ad
			if not _dosyalar.has(grup):
				_dosyalar[grup] = []
			_dosyalar[grup].append(YOL % dosya)
	for i in AYNI_ANDA:
		var s := AudioStreamPlayer.new()
		s.bus = "Ses"
		add_child(s)
		_calanlar.append(s)
		var u := AudioStreamPlayer3D.new()
		u.bus = "Ses"
		u.unit_size = 7.0
		u.max_distance = 70.0
		u.attenuation_filter_cutoff_hz = 9000.0
		add_child(u)
		_uzaktakiler.append(u)
	_muzik = AudioStreamPlayer.new()
	_eski_muzik = AudioStreamPlayer.new()
	for m: AudioStreamPlayer in [_muzik, _eski_muzik]:
		m.bus = "Muzik"
		add_child(m)
	_ortam = AudioStreamPlayer.new()
	_ortam.bus = "Ses"
	add_child(_ortam)


func _process(dt: float) -> void:
	_sakin = 0.0 if Dovus.savas_var() else _sakin + dt
	var istenen := _sabit
	if istenen == "":
		istenen = _savas_muzigi if _savas_muzigi != "" and _sakin < 3.5 and Dovus.savas_var() or (_calan == _savas_muzigi and _sakin < 3.5 and _savas_muzigi != "") else _mekan_muzigi
	if istenen != _calan:
		_gec(istenen)


## Bir ses çalar. yer verilirse ses oradan gelir. perde sesin inceliği, siddet desibeldir.
func cal(ad: String, yer := Vector3.INF, siddet := 0.0, perde := 1.0, oynama := 0.06) -> void:
	var akis := dosya(ad)
	if akis == null:
		return
	var secilen: Node = null
	for s: Node in (_calanlar if yer == Vector3.INF else _uzaktakiler):
		if not s.playing:
			secilen = s
			break
	if secilen == null:
		return
	if yer != Vector3.INF:
		(secilen as AudioStreamPlayer3D).global_position = yer
	secilen.stream = akis
	secilen.volume_db = siddet
	secilen.pitch_scale = maxf(0.05, perde * randf_range(1.0 - oynama, 1.0 + oynama))
	secilen.play()


## Düğüme bağlı, sürekli çalan ses: arı vızıltısı, meşale çıtırtısı.
func dongu(dugum: Node3D, ad: String, siddet := 0.0, uzaklik := 5.0) -> AudioStreamPlayer3D:
	var s := AudioStreamPlayer3D.new()
	s.stream = _dongule(dosya(ad))
	s.bus = "Ses"
	s.volume_db = siddet
	s.unit_size = uzaklik
	s.max_distance = uzaklik * 9.0
	dugum.add_child(s)
	if s.stream:
		s.play(randf() * s.stream.get_length())
	return s


func dosya(ad: String) -> AudioStream:
	if not _dosyalar.has(ad):
		return null
	return load(_dosyalar[ad].pick_random())


## Sona gelince başa kusursuz bağlanır: Godot, vuruş sayısı verilen parçada dosyanın sonunu değil vuruşun bitişini bekler.
func _dongule(akis: AudioStream) -> AudioStream:
	var ogg := akis as AudioStreamOggVorbis
	if ogg and not ogg.loop:
		var saniye := ogg.get_length() - EK / 44100.0
		ogg.loop = true
		ogg.bpm = 60.0 / saniye
		ogg.beat_count = 1
	return akis


## Mekânın her yerinde duyulan ses: rüzgâr, damlayan su, kovan uğultusu. Boş verilirse susar.
func ortam(ad: String, siddet := -12.0) -> void:
	if ad == _ortam_adi:
		return
	_ortam_adi = ad
	var t := create_tween().set_ignore_time_scale()
	if _ortam.playing:
		t.tween_property(_ortam, "volume_db", -50.0, 0.8)
	t.tween_callback(func() -> void:
		_ortam.stream = _dongule(dosya(ad)) if ad != "" else null
		_ortam.volume_db = -40.0
		if _ortam.stream:
			_ortam.play())
	if ad != "":
		t.tween_property(_ortam, "volume_db", siddet, 1.5)


## Bulunulan yerin sakin ve dövüş müziği.
func mekan_muzigi(sakin: String, savas := "") -> void:
	_mekan_muzigi = sakin
	_savas_muzigi = savas
	_sakin = 99.0


## Ara sahne ya da boss süresince çalacak müzik; boş verilirse mekânın müziğine dönülür.
func ozel_muzik(ad: String) -> void:
	_sabit = ad


func _gec(ad: String) -> void:
	_calan = ad
	var degisen := _eski_muzik
	_eski_muzik = _muzik
	_muzik = degisen
	_muzik.stream = _dongule(dosya("muzik_" + ad)) if ad != "" else null
	if _muzik.stream:
		_muzik.volume_db = -30.0
		_muzik.play()
	var t := create_tween().set_parallel().set_ignore_time_scale()
	t.tween_property(_muzik, "volume_db", 0.0, 1.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.tween_property(_eski_muzik, "volume_db", -60.0, 1.6)
	t.chain().tween_callback(_eski_muzik.stop)


## Karakterlerin uydurma dili: her hece için kısa bir mırıltı.
func mirilda(kim: String, metin: String) -> void:
	var perde: float = {"kahraman": 1.25, "prenses": 1.45, "demirci": 0.62, "cicek_adam": 1.0, "kameraman": 1.65, "kralice": 0.75}.get(kim, 1.1)
	var hece := clampi(int(metin.length() / 3.2), 2, 26)
	for i in hece:
		if not Sinema.konusuyor:
			return
		cal("hece", Vector3.INF, -9.0, perde * (1.0 + 0.10 * sin(i * 1.9)), 0.09)
		await get_tree().create_timer(randf_range(0.085, 0.14)).timeout
