class_name Uyari
extends Node3D
## Yerdeki tehlike işareti: dolan bir halka. Dolunca patlayacak yeri önceden gösterir.

static var _halka: ImageTexture
static var _disk: ImageTexture

var _ic: Node3D                      # Decal; tarayıcıda Damga


static func koy(yer: Vector3, yaricap: float, sure: float, renk := Color(1.0, 0.30, 0.10)) -> Uyari:
	if _halka == null:
		_halka = _doku(func(u: float) -> float: return smoothstep(0.80, 0.88, u) * smoothstep(1.0, 0.95, u) + 0.22 * smoothstep(0.98, 0.90, u))
		_disk = _doku(func(u: float) -> float: return 0.55 * smoothstep(1.0, 0.92, u))
	var w := Uyari.new()
	w._isaret(_halka, renk, Vector3(yaricap * 2.0, 3.0, yaricap * 2.0))
	w._ic = w._isaret(_disk, renk, Vector3(0.1, 3.0, 0.1))
	Mekan.ekle(w, yer)
	var t := w.create_tween()
	t.tween_property(w._ic, "size", Vector3(yaricap * 2.0, 3.0, yaricap * 2.0), sure)
	t.tween_callback(w.queue_free)
	return w


func _isaret(doku: Texture2D, renk: Color, boy: Vector3) -> Node3D:
	if Cizici.sade:
		var g := Damga.yeni(doku, renk, 2.0, boy)
		add_child(g)
		return g
	var d := Decal.new()
	d.texture_albedo = doku
	d.texture_emission = doku
	d.emission_energy = 1.7
	d.modulate = renk
	d.size = boy
	d.cull_mask = 1
	add_child(d)
	return d


static func _doku(deger: Callable) -> ImageTexture:
	var r := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	for y in 128:
		for x in 128:
			var u := (Vector2(x + 0.5, y + 0.5) / 64.0 - Vector2.ONE).length()
			var a: float = deger.call(u) if u < 1.0 else 0.0
			r.set_pixel(x, y, Color(a, a, a, a))
	r.generate_mipmaps()
	return ImageTexture.create_from_image(r)
