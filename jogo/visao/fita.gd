class_name Fita
extends RefCounted
## Tira de pano presa no corpo: gomos que seguem o movimento e voam com o vento.

const GOMOS := 6
const PASSO := 0.135
## Passo fixo, para o pano se mover igual em qualquer taxa de quadros.
const TIQUE := 1.0 / 60.0

var lado: float
var gomos := GOMOS
var _nos: Array[MeshInstance3D] = []
var _pontos := PackedVector3Array()
var _antes := PackedVector3Array()
var _sobra := 0.0


func _init(dono: Node3D, malha: Mesh, material: Material, de_que_lado: float, quantos := GOMOS) -> void:
	lado = de_que_lado
	gomos = quantos
	for i in gomos:
		var m := MeshInstance3D.new()
		m.mesh = malha
		m.material_override = material
		m.top_level = true
		dono.add_child(m)
		_nos.append(m)


## `preso` e o ponto do corpo onde a tira comeca, no mundo.
func balancar(preso: Transform3D, tempo: float, delta: float) -> void:
	var raiz := preso.origin
	var tras := preso.basis.z.normalized()
	if _pontos.is_empty() or _pontos[0].distance_to(raiz) > 2.0:
		_pontos.resize(gomos + 1)
		for i in gomos + 1:
			_pontos[i] = raiz + (tras * 0.6 + Vector3.DOWN).normalized() * PASSO * i
		_antes = _pontos.duplicate()
	_sobra = minf(_sobra + delta, TIQUE * 4.0)
	while _sobra >= TIQUE:
		_sobra -= TIQUE
		_mover(raiz, tras, preso.basis.x.normalized(), tempo)
	_pontos[0] = raiz
	for i in gomos:
		var rumo := _pontos[i + 1] - _pontos[i]
		if rumo.length() < 0.001:
			continue
		var y := -rumo.normalized()
		var x := preso.basis.x - y * y.dot(preso.basis.x)
		x = x.normalized() if x.length() > 0.01 else Vector3.RIGHT
		var largura := 1.0 - 0.09 * i
		_nos[i].global_transform = Transform3D(Basis(x * largura, y, x.cross(y)), _pontos[i])


func _mover(raiz: Vector3, tras: Vector3, direita: Vector3, tempo: float) -> void:
	for i in range(1, gomos + 1):
		var v := (_pontos[i] - _antes[i]) * 0.9
		_antes[i] = _pontos[i]
		var onda := sin(tempo * 7.0 + i * 0.9 + lado) * 0.0024
		_pontos[i] += v + Vector3.DOWN * 0.0021 + tras * 0.0009 + direita * (onda + lado * 0.0006)
	_pontos[0] = raiz
	for volta in 3:
		for i in gomos:
			var d := _pontos[i + 1] - _pontos[i]
			_pontos[i + 1] = _pontos[i] + d.normalized() * PASSO
	for i in range(1, gomos + 1):
		_pontos[i].y = maxf(_pontos[i].y, 0.05)
