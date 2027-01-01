class_name Sayfa
## Oyunun içinde çalıştığı web sayfasıyla konuşur (arac/web/sayfa.html). Masaüstünde hiçbiri bir şey yapmaz.

static var var_mi := OS.has_feature("web")

static var _geri := []                 # sayfaya verilen işlevler; burada tutulmazsa silinirler


## Görüntü tamamlanana kadar kaç çizim programı var. Tarayıcıda programlar arka planda derlenir (arac/web/programlar.js),
## derlenene kadar cisimleri görünmez.
static func kalan() -> int:
	return int(JavaScriptBridge.eval("window.programlar ? programlar.kalan() : 0", true)) if var_mi else 0


## Yansıma sondaları çekilirken eksik kalan çizim oldu mu?
static func sondalar_eksik() -> bool:
	return var_mi and int(JavaScriptBridge.eval("window.programlar ? programlar.durum()[3] : 0", true)) > 0


## Ana menü hazır: sayfa perdesini açar.
static func acildi() -> void:
	if var_mi:
		JavaScriptBridge.eval("window.ari && ari.acildi(%s)" % str(Ayarlar.tam_ekran).to_lower(), true)


static func tam_ekran(acik: bool) -> void:
	if var_mi:
		JavaScriptBridge.eval("window.ari && ari.tamEkran(%s)" % str(acik).to_lower(), true)


## Mekân değişirken perdenin üstünde dönen küçük petek. Yükleme oyunu kısa süre durdurur, sayfadaki petek dönmeyi sürdürür.
static func yukleniyor(acik: bool) -> void:
	if var_mi:
		JavaScriptBridge.eval("window.ari && ari.yukleniyor(%s)" % str(acik).to_lower(), true)


## Fareyi oyuna kilitler ya da serbest bırakır. Tarayıcı kilidi ancak bir tık ya da tuşla verir; sayfa o anı kollar.
static func fare(oyunda: bool) -> void:
	if var_mi:
		JavaScriptBridge.eval("window.ari && ari.fare(%s)" % str(oyunda).to_lower(), true)


## Tarayıcı fareyi oyundan geri alınca (Esc, başka pencereye geçiş) çağrılır.
static func fare_gidince(is_: Callable) -> void:
	if not var_mi:
		return
	var ari := JavaScriptBridge.get_interface("ari")
	if ari:
		_geri.append(JavaScriptBridge.create_callback(func(_a: Array) -> void: is_.call()))
		ari.fareGidince = _geri.back()
