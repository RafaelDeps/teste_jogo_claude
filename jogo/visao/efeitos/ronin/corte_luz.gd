class_name CorteLuz
extends MeshInstance3D
## Rastro da espada: aparece correndo do comeco ao fim e se desfaz pela cauda.

const PARTES := 28
## Quanto do arco a lamina varre, em radianos.
const VARRE := 2.7
## Acima da escuridao dos mil cortes.
const NA_FRENTE := 3

static var _arco: ArrayMesh
static var _reta: ArrayMesh
static var _forma: Shader

var _mat := ShaderMaterial.new()
var _espera := 0.0
var _vem := 0.05
var _fica := 0.2
var _tempo := 0.0


func _init() -> void:
	if _arco == null:
		_arco = _fazer(true)
		_reta = _fazer(false)
		_forma = load("res://jogo/visao/shaders/corte_luz.gdshader")
	_mat.shader = _forma
	_mat.render_priority = NA_FRENTE
	material_override = _mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	top_level = true
	hide()


## Arco de raio 1 em volta da origem, da direita para a esquerda pela frente (-Z). Reta: de -X a +X.
func riscar(onde: Transform3D, cor: Color, arco: bool, vem: float, fica: float, espera := 0.0) -> void:
	mesh = _arco if arco else _reta
	global_transform = onde
	_mat.set_shader_parameter("cor", cor)
	_vem = vem
	_fica = fica
	_espera = espera
	_tempo = 0.0
	show()
	passar(0.0)


func apagar() -> void:
	_espera = 0.0
	_tempo = maxf(_tempo, _vem + _fica * 0.4)
	_fica = minf(_fica, 0.2)


func passar(delta: float) -> void:
	if not visible:
		return
	_tempo += delta
	var t := _tempo - _espera
	_mat.set_shader_parameter("passou", clampf(t / _vem, 0.0, 1.0))
	_mat.set_shader_parameter("resta", clampf(1.0 - (t - _vem) / _fica, 0.0, 1.0))
	if t >= _vem + _fica:
		hide()


static func _fazer(arco: bool) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in PARTES:
		var u := float(i) / PARTES
		var v := float(i + 1) / PARTES
		for canto: Vector2 in [Vector2(u, 0), Vector2(v, 0), Vector2(v, 1), Vector2(u, 0), Vector2(v, 1), Vector2(u, 1)]:
			st.set_uv(canto)
			st.add_vertex(_ponto(canto, arco))
		if not arco:
			# A outra metade: o fio fica no meio e as duas bordas somem.
			for canto: Vector2 in [Vector2(u, 0), Vector2(v, 0), Vector2(v, 1), Vector2(u, 0), Vector2(v, 1), Vector2(u, 1)]:
				st.set_uv(canto)
				st.add_vertex(_ponto(canto, arco) * Vector3(1, -1, 1))
	return st.commit()


static func _ponto(canto: Vector2, arco: bool) -> Vector3:
	var cheio := sin(PI * canto.x)
	if not arco:
		return Vector3(canto.x * 2.0 - 1.0, canto.y * cheio, 0)
	var a := VARRE * (0.5 - canto.x)
	var r := 1.0 - canto.y * (0.06 + 0.4 * cheio)
	return Vector3(sin(a) * r, 0, -cos(a) * r)
