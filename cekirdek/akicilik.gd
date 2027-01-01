class_name Akicilik
extends Node
## Tarayıcıdaki oyunun hangi ekran kartında çalışacağı önceden bilinmez. Kare hızı 50'nin altında kaldıkça 3B görüntünün
## çözünürlüğü basamak basamak düşürülür. Düşürmek hız kazandırmadıysa yavaşlık başka yerdendir, çözünürlük geri verilir.

const PAYLAR := [1.0, 0.72, 0.5, 0.36]       ## çizilen piksel sayısının çarpanı
const YAVAS := 1.0 / 50.0
const SURE := 2.5                            ## bir ölçümün süresi

var basamak := 0

var _mekan := 0                              # içinde bulunulan mekânın kimliği
var _bekle := 3.0                            # mekân yeni açıldıysa ya da çözünürlük yeni değiştiyse ölçmeden önce
var _gecen := 0.0
var _kare := 0
var _onceki := 0.0                           # düşürmeden önceki kare süresi; 0 ise denenen bir şey yok
var _birakti := false


func pay() -> float:
	return PAYLAR[basamak]


## Oyuncu kaliteyi kendisi seçince en baştan denenir.
func sifirla() -> void:
	basamak = 0
	_birakti = false
	_olcumu_sil(2.0)


func _process(dt: float) -> void:
	var mekan := Mekan.simdiki.get_instance_id() if is_instance_valid(Mekan.simdiki) else 0
	if mekan != _mekan:                      # yeni mekân daha hafif olabilir
		_mekan = mekan
		_birakti = false
		_onceki = 0.0
		_ver(maxi(basamak - 1, 0), 3.0)
	if Gecis.gecerken or get_tree().paused:
		_olcumu_sil(1.0)
		return
	if _bekle > 0.0:
		_bekle -= dt
		return
	if dt > 0.12:                            # tek bir takılma, sürekli yavaşlık değildir
		return
	_gecen += dt
	_kare += 1
	if _gecen >= SURE:
		var ort := _gecen / _kare
		_olcumu_sil(0.0)
		_degerlendir(ort)


func _degerlendir(ort: float) -> void:
	if _onceki > 0.0 and ort > _onceki * 0.93:
		_onceki = 0.0
		_birakti = true
		_ver(basamak - 1, 1.0)
	elif ort > YAVAS and not _birakti and basamak < PAYLAR.size() - 1:
		_onceki = ort
		_ver(basamak + 1, 1.0)
	else:
		_onceki = 0.0


func _ver(yeni: int, bekle: float) -> void:
	_olcumu_sil(bekle)
	if yeni != basamak:
		basamak = yeni
		Ayarlar.uygula()


func _olcumu_sil(bekle: float) -> void:
	_bekle = maxf(_bekle, bekle)
	_gecen = 0.0
	_kare = 0
