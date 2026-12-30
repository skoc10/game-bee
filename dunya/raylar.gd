class_name Raylar
extends Node3D
## Yol boyunca döşenen oyuncak tren rayları. Dörder metrelik parçalar kırkar metrelik öbekler hâlinde çizilir.

const BOY := 4.0
const OBEK := 10

static var _ag: Mesh


## rota'nın bas ile son metreleri arasına, ortadan x kadar sağa ray döşer. kopuk: boş bırakılacak parçaların numaraları.
static func dose(rota: Rota, bas: float, son: float, x := 0.0, kopuk := [], ustu := 0.0) -> Raylar:
	if _ag == null:
		var m := Mekan.model_ac("ray")
		_ag = (m.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
		m.free()
	var r := Raylar.new()
	Mekan.ekle(r, Vector3.ZERO)
	var yerler: Array[Transform3D] = []
	var n := int((son - bas) / BOY)
	for i in n:
		if i not in kopuk:
			yerler.append(parca_yeri(rota, bas + i * BOY, x, ustu))
		if yerler.size() == OBEK or i == n - 1 and not yerler.is_empty():
			r.add_child(AmpulDizisi.coklu(_ag, yerler.duplicate(), [], 150.0))
			yerler.clear()
	return r


## s'den başlayan parçanın yeri: iki ucu da yola oturur.
static func parca_yeri(rota: Rota, s: float, x: float, ustu := 0.0) -> Transform3D:
	var a := rota.nokta(s, x, ustu)
	var b := rota.nokta(s + BOY, x, ustu)
	return Transform3D(Basis.looking_at(b - a) * Basis.from_scale(Vector3(1, 1, a.distance_to(b) / BOY * 1.01)), (a + b) * 0.5)
