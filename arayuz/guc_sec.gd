extends Pencere
## Özel güç seçme çemberi: Q basılıyken fareyi bir gücün üstüne götür, bırakınca o güç seçilir.

const R := 230.0

var _secili := -1
var _acilis := 0.0


func _ready() -> void:
	_secili = maxi(0, Oyun.gucler.find(Oyun.guc))
	Input.warp_mouse(get_viewport_rect().size * 0.5)


func _process(dt: float) -> void:
	_acilis = minf(1.0, _acilis + dt * 7.0)
	var f := get_local_mouse_position() - size * 0.5
	if f.length() > 60.0:
		var n := Oyun.gucler.size()
		_secili = posmod(roundi((f.angle() + PI * 0.5) / TAU * n), n)
	if not Input.is_action_pressed("ozel_guc") and _acilis >= 1.0:
		_sec()
	queue_redraw()


func _sec() -> void:
	Oyun.guc = Oyun.gucler[_secili]
	Oyun.degisti.emit()
	Ses.cal("sec")
	kapat()


func bot() -> void:
	_sec()


func _draw() -> void:
	var y := Tema.yazi()
	var orta := size * 0.5
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.02, 0.09, 0.45 * _acilis))
	draw_circle(orta, R * 1.32 * _acilis, Color(Tema.MOR, 0.8))
	draw_arc(orta, R * 1.32 * _acilis, 0, TAU, 96, Tema.BAL, 4.0, true)
	var n := Oyun.gucler.size()
	for i in n:
		var g: Dictionary = Veri.al("gucler")[Oyun.gucler[i]]
		var p := orta + Vector2.UP.rotated(TAU * i / n) * R * 0.86 * _acilis
		var r := 74.0 if i == _secili else 58.0
		draw_circle(p, r, Color(Veri.renk(g.renk), 0.34 if i == _secili else 0.12))
		draw_arc(p, r, 0, TAU, 48, Veri.renk(g.renk) if i == _secili else Color(Tema.KREM, 0.35), 4.0, true)
		var t := Tema.ikon(g.ikon)
		if t:
			draw_texture_rect(t, Rect2(p - Vector2.ONE * r * 0.72, Vector2.ONE * r * 1.44), false)
	var s: Dictionary = Veri.al("gucler")[Oyun.gucler[_secili]]
	for satir: Array in [[s.ad, 40, Tema.KREM, 0.0], [s.aciklama, 25, Tema.SOLUK, 38.0]]:
		draw_string(y, Vector2(orta.x - 400, orta.y + R * 1.32 + 58.0 + satir[3]), satir[0], HORIZONTAL_ALIGNMENT_CENTER, 800, satir[1], satir[2])
