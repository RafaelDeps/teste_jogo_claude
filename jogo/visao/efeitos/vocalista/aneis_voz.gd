class_name AneisVoz
extends Node3D
## A voz que se ve: aneis de dentes que saem da boca e crescem no caminho.

const CABEM := 20
const LADOS := 40
const DENTRO := 0.5
const FORA := 1.2

static var _coroa: ArrayMesh


class Anel:
	extends RefCounted
	var no := MeshInstance3D.new()
	var mat := ShaderMaterial.new()
	var de := Vector3.ZERO
	var rumo := Vector3.FORWARD
	var longe := 0.0
	var raio_a := 0.1
	var raio_b := 1.0
	var tempo := 0.0
	var dura := 1.0


var _aneis: Array[Anel] = []
var _vez := 0


func _init() -> void:
	top_level = true
	for i in CABEM:
		var a := Anel.new()
		a.mat.shader = load("res://jogo/visao/shaders/voz.gdshader")
		a.no.mesh = _fazer()
		a.no.material_override = a.mat
		a.no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		a.no.hide()
		add_child(a.no)
		_aneis.append(a)


func acesos() -> int:
	return _aneis.filter(func(a: Anel) -> bool: return a.no.visible).size()


## Anda `longe` metros no rumo enquanto cresce de um raio ao outro. Com longe zero, abre parado, deitado ou em pe.
func gritar(de: Vector3, rumo: Vector3, longe: float, raio_a: float, raio_b: float, dura: float) -> void:
	_vez = (_vez + 1) % CABEM
	var a := _aneis[_vez]
	a.de = de
	a.rumo = rumo.normalized()
	a.longe = longe
	a.raio_a = raio_a
	a.raio_b = raio_b
	a.dura = dura
	a.tempo = 0.0
	a.mat.set_shader_parameter("momento", randf() * 6.0)
	a.no.show()
	_por(a)


func limpar() -> void:
	for a in _aneis:
		a.no.hide()


func passar(delta: float) -> void:
	for a in _aneis:
		if not a.no.visible:
			continue
		a.tempo += delta
		if a.tempo >= a.dura:
			a.no.hide()
		else:
			_por(a)


func _por(a: Anel) -> void:
	var k := a.tempo / a.dura
	var anda := 1.0 - (1.0 - k) * (1.0 - k)
	var lado := a.rumo.cross(Vector3.UP if absf(a.rumo.y) < 0.9 else Vector3.RIGHT).normalized()
	var r := lerpf(a.raio_a, a.raio_b, anda)
	a.no.global_transform = Transform3D(Basis(lado * r, lado.cross(a.rumo) * r, a.rumo * r), a.de + a.rumo * a.longe * anda)
	a.mat.set_shader_parameter("forca", 1.0 - smoothstep(0.55, 1.0, k))


## Coroa de raio 1 virada para Z, um pouco funda, como a boca de um sino.
static func _fazer() -> ArrayMesh:
	if _coroa:
		return _coroa
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in LADOS:
		for canto: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
			var u := (i + canto.x) / LADOS
			var r := lerpf(DENTRO, FORA, canto.y)
			st.set_uv(Vector2(u, canto.y))
			st.add_vertex(Vector3(cos(TAU * u) * r, sin(TAU * u) * r, -0.22 * canto.y))
	_coroa = st.commit()
	return _coroa
